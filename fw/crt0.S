.section .text.init
.globl _start

_start:
    la sp, _stack_top      

    la t0, _bss_start       
    la t1, _bss_end         
zero_loop:
    bge t0, t1, done        
    sw zero, 0(t0)          
    addi t0, t0, 4          
    j zero_loop
done:

    jal main                

    j .                     