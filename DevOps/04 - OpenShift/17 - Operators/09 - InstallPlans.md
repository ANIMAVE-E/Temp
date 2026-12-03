# InstallPlans

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-installplans

Tejas was an SRE at a healthtech company in Hyderabad that ran patient appointment and lab report systems for 180 clinics on two OpenShift clusters. After an operator upgraded itself during a busy morning and broke a release, the team switched every operator Subscription to **Manual** approval. Nothing surprised them again. For five months, nothing changed at all.

Then the security team flagged a CVE in an operator image, with a fixed version already in the catalog. An ISO 27001 surveillance audit was 10 days away. Tejas opened the console and found 11 pending updates across 7 operators, none of which anyone had looked at. Worse, when Tejas tried to approve only the Pipelines update, the console showed that the same pending plan would also upgrade the GitOps operator. To fix this calmly, Tejas had to understand the object sitting between a Subscription and a running operator: the **InstallPlan**.

![Map of this topic. A black header node, InstallPlans, points to six parts: what a plan is, the list before install. One plan, many operators, namespace coupling. Phases, Planning to Complete. Failed plans, read, delete and retry. Review and approve, oc patch approved true. Interview questions, what they really ask.](../images/openshift-installplans/1796023968136-472663066.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an InstallPlan Is

> 💡 **In one line**
> 
> An InstallPlan is a namespaced OLM custom resource that lists every object needed to install or upgrade one or more operators, such as CSVs, CRDs, service accounts and RBAC, and that runs only when its spec.approved field is true.

You almost never write an InstallPlan yourself. The **catalog operator** creates one whenever a Subscription in that namespace needs a first install or a newer version. The plan is a to do list: it says what will be created and in what order. With Automatic approval OLM ticks it off at once. With Manual approval it waits for a person, which is the whole point.

| Field | What it holds |
|---|---|
| spec.clusterServiceVersionNames | The operator versions this plan will install, one or more CSV names |
| spec.approval | Automatic or Manual, copied from the Subscriptions in the namespace |
| spec.approved | false until someone or something approves; true lets it run |
| status.phase | Planning, RequiresApproval, Installing, Complete or Failed |
| status.plan | Every step: resource kind, name and step status |
| status.conditions | Why a plan failed, when it does |
| metadata.ownerReferences | The Subscriptions that caused this plan |

---

## 2. The Life of an InstallPlan

Every plan moves through a short set of phases. Knowing them tells you where an install is stuck.

![Lifecycle of an InstallPlan from top to bottom. A black Subscription node, new version in channel, starts the flow. Next is Planning, where the resolver builds the steps. Then a yellow RequiresApproval node where Manual plans wait. An arrow labelled approved true leads to Installing, where objects are being created. Installing ends in one of two nodes: a black Complete node, CSV installed, or a grey Failed node, read status.conditions.](../images/openshift-installplans/1796023969415-3965622.png)

*Manual plans park at RequiresApproval. Automatic plans go straight through.*

| Phase | What is happening | Your move |
|---|---|---|
| Planning | The resolver is working out the steps | Wait a few seconds |
| RequiresApproval | Steps are ready; approved is false | Review the plan, then approve |
| Installing | OLM is creating CRDs, RBAC and the CSV | Watch the CSV phase |
| Complete | Every step is Created or Present | Check the operator pods |
| Failed | A step or bundle unpack failed | Read conditions, fix, then retry |

Plans are not reused. Each new version in the channel gets a new plan with a random name like `install-q9m4d`, and the Subscription's `status.installPlanRef` always points to the latest one.

---

## 3. Finding and Reading a Plan

The short name `ip` works too, but spelling it out makes scripts easier to read. On an OpenShift 4.20 cluster the output looks like this; your names and versions will differ:

```bash
oc get installplans -n openshift-operators
```

```plaintext
NAME            CSV                                       APPROVAL   APPROVED
install-7xk2p   openshift-pipelines-operator-rh.v1.20.2   Manual     true
install-q9m4d   openshift-pipelines-operator-rh.v1.20.3   Manual     false
```

The first row is the original install, already approved. The second is a pending patch upgrade. To be sure you are looking at the right one, start from the Subscription and follow its reference:

```bash
oc get subscription openshift-pipelines-operator-rh -n openshift-operators \
  -o jsonpath='{.status.state}{"  "}{.status.installPlanRef.name}{"\n"}'
oc get installplan install-q9m4d -n openshift-operators \
  -o jsonpath='{.status.phase}{"\n"}{.spec.clusterServiceVersionNames}{"\n"}'
```

*From the Subscription to its newest plan, then the plan's phase and the CSVs it contains.*

```plaintext
UpgradePending  install-q9m4d
RequiresApproval
["openshift-pipelines-operator-rh.v1.20.3"]
```

Before approving anything on prod, read the steps. This shows exactly which objects will be created or updated:

```bash
oc get installplan install-q9m4d -n openshift-operators \
  -o jsonpath='{range .status.plan[*]}{.resource.kind}{"  "}{.resource.name}{"  "}{.status}{"\n"}{end}' | head -6
```

```plaintext
CustomResourceDefinition  tektonconfigs.operator.tekton.dev  Unknown
CustomResourceDefinition  tektoninstallersets.operator.tekton.dev  Unknown
ClusterServiceVersion  openshift-pipelines-operator-rh.v1.20.3  Unknown
ServiceAccount  openshift-pipelines-operator  Unknown
ClusterRole  openshift-pipelines-operator-rh.v1.20.3-6dc8f9b7c4  Unknown
ClusterRoleBinding  openshift-pipelines-operator-rh.v1.20.3-6dc8f9b7c4  Unknown
```

Step status `Unknown` is normal before approval. After the plan runs, steps read `Created` or `Present`. CRD steps matter most, because a new CRD version can change the shape of custom resources your teams already use, so check the operator's release notes for those.

---

## 4. Approving a Plan

In the console you click *Approve* on the operator's Subscription tab. On the command line it is one patch:

```bash
oc patch installplan install-q9m4d -n openshift-operators \
  --type merge -p '{"spec":{"approved":true}}'
oc get installplan install-q9m4d -n openshift-operators -w
```

*Approve the plan, then watch it. Press Ctrl+C once the CSV reports Succeeded.*

```plaintext
installplan.operators.coreos.com/install-q9m4d patched
NAME            CSV                                       APPROVAL   APPROVED
install-q9m4d   openshift-pipelines-operator-rh.v1.20.3   Manual     true
```

Then confirm the operator itself is healthy with `oc get csv -n openshift-operators`, which should show the new version with phase `Succeeded`.

> **Note**
> 
> With Manual approval, OLM upgrades one step of the channel's upgrade graph at a time. If your operator is three versions behind and the bundles do not skip versions, you approve three plans in a row. Automatic approval walks the same path without asking.

Teams that manage operators with GitOps cannot commit a plan name that does not exist yet. A common pattern is a small Job or script that approves only the plan whose `clusterServiceVersionNames` matches the version recorded in Git.

---

## 5. One Plan, Many Operators

This is the part that surprised Tejas. OLM resolves **all Subscriptions in a namespace together**, because operators in one namespace can depend on each other. So one InstallPlan can carry updates for more than one operator.

![Namespace coupling. Inside a dashed box for one namespace are two Subscriptions side by side: Pipelines with approval Manual and GitOps with approval Automatic. Both point to the resolver, which works on the whole namespace at once. The resolver creates one yellow InstallPlan with two CSVs inside. That leads to a black node: Manual wins, both updates wait.](../images/openshift-installplans/1796023971039-168626466.png)

*In one namespace, a Manual Subscription can hold back updates for its neighbours.*

Here is the plan Tejas found in `openshift-operators`. The CSV column shows only the first name, so the second command prints the full list:

```bash
oc get installplans -n openshift-operators
oc get installplan install-r5t8w -n openshift-operators -o jsonpath='{.spec.clusterServiceVersionNames}{"\n"}'
```

```plaintext
NAME            CSV                                       APPROVAL   APPROVED
install-r5t8w   openshift-pipelines-operator-rh.v1.20.3   Manual     false

["openshift-pipelines-operator-rh.v1.20.3","openshift-gitops-operator.v1.18.2"]
```

- **What it means:** approving this plan upgrades both Pipelines and GitOps. You cannot approve half of it.
- **Why it happens:** most Red Hat operators install into the shared `openshift-operators` namespace, so their Subscriptions are resolved as one group.
- **What you can do:** test the combined update on staging, or install operators that support it into their own namespaces, so their approvals stay separate.

> 💡 **Read the CSV list, not the tile**
> 
> Before you approve, always print spec.clusterServiceVersionNames. The console tile you clicked shows one operator, but the plan may change three.

---

## 6. When a Plan Fails

A failed plan stops the upgrade, and the Subscription state shows `UpgradeFailed`. Describe the plan to see why. This failure is common on clusters with slow registry access, where the job that unpacks the operator bundle runs out of time:

```bash
oc describe installplan install-h2k7n -n openshift-logging
```

```plaintext
Conditions:
  Last Transition Time:  2026-11-21T09:02:17Z
  Message:               bundle unpacking failed. Reason: DeadlineExceeded, and Message: Job was active longer than specified deadline
  Reason:                InstallCheckFailed
  Status:                False
  Type:                  Installed
Phase:                   Failed
```

1. Fix the cause first, for example registry access or a mirror entry for the bundle image.
2. Delete the failed plan with `oc delete installplan install-h2k7n -n openshift-logging`.
3. OLM sees the Subscription's plan is missing and resolves again, creating a fresh plan.
4. Approve the new plan if the Subscription is Manual, and watch the CSV reach `Succeeded`.

If a bundle unpack job keeps failing, Red Hat's guidance is to also remove the leftover unpack Job and ConfigMap for that bundle in `openshift-marketplace` before retrying. Do not delete CRDs to unstick an upgrade; that deletes every custom resource of that type.

---

## 7. Tejas's Backlog, Cleared Properly

With the audit 10 days away, Tejas worked through the backlog in order:

1. **List:** a short script printed every unapproved plan in the cluster with its age and CSV list.
2. **Prioritise:** the plan with the CVE fix went first, tested on staging the same afternoon.
3. **Read:** for each plan, the CSV list and CRD steps were checked against the release notes.
4. **Approve in order:** staging on day one, prod two days later after the smoke tests passed.
5. **Make it routine:** the script now runs every Monday and posts to the team channel.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get installplans -A \
  -o jsonpath='{range .items[?(@.spec.approved==false)]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.metadata.creationTimestamp}{"\t"}{.spec.clusterServiceVersionNames}{"\n"}{end}' |
  while IFS=$'\t' read -r ns name created csvs; do
    echo "PENDING  $ns/$name since $created  $csvs"
  done
```

*pending-plans.sh: every plan waiting for approval, with its namespace, age and operator versions.*

```plaintext
PENDING  openshift-operators/install-r5t8w since 2026-11-03T04:10:22Z  ["openshift-pipelines-operator-rh.v1.20.3","openshift-gitops-operator.v1.18.2"]
PENDING  openshift-logging/install-h2k7n since 2026-11-10T22:41:05Z  ["cluster-logging.v6.3.2"]
```

All 11 updates were through in six working days, and the auditor got a clean record: each upgrade had a plan, a reviewer and a date. Since then no plan has waited longer than a week.

---

## 8. Common Myths

**✅ Pros**

- Reality: Manual approval delays upgrades; someone still has to review and approve them regularly.
- Reality: one plan can upgrade several operators in the same namespace.
- Reality: OLM creates plans; you approve them, read them and delete failed ones.
- Reality: Manual approval steps through each version in the upgrade graph.

**❌ Cons**

- Myth: Manual approval means you never need to think about upgrades.
- Myth: approving a plan only touches the operator you clicked.
- Myth: you write InstallPlans yourself to install operators.
- Myth: approving once jumps straight to the newest version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never looking at pending plans | Security fixes wait for months | Review pending plans every week |
| Approving from the tile only | A second operator upgrades by surprise | Print clusterServiceVersionNames first |
| Approving prod before staging | Prod becomes the test environment | Same plan on staging first |
| Deleting CRDs to fix a stuck plan | Every custom resource of that type is lost | Read conditions and delete only the failed plan |
| Editing a plan's steps by hand | OLM state no longer matches reality | Fix the cause and let OLM build a new plan |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an InstallPlan? | OLM object listing CSVs, CRDs and RBAC to create; runs when spec.approved is true |
| How do you approve a Manual upgrade from the CLI? | Find it from status.installPlanRef, read it, oc patch spec.approved true |
| What phases can a plan be in? | Planning, RequiresApproval, Installing, Complete, Failed |
| Why did approving one operator upgrade another? | OLM resolves a namespace as a whole, so one plan held two CSVs |
| A plan failed. What next? | Describe it, fix the cause, delete the plan, approve the new one |

#### A weak answer and a strong one

> An InstallPlan is what OLM uses to install an operator. You approve it in the console.

> An InstallPlan is the to do list OLM builds from Subscriptions: the CSVs, CRDs and RBAC it will create. With Manual approval it waits in RequiresApproval until spec.approved is true. Before approving I print clusterServiceVersionNames, because OLM resolves a whole namespace together and one plan can upgrade two operators. We clear pending plans weekly, staging first, so Manual approval never turns into months of missed security fixes.

The strong answer explains the mechanism, names the field that matters and shows a habit that protects real clusters.

---

## 11. Try This Today

This takes about 30 minutes on a free setup.

- **Get a cluster:** OpenShift Local with a free Red Hat developer account, or kind with `operator-sdk olm install`.
- **Install with Manual approval:** create a Subscription with `installPlanApproval: Manual` for a small operator.
- **Read the plan:** run `oc get installplans`, then print its phase, CSV list and steps with the jsonpath commands above.
- **Approve and watch:** patch `spec.approved` to true and watch the steps change from Unknown to Created.
- **Add a neighbour:** subscribe a second operator in the same namespace and see whether the next plan lists both CSVs.

---

## 12. Key Takeaways

- An InstallPlan lists every object OLM will create for an install or upgrade, and runs only when approved is true.
- Follow status.installPlanRef from the Subscription to find the newest plan.
- Phases tell you where you are: Planning, RequiresApproval, Installing, Complete or Failed.
- OLM resolves a namespace as a whole, so always read clusterServiceVersionNames before approving.
- Manual approval needs a weekly review habit, or security fixes pile up unseen.
- Next up is **ClusterServiceVersions**, which explains the object every plan installs and how its phase tells you whether an operator is healthy.
