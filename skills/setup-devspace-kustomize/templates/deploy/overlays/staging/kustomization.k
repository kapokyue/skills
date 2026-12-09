apiVersion = "kustomize.config.k8s.io/v1beta1"
kind = "Kustomization"

namespace = "APP_NAMESPACE"

resources = [
    "../../bases/app"
]

namePrefix = "staging-"

labels = [
    {
        pairs = {
            environment = "staging"
        }
        includeSelectors = True
        includeTemplates = True
    }
]

configMapGenerator = [
    {
        name = "app-env"
        envs = [
            ".env"
        ]
    }
]
