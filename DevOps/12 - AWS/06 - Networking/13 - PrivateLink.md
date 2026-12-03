# PrivateLink

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-privatelink

Saanvi was a platform engineer at a KYC verification startup in Pune. Fourteen banks and NBFCs called its API to check PAN and Aadhaar details, about 2 million verifications a month. The API ran on ECS in the Mumbai region behind a public load balancer, and every customer reached it over the internet with an IP allowlist. That worked until a large private bank, a contract worth ₹40 lakh a year, sent a security questionnaire with one line in red: *no customer data may cross the public internet*.

The obvious answer was VPC peering, and it failed at once. Nine of the fourteen customers used `10.0.0.0/16`, the same range as Saanvi's VPC, and peering refuses overlapping ranges. Even where ranges were different, the bank's network team said no, because peering opens a route between whole networks in both directions. Each new customer was already taking about three weeks of firewall tickets and allowlist emails. Saanvi needed a way to expose one API, privately, to many accounts, without touching anyone's IP plan.

![Map of this topic. At the top is a black header node, PrivateLink, pointing to six parts. What PrivateLink is, private and one way access. Provider and consumer, with the Network Load Balancer, the endpoint and its network interfaces. Why not peering, because of overlapping ranges and blast radius. Saanvi's bank onboarding, from three weeks to one day. CLI and Terraform, to build both sides. And interview questions, what they really ask.](../images/aws-privatelink/1796033101833-742027100.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PrivateLink Is

> 💡 **In one line**
> 
> AWS PrivateLink lets a consumer VPC reach a specific service in another VPC or account through private IP addresses in its own subnets, with traffic staying on the AWS network and connections allowed in one direction only.

PrivateLink does not join two networks. It publishes **one service**. The provider puts the service behind a **Network Load Balancer** and turns it into an **endpoint service**. The consumer creates an **interface VPC endpoint**, which places an elastic network interface with a private IP in each chosen subnet. Apps call that IP, and AWS carries the traffic to the provider's load balancer.

You already use PrivateLink when you create an interface endpoint for an AWS service such as SQS, Secrets Manager or ECR. The same technology powers SaaS products sold on AWS Marketplace and your own internal services shared across accounts.

---

## 2. Why Not Just Peer the VPCs?

|  | PrivateLink | VPC peering | Transit Gateway | Public internet |
|---|---|---|---|---|
| What gets connected | One service | Two whole VPCs | Many VPCs and VPNs | Anyone with the IP |
| Overlapping CIDRs | Allowed | Not allowed | Not allowed for routing | Not relevant |
| Direction | Consumer to provider only | Both ways | Both ways | Both ways |
| Who manages routes | Nobody, it is an ENI | Both route tables | TGW route tables | Internet gateway or NAT |
| Typical use | SaaS, shared internal APIs | Few trusted VPCs | Hub for large estates | Public websites |
| Cost model | Per endpoint per AZ hour plus per GB | Data transfer only | Per attachment hour plus per GB | Data transfer out |

For Saanvi the first two rows decided it. Overlapping ranges do not matter because the consumer only ever sees its own private IP. And the bank's network team was happy because Saanvi's servers could never open a connection back into the bank's VPC.

---

## 3. How It Works: Provider and Consumer

![Request path through PrivateLink. Top row: the bank app in the consumer VPC, range 10.0.0.0/16, calls the interface endpoint, an elastic network interface with IP 10.0.12.47 in each Availability Zone, highlighted in yellow. The endpoint hands the traffic to PrivateLink on the AWS network, one way, also yellow. Second row: the Network Load Balancer in the provider VPC, which also uses 10.0.0.0/16, forwards to the KYC API targets, ECS tasks listening on port 8443, shown in black.](../images/aws-privatelink/1796033102500-873181431.png)

*Both VPCs use 10.0.0.0/16 and it does not matter. The consumer only talks to its own endpoint IP.*

- **Endpoint service:** the provider side object, with an ID like `vpce-svc-0a1b2c3d4e5f60718` and a service name like `com.amazonaws.vpce.ap-south-1.vpce-svc-0a1b2c3d4e5f60718`.
- **Network Load Balancer:** the front door of the service. A Gateway Load Balancer is used instead when the service is a fleet of firewalls or inspection appliances.
- **Allowed principals:** the AWS accounts, IAM roles or organisation that may create endpoints to the service. Everyone else cannot even connect.
- **Acceptance:** if acceptance is required, each new endpoint waits in `pendingAcceptance` until the provider approves it.
- **Interface endpoint:** the consumer side object, an ENI per Availability Zone with a security group, and DNS names that resolve to those private IPs.
- **Private DNS name:** an optional friendly name such as `kyc.example.com`. The provider proves ownership with a TXT record, then consumers can use the normal hostname.

---

## 4. Building the Provider Side

Saanvi already had an internal NLB in front of the KYC API in two Availability Zones. Turning it into an endpoint service is one command.

```bash
aws ec2 create-vpc-endpoint-service-configuration \
  --network-load-balancer-arns arn:aws:elasticloadbalancing:ap-south-1:111122223333:loadbalancer/net/kyc-api-nlb/5d1e7f3a9b2c4d6e \
  --acceptance-required \
  --query 'ServiceConfiguration.[ServiceId,ServiceName,ServiceState]' \
  --output text
```

*`--acceptance-required` means no endpoint goes live until the provider approves it.*

```plaintext
vpce-svc-0a1b2c3d4e5f60718	com.amazonaws.vpce.ap-south-1.vpce-svc-0a1b2c3d4e5f60718	Available
```

Next, allow the bank's AWS account. Without this step the bank cannot find the service at all.

```bash
aws ec2 modify-vpc-endpoint-service-permissions \
  --service-id vpce-svc-0a1b2c3d4e5f60718 \
  --add-allowed-principals arn:aws:iam::444455556666:root
```

```plaintext
{
    "AddedPrincipals": [
        {
            "PrincipalType": "Account",
            "Principal": "arn:aws:iam::444455556666:root",
            "ServicePermissionId": "sp-0c9d8e7f6a5b43210",
            "ServiceId": "vpce-svc-0a1b2c3d4e5f60718"
        }
    ],
    "ReturnValue": true
}
```

Saanvi then sends the bank only the service name. No CIDR ranges, no public IPs, no firewall rules.

---

## 5. Building the Consumer Side

In the bank's account, the network team creates the endpoint in two private subnets with a security group that allows port 443 from their app servers.

```bash
aws ec2 create-vpc-endpoint \
  --vpc-endpoint-type Interface \
  --vpc-id vpc-0b7c6d5e4f3a21098 \
  --service-name com.amazonaws.vpce.ap-south-1.vpce-svc-0a1b2c3d4e5f60718 \
  --subnet-ids subnet-0aa11bb22cc33dd44 subnet-0ee55ff66aa77bb88 \
  --security-group-ids sg-0123abcd4567ef890 \
  --query 'VpcEndpoint.[VpcEndpointId,State]' \
  --output text
```

```plaintext
vpce-0f9e8d7c6b5a43210	pendingAcceptance
```

Back in the provider account, Saanvi lists waiting connections and accepts the one from the bank.

```bash
aws ec2 describe-vpc-endpoint-connections \
  --filters Name=service-id,Values=vpce-svc-0a1b2c3d4e5f60718 \
  --query 'VpcEndpointConnections[].[VpcEndpointId,VpcEndpointOwner,VpcEndpointState]' \
  --output text
aws ec2 accept-vpc-endpoint-connections \
  --service-id vpce-svc-0a1b2c3d4e5f60718 \
  --vpc-endpoint-ids vpce-0f9e8d7c6b5a43210
```

```plaintext
vpce-0f9e8d7c6b5a43210	444455556666	pendingAcceptance
{
    "Unsuccessful": []
}
```

Once private DNS is enabled on the endpoint, the bank's servers resolve the normal hostname to their own private IPs. From an app server inside the bank's VPC the check looks like this; your IPs will differ.

```bash
dig +short kyc.example.com
curl -s -o /dev/null -w '%{http_code}\n' https://kyc.example.com/health
```

```plaintext
10.0.12.47
10.0.28.112
200
```

---

## 6. The Same Setup in Terraform

After the first two customers, Saanvi moved both sides into Terraform so onboarding became a pull request. The provider owns the first two resources and the consumer owns the last two.

```hcl
resource "aws_vpc_endpoint_service" "kyc" {
  acceptance_required        = true
  network_load_balancer_arns = [aws_lb.kyc.arn]
  allowed_principals         = ["arn:aws:iam::444455556666:root"]
  private_dns_name           = "kyc.example.com"

  tags = {
    Name = "kyc-api"
  }
}

output "service_name" {
  value = aws_vpc_endpoint_service.kyc.service_name
}

resource "aws_security_group" "kyc_endpoint" {
  name   = "kyc-endpoint-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}

resource "aws_vpc_endpoint" "kyc" {
  vpc_id              = var.vpc_id
  service_name        = var.kyc_service_name
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.private_subnet_ids
  security_group_ids  = [aws_security_group.kyc_endpoint.id]
  private_dns_enabled = true
}
```

*Provider: endpoint service on the NLB with an allow list. Consumer: a security group for port 443 and the interface endpoint with private DNS.*

Adding a new customer now means adding one account ARN to `allowed_principals`. The customer runs the consumer half in their own account.

---

## 7. Saanvi's Onboarding, Replayed Properly

![Lifecycle of a PrivateLink connection in two rows. Top row: the provider creates the endpoint service and allows the customer account. The consumer creates an interface endpoint. The endpoint waits in pendingAcceptance while the provider reviews it, shown in yellow. Second row: once accepted the state becomes available, shown in yellow. Private DNS maps kyc.example.com to 10.0 addresses inside the consumer VPC. Finally traffic flows, from consumer to provider only, shown in black.](../images/aws-privatelink/1796033107819-956538270.png)

*Nothing is reachable until the provider allows the account and accepts the endpoint.*

1. **Allow:** add the bank's account ARN to the endpoint service permissions.
2. **Share:** send the service name and the supported Availability Zones, `ap-south-1a` and `ap-south-1b`.
3. **Create:** the bank creates an interface endpoint in matching zones with a security group for port 443.
4. **Accept:** Saanvi checks the account ID against the contract and accepts the connection.
5. **Resolve:** the bank confirms `dig` returns private IPs for `kyc.example.com`.
6. **Verify:** a test call returns 200, and the old internet allowlist entry for that bank is deleted.

The bank's security review passed in one meeting. Within six weeks eleven of the fourteen customers had moved to PrivateLink, and onboarding dropped from three weeks to one working day. The ₹40 lakh contract was signed.

> 💡 **Why the bank said yes**
> 
> The bank's network team did not have to trust Saanvi's whole VPC. They exposed nothing, added no routes and kept their IP plan. Connections could only start from their side, and they could delete the endpoint at any moment to cut access.

> **Note**
> 
> The NLB sees connections coming from PrivateLink, not from the bank's real client IPs. If the API needs to know which customer endpoint a request came from, enable Proxy Protocol v2 on the target group. It carries the source IP and the VPC endpoint ID.

---

## 8. Common Myths

**✅ Pros**

- Reality: PrivateLink works fine when both VPCs use exactly the same CIDR range.
- Reality: the provider can never start a connection into the consumer VPC.
- Reality: it works across accounts, and the provider controls who may connect.
- Reality: it is the same technology behind interface endpoints for AWS services.

**❌ Cons**

- Myth: you must renumber VPCs before two companies can connect privately.
- Myth: PrivateLink opens the consumer network to the provider.
- Myth: it only works inside a single AWS account.
- Myth: PrivateLink is a separate product only big SaaS vendors use.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Endpoint in an AZ the NLB does not cover | Creation fails or that zone gets no service | Match the consumer zones to the provider's zones |
| Endpoint security group with no inbound 443 | Calls time out though DNS looks right | Allow the app port from the client subnets |
| Skipping acceptance required | Any allowed principal goes live without review | Require acceptance for external customers |
| Expecting real client IPs at the targets | Logs and rate limits see NLB addresses | Use Proxy Protocol v2 for source IP and endpoint ID |
| Using an Application Load Balancer as the front | Endpoint service creation fails | Front the service with an NLB, or point the NLB at the ALB |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is PrivateLink? | Private, one way access to one service through an interface endpoint ENI |
| PrivateLink vs VPC peering? | Service level vs network level, overlap allowed, one way vs both ways |
| What does the provider need? | An NLB or GWLB, an endpoint service, allowed principals, optional acceptance |
| How does the consumer use a friendly name? | Private DNS name verified by TXT record, private DNS enabled on the endpoint |
| How do you get the client IP? | Proxy Protocol v2 on the target group, which also carries the endpoint ID |

#### A weak answer and a strong one

> PrivateLink connects two VPCs privately so they do not use the internet.

> PrivateLink exposes one service, not a network. The provider puts it behind an NLB and creates an endpoint service with an allow list. The consumer creates an interface endpoint, which is an ENI with a private IP in its own subnets, so overlapping CIDRs do not matter and the provider cannot connect back. I used it to give fourteen bank customers private access to a KYC API without peering a single VPC.

The strong answer separates service level from network level access, names the parts on each side and finishes with a real use.

---

## 11. Try This Today

This exercise uses an AWS owned service, so you only build the consumer side. An interface endpoint costs roughly a rupee an hour per Availability Zone, which new accounts can cover with free tier credits. Delete it when you finish.

- **List services:** run `aws ec2 describe-vpc-endpoint-services --query 'ServiceNames' --output text --region ap-south-1` and find `com.amazonaws.ap-south-1.sts`.
- **Create:** an interface endpoint for STS in one private subnet of your default VPC with private DNS enabled.
- **Test:** from an EC2 instance in that VPC, run `dig +short sts.ap-south-1.amazonaws.com` and confirm it now returns a private IP.
- **Clean up:** delete the endpoint with `aws ec2 delete-vpc-endpoints --vpc-endpoint-ids` and your endpoint ID.

---

## 12. Key Takeaways

- PrivateLink shares one service privately, not a whole network.
- The provider fronts the service with an NLB and creates an endpoint service with allowed principals.
- The consumer gets an interface endpoint ENI in its own subnets, so overlapping CIDRs are fine.
- Connections are one way, from consumer to provider, which is why security teams approve it quickly.
- Private DNS names, acceptance and Proxy Protocol v2 turn it into a clean SaaS onboarding flow.
- Next up is **VPC Endpoints**, which covers interface and gateway endpoints for AWS services like S3, DynamoDB and ECR, and how they cut NAT gateway bills.
