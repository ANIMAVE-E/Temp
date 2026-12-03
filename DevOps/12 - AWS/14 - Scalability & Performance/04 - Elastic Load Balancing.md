# Elastic Load Balancing

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elastic-load-balancing

Nakul was a DevOps engineer at an insurance tech company in Gurugram. Its car insurance quote API ran on four EC2 instances, and the domain pointed straight at them with a Route 53 record holding all four public IP addresses. Each server had its own copy of the TLS certificate, renewed by hand once a year. It was simple, and for a long time it worked.

Then, at 11:05 AM on a Monday, the Java process on one server hung. The machine stayed up, so nothing looked wrong in the EC2 console, but every request it received timed out. DNS kept handing that IP to a quarter of all users, and their browsers and phones cached it. For 47 minutes about one in four quote requests failed, around 3,100 lost quotes in a busy renewal week, until Nakul found the bad server and removed its IP from the record. The post mortem had one clear action item: put a real load balancer in front.

![Map of this topic. At the top is a black header node, Elastic Load Balancing, pointing to six parts. What it does, one address in front of many targets. Health checks, taking bad targets out of rotation fast. ALB, NLB and GWLB, which one to use when. Errors and metrics, 502, 503 and 504. Listeners and rules, HTTPS, paths and targets. And interview questions, what they really ask.](../images/aws-elastic-load-balancing/1796023973425-764534501.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Elastic Load Balancing Actually Is

> 💡 **In one line**
> 
> Elastic Load Balancing is the AWS managed service that gives your application one stable endpoint, spreads incoming traffic across healthy targets in several Availability Zones, and stops sending traffic to any target that fails its health checks.

The previous topic built an Auto Scaling group whose instances come and go all day. Clients cannot chase those changing IPs. A load balancer solves that: clients talk to one DNS name, and the load balancer keeps track of which targets exist and which are healthy right now.

A load balancer is not one machine. AWS runs it as a fleet of nodes in each Availability Zone you enable and scales that fleet for you. That is why you always point DNS at its name, such as `quote-alb-1427389561.ap-south-1.elb.amazonaws.com`, and never at an IP address behind it.

---

## 2. The Four Load Balancer Types

| Type | Layer and protocols | Best for | Worth knowing |
|---|---|---|---|
| Application Load Balancer (ALB) | Layer 7: HTTP, HTTPS, gRPC, WebSockets | Web apps, APIs, microservices | Routes on path, host, headers; targets can be instances, IPs or Lambda |
| Network Load Balancer (NLB) | Layer 4: TCP, UDP, TLS | Very high throughput, non HTTP traffic, static IPs | One static IP per AZ, can use Elastic IPs, preserves client IP |
| Gateway Load Balancer (GWLB) | Layer 3, GENEVE on port 6081 | Third party firewalls and inspection appliances | Sends traffic through appliances transparently |
| Classic Load Balancer (CLB) | Layer 4 and 7, older design | Old setups only | Previous generation; migrate to ALB or NLB |

For a normal HTTPS API like Nakul's, the answer is an ALB. Pick an NLB when you need fixed IP addresses for a partner's firewall allow list, raw TCP or UDP such as MQTT or game traffic, or millions of requests per second with very low added latency.

---

## 3. Listeners, Rules and Target Groups

Every load balancer is built from the same three pieces.

- **Listener:** a protocol and port the load balancer accepts, such as HTTPS on 443. An HTTPS listener holds the certificate, usually from AWS Certificate Manager (ACM), so TLS ends at the load balancer.
- **Rules:** on an ALB, conditions like path, host or header decide where a request goes. Rules are checked in priority order, and a default action catches the rest.
- **Target group:** a set of targets plus the port, protocol and health check used to reach them. An Auto Scaling group registers and deregisters its instances here automatically.

![How an Application Load Balancer is put together, top to bottom. Users reach quote.example.in. The HTTPS listener on port 443 holds the ACM cert and TLS ends there, highlighted in yellow. The listener rules are checked by priority. They lead to two target groups: quote-tg, the default action, and claims-tg, for the path /claims/*. quote-tg sends traffic to EC2 instances in an Auto Scaling group on port 8080 across two Availability Zones. claims-tg sends traffic to ECS tasks registered as IP targets. Both target nodes are black.](../images/aws-elastic-load-balancing/1796023975164-24890407.png)

*One ALB, one certificate, many services behind it.*

By default an ALB uses round robin inside a target group. You can switch a target group to *least outstanding requests*, which suits APIs where some calls are much slower than others. An NLB instead hashes each connection, so one TCP connection stays on one target.

---

## 4. Building an ALB With the AWS CLI

These commands use the `elbv2` API, which covers ALB, NLB and GWLB. IDs and ARNs are shortened examples; yours will differ.

#### Step 1: the target group and its health check

```bash
aws elbv2 create-target-group \
  --name quote-tg --protocol HTTP --port 8080 \
  --vpc-id vpc-0a1b2c3d4e5f60718 --target-type instance \
  --health-check-path /health \
  --health-check-interval-seconds 15 \
  --healthy-threshold-count 3 --unhealthy-threshold-count 2 \
  --matcher HttpCode=200
```

*Without these flags, an ALB target group checks every 30 seconds and needs 5 passes to become healthy, which is slow for an API.*

#### Step 2: the load balancer

```bash
aws elbv2 create-load-balancer \
  --name quote-alb --type application --scheme internet-facing \
  --subnets subnet-0aa11bb22cc33dd44 subnet-0ee55ff66aa77bb88 \
  --security-groups sg-0f1e2d3c4b5a69788 \
  --query 'LoadBalancers[0].DNSName' --output text
```

*Public subnets in at least two AZs. The security group allows 80 and 443 from the internet.*

```plaintext
quote-alb-1427389561.ap-south-1.elb.amazonaws.com
```

#### Step 3: listeners and a path rule

```bash
aws elbv2 create-listener --load-balancer-arn "$ALB_ARN" \
  --protocol HTTPS --port 443 \
  --certificates CertificateArn="$CERT_ARN" \
  --ssl-policy ELBSecurityPolicy-TLS13-1-2-2021-06 \
  --default-actions Type=forward,TargetGroupArn="$QUOTE_TG_ARN"
aws elbv2 create-listener --load-balancer-arn "$ALB_ARN" \
  --protocol HTTP --port 80 \
  --default-actions 'Type=redirect,RedirectConfig={Protocol=HTTPS,Port=443,StatusCode=HTTP_301}'
aws elbv2 create-rule --listener-arn "$HTTPS_LISTENER_ARN" --priority 10 \
  --conditions 'Field=path-pattern,Values=/claims/*' \
  --actions Type=forward,TargetGroupArn="$CLAIMS_TG_ARN"
```

*HTTPS on 443 with an ACM certificate, a permanent redirect from 80 to 443, and a rule that sends /claims/* to another target group.*

The app's security group should then allow port 8080 only from the ALB's security group, never from `0.0.0.0/0`. Because the ALB opens its own connection to the target, the app sees the ALB's private IP as the source. The real client IP arrives in the `X-Forwarded-For` header.

#### The same ALB in Terraform

```hcl
resource "aws_lb" "quote" {
  name               = "quote-alb"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.public_subnet_ids
  security_groups    = [var.alb_sg_id]
}

resource "aws_lb_target_group" "quote" {
  name                 = "quote-tg"
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path                = "/health"
    interval            = 15
    healthy_threshold   = 3
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.quote.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.quote.arn
  }
}
```

*Pass aws_lb_target_group.quote.arn to the Auto Scaling group's target_group_arns so new instances register themselves.*

---

## 5. Health Checks: The Part That Saves You

This is what would have saved Nakul's Monday. The load balancer probes every target on its own schedule and only sends requests to targets that pass.

![The health check cycle for one target, top to bottom. The load balancer probes every 15 seconds with GET /health on port 8080. After two failures in a row, a timeout or HTTP 500, highlighted in yellow, the target is marked unhealthy and gets no new requests, shown in grey. After three passes in a row, once it is fixed or restarted, it goes back in rotation and traffic flows again, shown as the black final node.](../images/aws-elastic-load-balancing/1796023976963-508757505.png)

*With these settings, a hung server is out of rotation in about 30 seconds.*

```bash
aws elbv2 describe-target-health --target-group-arn "$QUOTE_TG_ARN" \
  --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State,TargetHealth.Reason]' \
  --output text
```

*The first command to run when users report errors behind a load balancer.*

```plaintext
i-0a12b34c56d78e901	healthy	None
i-0b23c45d67e89f012	unhealthy	Target.Timeout
i-0c34d56e78f90a123	healthy	None
i-0d45e67f89a01b234	draining	Target.DeregistrationInProgress
```

- **Target.Timeout:** the target did not answer in time. Often a hung process, or a security group that does not allow the ALB in.
- **Target.ResponseCodeMismatch:** the app answered with a code outside the matcher, such as 404 because the health path is wrong.
- **draining:** the target is being removed and finishes in flight requests. This deregistration delay is 300 seconds by default; 30 to 60 is usually enough for an API.

Make `/health` cheap and honest. It should check that the app can serve, not call five downstream services. If a shared database blip makes every health check fail, every target goes unhealthy together.

> **Note**
> 
> An ALB fails open. If every target in a target group is unhealthy, it sends requests to all of them anyway, on the logic that a possibly broken target beats no target. If a target group has no registered targets at all, users get HTTP 503.

---

## 6. Reading Errors and Metrics

The load balancer tells you whose fault an error is, if you know where to look.

| What users see | What it usually means | First check |
|---|---|---|
| 502 Bad Gateway | Target closed the connection or sent a bad response | App logs, crashes, keep alive timeout shorter than the ALB's |
| 503 Service Unavailable | No registered targets in the target group | Is the Auto Scaling group attached and running? |
| 504 Gateway Timeout | Target did not answer before the idle timeout | Slow queries; the ALB idle timeout is 60 seconds by default |
| HTTPCode_ELB_5XX_Count rising | Errors created by the load balancer itself | Target health and the codes above |
| HTTPCode_Target_5XX_Count rising | Your app is returning 5xx | Application logs and recent deploys |
| TargetResponseTime rising | Targets are getting slow | CPU, database, Auto Scaling activity |

Turn on access logs to S3 for anything in production. Each line records the client, the target, timings and both status codes, which turns "some users got errors" into an exact answer.

---

## 7. Common Myths

**✅ Pros**

- Reality: DNS cannot see a hung server; a load balancer health check can.
- Reality: the ALB scales itself, but very sudden huge spikes may need AWS support or capacity reservation ahead of time.
- Reality: the ALB IPs change; always use its DNS name or a Route 53 alias record.
- Reality: an NLB fits only when you need layer 4, static IPs or extreme throughput.

**❌ Cons**

- Myth: round robin DNS across servers is a load balancer.
- Myth: a load balancer never needs any capacity planning.
- Myth: you can point an A record at the ALB's current IP.
- Myth: the NLB is always better because it is faster.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Health check on / that needs login | 302 or 401 fails the matcher, all targets unhealthy | A dedicated /health path that returns 200 |
| App security group open to the world | Users can bypass the ALB and its TLS | Allow the app port only from the ALB security group |
| Logging the source IP of requests | Every log line shows the ALB's private IP | Log the X-Forwarded-For header |
| Default 300 second deregistration delay | Every deploy waits 5 minutes per batch | Set it near your longest request time |
| App keep alive shorter than ALB idle timeout | Random 502 errors under load | Keep the app's keep alive timeout above 60 seconds |

---

## 9. Nakul's Fix, Done Properly

1. **Certificate:** requested a public certificate for `quote.example.in` in ACM with DNS validation, so renewal became automatic.
2. **Target group:** `quote-tg` on port 8080 with a 15 second health check on `/health` and a 30 second deregistration delay.
3. **ALB:** internet facing across two AZs, HTTPS on 443, and HTTP on 80 redirecting to HTTPS.
4. **Lock down:** moved the four servers into an Auto Scaling group in private subnets, allowing 8080 only from the ALB's security group.
5. **DNS:** replaced the four IP record with a Route 53 alias record pointing at the ALB.
6. **Test:** killed the Java process on one instance during a quiet hour and ran `describe-target-health`.

The killed instance showed `unhealthy` with `Target.Timeout` about 30 seconds later. A load test running at the same time saw zero failed quotes, and the Auto Scaling group replaced the instance a few minutes after that.

> 💡 **What changed**
> 
> The servers and the app were exactly the same. What changed was that something now checks every server every 15 seconds and quietly stops sending users to the one that is broken, instead of waiting for a human to notice.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| ALB vs NLB? | Layer 7 routing and HTTP features vs layer 4, static IPs, client IP preserved, throughput |
| How do health checks work? | Path, interval, thresholds, matcher, unhealthy targets get no traffic |
| 502 vs 503 vs 504? | Bad response, no targets, timeout; where to look for each |
| How does the app get the client IP? | X-Forwarded-For on ALB; NLB preserves the source IP |
| How do you do zero downtime deploys? | Deregistration delay, instance refresh or rolling target swaps, health checks gate new targets |

#### A weak answer and a strong one

> A load balancer distributes traffic between servers so that no server gets overloaded.

> An ALB gives clients one DNS name, ends TLS with an ACM certificate and routes by path or host to target groups. Each target group health checks its targets, so a hung server is out of rotation in seconds, which DNS alone cannot do. I attach the target group to an Auto Scaling group, lock the app port to the ALB's security group, and debug errors with describe-target-health and the ELB versus target 5xx metrics. I pick an NLB when I need static IPs or raw TCP.

The strong answer explains the parts, the health check advantage, the security setup and how to debug. Interviewers often follow up with the 502, 503 and 504 question, so know that table.

---

## 11. Try This Today

About 45 minutes. New AWS accounts can cover a short ALB lab with free tier hours or credits; delete the ALB at the end because it bills by the hour.

- **Targets:** launch two free tier eligible `t3.micro` instances with nginx serving a page that prints the hostname.
- **Load balancer:** create a target group with `/` as the health path, then an internet facing ALB across two AZs forwarding HTTP on 80.
- **Watch it balance:** run `for i in $(seq 1 10); do curl -s http://YOUR-ALB-DNS/; done` and see both hostnames appear.
- **Break one:** run `sudo systemctl stop nginx` on one instance, then `describe-target-health`, and confirm all traffic goes to the other.
- **Clean up:** delete the ALB, the target group and both instances.

---

## 12. Key Takeaways

- A load balancer gives a changing fleet one DNS name and sends traffic only to healthy targets.
- Use an ALB for HTTP and HTTPS, an NLB for layer 4, static IPs or extreme throughput, and a GWLB for appliances.
- Listeners hold ports and certificates, rules route requests, target groups hold targets and health checks.
- Tune health checks and deregistration delay; defaults are slow for APIs.
- 502, 503 and 504 point to different causes; describe-target-health is the first command to run.
- Next up is **CloudFront**, which puts a global CDN in front of your load balancer so users far away get fast, cached responses.
