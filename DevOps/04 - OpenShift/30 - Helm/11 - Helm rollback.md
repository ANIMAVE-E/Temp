# Helm rollback

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-rollback

Yuvan is an SRE at a food delivery company in Chennai. The menu API, which serves restaurant menus and prices to the app, runs as 10 pods on OpenShift and handles about 2,500 requests a second during the Friday dinner rush. At 7:58 PM one Friday a new release went out through Helm: a new image and a values change that was meant to raise the database connection pool from 50 to 80. A typo set it to 5.

By 8:05 PM, 18% of menu requests were failing as pods waited for database connections. A teammate did what felt fastest: `oc rollout undo deployment/menu-api`. The pods went back to the old image, but they still read the new ConfigMap with a pool of 5. Errors continued. For 35 minutes people tapped on restaurants and saw empty menus, and about 2,400 orders never got placed.

When Yuvan joined the call, the fix took 4 minutes and one command. This lesson is about that command, what it really restores, and what it cannot.

![Map of this topic. A black header node, Helm rollback, points to six parts. What rollback does, an old revision under a new number. Reading history, with history, values and manifest. Running a rollback, flags and hooks. What it cannot undo, data, schema and outside state. Rollback or not, Yuvan's Friday rush. Interview questions, what they really ask.](../images/openshift-helm-rollback/1796031124481-854074479.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What helm rollback Does

> 💡 **In one line**
> 
> `helm rollback` takes the stored manifest and values of an earlier revision of a release, applies them to the cluster again for every resource in the chart, and records that as a brand new revision, so history only ever moves forward.

The syntax is `helm rollback RELEASE [REVISION]`. If you leave out the revision, or pass 0, Helm goes back to the previous one. In production, always name it; "previous" is not always "last good".

Two facts surprise people. First, a rollback does not delete the bad revision; it adds a new one whose description says `Rollback to 21`. Second, it does not render templates again. It reuses the exact manifest and hooks that Helm saved in the release Secret for that revision, with the values that were used then.

That is why Yuvan's rollback worked where `oc rollout undo` did not. The chart owned the Deployment, the ConfigMap, the Service and the Route. Helm put all of them back to revision 21 together, pool size included.

---

## 2. Reading History Before You Roll Back

A rollback is only as good as the revision you pick. Spend one minute looking.

```bash
helm history menu-api -n menu-prod --max 4
```

*Lists recent revisions with status, chart and app version.*

```plaintext
REVISION  UPDATED                   STATUS      CHART           APP VERSION  DESCRIPTION
19        Tue Nov 24 11:02:41 2026  superseded  menu-api-1.8.2  4.11.0       Upgrade complete
20        Wed Nov 25 15:20:18 2026  superseded  menu-api-1.8.2  4.11.1       Upgrade complete
21        Thu Nov 26 16:40:09 2026  superseded  menu-api-1.8.3  4.12.0       Upgrade complete
22        Fri Nov 27 19:58:33 2026  deployed    menu-api-1.9.0  4.13.0       Upgrade complete
```

Revision 21 had run cleanly for a full day. To confirm what made 22 different, Yuvan compared the user supplied values of both revisions.

```bash
helm get values menu-api -n menu-prod --revision 21
helm get values menu-api -n menu-prod --revision 22
```

```plaintext
USER-SUPPLIED VALUES:
db:
  poolSize: 50
image:
  tag: 4.12.0
replicaCount: 10

USER-SUPPLIED VALUES:
db:
  poolSize: 5
image:
  tag: 4.13.0
replicaCount: 10
```

- **helm get manifest --revision N:** prints every rendered object of that revision, useful to grep for one setting.
- **helm diff revision RELEASE A B:** from the helm-diff plugin, shows a line by line diff between two revisions.
- **helm status RELEASE:** shows the current revision and its status.

> **Note**
> 
> Rollback can only reach revisions that still exist. `helm upgrade` keeps 10 revisions by default through `--history-max`; older ones are deleted, and rolling back to one fails.

---

## 3. How a Rollback Runs

![Rollback flow in two rows. First row: helm rollback menu-api 21, then Helm reads revision 21's stored manifest and values, then runs the pre-rollback hooks that were stored with revision 21, highlighted in yellow. Second row: a three way patch brings the live objects back to revision 21, also in yellow, then post-rollback hooks run while Helm waits, and finally revision 23 is deployed with the description Rollback to 21, shown in black.](../images/openshift-helm-rollback/1796031127607-92847177.png)

*Hooks and manifests both come from the revision you roll back to, not from the current chart.*

The patch is the same three way merge that upgrades use: Helm compares the current revision's manifest, the live objects and revision 21's manifest, and sends only the differences. Fields the chart sets go back to revision 21's values. Fields the chart never set, such as an injected sidecar, are left alone.

Hooks matter here too. A pre-upgrade migration Job does *not* run on rollback, because it is not a rollback hook. If you want something to happen on every rollback, annotate it `pre-rollback` or `post-rollback`, and remember it only runs if the revision you roll back to already contained it. Yuvan's chart has a small notice Job:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: {{ .Release.Name }}-rollback-notice
  annotations:
    "helm.sh/hook": post-rollback
    "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: notify
          image: registry.access.redhat.com/ubi9/ubi-minimal:9.6
          command: ["sh", "-c"]
          args:
            - >-
              curl -fsS -X POST -H 'Content-Type: application/json'
              -d "{\"text\":\"menu-api rolled back to revision $REVISION\"}"
              "$WEBHOOK_URL"
          env:
            - name: REVISION
              value: "{{ .Release.Revision }}"
            - name: WEBHOOK_URL
              valueFrom:
                secretKeyRef:
                  name: team-chat-webhook
                  key: url
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*A post-rollback hook that posts to the team chat webhook stored in a Secret.*

Because the hook was rendered when revision 21 was deployed, `.Release.Revision` inside it is 21, which is exactly the revision the message should name.

---

## 4. Running a Rollback

Here is the command Yuvan ran at 8:39 PM, on an OpenShift 4.18 cluster with Helm 3.

```bash
helm rollback menu-api 21 -n menu-prod --wait --timeout 5m --cleanup-on-fail
```

```plaintext
Rollback was a success! Happy Helming!
```

```bash
helm history menu-api -n menu-prod --max 3
```

```plaintext
REVISION  UPDATED                   STATUS      CHART           APP VERSION  DESCRIPTION
21        Thu Nov 26 16:40:09 2026  superseded  menu-api-1.8.3  4.12.0       Upgrade complete
22        Fri Nov 27 19:58:33 2026  superseded  menu-api-1.9.0  4.13.0       Upgrade complete
23        Fri Nov 27 20:39:52 2026  deployed    menu-api-1.8.3  4.12.0       Rollback to 21
```

| Flag | What it does | When to use it |
|---|---|---|
| --wait | Waits until pods and other resources are ready | Always in production, so success means healthy |
| --timeout | How long to wait, default 5m0s | Longer for slow starting apps |
| --cleanup-on-fail | Deletes new resources created by a failed rollback | Keeps a failed attempt from leaving junk |
| --no-hooks | Skips pre-rollback and post-rollback hooks | Only when a hook itself is broken |
| --dry-run | Simulates the rollback without changing anything | Checking a revision before using it |
| --force | Replaces resources instead of patching | Last resort; it can delete and recreate objects |

Yuvan turned this into a script so the steps do not depend on memory at 8 PM on a Friday.

```bash
#!/usr/bin/env bash
set -euo pipefail

RELEASE="${1:?usage: rollback.sh RELEASE NAMESPACE REVISION}"
NAMESPACE="${2:?usage: rollback.sh RELEASE NAMESPACE REVISION}"
TARGET="${3:?usage: rollback.sh RELEASE NAMESPACE REVISION}"

CURRENT=$(helm status "$RELEASE" -n "$NAMESPACE" -o json | jq -r '.version')
echo "Rolling $RELEASE back from revision $CURRENT to $TARGET"

helm diff revision "$RELEASE" "$CURRENT" "$TARGET" --namespace "$NAMESPACE"

helm rollback "$RELEASE" "$TARGET" \
  --namespace "$NAMESPACE" \
  --wait \
  --timeout 5m \
  --cleanup-on-fail

helm history "$RELEASE" -n "$NAMESPACE" --max 3
oc rollout status deployment/"$RELEASE" -n "$NAMESPACE" --timeout=120s
```

*rollback.sh: show the diff, roll back, confirm the history and the rollout.*

A rollback is also the clean way out of a release stuck in `pending-upgrade` after a killed pipeline. Roll back to the last `deployed` revision and the release is usable again. And remember that `helm upgrade --atomic` already does an automatic rollback when an upgrade fails to become ready.

---

## 5. What a Rollback Cannot Undo

Helm rolls back Kubernetes objects. Anything outside those objects stays where it is.

| Thing | Rolled back? | What to do |
|---|---|---|
| Deployments, Services, Routes, ConfigMaps in the chart | Yes | This is what rollback is for |
| Database schema changed by a migration hook | No | Write migrations old code can live with |
| Data written by the new version | No | Plan data fixes separately |
| Data inside PersistentVolumes | No | Use backups or volume snapshots |
| Hook resources and objects made outside the chart | No, they are not part of the release | Clean them up by hand if needed |
| Changes in external systems, DNS, queues, cloud | No | Make them backward compatible |
| Revisions older than --history-max | Gone | Raise history-max on critical releases |

> 💡 **Make rollback safe before you need it**
> 
> The trick is the expand and contract pattern. Add new columns or tables in one release while old code ignores them, switch the code in the next release, and remove old columns only after that. Then any single release can be rolled back without the database fighting the code.

Yuvan's bad release had no migration, only a values typo, so rolling back was completely safe. Had 4.13.0 dropped a column that 4.12.0 reads, rolling back would have made things worse, and fixing forward would have been the right call.

---

## 6. Rollback, Rollout Undo or Git Revert

![Decision tree for a bad release. Start: bad release in production, shown in black. First question: did it change schema or data? If yes and not compatible, fix forward by shipping a corrected version, shown in grey. If no, or the change is compatible, second question: who applies the chart? If the Helm CLI or a pipeline, use helm rollback to the last good revision, highlighted in yellow. If Argo CD applies it from Git, use git revert and let Argo CD sync.](../images/openshift-helm-rollback/1796031129171-506528174.png)

*Pick the undo that matches whoever owns the resources.*

| Method | What it restores | Side effect |
|---|---|---|
| helm rollback | Every object in the chart, with that revision's values | New revision recorded; Helm and cluster agree |
| oc rollout undo deployment/NAME | Only the Deployment's pod template | ConfigMaps stay new; Helm does not know, so drift |
| git revert with OpenShift GitOps | Whatever Git describes, synced by Argo CD | Git history is the record; no Helm revisions exist |

With OpenShift GitOps, Argo CD renders the chart itself and applies plain manifests, so `helm list` shows no release and `helm rollback` has nothing to work with. There, a revert commit is the rollback. That flow is covered in Helm with GitOps.

---

## 7. Common Myths

**✅ Pros**

- Reality: rollback creates a new revision; the bad one stays in history.
- Reality: it restores Kubernetes objects only; data and schemas stay as they are.
- Reality: it reuses stored manifests and hooks, without rendering the current chart.
- Reality: oc rollout undo touches one Deployment and leaves Helm out of sync.

**❌ Cons**

- Myth: rollback deletes the bad revision as if it never happened.
- Myth: rollback also restores the database to how it was.
- Myth: rollback renders the chart again with today's templates.
- Myth: oc rollout undo and helm rollback do the same thing.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc rollout undo on a Helm release | Config stays new and Helm drifts from the cluster | Use helm rollback for Helm managed apps |
| Running helm rollback with no revision | Previous revision may also be bad | Read helm history and name the last good one |
| Rolling back after a breaking migration | Old code fails against the new schema | Use expand and contract, or fix forward |
| Rolling back without --wait | Command says success while pods still crash | Add --wait and a realistic --timeout |
| Keeping default history on critical apps | The good revision is pruned when you need it | Set --history-max higher on those releases |
| Running the next upgrade without the values file | The bad values return | Fix values in Git before upgrading again |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does helm rollback do? | Reapplies a stored revision's manifest and values, records a new revision |
| Does rollback restore the database? | No; schemas, data and PV contents stay; expand and contract migrations |
| helm rollback versus oc rollout undo? | Whole chart versus one Deployment; drift and ConfigMaps |
| Which hooks run on rollback? | pre-rollback and post-rollback, taken from the target revision |
| How do you roll back with Argo CD? | git revert and sync; helm rollback has no release to act on |
| Release stuck in pending-upgrade? | Roll back to the last deployed revision |

#### A weak answer and a strong one

> If a deployment breaks I run helm rollback and it goes back to the old version.

> I check helm history and helm get values for the last good revision, then run helm rollback with that revision number, --wait and a timeout. It reapplies every object in the chart with that revision's values and records a new revision. It does not touch the database, so our migrations follow expand and contract. Once a teammate used oc rollout undo instead; the ConfigMap stayed broken for 35 minutes until helm rollback fixed it in 4.

---

## 10. Try This Today

Free on a Red Hat Developer Sandbox or a local OpenShift Local or kind cluster, in about 20 minutes.

- **Create three revisions:** `helm create rb`, install it with `--set image.repository=nginxinc/nginx-unprivileged --set image.tag=1.27-alpine --set service.port=8080`, then upgrade twice with `--reuse-values` and different `replicaCount` values.
- **Break it:** upgrade once more with `--reuse-values --set image.tag=does-not-exist` and watch pods fail to pull the image.
- **Investigate:** run `helm history rb` and `helm get values rb --revision 3`.
- **Roll back:** `helm rollback rb 3 --wait`, then `helm history rb` again and notice the new revision and its description.
- **Compare:** break it again and try `oc rollout undo deployment/rb`, then run `helm get manifest rb` and spot what Helm still believes is deployed.

---

## 11. Key Takeaways

- helm rollback reapplies a stored revision's manifest and values for every object in the chart and records it as a new revision.
- Always read helm history and name the target revision; previous is not always last good.
- Rollback reuses stored manifests and hooks; only pre-rollback and post-rollback hooks run.
- Data, schemas, PV contents and external systems are not rolled back, so design migrations with expand and contract.
- Use helm rollback for Helm releases, git revert for GitOps, and avoid oc rollout undo on either.
- Next up is **Helm secrets**, which covers how to keep passwords and keys out of plain values files while still deploying them with Helm.
