# Cloud Deployment Models

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-deployment-models

Atharv ran infrastructure for a mid sized insurance company in Hyderabad. Everything lived in a rented colocation cage: 120 VMware virtual machines on 14 physical hosts, a storage array that was six years old, and a lease that cost ₹38 lakh a year. In six months the lease was up for renewal, and the vendor wanted 15% more.

Two people pulled Atharv in opposite directions. The CIO had read that "everyone is moving to the cloud" and wanted every server on Google Cloud by March. The compliance head wanted policyholder records under tight control and was nervous about any move at all. Meanwhile, every year in the last two weeks of March, the claims and renewal portal saw five times its normal traffic, and the fixed hardware simply could not keep up. Atharv needed a plan that satisfied all three problems at once, and the first step was learning the vocabulary of deployment models.

![Map of this topic. At the top is Cloud Deployment Models. Below it are six parts: what a model is, where it runs and who controls it. The five models, from public to community. Public and private, on GCP and on premises. Hybrid and multi cloud, with VPN, Interconnect and fleets. Atharv's plan, with a lease ending in 6 months. And interview questions, what they really ask.](../images/gcp-cloud-deployment-models/1796026149853-768040199.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Model Is

> 💡 **In one line**
> 
> A cloud deployment model describes where your infrastructure runs and who owns, shares and controls it: a provider's shared data centres, your own hardware, or a planned mix of both.

A deployment model is different from a **service model**. Service models, which you will meet soon as IaaS, PaaS and SaaS, describe how much of the stack the provider manages for you. Deployment models describe the location and ownership of the infrastructure itself. A company can run PaaS on a public cloud, or IaaS on its own private cloud.

Picking a model is a business decision as much as a technical one. It touches cost, compliance, speed of change, the skills your team has and how much risk your leadership will accept.

> The question is never "cloud or no cloud". It is "which workloads run where, and how do they talk to each other".

---

## 2. The Five Models at a Glance

| Model | Who owns the hardware | Who uses it | Typical example |
|---|---|---|---|
| Public cloud | The provider, such as Google | Many customers, isolated from each other | A startup running on Compute Engine and Cloud Run |
| Private cloud | Your company, or a provider dedicated to you | Only your company | A bank running VMware or OpenStack in its own data centre |
| Hybrid cloud | Both | Your company, across both sides | Core database on premises, web tier on GCP |
| Multi cloud | Two or more public providers | Your company | Apps on GCP, a legacy system still on AWS |
| Community cloud | Shared by organisations with common rules | A defined group, such as government bodies | A government cloud for ministries and departments |

These are not walls. Many real companies sit between them. The diagram below shows them as a spectrum from full ownership to fully rented, shared capacity.

![The spectrum of deployment models in two rows. First row: private cloud, you own and run it. Then hosted private, dedicated hardware the provider runs. Then hybrid cloud, private plus public, highlighted in yellow. Second row: public cloud, shared and pay per use. Then multi cloud, two or more providers, shown in black.](../images/gcp-cloud-deployment-models/1796026150639-166993302.png)

*Moving along the chain, you own less hardware and rent more shared capacity.*

---

## 3. Public Cloud on GCP

In the public model you rent capacity from a provider's shared data centres and pay for what you use. You never see the physical host, and a VM can be ready in under a minute. Here is a VM in Google Cloud's Mumbai region. The output is from Cloud Shell; your IP addresses will differ.

```bash
gcloud compute instances create quote-api-1 \
  --zone=asia-south1-a \
  --machine-type=e2-medium \
  --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud
```

*One command creates an Ubuntu 24.04 VM with 2 vCPUs and 4 GB of memory in Mumbai.*

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/insura-dev/zones/asia-south1-a/instances/quote-api-1].
NAME         ZONE           MACHINE_TYPE  PREEMPTIBLE  INTERNAL_IP  EXTERNAL_IP   STATUS
quote-api-1  asia-south1-a  e2-medium                  10.160.0.5   34.93.112.48  RUNNING
```

Public cloud works under a **shared responsibility model**. Google secures the data centres, hardware, hypervisor and global network. You secure what you put on top: the operating system patches, firewall rules, IAM permissions and your data.

- **Strengths:** no upfront hardware cost, capacity in minutes, managed services, global regions.
- **Weaknesses:** costs grow quietly if nobody watches them, and you control less of the underlying platform.

---

## 4. Private Cloud, On Premises and Hosted

A private cloud gives cloud style self service, but on infrastructure used by only one organisation. Atharv's VMware cage was close to a private cloud: teams asked for VMs through a portal, and the VMs ran on hardware nobody else shared.

- **On premises private cloud:** your own hardware with VMware vSphere, OpenStack or similar software on top.
- **Hosted private cloud:** dedicated hardware in a provider's facility, run for you but used only by you.
- **Google Distributed Cloud:** Google's offering that runs Google Cloud software on hardware in your own data centre or at the edge, including an air gapped version for places that cannot connect to the internet at all.

> **Note**
> 
> A **Virtual Private Cloud (VPC)** in GCP is not a private cloud. It is your own isolated network inside the public cloud. The hardware underneath is still shared. Confusing the two is one of the most common beginner slips.

Private clouds give the most control, which compliance teams like. The price is that you buy hardware for your peak load, keep it patched, replace it every five or six years and hire people to run it.

---

## 5. Hybrid and Multi Cloud

A **hybrid cloud** connects a private environment and a public cloud so they work as one system. The connection is what makes it hybrid. On GCP the usual building blocks are:

| Need | GCP service | What it gives you |
|---|---|---|
| Encrypted link over the internet | Cloud VPN (HA VPN) | IPsec tunnels, 99.99% SLA when set up with two tunnels |
| Private high bandwidth link | Cloud Interconnect, Dedicated or Partner | Traffic does not cross the public internet |
| Dynamic routing | Cloud Router | BGP sessions that exchange routes with your network |
| Run and manage Kubernetes in many places | GKE fleets and attached clusters | Manage clusters on GCP, on premises or on other clouds together |
| Analyse data that lives in another cloud | BigQuery Omni | Query data in AWS or Azure storage with BigQuery |

A **multi cloud** setup uses two or more public providers. Good reasons exist: a company acquires another that runs on AWS, a client contract demands a specific cloud, or one provider has a service the team truly needs. Bad reasons also exist, like "avoiding lock in" without any plan, which usually doubles the skills and tooling you need.

Here is the network side of a hybrid setup in Terraform. It creates a custom VPC in Mumbai, lets VMs without public IPs reach Google APIs, and allows HTTPS from the on premises range `10.20.0.0/16`.

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
}

provider "google" {
  project = "insura-prod"
  region  = "asia-south1"
}

resource "google_compute_network" "core" {
  name                    = "core-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "apps" {
  name                     = "apps-mumbai"
  network                  = google_compute_network.core.id
  region                   = "asia-south1"
  ip_cidr_range            = "10.50.0.0/20"
  private_ip_google_access = true
}

resource "google_compute_firewall" "from_onprem" {
  name          = "allow-onprem-https"
  network       = google_compute_network.core.name
  direction     = "INGRESS"
  source_ranges = ["10.20.0.0/16"]

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
}
```

*main.tf: a custom VPC, a Mumbai subnet with Private Google Access, and a firewall rule for on premises traffic.*

Keep cloud and on premises IP ranges from overlapping. If the office already uses `10.50.0.0/16`, routing between the two sides breaks in confusing ways.

---

## 6. Comparing the Models

|  | Public | Private | Hybrid | Multi cloud |
|---|---|---|---|---|
| Upfront cost | None | High, hardware and space | Medium | None, but more tooling |
| Scaling for spikes | Minutes | Weeks, buy more hardware | Burst the public side | Minutes on each provider |
| Control over hardware | Low | Full | Full on the private side | Low |
| Team skills needed | One cloud | Virtualisation and hardware | Both plus networking | Two or more clouds |
| Good fit | Most new apps | Strict data or latency rules | Gradual migration, mixed rules | Mergers, specific contracts |

![Decision flow for choosing a deployment model, with three yellow questions. First: must all data stay on your hardware, because of law, contract or an air gap? If yes, choose a private cloud or Google Distributed Cloud. If no, ask: must only some data stay, a sensitive core? If yes, choose a hybrid cloud where the core stays and the rest moves. If no, ask: is there a real need for two providers, not fashion? If yes, choose multi cloud with shared tooling. If no, choose public cloud, one provider done well. Both last outcomes are shown in black.](../images/gcp-cloud-deployment-models/1796026155652-822377233.png)

*Start from your data rules, then ask whether you truly need more than one provider.*

---

## 7. Atharv's Plan, Done Properly

Atharv stopped arguing about "cloud or not" and listed all 120 VMs with three facts each: what data it holds, how spiky its load is, and how hard it is to move. The list made the answer obvious: a hybrid model for now.

1. **Classify workloads:** 28 VMs hold policyholder records, 54 run the web portal and quote engine, and 38 are old test and reporting machines.
2. **Retire waste:** 22 of the old machines had no logins in a year and were switched off for good.
3. **Shrink the private side:** the 28 sensitive VMs move to a smaller rented rack, cutting the lease from ₹38 lakh to about ₹14 lakh a year.
4. **Connect the two sides:** HA VPN with two tunnels links the rack to a custom VPC in `asia-south1`.
5. **Move the spiky tier:** the portal and quote engine run on GCP in a regional managed instance group with autoscaling.
6. **Review in a year:** once compliance is comfortable, the database can move to Cloud SQL or stay, based on facts.

```bash
gcloud compute instance-groups managed set-autoscaling claims-mig \
  --region=asia-south1 \
  --min-num-replicas=4 \
  --max-num-replicas=20 \
  --target-cpu-utilization=0.6
gcloud compute instance-groups managed list --filter="name=claims-mig"
```

*Keep 4 portal VMs normally and grow up to 20 when average CPU passes 60%.*

```plaintext
NAME        LOCATION     SCOPE   BASE_INSTANCE_NAME  SIZE  TARGET_SIZE  INSTANCE_TEMPLATE  AUTOSCALED
claims-mig  asia-south1  region  claims-mig          4     4            claims-tpl-v3      yes
```

That March the portal scaled from 4 to 17 VMs on the busiest evening and back down by midnight. The compliance head was satisfied because policyholder records never left the company's own hardware. The CIO got a cloud story, a lower bill and no outage.

> 💡 **What changed**
> 
> Atharv did not pick a model first and force every system into it. Atharv looked at each workload's data rules and load pattern, and the deployment model fell out of those facts.

---

## 8. Common Myths

**✅ Pros**

- Reality: hybrid is a normal long term design for many banks, insurers and hospitals.
- Reality: a public cloud can meet strict rules with Indian regions, encryption and audit logs.
- Reality: multi cloud helps only with a concrete reason and shared tooling like Terraform.
- Reality: a VPC is a private network inside a public cloud, not a private cloud.

**❌ Cons**

- Myth: hybrid cloud is only a temporary step on the way to full public cloud.
- Myth: regulated companies can never use public cloud.
- Myth: multi cloud automatically removes vendor lock in.
- Myth: creating a VPC means you are running a private cloud.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Moving everything at once | One failed migration stalls the whole programme | Move in waves, starting with low risk workloads |
| Overlapping IP ranges | Routes collide and hybrid traffic silently fails | Plan non overlapping CIDR ranges before connecting |
| Single VPN tunnel for production | One tunnel failure cuts off on premises | Use HA VPN with two tunnels or Interconnect |
| Choosing multi cloud for fashion | Double the skills, tools and bills | Start with one provider and add another only for a real need |
| Ignoring data rules until late | Compliance blocks the go live date | Bring compliance in during workload classification |

---

## 10. Interview Questions on This Topic

Deployment model questions often open a cloud interview, and good answers always include a real trade off.

| Question | What a strong answer includes |
|---|---|
| Name the cloud deployment models | Public, private, hybrid, multi cloud, community, with who owns what |
| Hybrid vs multi cloud? | Hybrid mixes private and public; multi cloud uses several public providers |
| How do you connect on premises to GCP? | HA VPN, Dedicated or Partner Interconnect, Cloud Router with BGP |
| Is a VPC a private cloud? | No, it is an isolated network on shared public infrastructure |
| When would you not use public cloud? | Air gapped sites, strict data rules, very steady loads already paid for |

#### A weak answer and a strong one

> Public cloud is shared, private cloud is your own and hybrid is both. Hybrid is the best.

> Public cloud rents shared capacity, private cloud is dedicated to one organisation, hybrid connects the two, and multi cloud uses several public providers. I choose per workload: at an insurer we kept policyholder databases in a private rack, ran the spiky portal on GCP with autoscaling and linked them with HA VPN. The lease fell from ₹38 lakh to ₹14 lakh.

The strong answer defines each model in one breath, refuses to call any model the best and backs the choice with a real design and a number.

---

## 11. Try This Today

Build the network half of a hybrid setup in your own free account in about 30 minutes.

- **Write the Terraform:** save the `main.tf` from section 5 with your own project ID.
- **Plan it:** run `terraform init` and `terraform plan` in Cloud Shell and read what will be created.
- **Apply and inspect:** run `terraform apply`, then `gcloud compute networks subnets list --network=core-vpc`.
- **Classify:** list five apps you know and decide public, private or hybrid for each, with one reason.
- **Clean up:** run `terraform destroy` so nothing is left running.

---

## 12. Key Takeaways

- A deployment model says where infrastructure runs and who owns and controls it.
- Public, private, hybrid, multi cloud and community clouds are points on a spectrum, not walls.
- Hybrid needs a real connection: HA VPN or Cloud Interconnect with Cloud Router.
- A VPC is a private network inside the public cloud, not a private cloud.
- Choose per workload, starting from data rules and load patterns.
- Next up is **Public vs Private vs Hybrid Cloud**, which compares the three head to head on cost, control, compliance and performance.
