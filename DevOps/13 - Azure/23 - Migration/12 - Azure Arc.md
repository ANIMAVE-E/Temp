# Azure Arc

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-arc

Samar was the platform engineer at a retail chain headquartered in Pune, with 310 stores across Maharashtra and Karnataka. The company ran 140 Linux and Windows servers in its own Pune datacentre and another 38 virtual machines on AWS in Mumbai, inherited when it bought a smaller grocery brand. A move to Azure was planned, but over 18 months, not overnight.

Then the card payments auditor arrived. For PCI DSS, the auditor wanted the patch status and owner of every server that touched payment data, within 48 hours. Samar spent three days jumping between vCenter, the AWS console, two Excel sheets and SSH sessions. The final report was late, and it listed 11 servers nobody could name an owner for. The fine for repeating that finding next year could run into lakhs of rupees. Samar needed one place to see and govern every server, without first migrating all 178 of them.

![Map of this topic. A black header node reads Azure Arc and points to six parts. What Arc is, the Azure control plane anywhere. Onboarding a server, with azcmagent connect. What it manages, servers, Kubernetes and SQL. Kubernetes and GitOps, Samar's warehouse clusters. How it connects, the agent and outbound port 443. And interview questions, what they really ask.](../images/azure-azure-arc/1796034123986-967715329.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Arc Actually Is

> 💡 **In one line**
> 
> Azure Arc extends the Azure control plane to machines and Kubernetes clusters that run outside Azure, so on premises servers, other clouds and edge sites show up as normal Azure resources you can tag, secure, patch and govern with the same tools.

The key word is **control plane**. Arc does not move a workload anywhere. A server in the Pune datacentre keeps running on the same hardware, with the same IP address. What changes is that Azure Resource Manager now has a resource that represents it, with a resource ID, a resource group, tags, role based access control and a system assigned managed identity.

Once that resource exists, the services that work on Azure resources start working on it too: Azure Policy, Azure Update Manager, Microsoft Defender for Cloud, Azure Monitor and Azure Resource Graph. That is why Arc sits in the migration module. Many teams use it to get visibility and governance on day one, then migrate in waves while everything is already tagged and monitored.

---

## 2. What Arc Can Manage

Arc is a family of capabilities, each with its own resource type. These are the ones a DevOps engineer meets most often.

| Arc capability | Resource type | What you get |
|---|---|---|
| Arc enabled servers | Microsoft.HybridCompute/machines | Inventory, tags, RBAC, policy, patching, extensions, managed identity |
| Arc enabled Kubernetes | Microsoft.Kubernetes/connectedClusters | Any CNCF conformant cluster in the portal, GitOps with Flux, policy, monitoring |
| SQL Server enabled by Arc | Microsoft.AzureArcData/sqlServerInstances | Inventory of SQL instances, best practice checks, licence tracking |
| Arc enabled VMware vSphere and SCVMM | VMs exposed through a resource bridge | Create and manage on premises VMs from Azure |
| Azure Local (formerly Azure Stack HCI) | Clusters registered through Arc | Run Azure managed VMs and AKS on your own hardware |

Pricing matters when you pitch Arc to a manager. The core features for Arc enabled servers, like inventory, tags, RBAC and Resource Graph, carry no extra charge. Services you switch on, such as Update Manager, Defender for Servers, machine configuration and log ingestion into Azure Monitor, are billed per server or per GB. Check the current pricing page before you promise a number.

---

## 3. How Arc Works Under the Hood

For servers, everything runs through one piece of software: the **Azure Connected Machine agent**, managed with the `azcmagent` command. On Linux it runs as three services: `himdsd` (the hybrid instance metadata service, which holds the identity), `gcad` (guest configuration for policy) and `extd` (which installs and updates extensions).

![Architecture of an Arc enabled server, top to bottom. A white node for a server in the Pune datacentre running Ubuntu, RHEL or Windows points to a yellow node for the Connected Machine agent, which handles identity, policy and extensions. The agent connects over outbound HTTPS on port 443 to a yellow node for Azure Resource Manager, which holds the HybridCompute machine resource. Resource Manager fans out to three white nodes: Azure Policy for tags and machine configuration, Update Manager for patch assessment, and Azure Monitor for logs through the Azure Monitor Agent extension.](../images/azure-azure-arc/1796034124667-126250876.png)

*The agent only makes outbound calls. Azure never needs an inbound port to your datacentre.*

- **Outbound only:** the agent talks to Azure over HTTPS on port 443. No inbound firewall rule, no VPN required. A proxy or Azure Private Link (through an Arc Private Link Scope) also works.
- **Heartbeat:** the agent checks in every few minutes. If Azure stops hearing from it, the resource shows as *Disconnected*, but the server itself keeps running normally.
- **Managed identity:** each Arc server gets a system assigned identity, so scripts on the box can read Key Vault secrets without storing passwords.
- **Extensions:** the same VM extension model as Azure VMs: Azure Monitor Agent, Defender for Endpoint, Custom Script and others.

---

## 4. Onboarding a Server

Before onboarding, register the resource providers once per subscription and create a service principal that can only onboard machines. The built in role **Azure Connected Machine Onboarding** exists exactly for this.

```bash
az provider register --namespace Microsoft.HybridCompute
az provider register --namespace Microsoft.GuestConfiguration
az provider register --namespace Microsoft.HybridConnectivity
az provider register --namespace Microsoft.AzureArcData

az ad sp create-for-rbac \
  --name arc-onboarding-pune \
  --role "Azure Connected Machine Onboarding" \
  --scopes /subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-arc-onprem
```

*Register providers, then create a narrowly scoped service principal for onboarding.*

Samar's team pushed this script to every Linux server through the existing Ansible setup. It downloads the agent installer from Microsoft, installs it and connects the machine with tags. Secrets come from environment variables, never from the script file.

```bash
#!/usr/bin/env bash
set -euo pipefail

RESOURCE_GROUP="rg-arc-onprem"
LOCATION="centralindia"
TENANT_ID="00000000-0000-0000-0000-000000000000"
SUBSCRIPTION_ID="11111111-1111-1111-1111-111111111111"
SP_ID="${ARC_SP_ID:?set ARC_SP_ID}"
SP_SECRET="${ARC_SP_SECRET:?set ARC_SP_SECRET}"

curl -sSL -o /tmp/install_linux_azcmagent.sh https://gbl.his.arc.azure.com/azcmagent-linux
sudo bash /tmp/install_linux_azcmagent.sh

sudo azcmagent connect \
  --service-principal-id "$SP_ID" \
  --service-principal-secret "$SP_SECRET" \
  --tenant-id "$TENANT_ID" \
  --subscription-id "$SUBSCRIPTION_ID" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --cloud "AzureCloud" \
  --tags "Datacenter=Pune,Env=Prod,Owner=retail-platform"
```

*onboard-arc.sh: install the Connected Machine agent and connect the server to a resource group in Central India.*

Before running it on 140 servers, check that the network path is open, then confirm the result. `azcmagent check` tests the endpoints the agent needs, and `azcmagent show` prints the agent status. On an Ubuntu 22.04 server the output looks like this (trimmed); your IDs, version and timestamps will differ.

```bash
sudo azcmagent check --location centralindia
sudo azcmagent show
```

```plaintext
Resource Name                           : pune-db-07
Resource Group Name                     : rg-arc-onprem
Resource Namespace                      : Microsoft.HybridCompute
Subscription ID                         : 11111111-1111-1111-1111-111111111111
Location                                : centralindia
Cloud                                   : AzureCloud
Agent Status                            : Connected
Agent Last Heartbeat                    : 2026-11-30T06:12:44Z
Agent Logfile                           : /var/opt/azcmagent/log/himds.log
Dependent Service Status
  Agent Service (himds)                 : running
  GC Service (gcad)                     : running
  Extension Service (extd)              : running
```

> **Note**
> 
> Do not install the Connected Machine agent on an Azure VM. Azure VMs are already Azure resources, and Microsoft supports Arc on them only for special testing setups. Arc is for machines outside Azure.

---

## 5. Governing Arc Servers From Azure

This is where Arc pays for itself. Every tool below treats `pune-db-07` exactly like an Azure VM.

#### Enforce owner tags with Azure Policy

The 11 ownerless servers were Samar's biggest audit finding. The built in policy *Require a tag on resources* blocks new resources without an Owner tag in the Arc resource group.

```bash
az policy assignment create \
  --name require-owner-tag \
  --scope /subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-arc-onprem \
  --policy 871b6d14-10aa-478d-b590-94f262ecfa99 \
  --params '{"tagName": {"value": "Owner"}}'
```

#### Ask one question about every server

Azure Resource Graph queries all resources across subscriptions in seconds. This query counts Arc servers by connection status.

```bash
az graph query -q "resources | where type =~ 'microsoft.hybridcompute/machines' | extend status = tostring(properties.status) | summarize servers = count() by status" \
  --query "data[].{Status:status, Servers:servers}" -o table
```

```plaintext
Status        Servers
------------  ---------
Connected     174
Disconnected  4
```

#### Check patches without logging in

```bash
az connectedmachine assess-patches \
  --resource-group rg-arc-onprem \
  --name pune-db-07 \
  --query "{status:status, reboot:rebootPending, patches:availablePatchCountByClassification}"
```

```plaintext
{
  "patches": {
    "critical": 2,
    "other": 31,
    "security": 9
  },
  "reboot": false,
  "status": "Succeeded"
}
```

Install the Azure Monitor Agent as an extension, and logs from the Pune servers land in the same Log Analytics workspace as the cloud VMs.

```bash
az connectedmachine extension create \
  --resource-group rg-arc-onprem \
  --machine-name pune-db-07 \
  --location centralindia \
  --name AzureMonitorLinuxAgent \
  --publisher Microsoft.Azure.Monitor \
  --type AzureMonitorLinuxAgent
```

---

## 6. Arc Enabled Kubernetes and GitOps

The chain also ran small k3s clusters in 6 warehouses for stock scanning apps. Each was configured by hand, and they had drifted apart. Arc enabled Kubernetes connects any CNCF conformant cluster (k3s, kubeadm, OpenShift, EKS, GKE) using your kubeconfig. It installs a set of agents into the `azure-arc` namespace, and they too only make outbound connections.

```bash
az extension add --name connectedk8s
az connectedk8s connect --name k3s-nashik-wh-01 --resource-group rg-arc-k8s --location centralindia
kubectl get pods -n azure-arc
```

On a k3s cluster the pod list looks like this (trimmed); pod name suffixes will differ.

```plaintext
NAME                                         READY   STATUS    RESTARTS   AGE
clusterconnect-agent-6f7d9c8b7d-mz4tw        3/3     Running   0          6m
clusteridentityoperator-5d8f7b9c6-9plqv      2/2     Running   0          6m
config-agent-7b5c9d8f4-hh2rk                 2/2     Running   0          6m
extension-manager-5f6c7d8b9-qw2zk            3/3     Running   0          6m
metrics-agent-68d9c7f5b6-r8tnm               2/2     Running   0          6m
resource-sync-agent-7c8d9f6b5-kp4ls          2/2     Running   0          6m
```

Now the drift problem. A Flux configuration created from Azure installs the Flux extension and keeps every warehouse cluster in sync with one Git repository.

```bash
az k8s-configuration flux create \
  --resource-group rg-arc-k8s \
  --cluster-name k3s-nashik-wh-01 \
  --cluster-type connectedClusters \
  --name warehouse-baseline \
  --namespace flux-system \
  --scope cluster \
  --url https://github.com/example-retail/warehouse-gitops \
  --branch main \
  --kustomization name=baseline path=./clusters/warehouses prune=true
```

![GitOps flow on an Arc enabled cluster in two rows. First row, left to right: a white node, you run az k8s-configuration flux. A white node, Azure stores the Flux configuration. A yellow node, config-agent pulls it into the cluster. Second row: a yellow node, Flux controllers pull the Git repo, then a black node, the warehouse cluster matches Git.](../images/azure-azure-arc/1796034125497-316313806.png)

*Azure holds the desired configuration. The cluster pulls it, so no inbound access to the warehouse is needed.*

---

## 7. Samar's Audit, Done Properly

Here is how the team rolled Arc out over four weeks, with no server migrated and no inbound firewall change.

1. **Prepare:** register the providers, create `rg-arc-onprem` and an onboarding service principal scoped to it.
2. **Test the network:** run `azcmagent check` on five servers, open outbound 443 to the Arc endpoints through the proxy.
3. **Onboard in waves:** 20 non production servers first, then the rest through Ansible, then the 38 AWS VMs with the same script.
4. **Tag and enforce:** add Datacenter, Env and Owner tags, assign the Owner tag policy.
5. **Patch and watch:** turn on periodic assessment in Update Manager and install Azure Monitor Agent through policy.
6. **Report:** save Resource Graph queries for owner, OS and missing patches as a workbook the auditor can read.

> 💡 **What changed**
> 
> The servers did not move and nobody rewrote an app. Samar gave every machine an identity in Azure Resource Manager, and the existing Azure tools did the rest. The next audit report took 10 minutes, and the ownerless server count was zero because policy no longer allowed one.

---

## 8. Common Myths

**✅ Pros**

- Reality: Arc manages machines where they are; migration is a separate step with Azure Migrate.
- Reality: the agent only needs outbound HTTPS on port 443, through a proxy or Private Link if required.
- Reality: Arc works with servers on AWS, Google Cloud, VMware and bare metal.
- Reality: core inventory and governance are free; you pay for add on services you switch on.

**❌ Cons**

- Myth: Azure Arc moves your servers into Azure.
- Myth: you need a site to site VPN before using Arc.
- Myth: Arc only works for Windows servers in your own datacentre.
- Myth: every Arc connected server carries a big monthly licence fee.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Onboarding with a personal admin account | Scripts break when that person leaves, and the account has far too much power | Use a service principal with the Azure Connected Machine Onboarding role |
| Hardcoding the secret in the script | The secret leaks through Git or shell history | Pass it through environment variables or a vault, and rotate it after onboarding |
| Skipping azcmagent check | Half the fleet fails behind the proxy | Test connectivity on a few servers first |
| Installing the agent on Azure VMs | Unsupported setup, duplicate resources | Use Arc only for machines outside Azure |
| Onboarding without tags | You recreate the ownerless server problem in Azure | Pass --tags at connect time and enforce them with policy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Azure Arc? | Extends the Azure control plane to non Azure resources; workloads stay where they run |
| How does an Arc server talk to Azure? | Connected Machine agent, outbound HTTPS 443, proxy or Private Link, no inbound ports |
| What happens if the connection drops? | Resource shows Disconnected, the server keeps running, policies and extensions resume on reconnect |
| How do you onboard 500 servers? | Service principal with the onboarding role, script through Ansible or Configuration Manager, tags at connect |
| What does Arc add for Kubernetes? | Connected clusters in Azure, Flux GitOps, Azure Policy, monitoring for clusters anywhere |

#### A weak answer and a strong one

> Azure Arc is used to connect on premises servers to Azure so we can manage them.

> Arc projects machines and clusters outside Azure into Azure Resource Manager. The Connected Machine agent gives each server a resource ID and managed identity over outbound 443, so Azure Policy, Update Manager and Resource Graph work on it like any VM. We onboarded 178 servers from our datacentre and AWS with a scoped service principal, enforced Owner tags with policy and cut our audit report from three days to ten minutes.

The strong answer explains the mechanism, names the agent and the network path, and finishes with a measurable result.

---

## 11. Try This Today

You can onboard a real machine in about 30 minutes on an Azure free account, because core Arc server features carry no charge.

- **Create a local Linux VM:** on a Mac run `multipass launch --name arclab 22.04`, or use WSL or VirtualBox on Windows. Do not use an Azure VM.
- **Generate the script:** in the portal, open Azure Arc, choose Add a single server, pick Linux and copy the generated script.
- **Run and verify:** run the script inside the VM, then `sudo azcmagent show` and confirm *Connected*.
- **Govern it:** add an Owner tag, run the Resource Graph query from Section 5, then delete the resource and run `sudo azcmagent disconnect` when done.

---

## 12. Key Takeaways

- Azure Arc brings the Azure control plane to servers and clusters outside Azure without moving them.
- The Connected Machine agent needs only outbound HTTPS on port 443 and gives each server a resource ID and managed identity.
- Onboard at scale with a service principal holding the Azure Connected Machine Onboarding role, and add tags at connect time.
- Policy, Update Manager, Monitor and Resource Graph then work on Arc servers just like on Azure VMs.
- Arc enabled Kubernetes plus Flux keeps clusters anywhere in sync with Git.
- Next up is **Azure Stack**, which goes one step further and runs Azure services on hardware inside your own datacentre.
