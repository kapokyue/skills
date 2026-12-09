import file

schema Env:
    K8S_URL: str
    K8S_CA: str
    K8S_USER_CA: str
    K8S_USER_TOKEN: str

_env = Env {
    K8S_CA = file.read_env("K8S_CA")
    K8S_URL = file.read_env("K8S_URL")
    K8S_USER_CA = file.read_env("K8S_USER_CA")
    K8S_USER_TOKEN = file.read_env("K8S_USER_TOKEN")
}

apiVersion = "v1"
kind = "Config"

clusters = [
    {
        name = "kubernetes"
        cluster = {
            server = _env.K8S_URL
            "certificate-authority-data" = _env.K8S_CA
        }
    }
]

users = [
    {
        name = "k8s-user"
        user = {
            "client-certificate-data" = _env.K8S_USER_CA
            "client-key-data" = _env.K8S_USER_TOKEN
        }
    }
]

contexts = [
    {
        name = "APP_CONTEXT"
        context = {
            cluster = "kubernetes"
            user = "k8s-user"
            namespace = "APP_NAMESPACE"
        }
    }
]

{"current-context" = "APP_CONTEXT"}

preferences = {}
