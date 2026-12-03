# Cloud Deployment Models

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloud-deployment-models

Advik was a cloud engineer at a non banking finance company in Ahmedabad that gave two wheeler loans through about 900 dealers across Gujarat. Everything ran on 40 servers in a small server room on the third floor of the head office. Every Navratri, dealers pushed festive loan offers, applications jumped from about 3,000 a day to 25,000, and the loan portal slowed to a crawl. Last year it was down for most of the first evening.

The CTO wanted everything on AWS within three months. The compliance head refused: the core loan ledger, with records of around 6 lakh borrowers, had to stay in the company's own data centre until the partner bank's audit team approved a move, and that would take at least a year. For two months the meeting room went in circles, with both sides saying "cloud" and meaning different things. Advik realised the argument was not about whether to use the cloud. It was about which *deployment model* each system should use.

![Map of this topic. A black header node reads Cloud Deployment Models and points to six parts. The core idea, who owns the hardware. Hybrid in practice, VPN with Terraform. Five models, from public to multi cloud. Per workload choice, Advik's map. Public and private, tenancy and Outposts. Interview questions, what they really ask.](../images/aws-cloud-deployment-models/1796032749019-939389514.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Model Is

> 💡 **In one line**
> 
> A cloud deployment model describes where the cloud infrastructure runs, who owns and operates it and who is allowed to use it: shared by everyone (public), dedicated to one organisation (private), shared by a group with common needs (community), or a connected mix (hybrid).

The service model, which you will meet later as IaaS, PaaS and SaaS, answers *how much* the provider manages for you. The deployment model answers *where* it runs and *whose* it is. Both are part of the NIST definition from the first topic.

The key idea is that this choice is made **per workload**, not per company. Advik's company could run its loan portal one way and its ledger another way, and most mid sized Indian companies end up doing exactly that.

---

## 2. The Five Models at a Glance

NIST names four deployment models. In practice a fifth term, multi cloud, comes up in almost every architecture discussion, so it is included here.

| Model | Who owns and runs the hardware | Who uses it | Typical example |
|---|---|---|---|
| Public cloud | The provider, such as AWS, Azure or Google Cloud | Any customer, isolated from each other | A web app on EC2 in Mumbai |
| Private cloud | The organisation itself or a host on its behalf | One organisation only | VMware or OpenStack in a company data centre |
| Community cloud | A provider or a group of organisations | A group with shared rules or compliance needs | AWS GovCloud (US) for US government workloads |
| Hybrid cloud | Both: private infrastructure plus a public cloud | One organisation, across both sides | Portal on AWS, ledger on premises, linked by VPN |
| Multi cloud | Two or more public cloud providers | One organisation | Apps on AWS, analytics on Google Cloud |

Hybrid and multi cloud are often confused. Hybrid means private plus public, connected so they work together. Multi cloud means more than one public provider. A company can be both at the same time.

---

## 3. Public Cloud on AWS

In the public cloud, many customers share the same physical data centres and often the same physical hosts. Isolation comes from the hypervisor and from networking: each customer builds its own **Virtual Private Cloud (VPC)**, a private network nobody else can see into.

Some teams need more separation without leaving the public cloud. EC2 offers three **tenancy** options.

| Tenancy value | What you get | When teams use it |
|---|---|---|
| default | Shared physical hosts, isolated by the Nitro hypervisor | Almost all workloads |
| dedicated | Dedicated Instances on hardware used only by your account | Policies that forbid sharing hardware with other customers |
| host | A whole Dedicated Host that you can see and place instances on | Licences tied to physical sockets or cores |

You can check the tenancy of running instances with the CLI. This output is from Advik's account in the Mumbai Region; your IDs will differ.

```bash
aws ec2 describe-instances --region ap-south-1 \
  --query "Reservations[].Instances[].[InstanceId,Placement.Tenancy,Placement.AvailabilityZone]" \
  --output text
```

```plaintext
i-0b7e41c92d8a35f10	default	ap-south-1a
i-04c2d9e8a71b6f3c5	default	ap-south-1b
i-0e93a6b5c2d147f08	dedicated	ap-south-1c
```

> **Note**
> 
> Dedicated tenancy is still the public cloud. The hardware is in an AWS data centre, run by AWS, billed by usage. It changes who shares the host, not who owns the building.

---

## 4. Private Cloud, and Where Outposts Fits

A private cloud gives one organisation cloud style self service on infrastructure it controls. A rack of servers running virtual machines is not enough on its own; it needs the NIST traits such as self service and metering to count as a cloud.

- **VMware Cloud Foundation:** VMware vSphere plus software defined storage and networking, very common in Indian banks and large enterprises.
- **OpenStack:** an open source platform for building private clouds, used by telecom companies and some government projects.
- **Red Hat OpenShift:** a Kubernetes platform that many companies run on their own servers as a private container cloud.
- **AWS Outposts:** AWS installs and manages its own racks or servers inside your data centre. You use the same AWS APIs, but the hardware sits on your floor and connects back to a parent Region.

Outposts sits between the models. The hardware is on premises and dedicated to you, but AWS owns and operates it. Teams pick it when data or latency needs keep a workload in their building but they want AWS tools there too.

---

## 5. Hybrid in Practice: Wiring the Two Sides

Hybrid only works if the two sides can talk privately and reliably. AWS gives two main options: **AWS Site-to-Site VPN**, which builds encrypted IPsec tunnels over the internet, and **AWS Direct Connect**, a dedicated private line from your data centre or a partner location into AWS.

![Hybrid architecture in two rows. First row, left to right: dealer apps send loan applications to the loan portal, running on EC2 in ap-south-1 and highlighted in yellow, which connects to a VPN gateway on the VPC. Second row: the Site-to-Site VPN with two IPsec tunnels, in yellow, connects to the customer gateway, the Ahmedabad firewall, which leads to the loan ledger on a VMware private cloud, shown in black.](../images/aws-cloud-deployment-models/1796032750293-514316097.png)

*The portal scales on AWS while the ledger never leaves the company data centre.*

Advik described the AWS side in Terraform so it could be reviewed and repeated. The VPN connection creates two tunnels, one per AWS endpoint, so a single tunnel failure does not cut the link.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "vpc_id" {
  type        = string
  description = "VPC that runs the loan portal"
}

resource "aws_vpn_gateway" "portal" {
  vpc_id = var.vpc_id
  tags = {
    Name = "loan-portal-vgw"
  }
}

resource "aws_customer_gateway" "ahmedabad_dc" {
  bgp_asn    = 65010
  ip_address = "203.0.113.10"
  type       = "ipsec.1"
  tags = {
    Name = "ahmedabad-dc-firewall"
  }
}

resource "aws_vpn_connection" "dc_to_aws" {
  vpn_gateway_id      = aws_vpn_gateway.portal.id
  customer_gateway_id = aws_customer_gateway.ahmedabad_dc.id
  type                = "ipsec.1"
  static_routes_only  = false
  tags = {
    Name = "ahmedabad-to-mumbai"
  }
}
```

*main.tf: a virtual private gateway on the VPC, a customer gateway for the office firewall's public IP, and the VPN connection between them using BGP.*

- **aws_vpn_gateway:** the AWS end of the VPN, attached to the VPC that runs the portal.
- **aws_customer_gateway:** tells AWS about your end: the firewall's public IP and its BGP ASN (a private number from 64512 to 65534).
- **aws_vpn_connection:** builds two IPsec tunnels between them. With `static_routes_only = false`, routes are exchanged with BGP instead of typed by hand.

After the office firewall was configured with the tunnel details from AWS, Advik checked both tunnels from the CLI.

```bash
aws ec2 describe-vpn-connections \
  --filters Name=tag:Name,Values=ahmedabad-to-mumbai \
  --query "VpnConnections[0].VgwTelemetry[].[OutsideIpAddress,Status,AcceptedRouteCount]" \
  --output text
```

```plaintext
13.126.45.10	UP	2
52.66.120.77	UP	2
```

Both tunnels are `UP`, and each has learned 2 routes from the office over BGP. If one line showed `DOWN`, traffic would still flow through the other.

---

## 6. How to Choose a Model for Each Workload

Advik stopped arguing about the company and started asking two questions about each system.

![Decision flow. The first yellow question asks whether data must stay on site, meaning data or hardware in your own building. If yes, use a private cloud with VMware, OpenStack or Outposts. If no, a second yellow question asks whether the workload needs to talk to systems that stay on premises. If yes, use hybrid with a VPN or Direct Connect link. If no, use the public cloud for full AWS benefits, shown in black.](../images/aws-cloud-deployment-models/1796032751443-755374991.png)

*Two questions sort most workloads. Cost, latency and team skills then fine tune the answer.*

| Factor | Pushes towards public | Pushes towards private or hybrid |
|---|---|---|
| Traffic pattern | Spiky, seasonal or growing fast | Flat and fully predictable |
| Data rules | No location or ownership limits beyond India | Contract or audit says data stays on site |
| Existing investment | Old hardware near end of life | New servers with years of life left |
| Latency to other systems | Few links to on premises systems | Constant calls to on premises databases or machines |
| Team skills | Comfortable with AWS and automation | Strong VMware or data centre team, little cloud experience |

---

## 7. Advik's Workload Map, Replayed Properly

Advik took a one page workload map to the next meeting. Both the CTO and the compliance head signed it in twenty minutes.

1. **Listed every system:** 14 applications, each with its data type, traffic pattern and dependencies.
2. **Public cloud:** the marketing website, the loan portal and the dealer app moved to AWS Mumbai, since they were spiky and held no ledger data.
3. **Private cloud:** the core loan ledger and its database stayed on the company's VMware cluster, as the audit required.
4. **Hybrid link:** a Site-to-Site VPN with two tunnels connected the portal to the ledger, built from the Terraform above.
5. **Navratri:** applications peaked at 27,000 in a day; the portal scaled on AWS while the ledger saw only its usual steady writes.
6. **Next year:** once the audit approves, the ledger can move to AWS and the VPN becomes the migration path.

> 💡 **What changed**
> 
> Nobody won the argument. The company simply stopped treating "the cloud" as one decision. Each workload got the model that matched its rules and its traffic, and hybrid turned out to be the bridge rather than a compromise.

---

## 8. Common Myths

**✅ Pros**

- Reality: public cloud customers are isolated by the hypervisor and their own VPCs.
- Reality: a private cloud needs self service and automation, not just virtual machines.
- Reality: hybrid is a deliberate design that many large companies run for years.
- Reality: hybrid is private plus public; multi cloud is more than one public provider.

**❌ Cons**

- Myth: public cloud means your data is mixed with other customers' data.
- Myth: any server room with VMware installed is a private cloud.
- Myth: hybrid is only a temporary step on the way to full public cloud.
- Myth: hybrid cloud and multi cloud mean the same thing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Choosing one model for the whole company | Either compliance blocks the move or spiky apps stay stuck | Decide per workload with a written map |
| Building a hybrid link with one tunnel in use | One tunnel maintenance event cuts the portal off from the ledger | Configure both VPN tunnels on your firewall |
| Ignoring latency across the link | Chatty apps make hundreds of slow calls per page | Keep chatty systems on the same side or batch the calls |
| Calling dedicated tenancy a private cloud | Wrong answers in audits and interviews | Remember it is still public cloud on AWS hardware |
| Overlapping IP ranges on both sides | Routes conflict and traffic goes nowhere | Plan CIDR ranges before building the VPC |

---

## 10. Interview Questions on This Topic

Deployment models are a standard early question for cloud roles, and a common opening for architecture discussions.

| Question | What a strong answer includes |
|---|---|
| Name the cloud deployment models | Public, private, community, hybrid, plus multi cloud as a common term |
| Hybrid vs multi cloud? | Hybrid is private plus public, connected; multi cloud is more than one public provider |
| How do you connect on premises to AWS? | Site-to-Site VPN with two IPsec tunnels, or Direct Connect for a dedicated line |
| What is AWS Outposts? | AWS managed hardware in your data centre using AWS APIs, linked to a parent Region |
| How do you pick a model? | Per workload: data rules, traffic pattern, latency, existing hardware, team skills |

#### A weak answer and a strong one

> There are three models: public is AWS, private is your own servers, and hybrid is a mix of both.

> NIST lists public, private, community and hybrid, and multi cloud is common too. I choose per workload. At an NBFC, the spiky loan portal went to AWS Mumbai, the ledger stayed on our VMware cluster for audit reasons, and a Site-to-Site VPN with two BGP tunnels linked them. Dedicated tenancy is still public cloud, and Outposts brings AWS hardware on site.

The second answer covers the full list, shows the per workload thinking and names the exact AWS services that make hybrid work.

---

## 11. Try This Today

This exercise is free and needs no AWS account. It takes about 30 minutes.

- **Map:** list five systems at your company or college project. For each, note the data it holds, its traffic pattern and what it talks to.
- **Decide:** run each one through the two questions in section 6 and write down public, private or hybrid.
- **Code:** install Terraform, save the `main.tf` from section 5 in an empty folder and run `terraform fmt`, `terraform init -backend=false` and `terraform validate`. Validation needs no credentials.
- **Explain:** write three lines to a friend on why hybrid is not the same as multi cloud.

---

## 12. Key Takeaways

- A deployment model says where the infrastructure runs, who owns it and who can use it.
- NIST lists public, private, community and hybrid; multi cloud means more than one public provider.
- Dedicated Instances and Dedicated Hosts are still public cloud; Outposts puts AWS hardware in your building.
- Hybrid needs a reliable private link: Site-to-Site VPN with two tunnels, or Direct Connect.
- Choose the model per workload, based on data rules, traffic, latency, existing hardware and skills.
- Next up is **Public vs Private vs Hybrid Cloud**, which compares the three main models head to head on cost, control, security and scaling.
