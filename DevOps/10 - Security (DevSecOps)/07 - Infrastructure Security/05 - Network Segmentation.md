# Network Segmentation

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-network-segmentation

Sia was a platform engineer at a payments startup in Gurugram with about 120 engineers. Everything ran in one AWS VPC, `10.0.0.0/16`, and almost every security group had the same convenient rule: allow all traffic from `10.0.0.0/16`. Even the marketing team's WordPress blog lived in that VPC, two subnets away from the payments database.

One Saturday night an old WordPress plugin gave an attacker a shell on the blog server. Over the next 40 minutes that server made about 2,300 connection attempts across the VPC. It reached an internal admin dashboard with no login and a Redis job queue before Amazon GuardDuty raised a port scan finding and Sia cut the instance off. No card data left, mostly because the database password was strong. But in the follow up PCI DSS assessment, the auditor said something that hurt more: since nothing separated the blog from payments, all 64 servers in the VPC were in audit scope.

The firewall rules were not missing. The network was simply flat. This lesson is about splitting a network into zones so one bad server cannot reach everything, which is exactly what Sia spent the next month doing.

![Map of this topic. A black header node reads Network Segmentation and points to six parts. Why flat networks fail: lateral movement. Microsegmentation: Kubernetes NetworkPolicy. Zones and tiers: public, app, data and admin. Testing the walls: nc, scans and pentests. Cloud building blocks: VPCs, subnets, routes and security groups. Interview questions: what they really ask.](../images/security-devsecops-network-segmentation/1796026722485-733732850.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Segmentation Is

> 💡 **In one line**
> 
> Network segmentation means dividing a network into separate zones with strict rules about which zone may talk to which, on which ports, so that a compromise in one zone cannot spread freely to the others.

In a **flat network**, every machine can reach every other machine on any port. That feels convenient until one machine is compromised. Attackers rarely land on the server they actually want. They land on something weak, like a blog, a test box or a CI runner, and then move sideways. This sideways movement is called **lateral movement**, and segmentation exists to stop it.

Firewalls are the tool. Segmentation is the plan for where to put them. The last lesson taught you how to write a rule. This one teaches you which walls to build.

- **Zone or segment:** a group of systems with the same trust level and purpose, like all databases.
- **Blast radius:** how far an attacker can get from one compromised system.
- **Scope reduction:** keeping sensitive data in a small zone so audits such as PCI DSS cover fewer systems.
- **Microsegmentation:** segmentation down to individual workloads or pods instead of whole subnets.

---

## 2. Zones and Tiers

Most web systems split cleanly into a handful of zones. Write this table for your own system before touching any config.

| Zone | What lives there | Who may connect in | Internet access |
|---|---|---|---|
| Public | Load balancers, NAT gateways | The internet on 443 (and 80 for redirects) | Yes, by design |
| App | API servers, workers, Kubernetes nodes | Only the public zone on the app port | Outbound only, through NAT |
| Data | PostgreSQL, Redis, Elasticsearch | Only named app services on their own ports | None |
| Management | Admin access, CI runners, monitoring | Engineers through audited tools | Restricted |
| Untrusted or shared | Marketing sites, vendor tools, test boxes | Their own users | Yes, but no path into the zones above |

The rule of thumb is simple: traffic flows one step inward at a time. The internet reaches the public zone, the public zone reaches the app zone, and the app zone reaches the data zone. Nothing skips a step, and nothing flows from a less trusted zone into the data zone directly.

---

## 3. Cloud Building Blocks

In AWS, Azure and GCP, segmentation is built from the same handful of pieces.

| Building block | What it separates | AWS name | Azure and GCP names |
|---|---|---|---|
| Separate accounts or projects | Whole environments and teams | AWS accounts under AWS Organizations | Azure subscriptions, GCP projects |
| Virtual network | One isolated address space | VPC | Azure VNet, GCP VPC network |
| Subnet plus route table | Which zones can reach the internet | Subnet, route table, NAT gateway | Subnet with route tables or Cloud NAT |
| Stateful firewall per workload | Which services talk on which ports | Security group | Network security group, VPC firewall rules |
| Private service access | Reaching cloud services without the internet | VPC endpoints | Private Endpoint, Private Service Connect |

Here is how Sia laid out the new design. The blog moved to its own AWS account, the database moved into a subnet with no route to the internet, and SSH was replaced with AWS Systems Manager Session Manager.

![Segmented design, top to bottom. Internet users on HTTPS only reach the public zone, an ALB in 10.0.1.0/24. The public zone reaches the app zone, the payments API in 10.0.10.0/24 highlighted yellow, on 8080 only. Beside the public zone sit two more nodes that point at the app zone: admin access through Session Manager with no SSH, connected by a dashed line labelled audited sessions, and the marketing account with the blog in its own VPC in grey, whose line ends in a cross labelled no path. The app zone reaches the data zone, PostgreSQL with no internet route shown in black, on 5432 only.](../images/security-devsecops-network-segmentation/1796026723272-803207427.png)

*Each zone talks only to the next one inward, on one port.*

#### A data subnet with no internet route

```hcl
resource "aws_subnet" "data_a" {
  vpc_id            = var.vpc_id
  cidr_block        = "10.0.20.0/24"
  availability_zone = "ap-south-1a"
  tags = {
    Name = "data-a"
    Zone = "data"
  }
}

resource "aws_route_table" "data" {
  vpc_id = var.vpc_id
  tags = {
    Name = "data-no-internet"
  }
}

resource "aws_route_table_association" "data_a" {
  subnet_id      = aws_subnet.data_a.id
  route_table_id = aws_route_table.data.id
}

resource "aws_security_group" "db" {
  name        = "payments-db-sg"
  description = "PostgreSQL, reachable only from the payments app"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = var.app_sg_id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}
```

*The route table has only the implicit local route, so the subnet cannot reach the internet. The database accepts 5432 only from members of the app security group.*

Notice what is missing: no `0.0.0.0/0` route, no rule allowing the whole VPC CIDR. Two independent controls, routing and security groups, both say the same thing.

---

## 4. Microsegmentation in Kubernetes

A Kubernetes cluster is a flat network by default. Any pod can reach any other pod in any namespace. **NetworkPolicy** objects fix that, but only if the cluster's network plugin enforces them. Calico and Cilium do, and on Amazon EKS the VPC CNI enforces them once network policy support is turned on. With a plugin that ignores them, the YAML applies cleanly and blocks nothing.

The pattern is the same as in the cloud: deny everything, then allow each needed path. Sia applied this to the `payments` namespace.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: payments
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-ingress-to-api
  namespace: payments
spec:
  podSelector:
    matchLabels:
      app: payments-api
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: ingress-nginx
      ports:
        - protocol: TCP
          port: 8080
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api-to-postgres
  namespace: payments
spec:
  podSelector:
    matchLabels:
      app: postgres
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: payments-api
      ports:
        - protocol: TCP
          port: 5432
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api-egress
  namespace: payments
spec:
  podSelector:
    matchLabels:
      app: payments-api
  policyTypes:
    - Egress
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: postgres
      ports:
        - protocol: TCP
          port: 5432
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

*payments-policies.yaml. An empty `podSelector: {}` selects every pod in the namespace. The DNS rule matters: after a default deny on egress, pods cannot even resolve service names without it.*

![Pod level paths in the payments namespace. The ingress controller in the ingress-nginx namespace reaches the payments-api pods, highlighted yellow and allowed in and out, on port 8080. The payments-api pods reach the postgres pod, shown in black and accepting only the API, on 5432, and reach kube-dns on port 53. A grey report-worker pod with no allow rule tries to reach the postgres pod and is blocked by default deny, shown with a cross.](../images/security-devsecops-network-segmentation/1796026724066-351619741.png)

*Only the arrows written as policy exist. Every other path is dropped.*

```bash
kubectl apply -f payments-policies.yaml
kubectl get networkpolicy -n payments
```

```plaintext
networkpolicy.networking.k8s.io/default-deny-all created
networkpolicy.networking.k8s.io/allow-ingress-to-api created
networkpolicy.networking.k8s.io/allow-api-to-postgres created
networkpolicy.networking.k8s.io/allow-api-egress created
NAME                    POD-SELECTOR       AGE
allow-api-egress        app=payments-api   5s
allow-api-to-postgres   app=postgres       5s
allow-ingress-to-api    app=payments-api   5s
default-deny-all        <none>             5s
```

---

## 5. Testing the Walls

A segmentation design is only a theory until you test it from the wrong side. The quickest check is `nc` from a machine that should be blocked and from one that should be allowed. These outputs come from Ubuntu 24.04 instances with the netcat-openbsd package.

```bash
nc -zv -w 3 10.0.20.15 5432
```

*`-z` only checks the port, `-v` prints the result, `-w 3` gives up after 3 seconds.*

```plaintext
From a payments app server:
Connection to 10.0.20.15 5432 port [tcp/postgresql] succeeded!

From the old reporting server in the shared zone:
nc: connect to 10.0.20.15 port 5432 (tcp) timed out: Operation now in progress
```

A timeout, not a refusal, is the sign of a security group drop. Sia turned these checks into a small test matrix that runs after every network change: for each pair of zones, one connection that must succeed and one that must fail. PCI DSS also expects segmentation to be tested by penetration testing at least once a year, and every six months for service providers.

> **Note**
> 
> Test both directions and both protocols you care about. A wall that blocks TCP 5432 but leaves every port open from the data zone back to the app zone is only half a wall.

---

## 6. Sia's Rebuild, Step by Step

1. **Map real traffic:** turn on VPC Flow Logs for a week and list which services actually talk to which, on which ports.
2. **Draw the zones:** public, app, data, management, plus the blog and vendor tools as untrusted.
3. **Move the untrusted things out:** the blog went to a separate AWS account with its own VPC and no peering.
4. **Rebuild subnets and routes:** data subnets get a route table with no internet route.
5. **Replace the VPC wide rules:** swap every `10.0.0.0/16` rule for security group references, one service at a time.
6. **Segment inside Kubernetes:** default deny NetworkPolicies per namespace, then allow rules per path.
7. **Close SSH:** engineers use Session Manager, which logs every session.
8. **Test and keep testing:** run the nc matrix after every change and book a segmentation pentest.

> 💡 **How the story ended**
> 
> Six weeks later the assessor saw the payments zone in its own subnets, reachable only from the payments API, with no path from the blog account. The audit scope fell from 64 servers to 11. A month after that, a scheduled pentest got a shell on a staging tool and could reach nothing outside its own zone.

---

## 7. Common Myths

**✅ Pros**

- Reality: private IP addresses are not a security boundary; anything inside the VPC can still reach them without rules.
- Reality: segmentation limits damage after a breach, which is when it matters most.
- Reality: a NetworkPolicy only works when the CNI plugin enforces it.
- Reality: zero trust still uses segmentation, combined with identity checks on every request.

**❌ Cons**

- Myth: our servers have private IPs, so they are already isolated.
- Myth: a strong perimeter firewall makes internal segmentation unnecessary.
- Myth: applying a NetworkPolicy always blocks traffic.
- Myth: zero trust means you no longer need network segments.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Allowing the whole VPC CIDR | One compromised server reaches every port in the VPC | Reference specific security groups per path |
| Default deny egress without DNS | Pods cannot resolve names and everything looks broken | Allow UDP and TCP 53 to kube-dns first |
| Putting dev and prod in one VPC | A test box becomes a path into production | Separate accounts or at least separate VPCs |
| Segmenting from a diagram, not real traffic | Hidden dependencies break on day one | Study VPC Flow Logs before writing rules |
| Never testing from the blocked side | A forgotten rule leaves a hole nobody notices | Keep an allowed and a blocked check for each zone pair |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is network segmentation and why does it matter? | Zones with rules between them, lateral movement, blast radius, audit scope |
| How would you segment a three tier app on AWS? | Public, private app and isolated data subnets, route tables, NAT, security group references |
| How do you segment inside Kubernetes? | Default deny NetworkPolicy, allow rules per path, DNS egress, a CNI that enforces them |
| How does segmentation help with PCI DSS? | Isolating the cardholder data environment shrinks scope, and segmentation must be tested |
| How do you verify segmentation works? | Tests from the wrong side with nc or scans, flow logs, regular pentests |

#### A weak answer and a strong one

> Segmentation means using different subnets for different servers so the network is more secure.

> Segmentation means splitting a network into zones and allowing only specific flows between them, so a breach in one zone cannot spread. On AWS I use public, app and data subnets, keep data subnets without an internet route and let the database accept traffic only from the app security group. In Kubernetes I start each namespace with a default deny NetworkPolicy. At my last company this cut our PCI scope from 64 servers to 11, and we test it from the blocked side after every change.

Subnets alone do not segment anything, because by default every subnet in a VPC can route to every other one. The strong answer knows that and talks about the rules and the testing.

---

## 10. Try This Today

About 30 minutes on your laptop, all free.

- **Start a cluster that enforces policies:** `minikube start --cni=calico`.
- **Create two apps:** `kubectl create deployment web --image=nginx` and `kubectl expose deployment web --port=80`, then run a client pod with `kubectl run client --image=busybox:1.36 -it --rm -- sh`.
- **Check the flat network:** inside the client pod, `wget -qO- -T 3 http://web` returns the nginx page.
- **Apply default deny:** apply only the `default-deny-all` policy, with its namespace changed to `default`, and run the same wget. It now fails.
- **Open one path:** write policies that let pods labelled `run=client` send to `app=web` on port 80 and to DNS, and let `app=web` accept that traffic. Run wget again and watch it work.

---

## 11. Key Takeaways

- Segmentation splits a network into zones so a breach in one zone cannot spread through lateral movement.
- Traffic should flow one zone inward at a time: internet, public, app, data.
- In the cloud, combine separate accounts, VPCs, route tables and security group references.
- In Kubernetes, start with a default deny NetworkPolicy, allow each path, and remember DNS.
- A segment only counts once you have tested it from the side that should be blocked.
- Next up is **Encryption at Rest**, which protects the data itself on disks, snapshots and backups, even when every network wall has failed.
