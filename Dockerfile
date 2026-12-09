FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    fortune-mod \
    cowsay \
    netcat-openbsd \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd --create-home --shell /bin/bash wisecow

WORKDIR /app

COPY --chown=wisecow:wisecow wisecow.sh /app/wisecow.sh

RUN chmod 755 /app/wisecow.sh

EXPOSE 4499

USER wisecow

CMD ["bash", "/app/wisecow.sh"]
