.include "../lib/linux.s"
.include "record-def.s"

#PURPOSE:	This programs finds the record with the largest
#		age in the input file and returns the age

#INPUT:		None

#OUTPUT:	Largest age found in the records

.section .data
  filename: .ascii "test.dat\0"

.section .bss
  .lcomm BUFFER, RECORD_SIZE

.section .text
  .globl _start
  .equ ST_FILEDES, -4
  .equ ST_LARGEST_NO, -8

_start:
  movl %esp, %ebp
  subl $8, %esp

  movl $SYS_OPEN, %eax
  movl $filename, %ebx
  movl $RD_ONLY, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jle exit

  movl %eax, ST_FILEDES(%ebp)
  movl $0, ST_LARGEST_NO(%ebp)

read_loop_start:
  pushl ST_FILEDES(%ebp)
  pushl $BUFFER
  call read_record
  addl $8, %esp

  cmpl $RECORD_SIZE, %eax
  jne exit

  movl BUFFER + RECORD_AGE, %ecx

  cmpl %ecx, ST_LARGEST_NO(%ebp)
  ja read_loop_start
  
  movl %ecx, ST_LARGEST_NO(%ebp)
  jmp read_loop_start

exit:
  movl $SYS_CLOSE, %eax
  movl ST_FILEDES(%ebp), %ebx 
  int $SYS_CALL

  movl ST_LARGEST_NO(%ebp), %ebx
  addl $8, %esp

  movl $SYS_EXIT, %eax
  int $SYS_CALL
