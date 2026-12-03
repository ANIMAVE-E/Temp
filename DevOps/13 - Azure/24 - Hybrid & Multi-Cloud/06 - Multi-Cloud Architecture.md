# Multi-Cloud Architecture

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-multi-cloud-architecture

Advik was the lead SRE at an edtech company in Bengaluru. Everything ran on Azure in Central India: 38 services on AKS, Azure Database for PostgreSQL and a monthly bill of about ₹14 lakh. On board exam result day, about 9 lakh students tried to open the results page in the first hour. Last year, right in that hour, a networking fault in the region made the site unreachable for 2 hours and 10 minutes. The story reached the newspapers.

The week after, the leadership team asked for something that sounded simple: run everything active active on Azure and AWS, so it never happens again. The company had just bought a test prep startup that already ran on AWS, so an AWS account and a small AWS team existed. Advik priced the request properly. Two way database replication for 38 services, two copies of everything and double the tooling would take the bill to roughly ₹31 lakh a month, and add a lot of new ways to fail. Advik needed a design that protected result day without doubling everything.

![Map of this topic. A black header node reads Multi-Cloud Architecture and points to six parts. Honest reasons, and bad ones. Connecting clouds, VPN and interconnect. Four patterns, from partitioned to active active. DNS failover with Traffic Manager. A portable platform with Kubernetes and Terraform. And interview questions, what they really ask.](../images/azure-multi-cloud-architecture/1796034456958-896519847.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Cloud Architecture Means

> 💡 **In one line**
> 
> Multi-cloud architecture is a deliberate design where workloads run on two or more public cloud providers, with clear rules for which workload lives where, how the clouds connect, how identity and operations are shared, and what happens when one provider fails.

The key word is *deliberate*. Many companies are multi-cloud by accident: one team picked AWS, another picked Azure, an acquisition brought Google Cloud. That is not an architecture, it is sprawl. A real multi-cloud architecture has a written reason for every workload that is not on the main cloud.

It is different from **hybrid**, which mixes your own data centre with a cloud. Most real estates end up both hybrid and multi-cloud, which is why Azure Arc, covered earlier in this module, can manage servers and Kubernetes clusters in AWS and Google Cloud as well.

---

## 2. Honest Reasons and Bad Reasons

| Reason | Honest or not? | Why |
|---|---|---|
| An acquired company already runs on another cloud | Honest | Moving it may cost more than running it |
| One service is clearly better elsewhere, like BigQuery for analytics | Honest | A real product gap, kept to that workload |
| Regulator or customer asks for provider concentration risk to be addressed | Honest | Needs a tested exit or standby plan |
| "Avoid lock in" with no exit plan | Weak | You pay the cost of two clouds and still use neither well |
| "Survive a region outage" | Usually wrong tool | A second region in the same cloud is cheaper and simpler |
| Negotiate a better discount | Weak on its own | Commitments shrink when spend is split |

Advik's result day outage was a regional fault. The cheapest fix for that alone is a second Azure region. The second cloud made sense only because the AWS account and team already existed and the board wanted the results page to survive even a provider wide problem, such as a global identity or control plane incident.

---

## 3. Four Patterns

| Pattern | What it means | Extra cost | Complexity |
|---|---|---|---|
| Partitioned | Each workload lives on one cloud, chosen per workload | Low | Low to medium |
| Warm standby | Critical apps run small in a second cloud, scaled up on failover | Medium | Medium |
| Active active | The same app serves live traffic from both clouds at once | High | Very high, mainly data |
| Cloud agnostic everything | Only lowest common denominator services everywhere | Hidden | High, and slower delivery |

![Decision flow from top to bottom. A black start node asks why a second cloud, write the real reason. Next: best service per workload, or an acquired team? If yes, the answer is partitioned, each app on one cloud, in yellow. If no, the next question is must you survive a provider outage, not just a region? If yes, warm standby for critical apps only, in yellow. If no, stay single cloud and use two regions, in grey.](../images/azure-multi-cloud-architecture/1796034457669-651572190.png)

*Most teams land on partitioned plus a warm standby for a few critical apps.*

Active active across clouds is hard because of data, not compute. Two databases in two clouds accepting writes need conflict handling, and every write pays cross cloud latency. Advik's results data was different: it is published once and then only read, which makes a standby copy easy to keep in sync.

---

## 4. Keeping the Platform Portable

Portability lives in a few layers you choose on purpose: containers, Kubernetes manifests, a registry both clouds can pull from, and Terraform for each cloud's own resources. Here is the results API Deployment that runs unchanged on AKS and EKS.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  labels:
    app: results-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: ghcr.io/acmelearn/results-api:2.14.0
          ports:
            - containerPort: 8080
          env:
            - name: CLOUD
              valueFrom:
                configMapKeyRef:
                  name: cloud-settings
                  key: cloud
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*results-api.yaml: the only cloud specific value comes from a ConfigMap that differs per cluster.*

```bash
kubectl config get-contexts
kubectl --context aks-ci-prod apply -f results-api.yaml
kubectl --context eks-mum-standby apply -f results-api.yaml
```

*The same file goes to both clusters. The pipeline does this, not a person.*

On Advik's laptop the contexts look like this; your names will differ.

```plaintext
CURRENT   NAME              CLUSTER                                                       AUTHINFO                                                      NAMESPACE
*         aks-ci-prod       aks-ci-prod                                                   clusterUser_rg-results-prod_aks-ci-prod                       results
          eks-mum-standby   arn:aws:eks:ap-south-1:123456789012:cluster/eks-mum-standby   arn:aws:eks:ap-south-1:123456789012:cluster/eks-mum-standby   results
```

- **Keep per cloud:** networking, managed databases, IAM and load balancers. Write them in Terraform with the azurerm and aws providers, in separate state files per cloud.
- **Keep shared:** container images, Kubernetes manifests, CI pipelines, observability with OpenTelemetry, and identity from one provider.
- **Manage centrally:** attach EKS to Azure Arc enabled Kubernetes if you want one inventory and one policy view.

---

## 5. Connecting the Clouds

Private traffic between clouds needs a network path and an IP plan with no overlaps. Advik used 10.20.0.0/16 for Azure and 10.40.0.0/16 for AWS.

| Option | How it works | Good for |
|---|---|---|
| Public endpoints with TLS | Services call each other over the internet with mutual auth | Low volume APIs |
| Site to site VPN | Azure VPN Gateway to an AWS Site to Site VPN connection, two IPsec tunnels, BGP optional | Most teams, up to a few Gbps |
| Private interconnect | ExpressRoute and AWS Direct Connect meet at a partner such as Equinix or Megaport | High, steady traffic and predictable latency |

> **Note**
> 
> Every GB that leaves a cloud is billed as egress. Design so chatty services and their databases stay in the same cloud, and only small, deliberate flows cross the line.

---

## 6. DNS Failover with Traffic Manager

**Azure Traffic Manager** is a DNS based load balancer. With the *Priority* routing method it sends every user to endpoint 1 while health probes pass, and to endpoint 2 when they fail. Endpoints can be Azure resources or *external* endpoints such as an AWS load balancer.

```hcl
provider "azurerm" {
  features {}
}

variable "aws_alb_dns" {
  type    = string
  default = "alb-results-1234567890.ap-south-1.elb.amazonaws.com"
}

data "azurerm_public_ip" "aks_ingress" {
  name                = "pip-aks-ingress"
  resource_group_name = "rg-results-prod"
}

resource "azurerm_traffic_manager_profile" "results" {
  name                   = "tm-results-acmelearn"
  resource_group_name    = "rg-results-prod"
  traffic_routing_method = "Priority"

  dns_config {
    relative_name = "results-acmelearn"
    ttl           = 30
  }

  monitor_config {
    protocol                     = "HTTPS"
    port                         = 443
    path                         = "/healthz"
    interval_in_seconds          = 30
    timeout_in_seconds           = 10
    tolerated_number_of_failures = 3
  }
}

resource "azurerm_traffic_manager_azure_endpoint" "primary" {
  name               = "azure-centralindia"
  profile_id         = azurerm_traffic_manager_profile.results.id
  target_resource_id = data.azurerm_public_ip.aks_ingress.id
  priority           = 1
}

resource "azurerm_traffic_manager_external_endpoint" "standby" {
  name       = "aws-mumbai"
  profile_id = azurerm_traffic_manager_profile.results.id
  target     = var.aws_alb_dns
  priority   = 2
}
```

*Priority routing: Azure first, the AWS load balancer only when Azure fails 3 probes in a row. The public IP needs a DNS name label to be an Azure endpoint.*

The domain `results.acmelearn.in` is a CNAME to `results-acmelearn.trafficmanager.net`. With a 30 second interval, 3 tolerated failures and a 30 second TTL, a switch takes about two minutes on Microsoft's side, plus whatever extra time resolvers cache answers.

![Failover flow in two rows. First row: students resolve results.acmelearn.in, then Traffic Manager with priority routing, highlighted in yellow, then a health probe to /healthz that fails 3 times. Second row: the DNS answer switches to the AWS load balancer, also yellow, and the final outcome in black, students are served from EKS Mumbai about 4 minutes later.](../images/azure-multi-cloud-architecture/1796034458334-746593831.png)

*Traffic Manager never carries the traffic. It only changes which address DNS hands out.*

```bash
az network traffic-manager endpoint list \
  --resource-group rg-results-prod \
  --profile-name tm-results-acmelearn \
  --query "[].{name:name, priority:priority, status:endpointMonitorStatus}" -o table

dig +short results.acmelearn.in
```

*Check probe status, then see what DNS hands out right now.*

During the failover drill the output looked like this; addresses will differ.

```plaintext
Name                Priority    Status
------------------  ----------  --------
azure-centralindia  1           Degraded
aws-mumbai          2           Online

results-acmelearn.trafficmanager.net.
alb-results-1234567890.ap-south-1.elb.amazonaws.com.
13.234.112.58
13.126.45.201
```

---

## 7. Advik's Design, Replayed Properly

1. **Write the reason:** the results page must survive a provider wide failure on result day. Nothing else moves.
2. **Pick the pattern:** partitioned for the AWS test prep product, warm standby only for the results API.
3. **Make it portable:** images in one registry, the same manifests on AKS and a small EKS cluster in Mumbai.
4. **Copy the data:** results are published once, so a job exports them to S3 and the AWS copy is read only.
5. **Route by DNS:** Traffic Manager priority routing with Azure first and the AWS load balancer second.
6. **Drill it:** fail the Azure endpoint on purpose a week before every result day and time the switch.

The extra cost was about ₹1.6 lakh a month instead of ₹17 lakh. This year, during result day, a bad network change in Azure broke the primary ingress for 40 minutes. Traffic Manager marked it Degraded, DNS switched, and students were reading results from EKS Mumbai about 4 minutes after the first failed probe. Most of them never noticed.

> 💡 **What changed**
> 
> Advik did not copy everything into a second cloud. The design moved only the one workload whose failure mattered most, chose data that was easy to keep in sync, and proved the failover with drills.

---

## 8. Common Myths

**✅ Pros**

- Reality: a second region in one cloud handles most outages more cheaply.
- Reality: portability comes from containers, Terraform and one identity, not avoiding managed services.
- Reality: compute moves easily; data and its egress cost are the hard part.
- Reality: an untested failover is a guess; drills turn it into a plan.

**❌ Cons**

- Myth: you need two clouds to survive a regional outage.
- Myth: multi-cloud means never using a provider's managed services.
- Myth: once apps are on Kubernetes, moving clouds is free.
- Myth: having a standby in another cloud is enough by itself.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Overlapping CIDR ranges in both clouds | VPN routing breaks and needs NAT hacks | Plan non overlapping ranges before building anything |
| Chatty services split across clouds | High latency and a big egress bill | Keep a service and its data in one cloud |
| Standby certificate missing the real hostname | Failover works but browsers show TLS errors | Issue the same hostname certificate on both sides |
| Long DNS TTL like 3600 seconds | Users keep hitting the dead endpoint for an hour | Use a short TTL such as 30 to 60 seconds |
| Never testing the standby | It fails on the one day it is needed | Run timed failover drills on a schedule |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When does multi-cloud make sense? | Acquisitions, product gaps, concentration risk; not region outages alone |
| Multi-cloud versus hybrid? | Several public clouds versus cloud plus your own data centre |
| Why is active active across clouds hard? | Data consistency, write conflicts, latency, egress cost |
| How do you fail over between clouds? | DNS based routing like Traffic Manager or Route 53, health probes, TTL, drills |
| What do you keep portable? | Containers, manifests, Terraform, CI, OpenTelemetry, one identity provider |

#### A weak answer and a strong one

> Multi-cloud is good because it avoids vendor lock in, so we should run everything on all clouds.

> I start from the reason. For region failures I use a second region in the same cloud. For our results page we needed to survive a provider wide incident, so I put only that read heavy API on a warm standby in EKS, kept the data read only and used Traffic Manager priority routing. Drills showed a switch in about 4 minutes, at about a tenth of the active active cost.

The strong answer rejects the blanket approach, picks a pattern for a clear reason and backs it with measured numbers.

---

## 11. Try This Today

- **Two endpoints:** deploy a tiny static site on Azure App Service free tier and a second copy on an AWS free tier instance or S3 website, each with a `/healthz` page.
- **Route them:** create a Traffic Manager profile with Priority routing, the Azure app as priority 1 and the AWS address as an external endpoint at priority 2.
- **Break it:** stop the Azure app, watch the endpoint go Degraded with `az network traffic-manager endpoint list` and run `dig` until the answer changes. Time it.
- **Clean up:** delete the resource group and the AWS resources so nothing keeps billing.

---

## 12. Key Takeaways

- Multi-cloud should be a deliberate choice with a written reason for every workload off the main cloud.
- A second region in one cloud is the cheaper fix for regional outages.
- Partitioned and warm standby cover most real needs; active active is mainly a data problem.
- Keep containers, manifests, Terraform and identity portable, and keep chatty data in one cloud.
- DNS failover with Traffic Manager works only with short TTLs, matching certificates and regular drills.
- Next up is **Identity Across Clouds**, which shows how one identity provider can give people and pipelines access to Azure, AWS and Google Cloud without stored keys.
