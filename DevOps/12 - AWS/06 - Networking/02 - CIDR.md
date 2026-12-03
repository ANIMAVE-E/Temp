# CIDR

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cidr

Yuvan ran the platform team at a grocery delivery startup in Chennai. The apps ran on Amazon EKS in Mumbai, and every pod got a real IP address from the VPC, which is how the Amazon VPC CNI plugin works by default. Two years earlier a contractor had created that VPC as `10.0.0.0/22` "to keep it tidy". Nobody had looked at the number since.

On a Saturday sale at 7 PM, the order service tried to scale from 240 pods to 600. New pods sat in `ContainerCreating`. The three node subnets were `/24`s with 251 usable addresses each, 753 in total, and they were full. Checkout slowed down for 38 minutes and the business later counted about 6 lakh rupees of abandoned carts.

The obvious idea on the call was "just make a new VPC with 10.0.0.0/16". Yuvan stopped that too, because 10.0.0.0/16 overlaps the old VPC and would make peering between them impossible. Both mistakes came from the same gap: nobody on the team could read CIDR notation with confidence. This lesson fixes that.

![Map of this topic. At the top is a black header node, CIDR, pointing to six parts. Reading a prefix, what /16 really means. Planning a VPC, split it before you build. Sizes and AWS rules, the usable count and the reserved five. Out of addresses, Yuvan's sale night. Tools that do the maths, Python and the AWS CLI. And interview questions, what they really ask.](../images/aws-cidr/1796033704089-706544165.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CIDR Actually Is

> 💡 **In one line**
> 
> CIDR (Classless Inter Domain Routing) is a way to write a block of IP addresses as a starting address plus a prefix length, like 10.20.0.0/16, where the number after the slash says how many leading bits are fixed for the network.

Before 1993 the internet used fixed classes: Class A, B and C networks of fixed sizes. That wasted huge numbers of addresses. CIDR replaced classes with a prefix of any length, so a network can be exactly as big as it needs to be.

In AWS you write CIDR everywhere: the VPC range, every subnet, every route in a route table, and every security group or network ACL rule that names a source. Reading it quickly is a daily skill, not an exam trick.

> The slash number is not a size. It is how many bits are locked. Smaller number, bigger block.

---

## 2. Reading a Prefix and Counting Addresses

An IPv4 address has 32 bits, written as four numbers from 0 to 255 called octets. In `10.20.0.0/16`, the first 16 bits (`10.20`) are fixed. The other 16 bits are free, so the block holds 2 to the power 16, which is 65,536 addresses.

The formula is always the same: **addresses = 2(32 minus prefix)**. You can check it in any shell.

```bash
echo $(( 2 ** (32 - 20) ))
```

*Bash arithmetic: a /20 leaves 12 free bits.*

```plaintext
4096
```

AWS keeps five addresses in every subnet, so the usable count is always the total minus five. This table is worth keeping next to you.

| Prefix | Total addresses | Usable in an AWS subnet | Typical use |
|---|---|---|---|
| /16 | 65,536 | 65,531 | Largest VPC allowed |
| /18 | 16,384 | 16,379 | One zone's share of a /16 |
| /19 | 8,192 | 8,187 | Private subnet for EKS nodes and pods |
| /20 | 4,096 | 4,091 | Default VPC subnets |
| /22 | 1,024 | 1,019 | Small VPC, easy to outgrow |
| /24 | 256 | 251 | Public subnet for load balancers |
| /26 | 64 | 59 | Small subnet for a few endpoints |
| /28 | 16 | 11 | Smallest subnet or VPC allowed |
| /32 | 1 | Not a subnet | One exact IP in a security group rule |
| /0 | All IPv4 | Not a subnet | Default route, anywhere |

Every step of one in the prefix halves or doubles the block. A `/17` is half a `/16`; a `/23` is two `/24`s. A block must also start on its own boundary: `10.20.32.0/19` is valid, but `10.20.16.0/19` is not, because a /19 can only start at multiples of 32 in the third octet.

---

## 3. Private Ranges and the AWS Rules

VPCs should use private addresses that are never routed on the public internet. RFC 1918 defines three ranges.

| Range | Size | Where you see it |
|---|---|---|
| 10.0.0.0/8 | About 16.7 million addresses | Most company VPC plans |
| 172.16.0.0/12 | About 1 million addresses | Default VPC uses 172.31.0.0/16 from here |
| 192.168.0.0/16 | 65,536 addresses | Home routers and many office networks |

- **VPC size:** an IPv4 VPC CIDR must be between `/16` and `/28`.
- **Secondary ranges:** you can add more CIDR blocks to a VPC later, five by default and more through a quota increase. AWS also allows `100.64.0.0/10`, which EKS teams often use for pod addresses.
- **No overlap inside a VPC:** subnets cannot overlap each other, and every subnet must sit inside one of the VPC's ranges.
- **Resizing:** you cannot change the CIDR of an existing subnet. You create a new subnet and move workloads.

#### The five reserved addresses

In a subnet `10.20.0.0/24`, AWS reserves these:

| Address | Reserved for |
|---|---|
| 10.20.0.0 | Network address |
| 10.20.0.1 | The VPC router |
| 10.20.0.2 | Amazon provided DNS (VPC base plus two) |
| 10.20.0.3 | Kept by AWS for future use |
| 10.20.0.255 | Network broadcast address, not supported in a VPC so AWS keeps it |

---

## 4. Tools That Do the Maths

Doing binary in your head during an incident is a bad idea. Python's built in `ipaddress` module gives exact answers, and it is already on almost every Linux box and Mac.

```python
import ipaddress
import sys

vpc = ipaddress.ip_network(sys.argv[1])
new_prefix = int(sys.argv[2])
labels = ["ap-south-1a", "ap-south-1b", "ap-south-1c", "spare"]

print(f"{vpc} has {vpc.num_addresses} addresses")
for i, block in enumerate(vpc.subnets(new_prefix=new_prefix)):
    label = labels[i] if i < len(labels) else "extra"
    first, last = str(block[0]), str(block[-1])
    print(f"{str(block):<16} {first:<12} to {last:<14} {block.num_addresses - 5} usable  {label}")
```

*Save as `plan.py` and run `python3 plan.py 10.20.0.0/16 18` to split a /16 into four /18 blocks.*

```plaintext
10.20.0.0/16 has 65536 addresses
10.20.0.0/18     10.20.0.0    to 10.20.63.255   16379 usable  ap-south-1a
10.20.64.0/18    10.20.64.0   to 10.20.127.255  16379 usable  ap-south-1b
10.20.128.0/18   10.20.128.0  to 10.20.191.255  16379 usable  ap-south-1c
10.20.192.0/18   10.20.192.0  to 10.20.255.255  16379 usable  spare
```

The same module checks overlap, which is exactly the check Yuvan's team skipped.

```python
import ipaddress

plan = {
    "prod-vpc": "10.20.0.0/16",
    "staging-vpc": "10.30.0.0/16",
    "office": "192.168.10.0/24",
    "old-vpc": "10.0.0.0/22",
}
new = ipaddress.ip_network("10.0.0.0/16")
for name, cidr in plan.items():
    if new.overlaps(ipaddress.ip_network(cidr)):
        print(f"{new} overlaps {name} {cidr}")
```

*Run it as `python3 overlap.py` before creating any new VPC.*

```plaintext
10.0.0.0/16 overlaps old-vpc 10.0.0.0/22
```

---

## 5. Planning a VPC Before You Build It

A good plan gives every Availability Zone an equal share, keeps a block spare for the future, and sizes subnets for what will actually run in them.

![A CIDR plan for one VPC. At the top a black node, prod-vpc 10.20.0.0/16 with 65,536 addresses, points to a dashed group of four /18 blocks in two rows: 10.20.0.0/18 for zone ap-south-1a in yellow, 10.20.64.0/18 for zone ap-south-1b, 10.20.128.0/18 for zone ap-south-1c, and 10.20.192.0/18 kept spare in grey. The group points to an example split of the 1a block: 10.20.0.0/24, a public subnet with 251 usable addresses for load balancers, and 10.20.32.0/19, a yellow private subnet with 8,187 usable addresses for nodes and pods.](../images/aws-cidr/1796033710275-35386972.png)

*Split by zone first, then by tier. Small public subnets, big private ones.*

1. **Pick a /16 that overlaps nothing:** check every VPC, office network, VPN partner and data centre range.
2. **Split by zone:** four /18 blocks give three zones plus one spare.
3. **Split each zone by tier:** a /24 for public load balancers and NAT gateways, a /19 or /20 for private apps and pods, a small block for databases.
4. **Write it down:** keep the plan in Git or in Amazon VPC IP Address Manager (IPAM) so the next VPC does not collide.

> **Note**
> 
> Kubernetes changes the maths. With the Amazon VPC CNI each pod takes a VPC address and each node keeps some warm spares, so a cluster of 1,000 pods can need well over 1,000 addresses. Size pod subnets in thousands, not hundreds.

---

## 6. Longest Prefix Match: How Routes Use CIDR

A route table can have several routes that match the same destination. AWS always picks the most specific one, the route with the longest prefix.

![Longest prefix match. A black node, packet to 10.30.5.20, asks which route wins. It points to three candidate routes in one row: 0.0.0.0/0 to the internet gateway, which matches with 0 bits, in grey; 10.30.0.0/16 to a peering connection, which matches with 16 bits; and 10.30.5.0/24 to a transit gateway, which matches with 24 bits, in yellow. The /24 route points to the black final node, sent to the transit gateway, because the longest prefix wins.](../images/aws-cidr/1796033711569-892719429.png)

*All three routes match, but the /24 is the most specific, so it wins.*

The same CIDR logic appears in firewall rules. `203.0.113.10/32` means one exact office IP, `10.20.0.0/16` means anything in the VPC, and `0.0.0.0/0` means the whole internet. Opening SSH to `/0` instead of `/32` is one of the most common audit findings in AWS.

> 💡 **Think in boundaries**
> 
> Before you type any CIDR, ask two questions: does it start on a valid boundary for its size, and does it overlap anything it might ever need to talk to? Those two checks prevent most CIDR pain.

---

## 7. Yuvan's Fix, Step by Step

First Yuvan confirmed the real cause. The pod events and the subnet counts told the story. The outputs below are from that Mumbai account; IDs are shortened examples.

```bash
kubectl describe pod order-svc-7c9d5b8f6-x2kqp -n orders | tail -3

aws ec2 describe-subnets --filters Name=vpc-id,Values=vpc-0b5e19c7a3d2f4086 \
  --query 'Subnets[].[SubnetId,CidrBlock,AvailableIpAddressCount]' --output text
```

```plaintext
  Type     Reason                  Age   From     Message
  ----     ------                  ----  ----     -------
  Warning  FailedCreatePodSandBox  41s   kubelet  Failed to create pod sandbox: plugin type="aws-cni" name="aws-cni" failed (add): add cmd: failed to assign an IP address to container
subnet-0a61c2e4f8b9d1357	10.0.0.0/24	3
subnet-0b72d3f5a9c1e2468	10.0.1.0/24	0
subnet-0c83e4a6b1d2f3579	10.0.2.0/24	1
subnet-0d94f5b7c2e3a4680	10.0.3.0/24	228
```

Then the fix, without rebuilding the VPC. AWS lets you attach a secondary range, and `10.40.0.0/16` was free in the company plan.

```bash
aws ec2 associate-vpc-cidr-block --vpc-id vpc-0b5e19c7a3d2f4086 --cidr-block 10.40.0.0/16 \
  --query 'CidrBlockAssociation.{Cidr:CidrBlock,State:CidrBlockState.State}'

aws ec2 describe-vpcs --vpc-ids vpc-0b5e19c7a3d2f4086 \
  --query 'Vpcs[0].CidrBlockAssociationSet[].[CidrBlock,CidrBlockState.State]' --output text
```

*Attach a second CIDR block, then confirm both are associated a few seconds later.*

```plaintext
{
    "Cidr": "10.40.0.0/16",
    "State": "associating"
}
10.0.0.0/22	associated
10.40.0.0/16	associated
```

1. Created three new `/19` private subnets, `10.40.0.0/19`, `10.40.32.0/19` and `10.40.64.0/19`, one per zone, with 8,187 usable addresses each.
2. Associated them with the existing private route tables so they used the same NAT gateway path.
3. Launched a new EKS managed node group in the new subnets and drained the old nodes.
4. Recorded `10.40.0.0/16` in the address plan so no future VPC would reuse it.

At the next sale the order service scaled to 1,150 pods and the subnets still had more than 20,000 free addresses. The 38 minute slowdown never came back.

---

## 8. Common Myths

**✅ Pros**

- Reality: a smaller prefix number means a bigger block; /16 is far larger than /24.
- Reality: AWS keeps five addresses per subnet, so a /24 gives 251, not 256 or 254.
- Reality: you can add secondary CIDR blocks to a live VPC without downtime.
- Reality: overlap blocks peering and VPN routing, so it matters even between your own VPCs.

**❌ Cons**

- Myth: /24 is bigger than /16 because 24 is the bigger number.
- Myth: a /24 subnet always gives you 254 usable hosts, like in old textbooks.
- Myth: a full VPC must be deleted and rebuilt with a bigger range.
- Myth: overlapping CIDRs only matter between different companies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting with a tiny VPC like /22 | Kubernetes or growth exhausts it in months | Start with a /16 and split it |
| Using 10.0.0.0/16 for every VPC | Peering and VPNs between them become impossible | Give each VPC its own range from a written plan |
| Starting a block off its boundary | AWS rejects 10.20.16.0/19 as an invalid CIDR | Use a calculator or Python to get valid starts |
| Opening ports to 0.0.0.0/0 | Bots scan the port within minutes | Use /32 for one IP or a narrow office range |
| Forgetting the five reserved addresses | Tiny /28 subnets hold only 11 hosts | Size subnets with total minus five |

---

## 10. Interview Questions on This Topic

CIDR questions often look simple but are used to check whether a candidate can actually plan a network.

| Question | What a strong answer includes |
|---|---|
| How many addresses are in a /20? | 2 to the power 12, so 4,096, and 4,091 usable in an AWS subnet |
| Which addresses does AWS reserve? | Network, router, DNS, one for future use, broadcast |
| What size can a VPC be? | Between /16 and /28, plus secondary ranges later |
| What happens when a VPC runs out of IPs? | Add a secondary CIDR, create new subnets, move workloads |
| How does a route table choose a route? | Longest prefix match, most specific route wins |

#### A weak answer and a strong one

> CIDR is the slash number on an IP address that shows the size of the network.

> CIDR writes a block as an address plus a prefix length, so 10.20.0.0/16 fixes 16 bits and leaves 65,536 addresses. In AWS a subnet loses five reserved addresses, so a /24 gives 251. When our EKS subnets ran out at a sale, I attached a secondary 10.40.0.0/16 to the VPC, built /19 subnets per zone and moved the node group, after checking the range against our address plan for overlap.

The strong answer shows the maths, the AWS specific detail, and a real recovery from IP exhaustion. That is what separates someone who memorised a table from someone who has run a network.

---

## 11. Try This Today

Everything here is free and runs on your laptop or in AWS CloudShell.

- **Count by hand:** work out the usable addresses in a /21, /25 and /27 AWS subnet, then check with `python3 -c 'import ipaddress; print(ipaddress.ip_network("10.0.0.0/21").num_addresses - 5)'`.
- **Plan a VPC:** run `plan.py` on `10.70.0.0/16` with prefix 18, then split the first /18 into a /24 public and a /19 private range.
- **Break a rule on purpose:** try `python3 -c 'import ipaddress; ipaddress.ip_network("10.20.16.0/19")'` and read the error about host bits.
- **Read your account:** in CloudShell run `aws ec2 describe-subnets --query 'Subnets[].[CidrBlock,AvailableIpAddressCount]' --output text` and spot the fullest subnet.

---

## 12. Key Takeaways

- CIDR is an address plus a prefix; addresses = 2 to the power of (32 minus prefix).
- A smaller prefix means a bigger block, and AWS subnets lose five addresses each.
- VPCs range from /16 to /28, and you can attach secondary CIDR blocks when you run low.
- Plan non overlapping ranges for every VPC, office and partner before you build anything.
- Route tables pick the longest matching prefix; firewall rules use /32 for one IP and /0 for everyone.
- Next up is **Subnets**, which shows how to carve these ranges into zonal subnets and launch resources into them.
