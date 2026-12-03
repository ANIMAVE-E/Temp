# Threat Detection

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-threat-detection

Reyansh was the lead cloud engineer at a logistics company in Chennai that ran about 40 microservices on AWS. Delivery partners, warehouse staff and around 9 lakh customers depended on it every day. One Monday the support team forwarded a strange complaint: a customer had received a scam call from someone who knew their exact parcel, address and phone number.

It took Reyansh two weeks to piece together what had happened. A developer had pushed an old AWS access key to a public GitHub repo for a weekend side project. Someone found it within hours. They created a new IAM user called `support-backup` with admin rights, stopped the CloudTrail trail, and then over three nights copied about 60 GB of shipment data out of S3. The attacker had been inside for 26 days. Every step had been visible to AWS, but nobody was looking for any of them. There was no GuardDuty, no rule and no alert. The company did not find the attack. A customer did.

![Map of this topic. A black header node, Threat Detection, points to six parts. What detection is, spotting attacks early. Detections as code, Sigma and EventBridge. Four methods, from signature to anomaly. Testing detections with Stratus Red Team. MITRE ATT&CK, thinking like an attacker. Interview questions, what they really ask.](../images/security-devsecops-threat-detection/1796027076550-889803080.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Threat Detection Is

> 💡 **In one line**
> 
> Threat detection is the practice of continuously analysing logs, events and behaviour from your systems to spot signs of an attack, such as stolen credentials, persistence or data theft, early enough to stop it, and producing findings that people or automation can act on.

The previous topic built the place where data meets: a SIEM. Threat detection is the thinking that runs on top of that data. It answers one question over and over: *is something happening right now that should not be?*

Detection produces **findings**. A finding says something suspicious happened, to which resource, with what severity. Deciding which findings should wake a human is alerting, which is the next topic. The key metric here is **dwell time**: how long an attacker stays inside before you notice. Reyansh's dwell time was 26 days. The goal is minutes.

> Attackers do not need to be invisible. They only need you to not be looking.

---

## 2. Where Threats Leave Traces

An attacker cannot act without touching something. Each layer of your stack records a different kind of trace.

| Layer | Telemetry | Typical threat it reveals |
|---|---|---|
| Cloud control plane | CloudTrail, Azure Activity log, Google Cloud Audit Logs | New users, disabled logging, odd API calls |
| Identity | IAM Identity Center, Microsoft Entra ID sign in logs | Password spraying, logins from new countries |
| Network | VPC Flow Logs, DNS query logs | Connections to mining pools or command servers |
| Data | S3 data events, database audit logs | Bulk downloads, unusual readers |
| Hosts and containers | auditd, Falco, endpoint agents | Shells in containers, new binaries, privilege escalation |
| Kubernetes | API server audit log | New cluster-admin bindings, exec into pods |

In Reyansh's case the traces were all in the cloud control plane and data layers: `CreateUser`, `StopLogging` and thousands of `GetObject` calls from one unfamiliar IP address.

---

## 3. Four Ways to Detect a Threat

| Method | How it works | Strength | Weakness |
|---|---|---|---|
| Signature or IOC | Match known bad hashes, IPs, domains | Precise, few false alarms | Misses anything new |
| Rule or behaviour | Match a pattern, like logging turned off | Catches known techniques with any tool | Needs writing and tuning |
| Anomaly or baseline | Learn normal, flag big changes | Catches the unknown | Noisy until tuned |
| Threat intelligence | Enrich events with feeds of known attackers | Adds context fast | Feeds go stale |

Good programmes use all four. A signature catches a known crypto miner binary. A behaviour rule catches anyone stopping CloudTrail, whatever tool they use. An anomaly model notices that a developer's key, which normally reads 200 objects a day, just read 140,000. Threat intelligence tells you the source IP belongs to a known bad hosting range.

---

## 4. Thinking Like an Attacker With MITRE ATT&CK

**MITRE ATT&CK** is a free, public knowledge base of attacker tactics (the goal, like persistence) and techniques (the method, like creating a cloud account). Each technique has an ID. Mapping your detections to ATT&CK shows which steps of an attack you can see and which you cannot.

![Reyansh's attack mapped to MITRE ATT&CK, top to bottom. First row: initial access with a leaked key, technique T1078.004, then persistence with a new IAM user, T1136.003. Second row: defense evasion by stopping logging, T1562.008, highlighted yellow, then collection of 60 GB from S3, T1530. Collection leads to the black node at the bottom, detections, with one rule per step.](../images/security-devsecops-threat-detection/1796027077277-431108450.png)

*Every step of the attack had a known technique ID, and every step could have had a detection.*

- **T1078.004 Valid Accounts: Cloud Accounts:** the attacker logs in with real credentials, so nothing looks broken.
- **T1136.003 Create Account: Cloud Account:** a new IAM user keeps access even after the leaked key is deleted.
- **T1562.008 Disable or Modify Cloud Logs:** stopping CloudTrail blinds you. This one should always be high severity.
- **T1530 Data from Cloud Storage:** the actual theft, visible as a spike in S3 reads.

Reyansh made a simple sheet: one row per technique, a column for "do we detect it?" Before the incident, every row said no.

---

## 5. Managed Detection With Amazon GuardDuty

You do not have to write every detection yourself. **Amazon GuardDuty** analyses CloudTrail management events, VPC Flow Logs and DNS logs on its own, without you turning those logs on, and adds optional protection plans for S3, EKS, runtime monitoring and more. It is a Regional service, so enable it in every Region, ideally for the whole organisation through a delegated administrator account. New accounts get a 30 day free trial.

```bash
aws guardduty create-detector \
  --enable \
  --finding-publishing-frequency FIFTEEN_MINUTES \
  --region ap-south-1
```

```plaintext
{
    "DetectorId": "12abc34d567e8fa901bc2d34e56789f0"
}
```

When Reyansh replayed the attack in a sandbox account, GuardDuty produced these findings. The output is from that sandbox; your severities and findings will differ.

```bash
DETECTOR=12abc34d567e8fa901bc2d34e56789f0
read -r -a IDS < <(aws guardduty list-findings --detector-id "$DETECTOR" \
  --sort-criteria AttributeName=severity,OrderBy=DESC \
  --query 'FindingIds' --output text)
aws guardduty get-findings --detector-id "$DETECTOR" --finding-ids "${IDS[@]}" \
  --query 'Findings[].[Severity,Type]' --output text
```

```plaintext
8.0	Exfiltration:S3/AnomalousBehavior
5.0	Persistence:IAMUser/AnomalousBehavior
2.0	Stealth:IAMUser/CloudTrailLoggingDisabled
2.0	Discovery:S3/AnomalousBehavior
```

Look at the third line. GuardDuty rates `CloudTrailLoggingDisabled` as low severity, because teams sometimes change trails on purpose. For Reyansh's company, nobody should ever stop the trail outside Terraform. Managed detection gives you a strong baseline; your own rules encode what is normal for *your* environment.

---

## 6. Writing Detections as Code

Detection rules are code. They live in Git, get reviewed in pull requests and are tested before they go live.

![The detection as code pipeline in two rows. First row: write the rule as Sigma YAML in Git, then test it, highlighted yellow, where sample events must match, then review in a pull request. Second row: deploy to the SIEM or EventBridge, simulate the attack with Stratus Red Team, and end with the black node, a trusted detection that fires with few false alarms.](../images/security-devsecops-threat-detection/1796027077971-502567655.png)

*A detection you have never seen fire is a hope, not a control.*

#### A vendor neutral rule with Sigma

**Sigma** is an open YAML format for detection rules. Tools like sigma-cli convert one rule into Splunk SPL, Elastic queries, Microsoft Sentinel KQL and more. This rule flags anyone creating IAM users or access keys except the Terraform CI role.

```yaml
title: IAM User or Access Key Created Outside CI
id: 7c2e9b41-5d3a-4f8e-a1b6-0e4d2c9f8a17
status: test
description: Detects IAM users, login profiles or access keys created by anything other than the Terraform CI role
references:
  - https://attack.mitre.org/techniques/T1136/003/
author: Platform Security
date: 2026-11-30
tags:
  - attack.persistence
  - attack.t1136.003
  - attack.t1098.001
logsource:
  product: aws
  service: cloudtrail
detection:
  selection:
    eventSource: iam.amazonaws.com
    eventName:
      - CreateUser
      - CreateLoginProfile
      - CreateAccessKey
  filter_ci:
    userIdentity.arn|startswith: 'arn:aws:sts::111122223333:assumed-role/terraform-ci/'
  condition: selection and not filter_ci
falsepositives:
  - Break glass user created during a documented emergency
level: high
```

*selection lists what to match, filter_ci removes the known good actor, and the tags map the rule to ATT&CK.*

#### A real time rule with EventBridge

For the most critical events you can react inside AWS itself. CloudTrail management events also flow to Amazon EventBridge, and this pattern matches any attempt to stop or weaken a trail. Create it in each Region you use.

```json
{
  "source": ["aws.cloudtrail"],
  "detail-type": ["AWS API Call via CloudTrail"],
  "detail": {
    "eventSource": ["cloudtrail.amazonaws.com"],
    "eventName": ["StopLogging", "DeleteTrail", "UpdateTrail", "PutEventSelectors"]
  }
}
```

*stop-logging.json: an EventBridge event pattern. Every listed field must match for the rule to fire.*

Before deploying, test the pattern against a saved sample event in the EventBridge envelope:

```bash
aws events test-event-pattern \
  --event-pattern file://stop-logging.json \
  --event file://sample-stoplogging-event.json
```

```plaintext
{
    "Result": true
}
```

> 💡 **Detect the blindfold first**
> 
> If you only write one custom detection this week, make it the one for logging being stopped, deleted or changed. An attacker who disables your logs turns every other detection off with it.

---

## 7. Testing Detections Before Attackers Do

**Stratus Red Team** is an open source tool that safely runs real cloud attack techniques in a test account, each one mapped to ATT&CK. It creates what it needs with Terraform, runs the technique and cleans up afterwards.

```bash
stratus detonate aws.defense-evasion.cloudtrail-stop
stratus detonate aws.persistence.iam-create-admin-user
stratus cleanup --all
```

*Run only in a sandbox account. Each detonate prepares the resources it needs, then runs the attack step.*

Reyansh's team followed these steps to close every gap on the sheet:

1. **Enable GuardDuty everywhere:** all Regions, all accounts, through a delegated administrator.
2. **Map the attack:** list the four ATT&CK techniques from the incident and mark which had a detection.
3. **Write rules as code:** the Sigma rule for IAM persistence and the EventBridge pattern for trail changes, reviewed in pull requests.
4. **Test with samples:** each rule must match a saved real event before it merges.
5. **Simulate monthly:** Stratus Red Team detonates each technique in the sandbox, and the team checks the finding appears.
6. **Measure:** track dwell time and false alarms per rule.

Five months later a contractor's key leaked through a public CI log. Within 2 minutes the IAM rule flagged a `CreateUser` call from an unknown IP. GuardDuty raised an anomalous behaviour finding at the same time. The key was disabled and the new user deleted 9 minutes after the first call. Dwell time had gone from 26 days to 9 minutes, and not one object left S3.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| GuardDuty in one Region only | Attackers launch resources where nobody looks | Enable it in every Region and account |
| Trusting default severities | Logging disabled shows up as low and gets ignored | Add your own high severity rules for critical events |
| Rules nobody tests | A log format change silently breaks them | Test with sample events and simulate attacks |
| Only signature detection | New tools and living off the land go unseen | Mix behaviour, anomaly and intel methods |
| No filter for known automation | CI jobs trigger the rule every day | Filter the exact CI role, not whole accounts |
| Detection without logs | Rules have nothing to match | Confirm CloudTrail, flow and audit logs flow first |

---

## 9. Common Myths

**✅ Pros**

- Reality: most cloud attacks use valid credentials, so behaviour matters more than malware signatures.
- Reality: managed services like GuardDuty are a baseline; your own rules capture what is normal for you.
- Reality: a few tested, high quality rules beat hundreds of untested ones.
- Reality: detection works best when it assumes prevention will sometimes fail.

**❌ Cons**

- Myth: antivirus and a firewall are enough to detect attacks.
- Myth: turning on GuardDuty means threat detection is done.
- Myth: more rules always means better detection.
- Myth: if prevention is strong, detection is not needed.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is threat detection? | Analysing telemetry to find attacks early, findings, dwell time |
| Signature versus anomaly detection? | Known bad patterns versus deviations from a baseline, trade offs in noise |
| How do you use MITRE ATT&CK? | Map detections to techniques, find gaps, prioritise coverage |
| What would you detect first in AWS? | Logging stopped, new IAM users or keys, root use, GuardDuty in all Regions |
| How do you know a detection works? | Sample event tests, attack simulation like Stratus Red Team, tracking false alarms |

#### A weak answer and a strong one

> We use GuardDuty, so AWS tells us when there is a threat.

> GuardDuty runs in every Region as our baseline, but we map our detections to MITRE ATT&CK and add our own rules where the defaults fall short. For example, GuardDuty rates CloudTrail logging disabled as low, so we have a high severity EventBridge rule for it. Our rules are Sigma files in Git, tested with sample events, and we run Stratus Red Team monthly. That took our dwell time on a real leaked key down to 9 minutes.

---

## 11. Try This Today

This takes about 45 minutes in a personal AWS sandbox account and stays inside the GuardDuty free trial.

- **Enable GuardDuty:** run the `create-detector` command above in your main Region.
- **Generate safe findings:** run `aws guardduty create-sample-findings --detector-id <id> --finding-types Stealth:IAMUser/CloudTrailLoggingDisabled` and read the finding in the console.
- **Map one technique:** open the ATT&CK page for T1562.008 and note which logs would show it in your account.
- **Write one Sigma rule:** copy the IAM rule above, change the CI role ARN and check it with `yamllint`.
- **Clean up:** disable or delete the detector when you finish if you do not want to keep it after the trial.

---

## 12. Key Takeaways

- Threat detection turns telemetry into findings early enough to stop an attack; dwell time is the number to shrink.
- Use signatures, behaviour rules, anomaly baselines and threat intelligence together.
- Map detections to MITRE ATT&CK to see which attack steps you are blind to.
- GuardDuty is a strong managed baseline, but its default severities do not know your environment.
- Treat detections as code: write them in Git, test them with sample events and simulate attacks regularly.
- Next up is **Security Alerts**, which decides which of these findings should interrupt a human, how fast, and through which channel.
