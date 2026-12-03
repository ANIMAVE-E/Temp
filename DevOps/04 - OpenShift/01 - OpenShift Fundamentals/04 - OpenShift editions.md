# OpenShift editions

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-editions

Harsh was one of three platform engineers at a logistics SaaS company in Pune. The company ran 38 microservices on a Kubernetes cluster the team had built by hand with kubeadm on nine AWS virtual machines in Mumbai. Then sales signed a large private bank as a customer, and the bank's security questionnaire had one line that changed everything: the container platform must be vendor supported and certified. The CTO's instruction to Harsh was short. "Get us OpenShift. Budget is ₹45 lakh a year. Decision by month end."

It sounded simple until the quotes came in. One partner quoted OpenShift Platform Plus. Another sent a ROSA estimate. A developer on Slack said OKD was free and identical, so why pay at all. Someone else mentioned OpenShift Dedicated and OpenShift Local. Harsh spent two weeks reading product pages, and the first draft sent to finance would have spent most of the budget on cluster management and security add ons the company did not need yet, while the free option would have failed the bank's very first audit question. The problem was never the technology. It was not knowing which OpenShift was which.

![Map of this topic. A black header node labelled OpenShift editions points to a dashed box with six parts. Self managed family: OKE, OCP and OPP. Managed services: OSD, ROSA and ARO. Free options: OKD, OpenShift Local and Developer Sandbox. Spot the edition: oc commands on a cluster. Choosing one: Harsh's decision matrix. And interview questions: what they really ask.](../images/openshift-openshift-editions/1796033236130-871017019.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an OpenShift Edition Is

> 💡 **In one line**
> 
> An OpenShift edition is a way of buying or running the same Red Hat OpenShift platform, and editions differ in only three things: which extra features are included, who operates the cluster, and where it runs.

Every supported edition is built from the same core: **Red Hat Enterprise Linux CoreOS** (RHCOS) on the nodes, the **CRI-O** container runtime, Kubernetes, the OpenShift API extras like Routes and Builds, and a set of cluster Operators that manage the platform. A Deployment YAML that runs on one edition runs on another without changes.

So when someone says "we use OpenShift", the useful follow up question is: which edition? The answer tells you who gets paged when the API server goes down, which tools you will use daily and what the bill looks like.

> Same engine, different service contract. That is the whole idea behind OpenShift editions.

---

## 2. The Self Managed Family: OKE, OCP and OPP

These three editions are installed and operated by your own team, on your own servers or on cloud virtual machines you control. They are like three trims of the same car.

| Edition | What you get | Good fit |
|---|---|---|
| OpenShift Kubernetes Engine (OKE) | The core platform: RHCOS, CRI-O, Kubernetes, admin console, Operators. Leaves out most developer services such as Pipelines, GitOps, Serverless and Service Mesh | Teams that only need a supported Kubernetes base |
| OpenShift Container Platform (OCP) | Everything in OKE plus the developer and application services: Builds, Pipelines, GitOps, Serverless, Service Mesh, developer console | Most companies; this is what people usually mean by OpenShift |
| OpenShift Platform Plus (OPP) | Everything in OCP plus Advanced Cluster Management, Advanced Cluster Security, Red Hat Quay and OpenShift Data Foundation Essentials | Organisations running many clusters with strict security needs |

Red Hat has also added specialised editions, such as **Red Hat OpenShift Virtualization Engine** for companies that only want to run virtual machines on OpenShift. You will meet it in the virtualization part of this course.

Self managed subscriptions are generally counted on the worker capacity that runs your applications, in pairs of cores, while control plane and infrastructure nodes are normally not counted. Exact terms change, so always read the current subscription guide before you size a quote.

> **Note**
> 
> A quote that says "48 core pairs of OPP" and one that says "48 core pairs of OCP" can look similar on paper, but OPP bundles four extra products. Ask which of those you will actually use in the first year.

---

## 3. The Managed Services: OSD, ROSA, ARO and IBM Cloud

In a managed edition, a site reliability engineering (SRE) team runs the control plane, applies upgrades, rotates certificates and backs up etcd. You still deploy and own your applications.

![Responsibility diagram. A black node at the top says same OpenShift platform: RHCOS, CRI-O, Kubernetes and Operators. It splits into two yellow nodes. Self managed: OKE, OCP and OPP, which leads to a white node saying your team runs the control plane, upgrades and etcd. Managed service: OSD, ROSA and ARO, which leads to a white node saying Red Hat or cloud SRE run the control plane, upgrades and etcd. Both paths end at a black node: you always own apps, data, projects and RBAC.](../images/openshift-openshift-editions/1796033248446-485711970.png)

*The platform is the same on both sides. What moves is who carries the pager for the control plane.*

| Managed edition | Runs on | Operated by | Main tool |
|---|---|---|---|
| OpenShift Dedicated (OSD) | Mainly Google Cloud today | Red Hat SRE | OpenShift Cluster Manager, ocm CLI |
| Red Hat OpenShift Service on AWS (ROSA) | AWS | Red Hat SRE, sold and billed through AWS | rosa CLI |
| Azure Red Hat OpenShift (ARO) | Azure | Microsoft and Red Hat jointly | az aro |
| Red Hat OpenShift on IBM Cloud | IBM Cloud | IBM | ibmcloud CLI |

ROSA also has a hosted control plane option, where the control plane runs in a Red Hat owned account and your AWS account only holds the worker nodes. Each of these services gets its own topic later in this module.

---

## 4. Free Options: OKD, OpenShift Local and Developer Sandbox

- **OKD:** the community distribution that OpenShift is built from. It is free and open source, now built on CentOS Stream CoreOS, but has no Red Hat support or SLA. Good for labs and learning, not for a bank audit.
- **OpenShift Local:** a single node OpenShift cluster on your laptop, formerly called CodeReady Containers. You need a free Red Hat account for the pull secret.
- **Developer Sandbox:** a free shared OpenShift environment in Red Hat's cloud, available for 30 days at a time. You get projects to deploy into, not cluster admin rights.

Here is how a developer starts OpenShift Local on a Mac or Linux laptop. It needs roughly 4 CPU cores, about 11 GB of free RAM and 35 GB of disk.

```bash
crc setup
crc start -p ~/Downloads/pull-secret.txt
eval "$(crc oc-env)"
oc login -u developer https://api.crc.testing:6443
```

*`crc setup` prepares the hypervisor and networking once. `crc start` boots the cluster using your pull secret from the Red Hat console.*

The end of `crc start` prints the console address and logins. The passwords below are examples; yours will differ.

```plaintext
Started the OpenShift cluster.

The server is accessible via web console at:
  https://console-openshift-console.apps-crc.testing

Log in as administrator:
  Username: kubeadmin
  Password: 7Hq2X-pLmQe-4bRtz-9sKwA

Log in as user:
  Username: developer
  Password: developer
```

---

## 5. Spotting the Edition on a Running Cluster

When you join a new company, you will often get a kubeconfig before anyone explains the setup. A few read only `oc` commands tell you what you are dealing with.

#### Is it supported OpenShift or OKD?

```bash
oc get clusterversion version -o jsonpath='{.status.desired.version}{"\n"}{.status.desired.image}{"\n"}'
```

*The release image repository tells you the source. OpenShift releases come from `quay.io/openshift-release-dev`; OKD releases come from `quay.io/okd`.*

```plaintext
4.20.4
quay.io/openshift-release-dev/ocp-release@sha256:6a1f0c2e9b84d7c35f2a8e11b0d4c9e7a3f5b6c8d2e1f0a9b8c7d6e5f4a3b2c1
```

#### Where does it run?

```bash
oc get infrastructure cluster -o jsonpath='{.status.platformStatus.type}{"\n"}'
oc whoami --show-console
```

```plaintext
AWS
https://console-openshift-console.apps.logi-prod.k3x9.p1.openshiftapps.com
```

The platform type is `AWS`, and the console sits under `openshiftapps.com`, the domain Red Hat uses for clusters it manages. That combination points to ROSA. An ARO console lives under `aroapp.io`, while a self managed OCP cluster uses whatever base domain your team chose at install time, such as `apps.ocp.example.in`.

#### Which CLI manages it?

| Edition | Command to list clusters | What it talks to |
|---|---|---|
| OCP, OKE, OPP | openshift-install version (installer) and oc | Your own infrastructure |
| ROSA | rosa list clusters | OpenShift Cluster Manager and AWS |
| ARO | az aro list -o table | Azure Resource Manager |
| OSD | ocm list clusters | OpenShift Cluster Manager |
| OpenShift Local | crc status | A VM on your laptop |

---

## 6. Choosing an Edition

Three questions settle almost every edition decision. Ask them in this order.

![Decision flow from top to bottom. A black node asks: need vendor support for audits, SLAs and production? If no, a grey node: OKD or OpenShift Local, community or laptop. If yes, a yellow node asks: run the control plane yourself, in your own data centre or cloud? If yes, a white node: OKE, OCP or OPP, pick by features needed. If no, a yellow node asks: which cloud holds your data, match the managed service. It leads to three white nodes: ROSA on AWS, ARO on Azure and OSD on Google Cloud.](../images/openshift-openshift-editions/1796033250088-330289478.png)

*Support first, then who operates it, then which cloud. Features decide between OKE, OCP and OPP only at the end.*

| Situation | Sensible edition |
|---|---|
| Bank or telecom with its own data centre and a platform team of 8 | OCP, or OPP if many clusters and strict security |
| Startup on AWS with a 3 person ops team | ROSA, often with hosted control planes |
| Enterprise already standardised on Azure | ARO |
| Company all in on Google Cloud | OSD |
| Only needs a supported Kubernetes base, no developer services | OKE |
| Student or developer learning OpenShift | Developer Sandbox or OpenShift Local |

---

## 7. Harsh's Decision, Done Properly

After the false start, Harsh rewrote the evaluation as a one page matrix and finished it in an afternoon.

1. **Support:** the bank needs a supported platform, so OKD is out for production. It stays for a weekend lab.
2. **Operations:** three engineers cannot run etcd backups, certificate rotation and upgrades for 38 services and also build features. Managed wins.
3. **Cloud:** all data and the VPC are already in AWS Mumbai, `ap-south-1`. That points to ROSA.
4. **Features:** the team needs Pipelines and GitOps now, but not multi cluster management. Platform Plus add ons can wait.
5. **Developers:** each developer gets OpenShift Local for testing manifests before they reach the shared cluster.
6. **Proof:** a two week ROSA trial cluster runs three real services before the purchase order is signed.

> 💡 **What changed**
> 
> The final plan came in well inside the ₹45 lakh budget, and the bank's auditor accepted the vendor support evidence on the first review. Nothing about OpenShift itself changed between the first draft and the final one. Harsh simply asked the edition questions in the right order.

---

## 8. Common Myths

**✅ Pros**

- Reality: every supported edition runs the same OpenShift core, so apps move between them unchanged.
- Reality: OKD is close to OpenShift but has no Red Hat support, SLA or certified Operator catalogue guarantees.
- Reality: managed editions still leave apps, data, RBAC and quotas to you.
- Reality: OpenShift Local and Developer Sandbox let you practise for free.

**❌ Cons**

- Myth: ROSA and ARO are different products with different APIs.
- Myth: OKD is just free OpenShift, so production can run on it with no trade off.
- Myth: with a managed edition you never have to think about the cluster again.
- Myth: you need a paid subscription to learn OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Comparing quotes by price only | OPP looks expensive next to OCP, or cheap per feature you never use | List the features you need in year one, then map editions |
| Treating OKD as a drop in for audits | Auditors ask for vendor support and there is none | Use OKD for labs, a supported edition for regulated work |
| Picking a managed service on a cloud you do not use | Cross cloud data transfer bills and latency | Match the managed edition to where your data lives |
| Counting control plane nodes in a self managed quote | The quote is sized far too high | Size subscriptions on application worker capacity |
| Assuming managed means fully hands off | Nobody owns quotas, RBAC or app backups | Write down the split between SRE and your team |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What OpenShift editions exist? | Self managed OKE, OCP, OPP; managed OSD, ROSA, ARO, IBM Cloud; free OKD, Local, Sandbox |
| OCP vs OKD? | Same upstream code base, but OCP has RHCOS, Red Hat support, SLAs and certified content |
| OCP vs OPP? | OPP adds ACM, ACS, Quay and ODF Essentials on top of OCP |
| When would you choose ROSA over OCP on EC2? | Small ops team, want SRE managed control plane, AWS billing and support |
| How do you tell the edition of an unknown cluster? | clusterversion image, infrastructure platform type, console domain |

#### A weak answer and a strong one

> OpenShift has a free version and a paid version, and the paid one is better for companies.

> OpenShift comes as self managed editions, OKE, OCP and Platform Plus, which differ by bundled features, and managed services, OSD, ROSA and ARO, where an SRE team runs the control plane. OKD is the unsupported community build. In my last role we picked ROSA because the team was small and everything already ran in AWS Mumbai, and we used OpenShift Local for developer testing.

The strong answer separates features from operations, names the free option honestly and ends with a real decision the candidate made.

---

## 11. Try This Today

Spend about 30 minutes seeing two editions side by side, all for free.

- **Sandbox:** sign up for the Developer Sandbox with a free Red Hat account and open the web console.
- **Check it:** log in with the `oc login` command the console gives you, then run `oc whoami --show-console` and `oc get clusterversion`. Note which commands are forbidden because you are not cluster admin.
- **Local:** if your laptop has the RAM, install OpenShift Local and run `crc setup` and `crc start`, then run the same commands as kubeadmin.
- **Compare:** write three lines on what differed: who is admin, the console domain and the version.

---

## 12. Key Takeaways

- Every supported OpenShift edition runs the same core platform; editions change features, operator and location.
- OKE, OCP and OPP are self managed, with OPP adding ACM, ACS, Quay and ODF Essentials.
- OSD, ROSA and ARO are managed: an SRE team runs the control plane, you run the apps.
- OKD, OpenShift Local and Developer Sandbox are the free ways to learn, but OKD has no vendor support.
- Ask about support, then operations, then cloud, and only then features.
- Next up is **OpenShift Container Platform**, which looks closely at the self managed edition most people mean when they say OpenShift.
