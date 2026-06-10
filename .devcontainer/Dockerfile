FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    git \
    clang \
    llvm \
    lld \
    build-essential \
    ca-certificates \
    curl \
    unzip \
    xdg-utils \
 && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/odin-lang/Odin.git /opt/odin \
 && cd /opt/odin \
 && git checkout dev-2026-05 \
 && make release-native

ENV PATH="/opt/odin:${PATH}"

RUN git clone https://github.com/DanielGavin/ols.git /opt/ols \
 && cd /opt/ols \
 && git checkout dev-2026-05 \
 && ./build.sh 

ENV OLS_BUILTIN_FOLDER="/opt/ols/builtin"


WORKDIR /workspace

CMD ["odin", "version"]