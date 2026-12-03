# Namespaces

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-namespaces

Aanya was a platform engineer at a health tech company in Chennai. Every pull request to the claims service got its own preview environment on OpenShift, and Argo CD created and deleted those environments automatically. On a busy day the cluster saw 40 namespaces come and go. Nobody thought about them much.

One Thursday the shared `claims-staging` namespace needed a clean rebuild before a release. Aanya deleted it, expecting Argo CD to recreate it in two minutes. Three hours later it was still sitting in *Terminating*. Argo CD could not recreate it, 14 developers could not test, and the release slipped to the next day. Someone in the team chat suggested editing the namespace's finalizers away with a raw API call, a fix that is widely copied online and usually hides the real problem.

Aanya resisted. A namespace that will not die is telling you something about what lives inside it. To read that message you need to understand what a namespace really is.

![Map of this topic. A black header node reads Namespaces and points to six parts. What a namespace is, a scope for names. Namespaced or not, pods versus nodes. Working across them, with -n, -A and DNS. Namespaces as code, YAML for GitOps. Deletion and finalizers, why Terminating sticks. And interview questions, what they really ask.](../images/openshift-namespaces/1796027181953-351195535.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Namespace Is

> 💡 **In one line**
> 
> A namespace is a Kubernetes object that splits one cluster into named scopes, so object names, access rules, quotas and policies can be set per scope instead of for the whole cluster.

In the previous topic you saw that every OpenShift project sits on top of a namespace. The namespace is the real boundary the API server enforces. The project is a friendly view of it with a display name, a requester and a default admin binding.

Think of a namespace as a surname for objects. Inside `claims-dev`, a deployment called `api` is unique. Inside `billing-dev`, another deployment called `api` is a completely different object. The full identity of a namespaced object is always its namespace plus its name.

> A namespace does not isolate anything by itself. It gives you a place to attach the rules that do.

---

## 2. Namespaced and Cluster Scoped Objects

Not every object belongs to a namespace. Some describe the cluster as a whole, so they live outside any namespace and need cluster level permissions to change.

| Namespaced | Cluster scoped | Why it matters |
|---|---|---|
| Pod, Deployment, Service, Route | Node | A project admin can manage apps but not the machines |
| ConfigMap, Secret | Namespace itself | You cannot create a namespace inside a namespace |
| PersistentVolumeClaim | PersistentVolume, StorageClass | Claims are per team, the storage pool is shared |
| Role, RoleBinding | ClusterRole, ClusterRoleBinding | Access can be granted per namespace or everywhere |
| ResourceQuota, NetworkPolicy | SecurityContextConstraints | SCCs are cluster wide and granted to service accounts |

You do not need to memorise the list. The API tells you:

```bash
oc api-resources --namespaced=false | head -5
```

On an OpenShift 4.18 cluster the first lines look like this; the full list is much longer.

```plaintext
NAME                SHORTNAMES   APIVERSION   NAMESPACED   KIND
componentstatuses   cs           v1           false        ComponentStatus
namespaces          ns           v1           false        Namespace
nodes               no           v1           false        Node
persistentvolumes   pv           v1           false        PersistentVolume
```

---

## 3. The Namespaces Already on Your Cluster

A fresh OpenShift cluster already has dozens of namespaces before any team deploys anything. Most of them belong to the platform itself.

| Namespace | What lives there | Should you deploy into it? |
|---|---|---|
| default | The kubernetes service for the API | No, keep apps in their own namespace |
| kube-system | Core Kubernetes components | No |
| kube-public and kube-node-lease | Public cluster info and node heartbeats | No |
| openshift-* | Operators, router, registry, monitoring, DNS | No, these are managed by the platform |
| openshift | Shared templates and image streams | No, read only for most users |
| Your namespaces | Applications | Yes |

```bash
oc get namespaces | grep -v '^openshift'
```

```plaintext
NAME              STATUS        AGE
claims-dev        Active        210d
claims-staging    Terminating   96d
default           Active        412d
kube-node-lease   Active        412d
kube-public       Active        412d
kube-system       Active        412d
```

This is what Aanya saw on the Thursday afternoon, with `claims-staging` stuck in *Terminating*.

---

## 4. Working Across Namespaces

Every namespaced `oc` command runs in your current namespace unless you say otherwise. Two flags change that.

- **-n NAME:** runs the command in one specific namespace, for example `oc get pods -n claims-dev`.
- **-A or --all-namespaces:** runs it across every namespace, which needs permission to list that resource cluster wide, for example `oc get pods -A --field-selector=status.phase=Failed`.

Namespaces also shape service discovery. Every service gets a DNS name of the form `SERVICE.NAMESPACE.svc.cluster.local`. A pod can use the short name `claims-api` only for services in its own namespace, because its DNS search path adds its own namespace automatically.

![DNS lookup in two rows. First row: a pod in claims-dev calls claims-api on port 8080. The DNS search path adds claims-dev.svc to the short name. Cluster DNS finds the Service. Second row: the Service ClusterIP, which exists in claims-dev only, forwards the request. The matching pods get the request.](../images/openshift-namespaces/1796027182720-164199665.png)

*Short service names resolve inside the caller's own namespace. Other namespaces need the longer name.*

```bash
oc exec -n claims-dev deploy/claims-web -- curl -s http://claims-api:8080/health
oc exec -n claims-dev deploy/claims-web -- curl -s http://billing-api.billing-dev.svc:8080/health
```

*The first call stays in claims-dev. The second reaches a service in billing-dev using the longer name.*

> **Note**
> 
> Namespaces do not block network traffic by default. The second curl above works unless billing-dev has a NetworkPolicy that refuses it.

---

## 5. Namespaces as Code

Developers usually create projects with `oc new-project`. Platform teams that use GitOps often create plain Namespace objects from Git instead, because a Namespace can be applied and updated like any other YAML. This is what Aanya's Argo CD repo held for staging:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: claims-staging
  labels:
    team: claims
    env: staging
    argocd.argoproj.io/managed-by: openshift-gitops
  annotations:
    openshift.io/display-name: Claims Staging
    openshift.io/description: Claims service, staging environment
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: claims-devs-edit
  namespace: claims-staging
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: claims-devs
```

*Both objects pass kubeconform and yamllint. The managed-by label lets the Argo CD instance in openshift-gitops deploy into this namespace.*

- **Labels:** `team` and `env` are your own and help with quotas, policies and cost reports. Kubernetes also adds `kubernetes.io/metadata.name` automatically.
- **Annotations:** the same display name and description keys a project uses, so the web console shows it nicely.
- **RoleBinding:** a namespace created this way does not get the automatic requester admin binding that `oc new-project` gives, so access must be declared.

OpenShift still treats it like any project. Its controllers add the default service accounts, the UID range annotations for SCCs and Pod Security audit and warn labels, and `oc get project claims-staging` works.

---

## 6. How a Namespace Is Deleted

Deleting a namespace is not instant, and it is not supposed to be. The namespace controller has to delete every object inside it first.

![Namespace deletion from top to bottom. oc delete namespace is accepted. The namespace phase becomes Terminating and no new objects are allowed in it. The namespace controller deletes the contents: pods, services and custom resources, shown as CRs. It then waits until finalizers are cleared, which is when operators finish their cleanup. Finally the namespace is removed and its name is free to reuse.](../images/openshift-namespaces/1796027183481-740507460.png)

*A namespace stays Terminating until everything inside it is really gone.*

A **finalizer** is a key in an object's `metadata.finalizers` list. It tells Kubernetes "do not remove this object until my controller says the cleanup is done". Operators use them to tidy up things outside the cluster, such as a Kafka topic, a cloud load balancer or a database user. If the controller that owns a finalizer is gone, nothing ever clears it, and the namespace waits forever.

| Status condition on the namespace | What it means |
|---|---|
| NamespaceContentRemaining | Objects still exist; the message names their types and counts |
| NamespaceFinalizersRemaining | Objects are waiting on finalizers; the message names the finalizer |
| NamespaceDeletionDiscoveryFailure | An API group could not be listed, often a broken API service |

---

## 7. Aanya's Stuck Namespace, Fixed Properly

Instead of forcing the namespace away, Aanya asked it why it was waiting.

```bash
oc get namespace claims-staging -o jsonpath='{range .status.conditions[*]}{.type}{": "}{.message}{"\n"}{end}'
```

```plaintext
NamespaceDeletionDiscoveryFailure: All resources successfully discovered
NamespaceDeletionGroupVersionParsingFailure: All legacy kube types successfully parsed
NamespaceDeletionContentFailure: All content successfully deleted, may be waiting on finalization
NamespaceContentRemaining: Some resources are remaining: kafkatopics.kafka.strimzi.io has 2 resource instances
NamespaceFinalizersRemaining: Some content in the namespace has finalizers remaining: strimzi.io/topic-operator in 2 resource instances
```

The answer was right there. Two KafkaTopic objects were waiting for the Strimzi topic operator to delete the real topics in Kafka. A week earlier, someone had removed the topic operator from staging to save memory. Nothing was left to clear the finalizer.

1. **Read the conditions:** they name the resource type and the finalizer.
2. **List what is left:** `oc get kafkatopics -n claims-staging` showed `orders-events` and `claims-audit`.
3. **Prefer the real fix:** bring the owning operator back so it can clean up properly. The team turned the topic operator on again for ten minutes.
4. **Watch it finish:** the operator deleted both topics in Kafka, cleared the finalizers, and the namespace disappeared within a minute.
5. **Prevent a repeat:** the Argo CD app now deletes KafkaTopics before the namespace, and removing an operator needs a check that no objects still use its finalizer.

Had the operator been gone for good, the next safest step is removing the finalizer from the stuck objects themselves, knowing the external topics will then need manual cleanup:

```bash
oc patch kafkatopic orders-events -n claims-staging --type=merge -p '{"metadata":{"finalizers":null}}'
```

> 💡 **Why not just patch the namespace**
> 
> Stripping the finalizer off the namespace through the raw finalize API makes it disappear from the API, but the objects inside may stay behind in etcd and the outside resources are never cleaned. Fix the objects that are waiting, and the namespace finishes by itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: a namespace scopes names and gives rules a place to attach; isolation comes from RBAC, quotas and NetworkPolicy.
- Reality: Terminating means the controller is still cleaning up, usually waiting on a finalizer.
- Reality: a project and its namespace are the same object seen through two APIs.
- Reality: nodes, PVs and StorageClasses are cluster scoped and belong to no namespace.

**❌ Cons**

- Myth: a namespace is a security boundary all on its own.
- Myth: a namespace stuck in Terminating is a cluster bug to force delete.
- Myth: OpenShift projects and namespaces are separate objects.
- Myth: every object in Kubernetes lives in some namespace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying apps into default | Mixed with platform objects and no quotas | Create a namespace per team and environment |
| Force removing the namespace finalizer | Leftover objects and orphaned outside resources | Read the conditions and fix the waiting objects |
| Using short service names across namespaces | DNS lookup fails or hits the wrong service | Use SERVICE.NAMESPACE.svc for other namespaces |
| Creating namespaces in YAML with no RoleBinding | The team has no access to its own space | Declare RoleBindings next to the Namespace |
| Running oc get pods -A as a developer | Forbidden, because -A needs cluster wide list rights | Use -n per project, or check oc auth can-i list pods -A |

---

## 10. Interview Questions on This Topic

Namespace questions test whether you understand scope, isolation and the lifecycle of objects.

| Question | What a strong answer includes |
|---|---|
| What is a namespace? | A scope for names and policies; project is OpenShift's view of it |
| Name cluster scoped resources | Node, Namespace, PersistentVolume, StorageClass, ClusterRole, SCC |
| How does a pod reach a service in another namespace? | SERVICE.NAMESPACE.svc.cluster.local, allowed unless NetworkPolicy blocks it |
| Why is a namespace stuck in Terminating? | Remaining content or finalizers; read status conditions, fix the owning controller |
| Namespace YAML vs oc new-project? | YAML is GitOps friendly but needs explicit RoleBindings |

#### A weak answer and a strong one

> If a namespace is stuck in Terminating, I remove its finalizers with a curl to the finalize API and it goes away.

> I first read the namespace status conditions. They say which resource types remain and which finalizer they are waiting on. Usually an operator that owns those objects is missing or broken, so I bring it back and let it clean up. Only if it is gone for good do I remove the finalizer from those specific objects, and I note any outside resources that now need manual cleanup. I once traced a three hour stuck staging namespace to KafkaTopics whose operator had been removed.

The strong answer treats the stuck state as a symptom, explains how to find the cause and shows awareness of what force deletion leaves behind.

---

## 11. Try This Today

This works on OpenShift Local or any free Kubernetes such as kind or minikube, using `kubectl` in place of `oc` where needed.

- **List scopes:** run `oc api-resources --namespaced=false` and pick three you did not expect.
- **Create:** apply a Namespace YAML with your own `team` and `env` labels, then check `oc get ns NAME --show-labels`.
- **Test DNS:** deploy one service in each of two namespaces and call one from the other with the short and the long name.
- **Make one stuck:** create a ConfigMap with `metadata.finalizers: ["example.com/hold"]`, delete the namespace and read its status conditions.
- **Unstick it:** patch the ConfigMap's finalizers to null and watch the namespace disappear.

---

## 12. Key Takeaways

- A namespace scopes object names and is where RBAC, quotas and policies attach; a project is OpenShift's view of the same object.
- Nodes, PVs, StorageClasses, ClusterRoles, SCCs and namespaces themselves are cluster scoped.
- Use -n for one namespace, -A for all you can read, and SERVICE.NAMESPACE.svc for cross namespace DNS.
- Namespaces created from YAML need their own RoleBindings, but still get OpenShift's service accounts and UID ranges.
- A namespace in Terminating is waiting for content or finalizers; its status conditions say exactly which.
- Fix the owning controller or the waiting objects, never the namespace finalizer first.
- Next up is **Resource quotas**, which puts a hard cap on how much CPU, memory, storage and object count each namespace can use.
