# DevSpace, KCL, and Kustomize Reference

## User-supplied documentation

During setup, ask the user to supply relevant documentation rather than guessing at project-specific infrastructure:

- Architecture or deployment design documents
- Local Kubernetes setup instructions
- Docker/build policies
- Cloud or registry provider documentation
- Staging or production runbooks
- Existing Helm, KCL, Kustomize, or DevSpace conventions
- Internal security, networking, storage, and secret-management policies

Accept repository paths, attached files, URLs, or pasted text. Inspect and summarize the authoritative constraints it adds, record any conflict with existing repository files, and ask the user to resolve genuine contradictions. Use supplied docs as references, not as a reason to copy secrets or provider-specific credentials into source control.

## Architecture

```text
developer / CI
  -> DevSpace pipeline
  -> Docker build and image tag
  -> before:deploy KCL compile
  -> Kustomize overlay build
  -> Kubernetes apply
```

The portable source of truth is split:

- DevSpace orchestrates.
- KCL computes environment data and emits Kustomization sources.
- Kustomize renders Kubernetes resources.

Avoid duplicating one value in DevSpace, KCL, and Kustomize. Choose the nearest source of truth:

| Value                                      | Source                                               |
| ------------------------------------------ | ---------------------------------------------------- |
| Image build context and tags               | DevSpace                                             |
| Namespace/domain/storage/scheduling values | KCL and overlay variables                            |
| Kubernetes object structure                | Kustomize base YAML                                  |
| Environment-only patches                   | Kustomize overlay YAML or KCL-generated overlay YAML |
| Non-secret runtime values                  | ConfigMaps or `.env`                                 |
| Secrets                                    | Environment variables or external secret resources   |

## Generated Kustomize files

Treat `kustomization.yaml` as generated output from `kustomization.k`. Edit KCL for fields owned by KCL, such as repeated environment values and Helm/chart structure, then run `bin/kcl-compile` to regenerate the YAML.

If raw YAML is necessary for a resource or patch, keep it as a separate Kubernetes manifest or patch file and reference it from KCL. Do not edit the generated YAML and then run KCL without preserving the change in the source module.

## Dockerfile model

The Dockerfile belongs to the build boundary. DevSpace selects the build context and image tags; the Dockerfile defines the reproducible image contents.

### Base Dockerfile

A base Dockerfile contains runtime dependencies and runtime configuration, not application source:

```text
FROM <pinned runtime image>
install system/runtime packages
configure server/process supervisor
create work directory and runtime user
define health check, port, and command
# no COPY of application source
```

DevSpace can build this image with a Docker context limited to the base directory, use a content hash for its tag, and set it as `devImage`. DevSpace file sync then writes source into the container, for example `./:/app`, so local edits do not require rebuilding the runtime image.

### Application Dockerfile

An application Dockerfile extends the base image or another runtime and contains source, dependencies, and build-time compilation:

```text
FROM <base image>
copy dependency manifests
install dependencies
copy application source
compile or generate assets
define application runtime volumes
```

Production and staging can use this complete image. Local development should use the base image plus file sync by default.

Keep builds deterministic:

- Pin a base image and package versions.
- Separate source changes from dependency resolution to improve cache reuse.
- Use BuildKit cache mounts for dependency directories.
- Use BuildKit secret mounts for registry or database credentials required during dependency resolution or compilation.
- Copy only the application files needed by the runtime stage.
- Run health checks against an endpoint or process that works inside Kubernetes.
- Define a non-root runtime user when the application and mounted volumes support it.

For applications with a large runtime or compile step, use named stages:

```text
FROM <base> AS runtime
FROM <builder-base> AS builder
FROM runtime AS final
```

The `COPY` order should put stable dependency manifests before volatile source files. This lets unchanged dependencies survive source-only rebuilds.

Never:

- Put passwords or tokens in `ARG`, `ENV`, labels, or shell history.
- Copy `.env`, credential files, private keys, or local kubeconfigs into image layers.
- Use `latest` for a production image when an immutable tag or digest is available.
- Build from an oversized context; create `.dockerignore` when missing, and preserve existing project rules.

## Secret model

Use environment variables for local and CI bootstrap, and an external secret operator or secret store for cluster-managed environments. The setup creates overlay `.env` files only with placeholders; never populate them with real secret values.

Suggested names:

```text
APP_DB_HOST
APP_DB_USER
APP_DB_PASSWORD
APP_DB_NAME
REGISTRY_USERNAME
REGISTRY_PASSWORD
K8S_URL
K8S_CA
K8S_USER_CA
K8S_USER_TOKEN
```

When the target already has a secret convention, preserve it. When it has none, prefer Kubernetes `Secret` resources generated by the deployment system over unsealed plaintext manifests.

## Helm choices

Remote Helm charts are the default:

- Smaller repository.
- Kustomize `helmCharts` can render pinned charts.
- Chart values stay separate by overlay.
- Network access is required for build or CI.

For local Docker Desktop environments, use the NGINX Ingress Controller chart as the default:

- Store the chart declaration in `deploy/bases/ngingress/helm.k`.
- Import the reusable module from `deploy/overlays/local/kustomization.k`; do not place the chart repository or version directly in the overlay.
- Pin the chart version.
- Include CRDs when the chart and cluster setup require them.
- Use a localhost-compatible host such as `app.localhost` or the project's selected local domain.
- Expose the controller through Docker Desktop's LoadBalancer or NodePort behavior supported by the local cluster.
- Verify the Ingress resource and controller Service before application readiness checks.

Vendored charts are appropriate when builds must run offline or chart drift is unacceptable. When vendoring, also pin source repository and chart version in repository documentation or automation. Do not edit chart internals for local policy when a chart values or extra-manifest option exists.

## Verification matrix

| Check                     | Local            | Staging                    |
| ------------------------- | ---------------- | -------------------------- |
| Tool availability         | Required         | Required                   |
| KCL compile               | Required         | Required                   |
| Kustomize build           | Required         | Required                   |
| kubectl client dry-run    | Required         | Required                   |
| Cluster context           | `docker-desktop` | Explicit staging context   |
| Namespace                 | Overlay-defined  | Explicit staging namespace |
| Ready workloads           | Required         | Required                   |
| Purge/redeploy smoke test | Required         | Optional or isolated       |

When a cluster is unavailable, stop after static validation and report exactly which runtime checks could not run.
