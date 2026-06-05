# CKA Killercoda Labs

Hands-on CKA practice scenarios that run on free
[Killercoda](https://killercoda.com) playgrounds. Each scenario folder is a
self-contained Killercoda scenario — push this repo to GitHub, connect it to
your Killercoda creator account, and you can launch any scenario in a real
kubeadm cluster in your browser.

## Scenarios in this repo

| Folder | What it teaches |
|---|---|
| `cluster-migration/` | Fix a kubeadm cluster that's broken because the machine was migrated to a new IP. Includes the apiserver certificate problem. |

## How to use these in Killercoda

### 1. Push this repo to GitHub

Create a new public GitHub repo (e.g. `cka-killercoda-labs`) and push the
contents of this folder to it.

```bash
git init
git add .
git commit -m "Initial CKA labs"
git branch -M main
git remote add origin https://github.com/<your-username>/cka-killercoda-labs.git
git push -u origin main
```

### 2. Connect the repo to your Killercoda creator account

1. Go to https://killercoda.com and sign in with GitHub.
2. Open your creator dashboard: https://killercoda.com/creator
3. Click **"Add Git Repository"** and paste your repo URL.
4. Killercoda will scan the repo, find each folder that contains an
   `index.json`, and publish it as a scenario.

Each scenario's URL will be:

```
https://killercoda.com/<your-killercoda-username>/scenario/<folder-name>
```

So `cluster-migration` becomes:

```
https://killercoda.com/<your-killercoda-username>/scenario/cluster-migration
```

### 3. Launch and practice

Open the scenario URL, click **START**, wait ~30 seconds for the kubeadm
cluster to provision and the break script to run, then work through the
steps. The verifier checks your fix automatically.

## How a scenario is structured

Killercoda reads `index.json` in each scenario folder. The relevant fields:

```json
{
    "title": "...",
    "description": "...",
    "details": {
        "intro":  { "text": "intro.md",  "background": "intro_background.sh" },
        "steps":  [ { "text": "step1.md", "verify": "step1_verify.sh" }, ... ],
        "finish": { "text": "finish.md" }
    },
    "backend": { "imageid": "kubernetes-kubeadm-1node" }
}
```

- **`intro_background.sh`** runs invisibly on the host as soon as the
  playground is ready. For the migration scenario, this is what breaks
  the cluster.
- **`step*.md`** is the markdown the student sees.
- **`step*_verify.sh`** runs when the student clicks **Check**. Exit 0 =
  pass, non-zero = fail (stdout is shown to the student).
- **`finish.md`** is the post-completion summary.
- **`backend.imageid`** picks the playground. `kubernetes-kubeadm-1node`
  gives a real single-node kubeadm cluster.

## Adding your own scenarios

Copy `cluster-migration/` to a new folder, edit `index.json` and the markdown
files, and push. Killercoda will pick up the new scenario automatically.

## Local development

You don't need Killercoda to test logic. The shell scripts run on any
Ubuntu kubeadm cluster — Multipass VMs, kind clusters with extra setup, or
your own VPS. To test the break-and-fix loop without Killercoda, spin up a
single-node kubeadm cluster, run `intro_background.sh`, and try the fix.
