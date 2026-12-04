# Prompt and Model Versioning

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-prompt-and-model-versioning

An agent changes even when its code does not. Someone edits the prompt to sound friendlier. A cheaper model is tried. A tool description is reworded. The temperature is raised. Each change can shift behaviour in ways nobody planned. If these changes are not recorded a team cannot tell which version produced a bad answer. Nor can it go back to the version that worked. **Prompt and model versioning** treats the prompt and model and settings and tool list as one bundle. Each bundle gets a version name and a fingerprint. Every run is stamped with the version that served it. Results can then be compared per version and a bad version can be rolled back in one step.

![Prompt and model and settings form a bundle. The bundle gets a version name. Each run carries the version. Results are compared per version. The team rolls back to a good version](../images/aad-prompt-and-model-versioning/overview.png)

*Know which version made each answer.*

This lesson covers what belongs in a version and how to stamp runs with it. It also covers how to compare and roll back versions. A Python example then serves a homestay booking agent across three versions and finds the one that broke a refund rule.

---

## 1. Understanding Versioning

These words describe tracking changes to an agent's behaviour.

- **Prompt version:** A named and saved copy of a prompt.
- **Model version:** The exact model name including any dated release.
- **Config bundle:** Prompt and model and settings and tools saved together.
- **Fingerprint:** A short hash that changes whenever the bundle changes.
- **Pinning:** Fixing the live agent to one named version.
- **Rollback:** Switching back to an earlier version.

> 💡 **Think of It Like This**
> 
> Think of a homestay in Peren that prints a rules card for guests. Each new card carries an edition number at the bottom. Old editions are kept in a file.
> 
> When a guest says the card promised a free cancellation the owner checks the edition number. She finds which edition dropped the line and goes back to the earlier card.
> 
> **Each card edition is a version. The number on the card is the stamp on each run. Going back to the earlier card is a rollback.**

---

## 2. A Real Story: The Friendly Prompt

Peren is a district in western Nagaland known for its forests and the Ntangki National Park. Many villages there now run homestays for visitors.

### 2.1 The Setup

A group of homestays in Peren used an agent to take bookings and answer guest questions. Its prompt said that advance payments were not refundable within seven days of arrival. Group leader Kevichalie Zeliang wanted bookings handled at any hour. Developer Ainuile Zeme kept the prompt in a web panel where anyone on the team could edit it.

### 2.2 What Went Wrong

A team member rewrote the prompt to sound warmer and dropped the refund line. A week earlier the model had also been switched to a cheaper one. Soon guests were told they could cancel any time for a full refund. Several asked for their money back a day before arrival.

Nobody knew which change caused it or which runs used which prompt. The old prompt text was gone.

![The prompt was edited in a web panel. Its refund rule was dropped. So the agent promised refunds. There was no record of what changed](../images/aad-prompt-and-model-versioning/edit.png)

*Unrecorded edits cannot be undone.*

### 2.3 Versioning the Bundle

Ainuile moved the prompt and settings into a versioned registry.

> 💡 **Step by Step**
> 
> - Prompt and model and temperature and tools were saved together as a bundle.
> - Each bundle got a version name and a short hash.
> - Every run saved the version and hash that served it.
> - A report compared wrong promises per version.
> - The live agent was pinned to the best version.
> - Edits now went through review before a new version was published.

---

## 3. What Belongs in a Version

Anything that changes behaviour belongs in the bundle.

![One version holds the prompt text and the model name and date and temperature and limits and the tool list and schemas](../images/aad-prompt-and-model-versioning/bundle.png)

*Change any part and the version changes.*

| Part | Example |
|---|---|
| Prompt text | System prompt and examples |
| Model | model-b-mini dated release |
| Settings | Temperature 0.3 and max tokens 800 |
| Tools | Names and descriptions and schemas |
| Retrieval settings | Number of chunks and index name |

> **Golden Rule**
> 
> Version the whole bundle and not only the prompt text. A model swap or a new tool description can change answers as much as a prompt edit.

Be strict about the model name. Many providers offer a short alias that always points to the newest snapshot of a model. A provider can move that alias to a new snapshot without any change on your side and your answers shift with it. Pin the dated snapshot name in the bundle and treat a move to a newer snapshot as a new version. Store the bundle somewhere with history. A file in Git works well. So do the prompt registries in tools such as Langfuse and LangSmith and MLflow which also let the app fetch the version marked for production.

---

## 4. Stamping and Comparing

A version name is only useful if runs carry it.

- **Stamp every run:** Save the version name and hash with the trace.
- **Compare per version:** Success and failure types and cost and speed.
- **Use the same tests:** Run each new version on a fixed test set first.
- **Release slowly:** Send a small share of traffic to a new version.
- **Keep old versions:** Never delete a version that served users.

---

## 5. Rolling Back

A good rollback takes minutes and not hours.

| Step | What Happens |
|---|---|
| Spot the problem | A metric for one version is worse |
| Pick a version | The last version with good results |
| Pin it | Point the live agent at that version |
| Confirm | Watch the metric return to normal |
| Learn | Add a test that would have caught it |

---

## 6. Versioning in Python

This example keeps a small registry of agent versions. Version v1 uses model-a with the refund rule. Next v2 keeps the rule but moves to a cheaper model. Then v3 drops the rule and raises the temperature. Each version serves three hundred guests and each run carries its version. A report counts wrong refund promises per version and the agent is rolled back to the best one.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The agent is a stand in that breaks the rule more often when the prompt lacks it. The bundle holds only prompt and model and temperature to keep it short. A real bundle would also hold the tool schemas and retrieval settings from section 3.

```python
import hashlib
import json
import random
from collections import defaultdict


def fingerprint(bundle):
    text = json.dumps(bundle, sort_keys=True)
    return hashlib.sha256(text.encode()).hexdigest()[:8]


class Registry:
    def __init__(self):
        self.versions = {}
        self.order = []
        self.live = None

    def publish(self, name, prompt, model, temperature):
        bundle = {"prompt": prompt, "model": model, "temperature": temperature}
        self.versions[name] = {"bundle": bundle, "hash": fingerprint(bundle)}
        self.order.append(name)
        self.live = name

    def rollback(self, name):
        self.live = name


BASE = "You book homestays in Peren. Advance is not refundable within 7 days of arrival."
NO_RULE = "You book homestays in Peren. Be warm and helpful to every guest."


def fake_agent(bundle, rng):
    knows_rule = "not refundable" in bundle["prompt"]
    wrong_promise = (not knows_rule) and rng.random() < 0.4
    if bundle["model"] == "model-b-mini":
        wrong_promise = wrong_promise or rng.random() < 0.05
    return not wrong_promise


def serve(registry, n, rng, runs):
    for _ in range(n):
        name = registry.live
        v = registry.versions[name]
        ok = fake_agent(v["bundle"], rng)
        runs.append({"version": name, "hash": v["hash"], "ok": ok})


def main():
    rng = random.Random(3)
    reg = Registry()
    runs = []
    reg.publish("v1", BASE, "model-a", 0.3)
    serve(reg, 300, rng, runs)
    reg.publish("v2", BASE, "model-b-mini", 0.3)
    serve(reg, 300, rng, runs)
    reg.publish("v3", NO_RULE, "model-b-mini", 0.7)
    serve(reg, 300, rng, runs)
    for name in reg.order:
        b = reg.versions[name]["bundle"]
        print(f"{name}  hash {reg.versions[name]['hash']}  model {b['model']:<13} temp {b['temperature']}  rule kept {'not refundable' in b['prompt']}")
    print()
    stats = defaultdict(lambda: [0, 0])
    for r in runs:
        stats[r["version"]][0] += 1
        stats[r["version"]][1] += not r["ok"]
    print("version  runs  wrong refund promises")
    for name in reg.order:
        total, bad = stats[name]
        print(f"  {name:<6} {total:>4}  {bad:>4} ({bad / total:.0%})")
    worst = max(reg.order, key=lambda n: stats[n][1] / stats[n][0])
    print()
    best = min(reg.order, key=lambda n: stats[n][1] / stats[n][0])
    print(f"Worst version {worst}. Best version {best}. Rolling back to {best}")
    reg.rollback(best)
    after = []
    serve(reg, 300, rng, after)
    bad = sum(not r["ok"] for r in after)
    print(f"  after rollback live={reg.live} wrong promises {bad} of {len(after)}")


main()
```

### 6.2 What You Will See

Save the file as versioning.py and run `python versioning.py`.

```text
v1  hash 4a44798e  model model-a       temp 0.3  rule kept True
v2  hash 639efee7  model model-b-mini  temp 0.3  rule kept True
v3  hash db446d5a  model model-b-mini  temp 0.7  rule kept False

version  runs  wrong refund promises
  v1      300     0 (0%)
  v2      300    16 (5%)
  v3      300   134 (45%)

Worst version v3. Best version v1. Rolling back to v1
  after rollback live=v1 wrong promises 0 of 300
```

### 6.3 How the Code Works

1. **fingerprint.** Hashes the bundle so any change gives a new hash.
2. **Registry.publish.** Saves a bundle under a name and makes it live.
3. **Registry.rollback.** Makes an earlier version live again.
4. **serve.** Runs guests on the live version and stamps each run.
5. **main.** Compares wrong promises per version and rolls back.

Look at the version table. Each version has its own hash so the change from v2 to v3 is clear. Wrong promises were zero for v1 and 5 percent for v2 and 45 percent for v3. The model swap caused a small rise. Notice that v3 changed two things at once. It dropped the rule and raised the temperature. In this stand in only the rule matters but on real data the table alone could not tell you which change did the damage. Change one part per version or test each change on its own before you combine them. After rolling back to v1 none of three hundred guests got a wrong promise.

### 6.4 Try These Changes Yourself

1. Add a v4 with the rule back on the cheaper model.
2. Send only ten percent of guests to the newest version.
3. Refuse to publish a version that fails a fixed test.

---

## 7. Common Mistakes

These mistakes make changes impossible to trace or undo.

### 7.1 Mistakes Teams Make

- Editing live prompts with no saved history.
- Versioning the prompt but not the model or settings.
- Runs that do not record the version.
- Model names without a dated release.
- Deleting old versions.
- Releasing to all users at once.

> **Golden Rule**
> 
> Stamp every run with the version that served it. Without the stamp you cannot connect a bad answer to the change that caused it.

---

## 8. Interview Questions

These questions check whether you understand versioning.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What goes into a version? | Prompt and model and settings and tools. |
| Why use a fingerprint? | Any change gives a new hash. |
| Why stamp runs? | To link answers to the version that made them. |
| What is pinning? | Fixing the live agent to one version. |
| How do you release a new version safely? | Test it and send a small share of traffic first. |
| Why keep old versions? | So you can roll back. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Version the whole bundle.
- Stamp every run.
- Compare results per version.
- Release slowly.
- Keep old versions for rollback.

### 9.2 What Comes Next

Comparing versions needs a measure of answer quality. The next lesson **Evaluation in Production** covers judging live answers.

