---
name: setup-devspace-kustomize
description: Set up a DevSpace, KCL, Kustomize, and Kubernetes environment.
disable-model-invocation: true
---

# Set up DevSpace, KCL, and Kustomize

## Start

1. Inspect `devspace.yaml`, `mise.toml`, `kcl.mod`, `deploy/`, `docker/`, existing CI, and project documentation.
2. Ask the user for useful architecture, provider, Docker, cluster, deployment, runbook, or organization documents.
3. Inspect supplied documentation and repository conventions. Record conflicts before changing files.
4. Run the setup scaffold from the project root:

```sh
~/.agents/skills/setup-devspace-kustomize/scripts/setup-project.sh
```

Why: establish the smallest runnable baseline before project-specific decisions spread into generated files.
Next: resolve the app identity and runtime contract, then adapt the scaffold.

Completion criterion: repository discovery and supplied documentation identify the app name, registry, namespace, local host, environment tiers, backing services, secret source, Docker build model, and explicit staging context.

## Decide and adapt

The scaffold separates toolchain setup, runtime image setup, environment rendering, and Kubernetes delivery. Preserve that boundary when adapting it.

1. Replace placeholders in `devspace.yaml`, `deploy/k8s.config.k`, Dockerfiles, and environment examples.
2. Decide whether local development uses a source-free base image plus file sync or an application image with bundled source.
3. Adapt `deploy/bases/app/deployment.yaml` and `service.yaml` to the application command, ports, probes, mounts, and image.
4. Add application-specific bases under `deploy/bases/`; use `deploy/bases/<component>/helm.k` for reusable Helm declarations.
5. Adapt local and staging overlays only after the base resources are stable.
6. Keep environment values in KCL or overlay `.env` files; keep Kubernetes resources and patches in Kustomize.
7. Add secret references, never secret values.

Why: application and environment decisions change at different rates; keeping their boundaries stable prevents rebuilding or redeploying the wrong layer.
Next: render and validate before choosing whether runtime deployment is safe.

Completion criterion: project-specific placeholders are resolved or explicitly marked unresolved, runtime/base choices are recorded, and existing files remain intact unless `--force` was explicitly used.

Stop here and ask the user when only they can supply a cluster context, registry credential, domain, secret source, or provider-specific networking rule. Continue with static validation when the missing value does not block rendering.

## Verify

1. Run `~/.agents/skills/setup-devspace-kustomize/scripts/validate-devspace-k8s.sh` from the project root.
2. Confirm every `kustomization.k` compiles to a sibling `kustomization.yaml`.
3. Confirm local and staging Kustomize builds succeed.
4. Confirm rendered manifests pass client-side kubectl validation.
5. For Docker Desktop, switch to `docker-desktop`, deploy locally, and wait for the app and dependencies to reach Ready.
6. Confirm the local host reaches the app health endpoint.
7. Run the purge/redeploy smoke test.

Why: static success does not prove that Docker Desktop routing, backing services, or startup order work.
Next: repair the first failing boundary, then rerun only the affected validation stage.

Completion criterion: KCL compile, both overlay builds, kubectl dry-run, local workload readiness, local ingress/health, and purge/redeploy complete or each unavailable check is explicitly reported.

## Safety

- Do not invent credentials, endpoints, registry names, domains, or cluster contexts.
- Preserve existing worktree changes and project conventions.
- Require an explicit staging context and namespace for staging.
- Never commit real secrets or populated secret files.
- Do not delete broad directories or existing charts.
- Use `--force` only after reviewing the files it will replace.

## References

- [REFERENCE.md](REFERENCE.md): architecture, Dockerfile model, secrets, Helm, verification matrix.
- [SCRIPTS.md](SCRIPTS.md): setup and project script templates.
- [templates/devspace.yaml](templates/devspace.yaml), [templates/docker/base/Dockerfile](templates/docker/base/Dockerfile), [templates/docker/app/Dockerfile](templates/docker/app/Dockerfile), and [templates/.dockerignore](templates/.dockerignore): build templates. The scaffold creates `.dockerignore` only when it is missing.
- [templates/deploy/bases/ngingress/helm.k](templates/deploy/bases/ngingress/helm.k), [templates/deploy/bases/app/kustomization.k](templates/deploy/bases/app/kustomization.k), [templates/deploy/overlays/local/kustomization.k](templates/deploy/overlays/local/kustomization.k), and [templates/deploy/overlays/staging/kustomization.k](templates/deploy/overlays/staging/kustomization.k): KCL and Kustomize templates.
- [MAGENTO-EXAMPLE.md](MAGENTO-EXAMPLE.md): sanitized Magento example only.
