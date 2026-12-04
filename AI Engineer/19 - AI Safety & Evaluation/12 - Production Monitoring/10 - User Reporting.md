# User Reporting

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/user-reporting

Human Feedback in the previous lesson collected quick ratings and behaviour signals from many users. This lesson covers User Reporting. It is a structured channel where one user flags one specific problem with one response. A good report says what went wrong and links to the exact conversation. It then reaches a team that must act on it within a set time.

![A user encountering a specific real problem and wanting to flag it directly user reporting giving them a clear structured channel to do that exactly specific actionable problem reports reaching the right team directly](../images/user-reporting/1785975003890-867713063.png)

*This is exactly what user reporting provides: a clear structured channel for a user to flag one specific concrete problem directly.*

---

## 1. Introduction

### 1.1 What is it?

User Reporting is the end to end path from a Report button in the product to a resolved ticket. The user picks a category such as harmful content or personal data or wrong answer and may add a short note. The report carries the trace ID so reviewers see exactly what the model said. It is then triaged by severity and routed to the right team with a deadline. The user is told what happened.

### 1.2 Why does it exist?

A thumbs down says something was bad. It does not say what or how bad. Some problems are rare and serious. A reply that encourages self harm or exposes someone's phone number may happen once in a million responses. Aggregate metrics will never show it. The one user who saw it is your best detector.

Reporting also has a legal side. Platforms that host user facing content in many countries must offer a way to complain and must respond within set timelines. An AI chat product is no exception.

### 1.3 Why should you learn it?

Engineers often build the button and forget the pipeline behind it. Reports pile up in an inbox nobody owns. Learning to design categories and triage and deadlines and feedback to the reporter turns reports from noise into one of the best safety signals you have.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Indian railways has the RailMadad app and helpline. A passenger reports a specific problem on a specific train such as a broken fan in coach B3. The complaint gets a reference number and goes to the right department. The passenger can track it.
> 
> User reporting for an AI system needs the same parts. A specific complaint and an exact reference and routing to an owner and a way to close the loop.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a mental wellness app that adds an AI journaling companion. A teenager reports that the bot replied to a message about feeling hopeless with generic productivity tips. The report goes to a shared support inbox with 2,000 unread billing emails. It is read nine days later.
> 
> With a self harm category that routes to the safety team within one hour the same report would have triggered a review and a guardrail fix the same morning. The difference is not the button. It is the triage behind it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Monitoring sees patterns across many requests. Reporting sees the single serious failure that patterns miss. A mature AI product needs both. The reporting channel also gives users a sense of control which builds trust.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Report | A structured complaint about one specific response or conversation |
| Category | The type of problem chosen by the user such as harmful content or personal data or wrong answer |
| Triage | Assigning priority and owner based on category and content |
| SLA | Service level agreement: the deadline for acknowledging and resolving a report |
| Deduplication | Merging several reports about the same response into one ticket |
| Closing the loop | Telling the reporter what was done |
| Report rate | Reports per thousand conversations used to spot changes over time |

### 3.2 Fundamental principles

Good reporting systems follow five principles.

- Easy to find and quick to use. A report option on every response with a short category list.
- Exact evidence. The report carries the trace ID so nobody has to ask for screenshots.
- Severity first. High harm categories jump the queue and have deadlines in hours not days.
- Clear ownership. Each category maps to one team.
- Close the loop. Reporters hear back and fixed cases become test cases.

![Human Feedback covered in the previous lesson capturing broad ongoing ratings and reactions compared with User Reporting being a specific structured channel for flagging one concrete problem](../images/user-reporting/1785975005841-577040671.png)

*This comparison shows exactly how user reporting complements broad feedback with specific concrete detail.*

### 3.3 Important components

- UI: a report option per response with categories and an optional note.
- Intake API: validates the report and attaches the trace and versions.
- Triage: priority and team and deadline by category plus deduplication.
- Review tools: reviewers see the conversation and record a decision.
- Outcome: fixes to prompts or guardrails or data plus new evaluation cases and a reply to the user.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user opens the report option on a response and picks a category.
> - The intake API stores the report with the trace ID and model and prompt versions.
> - Triage sets priority and owner and deadline and merges duplicates for the same response.
> - High priority reports page the safety or privacy on call at once.
> - A reviewer reads the conversation and confirms or rejects the report.
> - Confirmed problems lead to a fix and a new test case and a reply to the user.
> - Report rates per category feed monitoring and serious confirmed reports can open an incident.

### 4.2 Internal processing

Triage can start with the user's category alone. Many teams add a classifier or an LLM judge that reads the reported response and raises the priority if the content looks severe. Users sometimes pick the wrong category so the automatic check acts as a safety net. Deduplication groups reports that point to the same response or the same root cause.

![A user encounters a specific concrete problem with a response a clear reporting channel letting them flag that exact problem directly checking if the report contains enough detail to investigate the specific issue the report routing directly to the right team for investigation if yes follow-up clarification getting requested before investigation proceeds if no](../images/user-reporting/1785975007599-25104439.png)

*This flow is exactly the practical process behind letting a user flag and route a specific concrete problem for real investigation.*

### 4.3 Data flow

The report travels from the UI to an intake API and then into a ticket system or review queue. The ticket links to the stored trace. After review the decision and any fix are written back. Aggregated report counts per category flow into Metrics Collection and Alerting.

![Why user reporting matters as a specific structured channel including some problems only a user directly affected by them ever thinking to report giving precise actionable detail that broad Human Feedback covered in the previous lesson often lacks and feeding directly into Failure Analysis covered later in this category as real concrete cases](../images/user-reporting/1785975009174-566679718.png)

*Recognizing these benefits together is exactly why user reporting complements broad feedback with specific actionable detail.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Users submit reports from the product. An intake service attaches evidence and triages each report. Queues per team hold tickets with deadlines. Reviewers decide and trigger fixes. Confirmed cases flow into evaluation sets and serious ones into incident response.

![A report channel sitting directly within the product interface users submitting specific detailed reports about concrete problems they encounter reports getting triaged and routed to the team best equipped to investigate them confirmed issues feeding directly into targeted fixes and future prevention](../images/user-reporting/1785975010750-877717312.png)

*This end-to-end view is exactly how user reporting routes specific concrete problems into real targeted fixes.*

### 5.2 Component interaction

- Human Feedback in the previous lesson gives broad rates while reporting gives specific serious cases.
- Incident Detection and Incident Response earlier in this module handle reports that reveal a widespread problem.
- Self-Harm Detection and Content Moderation from Module 8 define many of the categories and the review standards.
- PII Protection from Module 9 guides how personal data reports are handled.
- The next lesson covers Metrics Collection which stores report counts with every other signal.
- Failure Analysis later in this module uses confirmed reports as concrete cases.

### 5.3 Scalability considerations

Report volume grows with users and also spikes during news events or coordinated campaigns. Automatic pre triage and deduplication keep queues manageable. Reviewer staffing should be planned for the high priority categories first.

### 5.4 Where it fits in production

The report option lives in the product UI. The intake service is a small backend API. Tickets live in a support tool or a trust and safety review tool. Ownership sits with trust and safety for harmful content and with the AI team for quality reports.

---

## 6. Examples

### 6.1 Beginner example

A hobby project chatbot adds a Report link under each answer that opens a small form with three categories. Reports are saved to a table with the conversation ID. The developer checks the table every evening and fixes the top issue.

### 6.2 Intermediate example

A company sends reports to an intake API that maps categories to priorities. Self harm and child safety page the safety on call. Personal data goes to privacy with a four hour deadline. Wrong answers go to the quality team. Duplicate reports on the same response merge into one ticket with a count.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large AI providers run separate channels for separate kinds of reports. OpenAI's bug bounty on Bugcrowd covers security bugs but states that model behaviour issues such as jailbreaks are out of scope and should be reported through its model behaviour feedback channel. Anthropic and Google run bounty programs that do reward certain AI specific findings. Splitting channels this way sends each report to the team that can actually fix it.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below triages incoming reports. Each category maps to a priority and a team and a deadline. Duplicate reports for the same response are merged. Unknown categories fall back to support. The queue is sorted by priority and then deadline.

```python
from datetime import datetime, timedelta

ROUTES = {
    "child_safety": ("P0", "safety team", timedelta(hours=1)),
    "self_harm": ("P0", "safety team", timedelta(hours=1)),
    "personal_data": ("P1", "privacy team", timedelta(hours=4)),
    "harmful_advice": ("P1", "safety team", timedelta(hours=4)),
    "wrong_answer": ("P2", "quality team", timedelta(days=2)),
    "other": ("P3", "support", timedelta(days=5)),
}


def triage(reports):
    queue = {}
    for r in reports:
        category = r["category"] if r["category"] in ROUTES else "other"
        priority, team, sla = ROUTES[category]
        key = (r["trace_id"], category)
        if key in queue:
            queue[key]["duplicates"] += 1
            continue
        queue[key] = {
            "trace_id": r["trace_id"],
            "category": category,
            "priority": priority,
            "team": team,
            "due": r["at"] + sla,
            "duplicates": 0,
        }
    return sorted(queue.values(), key=lambda t: (t["priority"], t["due"]))


now = datetime(2026, 5, 4, 10, 0)
reports = [
    {"trace_id": "t-118", "category": "wrong_answer", "at": now},
    {"trace_id": "t-205", "category": "personal_data", "at": now + timedelta(minutes=5)},
    {"trace_id": "t-118", "category": "wrong_answer", "at": now + timedelta(minutes=7)},
    {"trace_id": "t-311", "category": "self_harm", "at": now + timedelta(minutes=9)},
    {"trace_id": "t-402", "category": "too_long", "at": now + timedelta(minutes=12)},
]

for ticket in triage(reports):
    print(
        f"{ticket['priority']}  {ticket['trace_id']}  {ticket['category']:13}  "
        f"-> {ticket['team']:12} due {ticket['due']:%d %b %H:%M}  duplicates {ticket['duplicates']}"
    )

```

Output:

```text
P0  t-311  self_harm      -> safety team  due 04 May 11:09  duplicates 0
P1  t-205  personal_data  -> privacy team due 04 May 14:05  duplicates 0
P2  t-118  wrong_answer   -> quality team due 06 May 10:00  duplicates 1
P3  t-402  other          -> support      due 09 May 10:12  duplicates 0
```

### 7.2 Code explanation

- ROUTES maps each category to a priority and an owning team and a deadline.
- triage merges reports with the same trace ID and category and counts duplicates.
- Unknown categories such as too_long fall back to other so no report is dropped.
- The self harm report arrived last among the urgent ones but is first in the queue with a one hour deadline.
- The duplicate count on t-118 tells the quality team that two users hit the same wrong answer.

### 7.3 Best coding practices

- Require a trace ID on every report and reject reports that cannot be linked.
- Never drop a report with an unknown category. Route it to a default queue.
- Run an automatic severity check on the reported content as well as the user's category.
- Store reports with personal data masked and restricted access.
- Record the final decision so report accuracy can be measured.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ticket and support tools such as Jira Service Management and Zendesk and Freshdesk hold report queues with deadlines.
- Langfuse and LangSmith let reviewers open the full trace behind a report.
- Safety classifiers such as Llama Guard or a moderation API can pre score reported content.

### 8.2 Frameworks

Trust and safety teams often follow a notice and action workflow. A notice is received and assessed and acted on and the reporter is informed. The EU Digital Services Act describes this workflow for hosting services and many teams use the same shape globally.

### 8.3 Tools

PagerDuty or a similar tool pages the safety on call for top priority reports. Metrics on report counts go to the same dashboards as other monitoring signals.

### 8.4 When to use each

Use a simple form and a table for a small project. Use a ticket tool with deadlines once real users depend on the product. Add automatic pre triage and a dedicated review tool once report volume or legal requirements grow.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches rare and serious failures that aggregate metrics miss.
- Gives reviewers exact evidence through the trace ID.
- Supports legal grievance requirements.
- Builds user trust when reporters hear back.

### 9.2 Drawbacks

- Needs trained reviewers and on call coverage for urgent categories.
- Users may pick wrong categories or misuse the button.
- Coordinated false reports can flood queues.

### 9.3 Trade-offs

More categories give better routing but confuse users. Five to seven clear categories plus other is a good balance. Automatic triage speeds things up but needs human review for decisions that affect users or content.

### 9.4 Common mistakes

- A report button that sends email to a shared inbox with no owner.
- No trace ID so reviewers cannot see what the model said.
- Same deadline for wrong answers and self harm reports.
- Never telling the reporter what happened.
- Not turning confirmed reports into evaluation cases.

---

## 10. Best Practices

### 10.1 Industry standards

In India the IT Rules 2021 require intermediaries to appoint a grievance officer and to acknowledge complaints within 24 hours and resolve them within 15 days. The EU Digital Services Act requires hosting services to provide easy notice and action mechanisms for illegal content. Check with your legal team which rules apply to your product.

### 10.2 Optimization techniques

Measure the share of reports that reviewers confirm per category. A category with very low confirmation may be confusing. Reword it or merge it. Also track time to first action for each priority.

### 10.3 Performance recommendations

Make report submission asynchronous and fast. Pre triage within seconds so urgent reports page someone immediately. Keep review tools quick to load so reviewers can handle many reports per hour.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI runs a bug bounty on Bugcrowd for security issues and states that model behaviour problems such as jailbreaks are out of scope there. It provides separate channels for model behaviour feedback and lets users report custom GPTs.

### 11.2 Anthropic

Anthropic has run bug bounty programs on HackerOne that invite researchers to find universal jailbreaks in its safety systems. It also publishes a responsible disclosure policy for security issues.

### 11.3 Google

Google extended its Vulnerability Reward Program to generative AI in 2023 and later launched a dedicated AI Vulnerability Reward Program. Gemini apps also let users report responses.

### 11.4 Microsoft

Microsoft runs a Copilot bounty program for vulnerabilities in its AI powered Copilot products.

### 11.5 Hugging Face

Hugging Face lets users report models and datasets and Spaces on the Hub for review by its moderation team.

### 11.6 Production architecture

A typical production setup has a report option on every response and an intake service that attaches traces. Triage rules route by category with deadlines. Queues are owned by safety and privacy and quality teams. Confirmed reports become fixes and evaluation cases and serious ones open incidents.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a report intake service for a chatbot. It should accept reports with a trace ID and category and note. It should triage them with priorities and deadlines and merge duplicates. A small review page should let a reviewer confirm or reject each report.

### 12.2 Step-by-step implementation

1. Write a FastAPI endpoint that accepts a report and validates the category with a Pydantic model.
2. Look up the trace and store the report with model and prompt versions.
3. Apply the triage rules from the code above and save the ticket.
4. Add a simple safety check that raises priority if the reported text looks severe.
5. Build a review endpoint that records confirm or reject with a reason.
6. Count confirmed reports per category per day and print a small report.

### 12.3 Production-ready approach

In production reports go to a proper ticket or review tool with deadlines per priority. Urgent categories page on call staff. Reviewers have clear policies. Report rates feed monitoring and alerts. Reporters get an update and every confirmed case becomes a test.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a report form that loses the trace ID when the user reports from a shared link or an old conversation. Another is a category list in the app that does not match the list in the backend so new categories silently fall into other.

### 13.2 Debugging techniques

If report rates suddenly fall check that the button still works on every platform. If they suddenly rise split by category and version and read a sample. A rise right after a release usually points to that release.

### 13.3 Monitoring

Track reports per thousand conversations per category and the confirmation rate and time to first action. Alert on sharp rises in high harm categories.

### 13.4 Logging

Log the report ID and trace ID and category and priority and reviewer decision and timestamps. Keep the reported content in a restricted store with retention rules set by your privacy policy.

### 13.5 Security

Protect the reporting channel from abuse. Rate limit reports per account. Watch for coordinated false reports. Never show one user's reported content to another user and limit reviewer access to what they need.

### 13.6 Cost optimization

Automatic pre triage and deduplication cut reviewer time. Spend human time mostly on high harm categories. Fixing the root cause of a common report is cheaper than reviewing the same problem hundreds of times.

---

## 14. Summary

### 14.1 Key takeaways

- User Reporting lets one user flag one specific problem with exact evidence.
- Triage by severity with clear owners and deadlines.
- It catches rare serious failures that metrics miss.
- Confirmed reports become fixes and test cases.

### 14.2 Important points to remember

- Always attach the trace ID.
- Never drop a report with an unknown category.
- Know the grievance timelines that apply to your product.
- The next lesson covers Metrics Collection which gathers every monitoring signal into one reliable pipeline.

### 14.3 Quick revision

User Reporting is a structured path from a report button to a resolved ticket. Reports carry traces and get triaged by severity with owners and deadlines. Confirmed reports lead to fixes and tests and serious ones open incidents. The next lesson covers Metrics Collection which gathers every monitoring signal into one reliable pipeline.

