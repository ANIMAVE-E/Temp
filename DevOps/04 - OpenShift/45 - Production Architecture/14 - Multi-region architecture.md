# Multi-region architecture

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-multi-region-architecture

Neel was a platform engineer at an online pharmacy in Pune. Everything ran on one OpenShift cluster in the AWS Mumbai region, spread across three availability zones. Nodes had died before and customers never noticed. Then one Thursday evening a regional networking problem made the load balancers in front of the cluster unreachable for 2 hours and 40 minutes.

The cluster itself was healthy. Pods were running, the database was fine, and dashboards inside the VPC were green. But no customer could reach any of it. About 9,000 orders were lost, worth roughly ₹38 lakh,. The next morning the CTO asked one question: "We paid for three zones. Why did we still go down?" Neel had to explain that zones protect you from a data centre failing, not from a whole region having a bad day. The fix was a second region, and this lesson follows how Neel built it.

![Map of this topic. A black header node reads Multi-region architecture and points to six parts. One cluster per region, zones are not enough. Data across regions, replication and lag. Choosing a pattern, active or passive. Neel's failover drill, Mumbai off and the shop up. Fleet and traffic, RHACM, GitOps and DNS. And interview questions, what they really ask.](../images/openshift-multi-region-architecture/1796022657069-257734060.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Region Means on OpenShift

> 💡 **In one line**
> 
> Multi-region architecture means running your application on separate OpenShift clusters in two or more geographic regions, with global traffic routing and replicated data, so that losing an entire region does not take the service down.

An **availability zone** is one or more data centres inside a region, a few kilometres from its neighbours. A **region** is a whole geographic area, like Mumbai (`ap-south-1`) or Hyderabad (`ap-south-2`) on AWS. Spreading nodes across zones handles a power cut or a flooded hall. It does not help when something shared by the whole region breaks, such as regional networking, a control plane service of the cloud provider, or a bad change rolled out to every zone at once.

On OpenShift the rule is simple: **one cluster per region**. You do not stretch a single cluster from Mumbai to Hyderabad. The control plane stores everything in etcd, and every write must be acknowledged by a majority of etcd members. Put those members far apart and every API call slows down. A network split between regions can also leave neither side with a healthy majority. Separate clusters fail separately, which is the whole point.

> Zones protect you from a building failing. Regions protect you from a city failing.

---

## 2. The Four Building Blocks

Every multi-region OpenShift design comes down to four pieces.

- **Clusters:** one OpenShift cluster per region, each with its own control plane, ingress routers and storage.
- **Fleet management:** a way to deploy the same apps and policies to every cluster. Red Hat Advanced Cluster Management (RHACM) plus OpenShift GitOps (Argo CD) is the usual pair.
- **Global traffic:** something above the clusters that decides which region a user reaches. Usually DNS with health checks, such as Amazon Route 53, Azure Traffic Manager, Cloudflare load balancing or an F5 global load balancer.
- **Data:** a plan for databases, queues and files. This is the hardest part, because data has to be copied between regions and copying takes time.

![Neel's multi-region layout. At the top, users across India open shop.example.in. That points to a Route 53 failover record with a health check every 10 seconds, highlighted in yellow. Route 53 sends traffic to ocp-mumbai, the primary cluster in ap-south-1, and has a dashed path labelled only if Mumbai fails to ocp-hyderabad, the warm standby in ap-south-2. Mumbai uses the yellow PostgreSQL primary, which takes all writes and sends async replication to the PostgreSQL standby used by Hyderabad, which stays read only until promoted.](../images/openshift-multi-region-architecture/1796022658567-583515450.png)

*Two independent clusters, one DNS name above them, and data flowing one way between regions.*

---

## 3. Choosing a Pattern

Not every app needs the most expensive design. The pattern you pick sets your recovery time, your cost and how much your developers must change.

| Pattern | What runs in region two | Typical failover time | Cost | Main catch |
|---|---|---|---|---|
| Active active | Full capacity, serving users all the time | Seconds to a minute | About 2x | Writes from both regions need a database built for it |
| Active passive (warm standby) | Same apps at small scale, database replica | A few minutes | 1.3x to 1.6x | Standby must be tested or it quietly rots |
| Pilot light | Cluster and database replica, apps scaled to zero | 15 to 60 minutes | 1.1x to 1.3x | Scaling up under stress is slow and risky |
| Backup and restore | Nothing until disaster, only backups | Hours | Lowest | That is disaster recovery, not multi-region |

Neel picked **active passive**. The storefront and APIs are stateless and run in both clusters, with two replicas in Hyderabad instead of twelve. The orders database is PostgreSQL, which accepts writes in only one place, so a true active active setup would have meant rewriting the data layer. That can come later.

---

## 4. Managing the Fleet With RHACM and GitOps

Two clusters configured by hand will drift apart within a month. Neel installed RHACM on a small hub cluster and imported both regional clusters. The hub sees them as `ManagedCluster` objects.

```bash
oc login https://api.ocp-hub.example.in:6443
oc get managedclusters
oc label managedcluster ocp-mumbai region=ap-south-1 tier=prod
oc label managedcluster ocp-hyderabad region=ap-south-2 tier=prod
```

*List the clusters the hub manages, then label them so placement rules can select them.*

On the RHACM hub the output looks like this; your names and ages will differ.

```plaintext
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                           JOINED   AVAILABLE   AGE
local-cluster   true           https://api.ocp-hub.example.in:6443            True     True        61d
ocp-hyderabad   true           https://api.ocp-hyderabad.example.in:6443      True     True        9d
ocp-mumbai      true           https://api.ocp-mumbai.example.in:6443         True     True        58d
```

A `Placement` picks clusters by label. An Argo CD `ApplicationSet` then reads that decision and creates one Argo CD Application per chosen cluster. The `acm-placement` ConfigMap is created when RHACM is connected to OpenShift GitOps with a `GitOpsCluster` resource.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: storefront-placement
  namespace: openshift-gitops
spec:
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchLabels:
            tier: prod
---
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: storefront
  namespace: openshift-gitops
spec:
  generators:
    - clusterDecisionResource:
        configMapRef: acm-placement
        labelSelector:
          matchLabels:
            cluster.open-cluster-management.io/placement: storefront-placement
        requeueAfterSeconds: 180
  template:
    metadata:
      name: "storefront-{{name}}"
    spec:
      project: default
      source:
        repoURL: https://github.com/example/shop-gitops.git
        targetRevision: main
        path: "storefront/overlays/{{name}}"
      destination:
        server: "{{server}}"
        namespace: shop
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
```

*Every cluster labelled tier=prod gets the storefront, with its own Kustomize overlay for replica counts.*

The overlay folders are where the regions differ: `overlays/ocp-mumbai` sets 12 replicas, `overlays/ocp-hyderabad` sets 2 with an autoscaler allowed to grow to 12. Everything else is identical by design.

---

## 5. Sending Users to the Right Region

Each cluster has its own wildcard domain, like `*.apps.ocp-mumbai.example.in`. Customers should never see that. Neel created a Route with the public name `shop.example.in` on both clusters, so either router will accept that traffic.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: storefront-public
  namespace: shop
spec:
  host: shop.example.in
  to:
    kind: Service
    name: storefront
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*The same Route lives in Git and lands on both clusters. Each router also needs a valid certificate for shop.example.in, for example from the cert-manager Operator.*

Above the clusters sits a Route 53 failover record. The primary answer points to the Mumbai router's load balancer and has a health check. The secondary answer points to Hyderabad and is only returned when the primary is unhealthy. The health check calls each cluster's default route for the app, which ends in a `/healthz` endpoint that also checks the database connection.

```hcl
resource "aws_route53_health_check" "mumbai" {
  fqdn              = "storefront-shop.apps.ocp-mumbai.example.in"
  port              = 443
  type              = "HTTPS"
  resource_path     = "/healthz"
  request_interval  = 10
  failure_threshold = 3
}

resource "aws_route53_record" "shop_primary" {
  zone_id         = var.zone_id
  name            = "shop.example.in"
  type            = "CNAME"
  ttl             = 60
  records         = [var.mumbai_router_lb]
  set_identifier  = "mumbai"
  health_check_id = aws_route53_health_check.mumbai.id

  failover_routing_policy {
    type = "PRIMARY"
  }
}

resource "aws_route53_record" "shop_secondary" {
  zone_id        = var.zone_id
  name           = "shop.example.in"
  type           = "CNAME"
  ttl            = 60
  records        = [var.hyderabad_router_lb]
  set_identifier = "hyderabad"

  failover_routing_policy {
    type = "SECONDARY"
  }
}
```

*Three failed checks 10 seconds apart mark Mumbai unhealthy. A 60 second TTL keeps clients from caching the old answer for long.*

You can see which cluster DNS is pointing at with `dig`. From a laptop in Pune on a normal day the answer looks like this:

```bash
dig +short shop.example.in
```

```plaintext
router-default-a1b2c3d4e5.elb.ap-south-1.amazonaws.com.
13.234.118.42
3.110.45.207
```

> **Note**
> 
> For active active you would switch to latency based routing, so users in the south reach Hyderabad and users in the west reach Mumbai. The OpenShift side stays the same. Only the DNS policy and the data layer change.

---

## 6. The Hard Part: Data Across Regions

Moving pods is easy. Moving data is where multi-region projects succeed or fail. Copying a write to another region adds tens of milliseconds. You must choose between waiting for that copy (slower writes) or not waiting (possible data loss in a disaster).

| Data type | Common approach | What you accept |
|---|---|---|
| Relational database | Async streaming replica in region two, promoted on failover | A few seconds of recent writes may be lost |
| Globally distributed SQL | CockroachDB or YugabyteDB spread across regions | Higher write latency, new operational skills |
| Kafka topics | MirrorMaker 2 with Streams for Apache Kafka | Consumers need offset handling after failover |
| User sessions | Signed tokens, or a replicated Redis | Logins survive failover only if planned |
| Files and images | Object storage with cross region replication | New uploads may lag by minutes |

Neel ran PostgreSQL with an operator, with a standby cluster in Hyderabad that streams changes from Mumbai. The number that matters is **replication lag**, because that is how much data could be lost. On the primary:

```bash
psql -h orders-primary.shop.svc -U postgres -c "SELECT application_name, state, replay_lag FROM pg_stat_replication;"
```

```plaintext
 application_name |   state   |   replay_lag
------------------+-----------+-----------------
 orders-hyderabad | streaming | 00:00:01.284519
(1 row)
```

A lag of about one second means a sudden loss of Mumbai would cost roughly one second of orders. Neel put an alert on this number at 30 seconds, because a growing lag silently makes the standby useless.

---

## 7. Neel's Failover Drill

A standby that has never taken traffic is a hope, not a plan. Six weeks after the outage, Neel ran a planned drill on a Sunday at 7 AM, the quietest hour.

![Failover flow in two rows. First row: the health check fails, three checks 10 seconds apart. Route 53 then answers with Hyderabad's router, highlighted in yellow. Clients reconnect after the 60 second TTL. Second row: the standby scales up as the HPA adds pods. The standby database is promoted and writes resume, highlighted in yellow. The final black node says the shop is back in about 6 minutes.](../images/openshift-multi-region-architecture/1796022663905-487274844.png)

*What happens, in order, when the Mumbai region stops answering.*

1. **Announce:** post the drill window in the incident channel and freeze deployments.
2. **Check lag:** confirm `replay_lag` is under 5 seconds before starting.
3. **Break Mumbai on purpose:** scale the Mumbai storefront to zero so `/healthz` fails, exactly as an outage would look to Route 53.
4. **Watch DNS flip:** after about 30 seconds the health check turns unhealthy and `dig` returns the Hyderabad load balancer.
5. **Promote the database:** run the operator's documented promote step on the Hyderabad standby and point the app's database Secret at it.
6. **Let it scale:** the autoscaler takes Hyderabad from 2 to 10 storefront pods as traffic arrives.
7. **Measure and write down:** time to first successful order, orders lost, and every surprise.

The first drill took 11 minutes, mostly because the database promote step was a wiki page nobody had run. The third drill took 6 minutes with zero lost orders. Neel also learned that failing back is a second project: Mumbai has to be rebuilt as a fresh standby of Hyderabad before traffic moves home.

> 💡 **What changed**
> 
> The pods, images and code were the same as before the outage. What changed was that a whole region became just another thing that can fail, with a tested path around it: separate clusters, one GitOps source, health checked DNS and a measured replication lag.

---

## 8. Common Myths

**✅ Pros**

- Reality: three zones survive a data centre failure, but a region wide problem still takes you down.
- Reality: the standard OpenShift pattern is one cluster per region, tied together by RHACM and GitOps.
- Reality: most teams start with active passive and only go active active when the data layer allows it.
- Reality: DNS failover works well when health checks are honest and TTLs are short.

**❌ Cons**

- Myth: three availability zones already make you multi-region.
- Myth: you can stretch one cluster across regions to keep things simple.
- Myth: multi-region always means active active everywhere.
- Myth: DNS based failover is too slow to be useful.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Configuring the second cluster by hand | It drifts and fails on the day you need it | Deploy both from the same Git repo with ApplicationSets |
| Health check on a static page | DNS keeps sending users to a region whose database is down | Make /healthz check real dependencies |
| Long DNS TTLs like 3600 seconds | Clients keep hitting the dead region for an hour | Use 30 to 60 seconds on failover records |
| Ignoring replication lag | Failover loses far more data than expected | Alert on lag and check it before every drill |
| Forgetting certificates and secrets | The standby router serves the wrong certificate | Manage certs and secrets for both clusters the same way |
| Never testing failback | Traffic is stuck in region two for weeks | Plan and drill the return trip too |

---

## 10. Interview Questions on This Topic

Senior platform and SRE interviews often become a design discussion around these.

| Question | What a strong answer includes |
|---|---|
| Why not stretch one OpenShift cluster across regions? | etcd quorum, latency on every write, split brain risk, blast radius |
| Zones versus regions? | Zones handle a data centre failure, regions handle a regional failure |
| How do you keep two clusters identical? | RHACM Placement, OpenShift GitOps ApplicationSets, overlays only for scale |
| How does traffic fail over? | Health checked DNS, short TTLs, honest health endpoints |
| What is the hardest part? | Data: replication lag, promotion, write conflicts, failback |

#### A weak answer and a strong one

> We would deploy the app in two regions and put a load balancer in front so traffic goes to whichever is up.

> I run one OpenShift cluster per region, because stretching etcd across regions hurts latency and risks split brain. RHACM and an ApplicationSet deploy the same Git state to both. Route 53 failover with a 10 second health check and a 60 second TTL moves users. PostgreSQL streams to a standby in the second region, we alert when lag passes 30 seconds, and we drill failover quarterly. Our last drill took 6 minutes with no lost orders.

The strong answer explains why one cluster per region, covers traffic and data separately, and ends with a measured result.

---

## 11. Try This Today

You can practise the core idea, one Git source and two clusters, on a laptop for free in about 30 minutes.

- **Create two clusters:** install kind and run `kind create cluster --name mumbai` and `kind create cluster --name hyderabad`.
- **Deploy to both:** apply the same Deployment with `kubectl --context kind-mumbai apply -f app.yaml` and again with `--context kind-hyderabad`.
- **Break one:** run `kind delete cluster --name mumbai` and confirm the Hyderabad copy still answers with `kubectl --context kind-hyderabad get pods`.
- **Go further:** install Argo CD in one cluster, register the other with `argocd cluster add`, and replace the manual applies with an ApplicationSet.

---

## 12. Key Takeaways

- Zones protect against a data centre failing; only a second region protects against a regional failure.
- Run one OpenShift cluster per region and never stretch etcd across regions.
- RHACM Placement plus OpenShift GitOps ApplicationSets keep every cluster on the same Git state.
- Health checked DNS with short TTLs moves users between regions in minutes.
- Data is the hard part: watch replication lag and practise promotion and failback.
- Next up is **Disaster recovery architecture**, which covers RTO and RPO, etcd and OADP backups, and ODF Regional DR for when a whole cluster is lost.
