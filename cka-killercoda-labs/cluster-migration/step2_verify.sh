#!/usr/bin/env bash
# step2_verify.sh — Pass iff: apiserver cert SAN contains real IP, kubectl works,
# all kube-system pods are healthy.

set -u
REAL_IP="$(hostname -I | awk '{print $1}')"

# 1) apiserver.crt SAN includes the real IP.
SAN="$(openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -text 2>/dev/null \
       | grep -A1 'Subject Alternative Name' | tail -1)"
if ! echo "$SAN" | grep -q "$REAL_IP"; then
    echo "apiserver cert SAN does not include $REAL_IP."
    echo "SAN: $SAN"
    exit 1
fi

# 2) Cluster responds.
if ! timeout 15 kubectl get nodes >/dev/null 2>&1; then
    echo "kubectl get nodes failed. Give it a moment after restarting kubelet, then retry."
    exit 1
fi

# 3) The node is Ready.
if ! kubectl get nodes --no-headers 2>/dev/null | awk '{print $2}' | grep -qx Ready; then
    echo "Node is not Ready yet:"
    kubectl get nodes
    exit 1
fi

# 4) All control plane pods are Running.
NOT_READY=$(kubectl get pods -n kube-system --no-headers 2>/dev/null \
            | awk '$3 != "Running" && $3 != "Completed" {print}')
if [[ -n "$NOT_READY" ]]; then
    echo "Some kube-system pods are not Running:"
    echo "$NOT_READY"
    exit 1
fi

exit 0
