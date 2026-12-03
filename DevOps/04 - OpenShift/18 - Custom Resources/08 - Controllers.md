# Controllers

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-controllers

Shaurya was a platform engineer at a health insurance company in Pune. The OpenShift 4.20 cluster served 40 development teams, and every new project started with a ticket: create a namespace, add a ResourceQuota, label it with the team name. Shaurya was handling about 15 of these tickets a week, each taking 20 minutes of clicking and copying YAML.

So the team built a self service idea. They wrote a CustomResourceDefinition called `DevSpace`, and told developers to apply a small YAML file instead of raising a ticket. On Monday morning 37 DevSpace objects existed in the cluster. By Wednesday, not a single namespace had been created. Developers were angry, and the ticket queue was longer than before. `oc get devspaces` listed every request perfectly. Nothing was acting on them. The CRD had taught the API server a new noun, but nobody had written the verb. That missing piece is a **controller**.

![Map of this topic. A black header node reads Controllers and points to six parts. What a controller is, watch, compare, act. A tiny controller, a Python watch loop. Built in controllers such as Deployments, Routes and Builds. Operator SDK for production controllers. Inside the loop, the informer, queue and workers. And interview questions, what they really ask.](../images/openshift-controllers/1796023235218-361143035.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Controller Actually Is

> 💡 **In one line**
> 
> A controller is a program that watches objects in the Kubernetes API, compares what they ask for (spec) with what really exists, and keeps acting until the two match, then writes the result back into status.

Every object you create in OpenShift is only a record in etcd. A Deployment that says `replicas: 3` does not start pods by itself. The Deployment controller reads it, creates a ReplicaSet, and the ReplicaSet controller creates the pods. The object is a wish. The controller is the worker that grants it.

This is why a CRD alone does nothing. It lets the API server store and validate `DevSpace` objects, exactly as Shaurya saw. Until a controller watches that kind, the objects just sit there. A CRD plus a controller that understands it is what people call an **Operator**.

> The API server remembers what you want. Controllers are the ones who make it happen.

---

## 2. Controllers Already Running in Your Cluster

You have been using controllers since your first `oc new-app`. OpenShift runs dozens of them, grouped into a few processes and many cluster operators.

| Controller | Runs inside | Watches | What it does |
|---|---|---|---|
| Deployment | kube-controller-manager | Deployments | Creates and scales ReplicaSets for rollouts |
| ReplicaSet | kube-controller-manager | ReplicaSets, Pods | Keeps the right number of pods running |
| Namespace | kube-controller-manager | Namespaces | Deletes everything inside a namespace being removed |
| Garbage collector | kube-controller-manager | ownerReferences | Removes children when the owner is deleted |
| Build and image triggers | openshift-controller-manager | BuildConfigs, ImageStreams | Starts builds and rolls out new images |
| Ingress to Route | route-controller-manager | Ingress objects | Creates matching OpenShift Routes |
| Cluster operators | Their own namespaces | Their config CRs | Run and heal the platform itself |

On an OpenShift 4.20 cluster you can see the main controller processes like this. The outputs below are from a three node control plane; your names and ages will differ.

```bash
oc get clusteroperators kube-controller-manager openshift-controller-manager
oc get pods -n openshift-kube-controller-manager | grep -v -e installer -e pruner
```

*Both are managed by their own cluster operator. The second command hides the short lived installer and pruner pods.*

```plaintext
NAME                           VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-controller-manager        4.20.6    True        False         False      12d
openshift-controller-manager   4.20.6    True        False         False      12d
NAME                                               READY   STATUS    RESTARTS   AGE
kube-controller-manager-master-0.ocp.example.in    4/4     Running   0          12d
kube-controller-manager-master-1.ocp.example.in    4/4     Running   0          12d
kube-controller-manager-master-2.ocp.example.in    4/4     Running   0          12d
```

Three copies run, one per control plane node, but only one is active at a time. The others wait in standby through leader election, which section 6 covers.

---

## 3. Inside the Loop: Informer, Queue, Workers

A naive controller would ask the API server "give me every DevSpace" every few seconds. On a big cluster that would hammer the API server. Real controllers use a smarter pattern.

![Inside a controller, in two rows. First row: the API server, which stores desired state, feeds the informer, which does a list then a watch and keeps a local cache, which pushes keys like namespace slash name into the work queue, highlighted in yellow. Second row: the reconcile worker, highlighted in yellow, reads from the cache and compares, then the final black node, writes to the API, meaning create, update and status.](../images/openshift-controllers/1796023236131-659338588.png)

*Events only put a key in the queue. The worker always reads the latest state before acting.*

- **Informer:** lists all objects once, then opens a long lived *watch* so the API server pushes every change. It keeps a local cache, so reads never hit the API server.
- **Work queue:** holds keys such as `payments/api`, not full events. If the same object changes five times quickly, the key sits in the queue once.
- **Workers:** pull a key, read the current object from the cache, compare spec with reality, and act. On error the key goes back with a growing delay.
- **Resync:** a periodic replay of the cache, so nothing is missed forever if an event was lost.

You can feel a watch from the terminal. `oc get` with `-w` keeps the connection open and prints each change as the API server pushes it.

```bash
oc get devspaces -w
```

*Leave this running in one terminal and apply a DevSpace in another.*

```plaintext
NAME          AGE
claims-team   0s
claims-team   1s
```

The second line is the same object again, after a controller patched its status. Every write is itself an event, which is why controllers must be safe to run many times.

---

## 4. A Tiny Controller in Python

To understand the pattern, Shaurya first wrote a hand rolled controller with the official `kubernetes` Python client. For every DevSpace it ensures a namespace and a quota exist, then sets the status.

```yaml
apiVersion: platform.example.in/v1alpha1
kind: DevSpace
metadata:
  name: claims-team
spec:
  team: claims
  cpu: "8"
  memory: 16Gi
```

*The request a developer applies. The DevSpace CRD is cluster scoped and has a status subresource.*

```python
import os

from kubernetes import client, config, watch

GROUP = "platform.example.in"
VERSION = "v1alpha1"
PLURAL = "devspaces"


def ensure_namespace(core, name, team):
    try:
        core.read_namespace(name)
        return
    except client.ApiException as e:
        if e.status != 404:
            raise
    labels = {"platform.example.in/team": team}
    body = client.V1Namespace(metadata=client.V1ObjectMeta(name=name, labels=labels))
    core.create_namespace(body)


def ensure_quota(core, ns, cpu, memory):
    quota = client.V1ResourceQuota(
        metadata=client.V1ObjectMeta(name="devspace-quota"),
        spec=client.V1ResourceQuotaSpec(hard={"requests.cpu": cpu, "requests.memory": memory}),
    )
    try:
        core.replace_namespaced_resource_quota("devspace-quota", ns, quota)
    except client.ApiException as e:
        if e.status != 404:
            raise
        core.create_namespaced_resource_quota(ns, quota)


def reconcile(core, custom, obj):
    name = obj["metadata"]["name"]
    spec = obj.get("spec", {})
    ns = "dev-" + name
    ensure_namespace(core, ns, spec.get("team", "unknown"))
    ensure_quota(core, ns, spec.get("cpu", "4"), spec.get("memory", "8Gi"))
    status = {"status": {"phase": "Ready", "namespace": ns}}
    custom.patch_cluster_custom_object_status(GROUP, VERSION, PLURAL, name, status)
    print(f"reconciled {name} -> {ns}", flush=True)


def main():
    if os.getenv("KUBERNETES_SERVICE_HOST"):
        config.load_incluster_config()
    else:
        config.load_kube_config()
    core = client.CoreV1Api()
    custom = client.CustomObjectsApi()
    stream = watch.Watch().stream(custom.list_cluster_custom_object, GROUP, VERSION, PLURAL)
    for event in stream:
        if event["type"] in ("ADDED", "MODIFIED"):
            reconcile(core, custom, event["object"])


if __name__ == "__main__":
    main()
```

*devspace_controller.py: watch, then make reality match the spec.*

Three habits here matter more than the language. Each `ensure_` function checks before it creates, so running it twice is harmless. The quota is replaced, so editing `cpu` in the DevSpace updates the quota. And the status write triggers one more MODIFIED event, but the second pass changes nothing, so the loop settles.

> **Note**
> 
> This script is a teaching tool, not production code. It has no local cache, handles one event at a time, and stops if the watch expires with HTTP 410 Gone. Frameworks such as controller-runtime handle relisting, retries and caching for you.

---

## 5. Building a Real Controller with Operator SDK

On OpenShift the usual path is the Operator SDK, which scaffolds a Go project on top of controller-runtime, the same library many Red Hat operators use. These commands run on a laptop with Go and Operator SDK installed.

```bash
operator-sdk init --domain example.in --repo github.com/acme-insure/devspace-operator --plugins go/v4
operator-sdk create api --group platform --version v1alpha1 --kind DevSpace --resource --controller
make generate manifests
make install
make run
```

*init creates the project, create api adds the DevSpace type and an empty Reconcile function, make install applies the CRD, and make run starts the controller locally against your current oc login.*

You write your logic inside the generated `Reconcile` function in `internal/controller/devspace_controller.go`. RBAC is generated from markers in that file into `config/rbac/role.yaml`. For Shaurya's controller it looks like this:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: manager-role
rules:
  - apiGroups:
      - ""
    resources:
      - namespaces
      - resourcequotas
    verbs:
      - create
      - get
      - list
      - patch
      - update
      - watch
  - apiGroups:
      - platform.example.in
    resources:
      - devspaces
    verbs:
      - get
      - list
      - watch
  - apiGroups:
      - platform.example.in
    resources:
      - devspaces/status
    verbs:
      - get
      - patch
      - update
```

*The controller can manage namespaces and quotas, read DevSpaces, and write only their status.*

When it works locally, build the image and deploy it into the cluster:

```bash
make docker-build docker-push IMG=quay.io/acme-insure/devspace-operator:v0.1.0
make deploy IMG=quay.io/acme-insure/devspace-operator:v0.1.0
oc logs deploy/devspace-operator-controller-manager -n devspace-operator-system -c manager
```

```plaintext
2026-11-30T10:42:11Z    INFO    setup   starting manager
I1130 10:42:11.512930       1 leaderelection.go:254] attempting to acquire leader lease devspace-operator-system/3f2b7c1a.example.in...
I1130 10:42:28.104411       1 leaderelection.go:268] successfully acquired lease devspace-operator-system/3f2b7c1a.example.in
2026-11-30T10:42:28Z    INFO    Starting EventSource    {"controller": "devspace", "controllerGroup": "platform.example.in", "controllerKind": "DevSpace"}
2026-11-30T10:42:28Z    INFO    Starting workers        {"controller": "devspace", "controllerGroup": "platform.example.in", "controllerKind": "DevSpace", "worker count": 1}
```

---

## 6. Leader Election and Running Safely

If you run two replicas of a controller for high availability, both would act on the same DevSpace at once. Leader election stops that. Replicas compete for a `Lease` object; the holder works, the rest wait and take over if the leader stops renewing it.

```bash
oc get lease -n devspace-operator-system
```

```plaintext
NAME                  HOLDER                                                                            AGE
3f2b7c1a.example.in   devspace-operator-controller-manager-7d9c5b8f6d-x2kqp_5c1e8a0b-2f4d-4c1e-9b7a-0d3f6e2a1c55   6m
```

| Setting | Where | Why it matters |
|---|---|---|
| Replicas: 2 with leader election | Manager Deployment | Failover in seconds, never two active writers |
| Worker count | MaxConcurrentReconciles in Go | More parallel reconciles for busy controllers |
| Least privilege RBAC | config/rbac/role.yaml | A bug cannot touch resources it does not need |
| Resource requests and limits | Manager Deployment | The scheduler can place it and quota counts it |
| Metrics and health probes | Ports 8443 and 8081 by default | Prometheus scraping and liveness checks |

---

## 7. Shaurya's Self Service, Done Properly

With the controller written, the rollout took one afternoon. Here is what now happens for every request.

![Flow of one DevSpace request in two rows. First row: the developer applies DevSpace claims-team, the API server saves the object, then the DevSpace controller, highlighted in yellow, gets an ADDED event. Second row: the controller creates the namespace dev-claims-team, applies a quota of 8 CPU and 16Gi memory, and finally sets status Ready, shown in black, visible to the team.](../images/openshift-controllers/1796023236967-266502104.png)

*One YAML file from a developer, three actions from the controller, no ticket.*

1. **Scaffold:** `operator-sdk init` and `create api` for the existing DevSpace kind.
2. **Write Reconcile:** ensure namespace, ensure quota, set status, and return without error when everything already matches.
3. **Test locally:** `make run` against a test cluster and apply three sample DevSpaces.
4. **Deploy:** push the image to Quay and `make deploy` with two replicas.
5. **Backfill:** on start the informer listed all 37 waiting DevSpaces, so every one was reconciled in under a minute.
6. **Watch it:** alert when reconcile errors climb, using the controller-runtime metrics.

```bash
oc get devspaces -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,NS:.status.namespace | head -4
```

```plaintext
NAME            PHASE   NS
claims-team     Ready   dev-claims-team
policy-portal   Ready   dev-policy-portal
renewals        Ready   dev-renewals
```

> 💡 **What changed**
> 
> The CRD was never the problem. It stored all 37 requests safely for three days. What was missing was a loop that reads desired state and makes it true. Once that loop existed, even the backlog fixed itself on the first list.

The 15 weekly tickets dropped to zero, and Shaurya got back about five hours every week.

---

## 8. Common Myths

**✅ Pros**

- Reality: a CRD only stores data; a controller has to act on it.
- Reality: controllers read the current state every time, so a missed event is caught later.
- Reality: Python, Java, Ansible and Helm based controllers exist too, though Go is most common.
- Reality: most of the platform, from Deployments to Routes, is run by controllers.

**❌ Cons**

- Myth: creating a CRD gives you automation.
- Myth: controllers only react to events, so losing one event breaks everything.
- Myth: you must write Go to build a controller.
- Myth: controllers are an advanced add on you rarely meet.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating objects without checking first | Second run fails with AlreadyExists | Get first, or create and ignore AlreadyExists |
| Updating spec from the controller | Fights the user and loops forever | Write results only to status |
| Granting cluster-admin to the controller | One bug can damage the whole cluster | Generate tight RBAC from markers |
| Two replicas without leader election | Duplicate actions and conflict errors | Keep leader election on |
| Logic that depends on the event type | Lost events leave things half done | Read current state and act on it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a controller? | Watch, compare spec with actual state, act, update status, repeat |
| CRD versus Operator? | CRD adds an API type; an Operator is CRD plus a controller with domain logic |
| What is an informer? | List then watch, local cache, event handlers that enqueue keys |
| How do HA controllers avoid double work? | Leader election with a Lease object |
| Name built in controllers | Deployment, ReplicaSet, Namespace, garbage collector, OpenShift build and route controllers |

#### A weak answer and a strong one

> A controller is something that runs in the background and handles events for Kubernetes objects.

> A controller watches a resource through an informer, puts changed keys in a work queue, and a worker compares the spec with what actually exists, then creates or updates things and writes status. It is level based, so a lost event is fixed on the next pass. I wrote one with Operator SDK that turns DevSpace objects into namespaces with quotas, with two replicas behind leader election.

The second answer names the parts, explains why the design is reliable, and ends with real work the candidate can be questioned on.

---

## 11. Try This Today

Build your first controller in about an hour, at no cost.

- **Get a cluster:** install OpenShift Local (free with a Red Hat developer account) or create a `kind` cluster; you need admin rights to add a CRD.
- **Scaffold:** install Go and Operator SDK, then run the `init` and `create api` commands from section 5 with your own kind name.
- **Act:** in Reconcile, create a ConfigMap named after the object and set a status field.
- **Observe:** run `make run`, keep `oc get <kind> -w` open, and edit, delete and recreate your object.

---

## 12. Key Takeaways

- A controller watches objects, compares spec with reality, acts, and records the result in status.
- A CRD only adds a new API type; the controller is what turns it into automation.
- Informers, work queues and workers let controllers scale without hammering the API server.
- Good controllers are safe to run repeatedly and never fight users over spec.
- Leader election with a Lease lets you run replicas without double work.
- Next up is **Reconciliation**, which goes deep into the Reconcile function itself: requeues, errors, status conditions and why level based design wins.
