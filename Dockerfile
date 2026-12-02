FROM debian:trixie-slim AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar \
    && rm -rf /var/lib/apt/lists/*
ARG DORIANCOIN_VERSION=0.21.83
ARG DORIANCOIN_SHA256=51d42ac4199c970b7aadc8c908b74ba588da24fbed78748bf19e01bd2415e678
WORKDIR /tmp/dist
RUN curl -fSL "https://github.com/doriancoin-project/doriancoin/releases/download/v${DORIANCOIN_VERSION}/doriancoin-${DORIANCOIN_VERSION}-x86_64-linux-gnu.tar.gz" -o archive.tar.gz \
    && echo "${DORIANCOIN_SHA256}  archive.tar.gz" | sha256sum -c - \
    && tar -xzf archive.tar.gz \
    && install -m 0755 "doriancoin-${DORIANCOIN_VERSION}/bin/doriancoind" /usr/local/bin/doriancoind \
    && install -m 0755 "doriancoin-${DORIANCOIN_VERSION}/bin/doriancoin-cli" /usr/local/bin/doriancoin-cli

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 doriancoin \
    && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/doriancoin --shell /usr/sbin/nologin doriancoin \
    && mkdir -p /home/doriancoin/.doriancoin \
    && chown -R 10001:10001 /home/doriancoin
COPY --from=fetch /usr/local/bin/doriancoind /usr/local/bin/doriancoind
COPY --from=fetch /usr/local/bin/doriancoin-cli /usr/local/bin/doriancoin-cli
COPY licenses/upstream-COPYING /usr/share/doc/doriancoin/upstream-COPYING
ENV HOME=/home/doriancoin
WORKDIR /home/doriancoin
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/doriancoin/.doriancoin"]
EXPOSE 1949
HEALTHCHECK --interval=30s --timeout=10s --start-period=2m --retries=3 CMD doriancoin-cli -datadir=/home/doriancoin/.doriancoin -conf=/home/doriancoin/.doriancoin/doriancoin.conf getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/doriancoin/.doriancoin", "-conf=/home/doriancoin/.doriancoin/doriancoin.conf", "-printtoconsole"]
