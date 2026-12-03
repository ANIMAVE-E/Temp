# Route53 (Concept)

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-route53-concept

Vanya was a DevOps engineer at an edtech startup in Noida that ran online mock tests for about 40,000 students. The company domain lived at a registrar's web panel, and DNS records were edited by hand by whoever had the password. Nobody remembered why the main A record had a TTL of 86,400 seconds, a full day.

In March the team moved the app to a new Application Load Balancer and shut the old server down the same evening. Vanya changed the A record, but resolvers across India had cached the old IP for up to 24 hours. Students on many networks got a dead page during mock test week, and support logged 1,200 tickets in a day. Two weeks later someone cleaning up "old records" in the panel deleted the MX record, and company email bounced for six hours.

Vanya's fix was to move the whole zone into Amazon Route 53 and manage every record in Terraform: reviewed in pull requests, with sensible TTLs, alias records that follow the load balancer, and health checks that switch traffic on their own. This lesson walks through that setup.

![Map of this topic. At the top is a black header node, Route 53 with Terraform. It points to six parts. Hosted zones and name server delegation. Alias records and TTL, pointing names at the ALB. How a lookup works, from resolver to Route 53. Health checks and failover, Mumbai to Hyderabad. Vanya's one day TTL, 1,200 support tickets. And interview questions, what they really ask.](../images/terraform-route53-concept/1796031977103-559209769.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route 53 Is

> 💡 **In one line**
> 
> Amazon Route 53 is AWS's managed DNS service: it answers DNS queries for your domains from servers around the world, can register domains, and can run health checks that change which answer it gives.

DNS turns a name like `app.example.com` into an IP address. Route 53 is the *authoritative* server for your domain, meaning it holds the real records. The name comes from DNS using port 53.

You do not have to buy your domain from AWS. Many Indian teams register at another registrar and simply point the domain's name servers at Route 53. Pricing is small: a monthly charge per hosted zone plus a charge per million queries, and queries to alias records that point at AWS resources such as an ALB are free.

---

## 2. How a DNS Lookup Reaches Route 53

Understanding this path explains why TTL caused Vanya's outage.

![A DNS lookup from top to bottom. A student's browser needs app.example.com. It asks a recursive resolver, such as the ISP's resolver, 1.1.1.1 or 8.8.8.8. The resolver asks the .com TLD servers, which reply with the Route 53 name servers. The Route 53 name servers that host your zone, shown in yellow, answer. The alias A record returns the current ALB IPs with a TTL of 60. Finally the browser connects to the load balancer, shown in black.](../images/terraform-route53-concept/1796031978057-907352168.png)

*Resolvers cache every answer for its TTL, so the TTL decides how fast a change reaches users.*

The resolver is the key player. Once it gets an answer, it keeps it for the record's TTL in seconds and does not ask again until that runs out. With a TTL of 86,400, a change can take a full day to reach everyone. With 60, it takes about a minute.

---

## 3. Hosted Zones and Delegation

A **hosted zone** is a container for all records of one domain. A *public* zone answers anyone on the internet. A *private* zone answers only inside the VPCs you link to it, which is useful for names like `db.internal.example.com`.

```hcl
resource "aws_route53_zone" "main" {
  name    = "example.com"
  comment = "Public zone managed by Terraform"
}

output "name_servers" {
  value = aws_route53_zone.main.name_servers
}
```

*zone.tf: one public hosted zone and its four name servers as an output.*

Every new zone gets four name servers from different top level domains. After `terraform apply`, the output looks like this; your servers will differ.

```plaintext
name_servers = tolist([
  "ns-1021.awsdns-63.net",
  "ns-1393.awsdns-46.org",
  "ns-1650.awsdns-14.co.uk",
  "ns-207.awsdns-25.com",
])
```

Creating the zone alone changes nothing for users. You must **delegate** the domain by entering those four name servers at your registrar. Before that, Vanya imported every existing record into Terraform, so nothing went missing on the day of the switch.

---

## 4. Records, Alias Records and TTL

| Record type | What it holds | Example |
|---|---|---|
| A and AAAA | IPv4 or IPv6 address | app.example.com to 13.235.42.118 |
| Alias (A or AAAA) | A pointer to an AWS resource; Route 53 returns its current IPs | example.com to the ALB |
| CNAME | Another name; not allowed at the zone apex | www.example.com to example.com |
| MX | Mail servers with priority | 1 smtp.google.com |
| TXT | Text such as SPF or site verification | v=spf1 include:_spf.google.com ~all |
| NS and SOA | Delegation and zone details; created with the zone | Do not edit by hand |

```hcl
resource "aws_route53_record" "apex" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "A"

  alias {
    name                   = aws_lb.web.dns_name
    zone_id                = aws_lb.web.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.example.com"
  type    = "CNAME"
  ttl     = 300
  records = ["example.com"]
}

resource "aws_route53_record" "mx" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "MX"
  ttl     = 3600
  records = ["1 smtp.google.com"]
}

resource "aws_route53_record" "spf" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "TXT"
  ttl     = 3600
  records = ["v=spf1 include:_spf.google.com ~all"]
}
```

*records.tf: the apex as an alias to the ALB, plus www, mail and SPF records.*

- **alias block:** `name` and `zone_id` come straight from `aws_lb`. The `zone_id` here is the ALB's own hosted zone ID, not yours. Alias records take no `ttl`; for an ALB, Route 53 answers with a 60 second TTL.
- **Why alias at the apex:** DNS does not allow a CNAME on `example.com` itself. An alias works there and follows the ALB if its IPs change.
- **evaluate_target_health:** Route 53 checks the ALB's own target health before answering, which matters for failover.
- **ttl:** 300 to 3600 seconds suits records that rarely change. Lower a record to 60 a day before you plan to move it.

Now the MX record lives in Git. Deleting it means a pull request that shows `- destroy` in the plan, which a reviewer will question.

---

## 5. Certificates Validated Through DNS

The ALB needs an ACM certificate, and ACM must check that you own the domain. With DNS validation, ACM gives you a CNAME record to create. Because the zone is in Terraform, the whole loop is automatic and the certificate renews on its own as long as that record stays.

```hcl
resource "aws_acm_certificate" "app" {
  domain_name               = "example.com"
  subject_alternative_names = ["*.example.com"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.app.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  zone_id         = aws_route53_zone.main.zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = 60
  records         = [each.value.record]
}

resource "aws_acm_certificate_validation" "app" {
  certificate_arn         = aws_acm_certificate.app.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}
```

*acm.tf: request, prove ownership through Route 53, and wait until the certificate is issued.*

`aws_acm_certificate_validation` creates nothing in AWS. It makes Terraform wait until the certificate is issued, so a listener that uses it is not created too early. `allow_overwrite` handles the case where `example.com` and `*.example.com` share one validation record.

---

## 6. Routing Policies and Health Checks

| Routing policy | How Route 53 picks the answer | Typical use |
|---|---|---|
| Simple | Always the same record | One load balancer |
| Weighted | Splits answers by weight, like 90 and 10 | Canary moves between two stacks |
| Latency | Region with the lowest latency for the user | Apps running in several regions |
| Failover | Primary while healthy, otherwise secondary | Disaster recovery |
| Geolocation | By the user's country or continent | Legal or language rules |
| Multivalue answer | Up to eight healthy records at random | Simple spread without a load balancer |

After mock test week, Vanya added a standby copy of the app in the Hyderabad region (`ap-south-2`) and set up failover for `app.example.com`.

```hcl
resource "aws_route53_health_check" "mumbai" {
  fqdn              = aws_lb.web.dns_name
  port              = 443
  type              = "HTTPS"
  resource_path     = "/healthz"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "app-mumbai"
  }
}

resource "aws_route53_record" "app_primary" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "app.example.com"
  type            = "A"
  set_identifier  = "mumbai"
  health_check_id = aws_route53_health_check.mumbai.id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = aws_lb.web.dns_name
    zone_id                = aws_lb.web.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "app_secondary" {
  zone_id        = aws_route53_zone.main.zone_id
  name           = "app.example.com"
  type           = "A"
  set_identifier = "hyderabad"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = aws_lb.dr.dns_name
    zone_id                = aws_lb.dr.zone_id
    evaluate_target_health = true
  }
}
```

*failover.tf: two records with the same name, told apart by set_identifier.*

![Failover decision from top to bottom. Route 53 health checkers probe /healthz every 30 seconds. They feed the question, is Mumbai healthy, where 3 failures mark it down, shown in yellow. If yes, the PRIMARY record answers with the Mumbai ALB. If no, the SECONDARY record answers with the Hyderabad ALB, and students keep working within about two minutes, shown in black.](../images/terraform-route53-concept/1796031978809-284453533.png)

*Route 53 changes its answer; the 60 second TTL decides how fast users follow.*

Health checkers run from several AWS locations, so the health endpoint must be reachable from the internet. `failure_threshold` times `request_interval` gives about 90 seconds to detect a failure, and the 60 second TTL adds the rest.

---

## 7. Vanya's Migration, Step by Step

1. **Export the old zone:** copy every record from the registrar panel, including MX, TXT and verification records.
2. **Write the zone in Terraform:** one `aws_route53_record` per record, reviewed against the export line by line.
3. **Test before delegating:** query a Route 53 name server directly with `dig @ns-207.awsdns-25.com example.com MX`.
4. **Lower TTLs at the old provider:** drop them to 300 a day early so the switch spreads fast.
5. **Delegate:** paste the four name servers at the registrar.
6. **Verify from outside:** check with public resolvers that the new answers are live.

```bash
dig +short NS example.com @8.8.8.8
dig +noall +answer app.example.com A
```

*Ask Google's resolver which name servers are live, then see the A records and their remaining TTL.*

```plaintext
ns-1021.awsdns-63.net.
ns-1393.awsdns-46.org.
ns-1650.awsdns-14.co.uk.
ns-207.awsdns-25.com.
app.example.com.	60	IN	A	13.235.42.118
app.example.com.	60	IN	A	3.110.87.21
```

The two A records are the ALB's current IPs, and the 60 is the TTL that resolvers will count down.

> 💡 **What changed**
> 
> The next app move, to a new ALB in a new VPC, was a one line pull request. Traffic shifted within a minute and support got no tickets. In exam week a bad deploy took Mumbai down at 7 PM; Route 53 sent students to Hyderabad in about two minutes while the team rolled back.

---

## 8. Common Myths

**✅ Pros**

- Reality: you can keep your registrar and only point the name servers at Route 53.
- Reality: a change is live in Route 53 quickly, but users see it only after their cached TTL runs out.
- Reality: an alias record works at the zone apex and follows the ALB when its IPs change.
- Reality: DNS failover needs low TTLs and a reachable health endpoint to switch in minutes.

**❌ Cons**

- Myth: you must buy your domain from AWS to use Route 53.
- Myth: DNS changes take 48 hours to propagate no matter what.
- Myth: you can point example.com at an ALB with a CNAME.
- Myth: failover is instant once you create a health check.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long TTL on records you plan to move | Users hit the old target for hours | Lower TTL to 60 a day before the change |
| Creating the zone but not delegating | Records never answer for real users | Enter the four NS values at the registrar |
| Delegating before importing all records | Mail or verification breaks on switch day | Copy and test every record first |
| Putting your zone ID in the alias block | Apply fails or the alias points nowhere | Use aws_lb.zone_id for the alias zone_id |
| Hand edits in the console | Terraform plan shows surprise changes | Change records only through Terraform |
| Health check on a private endpoint | Checkers cannot reach it, so it always fails | Expose a public health path or use alarms |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Alias record versus CNAME? | Alias works at the apex, points at AWS resources, has free queries; CNAME cannot sit at the apex |
| What is a hosted zone? | Records for one domain; public or private; needs delegation at the registrar |
| Why did my DNS change not show up? | Resolver caching for the old TTL; lower TTL before changes |
| How does failover routing work? | PRIMARY and SECONDARY records, a health check, set_identifier, low TTL |
| How do you validate an ACM certificate in Terraform? | DNS validation records from domain_validation_options and aws_acm_certificate_validation |
| Weighted versus latency routing? | Fixed split by weight versus nearest region by measured latency |

#### A weak answer and a strong one

> Route 53 is AWS DNS. I create an A record with the server IP and wait for it to propagate.

> I manage the hosted zone and every record in Terraform. The apex is an alias to the ALB using aws_lb.dns_name and aws_lb.zone_id, so there is no IP to maintain. TTLs are 300 or higher normally and drop to 60 before a move. ACM certificates are validated through Route 53 records in the same code, and critical names use failover routing with a health check. At my last job that turned a one day DNS change into a one minute pull request.

The strong answer explains caching, uses the right Terraform attributes and ends with a measurable change.

---

## 11. Try This Today

A hosted zone costs a small monthly fee, so create one for an hour and destroy it.

- **Create:** an `aws_route53_zone` for a test name like `lab.example.com` and output its name servers.
- **Add records:** an A record with `ttl = 60` and a TXT record.
- **Query directly:** run `dig @NAME_SERVER lab.example.com A` against one of the output name servers and read the TTL.
- **Watch caching:** change the IP, apply, and query again through `8.8.8.8` until the old answer expires.
- **Clean up:** run `terraform destroy`.

---

## 12. Key Takeaways

- Route 53 is AWS's authoritative DNS service; a hosted zone only works after you delegate its four name servers.
- Resolvers cache answers for the TTL, so lower TTLs before any planned change.
- Use alias records for the apex and AWS resources, with name and zone_id from aws_lb.
- DNS validation records in Terraform let ACM certificates issue and renew on their own.
- Failover routing with a health check moves users to a standby region in minutes.
- Next up is **Terraform in GitHub Actions**, which runs plan and apply for this infrastructure from a pipeline instead of a laptop.
