# Security Alerts

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-alerts

Myra joined the security team of an edtech company in Pune that ran its platform on AWS in the Mumbai region, ap-south-1. The team had switched on Amazon GuardDuty, installed Falco on the Kubernetes nodes and pointed everything at one Slack channel called #security. By Myra's third week that channel received about 1,400 messages a week. Port probes, a scanner job that tripped the same rule every night, test pods that opened shells. People had muted it.

On a Saturday night one message in that channel was different. GuardDuty reported that an access key belonging to a CI user was being used from an IP address it had never seen, and a few minutes later another finding said EC2 instances were talking to a known cryptocurrency mining pool. Nobody read either message until Monday morning. By then 18 GPU instances had run for 31 hours and the bill had grown by about ₹3.2 lakh. The detection had worked perfectly. The alerting had not. This topic is about the part that failed.

![Map of this topic. A black header node, Security Alerts, points to six parts. What an alert is, a finding for a human. Routing in practice, with EventBridge and Falco. Alert fatigue, noise hides attacks. Tuning, Myra's 1,400 alerts. Severity levels, page, ticket or dashboard. And interview questions, what they really ask.](../images/security-devsecops-security-alerts/1796024400955-940102414.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Alert Actually Is

> 💡 **In one line**
> 
> A security alert is a notification, raised from a detection finding, that tells a specific person a likely threat needs their attention now, with enough context for them to act.

The previous topic, Threat Detection, was about spotting suspicious behaviour. Detection produces **findings**: records that say something unusual happened. An **alert** is the decision to interrupt a human about a finding. Most findings should never become alerts. They belong in a dashboard or a search index where an analyst can look later.

A useful alert answers four questions without the responder opening five consoles: what happened, to which resource, how bad it is, and what to do first. If an alert cannot answer those, it is a log line wearing a siren.

- **Actionable:** there is a clear first step, such as disabling a key or isolating a pod.
- **Owned:** it goes to a named rotation, not a channel everyone has muted.
- **Rated:** it carries a severity that decides how fast someone must respond.
- **Linked:** it points to a runbook and to the raw finding for detail.

---

## 2. Why Alert Fatigue Is a Security Problem

When people see the same harmless alert every day, they stop reading alerts. That is not laziness. It is how humans adapt to noise. Several published reviews of large breaches found the attack had been detected and an alert had fired, but nobody acted on it because it was lost among thousands of others.

Myra's channel showed the classic signs. Two numbers made the problem visible to the team:

| Measure | Myra's team before | Healthy target |
|---|---|---|
| Alerts per week reaching humans | About 1,400 | Under 50 for a small team |
| Precision (alerts that needed action) | Under 2% | Above 50% for paging alerts |
| Acknowledged within 15 minutes | Almost none | Every critical page |
| Mean time to acknowledge (MTTA) | About 30 hours | Minutes for critical |
| Alerts with a runbook link | 0 | All paging alerts |

Precision is the share of alerts that turned out to need action. If you page someone twenty times and one page was real, precision is 5%, and the on call engineer learns that pages can be ignored. The goal is fewer, better alerts, not more coverage.

---

## 3. Severity Levels and Where Each One Goes

Severity decides the channel and the speed. Most tools have their own scale, so teams map them to one internal scale.

| Internal severity | Example finding | Where it goes | Expected response |
|---|---|---|---|
| Critical | Access key used from a new country, then mass instance launch | Page the on call through PagerDuty or Opsgenie | Acknowledge in 5 to 15 minutes, act now |
| High | Shell opened inside a production payments pod | Page during work hours, ticket at night | Same day |
| Medium | Security group opened port 22 to 0.0.0.0/0 | Ticket in Jira for the owning team | Within a few days |
| Low | Port probe on a public load balancer | Dashboard only | Reviewed weekly |

Amazon GuardDuty scores findings from 1.0 to 10.0 and groups them into bands, with 7.0 and above counted as High or worse. Falco rules carry a priority such as CRITICAL, ERROR, WARNING or NOTICE. Prometheus alerts carry whatever `severity` label you give them. Your routing rules translate all of these into the four internal levels.

![Flow of a security alert. Top row from left: a source such as GuardDuty or Falco produces a finding with a type and severity, which reaches a routing rule that checks severity, highlighted in yellow. The routing rule splits into three outcomes on the bottom row: high pages the on call, shown in black; medium opens a ticket; low goes to a dashboard only, shown in grey.](../images/security-devsecops-security-alerts/1796024401811-736956860.png)

*One routing rule turns many findings into three very different kinds of attention.*

---

## 4. Routing GuardDuty Findings on AWS

GuardDuty sends every finding to Amazon EventBridge as an event. An EventBridge rule with a numeric filter can pick only the serious ones and send them to an SNS topic that pages the on call. This is the rule Myra wrote first.

```json
{
  "source": ["aws.guardduty"],
  "detail-type": ["GuardDuty Finding"],
  "detail": {
    "severity": [{ "numeric": [">=", 7] }]
  }
}
```

*guardduty-high.json: match only GuardDuty findings with severity 7 or more.*

```bash
aws events put-rule \
  --name guardduty-high \
  --event-pattern file://guardduty-high.json \
  --region ap-south-1

aws events put-targets \
  --rule guardduty-high \
  --targets 'Id=pager,Arn=arn:aws:sns:ap-south-1:123456789012:sec-oncall' \
  --region ap-south-1
```

*Create the rule, then point it at the SNS topic that your paging tool subscribes to.*

Run from a laptop with the AWS CLI v2 configured, the first command prints the new rule ARN and the second reports any targets that failed:

```plaintext
{
    "RuleArn": "arn:aws:events:ap-south-1:123456789012:rule/guardduty-high"
}
{
    "FailedEntryCount": 0,
    "FailedEntries": []
}
```

> **Note**
> 
> The SNS topic needs a resource policy that allows events.amazonaws.com to publish to it. Without that, the rule matches events silently and nothing is delivered. Always test with a sample finding from the GuardDuty console before trusting the route.

---

## 5. Alerting on Runtime Behaviour With Falco

Falco watches system calls on Kubernetes nodes and raises an event when a rule condition matches. A rule that fires on every shell in every pod is noisy. A rule scoped to the namespace that handles payments is worth a page.

```yaml
- rule: Shell in payments pod
  desc: An interactive shell started inside a container in the payments namespace
  condition: >
    spawned_process and container
    and proc.name in (bash, sh, zsh)
    and k8s.ns.name = "payments"
  output: >
    Shell in payments pod
    (user=%user.name pod=%k8s.pod.name cmd=%proc.cmdline)
  priority: CRITICAL
  tags: [container, shell, mitre_execution]
```

*A custom Falco rule. spawned_process and container are macros from the default Falco rule set.*

When the rule matches, Falco writes a line like this to its output, which Falcosidekick can forward to Slack, PagerDuty or a SIEM. The pod name and timestamp here are from a test cluster; yours will differ.

```plaintext
10:42:13.118411520: Critical Shell in payments pod (user=root pod=payments-api-7d9f8c6b5-x2kqp cmd=bash)
```

---

## 6. Grouping and Routing With Alertmanager

Many teams send security events into Prometheus style alerts and let Alertmanager decide who hears about them. Alertmanager can group related alerts into one message, repeat only after a quiet period, and silence lower alerts when a higher one is already firing.

```yaml
route:
  receiver: security-slack
  group_by: ['alertname', 'cluster']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - team="security"
        - severity="critical"
      receiver: security-pager
      repeat_interval: 30m

receivers:
  - name: security-slack
    slack_configs:
      - api_url_file: /etc/alertmanager/slack_url
        channel: '#sec-alerts'
        send_resolved: true
  - name: security-pager
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/pagerduty_key

inhibit_rules:
  - source_matchers: ['severity="critical"']
    target_matchers: ['severity="warning"']
    equal: ['alertname', 'cluster']
```

*alertmanager.yml: critical security alerts page, everything else goes to Slack.*

- **group_by:** fifty alerts with the same name in one cluster become one notification instead of fifty.
- **group_wait and group_interval:** wait 30 seconds to collect related alerts, then send updates at most every 5 minutes.
- **repeat_interval:** remind every 30 minutes for critical pages, every 4 hours for the rest.
- **inhibit_rules:** when a critical alert fires, matching warnings are held back so the responder sees one clear signal.
- **api_url_file and routing_key_file:** secrets are read from files, so the config file can live in Git.

---

## 7. Tuning: Turning 1,400 Alerts Into 40

Myra did not delete rules. Myra exported a month of alerts and counted them by rule name. Three rules produced 88% of the volume. Each one got a decision, following the loop in the diagram below.

![Alert tuning loop from top to bottom. An alert fires and pages the on call. A yellow decision asks, was it a real threat? If yes, the flow goes to a black node, start incident response, contain then investigate. If no, the next node asks why did it fire, for example a known job, scanner or test. That leads to tune the rule, narrow the condition or suppress. Finally a grey node, review monthly, checking precision and acknowledgement rate.](../images/security-devsecops-security-alerts/1796024402553-467244295.png)

*Every false alarm should end in a rule change, not just a dismissed message.*

For GuardDuty, the nightly internal vulnerability scanner kept raising port probe findings on public web servers. A suppression filter archives exactly those findings automatically, while every other finding still flows.

```bash
aws guardduty create-filter \
  --detector-id 12abc34d567e8fa901bc2d34e56789f0 \
  --name archive-public-web-port-probes \
  --action ARCHIVE \
  --rank 1 \
  --finding-criteria '{"Criterion":{"type":{"Eq":["Recon:EC2/PortProbeUnprotectedPort"]},"resource.instanceDetails.tags.value":{"Eq":["public-web"]}}}' \
  --region ap-south-1
```

*A suppression rule: archive port probe findings only on instances tagged public-web.*

```plaintext
{
    "Name": "archive-public-web-port-probes"
}
```

| Noisy pattern | Fix Myra chose | Why it is safe |
|---|---|---|
| Port probes on public web servers | GuardDuty suppression filter | Those servers are meant to be reachable; probes are normal internet noise |
| Shells in test namespace pods | Scope the Falco rule to production namespaces | Developers open shells in test on purpose |
| Nightly scanner triggering SIEM rule | Exclude the scanner's IAM role in the rule | The role is known, and its actions are logged anyway |

> 💡 **Suppress narrowly**
> 
> A good suppression names the exact finding type and the exact resource. A bad one says "ignore all Recon findings". Narrow suppressions remove noise; broad ones remove visibility, and attackers live in that gap.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending every finding to one Slack channel | The channel is muted within a week | Route by severity: page, ticket or dashboard |
| Paging for low severity findings | On call learns to ignore pages | Page only when a human must act within the hour |
| Alerts with no context | Responder spends 20 minutes finding the resource | Include account, resource, user and a runbook link |
| Broad suppressions | Real attacks match the suppressed pattern | Suppress one finding type on tagged resources |
| Never testing the route | Rule matches but SNS policy blocks delivery | Send sample findings after every change |

---

## 9. Common Myths

**✅ Pros**

- Reality: fewer, sharper alerts catch more attacks, because people read them.
- Reality: detection without routing is a log nobody reads.
- Reality: tuning is ongoing work, reviewed every month as systems change.
- Reality: severity must match how fast a human has to act, not how scary the name sounds.

**❌ Cons**

- Myth: more alerts mean better security.
- Myth: once GuardDuty is enabled, the account is monitored.
- Myth: alert rules are set up once and left alone.
- Myth: every finding with "Backdoor" in the name is critical.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a good security alert? | Actionable, owned, rated by severity, linked to a runbook and the raw finding |
| How do you deal with alert fatigue? | Measure volume and precision, tune top noisy rules, narrow suppressions, route by severity |
| How would you page on serious GuardDuty findings? | EventBridge rule with a numeric severity filter, SNS target, test with sample findings |
| Finding vs alert? | Findings are records of suspicious activity; alerts interrupt a human about the few that matter |
| Which metrics do you track for alerting? | Alert volume, precision, MTTA, share of alerts with runbooks |

#### A weak answer and a strong one

> I would send all security alerts to Slack and PagerDuty so we never miss anything.

> I route by severity. GuardDuty findings at 7 or above go through an EventBridge rule to SNS and page the on call; medium ones open tickets; low ones stay on a dashboard. I track precision and MTTA, and every month I tune the noisiest rules. At my last team we went from about 1,400 alerts a week to around 40, and critical pages got acknowledged within minutes.

The second answer shows a design, a way to measure it and a result. The first answer is exactly how alert fatigue starts.

---

## 11. Try This Today

You can practise the whole route in a free tier AWS account in about 30 minutes. GuardDuty has a 30 day free trial per account and Region.

1. Enable GuardDuty in one Region from the console.
2. Create an SNS topic and subscribe your email to it, then confirm the subscription.
3. Create the `guardduty-high` EventBridge rule from Section 4 with the SNS topic as target.
4. In GuardDuty settings, choose *Generate sample findings* and check that only high severity samples reach your inbox.
5. Create one narrow suppression filter for a sample finding type and confirm it moves to Archived.
6. Disable GuardDuty afterwards if you do not want charges after the trial.

Two weeks after Myra's changes, the same kind of key misuse happened again on a staging account. The page reached the on call phone in under two minutes, the key was disabled in eleven, and the extra bill was under ₹600.

---

## 12. Key Takeaways

- Detection creates findings; an alert is the decision to interrupt a human about one of them.
- Good alerts are actionable, owned, rated and linked to a runbook.
- Alert fatigue is a security risk: measure volume, precision and MTTA.
- Route by severity with EventBridge, Falco outputs or Alertmanager, and test every route.
- Suppress narrowly and tune the noisiest rules every month.
- Next up is **Incident Response**, which covers what the team does once a real alert has fired and been confirmed.
