# Step 1 — Fix the stale IP references

The cluster is broken. Confirm it for yourself:

```
kubectl get nodes
systemctl status kubelet
```

Both should show errors involving the old IP `10.99.99.99`.

## Your task for this step

1. Find every file under `/etc/kubernetes/` and `/root/.kube/` that still
   references the old IP `10.99.99.99`.
2. Replace each occurrence with the new (current) machine IP. Find it with:
   ```
   hostname -I
   ```
3. Restart the kubelet so the static pod manifests are re-read:
   ```
   systemctl restart kubelet
   ```

## Useful commands

```
grep -rn "10.99.99.99" /etc/kubernetes/ /root/.kube/
cat /root/MIGRATION_NOTES.txt
journalctl -u kubelet -n 30 --no-pager
crictl ps                    # see which static pods are up
```

## What "done" looks like for this step

- No occurrences of `10.99.99.99` anywhere under `/etc/kubernetes/` or
  `/root/.kube/`.
- The kubelet has been restarted at least once after the edits.

The apiserver may still not be fully usable after this step — that's
expected. Step 2 covers the certificate problem.

Click **Check** when you think you're done.
