/*
 * libcarplay_now_playing_patch.so - loaded with LD_PRELOAD.
 *
 * ExportController  CarPlay is announced to the cluster as source 9, for which nobody
 *                   sends a song, while the song leaves as source 3 (iPod). One
 *                   instruction of the source table: 9 -> 3.
 * ipod-player       (libiap.so) the cover of a new song gets the name of the previous one,
 *                   in a file which is never written again. Two instructions: name it by
 *                   its transfer number, and always write it (these numbers come back).
 *
 * The changes are made in this process's memory only, before the program starts, and only
 * if all the surrounding bytes are the known ones. In any other program, or with any other
 * version, this library does nothing. It exports no function.
 */
#include "common.h"
#include <sys/mman.h>

#define SELF "/usr/lib/libcarplay_now_playing_patch.so"
#define CONTEXT 32

struct site {
    uint32_t offset; /* of the context, in the file */
    uint8_t at;      /* of the instruction, in the context */
    uint8_t context[CONTEXT];
    uint8_t insn[4];
};

/* clang-format off */
#define SOURCE_TABLE { 0x30,0x50,0x80,0xe5, 0x07,0x60,0xa0,0xe3, 0x20,0x50,0x80,0xe5, 0x74,0x51,0x80,0xe5, \
                       0x09,0x50,0xa0,0xe3, 0x08,0x20,0x80,0xe5, 0x18,0x20,0x80,0xe5, 0xe0,0x20,0x80,0xe5 }
#define MOV_R5_3     { 0x03,0x50,0xa0,0xe3 }

static const struct site controller[] = {
    { 0x18bd8, 16, SOURCE_TABLE, MOV_R5_3 }, /* 44.07.33.32 */
    { 0x18bdc, 16, SOURCE_TABLE, MOV_R5_3 }, /* 44.06.44.22 */
};

static const struct site iap[] = { /* same place in both versions */
    { 0x8684, 16, /* mov r9,#0 -> mov r9,#1: name it by the transfer number */
      { 0x01,0x00,0x00,0x0a, 0x35,0xff,0x2f,0xe1, 0x00,0x00,0x00,0xea, 0x9e,0xe3,0xff,0xeb,
        0x00,0x90,0xa0,0xe3, 0xda,0x00,0x00,0xea, 0x6c,0x25,0x9f,0xe5, 0x02,0x10,0x8f,0xe0 },
      { 0x01,0x90,0xa0,0xe3 } },
    { 0x8af8, 16, /* bgt (file exists, not empty: keep it) -> nop: write it */
      { 0x00,0x00,0x50,0xe3, 0x02,0x00,0x00,0x1a, 0x54,0xc0,0x9d,0xe5, 0x00,0x00,0x5c,0xe3,
        0x2f,0x00,0x00,0xca, 0x04,0x00,0xa0,0xe1, 0x41,0x10,0xa0,0xe3, 0xff,0x21,0x00,0xe3 },
      { 0x00,0x00,0xa0,0xe1 } },
};
/* clang-format on */

static int known(const struct cnp_image *img, const struct site *s)
{
    return cnp_same(img, s->offset, s->context, CONTEXT);
}

static int change(const struct cnp_image *img, const struct site *s)
{
    uint8_t *insn = img->base + s->offset + s->at;
    uintptr_t page = (uintptr_t)sysconf(_SC_PAGESIZE);
    void *start = (void *)((uintptr_t)insn & ~(page - 1));
    uint32_t word;

    memcpy(&word, s->insn, sizeof word);
    /* stays executable all along: a failure here leaves the factory code */
    if (mprotect(start, page, PROT_READ | PROT_WRITE | PROT_EXEC))
        return 0;
    *(volatile uint32_t *)insn = word;
    __builtin___clear_cache((char *)insn, (char *)insn + 4);
    mprotect(start, page, PROT_READ | PROT_EXEC);
    return 1;
}

/* The code could not be changed after all: say so in the record. */
static void cnp_failed(const char *what)
{
    char path[96];
    int fd;

    snprintf(path, sizeof path, CNP_RUN_DIR "/%s", what);
    fd = __open(path, O_WRONLY | O_TRUNC | O_CLOEXEC | O_NOFOLLOW);
    if (fd < 0)
        return;
    if (write(fd, "0 0 passive\n", 12) != 12)
        unlink(path);
    close(fd);
}

void _init(void) /* not a constructor: see build.sh */
{
    struct cnp_image img;

    if (cnp_image(&img, NULL))
        for (unsigned i = 0; i < sizeof controller / sizeof *controller; i++)
            if (known(&img, &controller[i])) {
                cnp_forget_preload(SELF);
                if (cnp_may_start("export_controller", 2, 0) && !change(&img, &controller[i]))
                    cnp_failed("export_controller");
                return;
            }

    if (cnp_image(&img, "/libiap.so") && known(&img, &iap[0]) && known(&img, &iap[1])) {
        cnp_forget_preload(SELF);
        /* this one is started again at each connection of the phone */
        /* "always write" first: harmless alone, and the other one needs it */
        if (cnp_may_start("ipod_player", 4, 60) && !(change(&img, &iap[1]) && change(&img, &iap[0])))
            cnp_failed("ipod_player");
    }
}
