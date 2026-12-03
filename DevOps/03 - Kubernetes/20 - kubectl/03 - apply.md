# apply

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-apply

Samar was a DevOps engineer at a payments startup in Chennai. On the second evening of the Diwali sale, traffic was about six times normal and the Horizontal Pod Autoscaler had scaled `payments-api` from 3 pods to 14. At 8:40 PM a developer asked for a quick change: drop the log level from *debug* to *warn* because the logs were costing too much. Samar edited one line in the YAML and ran `kubectl apply -f payments-api.yaml`.

The file still said `replicas: 3`. Kubernetes did exactly what it was told. Eleven pods were terminated in seconds, p99 latency jumped from 180 ms to over 4 seconds, and roughly 2,300 UPI payments failed in the six minutes it took the autoscaler to scale back up and the new pods to warm up. Samar had used `kubectl apply` hundreds of times, but had never really thought about what it compares and what it changes.

![Map of this topic. At the top is kubectl apply in a black box. Below it, inside a dashed frame, are six parts. Declare then apply, files are the source of truth, in yellow. The three-way merge of last applied, live and new, in yellow. Preview first with kubectl diff and dry run. Server-side apply, field owners and conflicts. apply versus create versus edit, when to use which. And interview questions, what they really ask, in grey.](../images/kubernetes-apply/1796029535679-533505291.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl apply Does

> 💡 **In one line**
> 
> `kubectl apply` makes the objects in the cluster match the configuration in your files, creating them if they do not exist and updating only the fields you changed if they do.

This is the **declarative** way of working with Kubernetes. You do not say "scale to 5" or "change this env variable". You write the desired state in YAML, keep it in git, and apply it again and again. The same command creates on the first run and updates on every run after that, so it fits naturally into CI/CD pipelines.

```bash
kubectl apply -f payments-api.yaml
kubectl apply -f k8s/
kubectl apply -R -f k8s/
kubectl apply -k overlays/prod/
```

*A single file, a folder, a folder and its subfolders with -R, or a Kustomize directory with -k.*

---

## 2. Your First apply

Here is the manifest for the payments service and its autoscaler. Two documents in one file are separated by `---`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
  labels:
    app: payments-api
spec:
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:5.8.2
          env:
            - name: LOG_LEVEL
              value: warn
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
            limits:
              memory: 2Gi
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: payments-api
  namespace: payments
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: payments-api
  minReplicas: 3
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
```

*The corrected manifest. There is no replicas field in the Deployment because the HPA owns the pod count.*

apply prints one line per object and tells you what happened to each. These outputs are from applying the folder twice on a test cluster.

```bash
kubectl apply -f k8s/
kubectl apply -f k8s/
```

```plaintext
deployment.apps/payments-api created
horizontalpodautoscaler.autoscaling/payments-api created
service/payments-api created
deployment.apps/payments-api unchanged
horizontalpodautoscaler.autoscaling/payments-api unchanged
service/payments-api unchanged
```

- **created:** the object did not exist, so apply created it.
- **configured:** the object existed and at least one field was changed.
- **unchanged:** your file already matches the live object, so nothing was sent to change it.

---

## 3. How apply Decides What to Change

By default kubectl uses **client-side apply**. Each time it applies an object, it saves a copy of your file inside the annotation `kubectl.kubernetes.io/last-applied-configuration`. On the next apply it compares three versions to work out a patch.

![The three-way merge in client-side apply. Three inputs at the top: the last applied configuration stored as an annotation on the object, the live object as the cluster has it now, and the new file with what you want now, in yellow. All three feed kubectl computes a patch, in yellow, which contains only the fields you changed. That leads to the final black box: a PATCH request to the API server, which updates the object and the annotation.](../images/kubernetes-apply/1796029536567-475544568.png)

*apply compares your new file with both the live object and what you applied last time.*

| Situation | What apply does |
|---|---|
| Field in new file differs from live | Sets the live field to your value |
| Field was in last applied but removed from the file | Deletes it from the live object |
| Field set by someone else, never in your files | Leaves it alone |
| Field in your file that someone changed by hand | Overwrites the hand change with your value |

That last row is what hit Samar. The HPA had changed `spec.replicas` to 14, but the file still said 3, so apply set it back to 3. Kubernetes was not wrong. The file and the autoscaler were both trying to own the same field.

> **Note**
> 
> Removing `replicas` from the file is the right fix, but not by itself. If the field is still in the last-applied annotation, the next apply sees it as removed and deletes it, and the Deployment falls back to the default of 1 replica. The Kubernetes docs recommend running `kubectl apply edit-last-applied deployment/payments-api` to drop `spec.replicas` from the annotation first, then removing it from the file.

---

## 4. Preview Before You Change Anything

Two features let you see the effect of apply before it happens. Use both in every pipeline.

#### kubectl diff

`kubectl diff` asks the API server what the object would look like after apply and prints a unified diff against the live object. It exits with 0 when there is no change, 1 when there are differences and more than 1 on error. This is what Samar's apply would have shown that night.

```bash
kubectl diff -f payments-api.yaml
```

```plaintext
diff -u -N /tmp/LIVE-2207486114/apps.v1.Deployment.payments.payments-api /tmp/MERGED-1450331582/apps.v1.Deployment.payments.payments-api
--- /tmp/LIVE-2207486114/apps.v1.Deployment.payments.payments-api	2026-11-28 20:39:52.412339120 +0530
+++ /tmp/MERGED-1450331582/apps.v1.Deployment.payments.payments-api	2026-11-28 20:39:52.418339300 +0530
@@ -5,3 +5,3 @@
   creationTimestamp: "2026-03-14T06:12:44Z"
-  generation: 31
+  generation: 32
   labels:
@@ -158,3 +158,3 @@
   progressDeadlineSeconds: 600
-  replicas: 14
+  replicas: 3
   revisionHistoryLimit: 10
```

One glance at `replicas: 14` turning into `replicas: 3` would have stopped the change. The log level change appears further down in the real output.

#### Dry runs

```bash
kubectl apply -f payments-api.yaml --dry-run=client
kubectl apply -f payments-api.yaml --dry-run=server
```

*client only checks the file locally. server sends the request through validation and admission on the API server but does not save anything.*

```plaintext
deployment.apps/payments-api configured (server dry run)
horizontalpodautoscaler.autoscaling/payments-api unchanged (server dry run)
```

---

## 5. Server-Side Apply and Field Ownership

**Server-side apply** moves the merge logic into the API server and has been stable since Kubernetes 1.22. Instead of one annotation, the server records which *field manager* owns each field in `metadata.managedFields`. If you try to change a field that another manager owns, apply stops with a conflict instead of silently overwriting it.

```bash
kubectl apply --server-side --field-manager=ci-deploy -f k8s/
kubectl get deploy payments-api -n payments --show-managed-fields -o yaml | head -40
```

*The second command shows managedFields, which get -o yaml hides by default.*

If a person changed the log level by hand with `kubectl edit`, a server-side apply from CI fails with a message like the one below, followed by advice on how to resolve it.

```plaintext
error: Apply failed with 1 conflict: conflict with "kubectl-edit" using apps/v1: .spec.template.spec.containers[name="payments-api"].env[name="LOG_LEVEL"].value
```

You can then decide: take ownership with `--force-conflicts` because git is the source of truth, or remove the field from your file and let the other manager keep it. Either way the choice is visible, not accidental.

---

## 6. apply Compared With create, replace and edit

| Command | Style | If the object exists | Good for |
|---|---|---|---|
| kubectl apply -f | Declarative | Patches only changed fields | Day to day changes, pipelines, GitOps |
| kubectl create -f | Imperative | Fails with AlreadyExists | One time creation, quick tests |
| kubectl replace -f | Imperative | Replaces the whole object | Rare full rewrites |
| kubectl edit | Imperative | Opens the live object in an editor | Emergencies, then copy the fix to git |
| kubectl scale / set image | Imperative | Changes one field | Quick actions, but the file drifts |

Mixing styles is where trouble starts. Anything changed by edit, scale or set image is not in git, and the next apply may quietly undo it.

---

## 7. Samar's Incident, Replayed Properly

After the sale, Samar's team changed how changes reach the cluster. The next time someone asked for a log level change during peak traffic, it went out in four minutes with zero failed payments.

![A safe apply flow in two rows. First row, left to right: change in git, a pull request with YAML. Then kubectl diff, in yellow, which shows live versus merged. Then review, where a person reads the diff. Second row: kubectl apply -f, in yellow, so only the diffed fields change. Then rollout status, in black, waiting until the deployment is healthy.](../images/kubernetes-apply/1796029537363-375844307.png)

*Every apply is previewed with diff and confirmed with rollout status.*

1. **Hand replicas to the HPA:** run `kubectl apply edit-last-applied deployment/payments-api -n payments`, remove `spec.replicas`, then remove it from the file in git.
2. **Change only through git:** the log level change is a one line pull request.
3. **Preview automatically:** CI runs a server dry run and `kubectl diff` and posts the output on the pull request.
4. **Review the diff, not just the YAML:** any change to replicas or images gets a second look.
5. **Apply and wait:** apply the folder, then `kubectl rollout status` so the job fails if pods do not become ready.

```bash
#!/usr/bin/env bash
set -euo pipefail

dir="${1:?usage: deploy.sh <manifest-dir>}"

kubectl apply -f "$dir" --dry-run=server >/dev/null

set +e
kubectl diff -f "$dir"
rc=$?
set -e

if [[ $rc -eq 0 ]]; then
  echo "No changes to apply"
  exit 0
elif [[ $rc -gt 1 ]]; then
  echo "kubectl diff failed with exit code $rc" >&2
  exit "$rc"
fi

kubectl apply -f "$dir"
kubectl rollout status deployment/payments-api -n payments --timeout=5m
```

*deploy.sh: validate on the server, show the diff, stop if nothing changed or diff failed, then apply and wait for the rollout.*

> 💡 **What changed**
> 
> The command was the same kubectl apply. What changed was that the file no longer fought the autoscaler, and every apply was previewed before it touched production.

---

## 8. Common Myths

**✅ Pros**

- Reality: apply updates only the fields that differ, and leaves fields it never managed alone.
- Reality: apply overwrites hand changes to fields that are in your file.
- Reality: a field removed from the file can be deleted from the live object.
- Reality: --dry-run=server runs validation and admission, so it catches far more than client.

**❌ Cons**

- Myth: apply replaces the whole object with your file.
- Myth: changes made with kubectl edit survive the next apply.
- Myth: deleting a line from YAML just stops apply from touching that field.
- Myth: --dry-run=client proves the change will be accepted by the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping replicas in the file with an HPA | Every apply resets the pod count | Remove replicas safely and let the HPA own it |
| Fixing prod with kubectl edit only | The next apply silently reverts the fix | Copy every emergency fix into git |
| Applying without kubectl diff | Surprise changes reach production | Diff in CI and read it before apply |
| Using create in pipelines | Second run fails with AlreadyExists | Use apply so reruns are safe |
| Using --prune casually | Objects missing from the folder get deleted | Treat prune as advanced and test it first |
| Ending the job right after apply | CI is green while pods crash | Run kubectl rollout status after apply |

---

## 10. Interview Questions on This Topic

Interviewers use apply to check whether you understand declarative configuration, not just whether you can type the command.

| Question | What a strong answer includes |
|---|---|
| apply vs create? | Declarative vs imperative, apply is safe to rerun, create fails if the object exists |
| How does apply know what to change? | Three-way merge using last-applied-configuration, or managedFields with server-side apply |
| How do you preview a change? | kubectl diff with its exit codes, and --dry-run=server |
| What is server-side apply? | Merge on the API server, field managers, conflicts, --force-conflicts |
| Why did apply reset my HPA's replicas? | replicas in the file overrides the HPA; remove it via edit-last-applied first |

#### A weak answer and a strong one

> kubectl apply is used to deploy YAML files to Kubernetes. If the object exists it updates it.

> apply is declarative: I keep desired state in git and apply it repeatedly. With client-side apply kubectl does a three-way merge between the last-applied annotation, the live object and my file, so it changes only what differs and can delete fields I removed. Server-side apply tracks field owners and reports conflicts. In pipelines I run kubectl diff and a server dry run first, and rollout status after. I once saw apply reset an HPA from 14 to 3 pods, so I keep replicas out of manifests that an HPA scales.

The strong answer explains the mechanism, names both apply modes and ends with a real failure the candidate understands.

---

## 11. Try This Today

Reproduce Samar's incident safely on a free local cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name lab` or `minikube start`.
- **Apply a deployment:** write a Deployment for `nginx:1.27` with `replicas: 2` and apply it. Run apply again and see *unchanged*.
- **Make drift:** run `kubectl scale deployment web --replicas=6`, then `kubectl diff -f web.yaml` and find the replicas change.
- **See the annotation:** `kubectl get deploy web -o yaml | grep -A 3 last-applied`.
- **Try server-side:** apply with `--server-side`, change a field with `kubectl edit`, then apply again and read the conflict.

---

## 12. Key Takeaways

- kubectl apply makes live objects match your files and is safe to run again and again.
- Client-side apply uses a three-way merge with the last-applied-configuration annotation.
- Fields in your file win over hand changes; fields removed from the file can be deleted.
- Run kubectl diff and --dry-run=server before apply, and rollout status after.
- Server-side apply tracks field owners and turns silent overwrites into visible conflicts.
- Next up is **create**, which covers the imperative way of making objects and when it is still the right tool, such as quick tests and generating starter YAML.
