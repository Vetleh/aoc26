FROM golang:1.26-bookworm AS go-toolchain
FROM mcr.microsoft.com/dotnet/sdk:10.0-noble AS dotnet-toolchain
FROM node:24-bookworm-slim AS node-toolchain

FROM rust:1.96-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends binutils-riscv64-linux-gnu python3 qemu-user time \
        libgssapi-krb5-2 libicu72 libssl3 zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=go-toolchain /usr/local/go /usr/local/go
COPY --from=dotnet-toolchain /usr/share/dotnet /usr/share/dotnet
COPY --from=node-toolchain /usr/local/bin/node /usr/local/bin/node
ENV PATH="/usr/local/go/bin:/usr/share/dotnet:${PATH}" GOTOOLCHAIN=local \
    DOTNET_ROOT=/usr/share/dotnet DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
