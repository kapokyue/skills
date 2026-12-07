# syntax=docker/dockerfile:1

ARG APP_BASE_IMAGE
FROM ${APP_BASE_IMAGE}

ENV APP_HOME=/app
WORKDIR ${APP_HOME}

# Copy dependency manifests before source files for better cache reuse.
COPY --chown=app:app package-manifest package-lock.lock ./
RUN --mount=type=cache,target=/tmp/app-cache \
    install-dependencies

# Copy application source after dependencies are resolved.
COPY --chown=app:app . .

RUN build-application

USER app

EXPOSE 8080

CMD ["start-app"]
