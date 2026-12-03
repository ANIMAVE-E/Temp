# WAF

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-waf

Harsh ran the cloud setup for an online test series platform in Kota. Every Sunday at 10 AM about 38,000 JEE aspirants logged in at once for a full length mock test. One Sunday at 9:52 AM the login API started timing out. CloudWatch showed 6,000 requests per second to `/login` from about 2,300 IP addresses, all trying leaked email and password pairs. It was a credential stuffing attack, timed for the busiest ten minutes of the week.

Auto Scaling did what it was told and went from 4 EC2 instances to 22, but the database behind the login service could not keep up. About 11,000 students could not start the test, the team postponed it by 40 minutes, and the extra compute that day cost ₹46,000. The founders asked Harsh one question on Monday: why did those bot requests ever reach our servers?

The answer was that nothing stood in front of the load balancer to look at the requests themselves. That is the job of AWS WAF.

![Map of this topic. A black header node, WAF, points to six parts in a dashed box. What AWS WAF is, a filter for HTTP requests. Rate based rules, stop login floods. Where it sits, ALB, CloudFront and APIs. Count, then block, Harsh's safe rollout. Web ACLs and rules, managed and custom. Interview questions, what they really ask.](../images/aws-waf/1796033930863-136162004.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS WAF Is

> 💡 **In one line**
> 
> AWS WAF is a web application firewall that inspects every HTTP and HTTPS request reaching your load balancer, CloudFront distribution or API, and allows, blocks, counts or challenges it based on rules you choose.

A security group only sees IP addresses and ports. It cannot tell a student logging in from a bot trying its ten thousandth password, because both arrive on port 443. WAF works at layer 7. It can look at the URI path, query string, headers, cookies, body, source IP and country, and it can count how fast each IP is sending requests.

Pricing has three parts: $5 a month for each **web ACL**, $1 a month for each rule or rule group in it, and $0.60 per million requests inspected. Most AWS managed rule groups have no extra fee; Bot Control and the fraud control groups cost more.

---

## 2. Where WAF Sits and What It Protects

A web ACL is attached to a resource. A `REGIONAL` web ACL protects an Application Load Balancer, an API Gateway REST API, an AppSync GraphQL API, a Cognito user pool, App Runner or Verified Access in that Region. A `CLOUDFRONT` web ACL protects a CloudFront distribution and must be created in `us-east-1`.

| Control | Layer | What it can see | Good for |
|---|---|---|---|
| Security group | 3 and 4 | IP, port, protocol | Allowing only the ALB to reach EC2 |
| Network ACL | 3 and 4 | IP, port, subnet traffic | Coarse subnet level deny lists |
| AWS WAF | 7 | Paths, headers, body, rate per IP, country | SQL injection, bots, login floods |
| AWS Shield | 3 and 4, plus 7 with Advanced | Volumetric attack patterns | Large DDoS attacks |

WAF is not a replacement for security groups. Harsh kept the security group that lets only the ALB reach the instances. WAF adds a smarter check in front of the ALB.

---

## 3. Web ACLs, Rules and Actions

A **web ACL** is an ordered list of rules plus a **default action**. WAF checks rules from the lowest priority number upwards. The first rule that allows or blocks a request ends the evaluation; if none does, the default action applies.

![Request flow from top to bottom. A client request, POST /login, arrives at the ALB with a web ACL, where WAF inspects it first. The rules are checked by priority, lowest number first, highlighted in yellow. If a rule says Block, the client gets 403 Forbidden and the request never reaches EC2, shown in grey. If no rule blocks it, the default action Allow sends the request to the targets, shown in black.](../images/aws-waf/1796033931580-704295047.png)

*Blocked requests stop at the load balancer, so they cost your servers nothing.*

- **Allow:** let the request through and stop checking.
- **Block:** return 403 Forbidden by default, or a custom response you define.
- **Count:** record a match and keep going. This is how you test a rule safely.
- **CAPTCHA and Challenge:** make the client solve a puzzle or a silent browser check before continuing.

Every rule has a cost in **web ACL capacity units** (WCUs). A web ACL includes 1,500 WCUs in the base price. The AWS Core rule set alone uses 700, so watch this number as rules pile up.

---

## 4. Managed Rule Groups

You do not need to write SQL injection patterns yourself. AWS and Marketplace sellers publish **managed rule groups** that they keep updated.

| Rule group | What it catches | Watch out for |
|---|---|---|
| AWSManagedRulesCommonRuleSet | OWASP style attacks, bad user agents, oversized requests | SizeRestrictions_BODY flags bodies over 8 KB |
| AWSManagedRulesKnownBadInputsRuleSet | Log4j style payloads and known exploit patterns | Rarely noisy |
| AWSManagedRulesSQLiRuleSet | SQL injection in query, body and cookies | Free text search boxes can trigger it |
| AWSManagedRulesAmazonIpReputationList | IPs Amazon threat intelligence flags as bots or attackers | Cheap, a good first rule |
| AWSManagedRulesBotControlRuleSet | Scrapers and automated clients | Paid per request on top of WAF |

> **Note**
> 
> Managed rules add labels such as awswaf:managed:aws:core-rule-set:SizeRestrictions_Body to requests they match. You can write your own rules that act on those labels, for example to block oversized bodies everywhere except one upload path.

---

## 5. Rate Based Rules for Login Floods

A **rate based rule** counts requests per key, usually the client IP, over a sliding window of 1, 2, 5 or 10 minutes. When an IP crosses the limit, WAF applies the action to its requests until the rate falls back under the limit.

Harsh's rule: block any IP that sends more than 100 requests to `/login` in 5 minutes. A real student logs in once or twice. A credential stuffing bot sends hundreds per minute. The **scope down statement** makes sure only `/login` requests are counted, so normal test traffic is never touched.

Once the rule is live, you can see which IPs it is currently blocking. The output below is from the AWS CLI v2; the addresses are examples.

```bash
aws wafv2 get-rate-based-statement-managed-keys \
  --scope REGIONAL --region ap-south-1 \
  --web-acl-name exam-portal-acl \
  --web-acl-id a1b2c3d4-5678-90ab-cdef-EXAMPLE11111 \
  --rule-name rate-limit-login
```

```plaintext
{
    "ManagedKeysIPV4": {
        "IPAddressVersion": "IPV4",
        "Addresses": [
            "198.51.100.23/32",
            "203.0.113.77/32",
            "203.0.113.140/32"
        ]
    },
    "ManagedKeysIPV6": {
        "IPAddressVersion": "IPV6",
        "Addresses": []
    }
}
```

---

## 6. Building It in Terraform

Harsh put the whole web ACL in Terraform so every change is reviewed. The file below has the rate rule, two managed groups, the ALB association and logging.

```hcl
resource "aws_wafv2_web_acl" "exam" {
  name  = "exam-portal-acl"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "rate-limit-login"
    priority = 0

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit                 = 100
        evaluation_window_sec = 300
        aggregate_key_type    = "IP"

        scope_down_statement {
          byte_match_statement {
            search_string         = "/login"
            positional_constraint = "STARTS_WITH"

            field_to_match {
              uri_path {}
            }

            text_transformation {
              priority = 0
              type     = "LOWERCASE"
            }
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "rateLimitLogin"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "aws-ip-reputation"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "ipReputation"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "aws-common"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"

        rule_action_override {
          name = "SizeRestrictions_BODY"

          action_to_use {
            count {}
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "commonRules"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "examPortalAcl"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_association" "alb" {
  resource_arn = data.aws_lb.exam.arn
  web_acl_arn  = aws_wafv2_web_acl.exam.arn
}

resource "aws_cloudwatch_log_group" "waf" {
  name              = "aws-waf-logs-exam-portal"
  retention_in_days = 30
}

resource "aws_wafv2_web_acl_logging_configuration" "exam" {
  log_destination_configs = [aws_cloudwatch_log_group.waf.arn]
  resource_arn            = aws_wafv2_web_acl.exam.arn
}
```

*waf.tf, used with an aws provider block and a data "aws_lb" "exam" lookup. Checked with terraform fmt and terraform validate.*

- **override_action none:** used for rule groups; it keeps each rule's own action. Plain rules use `action` instead.
- **rule_action_override:** switches one rule inside a managed group to Count without touching the rest.
- **Log group name:** WAF only accepts log destinations whose names start with `aws-waf-logs-`.
- **visibility_config:** sends per rule metrics to CloudWatch under the `AWS/WAFV2` namespace and keeps sampled requests for the console.

---

## 7. Count First, Then Block

Turning on managed rules straight in Block mode is the fastest way to block your own customers. Harsh used the rollout below.

![Safe rollout in two rows. Top row: deploy the rules in Count mode so nothing is blocked, then read the logs to see what would be blocked, highlighted in yellow, then fix false positives with an override or a scope down statement. Bottom row: switch to Block one rule at a time, highlighted in yellow, then watch metrics such as BlockedRequests and 403 responses, shown in black.](../images/aws-waf/1796033932264-503381143.png)

*Count mode shows you the damage a rule would do before it does any.*

1. **Deploy everything in Count** on a Tuesday, five days before the next Sunday test.
2. **Run a Logs Insights query** on `aws-waf-logs-exam-portal` to see which rules matched and on which paths.
3. **Fix false positives:** keep only the rules that match bad traffic in Block.
4. **Test the rate rule on staging** with a simple curl loop.
5. **Switch to Block** on Thursday and watch metrics through Saturday.

```plaintext
fields @timestamp, httpRequest.uri
| filter @message like /SizeRestrictions_/
| stats count(*) as matches by httpRequest.uri
| sort matches desc
```

*CloudWatch Logs Insights query over the WAF log group.*

```plaintext
httpRequest.uri          matches
/api/answers/submit      8412
/api/profile/photo       37
```

That query saved the test. The SizeRestrictions_BODY rule would have blocked 8,412 answer submissions, because long subjective answers pushed request bodies past 8 KB. That rule stayed in Count. Then Harsh tested the rate rule against staging:

```bash
for _ in $(seq 1 150); do
  curl -s -o /dev/null -w '%{http_code}\n' -X POST https://staging.rankpath.in/login
done | sort | uniq -c
```

*Passes shellcheck. Sends 150 login requests from one IP and counts the status codes.*

```plaintext
    112 401
     38 403
```

The first requests got 401 from the app for a wrong password. After a short delay, because WAF aggregates counts every few seconds, the rest got 403 from WAF. The next Sunday the attackers came back. WAF blocked 1.9 million login requests, the fleet stayed at 4 instances, and the test started at 10 AM sharp.

> 💡 **Why the delay matters**
> 
> A rate based rule is not an exact counter. WAF checks rates every few seconds, so an attacker can slip a few extra requests through before blocking starts. Keep application level protections too, such as account lockouts and CAPTCHA after failed attempts.

---

## 8. Common Myths

**✅ Pros**

- Reality: WAF works at layer 7 and still needs security groups at layer 3 and 4.
- Reality: managed rules can block real users, so start in Count and read the logs.
- Reality: Shield handles large DDoS floods; WAF handles request level abuse.
- Reality: WAF blocks before the ALB forwards, so blocked bots do not trigger scaling.

**❌ Cons**

- Myth: once WAF is on, security groups do not matter.
- Myth: AWS managed rules are safe to switch to Block on day one.
- Myth: WAF alone protects you from every DDoS attack.
- Myth: a firewall in front of the ALB adds load to your servers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Managed rules straight in Block | Real uploads and forms get 403 | Run in Count for days, then block rule by rule |
| Rate limit on the whole site | Busy pages block real users | Scope down to /login or the abused path |
| Ignoring shared IPs | A whole hostel or office behind one NAT gets blocked | Set limits from real traffic data, or key on a header |
| CloudFront web ACL in ap-south-1 | It cannot be attached to the distribution | Create CLOUDFRONT scope ACLs in us-east-1 |
| No logging | You cannot explain a 403 to anyone | Log to an aws-waf-logs- group and keep 30 days |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| WAF vs security group? | Layer 7 vs layer 3 and 4, paths and bodies vs IPs and ports, use both |
| How are rules evaluated? | Priority order, first Allow or Block wins, Count continues, default action |
| How do you stop credential stuffing? | Rate based rule scoped to /login, IP reputation, CAPTCHA, app lockouts |
| A managed rule blocks real users, what now? | Logs, find the rule, rule_action_override to Count, scope down |
| WAF vs Shield? | Request inspection vs DDoS protection, often used together |

#### A weak answer and a strong one

> AWS WAF is a firewall. We enable it to block hackers and SQL injection.

> AWS WAF is a layer 7 firewall attached to an ALB, CloudFront or API Gateway. A web ACL checks rules in priority order and falls back to a default action. I start with the IP reputation and Core managed groups in Count mode, read the logs, override noisy rules like SizeRestrictions_BODY, then block. For login abuse I add a rate based rule scoped to /login; in one rollout that stopped 1.9 million bot requests without touching real students.

The strong answer shows how WAF decides, how to roll it out safely and what it achieved.

---

## 11. Try This Today

WAF is not in the always free tier, but charges are prorated by the hour, so an hour of practice costs a few rupees, and new AWS accounts can use their free tier credits.

- **Create:** a REGIONAL web ACL in the console with a rate based rule: limit 10 per minute, scoped to the path `/test`.
- **Attach:** it to an ALB in front of any small app, or to an API Gateway REST API stage.
- **Hit it:** with the curl loop from section 7 and watch 403s appear after a few seconds.
- **Inspect:** the sampled requests in the console, then delete the web ACL and the load balancer.

---

## 12. Key Takeaways

- AWS WAF inspects HTTP requests at layer 7 and acts before they reach your servers.
- A web ACL checks rules by priority, the first Allow or Block wins, and a default action covers the rest.
- Managed rule groups give strong protection fast, but roll them out in Count mode first.
- Rate based rules scoped to sensitive paths stop login floods and credential stuffing.
- Log to an aws-waf-logs- destination so every block can be explained.
- Next up is **Shield**, which covers how AWS absorbs large DDoS attacks and when Shield Advanced is worth paying for.
