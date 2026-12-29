FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    TERM=xterm-256color \
    LANG=C.UTF-8 \
    PORT=7681

RUN apt-get update && apt-get install -y --no-install-recommends \
      bash \
      ca-certificates \
      curl \
      dnsutils \
      git \
      iproute2 \
      iputils-ping \
      jq \
      net-tools \
      openssh-client \
      procps \
      python3 \
      tini \
      tmux \
      vim-tiny \
    && rm -rf /var/lib/apt/lists/*

ARG TTYD_VERSION=1.7.7
ARG KOMARI_AGENT_VERSION=1.7.10

RUN set -eux; \
    ARCH="$(uname -m)"; \
    case "$ARCH" in \
      x86_64)  TTYD_ARCH="x86_64";  KA_ARCH="amd64" ;; \
      aarch64) TTYD_ARCH="aarch64"; KA_ARCH="arm64" ;; \
      *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.${TTYD_ARCH}" -o /usr/local/bin/ttyd; \
    chmod +x /usr/local/bin/ttyd; \
    curl -fsSL "https://github.com/komari-monitor/komari-agent/releases/download/${KOMARI_AGENT_VERSION}/komari-agent-linux-${KA_ARCH}" -o /usr/local/bin/komari-agent; \
    chmod +x /usr/local/bin/komari-agent; \
    /usr/local/bin/ttyd --version

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/entrypoint.sh && chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /root
EXPOSE 7681

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
