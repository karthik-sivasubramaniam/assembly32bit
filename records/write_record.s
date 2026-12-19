.include "../lib/linux.s"
.include "record-def.s"
#PURPOSE:	This function writes a record to
#		the given file descriptor
#INPUT:		The file descriptor and a buffer
#
#OUTPUT:	This function produces a status code

#STACK VARIABLES
  .equ ST_BUFFER, 8
  .equ ST_FILEDES, 12

.section .data

.section .text
  .globl write_record
  .type write_record, @function

write_record:
  push %ebp
  movl %esp, %ebp
  push %ebx

  movl ST_BUFFER(%ebp), %ecx
  movl ST_FILEDES(%ebp), %ebx
  movl $RECORD_SIZE, %edx
  movl $SYS_WRITE, %eax
  int $SYS_CALL

  popl %ebx
  movl %ebp, %esp
  popl %ebp
  ret
