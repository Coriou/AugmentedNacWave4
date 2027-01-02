/*
 * libcarplay_now_playing_cover.so - loaded with LD_PRELOAD in ExportProtocol.
 *
 * ExportProtocol sends the cover to the cluster as /tmp/picture.tga, made by `convert`.
 *  - It looks for the file's extension with strrchr(path, '.') and gives up when there is
 *    none. The covers of an iPhone have none ("134_artwork"). We answer "empty extension":
 *    the program then takes its normal way for any picture that is not a .tga.
 *  - It opens the picture and never closes it: one descriptor lost per cover. We close the
 *    previous one when the next one is opened.
 *
 * Both functions act only when they are called from these three places of a known
 * ExportProtocol; for every other call they do exactly what the C library does.
 */
#include "common.h"
#include <stdarg.h>

#undef strrchr /* recent C headers wrap it in a macro */
#undef open

#define SELF "/usr/lib/libcarplay_now_playing_cover.so"
#define EXPORTED __attribute__((visibility("default")))

/* clang-format off */
static const struct version {
    uint32_t extension; /* code around the call of strrchr, then of the first open */
    uint8_t ext_bytes[56];
    uint32_t converted; /* code around the second open, of /tmp/picture.tga */
    uint8_t conv_bytes[16];
} versions[] = {
#include "versions.h"
};
/* clang-format on */
#define AFTER_STRRCHR 20 /* return addresses, from the start of these codes */
#define AFTER_OPEN 56
#define AFTER_OPEN2 12

static const void *from_strrchr, *from_open, *from_open2; /* NULL: inactive */
static int picture = -1;

/* /tmp/mms/<device>/<number>_artwork, and nothing a shell could interpret: the program
 * puts the path in a command line. */
static int phone_cover(const char *path)
{
    static const char dir[] = "/tmp/mms/", end[] = "_artwork";
    size_t len = strlen(path);

    if (len < sizeof dir + sizeof end || strncmp(path, dir, sizeof dir - 1) ||
        strcmp(path + len - (sizeof end - 1), end))
        return 0;
    for (; *path; path++)
        if (!((*path >= 'a' && *path <= 'z') || (*path >= 'A' && *path <= 'Z') ||
              (*path >= '0' && *path <= '9') || strchr("/_-:", *path)))
            return 0;
    return 1;
}

EXPORTED char *strrchr(const char *s, int c)
{
    const char *found = NULL, *p = s;

    for (;; p++) {
        if (*p == (char)c)
            found = p;
        if (!*p)
            break;
    }
    if (!found && from_strrchr && __builtin_return_address(0) == from_strrchr && phone_cover(s))
        found = p;
    return (char *)found;
}

EXPORTED int open(const char *path, int flags, ...)
{
    const void *from = __builtin_return_address(0);
    int ours = from_open && (from == from_open || from == from_open2), fd;
    mode_t mode = 0;

    if (flags & O_CREAT) {
        va_list ap;
        va_start(ap, flags);
        mode = va_arg(ap, mode_t);
        va_end(ap);
    }
    if (ours) {
        fd = __atomic_exchange_n(&picture, -1, __ATOMIC_SEQ_CST);
        if (fd > 2)
            close(fd);
    }
    fd = __open(path, flags, mode);
    if (ours && fd > 2)
        __atomic_store_n(&picture, fd, __ATOMIC_SEQ_CST);
    return fd;
}

void _init(void) /* not a constructor: see build.sh */
{
    struct cnp_image img;

    if (!cnp_image(&img, NULL))
        return;
    for (unsigned i = 0; i < sizeof versions / sizeof *versions; i++) {
        const struct version *v = &versions[i];
        if (!cnp_same(&img, v->extension, v->ext_bytes, sizeof v->ext_bytes) ||
            !cnp_same(&img, v->converted, v->conv_bytes, sizeof v->conv_bytes))
            continue;
        cnp_forget_preload(SELF);
        if (!cnp_may_start("export_protocol", 2, 0))
            return;
        from_strrchr = img.base + v->extension + AFTER_STRRCHR;
        from_open2 = img.base + v->converted + AFTER_OPEN2;
        from_open = img.base + v->extension + AFTER_OPEN;
        return;
    }
}
