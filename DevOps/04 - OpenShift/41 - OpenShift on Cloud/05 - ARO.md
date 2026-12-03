# ARO

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-aro

Vanya was a platform engineer at a hospital chain's digital team in Hyderabad. Fourteen patient facing apps, including appointment booking and lab reports, ran on an OpenShift cluster on VMware in a rented data centre. The lease ended in 90 days. The company had just signed a large Azure commitment, so leadership wanted the apps on Azure, and the developers refused to give up the OpenShift console, Routes and pipelines they used every day.

Vanya's first try at Azure Red Hat OpenShift failed in four minutes. The error said the subscription did not have enough vCPU quota, because a fresh subscription allowed only 10 cores in that VM family and ARO needs far more. The second try failed because the subnets were too small. Two failed attempts, one evening gone, and a manager asking for a date. This lesson is everything Vanya learned before the third attempt, which worked.

![Map of this topic. A black header node labelled ARO points to six parts. What ARO is, managed OpenShift on Azure. How it is built, the managed resource group. Before you start, quota, providers and VNet. Creating a cluster with az aro create. Day two work, Entra ID, scaling and upgrades. And interview questions, what they really ask.](../images/openshift-aro/1796028340152-254782088.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ARO Actually Is

> 💡 **In one line**
> 
> ARO, Azure Red Hat OpenShift, is a fully managed OpenShift service that Microsoft and Red Hat engineer, operate and support together, created with the Azure CLI or portal, billed on your Azure invoice and backed by a 99.95% uptime SLA.

ARO is a first party Azure service. You create it with `az aro create`, it appears in the Azure portal like any other resource, and you raise support tickets in the Azure portal. Behind the scenes a joint site reliability team from Microsoft and Red Hat keeps the control plane, nodes and cluster operators healthy.

Inside, it is regular OpenShift 4. Developers log in with `oc` or the web console and get Routes, Operators, builds, OpenShift Pipelines and GitOps, exactly as they had on VMware. That was the whole point for Vanya: the platform moves, the developer experience does not.

> On ARO, the cluster lives in your subscription, but you are not allowed to break it.

---

## 2. How ARO Is Built

Unlike ROSA with hosted control planes, every ARO node, including the three control plane VMs, runs in your own Azure subscription. When you create a cluster, Azure makes a second **managed resource group**, usually named `aro-` followed by a random string. It holds the VMs, disks, load balancers and network interfaces. A **deny assignment** on that group stops anyone in your organisation, even subscription owners, from changing those resources directly.

![ARO architecture. At the top, a grey node for Microsoft and Red Hat SRE, who operate and support, and a white node for your resource group, which holds the VNet and the ARO resource. Both point to the yellow managed resource group, locked by a deny assignment. That group holds two things: three control plane VMs in the master subnet, and worker VMs in the worker subnet. The workers lead to a black node, your applications: pods, routes and Azure Disks.](../images/openshift-aro/1796028341002-166544978.png)

*Everything runs in your subscription, but the managed resource group is locked so only the service can change it.*

- **Your resource group:** holds the VNet with a master subnet and a worker subnet, and the ARO cluster resource itself.
- **Managed resource group:** holds the cluster VMs, disks and load balancers. Read it freely, but change things only through the cluster.
- **Control plane:** three VMs that run the API server, etcd and controllers. You pay for these VMs.
- **Workers:** at least three VMs for your apps. You pay for the VMs plus an OpenShift fee on worker nodes, all on the Azure bill.

Because the control plane VMs sit in your subscription, Azure reserved instances can cut the cost of both control plane and worker VMs, which matters on a long Azure commitment.

---

## 3. Before You Start: Quota, Providers and Network

Both of Vanya's failures came from skipping this section. Microsoft's docs ask for at least 44 cores of quota for a default cluster, counting the temporary bootstrap machine, the three control plane VMs and three workers. A new subscription usually has far less.

```bash
az login
az account set --subscription "care-platform-prod"
az vm list-usage --location centralindia \
  --query "[?contains(name.value, 'standardDSv5Family')]" -o table
```

*Check the quota for the VM family you plan to use. Request an increase from the portal if the limit is too low.*

```plaintext
CurrentValue    Limit    LocalName
--------------  -------  ------------------------------
0               10       Standard DSv5 Family vCPUs
```

Ten cores in Central India is the problem from the story. After a quota request was approved the limit read 100, and the next step was registering the resource providers ARO depends on.

```bash
az provider register -n Microsoft.RedHatOpenShift --wait
az provider register -n Microsoft.Compute --wait
az provider register -n Microsoft.Storage --wait
az provider register -n Microsoft.Authorization --wait
```

ARO needs a VNet with two empty subnets, one for control plane VMs and one for workers. The docs use a /23 for each, and you should plan worker subnet space for the biggest size the cluster will reach.

```bash
az group create --name care-aro-rg --location centralindia
az network vnet create --resource-group care-aro-rg \
  --name care-vnet --address-prefixes 10.20.0.0/22
az network vnet subnet create --resource-group care-aro-rg \
  --vnet-name care-vnet --name master-subnet --address-prefixes 10.20.0.0/23
az network vnet subnet create --resource-group care-aro-rg \
  --vnet-name care-vnet --name worker-subnet --address-prefixes 10.20.2.0/23
```

> **Note**
> 
> Download your pull secret from the Red Hat Hybrid Cloud Console before creating the cluster. Without it the cluster still works, but OperatorHub will not show Red Hat's certified and Red Hat provided Operators.

---

## 4. Creating the Cluster

```bash
az aro create --resource-group care-aro-rg --name care-prod \
  --vnet care-vnet --master-subnet master-subnet --worker-subnet worker-subnet \
  --master-vm-size Standard_D8s_v5 --worker-vm-size Standard_D4s_v5 \
  --worker-count 3 \
  --apiserver-visibility Private --ingress-visibility Private \
  --pull-secret @pull-secret.txt
```

*Private API and private ingress mean nothing is exposed to the internet. You reach the cluster over VPN, ExpressRoute or a jump box in a peered VNet.*

The resource provider validates quota, subnets and permissions first, so mistakes fail fast. Then it builds the managed resource group and the cluster. Expect roughly 35 to 45 minutes.

![Cluster creation in three rows. Top row: az aro create sends the request to Azure, then the yellow resource provider checks quota and subnets. Middle row: the managed resource group is made and a deny assignment applied, then bootstrap and master machines bring up the control plane. Bottom row: workers join and operators settle, then in black, cluster ready after about 35 to 45 minutes.](../images/openshift-aro/1796028341635-106408886.png)

*Validation happens first, so quota and subnet errors appear in minutes rather than after a long wait.*

When the command returns, fetch the URLs and the first login. On Vanya's cluster the output looked like this; your domain and password will differ.

```bash
az aro show --resource-group care-aro-rg --name care-prod \
  --query "{api:apiserverProfile.url, console:consoleProfile.url}" -o table
az aro list-credentials --resource-group care-aro-rg --name care-prod
```

```plaintext
Api                                                      Console
-------------------------------------------------------  ------------------------------------------------------------------------
https://api.k7x2p9qa.centralindia.aroapp.io:6443/       https://console-openshift-console.apps.k7x2p9qa.centralindia.aroapp.io/
{
  "kubeadminPassword": "rT8wq-Zm3Lk-Xp92D-hV6aN",
  "kubeadminUsername": "kubeadmin"
}
```

```bash
oc login https://api.k7x2p9qa.centralindia.aroapp.io:6443/ -u kubeadmin -p "$KUBEADMIN_PASSWORD"
oc get nodes
```

```plaintext
NAME                                       STATUS   ROLES                  AGE   VERSION
care-prod-7xk2q-master-0                   Ready    control-plane,master   41m   v1.33.5
care-prod-7xk2q-master-1                   Ready    control-plane,master   41m   v1.33.5
care-prod-7xk2q-master-2                   Ready    control-plane,master   41m   v1.33.5
care-prod-7xk2q-worker-centralindia1-kd8vq Ready    worker                 29m   v1.33.5
care-prod-7xk2q-worker-centralindia2-p2wzn Ready    worker                 29m   v1.33.5
care-prod-7xk2q-worker-centralindia3-m9tfc Ready    worker                 29m   v1.33.5
```

---

## 5. Day Two: Entra ID, Scaling and Upgrades

#### Log in with Microsoft Entra ID

The kubeadmin user is for the first hour only. Register an app in Microsoft Entra ID, store its client secret in `openshift-config`, and add an OpenID Connect identity provider to the cluster OAuth resource.

```bash
oc create secret generic openid-client-secret-entra \
  --namespace openshift-config --from-literal=clientSecret="$ENTRA_CLIENT_SECRET"
oc apply -f oauth-entra.yaml
```

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: entra-id
      mappingMethod: claim
      type: OpenID
      openID:
        clientID: 6f1c2a4e-1b7d-4c39-9a2e-3d5f8b0c7e11
        clientSecret:
          name: openid-client-secret-entra
        issuer: https://login.microsoftonline.com/0b3c9d2e-5a41-4f6b-8e27-1c9a7d4f3b20/v2.0
        claims:
          preferredUsername:
            - upn
          name:
            - name
          email:
            - email
```

*Once Entra ID logins work and RBAC is in place, remove the kubeadmin secret so nobody shares that password.*

#### Scaling workers

ARO workers are managed by MachineSets in the `openshift-machine-api` namespace, one per availability zone. You scale them with `oc`, not by touching VMs in the portal.

```bash
oc get machinesets -n openshift-machine-api
oc scale machineset care-prod-7xk2q-worker-centralindia1 --replicas=2 -n openshift-machine-api
```

```plaintext
NAME                                    DESIRED   CURRENT   READY   AVAILABLE   AGE
care-prod-7xk2q-worker-centralindia1    1         1         1       1           3d
care-prod-7xk2q-worker-centralindia2    1         1         1       1           3d
care-prod-7xk2q-worker-centralindia3    1         1         1       1           3d
```

For the Monday morning booking rush, Vanya turned on the cluster autoscaler with a cap on total nodes and a MachineAutoscaler for each zone.

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  resourceLimits:
    maxNodesTotal: 12
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    unneededTime: 5m
---
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-centralindia1
  namespace: openshift-machine-api
spec:
  minReplicas: 1
  maxReplicas: 3
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: care-prod-7xk2q-worker-centralindia1
```

*maxNodesTotal counts control plane nodes too, so 12 here leaves room for 9 workers.*

#### Upgrades and credentials

You decide when the cluster upgrades, from the web console or with `oc adm upgrade`, picking from the versions ARO supports. If the cluster was created with a service principal, its secret expires, and `az aro update --refresh-credentials` rotates it before that happens. Newer ARO clusters can use managed identities instead, which removes that chore.

```bash
az aro get-versions --location centralindia -o table
oc adm upgrade
```

---

## 6. ARO Compared With the Alternatives

|  | Self managed OpenShift on Azure | ARO | AKS |
|---|---|---|---|
| Who runs the control plane | You | Microsoft and Red Hat SRE | Microsoft |
| Control plane VMs on your bill | Yes | Yes, in a locked managed group | No |
| OpenShift console, Routes, builds | Yes | Yes | No |
| Support | Red Hat, plus Azure for infrastructure | One ticket in the Azure portal | Microsoft |
| Uptime SLA | None from a vendor | 99.95% | Available on paid tiers |
| Best fit | Full control, custom installs | OpenShift teams standardised on Azure | Teams happy with plain Kubernetes |

---

## 7. Vanya's Migration, Step by Step

1. **Fix quota first:** request 100 DSv5 cores in Central India and register the four resource providers.
2. **Build the network:** a /22 VNet peered to the hub, with /23 master and worker subnets.
3. **Create a private cluster:** private API and ingress, reached through the existing site to site VPN.
4. **Wire identity:** Entra ID login, group RBAC per app team, then remove kubeadmin.
5. **Move apps:** export manifests from Git, swap storage classes to Azure Disk and Azure Files, test each app in a new project.
6. **Cut over:** switch DNS app by app over two weekends, keeping VMware read only until the lease ended.

> 💡 **What changed**
> 
> The third attempt took 41 minutes and did not fail. All fourteen apps were on ARO 23 days before the lease ran out, developers kept the same console and pipelines, and the first production incident was a support ticket in the Azure portal answered jointly instead of Vanya debugging etcd at night.

---

## 8. Common Myths

**✅ Pros**

- Reality: ARO is full OpenShift 4 with Operators, Routes and the web console.
- Reality: every node runs in your subscription, inside your VNet.
- Reality: changes go through the cluster API, because the managed group is locked.
- Reality: you still own identity, RBAC, network design, apps and upgrade timing.

**❌ Cons**

- Myth: ARO is just AKS with a Red Hat logo.
- Myth: ARO runs your workloads in a Microsoft owned subscription.
- Myth: subscription owners can tweak cluster VMs in the portal.
- Myth: a managed cluster leaves nothing for the platform team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not checking vCPU quota | Create fails within minutes | Check az vm list-usage and request 44 or more cores |
| Tiny worker subnet | Autoscaling stops when IPs run out | Use a /23 or larger for workers |
| Editing VMs in the managed group | Blocked by the deny assignment | Scale and change through MachineSets |
| Skipping the pull secret | Red Hat Operators missing in OperatorHub | Pass --pull-secret when creating |
| Ignoring service principal expiry | Cluster loses access to Azure APIs | Rotate with az aro update --refresh-credentials |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is ARO? | Managed OpenShift on Azure, jointly run by Microsoft and Red Hat, Azure billing, 99.95% SLA |
| Where do the nodes run? | All in your subscription, in a managed resource group with a deny assignment |
| What do you set up before az aro create? | Quota, resource providers, VNet with two subnets, pull secret |
| How do you scale workers? | MachineSets, MachineAutoscaler and ClusterAutoscaler, not portal VM edits |
| ARO or ROSA? | Which cloud the company is on, control plane location, billing and support path |

#### A weak answer and a strong one

> ARO is OpenShift on Azure that Microsoft manages for you.

> ARO is Azure Red Hat OpenShift, engineered and operated jointly by Microsoft and Red Hat with a 99.95% SLA. All nodes, including the three control plane VMs, run in our subscription inside a managed resource group locked by a deny assignment, so we scale through MachineSets and the autoscaler. Before creating it we check 44 or more cores of quota, register providers and prepare master and worker subnets. We still own Entra ID login, RBAC, networking and when upgrades happen.

The strong answer explains where things live, what blocks you and what you still own, which is what an interviewer is probing.

---

## 11. Try This Today

An ARO cluster is billed from the first hour, so practise the preparation for free.

- **Free Azure account:** sign up, open Cloud Shell and run `az aro get-versions --location centralindia -o table`.
- **Check quota:** run the `az vm list-usage` command from section 3 and work out how many cores a 3 master, 3 worker cluster needs.
- **Build the network:** create the resource group, VNet and two subnets from section 3, which cost nothing, then delete the group.
- **Practise OpenShift:** use the free Developer Sandbox for Red Hat OpenShift, deploy a sample app from the Developer catalog and scale it with `oc scale`, the same habit you will use on ARO.

---

## 12. Key Takeaways

- ARO is managed OpenShift on Azure, run jointly by Microsoft and Red Hat and billed on Azure.
- All nodes run in your subscription, inside a managed resource group locked by a deny assignment.
- Quota of at least 44 cores, four resource providers, two subnets and a pull secret come before az aro create.
- Scale with MachineSets and autoscalers, log in with Entra ID, and choose your own upgrade timing.
- Private API and ingress keep the cluster off the internet.
- Next up is **OpenShift Dedicated**, which shows Red Hat's own managed OpenShift offering, run on Google Cloud.
