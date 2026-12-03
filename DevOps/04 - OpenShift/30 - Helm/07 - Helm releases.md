# Helm releases

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-releases

Aarav was an SRE at a food delivery company in Hyderabad. The payments API ran on OpenShift and was deployed with Helm from a CI pipeline. The pipeline job had a 10 minute timeout, which nobody had looked at in a year. On a Monday at 9:14 PM, right in the dinner peak, a slow image pull pushed an upgrade past those 10 minutes. The CI runner killed the job while Helm was still in the middle of the upgrade.

Twenty minutes later a developer pushed a hotfix for a payment retry bug. The pipeline failed instantly with `another operation (install/upgrade/rollback) is in progress`. Nothing was running. Aarav spent 35 minutes searching while about 2,400 orders hit the retry bug. Nobody on the call could answer two basic questions: which revision was actually live, and which values had it been deployed with? Both answers had been sitting in the cluster the whole time, inside the Helm release.

![Map of this topic. A black header node, Helm releases, points to a dashed box with six parts. What a release is, chart, values and name, and release states, deployed, failed and pending, are yellow. Where Helm stores it, one Secret per revision, inspect commands, list, status, history and get, and Aarav's stuck release and the clean fix are white. Interview questions, what they really ask, is grey.](../images/openshift-helm-releases/1796030575032-840402238.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Helm Release Is

> 💡 **In one line**
> 
> A Helm release is one installed instance of a chart in a namespace, identified by a release name, and every install, upgrade or rollback of it creates a new numbered revision that Helm records in the cluster.

A chart is a package. A release is that package running somewhere with a name. You can install the same chart many times: `payments-api` in the `payments` namespace and `payments-api-canary` next to it are two releases of one chart, each with its own values and history.

- **Release name:** unique inside a namespace. The same name can exist in another namespace as a separate release.
- **Revision:** a counter that starts at 1 on install and goes up by one on every upgrade or rollback.
- **Release record:** what Helm stores for each revision: the chart, the values you supplied, the rendered manifest and the status.

This is what makes Helm more than a YAML generator. Plain `oc apply` forgets what it did. Helm remembers every revision, so you can ask what changed and go back.

---

## 2. Where Helm Stores a Release

Helm 3 and later keep no server component. Release records are stored as Secrets in the release's own namespace, one Secret per revision, by default.

![How a release is recorded, top to bottom. helm upgrade --install for payments-api, revision 8, leads to Helm rendering the chart from templates plus merged values, in yellow. That produces two things side by side in a dashed box: the Kubernetes objects, a Deployment, Service and Route, and the release record, a Secret named for payments-api version 8, in yellow. Both live in the namespace payments, shown in black, so the objects and their history sit together.](../images/openshift-helm-releases/1796030576669-15649014.png)

*One upgrade writes your objects and a new release record into the same namespace.*

```bash
oc get secrets -n payments -l owner=helm,name=payments-api
```

*Helm labels its release Secrets with owner=helm and the release name, so this lists every stored revision.*

On an OpenShift 4 cluster the output looks like this; your ages will differ.

```plaintext
NAME                                 TYPE                 DATA   AGE
sh.helm.release.v1.payments-api.v6   helm.sh/release.v1   1      5d5h
sh.helm.release.v1.payments-api.v7   helm.sh/release.v1   1      3d7h
sh.helm.release.v1.payments-api.v8   helm.sh/release.v1   1      41m
```

Each Secret holds the release as compressed, encoded JSON. You never edit it by hand in normal work; the `helm` commands read it for you. The objects Helm creates also carry the annotations `meta.helm.sh/release-name` and `meta.helm.sh/release-namespace` and the label `app.kubernetes.io/managed-by: Helm`, which is how Helm knows it owns them.

> **Note**
> 
> Because the record is a Secret in the namespace, anyone who can read Secrets there can read your release values. Never put plain passwords in values files; that is covered in Helm secrets later in this module.

---

## 3. Commands to Inspect a Release

| Command | What it tells you | When you reach for it |
|---|---|---|
| helm list -n payments | Releases that are deployed or failed | Quick look at what is installed |
| helm list -A --all | Every release in every namespace, in any state | Finding stuck or uninstalled releases |
| helm status payments-api -n payments | Current revision, state, last deploy time and notes | Is the latest revision healthy? |
| helm history payments-api -n payments | Every stored revision with status and description | What changed and when |
| helm get values payments-api -n payments | Values you supplied for the current revision | Which settings are live right now |
| helm get manifest payments-api -n payments | The exact YAML Helm applied | Comparing with what is running |

Every `helm get` command also takes `--revision N`, so you can see the values or manifest of any older revision still in history.

```bash
helm list -n payments --all
```

*The --all flag matters. Without it, releases in a pending state are hidden.*

```plaintext
NAME          NAMESPACE  REVISION  UPDATED                                STATUS           CHART               APP VERSION
payments-api  payments   8         2026-11-30 21:14:37.512893 +0530 IST   pending-upgrade  payments-api-3.2.1  4.8.2
```

```bash
helm get values payments-api -n payments --revision 7
```

```plaintext
USER-SUPPLIED VALUES:
image:
  tag: 4.8.1
replicaCount: 4
```

---

## 4. Release States

Every revision has a status. Most of the time you only see two of them, but the rest explain almost every confusing Helm error.

| Status | Meaning | What to do |
|---|---|---|
| deployed | The live revision; only one at a time | Nothing, this is the goal |
| superseded | An older revision replaced by a newer one | Keep it; rollback can use it |
| failed | The install or upgrade returned an error | Read the error, fix, upgrade or roll back |
| pending-install, pending-upgrade, pending-rollback | An operation started and has not finished | Wait, or recover if the process died |
| uninstalling | helm uninstall is running | Wait for it to finish |
| uninstalled | Removed but history kept with --keep-history | Roll back to restore, or clean up |

---

## 5. Revisions and History

```bash
helm history payments-api -n payments --max 4
```

```plaintext
REVISION  UPDATED                   STATUS           CHART               APP VERSION  DESCRIPTION
5         Fri Nov 20 11:20:41 2026  superseded       payments-api-3.1.0  4.7.0        Upgrade complete
6         Wed Nov 25 16:05:09 2026  superseded       payments-api-3.1.2  4.7.2        Upgrade complete
7         Fri Nov 27 14:02:11 2026  deployed         payments-api-3.2.0  4.8.1        Upgrade complete
8         Mon Nov 30 21:14:37 2026  pending-upgrade  payments-api-3.2.1  4.8.2        Preparing upgrade
```

Read it from the bottom. Revision 8 started and never finished, so it still says *Preparing upgrade*. Revision 7 is still marked deployed, which means its objects were the last complete state. Revisions 1 to 4 are gone because `helm upgrade` keeps only 10 revisions by default; set `--history-max` to change that, or 0 for no limit.

---

## 6. Aarav's Stuck Release, Fixed Properly

Helm marks a revision as pending before it applies anything, and only changes it to deployed or failed at the end. If the Helm process is killed in between, nobody is left to update the status. The next upgrade sees a pending revision and refuses to run.

![Lifecycle of an upgrade, top to bottom. helm upgrade starts and revision 8 is created. It moves to pending-upgrade while objects are applied, in yellow. Three outcomes branch from it. On success, revision 8 is deployed and revision 7 becomes superseded, in black. On error, revision 8 is failed and you fix and upgrade again. If the process is killed, the release is stuck in pending and the next upgrade is refused, in grey. From the stuck state, helm rollback to 7 creates revision 9, which is deployed, in black.](../images/openshift-helm-releases/1796030577894-363104171.png)

*A killed Helm process is the usual cause of a stuck release, and a rollback is the clean way out.*

```plaintext
Error: UPGRADE FAILED: another operation (install/upgrade/rollback) is in progress
```

1. **Confirm nothing is running:** check that no pipeline or teammate has a Helm command in progress for this release.
2. **See the real state:** `helm history payments-api -n payments` shows revision 8 as pending-upgrade and revision 7 as the last deployed.
3. **Check the live values:** `helm get values payments-api -n payments --revision 7` confirms what good looks like.
4. **Roll back:** `helm rollback payments-api 7 -n payments --wait` creates revision 9 as a copy of 7 and clears the pending state.
5. **Ship the hotfix:** run the normal upgrade again; it becomes revision 10.
6. **Last resort only:** if rollback also refuses, delete just the pending record with `oc delete secret sh.helm.release.v1.payments-api.v8 -n payments`, never the older ones.

---

## 7. Deploying Releases Safely From CI

The root cause was a CI timeout shorter than the time Helm needed. Aarav changed the workflow so Helm always finishes on its own terms.

```yaml
name: deploy-payments-api

on:
  push:
    branches: [main]

concurrency:
  group: helm-payments-api
  cancel-in-progress: false

jobs:
  deploy:
    runs-on: ubuntu-latest
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v4

      - uses: redhat-actions/openshift-tools-installer@v1
        with:
          oc: "4"

      - uses: redhat-actions/oc-login@v1
        with:
          openshift_server_url: ${{ secrets.OCP_SERVER }}
          openshift_token: ${{ secrets.OCP_TOKEN }}

      - name: Upgrade the release
        run: |
          helm upgrade --install payments-api ./charts/payments-api \
            --namespace payments \
            -f charts/payments-api/values-prod.yaml \
            --wait --timeout 10m \
            --history-max 20
```

*.github/workflows/deploy.yml: Helm's own timeout (10 minutes) is now shorter than the job timeout (20), and the concurrency group stops two deploys of this release from overlapping.*

- **--wait --timeout 10m:** Helm waits for pods to be ready and, if they are not ready in time, marks the revision failed itself instead of being killed.
- **concurrency:** a second push waits in a queue instead of starting a parallel upgrade of the same release.
- **--history-max 20:** keeps enough revisions to look back two or three weeks.

A small check also runs every morning and alerts the team if any release is stuck.

```bash
#!/usr/bin/env bash
set -euo pipefail

stuck=$(helm list --all-namespaces --pending --short)

if [[ -n "$stuck" ]]; then
  echo "Releases stuck in a pending state:"
  echo "$stuck"
  exit 1
fi

echo "No pending releases"
```

*check-pending.sh: --pending filters to pending releases and --short prints only their names.*

> 💡 **What changed for Aarav**
> 
> The next time an image pull was slow, Helm hit its own 10 minute timeout, marked revision 12 as failed and exited cleanly. The pipeline went red, the team read helm history, fixed the image and upgraded again in 6 minutes. No stuck release, no guessing which values were live.

---

## 8. Common Myths

**✅ Pros**

- Reality: release history lives in Secrets inside the namespace, readable with helm history at any time.
- Reality: a rollback creates a new revision, so history only ever grows forward.
- Reality: the same chart can run as many releases, each with its own name and values.
- Reality: a stuck pending release is usually fixed with helm rollback, not by deleting everything.

**❌ Cons**

- Myth: Helm keeps release history on your laptop.
- Myth: a rollback deletes the bad revision from history.
- Myth: one chart can only be installed once per cluster.
- Myth: a stuck release means you must uninstall and reinstall.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| CI timeout shorter than Helm's work | The job is killed mid upgrade and the release gets stuck | Use --wait --timeout below the job timeout |
| Running helm list without --all | Pending releases are hidden and look missing | Use helm list --all when debugging |
| Deleting all release Secrets | Helm forgets the release and cannot manage its objects | Delete only the single pending record, as a last resort |
| Forgetting -n on every command | Helm looks in the wrong namespace and says release not found | Always pass -n or set the oc project |
| Huge history with no limit | Hundreds of Secrets slow down Helm and etcd | Keep --history-max around 10 to 20 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between a chart and a release? | Chart is the package; release is a named install in a namespace with revisions |
| Where does Helm 3 store release data? | Secrets of type helm.sh/release.v1 in the release namespace, one per revision |
| How do you see which values are live? | helm get values, with --revision for older ones |
| What does another operation is in progress mean? | A pending revision, usually from a killed process; fix with rollback |
| What happens to revision numbers on rollback? | A new revision is created as a copy of the target |

#### A weak answer and a strong one

> A release is when you install a chart. You can see it with helm list.

> A release is a named install of a chart in a namespace. Every install, upgrade or rollback adds a revision, and Helm stores each one as a Secret of type helm.sh/release.v1 in that namespace, with the chart, values and rendered manifest. I use helm history and helm get values to see what changed. Once a CI job killed Helm mid upgrade and left the release in pending-upgrade; I rolled back to the last deployed revision and fixed the pipeline so Helm's timeout was shorter than the job's.

The strong answer explains storage, names the commands, and ends with a real recovery story.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or any local cluster, with Helm on your laptop.

- **Install twice:** `helm create demo`, then `helm install demo-a ./demo` and `helm install demo-b ./demo --set replicaCount=2`.
- **Upgrade and inspect:** run `helm upgrade demo-a ./demo --set replicaCount=3`, then `helm history demo-a` and `helm get values demo-a --revision 1`.
- **Find the records:** run `oc get secrets -l owner=helm` and match each Secret to a revision.
- **Roll back:** run `helm rollback demo-a 1` and check that history now shows revision 3.
- **Clean up:** run `helm uninstall demo-a demo-b`.

---

## 12. Key Takeaways

- A release is a named install of a chart in a namespace, and every change adds a revision.
- Helm stores each revision as a Secret of type helm.sh/release.v1 in the release namespace.
- helm list --all, helm history and helm get values answer what is live and what changed.
- A killed Helm process leaves a pending revision; roll back instead of deleting everything.
- Give Helm its own --wait --timeout shorter than the CI job timeout, and never run parallel upgrades.
- Next up is **Helm repositories**, which explains where charts come from and how to add, search, pull and publish them, including OCI registries.
