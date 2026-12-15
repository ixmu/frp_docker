FROM alpine:3.23

ARG FRP_VERSION
ARG TARGETARCH

RUN test -n "$FRP_VERSION" \
    && apk add --no-cache ca-certificates curl tar \
    && case "$TARGETARCH" in \
         amd64|arm64) ;; \
         *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
       esac \
    && archive="frp_${FRP_VERSION}_linux_${TARGETARCH}.tar.gz" \
    && curl --fail --location --retry 3 \
       "https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/${archive}" \
       --output "/tmp/${archive}" \
    && tar -xzf "/tmp/${archive}" -C /tmp \
    && install -m 0755 "/tmp/frp_${FRP_VERSION}_linux_${TARGETARCH}/frpc" /usr/local/bin/frpc \
    && install -m 0755 "/tmp/frp_${FRP_VERSION}_linux_${TARGETARCH}/frps" /usr/local/bin/frps \
    && rm -rf /tmp/frp_*

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p /etc/frp

ENV FRP_MODE=frpc \
    FRP_CONFIG= \
    FRP_RESTART_DELAY=10

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD []
