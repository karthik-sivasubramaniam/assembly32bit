.include "../lib/linux.s"
.include "record-def.s"

.section .data
  arg_error: .asciz "Usage: ./lseek_records filename\n"
  

.section .bss
  .lcomm BUFFER, 1

.section .text
  .equ ST_FILEDES, -4
  .equ ST_OUT_FILEDES, -8
  .equ ST_ARGC, 0
  .equ ST_ARGV0, 4
  .equ ST_ARGV1, 8
  .globl _start

_start:
  movl %esp, %ebp
  subl $4, %esp
  cmpl $2, ST_ARGC(%ebp)
  jne report_arg_error

  movl $0, %edi		# Holds the record offset value

# Open the read file
  movl $SYS_OPEN, %eax
  movl ST_ARGV1(%ebp), %ebx
  movl $2, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jle report_file_error

  movl %eax, ST_FILEDES(%ebp)

age_loop_start:

# Set the offset
  movl $SYS_LSEEK, %eax
  movl ST_FILEDES(%ebp), %ebx
  movl %edi, %ecx
  addl $RECORD_AGE, %ecx
  movl $SEEK_DATA, %edx
  int $SYS_CALL

  testl %eax, %eax
  js exit

  movl %eax, %esi

# Read the byte  
  movl $SYS_READ, %eax
  movl ST_FILEDES(%ebp), %ebx
  movl $BUFFER, %ecx
  movl $1, %edx
  int $SYS_CALL

  incl BUFFER		# Increment age by one

# Retrace the offset
  movl $SYS_LSEEK, %eax
  movl ST_FILEDES(%ebp), %ebx
  movl $-1, %ecx
  movl $SEEK_CUR, %edx 
  int $SYS_CALL

# Write the byte
  movl $SYS_WRITE, %eax
  movl ST_FILEDES(%ebp), %ebx
  movl $BUFFER, %ecx
  movl $1, %edx
  int $SYS_CALL

  addl $RECORD_SIZE, %edi
  jmp age_loop_start

exit:
  movl $SYS_CLOSE, %eax
  movl ST_FILEDES(%ebp), %ebx
  int $SYS_CALL
  
  addl $4, %esp

  movl $SYS_EXIT, %eax
  movl %esi, %ebx
  int $SYS_CALL

report_arg_error:
  movl $SYS_WRITE, %eax
  movl $STDERR, %ebx
  movl $arg_error, %ecx
  movl $20, %edx
  int $SYS_CALL

  jmp exit

report_file_error:
  jmp exit
