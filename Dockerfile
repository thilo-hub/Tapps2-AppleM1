FROM debian:bookworm-slim
LABEL maintainer="thilo-hub@nispuk.com"
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        zip xz-utils less libfreetype6 libglib2.0-0 \
        libxxf86vm1 libgtk2.0-common libsm6 \
        openssh-server xauth \
        libexpat1 libgtk2.0-0 libxkbcommon0 libgtk-3-0 libcurl4

#    && rm -rf /var/lib/apt/lists/*

# DEBUG
RUN apt install -y --no-install-recommends  apt-file && apt-file update

RUN --mount=type=bind,source=tapps2-amd64.deb,target=/tmp/tapps2-amd64.deb \
    --mount=type=bind,source=winsol-amd64.deb,target=/tmp/winsol-amd64.deb \
    --mount=type=bind,source=tadesigner-amd64.deb,target=/tmp/tadesigner-amd64.deb \
    apt-get update \
    && apt-get install -y --no-install-recommends  /tmp/tapps2-amd64.deb /tmp/winsol-amd64.deb /tmp/tadesigner-amd64.deb
# && rm -rf /var/lib/apt/lists/*

## Start taps
# docker run -e DISPLAY=host.docker.internal:0
#ENV DISPLAY=host.docker.internal:0
RUN useradd -m  -d /Work -s /bin/bash -p "" Tapps2 && \
    mkdir -p /Work/.local/share /run/sshd /Work/Files && \
    chown -R Tapps2 /Work && \
    touch /Work/.hushlogin

ADD ./sshd_config /etc/ssh/sshd_config
ENTRYPOINT ["/usr/sbin/sshd", "-D", "-e"]
