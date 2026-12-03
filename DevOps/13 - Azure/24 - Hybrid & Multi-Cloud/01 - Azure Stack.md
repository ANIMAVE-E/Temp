# Azure Stack

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-stack

Vanya ran infrastructure for an auto parts manufacturer in Chakan, the industrial belt outside Pune. The plant made brake components for three car brands, and every part passed a camera based quality check on the line. Those cameras produced about 3 TB of images a day, and the line needed a pass or reject decision in under 50 milliseconds. The plant's internet link was 200 Mbps, and on a good day the round trip to Azure Central India was around 25 milliseconds before any processing.

Meanwhile, the 60 virtual machines that ran the plant's MES, SCADA historian and label printing lived on five Hyper-V hosts that were seven years old and out of warranty. The CIO had a simple instruction: "We are an Azure company now. Put the plant on Azure." Vanya searched for "Azure on premises", found the name Azure Stack, and almost signed a quote for the wrong product. Two hardware quotes later, the difference between them was more than 80 lakh rupees. This lesson is what Vanya learned before signing anything.

![Map of this topic. A black header node reads Azure Stack and points to six parts. The family, Hub, Local and Edge. Hands on commands, az cloud, PowerShell and Terraform. Picking the right one, by latency, data and connectivity. Stack at work, Vanya's factory floor. How Azure Local works, with Arc, the resource bridge and VMs. And interview questions, what they really ask.](../images/azure-azure-stack/1796034300972-680209335.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Stack Actually Is

> 💡 **In one line**
> 
> Azure Stack is Microsoft's family of products that run Azure services or Azure managed infrastructure on hardware in your own datacentre or edge site, so workloads that cannot move to the public cloud can still be built and operated the Azure way.

The biggest source of confusion is that Azure Stack is not one product. It is a family, and the names have changed over the years. Today it has three members: **Azure Stack Hub**, **Azure Local** (called Azure Stack HCI until Microsoft renamed it in late 2024) and **Azure Stack Edge**. Each solves a different problem, and choosing the wrong one wastes a lot of money.

This topic follows Azure Arc for a reason. Arc brings the Azure control plane to machines you already have. The Azure Stack family goes further and gives you Azure designed infrastructure, or even Azure services themselves, running on premises.

---

## 2. The Three Members of the Family

#### Azure Stack Hub

Azure Stack Hub is a small Azure region you own. It comes as an **integrated system** from hardware partners such as Dell, HPE and Lenovo, with 4 to 16 servers per scale unit. It runs its own local Azure Resource Manager, a user portal and an admin portal, and offers a subset of Azure services: virtual machines, storage accounts, virtual networks, Key Vault, and optional services such as App Service and Event Hubs. It can run fully **disconnected** from the internet, using AD FS for identity. That makes it a fit for defence, government and regulated labs that cannot touch the public cloud.

#### Azure Local

Azure Local is a hyperconverged infrastructure platform: compute, storage and networking on the same machines, using Hyper-V and Storage Spaces Direct. You buy validated hardware from the partner catalogue, from 1 up to 16 machines in a cluster. It is deployed and managed from the Azure portal through Azure Arc, and on it you run Arc VMs, AKS enabled by Azure Arc and Azure Virtual Desktop. Billing is per physical core per month on your Azure subscription. It expects regular connectivity to Azure for management and billing; Microsoft has been adding a disconnected operations option, so check its current status if that matters to you.

#### Azure Stack Edge

Azure Stack Edge is a Microsoft supplied appliance, rented monthly, for running compute close to where data is produced and for moving data into Azure Storage. Some models include GPUs for machine learning inference. Microsoft has retired several Edge hardware models over time, so check which ones are currently orderable before planning around it.

---

## 3. Picking the Right Member

![Decision diagram. A black node at the top asks, need Azure on your premises, start from the workload. It branches into three options. A white node, Azure Stack Hub, Azure services that can run disconnected, leading to an example, an air gapped defence or bank lab. A yellow node, Azure Local, VMs and AKS on your own hardware, leading to a yellow example, a factory or branch datacentre. A white node, Azure Stack Edge, a Microsoft supplied edge appliance, leading to an example, a remote site doing machine learning and data upload.](../images/azure-azure-stack/1796034301995-683553571.png)

*Start from the workload and its connectivity, not from the product name.*

|  | Azure Stack Hub | Azure Local | Azure Stack Edge |
|---|---|---|---|
| What it is | Your own mini Azure region | Hyperconverged cluster managed from Azure | Managed appliance at the edge |
| Hardware | Integrated system from an OEM | Validated machines from the catalogue | Supplied by Microsoft |
| Size | 4 to 16 servers per scale unit | 1 to 16 machines per cluster | Single device, can cluster some models |
| Control plane | Local Azure Resource Manager | Azure in the cloud through Arc | Azure portal |
| Disconnected | Fully supported | Needs regular sync; check current options | Needs connection |
| Typical workload | Cloud native apps in an air gapped site | VMs, AKS and VDI in a datacentre or plant | Inference and data transfer at remote sites |

Vanya's plant had internet, needed VMs plus containers for inference, and wanted to manage it all from the same Azure portal as the rest of the company. That pointed clearly at Azure Local. The expensive quote was for an Azure Stack Hub system, which would have added a separate local portal and a separate set of APIs the team did not need.

---

## 4. How Azure Local Works

On Azure Local, the cluster itself is registered with Azure through Arc. Each physical machine becomes an Arc enabled server, and a small appliance VM called the **Arc resource bridge** runs on the cluster. Azure uses a **custom location** to point at that bridge, so when you create a VM in the portal and pick the custom location, the request flows down to the cluster.

![Azure Local architecture, top to bottom. A white node, the Azure portal or az CLI, the same experience as the cloud. It points to a yellow node, Azure Resource Manager with the custom location chakan-cl. That points to a yellow node, the Arc resource bridge, a small VM on the cluster. That points to a black node, the Azure Local cluster with 3 machines running Hyper-V and Storage Spaces Direct. The cluster fans out to two white nodes: Arc VMs running MES and SCADA servers, and AKS on Azure Local running inference containers.](../images/azure-azure-stack/1796034303829-332870046.png)

*The portal is in the cloud, the workloads stay on the plant floor.*

After deployment, the resource group contains the pieces you just saw. Listing it with the az CLI shows them; your names will differ.

```bash
az resource list --resource-group rg-chakan-local --query "[].{name:name, type:type}" -o table
```

```plaintext
Name              Type
----------------  ------------------------------------------------
chakan-cluster    Microsoft.AzureStackHCI/clusters
CHK-NODE01        Microsoft.HybridCompute/machines
CHK-NODE02        Microsoft.HybridCompute/machines
CHK-NODE03        Microsoft.HybridCompute/machines
chakan-arcbridge  Microsoft.ResourceConnector/appliances
chakan-cl         Microsoft.ExtendedLocation/customLocations
lnet-plant-vlan2  Microsoft.AzureStackHCI/logicalNetworks
ubuntu2204-img    Microsoft.AzureStackHCI/marketplaceGalleryImages
```

On the cluster itself you still have Windows Server tools. These PowerShell commands, run on one of the machines, confirm that the nodes are up and the storage pool is healthy. The output below is from a three machine cluster; names and sizes will differ.

```powershell
Get-ClusterNode
Get-StoragePool -IsPrimordial $false |
  Select-Object FriendlyName, HealthStatus, @{n='SizeTB';e={[math]::Round($_.Size/1TB,1)}}
```

```plaintext
Name       State Type
----       ----- ----
CHK-NODE01 Up    Node
CHK-NODE02 Up    Node
CHK-NODE03 Up    Node

FriendlyName HealthStatus SizeTB
------------ ------------ ------
SU1_Pool     Healthy        46.6
```

---

## 5. Working With Azure Stack Hub From the CLI

Azure Stack Hub runs its own Resource Manager, so your tools must be told where it is. The az CLI does this with a registered cloud and an **API profile**. Hub supports older, stable API versions than public Azure, and the profile `2020-09-01-hybrid` pins the CLI to versions Hub understands. The endpoints below are the defaults for the Azure Stack Development Kit; a real Hub uses its own region and domain.

```bash
#!/usr/bin/env bash
set -euo pipefail

az cloud register \
  --name AzureStackUser \
  --endpoint-resource-manager "https://management.local.azurestack.external" \
  --suffix-storage-endpoint "local.azurestack.external" \
  --suffix-keyvault-dns ".vault.local.azurestack.external"

az cloud set --name AzureStackUser
az cloud update --profile 2020-09-01-hybrid
az login
az group create --name rg-test-lab --location local
```

*Point the az CLI at an Azure Stack Hub user endpoint, then create a resource group in the local region.*

Terraform has a separate `azurestack` provider for the same reason. Resource names start with `azurestack_` instead of `azurerm_`, and the provider is told which Resource Manager to talk to.

```hcl
terraform {
  required_providers {
    azurestack = {
      source  = "hashicorp/azurestack"
      version = "~> 1.0"
    }
  }
}

provider "azurestack" {
  features {}
  metadata_host = "management.local.azurestack.external"
}

resource "azurestack_resource_group" "lab" {
  name     = "rg-test-lab"
  location = "local"
}

resource "azurestack_virtual_network" "lab" {
  name                = "vnet-test-lab"
  address_space       = ["10.20.0.0/16"]
  location            = azurestack_resource_group.lab.location
  resource_group_name = azurestack_resource_group.lab.name
}

resource "azurestack_subnet" "app" {
  name                 = "snet-app"
  resource_group_name  = azurestack_resource_group.lab.name
  virtual_network_name = azurestack_virtual_network.lab.name
  address_prefix       = "10.20.1.0/24"
}
```

*main.tf for an Azure Stack Hub test lab. It passes terraform fmt and terraform validate.*

> **Note**
> 
> A template that works on public Azure does not automatically work on Hub. Check API versions, VM sizes and image availability on your Hub first. That is the whole point of API profiles.

---

## 6. Vanya's Plant, Done Properly

1. **Write the requirements first:** under 50 ms decisions, 3 TB a day of local images, 60 VMs, management from the Azure portal, internet available.
2. **Pick the member:** Azure Local, because the plant is connected and needs VMs plus containers.
3. **Size from the catalogue:** three validated machines with GPUs for inference, so one machine can fail without stopping the line.
4. **Deploy from Azure:** register the machines with Arc, run the cloud deployment wizard, let it create the resource bridge and custom location.
5. **Move the VMs:** migrate the 60 Hyper-V VMs in weekend waves, starting with label printing and ending with the historian.
6. **Run inference on AKS:** deploy the vision model as containers on AKS on Azure Local, and send only daily defect summaries of about 2 GB to Azure Storage.

> 💡 **What changed**
> 
> The images never left the plant, and the reject decision now takes about 18 ms on local GPUs. The VMs and the Kubernetes cluster show up in the same Azure portal as the company's cloud workloads. Vanya met the CIO's goal without fighting physics or the 200 Mbps link.

---

## 7. Common Myths

**✅ Pros**

- Reality: Azure Stack is a family of three products, each for a different job.
- Reality: Hub runs a subset of Azure services, often on older API versions.
- Reality: Azure Local is managed from the public Azure portal through Arc.
- Reality: Azure Stack HCI was renamed Azure Local; it is the same product line.

**❌ Cons**

- Myth: Azure Stack is one product you buy for any on premises need.
- Myth: everything available in public Azure also runs on Hub.
- Myth: Azure Local needs its own separate portal in your datacentre.
- Myth: Azure Stack HCI was discontinued and has no successor.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Buying Hub when only VMs are needed | Far higher cost and a second portal to run | Use Azure Local for VMs and AKS in a connected site |
| Using non validated hardware for Azure Local | Deployment fails or support is refused | Pick machines from the Azure Local catalogue |
| Reusing public Azure templates on Hub as is | Unsupported API versions and missing VM sizes | Use the hybrid API profile and test on Hub |
| Building a two machine cluster with no witness plan | One failure can take the cluster down | Configure a cloud or file share witness as documented |
| Treating Azure Local as fully offline | Management and billing stop working after long disconnection | Plan regular connectivity or check disconnected options |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Azure Stack? | A family: Hub, Local (formerly HCI) and Edge, each with a different job |
| Hub versus Azure Local? | Hub is a local Azure region that can run disconnected; Local is HCI managed from Azure through Arc |
| Why API profiles on Hub? | Hub supports older stable API versions; profiles pin tools to them |
| How are VMs created on Azure Local? | Portal or CLI, custom location, Arc resource bridge, cluster runs the VM |
| When would you not use the Stack family? | When latency, data residency and connectivity allow public Azure, which is simpler |

#### A weak answer and a strong one

> Azure Stack is Azure running in your own datacentre for hybrid cloud.

> Azure Stack is a family. Hub is a self contained Azure region from an OEM that can run fully disconnected, with its own Resource Manager and API profiles. Azure Local, formerly Azure Stack HCI, is a hyperconverged cluster managed from public Azure through Arc, running Arc VMs and AKS. Edge is a Microsoft supplied appliance. For a plant that needed 50 ms decisions on 3 TB of images a day, we chose a three machine Azure Local cluster.

The strong answer separates the three members, uses current names and ties the choice to real requirements.

---

## 10. Try This Today

Azure Local and Hub need real hardware, but you can explore both for free in about 30 minutes.

- **Read the hardware catalogue:** open the Azure Local solutions catalogue and compare two validated systems from different vendors.
- **Try the CLI setup:** run `az cloud list -o table` on your laptop, then register the ASDK cloud from Section 5 and see it appear. Switch back with `az cloud set --name AzureCloud`.
- **Validate the Terraform:** save the main.tf from Section 5 in an empty folder and run `terraform init -backend=false` and `terraform validate`.
- **Decide on paper:** write which family member fits a hospital with no internet in the operating theatre, a retail branch and a remote mine.

---

## 11. Key Takeaways

- Azure Stack is a family: Azure Stack Hub, Azure Local (formerly Azure Stack HCI) and Azure Stack Edge.
- Hub is your own Azure region that can run disconnected, with its own Resource Manager and API profiles.
- Azure Local is a hyperconverged cluster managed from public Azure through Arc, running Arc VMs and AKS.
- Pick the member from workload needs: latency, data volume, connectivity and what you must run.
- Tools need to know about Hub: az cloud register, the hybrid API profile and the azurestack Terraform provider.
- Next up is **Hybrid Networking**, which shows how to connect these on premises sites to Azure virtual networks safely and fast.
