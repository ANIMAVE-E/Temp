# oc edit

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-edit

Yuvan was a site reliability engineer at a payments startup in Chennai. The team's `payments-webhook` service ran on OpenShift 4.16 with four pods, each capped at 512Mi of memory. On the first evening of a big festive sale, traffic jumped to roughly 3,000 webhook calls a minute, and the pods started dying with `OOMKilled`. In 20 minutes they restarted 23 times between them, and merchants began seeing delayed payment confirmations.

Yuvan ran `oc edit deployment payments-webhook`, changed the memory limit to 1Gi, saved, and watched new pods roll out. The restarts stopped by 9:10 PM and everyone went to bed happy. At 11 AM the next day the CI pipeline ran `oc apply` for an unrelated config change, quietly put the limit back to 512Mi, and the OOMKills returned in the middle of the sale. The fix had lived only in the cluster, never in Git. This lesson is about using `oc edit` well, including knowing when not to rely on it.

![Map of this topic. A black header node reads oc edit and points to six parts. What oc edit does, live YAML in your editor. Drift and GitOps, why edits get undone. The edit loop, open, change, save and patch. Yuvan's memory limit, fixed twice in one week. What you cannot edit, immutable fields and pods. Interview questions, what they really ask.](../images/openshift-oc-edit/1796027215327-925258424.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc edit Does

> 💡 **In one line**
> 
> `oc edit` downloads the live version of an object from the cluster, opens it as YAML in your text editor, and when you save and quit it sends your changes back to the API server as an update.

You met `oc create` and `oc apply`, which push a file from your disk to the cluster. `oc edit` works the other way round. There is no file on your disk to start with. The cluster's current copy is the starting point, including fields OpenShift added itself such as `status`, `uid`, `resourceVersion` and default values.

That makes it the fastest way to change one or two fields on a running object during an incident or while learning. It also makes it easy to create a gap between what is running and what your team keeps in Git, which is exactly what happened to Yuvan.

> oc edit changes the cluster, not the source of truth. If you edit live, you also owe Git a commit.

---

## 2. The Basic Edit Loop

The syntax is `oc edit TYPE NAME` or `oc edit TYPE/NAME`. The outputs below are from an OpenShift 4.16 cluster; names and versions on yours will differ.

```bash
oc edit deployment payments-webhook -n payments-prod
```

*Opens the live Deployment in your editor.*

The editor shows a header like this, followed by the full object. Lines starting with `#` are ignored when you save.

```yaml
# Please edit the object below. Lines beginning with a '#' will be ignored,
# and an empty file will abort the edit. If an error occurs while saving this file will be
# reopened with the relevant failures.
#
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-webhook
  namespace: payments-prod
  resourceVersion: "48213377"
spec:
  replicas: 4
  selector:
    matchLabels:
      app: payments-webhook
  template:
    metadata:
      labels:
        app: payments-webhook
    spec:
      containers:
        - name: webhook
          image: image-registry.openshift-image-registry.svc:5000/payments-prod/payments-webhook:2.14.0
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*A trimmed view. Yuvan changed only `limits.memory` from 512Mi to 1Gi.*

Save and quit the editor. `oc` compares your version with the one it downloaded, builds a patch of just the differences and sends it.

```plaintext
deployment.apps/payments-webhook edited
```

If you quit without changing anything, nothing is sent:

```plaintext
Edit cancelled, no changes made.
```

Because the change was in the pod template, the Deployment starts a normal rolling update. You can follow it with `oc rollout status deployment/payments-webhook -n payments-prod`.

---

## 3. Inside the Edit Loop

![The oc edit loop from top to bottom. oc edit deployment payments-webhook. oc fetches the live object and writes a temp YAML file. Your editor opens, vi, nano or VS Code, highlighted in yellow. You save and quit and oc builds a patch. The API server validates the schema and immutable fields, highlighted in yellow. Two outcomes follow: valid, the object is edited and a rollout starts if the template changed, shown in black; or invalid, the editor reopens with errors shown at the top, shown in grey.](../images/openshift-oc-edit/1796027216408-900232228.png)

*If the API server rejects your change, oc reopens the editor so you can fix it instead of losing your work.*

- **Fetch:** oc reads the object with a GET, exactly like `oc get -o yaml`, and writes it to a temporary file.
- **Edit:** your editor opens that file. Nothing reaches the cluster until you save and quit.
- **Patch:** oc diffs the before and after copies and sends only what changed.
- **Validate:** the API server checks the schema, admission rules, quotas and immutable fields.
- **Conflict check:** if someone else changed the object while your editor was open, the update can be rejected with `the object has been modified`. Run `oc edit` again to get the newer copy.

---

## 4. Choosing Your Editor and Format

By default `oc edit` uses `vi` on Linux and macOS and Notepad on Windows. Set `OC_EDITOR` or `EDITOR` to change it.

```bash
export OC_EDITOR="nano"
export OC_EDITOR="code --wait"
oc edit deployment payments-webhook -o json -n payments-prod
```

*`code --wait` makes VS Code block until you close the tab, which oc needs. `-o json` opens the object as JSON instead of YAML.*

| Flag or setting | What it does | When it helps |
|---|---|---|
| OC_EDITOR or EDITOR | Picks the editor program | You prefer nano or VS Code over vi |
| -o json | Edits in JSON instead of YAML | Deeply nested fields or copying from JSON docs |
| -n PROJECT | Edits in that project, not the current one | Always, to avoid editing the wrong environment |
| --save-config | Records the result in the last applied annotation | When the object will later be managed with oc apply |
| --windows-line-endings | Uses CRLF line endings | Editing from Windows tools that expect CRLF |

---

## 5. When the Save Fails

Validation errors are where most beginners panic. Say Yuvan typos the memory value as `1Gb` instead of `1Gi`. After saving, the editor reopens with the error at the top:

```yaml
# Please edit the object below. Lines beginning with a '#' will be ignored,
# and an empty file will abort the edit. If an error occurs while saving this file will be
# reopened with the relevant failures.
#
# deployments.apps "payments-webhook" was not valid:
# * quantities must match the regular expression '^([+-]?[0-9.]+)([eEinumkKMGTP]*[-+]?[0-9]*)$'
#
apiVersion: apps/v1
kind: Deployment
```

*The top of the reopened file. The exact wording of the error differs a little between oc versions.*

Fix the value and save again. If you quit instead, oc keeps a copy of your work so it is not lost:

```plaintext
A copy of your changes has been stored to "/tmp/kubectl-edit-2847193650.yaml"
error: Edit cancelled, no valid changes were saved.
```

You can fix that file and push it with `oc replace -f /tmp/kubectl-edit-2847193650.yaml` or `oc apply -f`.

---

## 6. What You Cannot Edit

Some fields are fixed once an object exists, and the API server rejects changes to them.

| Object | Field | What to do instead |
|---|---|---|
| Pod | Almost all of spec, such as env, resources and ports | Edit the Deployment or StatefulSet that owns it |
| Deployment | spec.selector | Create a new Deployment with the new selector |
| Service | spec.clusterIP once assigned | Delete and recreate the Service |
| PersistentVolumeClaim | storageClassName, accessModes | Create a new PVC and copy data |
| Any object | metadata.name, metadata.namespace, uid | Create a new object with the right name |

Editing a pod directly is a classic trap. Even when an allowed change like the image succeeds, the pod is replaced the next time its ReplicaSet recreates it, and your change disappears with it. Edit the owner.

```plaintext
# pods "payments-webhook-6f8b9d7c4-m2x7r" was not valid:
# * spec: Forbidden: pod updates may not change fields other than `spec.containers[*].image`,`spec.initContainers[*].image`,`spec.activeDeadlineSeconds`,`spec.tolerations` (only additions to existing tolerations),`spec.terminationGracePeriodSeconds` (allow it to be set to 1 if it was previously negative)
```

*Part of the error a pod edit shows when you try to change its resources. The exact list varies a little between versions.*

---

## 7. Drift: Why Your Edit Gets Undone

![How a live edit gets undone, in two rows. First row: oc edit at 9 PM changes the limit from 512Mi to 1Gi, highlighted in yellow, and the live cluster now says 1Gi. Second row: Git still says 512Mi, and the next oc apply or GitOps sync writes 512Mi back. Final black box: fix lost and pods OOMKilled, unless Git is updated too.](../images/openshift-oc-edit/1796027217459-112331400.png)

*An edit that never reaches Git lasts only until the next deploy.*

Three things commonly overwrite a live edit:

- **A pipeline running oc apply:** fields that exist in your manifest are set back to the manifest's values. That is what reverted Yuvan's limit.
- **OpenShift GitOps (Argo CD):** with self heal turned on, it notices the drift within minutes and syncs the object back to Git.
- **Operators:** objects owned by an Operator, such as the router or monitoring stack, are reconciled to the Operator's custom resource. Edit the custom resource instead.

Before and after any emergency edit, compare live and Git with `oc diff`:

```bash
oc diff -f deploy/payments-webhook.yaml -n payments-prod
```

*Shows what `oc apply` would change. A non empty diff means drift.*

```plaintext
diff -u -N /tmp/LIVE-1823907245/apps.v1.Deployment.payments-prod.payments-webhook /tmp/MERGED-3390151827/apps.v1.Deployment.payments-prod.payments-webhook
--- /tmp/LIVE-1823907245/apps.v1.Deployment.payments-prod.payments-webhook
+++ /tmp/MERGED-3390151827/apps.v1.Deployment.payments-prod.payments-webhook
@@ -142,7 +142,7 @@
           resources:
             limits:
-              memory: 1Gi
+              memory: 512Mi
             requests:
               cpu: 250m
               memory: 512Mi
           terminationMessagePath: /dev/termination-log
```

> 💡 **The real rule**
> 
> In a team that deploys from Git, `oc edit` is a tourniquet, not a cure. Use it to stop the bleeding in production, then put the same change in Git within the hour so the next deploy keeps it.

---

## 8. Safer Alternatives for Common Changes

Many everyday edits have a dedicated command that is quicker to type, easy to put in a runbook and harder to get wrong.

| Change | With oc edit | Dedicated command |
|---|---|---|
| Memory or CPU limits | Find resources and type values | oc set resources deployment/x --limits=memory=1Gi |
| Environment variable | Find env and add a list item | oc set env deployment/x LOG_LEVEL=debug |
| Container image | Find image and replace the tag | oc set image deployment/x webhook=repo/x:2.15.0 |
| Replica count | Change spec.replicas | oc scale deployment/x --replicas=6 |
| One field from a script | Not scriptable | oc patch deployment/x --type=merge -p '{...}' |

`oc edit` stays the right tool when you need to see the whole object while you change it, or when the field has no dedicated command, such as a probe's timeout or a Route's TLS settings.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: an edit lasts only until the next apply or GitOps sync unless Git changes too.
- Reality: editing a Deployment's pod template triggers a rolling update.
- Reality: pods are mostly immutable; edit the owning Deployment.
- Reality: failed edits are saved to a temp file so you can recover them.

**❌ Cons**

- Myth: once you save an oc edit, the change is permanent.
- Myth: oc edit changes values without restarting anything.
- Myth: you can fix any pod setting by editing the pod.
- Myth: if the save fails, your typing is lost.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing live and not updating Git | Next deploy silently reverts the fix | Commit the same change right after |
| Editing the wrong project | Dev settings land in prod | Always pass -n and check oc project -q |
| Editing a pod instead of its Deployment | Change vanishes when the pod is replaced | Edit the Deployment or StatefulSet |
| Editing Operator managed objects | The Operator reverts it in seconds | Edit the Operator's custom resource |
| Using oc edit in scripts | It needs a human and an editor | Use oc patch, oc set or oc apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is oc edit different from oc apply? | Edit starts from the live object; apply pushes a file and tracks last applied state |
| Your oc edit fix disappeared the next day. Why? | Drift: a pipeline or GitOps sync reapplied Git; fix by committing to Git |
| Why can you not change a pod's memory with oc edit? | Pod spec is mostly immutable; edit the owner and let it roll out |
| How do you pick a different editor? | OC_EDITOR or EDITOR, with code --wait for VS Code |
| When would you avoid oc edit? | Scripts, GitOps managed objects and Operator owned resources |

#### A weak answer and a strong one

> oc edit lets you change a resource in the cluster by opening it in an editor.

> oc edit fetches the live object, opens it in the editor from OC_EDITOR, and sends a patch when I save; if validation fails it reopens with the errors. I use it in incidents, for example raising a memory limit when pods were OOMKilled, and then I commit the same change to Git, because otherwise the next oc apply or Argo CD sync reverts it. For pods I edit the Deployment, since pod spec is mostly immutable.

The strong answer explains the loop, names the drift risk and shows the habit that closes it.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 20 minutes.

1. Create an app: `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2`.
2. Save its manifest with `oc get deployment web -o yaml > web.yaml` to act as your pretend Git copy.
3. Run `OC_EDITOR=nano oc edit deployment web`, change replicas to 3, save, and check `oc get pods`.
4. Run `oc diff -f web.yaml` and read the drift it reports.
5. Edit again and type an invalid quantity like `memory: 1Gb` under a new resources limits block, save, and read the error.
6. Try `oc edit pod` on one pod, change an env value, and read the Forbidden message.

Back in Chennai, Yuvan's team now treats every live edit as half a fix. When a later sale night pushed memory again, Yuvan ran `oc set resources deployment/payments-webhook --limits=memory=1Gi`, posted the command in the incident channel and raised a pull request with the same change before logging off. The next morning's deploy kept 1Gi, and the pods ran all week without a single OOMKill.

---

## 12. Key Takeaways

- `oc edit` opens the live object in your editor and sends a patch when you save.
- Invalid changes reopen the editor; quitting keeps a copy in a temp file.
- Pods and some fields are immutable, so edit the owning Deployment or recreate the object.
- Live edits drift from Git and are undone by the next apply, GitOps sync or Operator reconcile.
- Prefer `oc set`, `oc scale` and `oc patch` for routine changes, and commit every emergency edit to Git.
- Next up is **oc expose**, which turns a Deployment into a Service and a Service into a public Route with one command.
