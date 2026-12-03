# OLM

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-olm

Charvi was an SRE at a payroll software company in Hyderabad with three OpenShift clusters. On a Tuesday morning a product team asked for Kafka in a new `kafka` namespace, and the sprint demo was on Thursday. Charvi had installed Operators through the console many times, so it looked like a ten minute job: create the namespace, install Streams for Apache Kafka from OperatorHub, done.

Two hours later there was still no Kafka Operator pod. The console showed the Operator as failed with a message Charvi did not understand. Reinstalling did not help. Deleting and recreating the Subscription did not help either. Three people looked at it over lunch, and the team lead started asking about the demo. The real cause was one stray object created by a Helm chart 41 days earlier. Finding it needed one thing Charvi did not yet have: a clear picture of how OLM works under the hood, and where it writes down what went wrong.

![Map of this topic. A black header node, OLM, points to six parts. OperatorGroups: who the Operator watches. The status chain: Subscription to CSV. Troubleshooting: stuck installs. Catalogs and OLM v1: ClusterExtension. Charvi's Kafka install: 2 hours to 5 minutes. Interview questions: what they really ask.](../images/openshift-olm/1796024138567-855429036.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. OLM Behind the Scenes

> 💡 **In one line**
> 
> OLM is a set of controllers that resolve which Operator version to install from a catalog, check that the target namespace is set up correctly through an OperatorGroup, install the Operator through a ClusterServiceVersion and keep reporting its health in the status of those objects.

The previous topic covered the happy path: write a Subscription, approve the InstallPlan, get a running Operator. This topic is about everything around it. Which namespaces an Operator may watch, how each object reports progress, why installs get stuck, how catalogs are fed, and what changes with the newer OLM v1 API.

Two versions of OLM exist on current OpenShift 4 clusters. The classic one, often called OLM v0, uses Subscriptions, InstallPlans, CSVs and OperatorGroups, and it is what OperatorHub uses by default. **OLM v1** became generally available in OpenShift 4.18 with a smaller API built around `ClusterExtension` and `ClusterCatalog`. Most clusters you meet at work will run Operators through the classic objects, so they come first.

---

## 2. OperatorGroups: Who the Operator Watches

An **OperatorGroup** tells OLM which namespaces the Operators in its namespace should watch. OLM uses it to generate the right RBAC and to set the namespaces the Operator's Deployment is told to watch. Each Operator declares which **install modes** it supports.

| Install mode | OperatorGroup targets | Typical use |
|---|---|---|
| OwnNamespace | Only the namespace it is installed in | One team runs its own copy |
| SingleNamespace | One other namespace | Operator in tools, workload in app |
| MultiNamespace | A list of namespaces | Rare; many Operators do not support it |
| AllNamespaces | Every namespace (empty targets) | Shared platform Operators in openshift-operators |

For the Kafka team, the right setup was an OwnNamespace install: one OperatorGroup targeting `kafka`, plus a Subscription in the same namespace.

```yaml
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: kafka-og
  namespace: kafka
spec:
  targetNamespaces:
    - kafka
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: amq-streams
  namespace: kafka
spec:
  channel: stable
  name: amq-streams
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Automatic
```

*Package and channel names come from `oc get packagemanifests`; check them against your own catalog.*

The rule that bit Charvi is simple: **exactly one OperatorGroup per namespace**. Zero or two both stop the install, as the flow below shows.

![How OLM checks OperatorGroups, from top to bottom. A CSV lands in a namespace and OLM checks its OperatorGroups. A yellow decision checks the count of OperatorGroups. With 0 or with 2 or more, the CSV is blocked, with the reason NoOperatorGroup or TooManyOperatorGroups. With exactly 1, a second yellow decision, Mode supported, asks whether the install mode is supported. If no, the CSV fails with the reason UnsupportedOperatorGroup. If yes, the Operator installs and the CSV reaches Succeeded, shown in black.](../images/openshift-olm/1796024140693-799827463.png)

*The grey boxes are real reason strings you will see in a CSV's status.*

> **Note**
> 
> Operators installed for AllNamespaces show a *copied* CSV in every namespace so users can see which APIs are available there. Copied CSVs carry the label `olm.copiedFrom`, so count real installs with `oc get csv -A -l '!olm.copiedFrom'`.

---

## 3. The Status Chain: Subscription to CSV

Every OLM object writes its progress into `status`. When something is stuck, walk the chain from left to right and stop at the first object that is unhappy.

![Where to look when an Operator install is stuck, in two rows. First row: oc get sub, check the state and the ResolutionFailed condition, highlighted in yellow. Then oc get ip, check approved and phase. Then oc get csv, check phase and reason, highlighted in yellow. Second row: the Operator pods, read with oc logs deploy/name. The final outcome in black: Operator healthy and CSV Succeeded.](../images/openshift-olm/1796024139561-97315857.png)

*Most stuck installs are explained by the first unhappy status in this chain.*

```bash
oc get sub amq-streams -n kafka -o jsonpath='{.status.state}{"  "}{.status.currentCSV}{"\n"}'
oc get sub amq-streams -n kafka -o jsonpath='{range .status.conditions[*]}{.type}{"="}{.status}{"\n"}{end}'
```

*The Subscription state and its conditions. ResolutionFailed=True means OLM could not find a valid version.*

On Charvi's cluster the Subscription looked healthy; your CSV name and version depend on the catalog.

```plaintext
AtLatestKnown  amqstreams.v3.1.0-1
CatalogSourcesUnhealthy=False
ResolutionFailed=False
```

A CSV moves through phases. Knowing them saves a lot of guessing.

| CSV phase | What it means | What to check |
|---|---|---|
| Pending | Requirements not met yet | Reason, often RequirementsNotMet or a missing CRD or RBAC |
| InstallReady | Requirements met, about to install | Usually brief |
| Installing | Deployment created, waiting for pods | Operator pod events and image pulls |
| Succeeded | Operator running and healthy | Nothing, this is the goal |
| Failed | Install or OperatorGroup check failed | `.status.reason` and `.status.message` |
| Replacing / Deleting | An upgrade is swapping in a new CSV | The new CSV's phase |

---

## 4. Troubleshooting a Stuck Install

When the chain stops at the CSV, read its reason and message, then the OLM logs if you still need more.

```bash
oc get csv amqstreams.v3.1.0-1 -n kafka -o jsonpath='{.status.phase}{"  "}{.status.reason}{"\n"}{.status.message}{"\n"}'
oc get og -n kafka
```

*The CSV's own explanation, then the OperatorGroups in the namespace.*

This is exactly what Charvi saw that Tuesday:

```plaintext
Failed  TooManyOperatorGroups
csv created in namespace with multiple operatorgroups, can't pick one automatically
NAME       AGE
kafka-og   2h
team-og    41d
```

If the CSV is fine but nothing happens earlier in the chain, the catalog operator's log usually says why a Subscription did not resolve:

```bash
oc logs -n openshift-operator-lifecycle-manager deploy/catalog-operator --since=1h | grep -i kafka | tail -5
```

- **ResolutionFailed with constraints not satisfiable:** the channel, version or a dependency cannot be met by any catalog. Check the channel name and the catalog.
- **CatalogSourcesUnhealthy:** a catalog pod in `openshift-marketplace` is failing, often an image pull problem in disconnected clusters.
- **InstallPlan with APPROVED false:** Manual approval is waiting; nothing is broken.
- **CSV stuck in Installing:** the Operator pod itself cannot start; read its events and logs.

---

## 5. Catalogs: Where Operators Come From

A CatalogSource points to a catalog image. Inside it is a **file based catalog**: plain YAML or JSON entries for packages, channels and bundles, which the `opm` tool builds and validates. Companies often publish their own internal Operators this way, and disconnected clusters use `oc mirror` to copy Red Hat catalogs into an internal registry.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: CatalogSource
metadata:
  name: internal-operators
  namespace: openshift-marketplace
spec:
  sourceType: grpc
  image: registry.internal.example.com/olm/internal-index:v4.18
  displayName: Internal Operators
  publisher: Platform Team
  updateStrategy:
    registryPoll:
      interval: 30m
```

*`registryPoll` makes OLM check the image for a new version every 30 minutes, which is how new Operator versions appear.*

---

## 6. OLM v1: ClusterExtension and ClusterCatalog

OLM v1 keeps the same goal with fewer objects. A `ClusterCatalog` replaces the CatalogSource, and a single `ClusterExtension` replaces the Subscription, InstallPlan and OperatorGroup trio. On OpenShift 4.18 and later the Red Hat catalogs are already present:

```bash
oc get clustercatalog
```

```plaintext
NAME                            LASTUNPACKED   SERVING   AGE
openshift-certified-operators   21h            True      21d
openshift-community-operators   21h            True      21d
openshift-redhat-marketplace    21h            True      21d
openshift-redhat-operators      21h            True      21d
```

```yaml
apiVersion: olm.operatorframework.io/v1
kind: ClusterExtension
metadata:
  name: pipelines-operator
spec:
  namespace: pipelines
  serviceAccount:
    name: pipelines-installer
  source:
    sourceType: Catalog
    catalog:
      packageName: openshift-pipelines-operator-rh
      channels:
        - latest
      version: "1.20.x"
```

*The version range `1.20.x` allows patch updates only. The ServiceAccount needs RBAC for everything the bundle installs.*

|  | Classic OLM (v0) | OLM v1 |
|---|---|---|
| Install object | Subscription plus InstallPlan | ClusterExtension |
| Catalog object | CatalogSource (namespaced) | ClusterCatalog (cluster scoped) |
| Namespace scoping | OperatorGroup | No OperatorGroup; installs cluster wide |
| Install permissions | OLM's own broad rights | A ServiceAccount you provide |
| Version pinning | Channel and Manual approval | Version ranges such as 1.20.x |

OLM v1 does not support every existing Operator yet, so check the OpenShift documentation for your version before moving an Operator to it.

---

## 7. Charvi's Kafka Install, Solved

Once Charvi saw `TooManyOperatorGroups`, the fix took five minutes. A Helm chart for a monitoring sidecar had created `team-og` in the namespace weeks earlier, before it was reused for Kafka.

1. **Confirm the cause:** `oc get og -n kafka` showed two OperatorGroups.
2. **Check ownership:** no Subscription or CSV in the namespace relied on `team-og`.
3. **Remove the extra one:** `oc delete og team-og -n kafka`.
4. **Let OLM retry:** within a minute the CSV moved from Failed to Installing to Succeeded.
5. **Fix the source:** remove the OperatorGroup from the Helm chart so it cannot return.
6. **Write the runbook:** sub, ip, csv, then logs, pinned in the team's channel.

```plaintext
NAME                  DISPLAY                    VERSION   REPLACES   PHASE
amqstreams.v3.1.0-1   Streams for Apache Kafka   3.1.0                Succeeded
```

> 💡 **What changed**
> 
> Charvi did not learn a new tool. Charvi learned to read the status OLM was already writing. The same failure that cost two hours and three people now takes one engineer about five minutes, and the Kafka team made its Thursday demo.

---

## 8. Common Myths

**✅ Pros**

- Reality: the reason is in the CSV status; reinstalling usually repeats the same failure.
- Reality: an OperatorGroup is required in classic OLM, and there must be exactly one per namespace.
- Reality: classic OLM still runs most Operator installs, and OLM v1 supports a growing subset.
- Reality: a custom CatalogSource lets you ship internal Operators the same way Red Hat does.

**❌ Cons**

- Myth: when an Operator fails, delete and reinstall it until it works.
- Myth: OperatorGroups are optional extras.
- Myth: OLM v1 has fully replaced the classic objects on every cluster.
- Myth: only Red Hat and vendors can publish Operator catalogs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Two OperatorGroups in one namespace | CSV fails with TooManyOperatorGroups | Keep exactly one per namespace |
| OwnNamespace Operator in openshift-operators | CSV fails with UnsupportedOperatorGroup | Install it in its own namespace with its own OperatorGroup |
| Counting copied CSVs as installs | Inventory shows hundreds of fake Operators | Add `-l '!olm.copiedFrom'` to oc get csv -A |
| Reinstalling without reading status | Same failure, more lost time | Walk sub, ip, csv, then logs |
| Ignoring CatalogSourcesUnhealthy | No updates or installs from that catalog | Fix the catalog pod or image first |

---

## 10. Interview Questions on This Topic

Senior OpenShift interviews often turn this into a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| What is an OperatorGroup? | Sets which namespaces Operators watch; exactly one per namespace |
| What are install modes? | OwnNamespace, SingleNamespace, MultiNamespace, AllNamespaces |
| An Operator install is stuck. What do you check? | Subscription conditions, InstallPlan, CSV phase and reason, then logs |
| What are copied CSVs? | Read only CSVs for AllNamespaces Operators shown in every namespace |
| What is OLM v1? | ClusterExtension and ClusterCatalog, ServiceAccount based installs, GA in OpenShift 4.18 |

#### A weak answer and a strong one

> If an Operator install is stuck, I uninstall it from OperatorHub and install it again.

> I walk the chain. The Subscription conditions tell me if resolution failed, the InstallPlan tells me if it is waiting for approval, and the CSV phase and reason tell me why installation failed. Last month a CSV showed TooManyOperatorGroups; a Helm chart had added a second OperatorGroup. I removed it and the CSV reached Succeeded within a minute.

The strong answer follows a method, names real status fields and ends with a real incident the candidate can explain in depth.

---

## 11. Try This Today

Reproduce Charvi's failure for free in about 45 minutes.

- **Get OLM:** use OpenShift Local with a free Red Hat developer account, or a kind cluster with `operator-sdk olm install`.
- **Install correctly:** create a namespace, one OperatorGroup and a Subscription for a small community Operator, and watch the CSV reach Succeeded.
- **Break it:** add a second OperatorGroup in a fresh namespace, subscribe again and read the CSV reason.
- **Fix it:** delete the extra OperatorGroup and time how long OLM takes to recover.

---

## 12. Key Takeaways

- Every namespace with classic OLM installs needs exactly one OperatorGroup that matches the Operator's install modes.
- Troubleshoot by walking the chain: Subscription, InstallPlan, CSV phase and reason, then logs.
- CSV reasons such as TooManyOperatorGroups and RequirementsNotMet usually name the problem directly.
- CatalogSources feed OLM from file based catalogs that poll for new versions.
- OLM v1 uses ClusterExtension and ClusterCatalog with a ServiceAccount you provide, and is GA from OpenShift 4.18.
- Next up is **OperatorHub**, which shows how the console presents catalogs and how admins control what teams can install.
