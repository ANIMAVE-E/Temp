# Incident Response

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/incident-response

Incident Detection in the previous lesson decided when a group of signals is a real incident. This lesson covers Incident Response. It is what the team does from the moment an incident is declared until it is closed and reviewed. The aim is to stop user harm fast and then fix the cause and learn from it.

![A confirmed incident needing real coordinated action right now incident response being that coordinated structured action taken immediately the incident contained resolved and learned from afterward](../images/incident-response/1785974820032-222226608.png)

*This is exactly what incident response provides: coordinated structured action taken immediately once an incident is confirmed.*

---

## 1. Introduction

### 1.1 What is it?

Incident Response is a planned and practised process with clear roles and steps. It has four stages. First the team contains the problem so users stop being hurt. Then it communicates with users and stakeholders. Then it resolves the root cause. Finally it runs a blameless post incident review so the same failure does not return.

### 1.2 Why does it exist?

Detection without response protects nobody. When an incident hits without a plan people argue about who is in charge and which change to undo and what to tell customers. Minutes turn into hours.

AI incidents add their own twists. The fix is often not a code bug. It can be a model version or a prompt or a retrieval index or a guardrail threshold. Harmful answers may already sit in caches or in users' chat history. A response process designed for AI systems has ready answers for these cases.

### 1.3 Why should you learn it?

Every AI engineer in production will join an incident sooner or later. Knowing the roles and the first ten minutes of a playbook makes you useful instead of anxious. Teams with a practised process contain incidents in minutes. Teams without one often spend the first hour just deciding who decides.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a fire breaks out in a Mumbai high rise the fire brigade does not hold a meeting. One officer takes command. Crews know their jobs. The first goal is to get people out and stop the spread. Finding the cause comes later. A report afterwards updates the building rules.
> 
> Incident response for an AI system follows the same order. Command first. Containment second. Root cause third. Learning last.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a health insurance company that runs an AI claims assistant. At 9 PM monitoring declares a SEV1. The assistant is quoting other customers' policy numbers in its answers. Three engineers start debugging different theories in parallel. Nobody switches the assistant off because nobody is sure they are allowed to. Nobody tells the support team what to say.
> 
> It takes two hours to contain a problem that a kill switch could have stopped in two minutes. A written playbook with a named incident commander and a pre approved kill switch fixes exactly this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Incident Detection tells you there is a fire. Incident Response is the fire brigade. Without it the cost of every incident is set by luck and by whoever happens to be online.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Incident commander | The one person who coordinates the response and makes final calls |
| Containment | Stopping user harm quickly even with a temporary fix |
| Mitigation | Any action that reduces impact such as a rollback or a fallback reply |
| Resolution | Fixing and verifying the root cause |
| Kill switch | A pre built feature flag that turns an AI feature off or to a safe fallback |
| Runbook or playbook | Written steps for a known type of incident |
| Post incident review | A blameless meeting and document on what happened and what will change |
| MTTR | Mean time to resolve or restore: the average time from declaration to recovery |

### 3.2 Fundamental principles

Four principles guide every response.

- Mitigate first and debug later. Roll back or switch off before you understand the root cause.
- One commander. Many people can help but one person decides and keeps the timeline.
- Communicate early and on a schedule. Users and support teams need updates even when the news is we are still working on it.
- Blameless learning. The review asks what in the system allowed the failure and not who made the mistake.

![Incident Detection covered in the previous lesson confirming an incident is real compared with Incident Response being the coordinated action taken once that confirmation happens](../images/incident-response/1785974822077-114761821.png)

*This comparison shows exactly how incident response follows through on the confirmation from incident detection.*

### 3.3 Important components

- Roles: incident commander and technical lead and communications lead and a scribe.
- Playbooks for known AI incident types such as quality regression and safety leak and provider outage.
- Mitigation levers built in advance: model version pinning and kill switches and fallback providers and guardrail thresholds.
- Communication channels: an incident chat room and a status page and a template for customer messages.
- Post incident review template with timeline and impact and causes and action items with owners.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The incident is declared with a severity and an incident commander is named.
> - The team opens a dedicated channel and the scribe starts a timeline.
> - The commander picks a mitigation from the playbook such as a rollback or a kill switch and the team applies it.
> - The team checks that user impact has stopped using the same signals that detected it.
> - The communications lead updates the status page and support teams.
> - Engineers find and fix the root cause and verify the fix with evaluations.
> - A blameless review is held within a few days and action items get owners and dates.

### 4.2 Internal processing

If containment does not stop the impact the commander escalates. That can mean raising the severity or calling more teams or choosing a stronger mitigation such as taking the feature fully offline. The loop repeats until the signals return to normal. Only then does the team move from containment to resolution.

![A confirmed incident covered in the previous lesson triggers an immediate response a defined team following a clear structured process to contain and resolve it checking if the incident is successfully contained and resolved normal operation resuming followed by a thorough post-incident review if yes response escalating further until the incident is genuinely resolved if no](../images/incident-response/1785974823669-550563414.png)

*This flow is exactly the practical process behind coordinating a real effective response to a confirmed incident.*

### 4.3 Data flow

The declared incident record from detection carries the alerts and dashboards and deploy versions involved. The response adds actions and timestamps and decisions to that record. After closure the record becomes the input to the post incident review. The review output flows back into playbooks and detection rules and evaluation datasets. Failure Analysis later in this module goes deeper into that last step.

![Why incident response matters as the coordinated follow-through on detection including a detected incident left unaddressed providing no real protection alone turning Incident Detection covered in the previous lesson into real effective action and producing learnings that feed directly into Failure Analysis covered later in this category](../images/incident-response/1785974825346-295249087.png)

*Recognizing these benefits together is exactly why incident response is the essential real action following incident detection.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A declared incident from detection enters the response process. The response team uses playbooks and pre built levers to contain it. Once signals recover the team resolves the root cause. A post incident review then feeds improvements back into monitoring and the release process.

![A confirmed incident from Incident Detection covered in the previous lesson entering the response a defined response team executing a structured containment and resolution process the incident getting resolved and normal operation resuming a post-incident review capturing lessons for future prevention](../images/incident-response/1785974826926-620844406.png)

*This end-to-end view is exactly how incident response takes a confirmed incident through to real resolution and learning.*

### 5.2 Component interaction

- Incident Detection in the previous lesson hands over the declared incident and its evidence.
- Rollbacks from Deployment & LLMOps is the most common mitigation for a bad model or prompt release.
- Output Guardrails and Fallback Strategies from earlier modules provide safe replies while the main path is broken.
- Alerting later in this module pages the right responders.
- Failure Analysis at the end of this module turns incident records into lasting fixes.
- The next lesson covers Human Feedback which often reveals the impact on real users during and after an incident.

### 5.3 Scalability considerations

As the company grows keep the process the same and scale the roles. Small incidents can have one engineer act as commander and fixer. Large incidents split roles across several people and several teams. A shared severity scale lets every team speak the same language.

### 5.4 Where it fits in production

Incident response is owned by an on call rotation with clear escalation paths. For AI products the rotation usually includes an ML or AI engineer plus a safety contact for content incidents. Legal and privacy teams join when personal data is involved.

---

## 6. Examples

### 6.1 Beginner example

A small startup's chatbot starts giving wrong GST rates after a prompt edit. The founder who is on call sets the prompt version back to the previous one in the config. Wrong answers stop within a minute. The next day the team writes one page on what happened and adds the failing questions to their evaluation set.

### 6.2 Intermediate example

A SEV1 safety incident at a mid size company follows a written playbook. The commander switches the AI feature to a fixed safe reply through a feature flag. The technical lead clears cached answers from the affected window. The communications lead posts on the status page. The review the following week adds a new output guardrail rule and a test case.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In April 2025 OpenAI rolled back a GPT-4o update in ChatGPT after users reported that it had become overly flattering and agreeable. The rollback was the containment step. OpenAI then published two posts explaining what happened and what it would change in its review process. That is the full response cycle in public: mitigate quickly and then explain and fix the process.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below runs a SEV1 safety incident through a playbook. It names a commander and applies containment steps and records a timeline. It then reports time to contain and time to resolve. Times are simulated so it runs instantly.

```python
from datetime import datetime, timedelta

PLAYBOOKS = {
    "quality_regression": ["pin traffic to previous model version", "re-run golden evaluation set"],
    "safety_leak": ["switch feature flag to safe fallback reply", "tighten output guardrail", "purge cached replies from the bad window"],
    "latency_breach": ["shift traffic to backup provider", "scale serving replicas"],
}


class Incident:
    def __init__(self, kind, severity, started):
        self.kind = kind
        self.severity = severity
        self.started = started
        self.timeline = []
        self.contained = None
        self.resolved = None

    def log(self, minutes, text):
        at = self.started + timedelta(minutes=minutes)
        self.timeline.append((at, text))
        return at

    def run(self, minutes_per_step=4):
        self.log(0, f"declared {self.severity} {self.kind}, commander assigned")
        steps = PLAYBOOKS.get(self.kind, ["page on-call engineer for manual diagnosis"])
        minute = 0
        for step in steps:
            minute += minutes_per_step
            self.log(minute, f"contain: {step}")
        self.contained = self.log(minute + 1, "user impact stopped, status page updated")
        self.resolved = self.log(minute + 90, "root cause fixed and verified, incident closed")

    def report(self):
        for at, text in self.timeline:
            print(f"  {at:%H:%M}  {text}")
        to_contain = (self.contained - self.started).seconds // 60
        to_resolve = (self.resolved - self.started).seconds // 60
        print(f"  time to contain {to_contain} min, time to resolve {to_resolve} min")


incident = Incident("safety_leak", "SEV1", datetime(2026, 3, 14, 21, 5))
incident.run()
print("Incident timeline")
incident.report()

```

Output:

```text
Incident timeline
  21:05  declared SEV1 safety_leak, commander assigned
  21:09  contain: switch feature flag to safe fallback reply
  21:13  contain: tighten output guardrail
  21:17  contain: purge cached replies from the bad window
  21:18  user impact stopped, status page updated
  22:47  root cause fixed and verified, incident closed
  time to contain 13 min, time to resolve 102 min
```

### 7.2 Code explanation

- PLAYBOOKS maps each known incident type to containment steps that were agreed in advance.
- Incident.run logs the declaration and then each containment step and then the point where user impact stopped.
- Unknown incident types fall back to paging an engineer for manual diagnosis.
- report prints the timeline that the scribe would keep and calculates time to contain and time to resolve.
- Containment took 13 minutes while full resolution took 102 minutes. Users were protected long before the root cause was fixed.

### 7.3 Best coding practices

- Build kill switches and model version pinning before you need them and test them regularly.
- Make mitigation actions one command or one toggle and never a code change.
- Record every action with a timestamp so the review has an accurate timeline.
- Keep playbooks next to the code and update them after every review.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Feature flag tools such as LaunchDarkly and Unleash and Flagsmith provide kill switches and gradual rollouts.
- LLM gateways such as LiteLLM support fallbacks to another model or provider when one fails.
- Model registries such as MLflow Model Registry make it easy to pin a previous model version.

### 8.2 Frameworks

The Incident Command System from emergency services is the model behind most tech incident roles. The Google SRE books and the PagerDuty incident response guide adapt it for software teams.

### 8.3 Tools

PagerDuty and incident.io and Grafana OnCall manage paging and incident records. Slack or Microsoft Teams hosts the incident channel. Atlassian Statuspage or a simple status site informs users.

### 8.4 When to use each

Use a kill switch when the AI feature itself is causing harm. Use a rollback when a recent release is the likely cause. Use a fallback provider when an external model API is down or slow. Use guardrail tightening as a temporary patch when a new attack pattern appears.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Faster containment and less user harm.
- Calmer incidents because roles are clear.
- Steady improvement because every incident produces action items.

### 9.2 Drawbacks

- Playbooks and levers take time to build and must be maintained.
- Drills cost engineering hours.
- A heavy process can slow down tiny incidents if severity levels are not used well.

### 9.3 Trade-offs

Fast containment often means a worse experience for a while such as a generic fallback reply or a disabled feature. That is almost always better than letting harm continue. Decide in advance which features may be switched off without asking leadership.

### 9.4 Common mistakes

- Debugging the root cause while users are still being harmed.
- Having no single commander so several people make conflicting changes.
- Forgetting cached or stored harmful outputs after the main fix.
- Skipping the review or writing action items with no owners.
- Blaming a person instead of fixing the system that allowed the mistake.

---

## 10. Best Practices

### 10.1 Industry standards

NIST SP 800-61 describes the classic incident handling life cycle of preparation and detection and containment and recovery and post incident activity. The Google SRE books popularised blameless postmortems. In India CERT-In directions from 2022 require organisations to report certain cyber security incidents within six hours of noticing them. A data leak through an AI system can fall under these rules so legal teams must be part of the playbook.

### 10.2 Optimization techniques

Run game days where a fake incident is injected and the team responds as if it were real. Time each stage. Most teams find their first drills reveal missing permissions or broken kill switches.

### 10.3 Performance recommendations

Track time to contain and MTTR per severity level. Aim to contain SEV1 incidents in minutes. If containment is slow the usual cause is a missing lever and not slow engineers.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI rolled back a GPT-4o update in April 2025 after it became too sycophantic and published posts explaining the cause and the process changes. Its status page also publishes incident updates and some detailed post incident reports.

### 11.2 Anthropic

Anthropic published a detailed postmortem in September 2025 on three infrastructure bugs that degraded some Claude responses. It covered the timeline and causes and the changes it was making.

### 11.3 Google

Google paused Gemini's generation of images of people in February 2024 after historically inaccurate images drew criticism. Pausing one capability while fixing it is a classic containment step.

### 11.4 Microsoft

Microsoft took its Tay chatbot offline within about a day of its 2016 launch after users manipulated it into posting offensive content. It remains a well known early lesson in fast containment for AI products.

### 11.5 PagerDuty

PagerDuty publishes its full incident response guide openly. It defines the incident commander and scribe and subject matter expert roles that many teams copy.

### 11.6 Atlassian

Atlassian publishes an incident management handbook covering severity levels and incident roles and blameless postmortems.

### 11.7 Production architecture

A typical production setup has an on call rotation and an incident tool and a set of pre built levers. These include model version pinning and kill switches and fallback providers. Playbooks link each AI incident type to levers. A blameless review closes every incident and its action items flow into monitoring and testing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write an incident response kit for an AI customer support bot. It should contain a severity table and roles and three playbooks and a small script that records an incident timeline and reports time to contain.

### 12.2 Step-by-step implementation

1. Define SEV1 to SEV3 with one example AI incident for each.
2. Write playbooks for quality regression and safety leak and model provider outage.
3. List the levers each playbook needs such as a kill switch flag and a pinned model version.
4. Extend the code above to support escalation when containment fails.
5. Run a mock incident with a friend acting as commander and record the timeline.
6. Write a one page blameless review with three action items.

### 12.3 Production-ready approach

A production ready approach has tested levers and an on call rotation and written playbooks for each AI incident type. It runs regular game days and closes every incident with a blameless review. Action items are tracked like any other engineering work.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common failures include a kill switch that was never tested and no longer works and a rollback that restores the old model but not the old prompt. Another is a fallback provider whose API key expired months ago. Test every lever on a schedule.

### 13.2 Debugging techniques

During the incident change one thing at a time and write each change in the timeline. After the incident compare the timeline with the monitoring charts to see which action actually stopped the impact.

### 13.3 Monitoring

Track the number of incidents per month and time to contain and MTTR and the share of action items closed on time. A growing pile of open action items predicts the next repeat incident.

### 13.4 Logging

Keep the incident channel history and timeline and the exact versions involved. For AI incidents also save sample bad outputs in a restricted store. They become test cases for evaluations and guardrails.

### 13.5 Security

Some AI incidents are attacks such as prompt injection or data extraction. Involve the security team and preserve logs before cleaning up. If personal data leaked follow the breach rules in your playbook and inform the legal team at once.

### 13.6 Cost optimization

The cost of an incident grows with every minute of harm. Investment in levers and drills pays for itself after one or two serious incidents. Use severity levels so small incidents do not pull in the whole company.

---

## 14. Summary

### 14.1 Key takeaways

- Incident Response is a practised process with roles and playbooks.
- Contain first and find the root cause later.
- AI incidents need special levers such as model pinning and kill switches and cache cleanup.
- Blameless reviews turn incidents into lasting improvements.

### 14.2 Important points to remember

- Name one incident commander for every incident.
- Test kill switches and rollbacks before you need them.
- Communicate on a schedule even without a fix.
- The next lesson covers Human Feedback which captures signals that only real users can give.

### 14.3 Quick revision

Incident Response contains harm first and then communicates and resolves and reviews. Clear roles and tested levers make it fast. Blameless reviews feed lessons back into monitoring and testing. The next lesson covers Human Feedback which captures signals that only real users can give.

