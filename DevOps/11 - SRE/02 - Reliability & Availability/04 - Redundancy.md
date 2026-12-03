# Redundancy

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-redundancy

Veer was the only SRE at a payroll software company in Pune. About 1,800 small and mid sized businesses ran their monthly salary processing on its platform, and the architecture diagram on the wiki looked reassuring: two application servers behind a load balancer, a database with a standby, and a big label that said *fully redundant*. Nobody had ever questioned it.

On the morning of the 1st, salary day, traffic climbed to 9,000 requests a minute, as it did every month. At 10:05 AM the host under one of the two app servers failed and the instance vanished. The second server took the whole load, but each server had only ever been tested at about 5,500 requests a minute. CPU hit 100%, health checks started timing out, and the load balancer pulled the survivor out too. For 47 minutes nobody could run payroll. Salary credits for roughly 2.1 lakh employees slipped by half a day, and the company paid ₹6 lakh in service credits. In the review, the CTO pointed at the wiki and asked how a fully redundant system could go fully down. Veer had to admit the truth: they had two of everything, but they did not have a spare of anything.

![Map of this topic. A black header node says Redundancy and points to six parts. What redundancy is, spares that take over. N+1, N+2 and 2N, how many spares. The maths, when two beats one. Redundancy on Kubernetes, replicas, zones and PDBs. Redundancy at work, Veer's salary day outage. And interview questions, what they really ask.](../images/sre-redundancy/1796026638137-507288411.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Redundancy Actually Means

> 💡 **In one line**
> 
> Redundancy means running extra copies of a component, beyond what the load needs, so that when one copy fails another one takes over without users noticing.

The key words are **beyond what the load needs**. Two servers are not redundant if the traffic needs both of them. They are simply a system with two single points of failure instead of one. Real redundancy is spare capacity that sits ready, plus a way to shift work onto it automatically.

Redundancy is one ingredient of high availability, not the whole recipe. You also need health checks to detect failure, automatic switching, and copies that fail independently. Without those, a spare is just an idle machine.

- **Active redundancy:** every copy serves traffic all the time, like three app servers behind one load balancer.
- **Passive redundancy:** a standby copy waits and only takes over on failure, like an RDS Multi AZ standby.
- **Data redundancy:** the same data stored more than once, like RAID mirrors, database replicas or S3 storing objects across multiple Availability Zones.

---

## 2. N, N+1, N+2 and 2N

**N** is the number of units you need to carry peak load. Everything above N is a spare.

| Level | What it means | Survives | Typical use |
|---|---|---|---|
| N | Exactly enough for peak, no spare | Nothing | Dev and test environments |
| N+1 | One spare unit beyond peak need | One failure | Most stateless web and API tiers |
| N+2 | Two spares beyond peak need | One failure during maintenance | Critical services, patching windows |
| 2N | A full second copy of everything | Loss of an entire side | Data centre power, payment cores |
| 2N+1 | Two full copies plus one spare | A side lost plus one more fault | Very high stakes systems |

For Veer's payroll API the maths was simple. Peak was 9,000 requests a minute and one server could safely handle about 5,500. So N was 9,000 divided by 5,500, rounded up, which is 2. Two servers meant the system was at **N**, not N+1. The fix was a third server, spread so that each one sits in a different Availability Zone.

![Load diagram from top to bottom. A black node shows the salary day peak of 9,000 requests a minute. It splits across three servers, in ap-south-1a, 1b and 1c, each taking 3,000 a minute. The server in 1a is grey and a dashed arrow labelled fails points to a yellow node: load shifts to 4,500 a minute each on the two survivors. That leads to a black outcome node: still under the 5,500 limit, users notice nothing.](../images/sre-redundancy/1796026638855-742191139.png)

*N+1 in practice: losing any one server still leaves the rest below their safe limit.*

> **Note**
> 
> N+2 exists because failures do not wait for convenient moments. If one server is down for patching and another fails, N+1 leaves you at N with zero margin.

---

## 3. The Maths: When Two Really Beats One

If one server is available 99.5% of the time, it is down 0.5% of the time. If two independent servers each fail 0.5% of the time, the chance both are down together is 0.005 times 0.005, which is 0.000025. So the pair is available 99.9975% of the time. The general formula for n parallel copies is `1 minus (1 minus A) to the power n`.

That beautiful number depends on one word: **independent**. Real failures are often correlated. Two servers on the same physical host, in the same Availability Zone, behind the same switch, running the same buggy release or sharing the same expired certificate can all fail together. Then the real availability is far closer to a single server.

Any shared component in series also drags the total down. If both servers depend on one NAT gateway path available 99.9% of the time, the combined figure becomes 0.999975 times 0.999, about 99.90%. The shared part sets the ceiling.

> 💡 **The question to ask**
> 
> For every pair of copies, ask: what single event takes out both of them? A zone outage, a bad config push, a shared database, one person with admin rights. Each answer is a correlated failure that your redundancy does not cover.

---

## 4. Redundancy at Every Layer

A system is only as redundant as its least redundant layer. Walk the stack from the bottom up.

| Layer | How redundancy is added | Common gap |
|---|---|---|
| Power | Dual power supplies, two feeds, UPS and generator | Both supplies plugged into one strip |
| Disk | RAID 1 or RAID 10 mirrors on bare metal; replicated cloud volumes | Treating RAID as a backup |
| Network | Two ISPs, bonded NICs, multiple subnets | Both uplinks through one router |
| Compute | Three or more instances across zones | All instances in one zone |
| Database | Multi AZ standby, read replicas, clusters | Replica that was never promoted in a test |
| Region | A second region for disaster recovery | DNS, secrets or CI living only in region one |

#### Disk redundancy on a Linux server

On bare metal and on premise servers, disks are mirrored with Linux software RAID using `mdadm`. Cloud block volumes such as Amazon EBS are already replicated inside their Availability Zone, so RAID 1 on EBS is rare. On a physical build server, though, it is the first line of defence.

```bash
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/nvme1n1 /dev/nvme2n1
cat /proc/mdstat
```

*Create a two disk mirror, then check its health. The second command is the one you run during an incident.*

On an Ubuntu 24.04 server where one mirror disk has failed, the output looks like this; your sizes will differ.

```plaintext
Personalities : [raid1] [linear] [multipath] [raid0] [raid6] [raid5] [raid4] [raid10]
md0 : active raid1 nvme2n1[1] nvme1n1[0](F)
      937560384 blocks super 1.2 [2/1] [_U]
      bitmap: 3/7 pages [12KB], 65536KB chunk

unused devices: <none>
```

The `(F)` marks the failed disk and `[2/1] [_U]` means two members are expected but only one is up. The server still works, which is exactly the trap: a degraded mirror has no redundancy left, so you must alert on it and replace the disk quickly.

---

## 5. Redundancy on Kubernetes

On Kubernetes, three settings work together. `replicas` gives you copies, `topologySpreadConstraints` keeps those copies in different zones so they fail independently, and a `PodDisruptionBudget` stops planned maintenance from removing too many at once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payroll-api
  namespace: payroll
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payroll-api
  template:
    metadata:
      labels:
        app: payroll-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: payroll-api
      containers:
        - name: api
          image: registry.example.com/payroll-api:4.12.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: payroll-api
  namespace: payroll
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: payroll-api
```

*Three replicas, at most one pod difference between zones, and never fewer than two running during node drains.*

- **maxSkew: 1:** the pod count in any two zones can differ by at most one, so three replicas land one per zone.
- **whenUnsatisfiable: DoNotSchedule:** Kubernetes leaves a pod pending rather than packing two into one zone. Use ScheduleAnyway if you prefer running over spreading.
- **readinessProbe:** the Service only sends traffic to pods that pass it, which is how the load moves off a sick copy.
- **minAvailable: 2:** a `kubectl drain` waits instead of evicting a pod that would drop the count below two.

```bash
kubectl get pods -n payroll -l app=payroll-api -o wide
kubectl get pdb -n payroll
```

*Confirm the pods really sit on nodes in different zones and that the budget allows one disruption.*

On an Amazon EKS cluster in ap-south-1 the output looks like this; names and IPs will differ.

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE   IP            NODE                                        NOMINATED NODE   READINESS GATES
payroll-api-7d9c6b5f8b-2kq9x   1/1     Running   0          3d    10.0.11.87    ip-10-0-11-42.ap-south-1.compute.internal   <none>           <none>
payroll-api-7d9c6b5f8b-h7wpl   1/1     Running   0          3d    10.0.12.143   ip-10-0-12-19.ap-south-1.compute.internal   <none>           <none>
payroll-api-7d9c6b5f8b-tm4zr   1/1     Running   0          3d    10.0.13.61    ip-10-0-13-77.ap-south-1.compute.internal   <none>           <none>

NAME          MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
payroll-api   2               N/A               1                     3d
```

The three nodes sit in three different subnets, one per zone. `kubectl get nodes -L topology.kubernetes.io/zone` shows the zone label for each node if you want proof.

---

## 6. Why Veer's Two Servers Went Down Together

Nothing about this cascade was unusual. It is the most common way a pair of servers fails.

![Failure cascade in two rows. First row, left to right: a black node, host fault, server 1 disappears. Then server 2 alone gets all 9,000 requests a minute. Then a yellow node, CPU at 100%, health checks time out. Second row: the load balancer marks it unhealthy too, then a black node, full outage, 47 minutes on salary day.](../images/sre-redundancy/1796026639598-600472408.png)

*Redundancy without spare capacity turns one failure into two.*

Two things went wrong. First, there was no spare capacity, so the survivor was overloaded the moment it was alone. Second, an overloaded server fails its health checks, and the load balancer then removes the only server left.

---

## 7. Veer's Fix, Step by Step

1. **Measure N honestly:** a load test showed one pod handles 5,500 requests a minute at 70% CPU, so peak needs 2.
2. **Add the spare:** raise replicas to 3 and set the Horizontal Pod Autoscaler minimum to 3, so autoscaling can never drop below N+1.
3. **Make copies independent:** spread pods across ap-south-1a, 1b and 1c with a topology spread constraint.
4. **Protect maintenance windows:** add a PodDisruptionBudget with minAvailable set to 2.
5. **Check the shared parts:** confirm the database is Multi AZ and each zone has its own NAT gateway.
6. **Prove it:** during a quiet Sunday, delete one pod and cordon one node, and watch error rates stay flat.

On the 1st of the next month, a node in ap-south-1b was replaced by a routine Auto Scaling health action at 11:20 AM, right at peak. The other two pods went to about 4,500 requests a minute each, latency rose by 40 ms, and not a single customer noticed. The wiki label now says N+1 across three zones, which is less impressive and actually true.

---

## 8. Common Myths

**✅ Pros**

- Reality: two copies only help if the load fits on one of them.
- Reality: copies in one zone or one host often fail together.
- Reality: RAID protects against disk failure, not deletion or corruption.
- Reality: an untested standby is a hope, not a plan.

**❌ Cons**

- Myth: two servers always means we are redundant.
- Myth: more copies automatically means more availability.
- Myth: RAID or replicas mean we do not need backups.
- Myth: the standby will just work when the day comes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing each copy for half the peak | One failure overloads the survivor | Size for N+1 using load test numbers |
| All replicas in one zone | A zone outage takes out every copy | Use topology spread constraints |
| HPA minimum set to 1 or 2 | Quiet hours leave no spare | Set minReplicas to at least N+1 |
| No alert on degraded RAID | The second disk fails months later | Alert on /proc/mdstat or mdadm monitor |
| Shared dependency forgotten | One NAT, one secret store, one DNS zone | List every shared part and fix the weakest |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is redundancy? | Extra capacity beyond peak need, plus detection and automatic switch over |
| Explain N+1 versus 2N. | One spare unit versus a full duplicate; cost and what each survives |
| Is redundancy the same as HA? | No, it is one ingredient; HA also needs health checks and failover |
| Two 99.5% servers: total availability? | 99.9975% if independent, much lower if failures are correlated |
| How do you spread pods for redundancy? | Replicas, topology spread on the zone label, PDB, readiness probes |

#### A weak answer and a strong one

> Redundancy means having two of everything so that if one breaks the other one works.

> Redundancy means capacity beyond what peak load needs, so one failure does not matter. I size it as N+1: if one pod handles 5,500 requests a minute and peak is 9,000, N is 2 and I run 3, one per zone. The copies must fail independently, so I spread them across zones and check shared parts like NAT and DNS. Then I prove it by killing one copy at peak in a game day.

The strong answer defines N with real numbers, names correlated failure and ends with how the candidate verifies it.

---

## 11. Try This Today

Test redundancy for free in about 30 minutes with kind, which runs Kubernetes inside Docker.

- **Create a cluster:** write a kind config with one control plane and three workers, then `kind create cluster --config kind.yaml`.
- **Fake the zones:** label workers with `kubectl label node kind-worker topology.kubernetes.io/zone=zone-a`, and zone-b and zone-c on the others.
- **Deploy:** apply the Deployment and PDB from Section 5 with the image changed to `nginx:1.27`, the port set to 80 and the probe path set to /.
- **Break it:** run `kubectl drain kind-worker2 --ignore-daemonsets` and watch the PDB keep two pods running. Then try draining a second worker and see it wait.

---

## 12. Key Takeaways

- Redundancy is capacity beyond peak need, not just a second copy.
- N+1 survives one failure; N+2 survives a failure during maintenance; 2N duplicates everything.
- The availability maths only works when copies fail independently, so spread them across hosts and zones.
- On Kubernetes, combine replicas, topology spread constraints, readiness probes and a PodDisruptionBudget.
- A degraded mirror or an untested standby means your redundancy is already gone.
- Next up is **Fault Tolerance**, which shows how timeouts, retries, circuit breakers and bulkheads keep a system working while parts of it are failing.
