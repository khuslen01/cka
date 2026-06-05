# Step 2 — Fix the apiserver certificate

You've fixed the IP references, but `kubectl get nodes` still fails — likely
with a TLS error like:

```
x509: certificate is valid for ..., 10.99.99.99, not <new-ip>
```

That's because the apiserver TLS certificate's **Subject Alternative Name**
list was generated for the old IP. You can confirm it:

```
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -text \
  | grep -A1 "Subject Alternative"
```

## Your task

Regenerate the apiserver certificate so its SAN list includes the current
host IP.

The standard kubeadm way:

```
# Remove the bad cert + key
rm /etc/kubernetes/pki/apiserver.crt /etc/kubernetes/pki/apiserver.key

# Re-create them with the current IP as the advertise address.
# kubeadm will include this IP, the service IP (10.96.0.1), the hostname,
# and the kubernetes.default.svc.* DNS names in the SAN list.
kubeadm init phase certs apiserver \
    --apiserver-advertise-address=$(hostname -I | awk '{print $1}')
```

Then nudge the apiserver to pick up the new cert. The cleanest way is to
restart the kubelet, which restarts all static pods:

```
systemctl restart kubelet
```

Give it ~30 seconds, then:

```
kubectl get nodes
kubectl get pods -n kube-system
```

Both should work.

## Done?

Click **Check** when `kubectl get nodes` returns a `Ready` node.
