SYS_READ equ 0
SYS_WRITE equ 1
SYS_EXIT equ 60
SYS_SOCKET equ 41
SYS_BIND equ 49
SYS_LISTEN equ 50
SYS_ACCEPT equ 43
SYS_SEND equ 44
SYS_SENDFILE equ 40
SYS_RECV equ 45
SYS_CLOSE equ 3
SYS_OPEN equ 2
SYS_F_STAT equ 5
SYS_FORK equ 57
SYS_WAIT4 equ 61
SYS_OPENAT2 equ 437

WNOHANG equ 1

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
  cmp rax, 0
  jl _accept_loop
  mov r12, rax
  call _fork
  cmp rax, 0
  je .child

  mov rdi, r12
  call _close
  call _reap_children
  jmp _accept_loop
.child:
    mov rdi, rbx
    call _close
    mov rdi, r12
    call _recv

    call _parse_request_line
    cmp rax, -2
    je .send_405
    cmp rax, 0
    jl .send_400

    lea rdi, [rel path_buf + 1]
    call _open_file
    cmp rax, 0
    jl .send_404
    mov r13, rax

    mov rdi, r13
    call _fstat
    mov eax, [rel stat + STAT.st_mode]
    and eax, 0xF000 ; bit masking, zero unused bits
    cmp eax, 0x4000
    jne .read_file

    mov rdi, r13
    call _close ;close the dir fd
    lea rdi, [rel path_buf]
    call _len_buffer
    lea rdi, [rel path_buf]
    add rdi, rax
    lea rsi, [rel dir_index_path]
    mov ecx, 12
    rep movsb ;append index.html to dirpath

    lea rdi, [rel path_buf + 1]
    call _open_file
    cmp rax, 0
    jl .send_404
    mov r13, rax
    mov rdi, r13
    call _fstat

.read_file:
    lea rdi, [rel path_buf]
    call _content_type
    mov rdi, [rel stat + STAT.st_size]
    call _build_resp
    mov rdi, r12
    lea rsi, [rel res_msg_buf]
    mov rdx, rax
    call _send ; send the headers first. connection is kept open till remainin bytes are sent

    mov r14, [rel stat + STAT.st_size]   ; bytes left to send
.send_body:
    cmp r14, 0
    je .body_done

    mov rdi, r12
    mov rsi, r13
    xor rdx, rdx
    mov r10, r14
    call _sendfile
    cmp rax, 0
    jle .body_done

    sub r14, rax
    jmp .send_body

.body_done:
    mov rdi, r13
    call _close
    jmp .close_client

.send_400:
    lea rsi, [rel resp_400]
    mov rdx, resp_400_len
    jmp .send_error
.send_404:
    lea rsi, [rel resp_404]
    mov rdx, resp_404_len
    jmp .send_error
.send_405:
    lea rsi, [rel resp_405]
    mov rdx, resp_405_len
.send_error:
    mov rdi, r12
    call _send
.close_client:
    mov rdi, r12
    call _close
    exit

_send:
    ; int send(int sockfd, const void *msg, int len, int flags)
    mov rax, SYS_SEND
    xor r10, r10
    xor r8, r8
    xor r9, r9
    syscall

    ret

_sendfile:
    ; ssize_t sendfile(int out_fd, int in_fd, off_t *offset, size_t count);
    mov rax, SYS_SENDFILE
    syscall
    ret

_recv:
    ; int recvfrom(int sockfd, void *buf, int len, unsigned int flags, struct sockaddr *from, int *fromlen)
    mov rax, SYS_RECV
    lea rsi, [rel req]
    mov  rdx, REQUEST_LENGTH
    xor r10, r10
    xor r8, r8
    xor r9, r9
    syscall

    mov byte [rel req + REQUEST_LENGTH], 0 ; add null termination

    ret

_fork:
    mov rax, SYS_FORK
    syscall
    ret

_reap_children:
    ; pid_t wait4(pid_t pid, int *status, int options, struct rusage *ru)
    mov rax, SYS_WAIT4
    mov rdi, -1
    xor rsi, rsi
    mov rdx, WNOHANG
    xor r10, r10
    syscall
    cmp rax, 0
    jg _reap_children ; keep reaping defunct children till all are reaped
    ret

; parse request line
; only accept get requests to the index for now.
; set rax to be negative with ERR_NO_*
_parse_request_line:
    lea rdi, [rel get_cmp]
    lea rsi, [rel req]
    call _starts_with
    cmp rax, 0
    jne .not_get
    call _path_handler
    ret
.not_get:
    mov rax, -2
    ret

_str_cmp:
    xor eax, eax
    xor edx, edx
    mov al, [rdi]
    mov dl, [rsi]
    cmp al, dl
    jne .done

    test al, al
    jz .done

    inc rdi
    inc rsi
    jmp _str_cmp
.done:
    sub al, dl
    ret

_starts_with:
    xor eax, eax
    mov al, [rdi]
    test al, al
    jz .match
    cmp al, [rsi]
    jne .mismatch
    inc rdi
    inc rsi
    jmp _starts_with
.match:
    xor eax, eax
    ret
.mismatch:
    mov eax, 1
    ret

; handles request routing.
; if the route isnt on the allowed list it is blocked or the path isn found
;
_path_handler:
    lea rdi, [rel req + 4]
    call _extract_path
    cmp rax, 0
    jl .bad_path

    lea rdi, [rel path_buf]
    add rdi, rax ; rdi now points to the laet byte
    cmp byte [rdi - 1], '/'
    jne .done

    lea rsi, [rel index_path]
    mov ecx, 11
    rep movsb
.done:
    xor eax, eax
    ret
.bad_path:
    mov rax, -1
    ret

_extract_path:
    lea     rsi, [rel path_buf]
    xor     rcx, rcx
.copy:
    mov     al, [rdi + rcx]
    cmp     al, ' '
    je      .done
    cmp     al, '?'
    je      .done
    cmp     al, 0
    je      .bad_request
    cmp     al, 13
    je      .bad_request
    cmp     rcx, 255
    jae     .bad_request
    mov     [rsi + rcx], al
    inc     rcx
    jmp     .copy
.done:
    mov     byte [rsi + rcx], 0
    cmp     byte [rsi], '/'
    jne     .bad_request
    mov     rax, rcx
    ret
.bad_request:
    mov     rax, -1
    ret

_build_resp:
    mov r9, rdi ; content length
    mov r10, rsi ; content-type header
    mov r11, rdx ; content-type header length

    lea rdi, [rel res_msg_buf]

    lea rsi, [rel resp_status]
    mov ecx, resp_status_len
    rep movsb ; copy status line

    mov rsi, r10
    mov rcx, r11
    rep movsb ; copy content type

    lea rsi, [rel resp_len_label]
    mov ecx, resp_len_label_len
    rep movsb

    mov rax, r9 ; content length. This is what we intend to convert to string
    mov ecx, 10 ; divisor
    xor r8d, r8d ; digit counter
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

    lea rax, [rel res_msg_buf]
    sub rdi, rax
    mov rax, rdi
    ret

_content_type:
    xor rcx, rcx
.find_dot:
    mov al, [rdi]
    test al, al
    jz .compare
    cmp al, '/'
    jne .check_dot
    xor rcx, rcx
.check_dot:
    cmp al, '.'
    jne .next_char
    mov rcx, rdi
.next_char:
    inc rdi
    jmp .find_dot
.compare:
    cmp rcx, 0
    je .bin; when the extension is unknown

    mov rdi, rcx
    lea rsi, [rel ext_html]
    call _str_cmp
    test al, al
    jz .html

    mov rdi, rcx
    lea rsi, [rel ext_xml]
    call _str_cmp
    test al, al
    jz .xml

    mov rdi, rcx
    lea rsi, [rel ext_svg]
    call _str_cmp
    test al, al
    jz .svg

    mov rdi, rcx
    lea rsi, [rel ext_ico]
    call _str_cmp
    test al, al
    jz .ico

    mov rdi, rcx
    lea rsi, [rel ext_woff2]
    call _str_cmp
    test al, al
    jz .woff2

    mov rdi, rcx
    lea rsi, [rel ext_ttf]
    call _str_cmp
    test al, al
    jz .ttf

.bin:
    lea rsi, [rel ct_bin]
    mov rdx, ct_bin_len
    ret
.html:
    lea rsi, [rel ct_html]
    mov rdx, ct_html_len
    ret
.xml:
    lea rsi, [rel ct_xml]
    mov rdx, ct_xml_len
    ret
.svg:
    lea rsi, [rel ct_svg]
    mov rdx, ct_svg_len
    ret
.ico:
    lea rsi, [rel ct_ico]
    mov rdx, ct_ico_len
    ret
.woff2:
    lea rsi, [rel ct_woff2]
    mov rdx, ct_woff2_len
    ret
.ttf:
    lea rsi, [rel ct_ttf]
    mov rdx, ct_ttf_len
    ret

; Read only open
_open_file:
    ; long syscall(SYS_openat2, int dirfd, const char *path, struct open_how *how, size_t size)
    mov rsi, rdi
    mov rdi, -100
    lea rdx, [rel open_how]
    mov r10, open_how_len
    mov rax, SYS_OPENAT2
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
resp_status db "HTTP/1.1 200 OK", 13, 10
resp_status_len equ $ - resp_status

resp_len_label db "Content-Length: "
resp_len_label_len equ $ - resp_len_label

ct_html db "Content-Type: text/html; charset=utf-8", 13, 10
ct_html_len equ $ - ct_html
ct_xml db "Content-Type: application/xml; charset=utf-8", 13, 10
ct_xml_len equ $ - ct_xml
ct_svg db "Content-Type: image/svg+xml", 13, 10
ct_svg_len equ $ - ct_svg
ct_ico db "Content-Type: image/x-icon", 13, 10
ct_ico_len equ $ - ct_ico
ct_woff2 db "Content-Type: font/woff2", 13, 10
ct_woff2_len equ $ - ct_woff2
ct_ttf db "Content-Type: font/ttf", 13, 10
ct_ttf_len equ $ - ct_ttf
ct_bin db "Content-Type: application/octet-stream", 13, 10
ct_bin_len equ $ - ct_bin

ext_html db ".html", 0
ext_xml db ".xml", 0
ext_svg db ".svg", 0
ext_ico db ".ico", 0
ext_woff2 db ".woff2", 0
ext_ttf db ".ttf", 0
resp_end          db 13, 10, 13, 10
resp_end_len      equ $ - resp_end
get_cmp db "GET ", 0
html_index db "index.html", 0
sock_addr_in:
    dw 2
    dw 0x901f ; 8080, big endian
    db 0, 0, 0, 0
    dq 0
sock_addr_len equ $ - sock_addr_in
rev_buf times 10 db 0
path_buf times 1024 db 0
single_index_path db "/", 0
index_path db "index.html", 0
resp_400 db "HTTP/1.1 400 Bad Request", 13, 10
         db "Content-Length: 0", 13, 10
         db "Connection: close", 13, 10, 13, 10
resp_400_len equ $ - resp_400

resp_404 db "HTTP/1.1 404 Not Found", 13, 10
         db "Content-Length: 0", 13, 10
         db "Connection: close", 13, 10, 13, 10
resp_404_len equ $ - resp_404

resp_405 db "HTTP/1.1 405 Method Not Allowed", 13, 10
         db "Allow: GET", 13, 10
         db "Content-Length: 0", 13, 10
         db "Connection: close", 13, 10, 13, 10
resp_405_len equ $ - resp_405
open_how:
    dq 0
    dq 0
    dq 0x0C
open_how_len equ $ - open_how

dir_index_path db "/index.html", 0

section .bss
req resb REQUEST_LENGTH + 1 ; last byte is null
res_msg_buf resb 10240
stat resb 144
