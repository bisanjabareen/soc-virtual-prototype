MEMORY
{
  RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 4096
}

SECTIONS
{
  . = ORIGIN(RAM);

  .text   : { *(.text*) }
  .rodata : { *(.rodata*) }
  .data   : { *(.data*) }
  _bss_start = .;
  .bss    : { *(.bss*) *(COMMON)  }
  _bss_end = .;

  _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}