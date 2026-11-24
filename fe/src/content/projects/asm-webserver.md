---
title: asm-webserver
slug: asm-webserver
date: 2026-11-14
description: A tiny HTTP server written from scratch in x86-64 assembly. It serves this site.
tags: [asm, linux, networking]
featured: true
repo: https://github.com/Ayobami0/x86-portfolio
---

An HTTP/1.1 server written in x86-64 NASM with no libc. It talks to the Linux kernel directly through raw syscalls.

## How it works

1. `socket`, `bind` and `listen` on port 8080.
2. `accept` in a loop, then `fork` a child per connection.
3. The child `recv`s the request, checks the request line, `open`s and `fstat`s the file, and writes the response headers and body back with `send`.

```asm
_accept_loop:
    mov rax, SYS_ACCEPT
    mov rdi, rbx
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax
    call _fork
```

## Why

To see how little a web server really needs. (Placeholder: write up what you learned.)

## Next

- Route request paths to files under `dist/`
- `Content-Type` from file extension
- Keep-alive
