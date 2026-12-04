# Regression Testing

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-regression-testing

Agents change all the time. A prompt is edited and a model is upgraded. A tool gets a new field or a library is updated. Each change can fix one thing and quietly break another. **Regression testing** means rerunning a saved set of cases after every change to catch features that worked before and now fail. The results of the live version are saved as a baseline. After a change the same cases run again and are compared one by one. A total score is not enough because the same total can hide new breaks balanced by new fixes. Any newly broken case blocks the release until it is understood.

![Results of the live version are saved. Any change to the model or prompt or tools triggers a rerun of all saved cases. Results are compared one case at a time. Any new break blocks the release](../images/aad-regression-testing/overview.png)

*What worked yesterday must work today.*

This lesson covers what triggers regression tests and how to compare runs. It also covers handling agents that vary between runs. A Python example then compares two versions of an order reader that score the same but fail on different cases.

---

## 1. Understanding Regression Testing

These words describe catching breaks after a change.

- **Regression:** Something that worked before and stopped working after a change.
- **Regression suite:** The saved set of cases rerun after every change.
- **Baseline:** The saved results of the current live version.
- **Newly broken:** A case that passed in the baseline and fails now.
- **Newly fixed:** A case that failed in the baseline and passes now.
- **Flaky case:** A case whose result changes between runs with no code change.

> 💡 **Think of It Like This**
> 
> Think of a pineapple collection centre in Nongpoh that buys a new weighing machine. It reads faster and handles big loads better than the old one.
> 
> Before using it the manager weighs ten known baskets on both machines. Eight match. Two show different weights even though the new machine handles heavy loads the old one could not.
> 
> **The ten known baskets are the regression suite. The old machine's readings are the baseline. The two baskets that now differ are the newly broken cases.**

---

## 2. A Real Story: Fifth of March

Nongpoh is the headquarters of Ri Bhoi district in Meghalaya on the highway from Guwahati to Shillong. The district is known for its sweet pineapples.

### 2.1 The Setup

A pineapple growers society in Nongpoh used an agent to read pickup requests from traders and schedule trucks. Secretary Pynshai Marbaniang wanted more requests handled by chat. Developer Ibashisha Nongrum tested each change by checking the total score on a set of requests.

### 2.2 What Went Wrong

A model upgrade began reading amounts written in words such as two hundred. The total score stayed the same so the upgrade went live. The new model also read dates month first. A pickup on 5/3 meant 5 March to the traders but became 3 May in the schedule.

For two weeks trucks reached some farms on the wrong day. Ripe fruit spoiled in the heat while trucks went to farms that had nothing ready.

![A model upgrade left the total score unchanged. Dates were read month first. Trucks arrived on the wrong day](../images/aad-regression-testing/same-score.png)

*Same total and different failures.*

### 2.3 Comparing Case by Case

Ibashisha set up regression testing.

> 💡 **Step by Step**
> 
> - The results of the live version were saved as a baseline.
> - Every change to the model or prompt or tools triggered a full rerun.
> - Each case result was checked against the baseline and not only the total.
> - Newly broken cases were printed with what was expected and what came back.
> - Any newly broken case blocked the release.
> - Each real incident added a new case to the suite.

---

## 3. What Triggers a Rerun

Any change that can affect behaviour should run the suite.

![A model change and a prompt edit and a tool or schema change and a library update all feed the regression suite](../images/aad-regression-testing/changes.png)

*Every change gets a rerun.*

- **Model change:** New versions often change small habits such as date formats. Pin a dated model snapshot in production instead of a moving alias that points to the latest model so an upgrade only happens when you choose it and after the suite has run.
- **Prompt edit:** One new line can shift how the whole prompt is read.
- **Tool change:** New fields or renamed ones can break calls.
- **Library update:** Parsing and formatting code can change underneath.
- **Data change:** A new document set for retrieval or a changed lookup table changes answers even when no code changed.

---

## 4. Comparing Runs

The comparison is where regressions show up.

| Baseline | Now | Meaning |
|---|---|---|
| Pass | Pass | Still working |
| Pass | Fail | Newly broken and blocks release |
| Fail | Pass | Newly fixed |
| Fail | Fail | Known failure |

> **Golden Rule**
> 
> Compare results case by case and never by total alone. Three new breaks and three new fixes give the same total and very different users.

---

## 5. Handling Variation

Agents can vary between runs so regressions must be read with care.

- **Reduce randomness where you can:** Use a low temperature when the model accepts it and a seed where the provider offers one. Neither guarantees identical output because providers describe seeds as best effort and many reasoning models do not accept a temperature at all. So the suite must cope with some variation.
- **Run several times:** Run each case three to five times and record its pass rate. A case that passed five of five in the baseline and now passes two of five is a regression even if it passed on one run.
- **Mark flaky cases:** Track them apart and work to steady them. A tighter output format or a structured output schema often helps.
- **Save the baseline with each release:** Always compare with what is live.
- **Keep it fast:** A suite that runs in minutes gets run on every change. Run a small smoke set on every pull request and the full suite before each release.

### 5.1 Checking Answers That Are Not Exact

The order reader in this lesson has exact answers so a plain equality check works. Most agent replies are free text. For those the regression suite reuses the checks from earlier lessons in this module.

| Output | Check that works |
|---|---|
| Structured fields such as amount and date | Exact match on each field |
| Tool calls | Right tool and right arguments as in Tool Selection Accuracy |
| Free text answers | Required facts present plus an LLM judge score as in LLM-as-Judge |
| Answers from documents | Groundedness check against the retrieved text |
| Scores such as a judge rating | A tolerance such as no case drops by more than one point |

When a judge model is part of the check pin the judge model and its prompt too. If the judge changes at the same time as the agent you cannot tell which one moved the score.

### 5.2 Running the Suite in CI

Regression tests only help if they run without anyone remembering to run them. Teams wire the suite into CI such as GitHub Actions so it runs on every pull request that touches prompts or tools or model settings. The job fails when any case is newly broken. Open source tools such as promptfoo and DeepEval and hosted ones such as LangSmith experiments give you datasets and side by side run comparison and CI hooks. The idea underneath is always the one in this lesson: a saved baseline and a case by case diff.

---

## 6. Regression Tests in Python

This example reads pickup requests for amount and date. Version 1 reads only digits and reads dates day first. Version 2 also reads amounts in words but reads dates month first. The results of version 1 are saved as a baseline. Version 2 is run on the same eight cases and each result is checked against the baseline.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import json
import re

WORDS = {"one": 1, "two": 2, "three": 3, "five": 5, "ten": 10, "hundred": 100}

CASES = [
    ("R01", "Pick up 200 pineapples on 5/3", {"qty": 200, "date": "05 Mar"}),
    ("R02", "Need 150 pieces on 12/4", {"qty": 150, "date": "12 Apr"}),
    ("R03", "two hundred pineapples tomorrow", {"qty": 200, "date": "tomorrow"}),
    ("R04", "300 on 13/11 please", {"qty": 300, "date": "13 Nov"}),
    ("R05", "Book 1,200 pineapples for 20/6", {"qty": 1200, "date": "20 Jun"}),
    ("R06", "ten crates on 7/7", {"qty": 10, "date": "07 Jul"}),
    ("R07", "Send 80 to Umiam on 9/2", {"qty": 80, "date": "09 Feb"}),
    ("R08", "five hundred tomorrow", {"qty": 500, "date": "tomorrow"}),
]

MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


def read_qty(text, words_ok):
    m = re.search(r"\d[\d,]*", text.split(" on ")[0].split(" for ")[0])
    if m:
        return int(m.group().replace(",", ""))
    if not words_ok:
        return None
    value = 0
    for w in text.lower().split():
        if w in WORDS:
            v = WORDS[w]
            value = value * v if v == 100 and value else value + v
    return value or None


def read_date(text, day_first):
    if "tomorrow" in text.lower():
        return "tomorrow"
    m = re.search(r"(\d{1,2})/(\d{1,2})", text)
    if not m:
        return None
    a, b = int(m.group(1)), int(m.group(2))
    day, month = (a, b) if day_first else (b, a)
    if month > 12:
        day, month = month, day
    return f"{day:02d} {MONTHS[month - 1]}"


def agent_v1(text):
    return {"qty": read_qty(text, words_ok=False), "date": read_date(text, day_first=True)}


def agent_v2(text):
    return {"qty": read_qty(text, words_ok=True), "date": read_date(text, day_first=False)}


def run(agent):
    return {cid: agent(msg) == want for cid, msg, want in CASES}


def main():
    baseline = run(agent_v1)
    print("Baseline saved from version 1")
    print("  " + json.dumps(baseline))
    current = run(agent_v2)
    print()
    print(f"Version 1 passes {sum(baseline.values())} of {len(CASES)}")
    print(f"Version 2 passes {sum(current.values())} of {len(CASES)}")
    print()
    broken = [c for c in baseline if baseline[c] and not current[c]]
    fixed = [c for c in baseline if not baseline[c] and current[c]]
    print(f"Newly broken {len(broken)}")
    for cid, msg, want in CASES:
        if cid in broken:
            print(f"  {cid} {msg!r}  wanted {want}  got {agent_v2(msg)}")
    print(f"Newly fixed {len(fixed)}  {' '.join(fixed)}")
    print()
    print("Release " + ("blocked until the broken cases pass" if broken else "allowed"))


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as regression_tests.py and run `python regression_tests.py`.

```text
Baseline saved from version 1
  {"R01": true, "R02": true, "R03": false, "R04": true, "R05": true, "R06": false, "R07": true, "R08": false}

Version 1 passes 5 of 8
Version 2 passes 5 of 8

Newly broken 3
  R01 'Pick up 200 pineapples on 5/3'  wanted {'qty': 200, 'date': '05 Mar'}  got {'qty': 200, 'date': '03 May'}
  R02 'Need 150 pieces on 12/4'  wanted {'qty': 150, 'date': '12 Apr'}  got {'qty': 150, 'date': '04 Dec'}
  R07 'Send 80 to Umiam on 9/2'  wanted {'qty': 80, 'date': '09 Feb'}  got {'qty': 80, 'date': '02 Sep'}
Newly fixed 3  R03 R06 R08

Release blocked until the broken cases pass
```

### 6.3 How the Code Works

1. **CASES.** Eight requests with the expected amount and date.
2. **read_qty and read_date.** Shared helpers with switches for words and date order.
3. **agent_v1 and agent_v2.** The live version and the upgrade.
4. **run.** Returns pass or fail for every case id.
5. **main.** Saves the baseline and lists newly broken and newly fixed cases.

Look at the totals. Both versions passed five of eight so a total check would allow the upgrade. Case by case three requests broke because 5/3 became 3 May. Three others were fixed because amounts in words now worked. The release was blocked until the broken cases passed.

### 6.4 Saving the Baseline for CI

In real use the baseline lives in a file that is saved when a version goes live. This second script sits next to regression_tests.py. Run it once with `--save` to store the live results and then without it after each change. It exits with code 1 when anything is newly broken so a CI job fails on its own.

```python
import json
import sys
from pathlib import Path

from regression_tests import agent_v1, agent_v2, run

BASELINE = Path("baseline.json")


def main():
    if "--save" in sys.argv:
        results = run(agent_v1)
        BASELINE.write_text(json.dumps(results, indent=2))
        print(f"Baseline saved for {len(results)} cases")
        return 0
    baseline = json.loads(BASELINE.read_text())
    current = run(agent_v2)
    broken = sorted(c for c, ok in baseline.items() if ok and not current.get(c, False))
    print(f"Checked {len(current)} cases against {BASELINE}")
    if broken:
        print("FAIL newly broken " + " ".join(broken))
        return 1
    print("PASS no newly broken cases")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

Run `python check_regressions.py --save` and then `python check_regressions.py`.

```text
Baseline saved for 8 cases
Checked 8 cases against baseline.json
FAIL newly broken R01 R02 R07
```

### 6.5 Try These Changes Yourself

1. Make version 2 read dates day first and rerun.
2. Add a case with a date like 25/12 and see both versions.
3. Change agent_v2 in regression_tests.py and run check_regressions.py again until it prints PASS.

---

## 7. Common Mistakes

These mistakes let old features break quietly.

### 7.1 Mistakes Teams Make

- Checking only the total score.
- Not saving a baseline from the live version.
- Skipping the suite for small prompt edits.
- Ignoring flaky cases.
- Not adding cases after incidents.
- Letting the suite grow so slow nobody runs it.
- Using a moving model alias so the model changes without any test run.
- Treating one lucky pass as proof that a flaky case is fixed.

> **Golden Rule**
> 
> Rerun the suite after every model upgrade. A new model can improve many things and still change a small habit your users depend on.

---

## 8. Interview Questions

These questions check whether you can design regression tests.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a regression? | Something that worked before and broke after a change. |
| What is a baseline? | Saved results of the live version. |
| Why compare case by case? | Equal totals can hide new breaks. |
| What triggers a rerun? | Changes to the model or prompt or tools or libraries. |
| How do you handle flaky cases? | Run several times and track them apart. |
| What should block a release? | Any case that passed before and fails now. |
| How do you regression test free text answers? | Required facts plus a pinned judge model with a tolerance per case. |
| Why pin model versions? | So the model only changes when you choose and after the suite runs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Save a baseline from the live version.
- Rerun the suite after every change.
- Check each case against the baseline.
- Block on newly broken cases.
- Add a case after every incident.

### 9.2 What Comes Next

Tests should also try to break the agent on purpose. The next lesson **Adversarial Testing** covers attacking your own agent.

