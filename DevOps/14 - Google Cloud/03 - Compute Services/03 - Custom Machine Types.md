# Custom Machine Types

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-custom-machine-types

Vanya worked as a platform engineer at a logistics analytics startup in Pune. The route planning service, a Java application that loads the road graph of five states into memory, ran on 12 Compute Engine VMs in `asia-south1`. Each VM was an `n2-highmem-8`: 8 vCPUs and 64 GB of memory. The fleet cost roughly ₹4.6 lakh a month, and in October the finance team asked every team to cut cloud spend by a quarter.

Vanya opened Cloud Monitoring and looked at 30 days of data. CPU averaged 22% and never crossed 45%. Memory peaked at 34 GB, because the road graph plus the JVM heap needed that much. So every VM wasted two vCPUs and about 24 GB of memory. The obvious smaller shapes did not work either. An `n2-standard-8` has only 32 GB, and the team had already seen the service crash with out of memory errors on it during a test. The predefined catalog simply had no shape for 6 vCPUs and 40 GB. Custom machine types do, and that is what this topic is about.

![Map of this topic. A black header node, Custom Machine Types, points to six parts. What they are: pick vCPU and memory. Extended memory: beyond 8 GB per vCPU. The sizing rules: steps, ratios and 256 MB multiples. Rightsizing with data: Ops Agent and Recommender. Creating one: gcloud and Terraform. Interview questions: what they really ask.](../images/gcp-custom-machine-types/1796034354581-469773554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Machine Type Is

> 💡 **In one line**
> 
> A custom machine type is a Compute Engine VM shape where you choose the exact number of vCPUs and the exact amount of memory yourself, within the rules of a supported machine series, instead of picking a fixed shape from the predefined catalog.

Predefined machine types come in fixed ratios. In the N2 series, `standard` gives 4 GB per vCPU, `highmem` gives 8 GB per vCPU and `highcpu` gives 1 GB per vCPU. Sizes double as you go up: 2, 4, 8, 16, 32 vCPUs and so on. If your workload sits between two steps, you pay for the bigger one.

A custom machine type removes that jump. You still pick a machine series, so you still get that series' CPU platform, network bandwidth and pricing model. You just choose the vCPU and memory numbers. Custom shapes are available on general purpose series such as **E2, N2, N2D, N4 and N1**. Compute optimised (C2, H3), memory optimised (M series) and accelerator optimised (A and G series) machines only come in predefined shapes.

A custom type is named by series, vCPU count and memory in MB. For example `n2-custom-6-40960` means an N2 machine with 6 vCPUs and 40960 MB (40 GB) of memory. The old N1 series has no prefix, so it looks like `custom-6-40960`.

---

## 2. The Sizing Rules You Must Follow

Custom does not mean any number you like. Each series has its own steps and memory limits. The API rejects a shape that breaks them, so learn the common ones.

| Series | Allowed vCPU counts | Memory per vCPU | Extended memory |
|---|---|---|---|
| E2 | 2 to 32, in steps of 2 | 0.5 GB to 8 GB | Not supported |
| N2 | Steps of 2 up to 32, then steps of 4 | 0.5 GB to 8 GB | Supported |
| N2D | 2, 4, 8, 16, then steps of 16 | 0.5 GB to 8 GB | Supported |
| N1 | 1, or any even number | 0.9 GB to 6.5 GB | Supported |

- **Memory steps:** total memory must be a multiple of 256 MB. 40960 MB works; 40000 MB does not.
- **Ratio check:** divide memory by vCPUs. Vanya's 40 GB over 6 vCPUs is about 6.7 GB per vCPU, inside the N2 limit of 8.
- **Newer series:** N4 and other new series have their own steps and ratios, so check the machine series page before you pick numbers.

> **Note**
> 
> The rules change as Google adds series. When a create command fails with an invalid machine type error, the message usually tells you which rule you broke, such as an odd vCPU count or memory that is not a multiple of 256 MB.

---

## 3. Creating a Custom VM With gcloud

There are two ways to ask for a custom shape. You can give the full machine type string, or you can use the `--custom-*` flags and let gcloud build the name.

```bash
gcloud compute instances create route-api-test \
  --zone=asia-south1-a \
  --custom-vm-type=n2 \
  --custom-cpu=6 \
  --custom-memory=40GB \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

*`--custom-vm-type` picks the series, `--custom-cpu` the vCPU count and `--custom-memory` the memory. gcloud turns these into n2-custom-6-40960.*

The same VM with the full string looks like this, which is the form you will see in scripts and Terraform.

```bash
gcloud compute instances create route-api-test \
  --zone=asia-south1-a \
  --machine-type=n2-custom-6-40960 \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

To confirm what a running VM actually got, ask for the machine type and print only the last part of its URL.

```bash
gcloud compute instances describe route-api-test \
  --zone=asia-south1-a \
  --format="value(machineType.basename())"
```

```plaintext
n2-custom-6-40960
```

#### Resizing an existing VM

You can change the shape of a VM you already have, but only while it is stopped. Plan for a few minutes of downtime per VM, or do it through a managed instance group as shown later.

```bash
gcloud compute instances stop route-api-test --zone=asia-south1-a
gcloud compute instances set-machine-type route-api-test \
  --zone=asia-south1-a \
  --custom-vm-type=n2 \
  --custom-cpu=6 \
  --custom-memory=36GB
gcloud compute instances start route-api-test --zone=asia-south1-a
```

On a test project the output looks like this; the project name and timings will differ.

```plaintext
Stopping instance(s) route-api-test...done.
Updated [https://compute.googleapis.com/compute/v1/projects/route-lab/zones/asia-south1-a/instances/route-api-test].
Updated [https://compute.googleapis.com/compute/v1/projects/route-lab/zones/asia-south1-a/instances/route-api-test].
Starting instance(s) route-api-test...done.
Updated [https://compute.googleapis.com/compute/v1/projects/route-lab/zones/asia-south1-a/instances/route-api-test].
```

---

## 4. Defining It in Terraform

In a real team, the shape lives in code, usually inside an instance template that a managed instance group uses. The custom shape is just a string in `machine_type`.

```hcl
resource "google_compute_instance_template" "route_api" {
  name_prefix  = "route-api-"
  machine_type = "n2-custom-6-40960"
  region       = "asia-south1"

  disk {
    source_image = "debian-cloud/debian-12"
    auto_delete  = true
    boot         = true
    disk_size_gb = 30
  }

  network_interface {
    network = "default"
  }

  lifecycle {
    create_before_destroy = true
  }
}
```

*An instance template with a custom N2 shape. `name_prefix` plus `create_before_destroy` lets Terraform build a new template before removing the old one.*

- **machine_type:** the full custom string. Changing it creates a new template, because templates cannot be edited in place.
- **source_image:** the boot image. The next topic covers images in depth.
- **create_before_destroy:** the managed instance group always points to a template that exists, so a plan never breaks the group.

---

## 5. Choosing Between Predefined and Custom

Custom shapes are a tool for a specific mismatch, not a default. This decision flow is what Vanya followed.

![Decision flow from top to bottom. Start with the measured need, 6 vCPU and 40 GB memory. A yellow question asks whether a predefined shape fits without waste. If yes, use predefined, the simplest option with no premium. If no, a second yellow question asks whether memory per vCPU is within the series limit. If yes, the answer is a custom machine type, n2-custom-6-40960, shown in black. If no, use extended memory or a memory optimised series.](../images/gcp-custom-machine-types/1796034356595-523998918.png)

*Start from measured usage, then pick the simplest shape that fits.*

| Point | Predefined type | Custom type |
|---|---|---|
| Shape | Fixed ratio, sizes double | Any vCPU and memory within series rules |
| Price per vCPU and GB | List price | A small premium on most series, about 5% on N2 |
| Sustained use discounts | Yes on N1, N2, N2D | Yes on N1, N2, N2D |
| Committed use discounts | Resource based CUDs apply | Resource based CUDs apply |
| Spot VMs | Supported | Supported |
| Best for | Most workloads, quick starts | Steady workloads with an odd ratio |

The premium is why custom only wins when it removes real waste. Shaving one vCPU off a 4 vCPU VM may cost more than it saves. Removing 2 vCPUs and 24 GB from every VM in a fleet of 12, as in Vanya's case, saves far more than a 5% premium.

---

## 6. Extended Memory

Some workloads need more memory per vCPU than the series limit allows, for example an in memory cache that needs 4 vCPUs and 64 GB. On N2 the normal limit for 4 vCPUs is 32 GB. **Extended memory** lets you go past that limit on N1, N2 and N2D.

```bash
gcloud compute instances create cache-1 \
  --zone=asia-south1-a \
  --custom-vm-type=n2 \
  --custom-cpu=4 \
  --custom-memory=64GB \
  --custom-extensions \
  --image-family=debian-12 \
  --image-project=debian-cloud
```

*`--custom-extensions` turns on extended memory. The machine type name gets an `-ext` suffix, here n2-custom-4-65536-ext.*

Memory above the normal limit is billed at a higher rate than standard memory. For very large memory needs, compare the cost with a memory optimised M series VM before you decide.

---

## 7. Rightsizing With Real Data

The hard part is not the command. It is knowing the right numbers. Guessing a custom shape is no better than guessing a predefined one.

![Rightsizing flow in two rows. Top row: the Ops Agent sends memory metrics, the Recommender reads 8 days of usage, highlighted in yellow, and you pick a shape of 6 vCPU and 40 GB. Bottom row: a new instance template with n2-custom-6-40960, a managed instance group rolling update that replaces one VM at a time, highlighted in yellow, and finally the bill drops by about 28 percent, shown in black.](../images/gcp-custom-machine-types/1796034357851-804547929.png)

*Measure first, then change the template and let the group roll it out.*

- **Install the Ops Agent:** Compute Engine sees CPU from outside the VM, but it cannot reliably see memory use inside the guest. The Ops Agent reports real memory, so recommendations stop guessing.
- **Read the machine type recommendations:** the Recommender looks at about 8 days of usage and suggests a smaller or larger shape, often a custom one.
- **Leave headroom:** size for peak plus a margin. Vanya chose 40 GB for a 34 GB peak.

```bash
gcloud recommender recommendations list \
  --project=route-prod \
  --location=asia-south1-a \
  --recommender=google.compute.instance.MachineTypeRecommender \
  --format="value(description)"
```

*Machine type recommendations are listed per zone. The format flag prints only the plain English description of each one.*

```plaintext
Save cost by changing machine type from n2-highmem-8 to n2-custom-6-38912.
Save cost by changing machine type from n2-highmem-8 to n2-custom-6-38912.
Save cost by changing machine type from n2-highmem-8 to n2-custom-6-39936.
```

That output is an example from a project like Vanya's; your shapes will differ, and a VM with no recommendation simply does not appear.

---

## 8. Vanya's Fix, Done Properly

Here is how Vanya moved the fleet without an outage and with numbers to show finance.

1. **Measure:** installed the Ops Agent on all 12 VMs and waited 8 days for memory data.
2. **Check the advice:** the Recommender suggested about 6 vCPUs and 38 GB per VM, matching the dashboards.
3. **Pick a shape with headroom:** `n2-custom-6-40960`, 6 vCPUs and 40 GB, about 6.7 GB per vCPU.
4. **Test one VM:** created a single VM from the new shape and ran a load test with the full road graph. Heap stayed below 35 GB.
5. **Roll out through code:** changed `machine_type` in the Terraform template and let the managed instance group replace VMs one at a time.
6. **Watch and report:** after a week, CPU averaged 31% and no VM ran out of memory.

|  | Before | After |
|---|---|---|
| Shape | n2-highmem-8 (8 vCPU, 64 GB) | n2-custom-6-40960 (6 vCPU, 40 GB) |
| Approximate cost per VM per month | About ₹38,500 | About ₹27,700 |
| Fleet of 12 per month | About ₹4.6 lakh | About ₹3.3 lakh |

These are rough on demand estimates for Mumbai; use the Google Cloud pricing calculator for your own numbers. The saving was about ₹1.3 lakh a month, close to 28%, which beat the 25% target.

> 💡 **What changed**
> 
> The service code did not change at all. Vanya stopped paying for vCPUs that sat idle and memory that was never touched, by fitting the VM to the measured workload instead of fitting the workload to the catalog.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: custom shapes cost a little more per unit, so they save money only when they remove real waste.
- Reality: custom types follow series rules on vCPU steps and memory ratios.
- Reality: sustained use and committed use discounts still apply to custom shapes on supported series.
- Reality: only general purpose series such as E2, N2, N2D, N4 and N1 offer custom shapes.

**❌ Cons**

- Myth: custom machine types are always cheaper.
- Myth: you can pick any vCPU and memory numbers you like.
- Myth: custom shapes lose all discounts.
- Myth: every machine series supports custom shapes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing from CPU graphs alone | Memory is invisible without an agent, so VMs crash or stay oversized | Install the Ops Agent and size from real memory use |
| Memory not a multiple of 256 MB | The create call fails with an invalid machine type | Use values like 40960 MB or whole GB |
| Resizing a running VM | set-machine-type fails until the VM is stopped | Stop it, or roll the change through a MIG |
| Sizing exactly to the peak | A small traffic spike causes out of memory restarts | Leave 15 to 20% headroom |
| Using custom for a 1 vCPU saving | The premium eats the saving | Stay on predefined unless the waste is large |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a custom machine type? | Choose vCPU and memory within series rules, named like n2-custom-6-40960 |
| When would you not use one? | When a predefined shape fits, because custom costs a small premium |
| What limits apply? | vCPU steps per series, memory per vCPU range, memory in 256 MB multiples |
| How do you pick the numbers? | Ops Agent memory data, Recommender suggestions, headroom, a load test |
| How do you change a fleet's shape safely? | New instance template, rolling update in the MIG, watch metrics |

#### A weak answer and a strong one

> Custom machine types let you choose your own CPU and RAM, so they are cheaper.

> A custom machine type lets me pick vCPUs and memory within a series' rules, for example n2-custom-6-40960. It costs a small premium per unit, so I use it only when the predefined ratios waste a lot. I size it from Ops Agent memory data and the Recommender, add headroom, then roll it out through a new instance template. That cut a 12 VM fleet's bill by about 28% in one project.

The strong answer explains the trade off, the rules and the safe rollout, and it ends with a measurable result.

---

## 11. Try This Today

This takes about 20 minutes. A small custom VM for a short test costs only a few rupees, and new accounts get free trial credit.

- **Create:** a VM with `--custom-vm-type=e2 --custom-cpu=2 --custom-memory=3GB` in `asia-south1-a`.
- **Verify:** run the describe command with `value(machineType.basename())` and confirm it says `e2-custom-2-3072`.
- **Break a rule:** try `--custom-memory=20GB` with 2 vCPUs on E2 and read the error about the memory ratio.
- **Resize:** stop the VM, use `set-machine-type` to make it 4 vCPUs and 8 GB, then start it.
- **Clean up:** delete the VM with `gcloud compute instances delete` so it stops billing.

---

## 12. Key Takeaways

- Custom machine types let you choose vCPUs and memory separately on general purpose series like E2, N2, N2D, N4 and N1.
- Each series has rules: vCPU steps, a memory per vCPU range and memory in multiples of 256 MB.
- Custom shapes carry a small premium, so use them only when predefined ratios waste real money.
- Extended memory goes past the normal ratio on N1, N2 and N2D at a higher memory rate.
- Size from real data with the Ops Agent and Recommender, then roll out through an instance template.
- Next up is **Images**, which explains how a VM's boot disk is built and how golden images make every new VM start the same way.
