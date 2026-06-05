# Fix a Migrated Kubeadm Cluster

## Scenario

A single-node kubeadm-provisioned Kubernetes cluster was migrated from one
machine to another. `/etc/kubernetes`, `/var/lib/etcd`, and kubelet state
were copied verbatim — but the new host has a **different IP address**, and
the cluster no longer works.

`kubectl get nodes` will fail. Your job is to find every stale reference to
the old IP, fix the apiserver certificate, and bring the cluster back.

## Skills practiced

- Diagnosing a broken control plane (kubelet logs, static pods)
- Scoping the damage with `grep -r`
- Editing kubeadm-managed files safely
- Regenerating the apiserver certificate with `kubeadm init phase certs`
- Verifying the fix end-to-end

## A few facts you'll need

- The "old" machine IP (baked into all the files): **`10.99.99.99`**
- The "new" machine IP (this host) is whatever `hostname -I` shows.
- The cluster is being broken automatically before Step 1 starts. Give it
  ~10 seconds after launch before issuing commands.

## If you get really stuck

A reset script is available:

```
bash /root/reset.sh
```

It restores the cluster to the broken-but-known starting state, so you can
retry from scratch.

Click **START** when you're ready.
