# Cluster Version Operator

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-version-operator-2

Kartik is a platform engineer at a logistics company in Gurugram. The company runs about 120 microservices for parcel tracking on a self managed OpenShift 4.20 cluster on AWS with 40 nodes. One Tuesday the monitoring stack was misbehaving, and to get a quiet cluster for debugging, Kartik scaled the `cluster-monitoring-operator` deployment down to zero.

Four minutes later it was back to one replica. Kartik scaled it down again. It came back again. After the fifth try and almost two hours of confusion, a teammate added an *override* to make the deployment unmanaged, and the problem went away. Nobody removed the override. Three weeks later the planned update to 4.21 refused to start, and the change window for 40 nodes was wasted on a Saturday night.

Both surprises came from the same component: the Cluster Version Operator. Once you understand what it owns and how it thinks, neither of them would ever catch you out.

![Map of this topic. A black header node, Cluster Version Operator, points to a dashed box with six parts in two rows of three. ClusterVersion, its spec and status. Overrides, and why they block. Release payload, manifests and images. Driving an update, step by step. Reconcile loop, why edits vanish. Interview questions, what they really ask.](../images/openshift-cluster-version-operator-2/1796029796020-648761658.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Version Operator Is

> 💡 **In one line**
> 
> The Cluster Version Operator, or CVO, is the operator at the top of every OpenShift 4 cluster that reads the release payload for the desired version, applies all of its manifests in order, keeps them in that state, and drives every cluster update.

OpenShift 4 is built from roughly 30 cluster operators: etcd, the API server, networking, ingress, the console, monitoring and more. Each one manages its own piece. Something has to manage those operators, decide which version of each one should run, and roll them forward together. That is the CVO.

You rarely talk to the CVO directly. You talk to the ClusterVersion resource, and the CVO acts on it. When you run `oc adm upgrade --to=4.21.4` or click Update in the console, you are only writing a desired version into ClusterVersion. The CVO does the rest.

---

## 2. Where the CVO Lives

The CVO is one deployment in the `openshift-cluster-version` namespace, running on a control plane node. The outputs below are from Kartik's cluster; your pod names will differ.

```bash
oc -n openshift-cluster-version get deploy,pods
```

```plaintext
NAME                                       READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/cluster-version-operator   1/1     1            1           611d

NAME                                            READY   STATUS    RESTARTS   AGE
pod/cluster-version-operator-6c8f9d7b54-x2kqp   1/1     Running   0          21d
```

Its logs are the first place to look when an update stalls or a change keeps getting reverted:

```bash
oc -n openshift-cluster-version logs deploy/cluster-version-operator --since=30m | grep -i error
```

During an update you may also see a short lived pod in the same namespace whose name starts with `version`. The CVO uses it to pull the new release payload and copy its manifests out. It finishes in a minute or two.

---

## 3. The ClusterVersion Resource

There is exactly one ClusterVersion object, always named `version`. Its spec is what you want; its status is what the CVO reports back.

| Field | What it holds | Who writes it |
|---|---|---|
| spec.channel | The update channel, such as stable-4.20 | You |
| spec.desiredUpdate | The version or image you want to move to | You, through oc adm upgrade or the console |
| spec.upstream | The update service URL; empty means the Red Hat default | You, only for a self hosted update service |
| spec.overrides | Components you told the CVO to stop managing | You, rarely and temporarily |
| spec.capabilities | Optional components that are enabled | You, at install or later |
| status.availableUpdates | Recommended versions from the update graph | CVO |
| status.history | Every version the cluster has applied, newest first | CVO |
| status.conditions | Available, Progressing, Failing, Upgradeable and more | CVO |

Kartik wrote a small read only script to see everything that matters about the CVO in one go:

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "== CVO pod"
oc -n openshift-cluster-version get pods -o wide

echo "== ClusterVersion conditions"
oc get clusterversion version \
  -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.message}{"\n"}{end}'

echo "== Overrides"
overrides=$(oc get clusterversion version -o jsonpath='{.spec.overrides}')
if [ -n "$overrides" ]; then
  echo "$overrides"
  echo "WARNING: overrides are set and will block minor updates"
else
  echo "none"
fi

echo "== Last 3 history entries"
oc get clusterversion version \
  -o jsonpath='{range .status.history[0:3]}{.version}{"\t"}{.state}{"\t"}{.completionTime}{"\n"}{end}'
```

*cvo-check.sh: prints the CVO pod, every condition, any overrides and recent history.*

The conditions and history part of the output on Kartik's cluster, three weeks after the override was added:

```plaintext
== ClusterVersion conditions
RetrievedUpdates	True	
ReleaseAccepted	True	Payload loaded version="4.20.8" image="quay.io/openshift-release-dev/ocp-release@sha256:d58449d8d38885c8292f88856859286f0a047f3e1a2c44e75e39a11826beec83" architecture="amd64"
Available	True	Done applying 4.20.8
Failing	False	
Progressing	False	Cluster version is 4.20.8
Upgradeable	False	Disabling ownership via cluster version overrides prevents upgrades. Please remove overrides before continuing.
ImplicitlyEnabledCapabilities	False	Capabilities match configured spec
== Overrides
[{"group":"apps","kind":"Deployment","name":"cluster-monitoring-operator","namespace":"openshift-monitoring","unmanaged":true}]
WARNING: overrides are set and will block minor updates
== Last 3 history entries
4.20.8	Completed	2026-09-14T02:41:07Z
4.20.4	Completed	2026-07-19T01:58:33Z
4.19.17	Completed	2026-05-24T03:12:45Z
```

- **Available:** the CVO has applied the current version.
- **Progressing:** True while an update is running.
- **Failing:** True when the CVO cannot apply something; the message names it.
- **RetrievedUpdates:** the CVO reached the update service and fetched the graph.
- **ReleaseAccepted:** the payload for the desired version was verified and loaded.
- **Upgradeable:** False blocks minor updates and gives a reason.

---

## 4. The Release Payload

Every OpenShift version is published as a **release image** on quay.io. It contains no application; it contains the manifests for every cluster operator and a list of the exact image digests each one should run. You can inspect it from any machine with `oc`:

```bash
oc adm release info quay.io/openshift-release-dev/ocp-release:4.20.8-x86_64 | head -8
oc adm release extract --to=./manifests quay.io/openshift-release-dev/ocp-release:4.20.8-x86_64
```

*`release info` prints the summary and component versions. `release extract` writes the manifests to a folder so you can read them.*

The manifest file names follow a pattern: `0000_<runlevel>_<component>_<file>.yaml`. The CVO applies them run level by run level, lowest number first. Manifests in the same run level are applied in parallel, so independent operators move together while dependent ones wait their turn. That ordering is how etcd and the API server are updated before the operators that depend on them.

![How the CVO fits in. The Update service, a graph of versions, feeds ClusterVersion, which holds the channel and desiredUpdate. ClusterVersion and the Release payload, with its manifests and image list, both feed the Cluster Version Operator in openshift-cluster-version, shown in yellow. The CVO points to Cluster operators such as etcd, the API server and network, and to the Machine Config Operator, which rolls the nodes. Both of those report back through ClusterOperator status, shown in black.](../images/openshift-cluster-version-operator-2/1796029797315-546151041.png)

*The CVO never touches nodes directly. It updates the Machine Config Operator, which rolls the nodes.*

> **Note**
> 
> The CVO also verifies the release image signature before using a payload. On connected clusters it fetches Red Hat signatures automatically. In disconnected clusters, signatures are supplied as config maps in `openshift-config-managed`, which the mirroring tools create for you.

---

## 5. The Reconcile Loop: Why Kartik's Edits Vanished

The CVO does not apply manifests once and walk away. It keeps comparing what is in the cluster with what the payload says, and puts back any field it manages that has drifted. That is what happened to Kartik:

```bash
oc -n openshift-monitoring scale deploy/cluster-monitoring-operator --replicas=0
oc -n openshift-monitoring get deploy cluster-monitoring-operator -w
```

```plaintext
NAME                          READY   UP-TO-DATE   AVAILABLE   AGE
cluster-monitoring-operator   0/0     0            0           611d
cluster-monitoring-operator   0/1     0            0           611d
cluster-monitoring-operator   0/1     1            0           611d
cluster-monitoring-operator   1/1     1            1           611d
```

The payload says one replica, so the CVO set it back. This is a feature. It means nobody can quietly break a core component by hand, and every cluster on the same version looks the same. The rule follows naturally: change cluster operators through their supported configuration, never by editing what the CVO owns.

| You want to | Wrong way | Supported way |
|---|---|---|
| Tune monitoring retention or storage | Edit the Prometheus objects directly | The cluster-monitoring-config config map in openshift-monitoring |
| Change ingress replicas | Scale the router deployment | The IngressController resource |
| Change the image registry storage | Edit the registry deployment | The configs.imageregistry resource named cluster |
| Debug a misbehaving operator | Scale it to zero | Read its logs and ClusterOperator conditions first |

---

## 6. Overrides and Why They Block Updates

There is an escape hatch. An entry in `spec.overrides` tells the CVO to stop managing one object. In Kartik's cluster the stanza looked like this:

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterVersion
metadata:
  name: version
spec:
  overrides:
  - kind: Deployment
    group: apps
    namespace: openshift-monitoring
    name: cluster-monitoring-operator
    unmanaged: true
```

*The relevant part of ClusterVersion. Never apply a whole ClusterVersion file; patch only the field you need.*

Red Hat documents overrides as unsupported for normal use, and the CVO makes that visible: while any override is set, Upgradeable is False with reason `ClusterVersionOverridesSet`. That is why the 4.21 update would not start. The fix took ten seconds once Kartik knew where to look:

```bash
oc patch clusterversion version --type=json -p '[{"op":"remove","path":"/spec/overrides"}]'
oc adm upgrade | head -4
```

```plaintext
clusterversion.config.openshift.io/version patched
Cluster version is 4.20.8

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.21 (available channels: candidate-4.20, candidate-4.21, eus-4.20, fast-4.20, fast-4.21, stable-4.20, stable-4.21)
```

> 💡 **What changed**
> 
> Kartik stopped fighting the CVO and started reading it. The reverted deployment was the CVO doing its job, and the blocked update was the CVO pointing at a leftover override. The update to 4.21 ran the following Saturday and finished in under four hours across all 40 nodes.

---

## 7. How the CVO Drives an Update

Here is what the CVO does after you set a desired version:

![The update sequence in two rows. Top row: 1, Desired update, a version is set. 2, Verify, the release signature is checked, in yellow. 3, Load payload, the manifests are extracted. The arrow continues to the bottom row: 4, Run levels, applied in order. 5, Wait, until operators report the new version. 6, Completed, history is updated, in black.](../images/openshift-cluster-version-operator-2/1796029799519-719617913.png)

*Each run level must settle before the CVO moves deeper into the payload.*

1. **Desired update:** you set a version that exists in `availableUpdates`.
2. **Verify:** the CVO checks the release signature and the preconditions, such as Upgradeable for a minor update.
3. **Load payload:** the short lived version pod pulls the release image and the manifests are loaded. ReleaseAccepted turns True.
4. **Update itself:** the CVO's own deployment is in the payload, so a new CVO pod on the target version takes over.
5. **Apply run levels:** operators are updated in order, starting with the control plane pieces.
6. **Wait and report:** the CVO waits for each ClusterOperator to report the new version, then adds a Completed entry to history.

The Machine Config Operator gets its new version in this same flow, then rolls every node pool by itself. That is why node reboots continue for a while after the CVO starts reporting the new version.

---

## 8. Common Myths

**✅ Pros**

- Reality: the CVO manages operators; the Machine Config Operator updates the nodes.
- Reality: the CVO keeps reconciling all the time, not only during updates.
- Reality: overrides are an unsupported escape hatch and block minor updates.
- Reality: the payload is a list of manifests and image digests, applied in run level order.

**❌ Cons**

- Myth: the CVO reboots and patches nodes itself.
- Myth: the CVO only wakes up when you start an update.
- Myth: an override is a safe, permanent way to customise a component.
- Myth: a release is one big image that replaces the whole cluster at once.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing CVO managed objects by hand | The CVO reverts the change within minutes | Use the operator's supported config resource |
| Leaving overrides in place | Minor updates are blocked weeks later | Remove overrides as soon as debugging ends |
| Applying a whole ClusterVersion file | Channel, upstream or capabilities get overwritten | Patch only the field you need |
| Using --force to skip verification | An unsigned or wrong payload can be applied | Fix the signature or precondition instead |
| Ignoring the Failing condition | An update stalls with no one noticing | Read the Failing message and the CVO logs |

---

## 10. Interview Questions on This Topic

For OpenShift administrator roles this is a favourite, because it separates people who have run updates from people who have only clicked the button.

| Question | What a strong answer includes |
|---|---|
| What does the CVO do? | Reads the release payload, applies manifests by run level, reconciles them, drives updates |
| Where does it run? | One deployment in openshift-cluster-version on a control plane node |
| Why did my manual change disappear? | The CVO reconciles managed fields back to the payload |
| What is a release payload? | A release image with operator manifests and image digests |
| Why would Upgradeable be False with ClusterVersionOverridesSet? | An override is set; remove it before a minor update |

#### A weak answer and a strong one

> The CVO is the operator that upgrades OpenShift when you click update.

> The CVO runs in openshift-cluster-version and watches the ClusterVersion resource. For the desired version it verifies and loads the release payload, a release image with every cluster operator's manifests and image digests, and applies them run level by run level, waiting for each ClusterOperator to report the new version. It keeps reconciling all the time, which is why manual edits get reverted, and an override to stop that sets Upgradeable False. Nodes are rolled by the Machine Config Operator, not by the CVO.

The strong answer explains the payload, the ordering, the reconcile loop and the limit of the CVO's job.

---

## 11. Try This Today

You do not need a cluster to look inside a release. The release images are public on quay.io.

- **Install oc:** download the free `oc` client for your OS from the OpenShift mirror.
- **Read a release:** run `oc adm release info quay.io/openshift-release-dev/ocp-release:4.20.8-x86_64` and note the Kubernetes version and component list.
- **Extract the manifests:** run `oc adm release extract --to=./manifests` with the same image, then `ls ./manifests | head -40` and notice the run level numbers in the names.
- **Find the CVO itself:** run `ls ./manifests | grep cluster-version` to see the manifests the CVO uses to manage its own deployment.

---

## 12. Key Takeaways

- The CVO runs in openshift-cluster-version and acts on the single ClusterVersion object named version.
- A release payload is a release image of manifests and image digests, applied run level by run level.
- The CVO reconciles all the time, so hand edits to the objects it manages are reverted.
- Overrides stop that reconciliation but set Upgradeable False, which blocks minor updates.
- The CVO verifies the release signature, loads the payload, updates itself and then every operator.
- Nodes are rolled by the Machine Config Operator, not by the CVO directly.
- Next up is **Upgrade process**, which walks through a full update from the first command to the last node coming back.
