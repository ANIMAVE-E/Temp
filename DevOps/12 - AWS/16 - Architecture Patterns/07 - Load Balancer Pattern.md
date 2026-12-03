# Load Balancer Pattern

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-load-balancer-pattern

Avni was the only DevOps engineer at an exam preparation startup in Noida. Every Sunday about 1.5 lakh students took a national mock test, and results went live at exactly 10 AM. The whole results site ran on one big EC2 instance, an `m5.2xlarge`, with an Elastic IP and a DNS record pointing straight at it. On a normal day it sat at 15% CPU and everyone thought it was oversized.

On results Sunday, traffic jumped from about 200 requests per second to over 4,000 in under a minute. The instance hit 100% CPU, the Java process ran out of heap, and the site was down for 52 minutes. Restarting did not help because the crowd came straight back. Support got around 2,300 angry emails, and the company refunded ₹4 lakh to a premium batch. In the review, the founder asked why one machine was allowed to be the whole website.

Avni's fix over the next two weeks was the load balancer pattern. The next results day had more traffic than the bad one and nobody noticed anything. This lesson walks through how.

![Map of this topic. A black header node, Load Balancer Pattern, points to six parts. One name, with many servers behind it. Picking the right LB, ALB, NLB or Gateway Load Balancer. How targets are picked, algorithms and stickiness. Health checks, so sick servers get no traffic. Building it on AWS with an ALB, a target group and an Auto Scaling group. And interview questions, what they really ask.](../images/aws-load-balancer-pattern/1796023896836-144447467.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Load Balancer Pattern Actually Is

> 💡 **In one line**
> 
> The load balancer pattern puts one stable address in front of a pool of identical servers, spreads requests across the healthy ones, and quietly stops sending traffic to any server that fails, so no single machine is the whole application.

Three ideas make this pattern work. First, the servers are **interchangeable**: any of them can answer any request. Second, clients only know **one name**, so servers can be added, removed or replaced without anyone noticing. Third, the balancer **checks health** all the time, so a broken server is taken out of rotation in seconds.

On AWS the pattern is built with **Elastic Load Balancing**, usually an Application Load Balancer, together with an **Auto Scaling group** that keeps the pool at the right size. The same pattern also appears inside systems: between microservices, in front of databases with read replicas, and inside Kubernetes Services.

> If your website has one server, you do not have a website. You have a single point of failure with a domain name.

---

## 2. How a Request Travels Through the Pattern

Here is the path of one student's request after Avni's change.

![Request path from top to bottom. First row: students, 1.5 lakh at 10 AM, resolve results.examprep.in in Route 53, which points to the Application Load Balancer, a black node with nodes in 3 Availability Zones. The ALB forwards to the yellow target group, which holds only healthy targets. The target group sends requests to three app servers, one each in ap-south-1a, ap-south-1b and ap-south-1c.](../images/aws-load-balancer-pattern/1796023898836-93148982.png)

*Clients see one name. The pool behind it can grow, shrink or lose a whole zone.*

1. **DNS:** Route 53 has an alias record for `results.examprep.in` that points at the ALB, which returns IPs for load balancer nodes in each Availability Zone.
2. **Listener:** the ALB listener on port 443 terminates TLS using a certificate from ACM. Port 80 only redirects to HTTPS.
3. **Rules:** listener rules decide which target group gets the request. Here there is one default rule.
4. **Target choice:** the target group picks one healthy target using its algorithm.
5. **Response:** the app answers and the ALB returns the response, adding headers like `X-Forwarded-For` so the app can see the real client IP.

ALB cross zone load balancing is always on, so a zone with fewer servers does not get overloaded. Also, the app servers sit in private subnets and their security group allows port 8080 only from the ALB's security group. Nobody can reach them directly.

---

## 3. Picking the Right AWS Load Balancer

| Type | Works at | Best for | Things to know |
|---|---|---|---|
| Application Load Balancer | Layer 7, HTTP and HTTPS | Websites, REST and gRPC APIs, containers | Path and host routing, Lambda targets, WebSockets |
| Network Load Balancer | Layer 4, TCP, UDP and TLS | Very high throughput, gaming, IoT, non HTTP protocols | Static IP per zone, keeps client source IP, cross zone off by default |
| Gateway Load Balancer | Layer 3, GENEVE on port 6081 | Inserting firewall and inspection appliances | Not for normal web traffic |
| Classic Load Balancer | Layer 4 and 7, older design | Old setups only | Previous generation, avoid for new work |

For Avni's results site, which is plain HTTPS, the ALB is the natural choice. If the company later needed a fixed IP address for a bank partner to whitelist, an NLB in front would be the usual answer.

---

## 4. How the Balancer Picks a Server

An ALB target group supports three routing algorithms.

- **Round robin:** the default. Each new request goes to the next target in turn. Good when requests cost about the same.
- **Least outstanding requests:** sends the request to the target with the fewest requests in progress. Better when some requests are slow, like generating a PDF scorecard.
- **Weighted random:** spreads requests randomly with weights, and can be paired with automatic target weights so a target that returns many errors gets less traffic.

An NLB does not look at requests at all. It hashes each connection's source and destination details and keeps that whole connection on one target.

#### Sticky sessions

Stickiness makes the ALB send a user back to the same target using a cookie, `AWSALB` for duration based stickiness. It is a quick fix for apps that keep login sessions in server memory, but it fights the pattern: if that server dies, those users are logged out, and a popular server stays hot. Avni moved sessions into Amazon ElastiCache so any server could answer any student.

---

## 5. Health Checks and Draining

The balancer is only as good as its health checks. Every target moves through a small set of states.

![Target life cycle in two rows. Row one: a target is registered with state initial, becomes healthy after 3 checks pass, and then serves traffic and gets new requests. Row two: if 2 checks fail it becomes unhealthy, shown in grey, the balancer skips it and sends no new requests, and finally the Auto Scaling group replaces it because the group uses health check type ELB, shown in black.](../images/aws-load-balancer-pattern/1796023900691-709703746.png)

*Health checks decide who gets traffic. The Auto Scaling group decides who gets replaced.*

ALB defaults are a check every 30 seconds, 5 passes to become healthy and 2 failures to become unhealthy. Avni tightened the interval to 10 seconds with 3 passes, so a new server joins in about 30 seconds and a broken one leaves in about 20.

The health check path matters. `/healthz` should answer 200 only when the app can really serve, for example after the JVM has warmed up, but it should not call every downstream dependency. If `/healthz` checks the database and the database blinks, every target fails at once.

When a target is removed, it enters **draining**. The ALB stops sending new requests but lets in flight ones finish, for up to the `deregistration_delay`, 300 seconds by default. Avni set it to 30 seconds because results requests finish in under one second.

---

## 6. Building It on AWS with Terraform

Here is the core of Avni's setup in Terraform. Variables for the VPC, subnets, security group, ACM certificate and launch template are declared in the same folder.

```hcl
resource "aws_lb" "web" {
  name               = "results-alb"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.public_subnet_ids
  security_groups    = [var.alb_sg_id]
}

resource "aws_lb_target_group" "app" {
  name                          = "results-app"
  port                          = 8080
  protocol                      = "HTTP"
  vpc_id                        = var.vpc_id
  deregistration_delay          = 30
  load_balancing_algorithm_type = "least_outstanding_requests"

  health_check {
    path                = "/healthz"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.web.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
```

*The ALB spans three public subnets. The target group defines the port, algorithm, health check and draining time.*

```hcl
resource "aws_autoscaling_group" "app" {
  name                      = "results-app"
  min_size                  = 3
  desired_capacity          = 3
  max_size                  = 12
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [aws_lb_target_group.app.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = var.launch_template_id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "per_target" {
  name                   = "requests-per-target"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    target_value = 1000

    predefined_metric_specification {
      predefined_metric_type = "ALBRequestCountPerTarget"
      resource_label         = "${aws_lb.web.arn_suffix}/${aws_lb_target_group.app.arn_suffix}"
    }
  }
}
```

*The Auto Scaling group registers its instances in the target group by itself and scales to keep about 1,000 requests per target.*

The full file also has a port 80 listener whose default action redirects to HTTPS with a 301. Setting `health_check_type = "ELB"` is the important line: without it, the Auto Scaling group only replaces instances that fail EC2 status checks, so a server whose app has crashed but whose VM is fine would sit there unhealthy forever.

#### Checking target health

```bash
aws elbv2 describe-target-health --target-group-arn "$TG_ARN" --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State,TargetHealth.Reason]' --output table
```

During a rolling deploy on Avni's setup the output looked like this; your IDs will differ.

```plaintext
--------------------------------------------------------------------------
|                          DescribeTargetHealth                          |
+-----------------------+------------+-----------------------------------+
|  i-0a3f9c1e7b2d4c801  |  healthy   |  None                             |
|  i-07d2be55c9a1f6e03  |  healthy   |  None                             |
|  i-0c81e4f2a9d3b7a15  |  initial   |  Elb.RegistrationInProgress       |
|  i-0e5b7d93c4f1a2d68  |  draining  |  Target.DeregistrationInProgress  |
+-----------------------+------------+-----------------------------------+
```

If a target shows `unhealthy` with reason `Target.ResponseCodeMismatch`, the health check path returned something other than 200. With `Target.Timeout`, look at security groups first: the ALB often cannot reach port 8080 at all.

---

## 7. Avni's Results Day, Replayed Properly

Three weeks later, results went live again. This time Avni had a checklist.

1. **Warm the pool:** a scheduled action raised the Auto Scaling group to 8 instances at 9:30 AM, because target tracking reacts in minutes, not seconds.
2. **Watch the dashboard:** CloudWatch showed `RequestCount`, `TargetResponseTime`, `HTTPCode_Target_5XX_Count` and `HealthyHostCount`.
3. **Ride the spike:** traffic peaked at about 5,200 requests per second, more than the bad Sunday, and target tracking added 3 more instances.
4. **Lose a server safely:** one instance ran out of memory at 10:07. Two failed checks later it got no traffic, and the group replaced it within 4 minutes.
5. **Scale back down:** by noon the group was back to 3 instances, so the bill rose only for those two hours.

> 💡 **What changed**
> 
> The code was the same Java app. What changed was that no single machine mattered any more. A server could crash in the middle of the busiest minute of the week, and students simply got their answers from another one. The pattern turns server failures from incidents into routine events.

> **Note**
> 
> ALBs scale on their own, but a jump from almost zero to thousands of requests per second in seconds can outrun that scaling. For known spikes like results day or a sale, warm your target pool in advance, and for very large planned jumps reserve load balancer capacity ahead of time with LCU reservation.

---

## 8. Common Myths

**✅ Pros**

- Reality: a balancer in front of one server still fails when that server fails; you need at least two, in different zones.
- Reality: the ALB itself is managed and spread over zones; the weak spot is usually your health check or app.
- Reality: sticky sessions hide state problems; moving sessions to a shared store fixes them.
- Reality: an ALB adds only a few milliseconds, far less than an overloaded server does.

**❌ Cons**

- Myth: adding a load balancer automatically makes the app highly available.
- Myth: the load balancer is the new single point of failure.
- Myth: sticky sessions are the right way to keep users logged in.
- Myth: a load balancer makes every request noticeably slower.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All targets in one Availability Zone | One zone outage takes the whole site down | Spread instances over at least two zones, ideally three |
| Health check calls the database | A database blip marks every target unhealthy at once | Keep /healthz about the app itself |
| ASG health check type left as EC2 | Instances with a crashed app are never replaced | Set health_check_type to ELB with a grace period |
| App servers open to the internet | Attackers skip the balancer and hit servers directly | Allow app ports only from the ALB security group |
| Sessions kept in server memory | Users get logged out when a server is replaced | Store sessions in ElastiCache or DynamoDB |
| Default 300 second draining for short requests | Deploys and scale in take far longer than needed | Set deregistration_delay to fit real request times |

---

## 10. Interview Questions on This Topic

Load balancing appears in nearly every AWS, system design and SRE interview.

| Question | What a strong answer includes |
|---|---|
| ALB or NLB, and why? | Layer 7 routing versus layer 4 speed, static IPs, protocols, source IP |
| How does a load balancer know a server is down? | Health check path, interval, thresholds, states, and how ASG replaces it |
| What is connection draining? | Deregistration delay lets in flight requests finish before removal |
| Why avoid sticky sessions? | Uneven load, lost sessions on failure; use a shared session store |
| Load balancer versus API gateway? | LB spreads load across copies of one service; gateway routes across services with auth and quotas |

#### A weak answer and a strong one

> A load balancer distributes traffic between servers so that the load is balanced.

> It gives clients one name in front of a pool of identical servers and only sends traffic to targets that pass health checks. On AWS I used an ALB across three zones with a target group checking /healthz every 10 seconds and an Auto Scaling group with ELB health checks, so a crashed app got replaced automatically. We moved sessions to ElastiCache instead of using stickiness, and scaled on requests per target.

The strong answer covers the pool, the health checks, zones and what happens on failure, and it uses real AWS settings instead of a definition.

---

## 11. Try This Today

Build a tiny load balanced site in about 40 minutes. New accounts can usually cover it with AWS Free Tier credits or hours, but delete everything when you finish.

- **Launch two instances:** in two different Availability Zones with a user data script that installs nginx and writes the instance ID into `index.html`.
- **Create a target group:** on port 80 with health check path `/`, and register both instances.
- **Create an ALB:** in two public subnets with a port 80 listener forwarding to the target group.
- **Refresh the ALB DNS name:** with `curl` several times and watch the instance ID change.
- **Break one server:** with `sudo systemctl stop nginx`, then run `describe-target-health` and watch it turn unhealthy while the site stays up.
- **Clean up:** delete the ALB, target group and both instances.

---

## 12. Key Takeaways

- The load balancer pattern puts one stable name in front of a pool of identical servers.
- Health checks decide which targets get traffic, and an ASG with ELB health checks replaces broken ones.
- Use an ALB for HTTP and HTTPS, an NLB for layer 4, static IPs or extreme throughput.
- Spread targets over several zones, keep app servers private, and keep sessions out of server memory.
- Warm the pool before known spikes, and tune draining to your real request times.
- Next up is **Caching Pattern**, which shows how to answer repeated requests from fast memory so the servers behind the balancer do far less work.
