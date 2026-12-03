# Multi-AZ Deployment

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/multi-az-deployment

A GST invoicing software company in Bhilai serves 40,000 small businesses. All its servers and its database run in a single availability zone of a cloud region in Mumbai. It is cheaper and simpler and in two years nothing has gone wrong.

Then a power and cooling problem hits that one zone during the month end filing rush. Every server and the database go offline together. Customers cannot raise invoices for three hours. A competitor that runs across three zones in the same region barely notices. Its load balancer simply stops sending traffic to the broken zone.

Both companies used the same cloud and the same region. One spread its system across zones and the other did not.

![Users reach a load balancer in all three zones that sends traffic to app servers in zones A and B and C while the database primary in zone A replicates synchronously to a standby in zone B](../images/multi-az-deployment/overview.png)

*A system spread across three availability zones*

This topic explains **multi AZ deployment**. You will learn what availability zones are and how to spread each layer across them. You will also learn how much spare capacity to keep and how data stays safe across zones and the cost of traffic between zones and how to test that a zone loss really is harmless.

---

## 1. What Is an Availability Zone?

A cloud region such as Mumbai is made of several **availability zones** or AZs. Each zone is one or more data centres with its own power and cooling and network. Zones are separated by meaningful distance so a flood or fire or power failure in one does not hit the others. AWS says its zones in a region are within about 100 km of each other.

Zones are linked by fast private networks. A round trip between zones usually takes about 1 to 2 ms. That is fast enough for synchronous database replication which is impossible between distant regions.

| Level | What Can Fail Together | Example |
|---|---|---|
| Server | One machine | A disk or power supply dies |
| Availability zone | Every server in that zone | Power or cooling or network trouble in one site |
| Region | Every zone in that region | A rare large outage of a cloud region |

> 💡 **Think of a Hospital With Three Buildings**
> 
> A large hospital campus has three separate buildings each with its own generator and water supply. Every department has wards in at least two buildings.
> 
> If one building loses power the patients and doctors in the other two carry on. Ambulances are simply sent to the working buildings.
> 
> **Availability zones are those buildings. Spreading every part of the system across them means losing one building is an inconvenience and not a shutdown.**

---

## 2. Why Deploy Across Zones

Multi AZ is the most cost effective availability step most systems can take.

- **Zone failures do happen:** power and cooling and network problems affect one zone at a time several times a year across the industry.
- **Low latency between zones:** synchronous replication and chatty services still work well.
- **Same region and same services:** no second copy of the whole platform is needed as in multi region designs.
- **Managed services support it:** load balancers and databases and queues offer zone redundancy with a setting.

For most production systems running in a single zone is a risk that is cheap to eliminate.

---

## 3. Spreading Each Layer

Every layer must survive losing a zone. One layer left in a single zone defeats the rest.

| Layer | Multi AZ Approach |
|---|---|
| Load balancer | Enabled in subnets of every zone |
| App servers | An autoscaling group spread evenly across zones |
| Relational database | A primary in one zone with a synchronous standby in another |
| Cache | Replicas in other zones with automatic failover |
| Queues and streams | Managed queues are multi zone by default and Kafka replicas spread by rack awareness |
| Object storage | Standard classes store data across several zones automatically |
| Network exits | One NAT gateway per zone so outbound traffic does not depend on one zone |

The last row catches many teams. A NAT gateway lives in a single zone. If every zone routes outbound traffic through one NAT gateway then losing that zone cuts every server off from external APIs such as payment gateways and the GST portal.

### 3.1 Subnets and Zonal Resources

Networks are built per zone too. Each tier such as public load balancers and private app servers and databases gets one subnet in every zone. Some resources are tied to a single zone. A block storage volume such as an EBS volume lives in one zone and cannot be attached to a server in another. A Kubernetes pod that uses such a volume cannot simply move to a healthy zone. Stateful workloads need replicated storage or one replica per zone that can each serve on its own.

---

## 4. Capacity Planning

When a zone fails the remaining zones must carry its traffic immediately. Plan capacity for that moment.

![On a normal day each of three zones carries 33% of the load at two thirds of its capacity and when zone C is lost zones A and B each carry 50% at full capacity](../images/multi-az-deployment/capacity.png)

*Each zone must have room to absorb a lost zone*

| Number of Zones | Share Each Zone Carries After Losing One | Total Capacity Needed |
|---|---|---|
| 2 | 100% | 200% of peak |
| 3 | 50% | 150% of peak |
| 4 | About 33% | About 133% of peak |

Three zones is the common sweet spot. It needs only 50% extra capacity compared with 100% for two zones and it supports majority quorums for data.

### 4.1 Static Stability

AWS describes a principle called static stability. A system should survive a zone loss without needing to create new resources at that moment. During a zone outage the cloud's control systems may be slow and many customers try to add servers in the remaining zones at once. Capacity that already exists is far more reliable than capacity you hope to launch. Keep enough running servers in each zone to absorb the loss.

---

## 5. Data Across Zones

Data needs the most care because it must survive and stay consistent.

- **Synchronous standby:** a managed Multi AZ database writes every change to a standby in another zone before confirming. Failover takes about one to two minutes with no committed data lost.
- **Quorum storage:** some databases keep several copies across zones and need only a majority to agree.
- **Rack awareness:** Kafka and Cassandra can treat each zone as a rack so replicas of every partition land in different zones.

![Six copies of the data with two in each of zones A and B and C where writes need 4 of 6 so losing zone C still leaves 4 copies and writes continue](../images/multi-az-deployment/quorum.png)

*Spreading six copies across three zones survives a whole zone loss*

Amazon Aurora uses this design. It stores six copies of data across three zones and needs four for a write and three for a read. Losing a whole zone still leaves four copies so writes keep working. It can even lose a zone plus one more copy and still serve reads.

---

## 6. Cross Zone Traffic

Traffic between zones is fast but not free.

- **Cost:** major clouds charge for data that crosses zones in each direction. Chatty services spread across zones can run up large bills.
- **Latency:** a millisecond or two per hop adds up when one request makes many internal calls.
- **Zone aware routing:** prefer calling a copy of a service or cache in the same zone and cross zones only when the local copy is unhealthy.
- **Load balancer settings:** Application Load Balancers spread requests across zones out of the box. Network Load Balancers keep traffic in the zone it arrived in unless cross zone balancing is enabled.

Kubernetes offers topology aware routing so service calls prefer endpoints in the same zone. Balance the savings against even load. Keeping traffic local can overload one zone if clients are not spread evenly.

### 6.1 Zone Independence

A strong design lets each zone serve requests mostly on its own. App servers in zone A talk to the cache replica and service instances in zone A whenever they are healthy. A problem in zone B then affects only the share of traffic sent to zone B. Removing that zone from the load balancer removes the problem completely. The **Cell-Based Architecture** topic takes this isolation idea further.

---

## 7. Detecting a Sick Zone

A zone rarely fails cleanly. It often degrades with higher latency or occasional errors which is called a gray failure.

- **Per zone dashboards:** show error rate and latency for each zone separately so a problem in one stands out.
- **Health checks:** load balancers stop sending traffic to unhealthy targets in any zone.
- **Zonal shift:** some clouds let you move traffic away from a whole zone with one action such as Route 53 Application Recovery Controller zonal shift on AWS.
- **Do not wait for certainty:** moving traffic away from a suspicious zone is cheap when the other zones have spare capacity.

---

## 8. Multi AZ Versus Multi Region

Multi AZ and multi region protect against different failures.

| Factor | Multi AZ | Multi Region |
|---|---|---|
| Protects against | Zone failures | Whole region failures |
| Latency between sites | A millisecond or two | Tens to hundreds of ms |
| Synchronous replication | Practical | Usually too slow |
| Cost | Moderate | High |
| Complexity | Low with managed services | High |

Most systems should be multi AZ from the start. Add multi region when the business cannot accept the rare loss of a whole region. The **Active-Active vs Active-Passive** and **Multi-Region Databases** topics cover that step.

---

## 9. Testing Zone Loss

Multi AZ only works if every piece really is spread and every failover really happens.

- **Zone evacuation drills:** shift all traffic away from one zone during business hours and watch user metrics.
- **Kill zonal resources:** stop all servers in one zone in a test environment and later in production with care.
- **Database failover tests:** force the managed database to fail over and time it.
- **Audit placement:** check that replicas and NAT gateways and caches are actually in different zones.

The **Chaos Engineering and Fault Injection** topic shows how to run these safely.

---

## 10. A Worked Example

The Bhilai company moves to three zones in Mumbai. Peak load at month end needs 30 app servers.

> 💡 **Dry Run**
> 
> - **Before:** 30 app servers and the database all in one zone. Losing that zone meant three hours down.
> - **App servers:** to survive losing any one zone the remaining two must run all 30. So each zone runs 15 servers which is 45 in total or 150% of peak.
> - **Database:** a managed Multi AZ database with a synchronous standby in a second zone. Failover takes about 90 seconds with no lost invoices.
> - **Cache:** a Redis primary with replicas in the other two zones and automatic failover.
> - **NAT gateways:** one in each zone so calls to the GST portal and payment gateway survive a zone loss.
> - **Cross zone cost:** zone aware routing keeps most cache and service calls inside a zone. Cross zone traffic drops by about 60% compared with random routing.
> - **Drill result:** shifting all traffic away from one zone at 11 AM causes a brief rise in latency and no errors.

| Measure | Single Zone | Three Zones |
|---|---|---|
| App servers | 30 | 45 with 15 per zone |
| Outage from losing a zone | About 3 hours | Under 2 minutes for the database and none for app servers |
| Committed invoices lost | Possible | None with synchronous standby |
| Extra monthly cost | None | About 50% more app servers plus the standby |

### 10.1 Where the Extra Money Goes

The Bhilai team tracked what multi AZ added to the bill. The standby database roughly doubled database cost because a full size standby runs at all times. Spare app capacity added about half of the app server cost. Cross zone traffic became a small new line item after zone aware routing. In total the bill rose by a little over a third. One avoided three hour outage during month end filing was worth more than a year of that extra spend.

---

## 11. Common Mistakes

Multi AZ setups often hide a single zone dependency.

- **One NAT gateway for all zones:** losing its zone cuts off outbound traffic everywhere.
- **Uneven spread:** 20 servers in one zone and 5 in each other leaves too little capacity after a loss.
- **Replicas in the same zone as the primary:** the database dies with that zone.
- **Relying on autoscaling during the outage:** new servers may not launch quickly when everyone needs them.
- **Ignoring cross zone charges:** chatty services quietly raise the bill.
- **Never testing a zone loss:** hidden dependencies appear during the real event.

---

## 12. Questions Interviewers Ask

Multi AZ is the baseline answer for availability within a region. These answers cover the usual follow ups.

- **What is an availability zone?** One or more data centres in a region with independent power and cooling and network.
- **Why deploy across zones?** To survive a zone failure with low latency and moderate cost.
- **How much capacity do you need?** Enough that the remaining zones carry full load which is 150% of peak with three zones.
- **How do databases handle zone loss?** Synchronous standbys in another zone or quorum copies spread across zones.
- **What is static stability?** Surviving a failure with resources already running rather than launching new ones during the outage.
- **When do you need multi region?** When the business cannot accept the rare loss of an entire region.

> **Golden Rule**
> 
> Spread every layer across at least three zones and keep enough running capacity to lose one at any moment. Then prove it by moving traffic away from a zone on purpose.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Availability zone | Independent data centres in one region |
| Latency between zones | Low single digit milliseconds |
| Every layer | Load balancer and servers and data and NAT across zones |
| Capacity | 150% of peak with three zones |
| Static stability | Survive using resources already running |
| Database | Synchronous standby or quorum copies |
| Quorum example | 6 copies across 3 zones with 4 needed to write |
| Cross zone traffic | Costs money so prefer same zone calls |
| Gray failure | Per zone metrics and zonal shift |
| Testing | Zone evacuation drills |
