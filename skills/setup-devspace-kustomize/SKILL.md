---
name: setup-devspace-kustomize
description: Set up a DevSpace, KCL, Kustomize, and Kubernetes environment.
disable-model-invocation: true
---

# Set up DevSpace, KCL, and Kustomize

Create a reusable setup for a Docker Desktop local environment and optionally staging. KCL owns environment data and emits the generated Kustomize configuration; Kustomize owns Kubernetes resources and patches.

## Start

1. Inspect `devspace.yaml`, `mise.toml`, `kcl.mod`, `deploy/`, and existing CI workflows.
2. Identify the application image, namespace, local ingress host, staging context, required backing services, and required environment variables.
3. Ask the user for useful implementation or operations documentation that should be the agent's reference, such as architecture notes, provider guides, cluster setup instructions, Docker requirements, application deployment docs, runbooks, or organization conventions.
4. Accept a documentation path, URL, pasted text, or attached file. Inspect the supplied material before implementation, and prefer it over assumptions where it conflicts with this skill.
5. Mark secrets and provider-specific values without copying them into committed files.
6. Stop and report unresolved infrastructure choices only when repository discovery and supplied documentation do not contain enough evidence to proceed; do not invent provider credentials or cluster endpoints.

Completion criterion: the target layout, environment tiers, image source, and secret source are known and the existing setup is not overwritten without an audit of its uncommitted and generated files.

## Create the portable structure

Create or repair this layout:

```text
devspace.yaml
kcl.mod
bin/
  kcl-compile
  image-build
  hash.sh
  wait-for-service
docker/
  base/
    Dockerfile
  app/
    Dockerfile
.dockerignore
deploy/
  k8s.config.k
  bases/
    app/
      kustomization.k
      kustomization.yaml
      <workload>.yaml
    ngingress/
      helm.k
  overlays/
    local/
      kustomization.k
      kustomization.yaml
      .env.example
      patches/
    staging/
      kustomization.k
      kustomization.yaml
      .env.example
      patches/
scripts/
  validate-devspace-k8s.sh
```

The `kustomization.yaml` files are generated artifacts. Edit the matching `kustomization.k` source and run `bin/kcl-compile`; never treat a generated `kustomization.yaml` as the source of truth.

Keep the following source boundaries:

- DevSpace: Docker/registry builds, image tag injection, deployment selection, file sync, and hooks.
- Docker: reproducible application and runtime images, package installation, build cache, health checks, and non-secret build-time setup.
- KCL: environment records, repeated structure, rendered Kustomize fields, and kubeconfig generation.
- Kustomize: resources, namespaces, images, Helm charts, patches, replacements, and environment overlays.
- `.env.example` files: committed variable names and non-secret placeholders.
- Shell environment or the external secret system: real secrets.

1. Add the tool versions to `mise.toml` or the repository's existing tool manager: `devspace`, `kcl`, `kubectl`, `kustomize`, and `helm`.
2. Add `bin/kcl-compile` with KCL's existing output convention. It must compile every `deploy/**/kustomization.k` to a sibling `.yaml` unless an explicit input/output pair is supplied.
3. Copy `scripts/kcl-compile`, `scripts/image-build`, `scripts/hash.sh`, and `scripts/wait-for-service` into `bin/` when those reusable operations match the project.
4. Add the DevSpace hook that runs `bin/kcl-compile` before deployments. Add a local-only hotfix or setup hook separately only when required by the application.
5. Add KCL environment data and schemas before the Kustomize overlays. KCL should produce the `.k` values consumed by generated `.yaml`; it should not duplicate application resource manifests.
6. Add a base for the application and each backing service. Add only the resources shared across environments to `bases/`.
7. Add `local` and `staging` overlays. Local may delete production-only jobs or persistent volumes and enable live file sync. Staging may add namespaces, prefixes, domains, storage classes, tolerations, and replicas.
8. Save reusable Helm chart declarations under `deploy/bases/<component>/helm.k`; do not declare chart repositories or values directly in overlay `.k` files. Use `deploy/bases/ngingress/helm.k` as the local default ingress-controller module and import it from the local overlay.
9. Use remote Helm repositories for normal setup. Commit vendored charts only when network-independent builds are a requirement. In both cases pin chart versions and separate values by environment.
10. Generate secrets from environment variables or an external secret mechanism. Never commit credentials, tokens, private keys, or populated `.env` files.
11. Add a Docker build context and Dockerfile. Keep runtime dependencies in the runtime stage and build-only dependencies in a builder stage when a compile step is needed.

Completion criterion: all created files follow the source boundaries above, generated YAML has a matching KCL source, and no secret value or provider credential is added.

## Wire Dockerfiles

Design one Dockerfile per deployment image or a separate base/runtime pair when DevSpace reuses the runtime base.

### Base Dockerfile

The base Dockerfile defines a reusable runtime environment and must not contain application source:

- Install the language runtime, web server, process supervisor, system libraries, CLI tools, and health-check utilities.
- Configure the runtime, web server, process manager, work directory, user, exposed port, and default command.
- Copy only runtime configuration files that belong to the base image.
- Do not copy `COPY .`, application manifests, dependency lockfiles, built assets, or source repositories.
- Build separately and tag it by a content hash or immutable runtime version.
- DevSpace builds the base image once, then uses it as `devImage` or as the runtime image selected for local development.

Local development must rely on DevSpace file sync to place the application source into the base image's work directory. The Kustomize deployment provides persistent volumes or mount paths only when the workload requires them; source synchronization is separate from storage.

Example:

```text
base/Dockerfile
  FROM <pinned OS or runtime>
  install PHP, Nginx, Supervisor, and system dependencies
  configure /app, nginx, php-fpm, and health checks
  create a non-root runtime user
  no application source COPY

DevSpace
  build base/Dockerfile
  devImage: <base image>
  sync: ./ -> /app
```

The application can receive source changes immediately through file sync. Rebuild the base only when runtime dependencies or server configuration change.

### Application Dockerfile

Use a separate application Dockerfile when the image must contain compiled or bundled source:

- Install dependencies from package manifests and lockfiles.
- Copy application source after dependency resolution.
- Run compile, hotfix, or static-asset steps as required.
- Use the base Dockerfile as `FROM` or an ARG supplied by DevSpace.
- Production and staging use this complete application image.
- Local development should prefer the base Dockerfile plus file sync unless a compiled image is explicitly required.

Required behavior:

- Pin a supported base image and any system packages where drift is a deployment risk.
- Install dependencies in the smallest stable layer and copy source only after dependency resolution for application images.
- Add a `.dockerignore` that excludes `.git`, local manifests, caches, secrets, generated assets, and environment files.
- Use BuildKit cache mounts for package managers and secret mounts for credentials needed only during build.
- Run the application as a non-root user when the runtime permits it.
- Include a health check or expose a dedicated health endpoint for Kubernetes probes.
- Define a stable `WORKDIR`, container port, and `CMD` or `ENTRYPOINT`.
- Use an ARG for the runtime or base image only when DevSpace supplies it; pin it in CI or pass an immutable digest/tag.

Separate stages when useful:

```text
base -> runtime dependencies
builder -> dependency resolution and static compilation
runtime -> application files and process supervision
```

Do not copy credentials or populated `.env` files into image layers. Build arguments are visible in image metadata and must never carry secrets.

The generic starting shape is [templates/Dockerfile](templates/Dockerfile). Adapt package installation, non-root user, health check, and exposed port to the application.

Completion criterion: `docker build` creates an image from the repository root, the application starts in it, no secret appears in the build context or build arguments, and the image has a usable health check.

## Wire DevSpace

Use a `dev` pipeline for Docker Desktop and explicit deployment names for local and staging.

The template in `templates/devspace.yaml` is the starting shape. Adapt it to the repository instead of copying application-specific names.

Required behavior:

- `ensure_dev` verifies `docker-desktop` for local work.
- The `before:deploy` hook compiles KCL.
- `deployments.local` enables Kustomize and reads `deploy/overlays/local`.
- `deployments.staging` enables Kustomize and reads `deploy/overlays/staging`.
- Builds assign a stable image tag and inject the result into Kustomize rather than hardcoding an environment tag.
- Dev file sync excludes generated deployment directories and build-only directories.

Completion criterion: `devspace use context docker-desktop`, `devspace dev`, and the staging deployment command all have an explicit implementation or a repository-specific alternative documented in the setup.

## Wire KCL

Use KCL for environment data, repeated values, and kubeconfig data. Use Kustomize for resources.

The template in `templates/kustomization.k` shows KCL syntax for a Kustomization. Use KCL modules for values such as:

- environment name
- namespace
- domain
- registry
- service names
- Helm release names
- storage size and class
- tolerations and scheduling values

Keep `.env` data under overlay directories and expose only placeholder variable names in source control.

For Kubernetes credentials, generate `deploy/k8s.config.k` from environment variables such as `K8S_URL`, `K8S_CA`, `K8S_USER_CA`, and `K8S_USER_TOKEN`, not from committed values.

Completion criterion: changing an environment value requires editing a named KCL or `.env.example` value, then running `bin/kcl-compile`; no hand-edited generated YAML is the source of truth.

## Wire Kustomize

Start with a base `kustomization.k` and generate `kustomization.yaml`. Add environment-specific overlays after bases compile.

Use:

- `namespace`, `namePrefix`, and `labels` for environment isolation.
- `helmCharts` entries that import reusable modules from `deploy/bases/<component>/helm.k`; keep repository and chart values out of overlay `.k` files.
- `configMapGenerator.envs` for non-secret environment data.
- `Secret` resources or external secret controllers for sensitive values.
- `patches` for explicit per-object changes.
- `replacements` instead of placeholder text when one rendered resource name must feed another.
- pinned `helmCharts` entries for dependencies.

Do not generate a Helm chart into a project merely to make a one-off patch; patch or configure the chart only when it does not already expose the required value.

Completion criterion: `kustomize build deploy/overlays/local` and `kustomize build deploy/overlays/staging` produce valid resources, and Kustomize names align with the application configuration.

## Verify

Run the repository's existing build and the validation script.

Use `scripts/validate-devspace-k8s.sh` as a starting template. It must:

1. Check required tools.
2. Compile every `kustomization.k`.
3. Build each requested local/staging overlay.
4. Pass rendered YAML to `kubectl create --dry-run=client --validate=false -f -`.
5. Build each production Dockerfile or record the exact Docker build command for DevSpace to run.
6. Use `bin/wait-for-service` or a project-specific equivalent before application startup checks when backing services require it.

Then perform environment checks:

- Local: switch to `docker-desktop`, deploy, wait for the `nginx-ingress` controller and application/backing-service workloads, verify the local host and health endpoint, then purge and re-deploy once.
- Staging: verify the cluster context and namespace, render before deploy, compare a server-side dry-run or diff if credentials permit, then wait for readiness.

Completion criterion: KCL compile succeeds, both overlay builds succeed, kubectl client dry-run succeeds, and local workloads reach Ready. A rollback/purge smoke test also succeeds before the setup is reported complete.

## Safety

- Preserve existing KCL and Kustomize conventions; add a separate migration section rather than replacing the repository's package structure.
- A staging deployment must require an explicit context and namespace; never silently apply to production.
- Do not delete broad directories or blindly remove existing charts.
- Preserve unrelated worktree changes and stop on conflicting edits.
- Use non-secret placeholders in examples. If a real secret is encountered, leave it untouched and report the location and required handling.

## References

Read [REFERENCE.md](REFERENCE.md) for the architecture, secret model, and verification matrix.
Read [templates/devspace.yaml](templates/devspace.yaml), [templates/Dockerfile](templates/Dockerfile), [templates/application.Dockerfile](templates/application.Dockerfile), [templates/.dockerignore](templates/.dockerignore), [templates/kustomization.k](templates/kustomization.k), [templates/bases/ngingress/helm.k](templates/bases/ngingress/helm.k), [templates/overlays/local-kustomization.k](templates/overlays/local-kustomization.k), and [templates/.env.example](templates/.env.example) when generating files.
Read [SCRIPTS.md](SCRIPTS.md) before copying or adapting `kcl-compile`, `image-build`, `hash.sh`, or `wait-for-service`.
Read [MAGENTO-EXAMPLE.md](MAGENTO-EXAMPLE.md) only for this repository's sanitized Magento-shaped example.
