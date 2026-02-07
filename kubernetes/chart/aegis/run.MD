rm -rf yaml  helm template aegis . -f values.yaml -n backups --output-dir=yaml
kubectl create namespace aegis-backups
