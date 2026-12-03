# SIEM (Concept)

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-siem-concept

Anika was one of two security engineers at a stockbroking company in Mumbai with about 6 lakh trading accounts. The company had plenty of security tools: a VPN gateway, AWS CloudTrail, Amazon GuardDuty, an endpoint agent on laptops and application logs in CloudWatch. Each tool had its own console. Anika counted 14 of them, and on a normal day nobody opened more than three.

One week a customer complained that their PAN and holdings had appeared in a scam WhatsApp group. Anika started digging and slowly put the story together. Over two nights the VPN gateway had logged about 3,900 failed logins for a support engineer's account. At 3:18 AM one login succeeded from a Singapore IP address. Fifteen minutes later, the same account exported 52,000 client records from the back office panel. Every piece had been recorded. The VPN warning sat in an email folder, the export sat in an app log, and nobody connected them for nine days. Each tool had seen one slice. No tool had seen the attack.

![Map of this topic. A black header node, SIEM (Concept), points to six parts. What a SIEM is, one place for security data. Correlation, connecting the dots. Why tools alone fail, each sees one slice. The SIEM landscape, Sentinel, Splunk and Wazuh. Collect and normalise, one schema for all. Interview questions, what they really ask.](../images/security-devsecops-siem-concept/1796026892498-990453233.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a SIEM Is

> 💡 **In one line**
> 
> A SIEM, short for Security Information and Event Management, is a system that collects security logs and events from every source, converts them into one common format, stores them for search and investigation, and runs correlation rules that turn related events from different tools into a single alert.

The name joins two older ideas. **Security information management** was about storing logs for a long time and searching them. **Security event management** was about watching events in near real time and raising alerts. A modern SIEM does both.

- **Collect:** pull logs from servers, cloud accounts, identity providers, firewalls, VPNs and your own apps.
- **Normalise:** map every source into the same field names, so a user is always `user.name`.
- **Store and search:** keep months of data and query it in seconds during an investigation.
- **Correlate and alert:** run rules that look across sources and time, not at one log line.
- **Investigate and report:** group alerts into cases, keep a timeline and produce evidence for auditors.

The audit logs from the previous topic are one of the most valuable feeds a SIEM receives. A SIEM is where they finally meet everything else.

---

## 2. Why Separate Tools Are Not Enough

Every tool in Anika's company was doing its job. The problem was what each one could see.

| Tool | What it saw | What it could not know |
|---|---|---|
| VPN gateway | 3,900 failed logins, then a success | That the account then exported data |
| Back office app logs | A support user exported 52,000 rows | That the login came after a brute force |
| CloudWatch | Normal CPU and latency | Anything about who was logged in |
| Endpoint agent | The employee's laptop was asleep at home | That someone else used their account |

An attack is a chain of steps, and each step usually lands in a different tool. Brute force, login, data access and exfiltration look harmless one at a time. Put together for the same user within an hour, they are obvious. That joining is the whole reason a SIEM exists.

> Detection is rarely about one scary log line. It is about two ordinary ones that should never appear together.

---

## 3. How a SIEM Works

![How a SIEM works, from top to bottom. Sources such as the VPN, cloud, apps and servers feed the collect stage, which uses agents, syslog and cloud APIs. Collected data goes to the normalise stage, which maps it into ECS or OCSF. From there it splits two ways: correlate, highlighted yellow, which runs rules across sources, and retain, in grey, which keeps data for 180 days or more. Correlation leads to the final black node, alert and case, where an analyst investigates.](../images/security-devsecops-siem-concept/1796026893269-895321635.png)

*Every SIEM, commercial or open source, follows this same flow.*

#### Collect

Data reaches a SIEM in three main ways: an **agent** on the host, **syslog** forwarding from servers and network devices, and **API connectors** that read cloud services like CloudTrail or Microsoft Entra ID. For Linux servers and the VPN appliance, Anika used rsyslog to forward over TLS. Output and paths are from Ubuntu 24.04.

```bash
sudo apt install -y rsyslog-gnutls
sudo tee /etc/rsyslog.d/90-siem.conf > /dev/null <<'EOF'
global(DefaultNetstreamDriverCAFile="/etc/ssl/certs/siem-ca.pem")
*.* action(type="omfwd" target="siem.internal" port="6514" protocol="tcp"
           StreamDriver="gtls" StreamDriverMode="1"
           StreamDriverAuthMode="x509/name" StreamDriverPermittedPeers="siem.internal")
EOF
sudo rsyslogd -N1
sudo systemctl restart rsyslog
```

*Port 6514 is the standard port for syslog over TLS. rsyslogd -N1 checks the config before the restart.*

```plaintext
rsyslogd: version 8.2312.0, config validation run (level 1), master config /etc/rsyslog.conf
rsyslogd: End of config validation run. Bye.
```

---

## 4. Normalisation: One Language for Every Source

Every product writes logs differently. Here are two raw events from that night. The VPN line format varies by vendor; this is a typical shape.

```plaintext
Nov 27 03:18:44 vpn-gw01 vpnd[2214]: AUTH_OK user=s.kulkarni src=203.0.113.77 group=support
{"ts":"2026-11-26T22:03:05Z","actor":"s.kulkarni","op":"client_export","rows":52000}
```

One says `user=`, the other says `actor`. One uses local time, the other UTC. A rule cannot join them until both are mapped into a common schema. The two common ones are the **Elastic Common Schema (ECS)** and the **Open Cybersecurity Schema Framework (OCSF)**, which Amazon Security Lake uses. After parsing, the VPN event looks like this in ECS:

```json
{
  "@timestamp": "2026-11-26T21:48:44Z",
  "event": { "category": "authentication", "action": "vpn-login", "outcome": "success" },
  "user": { "name": "s.kulkarni" },
  "source": { "ip": "203.0.113.77", "geo": { "country_iso_code": "SG" } },
  "host": { "name": "vpn-gw01" }
}
```

*Time is now UTC, the user field has a standard name, and the SIEM has added the country from the IP address.*

This step is the least exciting and the most important. Most bad SIEM projects fail here: data arrives, but half the fields are unparsed text, so no rule can use them.

---

## 5. Correlation: Connecting the Dots

A correlation rule describes a pattern across several events. Anika's first rule said: for the same user, 50 or more failed VPN logins within 30 minutes, then a success, then a bulk export within an hour, is one high severity incident.

![Correlation of Anika's incident in two rows. First row: VPN failures, 214 in 30 minutes, then a VPN success from Singapore, then a bulk export of 52,000 records. Second row: a correlation rule, highlighted yellow, matching the same user within one hour, produces one HIGH alert, shown in black, and the account is disabled.](../images/security-devsecops-siem-concept/1796026893970-924514884.png)

*Three ordinary events, one user, one hour: that is what turns noise into an incident.*

Real SIEMs express this in their own language: KQL in Microsoft Sentinel, SPL in Splunk, YARA-L in Google Security Operations, EQL or ES|QL in Elastic. The logic is the same everywhere, so here it is as a small Python script you can run on a file of ECS events.

```python
import json
import sys
from collections import defaultdict, deque
from datetime import datetime, timedelta, timezone

IST = timezone(timedelta(hours=5, minutes=30))
WINDOW = timedelta(minutes=30)
FAIL_LIMIT = 50

failures = defaultdict(deque)
suspects = {}

for line in open(sys.argv[1], encoding="utf-8"):
    e = json.loads(line)
    when = datetime.fromisoformat(e["@timestamp"].replace("Z", "+00:00"))
    user = e["user"]["name"]
    action, outcome = e["event"]["action"], e["event"]["outcome"]
    recent = failures[user]
    while recent and when - recent[0] > WINDOW:
        recent.popleft()
    if action == "vpn-login" and outcome == "failure":
        recent.append(when)
    elif action == "vpn-login" and len(recent) >= FAIL_LIMIT:
        suspects[user] = when
        country = e["source"]["geo"]["country_iso_code"]
        print(f"{when.astimezone(IST):%H:%M:%S} MEDIUM {user}: VPN success after "
              f"{len(recent)} failures, from {e['source']['ip']} ({country})")
    elif action == "client-export" and user in suspects:
        if when - suspects[user] <= timedelta(hours=1):
            print(f"{when.astimezone(IST):%H:%M:%S} HIGH {user}: exported "
                  f"{e['app']['records']} records after a suspicious login")
```

*correlate.py: a sliding 30 minute window of failures per user, then a check on what that user does next.*

Running it on the replayed events from that night gives this output; times are printed in IST:

```bash
python3 correlate.py events.jsonl
```

```plaintext
03:18:44 MEDIUM s.kulkarni: VPN success after 214 failures, from 203.0.113.77 (SG)
03:33:05 HIGH s.kulkarni: exported 52000 records after a suspicious login
```

- **State per entity:** the rule remembers each user separately. Real SIEMs group by user, host or IP in the same way.
- **Time windows:** 30 minutes for failures, one hour for the follow up. Too short misses slow attacks; too long creates noise.
- **Escalating severity:** a suspicious login is MEDIUM. The export after it makes it HIGH.

> 💡 **Garbage in, garbage out**
> 
> A SIEM does not create visibility. It only connects what you send it. If the back office app had not logged exports with a user name, no rule on earth could have caught Anika's incident. Fix logging at the source first, then write rules.

---

## 6. The SIEM Landscape

| Product | Type | Good to know |
|---|---|---|
| Microsoft Sentinel | Cloud native SaaS on Azure | KQL queries, strong with Microsoft 365 and Entra ID, moving into the Microsoft Defender portal |
| Splunk Enterprise Security | Commercial, cloud or self hosted | SPL queries, very widely used in large companies, part of Cisco since 2024 |
| Google Security Operations | Cloud native SaaS | Formerly Chronicle, YARA-L rules, built for very large data volumes |
| Elastic Security | Open core, cloud or self hosted | Runs on Elasticsearch, uses ECS, free tier for self hosting |
| Wazuh | Open source, self hosted | Free, agents for Linux and Windows, popular with small teams |
| Amazon Security Lake | Security data lake, not a full SIEM | Stores AWS and third party data in OCSF; you add a SIEM or Athena on top |

Most commercial SIEMs charge by the volume of data ingested per day or by compute used, so cost grows with every log you send. Anika's first estimate was 180 GB a day, mostly debug logs. After sending only security relevant data and dropping health checks, it was 35 GB a day. In India, keep the CERT-In 180 day log retention in mind when you size storage.

---

## 7. Anika's SIEM, Built Step by Step

1. **List the crown jewels:** client data, trading systems, admin panels. Start with the sources that touch them.
2. **Onboard sources:** VPN and Linux servers over syslog with TLS, CloudTrail and GuardDuty through the AWS connector, and the back office app's new export events.
3. **Normalise:** map every source to ECS and check that `user.name` and `source.ip` are filled in for each one.
4. **Write five rules first:** brute force then success, login from a new country, bulk export, admin role granted, logging turned off.
5. **Tune for two weeks:** each rule is reviewed for false alarms before it can page anyone.
6. **Test with a replay:** the team replays the real incident logs and confirms the HIGH alert appears.

Two months later the company ran a red team test that copied the original attack. The HIGH alert fired 4 minutes after the successful VPN login. The account was disabled within 11 minutes, before any export finished. The same logs that had sat unread for nine days now told one story, in one place, in minutes.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending every log on day one | Huge bills and slow searches | Start with security relevant sources and add more |
| Skipping parsing | Fields stay as raw text and rules cannot use them | Normalise to ECS or OCSF and check key fields |
| Turning on every built in rule | Thousands of alerts and an ignored queue | Enable a few, tune them, then add more |
| No user identity in app logs | Correlation by user is impossible | Log the user, IP and action for sensitive operations |
| Never testing rules | A rule silently breaks after a log format change | Replay known events and check the alert fires |
| Treating the SIEM as storage only | Logs pile up and nobody looks | Assign owners for alerts and review cases daily |

---

## 9. Common Myths

**✅ Pros**

- Reality: a SIEM only connects the data you send it; good logging at the source comes first.
- Reality: open source options like Wazuh and the free tier of Elastic Security work for small teams.
- Reality: rules need weeks of tuning; out of the box content is a starting point.
- Reality: people and processes decide whether alerts lead to action.

**❌ Cons**

- Myth: buying a SIEM gives you visibility on day one.
- Myth: SIEMs are only for banks and large enterprises with big budgets.
- Myth: the vendor's default rules are enough to catch attacks.
- Myth: once the SIEM is running, security is automated.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a SIEM? | Collect, normalise, store, correlate, alert and investigate across all sources |
| Why normalise logs? | Rules need shared field names such as user.name; ECS and OCSF as examples |
| What is a correlation rule? | Several events, grouped by user or host, within a time window, from different sources |
| How do you control SIEM cost? | Ingest only useful data, drop noise, tier storage, watch daily volume |
| SIEM versus a log platform? | A log platform stores and searches; a SIEM adds security rules, cases and evidence |

#### A weak answer and a strong one

> A SIEM is a tool like Splunk that stores all the logs so you can search them.

> A SIEM collects security data from every layer, normalises it into one schema like ECS, keeps it for investigation and runs correlation rules across sources. For example, many failed VPN logins, then a success from a new country, then a bulk export by the same user within an hour becomes one high alert. We tested that rule by replaying a real incident, and it fired in four minutes.

---

## 11. Try This Today

You can practise the whole idea for free in about an hour.

- **Run the script:** create an `events.jsonl` file with 60 failure events, one success and one export for the same user, run `correlate.py`, then change the window and see what stops matching.
- **Try a real SIEM:** install Wazuh on a local VM with 4 vCPU and 8 GB RAM using its quickstart all in one installer, then add an agent on a second VM.
- **Trigger it:** make 20 failed SSH logins against the agent VM and find the alert in the Wazuh dashboard.
- **Read the fields:** open one event and note which fields were parsed: user, source IP, rule level.

---

## 12. Key Takeaways

- A SIEM collects, normalises, stores and correlates security data from every source in one place.
- Attacks are chains of steps, and each step often lands in a different tool.
- Normalisation to a schema like ECS or OCSF is what makes cross source rules possible.
- Correlation rules group events by user or host inside a time window and raise severity as evidence builds.
- Start small, tune rules, control ingest cost and test with replayed incidents.
- Next up is **Threat Detection**, which goes deeper into how detection rules are designed, mapped to MITRE ATT&CK and tested before they ever reach a SIEM.
