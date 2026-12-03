# Incident Response

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-incident-response

Ayaan was the senior DevOps engineer at a B2B invoicing SaaS company in Hyderabad with about 4,000 business customers. At 4:05 PM on a Thursday a developer pushed a repository to a public GitHub account by mistake. Inside it was a `.env` file with an AWS access key for the CI user. At 4:11 PM, six minutes later, that key was already being used from an IP address outside India.

What followed was chaos. GuardDuty alerts reached the on call phone, and within twenty minutes 30 people were in one Slack thread. Someone terminated the 24 unknown EC2 instances, destroying the only evidence of what they had done. Someone else deleted the key, but nobody checked what the attacker had created with it. Nobody wrote down times. The founders asked for updates every five minutes. The team thought it was over by 1 AM. Two days later the attacker came back through an IAM user called `backup-admin` that had been created in the first ten minutes. The total cloud bill from both rounds was about ₹4.6 lakh, and the company could not say for certain whether customer invoices had been read.

![Map of this topic. A black header node, Incident Response, points to six parts. The lifecycle, prepare, detect and contain. Containment commands for keys, instances and pods. Roles and severity, who decides what. After the fire, postmortem and CERT-In reporting. Triage with CloudTrail, what did the key do. And interview questions, what they really ask.](../images/security-devsecops-incident-response/1796024643349-24915327.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Incident Response Is

> 💡 **In one line**
> 
> Incident response is the planned, practised process a team follows to confirm a security incident, limit the damage, remove the attacker, restore service and learn from it, with clear roles and a written record of every step.

The previous topic ended when a real alert fired and someone confirmed it. Incident response is everything after that. The key word is **planned**. Ayaan's team had skilled engineers and good tools. What they lacked was an agreed order of actions and an agreed person in charge, so smart people worked against each other.

An **event** is anything observable, such as a login. An **incident** is an event, or a set of them, that harms or threatens confidentiality, integrity or availability. A leaked key used by an outsider is an incident. A failed login is usually just an event.

---

## 2. The Incident Response Lifecycle

Most teams follow the lifecycle from NIST Special Publication 800-61 or the six SANS steps. NIST published Revision 3 of 800-61 in 2025, which maps incident response onto the NIST Cybersecurity Framework 2.0 functions. The phases below, from Revision 2, are still how most runbooks and interviewers describe the work.

![Incident response lifecycle in two rows. Top row from left: preparation with runbooks, roles and access; detect and analyse, confirm and scope, in yellow; contain, stop the spread, in yellow. Contain leads down to the bottom row: eradicate, remove persistence; recover, rebuild and watch; and lessons learned, a blameless postmortem, shown in black.](../images/security-devsecops-incident-response/1796024644321-976182273.png)

*Lessons learned feed the next round of preparation, so every incident makes the team better.*

| NIST 800-61 Rev 2 phase | SANS steps | What it means in a cloud team |
|---|---|---|
| Preparation | Preparation | Runbooks, on call rota, break glass access, logging switched on |
| Detection and Analysis | Identification | Confirm the alert, find the scope with CloudTrail and logs |
| Containment, Eradication and Recovery | Containment, Eradication, Recovery | Revoke keys, isolate hosts, remove backdoors, rebuild from clean images |
| Post Incident Activity | Lessons Learned | Blameless postmortem, action items, regulator and customer notices |

---

## 3. Roles and Severity: Who Decides What

The single most useful change Ayaan made was to name one **incident commander** for every serious incident. The commander does not type commands. The commander decides, delegates and keeps time.

- **Incident commander:** owns decisions and priorities, and declares when the incident is over.
- **Technical lead:** runs the investigation and containment commands, and can bring in specialists.
- **Scribe:** writes a timestamped log of every finding, decision and command.
- **Communications lead:** updates founders, customers and regulators on a fixed schedule, so engineers are not interrupted.

| Severity | Example | Who joins | Update cadence |
|---|---|---|---|
| SEV1 | Production keys leaked and used, or customer data likely exposed | Commander, full response team, leadership informed | Every 30 minutes |
| SEV2 | Single production host compromised, no data access seen yet | Commander and security on call | Every hour |
| SEV3 | Malware on one laptop, contained by endpoint tool | Security on call | Daily |
| SEV4 | Policy violation, such as a public test bucket with no data | Owning team via ticket | On closure |

> **Note**
> 
> Create a fresh channel for each incident, such as #inc-2026-031-leaked-key, and keep it small. Leadership gets updates in a separate channel. Thirty people in one thread is how Ayaan's first incident lost two hours.

---

## 4. Detection and Analysis: Scope Before You Act

Before deleting anything, find out what the compromised identity did. CloudTrail keeps 90 days of management events in event history for free. IAM is a global service, and its events, such as `CreateUser`, are recorded in the US East (N. Virginia) Region, so check `us-east-1` as well as your own Region.

```bash
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=AccessKeyId,AttributeValue=AKIAIOSFODNN7EXAMPLE \
  --start-time 2026-11-12T10:30:00Z \
  --query 'Events[].[EventTime,EventName,Username]' \
  --output table \
  --region us-east-1
```

*List every API call made with the leaked key, starting just before the push to GitHub.*

With AWS CLI v2, the output for a leaked key looks like this; the times are UTC and your events will differ:

```plaintext
-------------------------------------------------------------
|                        LookupEvents                       |
+---------------------------+-------------------+-----------+
| 2026-11-12T10:44:52+00:00 | CreateAccessKey   | ci-deploy |
| 2026-11-12T10:44:31+00:00 | AttachUserPolicy  | ci-deploy |
| 2026-11-12T10:44:09+00:00 | CreateUser        | ci-deploy |
| 2026-11-12T10:41:37+00:00 | ListUsers         | ci-deploy |
| 2026-11-12T10:41:04+00:00 | GetCallerIdentity | ci-deploy |
+---------------------------+-------------------+-----------+
```

Read it from the bottom. `GetCallerIdentity` is the attacker checking whose key it is. Then `CreateUser`, `AttachUserPolicy` and `CreateAccessKey`: a new identity for coming back later. That one line of evidence is what Ayaan's team missed the first time.

---

## 5. Containment: Stop the Spread

Containment should be fast and reversible, and it should keep evidence. For a leaked IAM user key, two actions matter: disable the key, and attach an explicit deny. Disabling the key stops new requests signed with it, but temporary credentials already issued from it can stay valid. An explicit deny on the user blocks those too, because a deny always wins in IAM policy evaluation.

```bash
#!/bin/bash
set -euo pipefail

user_name="$1"
key_id="$2"
incident="$3"

aws iam update-access-key \
  --user-name "$user_name" \
  --access-key-id "$key_id" \
  --status Inactive

aws iam put-user-policy \
  --user-name "$user_name" \
  --policy-name "deny-all-${incident}" \
  --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Deny","Action":"*","Resource":"*"}]}'

aws iam list-access-keys --user-name "$user_name" --output table
echo "$(date -u +%FT%TZ) contained $user_name key $key_id for $incident"
```

*contain-iam-user.sh: run it for the leaked CI user and again for every user the attacker created.*

```plaintext
------------------------------------------------------------------------------------
|                                  ListAccessKeys                                  |
+----------------------------------------------------------------------------------+
||                               AccessKeyMetadata                                ||
|+-----------------------+----------------------------+-----------+---------------+|
||      AccessKeyId      |         CreateDate         |   Status  |    UserName   ||
|+-----------------------+----------------------------+-----------+---------------+|
||  AKIAIOSFODNN7EXAMPLE |  2026-03-02T06:12:44+00:00 |  Inactive |  ci-deploy    ||
|+-----------------------+----------------------------+-----------+---------------+|
2026-11-12T11:02:18Z contained ci-deploy key AKIAIOSFODNN7EXAMPLE for IR-2026-031
```

#### Isolating an EC2 instance without destroying it

```bash
aws ec2 create-snapshot \
  --volume-id vol-0a1b2c3d4e5f67890 \
  --description "IR-2026-031 evidence" \
  --tag-specifications 'ResourceType=snapshot,Tags=[{Key=incident,Value=IR-2026-031}]'

aws ec2 modify-instance-attribute \
  --instance-id i-0123456789abcdef0 \
  --groups sg-0f00dbad0c0ffee11
```

*Snapshot the disk first, then move the instance to a quarantine security group with no inbound or outbound rules.*

Changing a security group does not always cut connections that are already open, because tracked connections can continue. For a hard cut, also add a deny rule for the instance in the subnet's network ACL.

#### Quarantining a Kubernetes pod

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: quarantine
  namespace: payments
spec:
  podSelector:
    matchLabels:
      quarantine: "true"
  policyTypes:
    - Ingress
    - Egress
```

*No ingress or egress rules means selected pods get no traffic, as long as no other policy allows it.*

```bash
kubectl -n payments label pod payments-api-7d9f8c6b5-x2kqp quarantine=true
```

*Apply the label; the pod keeps running so its memory and files can still be examined.*

Network policies add up, so if another policy already allows traffic to that pod, the traffic is still allowed. Check with `kubectl -n payments get networkpolicy` before trusting the quarantine.

![Containment decision from top to bottom. A compromised resource is found. A yellow decision asks, is evidence needed? If yes, snapshot and isolate, snapshot the disk and cut the network. If no, disable or terminate, but only after the scope is known. Both paths lead to a yellow node, revoke credentials with a deny policy and rotate secrets, and finally a black node, contained, log every action with time.](../images/security-devsecops-incident-response/1796024645183-193657971.png)

*Evidence first, then credentials, then the written log.*

---

## 6. Eradication, Recovery and Reporting

Eradication removes everything the attacker left behind: extra IAM users and keys, new roles, Lambda functions, changed security groups, instances in Regions you never use. Recovery means rebuilding from known good images and Terraform code, not cleaning a compromised server by hand, and then watching closely for a few weeks.

In India, CERT-In's April 2022 directions require service providers and body corporates to report listed types of cyber incidents to CERT-In within 6 hours of noticing them. Unauthorised access to systems is on that list. If personal data may be involved, the Digital Personal Data Protection Act also brings breach notification duties. The communications lead should know these deadlines before any incident starts.

> 💡 **Blameless, not careless**
> 
> A blameless postmortem asks why the system allowed a key to reach a public repo, not who pushed it. The developer who made the mistake is often the best person to explain the gap. Blame makes people hide the next mistake, and hidden mistakes become bigger incidents.

---

## 7. Ayaan's Incident, Run Properly

Six months later a different key leaked through a misconfigured CI log. This time the runbook existed and had been practised twice in tabletop exercises.

1. **4 minutes:** the GuardDuty page is acknowledged and Ayaan declares SEV1, opening #inc-2026-047.
2. **8 minutes:** an incident commander is named, and a scribe starts the timeline document.
3. **15 minutes:** CloudTrail lookup in us-east-1 and ap-south-1 shows the key made 41 calls, including one CreateUser.
4. **19 minutes:** contain-iam-user.sh runs for the CI user and the new user; two instances are snapshotted and moved to the quarantine group.
5. **35 minutes:** the communications lead files the CERT-In report and posts a holding note to leadership.
6. **48 minutes:** every secret the CI user could read is rotated; the incident moves to recovery and monitoring.
7. **Next week:** a blameless postmortem adds secret scanning with push protection and moves CI to OIDC roles with no long lived keys.

The extra bill was ₹1,900, and S3 data events in CloudTrail showed the invoice bucket was never read.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Terminating compromised instances immediately | Disk and memory evidence is gone forever | Snapshot and isolate first, terminate later |
| Deleting only the leaked key | Attacker returns through a user they created | Scope with CloudTrail and remove all persistence |
| No single person in charge | Engineers undo each other's work | Name an incident commander in the first minutes |
| No timeline written during the incident | Postmortem and regulator report are guesses | Assign a scribe who logs times and commands |
| Checking CloudTrail only in your Region | IAM changes are missed | Also check us-east-1 for global service events |

---

## 9. Common Myths

**✅ Pros**

- Reality: a practised, simple runbook beats a talented team improvising.
- Reality: containment and evidence go together; snapshot first, then isolate.
- Reality: most incidents need a few people and one clear commander.
- Reality: reporting deadlines like CERT-In's 6 hours start when you notice, not when you finish.

**❌ Cons**

- Myth: incident response is only for big companies with a security team.
- Myth: the fastest fix is always to delete or terminate the bad resource.
- Myth: everyone should join the incident channel to help.
- Myth: you report an incident after the investigation is complete.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through the incident response lifecycle | Preparation, detection and analysis, containment, eradication, recovery, lessons learned |
| An AWS key leaked on GitHub. What do you do? | Disable key, deny policy, CloudTrail scope including us-east-1, remove created users, rotate secrets |
| Why not terminate a compromised instance at once? | Evidence is lost; snapshot and isolate with a quarantine security group |
| What does an incident commander do? | Decides, delegates, keeps time, does not run commands |
| What is a blameless postmortem? | Focus on system gaps and timeline, produce owned action items |

#### A weak answer and a strong one

> I would delete the leaked key and terminate any strange instances, then tell the team to be more careful.

> I would declare a SEV1, name a commander and a scribe, then disable the key and attach an explicit deny so issued session tokens stop working too. I would scope with CloudTrail in us-east-1 and our own Region, snapshot and isolate any new instances, remove users the attacker created and rotate every secret the key could reach. Then CERT-In within 6 hours, and a blameless postmortem that moves CI to OIDC roles.

---

## 11. Try This Today

Run a 30 minute drill in a free tier AWS account, with no real risk.

- **Set up:** create an IAM user called `ir-drill` with no permissions and generate one access key.
- **Use it:** configure a CLI profile with that key and run `aws sts get-caller-identity --profile ir-drill`.
- **Contain:** run the contain-iam-user.sh script from Section 5 against `ir-drill` from your admin profile.
- **Investigate:** after a few minutes, use `lookup-events` with the key ID and find your own GetCallerIdentity call.
- **Write it up:** a one page timeline with times, actions and two action items, then delete the user.

---

## 12. Key Takeaways

- Incident response is a planned process with roles, not a group of people reacting at once.
- Scope before you act: CloudTrail shows what a key did, including global IAM events in us-east-1.
- Contain with reversible steps: disable keys, add explicit denies, snapshot and isolate.
- Eradicate all persistence, recover from clean code and images, and report on time to CERT-In.
- Blameless postmortems turn each incident into better preparation.
- Next up is **Forensics Basics**, which shows how to collect and examine the evidence you were careful to keep.
