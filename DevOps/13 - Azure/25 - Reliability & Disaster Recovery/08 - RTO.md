# RTO

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-rto

Saanvi was the only SRE at an online test prep company in Noida. Every Sunday about 60,000 students sat a three hour mock exam, served by six VMs and an Azure SQL database in Central India. The VMs were already replicated to South India with Azure Site Recovery, so on paper the company had disaster recovery. The board slide even said "DR: done".

In March the company ran its first full DR drill on a quiet weekday. Saanvi started a timer when the primary was cut off and stopped it when a test student could log in from South India. The timer read 3 hours 40 minutes. On a Sunday that would mean every student missing the exam, a free retake for all of them and roughly ₹18 lakh in refunds and support costs. The founder asked how long they could afford to be down, and the answer from the academic team was clear: 30 minutes, or the exam window is lost. That number is the RTO, and this lesson follows how Saanvi got from 220 minutes to under 30.

![Map of this topic. A black header node labelled RTO points to a dashed box with six parts. What RTO means, downtime you can accept, in yellow. Where time goes, detect, decide and recover, in yellow. Azure options, minutes versus hours. Faster failover, Traffic Manager and listeners. Measuring in drills, timers and test failovers. And interview questions, what they really ask, in grey.](../images/azure-rto/1796034142442-243478946.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RTO Actually Means

> 💡 **In one line**
> 
> Recovery Time Objective (RTO) is the maximum time, agreed by the business, between a service going down and it being usable again, before the outage causes unacceptable damage.

RTO looks forward from the moment of failure. If the RTO is 30 minutes, the clock starts when users stop being served and stops when they can use the service again. Not when the VMs boot, not when the database is online, but when a real user can finish a real task.

| Term | Question it answers | Saanvi's exam platform |
|---|---|---|
| RPO | How much data can we lose? | 1 minute of answers |
| RTO | How long can we be down? | 30 minutes |
| MTTR | How long do we take on average to recover? | Measured from real incidents |
| SLA or SLO | How available must we be over a month? | 99.9% for the exam service |

RTO is a target for one big event. MTTR is an average across many incidents. You can have a good MTTR from small restarts and still miss the RTO badly the one day a region fails.

---

## 2. Where Recovery Time Really Goes

People think recovery time is the failover button. In Saanvi's drill, the button was a small part. The time was spread over six stages.

![Two rows showing the stages of recovery time. Top row: failure in black, the region stops answering. Detect in yellow, an alert fires. Decide in yellow, someone says fail over. Bottom row: recover, the VMs and database switch. Redirect, DNS points to the DR region. Verify in black, users can log in.](../images/azure-rto/1796034143421-777015427.png)

*The RTO clock covers all six stages, and the human ones in yellow are usually the slowest.*

| Stage | Drill in March | What caused the delay |
|---|---|---|
| Detect | 25 minutes | No alert; the team learned from a support ticket |
| Decide | 50 minutes | Only the CTO could approve, and the CTO was on a flight |
| Recover | 70 minutes | VMs failed over one by one, connection strings edited by hand |
| Redirect | 45 minutes | DNS record had a TTL of 1 hour |
| Verify | 30 minutes | No test checklist, so people clicked around |
| Total | 220 minutes | Against a 30 minute target |

> Your RTO is only as fast as the slowest human step. Automation fixes the machine steps; decisions need to be made before the incident.

---

## 3. RTO of Common Azure Options

Different recovery methods land in very different ranges. The figures below are typical values and Microsoft documented targets; your real number comes only from a drill.

| Option | What happens at recovery | Typical RTO |
|---|---|---|
| Azure SQL geo restore | A new database is built from geo redundant backups | Microsoft documents up to 12 hours |
| Azure SQL failover group, customer managed | Secondary becomes primary when you trigger it | Seconds to a minute for the switch itself |
| Azure SQL failover group, Microsoft managed | Waits for the grace period you set, at least 1 hour | 1 hour or more |
| Azure Backup restore of a VM | Disks are restored from a recovery point | Often hours, depends on disk size |
| Azure Site Recovery recovery plan | Replicated VMs start in the target region in a set order | Minutes |
| Second region already running (active active) | Traffic simply stops going to the failed region | Seconds to a few minutes |

> **Note**
> 
> A short RTO costs money, because you keep infrastructure ready in another region. The next topic, Disaster Recovery Strategies, covers how to choose between backup and restore, pilot light, warm standby and active active.

---

## 4. Cutting Detection Time

You cannot start recovering until you know something is wrong. Saanvi added an Azure Monitor availability test that hits the health endpoint from several locations and alerts the on call phone. Users should never be your monitoring system.

For the region failover itself, Saanvi put Azure Traffic Manager in front of the two regions with priority routing. Traffic Manager is DNS based: it probes each endpoint and only hands out the address of a healthy one.

```bash
az network traffic-manager profile create --name tm-exam --resource-group rg-exam-global \
  --routing-method Priority --unique-dns-name exam-prep-tm --ttl 30 \
  --protocol HTTPS --port 443 --path /healthz \
  --interval 10 --timeout 5 --max-failures 3
```

*Probe every 10 seconds, mark an endpoint down after 3 failures, and let resolvers cache the answer for only 30 seconds.*

Worst case, detection takes about 3 probes of 10 seconds plus a timeout, and clients move within the 30 second TTL. That turns a 45 minute redirect into about 2 minutes. The fast 10 second probe interval costs a little extra per endpoint, which was trivial next to ₹18 lakh.

```bash
az network traffic-manager endpoint list --profile-name tm-exam --resource-group rg-exam-global \
  --query "[].{name:name, priority:priority, status:endpointMonitorStatus}" --output table
```

During the next drill, a minute after Central India was cut off, the output looked like this.

```plaintext
Name          Priority    Status
------------  ----------  --------
exam-cin      1           Degraded
exam-sin      2           Online
```

---

## 5. Cutting Recovery Time

Two changes removed most of the 70 manual minutes.

#### A failover group listener instead of server names

The app used to connect to `exam-sql-cin.database.windows.net`. After a failover that server is the secondary, so every app needed a new connection string. A failover group gives a listener name that always points at the current primary.

```plaintext
Server=tcp:fg-exam.database.windows.net,1433;Database=exams;Authentication=Active Directory Default;Encrypt=True;
```

*The read write listener. A read only listener, fg-exam.secondary.database.windows.net, points at the secondary.*

#### An ASR recovery plan instead of one VM at a time

A recovery plan groups the VMs, starts them in order (database tier helpers first, then the API, then the web tier) and can run Azure Automation runbooks between groups. Saanvi tested it without touching production using a test failover into an isolated virtual network.

```powershell
$vault = Get-AzRecoveryServicesVault -Name "rsv-exam-dr" -ResourceGroupName "rg-exam-dr"
Set-AzRecoveryServicesAsrVaultContext -Vault $vault
$plan = Get-AzRecoveryServicesAsrRecoveryPlan -Name "rp-exam-portal"
$vnetId = (Get-AzVirtualNetwork -Name "vnet-exam-drtest" -ResourceGroupName "rg-exam-dr").Id
$job = Start-AzRecoveryServicesAsrTestFailoverJob -RecoveryPlan $plan -Direction PrimaryToRecovery -AzureVMNetworkId $vnetId
Get-AzRecoveryServicesAsrJob -Job $job | Select-Object State, StartTime, EndTime
```

*Runs a test failover of the whole plan into an isolated network. Clean it up afterwards with Start-AzRecoveryServicesAsrTestFailoverCleanupJob.*

Checked again about ten minutes later, the job showed this; your times will differ.

```plaintext
State     StartTime             EndTime
-----     ---------             -------
Succeeded 11/19/2026 5:02:11 AM 11/19/2026 5:10:48 AM
```

![Two rows showing failover traffic. Top row: the student browser asks for exam.example.com. Traffic Manager, highlighted in yellow, probes every 10 seconds. The Central India endpoint has failed 3 probes. Bottom row: South India, the priority 2 endpoint, now gets the traffic. The failover group listener, highlighted in yellow, keeps the same database name. In black, the exam continues on the same URL for students.](../images/azure-rto/1796034144254-353759483.png)

*Health probes, a short DNS TTL and a stable database name remove most of the manual steps.*

---

## 6. Measuring RTO in a Drill

An RTO you have never measured is a guess. Saanvi wrote a tiny script that runs from a laptop outside Azure during every drill. It records when the public URL stops returning 200 and when it comes back.

```bash
#!/usr/bin/env bash
set -uo pipefail

URL="https://exam.example.com/healthz"
down_since=""

while true; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")
  now=$(date +%s)
  if [[ "$code" == "200" ]]; then
    if [[ -n "$down_since" ]]; then
      echo "$(date -u +%H:%M:%S) back up after $(( (now - down_since) / 60 )) min $(( (now - down_since) % 60 )) s"
      exit 0
    fi
  elif [[ -z "$down_since" ]]; then
    down_since=$now
    echo "$(date -u +%H:%M:%S) down, HTTP $code"
  fi
  sleep 5
done
```

*measure-downtime.sh, checked with shellcheck. HTTP 000 means curl got no response at all.*

```plaintext
04:31:05 down, HTTP 000
04:52:40 back up after 21 min 35 s
```

> 💡 **Measure what users feel**
> 
> The portal showed the VMs running in South India at minute 16, but the script saw a healthy response only at minute 21, after the app had reconnected and warmed up. The RTO is the second number. Always time the user journey from outside the cloud, not the status of resources in the portal.

---

## 7. Saanvi's Recovery, Replayed

Six weeks after the first drill, the team ran the same exercise with the new setup.

1. **Detect, 2 minutes:** the availability test failed from three locations and paged the on call engineer.
2. **Decide, 5 minutes:** a written rule said that if Central India is down for 5 minutes during an exam, the on call engineer fails over without waiting for anyone.
3. **Recover, 9 minutes:** the ASR recovery plan started the VMs in order, and the failover group switched the database.
4. **Redirect, 1 minute:** Traffic Manager was already sending students to South India.
5. **Verify, 4 minutes:** a checklist of five actions: log in, open a test, answer, submit, see a score.

The measured total was 21 minutes against a 30 minute RTO. The board slide changed from "DR: done" to "RTO 30 minutes, last measured 21 minutes on 19 November".

---

## 8. Common Myths

**✅ Pros**

- Reality: RTO ends when users can work again, not when servers report healthy.
- Reality: decisions and approvals often take longer than the technical failover.
- Reality: DNS caching can add as much time as the TTL to a region switch.
- Reality: only a timed drill tells you the RTO you actually have.

**❌ Cons**

- Myth: RTO is the time the failover command takes.
- Myth: if failover is automated, the RTO is automatically small.
- Myth: DNS changes take effect for everyone straight away.
- Myth: having Site Recovery configured means the RTO is met.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long DNS TTL on the public record | Clients keep hitting the dead region for an hour | Use Traffic Manager or Front Door with short TTLs |
| Server names in connection strings | Every app needs editing after failover | Use the failover group listener name |
| Approval from one senior person | The decision waits for whoever is unreachable | Write failover criteria the on call can act on |
| Timing only infrastructure | Reported RTO looks better than what users felt | Time the user journey from outside Azure |
| Never running a drill | Missing permissions and quotas appear during the real outage | Run a test failover every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RTO? | Maximum acceptable downtime set by the business, measured until users can work |
| RTO vs RPO vs MTTR? | Downtime target, data loss target, average actual recovery time |
| How do you reduce RTO in Azure? | Detection alerts, ASR recovery plans, failover group listeners, Traffic Manager or Front Door |
| Why can DNS hurt RTO? | Resolvers cache records for the TTL, so keep it short on failover records |
| How do you prove your RTO? | Timed drills and test failovers, measured from outside |

#### A weak answer and a strong one

> RTO is recovery time objective. We use Azure Site Recovery so our RTO is very low.

> RTO is the longest outage the business can accept, and it ends when users can work, not when VMs boot. Our exam platform needed 30 minutes. Our first drill took 220 minutes, mostly detection, approvals and a one hour DNS TTL. We added availability alerts, written failover criteria, an ASR recovery plan, a failover group listener and Traffic Manager with a 30 second TTL. The next drill measured 21 minutes.

The strong answer splits recovery time into stages, names the fix for each one and ends with a measured result.

---

## 11. Try This Today

You can watch a DNS based failover happen in about 30 minutes on an Azure free account.

- **Create two web apps:** deploy two free tier App Service apps in different regions.
- **Add Traffic Manager:** create a Priority profile with a 30 second TTL and add both apps as external endpoints using their azurewebsites.net names.
- **Break the primary:** stop the first app with `az webapp stop` and note the time.
- **Watch:** run `nslookup` on the Traffic Manager name every few seconds and note how long the answer takes to change to the second app.
- **Clean up:** delete the resource group when you are done.

---

## 12. Key Takeaways

- RTO is the maximum downtime the business accepts, measured until users can work again.
- Recovery time is detection, decision, recovery, redirect and verification, and the human stages are often slowest.
- Azure options range from seconds with active active to hours with geo restore or VM restore.
- Failover group listeners, ASR recovery plans and Traffic Manager or Front Door remove most manual steps.
- Only a timed drill, measured from outside, tells you your real RTO.
- Next up is **Disaster Recovery Strategies**, which compares backup and restore, pilot light, warm standby and active active, and shows how to pick one from your RTO and RPO.
