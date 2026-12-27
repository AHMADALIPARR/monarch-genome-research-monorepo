#include <stdio.h>
extern unsigned xor_roundtrip(unsigned, unsigned);
int main(void) {
  unsigned n = 0;
  for (unsigned x = 0; x < 256; ++x)
    for (unsigned k = 0; k < 256; ++k) {
      if (xor_roundtrip(x,k) != x) return 1;
      ++n;
    }
  printf("PASS: %u byte pairs\n", n);
  return 0;
}
