# Operator troubleshooting

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-troubleshooting

Anika was the only platform engineer on call at a general insurance company in Pune when the message landed at 11:05 on a Monday. The quote engine team had created three `CacheCluster` objects in a new namespace called `quote-cache`, and nothing had happened for two hours. No pods, no services, no errors on screen. Fourteen developers were waiting on a cache that the in house Cache Operator was supposed to build in under a minute.

Anika opened the console and saw the Operator listed as installed. So why was it ignoring the objects? It took nearly two hours of clicking through tabs before Anika found the answer: the ClusterServiceVersion had failed, so the Operator pod never started, so nobody was watching the `CacheCluster` objects at all. The real fix, once found, took one command. This lesson is the checklist Anika wrote that evening.

![Map of this topic. A black header node, Operator troubleshooting, points to six parts. The OLM chain, from catalog to running pod. Operator logs, for when the CR is ignored. Subscriptions, their conditions and catalogs. Anika's incident, from 2 hours to 6 minutes. InstallPlans and CSVs, approval, phase and reason. And interview questions, what they ask.](../images/openshift-operator-troubleshooting/1796023763858-316017909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Operator Troubleshooting Really Means

> 💡 **In one line**
> 
> Operator troubleshooting is walking the chain of objects that Operator Lifecycle Manager creates, from CatalogSource to Subscription to InstallPlan to ClusterServiceVersion to the Operator pod, and finding the first link that is not healthy.

When an Operator misbehaves, people jump straight to the custom resource they care about. But a custom resource is only data. Something has to watch it and act on it, and that something is a controller running inside the Operator pod. If OLM never managed to install that pod, your custom resource will sit there forever with an empty status, and the API server will happily accept more of them.

So the job splits into two halves. First, is the Operator itself installed and running? That is an OLM question. Second, if it is running, why is it not doing what the custom resource asks? That is a controller question, answered by logs, events and status conditions.

---

## 2. The Chain of Objects OLM Builds

Every Operator installed from OperatorHub on OpenShift 4 goes through the same chain. Learn the order once and every incident becomes a walk down a list.

![The OLM chain in two rows. First row, left to right: CatalogSource, which serves bundles. Subscription, naming the package and channel. InstallPlan, approved or waiting, highlighted in yellow. Second row: CSV, which must be Succeeded, highlighted in yellow. Operator pod, with the controller running. Your CR, reconciled and Ready, shown as the black final outcome.](../images/openshift-operator-troubleshooting/1796023765739-206937486.png)

*If any link is broken, everything after it never happens.*

| Object | Lives in | What to check first | Healthy looks like |
|---|---|---|---|
| CatalogSource | openshift-marketplace | Catalog pod status, connection state | Pod Running, state READY |
| OperatorGroup | Operator namespace | Exactly one per namespace | One object, sensible target namespaces |
| Subscription | Operator namespace | status.state and conditions | AtLatestKnown, no unhealthy conditions |
| InstallPlan | Operator namespace | APPROVAL and APPROVED columns | Approved true, phase Complete |
| ClusterServiceVersion | Operator namespace (copied to watched ones) | PHASE and status.reason | Succeeded |
| Operator Deployment | Operator namespace | Pod status and logs | Running, no reconcile errors |

Two OLM components do the work behind the scenes, both in the `openshift-operator-lifecycle-manager` namespace. The **catalog-operator** resolves Subscriptions and creates InstallPlans. The **olm-operator** installs ClusterServiceVersions and manages the Operator deployments. Their logs are the last stop when the objects themselves say nothing useful.

---

## 3. Start With the Subscription and the Catalog

The Subscription tells you what OLM thinks should be installed and whether it got stuck along the way. The outputs below are from an OpenShift 4.16 cluster; names and timestamps on yours will differ.

```bash
oc get subscription cache-operator -n quote-cache \
  -o jsonpath='{.status.state}{"\n"}{range .status.conditions[*]}{.type}={.status} {.reason}{"\n"}{end}'
```

*Print the Subscription state, then one line per condition.*

```plaintext
UpgradePending
CatalogSourcesUnhealthy=False AllCatalogSourcesHealthy
InstallPlanPending=True RequiresApproval
```

Read it like a sentence. The catalogs are healthy, an InstallPlan exists, and it is waiting for a human to approve it. `UpgradePending` means OLM has a plan ready but is not allowed to act. Other states you will meet are `AtLatestKnown` (all good), `UpgradeAvailable` and `UpgradeFailed`.

#### When the catalog itself is broken

If `CatalogSourcesUnhealthy` is `True`, OLM cannot even read the list of available Operators. Check the catalog pod.

```bash
oc get catalogsource -n openshift-marketplace
oc get pods -n openshift-marketplace
oc get catalogsource insure-catalog -n openshift-marketplace \
  -o jsonpath='{.status.connectionState.lastObservedState}{"\n"}'
```

```plaintext
NAME                  DISPLAY               TYPE   PUBLISHER        AGE
certified-operators   Certified Operators   grpc   Red Hat          214d
community-operators   Community Operators   grpc   Red Hat          214d
insure-catalog        Insure Internal       grpc   Platform Team    41d
redhat-operators      Red Hat Operators     grpc   Red Hat          214d

NAME                                    READY   STATUS             RESTARTS   AGE
certified-operators-9x7kq               1/1     Running            0          3h
community-operators-tl4vb               1/1     Running            0          3h
insure-catalog-6dzrp                    0/1     ImagePullBackOff   0          26m
marketplace-operator-7c9d8f6b5d-2kq8w   1/1     Running            0          9d
redhat-operators-w2hgn                  1/1     Running            0          3h

TRANSIENT_FAILURE
```

`ImagePullBackOff` on a private catalog nearly always means the catalog image cannot be pulled, often after a registry password rotation. Fix the pull secret, and the pod recovers on its own. To see which channels and versions a catalog really offers, ask the package server.

```bash
oc get packagemanifest cache-operator -n openshift-marketplace \
  -o jsonpath='{range .status.channels[*]}{.name} {.currentCSV}{"\n"}{end}'
```

```plaintext
fast cache-operator.v2.4.0
stable cache-operator.v2.3.1
```

---

## 4. InstallPlans and Approval

An InstallPlan is OLM's list of everything it will create: CRDs, service accounts, roles and the CSV. With `installPlanApproval: Manual`, nothing happens until someone approves it. That is a good safety net for production, and a classic cause of "the Operator never upgraded" tickets.

```bash
oc get installplan -n quote-cache
```

```plaintext
NAME            CSV                     APPROVAL   APPROVED
install-7xq2m   cache-operator.v2.3.1   Manual     false
```

```bash
oc patch installplan install-7xq2m -n quote-cache --type merge -p '{"spec":{"approved":true}}'
```

```plaintext
installplan.operators.coreos.com/install-7xq2m patched
```

If an InstallPlan shows phase `Failed`, read its conditions with `oc get installplan install-7xq2m -n quote-cache -o yaml`. Typical messages mention a CRD that another Operator already owns, or a bundle image that could not be unpacked. OLM does not retry a failed InstallPlan forever, so after fixing the cause you may need to delete the InstallPlan and let the Subscription create a fresh one.

---

## 5. Read the CSV Phase and Reason

The ClusterServiceVersion is the Operator's install record. Its phase is the single most useful field in the whole chain.

```bash
oc get csv -n quote-cache
oc get csv cache-operator.v2.3.1 -n quote-cache \
  -o jsonpath='{.status.reason}{"\n"}{.status.message}{"\n"}'
```

```plaintext
NAME                    DISPLAY          VERSION   REPLACES   PHASE
cache-operator.v2.3.1   Cache Operator   2.3.1                Failed

TooManyOperatorGroups
csv created in namespace with multiple operatorgroups, can't pick one automatically
```

| CSV reason | What it means | Usual fix |
|---|---|---|
| TooManyOperatorGroups | Two or more OperatorGroups in the namespace | Delete the extra one, keep exactly one |
| NoOperatorGroup | No OperatorGroup at all | Create one that targets the right namespaces |
| UnsupportedOperatorGroup | Install mode not supported, for example AllNamespaces only | Install into openshift-operators or change the target |
| RequirementsNotMet | Missing CRD, API or permission the CSV needs | Install the dependency or fix the bundle |
| InstallCheckFailed | Deployment created but never became ready | Check the Operator pod, image pull and probes |

Here is the correct pair of objects for a namespace scoped install with manual approval. Exactly one OperatorGroup, one Subscription.

```yaml
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: quote-cache-og
  namespace: quote-cache
spec:
  targetNamespaces:
    - quote-cache
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: cache-operator
  namespace: quote-cache
spec:
  channel: stable
  name: cache-operator
  source: insure-catalog
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual

```

*Keep these in Git so nobody adds a second OperatorGroup by hand or through another tool.*

When something breaks, a small triage script saves you from typing the same five commands at 2 AM.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: olm-triage.sh <namespace>}"

echo "== OperatorGroups =="
oc get operatorgroup -n "$ns"

echo "== Subscriptions =="
oc get subscription -n "$ns" \
  -o custom-columns=NAME:.metadata.name,STATE:.status.state,CURRENT:.status.currentCSV,INSTALLED:.status.installedCSV

echo "== InstallPlans =="
oc get installplan -n "$ns"

echo "== CSVs =="
oc get csv -n "$ns" \
  -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,REASON:.status.reason

echo "== Recent events =="
oc get events -n "$ns" --sort-by=.lastTimestamp | tail -15

```

*olm-triage.sh prints every OLM object for one namespace in the order of the chain.*

---

## 6. When the Operator Runs but Your CR Does Nothing

If the CSV says `Succeeded`, OLM did its job. Now the question is what the controller thinks. Follow this path.

![Decision flow for a custom resource that does nothing. Start at the black node, CR does nothing. A yellow decision asks the CSV phase. If there is no CSV, check the Subscription, its catalog and InstallPlan. If the CSV is Failed or Pending, read status.reason, often OperatorGroup, RBAC or dependencies. If the CSV is Succeeded, check the operator pod, its logs, events and the CR status, highlighted in yellow. That leads to the black final node, fix the root cause, such as quota, webhook or finalizer.](../images/openshift-operator-troubleshooting/1796023767566-692245225.png)

*Decide by CSV phase first. It tells you whether this is an OLM problem or a controller problem.*

```bash
oc describe cachecluster quotes -n quote-cache | sed -n '/Status:/,$p'
oc logs deploy/cache-operator-controller-manager -n quote-cache --since=15m | grep -i error
```

```plaintext
Status:
  Conditions:
    Last Transition Time:  2026-11-24T10:42:11Z
    Message:               creating PVC data-quotes-0 failed
    Reason:                ReconcileError
    Status:                False
    Type:                  Ready

2026-11-24T10:42:11Z	ERROR	Reconciler error	{"controller": "cachecluster", "namespace": "quote-cache", "name": "quotes", "error": "persistentvolumeclaims \"data-quotes-0\" is forbidden: exceeded quota: quote-cache-quota, requested: requests.storage=50Gi, used: requests.storage=180Gi, limited: requests.storage=200Gi"}
```

Most controller level failures fall into a few buckets, and each has a clear signature.

- **Quota or policy:** logs show `forbidden: exceeded quota` or a Security Context Constraints rejection. The Operator is fine; the namespace limits are not.
- **Webhook down:** creating a CR fails with `failed calling webhook` and `no endpoints available for service`. The Operator pod that serves the webhook is not ready.
- **Stuck deletion:** a CR stays in `Terminating` because its finalizer belongs to an Operator that was uninstalled first. Reinstall the Operator so it can finish cleanup; removing the finalizer by hand is a last resort that can leave cloud resources behind.
- **Wrong scope:** the CR is in a namespace the OperatorGroup does not target, so the Operator never sees it.

> **Note**
> 
> Before opening a support case, collect evidence with `oc adm inspect ns/quote-cache --dest-dir=inspect-quote-cache` for one namespace, or `oc adm must-gather` for the whole cluster. Red Hat support will ask for these anyway.

---

## 7. Anika's Incident, Replayed Properly

With the chain in mind, the same Monday goes very differently. Anika now runs the triage script first and reads it top to bottom.

1. **Run the triage:** `./olm-triage.sh quote-cache` shows two OperatorGroups and a CSV in phase `Failed`.
2. **Read the reason:** the CSV says `TooManyOperatorGroups`. One OperatorGroup came from the platform template, the other from the team's Argo CD app.
3. **Remove the duplicate:** delete the extra OperatorGroup from the team's Git repository and let Argo CD prune it.
4. **Approve the plan:** the Subscription now shows `RequiresApproval`, so Anika approves the InstallPlan after checking the version.
5. **Watch the CSV:** `oc get csv -n quote-cache -w` moves through Pending, InstallReady and Installing to `Succeeded`.
6. **Check the CRs:** the three `CacheCluster` objects report `Ready` within a minute. Total time, about six minutes.

> 💡 **What changed**
> 
> Anika did not learn a new tool. The difference was order. Checking the CSV phase first separated an OLM problem from a controller problem in one command, instead of two hours of guessing in the console.

---

## 8. Common Myths

**✅ Pros**

- Reality: Installed in the console only means a Subscription exists; the CSV phase tells you if it worked.
- Reality: most Operator incidents are OLM wiring, quotas or webhooks, not bugs in the Operator code.
- Reality: manual approval is a safety feature; you just need someone who owns approving it.
- Reality: uninstalling the Operator first often leaves CRs stuck on finalizers.

**❌ Cons**

- Myth: if OperatorHub says Installed, the Operator is running.
- Myth: a silent CR means the Operator has a bug and you must wait for the vendor.
- Myth: Manual approval is broken because upgrades never happen.
- Myth: uninstalling and reinstalling the Operator is always a safe reset.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at the CR | You miss that no controller is running | Check the CSV phase before anything else |
| Creating OperatorGroups from two tools | CSV fails with TooManyOperatorGroups | Own OperatorGroups in one Git repo |
| Leaving Manual approval with no owner | Security fixes wait for weeks | Add pending InstallPlans to a daily check or alert |
| Deleting the Operator before its CRs | CRs stuck in Terminating forever | Delete CRs first, then the Operator |
| Stripping finalizers by habit | Volumes or cloud resources are orphaned | Let the Operator clean up; patch only as last resort |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| An Operator shows Installed but nothing happens. Where do you look? | CSV phase and reason, then Operator pod logs and CR conditions |
| What does TooManyOperatorGroups mean? | More than one OperatorGroup in a namespace; keep exactly one |
| Why is an Operator not upgrading? | Manual InstallPlan waiting, wrong channel, or unhealthy CatalogSource |
| A CR is stuck in Terminating. Why? | A finalizer whose controller is gone or failing; fix the controller first |
| Which OLM components would you check? | catalog-operator and olm-operator in openshift-operator-lifecycle-manager |

#### A weak answer and a strong one

> I would uninstall the Operator and install it again from OperatorHub.

> I walk the OLM chain. First the CSV phase: if it is Failed I read status.reason, which is often a duplicate OperatorGroup or a missing dependency. If there is no CSV, I check the Subscription conditions for an unhealthy catalog or an InstallPlan waiting for approval. If the CSV succeeded, it is a controller problem, so I read the Operator logs and the CR conditions. In one incident a duplicate OperatorGroup from Argo CD was the whole cause.

The strong answer has an order, names the real objects and fields, and avoids a reinstall that could orphan resources.

---

## 11. Try This Today

Practise on a free OpenShift Local cluster on a laptop with at least 16 GB of RAM. It needs a free Red Hat Developer account.

- **Start a cluster:** run `crc setup` and then `crc start`, and log in as kubeadmin with the credentials it prints.
- **Install with Manual approval:** create a namespace, one OperatorGroup and a Subscription with `installPlanApproval: Manual` for any small Operator from the community catalog.
- **Read the chain:** run the triage commands and watch the Subscription sit at `RequiresApproval`, then approve the InstallPlan.
- **Break it on purpose:** add a second OperatorGroup in a fresh namespace before subscribing, and read the CSV reason. Then fix it.

---

## 12. Key Takeaways

- A custom resource does nothing without a running controller, so check the Operator before the CR.
- Walk the chain in order: CatalogSource, Subscription, InstallPlan, CSV, Operator pod, CR.
- The CSV phase and status.reason split OLM problems from controller problems in one command.
- Keep exactly one OperatorGroup per namespace and give someone ownership of Manual approvals.
- Delete custom resources before the Operator, so finalizers can finish their cleanup.
- Next up is **Writing custom Operators**, which shows how to build your own Operator with the Operator SDK when no catalog has the one you need.
