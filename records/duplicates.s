.include "../lib/linux.s"
.include "record-def.s"

#PURPOSE:	This program writes 30 identical records
#		to a file

#INPUT:		none

#OUTPUT:	File with 30 identical records

.section .data
  filename: .ascii "duplicates.dat\0"
  
  record:
  .ascii "Derrick\0"
  .rept 32	#Padding to 40 bytes
    .byte 0
  .endr

  .ascii "McIntire\0"
  .rept 31	#Padding to 40 bytes
    .byte 0
  .endr

  .ascii "500 W Oakland\nSan Diego, CA 54321\0"
  .rept 206	#Padding to 240 bytes
    .byte 0
  .endr

  .long 36

  .ascii "Male\0"
  .rept 3
    .byte 0	#Padding to 8 bytes
  .endr

.section .bss
  .lcomm BUFFER, RECORD_SIZE

.section .text
  .globl _start
  .equ ST_FILEDES, -4

_start:
  movl %esp, %ebp
  subl $4, %esp

  movl $SYS_OPEN, %eax
  movl $filename, %ebx
  movl $0101, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jle exit

  movl %eax, ST_FILEDES(%ebp)
  movl $0, %edi

write_loop_start:
  cmpl $2, %edi
  je exit
  
  pushl ST_FILEDES(%ebp)
  pushl $record
  call write_record
  addl $8, %esp

  incl %edi

  cmpl $RECORD_SIZE, %eax
  je write_loop_start

exit:
  movl $SYS_CLOSE, %eax
  movl ST_FILEDES(%ebp), %ebx
  int $SYS_CALL

  movl $SYS_EXIT, %eax
  movl $0, %ebx
  int $SYS_CALL
