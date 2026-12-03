# Global Accelerator

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-global-accelerator

Saanvi was the only platform engineer at a logistics software company in Pune. The product was a shipment tracking API used by 60 enterprise shippers across India and Southeast Asia. Many of those shippers ran warehouses with strict outbound firewalls, so their IT teams had allowlisted the IP addresses of Saanvi's Application Load Balancer in Mumbai. Nobody had told them that ALB IP addresses are not fixed.

One Tuesday the ALB scaled up and picked up new addresses. Within minutes, scanners in 11 warehouses could not reach the API. Parcels piled up at dock doors, and over 40 minutes about 3,800 tracking updates failed before the old addresses were back in rotation. The same month, clients in Jakarta and Ho Chi Minh City complained that the API felt slow and jumpy, with p95 latency swinging between 140 ms and 420 ms. Saanvi needed two things: IP addresses that never change, and a faster, steadier path for distant users. AWS Global Accelerator gives both.

![Map of this topic. In the centre is Global Accelerator. Around it are six parts: static anycast IPs, two addresses that never change. The request path, edge first, then backbone. Building blocks, listener and endpoint group. CLI and Terraform, build one end to end. Failover and dials, Saanvi's region drill. And interview questions, what they really ask.](../images/aws-global-accelerator/1796033842537-175364814.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Global Accelerator Actually Is

> 💡 **In one line**
> 
> AWS Global Accelerator is a networking service that gives your application two static anycast IP addresses, pulls user traffic onto the AWS global network at the nearest edge location, and sends it to the closest healthy endpoint in one or more Regions.

Three ideas sit inside that sentence. First, **static IPs**: you get two IPv4 addresses (four if you choose dual stack) that stay with the accelerator for its whole life. Second, **anycast**: the same addresses are announced from many AWS edge locations at once, so each user reaches whichever one is closest on the network. Third, **health aware routing**: the accelerator keeps checking your endpoints and moves traffic away from unhealthy ones.

Global Accelerator does not cache anything. It is a layer 4 service that carries TCP and UDP connections. That makes it useful for APIs, gaming, voice and IoT traffic, where every request is unique and a CDN cache would not help.

---

## 2. Why Static Anycast IPs Matter

Most AWS front doors give you a DNS name, not an IP. An ALB's IP addresses change as it scales. CloudFront serves from a large, changing pool of addresses. That is fine for browsers, which resolve DNS every time. It breaks the moment a customer hard codes an IP in a firewall rule, a partner's allowlist or an embedded device.

DNS based failover has a second problem. Route 53 can switch a record to a backup Region, but clients and resolvers cache answers for the TTL, and some ignore the TTL entirely. Users can keep hitting a dead Region for minutes. With Global Accelerator, the IP the client uses never changes. The switch happens inside AWS, so the client does not need to look anything up again.

| Problem | Without Global Accelerator | With Global Accelerator |
|---|---|---|
| Customer firewall allowlists | ALB IPs change and rules break | Two fixed IPs to allowlist once |
| Regional failover | Waits on DNS TTL and client caching | IP stays the same, routing changes inside AWS |
| Distant users | Long public internet path with jitter | Short hop to an edge, then AWS backbone |
| Non HTTP traffic | CloudFront does not fit UDP or raw TCP | Any TCP or UDP port range |

---

## 3. How a Request Travels

Here is the path a request from a client in Jakarta takes once Saanvi's accelerator is live.

![Request path in two rows. First row: a client in Jakarta connects to the static IP 75.2.41.17. The connection lands at the nearest AWS edge, because the same IP is announced everywhere, highlighted in yellow. From there it rides the AWS backbone, a private network, also yellow. Second row: the traffic reaches the healthy endpoint group in ap-southeast-1, then the ALB and app, shown in black, and the reply comes back.](../images/aws-global-accelerator/1796033843691-122777701.png)

*The public internet is used only for the short first hop. The long part of the journey stays on the AWS network.*

On the public internet, a packet from Jakarta to Mumbai might cross several carriers, each with its own congestion. With an accelerator, the packet enters AWS at the nearest edge, often in the same city or country, and the rest of the trip runs on AWS fibre. The edge also terminates the TCP connection close to the user, which shortens the handshake.

> **Note**
> 
> Global Accelerator does not make your app faster. It makes the network path shorter and steadier. A slow database query is still slow.

---

## 4. The Building Blocks, Created with the CLI

Every accelerator is built from four pieces, nested inside each other.

- **Accelerator:** owns the static IPs and a DNS name like `a5d53ff5ee6bca4ce.awsglobalaccelerator.com`. It comes in two types: *standard*, which routes to the best healthy endpoint, and *custom routing*, which maps users to a specific EC2 instance and port, often used for game sessions.
- **Listener:** a protocol (TCP or UDP) plus port ranges, such as TCP 443. It also sets client affinity: `NONE` spreads connections freely, `SOURCE_IP` keeps one client on the same endpoint.
- **Endpoint group:** one per Region. It holds a *traffic dial* from 0 to 100 that controls how much traffic that Region accepts, plus health check settings.
- **Endpoint:** an ALB, NLB, EC2 instance or Elastic IP, each with a weight from 0 to 255.

Global Accelerator is a global service, and its API lives in the US West (Oregon) Region. Every CLI call needs `--region us-west-2`, even when your app runs in Mumbai.

```bash
aws globalaccelerator create-accelerator \
  --name tracking-api \
  --ip-address-type IPV4 \
  --region us-west-2
```

*Create the accelerator. AWS assigns two static IPv4 addresses from its pool.*

```plaintext
{
    "Accelerator": {
        "AcceleratorArn": "arn:aws:globalaccelerator::123456789012:accelerator/6f2b1c3e-8a4d-4f0e-9b7a-2c5d8e1f4a90",
        "Name": "tracking-api",
        "IpAddressType": "IPV4",
        "Enabled": true,
        "IpSets": [
            {
                "IpFamily": "IPv4",
                "IpAddresses": [
                    "75.2.41.17",
                    "99.83.140.66"
                ]
            }
        ],
        "DnsName": "a5d53ff5ee6bca4ce.awsglobalaccelerator.com",
        "Status": "IN_PROGRESS",
        "CreatedTime": "2026-11-30T10:12:41+05:30",
        "LastModifiedTime": "2026-11-30T10:12:41+05:30"
    }
}
```

The output above is what AWS CLI v2 prints; your ARN, IPs and DNS name will differ. Status moves to `DEPLOYED` after a few minutes. Next come the listener and one endpoint group per Region.

```bash
aws globalaccelerator create-listener \
  --accelerator-arn "$ACC_ARN" \
  --protocol TCP \
  --port-ranges FromPort=443,ToPort=443 \
  --client-affinity NONE \
  --region us-west-2

aws globalaccelerator create-endpoint-group \
  --listener-arn "$LISTENER_ARN" \
  --endpoint-group-region ap-south-1 \
  --traffic-dial-percentage 100 \
  --endpoint-configurations "EndpointId=$MUMBAI_ALB_ARN,Weight=128,ClientIPPreservationEnabled=true" \
  --region us-west-2
```

*Repeat the endpoint group command for ap-southeast-1 with the Singapore ALB ARN.*

`ClientIPPreservationEnabled=true` lets the ALB and your app see the real client IP instead of an AWS address, which matters for logs, rate limits and fraud checks.

---

## 5. The Same Setup in Terraform

Saanvi did not want a console built accelerator nobody could reproduce, so the whole thing went into Terraform. Note the provider Region.

```hcl
provider "aws" {
  region = "us-west-2"
}

resource "aws_globalaccelerator_accelerator" "tracking" {
  name            = "tracking-api"
  ip_address_type = "IPV4"
  enabled         = true
}

resource "aws_globalaccelerator_listener" "https" {
  accelerator_arn = aws_globalaccelerator_accelerator.tracking.arn
  protocol        = "TCP"
  client_affinity = "NONE"

  port_range {
    from_port = 443
    to_port   = 443
  }
}

resource "aws_globalaccelerator_endpoint_group" "mumbai" {
  listener_arn            = aws_globalaccelerator_listener.https.arn
  endpoint_group_region   = "ap-south-1"
  traffic_dial_percentage = 100

  endpoint_configuration {
    endpoint_id                    = var.mumbai_alb_arn
    weight                         = 128
    client_ip_preservation_enabled = true
  }
}

output "static_ips" {
  value = aws_globalaccelerator_accelerator.tracking.ip_sets[0].ip_addresses
}
```

*A second endpoint group resource for ap-southeast-1 looks the same with the Singapore ALB ARN. Variables are declared in variables.tf.*

The `static_ips` output is what Saanvi emailed to all 60 customers.

---

## 6. Failover, Traffic Dials and Saanvi's Drill

Health checks decide where traffic goes. For ALB and NLB endpoints, Global Accelerator uses the load balancer's own target health. For EC2 and Elastic IP endpoints, it uses the health check settings on the endpoint group: protocol, port, path, an interval of 10 or 30 seconds, and a threshold count. When every endpoint in a group is unhealthy, traffic moves to the next closest healthy group.

![Accelerator hierarchy during a failure. At the top, in black, is the accelerator with two static anycast IPs. Below it is the listener on TCP 443 with affinity NONE. The listener feeds two endpoint groups: Mumbai in ap-south-1 with dial 100, and Singapore in ap-southeast-1 with dial 100. Under Mumbai, shown in grey, the Mumbai ALB is unhealthy and gets no traffic. Under Singapore, shown in yellow, the Singapore ALB is healthy and takes all traffic.](../images/aws-global-accelerator/1796033844516-606785018.png)

*Clients keep using the same two IPs. Only the routing inside AWS changes.*

The **traffic dial** is the other lever. Setting Mumbai's dial to 0 drains that Region on purpose, and the traffic flows to the next closest healthy group. Saanvi used it before every risky release. On a quiet Saturday at 7 AM, Saanvi ran a full drill:

1. **Baseline:** check both groups are healthy with `describe-endpoint-group`.
2. **Drain Mumbai:** run `update-endpoint-group` with `--traffic-dial-percentage 0` on the Mumbai group.
3. **Watch:** request counts on the Singapore ALB in CloudWatch rise as Mumbai's fall.
4. **Break it for real:** stop the Mumbai targets and confirm the group reports `UNHEALTHY`.
5. **Measure:** a warehouse scanner test script records zero failed calls, only slower responses.
6. **Restore:** start the targets, set the dial back to 100 and wait for `HEALTHY`.

```bash
aws globalaccelerator describe-endpoint-group \
  --endpoint-group-arn "$MUMBAI_GROUP_ARN" \
  --region us-west-2 \
  --query 'EndpointGroup.[EndpointGroupRegion,TrafficDialPercentage,EndpointDescriptions[0].HealthState]' \
  --output text
```

*A quick health and dial check for one endpoint group.*

```plaintext
ap-south-1	0.0	UNHEALTHY
```

This is the output during step 4 of the drill, with the dial at 0 and the targets stopped. After step 6 the same command prints `ap-south-1 100.0 HEALTHY`.

> 💡 **What changed**
> 
> Saanvi's servers, code and database stayed the same. What changed was the front door. Customers now allowlist two IPs that never move, and a whole Region can fail or be drained without a single DNS change on their side.

The payoff showed up in the numbers. Jakarta p95 latency settled at about 95 ms, the swings to 400 ms stopped, and no warehouse has lost connectivity since. The cost was a fixed fee of about 0.025 USD per accelerator hour, roughly 18 USD a month, plus a per GB data transfer premium that depends on where users and Regions are.

---

## 7. Global Accelerator, CloudFront and Route 53 Compared

|  | Global Accelerator | CloudFront | Route 53 routing |
|---|---|---|---|
| Layer | Layer 4, TCP and UDP | Layer 7, HTTP and HTTPS | DNS answers only |
| Caching | None | Yes, at edge locations | None |
| Static IPs | Yes, two anycast IPs | No, changing pool | Not applicable |
| Failover speed | Seconds, no DNS change | Origin failover per request | Depends on TTL and caching |
| Best fit | APIs, gaming, VoIP, IoT, allowlists | Websites, images, video, static files | Simple Regional routing |
| Cost model | Hourly fee plus data premium | Requests plus data out | Hosted zone plus queries |

They are not rivals. Many teams put CloudFront in front of the website and Global Accelerator in front of the API.

---

## 8. Common Myths

**✅ Pros**

- Reality: it caches nothing; it shortens and steadies the network path.
- Reality: the API lives in us-west-2, but endpoints can be in any supported Region.
- Reality: one Region works fine; you still get static IPs and a better path.
- Reality: failover needs healthy endpoints in another group; it cannot invent capacity.

**❌ Cons**

- Myth: Global Accelerator is just another CDN.
- Myth: your app must run in Oregon to use it.
- Myth: it is only worth it for multi Region apps.
- Myth: turning it on makes your app highly available by itself.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out --region us-west-2 | CLI calls fail with an endpoint error | Pin the provider or CLI Region to us-west-2 |
| Deleting the accelerator to rebuild it | The static IPs are lost for good | Update in place; disable instead of delete |
| Skipping client IP preservation | Logs and rate limits see AWS addresses | Enable it for ALB and EC2 endpoints |
| Trusting the endpoint group health check for an ALB | Settings seem ignored | Fix the ALB target group health check |
| Using it for a static website | You pay for a path a CDN would cache | Use CloudFront for cacheable content |

---

## 10. Interview Questions on This Topic

This comes up in AWS networking and system design rounds, usually right after CloudFront.

| Question | What a strong answer includes |
|---|---|
| What does Global Accelerator do? | Static anycast IPs, edge entry onto the AWS backbone, health based routing to Regional endpoints |
| How is it different from CloudFront? | Layer 4 versus layer 7, no caching, TCP and UDP, fixed IPs |
| Why not just use Route 53 failover? | DNS TTL and client caching delay failover; GA keeps the same IP |
| What is a traffic dial? | Per Region percentage from 0 to 100, used to drain or shift traffic |
| Which endpoints are supported? | ALB, NLB, EC2 instances and Elastic IPs, with weights |

#### A weak answer and a strong one

> Global Accelerator makes your application faster by using AWS servers around the world.

> Global Accelerator gives an app two static anycast IPs. Users enter AWS at the nearest edge location and ride the backbone to the closest healthy endpoint group. Failover happens inside AWS, so clients never re resolve DNS. I used it when enterprise customers needed fixed IPs for firewall allowlists, and I drain a Region with the traffic dial before risky releases.

The strong answer names the mechanism, explains why the IP stability matters and ends with a real use. It also avoids the trap of calling it a cache.

---

## 11. Try This Today

You can learn most of this without spending anything. Global Accelerator has no free tier, so the paid step is optional.

- **Free:** open the Global Accelerator speed comparison tool from the AWS documentation in your browser and compare direct internet downloads with accelerated ones from several Regions.
- **Free:** copy the Terraform above into a folder, add the variables, and run `terraform fmt` and `terraform init -backend=false` followed by `terraform validate`.
- **Free:** draw your own app's front door: which Regions would hold endpoint groups, and what the dial would be for each.
- **Optional, a few rupees:** create an accelerator in front of a free tier EC2 instance, `curl` the static IP, then disable and delete it within an hour. The hourly fee is about 0.025 USD.

---

## 12. Key Takeaways

- Global Accelerator gives an application two static anycast IPs that stay for the life of the accelerator.
- Traffic enters AWS at the nearest edge location and rides the private backbone to the closest healthy Region.
- It works at layer 4 for any TCP or UDP port and caches nothing, so it complements CloudFront.
- Failover and traffic dials change routing inside AWS without any DNS change for clients.
- The API lives in us-west-2, and deleting an accelerator gives up its IPs.
- Next up is **Caching with ElastiCache**, which shows how an in memory cache takes load off your database and cuts response times inside a Region.
