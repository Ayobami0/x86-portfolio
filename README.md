```bash
cd server && nasm -f elf64 -g -F dwarf server.asm -o server.o && ld server.o -o server && ./server
```

```bash
docker build -t asm-webserver .
docker run --rm -p 8080:8080 asm-webserver
```
