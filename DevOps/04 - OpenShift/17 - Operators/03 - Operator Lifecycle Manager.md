# Operator Lifecycle Manager

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-lifecycle-manager

Aditya ran six OpenShift clusters for an insurance company in Mumbai: dev, QA, UAT, two production clusters and a disaster recovery cluster. Over two years the team had installed nine Operators on them, some from the console, some by applying YAML downloaded from GitHub with `oc apply`. Each install took about 40 minutes per cluster, and nobody wrote down which version went where.

The trouble surfaced during an audit. The auditor asked a simple question: which version of the CI/CD Operator runs in production? Aditya found three different versions across the six clusters. The DR cluster was three minor versions behind, and a failover test that weekend failed because pipelines written for the newer version would not run there. Two engineers spent a full Saturday aligning versions by hand. Aditya wanted one thing: a way to say install this Operator, from this channel, and upgrade it only when we approve, written once and applied everywhere. OpenShift already had it, and it is called the Operator Lifecycle Manager.

![Map of this topic. A black header node, Operator Lifecycle Manager, points to six parts. Why OLM exists: hand installs drift. The OLM objects: CatalogSource to CSV. Installing an Operator: one Subscription in Git. Channels and upgrades: graphs and approval. Aditya's six clusters: one version everywhere. Interview questions: what they really ask.](../images/openshift-operator-lifecycle-manager/1796023928860-178309117.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Operator Lifecycle Manager Is

> 💡 **In one line**
> 
> The Operator Lifecycle Manager (OLM) is the part of OpenShift that installs, upgrades and manages Operators for you, using catalogs of packaged Operators, Subscriptions that say which channel you want, and approval rules that control when upgrades happen.

In the previous topic you saw that an Operator is a CRD plus a controller. That controller is itself software with versions, RBAC rules, CRDs and dependencies. Something has to install it, upgrade it and make sure two Operators do not fight over the same CRD. On OpenShift that something is OLM, and it is installed on every cluster by default. The OperatorHub page in the web console is simply a friendly front end over OLM.

OLM is an open source project under the Operator Framework. Red Hat introduced OLM v1 as a newer, simpler API, but the classic objects you will meet in this lesson still run most Operator installs on OpenShift 4 clusters today. The next topic looks at both.

---

## 2. Why Not Just Apply the Manifests?

Applying an Operator's YAML by hand works on day one. The problems appear on day 100.

| Question | Hand applied manifests | With OLM |
|---|---|---|
| Which version is installed? | Check each cluster by hand | `oc get csv` shows it everywhere |
| How do I upgrade? | Download new YAML, hope CRD changes are safe | Follow a tested upgrade path in the channel |
| Who approves upgrades? | Whoever runs the command | Automatic or Manual approval per Subscription |
| Two Operators own the same CRD? | Silent conflict | OLM checks API ownership and blocks the clash |
| Operator needs another Operator? | You remember to install it | OLM resolves the dependency |
| Operator RBAC | Usually cluster admin to be safe | Generated from the bundle and scoped by OperatorGroup |

---

## 3. OLM's Components and Objects

OLM itself runs as a few pods. On an OpenShift 4.18 cluster the output looks like this, trimmed; your pod names and ages will differ.

```bash
oc get pods -n openshift-operator-lifecycle-manager
```

```plaintext
NAME                                      READY   STATUS      RESTARTS   AGE
catalog-operator-6b8c9f7d5-xk2lp          1/1     Running     0          21d
collect-profiles-29405535-8zq4m           0/1     Completed   0          12m
olm-operator-7d9c5b6f8-p4wzn              1/1     Running     0          21d
package-server-manager-5c8d7b9f6-q2vbn    2/2     Running     0          21d
packageserver-5f6d8c7b9-hj2kq             1/1     Running     0          21d
packageserver-5f6d8c7b9-tr7mn             1/1     Running     0          21d
```

- **catalog-operator:** reads catalogs, resolves Subscriptions into InstallPlans and applies CRDs and other resources.
- **olm-operator:** takes a ClusterServiceVersion and makes it real: the Operator's Deployment, ServiceAccount and RBAC.
- **packageserver:** serves the `PackageManifest` API that OperatorHub and `oc get packagemanifests` read.

You work with these objects. Learn their short names, because you will type them often.

| Object | Short name | Created by | What it holds |
|---|---|---|---|
| CatalogSource | catsrc | Cluster admin or OpenShift | A catalog image listing Operator packages and versions |
| Subscription | sub | You | Package, channel, catalog and approval mode |
| InstallPlan | ip | OLM | The exact resources to create for one install or upgrade |
| ClusterServiceVersion | csv | OLM, from the bundle | One Operator version: Deployment, RBAC, owned CRDs |
| OperatorGroup | og | You or OpenShift | Which namespaces the Operator may watch |

```bash
oc get catsrc -n openshift-marketplace
```

```plaintext
NAME                  DISPLAY               TYPE   PUBLISHER   AGE
certified-operators   Certified Operators   grpc   Red Hat     21d
community-operators   Community Operators   grpc   Red Hat     21d
redhat-marketplace    Red Hat Marketplace   grpc   Red Hat     21d
redhat-operators      Red Hat Operators     grpc   Red Hat     21d
```

---

## 4. Finding an Operator in a Catalog

Before writing a Subscription, you need three facts: the package name, the catalog it comes from and the channels it offers. All three come from the PackageManifest API.

```bash
oc get packagemanifests -n openshift-marketplace | grep pipelines
```

*Lists every package whose name contains pipelines, with the catalog that serves it.*

```plaintext
openshift-pipelines-operator-rh   Red Hat Operators   21d
```

```bash
oc get packagemanifest openshift-pipelines-operator-rh -n openshift-marketplace \
  -o jsonpath='{.status.defaultChannel}{"\n"}{range .status.channels[*]}{.name}{"  "}{.currentCSV}{"\n"}{end}'
```

*Prints the default channel, then each channel with the newest version it currently offers.*

The output depends on your catalog version. It looks like this:

```plaintext
latest
latest  openshift-pipelines-operator-rh.v1.20.1
pipelines-1.19  openshift-pipelines-operator-rh.v1.19.3
pipelines-1.20  openshift-pipelines-operator-rh.v1.20.1
```

---

## 5. Installing an Operator with a Subscription

This Subscription installs OpenShift Pipelines into `openshift-operators`, the namespace OpenShift provides for Operators that watch all namespaces. That namespace already has an OperatorGroup called `global-operators`, so no extra OperatorGroup is needed here.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  channel: pipelines-1.20
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
  startingCSV: openshift-pipelines-operator-rh.v1.20.0
```

*Manual approval plus `startingCSV` pins the first install to an exact version.*

- **name:** the package name from the catalog, not a display name.
- **channel:** the update stream to follow. A versioned channel such as `pipelines-1.20` stays within that minor line.
- **source and sourceNamespace:** which CatalogSource to install from.
- **installPlanApproval:** `Automatic` applies updates as they appear; `Manual` waits for someone to approve.

```bash
oc apply -f pipelines-subscription.yaml
oc get sub,ip -n openshift-operators
```

```plaintext
subscription.operators.coreos.com/openshift-pipelines-operator-rh created
NAME                                                                PACKAGE                           SOURCE             CHANNEL
subscription.operators.coreos.com/openshift-pipelines-operator-rh   openshift-pipelines-operator-rh   redhat-operators   pipelines-1.20

NAME                                             CSV                                       APPROVAL   APPROVED
installplan.operators.coreos.com/install-7xk2p   openshift-pipelines-operator-rh.v1.20.0   Manual     false
```

```bash
oc patch installplan install-7xk2p -n openshift-operators --type merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-operators
```

*Approving the InstallPlan lets OLM create the CSV, CRDs and Operator Deployment.*

```plaintext
installplan.operators.coreos.com/install-7xk2p patched
NAME                                      DISPLAY                       VERSION   REPLACES   PHASE
openshift-pipelines-operator-rh.v1.20.0   Red Hat OpenShift Pipelines   1.20.0               Succeeded
```

![How OLM installs an Operator, in two rows. First row: a CatalogSource holding Operator bundles feeds a Subscription, highlighted in yellow, which names the package and channel. The Subscription produces an InstallPlan with the resolved resources. Second row: the InstallPlan creates a CSV, or ClusterServiceVersion, highlighted in yellow, which describes one Operator version. The final outcome in black is the Operator running, with its Deployment, CRDs and RBAC.](../images/openshift-operator-lifecycle-manager/1796023929816-957284309.png)

*You only write the Subscription. OLM creates everything to its right.*

---

## 6. Channels, Upgrade Graphs and Approval

A channel is an ordered stream of versions. Each bundle in a channel says which earlier version it can upgrade from, using fields such as `replaces`, `skips` and `skipRange`. Together these form the **upgrade graph**. OLM only moves along edges in that graph, so you never jump to a version the Operator authors did not test as an upgrade path.

![Upgrade flow. The first row runs left to right: a new bundle appears when the catalog is refreshed, the Subscription sees an update, and OLM creates an InstallPlan for the next version. Below it, A yellow decision asks installPlanApproval. If Automatic, the new CSV is installed and replaces the old one, shown in black. If Manual, the plan waits for approval while a human reviews it, and then the new CSV is installed.](../images/openshift-operator-lifecycle-manager/1796023930562-929982926.png)

*The approval mode is the only thing standing between a catalog update and your running Operator.*

|  | Automatic | Manual |
|---|---|---|
| When updates apply | As soon as the catalog offers them | Only after someone approves the InstallPlan |
| Good for | Dev and sandbox clusters | Production and regulated environments |
| Risk | A surprise upgrade during business hours | Falling behind if nobody reviews pending plans |
| How to see pending work | Nothing waits | `oc get ip -A` shows APPROVED false |

> **Note**
> 
> InstallPlans are shared within a namespace. If two Operators in the same namespace both have pending updates and one is Manual, approving the plan can upgrade both. Teams that need separate control put Operators in separate namespaces.

---

## 7. Aditya's Six Clusters, Fixed

Aditya rebuilt the Operator setup in two weeks. This is the order that worked:

1. **List what exists:** `oc get csv -A` on each cluster, filtered to remove copied CSVs, to record the real version spread.
2. **Pick channels:** versioned channels such as `pipelines-1.20` for production, so a new minor version is a deliberate choice.
3. **Write Subscriptions in Git:** one folder per cluster group, applied by the GitOps tool the team already used.
4. **Set approval per environment:** Automatic for dev and QA, Manual for UAT, production and DR.
5. **Approve in order:** dev, then UAT after a day, then production and DR in the same change window.
6. **Watch pending plans:** a weekly check of `oc get ip -A` so Manual clusters do not silently fall behind.

> 💡 **What changed**
> 
> The Operators were the same. What changed is that the version on each cluster is now a line in Git and an approved InstallPlan, not a memory. The next audit question took two minutes, and all six clusters, including DR, reported the same CSV.

---

## 8. Common Myths

**✅ Pros**

- Reality: OperatorHub is only the console view; OLM objects do the real work and can be managed from Git.
- Reality: Manual approval exists for production; Automatic is fine for dev clusters.
- Reality: OLM follows the upgrade graph, so it never skips to an untested version on its own.
- Reality: deleting a Subscription leaves the CSV and Operator running; you remove the CSV too.

**❌ Cons**

- Myth: OLM is just the OperatorHub web page.
- Myth: Operators installed by OLM always upgrade themselves without asking.
- Myth: OLM always installs the newest version in the catalog.
- Myth: deleting the Subscription uninstalls the Operator.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest channel in production | A new minor version arrives without planning | Use a versioned channel and Manual approval |
| Using the display name in spec.name | Subscription never resolves | Copy the package name from packagemanifests |
| Leaving Manual plans unapproved for months | Clusters fall many versions behind | Review `oc get ip -A` on a schedule |
| Mixing Operators with different approval needs in one namespace | Approving one plan upgrades both | Separate namespaces for separate control |
| Deleting only the Subscription | Operator keeps running unmanaged | Delete the Subscription and the CSV |

---

## 10. Interview Questions on This Topic

OpenShift admin interviews usually ask about OLM right after Operators.

| Question | What a strong answer includes |
|---|---|
| What is OLM? | Installs and upgrades Operators from catalogs using Subscriptions and InstallPlans |
| Walk through an install | CatalogSource, Subscription, InstallPlan, CSV, Deployment |
| What is a channel? | An update stream; bundles link through replaces, skips and skipRange |
| Automatic vs Manual approval? | When InstallPlans apply, and why production uses Manual |
| How do you check an Operator's version? | `oc get csv -n namespace` and its PHASE column |

#### A weak answer and a strong one

> OLM is what you use to install Operators from the OperatorHub page in the console.

> OLM manages Operators as versioned packages. A Subscription names a package, channel and catalog; OLM resolves it into an InstallPlan, and once approved it creates a ClusterServiceVersion that runs the Operator. Upgrades follow the channel's graph. We keep Subscriptions in Git with Manual approval in production, so every cluster runs the version we approved.

The strong answer names each object in order, explains how upgrades are controlled and shows how it was used across real clusters.

---

## 11. Try This Today

You can practise OLM for free on your laptop in about 40 minutes.

- **Option one:** install OpenShift Local with a free Red Hat developer account if your laptop has about 16 GB of RAM. OLM and OperatorHub are already there.
- **Option two:** create a kind cluster, then run `operator-sdk olm install` to add upstream OLM with the community OperatorHub.io catalog.
- **Explore:** run `kubectl get catalogsource -A` and `kubectl get packagemanifests`, then pick a small community Operator.
- **Install with Manual approval:** write a Subscription, watch the InstallPlan wait, approve it with `kubectl patch` and confirm the CSV reaches Succeeded.

---

## 12. Key Takeaways

- OLM installs, upgrades and tracks Operators on every OpenShift cluster; OperatorHub is its console view.
- The chain is CatalogSource, Subscription, InstallPlan, ClusterServiceVersion, running Operator.
- Channels and the upgrade graph decide which versions you can move to.
- Use versioned channels and Manual approval in production, and review pending InstallPlans regularly.
- Keep Subscriptions in Git so every cluster runs the version you approved.
- Next up is **OLM**, which goes deeper into OperatorGroups, CSV phases, troubleshooting stuck installs and the newer OLM v1 API.
