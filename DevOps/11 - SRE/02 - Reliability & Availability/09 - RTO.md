# RTO

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-rto

Siya was a platform engineer at a digital lending company in Mumbai. Every working day, the loan API approved and disbursed money to around 6,000 small shop owners, and the finance team estimated that one hour of downtime blocked about ₹9 lakh in disbursements. The DR document on Confluence said, in bold, **RTO: 4 hours**. Everyone quoted it. Nobody had ever tested it.

In October, an auditor asked to see proof. Siya ran the company's first real disaster recovery drill on a Saturday: pretend the Mumbai region, ap-south-1, is gone and bring everything up in Hyderabad, ap-south-2. Declaring the disaster and finding the runbook took 25 minutes. Copying and restoring the 380 GB PostgreSQL snapshot took 3 hours 50 minutes. Building the app from Terraform took another 1 hour 40 minutes, and DNS and checks took 30 more. Total: 6 hours 25 minutes. The 4 hour RTO had only ever existed on paper.

![Map of this topic. A black header node reads RTO and points to six parts. What RTO means, a target set in advance. Setting the number, cost of downtime and tiers. The RTO budget, where the minutes go. DR strategies, from backup to active active. Proving it, failover and timed drills. And interview questions, what they really ask.](../images/sre-rto/1796025370574-129095361.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RTO Actually Means

> 💡 **In one line**
> 
> RTO, recovery time objective, is the maximum amount of time a service is allowed to stay down after a disruption before the damage to the business becomes unacceptable, agreed in advance and used to design the recovery plan.

The key word is *objective*. RTO is not something you measure after an incident. It is a promise the business makes before anything breaks, such as "the loan API must be back within 1 hour, even if we lose a whole region". Engineers then build and test a recovery setup that can actually keep that promise.

- **RTO:** how long you can be down. A target, per service, set by the business.
- **MTTR:** how long you were actually down, on average. A measurement from real incidents, covered in the previous topic.
- **RPO:** how much data you can afford to lose. The next topic, and RTO's partner in every DR plan.

Most teams measure RTO from the moment the disruption starts, not from when someone notices or decides to fail over. That means detection and decision time count against it, which surprises many teams in their first drill.

---

## 2. Setting the Number: Cost and Tiers

A good RTO comes from money, not from guessing. Start with what an hour of downtime costs, then compare it with what faster recovery costs to run.

```plaintext
Cost of downtime for the loan API: about ₹9,00,000 per hour
Drill result with backups only:   6.4 hours  -> about ₹57,60,000 per regional disaster
Warm standby in Hyderabad:         about ₹1,60,000 per month  -> ₹19,20,000 per year
Target with warm standby:          1 hour     -> about ₹9,00,000 per regional disaster
```

*Siya's rough maths for the leadership review. Simple numbers are enough to make the decision.*

Not every service deserves the same RTO. Companies usually group services into tiers and spend accordingly.

| Tier | Example service | Typical RTO | Typical DR setup |
|---|---|---|---|
| Tier 0 | Payments, loan disbursal | Minutes to 1 hour | Warm standby or active active |
| Tier 1 | Customer app login, KYC | 1 to 4 hours | Pilot light |
| Tier 2 | Internal admin tools | 4 to 24 hours | Backup and restore |
| Tier 3 | Analytics, reporting | 1 to 3 days | Backup and restore, rebuild later |

The numbers in this table are common starting points, not rules. Your tiers should come from your own cost of downtime and from any contracts or regulators you answer to.

---

## 3. The RTO Budget: Where the Minutes Go

Recovery is a chain of steps, and every step spends part of the RTO. Writing the chain down shows which step will blow the budget.

![Two rows showing the RTO budget. Top row from left to right: disaster hits, a region or database is lost. Declare disaster, someone owns the call, in yellow. Recover data, promote a replica or restore a backup. An arrow drops to the second row: start the app in the DR region. Switch traffic with DNS failover, in yellow. Then a black node, the RTO clock stops and users are served again.](../images/sre-rto/1796025371272-729189162.png)

*Every box spends minutes. The sum must fit inside the RTO.*

| Step | First drill (backups only) | Target with warm standby |
|---|---|---|
| Declare disaster | 25 min | 15 min |
| Recover data | 230 min, snapshot copy and restore | 7 min, promote replica |
| Start the app | 100 min, Terraform from scratch | 4 min, scale running pods |
| Switch traffic and verify | 30 min | 10 min |
| Total | 385 min, about 6.4 hours | 36 min |

> **Note**
> 
> The decision step is the one people forget. If only the CTO can declare a disaster and the CTO is on a flight, your RTO is the flight time. Name two or three people who can make the call, and write down the trigger, for example "primary region unhealthy for 15 minutes".

---

## 4. DR Strategies and the RTO They Buy

AWS describes four common disaster recovery strategies, and the same ideas apply on Azure and Google Cloud. Each step up lowers RTO and raises cost.

![Two rows showing four DR strategies from cheapest to costliest. Top row: backup and restore, RTO in hours and cheapest. Then pilot light, core data live and app switched off. An arrow drops to the second row: warm standby, a small copy always running, in yellow. Then a black node: multi site active, near zero RTO and costliest.](../images/sre-rto/1796025371928-17258122.png)

*Pick the cheapest strategy that still meets the RTO.*

| Strategy | What runs in the DR region | Typical RTO | Cost |
|---|---|---|---|
| Backup and restore | Only backups and snapshots | Hours | Lowest |
| Pilot light | Live data replica, app servers off | Tens of minutes | Low |
| Warm standby | Data replica plus a small running app | Minutes | Medium |
| Multi site active active | Full stack serving traffic in both | Near zero | Highest |

Siya chose warm standby for the loan API: an RDS for PostgreSQL cross region read replica in ap-south-2, plus an EKS cluster in Hyderabad running two small pods of the app at all times. Recovery means promoting the replica, scaling the pods and moving traffic.

---

## 5. Automatic Traffic Failover With Route 53

Switching traffic by hand during a disaster is slow and error prone. Route 53 failover routing does it automatically: a health check watches the primary, and DNS answers with the secondary when the primary fails.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "zone_id" {
  type = string
}

resource "aws_route53_health_check" "primary" {
  fqdn              = "loans-mumbai.example.in"
  port              = 443
  type              = "HTTPS"
  resource_path     = "/healthz"
  request_interval  = 10
  failure_threshold = 3
}

resource "aws_route53_record" "primary" {
  zone_id         = var.zone_id
  name            = "loans.example.in"
  type            = "CNAME"
  ttl             = 60
  records         = ["loans-mumbai.example.in"]
  set_identifier  = "mumbai"
  health_check_id = aws_route53_health_check.primary.id

  failover_routing_policy {
    type = "PRIMARY"
  }
}

resource "aws_route53_record" "secondary" {
  zone_id        = var.zone_id
  name           = "loans.example.in"
  type           = "CNAME"
  ttl            = 60
  records        = ["loans-hyderabad.example.in"]
  set_identifier = "hyderabad"

  failover_routing_policy {
    type = "SECONDARY"
  }
}
```

*main.tf. Passes terraform fmt and terraform validate with the AWS provider 6.x.*

- **aws_route53_health_check:** checks `https://loans-mumbai.example.in/healthz` every 10 seconds and marks it unhealthy after 3 failures in a row, so roughly 30 seconds.
- **failover_routing_policy:** PRIMARY gets traffic while healthy; SECONDARY takes over when the primary's health check fails.
- **ttl = 60:** clients cache the answer for at most 60 seconds, so the switch reaches most users within about a minute.
- **set_identifier:** a unique name for each record when several records share the same name and type.

DNS failover moves users, but it does not make the database in Hyderabad writable. That step still needs a person or an automated runbook, because promoting a replica by mistake during a short blip would split your data.

---

## 6. Proving the RTO With a Timed Drill

An RTO is only real once a drill has beaten it. Siya scripted the recovery so every drill runs the same way and prints how long each step took.

```bash
#!/usr/bin/env bash
set -euo pipefail

region="ap-south-2"
db="loans-db-hyd"
start=$(date +%s)

step() {
  echo "[$(( $(date +%s) - start ))s] $*"
}

step "promoting read replica ${db}"
aws rds promote-read-replica --region "${region}" \
  --db-instance-identifier "${db}" --backup-retention-period 7 >/dev/null
sleep 60
aws rds wait db-instance-available --region "${region}" --db-instance-identifier "${db}"
step "database writable"

kubectl --context hyd-eks -n loans scale deployment/loan-api --replicas=6
kubectl --context hyd-eks -n loans rollout status deployment/loan-api --timeout=600s
step "app ready in Hyderabad"

until curl -fsS https://loans.example.in/healthz >/dev/null; do
  sleep 10
done
step "public endpoint healthy, drill finished"
```

*drill.sh. The sleep gives RDS time to start modifying the instance, so the waiter does not return while it still shows available.*

- **promote-read-replica:** turns the Hyderabad replica into a standalone, writable database. This cannot be undone; after the drill you build a fresh replica.
- **aws rds wait db-instance-available:** polls until the instance is available again, so the script does not move on too early.
- **kubectl scale and rollout status:** grow the standby app from 2 to 6 pods and wait until all are ready.
- **curl -fsS:** fails on HTTP errors and stays quiet otherwise, so the loop ends only when the public name answers healthy.

```plaintext
[0s] promoting read replica loans-db-hyd
[418s] database writable
deployment.apps/loan-api scaled
Waiting for deployment "loan-api" rollout to finish: 2 of 6 updated replicas are available...
Waiting for deployment "loan-api" rollout to finish: 4 of 6 updated replicas are available...
Waiting for deployment "loan-api" rollout to finish: 5 of 6 updated replicas are available...
deployment "loan-api" successfully rolled out
[651s] app ready in Hyderabad
[744s] public endpoint healthy, drill finished
```

*Output from Siya's second drill in November. Your timings will differ with database size and instance class.*

---

## 7. Siya's Second Drill, Step by Step

1. **Agree the target:** leadership signed off on an RTO of 1 hour for the loan API, based on the cost maths.
2. **Build the standby:** a cross region read replica and a small EKS deployment in ap-south-2, all in Terraform.
3. **Automate traffic:** Route 53 failover records with a health check on the Mumbai endpoint.
4. **Fix the decision step:** three named people can declare a disaster after 15 minutes of an unhealthy region.
5. **Run the drill:** the incident lead declared at minute 21, drill.sh finished in 744 seconds, and checks took 5 minutes.
6. **Record and repeat:** 38 minutes against a 1 hour RTO, written up and scheduled again for every quarter.

> 💡 **What changed**
> 
> The 4 hour RTO on Confluence was a wish. The new 1 hour RTO is backed by a design that fits the budget, a script that runs the same way every time and a drill that beat the target by 22 minutes. The auditor got a timed report instead of a sentence in bold.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: an untested RTO is a guess; only a timed drill proves it.
- Reality: RTO counts detection and decision time, not just the restore.
- Reality: each service gets an RTO that matches its cost of downtime.
- Reality: backups give you data back, not a running service within minutes.

**❌ Cons**

- Myth: once RTO is written in the DR document, the job is done.
- Myth: RTO is the time the restore command takes to finish.
- Myth: every service should have the same short RTO.
- Myth: nightly backups are enough for a 1 hour RTO.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never running a drill | Real recovery takes many times longer | Run a timed drill at least once or twice a year |
| Ignoring restore time for big databases | Copying and restoring hundreds of GB takes hours | Use replicas for tight RTOs |
| No named decision maker | Hours lost waiting for approval | Name people and a trigger in advance |
| Recovery steps only in someone's head | That person is on leave during the disaster | Script it and keep it in Git |
| Confusing RTO with MTTR | Targets and measurements get mixed up | RTO is the promise, MTTR is the result |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RTO? | Maximum acceptable downtime after a disruption, set by the business in advance |
| RTO vs MTTR? | RTO is a target per service; MTTR is the measured average from incidents |
| RTO vs RPO? | RTO is time to recover; RPO is how much data you can lose |
| How do you choose a DR strategy? | Match backup, pilot light, warm standby or active active to the RTO and cost |
| How do you know you meet your RTO? | Timed drills, step by step budget, scripted recovery |

#### A weak answer and a strong one

> RTO is recovery time objective. It is how fast we recover from a disaster. Ours was 4 hours.

> RTO is the longest a service may stay down after a disruption, agreed with the business before anything fails. For our loan API we worked it out from about ₹9 lakh per hour of blocked disbursals and set 1 hour. Our backup based plan took 6.4 hours in a drill, so we moved to warm standby with a cross region replica and Route 53 failover, and the next drill took 38 minutes.

The strong answer shows where the number came from, admits that the first drill failed and explains the design change. Interviewers value that honesty far more than a perfect number nobody tested.

---

## 10. Try This Today

About 45 minutes, free, no cloud account needed.

- **Write an RTO budget:** pick one service you know and list every recovery step with an honest time estimate. Does the total fit the RTO your team claims?
- **Time a local restore:** run PostgreSQL in Docker, load about 1.5 GB of test data with `pgbench -i -s 100`, take a `pg_dump`, then time `pg_restore` into a new container. Multiply up to your real database size.
- **Read the Terraform:** run `terraform init -backend=false` and `terraform validate` on the Route 53 example to see failover records without touching AWS.

---

## 11. Key Takeaways

- RTO is the maximum downtime the business accepts after a disruption, set before anything breaks.
- Derive it from the cost of downtime and set it per service tier.
- Recovery is a chain of steps, and detection plus decision time count against the RTO.
- Backup and restore, pilot light, warm standby and active active buy lower RTOs at higher cost.
- Only a timed, scripted drill proves that an RTO is real.
- Next up is **RPO**, which sets how much data you can afford to lose and completes the pair every DR plan needs.
