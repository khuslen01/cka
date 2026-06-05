# Done — cluster restored

Nice work. You diagnosed a broken-after-migration cluster, fixed every
stale IP reference, regenerated the apiserver certificate, and verified
the control plane came back healthy.

## What to remember for the CKA exam

- **`grep -r <old-ip> /etc/kubernetes/ /root/.kube/`** is your
  scope-of-damage indicator. Run it once at the start; you'll know
  exactly which files need editing.
- **`sed -i "s/OLD/NEW/g" file1 file2 …`** is your fix-it-all hammer.
  Editing files one at a time with vim wastes minutes.
- **`kubeadm init phase certs apiserver --apiserver-advertise-address=<ip>`**
  regenerates only the apiserver cert. It automatically includes the
  service IP, hostname, and the `kubernetes.default.svc.*` DNS SANs.
- **kube-controller-manager and kube-scheduler manifests have no IPs to
  edit** — they reach the apiserver through their kubeconfig files. Knowing
  this saves time and prevents wrong edits.
- **`systemctl restart kubelet`** is what makes kubeadm's manifest edits
  take effect. Static pods are reconciled by the kubelet, not by the
  apiserver — so this works even when the control plane is down.

## Practice it again

Reset and try again from a fresh broken state:

```
bash /root/reset.sh
```

Try to get from "cluster broken" to `kubectl get nodes` showing `Ready`
in under 5 minutes. That's roughly the time budget you'd have for a
similar task in the actual CKA exam.

## Where to go next

Related kubeadm troubleshooting tasks to practice:

- A `kubeadm upgrade` failure (wrong package version / wrong apt repo)
- ETCD certificate expiry — `kubeadm certs renew etcd-server`
- kube-proxy ConfigMap pointing at wrong API endpoint
- Node `NotReady` because of a missing CNI / wrong CIDR

Good luck on the exam.
