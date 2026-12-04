FROM golang:1.26-bookworm AS go-toolchain

FROM rust:1.96-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends binutils-riscv64-linux-gnu qemu-user time \
    && rm -rf /var/lib/apt/lists/*

COPY --from=go-toolchain /usr/local/go /usr/local/go
ENV PATH="/usr/local/go/bin:${PATH}" GOTOOLCHAIN=local
