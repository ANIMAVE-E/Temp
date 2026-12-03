# Shield

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-shield

Samar was the senior DevOps engineer at a live events ticketing startup in Mumbai. The biggest night of the year was a stand up comedy tour going on sale at 8 PM, with 40,000 seats across six cities. The platform ran on an Application Load Balancer in ap-south-1 in front of 12 EC2 instances, and on a normal sale night it handled about 4,000 requests per second without breaking a sweat.

At 8:01 PM the graphs went vertical. A botnet of roughly 38,000 IP addresses was hammering the `/api/seats` endpoint with perfectly valid looking HTTPS requests. Auto Scaling added 30 more instances, the database connection pool hit its limit, and the site returned 503 errors for 52 minutes. About 26,000 real buyers gave up, the promoter invoked a ₹18 lakh penalty clause, and the extra instances added their own bill on top.

In the post mortem the CTO asked: "Don't we have AWS Shield? Isn't it free?" Shield Standard had been on the whole time and had quietly dropped a SYN flood that came with the attack. What it could not do was tell a fake `GET /api/seats` from a real one.

![Map of this topic. A black header node, AWS Shield, points to six parts in a dashed box. What Shield is, managed DDoS protection. Layer 7 floods, Shield plus AWS WAF. Standard vs Advanced, the free tier and the paid tier. Alarms and attacks, CloudWatch and Terraform. Absorbed at the edge, CloudFront and Route 53. And interview questions, what they really ask.](../images/aws-shield/1796033265511-689209897.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Shield Actually Is

> 💡 **In one line**
> 
> AWS Shield is a managed DDoS protection service: Shield Standard automatically protects every AWS customer against common network and transport layer floods at no extra cost, and Shield Advanced is a paid subscription that adds wider detection, application layer mitigation with AWS WAF, attack visibility, cost protection and access to the AWS Shield Response Team.

A **DDoS** (Distributed Denial of Service) attack floods your service from thousands of machines at once. Banning one IP does nothing. You need filtering in front of your servers that is bigger than the attack.

AWS runs hundreds of edge locations. Shield uses that network to drop attack packets before they reach your load balancer. You install nothing, and Shield Standard is already on for your account today.

> Shield answers one question: can an attacker push enough junk at you to knock you offline?

---

## 2. How a DDoS Attack Is Absorbed at the Edge

Attacks come in different layers of the network stack, and Shield handles them differently.

| Layer | Example attacks | What they exhaust | Who stops it |
|---|---|---|---|
| Layer 3, network | UDP reflection (DNS, NTP, memcached), ICMP floods | Bandwidth on your links | Shield Standard, automatically |
| Layer 4, transport | SYN floods, ACK floods | Connection tables on servers and load balancers | Shield Standard, automatically |
| Layer 7, application | HTTP GET or POST floods, cache busting requests | CPU, threads, database connections | AWS WAF rules, plus Shield Advanced automatic mitigation |

Layer 3 and 4 floods are easy to fingerprint: UDP packets from port 123 aimed at a web server are not shoppers. Layer 7 attacks are harder because each request is valid HTTPS. That is what hit Samar.

![Traffic flow from top to bottom. At the top, two sources side by side: real buyers on phones in Mumbai and Pune, and attack traffic from botnets and UDP reflection shown in grey. Both arrive at AWS edge locations running CloudFront, Route 53 and Shield, highlighted in yellow. Next is the AWS WAF web ACL with rate rules and layer 7 filters, also yellow. Then the Application Load Balancer in ap-south-1, Mumbai. At the bottom, in black, the EC2 app servers, where only clean traffic arrives.](../images/aws-shield/1796033266937-161770375.png)

*The further from your servers an attack is stopped, the less it costs you.*

Shield Standard works best for resources at the edge: **CloudFront**, **Route 53** and **Global Accelerator**. Their traffic is spread across many edge locations, so a flood is absorbed near its source instead of converging on one Region. That is why CloudFront belongs in front of any public web app, even without caching.

---

## 3. Shield Standard vs Shield Advanced

| Feature | Shield Standard | Shield Advanced |
|---|---|---|
| Cost | Included, no extra charge | USD 3,000 per month per organization, 1 year commitment, plus data transfer fees |
| How you turn it on | Already on for every account | Subscribe, then add protection to each resource |
| Layer 3 and 4 protection | Yes, common attacks | Yes, tuned per protected resource |
| Layer 7 protection | No | Automatic mitigation through AWS WAF for CloudFront and ALB |
| AWS WAF charges | You pay normally | Included for protected resources |
| Attack visibility | No attack reports | Attack details, CloudWatch metrics, event summaries |
| Shield Response Team (SRT) | No | Yes, with Business or Enterprise level AWS Support |
| Cost protection | No | Service credits for scaling charges caused by a DDoS |
| Resources you can protect | Everything, implicitly | CloudFront, Route 53 zones, Global Accelerator, ALB, Classic Load Balancer, Elastic IPs |

**Cost protection** means scaling charges caused by an attack can be claimed back as credits. **The SRT** is a team of AWS DDoS specialists who can write WAF rules in your account during an attack. And one fee covers every account under the same AWS Organizations payer.

> **Note**
> 
> Network Load Balancers are protected through the Elastic IP addresses attached to them, not as a load balancer resource. EC2 instances are protected the same way, through their Elastic IPs.

---

## 4. Setting Up Shield Advanced with the CLI

The Shield API is global and lives in `us-east-1`, even when the resource you protect is in Mumbai. First, check which tier you are on.

```bash
aws shield get-subscription-state --region us-east-1
```

*Returns ACTIVE if the account has Shield Advanced, INACTIVE if it is on Standard only.*

```plaintext
{
    "SubscriptionState": "INACTIVE"
}
```

#### Subscribe and protect resources

```bash
aws shield create-subscription --region us-east-1

aws shield create-protection \
  --region us-east-1 \
  --name tickets-cdn \
  --resource-arn arn:aws:cloudfront::123456789012:distribution/E2QWRUHEXAMPLE

aws shield create-protection \
  --region us-east-1 \
  --name tickets-alb \
  --resource-arn arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/tickets-alb/50dc6c495c0c9188
```

*`create-subscription` starts the 1 year commitment, so get approval first. Each `create-protection` call adds one resource.*

```plaintext
{
    "ProtectionId": "0b4c9f2e-7a31-4d8e-9c55-1f6d2a8e3b70"
}
{
    "ProtectionId": "5e1a8d3c-2b9f-4c67-a0d4-8e3f7b1c6a92"
}
```

#### Let the SRT help, and give Shield a health signal

```bash
aws shield associate-drt-role \
  --region us-east-1 \
  --role-arn arn:aws:iam::123456789012:role/ShieldResponseTeamAccess

aws shield associate-health-check \
  --region us-east-1 \
  --protection-id 0b4c9f2e-7a31-4d8e-9c55-1f6d2a8e3b70 \
  --health-check-arn arn:aws:route53:::healthcheck/8f1c2d3e-4a5b-6c7d-8e9f-0a1b2c3d4e5f
```

*The role trusts `drt.shield.amazonaws.com` and has the `AWSShieldDRTAccessPolicy` managed policy. The Route 53 health check tells Shield when your app is actually hurting.*

Without a health check, Shield only sees traffic volume. With one on `/healthz`, Shield knows when a spike is actually hurting the app, so it detects and mitigates faster. It is also required for **proactive engagement**, where the SRT calls your emergency contacts during an event.

```bash
aws shield list-protections --region us-east-1 \
  --query 'Protections[].{Name:Name,Checks:HealthCheckIds}'
```

*A quick check that both resources are protected and which one has a health check.*

```plaintext
[
    {
        "Name": "tickets-cdn",
        "Checks": [
            "8f1c2d3e-4a5b-6c7d-8e9f-0a1b2c3d4e5f"
        ]
    },
    {
        "Name": "tickets-alb",
        "Checks": []
    }
]
```

---

## 5. Layer 7 Floods: Shield Plus AWS WAF

Shield Advanced handles HTTP floods through AWS WAF, so the CloudFront distribution or ALB needs a web ACL. With **automatic application layer DDoS mitigation**, Shield learns each resource's request baseline and, during an attack, writes rules into a rule group it manages inside your web ACL.

![Automatic layer 7 mitigation in two rows. First row: an HTTP flood at 20,000 requests per second, then Shield detects traffic far above the baseline, in yellow, then Shield builds a rule that matches the pattern. Second row: the rule goes into a Shield rule group in the web ACL, then requests are blocked or counted by your chosen action, in yellow, then in black, the attack ends and the rule is removed.](../images/aws-shield/1796033289670-165671193.png)

*Shield writes and removes these rules for you. Your own WAF rules stay as they are.*

```bash
aws shield enable-application-layer-automatic-response \
  --region us-east-1 \
  --resource-arn arn:aws:cloudfront::123456789012:distribution/E2QWRUHEXAMPLE \
  --action 'Count={}'
```

*Start in Count mode for a week to see what Shield would have blocked, then switch to `Block={}` with `update-application-layer-automatic-response`.*

You still want an always on guard of your own. A **rate based rule** blocks any IP that sends more than a set number of requests in a time window. Here is the rule Samar added.

```json
{
  "Name": "rate-limit-per-ip",
  "Priority": 0,
  "Statement": {
    "RateBasedStatement": {
      "Limit": 2000,
      "EvaluationWindowSec": 300,
      "AggregateKeyType": "IP"
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "rateLimitPerIp"
  }
}
```

*Any IP sending more than 2,000 requests in 5 minutes is blocked until its rate drops. A real buyer refreshing the seat map never gets close.*

> 💡 **Why both are needed**
> 
> A rate based rule catches loud bots. A botnet of 38,000 IPs can stay under any per IP limit. Shield Advanced looks at the whole traffic shape, so it can still find the pattern, such as one URL or one odd header, and block it.

---

## 6. Watching Attacks: CloudWatch and Terraform

Shield Advanced publishes metrics in the `AWS/DDoSProtection` namespace for each protected resource. The one to alarm on is `DDoSDetected`, which is 1 while an event is in progress. Others include `DDoSAttackBitsPerSecond`, `DDoSAttackPacketsPerSecond` and `DDoSAttackRequestsPerSecond`. Metrics for CloudFront and Route 53 appear in `us-east-1`.

Samar's team put the protections, automatic response and alarm in Terraform.

```hcl
provider "aws" {
  region = "us-east-1"
}

resource "aws_shield_protection" "cdn" {
  name         = "tickets-cdn"
  resource_arn = var.cloudfront_arn
}

resource "aws_shield_protection" "alb" {
  name         = "tickets-alb"
  resource_arn = var.alb_arn
}

resource "aws_shield_application_layer_automatic_response" "cdn" {
  resource_arn = var.cloudfront_arn
  action       = "BLOCK"
  depends_on   = [aws_shield_protection.cdn]
}

resource "aws_cloudwatch_metric_alarm" "ddos" {
  alarm_name          = "tickets-cdn-ddos-detected"
  namespace           = "AWS/DDoSProtection"
  metric_name         = "DDoSDetected"
  dimensions          = { ResourceArn = var.cloudfront_arn }
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.sns_topic_arn]
}
```

*The variables `cloudfront_arn`, `alb_arn` and `sns_topic_arn` are declared in variables.tf. `notBreaching` keeps the alarm quiet when no metric data exists.*

After an event, list what Shield saw. Times are shown in UTC.

```bash
aws shield list-attacks --region us-east-1 \
  --start-time FromInclusive=2026-11-21T00:00:00Z \
  --end-time ToExclusive=2026-11-22T00:00:00Z
```

```plaintext
{
    "AttackSummaries": [
        {
            "AttackId": "a1b2c3d4-5678-90ab-cdef-EXAMPLE11111",
            "ResourceArn": "arn:aws:cloudfront::123456789012:distribution/E2QWRUHEXAMPLE",
            "StartTime": "2026-11-21T14:31:00+00:00",
            "EndTime": "2026-11-21T15:09:00+00:00",
            "AttackVectors": [
                {
                    "VectorType": "REQUEST_FLOOD"
                }
            ]
        }
    ]
}
```

`aws shield describe-attack --attack-id` gives the full breakdown, such as top URLs, source countries and peak rates, which supports a cost protection claim.

---

## 7. Samar's Sale Night, Replayed Properly

Three weeks later the tour added two shows, and the attackers came back at 8:02 PM. This time the setup was different.

1. **Edge first:** all traffic came through CloudFront, and the ALB security group only allowed the CloudFront managed prefix list.
2. **Always on rules:** the web ACL had the rate based rule and the AWS managed IP reputation list.
3. **Shield Advanced:** CloudFront and the ALB were protected, with a Route 53 health check on `/healthz`.
4. **Automatic mitigation:** within minutes Shield added a Block rule matching the attack's odd header pattern.
5. **Alert, not panic:** the `DDoSDetected` alarm reached on call through SNS, and the 5xx graph stayed flat.
6. **Claim the cost:** next morning Samar filed a cost protection request using the attack report.

The site stayed up for the whole sale, both shows sold out in 19 minutes, and Auto Scaling never added a single instance. The yearly Shield Advanced fee was smaller than the one penalty clause they had already paid.

---

## 8. Common Myths

**✅ Pros**

- Reality: Shield Standard is always on, but it covers layer 3 and 4. HTTP floods need WAF rules or Shield Advanced.
- Reality: Shield Standard protects every account automatically. Advanced is the only part you subscribe to.
- Reality: one Shield Advanced fee covers all accounts in the same organization, which changes the maths for big teams.
- Reality: Shield Advanced still needs you to add protections, link WAF and set health checks. Subscribing alone does little.

**❌ Cons**

- Myth: Shield is on, so my website cannot be taken down by a DDoS.
- Myth: you have to enable Shield before you are protected at all.
- Myth: Shield Advanced costs USD 3,000 per month for every account.
- Myth: once you subscribe to Advanced, everything is protected automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the ALB open behind CloudFront | Attackers skip the edge and hit the ALB | Allow only the CloudFront prefix list |
| Subscribing to Advanced but never calling create-protection | No resource is actually covered by Advanced features | Protect each public resource and check with list-protections |
| Enabling automatic mitigation in Block on day one | A badly tuned rule may block real users | Run in Count mode first, review, then switch to Block |
| No Route 53 health check on protections | Slower detection and no proactive engagement | Associate a health check that reflects real app health |
| Treating rate limits as the whole defence | A large botnet stays under per IP limits | Combine rate rules, managed rules and Shield Advanced |

---

## 10. Interview Questions on This Topic

Shield usually comes up together with WAF and CloudFront in security and architecture rounds.

| Question | What a strong answer includes |
|---|---|
| What is the difference between Shield Standard and Advanced? | Free and automatic layer 3 and 4 vs paid, per resource protection, L7 mitigation, SRT, cost protection |
| How do you protect a web app from an HTTP flood? | CloudFront in front, WAF rate based and managed rules, Shield Advanced automatic mitigation |
| Why put CloudFront in front of an ALB for DDoS? | Edge absorbs traffic across many locations, ALB locked to the CloudFront prefix list |
| What is cost protection? | Credits for scaling charges on protected resources caused by a DDoS |
| How would you know an attack is happening? | DDoSDetected metric, CloudWatch alarm, list-attacks and describe-attack |

#### A weak answer and a strong one

> AWS Shield protects against DDoS attacks. It is free, so we are already safe.

> Shield Standard is free and stops layer 3 and 4 floods like SYN floods and UDP reflection, best at CloudFront and Route 53. It does not understand HTTP, so for layer 7 we use WAF rate based rules, and for critical apps Shield Advanced with automatic mitigation, a Route 53 health check and a DDoSDetected alarm. On our ticketing platform that kept a 38,000 IP flood off the servers.

The second answer separates the layers, names real controls and ends with a result. Expect a follow up on the ALB bypass.

---

## 11. Try This Today

Everything below is free or fits in the free tier.

- **Check your tier:** run `aws shield get-subscription-state --region us-east-1` and confirm it says INACTIVE, which means Shield Standard only.
- **Put the edge in front:** create a CloudFront distribution for a static site in S3, run `curl -I` twice and watch `x-cache` change to *Hit from cloudfront*.
- **Write the rate rule:** save the rule JSON from section 5 and check it with `python3 -m json.tool rule.json`, then explain what each value does.
- **Plan an alarm:** save the Terraform from section 6 and run `terraform init -backend=false` and `terraform validate`, without applying.

---

## 12. Key Takeaways

- Shield Standard is free, always on and stops common layer 3 and 4 floods, best at CloudFront, Route 53 and Global Accelerator.
- HTTP floods look like real traffic, so they need AWS WAF rules and, for critical apps, Shield Advanced automatic mitigation.
- Shield Advanced costs USD 3,000 a month per organization and adds protections, attack reports, the SRT and cost protection.
- Route 53 health checks make detection faster and unlock proactive engagement.
- Lock the origin so attackers cannot bypass the edge, and alarm on DDoSDetected.
- Next up is **GuardDuty**, which watches your accounts for threats such as stolen keys and crypto mining by reading CloudTrail, VPC Flow Logs and DNS logs.
