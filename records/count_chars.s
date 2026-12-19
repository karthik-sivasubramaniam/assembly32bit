#PURPOSE:	Count the characters until a null byte is reached
#
#INPUT:		The address of the character string
#
#OUTPUT:	Returns the count in EAX
#
#PROCESS:
#	Registers used:
#		%ecx - tracks character count
#		%al - holds the current character
#		%edx - holds the current character address

.section .text
  .type count_chars, @function
  .globl count_chars

count_chars:
  pushl %ebp
  movl %esp, %ebp
  movl 8(%ebp), %edx
  movl $0, %ecx

count_char_loop_start:
  movb (%edx), %al
  cmpb $0, %al
  je count_char_loop_end

  incl %edx
  incl %ecx
  jmp count_char_loop_start

count_char_loop_end:
  movl %ecx, %eax
  movl %ebp, %esp
  popl %ebp
  ret
