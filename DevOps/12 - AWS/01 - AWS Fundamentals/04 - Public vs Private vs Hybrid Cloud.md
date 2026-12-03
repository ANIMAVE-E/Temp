# Public vs Private vs Hybrid Cloud

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-public-vs-private-vs-hybrid-cloud

Aadhya was the platform engineer at a mid sized NBFC in Pune that gave small business and two wheeler loans. Everything ran in the company's own data centre on the outskirts of the city: 40 physical servers running VMware, a loan ledger on Oracle and a KYC database with scanned PAN and Aadhaar documents. On a normal day the loan portal handled about 8,000 applications. The servers were already 85% busy.

In August 2026 the business team announced a festive season campaign for Navratri and Dhanteras and expected 60,000 applications a day at the peak. The hardware vendor quoted ₹1.2 crore for new servers and a delivery time of 14 weeks, which landed after Diwali. The compliance head added another condition: the loan ledger and KYC records had to stay inside the company's own data centre for now, partly because of RBI outsourcing rules and partly because the board was not ready to move them.

So the question on Aadhya's desk was not simply "should we move to the cloud?" It was "which parts go where, and how do they talk to each other?" That is exactly what public, private and hybrid cloud are about.

![Map of this topic. A black header node reads Public, Private, Hybrid and points to six parts. The three models, who owns the hardware. Building the link, VPN with the CLI and Terraform. Public and private, AWS, OpenStack and VMware. Choosing a model, Aadhya's festive season. Hybrid architecture, VPN, Direct Connect (DX) and Outposts. Interview questions, what they really ask.](../images/aws-public-vs-private-vs-hybrid-cloud/1796032871868-505211751.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Three Models Actually Are

> 💡 **In one line**
> 
> Public, private and hybrid cloud are deployment models that answer one question: whose hardware runs your workloads, a shared provider's (public), your own organisation's (private), or both connected together as one setup (hybrid).

These models are about **where** and **for whom** the infrastructure runs. They are a different idea from IaaS, PaaS and SaaS, which describe **how much** of the stack the provider manages. The next topic covers those.

- **Public cloud:** a provider such as AWS, Microsoft Azure or Google Cloud owns huge data centres and rents capacity to many customers over the internet. You pay for what you use.
- **Private cloud:** cloud style infrastructure (self service, automation, pooled resources) used by one organisation only, usually on hardware it owns or leases.
- **Hybrid cloud:** a private environment and a public cloud joined by a secure network link and managed as one platform, so workloads and data can live in either place.

NIST, whose cloud definition most textbooks follow, also lists a fourth model called **community cloud**, shared by organisations with common needs. You will rarely meet it in interviews. You will meet **multi cloud** often: using more than one public provider, such as AWS for the app and Google Cloud for analytics. Multi cloud and hybrid can overlap, but they are not the same thing.

---

## 2. Public and Private Cloud Up Close

#### Public cloud

In the public cloud, the provider owns the buildings, power, servers and network. Your EC2 instance may sit on the same physical rack as another company's workload, kept apart by the hypervisor and the network. For an Indian team the usual choices on AWS are the Mumbai Region (`ap-south-1`) and the Hyderabad Region (`ap-south-2`), so data can stay inside India.

The big advantages are speed and elasticity: a new server in about a minute, hundreds more for a sale, and managed services like Amazon RDS so you do not run databases by hand. The costs are a monthly bill that can surprise you, less control over the physical layer, and charges for data leaving the cloud.

#### Private cloud

A private cloud is not just "servers in our basement". It means those servers are pooled and offered through self service and APIs, the way a public cloud works. Common building blocks are VMware Cloud Foundation, OpenStack, Nutanix and Red Hat OpenShift running on owned hardware. It can sit in your own data centre or in a colocation facility, or a provider can host dedicated hardware just for you.

You get full control over hardware, location and network, and predictable cost for steady loads. You also own every problem: capacity planning months ahead, hardware failures, patching the virtualisation layer and paying for spare capacity that sits idle.

> **Note**
> 
> Aadhya's 40 VMware servers were a private environment, but they were not truly a private cloud. Developers raised a ticket and waited three days for a VM. Self service is what makes it a cloud.

---

## 3. Hybrid Cloud: How the Two Sides Connect

A hybrid setup lives or dies on its network link. On AWS there are three main ways to join a data centre to a VPC, plus one way to bring AWS into the data centre.

- **AWS Site-to-Site VPN:** two encrypted IPsec tunnels over the normal internet between your firewall and AWS. Quick to set up, billed per connection hour plus data transfer, but internet latency can vary.
- **AWS Direct Connect:** a private fibre connection from your data centre or a partner location to AWS. Dedicated connections come at speeds such as 1, 10 and 100 Gbps, and partners offer hosted connections from 50 Mbps upward. Steadier latency, but setup takes weeks.
- **AWS Transit Gateway:** a hub that joins many VPCs and VPN or Direct Connect links, useful once you have more than a handful of networks.
- **AWS Outposts:** AWS installs racks or servers in your own data centre that run services like EC2 and EBS, managed through the same console and APIs as a Region.

![Hybrid architecture in two rows. Top row from left to right: the Pune data centre with the ledger and KYC data, then the customer gateway, a firewall with a public IP, then the Site-to-Site VPN with two IPsec tunnels, highlighted in yellow. Second row: the virtual private gateway attached to the VPC, then the AWS Mumbai VPC running the loan portal and document OCR, shown as the black final node.](../images/aws-public-vs-private-vs-hybrid-cloud/1796032872874-855402913.png)

*Traffic leaves the data centre firewall, crosses two encrypted tunnels and enters the VPC through the virtual private gateway.*

Microsoft has Azure Arc and Azure Local, and Google has Google Distributed Cloud. The idea is the same: one way to manage owned and rented hardware.

---

## 4. The Three Models Side by Side

|  | Public cloud | Private cloud | Hybrid cloud |
|---|---|---|---|
| Who owns the hardware | The provider | Your organisation or a dedicated host | Both |
| Upfront cost | Nearly zero | High, servers and licences | Medium, keep some hardware |
| Time to add capacity | Minutes | Weeks to months | Minutes for the public part |
| Control over location and hardware | Choose a Region, not the rack | Full control | Full for private, partial for public |
| Who patches the physical layer | The provider | Your team | Split by side |
| Typical users | Startups, web apps, SaaS products | Defence, some banks, steady heavy loads | Banks, insurers, manufacturers mid migration |
| Main risk | Bill shocks, misconfiguration | Idle capacity, slow change | Network and operational complexity |

---

## 5. Building the Hybrid Link on AWS

Here is the Site-to-Site VPN Aadhya built first, using the AWS CLI. Run these from a laptop or CloudShell with permissions for EC2 networking. The IDs in the outputs are examples from a test account; yours will differ.

#### Step 1: tell AWS about your firewall and create the gateway

```bash
aws ec2 create-customer-gateway \
  --type ipsec.1 \
  --public-ip 203.0.113.10 \
  --bgp-asn 65000 \
  --region ap-south-1

aws ec2 create-vpn-gateway --type ipsec.1 --amazon-side-asn 64512
aws ec2 attach-vpn-gateway --vpn-gateway-id vgw-04c9e1f2a7b3d5e61 --vpc-id vpc-0f2a9c41e7d3b8a55
```

*The customer gateway is only a record of your firewall's public IP and ASN. The virtual private gateway is the AWS end, attached to one VPC.*

```plaintext
{
    "CustomerGateway": {
        "BgpAsn": "65000",
        "CustomerGatewayId": "cgw-0a1b2c3d4e5f60718",
        "IpAddress": "203.0.113.10",
        "State": "available",
        "Type": "ipsec.1",
        "Tags": []
    }
}
```

#### Step 2: create the VPN and the routes

```bash
aws ec2 create-vpn-connection \
  --type ipsec.1 \
  --customer-gateway-id cgw-0a1b2c3d4e5f60718 \
  --vpn-gateway-id vgw-04c9e1f2a7b3d5e61 \
  --options '{"StaticRoutesOnly":true}'

aws ec2 create-vpn-connection-route \
  --vpn-connection-id vpn-0e7d21c4b9a8f3016 \
  --destination-cidr-block 10.20.0.0/16

aws ec2 enable-vgw-route-propagation \
  --route-table-id rtb-0b5e8a2f6c1d9e347 \
  --gateway-id vgw-04c9e1f2a7b3d5e61
```

*`StaticRoutesOnly` suits a firewall without BGP. The route tells AWS that 10.20.0.0/16 lives in Pune, and propagation adds it to the private subnets' route table.*

After the network team loads the downloaded configuration into the firewall, check that both tunnels are up.

```bash
aws ec2 describe-vpn-connections \
  --vpn-connection-ids vpn-0e7d21c4b9a8f3016 \
  --query 'VpnConnections[0].VgwTelemetry[].[OutsideIpAddress,Status]' \
  --output table
```

```plaintext
------------------------------
|   DescribeVpnConnections   |
+----------------+-----------+
|  13.126.40.17  |  UP       |
|  65.0.212.88   |  UP       |
+----------------+-----------+
```

Two tunnels exist for a reason. AWS does maintenance on one at a time, so a firewall configured with only one tunnel will lose the link during that work.

#### The same link in Terraform

Once it worked, Aadhya moved the setup into Terraform so changes went through pull requests.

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
  type = string
}

variable "private_route_table_id" {
  type = string
}

resource "aws_customer_gateway" "pune_dc" {
  bgp_asn    = 65000
  ip_address = "203.0.113.10"
  type       = "ipsec.1"

  tags = {
    Name = "pune-dc-firewall"
  }
}

resource "aws_vpn_gateway" "main" {
  vpc_id          = var.vpc_id
  amazon_side_asn = 64512

  tags = {
    Name = "lending-vgw"
  }
}

resource "aws_vpn_connection" "pune" {
  customer_gateway_id = aws_customer_gateway.pune_dc.id
  vpn_gateway_id      = aws_vpn_gateway.main.id
  type                = "ipsec.1"
  static_routes_only  = true
}

resource "aws_vpn_connection_route" "dc_network" {
  destination_cidr_block = "10.20.0.0/16"
  vpn_connection_id      = aws_vpn_connection.pune.id
}

resource "aws_vpn_gateway_route_propagation" "private" {
  vpn_gateway_id = aws_vpn_gateway.main.id
  route_table_id = var.private_route_table_id
}
```

*Each resource maps to one CLI step above. `aws_vpn_gateway_route_propagation` replaces the manual route propagation command.*

---

## 6. How to Choose a Model

![Decision flow from top to bottom. A yellow question asks: must some systems stay on your own hardware? If no, the answer is public cloud, rent everything and pay per use, shown in black. If yes, a second yellow question asks: do you need burst capacity or managed services too? If yes, the answer is hybrid cloud, joining both sides with VPN or Direct Connect (DX), shown in black. If no, the answer is private cloud, self service on owned servers, shown in white.](../images/aws-public-vs-private-vs-hybrid-cloud/1796032873661-559396723.png)

*Most companies that already own a data centre land on hybrid for a few years.*

Real reasons to keep something private include regulation or contracts that name a location, very low latency to machines on a factory floor, licences tied to physical hardware, and steady heavy loads that already run cheaply on paid off servers. "We have always done it this way" is not on the list.

> 💡 **Hybrid is usually a stage, not a destination**
> 
> Many teams start hybrid to move one piece at a time. Others stay hybrid for good because a few systems must remain on owned hardware. Both are fine, as long as the split is a decision someone wrote down, not an accident.

---

## 7. Aadhya's Festive Season, Replayed Properly

Instead of waiting 14 weeks for ₹1.2 crore of hardware, Aadhya proposed a hybrid design and had it running in four weeks.

1. **Split the workloads:** the loan ledger and KYC database stayed in Pune. The loan portal and the document OCR service, which only needed scanned images for a few seconds, moved to the Mumbai Region.
2. **Build the link:** a Site-to-Site VPN with both tunnels up, created from Terraform and reviewed by the network team.
3. **Keep data where it belongs:** the portal wrote approved applications back to the Pune ledger over the VPN, and the OCR service deleted images after processing.
4. **Scale the public part:** the portal ran in an Auto Scaling group across two Availability Zones, growing from 4 to 26 instances on Dhanteras.
5. **Plan the next step:** a Direct Connect order went in for the next financial year, once traffic justified it.

On the peak day the portal handled 64,000 applications with no outage. The extra AWS bill for October came to about ₹3.1 lakh, and the instances scaled back down to 4 after Diwali. The compliance head signed off because the ledger never left the building.

---

## 8. Common Myths

**✅ Pros**

- Reality: public cloud Regions in India, such as Mumbai and Hyderabad, can keep data inside the country.
- Reality: private cloud needs self service and automation; a rack of VMs behind a ticket queue is just a data centre.
- Reality: hybrid adds a network link, two sets of tools and more to monitor, so it needs a real reason.
- Reality: providers secure the physical layer well, but most breaches come from customer misconfiguration in any model.

**❌ Cons**

- Myth: data in a public cloud always leaves India.
- Myth: any company with its own servers already has a private cloud.
- Myth: hybrid is automatically the safest and cheapest option.
- Myth: private cloud is secure by default and public cloud is not.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Configuring only one VPN tunnel | The link drops during AWS tunnel maintenance | Configure both tunnels on the firewall |
| Overlapping IP ranges in the VPC and data centre | Routes clash and traffic goes nowhere | Plan CIDR ranges for both sides before building |
| Confusing hybrid with multi cloud | Wrong answers in design reviews and interviews | Hybrid joins owned and rented; multi cloud uses several providers |
| Chatty calls across the VPN | Every page load waits on many round trips to Pune | Keep tightly coupled services on the same side |
| Ignoring data transfer charges | The monthly bill grows with traffic out of AWS | Estimate egress in the Pricing Calculator early |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Public vs private vs hybrid cloud? | Who owns the hardware, who it serves, how the two sides connect |
| Hybrid vs multi cloud? | Owned plus rented versus more than one public provider; they can overlap |
| How do you connect a data centre to AWS? | Site-to-Site VPN with two tunnels, Direct Connect, Transit Gateway for many networks |
| When would you keep a workload private? | Regulation, latency to local machines, hardware tied licences, steady paid off loads |
| What is AWS Outposts? | AWS managed racks or servers in your data centre using the same APIs as a Region |

#### A weak answer and a strong one

> Public cloud is AWS, private cloud is your own servers, and hybrid is a mix of both.

> The difference is who owns the hardware and who it serves. Public cloud is a provider's shared infrastructure billed per use, private cloud is self service infrastructure for one organisation, and hybrid joins them over a VPN or Direct Connect so they work as one platform. At my last company we kept the loan ledger on premises for compliance and burst the loan portal into the Mumbai Region over a Site-to-Site VPN, which handled eight times normal traffic without buying hardware.

The strong answer defines the models by ownership, names the real connection options and gives a concrete reason a workload stayed private. Interviewers usually follow up on the VPN, so be ready to explain the two tunnels.

---

## 11. Try This Today

You can try the AWS side of a hybrid link without a real data centre. Delete everything within the hour, because a VPN connection is billed per hour and is not part of the free tier.

- **Create a VPC:** in the VPC console use **VPC and more** with CIDR 10.0.0.0/16 in `ap-south-1`.
- **Create the gateways:** run the `create-customer-gateway` and `create-vpn-gateway` commands above with a documentation IP like 203.0.113.10, then attach the gateway.
- **Create the VPN:** run `create-vpn-connection`, download the sample configuration for a generic device from the console and read how the two tunnels are defined.
- **Check the state:** run `describe-vpn-connections`; both tunnels will show DOWN because no firewall exists, which is expected.
- **Clean up:** delete the VPN connection, detach and delete the virtual private gateway, then delete the customer gateway.

---

## 12. Key Takeaways

- Public, private and hybrid cloud differ in who owns the hardware and who it serves.
- A private cloud needs self service and automation, not just owned servers.
- Hybrid cloud joins both sides with Site-to-Site VPN, Direct Connect or Outposts and manages them as one.
- Keep a workload private only for a real reason such as regulation, latency or steady paid off load.
- Always configure both VPN tunnels and plan non overlapping IP ranges before building.
- Next up is **IaaS, PaaS, SaaS**, which explains how much of the stack the provider manages for you in each service model.
