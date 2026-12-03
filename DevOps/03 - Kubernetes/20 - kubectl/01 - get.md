# get

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-get

Esha was the only SRE on shift at a grocery delivery startup in Pune when the evening sale went live at 9 PM. Within six minutes the support team reported that roughly one in four checkout attempts was failing. The company ran everything on a single EKS cluster with 38 namespaces and about 620 pods. Esha opened a terminal, typed `kubectl get pods` and got back one line: *No resources found in default namespace.*

Next came `kubectl get pods -A`, which printed all 620 pods in one long scroll. Esha scrolled up and down looking for anything red, lost the place twice and finally spotted three checkout pods with a growing RESTARTS count on the same node. That took 24 minutes. During the sale, the business estimated each failed minute at about ₹40,000 in lost orders. The fix itself was simple. Finding the problem was the slow part, and the tool Esha needed was already installed. It just had to be used properly.

![Map of this topic. At the top is kubectl get in a black box. Below it, inside a dashed frame, are six parts. Where data comes from, the API server and not the pods, in yellow. Output formats, wide, yaml and jsonpath, in yellow. Reading the table, READY, STATUS and RESTARTS. Watching live with the -w flag. Scope and filters, -n, -A, -l and field selectors. And interview questions, what they really ask, in grey.](../images/kubernetes-get/1796029208364-274982087.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl get Does

> 💡 **In one line**
> 
> `kubectl get` asks the Kubernetes API server for the current stored state of one or more objects, such as pods, deployments or nodes, and prints them as a table or in a format you choose, without changing anything in the cluster.

It is the most used kubectl command by a wide margin. You run it to answer simple questions quickly: is my pod running, how many replicas are ready, which node is this on, what image is deployed. It is read only, so it is safe to run on production at any time, as long as your user has permission to list or get that kind of object.

The basic shape is always the same: `kubectl get <resource> [name] [flags]`. The resource can be a full name (`pods`), a singular (`pod`) or a short name (`po`).

```bash
kubectl get pods
kubectl get pod checkout-api-6d8f7c9b5-k2x8p
kubectl get deploy,svc -n checkout
kubectl get nodes
```

*Plural, singular and short names all work. Several kinds can be joined with commas.*

---

## 2. Where the Data Comes From

A common beginner belief is that `kubectl get` logs into the pods or nodes to check on them. It does not. kubectl reads your kubeconfig to find the cluster, user and default namespace, then sends a plain HTTPS GET request to the API server. The API server authenticates you, checks RBAC, reads the stored objects and returns JSON. kubectl then turns that JSON into the table you see.

![Request flow of kubectl get, top to bottom. kubectl get pods -n checkout reads the context from kubeconfig. It sends an HTTPS GET request to /api/v1/namespaces/checkout/pods. The API server, in yellow, authenticates the user and checks the RBAC list permission. It reads the stored objects from etcd or its watch cache. A JSON PodList comes back with full objects and every field. Finally the kubectl printer, in black, formats it as a table, yaml, jsonpath or custom columns.](../images/kubernetes-get/1796029209185-9115577.png)

*kubectl get is an API read. The table is just one way of printing the JSON that comes back.*

You can see the real request by raising kubectl's log level. Level 6 prints each HTTP call with its status code and timing.

```bash
kubectl get pods -n checkout -v=6
```

```plaintext
I1130 21:04:12.381920   48211 loader.go:402] Config loaded from file:  /home/esha/.kube/config
I1130 21:04:12.452107   48211 round_trippers.go:560] GET https://4F1C2A9E7B.gr7.ap-south-1.eks.amazonaws.com/api/v1/namespaces/checkout/pods?limit=500 200 OK in 38 milliseconds
NAME                           READY   STATUS             RESTARTS      AGE
checkout-api-6d8f7c9b5-k2x8p   0/1     CrashLoopBackOff   6 (41s ago)   12m
checkout-api-6d8f7c9b5-q7m4z   1/1     Running            0             12m
checkout-api-6d8f7c9b5-w9r2d   1/1     Running            0             12m
```

The output above is from an EKS cluster during the incident; your names and timings will differ, and the exact log prefix changes slightly between kubectl versions. Notice `limit=500`: kubectl fetches large lists in pages of 500 by default, which you can change with `--chunk-size`.

---

## 3. Reading the Default Table

Each kind has its own default columns. For pods you get NAME, READY, STATUS, RESTARTS and AGE. Each column answers a different question.

| Column or value | What it really means | What to do next |
|---|---|---|
| READY 0/1 | The container is not passing its readiness check, so the pod gets no Service traffic | Check probes and logs |
| STATUS Running | The pod phase is Running; it does not mean the app is healthy | Also look at READY and RESTARTS |
| STATUS Pending | Not scheduled yet, or images still being prepared | Look for scheduling events |
| STATUS CrashLoopBackOff | The container keeps exiting and kubelet waits longer between restarts | Read logs with --previous |
| STATUS ImagePullBackOff | The node cannot pull the image: wrong tag, registry or credentials | Check the image name and pull secret |
| RESTARTS 6 (41s ago) | Six restarts so far, the last one 41 seconds ago | A rising count points at a crash or OOM kill |

Nodes and deployments have their own useful columns. `kubectl get nodes` shows STATUS, ROLES, AGE and the kubelet VERSION. `kubectl get deploy` shows READY as ready over desired replicas, plus UP-TO-DATE and AVAILABLE, which are the numbers you watch during a rollout.

```bash
kubectl get deploy -n checkout
```

```plaintext
NAME           READY   UP-TO-DATE   AVAILABLE   AGE
checkout-api   2/3     3            2           41d
checkout-web   4/4     4            4           41d
```

---

## 4. Scope and Filters

#### Namespaces

Without `-n`, kubectl uses the namespace from your current context, usually `default`. That is why Esha's first command found nothing. Use `-n checkout` for one namespace or `-A` (short for `--all-namespaces`) for all of them, which adds a NAMESPACE column.

```bash
kubectl get pods -n checkout
kubectl get pods -A
kubectl config set-context --current --namespace=checkout
```

*The last line changes the default namespace of your current context so you can stop typing -n.*

#### Labels

Label selectors with `-l` are the main way to cut a big list down. They support equality, inequality and set checks. `--show-labels` prints all labels, and `-L` adds chosen labels as columns.

```bash
kubectl get pods -n checkout -l app=checkout-api
kubectl get pods -A -l 'tier in (api,worker),env!=staging'
kubectl get pods -n checkout -L app,version
```

#### Fields

Field selectors with `--field-selector` filter on a small set of built in fields. For pods, the useful ones are `status.phase`, `spec.nodeName` and `metadata.name`. For events, `type` and `involvedObject.name` are popular.

```bash
kubectl get pods -A --field-selector spec.nodeName=ip-10-0-42-17.ap-south-1.compute.internal
kubectl get pods -A --field-selector status.phase=Pending
kubectl get events -n checkout --field-selector type=Warning --sort-by=.metadata.creationTimestamp
```

> **Note**
> 
> A pod in CrashLoopBackOff usually still has phase `Running`, because its container keeps being restarted. So `--field-selector status.phase!=Running` will happily miss the exact pods you are hunting. CrashLoopBackOff is a container waiting reason shown in the STATUS column, not a phase.

---

## 5. Output Formats

Because kubectl already has the full JSON object, `-o` only changes how it is printed. Picking the right format turns a long scroll into a one line answer.

| Flag | What you get | Best for |
|---|---|---|
| (none) | Short default table | A quick scan |
| -o wide | Extra columns, such as pod IP and node | Spotting a bad node |
| -o yaml / -o json | The full stored object, spec and status | Reading any field, saving a copy |
| -o name | Just kind/name, one per line | Piping into another kubectl command |
| -o jsonpath='...' | Exactly the fields you pick | Scripts and one line answers |
| -o custom-columns=... | A table with your own columns | Reports you read often |
| --sort-by=... | Any format sorted by a JSONPath field | Newest pods, most restarts |

```bash
kubectl get pods -n checkout -o wide
kubectl get deploy checkout-api -n checkout -o jsonpath='{.spec.template.spec.containers[0].image}'
kubectl get pods -n checkout -o custom-columns='NAME:.metadata.name,NODE:.spec.nodeName,RESTARTS:.status.containerStatuses[0].restartCount'
kubectl get pods -A --sort-by='.status.containerStatuses[0].restartCount'
```

*Quote JSONPath expressions so your shell does not try to expand the square brackets.*

On the same cluster, the custom columns command prints this:

```plaintext
NAME                           NODE                                          RESTARTS
checkout-api-6d8f7c9b5-k2x8p   ip-10-0-42-17.ap-south-1.compute.internal     6
checkout-api-6d8f7c9b5-q7m4z   ip-10-0-18-203.ap-south-1.compute.internal    0
checkout-api-6d8f7c9b5-w9r2d   ip-10-0-77-91.ap-south-1.compute.internal     0
```

---

## 6. Watching Changes Live

By default `get` prints a snapshot and exits. Add `-w` (or `--watch`) and it keeps the connection open, printing a new row each time an object changes. This is how you follow a rollout, a scale up or a pod that keeps restarting.

![How kubectl get pods -w works. First row, left to right: kubectl get pods -w starts the watch. It sends a LIST first and gets the current rows plus a resourceVersion, in yellow. Next it opens a WATCH from that resourceVersion and the stream stays open, also yellow. Second row: the API server streams ADDED, MODIFIED and DELETED events, and kubectl prints a new row for every change, in black.](../images/kubernetes-get/1796029210282-377812760.png)

*A watch is a list followed by a long lived stream of changes from the API server.*

```bash
kubectl get pods -n checkout -l app=checkout-api -w
```

```plaintext
NAME                           READY   STATUS             RESTARTS      AGE
checkout-api-6d8f7c9b5-k2x8p   0/1     CrashLoopBackOff   6 (41s ago)   12m
checkout-api-6d8f7c9b5-k2x8p   0/1     Running            7 (1s ago)    13m
checkout-api-6d8f7c9b5-k2x8p   0/1     Error              7 (9s ago)    13m
checkout-api-6d8f7c9b5-k2x8p   0/1     CrashLoopBackOff   7 (12s ago)   13m
```

Press Ctrl+C to stop. Two related flags help: `--watch-only` skips the first snapshot, and `--output-watch-events` adds the event type to each row.

---

## 7. Esha's Incident, Replayed Properly

A month later the same kind of failure hit during a weekend sale. This time Esha had a short routine, and the whole hunt took under two minutes.

1. **Find the unhealthy pods only:** run a small script that lists pods across all namespaces which are not Completed and not fully ready.
2. **See where they live:** `kubectl get pods -n checkout -o wide` shows the restarting pod sits on one node.
3. **Check that node:** `kubectl get pods -A --field-selector spec.nodeName=ip-10-0-42-17.ap-south-1.compute.internal` shows other pods there are fine.
4. **Check recent warnings:** `kubectl get events -n checkout --field-selector type=Warning` shows repeated BackOff restarting failed container warnings.
5. **Ask why it died:** a jsonpath query for `.status.containerStatuses[0].lastState.terminated.reason` on the pod prints OOMKilled, and a second one on the deployment shows the new image went out with the old 256Mi memory limit.
6. **Fix and watch:** raise the limit, roll out, and follow it with `kubectl get pods -n checkout -w` until all three are 1/1.

```bash
#!/usr/bin/env bash
set -euo pipefail

kubectl get pods -A --no-headers \
  | awk '{ split($3, r, "/"); if ($4 != "Completed" && ($4 != "Running" || r[1] != r[2])) print }'
```

*pods-not-ok.sh: column 3 is READY and column 4 is STATUS when -A is used. It prints pods that are not Completed and either not Running or not fully ready.*

```plaintext
checkout   checkout-api-6d8f7c9b5-k2x8p   0/1   CrashLoopBackOff   6 (41s ago)   12m
```

> 💡 **What changed**
> 
> The cluster was the same and the tool was the same. The difference was asking the API a precise question with namespaces, selectors and output formats instead of reading 620 rows by eye.

---

## 8. Common Myths

**✅ Pros**

- Reality: kubectl get reads stored objects from the API server; it never connects to pods or nodes.
- Reality: STATUS Running only means the pod phase; READY and RESTARTS tell you about health.
- Reality: kubectl get all lists only common workload kinds, not ConfigMaps, Secrets or Ingresses.
- Reality: -o yaml shows the full stored object, including status fields that the API server and controllers add.

**❌ Cons**

- Myth: kubectl get checks each pod live by connecting to it.
- Myth: a pod showing Running is a healthy pod.
- Myth: kubectl get all shows every object in a namespace.
- Myth: -o yaml prints exactly the file you applied.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting -n | No resources found, and you think the app is gone | Pass -n or set the context namespace |
| Running -A and scrolling | The real problem hides in hundreds of rows | Filter with -l, field selectors or a script |
| Filtering on status.phase!=Running | CrashLoopBackOff pods are missed | Check READY and STATUS columns instead |
| Trusting kubectl get all | ConfigMaps, Secrets and Ingresses are not shown | Name the kinds you need explicitly |
| Unquoted JSONPath in zsh | no matches found errors from the shell | Wrap expressions in single quotes |
| Copying -o yaml straight back into git | Status and server fields pollute your manifest | Keep your own source files in git |

---

## 10. Interview Questions on This Topic

kubectl get questions often come up early in a Kubernetes round, usually wrapped inside a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What happens when you run kubectl get pods? | kubeconfig context, HTTPS GET to the API server, auth and RBAC, JSON back, printed as a table |
| How do you list pods on one node? | --field-selector spec.nodeName=..., or -o wide and filter |
| How do you get just the image of a deployment? | -o jsonpath with .spec.template.spec.containers[0].image |
| Why does a crashing pod show Running? | Phase versus container state; CrashLoopBackOff is a waiting reason |
| How do you follow a rollout from the CLI? | kubectl get pods -w, plus kubectl rollout status |

#### A weak answer and a strong one

> kubectl get pods shows all the pods that are running in the cluster.

> kubectl get sends a GET to the API server using my kubeconfig context, so it lists pods in one namespace unless I pass -n or -A. The API server checks RBAC and returns JSON, and kubectl prints a table, or YAML, jsonpath or custom columns with -o. In an incident I filter with -l and field selectors, sort by restart count, and use -w to watch the fix roll out.

The strong answer explains the mechanism, mentions namespaces, and shows how the candidate actually uses the command under pressure.

---

## 11. Try This Today

Set up a free local cluster and practise every flag from this lesson in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name lab`, or use minikube with `minikube start`.
- **Add some pods:** `kubectl create deployment web --image=nginx:1.27 --replicas=3` and `kubectl create deployment bad --image=nginx:does-not-exist`.
- **Read them:** try `-o wide`, `-o yaml`, `--show-labels` and `-l app=web`, and spot why the bad pods show ImagePullBackOff.
- **Script it:** write a jsonpath query that prints each pod name with its node, then run `kubectl get pods -w` in one terminal while you scale web to 5 in another.

---

## 12. Key Takeaways

- kubectl get is a read only API call; the table is only one way of printing the JSON the API server returns.
- Always check scope first: -n for one namespace, -A for all of them.
- Running is a phase, not a health check. Read READY and RESTARTS too.
- Label and field selectors, -o jsonpath, custom columns and --sort-by turn a long list into a direct answer.
- -w streams changes live, which makes it the easiest way to watch a rollout or a crash loop.
- Next up is **describe**, which shows the detailed state and recent events of one object so you can learn why it looks the way get says it does.
