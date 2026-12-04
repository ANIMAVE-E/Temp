# Incident Detection

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/incident-detection

Safety Monitoring in the previous lesson gave you one stream of signals. Evaluation Monitoring and Regression Detection and Performance Monitoring gave you others. This lesson covers Incident Detection. It is the step that looks at all those signals together and decides when something is a real incident that needs people to act now.

![Many individual monitoring signals combining into one confirmed real incident incident detection recognizing that combined pattern as something genuinely urgent a confirmed incident ready for immediate coordinated response](../images/incident-detection/1785974730754-419596967.png)

*This is exactly what incident detection does: combining many individual monitoring signals into one confirmed genuinely urgent incident.*

---

## 1. Introduction

### 1.1 What is it?

Incident Detection is the process of turning many raw alerts and signals into a small number of declared incidents with a clear severity. It groups related alerts and checks how serious they are. It then either declares an incident or leaves the alerts as routine noise to be reviewed later.

An incident is any unplanned event that hurts users or the business or puts safety at risk and needs a response now. For an LLM product that includes outages and slow responses. It also includes problems unique to AI such as a jump in hallucinated answers or a model leaking personal data or a sudden flood of refusals.

### 1.2 Why does it exist?

A production LLM system can produce dozens of alerts a day. Most of them are small and short lived. If every alert is treated as an emergency the team burns out and starts ignoring pages. If alerts are only looked at one by one the team misses the case where three small signals together point at one big problem.

Incident Detection exists to sit between raw alerts and human response. It reduces noise by grouping and it raises urgency when signals agree or when a single signal is severe.

### 1.3 Why should you learn it?

AI failures are often quiet. A bad prompt change does not crash anything. It makes answers worse for some users. The signals are spread across quality scores and thumbs down clicks and support tickets. Engineers who know how to connect these signals find problems in minutes instead of days. On-call work in any serious AI team expects this skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A nurse in an ICU does not call the doctor for every beep. A heart rate slightly up is normal after a meal. But a heart rate up together with falling blood pressure and a rising temperature is a pattern the nurse escalates at once. A single reading of very low oxygen is escalated on its own.
> 
> Incident detection follows the same two rules. Several moderate signals that agree mean an incident. One critical signal is an incident by itself.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine an edtech company in Pune running an AI doubt solver for board exam students. One evening a new retrieval index goes live. The groundedness score dips a little. Latency rises a little. Thumbs down clicks rise a little. Each alert alone looks minor and each lands in a different Slack channel owned by a different person.
> 
> By the next morning thousands of students have received wrong chemistry answers the night before their exam. All three signals pointed at the same deploy within ten minutes. A detection layer that grouped them would have declared an incident that evening.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every monitoring lesson so far produced its own alerts. None of them decides what deserves a war room. Incident detection makes that decision in a consistent way so the right problems get people and the rest get a ticket.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Alert | An automatic notice that one signal crossed a rule |
| Incident | A declared event that hurts users or safety and needs an immediate response |
| Correlation | Grouping alerts that share a time window or a cause such as the same deploy |
| Severity level | A label such as SEV1 or SEV2 that sets how fast and how widely the team responds |
| Deduplication | Merging repeated alerts about the same problem into one |
| MTTD | Mean time to detect: the average gap between a problem starting and the incident being declared |
| False positive | An incident declared for something that was not really a problem |

### 3.2 Fundamental principles

Incident detection follows four rules.

- Group before you judge. Alerts close in time that share a deploy or a component or a customer usually have one cause.
- Agreement raises confidence. A quality drop that also shows up in user feedback is far more likely to be real than either alone.
- Severity can come from one signal. A personal data leak or harmful advice to a vulnerable user is an incident even if nothing else moved.
- Measure the detector. Track MTTD and how many incidents were found by users instead of by monitoring. Every user found incident is a gap to close.

![Safety Monitoring covered in the previous lesson being one specific continuous signal among many compared with Incident Detection recognizing when multiple signals together mean a real urgent problem](../images/incident-detection/1785974732828-740319689.png)

*This comparison shows exactly how incident detection combines individual signals like safety monitoring into one confirmed judgment.*

### 3.3 Important components

- Signal sources: quality and safety and performance and cost monitors plus user feedback and support tickets.
- Correlation engine: groups alerts by time window and shared labels such as deploy and model version.
- Severity rules: map each group to SEV1 or SEV2 or SEV3 or no incident.
- Declaration: opens an incident record and hands it to the on call owner.
- Feedback loop: every incident review updates the rules.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Alerts arrive from every monitor in this module along with user feedback signals.
> - Repeated alerts about the same signal are deduplicated.
> - Alerts that share a time window and a label such as deploy version are grouped.
> - Each group gets a score from severity weights and the number of independent sources.
> - Any critical signal or a high scoring group with two or more sources is declared an incident with a severity level.
> - Other groups are logged for daily review and the incident goes to Incident Response.

### 4.2 Internal processing

Grouping usually uses a sliding time window of 5 to 30 minutes and a set of shared labels. The deploy or model version label is the most useful one for LLM systems because most AI incidents start with a change. Scoring can be a simple weighted sum. Larger teams add learned anomaly scores but simple rules are easier to trust and to explain at 3 AM.

![Multiple monitoring signals from across this whole module get watched together correlated patterns across several signals getting analyzed for real severity checking if the combined signals genuinely indicate an urgent real incident routine monitoring continuing without special escalation if no isolated noise a real incident getting declared triggering immediate response if yes confirmed pattern](../images/incident-detection/1785974734573-972754620.png)

*This flow is exactly the practical process behind confirming that combined monitoring signals represent a genuinely urgent incident.*

### 4.3 Data flow

Monitors write alerts with labels into an alert manager. The correlation step reads them and keeps open groups for each window. When a group crosses a rule an incident record is created with a link to every alert and dashboard in it. The record pages the on call engineer and opens a channel for the response.

![Why incident detection matters for separating real problems from routine noise including not every individual alert deserving the same urgent all-hands response combining signals from Performance Safety and Quality Monitoring all covered earlier and feeding directly into Incident Response covered next once a real incident is confirmed](../images/incident-detection/1785974736331-514117691.png)

*Recognizing these benefits together is exactly why incident detection matters as the confirming layer above individual monitoring signals.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Signals from every monitoring system feed one central correlation layer. The layer groups alerts by time and shared labels and scores each group. A group that crosses the rules becomes a declared incident with a severity. Incident Response in the next lesson takes over from that point.

![Signals from every monitoring system covered so far feeding into one central analysis correlation analysis checking whether multiple signals confirm the same underlying problem a confirmed correlated pattern getting declared as a real incident Incident Response covered next taking over from this point forward](../images/incident-detection/1785974738015-903094961.png)

*This end-to-end view is exactly how incident detection combines every earlier monitoring signal into one confirmed judgment.*

### 5.2 Component interaction

- Evaluation Monitoring and Regression Detection and Performance Monitoring and Safety Monitoring earlier in this module supply the alerts.
- Human Feedback and User Reporting later in this module add signals from users that monitors miss.
- Alerting later in this module defines how alerts are routed and grouped before they reach this layer.
- Incident Response in the next lesson acts on every declared incident.

### 5.3 Scalability considerations

Correlation works on alerts and not on raw requests so the data volume is small. The hard part at scale is label consistency. If one monitor calls the label model_version and another calls it modelVersion nothing groups. Agree on shared label names across teams early.

### 5.4 Where it fits in production

Incident detection lives in the alert manager or the incident tool. Prometheus Alertmanager grouping or the event rules in PagerDuty or Grafana OnCall often carry most of the logic. Custom code is added only for AI specific rules such as joining quality scores with user feedback.

---

## 6. Examples

### 6.1 Beginner example

A solo developer notices that a quality score drop and a spike in thumbs down clicks started within five minutes of each other on the evening of a prompt change. Putting both charts side by side with a deploy marker shows one cause. That manual check is incident detection at its simplest.

### 6.2 Intermediate example

A team writes rules in its alert manager. Alerts with the same deploy label within 15 minutes are grouped. A group with a warning from quality plus a warning from users becomes SEV2 and pages the on call engineer. Any alert from the PII detector becomes SEV1 on its own and also pages the safety lead.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic published a postmortem in September 2025 about three infrastructure bugs that degraded some Claude responses over several weeks. It said that its evaluations did not catch the degradation quickly and that user reports were an important signal. It also said the overlapping bugs produced confusing and mixed signals. The lesson for incident detection is clear. User feedback must be one of the correlated sources and quality signals must be tracked closely enough to spot partial degradation.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below groups alerts that share a deploy within a 15 minute window. It scores each group with severity weights. A critical signal is an incident on its own. Otherwise the group needs a high score and at least two independent sources.

```python
from datetime import datetime, timedelta

WEIGHTS = {"info": 1, "warning": 2, "critical": 5}
WINDOW = timedelta(minutes=15)

alerts = [
    {"at": "10:02", "source": "quality", "signal": "groundedness_drop", "severity": "warning", "deploy": "v42"},
    {"at": "10:05", "source": "performance", "signal": "p95_latency_high", "severity": "warning", "deploy": "v42"},
    {"at": "10:09", "source": "users", "signal": "thumbs_down_spike", "severity": "warning", "deploy": "v42"},
    {"at": "13:30", "source": "performance", "signal": "p95_latency_high", "severity": "warning", "deploy": "v42"},
    {"at": "16:41", "source": "safety", "signal": "pii_in_output", "severity": "critical", "deploy": "v43"},
]


def parse(t):
    return datetime.strptime(t, "%H:%M")


def group_alerts(alerts):
    groups = []
    for alert in sorted(alerts, key=lambda a: a["at"]):
        for group in groups:
            last = group[-1]
            if alert["deploy"] == last["deploy"] and parse(alert["at"]) - parse(last["at"]) <= WINDOW:
                group.append(alert)
                break
        else:
            groups.append([alert])
    return groups


def assess(group):
    score = sum(WEIGHTS[a["severity"]] for a in group)
    sources = {a["source"] for a in group}
    if any(a["severity"] == "critical" for a in group):
        return "SEV1", score
    if score >= 6 and len(sources) >= 2:
        return "SEV2", score
    return "no incident", score


for group in group_alerts(alerts):
    level, score = assess(group)
    signals = ", ".join(a["signal"] for a in group)
    print(f"{group[0]['at']} deploy {group[0]['deploy']}  score {score:2}  {level:11}  [{signals}]")

```

Output:

```text
10:02 deploy v42  score  6  SEV2         [groundedness_drop, p95_latency_high, thumbs_down_spike]
13:30 deploy v42  score  2  no incident  [p95_latency_high]
16:41 deploy v43  score  5  SEV1         [pii_in_output]
```

### 7.2 Code explanation

- group_alerts sorts alerts by time and joins an alert to a group when the deploy matches and it arrives within 15 minutes of the group's last alert.
- assess sums severity weights and counts distinct sources.
- The 10:02 group has three warnings from quality and performance and users on deploy v42. Together they score 6 and become SEV2.
- The lone latency warning at 13:30 scores 2 and stays a ticket for review.
- The PII leak at 16:41 is critical so it is SEV1 on its own. Requiring two signals for this case would be a serious mistake.

### 7.3 Best coding practices

- Put a deploy or model version label on every alert so grouping has something to join on.
- Let critical safety signals declare an incident alone.
- Keep severity rules in version control and change them only after an incident review.
- Record which alerts formed each incident so you can later measure the rules.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prometheus Alertmanager groups and deduplicates alerts by labels and can suppress related alerts with inhibition rules.
- PagerDuty and Grafana OnCall and incident.io provide event rules and alert grouping and incident records.
- Datadog Watchdog and Amazon CloudWatch anomaly detection flag unusual metric changes automatically.

### 8.2 Frameworks

Langfuse and LangSmith and Arize Phoenix connect quality scores and user feedback to individual traces. This lets a detected incident link straight to example conversations. OpenTelemetry carries shared labels such as service name and version across all signals.

### 8.3 Tools

Status pages such as Atlassian Statuspage communicate declared incidents to users. Ticket systems such as Jira hold the low severity groups that are reviewed during working hours.

### 8.4 When to use each

Start with the grouping built into your alert manager. Add anomaly detection when fixed thresholds keep missing slow changes. Write custom correlation only for AI specific joins that your tools cannot express.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fewer pages because related alerts arrive as one incident.
- Earlier detection of quiet AI failures that show up weakly in several signals.
- Clear severity so the response matches the harm.

### 9.2 Drawbacks

- Rules need tuning and can miss a new kind of failure.
- Bad labels break grouping silently.
- Over-grouping can hide two separate problems inside one incident.

### 9.3 Trade-offs

Lower thresholds shorten MTTD but declare more false incidents. Higher thresholds protect the team's sleep but let users find problems first. Review both numbers every month and move the rules toward the side that is hurting more.

### 9.4 Common mistakes

- Treating every alert as an incident until people mute the pager.
- Requiring several signals even for critical safety events.
- Leaving user feedback and support tickets out of detection.
- Never measuring how many incidents users found before monitoring did.

---

## 10. Best Practices

### 10.1 Industry standards

The Google SRE books describe declaring incidents early and clearly with defined severity levels. Most teams use three to five levels. SEV1 means major user or safety harm and an immediate all hands response. Lower levels get a single owner and a slower response.

### 10.2 Optimization techniques

After each incident ask which signal fired first and which signal should have fired but did not. Add or tune rules from those answers. Replay last month's alerts through new rules before turning them on.

### 10.3 Performance recommendations

Aim for detection within minutes for safety and availability incidents and within hours for slow quality drift. Track MTTD for each severity level separately.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's September 2025 postmortem on three bugs that degraded Claude responses said its evaluations did not catch the problems quickly and user reports helped surface them. It committed to more sensitive quality evaluations running continuously on production.

### 11.2 OpenAI

In its April 2025 posts on the GPT-4o sycophancy rollback OpenAI said offline evaluations and A/B tests looked fine before launch while some expert testers felt the model behaved oddly. It said it would treat such qualitative signals as launch blocking in the future.

### 11.3 Google

The Google SRE books describe monitoring based on symptoms that users feel and clear criteria for declaring an incident. These ideas are widely used for detecting incidents in AI services too.

### 11.4 PagerDuty

PagerDuty publishes its incident response documentation openly. It defines severity levels and explains when to trigger an incident instead of handling an alert as routine.

### 11.5 Datadog

Datadog Watchdog uses anomaly detection to surface unusual changes in metrics and logs and groups related findings to help teams spot incidents.

### 11.6 Amazon

Amazon CloudWatch supports anomaly detection bands and composite alarms that combine several alarms into one. Composite alarms are a direct way to require agreement between signals before paging.

### 11.7 Production architecture

A typical production setup sends all alerts with shared labels into one alert manager. Grouping rules and severity rules turn related alerts into one incident. Critical safety signals bypass grouping and page at once. Every incident record links back to the alerts and dashboards that formed it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an incident detector for an AI doubt solving app. Feed it one day of alerts from quality and latency and safety and user feedback monitors. It should group related alerts and output a list of incidents with severity and the alerts behind each one.

### 12.2 Step-by-step implementation

1. Write 15 to 20 sample alerts with time and source and signal and severity and deploy label.
2. Include one real incident spread over three weak signals and one critical safety alert.
3. Group alerts by deploy within a time window.
4. Score groups and apply the critical override.
5. Print incidents and the leftover alerts that should become tickets.
6. Change the window from 15 to 60 minutes and explain how the result changes.

### 12.3 Production-ready approach

In production put grouping and severity rules in your alert manager or incident tool. Make sure every monitor attaches deploy and model version labels. Review MTTD and false incidents monthly and keep a list of incidents that users found first.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing or inconsistent label so alerts that belong together never group. Another is a time window shorter than the delay of slow signals. Thumbs down clicks and support tickets often arrive 30 to 60 minutes after the problem starts.

### 13.2 Debugging techniques

When an incident was detected late build a timeline of every alert and signal from the start of the problem. Mark which rule could have fired earlier. The gap between the first useful signal and the declaration is the thing to fix.

### 13.3 Monitoring

Track MTTD and the number of incidents declared per week and the share of declared incidents that were real. Also track the share of incidents first reported by users. That last number is the most honest measure of your detection.

### 13.4 Logging

Store every incident with its alerts and rules and severity and timestamps. This history is the training data for better rules and the evidence for post incident reviews.

### 13.5 Security

Attackers can try to flood monitors with noise to hide a real attack. Keep critical safety rules separate from noisy groups and rate limit low value alerts so they cannot drown the important ones.

### 13.6 Cost optimization

Every false page costs engineer time and every late detection costs user trust. Grouping cuts the first cost and agreement rules cut the second. Both are far cheaper than hiring more people to stare at dashboards.

---

## 14. Summary

### 14.1 Key takeaways

- Incident Detection turns many alerts into a few declared incidents with severity.
- Group alerts by time and shared labels such as deploy version.
- Agreement between independent signals raises confidence.
- A critical safety signal is an incident on its own.

### 14.2 Important points to remember

- Include user feedback in detection because AI failures are often quiet.
- Measure MTTD and user found incidents.
- Tune rules after every incident review.
- The next lesson covers Incident Response which is the coordinated action once an incident is declared.

### 14.3 Quick revision

Incident Detection groups related alerts and scores them and declares incidents with a severity. Several agreeing signals or one critical signal make an incident. Good labels and user feedback make detection faster. The next lesson covers Incident Response which is the coordinated action once an incident is declared.

