import ...bases.ngingress

apiVersion = "kustomize.config.k8s.io/v1beta1"
kind = "Kustomization"

namespace = "APP_NAMESPACE"

resources = [
    "../../bases/app"
]

helmCharts = [
    ngingress.helm
]

configMapGenerator = [
    {
        name = "app-env"
        envs = [
            ".env"
        ]
    }
]
