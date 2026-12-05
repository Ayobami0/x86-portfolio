# x86-portfolio

My personal site, served by a web server I'm writing in x86-64 assembly while learning it.

Live at https://x86-portfolio.azurewebsites.net

The server is a single NASM file with no libc, just Linux syscalls. The site is built with Astro and has no client-side JavaScript bundles.

## Run it

```bash
docker build -t x86-portfolio .
docker run --rm -p 8080:8080 x86-portfolio
```

Then open http://localhost:8080.

On Linux you can also run it without Docker. Build the site, assemble the server, and start it from inside `fe/dist`:

```bash
cd fe && pnpm install && pnpm build && cd ..
cd server && nasm -f elf64 server.asm -o server.o && ld server.o -o server && cd ..
cd fe/dist && ../../server/server
```

To work on the site only, run `pnpm dev` in `fe/`.

## Layout

```
server/server.asm     the web server
fe/                   the Astro site
fe/src/content/       blog posts and projects (Markdown)
fe/src/data/resume.ts resume
```

## What the server can do

- Serve GET requests for static files, with the right `Content-Type`
- Map `/blog` and `/blog/` to `blog/index.html`
- Refuse paths outside the site folder
- Send 400, 404 and 405 responses

It doesn't support HEAD requests, keep-alive or timeouts yet.

## License

[MIT](LICENSE)
