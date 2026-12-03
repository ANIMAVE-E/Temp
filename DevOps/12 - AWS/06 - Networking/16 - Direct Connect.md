# Direct Connect

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-direct-connect

Krishna worked on the platform team of a stock market data company in Mumbai. Every night after the markets closed, about 6 TB of trade and tick data had to move from the company's own data centre in Navi Mumbai to analytics servers in an AWS VPC in the Mumbai region. The link was a Site to Site VPN over a 1 Gbps internet line, and on a good night the copy took 14 hours.

Good nights were rare. Latency on the VPN swung between 8 ms and 90 ms depending on what else was happening on the internet, and twice in one month the job was still running at 9:15 AM when trading opened. The analysts got stale numbers, and the data transfer bill kept climbing too. Krishna's manager asked a simple question: is there a way to get a steady, fast, private path to AWS that does not depend on the public internet? There is, and it is called Direct Connect.

![Map of this topic. A black header node labelled AWS Direct Connect points to a dashed box with six parts: what Direct Connect is, a private line to AWS. Building it with the AWS CLI and Terraform. Getting connected: location, LOA and cross connect. Direct Connect at work, Krishna's 14 hour job. Virtual interfaces: private, public and transit. And interview questions, what they really ask, in grey.](../images/aws-direct-connect/1796023246648-393327800.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Direct Connect Actually Is

> 💡 **In one line**
> 
> AWS Direct Connect is a dedicated private network connection from your data centre or office to AWS, running over physical fibre at a Direct Connect location instead of the public internet, so bandwidth and latency stay steady.

With a VPN, your packets are encrypted but still travel over the shared internet. With **Direct Connect**, a physical fibre cable connects your router, or your network partner's router, to an AWS router inside a data centre called a **Direct Connect location**. AWS has these locations in many cities around the world, including several in India. From there, traffic rides the AWS backbone to your region.

Because nobody else shares that link, you get the bandwidth you pay for and latency that barely changes from one minute to the next. Data transfer out of AWS over Direct Connect is also billed at a lower rate than data transfer out to the internet, which matters when you move terabytes every day.

> A VPN is a private car on a public road. Direct Connect is your own lane on a private road.

---

## 2. Ways to Get a Connection

|  | Dedicated connection | Hosted connection |
|---|---|---|
| Who provides the port | AWS gives you a whole physical port | An AWS Direct Connect Partner shares its port with you |
| Speeds | 1, 10 or 100 Gbps, and 400 Gbps at some locations | Smaller slices, from 50 Mbps up to several Gbps |
| Virtual interfaces | Up to 50 public or private VIFs, plus transit VIFs | One VIF per hosted connection |
| How you order | Request it in the console or CLI, then get a cross connect | Order through the partner, then accept it in AWS |
| Good for | Large, steady traffic and full control | Smaller needs, or no presence at a DX location |

If your racks are not in the same building as a Direct Connect location, a partner telecom carries the circuit from your data centre to the location. This is the most common setup for Indian companies, and it is why ordering Direct Connect usually takes weeks, not hours.

#### The ordering steps for a dedicated connection

1. Request a connection at a chosen location and port speed.
2. Download the **LOA CFA** (Letter of Authorization and Connecting Facility Assignment) from AWS. It names the exact AWS port.
3. Give the LOA CFA to the colocation provider or your network partner, who runs the **cross connect** fibre to that port.
4. When the light comes up on both sides, the connection state becomes `available`.
5. Create virtual interfaces and BGP sessions on top of it.

---

## 3. Virtual Interfaces: What Runs on the Line

A physical connection does nothing on its own. You carve it into **virtual interfaces (VIFs)**, each with its own 802.1Q VLAN tag and its own BGP session.

- **Private VIF:** reaches private IPs in a VPC, through a virtual private gateway or a Direct Connect gateway.
- **Public VIF:** reaches AWS public endpoints such as Amazon S3 and DynamoDB using public IPs, without going over the internet.
- **Transit VIF:** connects to a Direct Connect gateway that is associated with one or more Transit Gateways, so one VIF can reach many VPCs.

The **Direct Connect gateway** is a global resource. One private VIF in Mumbai can attach to a Direct Connect gateway that links to virtual private gateways in Mumbai, Hyderabad and Singapore. That is how one line reaches many VPCs and regions.

![Path of traffic from top to bottom: your data centre router in Navi Mumbai with BGP ASN 65010. Then the cross connect, the fibre inside the Direct Connect location. Then the AWS Direct Connect router at the same location, in yellow. Then the private virtual interface on VLAN 101 with its BGP session, in yellow. Then the Direct Connect gateway, global, linking to a virtual private gateway or Transit Gateway. At the bottom in black, the VPC in ap-south-1 with private IPs and no internet in the path.](../images/aws-direct-connect/1796023247925-937948148.png)

*Every hop after your router is private. The public internet is never in the path.*

> **Note**
> 
> Direct Connect is private, but it is not encrypted by default. If you need encryption, use MACsec on supported dedicated connections of 10 Gbps and above, or run an IPsec VPN on top of the Direct Connect link.

---

## 4. Building It with the AWS CLI

These commands show the AWS side for Krishna's setup. The location code comes from `aws directconnect describe-locations`; IDs here are examples.

```bash
aws directconnect create-connection --location "$DX_LOCATION" --bandwidth 10Gbps --connection-name mum-dc-primary
aws directconnect describe-loa --connection-id dxcon-fg5abc12 --query loaContent --output text | base64 --decode > loa-cfa.pdf
```

*Request a 10 Gbps port, then save the LOA CFA as a PDF to send to the colocation provider.*

```bash
aws directconnect create-direct-connect-gateway --direct-connect-gateway-name dxgw-prod --amazon-side-asn 64512
aws directconnect create-private-virtual-interface --connection-id dxcon-fg5abc12 \
  --new-private-virtual-interface virtualInterfaceName=prod-vif,vlan=101,asn=65010,addressFamily=ipv4,directConnectGatewayId=5f294f92-bafb-4011-916d-9b0bexample
aws directconnect create-direct-connect-gateway-association \
  --direct-connect-gateway-id 5f294f92-bafb-4011-916d-9b0bexample \
  --gateway-id vgw-0a1b2c3d4e5f60789
```

*Create the Direct Connect gateway, a private VIF on VLAN 101 with the data centre ASN 65010, and link the gateway to the VPC's virtual private gateway.*

#### Is the line and the BGP session healthy?

```bash
aws directconnect describe-connections --query 'connections[].[connectionName,bandwidth,connectionState]' --output text
aws directconnect describe-virtual-interfaces \
  --query 'virtualInterfaces[].[virtualInterfaceName,vlan,virtualInterfaceState,bgpPeers[0].bgpStatus]' --output text
```

On Krishna's account a week after go live, the output looked like this. Your names will differ.

```plaintext
mum-dc-primary	10Gbps	available
mum-dc-secondary	10Gbps	available
prod-vif	101	available	up
prod-vif-b	102	available	up
```

`available` means the physical port and the VIF are ready. `up` means BGP is exchanging routes. A VIF can be `available` with BGP `down`, which usually points to a wrong ASN, VLAN, peer IP or BGP auth key on your router.

---

## 5. The Same Setup in Terraform

```hcl
resource "aws_dx_gateway" "prod" {
  name            = "dxgw-prod"
  amazon_side_asn = "64512"
}

resource "aws_dx_private_virtual_interface" "prod" {
  connection_id  = var.dx_connection_id
  name           = "prod-vif"
  vlan           = 101
  address_family = "ipv4"
  bgp_asn        = 65010
  dx_gateway_id  = aws_dx_gateway.prod.id
}

resource "aws_dx_gateway_association" "mumbai_vpc" {
  dx_gateway_id         = aws_dx_gateway.prod.id
  associated_gateway_id = aws_vpn_gateway.main.id
}
```

*The physical connection is usually ordered once by hand, so it is passed in as a variable. Everything on top of it lives in code.*

---

## 6. Designing for Failure

One Direct Connect line is one fibre, one port and one building. Any of them can fail. AWS describes a few resilience levels, and you pick one based on how critical the traffic is.

| Model | What you build | Survives |
|---|---|---|
| Development and test | One connection at one location | Nothing; fine for non critical work |
| Single connection plus VPN | One connection, Site to Site VPN as backup | A line failure, at lower speed on the VPN |
| High resiliency | One connection at each of two locations | Losing a whole location |
| Maximum resiliency | Two connections at each of two locations | A location plus a device failure |

![Resilient design. A black node, the data centre with two routers, has three paths: DX location A with a 10 Gbps connection, DX location B with a 10 Gbps connection, both in yellow, and a grey Site to Site VPN as a backup over the internet. All three lead to the Direct Connect gateway plus Transit Gateway, which leads to the production VPCs, in black, that stay reachable if one path fails.](../images/aws-direct-connect/1796023248772-960649893.png)

*Two locations for the main path and a VPN as the last resort.*

When the same prefix is learned both over Direct Connect and over a VPN on the same virtual private gateway, AWS prefers the Direct Connect route. So the VPN carries traffic only when Direct Connect is down. Turn on **BFD** (Bidirectional Forwarding Detection) on your routers so a dead link is detected in about a second instead of waiting for the BGP hold timer of 90 seconds.

---

## 7. Krishna's Rollout

Krishna picked high resiliency: two 10 Gbps connections at two different Mumbai locations, through a partner telecom, with the old VPN kept as a backup. The circuits took five weeks to deliver.

Go live had one surprise. The data centre router advertised 140 separate subnets over the private VIF, and the BGP session kept dropping to idle. A private VIF accepts at most 100 prefixes from your side; above that, the session goes down. Krishna summarised the routes into four larger CIDR blocks, and the session came up and stayed up.

> 💡 **What changed**
> 
> The nightly 6 TB copy now runs at about 8 Gbps and finishes in under two hours, with latency flat around 3 ms. The job has not crossed 9:15 AM since. The data transfer bill dropped too, because data out over Direct Connect is cheaper than over the internet.

---

## 8. Common Myths

**✅ Pros**

- Reality: Direct Connect is private but not encrypted by default; add MACsec or IPsec if needed.
- Reality: a single line is a single point of failure; plan two locations or a VPN backup.
- Reality: lead time is usually weeks because a physical circuit has to be built.
- Reality: hosted connections through partners make it possible for small teams too.

**❌ Cons**

- Myth: Direct Connect is encrypted because it is private.
- Myth: one Direct Connect line is always more reliable than anything else.
- Myth: you can turn on Direct Connect in an afternoon like a VPN.
- Myth: Direct Connect is only for giant enterprises.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Advertising more than 100 prefixes on a private VIF | BGP session goes idle and traffic stops | Summarise routes into fewer, larger CIDRs |
| Only one connection at one location | A fibre cut takes production offline | Use two locations or keep a VPN backup |
| Assuming the link is encrypted | Compliance audits fail | Use MACsec or run IPsec over Direct Connect |
| Overlapping CIDRs with the VPC | Routes clash and traffic goes the wrong way | Plan IP ranges before ordering |
| No BFD on the routers | Failover waits for the BGP hold timer | Enable BFD for fast detection |
| Ordering late | Migration waits weeks for a circuit | Order early and use a VPN meanwhile |

---

## 10. Interview Questions on This Topic

Direct Connect questions usually come right after VPN questions, often as a comparison.

| Question | What a strong answer includes |
|---|---|
| Direct Connect vs Site to Site VPN? | Dedicated private line with steady latency vs encrypted tunnels over the internet; weeks vs hours to set up |
| What are the VIF types? | Private for VPCs, public for AWS public services, transit for Transit Gateways |
| What is a Direct Connect gateway? | A global resource that links VIFs to VGWs or Transit Gateways in many regions |
| Is Direct Connect encrypted? | No by default; MACsec on supported dedicated ports, or IPsec on top |
| How do you make it highly available? | Connections at two locations, BFD, and optionally a VPN backup |
| What is the LOA CFA? | The letter naming the AWS port, used to order the cross connect |

#### A weak answer and a strong one

> Direct Connect is a faster and more secure version of VPN that connects your data centre to AWS.

> Direct Connect is a dedicated fibre connection from our network to AWS at a Direct Connect location, so latency and bandwidth stay steady. It is private but not encrypted by default, so we use MACsec where supported. We carve it into VIFs: private through a Direct Connect gateway for our VPCs, public for S3. For resilience we have connections at two locations and a VPN backup. One real gotcha I hit: a private VIF drops BGP if you advertise more than 100 prefixes, so we summarised our routes.

The strong answer corrects the myth that private means encrypted, uses the right names, and ends with a real limit the candidate actually ran into.

---

## 11. Try This Today

You cannot order a physical line for practice, but you can explore everything around it at no cost. Direct Connect gateways have no hourly charge.

- **List locations:** run `aws directconnect describe-locations --region ap-south-1` and note the Mumbai locations and their port speeds.
- **Create a gateway:** create a Direct Connect gateway with ASN 64512 and associate it with a test VPC's virtual private gateway.
- **Check the code:** put the Terraform from section 5 in a folder with a variable for the connection ID and run `terraform init` and `terraform validate`.
- **Design on paper:** draw a high resiliency design for a company with one data centre and two VPCs, and decide where a VPN backup fits.
- **Clean up:** delete the association and the Direct Connect gateway when you are done.

---

## 12. Key Takeaways

- Direct Connect is a dedicated private connection to AWS that skips the public internet.
- Dedicated connections come from AWS; hosted connections come through partners in smaller sizes.
- Private VIFs reach VPCs, public VIFs reach AWS public services, transit VIFs reach Transit Gateways.
- It is not encrypted by default, and one line is a single point of failure; plan both.
- A private VIF accepts at most 100 prefixes from you, so summarise your routes.
- Next up is **Route 53**, which shows how AWS handles DNS so users and services find your applications by name.
