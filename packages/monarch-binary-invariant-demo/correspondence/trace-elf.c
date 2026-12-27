#define _GNU_SOURCE
#include <elf.h>
#include <errno.h>
#include <inttypes.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdatomic.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <ucontext.h>
#include <fcntl.h>
#include <unistd.h>

extern void trace_call(uint64_t x, uint64_t k, const void *target);
extern const unsigned char trace_return[];

struct observation { uint64_t ip, sp, ax, di, si, flags; };
static _Atomic uint64_t observed[5][6];
static volatile sig_atomic_t stops;

static void fail(const char *msg) {
    fprintf(stderr, "FAIL: %s\n", msg);
    exit(1);
}

static void on_step(int sig, siginfo_t *info, void *context) {
    (void)sig;
    ucontext_t *uc = context;
    greg_t *r = uc->uc_mcontext.gregs;
    unsigned j = (unsigned)stops;
    if (info->si_code != TRAP_TRACE || j >= 5) _exit(2);
    const int regs[] = {REG_RIP, REG_RSP, REG_RAX, REG_RDI, REG_RSI, REG_EFL};
    for (unsigned i = 0; i < sizeof regs / sizeof regs[0]; ++i)
        atomic_store_explicit(&observed[j][i], (uint64_t)r[regs[i]], memory_order_relaxed);
    stops = (sig_atomic_t)(j+1);
    if (j == 4) r[REG_EFL] &= ~(greg_t)0x100;  // clear TF before wrapper returns
}

static struct observation at(unsigned j, uintptr_t ip, uintptr_t sp, const char *op) {
    uint64_t r[6];
    for (unsigned i = 0; i < 6; ++i)
        r[i] = atomic_load_explicit(&observed[j][i], memory_order_relaxed);
    if (ip != r[0] || (sp && sp != r[1])) fail(op);
    return (struct observation){r[0],r[1],r[2],r[3],r[4],r[5]};
}

enum { CF=1, PF=4, ZF=64, SF=128, OF=2048, MASK=CF|PF|ZF|SF|OF };
static unsigned expected_flags(uint32_t w) {
    return (w == 0 ? ZF : 0) | ((w >> 31) ? SF : 0)
         | (__builtin_parity(w & 255) ? 0 : PF);
}
static int probe(const unsigned char *code, uint64_t x, uint64_t k, int control) {
    uintptr_t ip = (uintptr_t)code;
    const uint32_t lo = (uint32_t)x;
    const uint32_t mid = lo ^ (uint32_t)k;
    stops = 0;
    trace_call(x, k, code);
    if (stops != 5) fail("single-step trap count");
    struct observation r = at(0, ip, 0, "entry boundary");
    const uintptr_t sp = r.sp;
    if (r.ax != UINT64_MAX || r.di != x || r.si != k ||
        (r.flags & MASK) != (CF | OF)) fail("entry state");

    r = at(1, ip + 2, sp, "MOV boundary");
    if (r.ax != lo || (r.flags & MASK) != (CF | OF)) fail("MOV value/flags");

    r = at(2, ip + 4, sp, "first XOR boundary");
    const uint64_t observed_mid = r.ax;
    if (control) {
        if (observed_mid != lo) fail("identity fixture changed data");
    } else if (observed_mid != mid || (r.flags & MASK) != expected_flags(mid)) {
        fprintf(stderr, "x=%08" PRIx32 " k=%08" PRIx32 "\n", lo, (uint32_t)k);
        fail("first XOR value/flags");
    }

    r = at(3, ip + 6, sp, "second XOR boundary");
    if (r.ax != lo) fail("round trip value");
    if (!control && (r.flags & MASK) != expected_flags(lo)) fail("second XOR flags");
    r = at(4, (uintptr_t)trace_return, sp + 8, "RET boundary");
    if (r.ax != lo || r.di != x || r.si != k ||
        (r.flags & MASK) != (control ? (CF | OF) : expected_flags(lo)))
        fail("RET value/input registers/flags");
    if (!control && x == 0xe0 && k == 0x3c)
        printf("ELF witness: %02" PRIx32 " -> %02" PRIx64 " -> %02" PRIx32
               "; CF: 1 -> 0\n", lo, observed_mid, lo);
    return observed_mid == mid;
}
int main(int argc, char **argv) {
    static const unsigned char expected[] = {0x89,0xf8,0x31,0xf0,0x31,0xf0,0xc3};
    static const unsigned char identity[] = {0x89,0xf8,0x66,0x90,0x66,0x90,0xc3};
    if (argc != 3 && (argc != 4 || strcmp(argv[3], "--identity")))
        fail("usage: trace-elf ELF SYMBOL-VADDR-HEX [--identity]");
    int control = argc == 4;
    char *end;
    errno = 0;
    uintptr_t symbol = strtoull(argv[2], &end, 16);
    if (errno || !*argv[2] || *end) fail("invalid symbol virtual address");
    int fd = open(argv[1], O_RDONLY);
    if (fd < 0) { perror(argv[1]); return 1; }
    struct stat st;
    Elf64_Ehdr h;
    if (fstat(fd, &st) || st.st_size < (off_t)sizeof h ||
        pread(fd, &h, sizeof h, 0) != (ssize_t)sizeof h ||
        memcmp(h.e_ident, ELFMAG, SELFMAG) || h.e_ident[EI_CLASS] != ELFCLASS64 ||
        h.e_ident[EI_DATA] != ELFDATA2LSB || h.e_machine != EM_X86_64 ||
        (h.e_type != ET_EXEC && h.e_type != ET_DYN) || h.e_phentsize != sizeof(Elf64_Phdr))
        fail("expected x86-64 ELF");
    const uint64_t size = (uint64_t)st.st_size;
    if (h.e_phoff > size || h.e_phnum > (size-h.e_phoff)/sizeof(Elf64_Phdr))
        fail("invalid ELF program header table");
    uint64_t offset = UINT64_MAX;
    for (unsigned j = 0; j < h.e_phnum; ++j) {
        Elf64_Phdr ph;
        off_t at = (off_t)(h.e_phoff + j*sizeof ph);
        if (pread(fd, &ph, sizeof ph, at) != (ssize_t)sizeof ph) fail("read ELF program header");
        if (ph.p_type != PT_LOAD || !(ph.p_flags & PF_X) || symbol < ph.p_vaddr ||
            ph.p_filesz < sizeof expected || symbol-ph.p_vaddr > ph.p_filesz-sizeof expected)
            continue;
        if (offset != UINT64_MAX || ph.p_offset > size || ph.p_filesz > size-ph.p_offset)
            fail("ambiguous or invalid code segment");
        offset = ph.p_offset + (symbol-ph.p_vaddr);
    }
    if (offset == UINT64_MAX) fail("symbol not in a file-backed executable PT_LOAD");
    unsigned char *image = mmap(NULL, size, PROT_READ|PROT_EXEC, MAP_PRIVATE, fd, 0);
    if (image == MAP_FAILED) { perror("mmap ELF"); return 1; }
    close(fd);
    const unsigned char *code = image + offset;
    if (memcmp(code, control ? identity : expected, sizeof expected))
        fail("mapped instruction bytes do not match fixture");

    struct sigaction sa = {.sa_sigaction = on_step, .sa_flags = SA_SIGINFO};
    if (sigemptyset(&sa.sa_mask) || sigaction(SIGTRAP, &sa, NULL)) {
        perror("SIGTRAP handler");
        return 1;
    }
    if (control) {
        for (unsigned k=1; k<256; ++k)
            if (probe(code, 0xe0, k, 1)) fail("identity accepted at first XOR");
        puts("PASS identity negative control: final accepts, intermediate rejects all 255 nonzero byte keys");
        return 0;
    }
    unsigned n = 0;
    for (unsigned x=0; x<256; ++x)
        for (unsigned k=0; k<256; ++k) {
            if (!probe(code, x, k, 0)) fail("forward mismatch");
            ++n;
        }
    const uint64_t wide[][2] = {
        {0xabcdef0180000000, 0x5555555500000001},
        {0xffffffffffffffff, 0xffffffff00000000},
        {0x1234567800000000, 0xabcdef01ffffffff},
        {0xfedcba9880000000, 0x0102030480000000},
    };
    for (size_t j=0; j<sizeof wide/sizeof wide[0]; ++j)
        if (!probe(code, wide[j][0], wide[j][1], 0)) fail("wide forward mismatch");
    printf("PASS loaded bytes and all 4 instruction boundaries: %u byte pairs + 4 wide cases\n", n);
    return 0;
}
