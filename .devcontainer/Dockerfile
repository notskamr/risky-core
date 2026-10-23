# The risky-core dev environment: Ubuntu 24.04 + the pinned toolchain from setup/install-tools.sh.
# Same script as laptops and CI, so the versions match everywhere.
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends make curl unzip python3 \
 && rm -rf /var/lib/apt/lists/*

USER vscode
# Only the install script is copied, so editing anything else never triggers a 1.5 GB re-download
COPY --chown=vscode setup/install-tools.sh /tmp/install-tools.sh
RUN bash /tmp/install-tools.sh && rm /tmp/install-tools.sh
ENV PATH=/home/vscode/tools/bin:/home/vscode/tools/verible/bin:$PATH:/home/vscode/tools/oss-cad-suite/bin
