# DNS

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-dns

Aadhya was a cloud engineer at a logistics company in Gurugram that moved about 60,000 parcels a day. Half the system had moved to AWS: forty EC2 servers in the Mumbai region ran the tracking and dispatch APIs. The other half, an Oracle database with ten years of shipment history, still sat in the company's own data centre, connected to the VPC by a site to site VPN. To reach it, every EC2 server had a line in `/etc/hosts`: `192.168.40.21 oracle-db.corp.internal`.

One Tuesday at 11:20 AM the data centre team failed the database over to its standby, at `192.168.40.35`. They updated their own DNS server in two minutes and went back to work. But the forty EC2 servers never asked that DNS server anything. They kept connecting to the old address, dispatch stopped, and about 18,000 shipment updates piled up in a queue for 52 minutes while Aadhya edited host files one server at a time. The post mortem had one action item with Aadhya's name on it: make AWS and the data centre use DNS properly.

![Map of this topic. At the top is a black header node, DNS, pointing to six parts. How a lookup works, through the resolver, root, TLD and authoritative servers. Records and TTL, such as A, CNAME and MX records and caching. Reading dig, its answers, TTL and status. DNS inside a VPC, the Route 53 Resolver at the .2 address. Aadhya's hybrid fix, with no more /etc/hosts. And interview questions, what they really ask.](../images/aws-dns/1796033454591-355187396.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DNS Is

> 💡 **In one line**
> 
> DNS, the Domain Name System, is the distributed, cached directory that turns names like api.example.com into the IP addresses and other records that clients need to connect, with each answer trusted for a set time called the TTL.

You met Route 53 in the previous topic as AWS's DNS service. This topic looks at DNS itself, the protocol every service depends on, and at how DNS behaves *inside* a VPC, which is where most production surprises happen. DNS mostly uses UDP port 53, and switches to TCP port 53 for large answers and zone transfers.

Two roles matter. A **recursive resolver** does the work of finding an answer for a client and caches it. An **authoritative server** holds the real records for a domain and gives the final answer. Route 53 hosted zones are authoritative. The Route 53 Resolver inside your VPC is recursive.

---

## 2. How a Lookup Really Works

![Resolution chain in two rows. Top row: your app asks for track.example.com. The recursive resolver checks its cache first, highlighted in yellow. On a miss it asks the root servers, which refer it to the .com servers. Second row: the .com TLD servers refer it to the name servers for example.com. The authoritative server gives the answer, highlighted in yellow. The answer is cached for the TTL, shown in black.](../images/aws-dns/1796033455493-133559766.png)

*A cold lookup walks the whole chain. Almost every later lookup stops at the resolver's cache.*

1. The app asks the resolver configured on the machine for `track.example.com`.
2. The resolver checks its cache. If a fresh answer is there, it returns at once.
3. Otherwise it asks a root server, which replies with the servers for `.com`.
4. It asks a `.com` server, which replies with the name servers for `example.com`, for example Route 53's `awsdns` servers.
5. It asks that authoritative server, which returns the record and its TTL.
6. The resolver caches the answer for the TTL and hands it to the app.

---

## 3. Record Types You Will Use

| Record | What it holds | Typical DevOps use |
|---|---|---|
| A / AAAA | IPv4 / IPv6 address | Point a name at a server or load balancer |
| CNAME | Another name | Point app.example.com at a load balancer name |
| Alias (Route 53) | AWS resource target, answered as A or AAAA | Zone apex like example.com to an ALB or CloudFront |
| MX | Mail servers with priority | Company email delivery |
| TXT | Free text | Domain verification, SPF, DKIM |
| NS / SOA | Name servers and zone details | Delegating a domain or subdomain |
| PTR | Name for an IP | Reverse lookups for logs and mail |
| SRV | Host and port for a service | Service discovery, some databases |

A CNAME cannot sit at the zone apex, so `example.com` itself cannot be a CNAME. That is why Route 53 added Alias records, which the next topic, Hosted Zones, uses heavily.

---

## 4. Reading dig Output

`dig` is the tool every DevOps engineer reaches for. On Ubuntu it comes from the `bind9-dnsutils` package. The outputs below are from an EC2 instance in Mumbai; your names and IPs will differ.

```bash
dig +noall +answer track.example.com
```

*`+noall +answer` hides everything except the answer section.*

```plaintext
track.example.com.	300	IN	CNAME	track-alb-1234567890.ap-south-1.elb.amazonaws.com.
track-alb-1234567890.ap-south-1.elb.amazonaws.com. 60 IN A 13.201.45.17
track-alb-1234567890.ap-south-1.elb.amazonaws.com. 60 IN A 65.0.112.88
```

Read each line left to right: name, TTL in seconds, class, type, value. The CNAME points to the load balancer name, and the load balancer name returns two A records with a 60 second TTL so AWS can change its IPs quickly. Run the same command again a few seconds later and the TTLs count down, which proves the answer came from cache.

```plaintext
track.example.com.	287	IN	CNAME	track-alb-1234567890.ap-south-1.elb.amazonaws.com.
track-alb-1234567890.ap-south-1.elb.amazonaws.com. 47 IN A 13.201.45.17
track-alb-1234567890.ap-south-1.elb.amazonaws.com. 47 IN A 65.0.112.88
```

When a name does not resolve, look at the status in the header rather than the empty answer.

```bash
dig oracle-db.corp.internal | grep status
```

```plaintext
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 41235
```

- **NOERROR:** the query worked. An empty answer means the name exists but has no record of that type.
- **NXDOMAIN:** the name does not exist, as far as this resolver knows.
- **SERVFAIL:** the resolver could not get an answer, often a broken delegation or an unreachable upstream server.

Use `dig +trace` to walk the chain from the root yourself, and `dig @10.20.0.2 name` to ask one specific server.

---

## 5. DNS Inside a VPC

Every VPC has a built in recursive resolver, the **Route 53 Resolver**, also called AmazonProvidedDNS. It answers at the VPC CIDR base plus two, so `10.20.0.2` in a `10.20.0.0/16` VPC, and at `169.254.169.253` from any instance. It resolves public names, Route 53 private hosted zones attached to the VPC, and EC2 internal names like `ip-10-20-3-41.ap-south-1.compute.internal`.

```bash
resolvectl dns
cat /etc/resolv.conf | grep -v '^#'
```

*On Ubuntu, systemd-resolved runs a local stub at 127.0.0.53 and forwards to the VPC resolver.*

```plaintext
Global:
Link 2 (ens5): 10.20.0.2
nameserver 127.0.0.53
options edns0 trust-ad
search ap-south-1.compute.internal
```

- **enableDnsSupport:** must be true, or instances cannot use the VPC resolver at all.
- **enableDnsHostnames:** gives instances DNS hostnames and is needed for private hosted zones and interface endpoint private DNS.
- **Packet limit:** each network interface can send at most 1024 packets per second to the resolver. Chatty apps without caching can hit it and see random lookup failures.

This is why Aadhya's servers returned NXDOMAIN for `corp.internal`. The VPC resolver had never heard of the data centre's private domain, so the team had fallen back to host files.

---

## 6. Hybrid DNS With Resolver Endpoints

Route 53 Resolver can forward and receive queries across a VPN or Direct Connect link using **Resolver endpoints**, which are network interfaces in your subnets.

- **Outbound endpoint plus forwarding rule:** queries from the VPC for a domain like `corp.internal` are forwarded to the data centre DNS servers.
- **Inbound endpoint:** gives the data centre private IPs it can forward AWS names to, such as a private hosted zone.

![Hybrid lookup in two rows. Top row: an EC2 app asks for oracle-db.corp.internal. The Route 53 Resolver at 10.20.0.2 receives it and matches a forwarding rule for corp.internal, highlighted in yellow. Second row: the outbound endpoint, network interfaces in two subnets, highlighted in yellow, sends the query over the VPN or Direct Connect private path. The datacentre DNS server at 192.168.10.10 answers, shown in black.](../images/aws-dns/1796033456336-591407053.png)

*The app changes nothing. The VPC resolver quietly forwards one domain to the data centre.*

```hcl
resource "aws_route53_resolver_endpoint" "outbound" {
  name               = "to-datacentre"
  direction          = "OUTBOUND"
  security_group_ids = [var.resolver_sg_id]

  ip_address {
    subnet_id = var.private_subnet_ids[0]
  }

  ip_address {
    subnet_id = var.private_subnet_ids[1]
  }
}

resource "aws_route53_resolver_rule" "corp" {
  domain_name          = "corp.internal"
  name                 = "corp-internal"
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.outbound.id

  target_ip {
    ip = "192.168.10.10"
  }

  target_ip {
    ip = "192.168.10.11"
  }
}

resource "aws_route53_resolver_rule_association" "corp" {
  resolver_rule_id = aws_route53_resolver_rule.corp.id
  vpc_id           = var.vpc_id
}
```

*Two IPs in two subnets for availability, two target DNS servers in the data centre, and the rule attached to the VPC.*

The security group on the endpoint must allow DNS on UDP and TCP port 53 to the data centre servers. Resolver endpoints are billed per IP address per hour, so check current pricing for your Region before creating one.

---

## 7. TTL, Caching and Aadhya's Fix

TTL is a promise: for this many seconds, nobody needs to ask again. A long TTL means fewer queries and faster lookups. A short TTL means changes take effect sooner. Before a planned change, lower the TTL a day ahead, make the change, then raise it again.

With the outbound endpoint and forwarding rule live, Aadhya removed the host file entries from all forty servers through the configuration management tool. The data centre team set a 60 second TTL on `oracle-db.corp.internal`. Three weeks later they ran a planned failover drill.

```bash
dig +noall +answer oracle-db.corp.internal
```

```plaintext
oracle-db.corp.internal. 60	IN	A	192.168.40.35
```

Within about a minute every EC2 server was talking to the standby. Dispatch paused for a few seconds of connection retries, not 52 minutes, and no one touched a single server.

> 💡 **What really changed**
> 
> The servers stopped carrying their own copy of the truth. One authoritative DNS server owned the name, the VPC resolver knew where to ask, and the TTL decided how fast everyone noticed a change.

---

## 8. Common Myths

**✅ Pros**

- Reality: DNS changes are not pushed anywhere; caches expire after the old TTL.
- Reality: Route 53 Resolver in every VPC is recursive, hosted zones are authoritative.
- Reality: DNS uses TCP 53 too, so firewalls must allow both.
- Reality: a short TTL on critical internal names makes failover fast and cheap.

**❌ Cons**

- Myth: DNS propagation is a mysterious global process that takes 48 hours.
- Myth: Route 53 and the VPC resolver are the same thing.
- Myth: DNS is UDP only.
- Myth: host files are a safe shortcut for internal names.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding IPs in /etc/hosts | Failovers break servers one by one | Use DNS with a forwarding rule or private zone |
| Changing a record with a one day TTL | Some clients use the old IP for hours | Lower the TTL a day before the change |
| Allowing only UDP 53 | Large answers fail randomly | Allow UDP and TCP 53 |
| Disabling enableDnsSupport in the VPC | Nothing resolves from instances | Keep both VPC DNS attributes on |
| Reading an empty dig answer as a missing name | You chase the wrong problem | Check the status: NOERROR, NXDOMAIN or SERVFAIL |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk through a DNS lookup. | Resolver cache, root, TLD, authoritative, TTL caching |
| Recursive vs authoritative? | Resolver finds and caches answers; authoritative holds the records |
| Why does a DNS change take time? | Cached answers live until the old TTL expires |
| Where is DNS in a VPC? | Route 53 Resolver at base plus two and 169.254.169.253, VPC DNS attributes |
| How do AWS and on premises resolve each other? | Outbound endpoint with forwarding rules, inbound endpoint for the data centre |

#### A weak answer and a strong one

> DNS converts domain names to IP addresses, and Route 53 is the AWS DNS service.

> DNS is a cached, hierarchical lookup. A recursive resolver walks root, TLD and the authoritative servers, then caches the answer for its TTL. In a VPC that resolver is Route 53 Resolver at the base plus two address. For hybrid setups I used an outbound endpoint with a forwarding rule for corp.internal, which replaced host files on forty servers and turned a 52 minute outage into a one minute failover.

The strong answer separates the two server roles, explains TTL and ends with a measured result.

---

## 11. Try This Today

- **On any Linux or Mac terminal:** run `dig +trace example.com` and spot the root, `.com` and authoritative steps.
- **Watch caching:** run `dig +noall +answer amazon.com` twice and compare the TTL numbers.
- **Inside AWS:** on a free tier EC2 instance, run `resolvectl dns` and confirm the resolver is your VPC base plus two.
- **Break it on purpose:** run `dig nothing-here.example.com` and read the NXDOMAIN status.

---

## 12. Key Takeaways

- DNS is a hierarchy of resolvers and authoritative servers, held together by caching.
- TTL controls how long answers are cached and how fast changes are seen.
- Every VPC has Route 53 Resolver at the base plus two address and 169.254.169.253.
- Resolver endpoints and forwarding rules connect AWS and data centre DNS without host files.
- dig, its TTL column and the status field answer most DNS questions in seconds.
- Next up is **Hosted Zones**, which explains public and private hosted zones in Route 53, how delegation works and how to create records in them.
