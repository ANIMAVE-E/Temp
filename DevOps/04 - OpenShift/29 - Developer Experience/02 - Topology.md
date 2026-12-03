# Topology

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-topology

Harsh was a platform engineer at an online grocery startup in Pune that delivers to about 35,000 homes a day. The storefront ran on OpenShift in a single project called `storefront-prod`, with 14 Deployments: web frontends, an orders API, a payments adapter, a cart cache, two workers and a few internal tools. Every one of them had been created by a different person over two years, and nobody had ever added a label beyond the defaults.

During the Diwali sale, checkout started failing for roughly one order in three. Harsh opened a terminal and ran `oc get pods`, which printed 41 lines of pod names with random suffixes. It took 22 minutes of scrolling, describing and guessing to find that two of the three `orders-api` pods were crash looping after a Secret was rotated. In that time the company lost an estimated ₹3.8 lakh of orders. The next week a new joiner asked a simple question, "which service talks to which?", and nobody could draw it from memory. Harsh decided the team needed one picture of the project that stayed true on its own.

![Map of this topic. A black header node says Topology and points to six parts. What it shows, a live map of workloads. Labels that drive it, part-of, runtime and name. Reading a node, the pod ring and decorators. Drawing connections with the connects-to annotation. Sale night replayed, 22 minutes down to 2. And interview questions, what they really ask.](../images/openshift-topology/1796030795101-467075340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Topology View Is

> 💡 **In one line**
> 
> Topology is the OpenShift web console view that draws the workloads in a project as a live graph, showing each Deployment, StatefulSet, DaemonSet, Helm release or Knative service as a node with its pod health, builds, routes and connections, all driven by labels and annotations on the real resources.

Topology is not a separate database or a diagram you maintain by hand. The console reads the resources in your current project through the Kubernetes API and redraws the picture as they change.

Because it only reads what is already in the cluster, Topology is as good as the metadata you give it. With no labels, you get a loose cloud of nodes with generic icons. With a few standard labels and annotations, you get application groups, language icons and arrows that show who calls whom.

---

## 2. Where to Find It in the Console

Older OpenShift 4 releases put Topology in the **Developer** perspective, under the left menu next to **+Add**. From OpenShift 4.19 the console moved to a unified view where the Developer perspective is off by default, and Topology is reached from the **Workloads** section of the main navigation. A cluster admin can turn the Developer perspective back on, so on your cluster it may sit in either place. The view itself works the same way.

| Control | Where it is | What it does |
|---|---|---|
| Project selector | Top of the page | Topology always shows one project at a time |
| Graph or List toggle | Top right of the view | Switch between the drawn graph and a grouped table |
| Display options | Toolbar dropdown | Show pod count or labels, expand or collapse groups |
| Filter by resource | Toolbar dropdown | Show only chosen kinds, such as Deployments or Helm releases |
| Find by name | Toolbar search box | Highlights matching nodes and dims the rest |
| Zoom and fit | Bottom left controls | Zoom in, zoom out, fit to screen, reset layout |

The List view shows the same groups as collapsible rows, which helps on a large project or a small laptop screen.

---

## 3. How Topology Builds the Picture

Every node, group and arrow comes from a field on a real resource. The console asks the API server for workloads, Services, Routes, Builds and Pods in the project, then uses a small set of well known labels and annotations to decide how to draw them.

![How the Topology picture is built, from top to bottom. Project resources: Deployments, Services, Routes and Builds. The console watches the API as your user, with live updates. Labels and annotations, highlighted in yellow: part-of, runtime and connects-to. At the bottom, the Topology graph in black: groups, icons, arrows and pod rings.](../images/openshift-topology/1796030796886-340472352.png)

*Topology is a live reading of the cluster. Change the metadata and the picture changes with it.*

| Key | Type | Effect in Topology |
|---|---|---|
| app.kubernetes.io/part-of | Label | Puts the workload inside a named application group box |
| app.openshift.io/runtime | Label | Sets the node icon, for example nodejs, java, python, redis |
| app.kubernetes.io/name | Label | Standard name of the app, shown in the side panel labels |
| app.kubernetes.io/component | Label | Role of the piece, such as frontend, backend, database |
| app.openshift.io/connects-to | Annotation | Draws an arrow from this workload to another one |
| app.openshift.io/vcs-uri | Annotation | Links the node to its Git repository for the edit source decorator |

> **Note**
> 
> Topology also respects your permissions. It watches the API as the logged in user, so if you can only view a project, you see the graph but the edit, scale and delete actions are not allowed.

---

## 4. Reading a Node

Each workload node packs a lot of information into a small circle. Learning to read it quickly is the real skill.

- **The pod ring:** the outer ring is split into segments, one colour per pod state. A healthy Deployment shows one solid running colour. Failed pods appear in red, and hovering over the ring lists how many pods are running, pending, failed or terminating.
- **The centre icon:** comes from the `app.openshift.io/runtime` label. Without it you get a generic icon.
- **Decorators:** small round buttons on the edge of the node. The one at the top right opens the Route URL when a Route exists. The one at the bottom left shows the latest build or pipeline run status. The one at the bottom right opens the source repository when the Git annotations are set.
- **The side panel:** clicking a node opens a panel with **Details**, **Resources** and **Observe** tabs. Resources lists pods with links to logs, plus builds, Services and Routes. Details lets you scale the pod count with up and down arrows.
- **The Actions menu:** in the side panel or on right click: edit labels, edit annotations, edit the Deployment, start a build, delete the workload.

The terminal equivalent of glancing at a ring is something like this. On an OpenShift 4.18 cluster during Harsh's incident the output looked like this; your names and ages will differ.

```bash
oc get deploy orders-api -n storefront-prod
oc get pods -n storefront-prod -l app=orders-api
```

```plaintext
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
orders-api   1/3     3            1           212d
NAME                          READY   STATUS             RESTARTS        AGE
orders-api-6f9c7d8b5d-2kq7x   1/1     Running            0               3h12m
orders-api-6f9c7d8b5d-8wzlp   0/1     CrashLoopBackOff   9 (2m14s ago)   24m
orders-api-6f9c7d8b5d-tq4mr   0/1     CrashLoopBackOff   9 (1m51s ago)   24m
```

Topology shows the same fact without typing anything: a ring that is one third running and two thirds red.

---

## 5. Grouping Workloads With Labels

The fastest improvement is the `app.kubernetes.io/part-of` label. Every workload with the same value is drawn inside one application group, a box with the group name on it. Add the runtime label at the same time so every node gets a meaningful icon.

```bash
oc label deployment/orders-api -n storefront-prod \
  app.kubernetes.io/part-of=checkout \
  app.kubernetes.io/component=backend \
  app.openshift.io/runtime=nodejs

oc label deployment/orders-db -n storefront-prod \
  app.kubernetes.io/part-of=checkout \
  app.kubernetes.io/component=database \
  app.openshift.io/runtime=postgresql
```

*Labels go on the Deployment itself, not on the pod template, because Topology reads the workload's own metadata.*

```plaintext
deployment.apps/orders-api labeled
deployment.apps/orders-db labeled
```

Check the result from the terminal with label columns. The `-L` flag adds a column for each label key, named after the last part of the key.

```bash
oc get deploy -n storefront-prod -l app.kubernetes.io/part-of=checkout -L app.kubernetes.io/component -L app.openshift.io/runtime
```

```plaintext
NAME         READY   UP-TO-DATE   AVAILABLE   AGE    COMPONENT   RUNTIME
orders-api   3/3     3            3           212d   backend     nodejs
orders-db    1/1     1            1           212d   database    postgresql
```

Labels added with `oc label` get overwritten the next time someone applies an old manifest, so the lasting fix is to put them in Git. Here is how the orders API manifest looks with Topology metadata built in.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: storefront-prod
  labels:
    app: orders-api
    app.kubernetes.io/name: orders-api
    app.kubernetes.io/part-of: checkout
    app.kubernetes.io/component: backend
    app.openshift.io/runtime: nodejs
  annotations:
    app.openshift.io/connects-to: '[{"apiVersion":"apps/v1","kind":"Deployment","name":"orders-db"}]'
    app.openshift.io/vcs-uri: https://github.com/example-grocer/orders-api.git
    app.openshift.io/vcs-ref: main
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: quay.io/example-grocer/orders-api:2.14.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: orders-db-credentials
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*The pod template keeps only the selector label. The Topology labels and annotations sit on the Deployment metadata.*

In the graph you can also move a node into a group by holding **Shift** and dragging it into the group box. The console simply sets the part-of label for you, which means the same manifest drift problem applies.

---

## 6. Drawing Connections Between Workloads

Arrows in Topology are **visual connectors**. They come from the `app.openshift.io/connects-to` annotation on the source workload, which lists the targets by API version, kind and name. You can also drag from the small arrow handle that appears when you hover over a node and drop it on another node, which writes the same annotation.

```bash
oc annotate deployment/web -n storefront-prod \
  'app.openshift.io/connects-to=[{"apiVersion":"apps/v1","kind":"Deployment","name":"orders-api"},{"apiVersion":"apps/v1","kind":"Deployment","name":"cart-cache"}]' \
  --overwrite
```

*One annotation can list several targets. --overwrite replaces any earlier value.*

```plaintext
deployment.apps/web annotated
```

> 💡 **A picture, not a network rule**
> 
> A connector is documentation that lives on the resource. It does not open a port, create a Service or allow traffic. If a NetworkPolicy blocks web from reaching orders-api, the arrow is still drawn, so always confirm real connectivity with a request from inside a pod.

Older consoles also offered a binding connector backed by the Service Binding Operator. That operator is deprecated, so new projects should stick to visual connectors and pass connection details through Secrets and environment variables.

---

## 7. Harsh's Sale Night, Replayed Properly

Harsh spent one afternoon adding labels and annotations to all 14 manifests in the team's Git repository: four groups called `web`, `checkout`, `delivery` and `tools`, a runtime label on everything, and arrows for the nine real service calls. A month later a Secret rotation broke the orders API again during a weekend sale.

![Incident flow in two rows. First row: open Topology on project storefront-prod. Spot the red ring on orders-api, highlighted in yellow, with 1 of 3 pods ready. Open the side panel and go to the Resources tab to see the pod list. Second row: the pod logs, highlighted in yellow, say DB_PASSWORD is not set. Fix and roll out, shown in black, and the ring goes back to 3 of 3.](../images/openshift-topology/1796030799033-170999770.png)

*With a labelled project, the broken workload is visible at a glance, and its logs are two clicks away.*

1. **Open the picture:** Topology for `storefront-prod`, with the checkout group expanded.
2. **Find the red:** the orders-api node shows a ring that is mostly red, and the arrow from web confirms which user path it breaks.
3. **Drill in:** click the node, open the Resources tab, and click *View logs* on a failing pod.
4. **Read the cause:** the log says `DB_PASSWORD is not set`, because the rotated Secret dropped a key.
5. **Fix it in Git:** restore the key in the sealed Secret, let the GitOps sync apply it, then restart the rollout.
6. **Watch it heal:** the ring turns fully running, and the side panel shows 3 of 3 pods.

```bash
oc rollout restart deployment/orders-api -n storefront-prod
oc rollout status deployment/orders-api -n storefront-prod --timeout=120s
```

```plaintext
deployment.apps/orders-api restarted
Waiting for deployment "orders-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "orders-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "orders-api" successfully rolled out
```

From first alert to the right pod's logs took about 2 minutes instead of 22. Harsh also added a small check to the CI pipeline so new Deployments cannot be merged without the two most useful labels.

```bash
#!/usr/bin/env bash
set -euo pipefail

status=0
for f in deploy/*.yaml; do
  for key in app.kubernetes.io/part-of app.openshift.io/runtime; do
    if ! grep -q "${key}:" "$f"; then
      echo "missing ${key} in ${f}"
      status=1
    fi
  done
done
exit "$status"
```

*check-topology-labels.sh fails the pipeline when a manifest is missing the group or runtime label.*

---

## 8. Common Myths

**✅ Pros**

- Reality: Topology is a live view of real resources and updates as the cluster changes.
- Reality: arrows are annotations only; traffic is controlled by Services and NetworkPolicies.
- Reality: a few standard labels in Git make the graph useful for everyone, including the terminal.
- Reality: senior engineers use it in incidents because a red ring is faster than reading 40 pod lines.

**❌ Cons**

- Myth: Topology is a static diagram someone has to keep up to date.
- Myth: drawing a connector lets two services talk to each other.
- Myth: grouping in the console is enough, there is no need to touch manifests.
- Myth: Topology is a beginner toy and real engineers only use the CLI.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting part-of only on the pod template | Topology does not group the workload | Set it on the Deployment metadata labels |
| Grouping by drag and drop only | The next GitOps sync wipes the change | Add labels and annotations to the manifests in Git |
| Typos in runtime values | Nodes fall back to a generic icon | Use common values like nodejs, java, python, golang |
| Trusting an arrow as proof of connectivity | Traffic may still be blocked | Test with curl from inside the source pod |
| Looking at the wrong project | The graph looks empty or wrong | Check the project selector before anything else |

---

## 10. Interview Questions on This Topic

OpenShift roles often ask how you would help developers see and debug their own apps. Topology is a good answer when you can explain what drives it.

| Question | What a strong answer includes |
|---|---|
| What is the Topology view? | A live graph of workloads in one project, with pod rings, decorators and a side panel |
| How are application groups formed? | The app.kubernetes.io/part-of label on the workload metadata |
| Where do the arrows come from? | The app.openshift.io/connects-to annotation, which is visual only |
| How do you set the node icon? | The app.openshift.io/runtime label |
| How do you keep the picture correct? | Labels and annotations in Git manifests, plus a CI check |

#### A weak answer and a strong one

> Topology is a page in the console where you can see your pods as circles.

> Topology draws every workload in a project as a node with a pod status ring, build and route decorators, and a side panel for logs and scaling. Groups come from the part-of label, icons from the runtime label and arrows from the connects-to annotation. On my last team I put those in the Git manifests with a CI check, and our time to find a failing service during incidents dropped from about 20 minutes to 2.

The strong answer names the exact metadata, admits that the arrows are visual, and ends with a measured result the interviewer can ask about.

---

## 11. Try This Today

You can do this on the free Red Hat Developer Sandbox or on OpenShift Local on your laptop. It takes about 20 minutes.

- **Create two workloads:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2` and `oc create deployment api --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Open Topology:** find it in the console for your project and note the two loose nodes with generic icons.
- **Group them:** `oc label deployment/web deployment/api app.kubernetes.io/part-of=demo` and watch the group box appear.
- **Connect them:** `oc annotate deployment/web 'app.openshift.io/connects-to=[{"apiVersion":"apps/v1","kind":"Deployment","name":"api"}]'` and look for the arrow.
- **Break one:** `oc set image deployment/api httpd-24=registry.access.redhat.com/ubi9/no-such-image`, watch the ring change, read the pod events in the side panel, then fix it.

---

## 12. Key Takeaways

- Topology is a live graph of the workloads in one project, read straight from the API.
- The pod ring, decorators and side panel answer most health questions without typing a command.
- Groups come from `app.kubernetes.io/part-of` and icons from `app.openshift.io/runtime`.
- Arrows come from the `app.openshift.io/connects-to` annotation and are documentation only.
- Keep all Topology metadata in Git manifests so the picture survives every sync.
- Next up is **Import from Git**, which shows how OpenShift turns a repository URL into a build, a Deployment, a Service and a Route in one form, already labelled for Topology.
