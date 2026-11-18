FROM ubuntu:24.04

ARG TARGETARCH
ENV JAVA_HOME=/opt/java/openjdk
ENV PATH="${JAVA_HOME}/bin:${PATH}"
ENV JAVA_VERSION=25.0.5.1.2

# Corretto 25.0.5.1.2 contains the fix for CVE-2026-114938.
RUN set -eux; \
    case "$TARGETARCH" in \
        amd64) jdk_arch=x64; jdk_sha256=8d2be3f035dbdb7f7475e2f7009b7dc20683bfc351ad41064218c8de596c9644 ;; \
        arm64) jdk_arch=aarch64; jdk_sha256=9370d3e5bcf0d165e6be4a78c3f6b57160af16d3033319af583800251eb91df2 ;; \
        *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl fontconfig locales tzdata; \
    curl --fail --silent --show-error --location --output /tmp/jdk.tar.gz \
        "https://corretto.aws/downloads/resources/${JAVA_VERSION}/amazon-corretto-${JAVA_VERSION}-linux-${jdk_arch}.tar.gz"; \
    echo "$jdk_sha256  /tmp/jdk.tar.gz" | sha256sum --check --strict; \
    mkdir -p "$JAVA_HOME"; \
    tar -xzf /tmp/jdk.tar.gz --strip-components=1 -C "$JAVA_HOME"; \
    rm -f /tmp/jdk.tar.gz; \
    apt-get purge -y --auto-remove curl; \
    rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y git &&  \
    apt-get install -y autoconf &&  \
    apt-get install -y gcc &&\
    apt-get install -y make &&\
    git clone https://github.com/jemalloc/jemalloc.git && \
    cd jemalloc && \
    ./autogen.sh && \
    make && \
    make install && \
    apt-get remove -y git && \
    apt-get remove -y autoconf  && \
    apt-get remove -y gcc  &&\
    apt-get remove -y make && \
    apt-get autoremove -y &&\
    apt-get clean -y

ENV LD_PRELOAD=/usr/local/lib/libjemalloc.so
ENV MALLOC_CONF=narenas:1
