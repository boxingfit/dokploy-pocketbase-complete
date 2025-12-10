FROM alpine:3.19 AS downloader

ARG POCKETBASE_VERSION=0.34.2
ARG LITESTREAM_VERSION=0.3.13
ARG TARGETARCH

# Télécharger PocketBase
RUN wget -O /tmp/pocketbase.zip "https://github.com/pocketbase/pocketbase/releases/download/v${POCKETBASE_VERSION}/pocketbase_${POCKETBASE_VERSION}_linux_${TARGETARCH}.zip" \
    && unzip /tmp/pocketbase.zip -d /tmp/pocketbase \
    && chmod +x /tmp/pocketbase/pocketbase

# Télécharger Litestream
RUN wget -O /tmp/litestream.tar.gz "https://github.com/benbjohnson/litestream/releases/download/v${LITESTREAM_VERSION}/litestream-v${LITESTREAM_VERSION}-linux-${TARGETARCH}.tar.gz" \
    && tar -xzf /tmp/litestream.tar.gz -C /tmp \
    && chmod +x /tmp/litestream

# Image finale
FROM alpine:3.19

RUN apk add --no-cache \
    ca-certificates \
    tzdata \
    bash \
    wget

# Copier les binaires
COPY --from=downloader /tmp/pocketbase/pocketbase /usr/local/bin/pocketbase
COPY --from=downloader /tmp/litestream /usr/local/bin/litestream

# Copier la configuration Litestream
COPY litestream.yml /etc/litestream.yml

# Copier le script d'entrée
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Créer les dossiers PocketBase
RUN mkdir -p /pb_data /pb_hooks /pb_migrations /pb_public

# Copier les hooks, migrations et fichiers publics
# Note: Ces dossiers doivent exister (même vides avec .gitkeep)
COPY pb_hooks/ /pb_hooks/
COPY pb_migrations/ /pb_migrations/
COPY pb_public/ /pb_public/

EXPOSE 8090

WORKDIR /

ENTRYPOINT ["/entrypoint.sh"]
