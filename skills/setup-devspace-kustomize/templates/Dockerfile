# syntax=docker/dockerfile:1

# Base runtime image template: do not COPY application source into this image.
# DevSpace should file-sync local source into APP_HOME for local development.

FROM APP_OS_OR_RUNTIME_IMAGE

ENV APP_HOME=/app
WORKDIR ${APP_HOME}

# Install the language runtime, web server, process supervisor,
# system libraries, CLI tools, and health-check utilities here.
RUN install-runtime-dependencies

# Copy only runtime configuration files that belong to the base image.
# Example: COPY --chown=app:app nginx.conf /etc/nginx/nginx.conf

# Create the runtime user and work directory used by DevSpace file sync.
RUN addgroup -S app && adduser -S app -G app && \
    mkdir -p ${APP_HOME} && \
    chown -R app:app ${APP_HOME}

USER app

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD curl --fail --silent http://127.0.0.1:8080/health || exit 1

# This process supervisor is a placeholder; use the application's runtime command.
CMD ["start-runtime"]
