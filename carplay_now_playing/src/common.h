/* Shared by the two libraries of carplay_now_playing. */
#ifndef CNP_COMMON_H
#define CNP_COMMON_H

#define _GNU_SOURCE
#include <elf.h>
#include <fcntl.h>
#include <link.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>

#define CNP_RUN_DIR "/run/carplay_now_playing"

void _init(void); /* what the loader runs before the program */

extern int __open(const char *path, int flags, ...);

/* ---- where a program or a library is in memory ------------------------------------ */

struct cnp_image {
    const char *name; /* "/libfoo.so", or NULL for the program itself */
    uint8_t *base;    /* address of file offset 0 */
    size_t size;      /* bytes of the file mapped read + execute from there */
};

static int cnp_find(struct dl_phdr_info *info, size_t size, void *arg)
{
    struct cnp_image *img = arg;
    (void)size;
    if (img->name) {
        size_t have = info->dlpi_name ? strlen(info->dlpi_name) : 0, want = strlen(img->name);
        if (have < want || strcmp(info->dlpi_name + have - want, img->name))
            return 0;
    }
    for (int i = 0; i < info->dlpi_phnum; i++) {
        const ElfW(Phdr) *p = &info->dlpi_phdr[i];
        if (p->p_type == PT_LOAD && p->p_offset == 0 && p->p_flags == (PF_R | PF_X)) {
            img->base = (uint8_t *)(info->dlpi_addr + p->p_vaddr);
            img->size = p->p_filesz;
        }
    }
    return 1; /* the program is always the first entry */
}

static int cnp_image(struct cnp_image *img, const char *name)
{
    img->name = name;
    img->base = NULL;
    img->size = 0;
    dl_iterate_phdr(cnp_find, img);
    return img->base != NULL;
}

/* 1 if the file's bytes at this offset are exactly the expected ones. */
static int cnp_same(const struct cnp_image *img, uint32_t offset, const void *bytes, size_t len)
{
    return offset <= img->size && len <= img->size - offset && !memcmp(img->base + offset, bytes, len);
}

/* ---- crash-loop guard --------------------------------------------------------------- */

/* systemd restarts these services when they fail, and repeated failures can restart the
 * NAC. So: more than `limit` starts, each less than `window` seconds after the previous
 * one, and we stay out of the way. Window 0: however far apart, until the NAC restarts,
 * because that is how long the NAC itself counts the failures of the two Export services.
 * The record is in /run (memory, empty at each boot).
 * No record possible: stay out of the way too. */
static int cnp_may_start(const char *what, unsigned limit, unsigned window)
{
    char path[96], buf[48];
    struct timespec ts;
    unsigned count = 0, last = 0, now;
    int fd, n, ok;

    if (clock_gettime(CLOCK_MONOTONIC, &ts))
        return 0;
    now = (unsigned)ts.tv_sec;
    mkdir(CNP_RUN_DIR, 0755);
    snprintf(path, sizeof path, CNP_RUN_DIR "/%s", what);
    fd = __open(path, O_RDWR | O_CREAT | O_CLOEXEC | O_NOFOLLOW, 0644);
    if (fd < 0)
        return 0;
    n = (int)read(fd, buf, sizeof buf - 1);
    buf[n > 0 ? n : 0] = 0;
    if (n > 0 && sscanf(buf, "%u %u", &count, &last) != 2)
        count = last = 0;
    count = (count && (!window || now - last < window)) ? count + 1 : 1;
    ok = count <= limit;
    n = snprintf(buf, sizeof buf, "%u %u %s\n", count, now, ok ? "active" : "passive");
    if (ftruncate(fd, 0) || pwrite(fd, buf, (size_t)n, 0) != n)
        ok = 0;
    close(fd);
    return ok;
}

/* The programs we help start others (sh, convert...): these do not need us. */
static void cnp_forget_preload(const char *self)
{
    const char *v = getenv("LD_PRELOAD");
    if (v && !strcmp(v, self))
        unsetenv("LD_PRELOAD");
}

#endif
