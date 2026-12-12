
int main(void)
{
    volatile char *uart = (volatile char *)0x10000000;
    int a = 10 + 1;
    *uart = '1';
    *uart = '2';
    int b = a + 3;
    volatile int *mem = (volatile int *)0x80000100;
    *mem = b;
    static const char hex_digits[] = "0123456789ABCDEF";
    volatile unsigned char *bytes = (volatile unsigned char *)mem;

    for (int i = 0; i < sizeof(*mem); ++i)
    {
        unsigned char byte = bytes[i];
        *uart = hex_digits[(byte >> 4) & 0xF];
        *uart = hex_digits[byte & 0xF];
        *uart = ' ';
    }
    return 0;
}