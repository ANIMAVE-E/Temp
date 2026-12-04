# Reflection Workflow

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reflection-workflow

A reflection loop drafts something and reviews it and then revises it. The lessons **Reflection Pattern** and **Evaluator-Optimizer Pattern** in **Agent Reasoning Patterns** covered the loop itself. They showed how to write a checklist and when to stop. Putting that loop inside a real workflow raises new questions. Which checks run first? What gets revised? Which version wins when the loop ends without a pass? Who sees the history?

![A reflection workflow. An LLM writes the draft. Code checks it against the chart. When it passes an LLM reviews it for plain words and a pass makes it ready. Issues from either check go to an LLM step that fixes only the flagged parts and the draft returns to the code checks](../images/aad-reflection-workflow/overview.png)

*Cheap code checks run before the LLM review. Each revision fixes the listed issues and goes back through every check.*

This lesson covers the parts a production workflow adds around the loop. Layered review and targeted revisions come first. Then a version history and a clear exit to a person. A Python example then runs three discharge summaries through the loop and picks the best version when one never passes.

---

## 1. Understanding the Reflection Workflow

These words describe the parts around the loop.

- **Review layer:** One kind of check in the review. Code checks and LLM review are separate layers.
- **Issue list:** The exact problems a review found. The revision step receives this list.
- **Targeted revision:** A revision that fixes only the listed issues and leaves the rest alone.
- **Version history:** Every draft with its round number and its issues.
- **Regression:** A revision that is worse than an earlier version.
- **Escalation:** Handing the best version and the history to a person when the loop runs out of rounds.
- **Round count:** How many rounds each item needed. It is the main health signal for the loop.

> 💡 **Think of It Like This**
> 
> Think of the checking table at a silk weaving centre in Bhagalpur. A finished saree is first measured with a tape and its thread count is checked with a gauge. Only then does the master weaver look at the design and the finish.
> 
> A flaw is marked with chalk so the weaver repairs that spot and does not weave the whole saree again. Every saree has a card showing each check and repair. A saree that fails three times goes to the master for a final decision.
> 
> **The tape and gauge are the code checks and the master's look is the LLM review. A chalk mark is the issue list for a targeted revision. And the card works as the version history.**

---

## 2. A Real Story: The Missing Blood Pressure Tablet

Bhagalpur is the main medical centre for many districts of eastern Bihar. Patients often travel hours from villages and go home with a printed discharge summary as their only guide.

### 2.1 The Setup

A private hospital in Bhagalpur used an LLM to write discharge summaries from the case notes and the medicine chart. Dr Ritu Jha wanted every summary to list each medicine with its dose in plain words along with the date of the next visit. Developer Aman Mishra added a reflection loop. The model wrote a draft and then a second prompt asked whether the summary was good. If not the model rewrote it. The loop ran up to five times and used the last version.

### 2.2 What Went Wrong

For one patient the first draft listed all three medicines but missed the follow up date. The review asked for the date. The full rewrite added the date and dropped the blood pressure tablet. That version passed a vague review and was printed. The patient's son noticed the missing tablet only because he remembered the doctor saying it.

Other problems showed up in the logs. Some summaries looped five times on comments about tone. Doctors who signed the summaries saw only the final text and not the earlier drafts.

![Comparison of two loops. Rewrite until it looks good dropped a blood pressure tablet and always used the last version and looped five times on style while doctors saw no history. The checked reflection workflow checked medicines and doses and dates in code and fixed only flagged issues and kept every version and sent the best one with its history to the doctor after three rounds](../images/aad-reflection-workflow/rewrite-vs-checked.png)

*The writer model was the same. The workflow decided what was checked and which version reached the patient.*

### 2.3 Rebuilding the Loop

Aman and Dr Jha rebuilt it in one week.

> 💡 **Step by Step**
> 
> - Code compares every draft with the medicine chart. Each medicine must appear with the same dose and timing as the chart and the visit date must match.
> - Only a draft that passes the code checks goes to an LLM review for plain words and short forms like BD or HS.
> - The revision prompt receives the exact issue list and is told to leave every other line alone.
> - Every version is saved with its issue count. A version with more issues than the one before is flagged.
> - After three rounds the loop stops. The version with the fewest issues goes to the doctor with all versions attached.
> - A weekly report shows how many summaries passed in round one and how many reached a doctor.

---

## 3. Layered Review

Not every check needs a model. Put the cheap and exact checks first and save the LLM for what only a model can judge.

| Layer | What It Checks | Cost | Example From the Story |
|---|---|---|---|
| Code checks | Facts that can be compared with data | Almost free and exact | Every chart medicine has a dose |
| LLM review | Meaning and tone and clarity | One model call | Short forms a patient may not understand |
| Person | Anything the loop could not settle | A doctor's time | A summary that failed three rounds |

Running code checks first has two benefits. Most failures are caught without a model call. The LLM review also sees only drafts whose facts are already right so it can focus on wording.

> **Golden Rule**
> 
> Check facts with code before asking a model to review anything. A reviewer model should never be the only thing that checks a fact your data can confirm.

---

## 4. Revise Only What Was Flagged

A full rewrite gives the model a chance to break what was already right. That is how the blood pressure tablet disappeared.

- **Pass the issue list:** The revision prompt names each problem exactly. Pantoprazole has no dose is better than please improve the summary.
- **Ask for the smallest change:** Tell the model to fix those issues and keep every other line as it is.
- **Check everything again:** A revised draft goes through all review layers and not just the one that failed.
- **Compare with the last version:** A revision with more issues than before is a regression and must be noted.

---

## 5. Keep Every Version

The last version is not always the best one. A loop that keeps every version can choose.

![A version history. Round 1 had 1 issue with no dose for one medicine. The second round had 2 issues and was worse so it is never chosen. Round 3 had 1 issue with the short form HS. The best is round 1 which is sent to the doctor with all three versions](../images/aad-reflection-workflow/versions.png)

*Round 2 made things worse. The workflow picked the best version instead of the last one.*

Choose by the number of issues. When two versions tie pick the earlier one because it had fewer changes made to it. Save the history with the final output so a doctor or an auditor can see what the model tried and what each check found.

---

## 6. Escalation and Round Counts

A loop needs a planned exit and a way to tell whether it is healthy.

- **A hard round limit:** Two or three rounds fix most problems. More rounds mostly add cost.
- **Escalate with history:** The person gets the best version and the issue list and every earlier version.
- **Watch round counts:** When most items need three rounds the writing prompt is the problem and not the review.
- **Watch regressions:** Frequent regressions mean the revision prompt is changing too much.
- **Budget per batch:** Cap the total model calls for a day of summaries so one bad prompt cannot run up a large bill.

---

## 7. Build the Reflection Workflow in Python

This example runs three discharge summaries through the loop. The writer and reviewer are scripted stand ins so it runs without an API key. One summary passes at once and one passes after a fix. The third regresses and then runs out of rounds.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from collections import Counter

MAX_ROUNDS = 3
SHORT_FORMS = {"BD": "twice a day", "OD": "once a day", "HS": "at bedtime", "SOS": "when needed"}
CALLS = Counter()

CHARTS = {
    "BGP-311": {"meds": {"Amoxicillin": "500 mg three times a day", "Paracetamol": "650 mg when there is fever"}, "follow_up": "7 Nov"},
    "BGP-312": {"meds": {"Metformin": "500 mg twice a day", "Amlodipine": "5 mg once a day"}, "follow_up": "14 Nov"},
    "BGP-313": {"meds": {"Pantoprazole": "40 mg before breakfast", "Domperidone": "10 mg before meals", "Lactulose": "15 ml at bedtime"}, "follow_up": "10 Nov"},
}

SCRIPT = {
    ("BGP-311", 1): {"meds": dict(CHARTS["BGP-311"]["meds"]), "follow_up": "7 Nov", "words": []},
    ("BGP-312", 1): {"meds": {"Metformin": "500 mg BD", "Amlodipine": "5 mg once a day"}, "follow_up": None, "words": ["BD"]},
    ("BGP-312", 2): {"meds": dict(CHARTS["BGP-312"]["meds"]), "follow_up": "14 Nov", "words": []},
    ("BGP-313", 1): {"meds": {"Pantoprazole": None, "Domperidone": "10 mg before meals", "Lactulose": "15 ml at bedtime"}, "follow_up": "10 Nov", "words": []},
    ("BGP-313", 2): {"meds": {"Pantoprazole": "40 mg before breakfast", "Lactulose": "15 ml at bedtime"}, "follow_up": None, "words": []},
    ("BGP-313", 3): {"meds": {"Pantoprazole": "40 mg before breakfast", "Domperidone": "10 mg before meals", "Lactulose": "15 ml HS"}, "follow_up": "10 Nov", "words": ["HS"]},
}


def llm_write(case, rnd, issues):
    CALLS["write"] += 1
    return SCRIPT[(case, rnd)]


def plain(dose):
    return " ".join(SHORT_FORMS.get(w, w) for w in dose.split())


def code_checks(case, draft):
    chart, issues = CHARTS[case], []
    for name, dose in chart["meds"].items():
        if name not in draft["meds"]:
            issues.append(f"{name} is missing")
        elif draft["meds"][name] is None:
            issues.append(f"{name} has no dose")
        elif plain(draft["meds"][name]) != dose:
            issues.append(f"{name} dose does not match the chart")
    for name in draft["meds"]:
        if name not in chart["meds"]:
            issues.append(f"{name} is not on the chart")
    if draft["follow_up"] != chart["follow_up"]:
        issues.append("follow up date is missing or wrong")
    return issues


def llm_review(draft):
    CALLS["review"] += 1
    return [f"{w} is a short form patients may not understand" for w in draft["words"] if w in SHORT_FORMS]


def reflect(case):
    versions, issues = [], []
    for rnd in range(1, MAX_ROUNDS + 1):
        draft = llm_write(case, rnd, issues)
        issues = code_checks(case, draft)
        if not issues:
            issues = llm_review(draft)
        versions.append((rnd, draft, issues))
        print(f"  round {rnd}  issues {len(issues)}  {' ; '.join(issues) or 'all checks passed'}")
        if len(versions) > 1 and len(issues) > len(versions[-2][2]):
            print(f"           worse than round {rnd - 1} so this version will not be chosen")
        if not issues:
            return rnd, "PASSED"
    best = min(versions, key=lambda v: (len(v[2]), v[0]))
    return best[0], f"SENT TO DOCTOR with round {best[0]} as the best of {len(versions)} versions"


results = Counter()
for case in CHARTS:
    print(f"== {case}")
    rnd, outcome = reflect(case)
    print(f"  {outcome}")
    results["passed in round 1" if outcome == "PASSED" and rnd == 1 else "passed after a revision" if outcome == "PASSED" else "sent to a doctor"] += 1
    print()

print("Batch report")
for key, n in results.items():
    print(f"  {key:<24} {n}")
print(f"  model calls  write {CALLS['write']}  review {CALLS['review']}")
```

### 7.2 What You Will See

Save the file as `discharge_reflection.py` and run `python discharge_reflection.py`.

```text
== BGP-311
  round 1  issues 0  all checks passed
  PASSED

== BGP-312
  round 1  issues 1  follow up date is missing or wrong
  round 2  issues 0  all checks passed
  PASSED

== BGP-313
  round 1  issues 1  Pantoprazole has no dose
  round 2  issues 2  Domperidone is missing ; follow up date is missing or wrong
           worse than round 1 so this version will not be chosen
  round 3  issues 1  HS is a short form patients may not understand
  SENT TO DOCTOR with round 1 as the best of 3 versions

Batch report
  passed in round 1        1
  passed after a revision  1
  sent to a doctor         1
  model calls  write 6  review 3
```

### 7.3 How the Code Works

1. **CHARTS.** The source of truth. Each case has its medicines with doses and a follow up date.
2. **code_checks.** The first layer. It finds missing medicines and missing doses and extra medicines and a wrong date. It also expands short forms with `plain` and flags any dose that differs from the chart.
3. **llm_review.** The second layer. It runs only when the code checks pass and flags short forms.
4. **reflect.** Runs up to three rounds and keeps every version. It flags a round that is worse than the one before.
5. **best.** When no round passes it picks the version with the fewest issues and the earliest round on a tie.
6. **Batch report.** Counts how items ended and how many model calls were used.

Look at BGP-312. Its first draft also used the short form BD. The review never saw it because the missing date failed the code checks first. The revision fixed both and the second round passed.

### 7.4 Try These Changes Yourself

1. Set `MAX_ROUNDS` to 2 and see which version of BGP-313 is sent to the doctor.
2. Change the tie rule to prefer the latest version and compare the result.
3. Add a code check that refuses any dose written without a unit such as mg.

---

## 8. Common Mistakes

Reflection loops often look fine in a demo and fail quietly in production.

### 8.1 Mistakes Teams Make

- Asking a model whether a draft is good instead of checking specific issues.
- Rewriting the whole output when only one line was wrong.
- Always keeping the last version even when an earlier one was better.
- Running the LLM review before cheap code checks.
- Letting the loop run many rounds on style comments.
- Hiding the history from the person who signs off.

> **Golden Rule**
> 
> Keep every version and choose the best one by its issues. The last version of a loop is only the most recent and not always the most correct.

---

## 9. Interview Questions

These questions check whether you can run reflection safely inside a workflow.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why run code checks before an LLM review? | They are cheap and exact and they catch most fact errors without a model call. |
| What is a targeted revision? | A revision that fixes only the listed issues and leaves the rest unchanged. |
| What is a regression in a reflection loop? | A revision that has more issues than an earlier version. |
| Which version should be used when no round passes? | The one with the fewest issues. Earliest wins a tie. |
| What should a person receive on escalation? | The best version and its issues and every earlier version. |
| What does a high round count tell you? | The writing prompt needs work more than the review does. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Layer the review with code checks first and an LLM review after.
- Pass an exact issue list and revise only what was flagged.
- Keep every version and choose the best one and not the last.
- Stop after a few rounds and escalate with the full history.
- Track round counts and regressions to see if the loop is healthy.

### 10.2 What Comes Next

Some processes allow only certain moves from each stage. The next lesson **State Machine-Based Workflows** shows how to model those stages and the moves between them.

