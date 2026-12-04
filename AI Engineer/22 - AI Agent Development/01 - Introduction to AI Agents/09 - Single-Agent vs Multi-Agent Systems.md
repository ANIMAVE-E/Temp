# Single-Agent vs Multi-Agent Systems

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-single-agent-vs-multi-agent-systems

So far every agent in this course has been a single agent. One model with one set of instructions and one list of tools. Many tasks are best handled exactly like that. But some tasks are big enough that one agent starts to struggle. That is when teams of agents start to make sense.

![A single agent with all tools and all context next to a team of agents where a supervisor splits work between a research agent and a writer agent and a checker agent](../images/aad-single-agent-vs-multi-agent-systems/overview.png)

*One agent doing everything versus a small team where each agent has one job.*

In this lesson you will see both on the same job. You will learn what a team of agents gains and what it costs and how to choose.

---

## 1. Understanding Single and Multi Agent Systems

The idea is simple. The hard part is knowing when the extra complexity is worth it.

### 1.1 What Is a Single Agent System?

A single agent system has one agent loop. One model reads one set of instructions and can call every tool the system has. All results go into the same memory. Every agent you built so far in this module was a single agent.

### 1.2 What Is a Multi Agent System?

This kind of system splits the work between several agents. Each agent has its own instructions and its own tools and its own memory. Some way of coordinating them sits on top. Often one agent acts as a supervisor that hands out work and collects results.

### 1.3 Why Split the Work?

A single agent with too many jobs has three problems. Its context keeps growing with notes from every subtask. It has so many tools that it picks the wrong one more often. It can only do one thing at a time. Splitting the work into focused agents helps with all three.

> 💡 **Think of It Like This**
> 
> Think of a wedding in a big Indian family. One person could try to handle the caterer and the decorator and the guest list and the band and the travel for relatives. That person would be overloaded and things would slip.
> 
> So families split the work. One cousin handles food. Another handles guests. An uncle takes care of travel. One elder keeps an eye on everyone and decides when there is a clash. More people means more phone calls and some confusion but the wedding gets done on time.
> 
> **The elder is the supervisor agent. The cousins are specialist agents. More hands make big jobs faster but they also need coordination.**

---

## 2. A Real Story: Placement Week

A college placement cell is a good example because the work is large and splits naturally by company.

### 2.1 The Problem

Prof Anjali Rao runs the placement cell at an engineering college in Bhopal. Eight companies are coming to campus next week. Students want a short brief on each one. What does the company do? What is in the news about it? What did seniors face in last year's interviews? What salary did it offer? Each brief needs three lookups.

### 2.2 Attempt One: A Single Agent

Her student volunteer Tanmay first builds one agent with all three tools. It works company by company. By the sixth company its context is full of notes from the first five. Once it even mixes up the interview rounds of two companies. The whole run takes about fifty seconds.

### 2.3 Attempt Two: A Team of Agents

Tanmay then builds a small team. A supervisor splits the eight companies among four researcher agents. Each researcher handles only two companies. A writer agent turns their notes into briefs. A checker compares each brief against the notes before it goes to students.

![A supervisor splitting 8 companies across 4 researchers whose notes go to a writer and then a red checker before 8 briefs reach students](../images/aad-single-agent-vs-multi-agent-systems/placement-team.png)

*The placement team. Four researchers work at the same time. A red checker guards the final briefs.*

Tanmay ran both versions on the same eight companies and wrote down the numbers. The team finished much sooner and each researcher read far less text. It also made more model calls in total.

![Comparison of a single agent taking 25 calls and 50 seconds with a 13000 token context and a multi agent team taking 31 calls and 20 seconds with a 4000 token largest context](../images/aad-single-agent-vs-multi-agent-systems/team-compare.png)

*The same job done both ways. The team was faster and more focused but used more calls.*

> 💡 **Step by Step**
> 
> - The supervisor reads the list of eight companies and gives two to each researcher.
> - All four researchers run at the same time. Each one calls the news and senior feedback and salary tools for its two companies.
> - Each researcher sends back a short summary instead of its full notes.
> - The writer reads the four summaries and writes eight briefs in the same format.
> - The checker compares each brief with the summaries and flags anything that does not match.

---

## 3. What a Team Gains

The placement story shows three clear gains. Each one solves a specific problem of the single agent.

- **Focused Context:** Each researcher sees notes only about its own two companies. Its largest context is about 4,000 tokens instead of 13,000. A smaller and cleaner context means fewer mix ups. This is often the biggest reason teams split work.
- **Work in Parallel:** The four researchers run at the same time. The single agent had to do 24 lookups in a row. The team finishes in about 20 seconds instead of 50.
- **Specialisation:** Each agent gets instructions and tools for one job. The writer knows the brief format by heart. The checker has a single job to compare facts. Simple focused instructions are easier for a model to follow than one long prompt that covers everything.

---

## 4. What a Team Costs

Every gain comes with a price. Ignoring these costs is the most common mistake in multi agent design.

### 4.1 More LLM Calls

The team made 31 LLM calls against 25 for the single agent. The supervisor and the summaries and the writer all add calls. More calls mean more money.

Real systems show the same pattern at a larger scale. In June 2025 Anthropic shared how it built its multi agent research feature. Its multi agent setup did about 90 percent better than a single agent on its internal research tests. It also used about 15 times more tokens than a normal chat. The gain was real and so was the bill.

### 4.2 Coordination Problems

Agents can misunderstand each other. A researcher might summarise the wrong details. Two agents might repeat the same lookup. The supervisor might split work badly. Each handover is a new place where something can go wrong.

### 4.3 Harder Debugging

When a brief is wrong you must trace which agent introduced the error. With one agent there is one log. With six agents there are six logs and the messages between them. Good tracing becomes essential. The **Agent Observability and AgentOps** module covers tracing across teams of agents.

| Point | Single Agent | Multi Agent Team |
|---|---|---|
| Context per agent | Grows with every subtask | Small and focused |
| Speed on big tasks | Slow because work is in sequence | Fast because work runs in parallel |
| LLM calls | Fewer | More |
| Design effort | Low | High |
| Debugging | One log | Many logs and handovers |
| Best for | Most everyday tasks | Large tasks that split cleanly |

---

## 5. Common Team Shapes

Multi agent systems come in a few common shapes. The **Multi-Agent Systems Fundamentals** and **Advanced Multi-Agent Orchestration** modules build each one in detail. For now it is enough to recognise them.

### 5.1 Supervisor and Workers

One supervisor agent splits the task and hands parts to worker agents and then combines the results. The placement team uses this shape. It suits work that divides into similar pieces.

### 5.2 Handoff

![A front desk agent that understands a student question and hands it off to a fees agent or a placement agent or a hostel agent](../images/aad-single-agent-vs-multi-agent-systems/handoff.png)

*The handoff shape. The first agent decides who should handle the request and passes it on.*

Here the first agent does not split the work. It decides which specialist should take over and hands the whole conversation to that agent. A college help desk might send fee questions to a fees agent and placement questions to a placement agent.

### 5.3 Pipeline

Agents work one after another like an assembly line. One researches and the next writes and the last reviews. Each agent passes its output forward. It is simple to follow but gives no speed gain from parallel work.

---

## 6. When to Use Each

Most of the time a single agent is the right start. Move to a team only when you hit a clear limit.

### 6.1 Stay With a Single Agent When

- The task is small or medium and fits comfortably in one context.
- The steps depend closely on each other so they cannot run in parallel.
- Cost matters more than a few seconds of speed.
- You are building the first version and still learning the task.

### 6.2 Move to a Team When

- The task splits into many similar parts that do not depend on each other.
- One agent's context keeps overflowing or mixing up details.
- One agent needs so many tools that it keeps choosing the wrong one.
- Different parts need different permissions such as one agent that can read data and another that can send emails.

> **Golden Rule**
> 
> Start with one agent. Add a second agent only when you can name the exact problem it solves.

---

## 7. Compare Both in Python

This program does not call a real model. It counts the LLM calls and the time and the largest context for both designs on the placement job. These three numbers are what you should compare whenever you consider a team of agents.

### 7.1 The Full Code

```python
COMPANIES = [
    "Nimbus Tech", "Kaveri Systems", "Orbit Fintech", "Sahyadri Labs",
    "Ganga Analytics", "Deccan Cloud", "Indus Robotics", "Narmada Soft",
]
TOOLS_PER_COMPANY = ["search_news", "read_senior_feedback", "get_salary_data"]
BASE_TOKENS = 1000
NOTE_TOKENS = 500
SUMMARY_TOKENS = 600
SECONDS_PER_CALL = 2


def research(companies):
    context = BASE_TOKENS
    calls = 0
    for company in companies:
        for tool in TOOLS_PER_COMPANY:
            calls += 1
            context += NOTE_TOKENS
    return calls, context


def single_agent(companies):
    calls, context = research(companies)
    calls += 1
    return {"llm_calls": calls, "seconds": calls * SECONDS_PER_CALL, "largest_context": context}


def worker(companies):
    calls, context = research(companies)
    return {"calls": calls + 1, "largest_context": context}


def multi_agent(companies, workers=4):
    groups = [companies[i::workers] for i in range(workers)]
    results = [worker(group) for group in groups]
    writer_context = BASE_TOKENS + SUMMARY_TOKENS * workers
    supervisor_calls, writer_calls, checker_calls = 1, 1, 1
    calls = supervisor_calls + sum(r["calls"] for r in results) + writer_calls + checker_calls
    rounds = supervisor_calls + max(r["calls"] for r in results) + writer_calls + checker_calls
    largest = max([r["largest_context"] for r in results] + [writer_context])
    return {"llm_calls": calls, "seconds": rounds * SECONDS_PER_CALL, "largest_context": largest, "groups": groups}


if __name__ == "__main__":
    one = single_agent(COMPANIES)
    team = multi_agent(COMPANIES)
    print("Work split by the supervisor:")
    for number, group in enumerate(team["groups"], start=1):
        print(f"  Researcher {number}: {group}")
    print()
    print(f"{'':16}{'LLM calls':>10}{'Seconds':>10}{'Largest context':>18}")
    print(f"{'Single agent':16}{one['llm_calls']:>10}{one['seconds']:>10}{one['largest_context']:>18}")
    print(f"{'Multi agent':16}{team['llm_calls']:>10}{team['seconds']:>10}{team['largest_context']:>18}")
```

### 7.2 What You Will See

Save the file as `placement.py` and run `python placement.py`.

```text
Work split by the supervisor:
  Researcher 1: ['Nimbus Tech', 'Ganga Analytics']
  Researcher 2: ['Kaveri Systems', 'Deccan Cloud']
  Researcher 3: ['Orbit Fintech', 'Indus Robotics']
  Researcher 4: ['Sahyadri Labs', 'Narmada Soft']

                 LLM calls   Seconds   Largest context
Single agent            25        50             13000
Multi agent             31        20              4000
```

### 7.3 How the Code Works

1. **Shared research.** `research` counts one call per tool per company and adds 500 tokens of notes to the context after each call.
2. **The single agent.** `single_agent` researches all eight companies in one context and adds one final call to write the briefs.
3. **The split.** `multi_agent` gives every fourth company to the same researcher. That is what `companies[i::workers]` does.
4. **Counting the team calls.** The supervisor makes one call to split the work. Each researcher makes one call per tool and one more to write its summary. The writer and the checker add one call each. That gives 1 plus 28 plus 1 plus 1 which is 31.
5. **Rounds instead of calls.** Researchers run at the same time so the time depends on the slowest researcher and not on the total number of calls.
6. **The largest context.** It takes the biggest context of any researcher or the writer. That number shows how focused each agent stays.

### 7.4 Try These Changes Yourself

1. Run both designs with only the first two companies. The team should be no faster and should use nearly twice the calls. Small jobs do not need teams.
2. Use 8 researchers instead of 4. Calls rise to 35 and the writer's context grows because it reads more summaries.
3. Double `NOTE_TOKENS` and watch how much faster the single agent's context grows than the researchers' contexts.

---

## 8. Common Mistakes

Multi agent systems are exciting to build. That excitement leads to some predictable mistakes.

### 8.1 Mistakes Teams Make

- Building a team of five agents for a task one agent could finish.
- Ignoring the extra LLM calls until the monthly bill arrives.
- Passing full notes between agents instead of short summaries so contexts grow anyway.
- Giving every agent every tool which removes the benefit of specialisation.
- Having no way to trace a wrong answer back to the agent that caused it.

> **Golden Rule**
> 
> Every extra agent must earn its place. Measure speed and accuracy and cost before and after adding it.

---

## 9. Interview Questions

Multi agent design is a favourite topic in senior AI engineering interviews. Show that you understand both the gains and the costs.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a multi agent system? | Several agents with their own instructions and tools and memory working together on one task. |
| Why use multiple agents? | Focused context and parallel work and specialised instructions. |
| What is the main cost? | More LLM calls and coordination problems and harder debugging. |
| Name three common shapes. | Supervisor with workers. Handoff between specialists. Pipeline of agents in sequence. |
| When would you avoid a multi agent design? | When the task is small or its steps depend tightly on each other. |

---

## 10. Quick Revision

Here is everything from this lesson in a few short points.

### 10.1 Points to Remember

- A single agent has one loop and one context and all the tools.
- A team of agents splits work so each one stays focused.
- Teams gain smaller contexts and parallel speed and specialisation.
- Teams cost more calls and need coordination and careful tracing.
- Supervisor and handoff and pipeline are the common shapes.
- Start with one agent and add more only to fix a named problem.

### 10.2 What Comes Next

You now know the main kinds of agents. In the next lesson **Real World Applications of AI Agents** you will see where agents are actually being used today and what they do well.

