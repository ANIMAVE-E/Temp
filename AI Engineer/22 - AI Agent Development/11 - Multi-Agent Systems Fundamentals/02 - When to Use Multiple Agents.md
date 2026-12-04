# When to Use Multiple Agents

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-when-to-use-multiple-agents

Knowing how multi-agent systems work is the easy part. Knowing when to build one is harder. Teams often split an agent because the idea sounds advanced and then pay for it in slower replies and bigger bills. The honest answer for most jobs is that one agent is enough. Multiple agents help in a few clear cases. There are too many look alike tools or the prompts pull in different directions. Sometimes parts of the job can run at the same time. Sometimes data has to stay apart. This lesson gives you a test for each of them.

![The decision path. A job for an agent reaches a check on whether you can name the problem. With no named problem you keep one agent. With one you try a cheaper fix first. When that works you keep one agent and when it fails you split and measure](../images/aad-when-to-use-multiple-agents/overview.png)

*No named problem means no split. A cheaper fix comes before a split.*

You will learn the reasons that justify a split and the cheaper fixes to try first. You will also see the cases where a team of agents makes things worse. A Python example then scores three jobs and estimates their cost both ways.

---

## 1. Understanding the Decision

These words describe what you weigh when deciding.

- **Named problem:** A specific failure you can point to in logs or tests.
- **Look alike tools:** Tools with descriptions so close that a model mixes them up.
- **Prompt clash:** Instructions for one job that harm another job in the same prompt.
- **Parallel parts:** Pieces of work that do not depend on each other.
- **Data wall:** A rule that some data must not reach some part of the system.
- **Overhead:** The extra calls and time that coordination adds.

> 💡 **Think of It Like This**
> 
> Think of a shop in Ambala that makes laboratory glassware. The owner can pack a box of ten beakers on his own. Hiring a receiver and a packer and a labeller and a checker for that one box would only slow it down.
> 
> A big college order is different. It needs a price and a stock check and a test certificate all by Friday. Three people can work on those at once and the pricing sheet stays with the accountant.
> 
> **The small box is a job for one agent. The college order has parallel parts and a data wall. That is where a team earns its cost.**

---

## 2. A Real Story: Five Agents for One Question

Ambala is called the Science City of India because of its many makers of scientific instruments. Colleges and labs across the country buy from them.

### 2.1 The Setup

A scientific instruments maker in Ambala had a catalogue assistant on its website. Sales head Tarun Chawla was happy with it. One agent searched the catalogue and answered in about three seconds. Developer Mansi Sehgal had built it in two weeks.

### 2.2 What Went Wrong

After a conference a consultant told Tarun that modern systems use many agents. Mansi was asked to split the assistant into five. A greeter passed each message to a classifier. Then came a search agent and a writer and a checker. Every question went through all five.

Replies went from 3 seconds to 14 seconds. The monthly bill grew five times. The share of right answers stayed exactly where it was because nothing about the job had changed. Buyers on phones stopped waiting for a reply.

![Two rows. A team of five passes through greeter then classifier then search then writer then checker and takes 14 seconds. One agent searches then answers in 3 seconds](../images/aad-when-to-use-multiple-agents/five-agents.png)

*Five agents gave the same answers more slowly. No problem had been named.*

### 2.3 Splitting Only Where It Paid

Mansi went back to the logs and asked which jobs really had a problem.

> 💡 **Step by Step**
> 
> - She merged the catalogue assistant back into one agent.
> - Service tickets were mixing up four similar tools. Merging those tools fixed it with no new agent.
> - Tender responses had three sections that could run together.
> - Pricing data had to stay hidden from the other sections.
> - Only the tender job got a team. She measured it against the old process before keeping it.

---

## 3. Good Reasons to Split

Each reason below is something you can observe. If none of them applies you do not need another agent.

| Reason | Sign in Your System | Example |
|---|---|---|
| Tools look alike | Wrong tool picked in logs and more tools make it worse | Domestic and export versions of each tool |
| Prompts clash | Fixing one job breaks another | A careful legal tone and a quick sales tone |
| Parts run together | Sections do not depend on each other | Three sections of a tender |
| Data must stay apart | Some text must never reach some steps | Private margins and shared product data |
| Different owners | Separate teams maintain separate parts | Finance owns one agent and support owns another |

> **Golden Rule**
> 
> Split only for a problem you can show in logs or tests. An idea that sounds good is not a reason.

---

## 4. Cheaper Fixes to Try First

Many problems that look like a need for more agents have simpler answers.

| Problem | Try This First |
|---|---|
| Too many tools | Merge tools or write clearer descriptions |
| Prompt too long | Move rules into a lookup tool or into code |
| Slow tool calls | Let one agent call several tools at the same time |
| Different kinds of questions | A simple code route to different prompts |
| Fixed sequence of steps | A plain workflow from the earlier module **Agentic Workflows and Orchestration** |

Each of these adds less overhead than a new agent. If the problem remains after a fair try you have a real reason to split.

---

## 5. When a Team Makes Things Worse

Some jobs get worse with more agents. Watch for these signs.

- **Tightly linked steps:** When each step needs everything the last step saw the split only loses context.
- **Quick replies needed:** Voice and chat users feel every extra call.
- **Simple jobs:** A job of two or three steps gives agents nothing to divide.
- **Small volume:** A rare job may not justify the extra testing.

Real teams have written about this trade openly. Anthropic shared in 2025 how it built the multi-agent research feature of Claude. A lead agent sends several sub agents to search different angles at the same time. It reported that this design beat a single agent on broad research questions. It also reported that the multi-agent runs used about fifteen times the tokens of a normal chat. Their advice was to use it for valuable tasks with many independent parts.

Cognition the team behind the Devin coding agent published a post the same year titled Don't Build Multi-Agents. Their point was that coding steps are tightly linked. When sub agents do not see each other's full context they make choices that clash. Both posts agree with the tests in this lesson. Independent parts favour a team. Tightly linked steps favour one agent.

A good split looks like the tender job below. Its sections are independent and one holds private data.

![A tender team. A tender document reaches a lead that splits the sections. It sends them to a technical agent with product data and a pricing agent with private margins and a papers agent with certificates. All lead to the lead joining one response](../images/aad-when-to-use-multiple-agents/tender-team.png)

*Three independent sections with one data wall. This is a job a team can earn.*

---

## 6. Score Three Jobs in Python

This example checks three jobs for reasons to split. It estimates calls and time and cost for one agent and for a team. It then prints a verdict for each job.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. The numbers per call are rough figures for the example.

```python
SECONDS_PER_CALL = 1.5
RUPEES_PER_CALL = 0.4

CASES = [
    {"job": "catalogue questions", "calls": 2, "agents": 5, "parallel": False,
     "look_alike_tools": 0, "prompt_clash": False, "private_data": False, "cheap_fix": None},
    {"job": "service tickets", "calls": 4, "agents": 3, "parallel": False,
     "look_alike_tools": 4, "prompt_clash": False, "private_data": False, "cheap_fix": "merge the look alike tools"},
    {"job": "tender response", "calls": 12, "agents": 3, "parallel": True,
     "look_alike_tools": 0, "prompt_clash": True, "private_data": True, "cheap_fix": None},
]


def reasons(case):
    found = []
    if case["look_alike_tools"] >= 3:
        found.append("tools look alike")
    if case["prompt_clash"]:
        found.append("prompts clash")
    if case["parallel"]:
        found.append("parts can run together")
    if case["private_data"]:
        found.append("data must stay apart")
    return found


def one_agent(case):
    calls = case["calls"]
    return calls, calls * SECONDS_PER_CALL


def team(case):
    calls = case["calls"] + case["agents"]
    if case["parallel"]:
        longest = case["calls"] / case["agents"]
        seconds = (longest + 2) * SECONDS_PER_CALL
    else:
        seconds = calls * SECONDS_PER_CALL
    return calls, seconds


def verdict(case, found, single_seconds, team_seconds):
    if not found:
        return "keep one agent because no problem can be named"
    if case["cheap_fix"]:
        return f"keep one agent and first try this: {case['cheap_fix']}"
    return f"split into {case['agents']} agents and measure the result"


for case in CASES:
    found = reasons(case)
    c1, s1 = one_agent(case)
    c2, s2 = team(case)
    print(case["job"])
    print(f"  reasons to split  {', '.join(found) or 'none'}")
    print(f"  one agent         {c1:>2} calls  {s1:>5.1f} s  Rs {c1 * RUPEES_PER_CALL:.2f}")
    print(f"  team of {case['agents']}         {c2:>2} calls  {s2:>5.1f} s  Rs {c2 * RUPEES_PER_CALL:.2f}")
    print(f"  verdict           {verdict(case, found, s1, s2)}")
    print()
```

### 6.2 What You Will See

Save the file as split_or_not.py and run `python split_or_not.py`.

```text
catalogue questions
  reasons to split  none
  one agent          2 calls    3.0 s  Rs 0.80
  team of 5          7 calls   10.5 s  Rs 2.80
  verdict           keep one agent because no problem can be named

service tickets
  reasons to split  tools look alike
  one agent          4 calls    6.0 s  Rs 1.60
  team of 3          7 calls   10.5 s  Rs 2.80
  verdict           keep one agent and first try this: merge the look alike tools

tender response
  reasons to split  prompts clash, parts can run together, data must stay apart
  one agent         12 calls   18.0 s  Rs 4.80
  team of 3         15 calls    9.0 s  Rs 6.00
  verdict           split into 3 agents and measure the result
```

### 6.3 How the Code Works

1. **CASES.** Three jobs described by their calls and problems.
2. **reasons.** Turns the signs into a list of named reasons.
3. **one_agent and team.** Estimate calls and seconds. A team adds one call per agent for coordination. When parts run together the time is the longest share plus two rounds for the supervisor to hand out the work and merge the answers. Otherwise every call waits for the one before it.
4. **verdict.** No reason keeps one agent. A cheaper fix comes before any split.

Look at the tender response. The team uses more calls and costs more. It still finishes in half the time because the sections run together. The catalogue job gets slower and costlier with nothing gained.

### 6.4 Try These Changes Yourself

1. Set parallel to False for the tender and see how the team's time changes.
2. Add a voice support job where replies must take under two seconds.
3. Add a rule that drops the split when the team costs over three times as much.

---

## 7. Common Mistakes

These mistakes come from treating more agents as more progress.

### 7.1 Mistakes Teams Make

- Splitting because a talk or a blog made it sound modern.
- Skipping the cheaper fixes for tools and prompts.
- Never measuring the old setup before the change.
- Sending every question through every agent.
- Forgetting that each new agent needs its own tests.
- Keeping a split that did not improve any number.

> **Golden Rule**
> 
> Run the split and the old setup on the same questions. Remove the split if no number improved.

---

## 8. Interview Questions

These questions check whether you can decide and defend it.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When should you use multiple agents? | When a named problem remains after cheaper fixes. |
| What are good reasons to split? | Look alike tools and clashing prompts and parallel parts and data walls. |
| What should you try before splitting? | Clearer tools and shorter prompts and parallel tool calls and code routing. |
| When does a team make things worse? | For simple jobs or tightly linked steps or quick replies. |
| Does a team always cost more? | Yes in calls. It can still save time when parts run together. |
| How do you know a split worked? | It beats the earlier design on a measured number. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One agent is the right answer for most jobs.
- Split only for a problem you can name.
- Try cheaper fixes for tools and prompts first.
- Parallel parts and data walls are the strongest reasons.
- Measure against the old setup and undo a split that does not help.

### 9.2 What Comes Next

Once you have decided to split you still need to know how the two designs differ. The next lesson **Single-Agent vs Multi-Agent Architecture** compares them side by side.

