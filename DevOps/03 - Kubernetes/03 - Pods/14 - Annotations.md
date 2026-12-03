# Annotations

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-annotations

Esha was the only DevOps engineer on call at an edtech company in Pune when the 8 PM live classes started. Around 40,000 students joined every evening. At 8:06 PM, release 3.8.3 of the classroom API went out, and within minutes students could no longer join video rooms. The fix was obvious: roll back. Esha ran `kubectl rollout history` and saw four revisions, 14 to 17, and every single one said `<none>` in the CHANGE-CAUSE column.

Nobody knew which revision was the last good one. Two revisions used the same image tag with different environment variables, and one had been a failed hotfix. Esha opened each revision, compared image tags with the release notes in Slack and finally rolled back 31 minutes later. About 12,000 students missed the first half of their class. The cluster had all the information it needed. It just had nowhere to keep the human part of the story. That missing piece is an **annotation**.

![Map of this topic. A black header node reads Annotations and points to a dashed box with six parts. What they are, notes and not queries. Labels vs annotations, who reads each one. Add, read, remove, with kubectl annotate. Built in annotations, change-cause and restartedAt. Annotations at work, Esha's slow rollback. And interview questions, what they really ask.](../images/kubernetes-annotations/1796028367791-189128909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Annotation Actually Is

> 💡 **In one line**
> 
> An annotation is a key value pair in an object's metadata that stores extra information for people and tools, which Kubernetes keeps but never uses for selecting or grouping objects.

Every Kubernetes object has `metadata.labels` and `metadata.annotations`. Both are maps of strings. The difference is purpose. Labels exist so that selectors can find objects. Annotations exist so that you can attach anything else: who owns the service, which commit is running, a runbook link, or a setting that a controller should read.

The API server stores annotations and returns them, but it does not index them and no selector can match on them. That freedom is the point. An annotation value can be a sentence, a URL or a block of JSON, things a label value can never hold.

---

## 2. Labels vs Annotations

|  | Labels | Annotations |
|---|---|---|
| Main purpose | Identify and group objects | Attach information for tools and people |
| Used by selectors | Yes: Services, Deployments, kubectl -l | No, never |
| Value rules | At most 63 characters, limited character set | Any string, including JSON and multiple lines |
| Size limit | Short by design | All annotations on one object together at most 256 KiB |
| Typical examples | app=orders, env=prod | change-cause, owner, runbook URL, load balancer settings |
| Who reads them | Controllers that select Pods | Controllers that need configuration, dashboards, humans |

A simple test helps: if you will ever want to *filter* by it, make it a label. If you only want to *read* it once you have the object, make it an annotation.

---

## 3. Syntax and Limits

Annotation keys follow the same format as label keys: an optional prefix that is a DNS subdomain of up to 253 characters, a slash, and a name of up to 63 characters. Prefixes `kubernetes.io/` and `k8s.io/` are reserved for Kubernetes itself. For your own keys, use a domain your company owns, like `team.example.in/owner`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: classroom-api
  namespace: learn
  annotations:
    kubernetes.io/change-cause: "v3.8.2 commit b71e0d4 by pipeline run 815"
    team.example.in/owner: "platform-team"
    team.example.in/runbook: "https://wiki.example.in/runbooks/classroom-api"
spec:
  replicas: 6
  selector:
    matchLabels:
      app: classroom-api
  template:
    metadata:
      labels:
        app: classroom-api
      annotations:
        kubectl.kubernetes.io/default-container: api
    spec:
      containers:
        - name: api
          image: registry.example.in/classroom-api:3.8.2
          ports:
            - containerPort: 8080
        - name: log-shipper
          image: fluent/fluent-bit:4.0
```

*The classroom API after Esha's fix. Deployment annotations describe the release; the Pod template annotation tells kubectl which container to use by default.*

Values must be strings. YAML turns `8080` and `true` into a number and a boolean, so an unquoted value fails at the API server:

```plaintext
Error from server (BadRequest): error when creating "deploy.yaml": Deployment in version "v1" cannot be handled as a Deployment: json: cannot unmarshal number into Go struct field ObjectMeta.metadata.annotations of type string
```

Quote every value that looks like a number or a boolean, and the problem disappears. The other limit is size. If the total of all annotations on an object goes past 256 KiB, the API server rejects it with `metadata.annotations: Too long: must have at most 262144 bytes`. This usually happens with huge ConfigMaps or CRDs applied with client side `kubectl apply`, because that stores a full copy of the object in an annotation. `kubectl apply --server-side` avoids it.

---

## 4. Adding, Reading and Removing Annotations

You can manage annotations in YAML, which is best for anything permanent, or with `kubectl annotate` for quick changes. The outputs here are from a Kubernetes 1.34 cluster; names and times will differ on yours.

```bash
kubectl annotate deployment classroom-api -n learn team.example.in/owner=platform-team
kubectl annotate deployment classroom-api -n learn --overwrite team.example.in/owner=learning-platform
kubectl annotate deployment classroom-api -n learn team.example.in/owner-
```

*Add, change with --overwrite, and remove with a trailing minus sign.*

```plaintext
deployment.apps/classroom-api annotated
deployment.apps/classroom-api annotated
deployment.apps/classroom-api annotated
```

Without `--overwrite`, changing an existing key fails with an error that says the annotation already has a value. That protects you from overwriting a value another tool set.

#### Reading annotations

```bash
kubectl describe deployment classroom-api -n learn | head -6
kubectl get deployment classroom-api -n learn -o jsonpath='{.metadata.annotations.kubernetes\.io/change-cause}{"\n"}'
```

*In jsonpath, escape the dots inside the key with a backslash.*

```plaintext
Name:                   classroom-api
Namespace:              learn
CreationTimestamp:      Mon, 06 Jul 2026 10:12:44 +0530
Labels:                 app=classroom-api
Annotations:            deployment.kubernetes.io/revision: 19
                        kubernetes.io/change-cause: v3.8.2 commit b71e0d4 by pipeline run 815
v3.8.2 commit b71e0d4 by pipeline run 815
```

---

## 5. Annotations Kubernetes and Tools Write

Run `kubectl get deployment -o yaml` on any real cluster and you will find annotations nobody typed. These are the ones worth recognising.

| Annotation | Set by | What it does |
|---|---|---|
| kubectl.kubernetes.io/last-applied-configuration | Client side kubectl apply | Remembers the last applied YAML so apply can work out what to delete |
| deployment.kubernetes.io/revision | Deployment controller | Revision number shown by rollout history |
| kubernetes.io/change-cause | You or your pipeline | Text shown in the CHANGE-CAUSE column of rollout history |
| kubectl.kubernetes.io/restartedAt | kubectl rollout restart | A timestamp on the Pod template that forces new Pods |
| kubectl.kubernetes.io/default-container | You | Container that kubectl logs and exec pick by default |
| cluster-autoscaler.kubernetes.io/safe-to-evict | You | Tells Cluster Autoscaler whether it may move this Pod |
| service.beta.kubernetes.io/aws-load-balancer-* | You | Settings read by the AWS Load Balancer Controller on EKS |

> **Note**
> 
> Some teams use `prometheus.io/scrape: "true"` on Pods. That is a convention, not a Prometheus feature. It only works when the Prometheus scrape config has relabel rules that read it. The Prometheus Operator uses ServiceMonitor and PodMonitor objects instead.

---

## 6. How Tools Read Annotations

Annotations are how many controllers take extra settings without needing new fields in the Kubernetes API. The Service below asks the AWS Load Balancer Controller on EKS for an internet facing Network Load Balancer that sends traffic straight to Pod IPs.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: classroom-api
  namespace: learn
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: external
    service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: ip
    service.beta.kubernetes.io/aws-load-balancer-scheme: internet-facing
spec:
  type: LoadBalancer
  selector:
    app: classroom-api
  ports:
    - port: 443
      targetPort: 8080
```

*Kubernetes ignores these three annotations. The AWS Load Balancer Controller reads them.*

![A top to bottom flow. You apply a Service of type LoadBalancer with three annotations. The API server stores the annotations as plain text. The AWS Load Balancer Controller, in yellow, watches Services. It reads its own keys, type, target type and scheme, in yellow. The result is a Network Load Balancer, internet facing with IP targets, in black.](../images/kubernetes-annotations/1796028368707-379002887.png)

*The API server only stores annotations. The controller that owns the keys gives them meaning.*

This has a catch. A typo in an annotation key is not an error. The API server accepts `aws-load-balancer-shceme` happily, the controller ignores it and you get the default behaviour. When an annotation seems to do nothing, check the spelling against the tool's documentation first.

#### Pod template annotations start a rollout

Annotations under `spec.template.metadata` are part of the Pod template. Changing them creates a new ReplicaSet and replaces every Pod. `kubectl rollout restart` uses exactly this trick by writing a fresh `restartedAt` timestamp. Helm charts use it too, putting a checksum of a ConfigMap in a template annotation so Pods restart when the config changes. Put a build time there by accident, though, and every apply restarts your whole app.

---

## 7. Esha's Rollback, Fixed Properly

The next morning Esha made every release leave a readable trail in the cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail

version="${1:?usage: deploy.sh VERSION}"
app="classroom-api"
ns="learn"
commit="$(git rev-parse --short HEAD)"
run_id="${GITHUB_RUN_NUMBER:-local}"

kubectl set image "deployment/$app" -n "$ns" "api=registry.example.in/$app:$version"
kubectl annotate "deployment/$app" -n "$ns" --overwrite \
  kubernetes.io/change-cause="v$version commit $commit by pipeline run $run_id"
kubectl rollout status "deployment/$app" -n "$ns" --timeout=5m
```

*deploy.sh, run by the pipeline. It updates the image, records why in kubernetes.io/change-cause, then waits for the rollout.*

The Deployment controller copies the change-cause annotation onto the new ReplicaSet, and `rollout history` reads it from there. A month later a second attempt at 3.8.3 also failed during the evening rush. This time the history looked like this:

```bash
kubectl rollout history deployment/classroom-api -n learn
```

```plaintext
deployment.apps/classroom-api
REVISION  CHANGE-CAUSE
17        <none>
18        v3.8.1 commit 4f2a9c1 by pipeline run 812
19        v3.8.2 commit b71e0d4 by pipeline run 815
20        v3.8.3 commit 0c93e7a by pipeline run 821
```

![Two rows. First row from left to right: the pipeline sets the image and the reason, the change-cause. The Deployment controller creates a new ReplicaSet. The ReplicaSet keeps the reason, in yellow. Second row: history, in yellow, where rollout history lists every revision. Good one, v3.8.2 from run 815. Undo, in black, where rollout undo goes back in one command.](../images/kubernetes-annotations/1796028369445-476607938.png)

*A change-cause written at deploy time turns rollback into a two minute job.*

1. **Spot the bad release:** errors start right after revision 20, v3.8.3.
2. **Read the history:** revision 19 is v3.8.2 from pipeline run 815, the last good build. Writing that reason into an annotation was a five minute change; finding it by hand had cost 31 minutes.
3. **Roll back:** `kubectl rollout undo deployment/classroom-api -n learn --to-revision=19`.
4. **Watch it finish:** `kubectl rollout status deployment/classroom-api -n learn`.
5. **Record ownership:** owner and runbook annotations tell the next on call engineer who to call.

> 💡 **What changed**
> 
> The rollback command was always one line. What was missing was context. Writing the version, commit and pipeline run into an annotation at deploy time meant the cluster itself could answer "which revision was good?" in seconds.

That evening Esha rolled back in under three minutes, before most students noticed anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: no selector can match annotations; that is what labels are for.
- Reality: Kubernetes core ignores most annotations; specific controllers act on their own keys.
- Reality: changing a Pod template annotation replaces every Pod.
- Reality: an unknown or misspelt key is accepted without any warning.

**❌ Cons**

- Myth: you can use kubectl get -l to find objects by annotation.
- Myth: any annotation changes how Kubernetes treats the object.
- Myth: annotations are harmless notes that never restart anything.
- Myth: the API server validates annotation keys for each tool.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving values unquoted | Numbers and booleans are rejected by the API server | Quote values like "8080" and "true" |
| Storing secrets in annotations | Anyone who can read the object sees them | Use a Secret and reference it |
| Using an annotation to group objects | You cannot select by it later | Use a label for anything you filter on |
| Putting a build time in the Pod template | Every apply restarts all Pods | Keep changing data on the Deployment metadata |
| Typos in tool annotation keys | The tool silently uses defaults | Copy keys from the tool docs and verify the result |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Labels vs annotations? | Labels are for selection; annotations hold information; annotations are not indexed |
| Give real uses of annotations. | change-cause, last-applied-configuration, load balancer settings, owner, runbook |
| Why might a rollout start when you only changed metadata? | The change was in the Pod template annotations, which changes the template hash |
| How do you get a useful rollout history? | Set kubernetes.io/change-cause on each release; it is copied to the ReplicaSet |
| What limits apply? | Key format like labels, string values, 256 KiB total per object |

#### A weak answer and a strong one

> Annotations are like labels, but they are used for extra information.

> Both live in metadata, but labels are indexed for selectors and annotations are not. Annotations carry information for tools and people: kubectl stores last-applied-configuration, controllers like the AWS Load Balancer Controller read their own keys, and I set kubernetes.io/change-cause from our pipeline so rollout history shows the version and commit. That cut one of our rollbacks from about 30 minutes to under 3.

The strong answer states the technical difference, names real annotations and shows a result the candidate got from using them.

---

## 11. Try This Today

Practise on a free local cluster with kind or minikube, or a free Killercoda playground. It takes about 15 minutes.

- **Create:** `kubectl create deployment web --image=nginx:1.27`.
- **Annotate:** `kubectl annotate deployment web kubernetes.io/change-cause="nginx 1.27 first release"`.
- **Update:** `kubectl set image deployment/web nginx=nginx:1.28`, then annotate again with `--overwrite` and a new message.
- **Read:** run `kubectl rollout history deployment/web` and check both messages appear.
- **Observe a restart:** run `kubectl rollout restart deployment/web` and find `restartedAt` with `kubectl get deployment web -o yaml`.

---

## 12. Key Takeaways

- Annotations store information; labels exist for selection. Selectors never see annotations.
- Values are strings of any length, with a 256 KiB total per object, so quote numbers and booleans.
- Tools like kubectl, the Deployment controller and the AWS Load Balancer Controller read and write their own annotation keys.
- Changing Pod template annotations triggers a rollout; that is how rollout restart works.
- Setting kubernetes.io/change-cause on every release makes rollback fast and safe.
- Next up is **What is Deployment?**, which explains the controller that keeps your Pods running, scales them and rolls out new versions.
