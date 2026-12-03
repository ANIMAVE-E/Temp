# Route 53 Failover Routing

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-53-failover-routing

Kartik was the only SRE at a bus ticket booking startup in Pune. On the Saturday before Diwali, the booking API was handling about 2,400 requests a second when the Mumbai load balancer started returning 503 errors. The team had done the hard part months earlier: a warm standby copy of the whole stack sat in Singapore, database replica and all, ready to serve. Nobody had connected it to DNS.

So Kartik logged in to the console, edited the A record for `api.yatrabook.in` by hand, and waited. The old record had a TTL of 3,600 seconds, so phones and ISP resolvers kept sending users to the broken Mumbai endpoint for close to an hour. The outage lasted 47 minutes in total, and the founders later estimated around ₹18 lakh in lost bookings. The standby region had worked perfectly. The switch to it had not.

The fix was not another region or more servers. It was a Route 53 feature that does the switch on its own, every time, in about a minute and a half. This lesson builds exactly what Kartik built the following week.

![Map of this topic. At the top is Route 53 Failover Routing. Below it are six parts: primary and secondary, one active and one standby. Health checks, what Route 53 watches. Alias records, evaluate target health. CLI and Terraform, records you can rebuild. Failover timing, threshold plus TTL. And interview questions, what they really ask.](../images/aws-route-53-failover-routing/1796033477622-123846668.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Failover Routing Actually Is

> 💡 **In one line**
> 
> Route 53 failover routing lets you create a primary and a secondary record for the same name, and Route 53 answers DNS queries with the primary while it is healthy and with the secondary when the primary's health check fails.

Route 53 has several routing policies: simple, weighted, latency, geolocation, geoproximity, IP based, multivalue answer and failover. Failover is the one built for **active passive** setups. One endpoint takes all the traffic. The other waits, and only receives traffic when the first one is marked unhealthy.

The important idea is that Route 53 does not move any traffic itself. It only changes the *answer* it gives when a resolver asks "what is the IP address of api.yatrabook.in?" Users follow that answer. That is why the TTL on the record matters so much, as you will see later.

---

## 2. Primary, Secondary and the Health Check

A failover setup is two records with the same name and type, told apart by a `SetIdentifier`. Each record is marked either `PRIMARY` or `SECONDARY`. A health check decides which one Route 53 returns.

![How Route 53 picks an answer. A user's phone asks for api.yatrabook.in. Route 53, highlighted in yellow, checks the primary health status. Health checkers, shown in grey, probe the /health path every 10 seconds and report to Route 53. If the primary is healthy, Route 53 answers with the primary record, the Mumbai ALB in ap-south-1. If it is unhealthy, Route 53 answers with the secondary record, the Singapore ALB in ap-southeast-1.](../images/aws-route-53-failover-routing/1796033478521-743033649.png)

*Route 53 only changes the answer. Users then connect to whichever load balancer they were given.*

- **Primary record:** the normal home for traffic. It needs a way to report health: an attached health check, or an alias record with Evaluate Target Health turned on.
- **Secondary record:** the standby. A health check on it is optional, but useful if the standby can also break.
- **Health check:** a separate Route 53 resource that probes an endpoint from several AWS locations around the world.
- **Failback:** automatic. When the primary passes its health check again, Route 53 goes back to answering with it.

> **Note**
> 
> If both the primary and the secondary are unhealthy, Route 53 returns the primary record anyway. A DNS answer that might work is better than no answer at all.

---

## 3. Health Checks and Alias Records

The health check is the brain of the whole setup. A weak check, such as a plain TCP check on port 443, can stay green while the app behind it returns errors on every request. Kartik's team pointed the check at a real `/health` path that also tests the database connection.

| Setting | Options | What Kartik chose and why |
|---|---|---|
| Type | HTTP, HTTPS, TCP, with or without string matching | HTTPS on /health, so TLS and the app are both tested |
| Request interval | 30 seconds (standard) or 10 seconds (fast, costs more) | 10 seconds, because every minute of downtime costs bookings |
| Failure threshold | 1 to 10 consecutive failures, default 3 | 3, so one dropped packet does not trigger a failover |
| String matching | Looks for a string in the first 5,120 bytes of the body | Not used; /health returns 200 or 503 |
| Calculated check | Combines the status of up to 256 child health checks | Useful later for checking several services together |
| CloudWatch alarm check | Healthy or unhealthy based on an alarm's state | For private endpoints that health checkers cannot reach |

Health checkers run from several AWS Regions. Route 53 treats an endpoint as healthy when more than 18% of the checkers report it as healthy. For an HTTP or HTTPS check, a pass means the connection is made within four seconds and the response status is 2xx or 3xx.

Health checkers come from public AWS IP addresses. If your security group or firewall blocks them, the check fails and you get a failover nobody asked for. AWS publishes these ranges in `ip-ranges.json` under the service name `ROUTE53_HEALTHCHECKS`.

#### Alias records and Evaluate Target Health

Most AWS setups point a name at a load balancer, a CloudFront distribution or an S3 website. For these you use an **alias record**, which is Route 53's own extension to DNS. Alias records can sit at the zone apex (`yatrabook.in` itself), and queries to alias records pointing at AWS resources are free.

Alias records have a setting called `EvaluateTargetHealth`. When it is true on a record pointing at an Application Load Balancer, Route 53 treats the record as unhealthy if the load balancer has no healthy targets in its target groups. That gives you failover without paying for a separate health check.

Kartik used both on the primary. Evaluate Target Health catches every instance behind the ALB being down. The HTTPS check on `/health` catches what actually happened on Diwali weekend: instances up, ALB up, app failing every request.

---

## 4. Building It with the AWS CLI

First, the health check configuration. The name `mumbai.api.yatrabook.in` is a plain alias record that always points straight at the Mumbai ALB, so the check tests Mumbai directly and not whatever failover is currently returning.

```json
{
  "Type": "HTTPS",
  "FullyQualifiedDomainName": "mumbai.api.yatrabook.in",
  "Port": 443,
  "ResourcePath": "/health",
  "RequestInterval": 10,
  "FailureThreshold": 3,
  "EnableSNI": true,
  "MeasureLatency": true
}
```

*hc-mumbai.json: an HTTPS check on /health every 10 seconds, three failures to turn unhealthy. EnableSNI sends the host name during the TLS handshake.*

```bash
aws route53 create-health-check \
  --caller-reference "mumbai-api-$(date +%s)" \
  --health-check-config file://hc-mumbai.json \
  --query 'HealthCheck.Id' --output text
```

*The caller reference must be unique for every create request, so a timestamp works well.*

```plaintext
6f2a9c41-8d3e-4b7a-9c15-2e0d7a1b3f88
```

Next, the two records. Both are alias A records for the same name. Only the primary carries the health check ID. The `HostedZoneId` inside `AliasTarget` is the fixed zone ID AWS uses for load balancers in that Region, not your own hosted zone.

```json
{
  "Comment": "Active passive failover for api.yatrabook.in",
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.yatrabook.in",
        "Type": "A",
        "SetIdentifier": "mumbai-primary",
        "Failover": "PRIMARY",
        "HealthCheckId": "6f2a9c41-8d3e-4b7a-9c15-2e0d7a1b3f88",
        "AliasTarget": {
          "HostedZoneId": "ZP97RAFLXTNZK",
          "DNSName": "dualstack.yatra-api-mum-1460215531.ap-south-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.yatrabook.in",
        "Type": "A",
        "SetIdentifier": "singapore-secondary",
        "Failover": "SECONDARY",
        "AliasTarget": {
          "HostedZoneId": "Z1LMS91P8CMLE5",
          "DNSName": "dualstack.yatra-api-sin-802731966.ap-southeast-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    }
  ]
}
```

*failover.json: UPSERT creates the records or updates them if they already exist.*

```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id Z0812345ABCDEFGHIJK1 \
  --change-batch file://failover.json
```

*Your own hosted zone ID goes here. The output shows a change ID you can wait on.*

```plaintext
{
    "ChangeInfo": {
        "Id": "/change/C04528712XKQ1Z3V8J2MD",
        "Status": "PENDING",
        "SubmittedAt": "2026-11-30T09:12:44.512000+00:00",
        "Comment": "Active passive failover for api.yatrabook.in"
    }
}
```

#### Checking what the health checkers see

```bash
aws route53 get-health-check-status \
  --health-check-id 6f2a9c41-8d3e-4b7a-9c15-2e0d7a1b3f88 \
  --query 'HealthCheckObservations[].[Region,StatusReport.Status]' \
  --output table
```

```plaintext
-------------------------------------------------------
|                GetHealthCheckStatus                 |
+-----------------+-----------------------------------+
|  ap-southeast-1 |  Success: HTTP Status Code 200, OK |
|  ap-southeast-2 |  Success: HTTP Status Code 200, OK |
|  ap-northeast-1 |  Success: HTTP Status Code 200, OK |
|  eu-west-1      |  Success: HTTP Status Code 200, OK |
|  sa-east-1      |  Success: HTTP Status Code 200, OK |
|  us-east-1      |  Success: HTTP Status Code 200, OK |
|  us-west-1      |  Success: HTTP Status Code 200, OK |
|  us-west-2      |  Success: HTTP Status Code 200, OK |
+-----------------+-----------------------------------+
```

This is the first command to run when a health check looks wrong. The status text shows exactly what each checker saw.

#### Getting paged when failover happens

```bash
aws cloudwatch put-metric-alarm --region us-east-1 \
  --alarm-name api-mumbai-primary-down \
  --namespace AWS/Route53 --metric-name HealthCheckStatus \
  --dimensions Name=HealthCheckId,Value=6f2a9c41-8d3e-4b7a-9c15-2e0d7a1b3f88 \
  --statistic Minimum --period 60 --evaluation-periods 1 \
  --threshold 1 --comparison-operator LessThanThreshold \
  --alarm-actions arn:aws:sns:us-east-1:123456789012:oncall-pager
```

*Route 53 health check metrics live in us-east-1, whatever Region your app runs in. HealthCheckStatus is 1 for healthy and 0 for unhealthy.*

---

## 5. The Same Setup in Terraform

In production Kartik wanted this in code, reviewed in a pull request, so nobody could quietly delete the secondary record.

```hcl
variable "zone_id" {
  type = string
}

variable "mumbai_alb_dns_name" {
  type = string
}

variable "singapore_alb_dns_name" {
  type = string
}

resource "aws_route53_health_check" "mumbai" {
  fqdn              = "mumbai.api.yatrabook.in"
  port              = 443
  type              = "HTTPS"
  resource_path     = "/health"
  request_interval  = 10
  failure_threshold = 3
  enable_sni        = true
  measure_latency   = true

  tags = {
    Name = "mumbai-api"
  }
}

resource "aws_route53_record" "api_primary" {
  zone_id         = var.zone_id
  name            = "api.yatrabook.in"
  type            = "A"
  set_identifier  = "mumbai-primary"
  health_check_id = aws_route53_health_check.mumbai.id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = var.mumbai_alb_dns_name
    zone_id                = "ZP97RAFLXTNZK"
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "api_secondary" {
  zone_id        = var.zone_id
  name           = "api.yatrabook.in"
  type           = "A"
  set_identifier = "singapore-secondary"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = var.singapore_alb_dns_name
    zone_id                = "Z1LMS91P8CMLE5"
    evaluate_target_health = true
  }
}
```

*ZP97RAFLXTNZK and Z1LMS91P8CMLE5 are the AWS owned hosted zone IDs for load balancers in ap-south-1 and ap-southeast-1.*

Running `terraform plan` on this shows three resources to add: one health check and two records. Notice there is no `ttl` on the records. Alias records do not take a TTL of their own; for a load balancer target, Route 53 uses 60 seconds.

---

## 6. How Fast Is Failover, Really?

Failover time is not one number. It is the time to detect plus the time for cached answers to expire.

![Failover timeline in two rows. First row: the Mumbai /health path starts returning 503. After 3 failed checks, about 30 seconds, the health check is marked Unhealthy. Second row: Route 53 now answers with the Singapore ALB. Cached answers expire, based on the 60 second alias TTL. Users land on Singapore, shown as the final outcome.](../images/aws-route-53-failover-routing/1796033479414-815687113.png)

*Detection time plus TTL gives the worst case for most users.*

| Setup | Detection | Cache expiry | Rough worst case |
|---|---|---|---|
| Kartik's old manual change | Whenever a human noticed | 3,600 second TTL | Over an hour |
| Standard check, 30 s × 3, TTL 300 | About 90 seconds | Up to 5 minutes | About 6 to 7 minutes |
| Fast check, 10 s × 3, alias TTL 60 | About 30 seconds | Up to 1 minute | About 90 seconds |

Some clients ignore TTLs or keep connections open for minutes. Test with your real clients, not just `dig`.

> 💡 **Why it beat the console**
> 
> The Route 53 data plane, which answers queries and acts on health checks, is designed for very high availability. Editing records is a control plane action. Failover routing reacts on the data plane, so it keeps working during exactly the kind of bad day when consoles and APIs are slow to respond.

---

## 7. Kartik's First Failover Drill

A failover nobody has tested is a hope, not a plan. Two weeks later, at 11 AM on a quiet Tuesday, Kartik ran a drill. The trick is the `--inverted` flag, which makes Route 53 treat a healthy check as unhealthy without touching the app.

1. **Baseline:** `dig +short api.yatrabook.in` returns the Mumbai ALB addresses.
2. **Break it on purpose:** `aws route53 update-health-check --health-check-id 6f2a9c41-8d3e-4b7a-9c15-2e0d7a1b3f88 --inverted`.
3. **Watch detection:** the CloudWatch alarm fires and the pager rings within about a minute.
4. **Confirm the switch:** `dig` now returns Singapore addresses, and bookings keep flowing in the Singapore ALB metrics.
5. **Fail back:** run the same command with `--no-inverted` and watch traffic return to Mumbai.
6. **Write it down:** record the measured time and any surprises in the runbook.

```bash
dig +short api.yatrabook.in
```

*Run from a laptop in Pune during the drill. Load balancer addresses change over time, so yours will differ.*

```plaintext
13.228.41.17
54.251.183.92
```

Measured from the first failed check to Singapore serving traffic, the drill took 74 seconds. On the next real Mumbai incident, three months later, customers barely noticed. Kartik learned about it from the pager, not from an angry founder.

---

## 8. Common Myths

**✅ Pros**

- Reality: Route 53 changes only the DNS answer; clients still hold cached answers until the TTL expires.
- Reality: the secondary must be warm and tested; failover just sends traffic there.
- Reality: an HTTPS check on a real health path catches app failures a TCP check would miss.
- Reality: failback is automatic when the primary passes its health check again.

**❌ Cons**

- Myth: failover routing switches every user instantly.
- Myth: adding a secondary record gives you disaster recovery.
- Myth: a TCP check on port 443 proves the app is working.
- Myth: once failed over, someone must manually switch traffic back.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long TTL on failover records | Users keep hitting the dead endpoint for an hour | Use alias records or a TTL of 60 seconds |
| Health checking the failover name itself | After failover the check tests Singapore, passes, and traffic flaps back | Check a name that always points at the primary |
| Blocking health checker IPs | Checks fail and Route 53 fails over for no reason | Allow the ROUTE53_HEALTHCHECKS ranges |
| Checking a page with no real logic | App is broken but the check stays green | Use a /health path that tests key dependencies |
| Never running a drill | First real failover exposes a broken standby | Test with --inverted on a quiet day |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Route 53 failover routing work? | Primary and secondary records, health check decides the answer, automatic failback |
| How fast is DNS failover? | Interval times threshold for detection, plus TTL, plus clients that ignore TTL |
| What is Evaluate Target Health? | Alias record inherits health of the target, such as an ALB with no healthy targets |
| How do you health check a private endpoint? | A health check based on a CloudWatch alarm |
| What if both records are unhealthy? | Route 53 returns the primary, since some answer beats none |

#### A weak answer and a strong one

> Route 53 failover checks the server, and if it goes down it switches to the backup server.

> I create two alias records for the same name, one PRIMARY pointing at the Mumbai ALB and one SECONDARY at Singapore. The primary has an HTTPS health check on a real /health path, 10 second interval, threshold 3, plus Evaluate Target Health. Detection takes about 30 seconds and the alias TTL is 60, so most users move in about 90 seconds. We alarm on HealthCheckStatus in us-east-1 and drill it with the inverted flag every quarter.

The strong answer names the record types, explains the timing with real numbers and ends with how the team proves it works. That is what separates someone who has run failover from someone who has read about it.

---

## 11. Try This Today

You can practise this on free tier instances or free plan credits, if you own any domain. A hosted zone and a health check each have a small monthly charge, so delete everything when you finish.

- **Make two endpoints:** launch two small EC2 instances in different Regions and run `python3 -m http.server 80` on each, with an index.html that names its Region.
- **Create the health check:** an HTTP check on the first instance's public IP, path /index.html, standard 30 second interval.
- **Create the records:** two A records for a test name with TTL 60, one PRIMARY with the health check and one SECONDARY, each pointing at an instance IP.
- **Run a drill:** invert the health check, then watch `dig +short` switch to the secondary within a few minutes. Revert, then delete everything.

---

## 12. Key Takeaways

- Failover routing is active passive: Route 53 answers with the primary while healthy and the secondary when it is not.
- The health check is the brain, so point it at a real /health path on a name that always targets the primary.
- Alias records with Evaluate Target Health add ALB level health for free.
- Failover time is detection plus TTL; 10 second checks and alias records bring it to about 90 seconds.
- Alarm on HealthCheckStatus in us-east-1 and drill with --inverted, because untested failover is only a hope.
- Next up is **Horizontal Scaling**, which shows how to handle more traffic by adding servers instead of making one server bigger.
