# Reusable Scripts

The skill includes copies of the repository's reusable setup scripts:

- `scripts/kcl-compile`
- `scripts/image-build`
- `scripts/hash.sh`
- `scripts/wait-for-service`

Copy them to the target project's `bin/` directory when the project does not already provide equivalent scripts.

## kcl-compile

Compiles every `deploy/**/kustomization.k` into the sibling `.yaml` file. This makes KCL the source of truth while preserving the Kustomize YAML files required by Kubernetes tooling.

Usage:

```sh
bin/kcl-compile
bin/kcl-compile deploy/overlays/local/kustomization.k
bin/kcl-compile deploy/overlays/local/kustomization.k deploy/overlays/local/kustomization.yaml
```

Example use cases:

- Before a DevSpace deployment, compile all overlays:

  ```sh
  bin/kcl-compile
  devspace deploy -p deploy-local
  ```

- After changing only the staging overlay, compile and render it:

  ```sh
  bin/kcl-compile deploy/overlays/staging/kustomization.k
  kustomize build --enable-helm deploy/overlays/staging
  ```

Run this script through DevSpace's `before:deploy` hook or before a local/CI render.

## image-build

Builds and pushes an image with BuildKit or Docker. It can skip an existing immutable tag, add a latest tag, pass BuildKit/Docker secrets, pass build arguments, and use a registry build-cache derived from content paths.

Usage:

```sh
bin/image-build \
  -f docker/base/Dockerfile \
  -c docker/base \
  -t registry.example.com/team/app-base:tag \
  --latest
```

Example use cases:

- Build a runtime base once and publish the `latest` alias:

  ```sh
  bin/image-build \
    -f docker/base/Dockerfile \
    -c docker/base \
    -t registry.example.com/team/app-base:runtime-2026.12 \
    --latest
  ```

- Build an application image with build-time secrets and a lockfile cache key:

  ```sh
  bin/image-build \
    -f docker/app/Dockerfile \
    -c . \
    -t registry.example.com/team/app:commit-123 \
    --build-arg APP_BASE_IMAGE=registry.example.com/team/app-base:runtime-2026.12 \
    --secret id=APP_BUILD_SECRET \
    --cache-by=dependency.lock
  ```

The script skips the build when the target immutable image already exists.

The script expects `bin/hash.sh` when `--cache-by` is used.

In DevSpace:

```yaml
images:
  app-base:
    image: ${APP_BASE_IMAGE}
    tags:
      - $(bin/hash.sh docker/base)
    custom:
      command: |-
        bin/image-build \
        -f docker/base/Dockerfile \
        -c docker/base \
        -t ${runtime.images.app-base} \
        --latest

  app:
    image: ${APP_IMAGE}
    tags:
      - $(git rev-parse --short HEAD)
    custom:
      command: |-
        bin/image-build \
        -f docker/app/Dockerfile \
        -c . \
        -t ${runtime.images.app} \
        --build-arg APP_BASE_IMAGE=${runtime.images.app-base} \
        --secret id=APP_BUILD_SECRET \
        --cache-by=dependency.lock
```

`hash.sh` is used for base-runtime images because runtime configuration changes should produce a new immutable tag. Git metadata is suitable for application images when the source and build inputs are tied to a commit.

## hash.sh

Produces a short SHA-256-based content hash for files or directories. Run it from the project root.

Usage:

```sh
bin/hash.sh docker/base
bin/hash.sh composer.lock Dockerfile
```

Example use cases:

- Tag a base image from its complete build context:

  ```sh
  base_tag=$(bin/hash.sh docker/base)
  echo "registry.example.com/team/app-base:$base_tag"
  ```

- Create a registry cache key from dependency inputs:

  ```sh
  cache_tag=$(bin/hash.sh composer.lock docker/app/Dockerfile)
  echo "registry.example.com/team/app:buildcache-$cache_tag"
  ```

The hash includes relative paths and file contents, making it suitable for a stable image tag or build-cache key.

## wait-for-service

Waits indefinitely until TCP services accept connections. The copied repository version targets database, cache, and search environment variables. Adapt the service list and ports for the target application.

Usage:

```sh
bin/wait-for-service
```

Example use cases:

- Wait for dependencies before starting a setup Job:

  ```sh
  bin/wait-for-service
  bin/magento setup:install
  ```

- Run in a container entrypoint with environment variables supplied by Kubernetes:

  ```sh
  export DB_HOST="${DB_HOST:-database}"
  export VALKEY_HOST="${VALKEY_HOST:-valkey}"
  export OPENSEARCH_HOST="${OPENSEARCH_HOST:-opensearch}"
  bin/wait-for-service
  exec supervisord -n
  ```

Add a timeout to startup automation if an indefinite wait can hide a failed dependency.
