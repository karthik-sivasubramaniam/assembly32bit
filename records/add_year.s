.include "../lib/linux.s"
.include "record-def.s"

#PURPOSE:	This program reads records from the
#		input file one by one, increments
#		the age field in each record, and
#		write the updated record to the output
#		file

#INPUT:		none	

#OUTPUT:	updated records in the output file

.section .data
  readfile: .ascii "test.dat\0"
  writefile: .ascii "testout.dat\0"
  msg: .ascii "Error reading file.\0"

.section .bss
  .lcomm BUFFER, RECORD_SIZE

.section .text
  .globl _start
  .equ ST_IN_FILEDES, -4
  .equ ST_OUT_FILEDES, -8

_start:
  movl %esp, %ebp
  subl $8, %esp

# Open input file
  movl $SYS_OPEN, %eax
  movl $readfile, %ebx
  movl $RD_ONLY, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jle report_error

  movl %eax, ST_IN_FILEDES(%ebp)

# Open the output file
  movl $SYS_OPEN, %eax
  movl $writefile, %ebx
  movl $0101, %ecx
  movl $0666, %edx
  int $SYS_CALL

  movl %eax, ST_OUT_FILEDES(%ebp)

begin_loop:
  pushl ST_IN_FILEDES(%ebp)
  pushl $BUFFER
  call read_record
  addl $8, %esp

  cmpl $RECORD_SIZE, %eax
  jne end_loop

  movl $BUFFER + RECORD_AGE, %eax
  incl (%eax)

  pushl ST_OUT_FILEDES(%ebp)
  pushl $BUFFER
  call write_record
  addl $8, %esp

  jmp begin_loop

end_loop:
  movl $SYS_CLOSE, %eax
  movl ST_IN_FILEDES(%ebp), %ebx
  int $SYS_CALL

  movl $SYS_CLOSE, %eax
  movl ST_OUT_FILEDES(%ebp), %ebx
  int $SYS_CALL

  addl $8, %esp
  movl $SYS_EXIT, %eax
  movl $0, %ebx
  int $SYS_CALL

report_error:
  movl $SYS_WRITE, %eax
  movl $STDERR, %ebx
  movl $msg, %ecx
  movl $20, %edx
  int $SYS_CALL

  jmp end_loop 
