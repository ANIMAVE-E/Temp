# oc get

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-get

Charvi was a site reliability engineer at an edtech company in Hyderabad. On board exam results day, about 2 lakh students hit the results portal within the first 15 minutes. The platform ran on OpenShift 4.18 with roughly 400 pods spread across 12 projects. At 10:07 AM the head of engineering posted a simple question in the war room channel: which pods have restarted in the last hour, and which nodes are they on?

Charvi opened the web console and clicked through the projects one by one, opening each deployment and scrolling through its pods. By the time a list was ready, 25 minutes had passed, two more pods had restarted and the list was already wrong. A senior colleague answered the same question later that afternoon in about ten seconds, using one `oc get` command with the right flags. This lesson is about that command.

![Map of this topic. A black header node reads oc get and points to six parts. What oc get does, list objects fast. Scope and selectors, -n, -A, -l and fields. OpenShift resources, routes, builds and operators. Output formats, wide, yaml and jsonpath. Charvi's results day, 400 pods and one question. Interview questions, what they really ask.](../images/openshift-oc-get/1796032850916-870542669.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc get Actually Does

> 💡 **In one line**
> 
> `oc get` asks the API server for a list of objects of one or more types, filtered by project, labels or fields, and prints them as a table, or as YAML, JSON or exactly the fields you ask for.

`oc get` is the command you will type more than any other on OpenShift. It works exactly like `kubectl get`, because `oc` includes the full kubectl feature set, and it also understands OpenShift types such as Routes, Projects, BuildConfigs, ImageStreams and ClusterOperators.

It is read only. It never changes the cluster, so it is safe on production as long as your role allows the `list` or `get` verb on that resource. If it does not, you see a *Forbidden* error that names the missing verb and resource, which is useful information in itself.

> oc get answers what exists and what state it is in. Everything else in debugging starts from that answer.

---

## 2. How oc get Talks to the Cluster

When you press Enter, `oc` reads your kubeconfig to find the API server, your token and your current project. It sends one LIST request, and the filtering by label or field happens on the server, not in your terminal. For the default table view, the API server itself decides the columns, which is why `oc get` shows sensible columns even for custom resources installed by operators.

![How oc get works, in two rows read left to right. The yellow start node is the command oc get pods -l app=api in your terminal. It reads the kubeconfig for the server, token and project. The API server checks your RBAC list rights. A server side filter applies labels and fields. The server returns a table response with columns chosen by the server. The black final node is printed rows, or yaml, json or jsonpath output.](../images/openshift-oc-get/1796032852006-240729686.png)

*One request, filtered on the server, formatted in your terminal.*

Because filters run on the server, `oc get pods -l app=results-api` moves far less data than `oc get pods | grep results-api`, and it matches labels exactly instead of matching any text that happens to contain the word.

---

## 3. Scope: Projects, Names and Selectors

```bash
oc get pods
oc get pods -n results
oc get pods -A
oc get pod results-api-6d8f9c7b5-x2kqp -n results
oc get deploy,svc,route -n results
oc get pods -n results -l app=results-api
oc get pods -n results -l 'tier in (web,api)' --show-labels
oc get pods -A --field-selector=status.phase!=Running
oc get pods -A --field-selector=spec.nodeName=worker-3.ocp.edu.internal
```

*Current project, a named project, all projects, one object, several types at once, a label, a set based label, a field on phase and a field on node.*

- **No -n:** uses your current project, the one `oc project` set. Most "where are my pods" confusion starts here.
- **-n and -A:** `-n` picks one project, `-A` (or `--all-namespaces`) lists across every project you can read.
- **-l:** label selectors. Equality (`app=results-api`), inequality (`env!=dev`) and set based forms (`tier in (web,api)`).
- **--field-selector:** filters on a few built in fields such as `status.phase`, `spec.nodeName` and `metadata.name`. Not every field is supported; restart count, for example, is not.
- **Several types:** comma separated types in one call, like `deploy,svc,route`.

> **Note**
> 
> `oc get all` does not mean everything. It lists the resources that belong to the *all* category, such as pods, services, deployments and, on OpenShift, routes and build objects. ConfigMaps, Secrets, PersistentVolumeClaims and RoleBindings are not in it.

---

## 4. Output Formats That Do Real Work

The default table is for reading. The other formats are for answering precise questions and for scripts. The outputs below are from the OpenShift 4.18 cluster in the story; your names and numbers will differ.

#### -o wide: where is it running?

```bash
oc get pods -n results -o wide
```

```plaintext
NAME                          READY   STATUS    RESTARTS      AGE   IP            NODE                        NOMINATED NODE   READINESS GATES
results-api-6d8f9c7b5-x2kqp   1/1     Running   4 (12m ago)   3h    10.131.2.18   worker-3.ocp.edu.internal   <none>           <none>
results-api-6d8f9c7b5-m7rtd   1/1     Running   0             3h    10.128.4.22   worker-1.ocp.edu.internal   <none>           <none>
results-web-5b7c4d9f8-qq2lz   1/1     Running   3 (9m ago)    3h    10.131.2.31   worker-3.ocp.edu.internal   <none>           <none>
```

#### custom-columns and sort-by: exactly the columns you want

```bash
oc get pods -A \
  -o custom-columns='PROJECT:.metadata.namespace,NAME:.metadata.name,NODE:.spec.nodeName,RESTARTS:.status.containerStatuses[0].restartCount' \
  --sort-by='.status.containerStatuses[0].restartCount' | tail -4
```

*Every pod in every project, with project, name, node and restart count of the first container, sorted so the worst offenders are at the bottom.*

```plaintext
results         results-web-5b7c4d9f8-qq2lz       worker-3.ocp.edu.internal   3
results         results-api-6d8f9c7b5-x2kqp       worker-3.ocp.edu.internal   4
notifications   sms-sender-7f6d5c8b9-p4kzn        worker-3.ocp.edu.internal   6
results         results-pdf-84c9b7d6f-hn2wq       worker-3.ocp.edu.internal   9
```

This is the command the senior colleague ran. Every restarting pod sat on `worker-3`, which pointed straight at the node rather than at the applications.

#### jsonpath and -o name: one value for a script

```bash
oc get route results-web -n results -o jsonpath='{.spec.host}{"\n"}'
oc get pods -n results -l app=results-api -o name
oc get pods -n results -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\n"}{end}'
```

*The public host of a route, the names of matching pods, and a tab separated name and phase list.*

```plaintext
results-web-results.apps.ocp.edu.internal
pod/results-api-6d8f9c7b5-x2kqp
pod/results-api-6d8f9c7b5-m7rtd
results-api-6d8f9c7b5-x2kqp	Running
results-api-6d8f9c7b5-m7rtd	Running
results-web-5b7c4d9f8-qq2lz	Running
```

#### -o yaml and -w: the full object, and live changes

```bash
oc get deploy results-api -n results -o yaml
oc get pods -n results -w
```

*`-o yaml` shows the object as the API server stores it, including status. `-w` keeps the command open and prints a new line every time a pod changes.*

![Decision tree for choosing an oc get output. The black start node asks what you need. Three branches: a quick health check that you are reading, leading to the default output or -o wide, plus -w to watch. One field per object that a script reads, leading to -o jsonpath or -o name, or custom-columns. The whole object to debug or compare, leading to -o yaml, or -o json with jq.](../images/openshift-oc-get/1796032852782-940408477.png)

*Pick the output by who reads it: you, a script, or a diff.*

---

## 5. OpenShift Resources You Will Get Every Day

| Command | Short name | What it tells you |
|---|---|---|
| oc get projects | none | Projects you can see |
| oc get routes | route | Public hostnames, TLS termination and target services |
| oc get buildconfigs and oc get builds | bc, build | How images are built and whether the last build passed |
| oc get imagestreams | is | Image tags tracked inside the cluster |
| oc get clusterversion | none | Cluster version and whether an update is running |
| oc get clusteroperators | co | Health of every platform component |
| oc get machineconfigpools | mcp | Whether node configuration rollouts are done |
| oc get events --sort-by=.lastTimestamp | ev | Recent events in time order |

```bash
oc get clusterversion
oc get co | head -4
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.18.12   True        False         12d     Cluster version is 4.18.12
NAME                       VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication             4.18.12   True        False         False      12d
baremetal                  4.18.12   True        False         False      40d
cloud-controller-manager   4.18.12   True        False         False      40d
```

Run `oc api-resources` to see every type the cluster knows, with short names and whether it is namespaced. That list includes types added by operators you installed.

---

## 6. A Small Script Built on oc get

Charvi later wrote a tiny report for the war room that prints restart counts per node across all projects. It uses jsonpath, never the default table, because table columns are meant for people and can change between versions.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get pods -A \
  -o jsonpath='{range .items[*]}{.spec.nodeName}{" "}{.status.containerStatuses[0].restartCount}{"\n"}{end}' \
  | awk 'NF == 2 { restarts[$1] += $2 } END { for (n in restarts) print restarts[n], n }' \
  | sort -rn \
  | head -5
```

*restarts-by-node.sh sums container restarts per node. It passes shellcheck cleanly.*

```plaintext
31 worker-3.ocp.edu.internal
4 worker-1.ocp.edu.internal
2 worker-2.ocp.edu.internal
0 master-0.ocp.edu.internal
```

---

## 7. Charvi's Results Day, Replayed Properly

1. **Scope it:** `oc get pods -A --field-selector=status.phase!=Running` shows two pods stuck in Pending and nothing else unusual.
2. **Find restarts:** the custom-columns command sorted by restart count shows every bad pod on `worker-3`.
3. **Check the node:** `oc get node worker-3.ocp.edu.internal -o wide` shows it Ready, so `oc describe node` comes next and reports memory pressure.
4. **Act:** the team cordons and drains the node, and the pods move to healthy workers.
5. **Watch:** `oc get pods -n results -w` confirms the new pods start and stay at zero restarts.

The whole answer took under two minutes, and it was right at the moment it was posted.

> 💡 **What changed**
> 
> Charvi had the same access and the same cluster. Clicking through a console shows one project at a time. oc get with -A, a selector and the right output format asks the whole cluster one precise question and gets one precise answer.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc get all lists only the all category; ConfigMaps and Secrets are separate.
- Reality: -l and --field-selector filter on the server and match exactly.
- Reality: jsonpath and -o name give stable output that scripts can trust.
- Reality: oc get is read only and safe to run on production.

**❌ Cons**

- Myth: oc get all shows every object in a project.
- Myth: piping to grep is just as good as a selector.
- Myth: scripts can safely parse the default table columns.
- Myth: running oc get too often can change or restart pods.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting -n | No resources found, because you are in another project | Pass -n or check oc project first |
| Trusting oc get all | Missing ConfigMaps, Secrets and PVCs in reviews | Name the types you need explicitly |
| Using grep instead of -l | Partial text matches and extra data over the wire | Use label and field selectors |
| Parsing the default table in scripts | Scripts break when columns change | Use -o jsonpath, -o name or -o json |
| Running -A with -o yaml on a big cluster | Huge output and a slow API call | Narrow with -l or -n before asking for full objects |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you list pods on one node across the cluster? | -A with --field-selector=spec.nodeName=NODE |
| Difference between oc get -o yaml and oc describe? | Raw stored object versus a readable report that adds events |
| How would a script read a route hostname? | -o jsonpath='{.spec.host}', never the table output |
| Does oc get all list everything? | No, only the all category; ConfigMaps and Secrets are separate |
| How do you find the pods restarting most? | custom-columns with restartCount and --sort-by |

#### A weak answer and a strong one

> I run oc get pods and look through the list, and if there are many I use grep.

> For a quick look I use oc get with -o wide. For precise questions I filter on the server with -l and --field-selector, and I add -A when the question is cluster wide. Scripts use jsonpath or -o name, because table columns can change. On results day I found every restarting pod in one command by sorting custom columns on restartCount, and they were all on one node.

The strong answer picks tools by purpose, explains why scripts avoid table output, and backs it with a real incident.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. This takes about 20 minutes.

- **Deploy something:** `oc new-app --image=registry.access.redhat.com/ubi9/httpd-24 --name=web`, then `oc expose service/web`.
- **Read it four ways:** run `oc get pods`, `oc get pods -o wide`, `oc get pods -o name` and `oc get pod NAME -o yaml`, and note what each adds.
- **Pull one field:** print the route host with `-o jsonpath='{.spec.host}'` and open it in a browser.
- **Watch a change:** run `oc get pods -w` in one terminal and `oc scale deployment/web --replicas=3` in another.

---

## 12. Key Takeaways

- oc get lists objects of any type and is read only, so it is safe on production.
- Scope with -n or -A, and filter on the server with -l and --field-selector.
- Use -o wide for people, jsonpath, custom-columns or -o name for scripts, and -o yaml for the full object.
- oc get all is a category, not every object in the project.
- OpenShift adds types like routes, builds, imagestreams and clusteroperators to the same command.
- Next up is **oc describe**, which turns one object and its events into a readable report so you can see why something is broken, not just that it is.
