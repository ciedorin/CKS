#!/bin/bash
# ============================================================
# ensure-ingress-nginx.sh - Make sure an ingress-nginx controller exists
#
# Used by the Ingress questions (14, 15). Installs the bare-metal
# ingress-nginx manifest (controller exposed with a NodePort) when no
# 'nginx' IngressClass exists, and marks 'nginx' as the default
# IngressClass when the cluster has none, so an Ingress without
# ingressClassName is still served.
# ============================================================
set -euo pipefail

INGRESS_NGINX_VERSION="controller-v1.11.2"

if ! kubectl get ingressclass nginx >/dev/null 2>&1; then
  echo "No 'nginx' IngressClass found - installing ingress-nginx ($INGRESS_NGINX_VERSION)..."
  kubectl apply -f "https://raw.githubusercontent.com/kubernetes/ingress-nginx/${INGRESS_NGINX_VERSION}/deploy/static/provider/baremetal/deploy.yaml"
else
  echo "IngressClass 'nginx' already present."
fi

echo "Waiting for the ingress-nginx controller..."
kubectl wait --namespace ingress-nginx \
  --for=condition=Ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=300s || true

DEFAULT_CLASS=$(kubectl get ingressclass \
  -o jsonpath='{range .items[?(@.metadata.annotations.ingressclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{end}')
if [[ -z "$DEFAULT_CLASS" ]]; then
  echo "Marking IngressClass 'nginx' as the default class..."
  kubectl annotate ingressclass nginx ingressclass.kubernetes.io/is-default-class=true --overwrite
fi
