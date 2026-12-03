# RTO

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rto

Pranav was a site reliability engineer at a bus ticket booking company in Gurugram. During the Diwali rush the platform sold around 40,000 tickets a day, and the sales team had just signed a large travel partner whose contract said the booking API must recover from any outage within 30 minutes. Pranav's manager asked for proof before the contract went live.

So Pranav ran a disaster drill on a Saturday morning, pretending the Mumbai Region was gone. The team had a warm standby in Hyderabad and everyone expected a quick switch. It took 2 hours and 10 minutes. Nobody noticed the fake outage for 25 minutes. Finding the runbook, getting console access and agreeing who could approve the failover took 40 more. Promoting the database and scaling servers took 45, and DNS caches kept some users on the dead Region for another 20. At about ₹6 lakh in bookings per hour, that drill would have cost over ₹12 lakh for real. The infrastructure was fine. The *time* was the problem.

![Map of this topic. At the top is RTO, in black. Below it, in a dashed box, are six parts. What RTO means, the downtime you can accept. Faster detection, with Route 53 health checks. The five phases, from detect to verify. A timed runbook, Pranav's drill. RTO by strategy, what each one delivers. And interview questions, what they really ask.](../images/aws-rto/1796023872897-119495538.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RTO Means

> 💡 **In one line**
> 
> RTO, the recovery time objective, is the maximum time a service may stay unavailable after a disruption begins, measured until users are being served normally again, and it is a target the business agrees to before anything goes wrong.

The clock starts when users are affected, not when an engineer opens a laptop. It stops when real requests succeed again, not when the database says *available*. Everything in between counts: noticing the problem, deciding to fail over, running the steps and moving traffic.

Pranav's partner contract set the RTO at 30 minutes. The drill showed the actual recovery time was 130 minutes, more than four times the target, even though every piece of the warm standby worked.

---

## 2. RTO Next to RPO and MTTR

| Term | Question it answers | Example |
|---|---|---|
| RTO | How long can we be down? | Booking API back within 30 minutes |
| RPO | How much data can we lose? | At most 1 minute of bookings |
| MTTR | How long did recovery actually take, on average? | Last four incidents averaged 48 minutes |
| SLA | What did we promise customers, with penalties? | 99.9% monthly availability |

RTO and RPO are targets you design for. MTTR, mean time to recovery, is what really happened. If MTTR from incidents and drills is above the RTO, the design or the process needs work. A 30 minute RTO also uses up a big share of a 99.9% monthly SLA, which allows only about 43 minutes of downtime in a 30 day month.

---

## 3. The Five Phases of Recovery Time

The most useful thing Pranav did was to split the 130 minutes into phases. Each phase has a different fix.

![The five phases of Pranav's recovery time, from top to bottom. First row: detect, the alarm fires, 25 minutes, then decide, access and approval, 40 minutes. Second row: recover, database and servers, 45 minutes, in yellow, then reroute, DNS and caches, 20 minutes. At the bottom, in black: verify, users served again.](../images/aws-rto/1796023875024-664513093.png)

*RTO is the sum of all five phases. Most teams only optimise the recover step.*

- **Detect:** from the first failed request to someone knowing. Fixed with health checks and alarms that page a human.
- **Decide:** from knowing to starting failover. Fixed with written criteria, a named decision maker and access that already works.
- **Recover:** promoting databases, starting or scaling servers. Fixed by choosing a faster DR strategy and automating it.
- **Reroute:** moving users to the healthy site. Fixed with health checked DNS and low TTLs.
- **Verify:** confirming real requests succeed. Fixed with synthetic checks and a clear done signal.

> Pranav's database promotion took a few minutes. The other two hours were people and process.

---

## 4. RTO by Disaster Recovery Strategy

The strategy you pick from the earlier lesson sets the floor for the recover phase. Detection and decision time sit on top of it.

| Strategy | What recovery involves | Recover phase, typically |
|---|---|---|
| Backup and restore | Build infrastructure from code, restore snapshots | Hours, longer for big databases |
| Pilot light | Promote replica, launch servers from zero | Tens of minutes |
| Warm standby | Promote database, scale up running servers | Minutes |
| Multi-site active/active | Stop sending traffic to the failed Region | Seconds to a few minutes |

Snapshot restore time grows with data size, so a 2 TB database restored from backup can never meet a 30 minute RTO, however fast the team is. That is a design problem, not an execution problem, and it is cheaper to find in a drill than in a real outage.

---

## 5. Cutting Detection Time With Route 53 Health Checks

Pranav's first fix was to stop relying on customers to report outages. A Route 53 health check probes the Mumbai API from several AWS locations around the world.

```json
{
  "Type": "HTTPS",
  "FullyQualifiedDomainName": "mum.api.busyatra.in",
  "Port": 443,
  "ResourcePath": "/health",
  "RequestInterval": 10,
  "FailureThreshold": 3
}
```

*hc.json: an HTTPS check on /health every 10 seconds, marked unhealthy after 3 failures in a row.*

```bash
aws route53 create-health-check \
  --caller-reference mum-api-2026-11-20 \
  --health-check-config file://hc.json \
  --query "HealthCheck.Id" \
  --output text
```

```plaintext
f3a91c2e-7b4d-4e8a-9c61-0d2e5b7a8f14
```

- **RequestInterval:** 10 or 30 seconds. The 10 second fast interval costs a little more but detects failure about three times quicker.
- **FailureThreshold:** how many checks in a row must fail. With 10 seconds and 3 failures, the check turns unhealthy in about 30 seconds.
- **/health:** should test the things that matter, such as a database query, not just return 200 from the web server.

Health checks publish a CloudWatch metric, `HealthCheckStatus`, so the same signal can page the on call engineer through an alarm and SNS. Detection dropped from 25 minutes to under 2.

---

## 6. Cutting Reroute Time With Failover Records

![Failover routing for Pranav's API, from top to bottom. A Route 53 health check, in yellow, runs every 10 seconds and needs 3 failures. It drives a failover record for api.busyatra.in with TTL 60. When healthy, traffic goes to Mumbai, ap-south-1, the primary. When unhealthy, traffic goes to Hyderabad, ap-south-2, the standby. Hyderabad then runs the runbook, in black: Aurora failover and scaling the Auto Scaling group.](../images/aws-rto/1796023880742-368501057.png)

*The health check moves traffic on its own. The runbook makes Hyderabad ready to take it.*

A failover record has a primary and a secondary answer. Route 53 returns the secondary when the primary's health check is unhealthy. Pranav's old record had a TTL of 3,600 seconds, so resolvers kept handing out the Mumbai address for up to an hour. A TTL of 60 seconds limits that. Alias records pointing at a load balancer use the load balancer's own 60 second TTL.

> **Note**
> 
> Some clients ignore TTLs. Mobile apps and Java services that cache DNS for the life of the process will keep calling the dead Region. Check your app's DNS cache settings, and for Java set `networkaddress.cache.ttl` to a small value.

---

## 7. A Timed Failover Runbook

The decide and recover phases shrank once the steps lived in a script with clear inputs. Pranav's team moved the booking database to an Aurora Global Database with a secondary cluster in Hyderabad, kept a warm Auto Scaling group there and wrote this runbook. It prints the elapsed time at each step, so every drill produces an RTO number.

```bash
#!/usr/bin/env bash
set -euo pipefail

GLOBAL_ID="busyatra-global"
TARGET_ARN="arn:aws:rds:ap-south-2:111122223333:cluster:busyatra-hyd"
DR_REGION="ap-south-2"
ASG_NAME="api-hyd"
HEALTH_URL="https://hyd.api.busyatra.in/health"

log() { printf '[%02d:%02d] %s\n' $((SECONDS / 60)) $((SECONDS % 60)) "$1"; }

log "failover requested for $GLOBAL_ID"
aws rds failover-global-cluster \
  --global-cluster-identifier "$GLOBAL_ID" \
  --target-db-cluster-identifier "$TARGET_ARN" \
  --allow-data-loss \
  --region "$DR_REGION" > /dev/null

log "scaling $ASG_NAME to 8"
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name "$ASG_NAME" \
  --min-size 8 --desired-capacity 8 \
  --region "$DR_REGION"

until aws rds describe-global-clusters \
  --global-cluster-identifier "$GLOBAL_ID" \
  --region "$DR_REGION" \
  --query "GlobalClusters[0].GlobalClusterMembers[?IsWriter].DBClusterArn" \
  --output text | grep -q "$TARGET_ARN"; do
  sleep 10
done
log "writer is now busyatra-hyd"

until curl -fsS -o /dev/null "$HEALTH_URL"; do
  sleep 10
done
log "health check passed"
log "recovery took $SECONDS seconds"
```

*failover.sh: fails over the Aurora global database to Hyderabad, scales the API, waits for the writer and a passing health check, then prints the total time.*

- **failover-global-cluster with --allow-data-loss:** the Region down path. It makes the secondary the writer without waiting for the old primary. Without the flag, the same command does a planned switchover, which needs a healthy primary.
- **GlobalClusterMembers[?IsWriter]:** polls until the Hyderabad cluster is the writer.
- **SECONDS:** a bash variable that counts seconds since the script started, used here as a stopwatch.

In the second drill, run on a copy of production, the output looked like this. Your timings will vary with cluster size and how warm the Auto Scaling group is.

```plaintext
[00:00] failover requested for busyatra-global
[00:01] scaling api-hyd to 8
[02:47] writer is now busyatra-hyd
[06:12] health check passed
[06:12] recovery took 372 seconds
```

> 💡 **Approval before the incident, not during it**
> 
> The 40 minute decide phase vanished when the CTO signed one rule in advance: if the Mumbai health check is red for 5 minutes and AWS Health shows a Regional issue, the on call engineer fails over without asking anyone. RTO is often won in a meeting room weeks earlier.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: the clock starts when users are hit, so detection time counts.
- Reality: most lost time is access, approvals and missing runbook steps.
- Reality: only a timed drill tells you the real recovery time.
- Reality: DNS caches and client settings can add many minutes after the switch.

**❌ Cons**

- Myth: RTO starts when the engineer begins fixing things.
- Myth: faster infrastructure is the only way to cut RTO.
- Myth: the AWS documentation tells us our RTO.
- Myth: once Route 53 flips, every user moves at once.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long DNS TTLs on critical records | Users stay on the failed site for an hour | Use 60 second TTLs or alias records |
| Runbook in someone's head | Recovery stalls when that person is asleep | Script it and keep it next to the infrastructure code |
| No break glass access | Engineers cannot log in to the DR Region | Test emergency roles in every drill |
| Health check only pings the web server | App is broken but checks stay green | Check a real path that touches the database |
| Restore from snapshot for big databases | Restore alone exceeds the RTO | Use replicas or Aurora Global Database for tight RTOs |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RTO? | Maximum acceptable downtime from disruption to normal service, agreed in advance |
| RTO versus MTTR? | Target versus measured average recovery time |
| How do you reduce RTO? | Phases: detect, decide, recover, reroute, verify, with a fix for each |
| Why can DNS failover be slow? | TTLs, resolver caching, clients that cache DNS forever |
| How do you prove an RTO? | Timed game days, scripted runbooks, tools like AWS Fault Injection Service |

#### A weak answer and a strong one

> Our RTO is about 5 minutes because Aurora failover is fast.

> Our target is 30 minutes for the booking API. I measure RTO from the first failed request to healthy traffic, in five phases. A Route 53 health check every 10 seconds pages us in under a minute, failover is pre approved, an Aurora Global Database failover script runs in about 3 minutes, and DNS TTL is 60 seconds. Our last game day measured 24 minutes end to end.

The strong answer measures from the user's point of view, accounts for people and DNS and backs the claim with a drill.

---

## 10. Pranav's Third Drill

Six weeks after the first drill, Pranav ran it again in front of the partner's technical team. The steps were the same; the timing was not.

1. **Detect, 1 minute:** the health check turned unhealthy and paged the on call engineer.
2. **Decide, 5 minutes:** the pre approved rule applied, so the engineer simply confirmed and started.
3. **Recover, 7 minutes:** `failover.sh` promoted Hyderabad and scaled the API.
4. **Reroute, 3 minutes:** the failover record and 60 second TTL moved most traffic.
5. **Verify, 8 minutes:** synthetic bookings and payment callbacks were checked before declaring success.

Total: 24 minutes, inside the 30 minute RTO with room to spare. The infrastructure was almost the same as on the first Saturday. What changed was alarms, a signed decision rule, a script and a TTL.

---

## 11. Tools That Help Measure RTO

- **AWS Resilience Hub:** you set RTO and RPO targets in a resiliency policy, and it assesses whether your application's setup can meet them.
- **AWS Fault Injection Service:** runs controlled experiments such as stopping instances or failing over a database, so drills are realistic and repeatable.
- **Amazon Application Recovery Controller:** includes zonal shift and Region switch plans to move traffic and orchestrate recovery steps.
- **CloudWatch dashboards:** show health check status, error rates and replica state on one screen during a drill.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Free lab:** on your laptop run `python3 -m http.server 8080` as a fake API, and in a second terminal poll it every 10 seconds with `curl -fsS -o /dev/null http://localhost:8080/` in a loop that counts failures.
- **Time it:** stop the server, start a stopwatch and note how long 3 failures in a row take with 10 second and then 30 second intervals. That is your detect phase.
- **Check a TTL:** run `dig +noall +answer` on a domain you use at work and note the TTL, which is the worst case reroute delay for well behaved clients.
- **On paper:** take one past incident and split its downtime into detect, decide, recover, reroute and verify.

#### Key Takeaways

- RTO is the longest acceptable downtime, measured from user impact until users are served again.
- Split recovery time into detect, decide, recover, reroute and verify, and fix each phase.
- The DR strategy sets the floor; people, access and DNS usually add the most time.
- Health checks, pre approved decisions, scripted runbooks and short TTLs cut RTO the most.
- Only a timed drill tells you your real RTO.
- Next up is **Failover**, which looks closely at how traffic and databases switch to the standby, and how to fail back safely afterwards.
