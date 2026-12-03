# Red Hat Advanced Cluster Management

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-red-hat-advanced-cluster-management

Esha was the platform lead at a quick commerce company in Gurugram. In two years the company had grown from one OpenShift cluster to nine: production in Mumbai, disaster recovery in Hyderabad, staging, two development clusters, and four small clusters in dark stores that packed orders for 10 minute delivery. Each cluster had its own console URL, its own kubeconfig and its own little habits.

The pain became clear during a security audit. The auditor asked a simple question: on how many clusters is the `kubeadmin` user still enabled, and which OpenShift version is each one running? Esha and one colleague spent two full days logging in to nine consoles, running the same commands and pasting results into a spreadsheet. They found three clusters with different OAuth settings, two clusters four minor patches behind, and one dark store cluster nobody had logged in to for 70 days.

The auditor's report said the problem was not any single cluster. The problem was that nobody could see all of them at once. That is exactly the gap **Red Hat Advanced Cluster Management**, usually called ACM, was built to close.

![Map of this topic. A black header node reads Red Hat Advanced Cluster Management and points to six parts in a dashed box. Top row: what ACM is, one hub and many clusters, in yellow, and installing the hub with the operator plus one custom resource, in yellow. Middle row: hub and klusterlet, how clusters connect, and Esha's nine clusters, from chaos to one view. Bottom row: the four pillars, lifecycle, policy and apps, and interview questions, what they really ask, in grey.](../images/openshift-red-hat-advanced-cluster-management/1796029490635-793818584.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Red Hat Advanced Cluster Management Is

> 💡 **In one line**
> 
> Red Hat Advanced Cluster Management for Kubernetes is an operator you install on one OpenShift cluster, the hub, so that it can create, import, watch, govern and deploy applications to many other Kubernetes clusters from a single console and API.

Without ACM, every cluster is an island. With ACM, one cluster becomes the **hub**, and every other cluster becomes a **managed cluster** that reports to it. The managed clusters can be OpenShift on AWS, Azure, Google Cloud, bare metal or VMware, and they can also be other Kubernetes services such as Amazon EKS, Azure AKS and Google GKE.

ACM is built on the upstream **Open Cluster Management** project, a CNCF sandbox project. It is included in the OpenShift Platform Plus subscription and can also be bought on its own. The hub itself must be an OpenShift cluster.

> One cluster needs a console. Ten clusters need a control tower.

---

## 2. Why Teams Reach for ACM

Most companies do not plan to run many clusters. It happens: a DR site, a cluster per environment, a cluster per region for data residency, edge clusters, an acquisition that brings its own EKS clusters. Somewhere around five clusters, the manual approach starts to break.

| Without ACM | With ACM |
|---|---|
| One console and kubeconfig per cluster | One console listing every cluster with health and version |
| Security settings checked by hand | Policies applied to many clusters and reported as compliant or not |
| Apps deployed cluster by cluster | Apps placed on clusters by label, through GitOps |
| Metrics stuck inside each cluster | Fleet wide metrics and Grafana dashboards on the hub |
| New clusters built with ad hoc scripts | Clusters created or imported from the hub with the same process |
| Finding a pod means guessing the cluster | Search across all clusters at once |

---

## 3. How the Hub Talks to Managed Clusters

The connection model is the part that interviewers like to probe. ACM uses a **pull model**. A small agent called the **klusterlet** runs on every managed cluster in the `open-cluster-management-agent` namespace. The klusterlet connects out to the hub API server, registers the cluster, sends status and pulls down work the hub has prepared for it.

![Hub and managed clusters. A black hub cluster node at the top holds the console, search, policies and apps. Three managed clusters point up to it: Prod Mumbai, OpenShift with a klusterlet agent; DR Hyderabad, OpenShift with a klusterlet agent; and Dev on EKS, Kubernetes with a klusterlet agent, in yellow to show non OpenShift clusters are supported.](../images/openshift-red-hat-advanced-cluster-management/1796029491388-269910301.png)

*Arrows point to the hub because each klusterlet connects out to the hub, not the other way round.*

- **Hub cluster:** runs the ACM operator, the MultiClusterHub components, the console plugin, search, the policy framework and application controllers.
- **Managed cluster:** any cluster registered to the hub. On the hub each one is a cluster scoped `ManagedCluster` resource with a matching namespace of the same name.
- **klusterlet:** the agent on the managed cluster that registers, renews its certificates and applies work from the hub.
- **Add ons:** extra agents installed on managed clusters for features such as policy, search and observability. They run in `open-cluster-management-agent-addon`.

> **Note**
> 
> Because the klusterlet dials out, the hub does not need inbound access to a managed cluster's API. This is why ACM works well for dark store and factory clusters behind NAT: they only need outbound HTTPS to the hub.

---

## 4. The Four Pillars of ACM

Red Hat describes ACM in terms of a few capability areas. The next topics in this module go deep into each one.

| Pillar | What it does | Key resources |
|---|---|---|
| Cluster lifecycle | Create, import, upgrade and destroy clusters | ManagedCluster, ClusterDeployment, ManagedClusterSet |
| Governance | Apply and audit configuration and security rules | Policy, PolicySet, Placement |
| Application lifecycle | Deploy apps to many clusters, usually with Argo CD | Placement, GitOpsCluster, ApplicationSet |
| Observability | Collect metrics from all clusters into the hub | MultiClusterObservability, Thanos, Grafana |

Two more features sit across all four: **search**, which indexes resources from every managed cluster, and **Placement**, which picks target clusters by labels and other rules. Cluster lifecycle comes from the **multicluster engine for Kubernetes** (MCE) operator, which ACM installs and manages for you.

---

## 5. Installing the Hub

ACM is installed through Operator Lifecycle Manager like any other operator. First check which channel your catalogue offers, because each ACM release supports a specific range of OpenShift versions.

```bash
oc get packagemanifest advanced-cluster-management -n openshift-marketplace \
  -o jsonpath='{.status.defaultChannel}{"\n"}'
```

```plaintext
release-2.15
```

The channel printed on your cluster may be newer. Use it in the Subscription below, together with a namespace and an OperatorGroup.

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
  channel: release-2.15
  name: advanced-cluster-management
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*acm-operator.yaml: Manual approval means operator upgrades wait for a human, which most production hubs prefer.*

Once the operator is running, nothing else happens until you create a `MultiClusterHub`. That single resource tells the operator to deploy every hub component.

```yaml
apiVersion: operator.open-cluster-management.io/v1
kind: MultiClusterHub
metadata:
  name: multiclusterhub
  namespace: open-cluster-management
spec: {}
```

*An empty spec takes the defaults, which is right for a first install.*

```bash
oc apply -f acm-operator.yaml
oc get installplan -n open-cluster-management
oc patch installplan install-x7kqm -n open-cluster-management --type merge -p '{"spec":{"approved":true}}'
oc apply -f multiclusterhub.yaml
oc get mch multiclusterhub -n open-cluster-management -o jsonpath='{.status.phase}{"\n"}'
```

*Approve the install plan, create the hub, then watch its phase. Your install plan name will differ.*

The phase moves from *Installing* to *Running* in roughly 10 to 15 minutes on a healthy hub. At that point the hub has already registered itself:

```bash
oc get managedclusters
```

```plaintext
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                                  JOINED   AVAILABLE   AGE
local-cluster   true           https://api.hub.esha-qc.example.com:6443              True     True        11m
```

![Install flow in two rows. Top row from left to right: install the operator from OperatorHub, then the multicluster engine is installed with it, then the MultiClusterHub custom resource starts every component, in yellow. Bottom row: local-cluster, the hub manages itself, then import clusters to see the fleet in one console, in black.](../images/openshift-red-hat-advanced-cluster-management/1796029492337-800516040.png)

*One operator, one custom resource, and the hub is ready to take clusters.*

---

## 6. Sizing and Protecting the Hub

The hub becomes the most important cluster you own, even though it runs no customer traffic. Treat it that way.

- **Size it for the fleet:** search, observability and policy controllers grow with the number of managed clusters and resources. Red Hat publishes sizing guidance per release; follow it instead of reusing a small dev cluster.
- **Back it up:** ACM includes a cluster backup operator you can enable on the MultiClusterHub. It uses OADP to back up hub resources so a passive hub can take over.
- **Keep it separate:** a dedicated hub is easier to upgrade and secure than a hub that also runs applications.
- **Know the outage impact:** if the hub is down, managed clusters and their workloads keep running. You lose central visibility, policy updates and new placements until it returns.

> 💡 **The control tower analogy**
> 
> Think of the hub as an airport control tower. If the tower goes dark, planes already in the air keep flying, but nobody can see them all or give new instructions. That is why you protect the tower, and why you never make the planes depend on it to stay airborne.

---

## 7. Esha's Fleet, One Month Later

1. **Built a hub:** a three node compact OpenShift cluster in Mumbai, ACM installed with Manual approval.
2. **Imported the fleet:** all nine clusters joined in one afternoon, including the four dark store clusters behind NAT.
3. **Labelled them:** `env=prod`, `env=dev`, `site=darkstore` and `region=west`, so later rules could target groups.
4. **Searched instead of logging in:** one search query showed the OpenShift version and status of every cluster in seconds.
5. **Added governance:** a policy that reports any cluster where the `kubeadmin` secret still exists.
6. **Protected the hub:** enabled the cluster backup operator, writing to an S3 bucket in another region.

When the auditor came back for the follow up review, Esha opened the Governance page and showed nine green clusters. The two day spreadsheet exercise had become a two minute screen share.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: ACM manages EKS, AKS, GKE and other Kubernetes clusters as well as OpenShift.
- Reality: workloads keep running if the hub fails; only central management pauses.
- Reality: ACM pays off from a handful of clusters, especially with audits or edge sites.
- Reality: ACM works with Argo CD and GitOps rather than replacing them.

**❌ Cons**

- Myth: ACM only works with OpenShift clusters.
- Myth: if the hub goes down, every application goes down with it.
- Myth: ACM is only worth it for companies with hundreds of clusters.
- Myth: ACM replaces GitOps tools, so you must drop Argo CD.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running the hub on a tiny cluster | Search and observability pods get OOMKilled | Size the hub from Red Hat's guidance for your fleet |
| No hub backup | Losing the hub means re-importing every cluster | Enable the cluster backup operator with OADP |
| Skipping labels at import | Policies and placements cannot target groups | Agree on env, region and site labels up front |
| Automatic operator upgrades on the hub | An ACM upgrade lands during a busy week | Use Manual approval and a change window |
| Mixing apps onto the hub | Hub upgrades become risky and slow | Keep the hub dedicated to management |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Red Hat ACM? | Hub operator managing many clusters: lifecycle, governance, apps, observability |
| How does a managed cluster connect? | klusterlet pull model, outbound to the hub API, no inbound needed |
| What does MultiClusterHub do? | The CR that tells the operator to deploy all hub components |
| What happens if the hub fails? | Workloads keep running, management pauses, restore from hub backup |
| ACM vs Argo CD? | Argo CD deploys apps; ACM manages clusters and integrates with Argo CD for placement |

#### A weak answer and a strong one

> ACM is a Red Hat tool that shows all clusters in one dashboard.

> ACM is an operator on a hub OpenShift cluster. Each managed cluster runs a klusterlet that connects out to the hub, so edge clusters behind NAT work fine. It covers cluster lifecycle through the multicluster engine, governance with policies, app placement with Argo CD, and fleet observability. In my last role we imported nine clusters, labelled them by env and site, and used a policy to prove kubeadmin was removed everywhere.

The strong answer explains the architecture, names the pillars and ends with a real outcome.

---

## 10. Try This Today

ACM itself needs an OpenShift subscription or trial, but its upstream project runs free on your laptop with two kind clusters and the `clusteradm` CLI.

```bash
kind create cluster --name hub
kind create cluster --name cluster1
clusteradm init --wait --context kind-hub
clusteradm get token --context kind-hub
```

*init installs the Open Cluster Management hub; get token prints the join command for a managed cluster.*

- **Join:** run the printed `clusteradm join` command with `--context kind-cluster1` and `--cluster-name cluster1`, adding `--force-internal-endpoint-lookup` for kind.
- **Accept:** on the hub run `clusteradm accept --clusters cluster1 --context kind-hub`.
- **Check:** `kubectl get managedclusters --context kind-hub` should show cluster1 as joined and available.
- **Explore:** look at the `open-cluster-management-agent` namespace on cluster1 to see the klusterlet.

---

## 11. Key Takeaways

- Red Hat ACM turns one OpenShift cluster into a hub that manages many OpenShift and Kubernetes clusters.
- Managed clusters run a klusterlet that connects out to the hub, so no inbound access is needed.
- Installing ACM means installing the operator and creating a MultiClusterHub resource.
- Its main areas are cluster lifecycle, governance, application placement and observability, plus search.
- The hub is critical: size it properly, keep it dedicated and back it up.
- Next up is **ACM**, which walks through daily work on the hub: importing clusters, labels, cluster sets, add ons and search.
