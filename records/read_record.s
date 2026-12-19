.include "../lib/linux.s"
.include "record-def.s"

#PURPOSE:	This function reads a record from the file
#		descriptor
#
#INPUT:		The file descriptor and a buffer
#
#OUTPUT:	This function writes the data to the buffer
#		and returns a status code
#
#STACK VARIABLES
  .equ ST_BUFFER, 8
  .equ ST_FILEDES, 12

.section .data

.section .text
  .globl read_record
  .type read_record, @function

read_record:
  pushl %ebp
  movl %esp, %ebp
  push %ebx
  movl ST_FILEDES(%ebp), %ebx 
  movl ST_BUFFER(%ebp), %ecx

  movl $SYS_READ, %eax
  movl $RECORD_SIZE, %edx
  int $SYS_CALL

  popl %ebx
  movl %ebp, %esp
  popl %ebp
  ret 
