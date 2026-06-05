#!/usr/bin/env bash
# reset.sh — Restore the cluster to the broken-but-known starting state.
# Use if you get stuck or want to practice from scratch.

set -u

if [[ ! -d /root/backup/kubernetes ]]; then
    echo "No backup found at /root/backup/kubernetes. Can't reset."
    exit 1
fi

REAL_IP="$(cat /root/.real-ip)"
FAKE_OLD_IP="$(cat /root/.fake-old-ip)"

echo "Restoring /etc/kubernetes from backup..."
rm -rf /etc/kubernetes
cp -a /root/backup/kubernetes /etc/kubernetes

if [[ -d /root/backup/dot-kube ]]; then
    rm -rf /root/.kube
    cp -a /root/backup/dot-kube /root/.kube
fi

echo "Re-applying the migration breakage..."
sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /etc/kubernetes/manifests/*.yaml
sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /etc/kubernetes/*.conf
[[ -f /root/.kube/config ]] && sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /root/.kube/config

mv /etc/kubernetes/pki/apiserver.crt /etc/kubernetes/pki/apiserver.crt.original 2>/dev/null
mv /etc/kubernetes/pki/apiserver.key /etc/kubernetes/pki/apiserver.key.original 2>/dev/null
kubeadm init phase certs apiserver \
    --apiserver-advertise-address="$FAKE_OLD_IP" \
    >/dev/null 2>&1

systemctl restart kubelet

echo "Done. Cluster is broken again — try the steps from the top."
