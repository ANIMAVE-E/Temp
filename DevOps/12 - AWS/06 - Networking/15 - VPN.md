# VPN

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpn

Kiara was the only cloud engineer at a logistics company in Pune that moves about 3,000 shipments a day across Maharashtra. The new tracking app ran on AWS in the Mumbai region, but the billing database still lived on a rack in the Pune office. The app needed that database every few seconds, so in a hurry the team had set up an AWS Site to Site VPN between the office firewall and the VPC. It worked on day one, everyone celebrated, and nobody looked at it again.

Six weeks later, at 11:40 AM on a Tuesday, order sync stopped. For 25 minutes, delivery agents could not close shipments, and the support team took over 400 calls. When Kiara finally opened the VPN console, it showed one tunnel DOWN and the other tunnel UP. The second tunnel had been up the whole time. The office firewall had both tunnels connected, but its single hand typed static route sent everything through tunnel 1. AWS had done routine maintenance on tunnel 1, which is normal and expected. The design was the problem, and fixing it properly is what this topic is about.

![Map of this topic. A black header node labelled AWS VPN points to a dashed box with six parts: what Site to Site VPN is, encrypted tunnels over the internet. Building it, with the AWS CLI and Terraform. The building blocks: customer gateway, virtual private gateway and tunnels. VPN at work, Kiara's 25 minute outage. Routing, BGP or static routes. And interview questions, what they really ask, in grey.](../images/aws-vpn/1796023082048-421299652.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS VPN Actually Is

> 💡 **In one line**
> 
> AWS Site to Site VPN is a managed service that connects your own network, such as an office or data centre, to an AWS VPC through two encrypted IPsec tunnels that travel over the normal public internet.

AWS VPN is really two products under one name. **AWS Site to Site VPN** joins a whole network to AWS, so every server in the office can reach private IPs in the VPC as if they were on the same LAN. **AWS Client VPN** lets individual people, such as developers working from home, connect their laptops to a VPC using an OpenVPN based client. Most of this topic is about Site to Site VPN, because that is what DevOps engineers build and get paged for.

The key word is *IPsec*. It is the standard protocol suite that encrypts and authenticates every packet between two gateways. Your data still crosses the internet, but anyone in the middle sees only encrypted packets. That makes VPN cheap and quick to set up, often in an afternoon, compared with a dedicated physical line that takes weeks.

> A VPN gives you a private road built on top of a public highway. The road is safe, but the traffic on the highway still decides your speed.

---

## 2. The Building Blocks

Every Site to Site VPN has the same four pieces. Learn their names, because the console, the CLI and Terraform all use them.

- **Customer gateway (CGW):** an AWS resource that describes *your* side: the public IP of your office firewall or router, and its BGP ASN if you use dynamic routing. Creating it does not change anything in your office; it is just a record in AWS.
- **Customer gateway device:** the real box in your office, for example a Fortinet, Palo Alto, Cisco or pfSense firewall, or a Linux server running strongSwan. This is what you configure with the tunnel settings.
- **Virtual private gateway (VGW):** the AWS side, attached to exactly one VPC. For many VPCs you terminate the VPN on a **Transit Gateway** instead.
- **VPN connection:** the link between the CGW and the VGW or Transit Gateway. Every VPN connection always comes with **two tunnels**, each ending on a different AWS endpoint in a different Availability Zone.

![Site to Site VPN architecture from top to bottom: the office network 192.168.0.0/16 in Pune connects to the customer gateway device, the office firewall with a public IP. From the firewall two yellow nodes branch out: tunnel 1, IPsec to its own AWS endpoint, and tunnel 2, IPsec to a second AWS endpoint. Both tunnels end at the virtual private gateway attached to the VPC. At the bottom, in black, is the VPC in Mumbai, 10.20.0.0/16, with routes propagated.](../images/aws-vpn/1796023083264-377319260.png)

*Two tunnels, two AWS endpoints. If your device uses only one, you have built a single point of failure.*

Each standard tunnel supports up to 1.25 Gbps. Traffic inside each tunnel is encrypted with keys negotiated using IKE, and AWS supports both IKEv1 and IKEv2. Prefer IKEv2 for new setups, since it is simpler and recovers faster after a drop.

---

## 3. Routing: Static or BGP

Once the tunnels are up, both sides still need to know which IP ranges live on the other side. You have two choices.

|  | Static routing | Dynamic routing with BGP |
|---|---|---|
| How routes are known | You type each office CIDR into the VPN connection | The firewall and AWS exchange routes automatically |
| Failover between tunnels | Depends on your device; often slow or manual | Automatic when a BGP session drops |
| Adding a new office subnet | Edit routes in AWS and on the device | Advertise it from the device, AWS learns it |
| Device needs | Any IPsec capable device | Device must speak BGP |
| Good for | Labs and very small offices | Anything that matters in production |

On the VPC side, you should turn on **route propagation** for each subnet route table that needs the office. The VGW then injects the routes it learns into those route tables, so you never maintain them by hand. Kiara's original setup used one static route on the firewall, so when tunnel 1 dropped, nothing told the firewall to move traffic to tunnel 2.

> **Note**
> 
> BGP inside each tunnel runs over a small link local /30 network from the 169.254.0.0/16 range. AWS picks these inside addresses for you unless you choose them, and the downloaded device configuration includes them.

---

## 4. Building a VPN with the AWS CLI

Here is the full sequence for a VGW based VPN with BGP. The IDs and IPs are examples; the office public IP is 203.0.113.10 and its BGP ASN is 65000.

```bash
aws ec2 create-customer-gateway --type ipsec.1 --public-ip 203.0.113.10 --bgp-asn 65000
aws ec2 create-vpn-gateway --type ipsec.1 --amazon-side-asn 64512
aws ec2 attach-vpn-gateway --vpn-gateway-id vgw-0a1b2c3d4e5f60789 --vpc-id vpc-0123456789abcdef0
```

*Describe the office side, create the AWS side, and attach the AWS side to the VPC.*

```bash
aws ec2 create-vpn-connection --type ipsec.1 \
  --customer-gateway-id cgw-0f9e8d7c6b5a43210 \
  --vpn-gateway-id vgw-0a1b2c3d4e5f60789 \
  --options '{"StaticRoutesOnly":false}'
aws ec2 enable-vgw-route-propagation --route-table-id rtb-0aa11bb22cc33dd44 --gateway-id vgw-0a1b2c3d4e5f60789
```

*`StaticRoutesOnly false` means BGP. Route propagation pushes learned office routes into the private route table.*

Next, get a ready made configuration file for your firewall. AWS publishes templates for common vendors; you list the device types, then download the one that matches.

```bash
aws ec2 get-vpn-connection-device-types --query "VpnConnectionDeviceTypes[?Vendor=='Fortinet']" --output table
aws ec2 get-vpn-connection-device-sample-configuration \
  --vpn-connection-id vpn-0c1d2e3f4a5b6c7d8 \
  --vpn-connection-device-type-id "$DEVICE_TYPE_ID" \
  --internet-key-exchange-version ikev2 \
  --query VpnConnectionDeviceSampleConfiguration --output text > fortigate-vpn.txt
```

*Take `DEVICE_TYPE_ID` from the first command. The file contains both tunnel endpoints, pre shared keys, inside IPs and BGP neighbours. Treat it like a secret.*

#### Is it actually working?

```bash
aws ec2 describe-vpn-connections --vpn-connection-ids vpn-0c1d2e3f4a5b6c7d8 \
  --query 'VpnConnections[0].VgwTelemetry[].[OutsideIpAddress,LastStatusChange,Status]' \
  --output text
```

This is what Kiara saw during the outage. Times are in UTC, so 06:10 is 11:40 AM in India. Your IPs will differ.

```plaintext
13.126.40.11	2026-03-10T06:10:44+00:00	DOWN
65.0.88.201	2026-01-27T09:02:15+00:00	UP
```

Tunnel 2 had been UP since January. It was ready, but the firewall never sent a single packet into it. After the fix, a healthy pair looks like this: both UP, and the firewall can use either.

```plaintext
13.126.40.11	2026-03-10T16:48:02+00:00	UP
65.0.88.201	2026-03-10T16:47:39+00:00	UP
```

---

## 5. The Same VPN in Terraform

For anything you want to rebuild or review, write it as code.

```hcl
resource "aws_customer_gateway" "pune_office" {
  bgp_asn    = 65000
  ip_address = "203.0.113.10"
  type       = "ipsec.1"

  tags = {
    Name = "pune-office-fw"
  }
}

resource "aws_vpn_gateway" "main" {
  vpc_id          = aws_vpc.main.id
  amazon_side_asn = 64512
}

resource "aws_vpn_connection" "pune" {
  customer_gateway_id = aws_customer_gateway.pune_office.id
  vpn_gateway_id      = aws_vpn_gateway.main.id
  type                = "ipsec.1"
  static_routes_only  = false

  tunnel1_ike_versions = ["ikev2"]
  tunnel2_ike_versions = ["ikev2"]
}

resource "aws_vpn_gateway_route_propagation" "private" {
  vpn_gateway_id = aws_vpn_gateway.main.id
  route_table_id = aws_route_table.private.id
}
```

*Four resources: office side, AWS side, the connection with two IKEv2 tunnels, and route propagation into the private route table.*

Remember the security group too. The VPN only gets packets to the VPC; the database security group on the AWS side, and the firewall rules in the office, still have to allow the actual ports.

---

## 6. Site to Site VPN, Client VPN and Direct Connect

|  | Site to Site VPN | Client VPN | Direct Connect |
|---|---|---|---|
| Connects | A whole network to AWS | One user's laptop to AWS | A data centre to AWS on a private line |
| Path | Encrypted over public internet | Encrypted over public internet | Dedicated fibre, not the internet |
| Setup time | Hours | Hours | Weeks |
| Bandwidth | Up to 1.25 Gbps per standard tunnel | Depends on each user's internet | 1, 10, 100 Gbps dedicated or smaller hosted |
| Billing | Per connection hour plus data out | Per subnet association hour plus per connection hour | Per port hour plus data out |
| Typical use | Offices, hybrid apps, backup path | Remote engineers reaching private resources | Heavy steady traffic, predictable latency |

Many companies use both: Direct Connect as the main path and a Site to Site VPN as the cheaper backup. You will see exactly how in the next topic.

---

## 7. Kiara's Fix, Step by Step

The outage report took one page. The fix took one afternoon and a maintenance window that night.

1. **Download a fresh config:** pull the IKEv2 sample configuration for the office FortiGate, with both tunnels included.
2. **Use both tunnels:** set up a BGP neighbour on tunnel 1 and tunnel 2 so the firewall can route through either one.
3. **Switch to BGP:** recreate the VPN connection with `StaticRoutesOnly` set to false and advertise 192.168.0.0/16 from the office.
4. **Turn on route propagation:** enable it on the private subnet route tables and delete the old hand typed routes.
5. **Alarm on tunnel health:** create CloudWatch alarms on the `TunnelState` metric in the `AWS/VPN` namespace for each tunnel.
6. **Test failover:** shut tunnel 1 on the firewall at 10 PM and watch orders keep syncing over tunnel 2.

```bash
aws cloudwatch put-metric-alarm --alarm-name pune-vpn-tunnel1-down \
  --namespace AWS/VPN --metric-name TunnelState \
  --dimensions Name=TunnelIpAddress,Value=13.126.40.11 \
  --statistic Maximum --period 60 --evaluation-periods 3 \
  --threshold 1 --comparison-operator LessThanThreshold \
  --alarm-actions arn:aws:sns:ap-south-1:111122223333:oncall
```

*`TunnelState` is 1 when the tunnel is up and 0 when it is down. Three bad minutes in a row page the on call engineer.*

![Failover flow in two rows. Top row from left to right: maintenance, the tunnel 1 endpoint is replaced. Then BGP drops and tunnel 1 routes are withdrawn, in yellow. Then traffic shifts, all on tunnel 2, in yellow. Bottom row: a CloudWatch alarm fires because TunnelState is below 1, and finally, in black, orders keep syncing with no outage for users.](../images/aws-vpn/1796023084347-237119581.png)

*With both tunnels configured and BGP running, AWS maintenance becomes a log line instead of an incident.*

> 💡 **What changed**
> 
> AWS behaved the same before and after. Tunnel endpoints still get replaced during maintenance, one at a time. What changed is that Kiara's design now expects a tunnel to disappear, so a dropped tunnel costs zero minutes instead of 25.

---

## 8. Common Myths

**✅ Pros**

- Reality: AWS gives two tunnels so one can be serviced while the other carries traffic; you must use both.
- Reality: traffic is encrypted with IPsec, so the internet path is safe for most business data.
- Reality: a VPN is often the backup path even after Direct Connect is in place.
- Reality: the VPN only routes packets; security groups and NACLs still decide what is allowed.

**❌ Cons**

- Myth: one tunnel is enough because AWS keeps it up all the time.
- Myth: anything that crosses the public internet is unsafe for company data.
- Myth: once you buy Direct Connect, a VPN is useless.
- Myth: once the VPN is up, every port in the VPC is reachable from the office.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Routing only through tunnel 1 on the device | Routine AWS maintenance causes an outage | Use both tunnels and test failover |
| Static routes in production | Failover is slow or does not happen | Use BGP when the device supports it |
| Overlapping CIDRs between office and VPC | Packets go to the wrong network | Plan non overlapping ranges before building |
| No route propagation | Subnets have no route back to the office | Enable propagation on each route table that needs it |
| No alarm on tunnel state | You find out from angry users | Alarm on TunnelState for every tunnel |
| Committing the device config to Git | Pre shared keys leak | Store keys in a secrets manager |

---

## 10. Interview Questions on This Topic

These come up when interviews move from VPC basics to hybrid networking.

| Question | What a strong answer includes |
|---|---|
| What are the parts of a Site to Site VPN? | Customer gateway, customer gateway device, VGW or Transit Gateway, VPN connection with two tunnels |
| Why does AWS give two tunnels? | Each ends on a different AWS endpoint, so maintenance or a failure on one does not cut you off |
| Static or BGP routing? | BGP for automatic route exchange and failover; static only for simple or unsupported devices |
| VGW or Transit Gateway? | VGW for one VPC; Transit Gateway to reach many VPCs, and for ECMP across tunnels |
| Site to Site VPN vs Client VPN? | Whole network vs individual users |
| How do you monitor a VPN? | TunnelState, TunnelDataIn and TunnelDataOut metrics in CloudWatch, with alarms |

#### A weak answer and a strong one

> A VPN connects the office to AWS securely. We create it in the console and it works.

> A Site to Site VPN is two IPsec tunnels from our customer gateway device to a VGW or Transit Gateway, each ending on a separate AWS endpoint. I prefer BGP so routes and failover are automatic, with route propagation into the VPC route tables. In my last role one tunnel went down during AWS maintenance and we lost order sync for 25 minutes because the firewall routed only through tunnel 1. We fixed it by configuring both tunnels with BGP and adding CloudWatch alarms on TunnelState.

The strong answer names every part, explains the two tunnels and backs it up with a real fix.

---

## 11. Try This Today

A VPN connection is billed per hour, so build this in one sitting and delete it the same day.

- **Create the AWS side:** in a test VPC, create a customer gateway with any public IP you own, a VGW, and a VPN connection with BGP.
- **Read the config:** download the sample configuration for a *Generic* device and find the two outside IPs, the inside /30 networks and the BGP ASNs.
- **Check status:** run the `describe-vpn-connections` query above. Both tunnels will show DOWN, because nothing is on the other side. That is expected.
- **Clean up:** delete the VPN connection, detach and delete the VGW, then delete the customer gateway.

---

## 12. Key Takeaways

- Site to Site VPN links a whole network to AWS over encrypted IPsec tunnels on the public internet.
- Every VPN connection has two tunnels on separate AWS endpoints; configure and test both.
- Use BGP and route propagation so routes and failover take care of themselves.
- Terminate on a VGW for one VPC, or a Transit Gateway for many.
- Alarm on the TunnelState metric so you hear about a dropped tunnel before your users do.
- Next up is **Direct Connect**, which replaces the public internet with a dedicated private line for steady, high volume traffic.
