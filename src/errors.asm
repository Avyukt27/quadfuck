default rel
%include "constants.inc"

section .rodata
  OPEN_ERR db "Error in opening file", 10, 0
  OPEN_ERR_LEN equ $ - OPEN_ERR
  READ_ERR db "Error in reading file", 10, 0
  READ_ERR_LEN equ $ - READ_ERR
  INT_ERR db "Error in program execution", 10, 0
  INT_ERR_LEN equ $ - INT_ERR
  MISSING_ARG_ERR db "Did not receive enough arguments", 10, 0
  MISSING_ARG_ERR_LEN equ $ - MISSING_ARG_ERR

section .text
  global open_err, read_err, interpreter_err, missing_arg_err

open_err:
  neg rax ; turn negative error into a positive exit code
  mov r8, rax ; store exit code in r8

  ; write error message
  mov rax, SYS_WRITE
  mov rdi, FD_STDERR
  lea rsi, [OPEN_ERR]
  mov rdx, OPEN_ERR_LEN
  syscall

  ; exit with exit code
  mov rax, SYS_EXIT
  mov rdi, r8
  syscall

read_err:
  neg rax ; turn negative error into a positive exit code
  mov r8, rax ; store exit code in r8

  ; write error message
  mov rax, SYS_WRITE
  mov rdi, FD_STDERR
  lea rsi, [READ_ERR]
  mov rdx, READ_ERR_LEN
  syscall

  ; close file fd
  mov rax, SYS_CLOSE
  mov rdi, r15
  syscall

  ; exit with exit code
  mov rax, SYS_EXIT
  mov rdi, r8
  syscall

interpreter_err:
  ; write error message
  mov rax, SYS_WRITE
  mov rdi, FD_STDERR
  lea rsi, [INT_ERR]
  mov rdx, INT_ERR_LEN
  syscall

  ; close file fd
  mov rax, SYS_CLOSE
  mov rdi, r15
  syscall

  ; exit with exit code
  mov rax, SYS_EXIT
  mov rdi, 1
  syscall

missing_arg_err:
  ; write error message
  mov rax, SYS_WRITE
  mov rdi, FD_STDERR
  lea rsi, [MISSING_ARG_ERR]
  mov rdx, MISSING_ARG_ERR_LEN
  syscall

  ; exit with exit code
  mov rax, SYS_EXIT
  mov rdi, 1
  syscall
