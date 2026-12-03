# Postmortem

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-postmortem

Yash was one of four SREs at a quick commerce startup in Mumbai that promised groceries in ten minutes. On a Saturday at 8:41 PM, peak dinner rush, checkout started failing. A developer had lowered the Redis connection pool size from 50 to 5 in a config change that looked harmless in review. For 47 minutes about 60% of checkout requests timed out. Roughly 18,000 orders failed, and the finance team later put the lost order value at about ₹23 lakh.

The Monday meeting after the outage was painful. The VP of Engineering asked who had approved the change, the developer stayed quiet for the rest of the hour, and the only written output was a Google Doc with three vague lines: *be more careful with config, add more tests, improve monitoring*. Nobody owned any of them. Three weeks later a different service hit the same connection pool limit and checkout went down again for 22 minutes.

That second outage is where Yash's real work started. The problem was not one careless developer. The problem was that the team had no habit of learning from incidents. This lesson is about the document and the meeting that build that habit: the **postmortem**.

![Map of this topic. At the top is Postmortem, pointing to six parts. What a postmortem is, learning, not blaming. When to write one, clear triggers. Building the timeline with git, kubectl and logs. Action items with owners, dates and tickets. The review meeting, Yash's second outage. And interview questions, what they really ask.](../images/sre-postmortem/1796025002418-674603346.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Postmortem Actually Is

> 💡 **In one line**
> 
> A postmortem is a written, blameless review of an incident that records what happened, how it affected users, why it happened and which tracked actions will stop it from happening again.

The word comes from medicine, but in SRE nobody is dead. Many companies now prefer names like *incident review*, *post incident review* or *learning review*. The idea is the same. After the fire is out, the team sits down and turns a bad night into lasting improvements to the system.

The most important word in the definition is **blameless**. A blameless postmortem assumes everyone acted reasonably with the information and tools they had at that moment. It asks *why did the system allow this* instead of *who did this*. The Google SRE book made this idea popular, and it is now standard practice at most serious engineering teams.

> If the honest answer to a question gets someone punished, people stop giving honest answers.

Blameless does not mean accountability disappears. The team is still accountable for fixing the system. It means individuals are not punished for exposing a weakness that was already there.

---

## 2. When a Postmortem Is Needed

Writing a postmortem for every small alert wastes time. Writing none means repeating the same outages. Good teams agree on clear triggers in advance, so nobody has to argue about it at 11 PM.

| Trigger | Example threshold | Why it matters |
|---|---|---|
| User visible downtime or errors | More than 10 minutes, or SEV1 and SEV2 | Real users were hurt |
| Data loss or corruption | Any amount | Often cannot be undone |
| Large error budget burn | More than 20% of the monthly budget in one event | The SLO is in danger |
| Manual intervention by on call | Rollback, failover or emergency fix | Automation or safety checks failed |
| Slow detection | Users or support noticed before monitoring did | Alerting has a gap |
| Any stakeholder request | A product lead or customer asks for one | Trust needs repairing |

Yash's team set these triggers after the second outage. Near misses count too. If a bad deploy was caught by a canary before users noticed, a short postmortem still teaches something cheaply.

---

## 3. The Postmortem Lifecycle

A postmortem is a process with a start and an end, not a single document that gets written and forgotten.

![A top to bottom flow of five boxes. Incident resolved, the service is healthy again. Draft within 48 hours, with the timeline, impact and causes. Blameless review meeting of 30 to 60 minutes, highlighted in yellow. Action items as tickets with an owner, priority and due date. And finally, in black, share and track weekly until all items are closed.](../images/sre-postmortem/1796025003580-893343964.png)

*The postmortem is finished only when the last action item is closed, not when the document is written.*

- **Draft quickly:** the incident commander or a named author writes the first draft within 24 to 48 hours, while memories and chat logs are fresh.
- **Review together:** the people involved, plus one person from outside the team, read it before the meeting and fix gaps.
- **Convert to tickets:** every action item becomes a ticket in Jira, Linear or GitHub Issues in the owning team's backlog.
- **Close the loop:** someone checks open postmortem items every week until all are done or consciously dropped.

---

## 4. What Goes Into a Good Postmortem

Most teams use one shared template. Here is the one Yash's team adopted, kept in their wiki. Every section has a job.

```plaintext
Title: Checkout timeouts from Redis pool exhaustion
Status: Action items in progress
Severity: SEV1
Incident commander: Yash
Authors: Yash, Neha

Summary
  Two or three sentences a manager can read in 30 seconds.

Impact
  Users affected, duration, failed requests, revenue, SLO budget used.

Timeline (IST)
  Detection, escalation, mitigation and resolution, each with a source.

Root cause and contributing factors
  The technical trigger, plus the conditions that let it hurt users.

What went well
What went wrong
Where we got lucky

Action items
  Each with an owner, a priority, a due date and a ticket link.

Lessons learned
```

*A plain postmortem template. The three questions about what went well, wrong and lucky stop the review from becoming a list of complaints.*

- **Summary:** short and factual. No adjectives like "catastrophic" and no names.
- **Impact:** numbers, not feelings: 47 minutes, 18,000 failed orders, about ₹23 lakh in lost order value, 65% of the monthly error budget.
- **Timeline:** timestamps in one time zone with a source for each line. More on this below.
- **Contributing factors:** complex systems rarely fail for one reason. List every condition that had to be true for users to be hurt.
- **Where we got lucky:** the most underrated section. If the outage had hit during the IPL final, what would have happened?

---

## 5. Building the Timeline From Real Evidence

Memory is unreliable at 9 PM on a Saturday. A good timeline is built from systems that record time automatically.

![How a timeline is assembled, in two rows. Top row from left to right: git log, showing what changed and when. kubectl rollout history, showing which revision went live. Logs and metrics, showing when errors began. Bottom row: pager and chat, highlighted in yellow, showing who did what and when, leading to the final black box, one timeline in IST, sorted, with sources.](../images/sre-postmortem/1796025004541-738301629.png)

*Each source covers a gap the others miss. Together they give a timeline nobody has to argue about.*

#### What changed?

```bash
git log --since="2026-11-14 18:00" --until="2026-11-14 21:30" --date=iso --pretty=format:"%ad %h %an %s"
kubectl rollout history deployment/checkout-api -n prod
```

*The first command lists commits in the window with their times. The second shows the revisions Kubernetes has recorded for the deployment.*

On the team's cluster the rollout history looked like this. The `CHANGE-CAUSE` column is filled from the `kubernetes.io/change-cause` annotation, which their pipeline sets on every deploy.

```plaintext
deployment.apps/checkout-api
REVISION  CHANGE-CAUSE
41        release 2026.11.14-1 build 3381
42        release 2026.11.14-2 build 3390 redis pool tuning
43        rollback to revision 41
```

#### When did errors start, and when did they stop?

```bash
kubectl get events -n prod --sort-by=.lastTimestamp | tail -20
kubectl logs deployment/checkout-api -n prod --since=2h --timestamps | grep -c "redis: connection pool timeout"
```

*Events show restarts and rollouts. The log count confirms the error the users were hitting. Kubernetes keeps events for about an hour by default, so export them early.*

The finished timeline reads like a story, with a source for each line:

```plaintext
20:36  Revision 42 rolled out to prod (kubectl rollout history)
20:41  p99 checkout latency above 3 s, errors at 58% (Grafana)
20:49  Alert fired, Yash paged (PagerDuty)
20:58  Incident declared SEV1 in #inc-checkout (Slack)
21:17  Redis pool errors spotted in logs (kubectl logs)
21:24  Rollback to revision 41 started (kubectl rollout undo)
21:28  Error rate back under 0.5%, incident mitigated (Grafana)
```

*Detection took 8 minutes and diagnosis took 19. Both numbers become action items.*

---

## 6. Action Items That Actually Get Done

The first postmortem failed because its action items were wishes. A real action item is specific, has one owner and lives where the team already plans work.

| Weak action item | Strong action item | Owner and due |
|---|---|---|
| Be more careful with config | Add a CI check that fails if Redis pool size is below 20 in prod values | Neha, 28 Nov |
| Improve monitoring | Alert when Redis pool wait time p99 is over 200 ms for 2 minutes | Yash, 21 Nov |
| Add more tests | Load test checkout at 2x Saturday peak before each release | Kabir, 12 Dec |
| Deploy safely | Route 5% of traffic to a canary for 10 minutes before full rollout | Platform team, 19 Dec |

Yash created the tickets straight from the terminal with the GitHub CLI so nothing was lost between the meeting and the backlog:

```bash
gh issue create \
  --title "Alert on Redis pool wait p99 over 200 ms" \
  --body "From postmortem INC-2026-117. Detection took 8 minutes." \
  --label postmortem,sev1 \
  --assignee "@me"
```

*Labelling every item `postmortem` makes it easy to list open items later.*

```bash
gh issue list --label postmortem --state open
```

```plaintext
Showing 3 of 3 open issues in quickbasket/checkout that match your search

ID    TITLE                                                  LABELS             UPDATED
#912  Load test checkout at 2x Saturday peak                 postmortem, sev1   about 2 days ago
#911  Canary 5% for 10 minutes before full rollout           postmortem, sev1   about 2 days ago
#909  CI check for Redis pool size in prod values            postmortem, sev1   about 3 days ago
```

*Sample output from the team's repository; your columns may vary slightly with the gh version.*

Some teams also measure how much of the error budget the incident burned. With a 99.9% monthly SLO you get about 43 minutes of full downtime in a 30 day month. Here is the quick check Yash used, since 60% of requests failed rather than all of them:

```python
slo = 0.999
minutes_in_month = 30 * 24 * 60
budget_minutes = minutes_in_month * (1 - slo)
bad_minutes = 47 * 0.60
print(f"Budget: {budget_minutes:.1f} min")
print(f"Used by incident: {bad_minutes:.1f} min ({bad_minutes / budget_minutes:.0%})")
```

```plaintext
Budget: 43.2 min
Used by incident: 28.2 min (65%)
```

Add the second outage three weeks later and the rolling 30 day window went over budget. That number, not anyone's opinion, is what justified freezing new features for a sprint.

---

## 7. Running the Review Meeting

1. **Pick a facilitator** who was not deeply involved, so the meeting does not become a defence.
2. **Set the rule out loud:** we are here to learn about the system, not to judge people.
3. **Walk the timeline** and at each decision ask *what did you know at that moment, and what made this the sensible choice?*
4. **Look for gaps** in detection, diagnosis, tooling and process, not in people's character.
5. **Agree action items** with one owner each before anyone leaves the room.
6. **Publish** the final document where the whole engineering team can read it.

> 💡 **A useful question**
> 
> Replace "why did you push that change?" with "what in our review and deploy process allowed a pool size of 5 to reach production at peak time?" The second question finds a fix. The first only finds someone to feel bad.

---

## 8. Yash's Second Outage, Handled Properly

After the repeat incident, Yash ran the first real blameless postmortem the company had ever had. The developer who made the original change was in the room and explained the reasoning: a blog post had suggested smaller pools to reduce Redis memory, and the staging environment, which gets almost no traffic, showed no problem.

That honest answer exposed the real issues. Staging could not reveal load problems. No alert watched pool wait time. Rollback took 7 minutes because the on call engineer had to find the right revision number by hand. Each became a ticket with an owner. Six weeks later all four items were closed, and during the Diwali sale, with traffic at 3x a normal Saturday, a similar config mistake was blocked by the new CI check before it ever merged. The developer who had stayed silent in the first meeting wrote the CI check.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: blameless reviews get more honest detail, which leads to better fixes.
- Reality: a postmortem is done when its action items are closed.
- Reality: near misses are the cheapest incidents to learn from.
- Reality: sharing postmortems widely spreads lessons across teams.

**❌ Cons**

- Myth: blameless means nobody is accountable for anything.
- Myth: a postmortem is finished once the document is published.
- Myth: only big outages deserve a postmortem.
- Myth: postmortems should stay private to avoid embarrassment.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming a person as the root cause | People hide details in the next incident | Describe the system gap that allowed the error |
| Writing the timeline from memory | Times are wrong and people argue | Use git, kubectl, monitoring and chat timestamps |
| Vague action items with no owner | Nothing changes and the outage repeats | One owner, one due date, one ticket per item |
| Waiting two weeks to write it | Logs expire and memories fade | Draft within 48 hours |
| Too many action items | Teams finish none of them | Pick the three to five that most reduce risk |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a blameless postmortem? | Focus on system gaps, people acted reasonably, honesty leads to better fixes |
| What sections does a postmortem have? | Summary, impact in numbers, timeline with sources, causes, action items with owners |
| How do you make sure action items get done? | Tickets in the normal backlog, owners, due dates, weekly review of open items |
| When do you write a postmortem? | Agreed triggers such as SEV1 and SEV2, data loss, big budget burn, near misses |
| Tell me about a postmortem you wrote. | A real incident, the system level cause and one action item that prevented a repeat |

#### A weak answer and a strong one

> A postmortem is a document we write after an outage to find out who caused it and make sure they are more careful next time.

> A postmortem is a blameless review written within a couple of days of an incident. It records impact in numbers, a timeline built from logs and deploy history, the contributing factors and tracked action items with owners. In my last team a config change exhausted a Redis pool. Instead of blaming the author, we added a CI check and a pool wait alert, and the CI check blocked the same mistake during our next sale.

The strong answer explains the purpose, names the sections and proves the process worked with a real outcome.

---

## 11. Try This Today

You can practise the full postmortem loop for free in about 45 minutes.

- **Break something small:** run a local kind or minikube cluster, deploy nginx, then roll out a bad image tag like `nginx:doesnotexist`.
- **Collect evidence:** use `kubectl rollout history`, `kubectl get events --sort-by=.lastTimestamp` and `kubectl describe pod`, then fix it with `kubectl rollout undo`.
- **Write it up:** fill in the template from section 4 with a timeline, impact and at least two contributing factors.
- **Track it:** create two action items as GitHub Issues in a free repo with the `postmortem` label.

---

## 12. Key Takeaways

- A postmortem is a blameless written review that turns an incident into tracked improvements.
- Agree on triggers in advance, and include near misses.
- Build the timeline from git, kubectl, monitoring, pager and chat timestamps, not memory.
- Every action item needs one owner, one due date and one ticket in the normal backlog.
- A postmortem is finished only when its action items are closed.
- Next up is **Root Cause Analysis (RCA)**, which shows the techniques, like five whys and fishbone diagrams, that fill the causes section of a postmortem properly.
