# edit

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-edit

Charvi was the DevOps engineer on call for a payments company in Gurugram during the Diwali sale. At 1:05 AM the pager went off: the `checkout` pods were being OOMKilled every few minutes. Traffic was three times normal, and the 512 MiB memory limit set months ago was no longer enough. Failed payments were climbing past 200 a minute.

Charvi ran `kubectl edit deployment checkout -n payments`, raised the memory limit to 1 GiB, bumped replicas from 6 to 12 and saved. In three minutes the errors stopped, and Charvi went to bed relieved. At 11 AM the regular deploy pipeline shipped a small bug fix from Git. Git still said 512 MiB and 6 replicas. By the noon peak the OOMKills were back, and about 4,100 payments failed over nine minutes before anyone understood why. This lesson is about `kubectl edit`: why it is so handy, and why its changes quietly disappear.

![Map of this topic. A black header node reads kubectl edit and points to six parts. What edit does, the live object in your editor. Drift, why your edit disappears. Your first edit, editor, save and rollout. When the server says no, invalid, immutable and conflict errors. edit versus patch versus apply, picking the right tool. Interview questions, what they really ask.](../images/kubernetes-edit/1796029910487-572150496.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl edit Actually Does

> 💡 **In one line**
> 
> `kubectl edit` fetches a live object from the API server, opens it as YAML in your text editor, and when you save and close, sends only what you changed back to the cluster as a patch.

It works on any object you can `get`: Deployments, Services, ConfigMaps, Ingresses, even custom resources. There is no file to find and no manifest to keep in sync. You are changing the cluster directly, which is exactly why it is both powerful and dangerous.

Under the hood kubectl does a GET, writes a temporary file, waits for your editor to close, compares your file with the original, and sends a PATCH. For built in kinds that is a strategic merge patch; for custom resources it is a JSON merge patch. Your user therefore needs both the `get` and `patch` verbs in RBAC.

---

## 2. Your First Edit, Step by Step

```bash
kubectl edit deployment checkout -n payments
```

*Opens the live Deployment in your editor.*

The editor shows the whole object, including `status` and server managed fields. Here is a trimmed view of what Charvi saw; the real file is much longer:

```plaintext
# Please edit the object below. Lines beginning with a '#' will be ignored,
# and an empty file will abort the edit. If an error occurs while saving this file will be
# reopened with the relevant failures.
#
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: payments
  resourceVersion: "48211907"
spec:
  replicas: 6
  template:
    spec:
      containers:
      - name: checkout
        image: registry.example.in/payments/checkout:3.8.1
        resources:
          limits:
            memory: 512Mi
          requests:
            cpu: 250m
            memory: 384Mi
```

Charvi changed `replicas: 6` to `12` and `memory: 512Mi` to `1Gi`, saved and closed the editor. kubectl printed one line:

```plaintext
deployment.apps/checkout edited
```

Because the pod template changed, the Deployment started a normal rolling update. You can watch it the usual way:

```bash
kubectl rollout status deployment/checkout -n payments
```

```plaintext
Waiting for deployment "checkout" rollout to finish: 8 of 12 updated replicas are available...
Waiting for deployment "checkout" rollout to finish: 11 of 12 updated replicas are available...
deployment "checkout" successfully rolled out
```

If you close the editor without changing anything, kubectl prints `Edit cancelled, no changes made.` and nothing is sent. Saving an empty file also aborts.

#### Choosing your editor

kubectl uses `KUBE_EDITOR`, then `EDITOR`, and falls back to `vi` on Linux and macOS or Notepad on Windows.

| Setting | Editor you get | Note |
|---|---|---|
| export KUBE_EDITOR=nano | nano in the terminal | Easiest for beginners on a server |
| export KUBE_EDITOR="code --wait" | VS Code | --wait is required, or kubectl sees an instant close |
| export KUBE_EDITOR=vim | vim | Default on most Linux boxes anyway |
| kubectl edit ... -o json | Same editor, JSON format | Handy when YAML indentation keeps biting |

---

## 3. What Happens When You Save

![Two row flow of kubectl edit. Top row, left to right: GET the object from the API server. A temporary YAML file opens in your editor. You edit and save, then close it, highlighted in yellow. Bottom row: the patch is built by comparing the old object with your file, highlighted in yellow. A PATCH request is sent and the server validates it. Final black node: the object is updated, or the editor reopens with errors.](../images/kubernetes-edit/1796029911714-247044894.png)

*Only the difference is sent, not the whole file.*

The patch goes through the same authentication, RBAC, admission webhooks and validation as any other write. If anything fails, kubectl reopens the editor with your changes still in it and the error written as comments at the top. You fix it and save again, or quit to give up.

- **--output-patch:** prints the exact patch kubectl sent. Copy it into your notes or a pull request.
- **--save-config:** also writes the last applied annotation, so a later `kubectl apply` merges cleanly.
- **--subresource=status:** edits the status subresource, mostly useful for testing controllers.

---

## 4. When the API Server Says No

Three errors cover most failed edits.

#### Invalid values

A stray key press such as `replicas: -12` fails server side validation. The editor reopens with your change still there and a message like this at the top:

```plaintext
# deployments.apps "checkout" was not valid:
# * spec.replicas: Invalid value: -12: must be greater than or equal to 0
```

#### Immutable fields

Some fields cannot change after creation. A Deployment's `spec.selector` is immutable, and a running Pod only allows a few fields to change, such as the container `image`. To change anything else in a Pod, you edit its Deployment, which rolls out new pods.

#### Conflicts

Every object has a `resourceVersion` that changes on every write. kubectl's own help warns that the most common save error is someone else changing the object on the server while your editor is open. When a save fails, kubectl keeps your work in a temporary file:

```plaintext
error: deployments.apps "checkout" could not be patched: Operation cannot be fulfilled on deployments.apps "checkout": the object has been modified; please apply your changes to the latest version and try again
A copy of your changes has been stored to "/tmp/kubectl-edit-2840194417.yaml"
```

Open the object again and redo the change. The saved copy helps you remember what you typed.

> **Note**
> 
> If an HPA manages a Deployment, editing `replicas` by hand is pointless. The HPA sets it back within a minute. Change the HPA's `minReplicas` instead.

---

## 5. Drift: Why Your Edit Disappears

This is what bit Charvi. After the edit, the live object no longer matched Git. That gap is called **drift**. The next time anything writes from Git, whether `kubectl apply`, `helm upgrade` or an Argo CD sync, the fields it manages go back to what Git says.

![Flow showing how a kubectl edit is lost. Top, in yellow: kubectl edit at 1:10 AM sets memory to 1Gi and 12 replicas. The live object now differs from Git. The 11 AM pipeline applies the Git manifests. In grey: the edit is overwritten, back to 512Mi and 6 replicas. Final black node: fix it by making the same change in Git, because the edit is only a bridge.](../images/kubernetes-edit/1796029913252-480843643.png)

*An edit lasts only until the next deploy from Git.*

| How the app is deployed | What happens to your edit |
|---|---|
| kubectl apply from CI | Fields in the manifest are overwritten on the next apply |
| Helm | Overwritten on the next helm upgrade with the chart's values |
| Argo CD with selfHeal on | Reverted automatically, usually within minutes |
| Argo CD or Flux without self heal | App shows OutOfSync until someone syncs, then it is reverted |
| Nothing, objects made by hand | The edit stays, but nobody knows the real config |

Fields that are *not* in your manifest survive an apply, which is why some edits seem to stick and others vanish. That inconsistency is worse than either outcome, because nobody can predict it.

---

## 6. edit vs patch vs set vs apply

| Command | How you change things | Good for | Watch out for |
|---|---|---|---|
| kubectl edit | Interactive, in an editor | Exploring, emergency fixes | Drift, no review, no history |
| kubectl patch | A patch on the command line | Scripts and repeatable one liners | Easy to get the JSON wrong |
| kubectl set image / set resources | Purpose built flags | Quick image or resource changes | Same drift problem as edit |
| kubectl scale | Change replicas only | Fast scale up in an incident | An HPA may override it |
| kubectl apply -f | Desired state from files | Everything kept in Git | Slower in a 1 AM emergency |

For Charvi's case, two non interactive commands would have done the same job and left a clean record in the shell history:

```bash
kubectl set resources deployment/checkout -n payments -c checkout --limits=memory=1Gi --requests=memory=768Mi
kubectl scale deployment/checkout -n payments --replicas=12
```

```plaintext
deployment.apps/checkout resource requirements updated
deployment.apps/checkout scaled
```

---

## 7. Charvi's Emergency Edit Routine

After the noon incident, the team agreed that `kubectl edit` is allowed in production only as a bridge to Git.

1. **Fix the fire:** use edit, set or scale to stop the bleeding.
2. **Capture the change:** rerun with `--output-patch`, or note the exact values in the incident channel.
3. **Commit it within the hour:** open a pull request with the same values in the manifest or Helm values file.
4. **Check for drift:** `kubectl diff -f k8s/checkout.yaml` should print nothing once Git and the cluster agree.
5. **Tell the pipeline owners:** nobody should deploy from an older branch until the fix is merged.

The manifest Charvi merged that morning, validated with kubeconform:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: payments
  labels:
    app: checkout
spec:
  replicas: 12
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: registry.example.in/payments/checkout:3.8.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 768Mi
            limits:
              memory: 1Gi
```

*k8s/checkout.yaml. The memory request also went up so the scheduler places pods on nodes with room for them.*

```bash
kubectl diff -f k8s/checkout.yaml
```

*No output and exit code 0 means the live object already matches the file.*

> 💡 **What changed**
> 
> The 1 AM edit was the right call; it stopped failed payments in three minutes. The mistake was letting it live only in the cluster. With the change in Git by 2 AM, the 11 AM deploy would have shipped the bug fix and kept 1 GiB and 12 replicas, and the noon peak would have been quiet.

---

## 8. Common Myths

**✅ Pros**

- Reality: an edit lasts only until the next apply, Helm upgrade or GitOps sync touches those fields.
- Reality: kubectl sends only a patch of the changed fields, not your whole file.
- Reality: editing a ConfigMap does not restart pods; environment variables only change on a new rollout.
- Reality: edit is a valid emergency tool, as long as Git gets the same change soon after.

**❌ Cons**

- Myth: once you save an edit, the change is permanent.
- Myth: kubectl edit replaces the entire object with what is in your editor.
- Myth: editing a ConfigMap instantly updates every running pod.
- Myth: you should never use kubectl edit in production under any circumstances.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing and never updating Git | The next deploy silently undoes the fix | Commit the same change within the hour |
| Setting KUBE_EDITOR=code without --wait | kubectl thinks the editor closed instantly and cancels | Use code --wait |
| Editing replicas on an HPA managed Deployment | HPA sets it back almost at once | Change the HPA's minReplicas |
| Editing a Pod's env or command | Forbidden, most Pod fields are immutable | Edit the Deployment's pod template |
| Editing a ConfigMap and waiting | Env vars in pods keep old values | Run kubectl rollout restart after the change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does kubectl edit do under the hood? | GET, temp file, editor, diff, PATCH through normal validation |
| Why did my kubectl edit get reverted? | Drift; apply, Helm or Argo CD restored the Git version |
| When is edit acceptable in production? | Emergencies, followed by the same change in Git and a drift check |
| Why can you not edit a Pod's env vars? | Most Pod spec fields are immutable; change the owning controller |
| What does a conflict error during edit mean? | resourceVersion changed while editing; reopen and redo |

#### A weak answer and a strong one

> kubectl edit opens the YAML and you can change anything you want, then it saves.

> edit does a GET, opens a temp file in KUBE_EDITOR, and on save sends only the diff as a PATCH, which goes through RBAC, admission and validation. If the object changed meanwhile, you get a conflict. In a GitOps setup the edit causes drift, so Argo CD or the next apply reverts it. I use it for emergencies only. Once, a memory limit edit I made at night was undone by a morning deploy, and since then I put the same change in Git straight away and confirm with kubectl diff.

The strong answer explains the mechanism, names drift, and shows a lesson learned the hard way.

---

## 11. Try This Today

Use a free local cluster such as kind or minikube. About 20 minutes.

- **Set up:** create `web.yaml` with `kubectl create deployment web --image=nginx:1.27 --replicas=2 --dry-run=client -o yaml > web.yaml` and `kubectl apply -f web.yaml`.
- **Edit:** run `KUBE_EDITOR=nano kubectl edit deployment web`, change replicas to 4 and save.
- **Break it:** edit again and set replicas to -1; read the error at the top when the editor reopens, then quit without saving.
- **See drift:** run `kubectl diff -f web.yaml`, then `kubectl apply -f web.yaml` and watch replicas go back to 2.
- **Clean up:** `kubectl delete -f web.yaml`.

---

## 12. Key Takeaways

- kubectl edit opens a live object in your editor and sends only your changes as a PATCH.
- Invalid values, immutable fields and conflicts reopen the editor with the error at the top.
- Any edit that is not also in Git is drift, and the next apply, Helm upgrade or GitOps sync will undo it.
- Use edit, set or scale to stop an incident, then commit the same change and check with kubectl diff.
- Next up is **patch**, which changes objects from the command line without an editor, so fixes can be scripted, reviewed and repeated.
