# Load Balancer (ALB, NLB, GWLB)

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-load-balancer-alb-nlb-gwlb

Aarav was the only platform engineer at a logistics startup in Pune. The company tracked about 9,000 trucks. Each truck had a small GPS box that opened an MQTT connection over TCP port 8883 and sent its location every 10 seconds. The customer portal and the mobile API sat behind an Application Load Balancer, but the trackers could not use it, so they connected straight to one EC2 instance whose Elastic IP address was burned into the tracker firmware.

At 6:40 PM on Diwali eve, that instance failed its status checks and stopped responding. For 52 minutes no truck reported a location. About 2,800 deliveries showed *location unknown* in the portal, and the support team took more than 600 angry calls. In the same week, a large cement company that wanted to sign a ₹1.2 crore yearly contract sent its security checklist. Item 14 asked for every inbound internet request to pass through a firewall appliance first. Aarav realised that one kind of load balancer was not going to solve all of this.

![Map of this topic. At the top is a black header node, ALB, NLB and GWLB, pointing to six parts. Three layers, three jobs, layer 7, layer 4 and layer 3. GWLB for firewalls, GENEVE on port 6081. ALB hands on, host and path rules. Picking the right one, a side by side table. NLB hands on, TCP and static IPs. And interview questions, what they really ask.](../images/aws-load-balancer-alb-nlb-gwlb/1796033220877-27841094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What These Three Load Balancers Actually Are

> 💡 **In one line**
> 
> AWS Elastic Load Balancing offers three current load balancer types: the Application Load Balancer reads HTTP requests at layer 7, the Network Load Balancer moves TCP, UDP and TLS connections at layer 4, and the Gateway Load Balancer sends every IP packet through security appliances at layer 3.

All three are managed by AWS, run across the Availability Zones you choose, and send traffic to **target groups**. What changes is how much of each request they look at. An ALB opens the HTTP request and reads the host name, path and headers. An NLB never looks inside; it sees source and destination IP and port and forwards the connection. A GWLB does not even care about ports. It takes whole IP packets and hands them to a fleet of firewalls or inspection boxes.

The older Classic Load Balancer still exists for old accounts, but new work uses one of these three. The previous topic covered how load balancing works in general. This one is about choosing between them and building each one.

---

## 2. How Each One Sees Traffic

![One black node, incoming traffic from browsers, trackers and the internet, splits into three yellow nodes. ALB, layer 7, reads host, path and headers, and sends to target groups portal-tg and api-tg. NLB, layer 4, reads IP and port only, and sends to TCP 8883 targets, the MQTT brokers. GWLB, layer 3, sees every IP packet, and sends to firewall appliances using GENEVE on port 6081.](../images/aws-load-balancer-alb-nlb-gwlb/1796033227409-827820987.png)

*The same internet traffic, seen at three different depths.*

|  | ALB | NLB | GWLB |
|---|---|---|---|
| OSI layer | 7 (application) | 4 (transport) | 3 (network) |
| Listener protocols | HTTP, HTTPS | TCP, UDP, TCP_UDP, TLS | All IP traffic, no port or protocol set |
| Routing decision | Host, path, headers, method, query string, source IP | Protocol and port of the listener | Flow hash of the packet |
| Target types | Instance, IP, Lambda | Instance, IP, ALB | Instance, IP |
| Typical job | Websites, REST and gRPC APIs | IoT, games, databases, fixed IP needs | Firewalls, IDS and IPS appliances |

---

## 3. ALB Hands On: Host and Path Routing

Aarav's portal and API used one ALB with an HTTPS listener and two rules. Rules are checked in priority order, lowest number first, and the default rule catches whatever is left.

```bash
aws elbv2 create-load-balancer --name portal-alb --type application \
  --scheme internet-facing \
  --subnets subnet-0a1b2c3d4e5f60718 subnet-0b2c3d4e5f6071829 \
  --security-groups sg-0d4e5f60718293a4b

aws elbv2 create-rule --listener-arn "$LISTENER_ARN" --priority 10 \
  --conditions Field=host-header,Values=api.example.in \
  --actions Type=forward,TargetGroupArn="$API_TG_ARN"

aws elbv2 create-rule --listener-arn "$LISTENER_ARN" --priority 20 \
  --conditions Field=path-pattern,Values='/reports/*' \
  --actions Type=forward,TargetGroupArn="$REPORTS_TG_ARN"
```

*Create the ALB in two public subnets, then add a host rule for the API and a path rule for the reports service.*

```bash
aws elbv2 describe-rules --listener-arn "$LISTENER_ARN" \
  --query 'Rules[].[Priority,Conditions[0].Field,Conditions[0].Values[0]]' \
  --output table
```

*List the rules in a compact table.*

On a real account the output looks like this; your names will differ.

```plaintext
-------------------------------------------------
|                 DescribeRules                 |
+----------+----------------+-------------------+
|  10      |  host-header   |  api.example.in   |
|  20      |  path-pattern  |  /reports/*       |
|  default |  None          |  None             |
+----------+----------------+-------------------+
```

- **TLS ends at the ALB:** an ACM certificate sits on the HTTPS listener on port 443, so targets can listen on plain HTTP inside the VPC.
- **Client IP:** targets see the ALB's private IP as the source. The real client address arrives in the `X-Forwarded-For` header.
- **Idle timeout:** 60 seconds by default. Long report downloads or WebSockets that stay silent longer need a higher value.

---

## 4. NLB Hands On: Raw TCP and Static IPs

The trackers spoke MQTT over TLS on port 8883 and had one IP address in their firmware. An NLB handles both problems. It forwards the TCP connection untouched, and with `--subnet-mappings` each Availability Zone gets an Elastic IP that never changes.

```bash
aws elbv2 create-load-balancer --name tracker-nlb --type network \
  --scheme internet-facing \
  --subnet-mappings SubnetId=subnet-0a1b2c3d4e5f60718,AllocationId=eipalloc-0f1e2d3c4b5a69788 \
                    SubnetId=subnet-0b2c3d4e5f6071829,AllocationId=eipalloc-0a9b8c7d6e5f43210 \
  --security-groups sg-0e5f60718293a4b5c

aws elbv2 create-target-group --name mqtt-tg --protocol TCP --port 8883 \
  --vpc-id vpc-0c1d2e3f4a5b6c7d8 --target-type instance \
  --health-check-protocol TCP

aws elbv2 create-listener --load-balancer-arn "$NLB_ARN" \
  --protocol TCP --port 8883 \
  --default-actions Type=forward,TargetGroupArn="$MQTT_TG_ARN"
```

*An internet facing NLB with one Elastic IP per AZ, a TCP target group on 8883 and a TCP listener.*

```bash
aws elbv2 describe-load-balancers --names tracker-nlb \
  --query 'LoadBalancers[0].AvailabilityZones[].[ZoneName,LoadBalancerAddresses[0].IpAddress]' \
  --output text
```

*Confirm which fixed IP each zone got.*

Run in ap-south-1, the output looks like this; your addresses will differ.

```plaintext
ap-south-1a	13.200.41.17
ap-south-1b	3.110.88.204
```

Two details matter here. Security groups on an NLB must be attached when you create it; an NLB created without them can never get them later. And cross zone load balancing is **off** by default on an NLB, so each zone's node only sends to targets in its own zone. If one zone has fewer healthy targets, those targets work harder. You can turn it on, but traffic that crosses zones is charged.

```bash
aws elbv2 modify-load-balancer-attributes --load-balancer-arn "$NLB_ARN" \
  --attributes Key=load_balancing.cross_zone.enabled,Value=true
```

The same NLB as Terraform, which is how Aarav kept it in Git:

```hcl
resource "aws_lb" "tracker" {
  name               = "tracker-nlb"
  load_balancer_type = "network"
  internal           = false
  security_groups    = [var.nlb_sg_id]

  subnet_mapping {
    subnet_id     = var.subnet_a
    allocation_id = var.eip_a
  }

  subnet_mapping {
    subnet_id     = var.subnet_b
    allocation_id = var.eip_b
  }
}

resource "aws_lb_target_group" "mqtt" {
  name        = "mqtt-tg"
  port        = 8883
  protocol    = "TCP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    protocol = "TCP"
  }
}

resource "aws_lb_listener" "mqtt" {
  load_balancer_arn = aws_lb.tracker.arn
  port              = 8883
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mqtt.arn
  }
}
```

*One subnet_mapping block per zone pins an Elastic IP to that zone's NLB node.*

---

## 5. GWLB Hands On: Firewalls in the Path

The cement company's checklist needed inspection, not routing. A Gateway Load Balancer sits in a separate security VPC in front of a group of firewall appliances. In the app VPC you create a **Gateway Load Balancer endpoint**, and route tables send traffic to that endpoint. The GWLB wraps each packet in GENEVE on port 6081, picks an appliance, and the appliance sends it back to be delivered or drops it.

![Path of one inspected request in three rows. Row one: an internet request to the customer portal reaches the internet gateway, whose edge route table sends it to the GWLB endpoint, a vpce in the app VPC, shown in yellow. Row two: the Gateway Load Balancer wraps the packet in GENEVE, shown in yellow, and passes it to a firewall appliance that allows or drops it. Row three: allowed traffic goes back through the same endpoint, using the same path both ways, and reaches the ALB and portal, shown in black, so only clean traffic arrives.](../images/aws-load-balancer-alb-nlb-gwlb/1796033240091-873717074.png)

*Routing, not DNS, pulls traffic through the firewalls. The return path must use the same endpoint.*

```bash
aws elbv2 create-load-balancer --name inspect-gwlb --type gateway \
  --subnets subnet-0f1e2d3c4b5a69788 subnet-0e2d3c4b5a6978877

aws elbv2 create-target-group --name fw-tg --protocol GENEVE --port 6081 \
  --vpc-id vpc-0a9b8c7d6e5f43210 --target-type instance \
  --health-check-protocol HTTP --health-check-port 80 --health-check-path /health

aws elbv2 create-listener --load-balancer-arn "$GWLB_ARN" \
  --default-actions Type=forward,TargetGroupArn="$FW_TG_ARN"

aws ec2 create-vpc-endpoint-service-configuration \
  --gateway-load-balancer-arns "$GWLB_ARN" --no-acceptance-required

aws ec2 create-vpc-endpoint --vpc-endpoint-type GatewayLoadBalancer \
  --service-name "$GWLB_SERVICE_NAME" \
  --vpc-id vpc-0c1d2e3f4a5b6c7d8 --subnet-ids subnet-0c3d4e5f60718293a
```

*Notice the listener has no protocol or port. A GWLB listener takes everything.*

The last step is routing. The internet gateway's edge route table sends traffic for the public subnet to the endpoint, and the public subnet's route table sends `0.0.0.0/0` back through the same endpoint.

```bash
aws ec2 create-route --route-table-id rtb-0b1c2d3e4f5a6b7c8 \
  --destination-cidr-block 0.0.0.0/0 --vpc-endpoint-id vpce-0d1e2f3a4b5c6d7e8
```

> **Note**
> 
> The GWLB keeps a flow sticky to one appliance, using a 5 tuple hash by default (source IP, destination IP, source port, destination port, protocol). That way each firewall sees both directions of a connection, which stateful inspection needs.

---

## 6. Picking the Right One

| Need | Pick | Why |
|---|---|---|
| Route /api and /reports to different services | ALB | Only layer 7 can read paths and host names |
| Partner firewall needs a fixed IP to allow list | NLB with Elastic IPs | One static IP per AZ; ALB IPs change as it scales |
| IoT, MQTT, game servers, raw TCP or UDP | NLB | ALB listeners accept only HTTP and HTTPS |
| Backend must see the real client IP in packets | NLB | Client IP is preserved; behind an ALB use X-Forwarded-For |
| Login with Cognito or OIDC before the app | ALB | Authentication is a built in listener rule action |
| Every packet must pass a firewall appliance | GWLB | Transparent inline inspection with GENEVE |
| Fixed IPs and path routing together | NLB in front of an ALB | An NLB can use an ALB as its target |

Pricing works the same way for all three: an hourly charge plus capacity units, called LCUs on an ALB, NLCUs on an NLB and GLCUs on a GWLB. Check the current rates for your region before you plan a budget.

---

## 7. Aarav's Fix, Done Properly

Three weeks after Diwali, the setup looked like this, and nothing had to change in the tracker firmware.

1. **Free the firmware IP:** the old broker's address was already an Elastic IP, so Aarav disassociated it from the instance.
2. **Build the NLB:** created `tracker-nlb` with that Elastic IP mapped to ap-south-1a and a new one in ap-south-1b.
3. **Run three brokers:** an Auto Scaling group of three MQTT brokers across two zones, registered in `mqtt-tg` with TCP health checks.
4. **Turn on cross zone:** so an uneven zone never overloads one broker.
5. **Add inspection:** a GWLB with two firewall appliances in a security VPC, and a GWLB endpoint in front of the portal ALB.
6. **Test failure:** stopped one broker during the day; trackers reconnected within 20 seconds and the portal showed no gaps.

> 💡 **What changed**
> 
> The trackers kept talking to the same IP address. Behind it, one fragile server became a load balanced group across two zones, the portal kept its path rules on the ALB, and the cement company's auditor got a diagram showing every inbound packet passing a firewall. The contract was signed in January.

---

## 8. Common Myths

**✅ Pros**

- Reality: the three types solve different problems, and big setups often use two or three of them together.
- Reality: an NLB adds very little latency and scales to millions of requests per second without warming up.
- Reality: an NLB supports security groups, as long as you attach them at creation time.
- Reality: a GWLB does not inspect anything itself; the appliances behind it do the security work.

**❌ Cons**

- Myth: the ALB is the newest, so it replaces the other two.
- Myth: an NLB is slower because it is so simple.
- Myth: an NLB cannot use security groups, so you must rely on target rules only.
- Myth: a GWLB is a firewall you can switch on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting TCP devices behind an ALB | ALB listeners only accept HTTP and HTTPS, so the devices never connect | Use an NLB with a TCP or TLS listener |
| Giving a partner the ALB's current IPs | Those IPs change as the ALB scales, and the partner blocks you | Use an NLB with Elastic IPs, or an NLB in front of the ALB |
| Creating an NLB without security groups | You cannot add them later and must rebuild it | Attach a security group in the create command |
| Logging the source IP behind an ALB | Every request seems to come from 10.0.x.x | Log the X-Forwarded-For header |
| Routing only one direction through a GWLB endpoint | Return traffic skips the firewall and connections break | Send both directions through the same endpoint |
| Uneven targets with NLB cross zone off | Targets in the smaller zone get overloaded | Keep zones balanced or turn on cross zone |

---

## 10. Interview Questions on This Topic

This comparison is a favourite in AWS and DevOps interviews, often as a scenario question.

| Question | What a strong answer includes |
|---|---|
| ALB vs NLB, when do you use which? | Layer 7 routing vs layer 4 forwarding, protocols, static IPs, client IP |
| A partner needs a fixed IP for your HTTPS API. What do you build? | NLB with Elastic IPs, or NLB with an ALB target to keep path rules |
| What is a GWLB and how does traffic reach it? | Inline appliances, GENEVE on 6081, GWLB endpoints and route tables |
| How does the backend learn the client IP? | X-Forwarded-For on ALB; NLB preserves it or uses proxy protocol v2 |
| Why is cross zone load balancing important on an NLB? | Off by default, uneven zones overload targets, inter AZ cost |

#### A weak answer and a strong one

> ALB is for HTTP and NLB is for TCP. GWLB is also a load balancer.

> An ALB works at layer 7, so it reads host names and paths and can authenticate users; I use it for web apps and APIs. An NLB works at layer 4 for TCP, UDP and TLS, gives one static IP per zone and preserves the client IP, so I use it for IoT devices and partners who allow list IPs. A GWLB works at layer 3 and sends every packet through firewall appliances over GENEVE, using endpoints and route tables. In my last setup, GPS trackers went through an NLB with Elastic IPs, and the portal sat behind a GWLB endpoint and an ALB.

The strong answer gives the layer, the real reason to choose each, and a real design. Interviewers often follow up with the fixed IP plus path routing case, so be ready to mention an NLB with an ALB target.

---

## 11. Try This Today

Build both an ALB and an NLB in about 40 minutes. Running them for an hour costs only a few rupees, and new AWS accounts get free tier credits that cover it.

- **Launch:** two small Amazon Linux instances in different zones, each running nginx on port 80 with a page that prints its hostname.
- **ALB:** create an ALB with an HTTP listener and one target group. Open its DNS name and refresh; the hostname should alternate.
- **NLB:** create an NLB with a TCP listener on port 80 and a TCP target group. Run `dig +short` on its DNS name and note one IP per zone.
- **Compare:** check the nginx access log on a target. The NLB request shows your real IP; the ALB request shows a private 10.x address.
- **Clean up:** delete both load balancers, the target groups and the instances.

---

## 12. Key Takeaways

- ALB is layer 7 for HTTP and HTTPS, with host, path and header rules, and Lambda as a possible target.
- NLB is layer 4 for TCP, UDP and TLS, with one static IP per zone, optional Elastic IPs and the client IP preserved.
- GWLB is layer 3 and sends every packet through appliances using GENEVE on port 6081, reached through GWLB endpoints in route tables.
- Attach NLB security groups at creation, and remember cross zone is off by default on an NLB.
- Fixed IPs plus path routing means an NLB with an ALB as its target.
- Next up is **Placement Groups**, which shows how to control where EC2 instances land on AWS hardware for lower latency or safer spreading.
