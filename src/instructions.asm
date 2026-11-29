default rel
%include "constants.inc"

section .bss
  data resb DATA_SIZE
  loop_start_idxs resq 255

section .text
  global do_inc, do_dec, do_next, do_prev, do_output, do_input, do_loop_start, do_loop_end, skip_char
  extern read_byte, exit, interpreter_err

do_inc:
  inc byte [data + r12]
  jmp read_byte

do_dec:
  dec byte [data + r12]
  jmp read_byte

do_next:
  inc r12
  and r12, DATA_SIZE - 1
  jmp read_byte

do_prev:
  dec r12
  and r12, DATA_SIZE - 1
  jmp read_byte

do_output:
  mov rax, SYS_WRITE
  mov rdi, FD_STDOUT
  lea rsi, [data + r12]
  mov rdx, 1
  syscall
  jmp read_byte

do_input:
  mov rax, SYS_READ
  mov rdi, FD_STDIN
  lea rsi, [data + r12]
  mov rdx, 1
  syscall
  jmp read_byte

do_loop_start:
  cmp byte [data + r12], 0
  je .skip_loop_body ; if current cell is 0, skip to end of loop

  ; save the address after [ as loop start point
  mov rax, SYS_LSEEK
  mov rdi, r15 ; file fd
  xor rsi, rsi ; offset 0
  mov rdx, SEEK_CUR ; get current position
  syscall

  mov qword [loop_start_idxs + r13 * 8], rax ; push onto loop stack
  inc r13 ; increase depth
  jmp read_byte
.skip_loop_body:
  mov r14, 1 ; r14 will track local bracket nesting depth for this skip
.scan_forward:
  ; read byte from the file stream into a byte on stack
  push qword 0 ; allocate space on stack for 1 character
  mov rax, SYS_READ
  mov rdi, r15
  mov rsi, rsp ; buffer is the stack pointer
  mov rdx, 1
  syscall
  
  cmp rax, 0 ; EOF reached without finding matching ]
  jle interpreter_err 

  pop rax ; al now contains the character read
  
  cmp al, '[' ; nested open loop
  je .nest_open
  cmp al, ']'  ; loop end
  je .nest_close
  jmp .scan_forward
.nest_open:
  inc r14
  jmp .scan_forward
.nest_close:
  dec r14
  cmp r14, 0
  jg .scan_forward ; if r14 > 0, we are inside nested loops
  
  ; loop is FINALLY over
  jmp read_byte

do_loop_end:
  cmp byte [data + r12], 0
  je .exit_loop ; if current cell is 0, end loop

  ; jump back to the instruction AFTER the [
  cmp r13, 0
  jle interpreter_err ; not in a loop check

  mov rax, SYS_LSEEK
  mov rdi, r15
  mov rsi, qword [loop_start_idxs + (r13 - 1) * 8] ; Peek at the top item without changing r13 yet
  mov rdx, SEEK_START
  syscall

  jmp read_byte

.exit_loop:
  ; pop loop start location from stack because this loop is done
  cmp r13, 0
  jle interpreter_err
  dec r13 ; Safely discard the index from the tracking stack
  jmp read_byte

skip_char:
  jmp read_byte
