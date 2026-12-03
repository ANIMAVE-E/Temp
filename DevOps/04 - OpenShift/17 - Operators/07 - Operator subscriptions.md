# Operator subscriptions

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-subscriptions

Viraj was an SRE at a payments company in Mumbai with two production OpenShift clusters and about 1,400 merchant API pods. Every operator on those clusters had been installed with the default settings, which meant Automatic updates. One Tuesday at 11:20 AM, right in the busiest hour for UPI collections, the OpenShift GitOps operator upgraded itself. Argo CD components restarted, 38 queued deployments sat waiting for about 25 minutes, and a hotfix for a failing refund job missed its window.

The incident review ended with a simple order: switch production operators to Manual. Viraj did that for the OpenShift Pipelines operator in `openshift-operators` that same day. Four months later, a security scan flagged three operators in that namespace as far behind on fixes. None of them had upgraded since the change. Too automatic had hurt, and now too manual had hurt in a way nobody even noticed. Viraj needed to understand what a Subscription really controls.

![Map of this topic. A black header node, Operator subscriptions, points to six parts: what it is, a standing order and not one install. Channels, which stream you follow. How upgrades travel, from catalog to new CSV. Approval, Automatic or Manual. The shared namespace trap, one Manual holds all. Interview questions, what they really ask.](../images/openshift-operator-subscriptions/1796024110934-392224234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Subscription Really Is

> 💡 **In one line**
> 
> An operator Subscription is a standing order to the Operator Lifecycle Manager: keep this operator package installed from this catalog, follow this channel, and apply new versions either automatically or only after a human approves them.

In the last topic the Subscription looked like a one time install request. It is more than that. OLM keeps watching every Subscription for as long as it exists. Whenever the catalog behind it publishes a newer version in the chosen channel, the Subscription notices and starts an upgrade.

So one object answers four questions for the lifetime of the operator: **which package**, **from which catalog**, **on which channel** and **how upgrades get approved**. Getting the last two right is what separates a calm cluster from a cluster that surprises you at 11 AM.

---

## 2. Channels: Choosing the Stream You Follow

A channel is a named stream of versions inside a package. The operator authors decide which channels exist, and you pick one in the Subscription. The channels below are common patterns; check the actual names with the PackageManifest for each operator.

| Channel style | Example | What you get | Good for |
|---|---|---|---|
| Rolling | latest, stable | Every new release, including new minor versions | Dev and test clusters |
| Versioned | gitops-1.18, pipelines-1.20 | Only patch releases of one minor version | Production, with planned moves |
| Preview | candidate, fast | Early builds before they are widely tested | Labs only |

Viraj's GitOps operator was on `latest`, so a brand new minor version arrived without warning. A versioned channel would have delivered only patch fixes, and the minor jump would have been a planned change.

```bash
oc get packagemanifest openshift-gitops-operator -n openshift-marketplace \
  -o jsonpath='{range .status.channels[*]}{.name}{"  "}{.currentCSV}{"\n"}{end}'
```

*List channels and the newest version in each. Output from an OpenShift 4.20 cluster; your versions will differ.*

```plaintext
gitops-1.17  openshift-gitops-operator.v1.17.4
gitops-1.18  openshift-gitops-operator.v1.18.2
latest  openshift-gitops-operator.v1.18.2
```

---

## 3. How an Upgrade Travels

![Upgrade flow from top to bottom. The catalog gets a new version and the registry poll picks it up. The Subscription sees it and its state becomes UpgradePending, highlighted in yellow. An InstallPlan is created for the next CSV in the update graph. A yellow decision asks the approval strategy. Automatic means the plan is applied at once, at any time of day. Manual means it waits for a human to set approved to true. Both paths end in black: the new CSV replaces the old one and the state becomes AtLatestKnown.](../images/openshift-operator-subscriptions/1796024111730-857461299.png)

*The only difference between Automatic and Manual is who flips the approved switch.*

Inside each channel, versions form an **update graph**. Each CSV declares which older version it `replaces`, and may also declare `skips` or an `olm.skipRange` such as `>=1.17.0 <1.18.2` to let OLM jump over several versions in one step. OLM follows that graph one hop at a time. That is why a cluster that has been on Manual for months may need several InstallPlans approved in a row before it reaches the latest version.

> **Note**
> 
> OLM does not downgrade. Moving a Subscription to an older channel or deleting a newer CSV will not roll the operator back. Treat every operator upgrade as one way and test it on staging first.

---

## 4. Reading Status and Approving Upgrades

Three status fields tell you where a Subscription stands. The output below is from Viraj's staging cluster.

```bash
oc get subscription openshift-gitops-operator -n openshift-gitops-operator \
  -o jsonpath='{.status.state}{"\n"}{.status.installedCSV}{"\n"}{.status.currentCSV}{"\n"}'
```

```plaintext
UpgradePending
openshift-gitops-operator.v1.18.1
openshift-gitops-operator.v1.18.2
```

| Field or state | Meaning |
|---|---|
| installedCSV | The version actually running now |
| currentCSV | The version the Subscription is moving towards |
| AtLatestKnown | Installed version is the newest in the channel |
| UpgradePending | An InstallPlan exists and is waiting, often for approval |
| UpgradeAvailable | A newer version exists and OLM is preparing the plan |

With Manual approval, the waiting InstallPlan shows *APPROVED false*. Read it before approving, because it lists every object it will change.

```bash
oc get installplan -n openshift-gitops-operator
oc patch installplan install-x8h4n -n openshift-gitops-operator \
  --type merge -p '{"spec":{"approved":true}}'
```

*Approve the pending plan. The console's Approve button does exactly the same patch.*

```plaintext
NAME            CSV                                 APPROVAL   APPROVED
install-k2p9d   openshift-gitops-operator.v1.18.1   Manual     true
install-x8h4n   openshift-gitops-operator.v1.18.2   Manual     false
installplan.operators.coreos.com/install-x8h4n patched
```

|  | Automatic | Manual |
|---|---|---|
| Who applies upgrades | OLM, as soon as they appear | OLM, after a human approves |
| Risk | Surprise restarts in business hours | Silent drift if nobody approves |
| Effort | None | Someone must watch and approve |
| Typical use | Dev, test, low risk tools | Production and stateful operators |

---

## 5. Switching Channels and Pinning a Version

To keep production on a known version, combine a versioned channel, Manual approval and `startingCSV`. The `startingCSV` field only matters at first install: it tells OLM which version to start from instead of the newest.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-gitops-operator
  namespace: openshift-gitops-operator
spec:
  channel: gitops-1.18
  name: openshift-gitops-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
  startingCSV: openshift-gitops-operator.v1.18.1
```

*A production Subscription: versioned channel, Manual approval, a pinned starting version.*

Moving to the next minor version later is a one line change. OLM then plans an upgrade along the new channel's graph, which still needs approval.

```bash
oc patch subscription openshift-gitops-operator -n openshift-gitops-operator \
  --type merge -p '{"spec":{"channel":"gitops-1.19"}}'
```

In a GitOps setup, change the channel in Git rather than with `oc patch`, or Argo CD will put the old value back on the next sync.

---

## 6. The Shared Namespace Trap

This is what bit Viraj the second time. OLM resolves upgrades for all Subscriptions in a namespace together, and the resulting InstallPlan can cover several operators. If one Subscription in that namespace is Manual, the plan waits for approval, and the other operators in the same namespace can be held back with it.

![Two rows. The first row shows three Subscriptions in the openshift-operators namespace: Pipelines with Manual approval, highlighted in yellow, Web Terminal with Automatic approval, and DevWorkspace with Automatic approval. They all feed the second row: one resolution for openshift-operators, highlighted in yellow, which leads to the black outcome, the InstallPlan waits and all three upgrades are held.](../images/openshift-operator-subscriptions/1796024112439-178081580.png)

*Approval strategy is effectively shared by every operator in a namespace.*

The fix is to group operators by how you want them upgraded, using the operator's recommended namespace when it has one, and to watch for anything that is not at the latest version. This small script lists every Subscription that is not at `AtLatestKnown`.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get subscriptions -A \
  -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.installPlanApproval}{"\t"}{.status.state}{"\n"}{end}' |
  awk -F'\t' '$4 != "AtLatestKnown" { print }' |
  column -t
```

*pending-operators.sh: run it weekly, or turn the same query into an alert.*

```plaintext
openshift-gitops-operator  openshift-gitops-operator        Manual     UpgradePending
openshift-logging          cluster-logging                  Manual     UpgradePending
openshift-operators        devworkspace-operator            Automatic  UpgradePending
openshift-operators        openshift-pipelines-operator-rh  Manual     UpgradePending
openshift-operators        web-terminal                     Automatic  UpgradePending
```

---

## 7. Viraj's Clusters, Set Up Properly

1. **Inventory:** `pending-operators.sh` found 5 operators behind, 3 of them in `openshift-operators` held by the one Manual Subscription there.
2. **Separate by risk:** GitOps and Logging stayed Manual in their own recommended namespaces. Pipelines, Web Terminal and DevWorkspace in `openshift-operators` all went back to Automatic, so nothing there holds the others.
3. **Versioned channels:** production moved from `latest` to versioned channels such as `gitops-1.18` and `pipelines-1.20`, so Automatic only brings patch releases.
4. **Catch up safely:** pending InstallPlans approved one hop at a time on staging first, then production.
5. **A window:** production approvals happen on Thursdays at 10 PM, after a week on staging.
6. **An alert:** any Subscription in UpgradePending for more than 14 days raises a ticket.

> 💡 **What changed**
> 
> Viraj stopped seeing Automatic and Manual as safe or unsafe. A Subscription is a standing order, and the real choice is who approves upgrades, when, and how anyone notices when they stop. Manual with no process is just drift with extra steps.

Over the next quarter there were no daytime operator restarts on production, and the next security scan found every operator within one patch of the latest in its channel.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Subscription keeps working after install and drives every upgrade.
- Reality: Manual without a review routine leaves security fixes waiting for months.
- Reality: OLM never downgrades; switching to an older channel does not roll back.
- Reality: approval can be held back by other operators in the same namespace.

**❌ Cons**

- Myth: a Subscription is only used once, at install time.
- Myth: Manual approval is always the safe choice for production.
- Myth: changing the channel to an older one rolls the operator back.
- Myth: approval strategy affects only the operator it is set on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| latest channel on production | New minor versions arrive unplanned | Use a versioned channel and move on purpose |
| Manual with nobody watching | Operators drift months behind on fixes | Alert on UpgradePending and set a review window |
| Mixing Manual and Automatic in one namespace | Automatic operators get held back | Group operators by upgrade policy |
| Patching the channel by hand under GitOps | Argo CD reverts it on the next sync | Change the channel in Git |
| Approving plans without reading them | Unexpected CRD or RBAC changes | Read the InstallPlan, test on staging first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does an operator Subscription do after install? | Tracks a channel, creates InstallPlans for new versions, drives upgrades |
| Automatic or Manual approval for production? | Trade offs, Manual with a window and alerting, versioned channels |
| What is the difference between installedCSV and currentCSV? | Running version versus the version being moved to |
| An operator has not upgraded in months. Why? | Pending Manual InstallPlan, shared namespace, unhealthy catalog, wrong channel |
| How do you move to a new minor version? | Change channel in Git, review and approve the InstallPlan, staging first |

#### A weak answer and a strong one

> A Subscription installs the operator. For production we set Manual so nothing changes.

> A Subscription is a standing order: package, catalog, channel and approval strategy. OLM keeps watching it and creates an InstallPlan for each new version in the channel. In production I use versioned channels, Manual approval with a weekly window and an alert on UpgradePending, and I keep Manual operators in their own namespaces because approval is resolved per namespace.

The strong answer shows the candidate knows that Subscriptions keep acting after install and has thought about both failure modes: surprise upgrades and silent drift.

---

## 11. Try This Today

On Red Hat OpenShift Local, which is free with a Red Hat developer account, try both approval modes.

- **Install old on purpose:** subscribe to an operator with Manual approval and a `startingCSV` one version behind the newest in its channel.
- **Watch the state:** run the status command from section 4 and see UpgradePending with installedCSV and currentCSV different.
- **Approve:** read the pending InstallPlan, approve it with `oc patch`, and watch the state move to AtLatestKnown.
- **Check everything:** run `pending-operators.sh` and explain every line it prints.

---

## 12. Key Takeaways

- A Subscription is a standing order that drives upgrades for the whole life of the operator.
- Channels decide which versions reach you; versioned channels suit production.
- Upgrades follow the update graph one hop at a time through InstallPlans.
- Automatic risks surprise restarts; Manual risks silent drift. Pair Manual with a window and an alert.
- Approval is effectively shared across a namespace, so group operators by upgrade policy.
- Next up is **Subscription objects**, which goes field by field through the Subscription spec and status, including config overrides for node placement, resources and environment variables.
