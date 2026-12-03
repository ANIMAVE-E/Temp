# oc patch

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-patch

Ved was an SRE at a stock broking firm in Mumbai. The Indian market opens at 9:15 AM, and in the first ten minutes the `order-gateway` service on OpenShift took about 18,000 orders a minute. One Monday the four gateway pods started dying at 9:16 with `OOMKilled`. Each pod had a 512Mi memory limit, and a new feature had quietly pushed real usage past it. By 9:25 the pods had restarted three times each and around 2,400 orders had been rejected.

Ved ran `oc edit deployment order-gateway`, found the memory limit in a 300 line YAML in vi, changed it, and saved. The edit was rejected because of an indentation slip. Ved tried again. It took eleven minutes to land a change that was really just two numbers. That evening Ved wrote a better runbook built around `oc patch`: a small, tested patch file that changes exactly those two numbers and nothing else, previewed against the live object before it touches production. The next time it was needed, it took forty seconds.

![Map of this topic. A black header node reads oc patch and points to six parts. What oc patch does, change only the fields named. Platform objects, operators need merge type. Three patch types, strategic, merge and JSON. Ved's 9:15 fix, no more OOMKills. Your first patches, replicas and memory. Interview questions, what they really ask.](../images/openshift-oc-patch/1796027269759-376709093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc patch Does

> 💡 **In one line**
> 
> `oc patch` sends a small document describing only the fields you want to change, and the API server merges it into the live object, so you can update any field without opening an editor or sending the whole object.

You have met `oc label` and `oc annotate`, which only touch metadata. `oc patch` reaches everything else: replicas, container resources, environment variables, Route weights, operator settings and even finalizers. It is non interactive, so it fits perfectly in scripts, runbooks and pipelines.

The key idea is that the server does the merge. Unlike `oc replace`, you never send back a full copy of the object, so fields you did not mention cannot be overwritten with stale values.

> oc edit is for exploring. oc patch is for changes you can write down, review and repeat.

---

## 2. Your First Patches

The basic shape is `oc patch TYPE NAME -p 'PATCH'`. The patch can be JSON or YAML. The outputs below are from an OpenShift 4.16 cluster.

```bash
oc patch deployment order-gateway -n trading-prod -p '{"spec":{"replicas":6}}'
oc patch deployment order-gateway -n trading-prod -p '{"spec":{"replicas":6}}'
```

*Scale to six replicas, then run the same patch again.*

```plaintext
deployment.apps/order-gateway patched
deployment.apps/order-gateway patched (no change)
```

The second run reports `(no change)` because the object already matched. That makes patches safe to repeat, which is exactly what you want in automation.

#### Patching from a file

Long patches are hard to read inside quotes. Put them in a YAML file and pass `--patch-file`. This is the patch Ved keeps in the runbook.

```yaml
spec:
  template:
    spec:
      containers:
        - name: gateway
          resources:
            requests:
              memory: 768Mi
            limits:
              memory: 1Gi
```

*gateway-memory.yaml: only the fields that change, plus the container name so the server knows which container to update.*

```bash
oc patch deployment order-gateway -n trading-prod --patch-file gateway-memory.yaml
```

```plaintext
deployment.apps/order-gateway patched
```

> **Note**
> 
> Changing anything under `spec.template` starts a rolling update, just like a new image would. Patching `spec.replicas` does not, because the pods themselves stay the same.

---

## 3. The Three Patch Types

The `--type` flag decides how the server combines your patch with the live object. The difference matters most for lists, such as the list of containers in a pod.

![Three stacked rows comparing patch types on the containers list. First row, in yellow, strategic merge, the default for built in types, leads to a black node: matches containers by name, so only the gateway limits change. Second row, JSON merge patch with type merge, leads to a grey node: replaces the whole list, so the image and the sidecar are lost. Third row, JSON patch with type json, leads to exact operations on exact paths: test, replace and remove.](../images/openshift-oc-patch/1796027270781-874032025.png)

*The same patch file gives very different results depending on the type.*

| Type | Flag | How lists are handled | Best for |
|---|---|---|---|
| Strategic merge patch | default, or --type strategic | Merged by a key such as container name | Deployments, pods, Services and other built in types |
| JSON merge patch (RFC 7386) | --type merge | Whole list replaced; null deletes a field | Custom resources, operator configs, simple fields |
| JSON patch (RFC 6902) | --type json | Exact array index in a path | Precise edits, removals and safety checks with test |

Strategic merge knows the schema of built in types. It knows that containers are matched by `name`, env vars by `name` and ports by `containerPort`. Custom resources, including most operator objects you will patch on OpenShift, have no such hints, so the server refuses a strategic patch on them and you use `--type merge` instead.

#### What happens with the wrong type

```bash
oc patch deployment order-gateway -n trading-prod --type merge --patch-file gateway-memory.yaml
```

*Same file, merge type. The containers list in the patch replaces the whole list.*

```plaintext
The Deployment "order-gateway" is invalid: spec.template.spec.containers[0].image: Required value
```

Here the API server caught it because the image was missing. If your patch had happened to include an image, the merge would have succeeded and silently removed the `log-shipper` sidecar. Use strategic merge for built in workloads.

---

## 4. JSON Patch: Exact Operations

JSON patch is a list of operations, each with an `op` and a `path`. The operations are `add`, `remove`, `replace`, `move`, `copy` and `test`. The `test` operation is a guard: if the value at that path is not what you expect, the whole patch is rejected and nothing changes.

```bash
oc patch deployment order-gateway -n trading-prod --type json -p '[
  {"op": "test", "path": "/spec/template/spec/containers/0/name", "value": "gateway"},
  {"op": "replace", "path": "/spec/template/spec/containers/0/resources/limits/memory", "value": "1Gi"}
]'
```

*Only change container 0 if container 0 really is gateway.*

If someone had reordered the containers so `log-shipper` came first, the test fails and you get an error instead of a wrong change:

```plaintext
error: testing value /spec/template/spec/containers/0/name failed: test failed
```

Paths use slashes, so a slash inside a key is written as `~1`. Removing the route timeout annotation from the previous lesson looks like this:

```bash
oc patch route exam-reports -n exams-prod --type json -p '[{"op": "remove", "path": "/metadata/annotations/haproxy.router.openshift.io~1timeout"}]'
```

---

## 5. Deleting Things With a Patch

Each patch type has its own way to remove something.

- **Strategic merge:** a `$patch: delete` directive removes one list item by its key, for example `oc patch deployment order-gateway -p '{"spec":{"template":{"spec":{"containers":[{"name":"log-shipper","$patch":"delete"}]}}}}'`.
- **JSON merge:** setting a field to `null` deletes it, for example `-p '{"metadata":{"finalizers":null}}'`.
- **JSON patch:** `{"op": "remove", "path": "..."}` removes exactly one path.

The finalizer example deserves a warning. A PVC or namespace stuck in `Terminating` is usually waiting for a controller to finish cleanup. Removing finalizers by patch skips that cleanup and can leave storage or cloud resources behind. Find out why it is stuck first, and treat the patch as a last resort.

---

## 6. Patching OpenShift Platform Objects

Much of OpenShift is configured through custom resources owned by operators. Red Hat's own documentation uses `oc patch --type merge` for many of these day two changes. These commands need cluster admin rights.

| Goal | Command |
|---|---|
| Run three router pods | oc patch ingresscontroller/default -n openshift-ingress-operator --type merge -p '{"spec":{"replicas":3}}' |
| Expose the internal image registry | oc patch configs.imageregistry.operator.openshift.io/cluster --type merge -p '{"spec":{"defaultRoute":true}}' |
| Pause node updates on workers | oc patch mcp/worker --type merge -p '{"spec":{"paused":true}}' |
| Stop user pods landing on control plane nodes | oc patch scheduler cluster --type merge -p '{"spec":{"mastersSchedulable":false}}' |

The operator notices the change and reconciles the cluster, which can take a few minutes. Always read the matching section of the OpenShift docs before patching a cluster wide object, because a wrong value here affects every team.

---

## 7. Ved's 9:15 Fix, Done Properly

Two weeks later a market holiday was followed by an unusually busy open, and the gateway pods again crept towards their limit. This time Ved followed the runbook.

1. **Confirm the cause:** `oc get pod -l app=order-gateway -o jsonpath='{.items[*].status.containerStatuses[0].lastState.terminated.reason}'` prints `OOMKilled` for every pod.
2. **Preview:** run the patch with `--dry-run=server` and pipe it to `oc diff` to see exactly what changes.
3. **Apply:** run the same command without the dry run.
4. **Watch the rollout:** `oc rollout status` until every pod is replaced.
5. **Make it permanent:** raise the same limit in the Deployment YAML in Git, so the next deploy does not undo the fix.

```bash
oc patch deployment order-gateway -n trading-prod --patch-file gateway-memory.yaml --dry-run=server -o yaml | oc diff -f -
```

*The server validates and merges the patch without saving it, and oc diff compares the result with the live object.*

```plaintext
-  generation: 14
+  generation: 15
             limits:
-              memory: 512Mi
+              memory: 1Gi
             requests:
               cpu: 500m
-              memory: 384Mi
+              memory: 768Mi
```

The diff is trimmed to the changed lines. Nothing else moves, which is the whole point. Then the real change:

```bash
oc patch deployment order-gateway -n trading-prod --patch-file gateway-memory.yaml
oc rollout status deployment/order-gateway -n trading-prod
```

```plaintext
deployment.apps/order-gateway patched
Waiting for deployment "order-gateway" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "order-gateway" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "order-gateway" rollout to finish: 1 old replicas are pending termination...
deployment "order-gateway" successfully rolled out
```

![Ved's safe change flow. First row: a patch file in the runbook, gateway-memory.yaml, leads to a yellow server dry run where oc diff shows the change. Second row: oc patch, where the API server merges it, leads to a rolling update with 4 new pods at 1Gi. Finally, in black, the same change goes into Git so the next deploy keeps it.](../images/openshift-oc-patch/1796027275046-481075736.png)

*Preview, patch, watch, then commit. The live fix and Git never drift apart.*

> 💡 **What changed**
> 
> Ved replaced a hand edit under pressure with a reviewed, repeatable command. The patch changed two numbers, the dry run proved it, and the follow up commit kept Git and the cluster in agreement. Not a single order was rejected that morning.

One more caution. If the app is managed by OpenShift GitOps with self heal turned on, Argo CD will put the old value back within minutes. In that case the Git commit is the fix, and the patch is only a bridge, if you use it at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc patch sends only the fields you name, and the server merges them.
- Reality: the default strategic type merges containers by name; merge type replaces whole lists.
- Reality: --dry-run=server with oc diff shows the exact change before anything is saved.
- Reality: custom resources usually need --type merge or --type json.

**❌ Cons**

- Myth: oc patch replaces the whole object like oc replace.
- Myth: every patch type treats lists the same way.
- Myth: you only find out what a patch did after it has run.
- Myth: the default patch type works on every resource.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --type merge on a Deployment's containers | Whole container list replaced, sidecars vanish | Use the default strategic type for built in workloads |
| Strategic patch on a custom resource | Server rejects the unsupported media type | Use --type merge or --type json |
| Double quotes around JSON in bash | The shell eats the inner quotes and the patch is invalid | Wrap JSON in single quotes or use --patch-file |
| Patching by array index blindly | The wrong container gets changed after a reorder | Add a test op, or use strategic merge by name |
| Leaving the fix only on the cluster | The next deploy from Git restores the old value | Commit the same change to Git straight away |

---

## 10. Interview Questions on This Topic

Patch questions often come up as a scenario: a production value must change in seconds, safely.

| Question | What a strong answer includes |
|---|---|
| oc patch vs oc edit vs oc apply? | Patch sends a partial change non interactively; edit opens the full object; apply syncs a full manifest |
| Name the three patch types. | Strategic merge, JSON merge, JSON patch, and how each treats lists |
| Why does a strategic patch fail on a CRD? | No merge key hints in custom resource schemas; use merge or json |
| How do you preview a patch? | --dry-run=server with -o yaml piped to oc diff -f - |
| How do you make a JSON patch safe? | Add a test op so the patch fails if the object is not as expected |

#### A weak answer and a strong one

> oc patch is used to update resources. You give it some JSON and it changes the resource.

> oc patch sends a partial change that the API server merges. For Deployments I use the default strategic merge, because it matches containers by name, so raising the gateway memory limit touches nothing else. For operator objects like the IngressController I use --type merge, and for risky index based edits I use a JSON patch with a test op. I preview with --dry-run=server and oc diff, then commit the same change to Git.

The strong answer names all three types, explains when each fits, and shows a safe, repeatable workflow.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. About 25 minutes.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Scale by patch:** `oc patch deployment web -p '{"spec":{"replicas":3}}'`, then run it again and see `(no change)`.
- **Set a limit:** write a patch file that sets `limits.memory: 256Mi` for container `httpd-24`, preview it with `--dry-run=server -o yaml | oc diff -f -`, then apply it.
- **Break it safely:** run the same file with `--type merge` and read the error, then try a JSON patch with a `test` op that fails on purpose.

---

## 12. Key Takeaways

- `oc patch` sends only the fields you name and the API server merges them into the live object.
- Strategic merge is the default and merges lists by key; JSON merge replaces lists; JSON patch edits exact paths.
- Custom resources and operator configs usually need `--type merge`.
- Preview with `--dry-run=server -o yaml | oc diff -f -`, and guard JSON patches with a test op.
- A patch fixes the cluster now; the same change in Git keeps it fixed.
- Next up is **oc explain**, which shows the exact field paths and types of any resource, so you always know what to put in a patch.
