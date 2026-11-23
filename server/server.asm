SYS_READ equ 0
SYS_WRITE equ 1
SYS_EXIT equ 60
SYS_SOCKET equ 41
SYS_BIND equ 49
SYS_LISTEN equ 50
SYS_ACCEPT equ 43
SYS_SEND equ 44
SYS_RECV equ 45
SYS_CLOSE equ 3
SYS_OPEN equ 2
SYS_F_STAT equ 5
SYS_FORK equ 57

STDOUT equ 1

AF_INET equ 2
SOCK_STREAM equ 1

BACKLOG equ 10

REQUEST_LENGTH equ 1024

section .text
global _start

%macro exit 0
    ; void exit();
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall
%endmacro

struc STAT
    .st_dev         resq 1
    .st_ino         resq 1
    .st_nlink       resq 1
    .st_mode        resd 1
    .st_uid         resd 1
    .st_gid         resd 1
    .pad0           resb 4
    .st_rdev        resq 1
    .st_size        resq 1
    .st_blksize     resq 1
    .st_blocks      resq 1
    .st_atime       resq 1
    .st_atime_nsec  resq 1
    .st_mtime       resq 1
    .st_mtime_nsec  resq 1
    .st_ctime       resq 1
    .st_ctime_nsec  resq 1
endstruc

_start:
  ; int socket(int domain, int type, int protocol);
  mov rax, SYS_SOCKET
  mov rdi, AF_INET
  mov rsi, SOCK_STREAM
  mov rdx, 0
  syscall

  ; int bind(int sockfd, struct sockaddr *my_addr, int addrlen);
  mov rbx, rax
  mov rax, SYS_BIND
  mov rdi, rbx
  lea rsi, [rel sock_addr_in]
  mov rdx, sock_addr_len
  syscall

  ; int listen(int sockfd, int backlog);
  mov rax, SYS_LISTEN
  mov rdi, rbx
  mov rsi, BACKLOG
  syscall

  call _accept_loop
  exit

_accept_loop:
  ; int accept(int sockfd, struct sockaddr *addr, socklen_t *addrlen)
  mov rax, SYS_ACCEPT
  mov rdi, rbx
  mov rsi, 0
  mov rdx, 0
  syscall
  mov r12, rax
  ;jl _accept_loop
  call _fork
  cmp rax, 0
  je .child

  mov rdi, r12
  call _close
  jmp _accept_loop
.child:
    mov rdi, rbx
    call _close ; close parent socket
    mov rdi, r12
    call _recv
    call _parse_request_line
    lea rdi, [rel html_index]
    call _open ; open html file
    mov rdi, rax
    call _fstat
    lea rsi, [rel res_body_buf]
    mov rdx, [rel stat + STAT.st_size]
    call _read
    call _close
    mov edi, [rel stat + STAT.st_size]
    call _build_resp
    mov rdi, r12
    lea rsi, [rel res_msg_buf]
    mov rdx, rax
    call _send
    call _close
    exit

_send:
    ; int send(int sockfd, const void *msg, int len, int flags)
    mov rax, SYS_SEND
    mov rcx, 0
    mov r8, 0
    mov r9, 0
    syscall

    ret

_recv:
    ; int recvfrom(int sockfd, void *buf, int len, unsigned int flags, struct sockaddr *from, int *fromlen)
    mov rax, SYS_RECV
    lea rsi, [rel req]
    mov  rdx, REQUEST_LENGTH
    xor rcx, rcx
    xor r8, r8
    xor r9, r9
    syscall

    mov [rel req + REQUEST_LENGTH], 0 ; add null termination

    ret

_fork:
    mov rax, SYS_FORK
    syscall
    ret

; parse request line
; only accept get requests to the index for now.
; set rax to be negative with ERR_NO_*
_parse_request_line:
    lea rdi, [rel get_cmp]
    lea rsi, [rel req]
    call _str_cmp
    cmp rax, 0
    ret

_str_cmp:
    mov al, [rdi]
    mov dl, [rsi]
    cmp al, dl
    jne .done

    test al, al
    jz .done

    inc rdi
    inc rsi
    je _str_cmp
.done:
    sub al, dl
    ret

_build_resp:
    mov r9, rdi ; content len

    lea rdi, [rel res_msg_buf]

    lea rsi, [rel resp_start_line]
    mov ecx, resp_head_len
    rep movsb

    ; convert length to string
    mov rax, r9                 ; content len
    mov ecx, 10
    xor r8d, r8d                ; digit count
.push_digit:
    xor edx, edx
    div rcx
    add dl, '0'
    push rdx
    inc r8
    test rax, rax
    jnz .push_digit
.pop_digit:
    pop rax
    stosb
    dec r8
    jnz .pop_digit

    lea rsi, [rel resp_end]
    mov ecx, resp_end_len
    rep movsb

    ; append final body
    lea rsi, [rel res_body_buf]
    mov ecx, r9d
    rep movsb

    lea rax, [rel res_msg_buf]
    sub rdi, rax
    mov rax, rdi
    ret

; Read only open
_open:
    ; int open(const char *pathname, int flags, mode_t mode)
    mov rax, SYS_OPEN
    xor esi, esi
    xor edx, edx
    syscall
    ret

_read:
    ; ssize_t read(int fd, void buf[.count], size_t count);
    mov rax, SYS_READ
    syscall
    ret

_fstat:
    ; int fstat(int fd, struct stat *statbuf);
    mov rax, SYS_F_STAT
    lea rsi, [rel stat]
    syscall
    ret

_close:
    mov rax, SYS_CLOSE
    syscall
    ret

_print:
    push rdi
    call _len_buffer
    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    pop rsi
    syscall
    ret

; Get the length of a null terminated buffer
; string is passsed to the rdi register
; and the length is returned in the
_len_buffer:
    xor eax, eax
.loop:
    cmp byte [rdi + rax], 0 ; in c, this would be represented by p[i], where p is the rdi register and i is rax (index)
    je .done
    inc rax
    jmp .loop
.done:
    ret


section .data
msg db "Hello, world! This is my server in asm", 10, 0
resp_start_line db "HTTP/1.1 200 OK", 13, 10
                db "Content-Type: text/html; charset=utf-8", 13, 10
                db "Content-Length: " ; content length computed during write
resp_head_len     equ $ - resp_start_line

resp_end          db 13, 10, 13, 10
resp_end_len      equ $ - resp_end
get_cmp db "GET ", 0
html_index db "index.html", 0
sock_addr_in:
    dw 2
    dw 0x901f ; 8080, big endian
    db 127, 0, 0, 1
    dq 0
sock_addr_len equ $ - sock_addr_in
rev_buf times 10 db 0

section .bss
req resb REQUEST_LENGTH + 1 ; last byte is null
res_body_buf resb 10240
res_msg_buf resb 10240
stat resb 144
