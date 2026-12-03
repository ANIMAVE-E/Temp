# Load Balancer

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-load-balancer

Harsh was the only DevOps engineer at a ticket booking startup in Hyderabad. The whole booking site ran on one `c6i.xlarge` EC2 instance with an Elastic IP. It had been fine for months, until a popular stand up comedian announced a tour and tickets went live at 12 noon on a Sunday. About 22,000 people hit the site in the first five minutes. CPU went to 100%, the app stopped answering, and the site was down for 26 minutes. The founders estimated about ₹6 lakh in lost bookings.

The quick fix was a second server and two A records in DNS, one per IP. The next week server B crashed with an out of memory error. DNS kept handing its IP to roughly half the visitors for the full 300 second TTL, and many browsers held on to it even longer. Nothing in that setup knew server B was dead.

Harsh decided to do it properly: an Application Load Balancer in front of the servers, health checks that pull a sick server out on their own, and all of it written in Terraform so it could be reviewed and rebuilt. This lesson walks through exactly what was built.

![Map of this topic. At the top is a black header node, Load Balancer with Terraform. It points to six parts. ALB, NLB or GWLB, picking the right type. Target groups, health checks that matter. The four pieces, load balancer, listener, target group and target. Listeners and rules, HTTPS, redirects and paths. Harsh's ticket sale, 26 minutes of downtime. And interview questions, what they really ask.](../images/terraform-load-balancer/1796031404523-82615264.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Load Balancer Does on AWS

> 💡 **In one line**
> 
> A load balancer is a single entry point that spreads incoming requests across several servers and stops sending traffic to any server that fails its health check, and on AWS the managed version is called Elastic Load Balancing.

Users talk to one DNS name, such as `tickets-alb-1234567890.ap-south-1.elb.amazonaws.com`, and the load balancer picks a healthy server for each request. Servers behind it can change and users notice nothing.

AWS runs the load balancer nodes in each Availability Zone you choose and scales them with your traffic. You pay per hour plus a usage charge in Load Balancer Capacity Units (LCUs). In Terraform the modern types all use one resource, `aws_lb`.

---

## 2. ALB, NLB or Gateway Load Balancer

AWS offers four kinds of load balancer. For a website or an API, the answer is almost always the Application Load Balancer.

| Type | Layer and protocols | Best for | Terraform |
|---|---|---|---|
| Application Load Balancer (ALB) | Layer 7: HTTP, HTTPS, gRPC, WebSockets | Websites and APIs, routing by path or host | aws_lb with load_balancer_type = "application" |
| Network Load Balancer (NLB) | Layer 4: TCP, UDP, TLS | Very high throughput, static IPs per AZ, non HTTP traffic | aws_lb with load_balancer_type = "network" |
| Gateway Load Balancer (GWLB) | Layer 3 using GENEVE on port 6081 | Sending traffic through firewall appliances | aws_lb with load_balancer_type = "gateway" |
| Classic Load Balancer | Older layer 4 and 7 mix | Legacy setups only; avoid for new work | aws_elb, a separate resource |

An ALB understands HTTP, so it can end TLS and send `/api/*` to one set of servers and everything else to another. An NLB only sees connections, which makes it faster, but it cannot route by URL.

---

## 3. The Four Pieces Every Load Balancer Needs

Beginners often expect one resource called *load balancer*. In reality four pieces work together, and Terraform has a resource for each.

- **Load balancer (aws_lb):** the entry point with a DNS name, placed in at least two public subnets in different Availability Zones.
- **Listener (aws_lb_listener):** a port and protocol the load balancer accepts, such as HTTPS on 443, with a default action.
- **Listener rule (aws_lb_listener_rule):** an extra condition, such as a path or host, that sends matching requests somewhere other than the default.
- **Target group (aws_lb_target_group):** a named set of targets with a port and a health check. Instances, IP addresses or Lambda functions are registered into it.

![Request flow from top to bottom. A customer browser opens the booking site. The request reaches the Application Load Balancer, which sits in two public subnets in two Availability Zones. The listener on port 443 ends TLS using an ACM certificate, highlighted in yellow. Listener rules check whether the path is /api/* or falls to the default. The request goes to the target group tickets-web on port 8080. Finally it reaches healthy instances only, in private subnets across two Availability Zones, shown in black.](../images/terraform-load-balancer/1796031405556-545066937.png)

*Users only ever see the load balancer. Servers stay in private subnets.*

Targets are never registered on the load balancer itself. They go into a target group, and a listener points at that group. Switch the listener to another group and every new request goes to the new version, which is how blue and green deployments work.

---

## 4. Writing the ALB and Its Security Groups

Harsh already had a VPC with public and private subnets in `ap-south-1a` and `ap-south-1b` and an app security group. The first file adds the ALB and its security group.

```hcl
resource "aws_security_group" "alb" {
  name        = "tickets-alb-sg"
  description = "Public HTTP and HTTPS to the load balancer"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_lb" "tickets" {
  name               = "tickets-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids

  idle_timeout               = 60
  drop_invalid_header_fields = true
  enable_deletion_protection = true

  tags = {
    env = "prod"
  }
}
```

*alb.tf: the world can reach the ALB on 80 and 443, and only the ALB can reach the app on 8080.*

- **internal:** `false` gives a public DNS name. Set `true` for a load balancer that only other services inside the VPC can reach.
- **subnets:** at least two public subnets in different Availability Zones.
- **Security group reference:** the app accepts 8080 only from the ALB's security group, so servers need no public IP.
- **enable_deletion_protection:** makes `terraform destroy` fail until you turn it off, so nobody deletes the production entry point by accident.

---

## 5. Target Groups and Health Checks

The target group is where Harsh fixed the real problem from the DNS round robin days. The health check decides who gets traffic.

```hcl
resource "aws_lb_target_group" "web" {
  name                 = "tickets-web"
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  target_type          = "instance"
  deregistration_delay = 30

  health_check {
    path                = "/healthz"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "web" {
  for_each         = aws_instance.web
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = each.value.id
  port             = 8080
}
```

*tg.tf: one target group for the web app and one attachment per instance.*

- **path:** `/healthz` is a small endpoint that returns 200 only when the app can serve real requests, for example after checking its database pool. The default path is `/`, which often stays green while the app is broken.
- **interval and unhealthy_threshold:** a probe every 15 seconds and 2 failures in a row means a dead server is pulled out in about 30 seconds.
- **healthy_threshold:** 3 passes in a row before a target gets traffic again, so a flapping server does not bounce in and out.
- **deregistration_delay:** how long the ALB lets in flight requests finish when a target is removed. The default is 300 seconds, which makes every deploy slow; 30 suits short web requests.
- **target_type:** `instance` for EC2, `ip` for Fargate tasks, `lambda` for a function.

![Health check cycle in two rows. First row, left to right: the ALB probes every 15 seconds with GET /healthz on port 8080. Two failures in a row, a timeout or a non 200 response, shown in yellow. The target is marked unhealthy and gets no new requests. Second row, left to right: traffic shifts to the healthy targets. After the app recovers it needs 3 passes in a row, shown in yellow. Then it is back in rotation and healthy again, shown in black.](../images/terraform-load-balancer/1796031406426-207467278.png)

*The load balancer decides who gets traffic every 15 seconds, without anyone on call touching it.*

To check target health from a terminal, Harsh used the AWS CLI. This is the output during a test where one instance had its app stopped; your IDs will differ.

```bash
aws elbv2 describe-target-health \
  --target-group-arn "$(terraform output -raw web_tg_arn)" \
  --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State,TargetHealth.Reason]' \
  --output text
```

```plaintext
i-0a12bc34de56f7890	healthy	None
i-0b98fe76dc54b3210	unhealthy	Target.FailedHealthChecks
```

> **Note**
> 
> If every target in a group is unhealthy, an ALB fails open and sends traffic to all of them anyway, on the theory that something is better than nothing. If the group has no registered targets at all, users get a 503.

---

## 6. Listeners: HTTPS, Redirects and Path Rules

The last file gives the ALB its ports. Port 80 only redirects to HTTPS. Port 443 ends TLS with a certificate from AWS Certificate Manager (ACM) and forwards to the web group. A rule sends `/api/*` to a separate API target group.

```hcl
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.tickets.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.tickets.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

resource "aws_lb_listener_rule" "api" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.api.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
}

output "alb_dns_name" {
  value = aws_lb.tickets.dns_name
}

output "web_tg_arn" {
  value = aws_lb_target_group.web.arn
}
```

*listeners.tf: HTTP redirects, HTTPS forwards, and one path rule.*

Rules run in order of `priority`, lowest first, and the default action runs only when no rule matches. The ACM certificate must be in the ALB's region, here `ap-south-1`. The SSL policy allows only TLS 1.3 and 1.2.

---

## 7. Apply, Verify and Harsh's Rollout

Running `terraform apply` on these files produced output like this on Harsh's laptop. An ALB takes two to three minutes to become active; your times and IDs will differ.

```plaintext
aws_lb_target_group.web: Creation complete after 2s [id=arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/tickets-web/6d0ecf831eec9f09]
aws_lb_target_group_attachment.web["ap-south-1a"]: Creation complete after 1s
aws_lb_target_group_attachment.web["ap-south-1b"]: Creation complete after 1s
aws_lb.tickets: Creation complete after 2m41s [id=arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/tickets-alb/50dc6c495c0c9188]
aws_lb_listener.http: Creation complete after 1s
aws_lb_listener.https: Creation complete after 1s
aws_lb_listener_rule.api: Creation complete after 1s

Apply complete! Resources: 12 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "tickets-alb-1234567890.ap-south-1.elb.amazonaws.com"
web_tg_arn = "arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/tickets-web/6d0ecf831eec9f09"
```

A quick check from any terminal proves the redirect works.

```bash
curl -sI "http://$(terraform output -raw alb_dns_name)/"
```

```plaintext
HTTP/1.1 301 Moved Permanently
Server: awselb/2.0
Date: Sun, 29 Nov 2026 06:42:18 GMT
Content-Type: text/html
Content-Length: 134
Connection: keep-alive
Location: https://tickets-alb-1234567890.ap-south-1.elb.amazonaws.com:443/
```

Harsh moved production over in this order, without a minute of downtime.

1. **Add a real health endpoint:** `/healthz` returns 200 only when the app and its database pool are ready.
2. **Create the ALB stack:** apply the three files with both existing servers registered in the target group.
3. **Watch target health:** wait until `describe-target-health` shows both instances healthy.
4. **Lower the DNS TTL:** drop the old A records to 60 seconds a day before the switch.
5. **Point the domain at the ALB:** replace the two A records with one alias record to the ALB.
6. **Lock down the servers:** remove the Elastic IPs and public port rules once old traffic stops.

> 💡 **What changed**
> 
> At the next big sale, 31,000 people arrived in the first ten minutes. At 12:04 one instance ran out of memory. Within about 30 seconds the ALB marked it unhealthy and sent everything to the others, the process restarted, and after three good checks it was back in rotation. The error rate stayed under 0.2%, and Harsh found out from a dashboard instead of an angry founder.

---

## 8. Common Myths

**✅ Pros**

- Reality: a health check on a real endpoint removes a broken server in seconds, which DNS round robin never does.
- Reality: a load balancer is a single DNS name backed by nodes in several Availability Zones that AWS scales for you.
- Reality: an ALB, a listener, a target group and attachments are separate resources, each with a clear job.
- Reality: put servers in private subnets and let only the ALB security group reach them.

**❌ Cons**

- Myth: two A records in DNS give you the same thing as a load balancer.
- Myth: the load balancer is one machine that can itself become a single point of failure.
- Myth: you register EC2 instances directly on the load balancer.
- Myth: servers behind a load balancer still need public IPs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Health check on / with defaults | A broken app still returns 200 for the home page | Use a real /healthz that checks dependencies |
| App security group open to 0.0.0.0/0 | Anyone can bypass the ALB and hit servers directly | Allow the app port only from the ALB security group |
| Only one subnet in subnets | Apply fails; an ALB needs at least two AZs | Pass two or more subnets in different AZs |
| Leaving deregistration_delay at 300 | Every deploy waits five minutes per batch | Set it to match your longest normal request |
| ACM certificate in us-east-1 for an ALB in Mumbai | The listener cannot use the certificate | Request the certificate in the ALB's own region |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| ALB versus NLB? | Layer 7 routing by path and host versus layer 4 speed, static IPs and non HTTP traffic |
| What are the parts of an ALB in Terraform? | aws_lb, aws_lb_listener, aws_lb_listener_rule, aws_lb_target_group and attachments |
| How does the ALB detect a dead server? | Health check path, interval and thresholds; unhealthy targets get no new requests |
| 502 versus 503 versus 504 from an ALB? | Bad response from the target, no registered targets, target took longer than the idle timeout |
| How do you keep servers private? | Private subnets and a security group rule that references the ALB security group |
| What is deregistration delay? | Time for in flight requests to finish before a target is removed |

#### A weak answer and a strong one

> A load balancer sends traffic to many servers. In Terraform I create an aws_lb and add my instances to it.

> I create an aws_lb of type application in two public subnets, a target group with a real /healthz check every 15 seconds and two failures to mark a target unhealthy, an HTTP listener that redirects to HTTPS, and an HTTPS listener with an ACM certificate that forwards to the group. Instances sit in private subnets and only accept traffic from the ALB security group. When a server died during a sale at my last job, the ALB pulled it out in about 30 seconds and users never noticed.

The strong answer names every resource and ends with a real outcome the interviewer can ask about.

---

## 11. Try This Today

This lab costs a few rupees if you destroy it within an hour, and free tier credits on a new AWS account cover it.

- **Build:** two `t3.micro` instances in different subnets that serve a page with their hostname using a small user data script.
- **Write:** `aws_lb`, a target group with a `/` health check, an HTTP listener that forwards, and two attachments.
- **Test spread:** run `curl http://ALB_DNS/` ten times and watch the hostname change.
- **Break one:** stop the web server on one instance and run `aws elbv2 describe-target-health` until it shows unhealthy. Curl again and see only one hostname.
- **Clean up:** run `terraform destroy` so nothing keeps billing.

---

## 12. Key Takeaways

- An ALB is layer 7 and routes by path or host; an NLB is layer 4 with static IPs; a GWLB feeds firewall appliances.
- Terraform builds a load balancer from aws_lb, listeners, listener rules, target groups and attachments.
- The health check path, interval and thresholds decide how fast a broken server leaves rotation.
- Redirect port 80 to HTTPS, end TLS on 443 with an ACM certificate in the same region, and keep servers private.
- Lower deregistration_delay and enable deletion protection for production.
- Next up is **Auto Scaling (Concept)**, which puts these target groups behind an Auto Scaling group so servers are added and replaced on their own.
