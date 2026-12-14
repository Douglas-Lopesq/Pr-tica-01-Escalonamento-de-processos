# Ambiente da disciplina de Sistemas Operacionais — TADS/IFRN
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Fortaleza \
    LANG=C.UTF-8

# Mantém as páginas de manual, que a imagem base do Ubuntu pode excluir.
RUN rm -f /etc/dpkg/dpkg.cfg.d/excludes \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        gdb \
        valgrind \
        strace \
        ltrace \
        procps \
        psmisc \
        htop \
        time \
        python3 \
        nano \
        vim \
        less \
        man-db \
        manpages \
        manpages-dev \
        manpages-posix \
        manpages-posix-dev \
        file \
        tree \
        bsdextrautils \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /usr/bin/man \
    && dpkg-divert --quiet --remove --rename /usr/bin/man

RUN printf '%s\n' \
    "export PS1='\\[\\e[1;32m\\]so\\[\\e[0m\\]:\\w\\$ '" \
    "alias ll='ls -lh --color=auto'" \
    "alias cc='gcc -Wall -Wextra -g'" >> /etc/bash.bashrc

WORKDIR /so
CMD ["/bin/bash"]