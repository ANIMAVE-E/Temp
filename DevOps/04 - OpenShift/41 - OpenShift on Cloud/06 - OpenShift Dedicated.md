# OpenShift Dedicated

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-dedicated-2

Kartik was one of three platform engineers at a food delivery startup in Bengaluru. Everything ran on Google Cloud: the company had startup credits, a committed spend deal and a data team that lived in BigQuery. The order service, the rider app backend and 22 other services ran on an OpenShift cluster the team had installed themselves on Compute Engine two years earlier.

On a Friday at 8:40 PM, right in the dinner rush, the cluster's internal certificates hit a renewal problem and the API server stopped accepting requests. Pods kept running, but nothing could deploy or scale, and the order service could not add replicas for the rush. Over 47 minutes about 12,000 orders failed. The founders asked why a 3 person team was running the guts of a Kubernetes platform at all. AWS and Azure managed OpenShift were not options, because the company was all in on Google Cloud. The answer was OpenShift Dedicated.

![Map of this topic. A black header node labelled OpenShift Dedicated points to six parts. What OSD is, Red Hat runs OpenShift. Billing models, CCS or Red Hat account. Project setup, APIs and quota. Creating a cluster with WIF and the OCM wizard. Day two work, admins, machine pools and upgrades. And interview questions, what they really ask.](../images/openshift-openshift-dedicated-2/1796028514484-926201783.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Dedicated Actually Is

> 💡 **In one line**
> 
> OpenShift Dedicated, usually shortened to OSD, is Red Hat's own fully managed OpenShift service, where Red Hat site reliability engineers build and run a single tenant OpenShift cluster for you on a public cloud, today most often on Google Cloud.

ROSA is run with AWS and ARO with Microsoft. OSD is the one Red Hat sells and runs directly. You order it from the Red Hat Hybrid Cloud Console using **OpenShift Cluster Manager**, or buy it through Google Cloud Marketplace so it counts towards your Google Cloud spend. Red Hat SREs then install, monitor, patch and upgrade the cluster around the clock.

OSD has run on both AWS and Google Cloud. On AWS most new teams now choose ROSA, so the common OSD story today is Google Cloud, and that is what this lesson uses. **Dedicated** means single tenant: the cluster's control plane, infra and worker nodes belong to your cluster only, not to a shared multi tenant platform.

> ROSA is OpenShift with AWS, ARO is OpenShift with Microsoft, and OSD is OpenShift straight from Red Hat.

Here is how the three managed OpenShift offerings line up. The OpenShift inside is the same; pick the one that matches the cloud your company already lives on.

|  | OpenShift Dedicated | ROSA | ARO |
|---|---|---|---|
| Main cloud | Google Cloud | AWS | Azure |
| Run by | Red Hat SRE | Red Hat SRE, sold with AWS | Microsoft and Red Hat |
| Bought from | Red Hat or Google Cloud Marketplace | AWS | Azure |
| Main tools | OpenShift Cluster Manager, ocm | rosa CLI | az aro |
| Your admin role | dedicated-admin, cluster-admin optional on CCS | cluster-admin available | kubeadmin, then your own admins |

---

## 2. Two Billing Models

The first choice in the OSD wizard is who owns the cloud account the cluster runs in.

![Decision diagram. A black node, OpenShift Dedicated, pick a billing model, splits in two. Left, in yellow, Customer Cloud Subscription, your Google Cloud project, which leads to you pay Google for VMs, disks and network. Right, Red Hat cloud account, Red Hat owns the project, which leads to one Red Hat price with infrastructure included. Both lead to a black node: Red Hat SRE run both, same managed service.](../images/openshift-openshift-dedicated-2/1796028519644-321581354.png)

*The cluster and the SRE service are the same either way. What changes is whose cloud account it lives in and who pays for the machines.*

|  | Customer Cloud Subscription (CCS) | Red Hat cloud account |
|---|---|---|
| Where the cluster runs | Your Google Cloud project | A project Red Hat owns |
| Who pays for VMs and disks | You, on your Google Cloud bill | Included in the Red Hat price |
| Uses your committed spend and discounts | Yes | No |
| Network peering with your other projects | Straightforward, your VPC | More limited |
| Typical buyer | Teams already invested in Google Cloud | Teams that want one simple price |

Kartik picked CCS. The cluster's Compute Engine spend would count towards the committed spend deal, and the cluster VPC could connect to the Cloud SQL and Memorystore instances the services already used.

---

## 3. Preparing the Google Cloud Project

For CCS, Red Hat installs the cluster into a project you own, so that project needs the right APIs, quota and permissions. Use a fresh, dedicated project for the cluster rather than one shared with other workloads.

```bash
gcloud projects create foodapp-osd-prod --name="OSD production"
gcloud config set project foodapp-osd-prod
gcloud services enable compute.googleapis.com iam.googleapis.com \
  iamcredentials.googleapis.com cloudresourcemanager.googleapis.com \
  dns.googleapis.com serviceusage.googleapis.com storage-api.googleapis.com
```

*This is a subset. The OSD prerequisites page lists every API the installer needs, and the cluster wizard checks them.*

Next, check regional quota. A multi zone cluster needs three control plane nodes, three infra nodes and at least three workers, plus SSD disk quota.

```bash
gcloud compute regions describe asia-south1 --flatten="quotas[]" \
  --format="table(quotas.metric,quotas.limit,quotas.usage)" | grep -E "METRIC|^CPUS|N2_CPUS|SSD_TOTAL_GB"
```

On a new project the output looks like this; your limits will differ.

```plaintext
METRIC        LIMIT    USAGE
CPUS          24.0     0.0
N2_CPUS       24.0     0.0
SSD_TOTAL_GB  500.0    0.0
```

Control plane and infra nodes, sized by Red Hat, draw from this quota too, so Kartik requested 200 N2 vCPUs and 4,000 GB of SSD before going further.

> **Note**
> 
> If your organisation enforces Google Cloud organisation policies, such as restricting external IPs or allowed regions, test them against the OSD prerequisites first. A blocked policy is one of the most common reasons a CCS install fails.

---

## 4. Creating the Cluster

Red Hat needs permission to build things in your project. The recommended way on Google Cloud is **Workload Identity Federation**, WIF for short. Instead of handing over a service account key file, you let Red Hat's identity obtain short lived Google credentials for specific service accounts in your project. The `ocm` CLI sets this up.

```bash
ocm login --use-auth-code
ocm gcp create wif-config --name foodapp-wif --project foodapp-osd-prod
ocm gcp list wif-configs
```

*`create wif-config` creates the workload identity pool, provider and service accounts with the roles OSD needs.*

Then Kartik opened OpenShift Cluster Manager, chose OpenShift Dedicated on Google Cloud with CCS, selected the WIF configuration and filled in the wizard: region asia-south1, multi zone, n2-standard-8 workers, 3 nodes, private API, and a recurring weekly upgrade window.

![Cluster creation in three rows. Top row: your GCP project with APIs enabled and quota raised, then in yellow the WIF config made with ocm gcp create wif-config. Middle row: the OCM wizard where you pick region, zones and machine type, then in yellow Red Hat installs using short lived federated tokens. Bottom row: SRE take over monitoring and patching, then in black you get dedicated-admin to deploy and manage projects.](../images/openshift-openshift-dedicated-2/1796028520622-744880677.png)

*No long lived key ever leaves your project. Red Hat works through federated, short lived credentials.*

About 40 minutes later the cluster showed Ready. The CLI view of Kartik's cluster looked like this; IDs and versions will differ.

```bash
ocm list clusters
```

```plaintext
ID                                NAME          API URL                                                   OPENSHIFT_VERSION  PRODUCT ID  CLOUD_PROVIDER  REGION ID    STATE
2l7r4c1qx0m9bv3k8sd6t2hz5nfa8pye  foodapp-prod  https://api.foodapp-prod.q4r7.p1.openshiftapps.com:6443  4.20.4             osd         gcp             asia-south1  ready
```

---

## 5. Who Does What, and the dedicated-admin Role

Red Hat SREs own the control plane, infra nodes, cluster operators, monitoring stack and upgrades. You get the **dedicated-admin** role: members of the `dedicated-admins` group can create projects, manage RBAC, quotas, limit ranges and network policies, and install Operators, but cannot change the `openshift-*` platform namespaces that SRE depend on. On CCS clusters you can also ask Cluster Manager to allow full cluster-admin, at the cost of more responsibility if you break something.

| Area | Red Hat SRE | You (dedicated-admin) |
|---|---|---|
| Control plane, etcd, certificates | Run, rotate, back up | Nothing |
| Infra nodes, router, registry, monitoring | Run and scale | Use them |
| Upgrades | Test and perform | Choose a schedule or approve |
| Projects, quotas, RBAC, network policies | Nothing | Design and manage |
| Identity providers | Provide the OAuth server | Connect Google, GitHub or OIDC |
| Applications and data | Nothing | Deploy, secure, back up |

The certificate problem from the story sits firmly in the SRE column. Kartik's team stopped owning it the day they moved.

---

## 6. Day Two: Projects, Machine Pools and Upgrades

#### Guard rails per team

As dedicated-admin, Kartik gave each service team its own project with a quota, so one runaway deployment could not eat the whole cluster during a rush.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: orders
spec:
  hard:
    requests.cpu: "12"
    requests.memory: 24Gi
    limits.memory: 48Gi
    pods: "60"
---
apiVersion: v1
kind: LimitRange
metadata:
  name: defaults
  namespace: orders
spec:
  limits:
    - type: Container
      default:
        memory: 512Mi
      defaultRequest:
        cpu: 100m
        memory: 256Mi
```

*The LimitRange fills in requests for containers that forget them, so the quota can still count them.*

```bash
oc apply -f orders-guardrails.yaml
oc describe quota team-quota -n orders
```

```plaintext
Name:            team-quota
Namespace:       orders
Resource         Used   Hard
--------         ----   ----
limits.memory    9Gi    48Gi
pods             14     60
requests.cpu     2100m  12
requests.memory  4608Mi 24Gi
```

#### Machine pools

Worker capacity lives in machine pools that you add, resize or autoscale from Cluster Manager. For Friday and Saturday dinner peaks, Kartik turned on autoscaling for the default pool between 3 and 9 nodes. The same data is available through the Cluster Manager API, which the `ocm` CLI can call directly.

```bash
CLUSTER_ID="$(ocm get /api/clusters_mgmt/v1/clusters --parameter search="name='foodapp-prod'" | jq -r '.items[0].id')"
ocm get "/api/clusters_mgmt/v1/clusters/${CLUSTER_ID}/machine_pools" | jq '.items[] | {id, instance_type, autoscaling}'
```

```plaintext
{
  "id": "worker",
  "instance_type": "n2-standard-8",
  "autoscaling": {
    "kind": "MachinePoolAutoscaling",
    "min_replicas": 3,
    "max_replicas": 9
  }
}
```

#### Upgrades

In Cluster Manager you choose individual updates, where you approve each version, or a recurring weekly update window, such as early Tuesday morning. SRE run the upgrade inside that window. Kartik picked Tuesday early morning, the quietest time for orders.

---

## 7. Kartik's Move, Step by Step

1. **Project and quota:** new project, APIs enabled, 200 N2 vCPUs and SSD quota approved.
2. **WIF config:** `ocm gcp create wif-config`, reviewed by the security team.
3. **Cluster:** multi zone CCS cluster in asia-south1 with a private API and a Tuesday upgrade window.
4. **Access:** Google identity provider, team groups, dedicated-admin for the platform team only.
5. **Guard rails:** one project per team with ResourceQuota, LimitRange and default network policies.
6. **Cut over:** services moved over three nights using the same manifests from Git, then the old cluster was shut down.

> 💡 **What changed**
> 
> Two months later another set of cluster certificates came up for rotation. Kartik only found out from the cluster's event history, because Red Hat SRE had handled it on a Wednesday afternoon. That Friday the default pool scaled from 3 to 8 nodes at 8 PM and back to 3 by midnight, and every order went through.

---

## 8. Common Myths

**✅ Pros**

- Reality: OSD is single tenant, your cluster's nodes serve only you.
- Reality: with CCS the cluster sits in your own Google Cloud project and VPC.
- Reality: dedicated-admin covers projects, RBAC, quotas and Operators for daily work.
- Reality: WIF uses short lived federated credentials, not a downloaded key file.

**❌ Cons**

- Myth: OSD is a shared platform where many companies use one cluster.
- Myth: a managed cluster must live in Red Hat's own cloud account.
- Myth: without cluster-admin you cannot run real workloads.
- Myth: Red Hat needs a permanent owner key to your project.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reusing a busy shared project | IAM and quota clashes, messy billing | Give each cluster its own project |
| Not checking org policies | Install fails on a blocked constraint | Test policies against the prerequisites first |
| Low SSD or N2 quota | Wizard or install stops on quota | Raise CPU and SSD quota before creating |
| No upgrade window chosen | Updates land at an awkward time or pile up | Set a recurring window in a quiet hour |
| Projects without quotas | One team starves others at peak | ResourceQuota and LimitRange per project |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Dedicated? | Red Hat managed, single tenant OpenShift, mainly on Google Cloud, run by Red Hat SRE |
| CCS versus Red Hat cloud account? | Whose cloud account, who pays for infrastructure, committed spend |
| What is dedicated-admin? | Admin over customer projects, no changes to openshift-* namespaces |
| How does Red Hat access your project? | Workload Identity Federation with short lived credentials |
| OSD, ROSA or ARO? | Match the company cloud, buying path and support model |

#### A weak answer and a strong one

> OpenShift Dedicated is OpenShift that Red Hat hosts so you do not have to manage it.

> OpenShift Dedicated is Red Hat's single tenant managed OpenShift, mostly on Google Cloud. We used Customer Cloud Subscription so the cluster ran in our own project and counted towards our committed spend, and gave Red Hat access through Workload Identity Federation instead of a key file. SRE own the control plane, certificates and upgrades in our Tuesday window, and as dedicated-admin we own projects, quotas, RBAC and the apps.

The strong answer names the billing model, the access method and the line between SRE and the customer, with a real reason behind each choice.

---

## 11. Try This Today

A real OSD cluster is billed from the start, so practise the free parts.

- **Free Google Cloud account:** create a project and run the `gcloud services enable` and quota commands from section 3. Enabling APIs and reading quota cost nothing.
- **Red Hat account:** create a free account, install `ocm`, run `ocm login --use-auth-code` and open OpenShift Cluster Manager to walk through the OSD wizard without submitting it.
- **Practise as an admin:** in the free Developer Sandbox for Red Hat OpenShift, apply the LimitRange from section 6 to your own project if your permissions allow it, or read your project's existing quota with `oc describe quota`.

---

## 12. Key Takeaways

- OSD is Red Hat's own single tenant managed OpenShift, most often on Google Cloud.
- CCS runs the cluster in your project and bills infrastructure to you; the Red Hat cloud account model bundles it.
- Workload Identity Federation gives Red Hat short lived access instead of a key file.
- SRE own the control plane, certificates and upgrades; dedicated-admin owns projects, quotas, RBAC and apps.
- Machine pools with autoscaling and a recurring upgrade window are the main day two settings.
- Next up is **Cloud storage**, which explains how OpenShift on any cloud uses block, file and object storage for your applications.
