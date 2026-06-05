#!/usr/bin/env bash
# intro_background.sh
#
# Runs invisibly before the scenario starts. Breaks the kubeadm cluster
# migration-style: replaces the real host IP with a fake "old" IP throughout
# kubeadm-managed files AND regenerates the apiserver TLS cert so its SAN
# list contains the fake old IP only. After this script finishes, the
# cluster will not work until the student fixes both.

set -u

# Wait for the kubeadm playground to finish provisioning.
for i in $(seq 1 60); do
    if kubectl get nodes 2>/dev/null | grep -qE 'Ready|NotReady'; then
        break
    fi
    sleep 2
done

REAL_IP="$(hostname -I | awk '{print $1}')"
FAKE_OLD_IP="10.99.99.99"

# Persist these so verify scripts can read them.
echo "$REAL_IP"      > /root/.real-ip
echo "$FAKE_OLD_IP"  > /root/.fake-old-ip

# Take a backup so reset.sh can restore.
mkdir -p /root/backup
cp -a /etc/kubernetes /root/backup/kubernetes
cp -a /root/.kube     /root/backup/dot-kube 2>/dev/null || true

# 1. Replace the real IP with the fake old IP everywhere kubeadm wrote it.
sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /etc/kubernetes/manifests/*.yaml
sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /etc/kubernetes/*.conf
[[ -f /root/.kube/config ]] && sed -i "s/$REAL_IP/$FAKE_OLD_IP/g" /root/.kube/config

# 2. Regenerate the apiserver TLS cert with the fake old IP as its SAN.
mv /etc/kubernetes/pki/apiserver.crt /etc/kubernetes/pki/apiserver.crt.original
mv /etc/kubernetes/pki/apiserver.key /etc/kubernetes/pki/apiserver.key.original
kubeadm init phase certs apiserver \
    --apiserver-advertise-address="$FAKE_OLD_IP" \
    >/dev/null 2>&1

# 3. Kick kubelet so the broken state takes effect.
systemctl restart kubelet

# 4. Leave a breadcrumb for the student.
cat > /root/MIGRATION_NOTES.txt <<EOF
Machine migration notes
=======================
Old machine IP (baked into all kubeadm files): $FAKE_OLD_IP
New machine IP (this host, run 'hostname -I'): $REAL_IP

Symptoms you should see:
  kubectl get nodes              -> connection refused / TLS error
  systemctl status kubelet       -> running but failing to reach apiserver
  crictl ps                      -> apiserver may be down or crashlooping
EOF

exit 0
