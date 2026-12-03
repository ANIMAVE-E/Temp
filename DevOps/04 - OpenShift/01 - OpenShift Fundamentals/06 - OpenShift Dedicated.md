# OpenShift Dedicated

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-dedicated

Vanya was the senior SRE at a video streaming startup in Hyderabad with about 14 million monthly viewers. Two years earlier the team had installed OpenShift Container Platform on Google Cloud themselves. It worked well, but upgrades kept slipping behind feature work. By the time anyone looked, the cluster was three minor versions behind and heading out of support.

Catching up took three weekends of planning and two long upgrade nights. On the second night the ingress operator went degraded halfway through, during a regional cricket final, and viewers saw playback errors for 22 minutes. The next morning the CEO asked a fair question: why were four engineers spending their weekends patching the platform instead of improving the player? Vanya's answer was to stop running the control plane at all and move to OpenShift Dedicated.

![Map of this topic. A black header node labelled OpenShift Dedicated points to a dashed box with six parts. What OSD is: OpenShift run by Red Hat. OCP vs OSD: who does what. Getting a cluster: billing, cloud and OCM. dedicated-admin: what you can and cannot do. Day two: upgrade windows and machine pools. And interview questions: what they really ask.](../images/openshift-openshift-dedicated/1796033585609-974766169.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Dedicated Is

> 💡 **In one line**
> 
> OpenShift Dedicated, or OSD, is a fully managed OpenShift service where Red Hat site reliability engineers install, monitor, patch and upgrade a single tenant cluster for you on a public cloud, while your team deploys and manages the applications on it.

Inside, it is the same OpenShift Container Platform you met in the last topic: RHCOS nodes, the Cluster Version Operator, the web console, Routes and Operators. What changes is who operates it. Red Hat SREs carry the pager for the control plane, the infrastructure nodes and the platform operators.

**Dedicated** means single tenant. Your cluster's control plane, infra and worker nodes serve only your organisation. You order and manage it through **OpenShift Cluster Manager** in the Red Hat Hybrid Cloud Console, or through its CLI, `ocm`.

> OCP gives you the platform and a support line. OSD gives you the platform and a team that runs it.

---

## 2. OCP vs OSD: Who Does What

![Responsibility diagram. A black node, OSD cluster, single tenant on Google Cloud, splits into two. Left, a yellow node: Red Hat SRE look after the control plane, infra nodes and upgrades, leading to a white node for the openshift namespaces: monitoring, router and registry. Right, a white node: your team owns projects, RBAC, quotas and apps, leading to a white node for your namespaces: deployments, routes and data. Both paths end at a black node: clear pager split, platform versus application.](../images/openshift-openshift-dedicated/1796033586958-866745292.png)

*The split follows namespaces. Platform namespaces belong to SRE, application namespaces belong to you.*

| Task | OpenShift Container Platform | OpenShift Dedicated |
|---|---|---|
| Install the cluster | Your team, with openshift-install | Red Hat automation, from OCM |
| Control plane and etcd health | Your team | Red Hat SRE, around the clock |
| etcd backups and certificate rotation | Your team | Red Hat SRE |
| Upgrades | Your team, any time you choose | Red Hat SRE, inside your chosen window |
| Router, registry, monitoring stack | Your team | Red Hat SRE on infra nodes |
| Projects, RBAC, quotas, network policies | Your team | Your team, as dedicated-admin |
| Applications and their data backups | Your team | Your team |
| Full cluster-admin access | Always | Optional on customer cloud clusters, more responsibility |

The last two rows matter most. Managed does not mean hands off. If your app has a memory leak or your database is not backed up, that is still your incident.

---

## 3. Billing Models and Clouds

OSD today is offered mainly on Google Cloud, and Red Hat steers new AWS customers to ROSA instead. You can buy it from Red Hat directly or through Google Cloud Marketplace, so the spend can count towards a Google Cloud commitment.

|  | Customer Cloud Subscription (CCS) | Red Hat cloud account |
|---|---|---|
| Where the cluster runs | Your own Google Cloud project | A project owned by Red Hat |
| Who pays for VMs and disks | You, on your Google Cloud bill | Included in the Red Hat price |
| Network access to your other services | Your VPC, easy to connect | More limited |
| Typical fit | Teams already invested in Google Cloud | Teams that want one simple price |

Vanya chose CCS. The streaming platform's Cloud Storage buckets and Memorystore caches already lived in the same region, `asia-south1` in Mumbai, so keeping the cluster in the company's own project avoided cross project data charges.

> **Note**
> 
> A separate later topic walks through the Google Cloud setup in detail: APIs, quota and Workload Identity Federation. Here the focus is what changes for your team once the cluster is managed.

---

## 4. Getting a Cluster

![Cluster creation in three rows. Top row: OpenShift Cluster Manager, where you pick OSD and the billing model, then in yellow grant access with a WIF config in your project. Middle row: wizard choices for region, zones, size and upgrades, then in yellow Red Hat automation installs the cluster. Bottom row: SRE take over monitoring and patching, then a black node: you log in as dedicated-admin.](../images/openshift-openshift-dedicated/1796033588421-496159715.png)

*Nobody at Red Hat builds your cluster by hand. The same automation runs for every customer, which keeps clusters consistent.*

After about 40 minutes the cluster shows as ready. You can check it from the `ocm` CLI with a free Red Hat login.

```bash
ocm login --use-auth-code
ocm list clusters
```

For Vanya's account the output looked like this; IDs, names and versions will differ.

```plaintext
ID                                NAME         API URL                                                  OPENSHIFT_VERSION  PRODUCT ID  CLOUD_PROVIDER  REGION ID    STATE
2m8q5d3kr7v1xc9b4tf0n6hy2pza1wls  stream-prod  https://api.stream-prod.h7d2.p1.openshiftapps.com:6443  4.20.4             osd         gcp             asia-south1  ready
```

The API and console live under `openshiftapps.com`, the domain Red Hat uses for clusters it manages.

---

## 5. Your Admin Role: dedicated-admin

On OSD, your administrators join the `dedicated-admins` group. They can create projects, manage RBAC, set quotas and limit ranges, write network policies and install Operators from OperatorHub. They cannot change the platform namespaces that SRE depend on, such as `openshift-monitoring` or `openshift-ingress`.

You add users to the group in Cluster Manager under Access control, or through the Cluster Manager API, which `ocm` can call directly.

```json
{
  "id": "rohit.k"
}
```

*Save as `user.json`. The id must match the user name your identity provider gives that person.*

```bash
CLUSTER_ID="2m8q5d3kr7v1xc9b4tf0n6hy2pza1wls"
ocm post "/api/clusters_mgmt/v1/clusters/${CLUSTER_ID}/groups/dedicated-admins/users" --body user.json
```

Then check what a dedicated-admin can actually do, using `oc auth can-i`, which asks the API server for a yes or no.

```bash
oc auth can-i create resourcequotas -n media-api
oc auth can-i create networkpolicies -n media-api
oc auth can-i delete pods -n openshift-monitoring
oc auth can-i patch clusterversion version
```

```plaintext
yes
yes
no
no
```

That last `no` is the point. Upgrades are not something you run with `oc adm upgrade` on OSD. You ask for them through Cluster Manager, and SRE carry them out.

---

## 6. Day Two: Upgrade Windows and Machine Pools

#### Upgrade policies

Cluster Manager offers two upgrade modes: **individual updates**, where you approve each version, and **recurring updates**, where SRE apply patch upgrades in a weekly window. Minor version upgrades still need your approval. Vanya picked Tuesday at 2 AM IST, the quietest hour for streaming. The schedule is a cron expression in UTC, so that is Monday 20:30 UTC.

```json
{
  "schedule_type": "automatic",
  "schedule": "30 20 * * 1"
}
```

*Save as `upgrade-policy.json`. `automatic` means recurring updates.*

```bash
ocm post "/api/clusters_mgmt/v1/clusters/${CLUSTER_ID}/upgrade_policies" --body upgrade-policy.json
ocm get "/api/clusters_mgmt/v1/clusters/${CLUSTER_ID}/upgrade_policies" | jq '.items[] | {schedule_type, schedule, next_run}'
```

```plaintext
{
  "schedule_type": "automatic",
  "schedule": "30 20 * * 1",
  "next_run": "2026-12-07T20:30:00Z"
}
```

#### Machine pools

Worker capacity lives in **machine pools**. You choose the instance type, count, labels and autoscaling limits; SRE keep the machines healthy. Vanya added a separate pool for video transcoding jobs so they could never starve the player APIs.

```json
{
  "id": "transcode",
  "instance_type": "n2-highcpu-16",
  "labels": {
    "workload": "transcode"
  },
  "autoscaling": {
    "min_replicas": 2,
    "max_replicas": 8
  }
}
```

*Save as `pool.json`. Jobs then use a nodeSelector of `workload: transcode`.*

```bash
ocm post "/api/clusters_mgmt/v1/clusters/${CLUSTER_ID}/machine_pools" --body pool.json
```

---

## 7. Vanya's Move, Step by Step

1. **Decide:** compare a year of upgrade weekends with the OSD subscription and agree that engineer time matters more.
2. **Create:** a multi zone CCS cluster in `asia-south1` with private API access, ordered from Cluster Manager.
3. **Access:** connect the company Google identity provider and add two platform engineers to `dedicated-admins`.
4. **Guard rails:** one project per team with ResourceQuota, LimitRange and default network policies.
5. **Schedule:** recurring patch upgrades every Tuesday at 2 AM IST, and minor upgrades approved after testing on staging.
6. **Move:** the same Deployment and Route YAML from Git applied to the new cluster, service by service over a week.

> 💡 **What changed**
> 
> Three months later Vanya looked at the cluster history and found nine patch upgrades, two certificate rotations and one replaced infra node. None of them had involved the team. During the next cricket final the transcode pool scaled from 2 to 8 nodes and back, and nobody's weekend was spent on the platform.

---

## 8. Common Myths

**✅ Pros**

- Reality: OSD is single tenant, your nodes serve only your organisation.
- Reality: it is the same OpenShift, so your YAML, Routes and Operators move over unchanged.
- Reality: you still own apps, data, RBAC, quotas and backups of your data.
- Reality: you choose the upgrade window, SRE run it inside that window.

**❌ Cons**

- Myth: OSD is a shared platform where other companies run on your nodes.
- Myth: OSD is a cut down OpenShift with different APIs.
- Myth: once you buy OSD, Red Hat fixes your application bugs too.
- Myth: Red Hat upgrades your cluster whenever it likes, with no say from you.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening Red Hat tickets for app crashes | Slow replies, the issue is in your code | Debug your pods first, raise tickets for platform problems |
| Trying oc adm upgrade on OSD | Permission denied, nothing happens | Use upgrade policies in Cluster Manager |
| Putting all workloads in the default pool | Batch jobs starve customer facing services | Create labelled machine pools per workload type |
| Leaving the upgrade window at a busy hour | Nodes drain during peak traffic | Pick the quietest hour and set the cron in UTC |
| Assuming SRE back up application data | Lost data after a bad deploy | Back up your own databases and volumes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Dedicated? | Managed, single tenant OpenShift run by Red Hat SRE, ordered through OCM |
| OSD vs OCP? | Same platform; OCP is self managed, OSD has SRE run control plane, infra and upgrades |
| What can dedicated-admin do? | Projects, RBAC, quotas, network policies, Operators; not openshift-* namespaces |
| What is CCS? | Customer Cloud Subscription: cluster in your own cloud project, you pay the cloud bill |
| How are upgrades handled on OSD? | Upgrade policies: individual or recurring weekly window, run by SRE |

#### A weak answer and a strong one

> OpenShift Dedicated is OpenShift that Red Hat manages, so we do not have to do anything.

> OSD is single tenant OpenShift that Red Hat SRE install and run, mostly on Google Cloud today. SRE own the control plane, infra nodes and upgrades; we owned projects, RBAC, quotas and our apps as dedicated-admin. We used a customer cloud subscription so the cluster sat in our own project, set a recurring Tuesday 2 AM upgrade window and gave batch jobs their own autoscaling machine pool.

The strong answer is honest about what stays with your team, which is exactly what interviewers probe with managed services.

---

## 11. Try This Today

You can explore the OSD side for free in about 30 minutes, without creating a cluster.

- **Install ocm:** download the `ocm` CLI from its GitHub releases page and run `ocm login --use-auth-code` with a free Red Hat account.
- **Explore the API:** run `ocm get /api/clusters_mgmt/v1/versions | jq -r '.items[].raw_id' | tail -5` to see OpenShift versions Cluster Manager offers.
- **Test permissions:** in the free Developer Sandbox, run the `oc auth can-i` commands from section 5 and compare the answers with a dedicated-admin.
- **Plan a window:** write the cron line in UTC for your own team's quietest hour in IST.

---

## 12. Key Takeaways

- OSD is single tenant OpenShift that Red Hat SRE install, monitor, patch and upgrade for you.
- It runs the same platform as OCP, so applications move over without changes.
- SRE own the control plane, infra nodes and openshift-* namespaces; you own apps, data, RBAC and quotas.
- CCS puts the cluster in your own Google Cloud project; the other model puts it in a Red Hat account.
- Upgrade policies and machine pools are your main day two controls, through Cluster Manager or ocm.
- Next up is **Red Hat OpenShift Service on AWS**, which shows how the same managed model works on AWS with the rosa CLI.
