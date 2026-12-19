.include "../lib/linux.s"

.section .data
newline: .ascii "\n"

.section .text
  .globl write_newline
  .type write_newline, @function
  .equ ST_FILEDES, 8

write_newline:
  pushl %ebp
  movl %esp, %ebp

  movl $SYS_WRITE, %eax
  movl ST_FILEDES(%ebp), %ebx
  movl $newline, %ecx
  movl $1, %edx
  int $SYS_CALL

  movl %ebp, %esp
  popl %ebp
  ret
