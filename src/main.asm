default rel
%include "constants.inc"

section .rodata
  jump_table:
    %assign i 0
    %rep 256
        %if i == '+'
            dq do_inc
        %elif i == '-'
            dq do_dec
        %elif i == '>'
            dq do_next
        %elif i == '<'
            dq do_prev
        %elif i == '.'
            dq do_output
        %elif i == ','
            dq do_input
        %elif i == '['
            dq do_loop_start
        %elif i == ']'
            dq do_loop_end
        %else
            dq skip_char
        %endif
        %assign i i+1
    %endrep

section .bss
  stat_buf resb STAT_SIZE

section .text
  global _start, read_byte, exit

  extern open_err, read_err, interpreter_err, missing_arg_err
  extern do_inc, do_dec, do_next, do_prev, do_output, do_input, do_loop_start, do_loop_end, skip_char

_start:
  ; [rsp] has argc, it should be 2
  mov rcx, [rsp]
  cmp rcx, 2
  jl  missing_arg_err ; error if less than 2 arguments were provided
  ; [rsp + 16] has argv[1] (the pointer to the filename)
  mov rdi, [rsp + 16] ; rdi has pointer to filename

  ; open file and retrieve file descriptor
  mov rax, SYS_OPEN
  mov rsi, O_RDONLY
  syscall
  ; exit on error
  cmp rax, 0
  jl open_err
  ; move file descriptor to r15
  mov r15, rax

  ; get file size using fstat
  mov rax, SYS_FSTAT
  mov rdi, r15
  lea rsi, [stat_buf]
  syscall
  ; exit on error
  cmp rax, 0
  jl read_err

  mov r14, [stat_buf + ST_SIZE_OFF] ; size of program file
  test r14, r14
  jz empty_file ; file is empty

  ; move file contents into memory
  mov rax, SYS_MMAP
  xor rdi, rdi ; let kernel choose addr
  mov rsi, r14
  mov rdx, PROT_READ
  mov r10, MAP_PRIVATE
  mov r8, r15
  xor r9, r9
  syscall
  ; exit on error
  cmp rax, -4095
  ja read_err

  mov rdi, r15 ; rdi has file fd
  mov r15, rax ; start of file addr
  add r14, r15 ; eof addr

  ; close file fd
  mov rax, SYS_CLOSE
  syscall

  xor r12, r12 ; data pointer
  xor r13, r13 ; current loop depth

  ; read 1 byte (char) of file
read_byte:
  cmp r15, r14
  jge exit

  movzx rbx, byte [r15] ; read byte from r15 into rbx
  inc r15
  jmp [jump_table + rbx * 8] ; jump to corresponding routine

empty_file:
  ; close file fd
  mov rax, SYS_CLOSE
  mov rdi, r15
  syscall

exit:
  test r13, r13
  jnz interpreter_err

  ; exit with code 0
  mov rax, SYS_EXIT
  xor rdi, rdi
  syscall


