/* drive_logger: records the car signals the NAC already receives about parking, Stop & Start, lane keeping, seat massage and lighting. Read only.
 *
 *   drive_logger DIR        DIR must be on a data partition, never on the system one
 *
 * It subscribes to a fixed list of signals of SensorFramework and never calls setSignals. Main thread: reads
 * messages at once into a fixed buffer, so that SensorFramework never queues for us. Second thread: the only one
 * that touches the disk, about once a minute. Above 35 km/h nothing is recorded.
 * It never retries in a loop and never restarts itself: on any doubt it stops, and the NAC carries on without it.
 *
 * File: "MS NUMBER HEX" per change, MS = CLOCK_MONOTONIC in ms; lines starting with # are notes.
 */
#define _GNU_SOURCE
#define _FILE_OFFSET_BITS 64
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <signal.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <time.h>
#include <unistd.h>
#include "dbus_min.h"

#define SPEED 368               /* 0.01 km/h */
#define STEERING 400            /* 0.1 degree, signed */
#define IGNITION 410
#define FAST_ABOVE 3500         /* recording pauses above 35 km/h and resumes below 30 */
#define SLOW_BELOW 3000
#define SAMPLE_MS 200           /* speed and steering: 5 values a second at most */
#define FLUSH_MS 60000
#define BUF (64 * 1024)
#define FLUSH_BYTES (48 * 1024)
#define FILE_MAX (4L << 20)
#define TOTAL_MAX (32L << 20)
#define FREE_MIN (150LL << 20)
#define MSG_MAX_10S 3000        /* 300 messages a second: several times what the list can produce */
#define CPU_MAX_MS 3000         /* per minute: 5 % of one core */
#define BOOT_OK_MS 180000       /* running that long proves that the NAC started well */
#define BAD_STARTS 5
#define REPLY_MS 2000           /* longest wait for an answer to a subscription: a stop can take that long */
#define LATE_MS 10000           /* the loop runs at least once a second: this late, the NAC is overloaded */
#define LATE_MAX 3
#define LOW_SPACE "less than 150 MB free"
#define STATUS "/run/drive_logger.status"

static const short LIST[] = {
    SPEED, STEERING, 406, 407, 409, IGNITION,                           /* reverse, wheel side, engine, ignition */
    373, 444, 822,                                                      /* brake pedal, parking brake, driver door */
    374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386,    /* parking sensors: zones, states, beeps */
    387, 388, 389, 390, 391, 392,
    436, 437, 439, 440, 442, 445,                                       /* indicators, gear, free parking space */
    455, 456, 457, 458, 459,                                            /* camera status */
    489, 490, 491, 492, 493, 494, 495, 496, 497, 498, 499, 500, 501,    /* Park Assist and side obstacles */
    502, 503, 504, 505, 506, 507, 508, 509, 510, 511,
    568, 595, 621,                                                      /* trailer, sensors switched on or off */
    627, 628, 815,                                                      /* Stop & Start and lane keeping: button lights, state */
    825, 826, 827, 828, 829, 830, 835, 836,                             /* seat massage: type, strength, button, state */
    517, 538, 551, 552,                                                 /* coloured lighting: 517 = the next three are valid */
};
#define N ((int)(sizeof LIST / sizeof *LIST))

struct value { unsigned char data[8], len, written_len, written[8], sampled, pending; };
static struct value values[N];
static long long sampled_at[N];

static char buffers[2][BUF];
static int filling, used;               /* main thread */
static int writing = -1, writing_len;   /* under lock: buffer handed to the writer, -1 if idle */
static int quitting, proven;             /* under lock */
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t wake = PTHREAD_COND_INITIALIZER;
static const char *write_error;         /* under lock */
static long written_total, saves;       /* under lock */

static volatile sig_atomic_t stop_asked, flush_asked;
static long long first_unsaved, wall_offset, started;
static unsigned long lines, dropped, messages;
static int fast, refused;
static const char *dir;
static char starts[256];
static char state[64] = "starting";

/* The NAC's glibc 2.18 has no stat(): only __xstat64(3, ...). The stand-in that zig 0.13 links instead passes a wrong
 * version, and glibc then writes past the structure. */
extern int __xstat64(int version, const char *path, struct stat *st);
extern int __lxstat64(int version, const char *path, struct stat *st);
#define stat_of(path, st) __xstat64(3, path, st)
#define lstat_of(path, st) __lxstat64(3, path, st)

static long long now_ms(clockid_t c) { struct timespec t; clock_gettime(c, &t); return t.tv_sec * 1000LL + t.tv_nsec / 1000000; }
static void on_signal(int s) { if (s == SIGUSR1) flush_asked = 1; else stop_asked = 1; }

/* ------------------------------------------------------------------ writer thread */
static int is_recording(const char *n)
{
    size_t l = strlen(n);
    return l > 10 && !strncmp(n, "drive-", 6) && !strcmp(n + l - 4, ".log");
}

/* Deletes the oldest recordings until a whole new file fits under TOTAL_MAX. Names sort by age. */
static int make_room(void)
{
    for (int guard = 0; guard < 500; guard++) {
        DIR *d = opendir(dir);
        if (!d) return -1;
        char oldest[128] = "", path[512];
        long long total = 0;
        struct dirent *e;
        while ((e = readdir(d))) {
            struct stat st;
            if (!is_recording(e->d_name) || strlen(e->d_name) >= sizeof oldest) continue;
            snprintf(path, sizeof path, "%s/%s", dir, e->d_name);
            if (lstat_of(path, &st) || !S_ISREG(st.st_mode)) continue;
            total += st.st_size;
            if (!*oldest || strcmp(e->d_name, oldest) < 0) strcpy(oldest, e->d_name);
        }
        closedir(d);
        if (total + FILE_MAX <= TOTAL_MAX) return 0;
        snprintf(path, sizeof path, "%s/%s", dir, oldest);
        if (unlink(path)) return -1;
    }
    return -1;
}

static int open_file(long *size)
{
    /* NNNNNN goes up by one each time: the NAC's clock can be wrong, this order cannot */
    static char boot[9];
    unsigned long last = 0;
    char path[512];
    if (make_room()) return -1;
    DIR *d = opendir(dir);
    if (!d) return -1;
    struct dirent *e;
    while ((e = readdir(d))) if (is_recording(e->d_name)) {
        unsigned long n = strtoul(e->d_name + 6, 0, 10);
        if (n > last) last = n;
    }
    closedir(d);
    if (!*boot) {
        int f = open("/proc/sys/kernel/random/boot_id", O_RDONLY | O_CLOEXEC);
        if (f < 0 || read(f, boot, 8) != 8) strcpy(boot, "00000000");
        if (f >= 0) close(f);
    }
    snprintf(path, sizeof path, "%s/drive-%06lu-%s-%lld.log", dir, last + 1, boot, now_ms(CLOCK_MONOTONIC) / 1000);
    int f = open(path, O_WRONLY | O_CREAT | O_EXCL | O_APPEND | O_CLOEXEC, 0600);
    if (f < 0) return -1;
    /* every file can be dated alone */
    long long now = now_ms(CLOCK_MONOTONIC);
    int n = snprintf(path, sizeof path, "# drive_logger 1\n# clock %lld %lld\n", now, now_ms(CLOCK_REALTIME));
    if (write(f, path, n) != n) { close(f); return -1; }
    *size = n;
    return f;
}

static const char *save(const char *data, int len)
{
    static int file = -1;
    static long size;
    struct statvfs fs;
    if (statvfs(dir, &fs)) return "cannot read the free space";
    if ((long long)fs.f_bavail * fs.f_frsize < FREE_MIN) return LOW_SPACE;
    if (file >= 0 && size + len > FILE_MAX) { close(file); file = -1; }
    if (file < 0 && (file = open_file(&size)) < 0) return "cannot create a file";
    while (len > 0) {
        ssize_t n = write(file, data, len);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return "write error";
        data += n; len -= n; size += n;
    }
    return fdatasync(file) ? "write error" : NULL;
}

static void *writer(void *unused)
{
    (void)unused;
    pthread_mutex_lock(&lock);
    for (;;) {
        while (writing < 0 && !quitting && proven != 1) pthread_cond_wait(&wake, &lock);
        if (proven == 1) {
            proven = 2;
            pthread_mutex_unlock(&lock);
            unlink(starts);
            pthread_mutex_lock(&lock);
            continue;
        }
        if (writing < 0) break;
        int b = writing, len = writing_len;
        pthread_mutex_unlock(&lock);
        const char *error = save(buffers[b], len);
        pthread_mutex_lock(&lock);
        if (error) write_error = error; else { written_total += len; saves++; }
        writing = -1;
        if (error) break;
    }
    pthread_mutex_unlock(&lock);
    return NULL;
}

/* ------------------------------------------------------------------ main thread */
static void line(const char *format, ...)
{
    char text[160];
    va_list a;
    va_start(a, format);
    int n = vsnprintf(text, sizeof text, format, a);
    va_end(a);
    if (n <= 0 || n >= (int)sizeof text) return;
    if (used + n > BUF) { dropped++; return; }
    if (!used) first_unsaved = now_ms(CLOCK_MONOTONIC);
    memcpy(buffers[filling] + used, text, n);
    used += n;
    lines++;
}

static void note_clock(long long now)
{
    long long offset = now_ms(CLOCK_REALTIME) - now;
    if (llabs(offset - wall_offset) > 2000) { wall_offset = offset; line("# clock %lld %lld\n", now, now + offset); }
}

static void hand_over(void)
{
    pthread_mutex_lock(&lock);
    if (used && writing < 0 && !write_error) {
        writing = filling; writing_len = used;
        filling ^= 1; used = 0; flush_asked = 0;
        pthread_cond_signal(&wake);
    }
    pthread_mutex_unlock(&lock);
}

static long number(const struct value *v)
{
    long x = 0;
    for (int i = 0; i < v->len; i++) x = x << 8 | v->data[i];
    return x;
}

static void put(int i, long long now)
{
    struct value *v = &values[i];
    char hex[17] = "";
    for (int k = 0; k < v->len; k++) sprintf(hex + 2 * k, "%02x", v->data[k]);
    line("%lld %d %s\n", now, LIST[i], hex);
    memcpy(v->written, v->data, 8);
    v->written_len = v->len;
    v->pending = 0;
    sampled_at[i] = now;
}

static void received(int id, const unsigned char *data, int len, long long now)
{
    int i = 0;
    while (i < N && LIST[i] != id) i++;
    if (i == N || len < 1 || len > 8) return;
    struct value *v = &values[i];
    memcpy(v->data, data, len);
    v->len = len;
    if (id == SPEED && len == 2) {
        long s = number(v);
        if (!fast && s > FAST_ABOVE && s != 0xFFFF) {
            fast = 1;
            line("# fast %lld\n", now);
        } else if (fast && (s < SLOW_BELOW || s == 0xFFFF)) {
            fast = 0;
            line("# slow %lld\n", now);
            for (int k = 0; k < N; k++) if (values[k].len) put(k, now);     /* where everything stands now */
            return;
        }
    }
    if (id == IGNITION && v->written_len && v->data[0] != v->written[0]) flush_asked = 1;
    if (fast) return;
    if (v->len == v->written_len && !memcmp(v->data, v->written, len)) { v->pending = 0; return; }
    if ((id == SPEED || id == STEERING) && now - sampled_at[i] < SAMPLE_MS && !(id == SPEED && !number(v))) {
        v->pending = 1;
        return;
    }
    put(i, now);
}

static int any_pending(void) { return !fast && (values[0].pending || values[1].pending); }

static void handle(DBusMessage *m)
{
    DBusMessageIter top, list, item, bytes;
    long long now = now_ms(CLOCK_MONOTONIC);
    if (!dbus_message_is_signal(m, "com.contiautomotive.sensor.ISensorServer", "newSignalNotification")) return;
    messages++;
    if (!dbus_message_iter_init(m, &top) || dbus_message_iter_get_arg_type(&top) != DBUS_TYPE_ARRAY) return;
    for (dbus_message_iter_recurse(&top, &list); dbus_message_iter_get_arg_type(&list) == DBUS_TYPE_STRUCT;
         dbus_message_iter_next(&list)) {
        int32_t id;
        unsigned char data[8];
        int len = 0;
        dbus_message_iter_recurse(&list, &item);
        if (dbus_message_iter_get_arg_type(&item) != DBUS_TYPE_INT32) continue;
        dbus_message_iter_get_basic(&item, &id);
        if (!dbus_message_iter_next(&item) || !dbus_message_iter_next(&item) ||
            dbus_message_iter_get_arg_type(&item) != DBUS_TYPE_ARRAY) continue;
        for (dbus_message_iter_recurse(&item, &bytes); dbus_message_iter_get_arg_type(&bytes) == DBUS_TYPE_BYTE;
             dbus_message_iter_next(&bytes)) {
            unsigned char c;
            dbus_message_iter_get_basic(&bytes, &c);
            if (len < 8) data[len] = c;
            len++;
        }
        received(id, data, len, now);
    }
}

static void drain(DBusConnection *c)
{
    DBusMessage *m;
    while ((m = dbus_connection_pop_message(c))) { handle(m); dbus_message_unref(m); }
}

static void pause_ms(int ms) { struct timespec t = { ms / 1000, ms % 1000 * 1000000L }; nanosleep(&t, NULL); }

/* Each getSockAddress makes SensorFramework open one more server, even if its answer comes too late for us: one
 * successful call per run, and two unanswered ones at most. */
static DBusConnection *connect_sensors(void)
{
    char address[128] = "";
    DBusError e;
    int unanswered = 0;
    for (int attempt = 0; attempt < 24 && !*address && unanswered < 2; attempt++) {
        if (attempt) pause_ms(5000);
        dbus_error_init(&e);
        DBusConnection *bus = dbus_bus_get_private(DBUS_BUS_SYSTEM, &e);
        if (bus) {
            dbus_connection_set_exit_on_disconnect(bus, 0);
            DBusMessage *q = dbus_message_new_method_call("com.contiautomotive.sensor", "/com/contiautomotive/sensor",
                                                          "com.contiautomotive.sensor.ISensorConnection", "getSockAddress");
            DBusMessage *r = q ? dbus_connection_send_with_reply_and_block(bus, q, 10000, &e) : NULL;
            DBusMessageIter it;
            if (r && dbus_message_iter_init(r, &it) && dbus_message_iter_get_arg_type(&it) == DBUS_TYPE_STRING) {
                const char *s;
                dbus_message_iter_get_basic(&it, &s);
                snprintf(address, sizeof address, "%s", s);
            }
            if (!r && e.name && !strcmp(e.name, "org.freedesktop.DBus.Error.NoReply")) unanswered++;
            if (r) dbus_message_unref(r);
            if (q) dbus_message_unref(q);
            dbus_connection_close(bus);
            dbus_connection_unref(bus);
        }
        dbus_error_free(&e);
    }
    if (strncmp(address, "unix:", 5)) return NULL;
    dbus_error_init(&e);
    DBusConnection *c = dbus_connection_open_private(address, &e);
    dbus_error_free(&e);
    if (c) dbus_connection_set_exit_on_disconnect(c, 0);
    return c;
}

/* 1 accepted, 0 number unknown to SensorFramework, -1 no proper answer */
static int subscribe(DBusConnection *c, int32_t id)
{
    DBusMessageIter it, list;
    DBusError e;
    int known = -1;
    DBusMessage *q = dbus_message_new_method_call(NULL, "/com/contiautomotive/sensorserver",
                                                  "com.contiautomotive.sensor.ISensorServer", "registerFor");
    if (!q) return -1;
    dbus_error_init(&e);
    dbus_message_iter_init_append(q, &it);
    if (dbus_message_iter_open_container(&it, DBUS_TYPE_ARRAY, "i", &list) &&
        dbus_message_iter_append_basic(&list, DBUS_TYPE_INT32, &id) && dbus_message_iter_close_container(&it, &list)) {
        DBusMessage *r = dbus_connection_send_with_reply_and_block(c, q, REPLY_MS, &e);
        if (r) { known = 1; dbus_message_unref(r); }
        else if (e.name && !strcmp(e.name, "org.freedesktop.DBus.Error.InvalidArgs")) known = 0;
    }
    dbus_error_free(&e);
    dbus_message_unref(q);
    return known;
}

static void status(void)
{
    struct rusage u;
    long saved, times;
    FILE *f = fopen(STATUS ".new", "we");
    if (!f) return;
    getrusage(RUSAGE_SELF, &u);
    pthread_mutex_lock(&lock);
    saved = written_total;
    times = saves;
    pthread_mutex_unlock(&lock);
    fprintf(f, "state=%s\nuptime_s=%lld\nsignals=%d\nrefused=%d\nmessages=%lu\nlines=%lu\ndropped=%lu\nsaved_bytes=%ld\nsaves=%ld\n"
               "unsaved_bytes=%d\ncpu_ms=%ld\nmemory_kb=%ld\n",
            state, (now_ms(CLOCK_MONOTONIC) - started) / 1000, N - refused, refused, messages, lines, dropped, saved, times,
            used, (u.ru_utime.tv_sec + u.ru_stime.tv_sec) * 1000L + (u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1000,
            u.ru_maxrss);
    if (!fclose(f)) rename(STATUS ".new", STATUS);
}

/* Counts the starts since the last run that lasted BOOT_OK_MS. A short run that ends cleanly counts too: a NAC that
 * restarts because of us also stops us cleanly. At BAD_STARTS the logger switches itself off for good.
 * 0 go on, 1 too many, -1 cannot write here. */
static int too_many_bad_starts(const char *disabled)
{
    char c = '0';
    int f = open(starts, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
    if (f < 0) return -1;
    if (read(f, &c, 1) != 1 || c < '0' || c > '9') c = '0';
    if (c - '0' >= BAD_STARTS) {
        close(f);
        f = open(disabled, O_WRONLY | O_CREAT | O_CLOEXEC, 0600);
        if (f >= 0) {
            static const char why[] = "5 starts in a row lasted less than 3 minutes\n";
            if (write(f, why, sizeof why - 1) < 0) { /* the empty file is enough */ }
            fsync(f);
            close(f);
        }
        return 1;
    }
    c++;
    int bad = pwrite(f, &c, 1, 0) != 1 || fsync(f);
    close(f);
    return bad ? -1 : 0;
}

int main(int argc, char **argv)
{
    struct stat here, root;
    char disabled[256];
    if (argc != 2 || strlen(argv[1]) > 200) { fprintf(stderr, "usage: drive_logger DIR\n"); return 2; }
    dir = argv[1];
    if (stat_of(dir, &here) || stat_of("/", &root) || !S_ISDIR(here.st_mode) || here.st_dev == root.st_dev) {
        fprintf(stderr, "drive_logger: %s is missing or on the system partition, nothing recorded\n", dir);
        return 0;
    }
    snprintf(starts, sizeof starts, "%s/starts", dir);
    snprintf(disabled, sizeof disabled, "%s/disabled", dir);
    if (!access(disabled, F_OK)) return 0;

    struct sigaction a = { .sa_handler = on_signal };
    sigaction(SIGUSR1, &a, NULL);
    signal(SIGPIPE, SIG_IGN);
    started = now_ms(CLOCK_MONOTONIC);
    int refusal = too_many_bad_starts(disabled);
    if (refusal) {
        snprintf(state, sizeof state, refusal > 0 ? "switched itself off after bad starts" : "stopped: cannot write to the data partition");
        status();
        return 0;
    }
    status();

    pthread_t thread;
    pthread_attr_t attr;
    sigset_t all, old;
    pthread_attr_init(&attr);
    pthread_attr_setstacksize(&attr, 128 * 1024);
    sigfillset(&all);
    pthread_sigmask(SIG_SETMASK, &all, &old);           /* signals go to the main thread only */
    if (pthread_create(&thread, &attr, writer, NULL)) return 0;
    pthread_sigmask(SIG_SETMASK, &old, NULL);

    /* until here SIGTERM ends the process at once: there is nothing to save yet */
    DBusConnection *c = connect_sensors();
    sigaction(SIGTERM, &a, NULL); sigaction(SIGINT, &a, NULL);
    const char *end = c ? NULL : "no answer from SensorFramework";
    if (c) {
        note_clock(now_ms(CLOCK_MONOTONIC));
        for (int i = 0; i < N && !stop_asked; i++) {
            int known = subscribe(c, LIST[i]);
            if (known < 0) { end = "SensorFramework did not answer a subscription"; break; }
            if (!known) { refused++; line("# refused %d\n", LIST[i]); }
            drain(c);
            pause_ms(20);
        }
        if (refused == N) end = "every signal refused";
    }
    if (!end) snprintf(state, sizeof state, "recording");
    status();

    long long next_status = started + 10000, minute = now_ms(CLOCK_MONOTONIC);
    unsigned long messages_before = messages;
    long cpu_before = -1;
    int loud = 0, busy = 0, late = 0;
    long long last_loop = now_ms(CLOCK_MONOTONIC);
    while (!end && !stop_asked) {
        if (!dbus_connection_read_write(c, any_pending() ? SAMPLE_MS / 2 : 1000)) { drain(c); end = "SensorFramework closed the link"; break; }
        drain(c);
        long long now = now_ms(CLOCK_MONOTONIC);
        /* messages wait in SensorFramework's memory when we do not run: better to leave than to let them pile up */
        if (now - last_loop > LATE_MS && ++late >= LATE_MAX) end = "the NAC is too busy";
        last_loop = now;
        for (int i = 0; i < 2; i++) if (!fast && values[i].pending && now - sampled_at[i] >= SAMPLE_MS) put(i, now);
        if (used && (flush_asked || used > FLUSH_BYTES || now - first_unsaved >= FLUSH_MS)) { note_clock(now); hand_over(); }
        if (!used) flush_asked = 0;
        pthread_mutex_lock(&lock);
        if (write_error) end = write_error;
        if (!proven && now - started > BOOT_OK_MS) { proven = 1; pthread_cond_signal(&wake); }
        pthread_mutex_unlock(&lock);
        if (now >= next_status) {
            loud = messages - messages_before > MSG_MAX_10S * (now - next_status + 10000) / 10000 ? loud + 1 : 0;
            if (loud >= 2) end = "too many messages";
            messages_before = messages;
            next_status = now + 10000;
            status();
        }
        if (now - minute >= 60000) {
            struct rusage u;
            getrusage(RUSAGE_SELF, &u);
            long cpu = (u.ru_utime.tv_sec + u.ru_stime.tv_sec) * 1000L + (u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1000;
            busy = cpu_before >= 0 && cpu - cpu_before > CPU_MAX_MS * (now - minute) / 60000 ? busy + 1 : 0;
            if (busy >= 2) end = "too much processor time";
            cpu_before = cpu;
            minute = now;
        }
    }

    /* leave the server first, then save what is left: at most 2 s, whatever the disk does */
    if (c) { dbus_connection_close(c); dbus_connection_unref(c); }
    if (used || lines) {
        line("# end %lld %s\n", now_ms(CLOCK_MONOTONIC), end ? end : "stopped");
        if (dropped) line("# dropped %lu\n", dropped);
    }
    alarm(2);                                           /* default action: the kernel ends the process */
    for (int i = 0; i < 180 && used; i++) {
        pthread_mutex_lock(&lock);
        int failed = write_error != NULL;
        pthread_mutex_unlock(&lock);
        if (failed) break;
        hand_over();
        pause_ms(10);
    }
    pthread_mutex_lock(&lock);
    quitting = 1;
    pthread_cond_signal(&wake);
    pthread_mutex_unlock(&lock);
    pthread_join(thread, NULL);
    if (end && !strcmp(end, LOW_SPACE)) unlink(starts);     /* says nothing about the health of the NAC */
    snprintf(state, sizeof state, "stopped: %s", end ? end : "asked to");
    status();
    return 0;
}
