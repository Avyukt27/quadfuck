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
  mov qword [loop_start_idxs + r13 * 8], r15 ; push onto loop stack
  inc r13 ; increase depth
  jmp read_byte
.skip_loop_body:
  mov r11, 1 ; r14 will track local bracket nesting depth for this skip
.scan_forward:
  cmp r15, r14 ; reached eof before resolving []
  jge interpreter_err

  mov al, byte [r15]
  inc r15

  cmp al, '[' ; nested open loop
  je .nest_open
  cmp al, ']'  ; loop end
  je .nest_close
  jmp .scan_forward
.nest_open:
  inc r11
  jmp .scan_forward
.nest_close:
  dec r11
  jnz .scan_forward
  ; loop is FINALLY over
  jmp read_byte

do_loop_end:
  cmp byte [data + r12], 0
  je .exit_loop ; if current cell is 0, end loop

  ; jump back to the instruction AFTER the [
  cmp r13, 0
  jle interpreter_err ; not in a loop check

  mov r15, [loop_start_idxs + (r13 - 1) * 8]
  jmp read_byte

.exit_loop:
  dec r13 ; Safely discard the index from the tracking stack
  jmp read_byte

skip_char:
  jmp read_byte
