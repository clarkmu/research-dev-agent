FROM node:22-bookworm

ARG TARGETARCH

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates curl git openssh-client \
    python3 python3-pip python3-venv \
    build-essential ripgrep jq tini acl \
    chromium fonts-liberation vim-tiny \
    && rm -rf /var/lib/apt/lists/*

# Managed Python 3.12 runtime.
COPY --from=ghcr.io/astral-sh/uv:0.13.5 /uv /uvx /usr/local/bin/

ENV UV_PYTHON_INSTALL_DIR=/opt/uv/python \
    UV_PYTHON_DOWNLOADS=manual

RUN uv python install 3.12 \
    && chmod -R a+rX /opt/uv \
    && rm -rf /root/.cache/uv

# Coding agents.
RUN npm install -g @openai/codex

ARG OPENCODE_VERSION=2.4.5
RUN test -n "$OPENCODE_VERSION" \
    && npm install -g "@opencode/cli@${OPENCODE_VERSION}" \
    && opencode --version

# Browser testing.
ENV CHROMIUM_PATH=/usr/bin/chromium \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

RUN mkdir -p /workspace /home/agent \
    && chown -R node:node /workspace /home/agent

USER node

ENV HOME=/home/agent \
    PATH=/home/agent/.local/bin:$PATH

RUN curl -fsSL https://claude.ai/install.sh | bash

WORKDIR /workspace

CMD ["bash"]
