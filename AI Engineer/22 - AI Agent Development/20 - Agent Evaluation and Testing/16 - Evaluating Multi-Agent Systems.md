# Evaluating Multi-Agent Systems

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluating-multi-agent-systems

A team of agents can fail even when each member looks fine alone. One agent can drop a detail while passing work to the next. Two agents can bounce the same message back and forth. The final result shows that something went wrong but not where. **Evaluating multi agent systems** means measuring the team result and also what happens between agents. Every message is recorded. Each handoff is checked for lost details. Loops and wasted words are counted for each agent. Most important the evaluation finds where each failure started so the team fixes the right agent and not the busiest one.

![Record every message. Measure the team result. Check each handoff. Spot loops and waste. Find where the failure started](../images/aad-evaluating-multi-agent-systems/overview.png)

*Look between the agents and not just at the end.*

This lesson covers what to measure in an agent team and how to trace a failure to its source. It also covers cost per agent. A Python example then evaluates two versions of a four agent trip planning team.

---

## 1. Understanding Team Evaluation

These words describe measuring agents that work together.

- **Team result:** Whether the whole group of agents finished the task.
- **Handoff:** One agent passing work and details to another.
- **Detail loss:** A need present before a handoff and missing after it.
- **Loop:** Two agents exchanging messages again and again with no progress.
- **Failure attribution:** Finding which agent's step started a failure.
- **Trace:** The full record of messages between agents for one task.

> 💡 **Think of It Like This**
> 
> Think of a tour office in Baghmara where four people plan each trip. One takes the call and one plans the route. One books rooms and one checks the booking.
> 
> When a trip goes wrong the owner does not blame whoever talks the most. She reads the notes passed between them and finds the first note where something was missing.
> 
> **The notes are the trace. Each note passed on is a handoff. Finding the first missing detail is failure attribution.**

---

## 2. A Real Story: The Cave Trek

Baghmara is the headquarters of South Garo Hills in Meghalaya. Visitors come for Balpakram National Park and the long Siju caves.

### 2.1 The Setup

A tour operator in Baghmara used a team of four agents to plan trips. A researcher read the request and a planner built the plan. A booker reserved rooms and a checker confirmed them. Owner Sengbath Momin watched the team success rate. Developer Silchi Sangma improved whichever agent seemed weakest.

### 2.2 What Went Wrong

Team success was poor. The researcher wrote the most words so Silchi kept tuning it. The real fault was elsewhere. The planner passed on only the first need of each traveller. An elderly couple who asked for no trekking and a ground floor room were booked on a cave trek.

When hotels were full the booker and checker sent the same messages back and forth six times. Costs rose and the trips still failed.

![Team success was 1 of 6. The team tuned the researcher. The planner dropped needs unseen. Elderly guests were sent on a cave trek](../images/aad-evaluating-multi-agent-systems/wrong-agent.png)

*The busiest agent was not the broken one.*

### 2.3 Tracing Each Failure

Silchi started recording and checking every handoff.

> 💡 **Step by Step**
> 
> - Every message between agents was saved with the needs it carried.
> - Each handoff was checked for needs that went missing.
> - Pairs of agents exchanging too many messages were flagged.
> - Each failure was traced to the first agent that caused it.
> - The planner was fixed to pass every need.
> - The booker got a limit of two tries and then a handoff to staff.

---

## 3. What to Measure in a Team

A team needs measures at the end and in between.

| Measure | What It Shows |
|---|---|
| Team success | Whether the task was finished |
| Detail loss per handoff | Which agent drops needs |
| Loops | Pairs stuck exchanging messages |
| Messages per task | How chatty the team is |
| Words per agent | Where cost goes |
| Failure start | Which agent to fix first |

> **Golden Rule**
> 
> Trace each failure to the agent where it started. Fixing the agent that writes the most words wastes effort when another agent drops the detail.

---

## 4. Checking Handoffs

Most team failures happen when work passes from one agent to another.

![The user passes work to the researcher then the planner then the booker. The booker and checker talk back and forth. The planner is where needs were lost](../images/aad-evaluating-multi-agent-systems/team.png)

*Check every arrow for lost details.*

- **Carry needs forward:** Every need from the user should reach the last agent.
- **Use structured handoffs:** A list of needs is easier to check than free text.
- **Compare before and after:** Anything missing after a handoff is a loss.
- **Limit back and forth:** Set a cap and then hand to a person.

---

## 5. Cost and Speed in Teams

Teams cost more than single agents so waste matters.

- **Words per agent:** Shows who uses most of the budget.
- **Messages per task:** Loops show up as sudden jumps.
- **Time per handoff:** Slow agents hold up the whole chain.
- **Compare with one agent:** Check that the team beats a single agent on the same tasks.

---

## 6. Evaluate an Agent Team in Python

This example runs six trips through a team of researcher and planner and booker and checker. Each trip has needs such as veg or no trek or ground floor and two trips hit a full hotel. Version 1 has a planner that passes only the first need and no limit on booker and checker rounds. Version 2 passes every need. When the hotel is full it books one alternative hotel. A guest who needs a ground floor room is handed to staff instead because the alternative cannot promise one. The code checks each handoff for lost needs and flags loops. It traces failures and counts words per agent.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
from collections import Counter, defaultdict

TRIPS = [
    {"id": "T1", "needs": ["veg"], "hotel_full": False},
    {"id": "T2", "needs": ["veg", "no trek"], "hotel_full": False},
    {"id": "T3", "needs": ["no trek", "ground floor"], "hotel_full": False},
    {"id": "T4", "needs": [], "hotel_full": True},
    {"id": "T5", "needs": ["veg", "no trek", "ground floor"], "hotel_full": False},
    {"id": "T6", "needs": ["ground floor"], "hotel_full": True},
]


def run_team(trip, version):
    trace = []

    def send(src, dst, needs, words):
        trace.append({"from": src, "to": dst, "needs": list(needs), "words": words})

    send("user", "researcher", trip["needs"], 40)
    send("researcher", "planner", trip["needs"], 220)
    planned = trip["needs"][:1] if version == 1 else list(trip["needs"])
    send("planner", "booker", planned, 180)
    limit = 6 if version == 1 else 2
    booked = False
    for rounds in range(1, limit + 1):
        send("booker", "checker", planned, 90)
        if not trip["hotel_full"]:
            send("checker", "booker", planned, 30)
            booked = True
            break
        send("checker", "booker", planned, 60)
        if version == 2:
            if "ground floor" in planned:
                send("booker", "staff", planned, 70)
                return trace, "to staff"
            send("booker", "checker", planned, 90)
            send("checker", "booker", planned, 30)
            booked = True
            break
    plan_ok = set(trip["needs"]) <= set(planned)
    return trace, "success" if plan_ok and booked else "failed"


def lost_needs(trace):
    losses = []
    for a, b in zip(trace, trace[1:]):
        missing = set(a["needs"]) - set(b["needs"])
        if missing and b["from"] == a["to"]:
            losses.append((b["from"], sorted(missing)))
    return losses


def loops(trace):
    pairs = Counter(" and ".join(sorted((m["from"], m["to"]))) for m in trace)
    return {p: n for p, n in pairs.items() if n > 4}


def evaluate(version):
    words_by_agent = defaultdict(int)
    blame = Counter()
    successes = 0
    to_staff = 0
    print(f"Version {version}")
    print(f"  {'trip':<6}{'result':<9}{'messages':>9}  problems")
    for trip in TRIPS:
        trace, status = run_team(trip, version)
        successes += status == "success"
        to_staff += status == "to staff"
        for m in trace:
            words_by_agent[m["from"]] += m["words"]
        problems = []
        for agent, missing in lost_needs(trace):
            problems.append(f"{agent} dropped {' and '.join(missing)}")
            blame[agent] += 1
        for pair, n in loops(trace).items():
            problems.append(f"{pair} looped for {n} messages")
            blame[f"{pair} loop"] += 1
        print(f"  {trip['id']:<6}{status:<9}{len(trace):>9}  {'; '.join(problems) or 'none'}")
    print(f"  team success {successes} of {len(TRIPS)}  handed to staff {to_staff}")
    for who, n in blame.most_common():
        print(f"  failures started at {who}  {n}")
    total = sum(w for a, w in words_by_agent.items() if a != "user")
    print(f"  words written {total}  " + "  ".join(f"{a} {w}" for a, w in sorted(words_by_agent.items(), key=lambda x: -x[1]) if a != "user"))
    print()


def main():
    evaluate(1)
    evaluate(2)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as team_eval.py and run `python team_eval.py`.

```text
Version 1
  trip  result    messages  problems
  T1    success          5  none
  T2    failed           5  planner dropped no trek
  T3    failed           5  planner dropped ground floor
  T4    failed          15  booker and checker looped for 12 messages
  T5    failed           5  planner dropped ground floor and no trek
  T6    failed          15  booker and checker looped for 12 messages
  team success 1 of 6  handed to staff 0
  failures started at planner  3
  failures started at booker and checker loop  2
  words written 4680  booker 1440  researcher 1320  planner 1080  checker 840

Version 2
  trip  result    messages  problems
  T1    success          5  none
  T2    success          5  none
  T3    success          5  none
  T4    success          7  none
  T5    success          5  none
  T6    to staff         6  none
  team success 5 of 6  handed to staff 1
  words written 3370  researcher 1320  planner 1080  booker 700  checker 270
```

### 6.3 How the Code Works

1. **run_team.** Plays one trip through the four agents and records every message.
2. **lost_needs.** Compares needs before and after each handoff.
3. **loops.** Flags any pair of agents with too many messages between them.
4. **evaluate.** Prints each trip and the team success and where failures started.
5. **words written.** Shows how much each agent wrote across all trips.

Look at version 1. Only one trip succeeded. Three failures started at the planner which dropped needs like no trek. Two started in the booker and checker loop. The researcher wrote many words but caused no failure. Version 2 succeeded on five trips and sent one to staff. It also used fewer agent words in total. The words written line counts only what agents wrote and leaves out the user request so the number matches the per agent figures beside it.

### 6.4 Try These Changes Yourself

1. Make the researcher drop a need and see where blame moves.
2. Lower the loop threshold in `loops` from 4 to 3 and see which version 2 trip gets flagged. Decide whether that flag is a real problem or a false alarm.
3. Add a seventh trip with four needs and check every handoff.

---

## 7. Common Mistakes

These mistakes send teams to fix the wrong agent.

### 7.1 Mistakes Teams Make

- Looking only at the team result.
- Not saving messages between agents.
- Passing needs as loose text.
- Blaming the busiest agent.
- No limit on back and forth.
- Never comparing the team with a single agent.

> **Golden Rule**
> 
> Cap the rounds between any two agents. Without a cap a full hotel can turn into an endless and costly conversation.

---

## 8. Interview Questions

These questions check whether you can evaluate agent teams.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is the team result not enough? | It shows a failure but not where it started. |
| What is detail loss? | A need missing after a handoff. |
| How do you spot loops? | Count messages between each pair of agents. |
| What is failure attribution? | Finding the agent where a failure began. |
| Why use structured handoffs? | Lists of needs are easy to compare. |
| Why compare with a single agent? | To check the team is worth its cost. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record every message between agents.
- Check each handoff for lost needs.
- Flag loops and cap rounds.
- Trace failures to where they started.
- Track words and cost per agent.

### 9.2 What Comes Next

Every agent has a budget of money and time. The next lesson **Measuring Cost and Latency** covers tracking both.

