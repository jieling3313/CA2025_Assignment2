#include <stdio.h>
#include <stdint.h>
#include <math.h> 

static uint64_t mul32(uint32_t a, uint32_t b){
    uint64_t r = 0;
    for (int i = 0; i < 32; i++){
        if(b & (1U << i))
            r += (uint64_t)a << i;
    }
    return r;
}
// Lookup Table Initial Estimate
static const uint16_t rsqrt_table[32] = {
    (uint16_t)65536, 46341, 32768, 23170, 16384,  /* 2^0 to 2^4 S*/
    11585,  8192,  5793,  4096,  2896,  /* 2^5 to 2^9 */
     2048,  1448,  1024,   724,   512,  /* 2^10 to 2^14 */
      362,   256,   181,   128,    90,  /* 2^15 to 2^19 */
       64,    45,    32,    23,    16,  /* 2^20 to 2^24 */
       11,     8,     6,     4,     3,  /* 2^25 to 2^29 */
        2,     1                         /* 2^30, 2^31 */
};

// branchlessclz
static inline uint32_t clz(uint32_t x) {
    if (!x) return 32;
    int n = 0;
    if (!(x & 0xFFFF0000)){ n += 16; x <<= 16;}
    if (!(x & 0xFF000000)){ n += 8; x <<= 8;}
    if (!(x & 0xF0000000)){ n += 4; x <<= 4;}
    if (!(x & 0xC0000000)){ n += 2; x <<= 2;}
    if (!(x & 0x80000000)){ n += 1;}
    return n;
}

uint32_t fast_rsqrt(uint32_t x) {

    // Handle edge cases
    if (x == 0) return 0xFFFFFFFF;
    if (x == 1) return 65536;

    uint32_t exp = 31 - clz(x); // MSB position (0-31)
    uint32_t y = rsqrt_table[exp];
    // y = y_base - (y_base - y_next) * fraction
    // fraction = (x - 2^exp) / 2^exp, if x > 2^exp
    if (x > (1u << exp)){
        // if exp = 31, return 0; or y_next = rsqrt_table[exp + 1]
        uint32_t y_next = (exp < 31) ? rsqrt_table[exp + 1] : 0;
        uint32_t delta = y - y_next;
        uint32_t frac = (uint32_t) ((( (uint64_t)x - (1UL << exp)) << 16) >> exp);
        y -= (uint32_t) (mul32(delta, frac) >> 16);
    }

    // Newton-Raphson Iteration 2
    // y_{n+1} = y_n * (3 - x * y_n^2 / 2^16) /2
    // (Q16): y = (y * ((3<<16) - xy2)) >> 17
    // xy2 = (x * y2) >> 16
    // y2 = (y * y)
    for (int iter = 0; iter < 2; iter++){
        uint32_t y2 = (uint32_t)mul32(y, y);
        uint32_t xy2 = (uint32_t)(mul32(x, y2) >> 16);
        y = (uint32_t)(mul32(y, (3u << 16) - xy2) >> 17);
    }
    return y;
}

int main() {
    uint32_t test_values[] = {1, 4, 16, 20, 100, 1024, 65536, 4294967295};
    int num_tests = sizeof(test_values) / sizeof(test_values[0]);

    printf("\n\nTest for fast_rsqrt uses 2^16 scaling \n");
    printf("--------------------------------------------------------------------------\n");
    printf("%-12s | %-10s | %-12s | %-15s | %-7s\n", 
           "Input (x)", "Result (y)", "Float (y/2^16)", "Ideal (1/sqrt(x))", "Error");
    printf("--------------------------------------------------------------------------\n");

    for (int i = 0; i < num_tests; ++i) {
        uint32_t x = test_values[i];
        uint32_t y = fast_rsqrt(x);
        
        // (Q16) to float
        double y_float = (double)y / 65536.0;
        
        // y_Excepted_value
        double ideal_float = 1.0 / sqrt((double)x);
        
        // error(%)
        double error_pct = 100.0 * (y_float - ideal_float) / ideal_float;

        printf("%-12u | %-10u | %-12.8f | %-15.8f | %-7.2f%%\n",
               x, y, y_float, ideal_float, error_pct);
    }

    // C13: x = UINT32_MAX, return y = 1
    uint32_t x_max = 4294967295;
    uint32_t y_max = fast_rsqrt(x_max);
    printf("%-12u | %-10u | %-12.8f | %-15.8f | %-7.2f%%\n",
           x_max, y_max, (double)y_max / 65536.0, 1.0 / sqrt((double)x_max),
           100.0 * (((double)y_max / 65536.0) - (1.0 / sqrt((double)x_max))) / (1.0 / sqrt((double)x_max)));

    return 0;
}