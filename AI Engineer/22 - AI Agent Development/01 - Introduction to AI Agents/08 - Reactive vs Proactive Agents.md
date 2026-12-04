# Reactive vs Proactive Agents

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reactive-vs-proactive-agents

Almost every agent you have seen so far waited for someone to give it work. A customer sent a message or a manager set a goal. That is one way to build an agent. There is another way where the agent keeps watch and starts work on its own before anyone asks. The difference can decide whether a problem is fixed calmly at lunch time or in panic at midnight.

![A reactive agent that waits for a request or alert before acting and a proactive agent that watches on a schedule and spots a coming problem and acts or warns early](../images/aad-reactive-vs-proactive-agents/overview.png)

*A reactive agent waits for a trigger. A proactive agent watches and moves first.*

In this lesson you will compare both styles on one real problem and learn when looking ahead is worth the extra effort.

---

## 1. Understanding Reactive and Proactive Agents

The two styles use the same model and the same tools. What changes is what starts the agent.

### 1.1 What Is a Reactive Agent?

A reactive agent acts only when something triggers it. The trigger may be a user message or an alert or a webhook from another system. Until that trigger arrives the agent does nothing. Most agents in the earlier lessons of this module were reactive. The nightly restock agent from the last lesson was the exception. It started on a schedule and not on a request so it already had a little of the proactive style.

### 1.2 What Is a Proactive Agent?

A proactive agent starts work without being asked. It checks data on a schedule or watches a stream of events. When it notices a pattern or predicts a problem it acts or raises a warning early.

### 1.3 Why Both Exist

Reactive agents are simple and cheap because they run only when needed. Proactive agents catch problems earlier but they run more often and can become noisy. Good systems pick the right style for each job.

> 💡 **Think of It Like This**
> 
> Think of two ways to look after your health. In the first you visit a doctor only when you fall sick with a high fever. The doctor treats you well but you already lost three days of work.
> 
> In the second you get a full body check up every year. The report shows your sugar level rising slowly. Your doctor suggests small changes now so you never reach the stage of falling ill.
> 
> **The first doctor is reactive and treats the problem after it arrives. The yearly check up is proactive and catches it while it is still small.**

---

## 2. A Real Story: The Filling Disk

Servers running out of disk space is one of the most common causes of late night outages. It is also a problem that gives warning signs hours in advance.

### 2.1 The Problem

A payments startup in Pune runs its transaction service on a few cloud servers. One Tuesday a new feature starts writing much more log data than before. The disk on the main server begins to fill up by about 2 percent every hour. At 90 percent the server slows down and payments start to fail. Rahul is the on call engineer this week.

### 2.2 Two Agents Same Tools

The team has two agents to compare. Both can read disk usage and clean up old logs. One is reactive and runs only when the 90 percent alert fires. The other is proactive and checks disk usage every hour.

![The reactive agent waiting for the 11 PM alert while payments slow down and the proactive agent predicting the problem at 2 PM and cleaning up in office hours](../images/aad-reactive-vs-proactive-agents/disk-compare.png)

*Both agents could fix the disk. Only the proactive one fixed it before customers noticed.*

### 2.3 How the Day Played Out

Here is the same Tuesday hour by hour. Follow the disk usage line and notice when each agent would have stepped in.

![Disk usage climbing from 64 percent at 10 AM to 72 percent at 2 PM where the proactive agent acts and on to 90 percent at 11 PM where the reactive alert fires](../images/aad-reactive-vs-proactive-agents/timeline.png)

*The same day on one line. The proactive agent acted nine hours before the reactive alert would have fired.*

> 💡 **Step by Step**
> 
> - At every hour the proactive agent reads the disk usage. By 2 PM it has five readings from 64 to 72 percent.
> - It works out the growth rate. That is 8 points over 4 hours or 2 percent an hour.
> - It calculates the time left. The gap to 90 percent is 18 points. At 2 percent an hour that is about 9 hours.
> - Nine hours is inside its 12 hour warning window so it acts. It messages Rahul and cleans logs older than 7 days.
> - The reactive agent never sees any of these numbers. Had nobody acted it would have woken up only at 11 PM when the alert fired.

---

## 3. The Key Differences

The disk story shows each difference in a concrete way. Let us name them clearly.

- **What Starts the Agent:** A reactive agent starts on a trigger from outside. A proactive agent starts itself on a schedule or when its own checks find something. This is the core difference and everything else follows from it.
- **Timing:** A reactive agent works after the problem has appeared. A proactive agent works before the problem becomes serious. That time gap is often the difference between a small fix and a real outage.
- **Cost:** A reactive agent costs nothing while it waits. A proactive agent runs regularly even when everything is fine. If each check uses an LLM call that adds up quickly. Many teams keep the regular checks in plain code and bring in the LLM only for readings that seem unusual.
- **Noise:** A proactive agent that warns too often becomes noise. People start ignoring it. Good proactive agents warn only when a problem is both likely and close.

| Point | Reactive Agent | Proactive Agent |
|---|---|---|
| Starts when | A request or alert arrives | Its own schedule or checks find something |
| Works | After the problem appears | Before the problem grows |
| Cost while idle | Nothing | Regular checks |
| Main risk | Acting too late | Too many warnings or unwanted actions |
| Design effort | Low | Higher because it needs good rules for when to act |
| Example | A support agent that answers a customer | A monitor that fixes a filling disk early |

---

## 4. Triggers

Every agent needs something to start it. Knowing the usual triggers helps you decide how your agent should wake up.

### 4.1 The Four Common Triggers

![Four triggers that can start an agent. A user request and an event or alert for reactive agents and a schedule and a prediction from data for proactive agents](../images/aad-reactive-vs-proactive-agents/triggers.png)

*Four ways to wake an agent. The white ones are reactive. The blue ones are proactive.*

| Trigger | Style | Example |
|---|---|---|
| User request | Reactive | A customer asks where her order is |
| Event or alert | Reactive | A payment fails and a webhook reaches the agent |
| Schedule | Proactive | Every morning at 9 the agent reviews yesterday's failed orders |
| Prediction from data | Proactive | The agent sees that a disk will fill in 9 hours |

### 4.2 Mixing Reactive and Proactive

Most real systems use both. The proactive part watches and spots problems early. The reactive part handles requests and alerts as they arrive. The disk agent itself would also respond if an alert fired anyway. Proactive does not replace reactive. It adds a layer in front of it.

---

## 5. Designing a Proactive Agent Safely

A proactive agent acts when nobody asked. That makes it powerful and also a little risky. These rules keep it helpful.

- **Decide When to Act and When to Only Warn:** Use the act and ask and refuse rules from the last lesson. Cleaning old logs is low risk so the disk agent may act alone. Restarting the payment service is high risk so it should only warn Rahul and wait.
- **Set a Warning Window:** The disk agent warns only when the problem is less than 12 hours away. A problem a week away does not need a message today. A clear window stops the agent from crying wolf.
- **Keep Checks Cheap:** Reading a disk number every hour is a cheap plain code check. Calling an LLM every hour for every server would be expensive. Let plain code watch and let the LLM step in when a number crosses a line.

> **Golden Rule**
> 
> A proactive agent should speak only when it has something useful to say. Every needless warning makes people trust the next one less.

---

## 6. Build Both in Python

Here are both agents watching the same disk. The reactive agent does nothing until it receives an alert. The proactive agent reads the hourly numbers and works out how long is left. Both share the same cleanup tool.

### 6.1 The Full Code

```python
READINGS = [("10 AM", 64), ("11 AM", 66), ("12 PM", 68), ("1 PM", 70), ("2 PM", 72)]
LIMIT = 90
WARN_HOURS = 12


def clean_old_logs():
    return "Deleted logs older than 7 days and freed 18 percent of the disk"


def notify(message):
    return f"Message to on call engineer Rahul: {message}"


def reactive_agent(event):
    if event["type"] != "disk_alert":
        return "No alert yet. Doing nothing."
    return f"Alert at {event['time']} with disk at {event['usage']} percent. {clean_old_logs()}"


def proactive_agent(readings):
    first, last = readings[0][1], readings[-1][1]
    rate = (last - first) / (len(readings) - 1)
    if rate <= 0:
        return "Disk usage is stable. Nothing to do."
    hours_left = (LIMIT - last) / rate
    if hours_left > WARN_HOURS:
        return f"Disk will reach {LIMIT} percent in about {hours_left:.0f} hours. Checking again in an hour."
    message = notify(
        f"Disk is at {last} percent and growing {rate:.0f} percent an hour. "
        f"It will reach {LIMIT} percent in about {hours_left:.0f} hours."
    )
    return f"{message}\n    Action taken: {clean_old_logs()}"


if __name__ == "__main__":
    print("At 2 PM")
    print("  Reactive agent:", reactive_agent({"type": "none"}))
    print("  Proactive agent:", proactive_agent(READINGS))
    print()
    print("At 11 PM if nobody had acted")
    print("  Reactive agent:", reactive_agent({"type": "disk_alert", "time": "11 PM", "usage": 90}))
```

### 6.2 What You Will See

Save the file as `disk_agents.py` and run `python disk_agents.py`.

```text
At 2 PM
  Reactive agent: No alert yet. Doing nothing.
  Proactive agent: Message to on call engineer Rahul: Disk is at 72 percent and growing 2 percent an hour. It will reach 90 percent in about 9 hours.
    Action taken: Deleted logs older than 7 days and freed 18 percent of the disk

At 11 PM if nobody had acted
  Reactive agent: Alert at 11 PM with disk at 90 percent. Deleted logs older than 7 days and freed 18 percent of the disk
```

### 6.3 How the Code Works

1. **Shared tools.** `clean_old_logs` and `notify` are used by both agents. The tools are the same. Only the trigger differs.
2. **The reactive agent.** `reactive_agent` returns at once unless the event is a disk alert.
3. **The growth rate.** `proactive_agent` takes the first and last reading and divides by the number of hours between them.
4. **The time left.** It divides the gap to 90 percent by the growth rate. Here that is 18 divided by 2 which gives 9 hours.
5. **The warning window.** It acts only when the time left is 12 hours or less. Otherwise it waits for the next check.
6. **Where the LLM fits.** Here the action inside the warning branch is fixed so the file runs without an API key. In a real agent this is the only place where the LLM is called. It would read the latest log lines and decide what is safe to clean and what to tell Rahul. The hourly checks above it stay in plain code.

### 6.4 Try These Changes Yourself

1. Change the readings to grow by 1 percent an hour from 64 to 68. The time left becomes 22 hours so the agent should wait and check again.
2. Make all five readings 70. The agent should report that usage is stable.
3. Change `WARN_HOURS` to 6. With the original readings the agent should now wait because 9 hours is outside the window.

---

## 7. Where You See Each Style

Once you know the two styles you will notice them in tools you already use.

### 7.1 Everyday Examples

| Product Feature | Style | Why |
|---|---|---|
| A shopping app bot that answers when you ask about a refund | Reactive | Starts on your message |
| A calendar that reminds you to leave early because traffic is heavy | Proactive | Watches traffic and warns before you ask |
| A bank system that blocks a card after a suspicious payment | Reactive | Starts on the payment event |
| A sales tool that flags a big customer who has gone quiet for a month | Proactive | Scans accounts on a schedule |
| A server monitor that cleans up before the disk fills | Proactive | Predicts the problem from data |

---

## 8. Common Mistakes

Proactive agents bring new kinds of mistakes because they act without a request. Watch out for these.

### 8.1 Mistakes Teams Make

- Making a proactive agent warn about everything so people mute it within a week.
- Letting a proactive agent take high risk actions with nobody watching.
- Calling an LLM on every scheduled check and paying for thousands of calls that find nothing.
- Building only reactive agents for problems that clearly show warning signs hours ahead.
- Forgetting that a proactive agent still needs a reactive path when something slips past its checks.

> **Golden Rule**
> 
> Let cheap code watch all the time and wake the LLM only when the numbers say something is wrong.

---

## 9. Interview Questions

These questions often come up when the interview moves to monitoring or operations agents.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a reactive agent? | An agent that acts only when a request or event triggers it. |
| What is a proactive agent? | An agent that checks data on its own schedule and acts or warns before being asked. |
| Name four common triggers. | User requests and events or alerts for reactive agents. Schedules and predictions from data for proactive agents. |
| What is the main risk of a proactive agent? | Too many warnings or unwanted actions taken when nobody asked. |
| How do you keep a proactive agent cheap? | Run the regular checks in plain code and call the LLM only when something looks wrong. |

---

## 10. Quick Revision

Here are the ideas from this lesson that you should carry forward.

### 10.1 Points to Remember

- A reactive agent waits for a request or an alert.
- A proactive agent watches on a schedule and acts before being asked.
- Proactive agents catch problems early but cost more and can be noisy.
- Agents wake up on requests or events or schedules or predictions.
- Use a warning window and the act or ask rules to keep proactive agents useful.
- Most real systems combine both styles.

### 10.2 What Comes Next

Every agent so far has worked alone. In the next lesson **Single Agent vs Multi Agent Systems** you will see when one agent is enough and when a team of agents does better.

