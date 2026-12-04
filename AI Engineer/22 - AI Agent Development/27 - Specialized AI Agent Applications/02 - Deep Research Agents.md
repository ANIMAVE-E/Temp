# Deep Research Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-deep-research-agents

Some questions cannot be answered with a few searches. A cooperative planning exports needs facts about the product and farmers and buyers and rules and costs. A **deep research agent** works on such a question for many steps and writes a full report. It starts by writing an outline of sections the report must cover. It searches and follows leads found in each source to new queries. After each step it checks which sections are still empty and steers the next search toward them. It never repeats a query it has already run. It stops when every section is filled or a budget of searches or time or money runs out. The report cites sources and marks any section it could not fill.

![Write an outline. Search and follow leads. Check which sections are empty. Stop at the budget or when the outline is full. Produce a cited report with gaps marked](../images/aad-deep-research-agents/overview.png)

*Long research with a map and a limit.*

This lesson covers how deep research differs from quick research and what state the agent keeps. It also covers budgets and stopping rules. A Python example then researches turmeric exports with and without an outline and a budget.

---

## 1. Understanding Deep Research

These words describe research that runs for many steps.

- **Deep research agent:** An agent that runs many searches to write a full report.
- **Outline:** The sections the final report must cover.
- **Lead:** A new query suggested by something found in a source.
- **Frontier:** The queue of queries still waiting to run.
- **Gap check:** Finding outline sections that still have no facts.
- **Budget:** A limit on searches or time or cost for one task.

> 💡 **Think of It Like This**
> 
> Think of a student in Phulbani writing a project report on Kandhamal turmeric. Before going to the library she writes chapter headings on the first page.
> 
> Each book she reads points her to another book. She ticks a heading once she has notes for it. She skips books she has already read. When the library closes she submits what she has and writes still to find under empty headings.
> 
> **The chapter headings are the outline. Books pointing to books are leads. Closing time is the budget.**

---

## 2. A Real Story: The Endless Search

Phulbani is the headquarters of Kandhamal district in Odisha. Kandhamal turmeric is grown by tribal farmers in its hills and has a geographical indication tag.

### 2.1 The Setup

A turmeric growers cooperative in Phulbani wanted to sell abroad. Its secretary Bijay Kanhar asked for a report on markets and certification and costs. Developer Pritilata Mallick built an agent that searched and followed the most recent lead it found.

### 2.2 What Went Wrong

The agent kept following leads between two pages that pointed at each other. It ran the same searches again and again for three hours because nobody had set a limit on it. The model bill for that one report was larger than a month of normal use.

The report it finally gave covered the origin and the farmers. It said nothing on export markets or certification or cost.

![The agent followed one lead. The same pages were searched again. It ran for hours with no limit. The report was missing three sections](../images/aad-deep-research-agents/spiral.png)

*No outline and no budget.*

### 2.3 Research With a Map

Pritilata gave the agent an outline and limits.

> 💡 **Step by Step**
> 
> - The agent first wrote five sections the report needed.
> - Leads went into a queue instead of being followed blindly.
> - Queries already run were skipped.
> - After each search the agent listed sections still empty.
> - A budget of eight searches capped each report.
> - Empty sections were marked as gaps in the final report.

---

## 3. State a Deep Research Agent Keeps

Long tasks need a clear record of progress.

![Deep research state holds outline sections and a queue of queries and the queries already run and notes with sources](../images/aad-deep-research-agents/state.png)

*Four things to save between steps.*

| Item | Why It Matters |
|---|---|
| Outline | Shows what is still missing |
| Frontier queue | Keeps leads in a fair order |
| Seen queries | Stops repeats and loops |
| Notes with sources | Feeds the report and citations |
| Budget used | Tells the agent when to stop |

> **Golden Rule**
> 
> Save this state outside the model as the task runs. A long research task should survive a crash and resume where it stopped.

---

## 4. Quick Research and Deep Research

The two kinds suit different questions.

| Point | Quick Research | Deep Research |
|---|---|---|
| Question | One fact or a short answer | A broad topic |
| Steps | A few searches | Dozens of searches |
| Output | A short cited answer | A report with sections |
| Time | Seconds | Minutes or longer |
| Control | Simple | Outline and budget and stop rules |

### 4.1 How Production Systems Do It

Deep research is now a product feature. OpenAI and Google Gemini and Anthropic's Claude all offer a research mode that works for several minutes and returns a long cited report. Anthropic has published an engineering write up of its multi agent research system. A lead agent writes the plan and starts several sub agents in parallel. Each sub agent searches one part of the topic with its own context window and sends back short notes. The lead agent then writes the report from those notes.

Three ideas from these systems carry over to your own builds.

- **Parallel sections:** Outline sections that do not depend on each other can be researched at the same time, which cuts the wall clock time a lot.
- **Notes instead of pages:** Raw pages fill the context window fast. Each step should keep a short summary with sources and drop the full page text.
- **Checkpoints:** The outline and queue and notes are saved after each step in a database or a framework checkpointer such as the one in LangGraph, so a crash or a pause for user input does not lose an hour of work.

Parallel sub agents use many more tokens than one agent working alone. That is why the budget rules in the next section matter even more for deep research.

---

## 5. Stopping Rules

Long research must know when to stop.

- **Outline covered:** Every section has facts with sources.
- **Budget spent:** Searches or tokens or minutes have run out.
- **No new facts:** Several searches in a row added nothing.
- **Frontier empty:** No leads are left to follow.
- **User stop:** The person asks for the report now.

---

## 6. Deep Research in Python

This example researches Kandhamal turmeric exports over a small search index. Each result gives facts and leads to other queries. The naive loop follows the last lead each time and runs thirty searches. The deep research agent keeps an outline and a queue and a set of seen queries. It checks gaps after each search and stops once the outline is full or eight searches are used.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The facts in the index are sample text with made up source labels.

```python
from collections import deque

INDEX = {
    "kandhamal turmeric": {
        "facts": {"origin": "Kandhamal turmeric has a GI tag since 2019 [S1]"},
        "leads": ["turmeric export markets", "kandhamal turmeric farmers"],
    },
    "turmeric export markets": {
        "facts": {"markets": "Main buyers are the Middle East and the US [S2]"},
        "leads": ["organic certification turmeric", "turmeric export markets"],
    },
    "kandhamal turmeric farmers": {
        "facts": {"supply": "About 60000 tribal families grow it mostly without chemicals [S3]"},
        "leads": ["kandhamal turmeric"],
    },
    "organic certification turmeric": {
        "facts": {"rules": "Export as organic needs NPOP certification [S4]"},
        "leads": ["npop certification cost"],
    },
    "npop certification cost": {
        "facts": {"cost": "Group certification for a cooperative costs far less per farmer [S5]"},
        "leads": [],
    },
}

OUTLINE = ["origin", "supply", "markets", "rules", "cost"]


def search(query):
    return INDEX.get(query, {"facts": {}, "leads": []})


def naive_research(start, max_steps=30):
    found = {}
    query = start
    steps = 0
    for steps in range(1, max_steps + 1):
        result = search(query)
        found.update(result["facts"])
        if result["leads"]:
            query = result["leads"][-1]
        if len(found) == len(OUTLINE):
            break
    return found, steps


def deep_research(start, budget=8):
    found = {}
    frontier = deque([start])
    seen = set()
    log = []
    while frontier and len(seen) < budget:
        query = frontier.popleft()
        if query in seen:
            log.append(f"skip repeat '{query}'")
            continue
        seen.add(query)
        result = search(query)
        new = [k for k in result["facts"] if k not in found]
        found.update(result["facts"])
        gaps = [s for s in OUTLINE if s not in found]
        log.append(f"search {len(seen)}: '{query}' new {new} gaps {gaps}")
        if not gaps:
            log.append("outline covered so stop")
            break
        for lead in result["leads"]:
            if lead not in seen:
                frontier.append(lead)
    return found, len(seen), log


def report(found):
    lines = []
    for section in OUTLINE:
        lines.append(f"  {section:<8} {found.get(section, 'GAP not found')}")
    return lines


def main():
    start = "kandhamal turmeric"
    found, steps = naive_research(start)
    print(f"Naive loop: {steps} searches  sections covered {len(found)} of {len(OUTLINE)}")
    for line in report(found):
        print(line)
    print()
    found, steps, log = deep_research(start)
    print(f"Deep research: {steps} searches  sections covered {len(found)} of {len(OUTLINE)}")
    for line in log:
        print("  " + line)
    print()
    print("Report")
    for line in report(found):
        print(line)


main()
```

### 6.2 What You Will See

Save the file as deep_research.py and run `python deep_research.py`.

```text
Naive loop: 30 searches  sections covered 2 of 5
  origin   Kandhamal turmeric has a GI tag since 2019 [S1]
  supply   About 60000 tribal families grow it mostly without chemicals [S3]
  markets  GAP not found
  rules    GAP not found
  cost     GAP not found

Deep research: 5 searches  sections covered 5 of 5
  search 1: 'kandhamal turmeric' new ['origin'] gaps ['supply', 'markets', 'rules', 'cost']
  search 2: 'turmeric export markets' new ['markets'] gaps ['supply', 'rules', 'cost']
  search 3: 'kandhamal turmeric farmers' new ['supply'] gaps ['rules', 'cost']
  search 4: 'organic certification turmeric' new ['rules'] gaps ['cost']
  search 5: 'npop certification cost' new ['cost'] gaps []
  outline covered so stop

Report
  origin   Kandhamal turmeric has a GI tag since 2019 [S1]
  supply   About 60000 tribal families grow it mostly without chemicals [S3]
  markets  Main buyers are the Middle East and the US [S2]
  rules    Export as organic needs NPOP certification [S4]
  cost     Group certification for a cooperative costs far less per farmer [S5]
```

### 6.3 How the Code Works

1. **INDEX.** Each query returns facts for outline sections and leads to new queries.
2. **naive_research.** Follows the last lead every time up to thirty searches.
3. **deep_research.** Uses a queue and skips seen queries and checks gaps after each search.
4. **OUTLINE.** The five sections the report must fill.
5. **report.** Prints each section or marks it as a gap.

Look at the naive loop. It bounced between two pages for thirty searches and filled only two sections. The deep research agent filled all five sections in five searches and stopped as soon as no gaps were left.

### 6.4 Try These Changes Yourself

1. Set the budget to three and see which sections become gaps.
2. Remove the lead to the cost page and check the report.
3. Stop when two searches in a row add no new facts.

---

## 7. Common Mistakes

These mistakes make deep research slow and costly and incomplete.

### 7.1 Mistakes Teams Make

- No outline so the agent cannot tell what is missing.
- Following leads with no queue or order.
- Running the same query many times.
- No budget on searches or cost.
- Hiding sections it could not fill.
- Keeping all state only inside the prompt.

> **Golden Rule**
> 
> Give every deep research task a budget. Without one a single report can cost more than weeks of normal use.

---

## 8. Interview Questions

These questions check whether you understand deep research agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a deep research agent? | An agent that runs many searches over many steps and writes a full cited report. |
| Why start with an outline? | To know which sections are still empty. |
| What is the frontier? | The queue of queries waiting to run. |
| How are loops prevented? | Skip queries already run. |
| Name two stopping rules. | Outline covered and budget spent. |
| What should the report say about gaps? | Mark them clearly instead of guessing. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Start with an outline.
- Queue leads and skip repeats.
- Check gaps after every step.
- Set a budget and stopping rules.
- Cite facts and mark gaps in the report.

### 9.2 What Comes Next

Agents also talk to customers every day. The next lesson **Customer Support Agents** covers agents that answer and resolve customer issues.

