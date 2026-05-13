FROM --platform=linux/amd64 ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y postgresql gosu curl lsb-release && \
    echo "deb http://apt.dalibo.org/labs $(lsb_release -cs)-dalibo main" > /etc/apt/sources.list.d/dalibo-labs.list && \
    curl -fsSL -o /etc/apt/trusted.gpg.d/dalibo-labs.gpg https://apt.dalibo.org/labs/debian-dalibo.gpg && \
    apt-get update && \
    apt-get install -y "postgresql_anonymizer_$(ls /etc/postgresql/)" && \
    rm -rf /var/lib/apt/lists/*

# Listen on all interfaces (Docker bridge routing requires this) and permit any source IP
# (external access is restricted to localhost by the Docker port binding in docker-compose.yml).
# Load anon at server startup for transparent dynamic masking.
RUN PG_VERSION=$(ls /etc/postgresql/) && \
    echo "listen_addresses = '*'" >> /etc/postgresql/$PG_VERSION/main/postgresql.conf && \
    echo "shared_preload_libraries = 'anon'" >> /etc/postgresql/$PG_VERSION/main/postgresql.conf && \
    echo "host all all 0.0.0.0/0 scram-sha-256" >> /etc/postgresql/$PG_VERSION/main/pg_hba.conf

COPY setup.sql /docker-entrypoint-initdb.d/setup.sql
COPY masking.sql /docker-entrypoint-initdb.d/masking.sql
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 5432

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
