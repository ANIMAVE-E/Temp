# Machine Types

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-machine-types

Imagine launching a VM for a small internal tool and picking a machine type with sixteen CPU cores just to be safe. The tool never uses more than half a core yet the bill reflects sixteen cores every single hour.

Machine types are how Compute Engine packages CPU and memory into a named size you can pick from. Choosing the right one directly shapes both performance and cost for a workload.

This topic covers the machine type families available on GCP how they differ and how to pick a size that really matches what a workload needs.

![Picking a machine type means narrowing from a workload's real requirements down to a family and then a specific size](../images/gcp-machine-types/1786799705305-369771552.png)

*Picking a machine type means narrowing from a workload's real requirements down to a family and then a specific size*

---

## 1. Core Concepts

A handful of core ideas explain how GCP organizes machine type choices.

### 1.1 The general purpose family

The general purpose family covering E2 N2 and N2D machine types balances CPU and memory evenly and fits the vast majority of everyday workloads such as web servers and small databases.

### 1.2 The compute optimized family

The C2 and C3 compute optimized family provides the highest CPU performance per core aimed at workloads like gaming servers and high performance computing that are heavily CPU bound.

### 1.3 The memory optimized family

The M2 and M3 memory optimized family offers a very high ratio of memory to CPU built specifically for large in memory databases and analytics engines that need enormous memory capacity.

### 1.4 Shared core machine types for tiny workloads

A shared core machine type like e2-micro provides a small fraction of a CPU core at very low cost which fits tiny background tasks that would otherwise waste a full dedicated core.

### 1.5 What a vCPU really represents

A vCPU represents one hardware hyper thread rather than one full physical core so the raw vCPU count alone does not always translate directly to real world CPU throughput.

### 1.6 The storage optimized family for high throughput disk

The Z3 storage optimized family pairs large local SSD capacity with strong CPU built for workloads like large scale databases that need extremely high local disk throughput.

### 1.7 The accelerator optimized family for GPU workloads

The A2 and G2 accelerator optimized family pairs powerful GPUs with the CPU and memory sized specifically to keep those GPUs fully fed for machine learning training and inference.

### 1.8 Reading a machine type name correctly

A name like n2-standard-4 tells you the family generation the ratio tier and the vCPU count all in one string once you know how to read the naming pattern.

### 1.9 Standard highmem and highcpu tiers within a family

Within a single family the standard highmem and highcpu tiers offer the same vCPU counts paired with different fixed memory ratios covering a range of balance points without needing a fully custom type.

| Family | Best Fit |
|---|---|
| General purpose | Everyday web and application workloads |
| Compute optimized | CPU heavy workloads like gaming and simulation |
| Memory optimized | Large in memory databases and analytics |

---

## 2. How It Works

Choosing the right machine type for a new workload follows a simple decision process.

> 💡 **Selecting a machine type for a new workload**
> 
> Identify whether the workload is CPU bound memory bound or balanced.Pick the family that matches that profile most closely.Estimate the real CPU and memory the workload needs under normal load.Choose the smallest predefined size covering that estimate with some headroom.Monitor real usage after launch and adjust the size based on actual data.

### 2.1 Choosing between a predefined size and a custom size

A predefined size covers most common combinations of CPU and memory while a custom machine type covered in the next topic lets a team fine tune the exact ratio when nothing predefined fits well.

### 2.2 Confirming a size choice through load testing

Running a real load test against a candidate machine type before committing to it in production catches a poor size choice early rather than discovering it after real traffic arrives.

### 2.3 Benchmarking the same workload across two families

When it is truly unclear whether a workload is CPU or memory bound running the same benchmark on two candidate families side by side settles the question with real numbers instead of guesswork.

---

## 3. Architecture

Different tiers of a typical application often benefit from different machine type families running side by side.

![A web tier runs comfortably on general purpose VMs while a memory hungry database tier is better served by memory optimized VMs](../images/gcp-machine-types/1786799705787-170362045.png)

*A web tier runs comfortably on general purpose VMs while a memory hungry database tier is better served by memory optimized VMs*

### 3.1 Mixing families across one application's tiers

There is no requirement that an entire application use one single machine type family since matching each tier to its own workload profile usually produces better cost and performance overall.

### 3.2 How machine type choice fits into instance templates

An instance template covered later in this module locks in a machine type choice so every VM created from that template stays consistent without anyone needing to re-decide the size each time.

### 3.3 Running a mix of machine types in one instance group

A managed instance group can be configured to use several compatible machine types together giving GCP more flexibility to find available capacity during a large scale up event.

### 3.4 Pairing an accelerator optimized VM with GPU attached workloads

A machine learning training pipeline typically pairs an A2 or G2 instance with a storage bucket holding training data streamed in during the job rather than storing the entire dataset locally on the VM.

### 3.5 Sizing differently for batch versus real time workloads

A batch job tolerant of some delay can run comfortably on a smaller machine type over a longer window while a real time service needs enough headroom to keep response times low under peak load.

---

## 4. Key Features

- Several families tuned for different CPU to memory ratios
- Shared core options for very small low cost workloads
- A stopped VM can be resized to a different predefined size
- Custom machine types allow fine tuning beyond the predefined catalog

### 4.1 Access to the latest CPU platforms

Newer machine type generations bring access to newer CPU platforms offering better performance per core than older generations at a similar or even lower price point.

### 4.2 Pinning a minimum CPU platform when needed

A workload sensitive to CPU generation differences can pin a minimum CPU platform ensuring every VM created lands on hardware meeting that baseline rather than an older less capable generation.

### 4.3 Support for nested virtualization on select types

Certain machine types support nested virtualization letting a VM itself run virtual machines inside it which is useful for testing infrastructure automation without needing separate physical hosts.

---

## 5. Hands-on / CLI

Exploring and choosing machine types from the CLI follows a short set of commands.

### 5.1 Listing available machine types in a zone

```bash
# Lists every predefined machine type available in a specific zone
gcloud compute machine-types list --zones=us-central1-a
```

### 5.2 Describing the exact specs of one machine type

```bash
# Shows the exact CPU and memory specs of a specific machine type
gcloud compute machine-types describe n2-standard-4 --zone=us-central1-a
```

### 5.3 Creating a VM using a compute optimized machine type

```bash
# Creates a VM using a compute optimized machine type for a CPU heavy workload
gcloud compute instances create sim-worker-1 \
  --zone=us-central1-a \
  --machine-type=c2-standard-8 \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

### 5.4 Checking a machine type right sizing recommendation

```bash
# Lists recommendations for resizing an underused or oversized VM
gcloud recommender recommendations list \
  --project=my-project-id \
  --recommender=google.compute.instance.MachineTypeRecommender \
  --location=us-central1-a
```

### 5.5 Checking CPU quota for a machine type family

```bash
# Shows current CPU quota usage and limits for the project
gcloud compute regions describe us-central1 --format="table(quotas)"
```

---

## 6. IAM & Security

Machine type choice itself has little direct security impact but does intersect with IAM through organization policy controls.

### 6.1 Restricting which machine types are allowed

An organization policy constraint can restrict which machine types are allowed to be created preventing an engineer from accidentally provisioning an extremely large and expensive machine type.

- Apply a machine type restriction constraint in cost sensitive projects
- Review which teams hold permission to create very large machine types

### 6.2 Sole tenant nodes for compliance driven isolation

A workload with a strict compliance requirement to avoid sharing physical hardware with other customers can run on a sole tenant node covered in a later topic instead of a normal shared host machine type.

### 6.3 Which machine types support confidential VM

Confidential VM support is limited to specific machine type families so a workload requiring in memory encryption needs to confirm its chosen family really offers that option before committing.

---

## 7. Networking

Machine type choice indirectly affects networking since larger machine types come with higher network bandwidth caps.

### 7.1 How network bandwidth scales with machine size

A larger machine type generally unlocks a higher maximum network bandwidth cap so a network intensive workload sometimes needs a bigger machine type purely for the bandwidth rather than the CPU.

### 7.2 Enabling Tier 1 networking for higher throughput

Certain machine types support an optional Tier 1 networking mode raising the maximum egress bandwidth well beyond the default cap for workloads that really need that extra throughput.

---

## 8. Scaling & Availability

Machine type choice interacts closely with how a workload scales both vertically and horizontally.

### 8.1 Not every family is available in every region

Newer or specialized machine type families are sometimes only available in a subset of regions so a team should confirm availability in their target region before committing to a specific family.

### 8.2 CPU quota limits per machine type family

Each machine type family has its own separate quota limit per project so scaling heavily on one family requires requesting a quota increase specifically for that family ahead of time.

### 8.3 Zonal capacity limits during a large scale up

A very large sudden scale up request can occasionally hit a zonal capacity limit for a specific machine type which is one more reason mixed instance groups covered earlier add real resilience.

---

## 9. Pricing & Cost Optimization

Machine type choice is one of the single biggest levers a team has over Compute Engine cost.

### 9.1 Why E2 is usually the lowest cost general purpose option

The E2 family typically offers the lowest cost per vCPU among general purpose options making it a strong default choice unless a workload has a specific reason to need N2 or a specialized family instead.

### 9.2 How custom machine types avoid paying for unused capacity

A workload sitting awkwardly between two predefined sizes often ends up paying for capacity it never uses so a custom machine type covered next lets a team pay only for the exact ratio the workload needs.

### 9.3 Combining preemptible pricing with the right family

Pairing a compute optimized or accelerator optimized family with preemptible pricing covered later in this module stacks two separate cost savings together for interruption tolerant heavy compute work.

---

## 10. Monitoring & Troubleshooting

Confirming whether a machine type is truly well matched to a workload requires looking at real utilization data over time.

### 10.1 Spotting a poorly matched machine type

Sustained high CPU with low memory usage suggests a compute optimized family would fit better while the reverse pattern points toward a memory optimized family instead.

- Watch for CPU utilization consistently near one hundred percent as a sign of undersizing
- Watch for memory or CPU utilization consistently very low as a sign of oversizing

> **Common beginner mistake**
> 
> Defaulting to the largest available machine type out of caution instead of sizing based on real workload data is a common mistake that quietly inflates cost.

### 10.2 Acting on machine type right sizing recommendations

GCP's machine type recommender analyzes real historical usage and suggests a better fitting size which a team should review on a regular cadence rather than only checking it occasionally.

---

## 11. Real-World Use Cases

Gaming companies running dedicated match servers commonly choose compute optimized machine types since consistent CPU performance directly affects player experience.

Financial analytics companies running large in memory risk models rely on memory optimized machine types to hold enormous datasets entirely in memory for fast computation.

Startups running many small internal tools frequently default to shared core and small general purpose machine types to keep overall infrastructure cost low while they are still growing.

Machine learning companies training large models rely heavily on accelerator optimized machine types since the GPU attached to those instances is the real bottleneck resource for training speed.

E commerce companies running seasonal traffic spikes often keep a baseline of general purpose VMs running year round while temporarily adding compute optimized capacity only during peak shopping periods.

---

## 12. Common Mistakes

A few mistakes repeat often when teams choose machine types.

- Picking a large machine type upfront out of caution instead of sizing from real data
- Using a general purpose family for a workload that is clearly CPU or memory bound
- Never revisiting machine type choice after a workload's real usage pattern becomes clear
- Ignoring regional availability and discovering a preferred family is missing at deploy time
- Mixing machine types across environments so a staging setup never really matches production

The right machine type is the smallest one that comfortably covers a workload's real needs and picking it deliberately rather than defaulting to something large pays off directly in both cost and clarity.

Revisiting machine type choice as a workload matures rather than treating the initial pick as permanent is what keeps both performance and cost aligned with how the workload really behaves in production.

Understanding the families covered here also sets up the next few topics on custom machine types images and instance templates which all build directly on these same core sizing concepts.
