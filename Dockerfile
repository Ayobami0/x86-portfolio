FROM --platform=linux/amd64 ubuntu:24.04 AS frontend

ARG NODE_VERSION=24.14.1
ARG PNPM_VERSION=10.33.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" \
    | tar -xJ -C /usr/local --strip-components=1 \
    && npm install -g "pnpm@${PNPM_VERSION}"

WORKDIR /app/fe

COPY fe/package.json fe/pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY fe/ ./
RUN pnpm build


FROM --platform=linux/amd64 ubuntu:24.04 AS server

RUN apt-get update \
    && apt-get install -y --no-install-recommends nasm binutils \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app/server

COPY server/server.asm ./
RUN nasm -f elf64 server.asm -o server.o \
    && ld server.o -o server


FROM --platform=linux/amd64 ubuntu:24.04

COPY --from=server /app/server/server /usr/local/bin/asm-webserver
COPY --from=frontend /app/fe/dist /srv/www

WORKDIR /srv/www
USER ubuntu
EXPOSE 8080

CMD ["asm-webserver"]
