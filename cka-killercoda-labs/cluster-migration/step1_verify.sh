#!/usr/bin/env bash
# step1_verify.sh — Pass iff: no stale IPs, and all kubeadm files reference
# the current host IP.

set -u
FAKE_OLD_IP="$(cat /root/.fake-old-ip 2>/dev/null || echo 10.99.99.99)"
REAL_IP="$(hostname -I | awk '{print $1}')"

# 1) No occurrence of the old IP under kubeadm-managed paths.
if grep -rq "$FAKE_OLD_IP" /etc/kubernetes/ /root/.kube/ 2>/dev/null; then
    echo "Still found '$FAKE_OLD_IP' under /etc/kubernetes/ or /root/.kube/."
    grep -rn "$FAKE_OLD_IP" /etc/kubernetes/ /root/.kube/ 2>/dev/null | head -5
    exit 1
fi

# 2) kube-apiserver manifest references the new IP.
if ! grep -q -- "--advertise-address=$REAL_IP" /etc/kubernetes/manifests/kube-apiserver.yaml; then
    echo "kube-apiserver.yaml does not advertise $REAL_IP."
    exit 1
fi

# 3) etcd manifest references the new IP in the four peer/client URL flags.
for flag in advertise-client-urls initial-advertise-peer-urls listen-peer-urls initial-cluster; do
    if ! grep -q -- "--$flag=.*$REAL_IP" /etc/kubernetes/manifests/etcd.yaml; then
        echo "etcd.yaml: --$flag does not reference $REAL_IP."
        exit 1
    fi
done

# 4) All four kubeconfigs point at https://<real_ip>:6443.
for f in /etc/kubernetes/admin.conf \
         /etc/kubernetes/kubelet.conf \
         /etc/kubernetes/controller-manager.conf \
         /etc/kubernetes/scheduler.conf; do
    if ! grep -q "server: https://$REAL_IP:6443" "$f"; then
        echo "$f does not point at https://$REAL_IP:6443"
        exit 1
    fi
done

# 5) /root/.kube/config (if present) points at the new IP.
if [[ -f /root/.kube/config ]]; then
    if ! grep -q "server: https://$REAL_IP:6443" /root/.kube/config; then
        echo "/root/.kube/config does not point at https://$REAL_IP:6443"
        exit 1
    fi
fi

# 6) Kubelet has been restarted since the edits (heuristic: uptime < 5 min OK
#    since the original break also restarted it). We can't easily detect a
#    student restart vs the setup restart, so we just confirm kubelet is up.
if ! systemctl is-active --quiet kubelet; then
    echo "kubelet is not active. Try: systemctl restart kubelet"
    exit 1
fi

exit 0
