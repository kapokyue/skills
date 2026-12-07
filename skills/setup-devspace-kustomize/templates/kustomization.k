apiVersion = "kustomize.config.k8s.io/v1beta1"
kind = "Kustomization"

namespace = "APP_NAMESPACE"

resources = [
    "../../bases/app"
]

configMapGenerator = [
    {
        name = "app-env"
        behavior = "merge"
        envs = [
            ".env"
        ]
    }
]
