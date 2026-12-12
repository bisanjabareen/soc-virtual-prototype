
int main(void) {
    volatile char *uart = (volatile char *)0x10000000;
    int a = 10 + 1;
    *uart = '1';
    *uart = '2';
    int b = a + 1;
    return 0;
}