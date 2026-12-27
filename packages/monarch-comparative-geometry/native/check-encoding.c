#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>

static bool determinant_word(int32_t scale, uint16_t *out) {
    if (scale < -5 || scale > 5) return false;
    int32_t s = scale * scale;       /* 0 .. 25 after the range check */
    int32_t magnitude = s * s * s;   /* 0 .. 15625; no signed overflow */
    *out = (uint16_t)(-magnitude);   /* C unsigned conversion modulo 65536 */
    return true;
}

static int32_t decode16(uint16_t word) {
    return word < UINT16_C(0x8000) ? (int32_t)word : (int32_t)word - INT32_C(65536);
}

int main(void) {
    static const uint16_t expected[] = {0x0000,0xffff,0xffc0,0xfd27,0xf000,0xc2f7};
    static const int32_t exact[] = {0,-1,-64,-729,-4096,-15625};
    unsigned accepted = 0, rejected = 0;
    for (int32_t b = INT16_MIN; b <= INT16_MAX; ++b) {
        uint16_t word = UINT16_C(0x55aa);
        bool ok = determinant_word(b, &word);
        if (!ok) {
            if ((-5 <= b && b <= 5) || word != UINT16_C(0x55aa)) return 1;
            ++rejected;
            continue;
        }
        if (b < -5 || b > 5) return 1;
        unsigned k = (unsigned)(b < 0 ? -b : b);
        if (word != expected[k] || decode16(word) != exact[k] ||
            (k != 0 && decode16(word) >= 0)) return 1;
        ++accepted;
    }
    uint16_t sentinel = UINT16_C(0x55aa);
    if (determinant_word(INT32_MIN, &sentinel) || determinant_word(INT32_MAX, &sentinel) ||
        sentinel != UINT16_C(0x55aa)) return 1;
    const int32_t control = -(6 * 6 * 6 * 6 * 6 * 6);
    const uint16_t truncated = (uint16_t)control;  /* deliberate negative control */
    if (control != -46656 || truncated != UINT16_C(0x49c0) ||
        decode16(truncated) != 18880 || determinant_word(6, &sentinel) ||
        sentinel != UINT16_C(0x55aa) || accepted != 11 || rejected != 65525) return 1;
    printf("PASS: %u exact, %u rejected across signed 16-bit scales\n", accepted, rejected);
    printf("B=6: exact=%" PRId32 ", truncated=0x%04" PRIX16 ", decoded=%" PRId32
           "; checked encoder rejects\n", control, truncated, decode16(truncated));
    return 0;
}
