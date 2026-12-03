# Hub cluster

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-hub-cluster

Samar was the only platform engineer at a logistics company in Pune, and the company ran eleven OpenShift clusters. Three sat on AWS in the Mumbai region, four ran in the Pune data centre, and four single node clusters lived in warehouses in Nagpur, Nashik, Surat and Indore. Every Monday Samar opened eleven kubeconfig files one after another and checked versions, node health and certificate dates. It took about three hours and still missed things.

In March the ingress certificate on the Nagpur warehouse cluster expired on a Saturday night. Handheld scanners could not reach the sorting service, and for two hours about 40,000 parcels were stuck at the dock. Nobody noticed until a shift manager called. The fix took ten minutes. Finding the problem took two hours, because nobody had one place to look at all eleven clusters together.

Samar's manager asked a fair question: how do the big teams manage fifty or five hundred clusters? The answer is a **hub cluster**, and this topic shows how Samar built one.

![Map of this topic. At the top is a black header node, Hub cluster, pointing to six parts. What a hub is, one control point for many clusters. The MultiClusterHub CR, one object that brings up the whole stack. The pull model, where clusters call the hub. Backing up the hub with OADP and a BackupSchedule. Installing ACM with an operator and a subscription. And interview questions, what they really ask.](../images/openshift-hub-cluster/1796029345598-533040478.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Hub Cluster Is

> 💡 **In one line**
> 
> A hub cluster is the OpenShift cluster where Red Hat Advanced Cluster Management (ACM) runs its control plane, so that you can register, watch, configure and deploy to many other clusters from one console and one API.

ACM uses a simple split. The **hub** holds the brains: the console, the cluster registry, policy controllers, application controllers and search. Every other cluster becomes a **managed cluster** and runs a small agent called the **klusterlet**. The hub never runs your business workloads in a good design. Its job is to manage the fleet.

The hub itself must be an OpenShift cluster, because the ACM operator ships through OperatorHub on OpenShift. The clusters it manages can be OpenShift, ROSA, ARO, or other Kubernetes such as EKS, AKS and GKE, within the support matrix for your ACM version.

---

## 2. What Runs on the Hub

Installing ACM puts several groups of components on the hub. Knowing where each one lives makes troubleshooting much faster.

| Namespace on the hub | What runs there | Why you care |
|---|---|---|
| open-cluster-management | ACM operator, console plugin, search, policy propagator, application controllers | Most ACM pods and the MultiClusterHub object live here |
| multicluster-engine | MultiCluster Engine operator, cluster lifecycle (Hive, hosted control planes) | Creating and importing clusters depends on it |
| open-cluster-management-hub | Registration controller, placement controller, work and registration webhooks | If clusters cannot join, look here first |
| One namespace per managed cluster | ManagedCluster resources, ManifestWork, addon configs, replicated policies | The hub talks to each cluster through its namespace |
| open-cluster-management-observability | Thanos, Grafana and alerting for the whole fleet (optional) | Only appears if you enable fleet observability |

The **MultiCluster Engine** (MCE) is the lower layer. It provides cluster lifecycle and the registration framework. ACM sits on top and adds governance, application delivery, search and observability. When you install ACM, it installs MCE for you.

---

## 3. The Pull Model: Clusters Call the Hub

A common surprise is the direction of the network traffic. The hub does not log in to each cluster and push changes. Each klusterlet opens an outbound HTTPS connection to the hub API server on port 6443, registers itself, renews a lease to show it is alive, and pulls the work meant for it from its own namespace on the hub.

![Hub architecture. Inside a dashed box at the top are two hub component groups: console and search, giving one view of the fleet, and registration, highlighted in yellow, together with placement, policy and app controllers. The box points down to the hub API server, shown in black, listening on port 6443 with one namespace per cluster. Below it a yellow node says klusterlets dial out, using outbound HTTPS to port 6443. It connects to a dashed box at the bottom holding three klusterlets, one on AWS Mumbai, one in the Pune data centre and one on a warehouse single node cluster.](../images/openshift-hub-cluster/1796029346455-182154444.png)

*Managed clusters connect out to the hub. The hub never needs a route into each cluster.*

This design matters a lot for Samar's warehouses. Those single node clusters sit behind a broadband router with no inbound ports open. Because the klusterlet dials out, the warehouses only need outbound access to the hub API on 6443. Console features that reach into a cluster, such as pod logs, use the cluster proxy addon, which also rides on a connection the managed cluster opens.

> **Note**
> 
> The hub API URL is a long term promise. Every klusterlet stores it. Changing the hub API hostname later means touching every managed cluster, so pick a stable DNS name before you import anything.

---

## 4. Installing ACM on the Hub

Samar built a fresh three node compact OpenShift cluster in the Pune data centre as the hub. You can install ACM from OperatorHub in the console, but a YAML install is repeatable and reviewable. First, check which update channel the catalog offers.

```bash
oc get packagemanifest advanced-cluster-management -n openshift-marketplace -o jsonpath='{.status.defaultChannel}{"\n"}'
```

*Read the default channel from the catalog instead of guessing a version.*

```plaintext
release-2.14
```

Then apply a Namespace, an OperatorGroup and a Subscription. Use the channel the previous command printed.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: open-cluster-management
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: acm-operator-group
  namespace: open-cluster-management
spec:
  targetNamespaces:
    - open-cluster-management
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: advanced-cluster-management
  namespace: open-cluster-management
spec:
  channel: release-2.14
  installPlanApproval: Manual
  name: advanced-cluster-management
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*`installPlanApproval: Manual` means ACM never upgrades on its own. On a hub that controls every cluster, you want upgrades to be a decision.*

With manual approval, the first install also waits for you. Find the pending InstallPlan and approve it, then watch the ClusterServiceVersion (CSV).

```bash
oc get installplan -n open-cluster-management
oc patch installplan install-7xk2p -n open-cluster-management --type merge -p '{"spec":{"approved":true}}'
oc get csv -n open-cluster-management
```

On Samar's hub the output looked like this; your plan name and version will differ.

```plaintext
NAME            CSV                                   APPROVAL   APPROVED
install-7xk2p   advanced-cluster-management.v2.14.1   Manual     false
installplan.operators.coreos.com/install-7xk2p patched
NAME                                  DISPLAY                                      VERSION   REPLACES                              PHASE
advanced-cluster-management.v2.14.1   Advanced Cluster Management for Kubernetes   2.14.1    advanced-cluster-management.v2.14.0   Succeeded
```

---

## 5. The MultiClusterHub Resource

The operator alone does nothing visible. The hub comes alive when you create one custom resource, `MultiClusterHub`. Think of it as the on switch for the whole stack.

```yaml
apiVersion: operator.open-cluster-management.io/v1
kind: MultiClusterHub
metadata:
  name: multiclusterhub
  namespace: open-cluster-management
spec:
  availabilityConfig: High
```

*One object. The operator reads it and installs every hub component.*

- **name and namespace:** keep the standard `multiclusterhub` in `open-cluster-management`. Docs, support and scripts all expect them.
- **availabilityConfig:** `High` is the default and runs hub components with multiple replicas. `Basic` runs single replicas and suits labs and small test hubs only.
- **overrides.components:** turns optional components on or off, for example the cluster backup operator you will see in section 7.

![Install flow in two rows. First row, left to right: the Subscription that you apply, then the ACM operator whose CSV reaches Succeeded, then the MultiClusterHub that you create, highlighted in yellow. An arrow goes down to the second row: MCE, the MultiCluster Engine installed for you, then hub pods reaching status Running, highlighted in yellow, then local-cluster, shown in black, where the hub manages itself.](../images/openshift-hub-cluster/1796029347121-446531633.png)

*You create two things, the Subscription and the MultiClusterHub. The operator does the rest.*

Installation usually takes 10 to 20 minutes. Check progress with the short name `mch`.

```bash
oc get mch -n open-cluster-management
oc get multiclusterengine
oc get managedclusters
```

```plaintext
NAME              STATUS    AGE   CURRENTVERSION   DESIREDVERSION
multiclusterhub   Running   14m   2.14.1           2.14.1
NAME                 STATUS      AGE   CURRENTVERSION   DESIREDVERSION
multiclusterengine   Available   15m   2.9.1            2.9.1
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                       JOINED   AVAILABLE   AGE
local-cluster   true           https://api.hub.pune.example.in:6443       True     True        12m
```

Notice `local-cluster`. By default the hub imports itself as a managed cluster, so policies and search cover the hub too. If the status stays at `Installing` for more than half an hour, run `oc describe mch multiclusterhub -n open-cluster-management` and read the component conditions, then check pods with `oc get pods -n open-cluster-management | grep -v Running`.

---

## 6. Designing the Hub: Dedicated or Shared

Before installing, Samar had to decide where the hub should live. This is the most important design choice for a hub.

| Question | Dedicated hub cluster | Hub on a production cluster |
|---|---|---|
| Blast radius | An app outage cannot take down fleet management | A bad deployment or upgrade can hit both |
| Upgrades | Upgrade ACM and OpenShift on their own schedule | Every OpenShift upgrade also risks the hub |
| Capacity | Sized only for ACM, search and observability | ACM competes with business pods for CPU and memory |
| Cost | Extra nodes and subscriptions | Cheaper at the start |
| Good fit | Production fleets, regulated teams, more than a handful of clusters | Labs, demos and very small setups |

Samar chose a dedicated compact cluster: three nodes acting as both control plane and workers. Red Hat publishes sizing tables for hubs based on the number of managed clusters and whether observability is on. For eleven clusters the compact size was plenty, and adding workers later is simple.

> 💡 **Why the hub is special**
> 
> Every other cluster is replaceable. The hub holds the list of clusters, their import credentials, every policy and every application placement. Losing it does not stop running apps, but it does stop you from changing or seeing the fleet. Treat the hub like a production database: small, stable, backed up and upgraded with care.

---

## 7. Backing Up the Hub

If the hub dies, the managed clusters keep running their workloads, but you lose central control. ACM includes a cluster backup operator built on OADP, the OpenShift API for Data Protection. Enable it in the MultiClusterHub spec.

```yaml
apiVersion: operator.open-cluster-management.io/v1
kind: MultiClusterHub
metadata:
  name: multiclusterhub
  namespace: open-cluster-management
spec:
  availabilityConfig: High
  overrides:
    components:
      - name: cluster-backup
        enabled: true
```

Once OADP is configured with an object storage location, a `BackupSchedule` takes regular backups of hub resources such as managed cluster definitions, policies, applications and credentials.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: BackupSchedule
metadata:
  name: schedule-acm
  namespace: open-cluster-management-backup
spec:
  veleroSchedule: "0 */2 * * *"
  veleroTtl: 120h
```

*A backup every two hours, kept for five days.*

The usual disaster recovery pattern is active and passive. A second hub stays installed but idle. During a failover, you restore the latest backups onto it with a `Restore` resource, and the managed clusters move to the new hub. Practise this at least once before you need it.

---

## 8. Samar's Hub, Built Properly

Here is the order Samar followed over two days.

1. **Pick the hub DNS name:** `api.hub.pune.example.in`, reachable over 6443 from every site.
2. **Build a dedicated compact cluster** in the Pune data centre with no business workloads on it.
3. **Install the ACM operator** with a Subscription and manual approval, then approve the first InstallPlan.
4. **Create the MultiClusterHub** with `availabilityConfig: High` and wait for `Running`.
5. **Confirm local-cluster** shows JOINED and AVAILABLE as True.
6. **Turn on cluster backup**, configure OADP with an S3 bucket in Mumbai, and create a BackupSchedule.
7. **Open outbound 6443** from the warehouse routers to the hub, ready for importing managed clusters.

Three weeks later all eleven clusters showed up in one list. A simple certificate policy flagged that the Indore warehouse certificate would expire in 19 days, and Samar renewed it on a Tuesday afternoon. The Monday ritual dropped from three hours to a ten minute look at the fleet view.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: managed clusters keep running their apps if the hub goes down; only central management pauses.
- Reality: the hub never needs inbound access to managed clusters, because klusterlets dial out.
- Reality: the hub can manage EKS, AKS and GKE too, as long as the hub itself is OpenShift.
- Reality: one hub can manage hundreds of clusters when it is sized from Red Hat's tables.

**❌ Cons**

- Myth: if the hub fails, every managed cluster stops serving traffic.
- Myth: the hub needs firewall rules into every data centre and branch.
- Myth: ACM only manages OpenShift clusters.
- Myth: you need one hub per region from day one.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running business apps on the hub | An app incident or noisy pod slows fleet management | Keep the hub dedicated to ACM |
| Automatic operator upgrades on the hub | ACM jumps versions in the middle of a busy week | Use installPlanApproval: Manual and plan upgrades |
| Using a temporary hub API hostname | Every klusterlet must be reconfigured later | Choose a stable DNS name before importing |
| No hub backup | A lost hub means rebuilding every import and policy | Enable cluster-backup and a BackupSchedule |
| Choosing Basic availability in production | One pod restart takes the console or registration down | Use availabilityConfig: High |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a hub cluster in ACM? | The OpenShift cluster running the ACM control plane; manages many clusters through klusterlets |
| Which way does traffic flow between hub and managed clusters? | Klusterlets dial out to the hub API on 6443; pull model, works through firewalls |
| Which resource turns on the hub? | MultiClusterHub in open-cluster-management, with availabilityConfig High or Basic |
| What is local-cluster? | The hub importing itself as a managed cluster so policies and search cover it |
| What happens if the hub goes down? | Workloads keep running; management stops; restore from OADP backups to a passive hub |

#### A weak answer and a strong one

> The hub cluster is the main cluster in ACM where you manage the other clusters from.

> The hub is a dedicated OpenShift cluster running ACM. I install the operator with manual approval and create a MultiClusterHub with High availability, which also brings in the MultiCluster Engine. Each managed cluster runs a klusterlet that dials out to the hub API, so remote sites only need outbound 6443. In my last role we backed up the hub every two hours with the cluster backup operator and kept a passive hub ready to restore.

The strong answer covers the install object, the network direction and recovery, which is where interviewers dig deeper.

---

## 11. Try This Today

You can practise without paying for a fleet.

- **Get a lab cluster:** the Developer Sandbox does not let you install cluster operators, so use OpenShift Local (CRC), which is free with a Red Hat developer account. ACM needs far more than the default memory, so give the VM room first with `crc config set memory 32768` and `crc config set cpus 10` on a machine that can spare it.
- **Install:** apply the Namespace, OperatorGroup and Subscription from section 4, approve the InstallPlan, then create a MultiClusterHub with `availabilityConfig: Basic` for the lab.
- **Verify:** run `oc get mch -n open-cluster-management` and `oc get managedclusters` until local-cluster shows True and True.
- **Explore:** list the pods in `open-cluster-management-hub` and write down what each controller does.

---

## 12. Key Takeaways

- A hub cluster is the OpenShift cluster that runs the ACM control plane for a whole fleet.
- You install the ACM operator, then create one MultiClusterHub resource; MCE comes with it.
- Klusterlets on managed clusters dial out to the hub API, so remote sites need no inbound ports.
- Keep the hub dedicated, highly available, upgraded on purpose and backed up with OADP.
- Next up is **Managed clusters**, which shows how to import, label and watch the clusters the hub controls.
