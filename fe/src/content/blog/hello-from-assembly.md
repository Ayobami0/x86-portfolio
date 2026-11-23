---
title: Serving HTML from raw syscalls
slug: hello-from-assembly
date: 2026-11-16
description: Notes from writing an HTTP server in x86-64 assembly with no libc.
tags: [asm, linux]
---

PLACEHOLDER post. This is where the write-up of the assembly server goes.

## The smallest possible response

An HTTP response is just bytes on a socket. Here's the shape of the one this server sends:

```asm
resp_start_line db "HTTP/1.1 200 OK", 13, 10
                db "Content-Type: text/html; charset=utf-8", 13, 10
                db "Content-Length: "
resp_head_len   equ $ - resp_start_line
```

Before writing the body, the server converts the file size to ASCII digits with repeated `div` by 10.

> Every abstraction you skip is one you have to write yourself.

## What's next

Routing by path, so `/blog` serves `blog/index.html` instead of always returning the index.
