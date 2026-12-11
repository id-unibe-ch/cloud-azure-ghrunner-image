#checkov:skip=CKV_DOCKER_2: Healthcheck not necessary for this container
FROM ghcr.io/actions/actions-runner:2.339.0

USER root

# Install build essentials
RUN apt-get update && \
    apt-get install -y --no-install-recommends zstd wget build-essential apt-transport-https ca-certificates curl file make jq unzip autoconf automake gcc g++ gnupg libsodium-dev && \
    rm -rf /var/lib/apt/lists/*

# Install azure cli
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Install docker compose
RUN curl -sL $(curl -s https://api.github.com/repos/docker/compose/releases/latest | jq -r '.assets  | map(select(.name=="docker-compose-linux-x86_64"))[0].browser_download_url') -o /tmp/docker-compose && \
    mv /tmp/docker-compose /usr/local/lib/docker/cli-plugins/docker-compose && \
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

COPY rootfs /

USER runner
