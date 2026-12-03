# patch

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-patch

Aarav was the on call SRE at a food delivery startup in Hyderabad on the night of a big cricket final. Orders jumped to four times the normal rate at 8:15 PM. Within ten minutes the `order-service` pods started dying with *OOMKilled*, restarting 14 times between them. The memory limit was 512Mi, and the fix everyone agreed on was simple: raise it to 1Gi.

Aarav ran `kubectl edit deployment order-service`. Vim opened 280 lines of YAML. A wrong indent on the first save was rejected, the second attempt went to the wrong container in a two container pod, and the third finally worked. It took 35 minutes, and about 3,100 orders failed while the team waited. The fix itself was one field. Aarav later learned the tool built for exactly that job, and this lesson replays the night properly.

![Map of this topic. At the top is kubectl patch. Below it are six parts: what patch does, send only the change. Real commands for image, limits and replicas. Three patch types, strategic, merge and json. Aarav's sale night, OOMKilled pods, fixed. How it reaches etcd, an HTTP PATCH request. And interview questions, what they really ask.](../images/kubernetes-patch/1796029203263-978556046.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl patch Actually Does

> 💡 **In one line**
> 
> kubectl patch changes a live Kubernetes object by sending only the fields you want to change, in one command, with no editor and no full manifest.

With `kubectl edit` you download the whole object, change it by hand and send it all back. With `kubectl apply` you send a full manifest from a file. With `kubectl patch` you send a tiny piece of JSON or YAML that describes just the difference, such as *replicas is now 6* or *this container's memory limit is now 1Gi*. The API server merges that piece into the stored object.

Because it needs no human at a keyboard, patch is the natural choice for scripts, CI steps, runbooks and quick one field fixes during an incident.

```bash
kubectl patch deployment order-service -n orders -p '{"spec":{"replicas":6}}'
```

*The simplest patch: set one field on one object. `-p` is short for `--patch`.*

```plaintext
deployment.apps/order-service patched
```

If the patch changes nothing because the value is already set, kubectl says `patched (no change)`. That is useful in scripts, because running the same patch twice is safe.

---

## 2. How a Patch Travels to the Cluster

kubectl turns your snippet into an HTTP `PATCH` request. The `Content-Type` header tells the API server which merge rules to use. The server reads the current object, merges your change, runs admission and validation on the result, and saves it in etcd only if everything passes.

![Flow of a patch in two rows. Top row: you run kubectl patch with -p. kubectl sends an HTTP PATCH with the patch type in a header. The API server, highlighted in yellow, merges the patch into the stored object. Bottom row: admission and validation run, and a bad result is rejected. Finally the object is saved in etcd and controllers react to the change.](../images/kubernetes-patch/1796029204542-694498294.png)

*The merge happens on the server, so the result is always checked against the full object.*

- **strategic:** sent as `application/strategic-merge-patch+json`. The default.
- **merge:** sent as `application/merge-patch+json`, the JSON Merge Patch standard, RFC 7386.
- **json:** sent as `application/json-patch+json`, the JSON Patch standard, RFC 6902.

When a Deployment's pod template changes, the Deployment controller starts a normal rolling update. So patching an image or a memory limit rolls pods exactly like an apply would.

---

## 3. The Three Patch Types

![Decision for choosing the patch type. At the top is which --type to use. Three branches: strategic, highlighted in yellow, for built in objects with lists matched by name, which is the default and matches containers by name. merge, for custom resources and simple fields, where you must be careful because lists are replaced whole. json, for exact operations by path, which is precise and supports add, remove, replace and test.](../images/kubernetes-patch/1796029205442-279044753.png)

*Pick the type by what you are changing, especially when lists are involved.*

#### Strategic merge patch, the default

Kubernetes knows that the `containers` list is keyed by `name`. So a strategic patch that mentions only the container called `app` changes that one entry and leaves the sidecar alone. This is exactly what Aarav needed.

```bash
kubectl patch deployment order-service -n orders -p '{"spec":{"template":{"spec":{"containers":[{"name":"app","resources":{"limits":{"memory":"1Gi"}}}]}}}}'
```

*Only the memory limit of the container named app changes. Its image, env, ports and the other container stay as they were.*

#### JSON merge patch

Merge patch is simple: maps are merged and any list you send replaces the whole list. Setting a key to `null` deletes it. Strategic merge does not work on custom resources such as an Argo CD Application or a cert-manager Certificate, so merge is the usual choice there.

```bash
kubectl patch certificate api-tls -n orders --type=merge -p '{"spec":{"renewBefore":"720h"}}'
```

*A merge patch on a custom resource. Maps merge, so only renewBefore changes.*

#### JSON patch

JSON patch is a list of operations with exact paths: `add`, `remove`, `replace`, `move`, `copy` and `test`. Paths use list indexes, and a `/` inside a key is written as `~1`.

```bash
kubectl patch deployment order-service -n orders --type=json -p '[
  {"op":"test","path":"/spec/template/spec/containers/0/name","value":"app"},
  {"op":"replace","path":"/spec/template/spec/containers/0/resources/limits/memory","value":"1Gi"}
]'
```

*The test operation makes the whole patch fail if container 0 is not app, so you never change the wrong container.*

|  | strategic | merge | json |
|---|---|---|---|
| Flag | default, or --type=strategic | --type=merge | --type=json |
| Patch looks like | Partial object | Partial object | List of operations |
| Lists | Merged by key, such as container name | Replaced whole | Changed by index |
| Delete a field | Set it to null | Set it to null | remove operation |
| Works on custom resources | No | Yes | Yes |
| Best for | Pods, Deployments, Services | CRDs and simple maps | One list item, guarded changes |

---

## 4. Patches You Will Actually Run

These are the everyday patches in real clusters. The outputs below are from a kind cluster running Kubernetes 1.31; your names will differ.

#### Change an image

```bash
kubectl patch deployment order-service -n orders -p '{"spec":{"template":{"spec":{"containers":[{"name":"app","image":"registry.example.com/order-service:2.4.1"}]}}}}'
```

*Same result as `kubectl set image`, and it triggers a rolling update.*

#### Change a Service type

```bash
kubectl patch service order-service -n orders -p '{"spec":{"type":"NodePort"}}'
```

#### Patch with a file instead of a long string

```yaml
spec:
  template:
    spec:
      containers:
        - name: app
          resources:
            requests:
              memory: 768Mi
            limits:
              memory: 1Gi

```

*memory-patch.yaml: YAML is easier to read and review than one long JSON line.*

```bash
kubectl patch deployment order-service -n orders --patch-file memory-patch.yaml
```

#### Preview before you change anything

```bash
kubectl patch deployment order-service -n orders --patch-file memory-patch.yaml --dry-run=server -o jsonpath='{.spec.template.spec.containers[0].resources}'
```

*`--dry-run=server` runs the full merge, admission and validation but saves nothing.*

```plaintext
{"limits":{"memory":"1Gi"},"requests":{"memory":"768Mi"}}
```

#### Patch only the scale or status subresource

```bash
kubectl patch deployment order-service -n orders --subresource=scale --type=merge -p '{"spec":{"replicas":8}}'
```

*`--subresource` sends the patch to the scale endpoint, which RBAC can allow separately from the full Deployment.*

> **Note**
> 
> Use single quotes around the JSON in bash so the shell does not touch the double quotes. In Windows PowerShell, quoting is different, and `--patch-file` avoids the problem completely.

---

## 5. Patch Compared With edit, apply and set

| Command | What you send | Good for | Watch out for |
|---|---|---|---|
| kubectl edit | The whole object, changed in an editor | Exploring and one off manual fixes | Needs a human, easy to mistype |
| kubectl patch | Only the change | Scripts, runbooks, incident fixes | Does not update Git or the last applied annotation |
| kubectl apply | A full manifest from a file | Normal deployments from Git | Slower for a one field emergency |
| kubectl set image / scale | One known field | Very common single changes | Covers only a few fields |

The key point is drift. A patch changes the live object, not the YAML in your repository. If Argo CD or Flux manages that Deployment with self heal turned on, it will put the old value back within minutes. A patch is a fast fix; the same change must also go into Git.

---

## 6. Aarav's Night, Replayed Properly

Two months later the same thing happened during a weekend sale. This time the fix took under two minutes.

1. **Confirm the cause:** `kubectl get pods -n orders` shows restarts, and `kubectl describe pod` shows *Last State: Terminated, Reason: OOMKilled*.
2. **Check container names:** `kubectl get deploy order-service -n orders -o jsonpath='{.spec.template.spec.containers[*].name}'` prints `app log-shipper`.
3. **Dry run the patch:** run it with `--dry-run=server` and read the resources it prints.
4. **Apply it for real:** the same command without the dry run flag.
5. **Watch the rollout:** `kubectl rollout status deployment/order-service -n orders`.
6. **Remove the drift:** open a pull request with the same limit in the Helm values so Git matches the cluster.

The team also kept a small script in the runbook for patching every backend Deployment with one label.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-orders}"
patch_file="memory-patch.yaml"

kubectl get deployment -n "$ns" -l tier=backend -o name | while read -r deploy; do
  kubectl patch "$deploy" -n "$ns" --patch-file "$patch_file" --dry-run=server -o name
  kubectl patch "$deploy" -n "$ns" --patch-file "$patch_file"
done

```

*patch-memory.sh: a dry run for each Deployment, then the real patch. `set -e` stops at the first failure.*

```plaintext
deployment.apps/order-service
deployment.apps/order-service patched
deployment.apps/cart-service
deployment.apps/cart-service patched (no change)
```

> 💡 **What changed**
> 
> Nothing about the cluster or the access Aarav had. The difference was sending only the one field that mattered, checking it with a server side dry run, and then putting the same change into Git so the fix survived the next deploy.

---

## 7. Common Myths

**✅ Pros**

- Reality: strategic merge matches containers by name, so a careful patch touches only one container.
- Reality: a patched pod template triggers a normal rolling update, not an instant swap.
- Reality: --dry-run=server shows the merged result and runs validation without saving it.
- Reality: patch works on any resource kind, including custom resources with --type=merge or json.

**❌ Cons**

- Myth: patching one container rewrites the whole pod spec.
- Myth: patching a Deployment image restarts every pod at once.
- Myth: there is no way to preview a patch before running it.
- Myth: kubectl patch only works for Deployments.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong container name in a strategic patch | A new container entry is added and validation fails, for example image: Required value | Print container names first with jsonpath |
| Using --type=merge on containers | The whole containers list is replaced and the sidecar disappears | Use strategic for built in objects or json with a test op |
| Strategic patch on a custom resource | The server rejects it because CRDs do not support strategic merge | Use --type=merge or --type=json |
| Patching and never updating Git | Argo CD or the next helm upgrade reverts the fix | Raise a pull request with the same change |
| Removing finalizers to unstick deletes | Cleanup such as releasing cloud disks never runs | Find out why the controller is stuck first |

---

## 9. Interview Questions on This Topic

Patch questions usually test whether you understand merge rules, not whether you remember the flag names.

| Question | What a strong answer includes |
|---|---|
| What does kubectl patch do? | Sends only the change as an HTTP PATCH; the server merges and validates |
| What are the three patch types? | strategic (default), merge (RFC 7386), json (RFC 6902) |
| Why is strategic the default? | It merges lists like containers by key instead of replacing them |
| How do you patch a custom resource? | --type=merge or --type=json, because strategic is not supported |
| Patch vs apply in a GitOps setup? | Patch causes drift; the change must go into Git or it gets reverted |

#### A weak answer and a strong one

> kubectl patch is used to update a resource. You give it some JSON and it updates the resource.

> kubectl patch sends only the changed fields as an HTTP PATCH, and the API server merges them into the live object. The default is strategic merge, which matches list items like containers by name. For custom resources I use --type=merge, and for one exact list item I use --type=json with a test operation as a guard. I always run --dry-run=server first, and I follow every incident patch with a pull request so Argo CD does not revert it.

The second answer explains the mechanism, names the three types with a reason for each, and shows safe habits from real work.

---

## 10. Try This Today

Use a free local cluster with kind or minikube. It takes about 20 minutes.

- **Create:** `kind create cluster`, then `kubectl create deployment web --image=nginx:1.27 --replicas=2`.
- **Strategic patch:** patch the container named `nginx` to image `nginx:1.27-alpine` and run `kubectl rollout status deployment/web`.
- **Break it on purpose:** repeat the patch with the name `web` and read the validation error about a missing image.
- **JSON patch:** add a label with `--type=json` and an `add` operation on `/metadata/labels/team`.
- **Merge trap:** add a second container with a strategic patch, then use `--type=merge` with only one container and see the other vanish.

---

## 11. Key Takeaways

- kubectl patch sends only the change, and the API server merges and validates it.
- Strategic merge is the default and matches containers by name; merge replaces lists whole; json works with exact paths.
- Custom resources need --type=merge or --type=json.
- Run --dry-run=server first, and check container names before patching.
- A patch is a live fix; put the same change in Git so it is not reverted.
- Next up is **exec**, which shows how to run commands inside a running container to inspect it from the inside.
