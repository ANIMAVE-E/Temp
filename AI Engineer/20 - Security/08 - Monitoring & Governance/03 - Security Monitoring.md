# Security Monitoring

*AI Engineer › Security › Monitoring & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/security-monitoring

Module 7 Infrastructure Security protected the systems and pipelines an application runs on. This lesson opens Module 8 Monitoring & Governance with Security Monitoring. Prevention always has gaps so you also need a way to notice when an attack is happening. Security Monitoring collects security relevant events from every layer and connects them to spot attacks that no single log line reveals.

![Security-relevant events happening continuously across an entire live system security monitoring watching those events together looking for a real threat pattern real attacks caught quickly rather than discovered long after the fact](../images/security-monitoring/1785997352737-512251934.png)

*Security monitoring watches events from many sources together so a real attack pattern stands out quickly.*

---

## 1. Introduction

### 1.1 What is it?

Security Monitoring is the continuous collection and analysis of security events such as logins permission changes API calls and LLM tool calls. Events from many sources go to one place. Detection rules and correlation then turn them into alerts that a person or an automated playbook acts on.

### 1.2 Why does it exist?

Alerting in AI Safety & Evaluation reacts when one metric crosses a threshold such as error rate above 5 percent. Attacks rarely look like that. A stolen password shows up as a few failed logins then one success then an unusual export. Each event looks normal alone. Security Monitoring exists to join those dots across systems and time windows.

### 1.3 Why should you learn it?

Industry breach reports such as IBM's yearly Cost of a Data Breach study keep finding that breaches take months to identify and contain and that faster detection lowers the cost. AI systems add new events worth watching. Prompt injection flags and unexpected tool calls and sudden spikes in token spend can all signal abuse. An AI engineer who logs the right events makes the security team's job possible.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a housing society guard room. One camera sees a man at the gate. Another sees someone near the parking. The visitor register shows no entry for flat 402 yet the lift log shows a trip to the fourth floor. Each clue alone means little. A guard who looks at all of them together at 2 AM knows something is wrong.
> 
> The cameras and the register are your log sources. The guard who joins the clues is the correlation engine.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In late 2013 attackers broke into Target's network using credentials stolen from a heating and ventilation contractor. Target had installed a FireEye malware detection system and it raised alerts as the attackers set up their data theft tools. Those alerts were not acted on in time and card data of about 40 million customers was stolen. Having tools was not enough. The signals had to be correlated and triaged and followed by a response.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Single threshold alerts catch loud failures. Attackers try to stay quiet and spread their actions across accounts systems and time. Security Monitoring is needed to bring all events into one place and to look for sequences and combinations that reveal intent.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Security event | A log record with security meaning such as a login a role change or a tool call |
| SIEM | Security Information and Event Management. A system that collects and searches and correlates security events |
| Correlation rule | A rule that fires on a combination or sequence of events such as many failures then a success |
| Time window | The period inside which events count as related such as 5 minutes |
| SOC | Security Operations Centre. The team that triages alerts and responds |
| MITRE ATT&CK | A public catalogue of attacker techniques with IDs such as T1110 for brute force |
| False positive | An alert that fires on harmless activity |
| SOAR | Security Orchestration Automation and Response. Playbooks that act on alerts automatically |

### 3.2 Fundamental principles

Three principles matter. Log security events in a consistent structured format with user source IP and time. Centralise them so rules can see across services. Write rules around attacker behaviour and sequences rather than single values and tune them using real incidents so analysts are not drowned in noise.

![Alerting covered earlier in AI Safety and Evaluation reacting to one specific confirmed threshold compared with Security Monitoring continuously watching every security signal together for a broader pattern](../images/security-monitoring/1785997354763-126008757.png)

*This comparison shows exactly how security monitoring extends alerting into a continuous correlated cross-cutting discipline.*

### 3.3 Important components

- **Log sources.** Identity provider cloud audit logs API gateway application logs and LLM gateway logs.
- **Collection pipeline.** Agents or shippers that move logs into one store and normalise field names.
- **Detection layer.** Rules and correlation over time windows plus anomaly detection for baselines.
- **Triage and response.** On call analysts and runbooks and SOAR playbooks that lock accounts or revoke keys.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Every service writes structured security events with user IP resource and time.
> - A collector ships them to a central SIEM or log platform and maps them to common field names.
> - Detection rules run continuously and group events by user or IP inside a time window.
> - When a pattern matches the system raises an alert with severity and the linked events.
> - An analyst or playbook responds and the result feeds back into tuning the rules.

### 4.2 Internal processing

Most correlation engines keep a short memory per key such as per user or per IP. Each new event updates that state. Old events fall out once they leave the time window. A rule checks the state after each update. For example five failures from one IP within five minutes followed by a success. Stateful rules like this need ordered timestamps so clocks on all servers must be synced.

![Security events from every layer get collected continuously in real time security monitoring correlating those events together looking for a genuine attack pattern checking if the correlated events reveal a real active security threat normal routine activity continuing without special escalation if no a real threat getting identified and escalated for immediate response if yes](../images/security-monitoring/1785997356401-652847292.png)

*This flow is exactly the practical process behind continuously correlating security signals to catch a genuine active threat.*

### 4.3 Data flow

Events flow from sources to a collector then to storage then to the detection engine. Alerts flow out to a queue that pages the on call person or triggers a playbook. Every alert links back to the raw events so the analyst can see the full story. Closed alerts are labelled as true or false positives and that label drives rule tuning.

![Why security monitoring matters as a continuous cross-cutting discipline including a real attack often leaving subtle traces across many different systems not just one catching threats that no single isolated alert would ever reveal alone and tying together every security topic covered throughout this category into one continuous view](../images/security-monitoring/1785997358112-155690268.png)

*Monitoring pays off when signals from every layer are watched together and acted on quickly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the identity provider and cloud audit logs and application logs and LLM gateway logs all ship into a SIEM such as Microsoft Sentinel or Google Security Operations or Splunk or Elastic. Detection rules map to MITRE ATT&CK techniques. High severity alerts page on call through tools such as PagerDuty and SOAR playbooks can disable an account or revoke an API key within seconds.

![Security-relevant data flowing in continuously from every layer of the system a central monitoring system correlating signals across authentication network and application layers suspicious correlated patterns getting flagged for immediate security review confirmed threats triggering a coordinated real-time security response](../images/security-monitoring/1785997359883-690193556.png)

*This end-to-end view is exactly how security monitoring correlates signals across every layer into one unified real-time watch.*

### 5.2 Component interaction

- Multi-Tenant Security in the next lesson adds tenant ID to every event so monitoring can spot cross tenant access.
- Incident Detection and Incident Response in AI Safety & Evaluation define what happens after an alert fires.
- Audit Trails in Deployment & LLMOps produce many of the events that security monitoring reads.

### 5.3 Scalability considerations

Log volume is the main scaling problem. A busy AI API can produce millions of events per hour. Teams keep security relevant fields and drop noise and sample low value debug logs. They also keep hot storage for recent days and cheaper cold storage for older data that is needed only during investigations.

### 5.4 Where it fits in production

Security monitoring runs beside the production system all the time. Applications only need to emit good events. The SIEM and the rules usually belong to a security or platform team but developers own the quality of the events their services produce.

---

## 6. Examples

### 6.1 Beginner example

Good monitoring starts with good events. This helper writes one JSON line per security event with the same core fields every time. Fixed timestamps are passed in here so the output is easy to read. In a real service you would use the current UTC time.

```python
import json
import logging

logging.basicConfig(level=logging.INFO, format="%(message)s")
log = logging.getLogger("security")


def security_event(ts, event, user, ip, **fields):
    log.info(json.dumps({"ts": ts, "event": event, "user": user, "ip": ip, **fields}))


security_event("2026-11-30T10:00:31Z", "login_success", "priya", "203.0.113.7", mfa=False)
security_event("2026-11-30T10:02:12Z", "tool_call", "priya", "203.0.113.7", tool="export_customers", rows=5000)
```

Running it prints two JSON lines.

```text
{"ts": "2026-11-30T10:00:31Z", "event": "login_success", "user": "priya", "ip": "203.0.113.7", "mfa": false}
{"ts": "2026-11-30T10:02:12Z", "event": "tool_call", "user": "priya", "ip": "203.0.113.7", "tool": "export_customers", "rows": 5000}
```

### 6.2 Intermediate example

Many teams share detection rules in the open Sigma format which can be converted for most SIEMs. The rule below flags an agent export tool call that happens in the same request as a prompt injection flag. The product name and field names are your own application's fields.

```yaml
title: Agent Export Tool Called After Prompt Injection Flag
status: experimental
logsource:
  product: rag-api
  category: application
detection:
  selection:
    event: tool_call
    tool: export_customers
    prompt_injection_flag: true
  condition: selection
level: high
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2023 a Chinese state backed group that Microsoft named Storm-0558 used a forged token to read email in several US government mailboxes hosted on Microsoft cloud. The intrusion was spotted by the US State Department. Its analysts had built an alert on the MailItemsAccessed audit log that flagged mailbox access from an unexpected app. That log was then only available in a premium licence tier. After the incident Microsoft expanded free access to these logs. The lesson is simple. You can only detect what you log.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below is a small correlation engine. It keeps a sliding five minute window of failed logins per IP and raises a high alert when five failures are followed by a success. If the same user then calls a data export tool inside the window it raises a critical alert. It also passes through prompt injection flags from an LLM guardrail.

```python
from collections import defaultdict, deque
from datetime import datetime, timedelta

EVENTS = [
    ("10:00:05", "203.0.113.7", "priya", "login_failed"),
    ("10:00:09", "203.0.113.7", "priya", "login_failed"),
    ("10:00:14", "203.0.113.7", "priya", "login_failed"),
    ("10:00:20", "203.0.113.7", "priya", "login_failed"),
    ("10:00:26", "203.0.113.7", "priya", "login_failed"),
    ("10:00:31", "203.0.113.7", "priya", "login_success"),
    ("10:02:10", "203.0.113.7", "priya", "prompt_injection_flag"),
    ("10:02:12", "203.0.113.7", "priya", "tool_call:export_customers"),
    ("10:05:00", "198.51.100.4", "rahul", "login_failed"),
    ("10:05:40", "198.51.100.4", "rahul", "login_success"),
]

WINDOW = timedelta(minutes=5)
FAILED_THRESHOLD = 5


def parse(ts):
    return datetime.strptime(ts, "%H:%M:%S")


def correlate(events):
    alerts = []
    failures = defaultdict(deque)
    takeover = {}
    for ts, ip, user, kind in events:
        now = parse(ts)
        recent = failures[ip]
        while recent and now - recent[0] > WINDOW:
            recent.popleft()
        if kind == "login_failed":
            recent.append(now)
        elif kind == "login_success" and len(recent) >= FAILED_THRESHOLD:
            takeover[user] = now
            alerts.append((ts, "HIGH", f"{len(recent)} failures then success for {user} from {ip} (T1110 brute force)"))
        elif kind == "tool_call:export_customers" and user in takeover and now - takeover[user] <= WINDOW:
            alerts.append((ts, "CRITICAL", f"{user} exported data within {(now - takeover[user]).seconds}s of a suspicious login"))
        elif kind == "prompt_injection_flag":
            alerts.append((ts, "MEDIUM", f"prompt injection flagged for {user}"))
    return alerts


if __name__ == "__main__":
    for ts, severity, message in correlate(EVENTS):
        print(f"{ts} {severity:<8} {message}")
```

Running the file prints this output.

```text
10:00:31 HIGH     5 failures then success for priya from 203.0.113.7 (T1110 brute force)
10:02:10 MEDIUM   prompt injection flagged for priya
10:02:12 CRITICAL priya exported data within 101s of a suspicious login
```

### 7.2 Code explanation

- EVENTS is a time ordered list of time and IP and user and event type tuples. Real events come from logs in this same shape.
- failures keeps a deque of recent failure times per IP. Old entries are dropped once they are older than WINDOW.
- The brute force rule needs both parts of the sequence. Rahul's single failure then success does not fire.
- takeover remembers when a suspicious login happened so the export rule can link the two events. Each event alone would look like normal use.
- T1110 is the MITRE ATT&CK ID for brute force. Tagging alerts with technique IDs makes reporting and rule coverage easier.

### 7.3 Best coding practices

- Use one structured event format with user IP tenant resource action and outcome.
- Sync server clocks and log in UTC so time windows work.
- Never log secrets or full prompts that contain personal data. Log IDs and hashes instead.
- Give every rule an owner a severity and a runbook link.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **Microsoft Sentinel** and **Google Security Operations** are cloud SIEMs.
- **Splunk** and **Elastic Security** are widely used log and SIEM platforms.
- **Wazuh** is a free open source security monitoring platform.
- **Falco** watches containers at run time and **AWS GuardDuty** analyses cloud activity for threats.

### 8.2 Frameworks

MITRE ATT&CK catalogues attacker techniques and MITRE ATLAS does the same for attacks on AI systems such as prompt injection and model theft. Sigma is an open rule format that converts into queries for many SIEMs. OpenTelemetry is a common way to emit logs and traces that can feed security tools too.

### 8.3 Tools

Cloud providers offer audit logs such as AWS CloudTrail and Google Cloud Audit Logs and Azure Activity Log. LLM gateways and observability tools such as LiteLLM and Langfuse record prompts tool calls and token usage which are useful security sources for AI apps.

### 8.4 When to use each

Use cloud native threat detection such as GuardDuty for quick coverage of cloud accounts. Use a SIEM when you need to correlate across many sources. Use Sigma to keep rules portable. Use LLM gateway logs to watch AI specific abuse such as prompt injection and runaway token spend.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches multi step attacks that single threshold alerts miss.
- Shortens the time between compromise and response which lowers breach cost.
- Gives investigators one searchable history across all systems.
- Lets you prove to auditors that suspicious activity is watched.

### 9.2 Drawbacks

- Poorly tuned rules flood analysts with false positives and real alerts get ignored.
- Log storage and SIEM licences can be expensive at high volume.
- Rules only catch patterns someone thought of. Novel attacks may slip past.
- Logs can leak sensitive data if prompts or tokens are written carelessly.

### 9.3 Trade-offs

The core trade-off is sensitivity against noise. A rule that fires on three failures catches more attacks but also every user who forgot a password. Teams tune thresholds with real data and add context such as new device or new country to make alerts sharper.

### 9.4 Common mistakes

- Logging unstructured text that rules cannot parse reliably.
- Keeping logs only on each server so no rule can see across them.
- Alerting on everything until the team mutes the channel.
- Not logging LLM tool calls so an agent misuse leaves no trace.
- Writing API keys or full user prompts with personal data into logs.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice follows frameworks such as the NIST Cybersecurity Framework which lists continuous monitoring as a core detect function. Teams map detection coverage to MITRE ATT&CK and run regular exercises that test whether rules fire on simulated attacks.

### 10.2 Optimization techniques

Review every closed alert. Tune rules that produce mostly false positives and add rules for gaps found in incidents or exercises. Add enrichment such as geo location known bad IP lists and user role so analysts can decide faster.

### 10.3 Performance recommendations

Filter and normalise events close to the source to reduce volume. Keep detection windows as short as the attack pattern allows because long windows hold more state in memory.

---

## 11. Real Company Usage

### 11.1 Microsoft Sentinel

Microsoft Sentinel is a cloud SIEM that collects events from Microsoft and third-party sources and runs analytics rules and automation playbooks. Many Indian enterprises on Azure use it as their central security monitoring platform.

### 11.2 Google Security Operations

Google Security Operations formerly called Chronicle grew out of Google's own security work. It stores large volumes of security telemetry and runs detection rules written in the YARA-L language.

### 11.3 MITRE ATT&CK and ATLAS

MITRE publishes ATT&CK as a free catalogue of real attacker techniques and ATLAS as a matching catalogue for attacks on AI and ML systems. Security teams use them to label alerts and to find gaps in their rules.

### 11.4 Target 2013

Target's 2013 breach is often cited because its malware detection tool raised alerts that were not acted on in time. It shows that monitoring needs triage and response not just tools.

### 11.5 Storm-0558 and audit logs

In 2023 the US State Department detected the Storm-0558 email intrusion with a custom alert on Microsoft audit logs. Microsoft later widened free access to those logs so more customers could do the same.

### 11.6 LLMjacking

In 2024 researchers at Sysdig described LLMjacking where attackers use stolen cloud credentials to run expensive LLM calls on the victim's account. Monitoring model usage and spend per key is the main way to catch it early.

### 11.7 Production architecture

A typical production architecture ships identity cloud application and LLM gateway logs into one SIEM. It runs ATT&CK mapped rules and AI specific rules for prompt injection tool misuse and spend spikes. High severity alerts page on call and playbooks can revoke keys and lock accounts automatically.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small security monitoring pipeline for an AI chat API.

### 12.2 Step-by-step implementation

1. Add the security_event helper from section 6.1 to your API for logins tool calls and admin actions.
2. Write the events to a JSON lines file and load them into the correlation engine from section 7.
3. Add a rule that fires when one API key uses more than ten times its usual token count in an hour.
4. Simulate a brute force login and an export and check that the right alerts appear.
5. Convert one rule into Sigma format.

### 12.3 Production-ready approach

A production-ready approach emits structured events from every service and centralises them in a SIEM. It runs tuned correlation rules mapped to ATT&CK and ATLAS and routes alerts to an on call rotation with runbooks. It reviews rule quality every month.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is time skew. If one server's clock is two minutes off a sequence rule may see the success before the failures and never fire. Use NTP on every host and always log in UTC.

### 13.2 Debugging techniques

When an attack was missed replay its events through your rules. Check whether every needed event was logged and whether field names matched and whether the time window was long enough.

### 13.3 Monitoring

Track alert volume per rule and false positive rate and mean time to acknowledge. A rule that fires hundreds of times a day with no true positives needs tuning or removal.

### 13.4 Logging

Keep security logs long enough for investigations and for any regulator that applies to you. In India CERT-In directions from 2022 ask service providers to keep logs for 180 days within the country. Protect logs from editing so an attacker cannot erase their tracks.

### 13.5 Security

Restrict who can read security logs because they hold IPs and user IDs. Mask personal data in prompts before logging. Alert when logging itself stops because attackers often disable it first.

### 13.6 Cost optimization

Drop noisy low value events early and keep detailed logs only for security relevant actions. Cold storage for old logs costs far less than keeping everything in a hot SIEM index.

---

## 14. Summary

### 14.1 Key takeaways

- Security Monitoring collects events from every layer and correlates them to find attack patterns.
- Single events look normal. Sequences inside a time window reveal attacks.
- AI apps should log prompt injection flags tool calls and token spend.
- Alerts only help when someone triages and responds.

### 14.2 Important points to remember

- Log structured events with user IP tenant and UTC time.
- Write rules for sequences and tune them on real data.
- Map rules to MITRE ATT&CK and ATLAS.
- The next lesson covers Multi-Tenant Security which keeps each customer's data separate in a shared system.

### 14.3 Quick revision

Security Monitoring gathers security events from every part of a system and correlates them over time to catch attacks that no single alert would reveal. The next lesson covers Multi-Tenant Security.

