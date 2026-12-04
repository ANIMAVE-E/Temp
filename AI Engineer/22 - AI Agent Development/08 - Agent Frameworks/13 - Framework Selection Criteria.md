# Framework Selection Criteria

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-framework-selection-criteria

Choosing an agent framework often happens by accident. Someone watches a good demo or a friend's team uses a certain library and the decision is made. Months later the team finds the framework is weak at exactly what their project needs. A better way is to write down what the project must have and what it would like. Then score each framework against that list and check the result with a short pilot. The same frameworks can win or lose depending on the project.

![Project needs go through a must haves check. Frameworks that fail are dropped. The rest get a weighted score and the team checks that the winner holds when weights move. A two week pilot follows before choosing and recording why](../images/aad-framework-selection-criteria/overview.png)

*Filter by must haves first. Then score and check and pilot before you choose.*

This lesson gives you a practical way to choose a framework. You will learn which criteria matter and why must haves come before scores. You will also learn how to test whether a choice is stable. At the end you will run a Python scorecard on three real projects and see three different winners.

---

## 1. Understanding Selection Criteria

These words help keep a framework decision honest.

- **Criterion:** One thing you judge a framework on such as resume after restart.
- **Must have:** A criterion a framework has to meet or it is dropped at once.
- **Weight:** How much a criterion matters for this project. Higher weight means it counts more.
- **Score:** How well a framework does on a criterion. In the code it runs from 1 to 5. A yes or no fact such as .NET support is stored as 1 or 0.
- **Sensitivity check:** Nudging the weights to see whether the winner changes.
- **Pilot:** A short build of a real slice of the project with the chosen framework.

> 💡 **Think of It Like This**
> 
> Think of parents in Aizawl choosing a school. Some things are not up for debate. The school must be within reach every day and teach in the language the child needs. Schools that fail these are crossed off first.
> 
> Among the rest they weigh teachers and fees and sports and give each a score. Before deciding they visit the school for a day and talk to other parents.
> 
> **Distance and language are must haves. Teachers and fees and sports are weighted criteria. The visit is the pilot. Asking whether a small change in priorities would change the choice is the sensitivity check.**

---

## 2. A Real Story: The Framework Chosen From a Video

Cooperative banks in Mizoram serve farmers and small traders across the hills. Loan applications often wait days for an officer to visit and verify.

### 2.1 The Setup

A cooperative bank in Aizawl planned an agent to handle loan applications from start to finish. Applications wait for documents and for field officers. Loans above a set amount need a branch manager's approval. The IT team had four people who knew Python well.

### 2.2 What Went Wrong

One developer had watched a popular video of a role based crew writing a report. The team chose that framework without listing their needs. Approvals and resume after restart had to be built by hand on top of it. Applications waiting for officers were lost whenever the server restarted. After three months team lead Lalrinpuii asked what the project really needed and nobody had written it down.

![Comparison of two ways to choose. Picked from a video chose a role based crew for a long running loan flow so approvals and resume were built by hand and waiting applications were lost on restarts after three months of work. Picked with a scorecard made durable resume and approval must haves and dropped frameworks that missed them and set weights from the project and ran a short pilot](../images/aad-framework-selection-criteria/pick-compare.png)

*No framework is best for everything. The right one depends on what the project must have.*

### 2.3 A Scorecard

The team built a scorecard and used it for the loan agent and two other projects.

> 💡 **Step by Step**
> 
> - List the criteria that matter. Step control and durable resume and human approval plus quick start and team knowledge.
> - Score each framework from 1 to 5 on each criterion using the probe and tiny tests from the last lesson.
> - For the loan agent mark durable resume and approval as must haves at 4 or more.
> - Two frameworks are dropped by the must haves before any weighting.
> - Weight the rest by the loan project's needs. LangGraph scores highest.
> - Nudge every weight up and down by one. LangGraph stays first every time.
> - Run a two week pilot on one loan type before the final decision.

---

## 3. The Criteria That Matter

Most decisions come down to a handful of questions.

| Criterion | Question to Ask |
|---|---|
| Step control | Do we need to see and fix the order of every step? |
| Durable resume | Will runs wait hours or days and survive restarts? |
| Human approval | Do risky steps need a person to say yes? |
| Multi agent support | Do we really need several agents to hand off work? |
| Quick start | How fast can a new developer build something real? |
| Team knowledge | Does anyone on the team already know it well? |
| Language support | Is it available in the language our systems use? |
| Upgrade pace | How often does it change in ways that break code? |
| Provider fit | Does it work well with the model provider we use? |

Scores are judgements and they go stale. Base them on probes and tiny tests of the versions you will install. Write the date next to every score.

---

## 4. Must Haves Come First

A high score in many small things should never hide a missing essential. Must haves remove frameworks before any adding up.

- **Keep the list short:** Two or three true must haves are enough. Everything else is a weight.
- **Make them testable:** Survives a restart in the middle of a run is testable. Works well is not.
- **Language is often one:** A team that ships only .NET code can drop every framework without official .NET support.
- **Drop first and score second:** The code removes frameworks that fail a must have before it adds any weights.

> **Golden Rule**
> 
> Decide the must haves before looking at any framework. Lists written after a favourite is chosen tend to fit the favourite.

---

## 5. Weights Come From the Project

The framework scores stay the same from project to project. The weights change. That is why one framework wins one project and loses another.

![The same framework scores feed three projects. For the loan agent resume and approval matter most and LangGraph wins. The tourist helper cares most about speed of learning and the OpenAI Agents SDK wins. For the warehouse team .NET is a must have and Microsoft Agent Framework wins](../images/aad-framework-selection-criteria/same-scores.png)

*One set of scores and three projects. Each project's needs pick a different winner.*

| Project | What It Weights Most | Winner in the Code |
|---|---|---|
| Loan application agent | Durable resume and human approval | LangGraph |
| Tourist question helper | Quick start and team knowledge | OpenAI Agents SDK |
| Warehouse agent for the .NET team | .NET support as a must have | Microsoft Agent Framework |

The tourism team already knew the OpenAI SDK and needed a simple question helper in days. Durable resume did not matter to them at all.

---

## 6. Check and Pilot

A scorecard is a tool for thinking. It is not proof. Two more steps make the choice safer.

- **Sensitivity check:** Shift each weight a little in both directions. If the winner changes often the choice is close and needs a pilot to settle it.
- **Pilot a real slice:** Build one real path such as one loan type in two weeks with production style data.
- **Test the must haves in the pilot:** Kill the process in the middle of a run and resume it.
- **Record the decision:** Write down the scores and weights and versions and the date. Revisit it at the next major upgrade.

---

## 7. Build a Framework Scorecard in Python

This example scores five frameworks on five weighted criteria. A sixth row records .NET support as 1 for yes and 0 for no and is used only as a must have. The code removes frameworks that fail a must have and ranks the rest. It then checks how stable each winner is.

### 7.1 The Full Code

```python
FRAMEWORKS = ["LangGraph", "OpenAI Agents SDK", "Google ADK", "MS Agent Framework", "CrewAI"]

SCORES = {
    "step_control":   [5, 2, 3, 4, 2],
    "durable_resume": [5, 3, 4, 4, 2],
    "human_approval": [5, 4, 4, 5, 3],
    "quick_start":    [2, 5, 4, 3, 4],
    "team_knows_it":  [1, 4, 1, 1, 2],
    "dotnet_support": [0, 0, 0, 1, 0],
}

PROJECTS = {
    "Loan application agent": {
        "must": {"durable_resume": 4, "human_approval": 4},
        "weights": {"step_control": 4, "durable_resume": 5, "human_approval": 5, "quick_start": 1, "team_knows_it": 2},
    },
    "Tourist question helper": {
        "must": {},
        "weights": {"step_control": 1, "durable_resume": 1, "human_approval": 1, "quick_start": 5, "team_knows_it": 4},
    },
    "Warehouse agent for the .NET team": {
        "must": {"dotnet_support": 1},
        "weights": {"step_control": 3, "durable_resume": 3, "human_approval": 3, "quick_start": 2, "team_knows_it": 2},
    },
}


def rank(project):
    must, weights = project["must"], project["weights"]
    out, dropped = [], []
    for i, fw in enumerate(FRAMEWORKS):
        failed = [c for c, need in must.items() if SCORES[c][i] < need]
        if failed:
            dropped.append(f"{fw} (needs {', '.join(failed)})")
            continue
        out.append((sum(weights[c] * SCORES[c][i] for c in weights), fw))
    return sorted(out, reverse=True), dropped


def winner_changes(project):
    base = rank(project)[0][0][1]
    changes = 0
    for c in project["weights"]:
        for delta in (-1, 1):
            w = dict(project["weights"])
            w[c] = max(0, w[c] + delta)
            if rank({"must": project["must"], "weights": w})[0][0][1] != base:
                changes += 1
    return base, changes, 2 * len(project["weights"])


for name, project in PROJECTS.items():
    ranked, dropped = rank(project)
    print(name)
    if dropped:
        print(f"  dropped by must haves: {'; '.join(dropped)}")
    for total, fw in ranked:
        print(f"  {fw:<19} {total}")
    base, changes, tries = winner_changes(project)
    print(f"  winner {base} stays first in {tries - changes} of {tries} small weight changes")
    print()
```

### 7.2 What You Will See

Save the file as `framework_scorecard.py` and run `python framework_scorecard.py`. The scores are one team's judgement at one point in time. Use your own.

```text
Loan application agent
  dropped by must haves: OpenAI Agents SDK (needs durable_resume); CrewAI (needs durable_resume, human_approval)
  LangGraph           74
  MS Agent Framework  66
  Google ADK          58
  winner LangGraph stays first in 10 of 10 small weight changes

Tourist question helper
  OpenAI Agents SDK   50
  Google ADK          35
  CrewAI              35
  MS Agent Framework  32
  LangGraph           29
  winner OpenAI Agents SDK stays first in 10 of 10 small weight changes

Warehouse agent for the .NET team
  dropped by must haves: LangGraph (needs dotnet_support); OpenAI Agents SDK (needs dotnet_support); Google ADK (needs dotnet_support); CrewAI (needs dotnet_support)
  MS Agent Framework  47
  winner MS Agent Framework stays first in 10 of 10 small weight changes
```

### 7.3 How the Code Works

1. **SCORES.** One row per criterion with a score for each framework.
2. **PROJECTS.** Each project has must haves with a minimum score and weights for the criteria.
3. **rank.** Drops frameworks that miss a must have. It multiplies weights by scores for the rest and sorts them.
4. **winner_changes.** Shifts each weight by one both ways and counts how often a different framework comes first.

### 7.4 Try These Changes Yourself

1. Raise team knowledge for LangGraph to 4 and see whether the tourist helper's winner changes.
2. Add an upgrade pace criterion and score each framework on it.
3. Remove the must haves from the loan agent and see which frameworks come back.

---

## 8. Common Mistakes

Framework decisions go wrong in the same few ways.

### 8.1 Mistakes Teams Make

- Choosing from a demo or a trend instead of a list of needs.
- Writing the must haves after a favourite has been picked.
- Using one company wide framework for every kind of agent.
- Scoring from old articles instead of the installed versions.
- Skipping the pilot when the scores are close.
- Never recording why the choice was made.

> **Golden Rule**
> 
> Record every framework decision with its scores and weights and versions and date. A later team will need to know why.

---

## 9. Interview Questions

These questions check whether you can choose a framework with a clear method.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why do must haves come before scores? | So a missing essential cannot be hidden by high scores elsewhere. |
| Why can one framework win one project and lose another? | The scores stay the same but each project weights criteria differently. |
| What is a sensitivity check? | Nudging weights to see whether the winner changes. |
| What should a pilot test? | One real slice of the project and every must have such as resume after a crash. |
| What should be recorded? | Scores and weights and versions and the date and the reason. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- List needs before looking at frameworks.
- Drop frameworks that miss a must have.
- Weight the rest by this project's needs.
- Check that the winner holds when weights move.
- Pilot a real slice and record why you chose.

### 10.2 What Comes Next

Teams often end up with more than one framework. The next lesson **Framework Interoperability** shows how they can work together.

