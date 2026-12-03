# OpenShift on Azure

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-on-azure

Esha was a senior DevOps engineer at an insurance company in Pune. The company already paid for Microsoft 365 and had an enterprise agreement with Azure, so when the old data centre contract came up for renewal, the board picked Azure. Esha had six weeks to run the policy and claims platform, 35 services on OpenShift, in the Central India region, with no public endpoints and all outbound traffic through the company's Azure Firewall.

The first install died within ten minutes with a `QuotaExceeded` error. The subscription allowed only 10 vCPUs of the DSv5 family, and three control plane VMs alone needed 24. Two weeks after go live, on the last day of the month, 14 claims pods sat in Pending for 50 minutes while agents across Maharashtra waited. Every worker VM had hit its limit of attached data disks. Both problems were pure Azure, and neither was in the OpenShift tutorial Esha had followed.

![Map of this topic. At the top is OpenShift on Azure. Below it, six parts in two rows. First row: your options, self managed versus ARO. Before you install, service principal and quotas. install-config.yaml, private cluster in your own VNet. Second row: what it builds, resource group, load balancers and VMs. Storage on Azure, managed-csi and disk limits. Interview questions, what they really ask.](../images/openshift-openshift-on-azure/1796028490057-293301393.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift on Azure Really Means

> 💡 **In one line**
> 
> OpenShift on Azure means running Red Hat OpenShift Container Platform on Azure virtual machines in your subscription, where the installer creates the resource group, network pieces, load balancers and DNS records, and operators then manage Azure disks, load balancers and VMs for you.

| Option | Who builds it | Who runs it | Good fit |
|---|---|---|---|
| Self managed, installer provisioned (IPI) | openshift-install | Your team | Full control, custom networking |
| Self managed, user provisioned (UPI) | You, often with ARM templates from Red Hat docs | Your team | Strict change approval |
| Azure Red Hat OpenShift (ARO) | az aro create | Microsoft and Red Hat jointly | Teams that want a managed control plane |

ARO gets its own lesson later in this module. Here we cover self managed IPI, because it shows exactly which Azure resources sit under the cluster, and that knowledge carries straight over to ARO.

---

## 2. Before You Install: Identity, DNS and Quotas

- **A service principal:** an app identity in Microsoft Entra ID with the **Contributor** and **User Access Administrator** roles on the subscription. The installer needs the second role to assign roles to the identities it creates.
- **An Azure DNS zone:** for the base domain, in a resource group you name in install-config.yaml. A private cluster uses a private DNS zone that the installer creates.
- **vCPU quotas:** Azure has a regional total and a separate limit per VM family. Both must be high enough.
- **A pull secret and SSH key:** the same as on any other platform.

```bash
#!/usr/bin/env bash
set -euo pipefail
SUB_ID=$(az account show --query id -o tsv)
APP_ID=$(az ad sp create-for-rbac --name ocp-installer --role Contributor --scopes "/subscriptions/$SUB_ID" --query appId -o tsv)
az role assignment create --assignee "$APP_ID" --role "User Access Administrator" --scope "/subscriptions/$SUB_ID"
```

*Creates the installer's service principal and gives it the two roles. Run this once, with an account that can assign roles.*

Esha now runs a read only check before any install.

```bash
#!/usr/bin/env bash
set -euo pipefail
LOCATION=centralindia
az account show --query "{Subscription:name, Tenant:tenantId}" -o table
az network dns zone list --query "[].{Zone:name, Group:resourceGroup}" -o table
az vm list-usage --location "$LOCATION" --query "[?localName=='Total Regional vCPUs' || localName=='Standard DSv5 Family vCPUs'].{Name:localName, Used:currentValue, Limit:limit}" -o table
```

```plaintext
Subscription    Tenant
--------------  ------------------------------------
insure-prod     7c1f2a9e-4b3d-4e8a-9f61-2d5c8b0a1e47
Zone         Group
-----------  -------
example.com  dns-rg
Name                        Used    Limit
--------------------------  ------  -------
Total Regional vCPUs        4       100
Standard DSv5 Family vCPUs  0       10
```

This is what Esha's subscription showed before the first install; yours will differ. Three D8s_v5 control plane VMs need 24 vCPUs and three D4s_v5 workers need 12 more, plus a temporary bootstrap VM. The regional limit of 100 was fine, but the family limit of 10 was not. Esha requested 48 DSv5 vCPUs through the Quotas page in the portal, and the next install went through.

---

## 3. Writing install-config.yaml for a Private Cluster

The security team's rules shaped the file: an existing VNet owned by the network team, no public IPs, and egress through the firewall.

```yaml
apiVersion: v1
baseDomain: example.com
metadata:
  name: prod
controlPlane:
  name: master
  replicas: 3
  platform:
    azure:
      type: Standard_D8s_v5
      osDisk:
        diskSizeGB: 1024
        diskType: Premium_LRS
      zones: ["1", "2", "3"]
compute:
  - name: worker
    replicas: 3
    platform:
      azure:
        type: Standard_D4s_v5
        osDisk:
          diskSizeGB: 128
          diskType: Premium_LRS
        zones: ["1", "2", "3"]
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.20.0.0/16
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
platform:
  azure:
    region: centralindia
    cloudName: AzurePublicCloud
    baseDomainResourceGroupName: dns-rg
    networkResourceGroupName: network-rg
    virtualNetwork: insure-vnet
    controlPlaneSubnet: ocp-master-subnet
    computeSubnet: ocp-worker-subnet
    outboundType: UserDefinedRouting
publish: Internal
pullSecret: '{"auths":{"cloud.openshift.com":{"auth":"REDACTED"}}}'
sshKey: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample esha@laptop
```

*install-config.yaml for a private cluster in Central India, inside an existing VNet.*

- **zones:** Azure zones are just numbers, 1 to 3. Central India supports them, so control plane VMs land in three separate zones.
- **osDisk diskSizeGB 1024:** Red Hat recommends a large premium disk for control plane VMs because Azure disk IOPS grow with size, and etcd is very sensitive to slow disks.
- **networkResourceGroupName, virtualNetwork and subnets:** install into a VNet that already exists instead of letting the installer create one.
- **outboundType: UserDefinedRouting:** the installer does not set up outbound internet. Your route table must already send traffic to a firewall or NAT. The default, `Loadbalancer`, uses outbound rules on a public load balancer.
- **publish: Internal:** the API and apps get private IPs only, reachable from the corporate network or a VPN.

```bash
mkdir -p prod
cp install-config.yaml prod/
openshift-install create cluster --dir prod --log-level info
```

The first time, the installer asks for the subscription ID, tenant ID, client ID and client secret, and saves them to `~/.azure/osServicePrincipal.json`. Protect that file like a password. As on any platform, keep the `prod` directory: `openshift-install destroy cluster` needs `metadata.json` from it.

---

## 4. What the Installer Builds on Azure

![Architecture from top to bottom. Azure DNS holds the api and *.apps records and points to two load balancers: an internal load balancer for api-int on 6443 and the Machine Config Server on 22623, and a public load balancer for the API on 6443 and apps on 80 and 443. Both feed 3 control plane VMs in zones 1, 2 and 3, in yellow. The public load balancer also feeds worker VMs, one MachineSet per zone, in yellow. Both groups use Azure services at the bottom, in black: managed disks, Blob storage and Entra ID.](../images/openshift-openshift-on-azure/1796028490916-57907575.png)

*In a private cluster like Esha's, the API and apps frontends sit on internal load balancers instead.*

Almost everything lands in one resource group named after the infrastructure ID, for example `prod-4hq9t-rg`. That makes the cost of the cluster easy to read in Cost Management.

```bash
oc get infrastructure cluster -o jsonpath='{.status.platformStatus.type}{"\n"}{.status.platformStatus.azure.resourceGroupName}{"\n"}'
oc get machines -n openshift-machine-api
```

```plaintext
Azure
prod-4hq9t-rg
NAME                                    PHASE     TYPE              REGION         ZONE   AGE
prod-4hq9t-master-0                     Running   Standard_D8s_v5   centralindia   1      52m
prod-4hq9t-master-1                     Running   Standard_D8s_v5   centralindia   2      52m
prod-4hq9t-master-2                     Running   Standard_D8s_v5   centralindia   3      52m
prod-4hq9t-worker-centralindia1-x7kq2   Running   Standard_D4s_v5   centralindia   1      44m
prod-4hq9t-worker-centralindia2-m2c8w   Running   Standard_D4s_v5   centralindia   2      44m
prod-4hq9t-worker-centralindia3-r9t5p   Running   Standard_D4s_v5   centralindia   3      44m
```

Output from Esha's cluster on OpenShift 4.20; names will differ. Workers come from one MachineSet per zone, named after the region and zone number, and they scale with MachineAutoscaler exactly as on any other cloud.

| Piece | AWS | Azure |
|---|---|---|
| DNS | Route 53 | Azure DNS public and private zones |
| Load balancers | NLBs for the API | Azure Standard Load Balancers, public and internal |
| Default outbound | NAT gateway per zone | Load balancer outbound rules |
| Default storage class | gp3-csi (EBS) | managed-csi (Azure Disk) |
| Image registry storage | S3 bucket | Azure Blob Storage |
| Short lived credentials | Manual mode with AWS STS | Manual mode with Microsoft Entra Workload ID |
| Managed service | ROSA | ARO |

On Azure the Cloud Credential Operator usually runs in **passthrough** mode, sharing the installer's service principal with components. Security teams often prefer manual mode with Microsoft Entra Workload ID, set up with the `ccoctl` tool, so no client secret lives in the cluster.

---

## 5. Storage on Azure and the Data Disk Limit

```bash
oc get storageclass
```

```plaintext
NAME                    PROVISIONER          RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
azurefile-csi           file.csi.azure.com   Delete          Immediate              true                   2d
managed-csi (default)   disk.csi.azure.com   Delete          WaitForFirstConsumer   true                   2d
```

`managed-csi` creates Azure managed disks for ReadWriteOnce volumes. `azurefile-csi` creates Azure Files shares for ReadWriteMany. Each managed disk is attached to the VM that runs the pod.

![How a volume reaches a pod, in two rows. First row: a PVC is created with the managed-csi class. The pod is scheduled to a node in zone 2. The Azure Disk CSI driver creates a managed disk, in yellow. Second row: the disk is attached to the VM and counts toward the VM's data disk limit, in yellow. The kubelet mounts it into the pod. The pod is Running with its data on the disk, in black.](../images/openshift-openshift-on-azure/1796028491694-517786831.png)

*Every attached disk uses one of the VM's data disk slots, and the slots are fixed by VM size.*

This is what bit Esha at month end. Each Azure VM size has a maximum number of data disks: 8 for Standard_D4s_v5 and 16 for Standard_D8s_v5. The claims system used one small PVC per regional office, and the scheduler simply ran out of slots.

```bash
oc get csinode prod-4hq9t-worker-centralindia1-x7kq2 -o jsonpath='{.spec.drivers[?(@.name=="disk.csi.azure.com")].allocatable.count}{"\n"}'
```

```plaintext
8
```

And the event on one of the Pending pods:

```plaintext
0/6 nodes are available: 3 node(s) exceed max volume count, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }. preemption: 0/6 nodes are available: 6 Preemption is not helpful for scheduling.
```

Esha fixed it two ways. Workers moved to D8s_v5, one zone at a time, by changing the MachineSet and deleting old machines so replacements came up at the new size.

```bash
oc patch machineset prod-4hq9t-worker-centralindia1 -n openshift-machine-api --type merge -p '{"spec":{"template":{"spec":{"providerSpec":{"value":{"vmSize":"Standard_D8s_v5"}}}}}}'
oc delete machine prod-4hq9t-worker-centralindia1-x7kq2 -n openshift-machine-api
```

*Changing a MachineSet only affects new machines, so the old one is deleted. The Machine API drains it first.*

The small per office volumes moved to Azure Files, which do not use data disk slots. For the database, Esha added a zone redundant premium class where the region supports it, so the disk can attach in any zone.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: managed-premium-zrs
provisioner: disk.csi.azure.com
parameters:
  skuName: Premium_ZRS
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
reclaimPolicy: Delete
```

---

## 6. Esha's Platform, Done Properly

1. **Check quotas by family:** regional and DSv5 limits, raised a week before install.
2. **Agree the network first:** VNet, subnets, route table to the firewall, and allowed egress for Red Hat registries.
3. **Write install-config.yaml in Git:** zones 1 to 3, private publish, UserDefinedRouting.
4. **Use short lived credentials:** manual mode with Entra Workload ID for production.
5. **Size VMs for disks, not only CPU:** count PVCs per node against the data disk limit.
6. **Match storage to the workload:** managed-csi for most apps, ZRS for the database, Azure Files for shared and tiny volumes.

> 💡 **What changed**
> 
> The OpenShift skills were the same. What changed was reading the cluster as Azure resources: family quotas, firewall routes and per VM disk limits were planned up front. The next month end closed with zero Pending pods, and the whole cluster's spend showed up cleanly under one resource group.

---

## 7. Common Myths

**✅ Pros**

- Reality: self managed OpenShift runs well on Azure; ARO is one option, not the only one.
- Reality: Azure checks quotas per VM family as well as per region.
- Reality: pods can be Pending because a VM ran out of data disk slots, even with free CPU and memory.
- Reality: private clusters with your own VNet and firewall egress are a normal, documented setup.

**❌ Cons**

- Myth: the only way to run OpenShift on Azure is ARO.
- Myth: if the regional vCPU limit is high enough, the install will fit.
- Myth: Pending pods always mean the cluster needs more CPU or memory.
- Myth: OpenShift on Azure must have public endpoints to install.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only the regional vCPU quota | Install fails on the VM family limit | Check the family quota with az vm list-usage |
| Giving the service principal only Contributor | Role assignments fail during install | Add User Access Administrator too |
| UserDefinedRouting without a working route | Nodes cannot pull images and the install stalls | Test egress to Red Hat registries through the firewall first |
| Small VMs with many PVCs | Pods Pending with exceed max volume count | Size VMs by data disk limit or use Azure Files |
| Leaving osServicePrincipal.json on a laptop | A leaked secret gives subscription wide access | Store it in a vault and rotate it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Self managed OpenShift on Azure vs ARO? | Who builds and runs the control plane, support model, flexibility |
| What does the installer need on Azure? | Service principal with Contributor and User Access Administrator, DNS zone, family quotas |
| How do you build a private cluster? | publish Internal, existing VNet, outboundType UserDefinedRouting |
| Pods Pending with exceed max volume count? | Data disk limit per VM size; bigger VMs or Azure Files |
| How do you avoid client secrets in the cluster? | Manual mode with Microsoft Entra Workload ID via ccoctl |

#### A weak answer and a strong one

> OpenShift on Azure is OpenShift running on Azure VMs. You can install it with the installer or use ARO.

> Self managed IPI on Azure needs a service principal with Contributor and User Access Administrator, an Azure DNS zone and family level vCPU quota. For our private cluster in Central India we used an existing VNet, publish Internal and UserDefinedRouting through Azure Firewall. Our month end outage came from the data disk limit, so we moved workers to D8s_v5 and small volumes to Azure Files.

The strong answer shows both the setup and a real Azure specific failure, which is exactly what interviewers probe.

---

## 10. Try This Today

You can do all of this on a free Azure account in about 30 minutes without creating a cluster.

- **Check quotas:** run `az vm list-usage --location centralindia -o table` and find the DSv5 family line.
- **Read the schema:** download `openshift-install` and run `openshift-install explain installconfig.platform.azure`.
- **Write the file:** write a private cluster install-config.yaml like Esha's and lint it with yamllint.
- **Look up disk limits:** find the max data disks for D4s_v5 and D8s_v5 in the Azure VM size docs and note them down.

---

## 11. Key Takeaways

- OpenShift on Azure can be self managed (IPI or UPI) or managed (ARO).
- The installer needs a service principal with Contributor and User Access Administrator, an Azure DNS zone and enough vCPU quota per VM family.
- Private clusters use publish Internal, an existing VNet and outboundType UserDefinedRouting.
- managed-csi is the default storage class, and every attached disk uses one of the VM's fixed data disk slots.
- Next up is **OpenShift on Google Cloud**, which shows the same installer on GCP with projects, Cloud DNS and persistent disks.
