# Hosted Zones

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-hosted-zones

Yuvan was the only cloud engineer at a D2C snacks brand in Pune, the kind of company that sells most of its yearly stock in the ten days before Diwali. The domain `nashtabox.in` had always used the free DNS that came with the registrar. Two weeks before the sale, the team decided to move DNS to Amazon Route 53 so that everything lived in one AWS account. Yuvan created a hosted zone in the console, copied the records, changed the name servers at the registrar and went home happy.

The next week Yuvan wanted Terraform to own the zone, so the console zone was deleted and a fresh one was created with `terraform apply`. On the first evening of the sale, at 7:40 PM, the site vanished. Browsers showed *This site can't be reached*, order confirmation emails bounced, and about 9,000 shoppers left in 52 minutes. The founders later estimated ₹3.4 lakh in lost orders. The cause was one line: the new hosted zone had four different name servers, and the registrar still pointed to the four that belonged to the deleted zone.

Nothing was wrong with the servers or the app. Yuvan simply did not understand how the internet finds a hosted zone. This lesson fixes exactly that.

![Map of this topic. A black header node, Hosted Zones, points to six parts in a dashed box. What a zone is, records for one domain. Private zones, DNS inside your VPC. Public vs private, who can see the answers. CLI and Terraform, zones and records as code. NS, SOA and delegation, how the world finds you. Interview questions, plus Yuvan's migration.](../images/aws-hosted-zones/1796033515813-643106378.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Hosted Zone Is

> 💡 **In one line**
> 
> A hosted zone is a container in Amazon Route 53 that holds all the DNS records for one domain, such as nashtabox.in, and its subdomains, and tells Route 53 how to answer DNS queries for them.

A hosted zone is what other tools call a **DNS zone**. You create one hosted zone per domain, and inside it you add **record sets**: A records for IPv4 addresses, AAAA for IPv6, CNAME for aliases, MX for mail, TXT for verification and SPF, and a few more.

Hosted zones are global, not tied to a region. Every zone gets an ID like `Z0612345ABCDEFGHIJKL`, and most CLI and Terraform commands need this ID, not the domain name.

Cost is small but not zero. Each hosted zone costs $0.50 a month for the first 25 zones and $0.10 a month after that, plus a charge per million queries. Queries to **alias records** that point at AWS resources such as an Application Load Balancer or CloudFront distribution are free. A zone you delete within 12 hours of creating it is not charged, which is handy for practice.

---

## 2. Public and Private Hosted Zones

|  | Public hosted zone | Private hosted zone |
|---|---|---|
| Who can query it | Anyone on the internet | Only resources inside the VPCs you associate |
| Typical names | nashtabox.in, api.nashtabox.in | internal.nashtabox.in, db.corp.local |
| Needs a registered domain | Yes, to be reachable from the internet | No, any name works inside the VPC |
| Needs registrar NS change | Yes, delegation is how resolvers find it | No, the VPC resolver finds it directly |
| VPC settings needed | None | enableDnsSupport and enableDnsHostnames set to true |
| Common use | Websites, APIs, email records | Database endpoints, internal services, split horizon DNS |

You can have a public and a private zone with the *same* name. Inside the VPC, the private zone wins. Outside, the public one answers. This is called **split horizon DNS**, and it lets `api.nashtabox.in` resolve to a private IP for internal callers and to the public load balancer for everyone else.

---

## 3. NS, SOA and Delegation

When you create a public hosted zone, Route 53 adds two records you did not ask for. Do not delete them.

- **NS record:** lists the four Route 53 name servers assigned to this zone. They come from four different top level domains, .com, .net, .org and .co.uk, so one TLD outage cannot take your DNS down.
- **SOA record:** the start of authority. It names the primary name server, the contact `hostmaster.amazon.com` and timers such as the negative caching TTL.

Listing the records of a new zone shows both. The output below is from the AWS CLI v2; your zone ID and name servers will differ.

```bash
aws route53 list-resource-record-sets \
  --hosted-zone-id Z0612345ABCDEFGHIJKL \
  --query 'ResourceRecordSets[].[Name,Type,TTL]' --output table
```

*The `--query` flag trims the JSON down to name, type and TTL.*

```plaintext
----------------------------------------
|        ListResourceRecordSets        |
+----------------+-------+-------------+
|  nashtabox.in. |  NS   |  172800     |
|  nashtabox.in. |  SOA  |  900        |
+----------------+-------+-------------+
```

The NS record inside the zone is only half of the story. The internet finds your zone through **delegation**: the `.in` registry must hold NS records for `nashtabox.in` that point to the same four name servers. You set those at your registrar. If the two lists do not match, resolvers ask the wrong servers and get no answer.

![Flow of a public DNS lookup in two rows. Top row: the browser asks for nashtabox.in, a resolver such as the ISP resolver or 8.8.8.8 takes the question, and the .in TLD servers reply with the NS records set at the registrar, highlighted in yellow. Bottom row: the resolver then asks the Route 53 name servers, the four awsdns hosts, highlighted in yellow, and the hosted zone answers with the A record holding the ALB IPs, shown in black.](../images/aws-hosted-zones/1796033517126-193164461.png)

*The registrar's NS records are the bridge between the .in registry and your hosted zone.*

That is exactly where Yuvan's sale broke. Deleting a zone and creating a new one gives you a new set of four name servers. The registrar still pointed at the old set, and those servers no longer had a zone for the domain.

---

## 4. Creating Zones and Records with the CLI

#### Create the public zone

```bash
aws route53 create-hosted-zone \
  --name nashtabox.in \
  --caller-reference nashtabox-2026-11-30-01
```

*The caller reference is any unique string. It stops a retried command from creating a second zone by accident.*

```plaintext
{
    "Location": "https://route53.amazonaws.com/2013-04-01/hostedzone/Z0612345ABCDEFGHIJKL",
    "HostedZone": {
        "Id": "/hostedzone/Z0612345ABCDEFGHIJKL",
        "Name": "nashtabox.in.",
        "CallerReference": "nashtabox-2026-11-30-01",
        "Config": {
            "PrivateZone": false
        },
        "ResourceRecordSetCount": 2
    },
    "ChangeInfo": {
        "Id": "/change/C08123456ABCDEFGHIJK",
        "Status": "PENDING",
        "SubmittedAt": "2026-11-30T06:12:41.512000+00:00"
    },
    "DelegationSet": {
        "NameServers": [
            "ns-1384.awsdns-45.org",
            "ns-612.awsdns-12.net",
            "ns-1913.awsdns-47.co.uk",
            "ns-221.awsdns-27.com"
        ]
    }
}
```

#### Add records with a change batch

Records are changed through a JSON **change batch**. `UPSERT` creates a record or replaces it if it exists, so the same file is safe to run twice.

```json
{
  "Comment": "Apex and www to the ALB, mail records for Google Workspace",
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "nashtabox.in",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "ZP97RAFLXTNZK",
          "DNSName": "dualstack.web-alb-1182736455.ap-south-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "www.nashtabox.in",
        "Type": "CNAME",
        "TTL": 300,
        "ResourceRecords": [{ "Value": "nashtabox.in" }]
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "nashtabox.in",
        "Type": "MX",
        "TTL": 3600,
        "ResourceRecords": [{ "Value": "1 smtp.google.com" }]
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "nashtabox.in",
        "Type": "TXT",
        "TTL": 3600,
        "ResourceRecords": [{ "Value": "\"v=spf1 include:_spf.google.com ~all\"" }]
      }
    }
  ]
}
```

*records.json. The apex uses an alias A record because a CNAME is not allowed at the zone apex. ZP97RAFLXTNZK is the fixed hosted zone ID for Application Load Balancers in ap-south-1, not your own zone ID.*

```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id Z0612345ABCDEFGHIJKL \
  --change-batch file://records.json

aws route53 wait resource-record-sets-changed --id C0F31A9B2E7XYZ4KQ1M
dig +short nashtabox.in A @ns-221.awsdns-27.com
```

*Apply the batch, wait until the change reaches every Route 53 name server, then ask one of the zone's own name servers directly.*

```plaintext
{
    "ChangeInfo": {
        "Id": "/change/C0F31A9B2E7XYZ4KQ1M",
        "Status": "PENDING",
        "SubmittedAt": "2026-11-30T06:20:03.118000+00:00",
        "Comment": "Apex and www to the ALB, mail records for Google Workspace"
    }
}
13.234.118.47
65.0.212.9
```

The `wait` command returns once the status becomes `INSYNC`, usually within a minute. Querying with `@ns-221.awsdns-27.com` proves the zone is correct *before* you touch the registrar.

---

## 5. Private Hosted Zones Inside a VPC

Private zones are created the same way, with a VPC attached at birth.

```bash
aws route53 create-hosted-zone \
  --name internal.nashtabox.in \
  --caller-reference internal-2026-11-30-01 \
  --vpc VPCRegion=ap-south-1,VPCId=vpc-0a1b2c3d4e5f67890 \
  --hosted-zone-config Comment=internal-services,PrivateZone=true

aws ec2 describe-vpc-attribute \
  --vpc-id vpc-0a1b2c3d4e5f67890 --attribute enableDnsHostnames
```

*Both VPC DNS attributes must be true, or instances will not resolve names from the private zone.*

```plaintext
{
    "VpcId": "vpc-0a1b2c3d4e5f67890",
    "EnableDnsHostnames": {
        "Value": true
    }
}
```

Inside the VPC, every instance sends DNS queries to the **Route 53 Resolver**, which sits at the VPC CIDR base address plus two (for example `10.0.0.2`) and also at `169.254.169.253`. The resolver checks private zones associated with the VPC first.

![Decision flow inside a VPC from top to bottom. An EC2 instance in the VPC asks for db.internal.nashtabox.in. The query goes to the Route 53 Resolver at the VPC base address plus two, highlighted in yellow. A check node asks whether a matching private zone is associated with this VPC. If yes, the private hosted zone answers with 10.0.12.34, shown in black. If no, the query goes to public DNS for a normal internet lookup, shown in grey.](../images/aws-hosted-zones/1796033517935-30288764.png)

*Private zones are checked first, and only by resources in associated VPCs.*

> 💡 **The trap that catches seniors too**
> 
> If a private zone exists for a name, the Resolver answers only from that zone. Create a private zone called nashtabox.in, forget to copy the public www record into it, and every server in that VPC gets NXDOMAIN for www.nashtabox.in, even though the public internet resolves it fine. The Resolver does not fall back to public DNS for a name the private zone covers.

---

## 6. Managing Zones with Terraform

Production DNS should live in code. The file below creates a public zone on a **reusable delegation set**, an apex alias to an existing ALB, and a private zone for the database.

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

data "aws_lb" "web" {
  name = "web-alb"
}

resource "aws_route53_delegation_set" "main" {
  reference_name = "nashtabox"
}

resource "aws_route53_zone" "public" {
  name              = "nashtabox.in"
  delegation_set_id = aws_route53_delegation_set.main.id

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route53_record" "apex" {
  zone_id = aws_route53_zone.public.zone_id
  name    = "nashtabox.in"
  type    = "A"

  alias {
    name                   = data.aws_lb.web.dns_name
    zone_id                = data.aws_lb.web.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_zone" "internal" {
  name = "internal.nashtabox.in"

  vpc {
    vpc_id = var.vpc_id
  }
}

resource "aws_route53_record" "db" {
  zone_id = aws_route53_zone.internal.zone_id
  name    = "db.internal.nashtabox.in"
  type    = "CNAME"
  ttl     = 60
  records = ["orders-db.c9x2abcd1234.ap-south-1.rds.amazonaws.com"]
}

output "name_servers" {
  value = aws_route53_zone.public.name_servers
}
```

*main.tf. Checked with terraform fmt and terraform validate.*

- **aws_route53_delegation_set:** reserves four name servers you can reuse. If the zone is ever recreated on the same set, the name servers stay the same, so the registrar never goes stale. Reusable sets work only for public zones and are managed through the API, CLI or Terraform, not the console.
- **prevent_destroy:** makes `terraform destroy` or a plan that replaces the zone fail loudly instead of silently deleting it.
- **alias block:** uses the ALB's own DNS name and zone ID, read from the data source, so you never hardcode ZP97RAFLXTNZK.
- **output name_servers:** prints the four servers to paste at the registrar.

---

## 7. Yuvan's Migration, Done Properly

After the outage, Yuvan wrote a runbook and used it for the company's second domain a month later. Nobody noticed the move.

1. **Lower the old TTLs:** two days earlier, set TTLs at the old DNS provider to 300 seconds so changes spread fast.
2. **Create the zone in code:** run `terraform apply` with a reusable delegation set and `prevent_destroy`.
3. **Copy every record:** A, CNAME, MX, TXT, and verification records for tools like Google Workspace and SES. Mail records were the ones missed last time.
4. **Test before switching:** query each record with `dig @ns-221.awsdns-27.com` and compare with the old provider's answers.
5. **Change NS at the registrar:** paste the four name servers from the Terraform output.
6. **Verify delegation:** run the check script below until it prints OK, and keep the old DNS live for 48 hours because resolvers can cache the old NS records for up to two days.

```bash
#!/usr/bin/env bash
set -euo pipefail

zone_id="$1"
domain="$2"

expected=$(aws route53 get-hosted-zone --id "$zone_id" \
  --query 'DelegationSet.NameServers' --output text | tr '\t' '\n' | sort)
actual=$(dig +short NS "$domain" @8.8.8.8 | sed 's/\.$//' | sort)

if [ "$expected" = "$actual" ]; then
  echo "OK: $domain is delegated to hosted zone $zone_id"
else
  echo "MISMATCH for $domain"
  echo "Hosted zone name servers:"
  echo "$expected"
  echo "Public DNS sees:"
  echo "$actual"
  exit 1
fi
```

*check-ns.sh, passes shellcheck. It compares the zone's name servers with what a public resolver sees.*

```plaintext
$ ./check-ns.sh Z0612345ABCDEFGHIJKL nashtabox.in
OK: nashtabox.in is delegated to hosted zone Z0612345ABCDEFGHIJKL
```

Had this script run in CI after Yuvan's Terraform change, it would have printed MISMATCH hours before the sale, and the 52 minute outage would never have happened.

---

## 8. Common Myths

**✅ Pros**

- Reality: a new zone gets new name servers, and the registrar must be updated or reuse a delegation set.
- Reality: Route 53 changes reach its own name servers in about a minute; the slow part is resolver caching by TTL.
- Reality: a private zone can use any name, even one you do not own, because only your VPCs can see it.
- Reality: alias records to AWS resources cost nothing per query and work at the zone apex.

**❌ Cons**

- Myth: deleting and recreating a hosted zone is harmless if the records are the same.
- Myth: every Route 53 change takes 48 hours to work.
- Myth: private hosted zones need a registered domain.
- Myth: alias records are just CNAMEs with a different name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Recreating a public zone | New name servers, registrar points to dead ones, site disappears | Use a reusable delegation set and prevent_destroy |
| Two zones with the same name | Registrar points to one, you edit the other, changes never show | Keep one public zone per domain and delete strays |
| CNAME at the apex | Route 53 rejects it, since the apex already has NS and SOA | Use an alias A or AAAA record |
| Forgetting MX and TXT on migration | Email bounces and domain verification fails | Export every record from the old provider first |
| Private zone shadows public names | Servers in the VPC get NXDOMAIN for public records | Copy needed records or use a subdomain like internal |
| VPC DNS attributes off | Instances cannot resolve the private zone | Set enableDnsSupport and enableDnsHostnames to true |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a hosted zone? | Container of records for one domain in Route 53, global, has an ID, NS and SOA by default |
| Public vs private hosted zone? | Internet vs associated VPCs, registrar delegation vs VPC resolver, VPC DNS attributes |
| Why can't you put a CNAME at the apex? | DNS rules forbid CNAME beside other records like NS and SOA; use an alias record |
| Site down after recreating a zone, why? | New name servers, stale NS at registrar, fix delegation, use reusable delegation sets |
| What is split horizon DNS? | Same name in a public and private zone, VPC clients get private answers |
| How do you migrate DNS without downtime? | Lower TTL, copy records, test against new NS, switch NS, keep old DNS for 48 hours |

#### A weak answer and a strong one

> A hosted zone is where we keep DNS records in Route 53. Public is for the internet and private is for internal use.

> A hosted zone is the Route 53 container for one domain's records. A public zone is found through delegation, so the NS records at the registrar must match the zone's four name servers; a private zone is answered only by the VPC Resolver for associated VPCs. Once I saw a site go down because a zone was recreated with new name servers, so now I use a reusable delegation set, prevent_destroy in Terraform and a CI check that compares NS records.

The strong answer explains delegation, the part most candidates skip, and ends with a real failure and its fixes.

---

## 11. Try This Today

This costs nothing if you delete the zone within 12 hours of creating it, and you do not need to own a domain.

- **Create:** a public zone for a made up name with `aws route53 create-hosted-zone --name practice-zone.in --caller-reference try-001` and note the four name servers.
- **Add:** an A record with a change batch that points `test.practice-zone.in` to `192.0.2.10`, a documentation IP.
- **Query:** it with `dig +short test.practice-zone.in @` followed by one of your name servers. It answers even though no registrar points to it.
- **Clean up:** delete the record with a `DELETE` change batch, then run `aws route53 delete-hosted-zone --id` with your zone ID.

---

## 12. Key Takeaways

- A hosted zone holds all DNS records for one domain in Route 53 and comes with NS and SOA records.
- Public zones are reached through delegation, so the registrar's NS records must match the zone's four name servers.
- Private zones answer only inside associated VPCs and need both VPC DNS attributes turned on.
- Use alias records at the apex, UPSERT change batches, and test against the zone's own name servers before switching.
- Protect production zones with reusable delegation sets, prevent_destroy and an automated NS check.
- Next up is **KMS**, which covers how AWS creates, stores and controls the encryption keys behind S3, EBS, RDS and your own apps.
