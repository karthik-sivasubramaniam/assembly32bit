.include "../lib/linux.s"
.include "record-def.s"

.section .data
  filename: .ascii "test.dat\0"

.section .bss
  .lcomm READ_BUFFER, RECORD_SIZE

.section .text
  .globl _start
  .equ ST_IN_DESCRIPTOR, -4
  .equ ST_OUT_DESCRIPTOR, -8

_start:
  movl %esp, %ebp
  subl $8, %esp

  movl $SYS_OPEN, %eax
  movl $filename, %ebx
  movl $RD_ONLY, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jle read_end

  movl %eax, ST_IN_DESCRIPTOR(%ebp)
  movl $STDOUT, ST_OUT_DESCRIPTOR(%ebp)

read_loop_start:
  pushl ST_IN_DESCRIPTOR(%ebp)
  pushl $READ_BUFFER
  call read_record
  addl $8, %esp

  cmpl $RECORD_SIZE, %eax
  jne read_end

  pushl $READ_BUFFER
  call count_chars
  addl $4, %esp

  movl %eax, %edx
  movl $READ_BUFFER + RECORD_FIRSTNAME, %ecx
  movl ST_OUT_DESCRIPTOR(%ebp), %ebx
  movl $SYS_WRITE, %eax
  int $SYS_CALL

  pushl ST_OUT_DESCRIPTOR(%ebp)
  call write_newline
  addl $4, %esp

  jmp read_loop_start

read_end:
  movl $SYS_CLOSE, %eax
  movl ST_IN_DESCRIPTOR(%ebp), %ebx
  int $SYS_CALL

  addl $8, %esp

  movl $SYS_EXIT, %eax
  movl $0, %ebx
  int $SYS_CALL  
