.include "../lib/linux.s"
.include "record-def.s"

.section .data

#Constant data of the records we want to write
#Each text data item is padded to the proper
#length with null (i.e. 0) bytes.

#.rept is used to pad each item. .rept tells
#the assembler to repeat the section between
#.rept and .endr the number of times specified.
#This is used in this program to add extra null
#characters at the end of each field to fill
#it up.
record1:
  .ascii "Fredrick\0"
  .rept 31	#Padding to 40 bytes
    .byte 0
  .endr

  .ascii "Bartlett\0"
  .rept 31
    .byte 0	#Padding to 40 bytes
  .endr

  .ascii "4242 S Prairie\nTulsa, OK 55555\0"
  .rept 209	#Padding to 240 bytes
    .byte 0
  .endr

  .long 45

  .ascii "Male\0"
  .rept 3	#Padding to 8 bytes
    .byte 0
  .endr

record2:
  .ascii "Marilyn\0"
  .rept 32	#Padding to 40 bytes
    .byte 0
  .endr

  .ascii "Taylor\0"
  .rept 33	#Padding to 40 bytes
    .byte 0
  .endr

  .ascii "2224 S Johannan St\nChicago, IL 12345\0"
  .rept 203	#Padding to 240 bytes
    .byte 0
  .endr

  .long 29

  .ascii "Female\0"
  .rept 1
    .byte 0
  .endr

record3:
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
    .byte 0
  .endr

filename: 
  .ascii "test.dat\0"
records:
  .long record1, record2, record3

.section .text
  .globl _start
  .equ ST_FILEDES, -4

_start:
  movl %esp, %ebp
  subl $4, %esp
  movl records, %esi
  movl $record3+RECORD_SIZE, %edi

open_file:
  movl $SYS_OPEN, %eax
  movl $filename, %ebx
  movl $0101, %ecx
  movl $0666, %edx
  int $SYS_CALL

  cmpl $0, %eax
  jbe loop_end

  movl %eax, ST_FILEDES(%ebp)

loop_start:
  cmpl %esi, %edi
  jbe loop_end

  pushl ST_FILEDES(%ebp)
  pushl %esi
  call write_record
  addl $8, %esp

  addl $RECORD_SIZE, %esi
  jmp loop_start

loop_end:
  movl $SYS_CLOSE, %eax
  movl ST_FILEDES(%ebp), %ebx
  int $SYS_CALL

  movl %esi, %ebx
  movl $SYS_EXIT, %eax
  int $SYS_CALL
