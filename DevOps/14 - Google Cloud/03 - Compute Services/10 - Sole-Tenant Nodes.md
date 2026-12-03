# Sole-Tenant Nodes

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-sole-tenant-nodes

Imagine your company runs enterprise software licensed per physical CPU core with a strict rule that the hardware cannot be shared with any other customer. A normal Compute Engine VM sharing a host with other tenants cannot satisfy that requirement at all.

A sole tenant node solves this by dedicating an entire physical host machine to your project alone. No other customer's workload ever runs on that same hardware giving you real physical isolation rather than just logical isolation.

This topic covers what a sole tenant node really provides how VMs get placed on one and when the extra isolation is truly worth the extra cost.

![A sole tenant node dedicates an entire physical host to one project letting multiple VMs share it without ever sharing hardware with another customer](../images/gcp-sole-tenant-nodes/1786802642509-308959671.png)

*A sole tenant node dedicates an entire physical host to one project letting multiple VMs share it without ever sharing hardware with another customer*

---

## 1. Core Concepts

A handful of core ideas explain what a sole tenant node really guarantees and how it differs from a normal VM.

### 1.1 What sole tenancy really guarantees

A sole tenant node guarantees that the underlying physical host machine runs only your organization's VMs which matters specifically for hardware level isolation requirements rather than the network or IAM isolation covered elsewhere.

### 1.2 Node templates and node groups

A node template defines the physical machine type for a sole tenant host while a node group manages a pool of hosts built from that template letting a team provision dedicated capacity consistently.

### 1.3 How individual VMs get placed onto a node

A VM can be explicitly assigned to a specific sole tenant node or allowed to automatically place onto any available node within a node group depending on how much control a team needs over exact placement.

### 1.4 Affinity and anti affinity labels

Node affinity labels can require or forbid a VM from placing on nodes carrying specific labels letting a team express placement rules like keeping two specific VMs on separate nodes for redundancy.

### 1.5 Why software licensing is the most common driver

Enterprise software licensed per physical core or socket is the single most common reason a team reaches for sole tenant nodes since the license terms specifically require dedicated hardware.

### 1.6 Compliance requirements as the second common driver

A regulatory framework in industries like finance or government sometimes mandates demonstrable physical hardware separation from other tenants which sole tenant nodes provide as concrete verifiable proof.

### 1.7 Moving an existing VM onto a sole tenant node

An already running standard VM can be migrated onto a sole tenant node group after the fact letting a team adopt dedicated hardware for a workload that started out on shared infrastructure.

### 1.8 The catalog of available node types

GCP offers a set of predefined node types each with a fixed number of physical cores and memory giving a team a menu of dedicated host sizes to choose from when building a node template.

### 1.9 How this differs from confidential VM

Confidential VM covered earlier in this course protects data in use through encryption while sole tenancy protects through physical hardware separation so the two solve truly different threat models.

| Concept | Purpose |
|---|---|
| Node template | Defines the physical machine type for a dedicated host |
| Node group | Manages a pool of hosts built from a template |
| Node affinity | Controls which node a specific VM places onto |

---

## 2. How It Works

Setting up sole tenant capacity for a licensing sensitive workload follows a repeatable process.

> 💡 **Setting up sole tenant nodes for a licensed workload**
> 
> Create a node template matching the physical machine type the workload needs.Create a node group from that template with the number of dedicated hosts required.Create VMs with node affinity targeting that specific node group.Confirm the licensing vendor's requirements are satisfied by the resulting placement.Monitor host utilization to confirm dedicated capacity is not sitting mostly idle.

### 2.1 Planning how many VMs fit on one node

Since billing is per physical host rather than per VM packing multiple VMs efficiently onto each dedicated node directly determines whether sole tenancy remains cost reasonable for a given workload.

### 2.2 Validating the placement satisfies the licensing terms

After VMs are placed a team should confirm with the licensing vendor or their own compliance documentation that the resulting dedicated hardware setup truly satisfies the original contractual requirement.

### 2.3 Documenting the decision to use sole tenant nodes

Writing down exactly which requirement drove the decision to use sole tenant nodes for a specific workload saves a future engineer from having to rediscover the reasoning during a later cost review.

---

## 3. Architecture

A typical sole tenant architecture pairs a dedicated node group with the same VPC and IAM patterns used everywhere else in a project.

![A node template defines the shape of every host a node group provisions giving a team a consistent pool of dedicated capacity](../images/gcp-sole-tenant-nodes/1786802643025-987242949.png)

*A node template defines the shape of every host a node group provisions giving a team a consistent pool of dedicated capacity*

### 3.1 Running sole tenant and standard VMs side by side

Most companies only put the specific licensed workload on sole tenant nodes while everything else continues running on standard shared host VMs keeping cost reasonable across the rest of the fleet.

### 3.2 Controlling when host maintenance events happen

A sole tenant node group can define a maintenance policy controlling when Google performs host level maintenance letting a team schedule it during a known low traffic window rather than at an unpredictable time.

### 3.3 Placing node groups across multiple zones for resilience

A team running a licensed workload that also needs high availability typically provisions node groups in more than one zone spreading dedicated hosts the same way a regional managed instance group spreads standard VMs.

### 3.4 Combining node groups with instance templates

An instance template covered earlier in this module can include node affinity settings letting a team standardize how new VMs land on a specific dedicated node group consistently.

### 3.5 Baking sole tenancy into a landing zone template

A company with a recurring licensing requirement across many projects can bake a standard node template and group configuration into their landing zone so every new project inherits the same dedicated hardware pattern automatically.

---

## 4. Key Features

- Guarantees no other customer's workload ever shares the physical host
- Node affinity labels give fine grained control over exact VM placement
- Configurable maintenance windows for predictable host level maintenance timing
- Works with the same instance templates and images covered in earlier topics

### 4.1 An option to overcommit CPU on a dedicated host

A sole tenant node can optionally allow CPU overcommitment letting more VMs pack onto one host than the raw core count would strictly allow for workloads that do not need guaranteed full core access at all times.

### 4.2 Autoscaling a node group's host count

A node group itself can be configured to automatically add hosts as demand for dedicated capacity grows though this scaling happens on a slower timeline than standard VM autoscaling since new hardware needs to be provisioned.

### 4.3 Live migration between hosts within the same node group

A VM can live migrate between different physical hosts within the same node group during maintenance keeping it within the sole tenancy boundary the whole time rather than ever touching shared infrastructure.

---

## 5. Hands-on / CLI

Setting up sole tenant nodes from the CLI follows a short consistent set of commands.

### 5.1 Creating a node template

```bash
# Creates a node template defining the dedicated host's machine type
gcloud compute sole-tenancy node-templates create licensed-template \
  --node-type=n2-node-80-640 \
  --region=us-central1
```

### 5.2 Creating a node group from the template

```bash
# Creates a node group with two dedicated hosts from the template
gcloud compute sole-tenancy node-groups create licensed-nodes \
  --node-template=licensed-template \
  --target-size=2 \
  --zone=us-central1-a
```

### 5.3 Creating a VM targeting the node group

```bash
# Creates a VM with node affinity targeting the dedicated node group
gcloud compute instances create licensed-app-1 \
  --zone=us-central1-a \
  --node-group=licensed-nodes \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

### 5.4 Listing existing node groups and their utilization

```bash
# Lists node groups showing how many VMs are currently placed on each
gcloud compute sole-tenancy node-groups list --zones=us-central1-a
```

### 5.5 Setting a maintenance window for a node group

```bash
# Configures a maintenance window scheduling host maintenance during low traffic hours
gcloud compute sole-tenancy node-groups update licensed-nodes \
  --zone=us-central1-a \
  --maintenance-window-start-time=02:00
```

### 5.6 Resizing a node group's host count

```bash
# Increases the number of dedicated hosts in the node group
gcloud compute sole-tenancy node-groups resize licensed-nodes \
  --zone=us-central1-a \
  --size=4
```

---

## 6. IAM & Security

Sole tenant nodes provide hardware isolation specifically but still rely on the same IAM and network security practices covered throughout this course.

### 6.1 Hardware isolation is separate from access isolation

A sole tenant node keeps hardware physically dedicated but does nothing on its own to restrict who inside the organization can access the VMs running there which still depends entirely on IAM covered earlier in this course.

### 6.2 Restricting who can create and manage node groups

Limiting who can create or modify sole tenant node groups prevents an unreviewed change from silently affecting a workload with strict licensing or compliance requirements riding on that dedicated hardware.

- Document exactly which compliance or licensing requirement justifies each node group
- Review sole tenant node usage periodically to confirm it is still truly required

### 6.3 Auditing which VMs sit on which dedicated node

Periodically reviewing exactly which VMs are placed on each sole tenant node confirms only the intended licensed workload is consuming that expensive dedicated capacity rather than something unrelated.

### 6.4 Requiring approval before creating a new node group

Given the meaningful extra cost a node group represents some organizations require a documented approval step before a new sole tenant node group can be created in any project.

---

## 7. Networking

A VM running on a sole tenant node uses exactly the same VPC networking as any other Compute Engine instance.

### 7.1 No special networking configuration needed

Sole tenancy affects only where a VM's compute runs physically and has no bearing on its network configuration which follows the same VPC subnet and firewall rules covered throughout this course.

### 7.2 Keeping network policy consistent regardless of tenancy

A team should apply the same firewall and network segmentation policy to VMs on sole tenant nodes as everywhere else since physical isolation says nothing about network level access control.

---

## 8. Scaling & Availability

Scaling sole tenant capacity requires more deliberate planning than scaling a standard managed instance group.

### 8.1 Growing a node group as demand increases

A node group's target size can be increased to add more dedicated hosts though this happens on a slower more deliberate timeline than autoscaling a standard fleet since dedicated hardware provisioning is not instant.

### 8.2 What happens if a dedicated host itself fails

A physical host failure still affects every VM placed on that specific node so spreading a licensed workload across multiple dedicated hosts rather than one large one is the real way to build resilience here.

### 8.3 Planning headroom for a growing licensed workload

A licensed workload expected to grow should have its node group sized with reasonable headroom in mind since provisioning additional dedicated hosts takes noticeably longer than scaling a standard fleet.

---

## 9. Pricing & Cost Optimization

Sole tenant nodes cost meaningfully more than standard shared VMs since a team is paying for an entire dedicated physical host rather than a slice of one.

### 9.1 Why packing VMs efficiently matters so much here

Because billing is per host rather than per VM leaving a dedicated host mostly empty wastes real money so a team should size node groups carefully against the exact workload that truly needs dedicated hardware.

### 9.2 Combining committed use discounts with sole tenancy

A committed use discount covered in the next topic can apply to sole tenant nodes too helping offset some of the extra cost that comes with dedicating an entire physical host.

---

## 10. Monitoring & Troubleshooting

Debugging a placement issue on a sole tenant node usually comes down to checking affinity labels and available capacity on the target node group.

### 10.1 Debugging a VM that fails to place onto a node group

A VM creation failing to find a matching node usually means the node group has run out of capacity or the requested machine type does not fit within what the node template really supports.

- Check node group utilization before assuming a networking or IAM problem
- Confirm affinity labels on the VM request match labels present on the target node group

> **Common beginner mistake**
> 
> Provisioning a sole tenant node group far larger than the licensed workload really needs is a common mistake that leaves expensive dedicated capacity sitting mostly idle.

### 10.2 Tracking real host utilization over time

Watching CPU and memory utilization across every VM on a dedicated node over time reveals whether the host is really being used efficiently or whether the node group could reasonably shrink.

---

## 11. Real-World Use Cases

Enterprises running licensed database software with per core licensing terms rely on sole tenant nodes specifically to satisfy that licensing model's hardware dedication requirement.

Government and defense contractors under strict compliance mandates sometimes require physical hardware isolation as a contractual requirement that only sole tenant nodes can satisfy.

Financial institutions running workloads under a regulatory framework demanding demonstrable hardware separation from other tenants use sole tenant nodes as concrete evidence during an audit.

Companies migrating a legacy on premises system with hardware bound licensing to the cloud use sole tenant nodes as the direct cloud equivalent of the dedicated physical server they are moving away from.

Healthcare companies handling especially sensitive patient data sometimes adopt sole tenant nodes as an extra layer of physical assurance alongside the standard encryption and access controls already in place.

---

## 12. Common Mistakes

A few mistakes repeat often when teams start using sole tenant nodes.

- Reaching for sole tenant nodes when the real requirement was IAM or network isolation instead
- Provisioning far more dedicated capacity than the licensed workload truly needs
- Forgetting to plan a maintenance window leaving host maintenance to happen unpredictably
- Never revisiting whether the original licensing requirement driving this choice still applies
- Placing an entire licensed workload on a single dedicated host with no failure redundancy

Sole tenant nodes exist for the narrow but real case where hardware level isolation is a hard requirement and understanding that narrow scope keeps a team from reaching for them when a simpler option would truly do.

The next topic on preemptible and spot VMs sits at the opposite end of the spectrum trading dedicated guaranteed hardware for the deepest possible cost savings on interruption tolerant work.
