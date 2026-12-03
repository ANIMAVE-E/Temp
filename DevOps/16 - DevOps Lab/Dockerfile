# Sandbox image for the DevOps Lab. Close to the site's sandbox: bash 5.2 + GNU coreutils.
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      bash coreutils findutils grep sed gawk diffutils file less procps \
      tar gzip bzip2 xz-utils zip unzip jq python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*
RUN useradd -m -s /bin/bash lab
USER lab
WORKDIR /tmp/home
CMD ["bash", "-l"]
