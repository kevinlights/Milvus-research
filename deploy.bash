set -e
# https://milvus.io/docs/zh/install_cluster-helm.md

PROJECT_DIR="$(dirname "$(pwd)")"  
echo "PROJECT_DIR: $PROJECT_DIR"

init() {
    podman machine init \
    --volume $PROJECT_DIR:$PROJECT_DIR \
    --memory 8192 \
    --cpus 4 \
    --rootful \
    --now \
    --disk-size 100

    kind create cluster --name milvus --image docker.m.daocloud.io/kindest/node:v1.35.0

    helm repo add zilliztech https://zilliztech.github.io/milvus-helm/ --force-update

    helm pull --untar zilliztech/milvus
}


# helm install my-release zilliztech/milvus \
#   --set image.all.tag=v3.0-beta \
#   --set pulsarv3.enabled=false \
#   --set woodpecker.enabled=true \
#   --set streaming.enabled=true \
#   --set indexNode.enabled=false

# helm install my-release zilliztech/milvus \
#   --set image.all.tag=v3.0-beta \
#   --set cluster.enabled=false \
#   --set pulsarv3.enabled=false \
#   --set standalone.messageQueue=woodpecker \
#   --set woodpecker.enabled=true \
#   --set streaming.enabled=true

uninstall() {
    helm uninstall milvus -n milvus
    kubectl delete ns milvus
}

deploy() {
    helm upgrade -i milvus -n milvus --create-namespace zilliztech/milvus \
    --set image.all.tag=v3.0-beta \
    --set cluster.enabled=false \
    --set pulsarv3.enabled=false \
    --set standalone.messageQueue=woodpecker \
    --set woodpecker.enabled=true \
    --set streaming.enabled=true \
    --set image.all.repository=docker.m.daocloud.io/milvusdb/milvus \
    --set minio.resources.requests.memory=20Mi \
    --set minio.image.repository=docker.m.daocloud.io/minio/minio \
    --set minio.persistence.size=1Gi \
    --set minio.replicas=1 \
    --set minio.mode=standalone \
    --set etcd.replicaCount=1 \
    --set global.imageRegistry=docker.m.daocloud.io \
    --set etcd.persistence.size=1Gi \
    --set woodpecker.persistence.size=1Gi \
    --set woodpecker.image.repository=docker.m.daocloud.io/milvusdb/woodpecker \
    --set standalone.persistence.persistentVolumeClaim.size=1Gi \
    --set readinessProbe.initialDelaySeconds=20
}

fwdPort() {
    # https://milvus.io/docs/zh/milvus-webui.md
    echo "visit http://localhost:19530"
    kubectl port-forward service/milvus 19530:19530 -n milvus &
    echo "visit http://localhost:9091/webui"
    kubectl port-forward service/milvus 9091:9091 -n milvus &
}

# init
# deploy
cmd="$1"
if [ -z "$cmd" ]; then
    echo "no command provided: [init, deploy, uninstall]"
else
    $cmd
fi
