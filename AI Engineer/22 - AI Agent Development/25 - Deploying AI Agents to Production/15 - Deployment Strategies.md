# Deployment Strategies

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-deployment-strategies

Every release carries risk. For agents the risk is often not a crash but a quiet drop in answer quality after a new model or prompt. If every user gets the new version at once every user meets the problem. **Deployment strategies** decide how a new version reaches users. A rolling deploy replaces copies a few at a time. Blue green runs the new version beside the old and switches traffic in one step with an instant way back. A canary sends a small share of users to the new version first and compares its success and cost with the old. Shadow testing copies real traffic to the new version without showing its answers. For agents a canary with automatic checks is usually the safest choice.

![Send 5 percent of users to the new version. Compare success and cost. Move to 25 then 50 percent. Go to 100 percent if still healthy. Roll back at once if metrics drop](../images/aad-deployment-strategies/overview.png)

*Grow the new version only while it stays healthy.*

This lesson covers the main release strategies and when each fits. It also covers the checks that should gate an agent release. A Python example then releases a worse version two ways and counts failed runs.

---

## 1. Understanding Release Strategies

These words describe ways to ship a new version.

- **Big bang:** Replacing every copy with the new version at once.
- **Rolling deploy:** Replacing copies a few at a time.
- **Blue green:** Two full environments with traffic switched from one to the other.
- **Canary:** A small share of traffic goes to the new version first.
- **Shadow testing:** The new version gets a copy of real traffic but users see only the old answers.
- **Rollback:** Returning all traffic to the old version.

> 💡 **Think of It Like This**
> 
> Think of a khadi store in Payyanur trying a new dye for its shirts. It does not dye the whole stock at once. It dyes one rack and watches how many customers buy or return those shirts.
> 
> If returns rise it puts the old shirts back. If buyers like the new colour it dyes more racks.
> 
> **The single rack is a canary. Watching returns is the check. Putting the old shirts back is the rollback.**

---

## 2. A Real Story: Everyone at Once

Payyanur is a town in Kannur district of Kerala. It is known for its khadi centre and its traditional crafts.

### 2.1 The Setup

A khadi sales society in Payyanur used an agent to answer questions about stock and sizes and orders. Manager Sreedharan Nair wanted answers to improve with a newer model. Developer Divya Kunhikrishnan switched the model and changed the prompt in one release for every user.

### 2.2 What Went Wrong

The new model mixed up sizes and often said items were in stock when they were not. Nothing crashed so the deploy looked fine. The team learned about it two hours later from angry calls. Rolling back meant another full deploy.

Every customer in those two hours could have received a wrong answer.

![A new model and prompt went to every user. Answers about stock got worse. It was noticed only through complaints. All users got wrong answers for two hours](../images/aad-deployment-strategies/bigbang.png)

*No small first step and no automatic check.*

### 2.3 A Canary Release

Divya changed how releases went out.

> 💡 **Step by Step**
> 
> - New versions first served 5 percent of chats.
> - Task success and cost per chat were compared with the old version.
> - A release paused until the new version had at least 150 runs.
> - If success fell more than 5 points below the old version traffic went back at once.
> - Healthy releases moved to 25 then 50 then 100 percent.
> - The old version stayed ready for a quick rollback for a day.

---

## 3. Kinds of Strategy

Each strategy balances speed and safety and cost.

![A release strategy can be rolling which replaces a few copies or blue green which switches all at once or canary which sends a small share first or shadow which copies traffic silently](../images/aad-deployment-strategies/kinds.png)

*Four common ways to release.*

| Strategy | Good For | Watch Out For |
|---|---|---|
| Rolling | Small code changes | Old and new run together for a while |
| Blue green | Instant switch and rollback | Double the cost during release |
| Canary | Model and prompt changes | Needs good metrics and enough traffic |
| Shadow | Testing without user risk | Costs double model calls and side effects must be off |

You rarely build these by hand. A Kubernetes Deployment does a rolling update by default and its `maxSurge` and `maxUnavailable` settings control how many copies change at a time. Argo Rollouts and Flagger add canary and blue green steps on Kubernetes and can query Prometheus between steps to promote or roll back on their own. On AWS an Application Load Balancer can split traffic by weight between two target groups and CodeDeploy can run canary or linear traffic shifts for ECS and Lambda.

> **Golden Rule**
> 
> Release model and prompt changes as a canary with automatic checks. Quality drops rarely show as errors so only measured success can catch them early.

---

## 4. Checks That Gate a Release

A canary is only as good as what it measures.

- **Task success:** From evaluators or user feedback signals.
- **Cost per task:** Tokens and tool calls per run.
- **Latency:** Slow runs and timeouts.
- **Errors and handoffs:** Failures and transfers to people.
- **Minimum sample:** Do not judge on a handful of runs.

---

## 5. Agent Specific Concerns

Agents bring a few extra details.

- **Sticky choice per user:** Keep a user on one version for a whole chat.
- **Side effects in shadow:** Turn off real actions for shadow copies.
- **Feature flags for prompts:** Change prompts without a new image.
- **Version in every trace:** So metrics split cleanly by version.

A sticky choice per chat is easy to build without storing anything. Hash the chat id into a bucket from 0 to 99 and send the chat to the new version when its bucket is below the canary percent. The same chat always lands in the same bucket. Raising the percent only adds chats so nobody is moved back to the old version as the canary grows.

```python
import hashlib


def bucket(chat_id: str) -> int:
    digest = hashlib.sha256(chat_id.encode()).hexdigest()
    return int(digest[:8], 16) % 100


def version_for(chat_id: str, canary_percent: int) -> str:
    return "v2" if bucket(chat_id) < canary_percent else "v1"


chats = [f"chat-{n}" for n in range(1, 1001)]
for percent in (5, 25, 50):
    on_v2 = [c for c in chats if version_for(c, percent) == "v2"]
    print(f"{percent:>2} percent canary  chats on v2 {len(on_v2)}")

print("chat-7 at 5, 25, 50 percent:", [version_for("chat-7", p) for p in (5, 25, 50)])
early = {c for c in chats if version_for(c, 5) == "v2"}
later = {c for c in chats if version_for(c, 25) == "v2"}
print("every 5 percent chat still on v2 at 25 percent:", early <= later)
```

```text
 5 percent canary  chats on v2 33
25 percent canary  chats on v2 227
50 percent canary  chats on v2 487
chat-7 at 5, 25, 50 percent: ['v1', 'v1', 'v2']
every 5 percent chat still on v2 at 25 percent: True
```

The counts sit close to the chosen share and not exactly on it because a thousand chats is a small sample. Use SHA-256 or another stable hash and not Python's built in `hash()`. The built in hash of a string changes every time the process starts so users would jump between versions after each restart.

---

## 6. Canary Release in Python

This example compares two ways to release a version that succeeds on 81 percent of runs instead of 93 percent. A big bang release gives it to everyone until complaints arrive after two hours. A canary starts at 5 percent and checks success after enough runs and rolls back if it trails the old version by more than five points. A last run shows a good version passing the canary.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Success rates are made up and the seed is fixed.

```python
import random

SUCCESS = {"v1": 0.93, "v2": 0.81}
REQUESTS_PER_MIN = 40
NOTICE_AFTER_MIN = 120


def outcome(version, rng):
    return rng.random() < SUCCESS[version]


def big_bang(rng):
    bad_on_new = 0
    for minute in range(NOTICE_AFTER_MIN):
        for _ in range(REQUESTS_PER_MIN):
            if not outcome("v2", rng):
                bad_on_new += 1
    return f"all users on v2 for {NOTICE_AFTER_MIN} min until complaints", bad_on_new, NOTICE_AFTER_MIN * REQUESTS_PER_MIN


def canary(rng, steps=(0.05, 0.25, 0.5, 1.0), step_min=20, min_samples=150, margin=0.05):
    stats = {"v1": [0, 0], "v2": [0, 0]}
    exposed = 0
    bad_on_new = 0
    for share in steps:
        for minute in range(step_min):
            for _ in range(REQUESTS_PER_MIN):
                version = "v2" if rng.random() < share else "v1"
                ok = outcome(version, rng)
                stats[version][0] += ok
                stats[version][1] += 1
                if version == "v2":
                    exposed += 1
                    bad_on_new += not ok
            n_new = stats["v2"][1]
            if n_new >= min_samples:
                rate_new = stats["v2"][0] / n_new
                rate_old = stats["v1"][0] / stats["v1"][1]
                if rate_new < rate_old - margin:
                    return (
                        f"rolled back at {share:.0%} share after {n_new} v2 runs"
                        f"  success v1 {rate_old:.1%} v2 {rate_new:.1%}",
                        bad_on_new,
                        exposed,
                    )
    return "v2 reached 100 percent", bad_on_new, exposed


def main():
    print(f"v1 succeeds {SUCCESS['v1']:.0%} of runs and v2 only {SUCCESS['v2']:.0%}")
    for name, fn in (("Big bang", big_bang), ("Canary", canary)):
        note, bad, exposed = fn(random.Random(8))
        print(f"{name}: {note}")
        print(f"  runs on v2 {exposed}  failed runs on v2 {bad}")
    SUCCESS["v2"] = 0.94
    note, bad, exposed = canary(random.Random(8))
    print(f"Canary with a fixed v2 at 94%: {note}")
    print(f"  runs on v2 {exposed}  failed runs on v2 {bad}")


main()
```

### 6.2 What You Will See

Save the file as canary.py and run `python canary.py`.

```text
v1 succeeds 93% of runs and v2 only 81%
Big bang: all users on v2 for 120 min until complaints
  runs on v2 4800  failed runs on v2 904
Canary: rolled back at 25% share after 150 v2 runs  success v1 92.5% v2 84.0%
  runs on v2 150  failed runs on v2 24
Canary with a fixed v2 at 94%: v2 reached 100 percent
  runs on v2 1462  failed runs on v2 75
```

### 6.3 How the Code Works

1. **SUCCESS.** The chance that a run on each version succeeds.
2. **big_bang.** Sends every run to the new version until complaints.
3. **canary.** Grows the share in steps and compares success after enough runs.
4. **margin.** How far the new version may trail before rollback.
5. **main.** Runs both strategies and then a good version. For simplicity the code picks a version for each run. A real system keeps each chat on one version as shown in section 5.

Look at the counts. The big bang release put 4800 runs on the bad version and 904 failed. At a 5 percent share the canary saw only about forty v2 runs in twenty minutes so it kept waiting for the minimum sample. It reached 150 runs early in the 25 percent step and rolled back there with only 24 failures. The good version passed every step and reached all users.

### 6.4 Try These Changes Yourself

1. Set the margin to 2 points and see if the good version still passes.
2. Lower the minimum sample to 30 and see what changes.
3. Add cost per run and roll back if cost rises by half.

---

## 7. Common Mistakes

These mistakes let bad versions reach everyone.

### 7.1 Mistakes Teams Make

- Big bang releases for model changes.
- Canaries with no automatic checks.
- Judging on too few runs.
- Switching a user between versions mid chat.
- Shadow copies that send real messages.
- Removing the old version too soon.

> **Golden Rule**
> 
> Keep the old version ready until the new one has run at full traffic for a day or so. A rollback is only quick if there is something to roll back to.

---

## 8. Interview Questions

These questions check whether you understand release strategies.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a canary release? | A small share of traffic tries a release before everyone else. |
| Why are canaries good for agents? | Quality drops show up in metrics before most users see them. |
| What is blue green? | Two environments with traffic switched in one step. |
| What is shadow testing? | Copying traffic to the new version without showing its answers. |
| Why keep a minimum sample? | To avoid judging on noise. |
| What should a canary measure? | Success and cost and latency and errors. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Never release model changes to all at once.
- Use canaries with automatic checks.
- Wait for enough runs before judging.
- Keep users on one version per chat.
- Keep the old version ready.

### 9.2 What Comes Next

Canaries rely on good numbers. The next lesson **Monitoring Deployed Agents** covers watching agents once they are live.

