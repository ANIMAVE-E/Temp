# Route 53

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-53

Avni was the SRE at an edtech startup in Bengaluru that runs mock tests for engineering entrance exams. On the evening a big exam's answer key came out, about 2 lakh students logged in within 30 minutes to check their scores. The app ran on AWS in Mumbai behind an Application Load Balancer, and the domain's DNS was managed at the registrar's control panel, where someone had added two A records pointing straight at the load balancer's IP addresses.

At 7:05 PM, as traffic climbed, the load balancer scaled out and some of its IP addresses changed. The registrar still handed out the old ones, with a TTL of one hour. For about 40 minutes, roughly a third of students saw timeouts, and the support WhatsApp group filled with screenshots. Nothing was wrong with the servers. DNS was sending people to an address that no longer belonged to the app. Avni spent the next week moving DNS to **Amazon Route 53** and setting it up properly.

![Map of this topic. A black header node labelled Amazon Route 53 points to a dashed box with six parts: what Route 53 does: DNS, domains and checks. Building it with the CLI and Terraform. Zones and records: public, private and alias. Route 53 at work, Avni's results day. Routing policies: weighted and failover. And interview questions, what they really ask, in grey.](../images/aws-route-53/1796023411713-559225962.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route 53 Actually Is

> 💡 **In one line**
> 
> Amazon Route 53 is AWS's managed DNS service: it answers DNS queries for your domains from a global network of name servers, registers domain names, and can route users based on health, latency, location or weights.

DNS turns a name like `app.example.com` into an IP address a computer can connect to. You will study DNS itself in depth in the next topic. Here the focus is on how Route 53 does the job on AWS.

Route 53 does three jobs. It is an **authoritative DNS service**, meaning it holds the real records for your domain and answers for them. It is a **domain registrar**, so you can buy domains like `example.com` inside AWS. And it does **health checking**, so it can stop sending users to a server that is down. The name comes from port 53, the port DNS uses, and from Route 66, the famous American highway.

Route 53 is one of the few AWS services with a 100% availability SLA, because its name servers are spread across many locations worldwide.

---

## 2. Hosted Zones and Records

A **hosted zone** is a container for all the DNS records of one domain. When you create one, Route 53 adds two records automatically: an **NS** record listing four name servers, and an **SOA** record. Leave those alone.

- **Public hosted zone:** answers queries from the internet for a domain like `example.com`. Costs 0.50 USD per month for each of the first 25 zones, plus a small charge per million queries.
- **Private hosted zone:** answers only inside the VPCs you associate with it, for internal names like `db.internal.example.com`.

| Record type | What it maps | Example |
|---|---|---|
| A | Name to IPv4 address | app.example.com to 13.235.10.21 |
| AAAA | Name to IPv6 address | app.example.com to 2406:da1a::1 |
| CNAME | Name to another name, never at the zone apex | www.example.com to app.example.com |
| MX | Mail servers for the domain | 10 mail.example.com |
| TXT | Free text, used for verification and SPF | v=spf1 include:amazonses.com ~all |
| Alias (A or AAAA) | Name to an AWS resource, works at the apex | example.com to an ALB or CloudFront |

**Alias records** are the feature that would have saved Avni. Instead of storing fixed IPs, an alias points at an AWS resource such as an ALB, a CloudFront distribution, an S3 website endpoint or API Gateway. Route 53 looks up the resource's current IPs every time, so when the ALB changes addresses, answers change with it. Alias queries to AWS resources are free, and unlike a CNAME, an alias can sit at the zone apex, `example.com` itself.

---

## 3. How a Query Reaches Route 53

![DNS lookup from top to bottom: the student's browser opens app.example.com. It asks a recursive resolver such as the ISP's DNS or 8.8.8.8. The resolver asks the Route 53 name servers, which are authoritative for example.com, in yellow. They read the hosted zone record, an alias A record to the ALB, in yellow. The answer with the ALB IPs is cached for the 60 second TTL. Finally, in black, the browser connects to the load balancer.](../images/aws-route-53/1796023412371-820399282.png)

*Route 53 is the authoritative answer at the end of the chain. Resolvers cache that answer for the TTL.*

Route 53 never talks to the browser directly. A **recursive resolver**, usually your ISP's or a public one, finds the authoritative name servers for the domain and asks them. The answer is then cached for the record's **TTL** (time to live). That is why Avni's one hour TTL hurt so much: resolvers kept serving the dead IPs for up to an hour.

> **Note**
> 
> If you buy a domain at another registrar, Route 53 answers nothing until you copy the four NS values from your hosted zone into the registrar's name server settings. This step is missed more often than any other.

---

## 4. Routing Policies

Every record has a routing policy that decides which answer to give when there are several options.

| Policy | How it answers | Typical use |
|---|---|---|
| Simple | Returns the record's values, no health checks | One resource, small sites |
| Weighted | Splits answers by weight, such as 90 and 10 | Canary releases, blue green cutovers |
| Latency | Picks the region with lowest latency for the user | Apps running in several regions |
| Failover | Primary while healthy, secondary when not | Disaster recovery, maintenance pages |
| Geolocation | Answers by the user's country or continent | Language sites, legal restrictions |
| Geoproximity | By distance, with an adjustable bias | Shifting load between regions |
| Multivalue answer | Up to eight healthy records at random | Simple client side load spreading |
| IP based | By the client's IP range | Sending one ISP's users to a nearer endpoint |

Health checks make the smart policies work. A Route 53 health check probes an endpoint over HTTP, HTTPS or TCP from checkers in several regions, by default every 30 seconds, and marks it unhealthy after 3 failures in a row. For alias records pointing at an ALB, setting `EvaluateTargetHealth` to true lets Route 53 use the load balancer's own target health as well.

---

## 5. Working with Route 53 from the CLI

Create a public hosted zone. The caller reference only has to be unique.

```bash
aws route53 create-hosted-zone --name example.com --caller-reference "zone-$(date +%s)" \
  --query 'DelegationSet.NameServers' --output text
```

```plaintext
ns-1452.awsdns-53.org	ns-371.awsdns-46.com	ns-1973.awsdns-54.co.uk	ns-760.awsdns-31.net
```

Those four name servers, one each on .com, .net, .org and .co.uk, go into the registrar. Next, an alias record for the apex that points at the Mumbai ALB. The `HostedZoneId` inside `AliasTarget` is the ALB's own zone ID, which you read from `aws elbv2 describe-load-balancers` as `CanonicalHostedZoneId`.

```json
{
  "Comment": "Apex alias to the Mumbai ALB",
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "example.com",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "ZP97RAFLXTNZK",
          "DNSName": "dualstack.prod-alb-1234567890.ap-south-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    }
  ]
}
```

*alias.json. UPSERT creates the record or replaces it if it exists.*

```bash
aws route53 change-resource-record-sets --hosted-zone-id Z0123456789ABCDEFGHIJ \
  --change-batch file://alias.json --query 'ChangeInfo.Id' --output text
aws route53 wait resource-record-sets-changed --id /change/C2682N5HXP0BZ4
dig example.com +noall +answer
```

*Apply the change, wait until it is INSYNC on all Route 53 servers, then query it.*

From a laptop in Bengaluru the dig answer looks like this; your IPs will differ. Note the 60 second TTL Route 53 uses for ALB aliases.

```plaintext
example.com.		60	IN	A	13.235.10.21
example.com.		60	IN	A	3.110.45.87
```

---

## 6. Failover Routing in Terraform

For results day, Avni built a standby copy of the app in the Hyderabad region and put failover routing in front of both.

```hcl
resource "aws_route53_health_check" "mumbai" {
  fqdn              = aws_lb.mumbai.dns_name
  port              = 443
  type              = "HTTPS"
  resource_path     = "/healthz"
  request_interval  = 30
  failure_threshold = 3
}

resource "aws_route53_record" "api_primary" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "api.example.com"
  type            = "A"
  set_identifier  = "mumbai"
  health_check_id = aws_route53_health_check.mumbai.id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = aws_lb.mumbai.dns_name
    zone_id                = aws_lb.mumbai.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "api_secondary" {
  zone_id        = aws_route53_zone.main.zone_id
  name           = "api.example.com"
  type           = "A"
  set_identifier = "hyderabad"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = aws_lb.hyderabad.dns_name
    zone_id                = aws_lb.hyderabad.zone_id
    evaluate_target_health = true
  }
}
```

*Two records share one name. set_identifier tells them apart, and the health check decides which one answers.*

![Failover routing decision from top to bottom: a DNS query for api.example.com reaches a yellow decision, is Mumbai healthy, based on the health check result. If yes, Route 53 returns the primary record, Mumbai in ap-south-1. If no, it returns the secondary record, Hyderabad in ap-south-2. Both lead to the black outcome: students get answers from a healthy region.](../images/aws-route-53/1796023412986-184320860.png)

*Route 53 checks health before it answers, so DNS itself steers users away from a broken region.*

---

## 7. Avni's Next Results Day

1. **Move the zone:** create the hosted zone, copy every record from the registrar, then lower the old TTLs to 60 seconds a day before switching.
2. **Switch the name servers:** paste the four Route 53 NS values into the registrar.
3. **Replace fixed IPs:** swap the two A records for one alias record pointing at the ALB.
4. **Add a health check:** HTTPS on `/healthz` every 30 seconds, failing after 3 misses.
5. **Add failover:** primary in Mumbai, secondary in Hyderabad, as in the Terraform above.
6. **Test it:** make `/healthz` return 503 in Mumbai during a quiet hour and watch `dig` switch.

Two months later, on the next big results evening, a bad deploy broke the Mumbai API at 7:12 PM. The health check failed three times, Route 53 started answering with Hyderabad, and resolvers picked it up as the 60 second TTL expired. Students saw about two minutes of errors instead of 40. Avni rolled back Mumbai, the check went green, and traffic moved home on its own.

> 💡 **What changed**
> 
> The servers were never the real problem. Avni stopped hard coding IPs in DNS, kept TTLs short, and let Route 53 make routing decisions using health checks. DNS went from the weakest link to a safety net.

---

## 8. Common Myths

**✅ Pros**

- Reality: DNS changes reach users as cached TTLs expire, so plan TTLs before a migration.
- Reality: alias records follow AWS resources automatically and work at the apex.
- Reality: you can keep your domain at any registrar and still use Route 53 for DNS.
- Reality: failover with health checks moves users in a couple of minutes, not hours.

**❌ Cons**

- Myth: a DNS change is instant for every user worldwide.
- Myth: you can point a CNAME at an ALB from example.com itself.
- Myth: you must transfer your domain to AWS to use Route 53.
- Myth: DNS failover is too slow to be useful.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A records with a load balancer's IPs | IPs change and users hit dead addresses | Use an alias record to the ALB |
| CNAME at the zone apex | DNS rejects it | Use an alias A record |
| Forgetting to update NS at the registrar | The hosted zone is never used | Copy all four NS values to the registrar |
| Long TTLs right before a migration | Old answers stay cached for hours | Lower TTLs a day before you switch |
| Health check on a private IP | Route 53 checkers cannot reach it | Check a public endpoint or use a CloudWatch alarm based check |
| Editing the NS or SOA records | The zone stops resolving | Leave the default NS and SOA alone |

---

## 10. Interview Questions on This Topic

Route 53 questions test whether you understand DNS behaviour, not just the console.

| Question | What a strong answer includes |
|---|---|
| Alias record vs CNAME? | Alias works at the apex, points at AWS resources, free queries; CNAME cannot be at the apex |
| Public vs private hosted zone? | Internet facing vs answers only inside associated VPCs |
| Which routing policy for a canary? | Weighted, such as 90 and 10, adjusted over time |
| How does failover routing work? | Primary and secondary records, health checks, TTL decides how fast users move |
| Why did a DNS change not take effect? | TTL caching, or NS not updated at the registrar |
| How do you resolve names across a VPN? | Route 53 Resolver inbound and outbound endpoints with forwarding rules |

#### A weak answer and a strong one

> Route 53 is AWS DNS. You create records and it maps your domain to your server.

> Route 53 is an authoritative DNS service with a registrar and health checks built in. For AWS resources I use alias records, so the apex can point at an ALB and IPs stay current. I keep TTLs short on records that may fail over, and use failover routing with HTTPS health checks for a standby region. We once had an outage because A records pointed at ALB IPs; moving to alias records and failover cut a 40 minute incident to about two minutes the next time.

The strong answer shows the candidate understands caching, alias records and health checks, and has used them in a real incident.

---

## 11. Try This Today

You can practise for the cost of one hosted zone, about 0.50 USD a month, or for free inside the first 12 hours if you delete it.

- **Create a zone:** make a public hosted zone for a domain you own, or a private hosted zone like `lab.internal` attached to your default VPC.
- **Add records:** create an A record, a CNAME and a TXT record, then query them with `dig` from an EC2 instance.
- **Try weighted routing:** create two weighted records for the same name with weights 90 and 10 and run `dig` 20 times.
- **Clean up:** delete every record you created, then delete the hosted zone.

---

## 12. Key Takeaways

- Route 53 is authoritative DNS, a domain registrar and a health checker in one service.
- Hosted zones hold records; public zones answer the internet, private zones answer inside VPCs.
- Alias records point at AWS resources, work at the apex and follow IP changes automatically.
- Routing policies plus health checks let DNS steer users away from broken endpoints.
- TTL decides how fast changes reach users, so keep it short on records that may change.
- Next up is **DNS**, which explains how resolvers, root servers, TLDs and caching work underneath every lookup.
