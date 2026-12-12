FROM alpine:3.25

LABEL maintainers="pavel@wikiteq.com"
LABEL org.opencontainers.image.source=https://github.com/wikivisor/docker-cron

# Install required tools
RUN apk add --no-cache jq curl docker-cli tzdata bash

# Latest releases available at https://github.com/aptible/supercronic/releases
ENV SUPERCRONIC_URL=https://github.com/aptible/supercronic/releases/download/v0.2.52/supercronic-linux-amd64 \
    SUPERCRONIC=supercronic-linux-amd64 \
    SUPERCRONIC_SHA1SUM=ceb24d8f00dd413eae87e7ff0b3b10d065acbf98

RUN curl -fsSLO "$SUPERCRONIC_URL" \
 && echo "${SUPERCRONIC_SHA1SUM}  ${SUPERCRONIC}" | sha1sum -c - \
 && chmod +x "$SUPERCRONIC" \
 && mv "$SUPERCRONIC" "/usr/local/bin/${SUPERCRONIC}" \
 && ln -s "/usr/local/bin/${SUPERCRONIC}" /usr/local/bin/supercronic

COPY functions.sh /usr/local/bin/functions.sh
RUN chmod +x /usr/local/bin/functions.sh

# Copy the startup script into the container
COPY startup.sh /usr/local/bin/startup.sh
RUN chmod +x /usr/local/bin/startup.sh

# Copy the cron update script into the container
COPY update_cron.sh /usr/local/bin/update_cron.sh
RUN chmod +x /usr/local/bin/update_cron.sh

COPY archive-cron-logs-functions.sh /usr/local/bin/archive-cron-logs-functions.sh
RUN chmod +x /usr/local/bin/archive-cron-logs-functions.sh

# Copy the log archiving script into the container
COPY archive-cron-logs.sh /usr/local/bin/archive-cron-logs
RUN chmod +x /usr/local/bin/archive-cron-logs

# Run the startup script at container startup
CMD ["/usr/local/bin/startup.sh"]
