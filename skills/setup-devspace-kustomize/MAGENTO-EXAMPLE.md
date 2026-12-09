# Sanitized Magento Example

This example describes the current Magento-shaped repository without its private registry, domains, storage classes, or credentials.

## Layout

```text
devspace.yaml
mise.toml
kcl.mod
kcl.mod.lock
main.k
bin/kcl-compile
docker/
  php-nginx-base/
    Dockerfile
  php-nginx/
    Dockerfile
deploy/
  k8s.config.k
  bases/
    app/
    db/
    varnish/
    valkey/
    opensearch/
  overlays/
    local/
    staging/
```

## DevSpace flow

The repository uses two environment overlays:

- `deploy/overlays/local`
- `deploy/overlays/staging`

A local pipeline:

1. Verify `docker-desktop`.
2. Compile KCL before deployment.
3. Build the PHP/Nginx base image and application image.
4. Render and deploy the local Kustomize overlay.
5. Sync the source directory into the application pod.
6. Run application setup or migrations when the pod requires them.

A staging pipeline:

1. Verify the selected remote context.
2. Compile KCL.
3. Build and push the application image.
4. Render and apply the staging overlay.
5. Wait for Deployments, StatefulSets, Jobs, and CronJobs to reach their expected state.

## Docker pattern

Use a stable runtime-base image for system packages and server configuration. The base image deliberately contains no Magento source:

```text
docker/php-nginx-base/Dockerfile
  - pinned Alpine and PHP/Nginx package versions
  - PHP-FPM, Nginx, Supervisor, health configuration
  - non-root runtime user
  - container health check
  - no application source COPY
  - DevSpace build context limited to docker/php-nginx-base
  - tagged by docker/php-nginx-base content hash
  - used by DevSpace as devImage
  - local source synced from ./ to /app
```

Build a separate application image on that base for production-style delivery:

```text
docker/php-nginx/Dockerfile
  - ARG for the runtime base repository and tag
  - BuildKit cache for Composer
  - BuildKit secrets for build-time database values
  - Composer dependency install
  - application source copy
  - application hotfixes
  - Magento compilation and static assets
  - runtime volumes
```

Local development can rebuild a lightweight runtime base and keep source synchronized into the pod. Production builds can create the compiled application image and inject an immutable image tag through DevSpace.

## KCL pattern

Keep environment-specific values in KCL modules that feed generated `kustomization.yaml` files. Do not place live kubeconfig credentials in KCL source.

```text
deploy/k8s.config.k
  reads K8S_URL
  reads K8S_CA
  reads K8S_USER_CA
  reads K8S_USER_TOKEN
  emits a kubeconfig
```

`bin/kcl-compile` can compile every `kustomization.k` to its sibling `kustomization.yaml`.

The repository also uses reusable build helpers:

```text
bin/image-build
  - selects buildctl or Docker
  - skips an existing image tag
  - accepts build arguments and secrets
  - uses registry build caches

bin/hash.sh
  - hashes directories and files
  - creates stable base/runtime image tags

bin/wait-for-service
  - waits for database, cache, and search TCP endpoints
```

## Kustomize pattern

The base may contain:

- Web Deployment and Service
- Application setup Job
- CronJobs
- PersistentVolumeClaim
- Database workload
- Cache and search dependencies
- Ingress

The local overlay may:

- Import reusable Helm modules from `deploy/bases/ngingress/helm.k`.
- Render the NGINX Ingress Controller as the default ingress controller.
- Render remote charts for OpenSearch and Valkey.
- Delete a base Job or PVC that is not appropriate for local development.
- Enable live-file-sync-specific container settings.
- Merge a local `.env` ConfigMap.

The staging overlay may:

- Set a namespace and name prefix.
- Add environment labels.
- Pin storage size and storage class.
- Set an ingress domain.
- Add tolerations.
- Replace service names in ConfigMaps.

## Helm behavior

Pin chart repository and version in the overlay. Values may be inlined in KCL as well as raw Kustomize YAML. Prefer remote charts for reproducible setup and vendor charts only when offline rendering is required.

## Secrets

The sanitized example expects a secret source for database credentials and registry credentials. Never add the private registry URL, database password, or cluster certificate to this example.
