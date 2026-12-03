# Operator upgrades

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-upgrades

Vihaan ran the OpenShift platform for an online ethnic wear store in Jaipur. On the first evening of the Diwali sale, traffic was eight times a normal day and the checkout service was writing about 900 orders a minute to PostgreSQL clusters managed by a database Operator. At 8:40 PM the checkout error rate jumped from 0.1% to 23%.

Nobody had deployed anything. It took Vihaan ten minutes to spot that the Operator itself had changed version. Its Subscription was set to `Automatic`, a new release had landed in the catalog that afternoon, and OLM had upgraded it from 2.3.0 to 2.4.0 on its own. The new version rolled all 18 database pods one by one to pick up a new sidecar image. Each failover dropped connections, and the store lost about ₹14 lakh of orders in 12 minutes.

The upgrade itself was fine. The timing was the problem, and the timing was a setting. This topic shows how Operator upgrades work on OpenShift and how to make them happen when you choose.

![Map of this topic. A black header node, Operator upgrades, points to six parts. How OLM finds one, catalog, channel and graph. Cluster upgrades, maxOpenShiftVersion. Automatic or Manual, installPlanApproval. Vihaan's sale night, 12 minutes of errors. Approving step by step, InstallPlan and CSV. And interview questions, what they ask.](../images/openshift-operator-upgrades/1796024098630-680345128.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Operator Upgrade Is

> 💡 **In one line**
> 
> An Operator upgrade is OLM replacing the installed ClusterServiceVersion of an Operator with a newer one from the same catalog channel, updating its CRDs, RBAC and Deployment along the way, either automatically or after a human approves the InstallPlan.

You met the pieces earlier in this module. A **Subscription** says which package and channel you follow. A **CatalogSource** lists the versions that exist. An **InstallPlan** lists the exact objects OLM will create or change. A **ClusterServiceVersion (CSV)** describes one version of the Operator. An upgrade ties them together: a new CSV appears in your channel, OLM plans the change, and the new CSV takes over from the old one.

Remember there are two layers. Upgrading the *Operator* changes the controller pod and its CRDs. The controller then decides what to do with the *operands*, the databases or brokers it manages. Many Operators roll their operands after an upgrade, which is exactly what hit Vihaan's checkout.

---

## 2. How OLM Finds an Upgrade

Red Hat and partner catalogs are container images that OpenShift polls on a schedule. When a refreshed index image has a newer version at the head of your channel, OLM works out a path from what you run to that head using the upgrade graph.

![How OLM finds an Operator upgrade, in two rows. Top row from left: the catalog index is refreshed. The channel has a new head, 2.4.0. The upgrade graph, in yellow, says it replaces 2.3.0. Bottom row from left: the Subscription, in yellow, shows UpgradePending. An InstallPlan lists the CSV and CRDs. Finally, in black, the new CSV reaches Succeeded.](../images/openshift-operator-upgrades/1796024099383-764653715.png)

*Catalog, channel and graph decide what is offered. The Subscription and InstallPlan decide when it happens.*

| Term | Where it lives | What it means for upgrades |
|---|---|---|
| Channel | Subscription spec.channel | The stream you follow, such as stable-2.x; upgrades stay inside it |
| replaces | Catalog entry or CSV | This version directly upgrades that one |
| skips | Catalog entry or CSV | Versions that can be jumped over, often broken ones |
| skipRange | CSV annotation olm.skipRange | Any version in a range like >=2.0.0 <2.4.0 can jump straight here |
| installedCSV | Subscription status | What runs right now |
| currentCSV | Subscription status | What OLM wants to move to next |

```bash
oc get sub pgdb-operator -n pgdb -o jsonpath='{.status.state} {.status.installedCSV} {.status.currentCSV}{"\n"}'
oc get packagemanifest pgdb-operator -n openshift-marketplace -o jsonpath='{range .status.channels[*]}{.name} {.currentCSV}{"\n"}{end}'
```

*First the Subscription's view of the upgrade, then every channel the package offers with its latest CSV.*

On Vihaan's cluster the morning after the sale, with Manual approval already set, the output looked like this; the package and versions here are examples.

```plaintext
UpgradePending pgdb-operator.v2.4.0 pgdb-operator.v2.4.1
stable-2.x pgdb-operator.v2.4.1
stable-3.x pgdb-operator.v3.0.2
```

---

## 3. Automatic or Manual Approval

One field decides whether OLM runs an upgrade as soon as it finds one or waits for a person.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: pgdb-operator
  namespace: pgdb
spec:
  name: pgdb-operator
  channel: stable-2.x
  source: certified-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*The Subscription after Vihaan's change. installPlanApproval Manual makes every upgrade wait for approval.*

|  | Automatic | Manual |
|---|---|---|
| When upgrades run | As soon as the catalog offers one | Only after someone approves the InstallPlan |
| Good for | Dev and test clusters, low risk Operators | Production, Operators that manage data |
| Risk | Surprise upgrades at peak traffic | Falling behind on security fixes |
| Work needed | None until something breaks | A routine to review and approve |

> **Note**
> 
> OLM resolves all Subscriptions in a namespace together, so one InstallPlan can carry upgrades for more than one Operator in that namespace. Red Hat advises using the same approval strategy for every Operator in a namespace, otherwise a Manual one can hold back an Automatic one.

---

## 4. Approving an Upgrade Step by Step

With Manual approval, a new version shows up as an InstallPlan with `approved: false`. Nothing changes until you flip it.

```bash
oc get installplan -n pgdb
```

```plaintext
NAME            CSV                    APPROVAL   APPROVED
install-4kd9s   pgdb-operator.v2.4.0   Automatic  true
install-8fq2d   pgdb-operator.v2.4.1   Manual     false
```

Before approving, see exactly what the plan will touch. The step list names every CRD, role and Deployment OLM will create or update.

```bash
oc get installplan install-8fq2d -n pgdb -o jsonpath='{range .status.plan[*]}{.resource.kind}{"\t"}{.resource.name}{"\n"}{end}'
```

```plaintext
ClusterServiceVersion	pgdb-operator.v2.4.1
CustomResourceDefinition	backups.pgdb.example.com
CustomResourceDefinition	pgclusters.pgdb.example.com
ServiceAccount	pgdb-operator-controller
ClusterRole	pgdb-operator.v2.4.1-6c9b7d5f4
ClusterRoleBinding	pgdb-operator.v2.4.1-6c9b7d5f4
```

When the maintenance window opens, approve and watch the CSVs change phase.

```bash
oc patch installplan install-8fq2d -n pgdb --type merge -p '{"spec":{"approved":true}}'
oc get csv -n pgdb -w
```

```plaintext
installplan.operators.coreos.com/install-8fq2d patched
NAME                   DISPLAY         VERSION   REPLACES               PHASE
pgdb-operator.v2.4.0   PGDB Operator   2.4.0     pgdb-operator.v2.3.0   Succeeded
pgdb-operator.v2.4.1   PGDB Operator   2.4.1     pgdb-operator.v2.4.0   Pending
pgdb-operator.v2.4.1   PGDB Operator   2.4.1     pgdb-operator.v2.4.0   InstallReady
pgdb-operator.v2.4.1   PGDB Operator   2.4.1     pgdb-operator.v2.4.0   Installing
pgdb-operator.v2.4.0   PGDB Operator   2.4.0     pgdb-operator.v2.3.0   Replacing
pgdb-operator.v2.4.1   PGDB Operator   2.4.1     pgdb-operator.v2.4.0   Succeeded
pgdb-operator.v2.4.0   PGDB Operator   2.4.0     pgdb-operator.v2.3.0   Deleting
```

`Succeeded` on the new CSV only means the Operator pod is healthy. Now check the operands: the custom resources it manages should report Ready again and their pods should be stable. A small script helps platform teams see every waiting upgrade across the cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get installplan -A \
  -o jsonpath='{range .items[?(@.spec.approved==false)]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.clusterServiceVersionNames[0]}{"\n"}{end}'
```

*List every InstallPlan in the cluster that is still waiting for approval.*

```plaintext
pgdb	install-8fq2d	pgdb-operator.v2.4.1
orders-mq	install-x2m7q	mq-operator.v1.9.3
```

![Approval flow for one Operator upgrade. At the top, in black, an InstallPlan is created for pgdb-operator.v2.4.0. On the left, in grey, Automatic approval runs at once, at any hour. On the right, in yellow, Manual approval waits with approved false. From Manual, the next step is to test on staging and read the release notes. Then, in yellow, approve in the window with oc patch installplan. Finally, in black, the CSV reaches Succeeded and the operands are checked.](../images/openshift-operator-upgrades/1796024100009-625273442.png)

*Manual approval turns an upgrade from an event that happens to you into a change you schedule.*

---

## 5. Switching Channels and Major Versions

Upgrades never leave your channel on their own. Moving from `stable-2.x` to `stable-3.x` is a deliberate change to the Subscription, usually a major version with its own migration notes.

```bash
oc patch sub pgdb-operator -n pgdb --type merge -p '{"spec":{"channel":"stable-3.x"}}'
```

```plaintext
subscription.operators.coreos.com/pgdb-operator patched
```

- **Read the notes first:** major versions may drop an old CRD version. OLM refuses an upgrade whose new CRD would make existing custom resources invalid, and the InstallPlan shows the reason.
- **No rollback button:** OLM does not support downgrading an Operator. Going back means uninstalling and reinstalling an older version by hand, which is risky for Operators that own data, so test on staging first.
- **OLM v1:** newer OpenShift releases also offer OLM v1, where a ClusterExtension pins a version or a range such as `2.4.x` instead of using InstallPlans. The same idea applies: you decide how far upgrades may go.

---

## 6. Operators and Cluster Upgrades

Operator upgrades and OpenShift upgrades are linked. An Operator can declare the newest OpenShift minor version it supports with the `olm.maxOpenShiftVersion` property. If an installed CSV says 4.16, OLM marks itself not upgradeable, and the cluster will not move to 4.17 until you upgrade or remove that Operator.

```bash
oc get clusteroperator operator-lifecycle-manager -o jsonpath='{.status.conditions[?(@.type=="Upgradeable")].status}{"\n"}{.status.conditions[?(@.type=="Upgradeable")].message}{"\n"}'
```

On a 4.16 cluster with an old CSV installed, the output looks roughly like this; the exact wording can differ between releases.

```plaintext
False
ClusterServiceVersions blocking minor version upgrades: pgdb/pgdb-operator.v2.1.0 is incompatible with OpenShift minor versions greater than 4.16
```

Also note that after a cluster upgrade the Red Hat catalogs move to the index for the new OpenShift version, so new Operator versions often appear right after a cluster upgrade. Plan both together: upgrade Operators to versions that support the target release, upgrade the cluster, then review the next batch of InstallPlans.

---

## 7. Vihaan's Upgrades, Done Properly

After the sale, Vihaan wrote an upgrade routine that the team still follows.

1. **Set Manual in production:** every Subscription that manages data or traffic uses `installPlanApproval: Manual`, keeping one strategy per namespace.
2. **Keep staging on Automatic:** the staging cluster follows the same channels and upgrades first, so problems show up there.
3. **Review weekly:** the pending InstallPlan script runs every Monday and posts the list to the team channel.
4. **Read the plan:** check the release notes and the InstallPlan steps for CRD changes before approving.
5. **Approve in a window:** Tuesday at 6 AM, when checkout traffic is lowest, with a freeze during sale weeks.
6. **Verify operands:** confirm the new CSV is Succeeded and every PgCluster reports Ready before closing the change.

The next upgrade, 2.4.0 to 2.4.1, ran at 6:05 AM on a Tuesday. The database pods rolled in 9 minutes while about 40 orders a minute were coming in, and the error rate never went above 0.3%.

> 💡 **What changed**
> 
> Same Operator, same catalog, same rolling restart. The only difference was that a person chose the moment, after staging had already proved the version safe.

---

## 8. Common Myths

**✅ Pros**

- Reality: Automatic approval is convenient for dev clusters, but in production it means upgrades at any hour.
- Reality: upgrades follow the channel graph; changing major versions needs a channel change from you.
- Reality: OLM has no built in rollback, so testing before approval is the real safety net.
- Reality: an Operator upgrade can restart the workloads it manages, so treat it like an app change.

**❌ Cons**

- Myth: Automatic approval is always best because you get fixes sooner.
- Myth: OLM will jump to the newest major version as soon as it is released.
- Myth: if an upgrade goes wrong, OLM can roll back to the previous CSV.
- Myth: upgrading an Operator only touches the Operator pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Automatic approval on data Operators in prod | Operands restart at peak hours | Use Manual and approve in a window |
| Mixing approval strategies in one namespace | One Operator's upgrade waits on another's plan | Keep one strategy per namespace |
| Ignoring pending InstallPlans for months | Missed security fixes and a long jump later | Review pending plans on a schedule |
| Approving without reading the plan | Surprise CRD changes break custom resources | Check release notes and InstallPlan steps |
| Upgrading the cluster first | Upgradeable False blocks the cluster, or an Operator breaks | Upgrade Operators to versions that support the target |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you have run OpenShift in production or only installed things on it.

| Question | What a strong answer includes |
|---|---|
| How does OLM upgrade an Operator? | Catalog refresh, channel head, upgrade graph, InstallPlan, CSV replacement |
| Automatic or Manual approval? | Manual in production with windows, Automatic on staging to catch issues early |
| How do you approve an upgrade? | Find the InstallPlan, review its steps, patch spec.approved to true |
| Can you roll back an Operator? | No built in downgrade in OLM; test first, reinstall older versions only as a last resort |
| Why is my cluster upgrade blocked? | An installed CSV with olm.maxOpenShiftVersion below the target version |

#### A weak answer and a strong one

> OLM upgrades Operators automatically when a new version comes out, so you do not need to do anything.

> OLM watches the catalog, and when the head of my channel moves it builds an InstallPlan from the upgrade graph. In production I set installPlanApproval to Manual, test the version on staging first, read the plan's CRD changes and approve it in a low traffic window, then check the operands. We moved to this after an automatic database Operator upgrade restarted 18 pods during a sale.

The strong answer explains the mechanism, gives a clear policy and ends with the incident that taught it, which is what interviewers remember.

---

## 11. Try This Today

Use OpenShift Local on your laptop, which is free with a Red Hat developer account and gives you cluster admin rights.

- **Install with Manual:** install any small community Operator from OperatorHub in the web console and choose Manual approval on the install page.
- **Find the plan:** run `oc get sub,installplan,csv -n NAMESPACE` and note the APPROVED column.
- **Read the steps:** use the jsonpath command from section 4 to list what the InstallPlan will create.
- **Approve it:** patch `spec.approved` to true and watch the CSV phases with `oc get csv -w`.
- **Explore channels:** run `oc get packagemanifest NAME -n openshift-marketplace -o yaml` and find the channels and their current CSVs.

---

## 12. Key Takeaways

- An Operator upgrade replaces the installed CSV with a newer one from the same channel, following the upgrade graph.
- installPlanApproval decides whether that happens at once or after a human approves the InstallPlan.
- Use Manual in production, Automatic on staging, and one strategy per namespace.
- Read the InstallPlan and release notes, approve in a window, then check the operands, since OLM has no rollback.
- olm.maxOpenShiftVersion can block cluster upgrades, so plan Operator and cluster upgrades together.
- Next up is **Operator troubleshooting**, which shows how to debug stuck InstallPlans, failed CSVs and Operators that stop reconciling.
