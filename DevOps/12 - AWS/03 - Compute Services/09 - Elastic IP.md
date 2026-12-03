# Elastic IP

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elastic-ip

Advik managed infrastructure at an edtech company in Indore with about 60,000 students. Every night at 11 PM, a small EC2 instance uploaded fee settlement files to the partner bank over SFTP. The bank's firewall accepted connections from exactly one source IP address, the one Advik had emailed them eight months earlier. That address was simply the public IP the instance got when it was launched.

One Saturday afternoon, Advik resized the instance from t3.medium to t3.large, which meant a stop and a start. Everything came back up, the health check passed, and Advik went home. At 11 PM the upload failed, and it failed again on Sunday night. On Monday morning the bank called: 1,800 fee payments had not been reconciled, and students were getting reminders for fees they had already paid. The instance had come back with a new public IP, and the bank's firewall had quietly dropped every connection. Getting a new address added to the bank's allow list took two more working days.

![Map of this topic. At the top is a black header node, Elastic IP, pointing to six parts. What it is, a public IPv4 address you keep. Moving and releasing, failover in seconds. Why public IPs change, stop and start. Cost and limits, an hourly fee and 5 per Region. Allocate and associate, with the CLI and Terraform. And interview questions, what they really ask.](../images/aws-elastic-ip/1796033642884-949242272.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Elastic IP Actually Is

> 💡 **In one line**
> 
> An Elastic IP address is a static public IPv4 address that you allocate to your AWS account in one Region and keep until you release it, so you can attach it to an instance, a network interface, a NAT gateway or a Network Load Balancer and move it between them whenever you need.

The key idea is ownership. A normal public IP belongs to the instance's current run and goes back to AWS's pool when the instance stops. An Elastic IP belongs to **your account**. It stays yours whether or not it is attached to anything, until you release it.

Elastic IPs are regional. An address allocated in ap-south-1 can only be used by resources in ap-south-1. They are also IPv4 only; IPv6 addresses in a VPC are already globally unique and do not change on stop and start, so there is no Elastic IP for IPv6.

---

## 2. Why a Normal Public IP Changes

When a subnet has auto assign public IPv4 turned on, every new instance gets a public address from Amazon's pool. That address is released when the instance stops or terminates. Start it again and you get whatever address is free at that moment. A reboot keeps the address, which is why many teams never notice until the first stop and start.

![A running instance with public IP 13.232.18.94 goes through a stop and start, shown in yellow, to resize it to t3.large. Two outcomes follow. With an auto assigned IP, shown in grey, the address is now 3.109.44.12 and the partner firewall blocks the new address. With an Elastic IP, shown in black, the address is still 13.233.112.48 and the partner firewall still allows you.](../images/aws-elastic-ip/1796033643665-758617628.png)

*A reboot keeps the public IP. A stop and start does not, unless it is an Elastic IP.*

| Event | Auto assigned public IP | Elastic IP |
|---|---|---|
| Reboot | Kept | Kept |
| Stop and start (for example a resize) | Released, new one on start | Stays attached |
| Terminate | Released | Disassociated, stays in your account |
| Replace the instance with a new one | New address | Move it to the new instance |
| Private IP of the instance | Unchanged on stop and start | Unchanged on stop and start |

---

## 3. Allocating and Associating With the CLI

Using an Elastic IP is two steps: **allocate** it to your account, then **associate** it with a resource.

```bash
aws ec2 allocate-address --domain vpc \
  --tag-specifications 'ResourceType=elastic-ip,Tags=[{Key=Name,Value=sftp-egress}]'
```

*Allocate a new address in the current Region and tag it, so nobody wonders later what it is for.*

In ap-south-1 the response looks like this; your address will differ.

```plaintext
{
    "PublicIp": "13.233.112.48",
    "AllocationId": "eipalloc-0c5e2a7b91d4f3a10",
    "PublicIpv4Pool": "amazon",
    "NetworkBorderGroup": "ap-south-1",
    "Domain": "vpc"
}
```

```bash
aws ec2 associate-address --instance-id i-0b7e3f19a2c4d5e68 \
  --allocation-id eipalloc-0c5e2a7b91d4f3a10
```

*Attach it to the SFTP instance. Its old auto assigned public IP is released at that moment.*

```plaintext
{
    "AssociationId": "eipassoc-04d9a1c6e2b7f3a85"
}
```

Always use the `AllocationId`, not the IP, in scripts. If an instance has more than one network interface, pass `--network-interface-id` instead of `--instance-id` so the address lands on the right one. To confirm what the outside world sees, run this on the instance itself:

```bash
curl -s https://checkip.amazonaws.com
```

```plaintext
13.233.112.48
```

#### The same in Terraform

```hcl
resource "aws_eip" "sftp" {
  domain = "vpc"

  tags = {
    Name = "sftp-egress"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_eip_association" "sftp" {
  instance_id   = var.sftp_instance_id
  allocation_id = aws_eip.sftp.id
}
```

*prevent_destroy stops a careless terraform destroy from releasing an address a partner has allow listed.*

Keeping the address and the association as separate resources means you can replace the instance without Terraform ever touching the Elastic IP itself.

---

## 4. Moving, Releasing and Recovering

The real power of an Elastic IP is that it can move. If the primary server dies, point the same address at a standby in a few seconds, and clients never learn anything changed.

```bash
aws ec2 associate-address --allocation-id eipalloc-0c5e2a7b91d4f3a10 \
  --instance-id i-0f2a6c8d4e1b3a597 --allow-reassociation
```

*--allow-reassociation lets the call take the address away from the instance that currently holds it.*

```plaintext
{
    "AssociationId": "eipassoc-0a83c5d7e9f1b2c46"
}
```

When you truly no longer need an address, detach it and give it back, because you pay for it either way.

```bash
aws ec2 disassociate-address --association-id eipassoc-0a83c5d7e9f1b2c46
aws ec2 release-address --allocation-id eipalloc-0c5e2a7b91d4f3a10
```

Released an address by mistake? You can ask for that exact address back with `aws ec2 allocate-address --domain vpc --address 13.233.112.48`. It only works if no other AWS account has been given it in the meantime, so treat it as luck, not a plan.

> **Note**
> 
> Never release an Elastic IP that a partner, bank or customer has allow listed until they confirm the new address works. Releasing is instant and usually permanent.

---

## 5. Where Elastic IPs Are Really Used

Attaching an Elastic IP straight to an instance is the simplest use, but often not the best one. Start from the direction of the traffic.

![Decision diagram. A black node asks who needs a fixed IP, starting from the traffic, and splits three ways. Outbound traffic from private servers to a partner leads to a yellow node, a NAT gateway with an Elastic IP. Inbound traffic to a service with many servers behind it leads to a yellow node, an NLB with Elastic IPs, or an ALB with its DNS name. One standalone server such as a bastion or SFTP box leads to a yellow node, an Elastic IP on the instance.](../images/aws-elastic-ip/1796033644357-495380677.png)

*Most fixed IP needs are about outbound allow lists, and a NAT gateway solves those for a whole subnet.*

- **NAT gateway:** every public NAT gateway uses an Elastic IP. All private instances behind it reach the internet from that one address, which is exactly what partner allow lists want.
- **Network Load Balancer:** each zone can take an Elastic IP through subnet mappings, giving a fixed address for a whole fleet.
- **Reverse DNS:** for a mail server, set a PTR record with `aws ec2 modify-address-attribute --allocation-id ... --domain-name mail.example.in` after the forward A record points at the address.

```bash
aws ec2 create-nat-gateway --subnet-id subnet-0a1b2c3d4e5f60718 \
  --allocation-id eipalloc-0c5e2a7b91d4f3a10
```

*A public NAT gateway in a public subnet, using the same Elastic IP the bank already knows.*

---

## 6. Cost and Limits

Since February 2024, AWS charges for every public IPv4 address, whether it is attached to a running instance, a stopped one or nothing at all. The rate is $0.005 per address per hour, about $3.65 a month, which is a little over ₹300. Idle Elastic IPs are pure waste.

| Item | What to know |
|---|---|
| Default quota | 5 Elastic IPs per Region per account; raise it in Service Quotas under EC2-VPC Elastic IPs |
| Scope | One Region; cannot be moved to another Region |
| Charge | Hourly for every public IPv4, attached or idle |
| IPv6 | No Elastic IPs and no public IPv4 charge; addresses already stay fixed |
| Bring your own | BYOIP lets you use your own registered IPv4 range in AWS |

```bash
aws ec2 describe-addresses \
  --query "Addresses[?AssociationId==null].[PublicIp,AllocationId,Tags[?Key=='Name']|[0].Value]" \
  --output text
```

*Find addresses that are allocated but attached to nothing.*

In Advik's account the cleanup found two forgotten ones:

```plaintext
13.233.71.205	eipalloc-0a7f3b9c2d1e4f560	old-staging-bastion
3.111.20.148	eipalloc-0d2c9e8b7a6f51432	None
```

---

## 7. Advik's Fix, Done Properly

1. **Allocate once:** created `sftp-egress` as an Elastic IP with a Name tag and `prevent_destroy` in Terraform.
2. **Tell the bank once:** sent the new address and waited for written confirmation before changing anything else.
3. **Move the job behind NAT:** the SFTP job moved to a private subnet, and a NAT gateway used the Elastic IP, so the instance itself had no public address at all.
4. **Test the path:** ran `curl -s https://checkip.amazonaws.com` from the private instance and saw the Elastic IP.
5. **Clean up:** released the two idle Elastic IPs found by the describe query.
6. **Write it down:** the runbook now says a stop and start is safe, and that the Elastic IP is never released without the bank's sign off.

> 💡 **What changed**
> 
> Two months later Advik replaced the SFTP instance with a new Amazon Linux 2023 image in the middle of a working day. The bank saw nothing, because traffic still left through the same NAT gateway and the same Elastic IP. The nightly upload has not missed a run since.

---

## 8. Common Myths

**✅ Pros**

- Reality: every public IPv4 address is charged by the hour, attached or not.
- Reality: a reboot keeps the public IP; only a stop and start, or a replacement, changes it.
- Reality: an Elastic IP is regional and cannot follow you to another Region.
- Reality: for websites, a load balancer's DNS name is usually better than any fixed IP.

**❌ Cons**

- Myth: Elastic IPs are free as long as they are attached to a running instance.
- Myth: rebooting an instance gives it a new public IP.
- Myth: you can carry an Elastic IP to another Region during a disaster.
- Myth: every production server needs its own Elastic IP.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving a partner an auto assigned public IP | The next stop and start breaks the integration | Use an Elastic IP or a NAT gateway with one |
| Leaving Elastic IPs unattached | Each one costs money every hour | Run the idle address query and release them |
| Releasing an allow listed address | The partner blocks you, and the address may be gone for good | Confirm the replacement first, protect it with prevent_destroy |
| Using the IP instead of the AllocationId in scripts | Scripts break or act on the wrong address | Always pass --allocation-id |
| An Elastic IP on every app server | Hits the quota of 5 and exposes servers directly | Put servers behind a load balancer or NAT gateway |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Elastic IP and why use it? | Static public IPv4 owned by the account, regional, survives stop and start, can move |
| What happens to a public IP on stop and start? | Auto assigned is released and replaced; reboot keeps it; Elastic IP stays |
| Are Elastic IPs free? | No; every public IPv4 is charged hourly since February 2024 |
| Private servers must reach a bank from one IP. How? | NAT gateway in a public subnet with an Elastic IP |
| How do you fail over using an Elastic IP? | associate-address with --allow-reassociation onto a standby |

#### A weak answer and a strong one

> An Elastic IP is a fixed IP that you attach to an EC2 instance so it does not change.

> An Elastic IP is a static public IPv4 address that belongs to my account in one Region until I release it. Auto assigned public IPs are released on stop and start, so I use an Elastic IP whenever someone allow lists our address. For private servers I prefer a NAT gateway with an Elastic IP, and for fleets an NLB with Elastic IPs. Every public IPv4 is billed hourly now, so I also check for idle addresses. Once I fixed a broken bank SFTP integration by moving it behind a NAT gateway with an Elastic IP.

The strong answer explains why the address changes, gives better options than one IP per server, and shows awareness of cost, all of which interviewers look for.

---

## 11. Try This Today

This takes about 20 minutes. Delete everything at the end so the charge stays a few paise.

- **Launch:** a free tier eligible instance in a public subnet with auto assign public IPv4 on. Note its public IP.
- **Stop and start:** it, then compare the public IP. It should have changed, while the private IP stays the same.
- **Allocate and attach:** an Elastic IP with `allocate-address` and `associate-address`, then stop and start again. The address should not change.
- **Check from inside:** run `curl -s https://checkip.amazonaws.com` on the instance and match it to the Elastic IP.
- **Clean up:** disassociate and release the Elastic IP, then terminate the instance, and run the idle address query to confirm nothing is left.

---

## 12. Key Takeaways

- An Elastic IP is a static public IPv4 address that your account owns in one Region until you release it.
- Auto assigned public IPs are released on stop and start; a reboot keeps them; an Elastic IP survives both.
- Move an address in seconds with associate-address and --allow-reassociation.
- For outbound allow lists, use a NAT gateway with an Elastic IP; for fleets, an NLB with Elastic IPs.
- Every public IPv4 address is charged hourly, so release idle Elastic IPs and protect the important ones.
- Next up is **Spot Instances**, which shows how to run EC2 capacity at a large discount and handle the two minute interruption warning safely.
