# Operator pattern

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-pattern

Jiya was the only platform engineer on a team of four at a logistics company in Pune that runs on OpenShift. Fourteen product teams used Redis caches, and every new cache followed a 32 step wiki runbook: create a StatefulSet, a Service, a Secret, a PodDisruptionBudget, a ServiceMonitor, then check that three pods came up on three different nodes. Each request took about two hours, and eleven of them arrived in one quarter.

Then came the night that hurt. During routine node patching at 3:20 AM, a node drained and the orders cache dropped to one pod. Weeks earlier someone had scaled that StatefulSet down to 1 while debugging and never scaled it back. Nobody noticed until checkout slowed and about 1,800 delivery bookings timed out over 25 minutes. Jiya realised the runbook lived in a wiki and in people's heads, and neither of those wakes up at 3 AM. What Jiya needed was software that holds the runbook and keeps applying it. That software is an Operator, and the way it is built is called the Operator pattern.

![Map of this topic. A black header node, Operator pattern, points to six parts. The control loop: observe, compare, act. CRD plus controller: the two halves. Reconcile code: idempotent and level triggered. Capability levels: basic install to auto pilot. Jiya's cache platform: 2 hours down to 4 minutes. Interview questions: what they really ask.](../images/openshift-operator-pattern/1796023741488-404275271.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Operator Pattern Is

> 💡 **In one line**
> 
> The Operator pattern extends Kubernetes with a custom resource that describes what you want, plus a custom controller that runs a loop to make the cluster match it, so the operational knowledge of a human expert is written down as code that runs all the time.

CoreOS introduced the term in 2016 to describe software that manages a complex application the way a skilled human operator would. Red Hat later acquired CoreOS, and today OpenShift itself is run by Operators. The cluster version, the ingress routers, the internal registry and the monitoring stack are all managed by Operators that you can list with `oc get clusteroperators`.

The pattern has exactly two pieces. A **Custom Resource Definition (CRD)** adds a new type to the Kubernetes API, such as `CacheCluster`. A **controller** is a program, usually running as a pod, that watches objects of that type and keeps acting until reality matches the spec. Everything else, such as installers, catalogs and upgrades, sits on top of these two pieces.

> A Deployment is a built in Operator for stateless pods. The Operator pattern lets you build the same thing for your own application.

---

## 2. The Control Loop at the Heart of It

Kubernetes already works this way. When you set `replicas: 3` on a Deployment, you do not tell Kubernetes how to start pods. The Deployment controller keeps comparing the desired count with the actual count and acts on the difference. An Operator uses the same loop for knowledge Kubernetes does not have, such as how to fail over Redis, take a database backup or rotate a certificate.

- **Observe:** watch the custom resource and every object it owns through the API server.
- **Compare:** work out the difference between the desired state in `spec` and what actually exists.
- **Act:** create, patch or delete objects to close the gap, then write what you saw into `status`.

![Operator architecture from top to bottom. A team or a GitOps tool applies a CacheCluster custom resource. The API server and etcd store this desired state, highlighted in yellow. The operator controller, shown in black, watches the API server and reconciles. The controller manages three things in one row: a StatefulSet with 3 Redis pods, a Service with a stable name on port 6379, and the status that it writes back to the custom resource, highlighted in yellow.](../images/openshift-operator-pattern/1796023742274-739429213.png)

*The CR holds intent. The controller owns everything needed to make that intent real.*

The loop never finishes. A healthy controller reconciles when something changes and also on a regular resync, so drift that no event reported still gets fixed.

---

## 3. The Two Halves: CRD and Custom Resource

First Jiya defined the new API. This CRD adds a namespaced `CacheCluster` type in the `cache.example.com` group, validates the size, defaults the Redis version and adds useful columns to `oc get`.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: cacheclusters.cache.example.com
spec:
  group: cache.example.com
  scope: Namespaced
  names:
    plural: cacheclusters
    singular: cachecluster
    kind: CacheCluster
    shortNames:
      - cc
  versions:
    - name: v1
      served: true
      storage: true
      subresources:
        status: {}
      additionalPrinterColumns:
        - name: Size
          type: integer
          jsonPath: .spec.size
        - name: Ready
          type: integer
          jsonPath: .status.readyReplicas
        - name: Phase
          type: string
          jsonPath: .status.phase
        - name: Age
          type: date
          jsonPath: .metadata.creationTimestamp
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required:
                - size
              properties:
                size:
                  type: integer
                  minimum: 1
                  maximum: 9
                version:
                  type: string
                  enum:
                    - "6"
                    - "7"
                  default: "7"
            status:
              type: object
              x-kubernetes-preserve-unknown-fields: true
```

*The `status` subresource means users edit `spec` and only the controller writes `status`.*

A product team now asks for a cache with ten lines of YAML instead of a ticket:

```yaml
apiVersion: cache.example.com/v1
kind: CacheCluster
metadata:
  name: orders-cache
  namespace: orders
spec:
  size: 3
  version: "7"
```

```bash
oc apply -f cachecluster-crd.yaml
oc apply -f orders-cache.yaml
oc get cc -n orders
```

*Applying the CRD needs cluster admin rights. Creating a CacheCluster only needs rights in the namespace.*

On an OpenShift 4.18 cluster with the controller running, the output looks like this; your names and ages will differ.

```plaintext
customresourcedefinition.apiextensions.k8s.io/cacheclusters.cache.example.com created
cachecluster.cache.example.com/orders-cache created
NAME           SIZE   READY   PHASE   AGE
orders-cache   3      3       Ready   94s
```

> **Note**
> 
> A CRD on its own does nothing. You can create a thousand CacheCluster objects and no pod will start until a controller is watching that type. The CRD is the form; the controller is the person who reads the form and does the work.

---

## 4. Writing a Reconcile Function

Most production Operators are written in Go with the Operator SDK, which builds on the controller runtime library. The Operator SDK also supports Ansible and Helm based Operators. To keep the idea readable, here is a small Operator in Python using the open source **Kopf** framework. It is simplified for learning and does not do real Redis replication.

```python
import kopf
import kubernetes

GROUP, VERSION, PLURAL = "cache.example.com", "v1", "cacheclusters"


def desired_statefulset(name, namespace, size, version):
    labels = {"app.kubernetes.io/name": name, "app.kubernetes.io/managed-by": "cache-operator"}
    return {
        "apiVersion": "apps/v1",
        "kind": "StatefulSet",
        "metadata": {"name": name, "namespace": namespace, "labels": labels},
        "spec": {
            "serviceName": name,
            "replicas": size,
            "selector": {"matchLabels": labels},
            "template": {
                "metadata": {"labels": labels},
                "spec": {
                    "containers": [
                        {
                            "name": "redis",
                            "image": f"registry.redhat.io/rhel9/redis-{version}",
                            "ports": [{"containerPort": 6379}],
                        }
                    ]
                },
            },
        },
    }


@kopf.on.resume(GROUP, VERSION, PLURAL)
@kopf.on.create(GROUP, VERSION, PLURAL)
@kopf.on.update(GROUP, VERSION, PLURAL)
@kopf.timer(GROUP, VERSION, PLURAL, interval=30)
def reconcile(spec, name, namespace, body, patch, logger, **_):
    apps = kubernetes.client.AppsV1Api()
    desired = desired_statefulset(name, namespace, spec["size"], spec.get("version", "7"))
    kopf.adopt(desired, owner=body)
    try:
        current = apps.read_namespaced_stateful_set(name, namespace)
    except kubernetes.client.ApiException as err:
        if err.status != 404:
            raise
        apps.create_namespaced_stateful_set(namespace, desired)
        logger.info(f"created StatefulSet {name} with {spec['size']} replicas")
        patch.status["phase"] = "Creating"
        return
    if current.spec.replicas != spec["size"]:
        apps.patch_namespaced_stateful_set(name, namespace, desired)
        logger.info(f"drift fixed: replicas {current.spec.replicas} -> {spec['size']}")
    ready = current.status.ready_replicas or 0
    patch.status["readyReplicas"] = ready
    patch.status["phase"] = "Ready" if ready == spec["size"] else "Progressing"
```

*One handler for create, update, resume and a 30 second timer. Whatever triggered it, the logic is the same: read desired, read actual, fix the difference.*

Look at what the function does not do. It never asks what changed. It reads the whole desired state, reads the whole actual state and acts on the difference. That is the most important rule of the pattern.

- **Level triggered, not edge triggered:** react to the current state, not to the event. Events can be missed or arrive twice; the current state is always available.
- **Idempotent:** running reconcile ten times in a row must give the same result as running it once.
- **Owner references:** `kopf.adopt` marks the StatefulSet as owned by the CR, so deleting the CR garbage collects its children.
- **Status is the report card:** write what you observed into `status` so humans and tools can read it without reading logs.

In Go the same scaffolding comes from two commands, which generate the CRD types, the controller skeleton and the RBAC rules:

```bash
operator-sdk init --domain example.com --repo github.com/jiya/cache-operator
operator-sdk create api --group cache --version v1 --kind CacheCluster --resource --controller
```

*The generated `Reconcile` method follows exactly the read, compare, act shape shown above.*

---

## 5. Status, Conditions and Finalizers

Good Operators report health through standard `conditions`, the same shape Deployments and ClusterOperators use. After Jiya added an Available condition to the controller, `oc get cc orders-cache -n orders -o yaml` showed this status:

```plaintext
status:
  phase: Ready
  readyReplicas: 3
  conditions:
  - type: Available
    status: "True"
    reason: AllReplicasReady
    lastTransitionTime: "2026-11-30T04:12:09Z"
```

When an Operator manages something outside the cluster, such as a cloud bucket or a DNS record, it adds a **finalizer** to the CR. Deleting the CR then only sets a deletion timestamp. The controller cleans up the outside resource, removes its finalizer, and only then does the object disappear. Without this, deleting a CR would leave paid cloud resources running with nobody tracking them.

---

## 6. Capability Levels and When to Use the Pattern

The Operator Framework describes five capability levels. OperatorHub in the OpenShift console shows this level for every Operator, so it is worth knowing what each one means.

| Level | Name | What the Operator can do | Example task |
|---|---|---|---|
| 1 | Basic Install | Installs the app and its configuration from a CR | Create the StatefulSet and Service |
| 2 | Seamless Upgrades | Upgrades the app and itself without manual steps | Roll Redis 6 to Redis 7 safely |
| 3 | Full Lifecycle | Backup, restore, failure recovery | Take a nightly snapshot and restore it |
| 4 | Deep Insights | Metrics, alerts, log processing | Expose a ServiceMonitor and alert rules |
| 5 | Auto Pilot | Auto scaling, tuning, anomaly handling | Add replicas when memory crosses 80% |

The pattern is not the answer to everything. Compare it with the tools you may already use.

| Approach | Runs after install? | Fixes drift? | Best for |
|---|---|---|---|
| Plain YAML or Kustomize | No | Only when someone applies again | Simple stateless apps |
| Helm chart | No, it templates and installs | No | Packaging and sharing apps |
| Ansible playbook from CI | No, runs and exits | Only on the next run | One time setup and VMs |
| Operator | Yes, always running | Yes, continuously | Stateful apps with day 2 operations |

---

## 7. Jiya's Cache Platform, Rebuilt

Jiya turned the 32 step runbook into a CacheCluster Operator over three weeks, starting at level 1 and adding level 3 features one at a time. This is the rollout order that worked:

1. **Write the CRD first:** agree the API with two product teams before writing any controller code, because changing an API later is painful.
2. **Build basic install:** the StatefulSet, Service, Secret and PodDisruptionBudget from one CR.
3. **Add drift correction:** the 30 second timer resets any hand edited replica count.
4. **Report status:** phase, ready replicas and an Available condition.
5. **Run the controller with least privilege:** a ServiceAccount whose RBAC covers only StatefulSets, Services, Secrets and CacheClusters.
6. **Migrate one cache at a time:** adopt existing caches under CRs and delete the wiki page last.

A month later the same patching night happened again. A node drained and the orders cache lost a pod. This time the chain below ran in under a minute, and nobody's phone rang.

![Reconcile on a real event, in two rows. First row: a node is drained and one cache pod is gone. A watch event arrives because the StatefulSet changed. The key orders/orders-cache is added to the work queue, highlighted in yellow. Second row: reconcile runs and sees desired 3 but ready 2, highlighted in yellow. The controller acts, fixing any drift and updating status. The final outcome in black: back to 3 ready pods and phase Ready.](../images/openshift-operator-pattern/1796023743035-926891591.png)

*The controller does not need to know why a pod disappeared. It only needs to see that reality no longer matches the spec.*

> 💡 **What changed**
> 
> The runbook did not get shorter. It moved from a wiki into a controller that reads it every 30 seconds. New caches now take about 4 minutes instead of 2 hours, and the scale down mistake that caused 25 minutes of failed bookings cannot survive longer than one resync.

---

## 8. Common Myths

**✅ Pros**

- Reality: an Operator is just a CRD plus a controller pod; you can read its code and its RBAC.
- Reality: Operators make most sense for stateful apps with real day 2 work such as backups and failover.
- Reality: you can write Operators in Go, Python, Java, Ansible or Helm with the right framework.
- Reality: a good Operator is level triggered and safe to restart at any moment.

**❌ Cons**

- Myth: Operators are magic that only Red Hat can build.
- Myth: every app should have its own Operator.
- Myth: Operators must be written in Go.
- Myth: if the Operator pod restarts, it loses track of everything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Coding against events, such as on scale do X | A missed event leaves the app broken forever | Read full desired and actual state on every reconcile |
| Non idempotent actions | Each retry creates another Service or backup | Check before creating, use create or patch |
| No owner references | Deleting the CR leaves orphan pods running | Set the CR as owner of every child |
| Controller with cluster admin rights | A bug can damage the whole cluster | Give the ServiceAccount only the verbs it needs |
| Changing the CRD schema casually | Existing CRs fail validation or lose fields | Version the API and plan migrations |

---

## 10. Interview Questions on This Topic

This often comes right after a question on Deployments.

| Question | What a strong answer includes |
|---|---|
| What is an Operator? | CRD plus custom controller that encodes operational knowledge, runs continuously |
| What does reconcile mean? | Compare desired spec with actual state and act on the difference, repeatedly |
| Level vs edge triggered? | React to current state, not to individual events, so missed events do not matter |
| Operator vs Helm chart? | Helm installs once; an Operator keeps managing upgrades, failover and drift |
| Why finalizers? | Clean up external resources before the CR is removed from etcd |

#### A weak answer and a strong one

> An Operator is a tool from Red Hat that installs applications on OpenShift.

> An Operator is the Kubernetes controller pattern applied to one application. A CRD gives users an API like CacheCluster, and a controller reconciles it, comparing spec with what exists and fixing the difference on every event and on a resync. I built one for Redis caches that set owner references, reported conditions in status and corrected a replica count someone had edited by hand.

The strong answer explains the mechanism, uses the words reconcile and status correctly, and ends with real work that invites follow up questions.

---

## 11. Try This Today

You can practise the whole pattern for free on your laptop in about 45 minutes.

- **Get a cluster:** install kind and run `kind create cluster`, or use OpenShift Local with a free Red Hat developer account if your laptop has about 16 GB of RAM.
- **Create the API:** save the CRD from section 3 and run `kubectl apply -f cachecluster-crd.yaml`, then `kubectl get crd | grep cache`.
- **Run the controller:** `pip install kopf kubernetes`, swap the image for a public one such as `redis:7`, then `kopf run cache_operator.py --verbose`.
- **Break it on purpose:** create the CR, scale the StatefulSet to 1 by hand and watch the controller put it back to 3 within 30 seconds.

---

## 12. Key Takeaways

- The Operator pattern is a CRD for the desired state plus a controller that keeps reconciling it.
- Reconcile logic must be level triggered and idempotent: read everything, compare, act.
- Owner references, status conditions and finalizers make an Operator safe to use and easy to debug.
- Capability levels run from Basic Install to Auto Pilot, and OperatorHub shows them for every Operator.
- Use the pattern for stateful apps with real day 2 work, not for every simple deployment.
- Next up is **Operator Lifecycle Manager**, which explains how OpenShift installs, upgrades and manages the Operators themselves.
