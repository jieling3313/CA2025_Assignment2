#include <stdint.h>
#include <stddef.h> // size_t
#include <string.h> // 'memset', 'memcpy', 'strlen'

#define SYS_exit 93
#define SYS_write 64
#define STDOUT 1

static inline long ecall(long n, long a0, long a1, long a2)
{
    long ret;
    __asm__ __volatile__("mv a0, %1\n"
                         "mv a1, %2\n"
                         "mv a2, %3\n"
                         "mv a7, %4\n"
                         "ecall\n"
                         "mv %0, a0"
                         : "=r"(ret)
                         : "r"(a0), "r"(a1), "r"(a2), "r"(n)
                         : "a0", "a1", "a2", "a7");
    return ret;
}

size_t strlen(const char *s) // remove 'static' <- <string.h> global declaration
{
    size_t len = 0;
    while (s[len])
        len++;
    return len;
}

#define printstr(s) ecall(SYS_write, STDOUT, (long) s, (long) strlen(s))

void *memcpy(void *dest, const void *src, size_t n) //remove 'static'
{
    char *d = (char *) dest;
    const char *s = (const char *) src;
    for (size_t i = 0; i < n; i++)
        d[i] = s[i];
    return dest;
}

void *memset(void *s, int c, size_t n) // remove 'static'
{
    unsigned char *p = (unsigned char *) s;
    for (size_t i = 0; i < n; i++)
        p[i] = (unsigned char) c;
    return s;
}

// multiplication and division 
// (since rv32i w/o 'M' extension)
static uint32_t udiv(uint32_t dividend, uint32_t divisor) 
{
    uint32_t quotient = 0;
    uint32_t remainder = 0;
    for (int i = 31; i >= 0; i--) {
        remainder <<= 1;
        remainder |= (dividend >> i) & 1;
        if (remainder >= divisor) {
            remainder -= divisor;
            quotient |= (1 << i);
        }
    }
    return quotient;
}

static uint32_t umod(uint32_t dividend, uint32_t divisor)
{
    uint32_t remainder = 0;
    for (int i = 31; i >= 0; i--) {
        remainder <<= 1;
        remainder |= (dividend >> i) & 1;
        if (remainder >= divisor) {
            remainder -= divisor;
        }
    }
    return remainder;
}

uint32_t __udivsi3(uint32_t dividend, uint32_t divisor)
{
    return udiv(dividend, divisor);
}
uint32_t __umodsi3(uint32_t dividend, uint32_t divisor)
{
    return umod(dividend, divisor);
}

static uint32_t umul(uint32_t a, uint32_t b)
{
    uint32_t res = 0;
    for (int i = 0; i < 32; i++) {
        if ((b >> i) & 1)
            res += (a << i);
    }
    return res;
}
uint32_t __mulsi3(uint32_t a, uint32_t b)
{
    return umul(a, b);
}

// print hex/dec/
static void print_hex(uint32_t v)
{
    char buf[9];
    buf[8] = 0;
    for (int i = 7; i >= 0; i--) {
        uint32_t h = (v >> (i * 4)) & 0xf;
        if (h < 10)
            buf[7 - i] = '0' + h;
        else
            buf[7 - i] = 'A' + h - 10;
    }
    printstr(buf);
}

static void print_dec(uint32_t v)
{
    if (v == 0) {
        printstr("0");
        return;
    }

    char buf[11];
    buf[10] = 0;
    int i = 9;
    while (v > 0) {
        buf[i--] = '0' + umod(v, 10);
        v = udiv(v, 10);
    }
    printstr(&buf[i + 1]);
}

// 'void _exit(int status)' in gcc
void _exit(int status)
{
    ecall(SYS_exit, (long) status, 0, 0);
    while (1);
}

extern uint64_t get_cycles();
extern uint64_t get_instret();

/*
 * Taken from the Sparkle-suite which is a collection of lightweight symmetric
 * cryptographic algorithms currently in the final round of the NIST
 * standardization effort.
 * See https://sparkle-lwc.github.io/
 */
extern void sparkle_asm(unsigned int *state, unsigned int ns);
extern void sparkle_asm_opt(unsigned int *state, unsigned int ns);
#define WORDS 12
#define ROUNDS 7

int main(void)
{
    unsigned int state[WORDS] = {0};

    printstr("\n\n=== Test 0 :Sparkle_asm===\n");

    /* measure cycles */
    uint64_t oldinstret = get_instret();
    uint64_t oldcount = get_cycles();
    sparkle_asm(state, ROUNDS);
    uint64_t cyclecount = get_cycles() - oldcount;
    uint64_t cyclecinstret = get_instret() - oldinstret;
    // printstr & print_dec -> printf 
    printstr("cycle count: ");
    print_dec((unsigned int) cyclecount);
    printstr("\n");
    printstr("instret: ");
    print_dec((unsigned int) cyclecinstret);
    printstr("\n");

    // memset
    memset(state, 0, WORDS * sizeof(uint32_t));

    sparkle_asm(state, ROUNDS);

    // printstr & print_dec -> printf 
    printstr("Sparkle state:\n");
    for (int i = 0; i < WORDS; i += 2) {
        print_hex(state[i]);
        printstr(" ");
        print_hex(state[i + 1]);
        printstr("\n");
    }
    printstr("\n\n=== Test 1 :Sparkle_asm_opt===\n");
    /* measure cycles */
    oldinstret = get_instret();
    oldcount = get_cycles();
    sparkle_asm_opt(state, ROUNDS);
    cyclecount = get_cycles() - oldcount;
    cyclecinstret = get_instret() - oldinstret;
    
    // printstr & print_dec -> printf 
    printstr("cycle count: ");
    print_dec((unsigned int) cyclecount);
    printstr("\n");
    printstr("instret: ");
    print_dec((unsigned int) cyclecinstret);
    printstr("\n");

    // memset
    memset(state, 0, WORDS * sizeof(uint32_t));

    sparkle_asm(state, ROUNDS);

    // printstr & print_dec -> printf 
    printstr("Sparkle state:\n");
    for (int i = 0; i < WORDS; i += 2) {
        print_hex(state[i]);
        printstr(" ");
        print_hex(state[i + 1]);
        printstr("\n");
    }

    return 0;
}
