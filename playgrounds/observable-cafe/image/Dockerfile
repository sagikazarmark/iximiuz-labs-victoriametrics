FROM ubuntu:24.04 AS builder

ARG TARGETARCH
ARG DIOXUS_CLI_VERSION
ARG OBSERVABLE_CAFE_VERSION
ARG RUST_VERSION

ENV RUSTUP_HOME=/usr/local/rustup
ENV CARGO_HOME=/usr/local/cargo
ENV PATH=/usr/local/cargo/bin:$PATH

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates curl libssl-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

RUN curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs \
    | sh -s -- -y --no-modify-path --profile minimal --default-toolchain "$RUST_VERSION"

RUN set -eux; \
    case "$TARGETARCH" in \
        amd64) dioxus_arch=x86_64 ;; \
        arm64) dioxus_arch=aarch64 ;; \
        *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    archive="dx-${dioxus_arch}-unknown-linux-gnu.tar.gz"; \
    release="https://github.com/DioxusLabs/dioxus/releases/download/${DIOXUS_CLI_VERSION}"; \
    curl -fsSLO "${release}/${archive}"; \
    curl -fsSLO "${release}/dx-${dioxus_arch}-unknown-linux-gnu.sha256"; \
    sha256sum --ignore-missing --check "dx-${dioxus_arch}-unknown-linux-gnu.sha256"; \
    tar -xzf "$archive" -C /usr/local/bin dx; \
    rm "$archive" "dx-${dioxus_arch}-unknown-linux-gnu.sha256"; \
    rustup target add wasm32-unknown-unknown

WORKDIR /src

RUN set -eux; \
    release="https://github.com/sagikazarmark/observable-cafe/releases/download/${OBSERVABLE_CAFE_VERSION}"; \
    curl -fsSLO "${release}/source.tar.gz"; \
    curl -fsSLO "${release}/source.tar.gz.sha256"; \
    sha256sum --check source.tar.gz.sha256; \
    tar -xzf source.tar.gz --strip-components=1; \
    rm source.tar.gz source.tar.gz.sha256

RUN dx bundle --web --release --debug-symbols=false


FROM root

ARG OBSERVABLE_CAFE_VERSION

USER root
ENV HOME=/root

COPY --from=builder /src/target/dx/observable-cafe/release/web/server /usr/local/lib/observable-cafe/observable-cafe
COPY --from=builder /src/target/dx/observable-cafe/release/web/public /usr/local/lib/observable-cafe/public
COPY _rootfs/ /

RUN adduser --system --group --disabled-login --disabled-password --home /var/lib/observable-cafe observable-cafe \
    && ln -s /usr/local/lib/observable-cafe/observable-cafe /usr/local/bin/observable-cafe \
    && systemctl enable observable-cafe

ENV USER=laborant
USER $USER
ENV HOME=/home/$USER

COPY --chown=$USER:$USER welcome $HOME/.welcome
RUN sed -i "s/VERSION/${OBSERVABLE_CAFE_VERSION#v}/g" $HOME/.welcome
