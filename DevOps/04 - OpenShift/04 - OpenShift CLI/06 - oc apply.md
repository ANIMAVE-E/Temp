# oc apply

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-apply

Aarav was a DevOps engineer at a food delivery startup in Gurugram. The ordering API, `orders-api`, ran on OpenShift 4.18 and handled about 1.8 lakh orders a day. The deploy script had been written in a hurry two years earlier. It first tried `oc create -f k8s/`, and when that failed with *AlreadyExists* on the second deploy, someone "fixed" it by running `oc delete -f k8s/` first and then creating everything again.

It worked, in a way. Every deploy deleted the Deployment, the Service and the Route, then made them again. For about 90 seconds each time, customers got HTTP 503 errors. With 14 deploys a week it was annoying. Then one Friday a hotfix went out at 8:15 PM, right in the dinner peak, and support counted roughly 2,300 failed checkouts in those 90 seconds. The next Monday Aarav was asked to make deploys boring. The answer was one command used properly: `oc apply`.

![Map of this topic. A black header node reads oc apply and points to six parts. Declarative updates, make it look like this. The three way merge, file, live and last applied. Server side apply, field owners and conflicts. oc diff and dry run, see before you change. Aarav's deploy script, 90 seconds of 503s. Interview questions, what they really ask.](../images/openshift-oc-apply/1796033101707-145309031.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc apply Actually Does

> 💡 **In one line**
> 
> `oc apply` takes the objects described in your files and creates them if they do not exist or updates only what changed if they do, so you can run the same command again and again and the cluster ends up matching the files.

This is the **declarative** way of working. You do not tell the cluster what to do step by step. You describe the end state in YAML, keep that YAML in Git, and let `oc apply` work out the difference. Running it twice with the same files gives the same result as running it once. That property is called **idempotence**, and it is what makes apply safe in scripts and pipelines.

`oc apply` behaves exactly like `kubectl apply`, and it handles OpenShift types such as Routes, BuildConfigs and ImageStreams in the same way as built in Kubernetes types.

> oc create says make this. oc apply says make it look like this, whatever is there today.

---

## 2. Your First Apply

This is the file Aarav moved into Git. One file holds the Deployment, the Service and the Route, separated by `---`. It passes `kubeconform` and `yamllint`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
  labels:
    app: orders-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 25%
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: image-registry.openshift-image-registry.svc:5000/orders/orders-api:3.4.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
---
apiVersion: v1
kind: Service
metadata:
  name: orders-api
  namespace: orders
spec:
  selector:
    app: orders-api
  ports:
    - port: 8080
      targetPort: 8080
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: orders-api
  namespace: orders
spec:
  to:
    kind: Service
    name: orders-api
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*k8s/orders-api.yaml. `maxUnavailable: 0` keeps old pods serving until new ones pass the readiness probe.*

```bash
oc apply -f k8s/orders-api.yaml
oc apply -f k8s/orders-api.yaml
```

*Run it once to create everything, then run it again without changing the file.*

On the cluster in the story the two runs print this; your project names will differ.

```plaintext
deployment.apps/orders-api created
service/orders-api created
route.route.openshift.io/orders-api created
deployment.apps/orders-api unchanged
service/orders-api unchanged
route.route.openshift.io/orders-api unchanged
```

Change the image tag to `3.4.2` and apply again. Only the Deployment says `configured`; the Service and Route stay `unchanged`. The Deployment then performs a normal rolling update, with no deletion and no downtime.

#### Other ways to point apply at files

```bash
oc apply -f k8s/
oc apply -f k8s/ -R
oc apply -k overlays/prod
cat k8s/orders-api.yaml | oc apply -f -
```

*Every file in a folder, a folder and its subfolders, a Kustomize overlay, and YAML from standard input.*

---

## 3. How apply Decides What to Change

With the default client side apply, `oc` stores a copy of what you applied in an annotation on the object, `kubectl.kubernetes.io/last-applied-configuration`. On the next run it compares three things and sends the API server a patch.

![How client side oc apply builds its change. Three white input nodes feed one yellow node. Your file, what you want now. The last applied annotation, what you wanted before. The live object, what the cluster has. All three go into oc apply computes a patch, a three way merge. The black result node is the patched object, with your fields updated and others kept.](../images/openshift-oc-apply/1796033102385-540637565.png)

*Fields you own are updated. Fields set by others, such as status or values added by controllers, are left alone.*

- **In your file and different from live:** updated to your value.
- **In the last applied copy but removed from your file:** deleted from the live object. This is how apply knows you meant to remove something.
- **Never in your file or the last applied copy:** left alone. Defaults, status and fields written by controllers survive.

```bash
oc apply view-last-applied deployment/orders-api -n orders
```

*Shows the stored copy that the next apply will compare against.*

> **Note**
> 
> Objects made with plain `oc create` have no last applied annotation. The first `oc apply` on them prints a warning and adds it. Using `oc create --save-config` avoids that.

---

## 4. See the Change Before You Make It

Apply is safe to repeat, but it is not safe to run blind. Two tools show you what will happen first.

```bash
oc diff -f k8s/orders-api.yaml
oc apply -f k8s/orders-api.yaml --dry-run=server
```

*`oc diff` shows the change as a unified diff. `--dry-run=server` sends the request through RBAC and admission without saving anything.*

This is the diff Aarav saw on the first deploy after the migration. Only the interesting lines are kept; your temporary paths will differ.

```plaintext
diff -u -N /tmp/LIVE-3270488185/apps.v1.Deployment.orders.orders-api /tmp/MERGED-1793512312/apps.v1.Deployment.orders.orders-api
--- /tmp/LIVE-3270488185/apps.v1.Deployment.orders.orders-api
+++ /tmp/MERGED-1793512312/apps.v1.Deployment.orders.orders-api
@@ -9,7 +9,7 @@
 spec:
   progressDeadlineSeconds: 600
-  replicas: 9
+  replicas: 3
   revisionHistoryLimit: 10
@@ -31,7 +31,7 @@
-        image: image-registry.openshift-image-registry.svc:5000/orders/orders-api:3.4.1
+        image: image-registry.openshift-image-registry.svc:5000/orders/orders-api:3.4.2
```

The image change was expected. The replica change was not. A HorizontalPodAutoscaler had scaled the Deployment to 9 pods for the evening rush, and the file still said `replicas: 3`. Applying it would have cut capacity by two thirds at dinner time. `oc diff` exits with code 1 when there are differences and 0 when there are none, so pipelines can act on it.

---

## 5. Fixing the Replicas Fight Properly

When an autoscaler owns `spec.replicas`, the file must stop setting it. But simply deleting the line is a trap: the last applied copy still contains `replicas: 3`, so the next apply sees the field removed and deletes it from the live object, which falls back to the default of 1 replica before the autoscaler reacts. The Kubernetes documentation describes the safe order.

1. Run `oc apply edit-last-applied deployment/orders-api -n orders` and remove `spec.replicas` from the stored copy.
2. Delete the `replicas: 3` line from `k8s/orders-api.yaml` and commit.
3. Run `oc diff -f k8s/orders-api.yaml` and confirm there is no replicas change.
4. Apply. From now on the autoscaler alone decides the replica count.

---

## 6. Server Side Apply

There is a second mode, `--server-side`. Instead of `oc` computing the patch on your laptop, the API server does the merge and records which **field manager** owns each field in `metadata.managedFields`.

```bash
oc apply --server-side --field-manager=orders-ci -f k8s/orders-api.yaml
oc get deployment orders-api -n orders -o yaml --show-managed-fields
```

*Apply as the manager *orders-ci*, then look at which manager owns which fields.*

- **Conflicts:** if another manager owns a field you are changing, the apply fails with a conflict that names the field and the manager, instead of silently overwriting it.
- **--force-conflicts:** takes ownership anyway. Use it when you have decided your file should win.
- **Where it shines:** large objects such as CRDs that are too big for the last applied annotation, and teams where several tools write to the same objects. OpenShift GitOps, which is built on Argo CD, can also sync with server side apply.

| Command | If the object exists | If it does not | Best for |
|---|---|---|---|
| oc create -f | Fails with AlreadyExists | Creates it | One time objects, generating YAML |
| oc apply -f | Updates only what changed | Creates it | Files in Git, scripts, pipelines |
| oc replace -f | Replaces the whole object | Fails with NotFound | Rare full replacements |
| oc patch | Changes the given fields | Fails with NotFound | Small one off changes |
| oc edit | Opens it in an editor | Fails with NotFound | Quick fixes you will copy back to Git |

---

## 7. Aarav's Deploys, Replayed Properly

Aarav replaced the delete and create script with a short one that checks, shows and then applies.

```bash
#!/usr/bin/env bash
set -euo pipefail

dir="${1:?usage: $0 <manifest-dir>}"

oc apply -f "$dir" --dry-run=server >/dev/null

set +e
oc diff -f "$dir"
rc=$?
set -e
if [ "$rc" -gt 1 ]; then
  echo "oc diff failed with exit code $rc" >&2
  exit "$rc"
fi

oc apply -f "$dir"
oc rollout status deployment/orders-api -n orders --timeout=180s
```

*deploy.sh validates with a server dry run, shows the diff, applies and waits for the rollout. It passes shellcheck.*

![The safe apply workflow in two rows. Top row, left to right: change YAML in Git, here the image tag 3.4.2. Then oc diff -f, highlighted in yellow, to read every changed line. Then --dry-run=server for RBAC and admission. Bottom row, left to right: oc apply -f, highlighted in yellow, which reports configured or unchanged. Then oc rollout status, waiting for new pods. The black final node is live matches Git, with no downtime.](../images/openshift-oc-apply/1796033103172-207491231.png)

*Look, check, apply, verify. Every deploy, every time.*

The next Friday hotfix went out at 8:40 PM in the middle of the dinner peak. The rollout replaced pods one at a time while the old ones kept serving, the autoscaler kept its 9 replicas, and support saw zero failed checkouts.

> 💡 **What changed**
> 
> Aarav deployed the same app to the same cluster. The old script destroyed and rebuilt everything because create cannot update. Apply changes only what differs, and diff shows that difference before anyone takes the risk.

---

## 8. Common Myths

**✅ Pros**

- Reality: apply never deletes objects whose files you removed; use oc delete or a GitOps tool with pruning.
- Reality: apply updates only fields that differ and leaves controller set fields alone.
- Reality: removing a field from the file deletes it from the object at the next apply.
- Reality: oc diff and --dry-run=server show the result without changing anything.

**❌ Cons**

- Myth: deleting a file from Git removes the object on the next apply.
- Myth: apply replaces the whole object with what is in the file.
- Myth: removing a line from the file just stops apply managing it.
- Myth: you only find out what apply does after it runs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Delete then create to update | Downtime on every deploy | Use oc apply and a rolling update |
| replicas in a file with an autoscaler | Each apply resets the pod count | Remove replicas safely with edit-last-applied first |
| Applying without oc diff | Surprise changes reach production | Run oc diff and read every line |
| Mixing oc edit and apply | Hand edits are lost or fight the file | Copy every fix back into Git, then apply |
| Forgetting -n or namespace in the file | Objects land in the wrong project | Set metadata.namespace or always pass -n |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| oc apply vs oc create? | Declarative create or update versus create only; AlreadyExists on rerun |
| How does apply know what to delete? | Three way merge using the last applied annotation |
| Client side vs server side apply? | Where the merge runs, managedFields, conflicts, --force-conflicts |
| How do you check a change first? | oc diff, --dry-run=server, exit codes in pipelines |
| Why did an apply scale pods down? | replicas in the file overrode the autoscaler |

#### A weak answer and a strong one

> oc apply is like oc create but it does not give an error if the object is already there.

> oc apply is declarative. It creates missing objects and patches existing ones to match the file, using a three way merge of the file, the live object and the last applied annotation, or a server side merge with field managers when I pass --server-side. I always run oc diff and a server dry run first. That habit once caught a file that would have scaled an autoscaled Deployment from 9 pods down to 3 in the middle of peak traffic.

The strong answer explains how apply decides, names the safety tools and gives a real save.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. This takes about 25 minutes.

- **Apply twice:** save the manifest above with your own project name and an image such as `registry.access.redhat.com/ubi9/httpd-24`, then apply it twice and compare `created` with `unchanged`.
- **Diff a change:** change the readiness probe period, run `oc diff -f`, then apply and watch `configured`.
- **Read the annotation:** run `oc apply view-last-applied` on the Deployment.
- **Try server side:** apply with `--server-side --field-manager=me` and look at `--show-managed-fields`.

---

## 12. Key Takeaways

- oc apply creates missing objects and updates existing ones to match your files, and it is safe to rerun.
- Client side apply uses a three way merge with the last applied annotation; removing a field from the file removes it from the object.
- Run oc diff and --dry-run=server before every apply that matters.
- Do not set replicas in files for workloads an autoscaler manages, and remove it safely with edit-last-applied.
- Server side apply tracks field owners and reports conflicts instead of overwriting them.
- Next up is **oc delete**, which removes objects by name, file or label, and shows how to delete safely without taking down more than you meant to.
