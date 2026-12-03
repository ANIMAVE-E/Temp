# Subscription objects

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-subscription-objects

Sia was the platform engineer at a logistics SaaS company in Pune that ran three OpenShift clusters: dev, staging and prod. About 60 developers pushed code through OpenShift Pipelines every day, roughly 400 pipeline runs on a busy Tuesday. The Pipelines operator had been installed a year earlier by clicking through OperatorHub on each cluster, and nobody had looked at how it was installed since.

One Tuesday at 11:40 AM the operator on prod upgraded itself to a new minor version in the middle of a release window. A task the team depended on changed behaviour, 37 pipeline runs failed in two hours, and a release for a large retail client slipped by three hours. Worse, when Sia checked staging, it was on a different channel from prod, so all the testing done there had proved nothing. The answer to every question sat in one small Kubernetes object that Sia had never opened: the **Subscription**.

![Map of this topic. A black header node, Subscription objects, points to six parts: the spec fields, name, channel and source. Reading status, state and conditions. Writing one by hand, packagemanifest first. Tuning with config, nodes, resources and env. What OLM does, resolve, plan and install. Interview questions, what they really ask.](../images/openshift-subscription-objects/1796023749455-652574892.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Subscription Object Is

> 💡 **In one line**
> 
> A Subscription is a namespaced custom resource of kind Subscription in the operators.coreos.com/v1alpha1 API that tells the Operator Lifecycle Manager which operator package to install, from which catalog and channel, and whether upgrades may happen on their own.

When you click *Install* in OperatorHub, the console quietly writes a Subscription for you. When you install an operator with GitOps or a script, you write it yourself. Either way, the Subscription is your **statement of intent**: "keep this operator installed in this namespace, and track this channel". OLM reads it and does the work.

Every field in `spec` has one clear job:

| Field | Required | What it means | Example |
|---|---|---|---|
| name | Yes | The package name in the catalog, not a display name | openshift-pipelines-operator-rh |
| source | Yes | Name of the CatalogSource to install from | redhat-operators |
| sourceNamespace | Yes | Namespace where that CatalogSource lives | openshift-marketplace |
| channel | No, but set it | Update stream to follow; default channel if empty | pipelines-1.20 |
| installPlanApproval | No | Automatic (default) or Manual | Manual |
| startingCSV | No | Exact version to install first | openshift-pipelines-operator-rh.v1.20.2 |
| config | No | Overrides for the operator pod: nodeSelector, tolerations, resources, env | infra node placement |

> **Note**
> 
> OpenShift 4.18 and later also ship OLM v1, which uses a ClusterExtension object instead of a Subscription. The classic Subscription flow in this lesson is still what OperatorHub uses for most operators, and it is what you will meet on almost every existing cluster.

---

## 2. Writing a Subscription by Hand

The most common mistake is guessing the package name or channel. Never guess. Ask the cluster through the **PackageManifest** API, which lists every package that the catalogs offer.

```bash
oc get packagemanifests -n openshift-marketplace | grep pipelines
oc get packagemanifest openshift-pipelines-operator-rh -n openshift-marketplace \
  -o jsonpath='{.status.defaultChannel}{"\n"}{range .status.channels[*]}{.name}{"  "}{.currentCSV}{"\n"}{end}'
```

*List packages that match a word, then print the default channel and the head version of every channel.*

On an OpenShift 4.20 cluster the output looks like this; your versions and channels will differ:

```plaintext
openshift-pipelines-operator-rh                    Red Hat Operators     52d
latest
latest  openshift-pipelines-operator-rh.v1.20.2
pipelines-1.19  openshift-pipelines-operator-rh.v1.19.4
pipelines-1.20  openshift-pipelines-operator-rh.v1.20.2
```

Now Sia had the three facts needed: the package name, the catalog (`redhat-operators`, which is the CatalogSource behind the label Red Hat Operators) and the channel names. Here is the Subscription Sia wrote for prod:

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  name: openshift-pipelines-operator-rh
  channel: pipelines-1.20
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
  startingCSV: openshift-pipelines-operator-rh.v1.20.2
```

*pipelines-subscription.yaml. The namespace openshift-operators already has the global OperatorGroup that OpenShift creates, so no new OperatorGroup is needed.*

- **metadata.name:** any name you like. Using the package name keeps things easy to find.
- **metadata.namespace:** where the operator gets installed. It needs an OperatorGroup, which the previous topics covered.
- **channel: pipelines-1.20:** a version pinned channel, so the operator only gets patch updates inside 1.20 and never jumps a minor version on its own.
- **installPlanApproval: Manual:** OLM prepares each install or upgrade but waits for a human to approve it.
- **startingCSV:** asks for this exact version first. It only matters on the first install.

```bash
oc apply -f pipelines-subscription.yaml
oc get subscription -n openshift-operators
```

```plaintext
subscription.operators.coreos.com/openshift-pipelines-operator-rh created
NAME                              PACKAGE                           SOURCE             CHANNEL
openshift-pipelines-operator-rh   openshift-pipelines-operator-rh   redhat-operators   pipelines-1.20
```

The four columns, NAME, PACKAGE, SOURCE and CHANNEL, come straight from the spec. They tell you what was *asked for*. What actually happened lives in `status`.

---

## 3. What OLM Does With a Subscription

A Subscription does not create pods itself. It sets off a chain of objects, run by the **catalog operator**, one of the two OLM controllers in the `openshift-operator-lifecycle-manager` namespace.

![Flow in three rows. First row, left to right: a yellow Subscription node with package, channel and catalog, then the catalog operator, which reads the CatalogSource and resolves the channel head. Second row: an InstallPlan listing the CSV, CRDs and RBAC to create, then a yellow Approval node, Automatic or Manual. Third row: the CSV and Deployment, where the operator pod starts, and finally a black node, Subscription status, where installedCSV is set.](../images/openshift-subscription-objects/1796023750486-170107432.png)

*The Subscription is the start of the chain. Every later object points back to it.*

1. The catalog operator reads the Subscription and looks up the package and channel in the CatalogSource.
2. It **resolves** which bundle to install, along with any operators that bundle depends on.
3. It writes an **InstallPlan** listing every object to create, and links it in `status.installPlanRef`.
4. With Automatic approval the plan runs at once. With Manual it waits for you.
5. The plan creates the ClusterServiceVersion, CRDs and RBAC, and the OLM operator then creates the operator Deployment.
6. Later, when the catalog image gets a newer bundle in the same channel, the catalog operator notices and repeats the cycle as an upgrade.

InstallPlans and ClusterServiceVersions each get their own topic next. For now, remember that the Subscription is where you look first, because its status points to everything else.

---

## 4. Reading the status Block

These four status fields answer most questions about an operator install:

```bash
oc get subscription openshift-pipelines-operator-rh -n openshift-operators \
  -o jsonpath='{.status.state}{"\n"}{.status.currentCSV}{"\n"}{.status.installedCSV}{"\n"}{.status.installPlanRef.name}{"\n"}'
```

```plaintext
AtLatestKnown
openshift-pipelines-operator-rh.v1.20.2
openshift-pipelines-operator-rh.v1.20.2
install-7xk2p
```

| status.state | What it means | What you do |
|---|---|---|
| UpgradePending | An InstallPlan exists and has not finished, often waiting for Manual approval | Review the plan and approve it |
| AtLatestKnown | Installed version is the newest the channel offers right now | Nothing |
| UpgradeAvailable | A newer version exists in the channel and OLM is preparing it | Watch for the InstallPlan |
| UpgradeFailed | The InstallPlan failed to apply | Read the InstallPlan status for the error |
| Empty | Resolution never succeeded | Read status.conditions |

`currentCSV` is the version OLM wants to reach. `installedCSV` is the version actually running. When they differ, an upgrade is in flight or stuck. If the state is empty, the reason is always in the conditions:

```bash
oc describe subscription openshift-pipelines-operator-rh -n openshift-operators
```

This is the part of the output Sia saw on staging, where a teammate had typed the catalog name with a missing letter:

```plaintext
Conditions:
  Last Transition Time:  2026-11-18T06:12:41Z
  Message:               all available catalogsources are healthy
  Reason:                AllCatalogSourcesHealthy
  Status:                False
  Type:                  CatalogSourcesUnhealthy
  Last Transition Time:  2026-11-18T06:12:44Z
  Message:               constraints not satisfiable: no operators found from catalog redhat-operator in namespace openshift-marketplace referenced by subscription openshift-pipelines-operator-rh, subscription openshift-pipelines-operator-rh exists
  Reason:                ConstraintsNotSatisfiable
  Status:                True
  Type:                  ResolutionFailed
```

The message names the exact problem: no catalog called `redhat-operator`. One letter fixed it. The decision below covers the three conditions you will meet most often.

![Decision diagram. A black node at the top says operator not installed, read status.conditions. It branches three ways. ResolutionFailed leads to fix the spec: name, channel and source. InstallPlanPending leads to a yellow node, approve the plan, because Manual approval waits. CatalogSourcesUnhealthy leads to fix the catalog pod in openshift-marketplace. All three branches end at a black node: state AtLatestKnown and installedCSV is set.](../images/openshift-subscription-objects/1796023751365-59080781.png)

*Three conditions explain most stuck installs.*

---

## 5. Tuning the Operator With spec.config

The operator pod is created by OLM from the CSV, so editing its Deployment by hand does not last; OLM puts it back. The supported way to change where and how the operator pod runs is `spec.config` on the Subscription.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  name: openshift-pipelines-operator-rh
  channel: pipelines-1.20
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
  config:
    nodeSelector:
      node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
    resources:
      requests:
        cpu: 100m
        memory: 256Mi
      limits:
        memory: 512Mi
    env:
      - name: NO_PROXY
        value: .svc,.cluster.local,10.0.0.0/16
```

*Run the operator pod on infra nodes, give it sensible requests and a memory limit, and add a proxy exception.*

- **nodeSelector and tolerations:** move the operator pod to infra nodes, which keeps it off nodes that run billable app workloads.
- **resources:** sets requests and limits on the operator container.
- **env and envFrom:** add or override variables. On a cluster with a proxy, OLM already injects the cluster wide proxy settings, and this is where you override them.
- **Also supported:** volumes, volumeMounts, affinity, selector and annotations.

These settings apply to the **operator** pod only. The workloads the operator manages, such as Tekton controller pods, are configured through the operator's own custom resources.

---

## 6. Day Two: Channels, Pins and Removal

Moving to a newer stream is a one field change. With Manual approval nothing installs until you approve the new plan:

```bash
oc patch subscription openshift-pipelines-operator-rh -n openshift-operators \
  --type merge -p '{"spec":{"channel":"latest"}}'

oc delete subscription openshift-pipelines-operator-rh -n openshift-operators
oc delete clusterserviceversion openshift-pipelines-operator-rh.v1.20.2 -n openshift-operators
```

*Switch the channel, and the two step removal of an operator.*

- **Changing channel:** OLM resolves the head of the new channel and creates an upgrade plan. Channels usually let you move forward, not back.
- **Removing an operator:** deleting the Subscription only stops future updates. The CSV and the operator keep running until you delete the CSV too.
- **Custom resources:** deleting the operator does not delete its CRDs or the objects you created from them. Clean those up on purpose, if at all.

> 💡 **Why the Subscription is the real config**
> 
> Everything else, the InstallPlan, the CSV and the Deployment, is generated. If you store only the Subscription in Git with the same channel and approval mode on every cluster, you can rebuild the operator anywhere and staging finally behaves like prod.

---

## 7. Sia's Clusters, Fixed Properly

Two weeks after the failed release, Sia rolled out a simple plan across all three clusters:

1. **Export:** `oc get subscription -A -o yaml` on each cluster showed prod on `latest` with Automatic approval and staging on `pipelines-1.19`.
2. **Standardise:** one Subscription file in Git with channel `pipelines-1.20`, applied by Argo CD to all three clusters.
3. **Gate prod:** a small overlay sets `installPlanApproval: Manual` on prod only, so dev and staging take patch updates first.
4. **Place the pod:** `spec.config` moves the operator to infra nodes on every cluster.
5. **Watch:** a daily check lists every Subscription that is not at `AtLatestKnown`.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get subscriptions.operators.coreos.com -A \
  -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.channel}{"\t"}{.spec.installPlanApproval}{"\t"}{.status.state}{"\n"}{end}' |
  while IFS=$'\t' read -r ns name channel approval state; do
    if [[ "$state" != "AtLatestKnown" ]]; then
      echo "CHECK  $ns/$name channel=$channel approval=$approval state=${state:-none}"
    fi
  done
```

*sub-check.sh: print every Subscription in the cluster that needs attention.*

```plaintext
CHECK  openshift-operators/openshift-pipelines-operator-rh channel=pipelines-1.20 approval=Manual state=UpgradePending
CHECK  openshift-logging/cluster-logging channel=stable-6.3 approval=Manual state=UpgradePending
```

Now an upgrade on prod is a decision made on a Wednesday afternoon after staging has run the same version for a week. In the following quarter the team took three operator updates on prod with zero failed pipeline runs.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a Subscription leaves the CSV and operator running; you delete the CSV separately.
- Reality: a pinned channel like pipelines-1.20 plus Manual approval keeps prod on a known version.
- Reality: the console writes the same Subscription YAML that you can keep in Git.
- Reality: spec.config is the supported way to change the operator pod; Deployment edits get reverted.

**❌ Cons**

- Myth: deleting the Subscription uninstalls the operator.
- Myth: operators always upgrade themselves and you cannot stop it.
- Myth: OperatorHub installs cannot be managed as code.
- Myth: you tune the operator by editing its Deployment directly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the display name in spec.name | ResolutionFailed, no operators found | Copy the package name from oc get packagemanifests |
| Leaving channel empty | You get the default channel, which can change between catalog releases | Always set the channel explicitly |
| Automatic approval on prod | Upgrades land in the middle of a release | Manual on prod, Automatic on dev |
| Two Subscriptions for one package in a namespace | The resolver fails for both | Keep exactly one Subscription per package per namespace |
| Different channels per environment | Staging tests a different version from prod | One channel in Git for every cluster |
| Editing the operator Deployment | OLM reverts the change | Use spec.config on the Subscription |

---

## 10. Interview Questions on This Topic

Subscriptions come up in OpenShift admin interviews right after OperatorHub.

| Question | What a strong answer includes |
|---|---|
| What does a Subscription contain? | Package name, source, sourceNamespace, channel, installPlanApproval, optional startingCSV and config |
| How do you stop automatic operator upgrades? | installPlanApproval Manual and a version pinned channel |
| An operator will not install. Where do you look? | Subscription status.state and conditions such as ResolutionFailed and InstallPlanPending |
| How do you fully remove an operator? | Delete the Subscription and then the CSV; CRDs and custom resources stay unless removed on purpose |
| How do you put an operator pod on infra nodes? | spec.config nodeSelector and tolerations on the Subscription |

#### A weak answer and a strong one

> A Subscription is what you create when you install an operator from OperatorHub.

> A Subscription is the OLM object that says which package to install, from which CatalogSource, on which channel, and with Automatic or Manual approval. The catalog operator resolves it into an InstallPlan, which creates the CSV. When an install is stuck I check status.state and conditions first. On our clusters we keep Subscriptions in Git, pin a version channel and use Manual approval on prod, which stopped surprise upgrades during releases.

The strong answer names the fields, shows the chain of objects, gives a debugging habit and ends with a real decision the candidate made.

---

## 11. Try This Today

You can practise this for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local with a free Red Hat developer account, or create a kind cluster and run `operator-sdk olm install` to add upstream OLM.
- **Find a package:** run `oc get packagemanifests -n openshift-marketplace` on OpenShift, or `kubectl get packagemanifests -n olm` on kind.
- **Write the Subscription:** pick a small operator, set the channel and `installPlanApproval: Manual`, and apply it. On kind, use namespace `operators`, source `operatorhubio-catalog` and sourceNamespace `olm`.
- **Read status:** confirm the state is `UpgradePending`, then find the InstallPlan named in `status.installPlanRef`.
- **Break it on purpose:** change the source to a wrong name and read the ResolutionFailed condition.

---

## 12. Key Takeaways

- A Subscription tells OLM which package to install, from which catalog and channel, and how upgrades are approved.
- Get package and channel names from `oc get packagemanifests`, never from the console display name.
- status.state, currentCSV, installedCSV and conditions explain almost every stuck install.
- spec.config is the supported way to place and size the operator pod.
- Deleting a Subscription stops updates but leaves the CSV and operator running.
- Next up is **InstallPlans**, which shows exactly what OLM is about to create and how to review and approve it safely.
