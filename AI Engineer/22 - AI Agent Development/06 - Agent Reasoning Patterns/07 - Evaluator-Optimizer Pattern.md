# Evaluator-Optimizer Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluator-optimizer-pattern

Some outputs are never simply right or wrong. They can always be a little shorter or clearer or closer to a target. For these tasks a pass or fail verdict is too blunt. The Evaluator-Optimizer pattern gives every attempt a score and clear feedback. The optimizer uses that feedback to write a better version. The loop keeps the best version so far and stops when the score is high enough or stops improving.

![The optimizer writes a version and the evaluator scores it. If the score is at or above the target the agent uses the best version. If not and rounds and patience are left the optimizer tries again. Otherwise the agent uses the best version found so far](../images/aad-evaluator-optimizer-pattern/overview.png)

*Write and score and improve. Always finish with the best version seen and not just the last one.*

This lesson explains how this loop differs from a critic's pass or fail and how to design an evaluator that cannot be fooled. You will learn three stopping rules and why the last attempt is not always the best one. You will also build a loop in Python that squeezes a water supply notice into one SMS without losing a single ward.

---

## 1. Understanding the Pattern

The loop has two roles and a few numbers that control it.

- **Optimizer:** The role that writes each version. It sees the last version and its feedback.
- **Evaluator:** The role that scores each version and explains what lost points.
- **Score:** A number such as 0 to 100 that measures how good a version is.
- **Target:** The score that counts as good enough to stop.
- **Best so far:** The highest scoring version seen in any round. This is what the agent returns.
- **Patience:** How many rounds in a row may pass with no new best before the loop gives up.

> 💡 **Think of It Like This**
> 
> Think of a long jumper at district trials in Gorakhpur. Each jump is measured to the centimetre. After each one the coach says something specific. Take off a foot earlier or swing your arms higher.
> 
> A foul or a short jump does not erase the athlete's best jump. Only the longest one counts. The athlete stops once they cross the qualifying mark or run out of attempts.
> 
> **So the athlete is the optimizer. The measuring tape and the coach together are the evaluator. The qualifying mark is the target and the longest jump is the best so far.**

---

## 2. A Real Story: The SMS That Cost Double

City water departments send SMS alerts before planned repairs. Every character matters. A single SMS in plain English letters holds 160 characters. A longer message is split into parts of up to 153 characters each and every part is charged. A message in Devanagari script uses Unicode and fits only 70 characters in one SMS so Hindi alerts need even tighter wording.

### 2.1 The Setup

The water works team at Gorakhpur Nagar Nigam must warn 1.4 lakh homes about a ten hour shutdown. The engineer's notice is long and formal. It names a rising main valve at the Rajghat pumping station and says supply will remain suspended. The SMS must keep four wards and the date and the time window and the tanker helpline. It must also tell people to store water.

### 2.2 What Went Wrong

The first agent wrote one version and sent it. One month the message ran to 215 characters and went out in two parts. The bill doubled to Rs 42,000. Another month a shorter version quietly dropped ward 21. Thousands of homes in that ward woke up with dry taps and no warning.

### 2.3 Score Every Version

The team added an evaluator with a score out of 100. Missing any must have fact caps the score at 50. Fitting in 160 characters earns 20 points and plain words earn 10. The optimizer gets the score and the feedback after every round. It stops at 95 or after two rounds with no progress. There is one more Indian rule to respect. Under TRAI rules every bulk SMS must match a content template registered on the DLT platform. So the team registers the winning wording as a template with the wards and the date as variable parts and reuses it every month.

![An evaluator optimizer run for the water alert. Round one scores 70 because it is 215 characters long with three hard words. In round two it fits and scores 90 but still uses suspended and valve. Round three scores 50 because ward 21 was dropped so round two stays best. Round four scores 100 at 150 characters with nothing missing](../images/aad-evaluator-optimizer-pattern/sms-run.png)

*The score fell in round three. Keeping the best version meant a bad round could never be sent by mistake.*

> 💡 **Step by Step**
> 
> - The optimizer rewrites the engineer's notice. It scores 70 because it runs to 215 characters and uses three hard words.
> - In the second version the station details are cut. It fits in 139 characters and scores 90 with suspended and valve still present.
> - The third version uses plain words but also drops ward 21. Its score is capped at 50 by the must have gate.
> - The loop keeps the second version as the best and passes the feedback on.
> - The fourth version puts ward 21 back and keeps the plain words. It scores 100 at 150 characters.
> - That clears the target of 95. One SMS part goes to each home for Rs 21,000.

---

## 3. Critic Versus Evaluator

Both patterns judge and send feedback. The difference is in what they report and how the loop ends.

| Point | Generator and Critic | Evaluator Optimizer |
|---|---|---|
| Verdict | Pass or fail | A score with feedback |
| Goal | Meet every rule | Get as good as possible within a budget |
| Stops when | The critic passes the draft | The target is met or progress stops |
| What is returned | The passing draft | The best scoring version seen |
| Good fit | Listings and letters with fixed rules | Summaries and SMS and ad copy with a quality to push |

Many real agents use both. Hard rules act as a gate and the score pushes quality above that gate. The water alert does exactly that. A missing ward is never allowed and length and wording are scored.

> **Golden Rule**
> 
> Turn every must have into a gate that caps the score. A good score must never hide a missing fact.

---

## 4. Designing the Evaluator

The evaluator decides what the optimizer chases. A weak evaluator teaches the optimizer to win points without doing the job.

![A draft first passes a gate that asks whether every must have fact is present. If not the score is capped at 50 and the missing fact is named. If yes the draft is scored on length and plain words. Both paths produce a score and feedback](../images/aad-evaluator-optimizer-pattern/evaluator-design.png)

*Gate the facts first. Score the style only after every fact is present.*

- **Gate the must haves:** Without the gate in the story a version missing ward 21 scored higher than a complete one. It was shorter and plainer.
- **Score with code where you can:** Length and required facts are exact checks. Use a model only for qualities like clarity.
- **Keep scoring stable:** The same draft must get the same score every time. A noisy evaluator makes the loop chase luck.
- **Explain the lost points:** 215 characters is over 160 tells the optimizer exactly what to fix.
- **Watch for gaming:** If the optimizer finds a way to score high that misses the point then the evaluator needs a new check.

---

## 5. Knowing When to Stop

Every round costs model calls. A clear stopping rule keeps the loop from spending money for nothing.

- **Target reached:** Stop as soon as the best score meets the target. Good enough is good enough.
- **No progress:** Stop when the best score has not improved for a set number of rounds. Two is a common choice.
- **Round limit:** A hard cap such as six rounds no matter what.
- **Cost limit:** Stop when the spend on this one output passes its budget.

Whatever ends the loop the agent returns the best version and not the latest. Optimizers often get worse in a round as round three showed. If the best version is still below the target a person should look at it before it goes out.

> **Golden Rule**
> 
> Return the best version seen and never simply the last one written.

---

## 6. Build Evaluator Optimizer in Python

This example turns the water works notice into an SMS. A scripted optimizer writes four versions. The evaluator and the stopping rules are real code.

### 6.1 The Full Code

```python
import re

HOUSEHOLDS = 140000
RUPEES_PER_PART = 0.15
SMS_LIMIT = 160

MUST_HAVE = {
    "ward 12": "12", "ward 14": "14", "ward 15": "15", "ward 21": "21",
    "date": "18 Nov", "start time": "6am", "end time": "4pm",
    "tanker number": "0551-2333444", "store water": "store water",
}
JARGON = ["rising main", "suspended", "valve"]

DRAFTS = [
    "Gorakhpur Nagar Nigam: Due to rising main valve replacement at Rajghat pumping station water supply in wards 12, 14, 15 and 21 will remain suspended on 18 Nov from 6am to 4pm. Please store water. Tanker 0551-2333444",
    "GMC: Water supply suspended in wards 12, 14, 15, 21 on 18 Nov 6am to 4pm for valve work at Rajghat. Please store water. Tanker 0551-2333444",
    "GMC: No water in wards 12, 14, 15 on 18 Nov 6am to 4pm for pipe repair. Please store water. Tanker 0551-2333444",
    "Gorakhpur Nagar Nigam: No water in wards 12, 14, 15, 21 on 18 Nov 6am to 4pm for pipe repair. Please store water the night before. Tanker 0551-2333444",
]


def optimizer(round_no, feedback):
    return DRAFTS[round_no]


def evaluator(sms):
    low = sms.lower()
    missing = [name for name, text in MUST_HAVE.items() if not re.search(rf"\b{re.escape(text.lower())}\b", low)]
    jargon = [w for w in JARGON if w in low]
    feedback = []
    if missing:
        feedback.append(f"missing {', '.join(missing)}")
    if len(sms) > SMS_LIMIT:
        feedback.append(f"{len(sms)} characters is over {SMS_LIMIT}")
    if jargon:
        feedback.append(f"hard words {', '.join(jargon)}")
    score = 70 + (20 if len(sms) <= SMS_LIMIT else 0) + max(0, 10 - 5 * len(jargon))
    if missing:
        score = min(score, 50)
    return score, feedback


def parts(sms):
    return 1 if len(sms) <= SMS_LIMIT else 2


def optimize(target=95, max_rounds=6, patience=2):
    best_sms, best_score, best_round, since_best = None, -1, 0, 0
    feedback = []
    for round_no in range(max_rounds):
        sms = optimizer(round_no, feedback)
        score, feedback = evaluator(sms)
        print(f"Round {round_no + 1}: score {score}  {len(sms)} chars  {'; '.join(feedback) or 'no issues'}")
        if score > best_score:
            best_sms, best_score, best_round, since_best = sms, score, round_no + 1, 0
        else:
            since_best += 1
            print(f"  kept the round {best_round} draft as best ({best_score})")
        if best_score >= target:
            print("  target reached")
            break
        if since_best >= patience:
            print(f"  no progress for {patience} rounds so stop")
            break
    return best_sms, best_score


sms, score = optimize()
cost = HOUSEHOLDS * parts(sms) * RUPEES_PER_PART
first_cost = HOUSEHOLDS * parts(DRAFTS[0]) * RUPEES_PER_PART
print(f"\nSend: {sms}")
print(f"Score {score}. {parts(sms)} SMS part per home. Cost Rs {cost:.0f} instead of Rs {first_cost:.0f}")
```

### 6.2 What You Will See

Save the file as `water_alert.py` and run `python water_alert.py`.

```text
Round 1: score 70  215 chars  215 characters is over 160; hard words rising main, suspended, valve
Round 2: score 90  139 chars  hard words suspended, valve
Round 3: score 50  111 chars  missing ward 21
  kept the round 2 draft as best (90)
Round 4: score 100  150 chars  no issues
  target reached

Send: Gorakhpur Nagar Nigam: No water in wards 12, 14, 15, 21 on 18 Nov 6am to 4pm for pipe repair. Please store water the night before. Tanker 0551-2333444
Score 100. 1 SMS part per home. Cost Rs 21000 instead of Rs 42000
```

### 6.3 How the Code Works

1. **MUST_HAVE.** The facts every SMS must contain. Each one is matched as a whole word so ward 14 is not found inside some other number.
2. **evaluator.** Gives 70 points for the facts and 20 for fitting in 160 characters and up to 10 for plain words. A missing fact caps the score at 50.
3. **optimizer.** Returns the next scripted version. A real one would get the feedback in its prompt.
4. **optimize.** Tracks the best version and its round. It stops at the target or after two rounds with no new best or after six rounds.
5. **parts.** Works out whether the SMS goes as one part or two so the cost can be compared.

### 6.4 Try These Changes Yourself

1. Remove the line that caps the score at 50 and see the version missing ward 21 beat the complete one.
2. Set `target` to 100 and `patience` to 1 and check where the loop stops.
3. Add a fifth version with a new hard word and watch the loop keep round four as best.

---

## 7. Common Mistakes

Most problems with this pattern come from a weak evaluator or from returning the wrong version.

### 7.1 Mistakes Teams Make

- Scoring must have facts as ordinary points that style can outweigh.
- Sending the last version instead of the best one.
- Using a model score that changes from run to run on the same draft.
- Giving the optimizer only a number and no reason for lost points.
- Running a fixed number of rounds even after the target is met.
- Never checking whether a high scoring version actually does the job.

> **Golden Rule**
> 
> Read a sample of the top scoring outputs yourself. A score that rises while quality falls means the evaluator is being gamed.

---

## 8. Interview Questions

These questions check whether you can design the loop and its evaluator safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the Evaluator Optimizer pattern? | An optimizer writes versions and an evaluator scores each one with feedback until the target is met. |
| How does it differ from a critic? | It gives a score to push quality up instead of a pass or fail. |
| Which version should the loop return? | The best scoring one seen. Not the last one. |
| How do you protect must have facts? | Make them a gate that caps the score when any is missing. |
| When should the loop stop? | At the target or when progress stalls or at a round or cost limit. |
| What is evaluator gaming? | The optimizer finds a way to score high without doing the real job. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The evaluator scores every version and explains the lost points.
- Must have facts are gates and style is scored on top.
- Keep the best version because a later round can be worse.
- Stop at the target or when the score stops improving.
- Check top scoring outputs by hand to catch a gamed evaluator.

### 9.2 What Comes Next

So far each agent handled one kind of request. The next lesson **Routing Pattern** shows how an agent sends very different requests to the handler best suited for each one.

