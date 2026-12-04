# Agent Lifecycle Management

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-lifecycle-management

An agent is never finished. Its prompt is tuned and its tools change and its model is upgraded. Sooner or later a better agent replaces it. Without a process these changes happen straight in production. Someone edits a prompt on a Friday evening and users get the result at once. The old prompt is gone so there is nothing to go back to. **Agent lifecycle management** gives every agent version a path through clear stages. A version starts as a draft and must pass an evaluation gate. It is then tried by a few users in a pilot. Only after a sign off does it reach production. The previous version is kept as deprecated so it can come back at once. Versions are never edited after testing. A change makes a new version.

![A version moves from draft through an evaluation gate to a pilot with few users and then production. Later it is deprecated and retired](../images/aad-agent-lifecycle-management/overview.png)

*Every change walks the same path.*

This lesson covers the stages and the gates between them. It also covers rollback and retirement. A Python example then moves two versions of a crop advice agent through the stages.

---

## 1. Understanding the Lifecycle

These words describe how an agent changes over time.

- **Lifecycle:** The stages an agent version passes through from idea to removal.
- **Stage:** One step such as draft or pilot or production.
- **Gate:** A check that must pass before moving to the next stage.
- **Pilot:** A limited release to a small group of real users.
- **Rollback:** Putting the previous version back into production.
- **Retirement:** Switching a version off for good while keeping its records.

> 💡 **Think of It Like This**
> 
> Think of a new wheat variety at the agricultural university near Samastipur. It starts in the lab and then grows on test plots. Next it goes to a few farmers in nearby villages and only then is it released across the state.
> 
> The old variety's seed is kept in store in case the new one fails. Once the new one proves itself the old seed is slowly withdrawn.
> 
> **Test plots are the evaluation stage. A few farmers form the pilot. Kept seed is what makes rollback possible.**

---

## 2. A Real Story: The Friday Edit

Samastipur is a district in north Bihar. The Dr Rajendra Prasad Central Agricultural University stands at nearby Pusa.

### 2.1 The Setup

The university extension office in Samastipur ran a crop advice agent for farmers on WhatsApp. It answered questions about seeds and fertiliser and pest sprays. Extension director Dr Ramnath Thakur wanted the advice to stay current. Developer Kumari Anjali often improved the prompt directly on the live system.

### 2.2 What Went Wrong

One Friday Anjali shortened the prompt to make answers faster. The edit dropped a line about dose per litre. Over the weekend the agent told farmers to mix a pesticide at twice the safe strength.

Several fields were damaged. The old prompt was not saved anywhere so it took two days to rebuild a safe version.

![The prompt was edited straight in production. There was no test and no pilot. A wrong spray dose was sent to farmers. The old prompt was lost so no rollback was possible](../images/aad-agent-lifecycle-management/edit.png)

*A change with no path and no way back.*

### 2.3 Stages With Gates

Anjali set up a lifecycle for every agent version.

> 💡 **Step by Step**
> 
> - Every change created a new numbered version.
> - A draft moved to evaluation and had to score at least 90 percent on the test questions.
> - A safety review checked dose and chemical advice.
> - A pilot ran with fifty farmers for a week.
> - Production needed few complaints and the owner's sign off.
> - The old version stayed deprecated and ready for rollback.

---

## 3. Stages and Gates

Each stage has an entry gate and a purpose.

| Stage | Purpose | Gate to Enter |
|---|---|---|
| Draft | Build and change | None |
| Evaluation | Run the test set | Draft complete |
| Pilot | Real use by a few users | Score above the bar and safety review |
| Production | Everyone uses it | Pilot complaints low and owner sign off |
| Deprecated | Kept for rollback | Replaced by a newer version |
| Retired | Switched off | No rollback needed and records kept |

A version must pin everything that changes behaviour and not only the prompt. That means the prompt text and the exact model snapshot and the tool list with their versions and the retrieval settings and the gate scores it earned. Pin a dated model snapshot rather than a moving alias such as latest. Otherwise the provider can change your agent's behaviour without any new version in your registry. Prompt registries in tools such as MLflow and LangSmith store prompts this way with numbered versions.

> **Golden Rule**
> 
> Never edit a version after it passes evaluation. Any change makes a new version that walks the path again.

---

## 4. Rollback

Gates reduce risk but never remove it. A fast way back is the safety net.

![Version two goes live and version one is deprecated. A problem is found in version two. Version one is restored in one step](../images/aad-agent-lifecycle-management/rollback.png)

*A safe version waits in reserve.*

- **Keep the previous version deployable:** Same tools and same access.
- **Practise rollback:** Try it before you need it.
- **Decide who may roll back:** On call staff should not wait for a meeting.
- **Record the reason:** The failed version returns to draft with notes.

---

## 5. Retirement

Old versions and old agents must end cleanly.

- **Announce a date:** Tell users and other teams.
- **Remove access:** Revoke tools and keys and gateway entries.
- **Keep records:** Audit trails stay for their retention period.
- **Update the registry:** Mark the agent retired with the date.

---

## 6. A Lifecycle in Python

This example moves crop advice versions through stages with gates. Version one passes every gate and goes live. Version two tries to jump straight to production and is refused. Its evaluation score is too low for the pilot so it goes back to draft. The improved prompt is saved as a new version three which passes and replaces version one. When farmers report a problem version one is restored in one step.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
NEXT = {
    "draft": ["evaluation"],
    "evaluation": ["pilot", "draft"],
    "pilot": ["production", "draft"],
    "production": ["deprecated"],
    "deprecated": ["retired", "production"],
    "retired": [],
}

GATES = {
    "pilot": lambda v: v["eval_score"] >= 0.90 and v["safety_review"],
    "production": lambda v: v["pilot_complaints"] <= 2 and v["owner_signoff"],
}


class Lifecycle:
    def __init__(self, agent):
        self.agent = agent
        self.versions = {}
        self.live = None
        self.history = []

    def add(self, version, **facts):
        self.versions[version] = {"stage": "draft", **facts}

    def move(self, version, stage):
        v = self.versions[version]
        if stage not in NEXT[v["stage"]]:
            return self.note(version, f"refused {v['stage']} -> {stage}: not an allowed step")
        gate = GATES.get(stage)
        if gate and not gate(v):
            return self.note(version, f"refused {v['stage']} -> {stage}: gate not met")
        old = v["stage"]
        v["stage"] = stage
        if stage == "production":
            if self.live and self.live != version:
                self.versions[self.live]["stage"] = "deprecated"
                self.note(self.live, "production -> deprecated (replaced)")
            self.live = version
        return self.note(version, f"{old} -> {stage}")

    def rollback(self):
        bad = self.live
        previous = [ver for ver, v in self.versions.items() if v["stage"] == "deprecated"]
        if not previous:
            return self.note(bad, "rollback refused: no earlier version kept")
        back = previous[-1]
        self.versions[bad]["stage"] = "draft"
        self.versions[back]["stage"] = "production"
        self.live = back
        self.note(bad, "production -> draft (rolled back)")
        return self.note(back, "deprecated -> production (restored)")

    def note(self, version, text):
        line = f"{self.agent} {version}: {text}"
        self.history.append(line)
        print("  " + line)


def main():
    lc = Lifecycle("crop-advisor")
    lc.add("v1", eval_score=0.93, safety_review=True, pilot_complaints=1, owner_signoff=True)
    lc.add("v2", eval_score=0.86, safety_review=True, pilot_complaints=0, owner_signoff=True)
    print("Launching v1")
    for stage in ("evaluation", "pilot", "production"):
        lc.move("v1", stage)
    print()
    print("Trying to rush v2 with a prompt edit")
    lc.move("v2", "production")
    lc.move("v2", "evaluation")
    lc.move("v2", "pilot")
    print()
    print("v2 goes back to draft and the improved prompt is saved as v3")
    lc.move("v2", "draft")
    lc.add("v3", eval_score=0.95, safety_review=True, pilot_complaints=0, owner_signoff=True)
    for stage in ("evaluation", "pilot", "production"):
        lc.move("v3", stage)
    print()
    print("Farmers report a wrong dose in v3")
    lc.rollback()
    print()
    print("Live version:", lc.live, " stages:", {k: v["stage"] for k, v in lc.versions.items()})


main()
```

### 6.2 What You Will See

Save the file as agent_lifecycle.py and run `python agent_lifecycle.py`.

```text
Launching v1
  crop-advisor v1: draft -> evaluation
  crop-advisor v1: evaluation -> pilot
  crop-advisor v1: pilot -> production

Trying to rush v2 with a prompt edit
  crop-advisor v2: refused draft -> production: not an allowed step
  crop-advisor v2: draft -> evaluation
  crop-advisor v2: refused evaluation -> pilot: gate not met

v2 goes back to draft and the improved prompt is saved as v3
  crop-advisor v2: evaluation -> draft
  crop-advisor v3: draft -> evaluation
  crop-advisor v3: evaluation -> pilot
  crop-advisor v1: production -> deprecated (replaced)
  crop-advisor v3: pilot -> production

Farmers report a wrong dose in v3
  crop-advisor v3: production -> draft (rolled back)
  crop-advisor v1: deprecated -> production (restored)

Live version: v1  stages: {'v1': 'production', 'v2': 'draft', 'v3': 'draft'}
```

### 6.3 How the Code Works

1. **NEXT.** Lists the stages each stage may move to.
2. **GATES.** Checks scores and reviews and complaints before pilot and production.
3. **Lifecycle.move.** Refuses steps that skip stages or fail a gate.
4. **Lifecycle.rollback.** Restores the deprecated version and sends the bad one back to draft.
5. **history.** Keeps a line for every move.

Look at the rushed attempt. Version two could not skip from draft to production. Its score of 0.86 failed the pilot gate so it went back to draft. The fix was not made by editing version two. It became version three with its own score of 0.95 and its own walk through every stage. When version three went live version one became deprecated. When a problem appeared version one came back at once and version three returned to draft.

### 6.4 Try These Changes Yourself

1. Add a retired step that removes the version from rollback.
2. Require a second reviewer for the safety review.
3. Print the history at the end.

---

## 7. Common Mistakes

These mistakes make every change a gamble.

### 7.1 Mistakes Teams Make

- Editing prompts directly in production.
- No version numbers.
- Skipping the pilot for small changes.
- Deleting the old version on launch day.
- Gates with no clear pass mark.
- Retired agents that still hold tool access.

> **Golden Rule**
> 
> Keep the last good version ready to restore. A rollback that takes two days is no rollback at all.

---

## 8. Interview Questions

These questions check whether you understand agent lifecycle management.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is agent lifecycle management? | Moving versions through clear stages with gates. |
| What is a gate? | A check that must pass before the next stage. |
| Why a pilot? | To see real use by a few users before everyone. |
| Why keep a deprecated version? | So it can be restored quickly. |
| What happens on a change after testing? | A new version is made. |
| What does retirement remove? | Access and keys while keeping records. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Draft then evaluation then pilot then production.
- Gates with clear pass marks.
- No edits after testing.
- Keep the previous version ready.
- Retire cleanly.

### 9.2 What Comes Next

Many agents work together on long tasks. The next lesson **Workflow Orchestration** covers running multi step work across agents and services at enterprise scale.

