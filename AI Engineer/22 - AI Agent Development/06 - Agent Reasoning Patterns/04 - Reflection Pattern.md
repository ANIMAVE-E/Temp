# Reflection Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reflection-pattern

Most people catch their own mistakes when they read their work a second time. A letter that looked fine while writing it suddenly shows a missing date or a wrong total. Models are no different. A first draft from a model often breaks a rule or two that the model knows perfectly well. The Reflection pattern makes the agent review its own draft against clear criteria and fix what it finds before anyone else sees it.

![The agent writes a draft and reviews it against a checklist. With no issues it sends the draft. With issues it revises using the issue list and reviews again. If the round limit is hit it hands the draft to a person](../images/aad-reflection-pattern/overview.png)

*Write and review and revise until the checklist passes or the round limit is reached.*

This lesson explains how reflection works and why a vague self review achieves almost nothing. You will learn how to write a checklist that catches real problems and how many rounds to allow. You will also build a reflection loop in Python that catches a problem the first revision itself created.

---

## 1. Understanding Reflection

The idea became popular through two 2023 research papers named Self-Refine and Reflexion. Both showed that a model can improve its output when it gets specific feedback on a draft. Reflection has a few simple parts. The checklist is the one that decides whether the whole pattern works.

- **Draft:** The first output from the model. It could be a letter or a reply or a database query.
- **Checklist:** The list of things a good output must have. It comes from the person or system that will receive the output.
- **Review:** Checking the draft against every item on the checklist and listing what fails.
- **Issue list:** The specific problems found in the review. Each one says what is wrong and where.
- **Revision:** A new draft written with the issue list in front of the model.
- **Round limit:** The most review and revise cycles allowed before a person takes over.

> 💡 **Think of It Like This**
> 
> Think of a student in Vellore with ten minutes left in a physics board exam. A careless student flips through the answer sheet and feels it looks fine.
> 
> A careful student checks each answer against what the marking scheme rewards. Is the formula written? Are the units there? Is the diagram labelled? They find two missing units and one unlabelled diagram and fix them.
> 
> **The answers are the draft. What the marking scheme rewards is the checklist. Going answer by answer is the review. The three fixes are the revision. The bell at the end of the exam is the round limit.**

---

## 2. A Real Story: The Letters the Insurer Sent Back

When a patient with health insurance is admitted the hospital asks the insurer to approve cashless treatment. A letter that is missing anything gets sent back and the approval waits.

### 2.1 The Setup

Meena Thomas manages the insurance desk at a large hospital in Vellore. Her team sends around forty pre authorisation letters a day. Each insurer has a fixed list of what a letter must contain. The policy number and the diagnosis with its ICD code and a cost estimate that adds up. It also needs the treating doctor's registration number and a clear reason why the patient must stay in hospital.

### 2.2 What Went Wrong

The first agent wrote each letter from the patient record and sent it straight away. Four letters in ten came back from the insurer with a query. Each query delayed approval by most of a day while the family waited at the billing counter. The team then added a step that asked the model to check its letter. The reply said the letter looked complete and professional. Yet the same letters kept coming back.

### 2.3 Reviewing Against the Insurer's List

The fix was to give the review step the insurer's actual list. Some items are checked by code. A judgement item is checked by the model. Every failed item becomes a line in the issue list that goes back for revision.

![A reflection run for R. Selvam's letter. Draft one fails three checks for the ICD code and the cost total and the doctor registration. In draft two those are fixed but it cuts the reason for the hospital stay. Draft three restores the reason and all five checks pass. The letter is sent and approved the same afternoon](../images/aad-reflection-pattern/letter-run.png)

*The second draft fixed three problems and created a new one. Only a full second review caught it.*

> 💡 **Step by Step**
> 
> - The agent writes the first draft for R. Selvam from the patient record.
> - The review runs all five checks. Three fail. The ICD code is missing and the cost lines add to Rs 2,35,000 while the estimate says Rs 2,45,000. The doctor's registration number is also missing.
> - Both the issue list and the draft go back to the model.
> - The second draft fixes all three problems. While tidying the letter it also cuts the reason down to one short line.
> - The full review runs again and catches the weak reason.
> - The third draft restores the full reason. All five checks pass and the letter is sent.

---

## 3. Vague Review Versus a Checklist

Asking a model whether its own work is good rarely helps. The model tends to approve what it just wrote. A 2023 Google DeepMind study titled Large Language Models Cannot Self-Correct Reasoning Yet found that self review with no outside feedback often left answers unchanged and sometimes made correct answers wrong. A checklist turns the vague question into many small questions that each have a clear answer.

| Point | Is This Good? | Checklist Review |
|---|---|---|
| What the model is asked | One broad question about quality | One narrow question per item |
| Typical reply | Looks complete and professional | ICD code missing. Totals do not match |
| Can it find a missing item? | Rarely. It cannot see what is absent | Yes. Each required item is named |
| Useful for revision? | No. There is nothing to fix | Yes. Each issue is a fix to make |

> **Golden Rule**
> 
> Never ask a model if its work is good. Ask whether each named requirement is met.

---

## 4. Writing a Good Checklist

The checklist should come from whoever receives the output. Meena's list came straight from the insurers' own rejection reasons. It mixes two kinds of checks.

![A draft goes through code checks for the ICD format and the sums and the registration number. It also goes through model checks such as whether the reason justifies a hospital stay. Both feed one issue list which goes to the revision](../images/aad-reflection-pattern/check-kinds.png)

*Code checks what can be measured. The model checks what needs judgement. Both feed one list.*

- **Use code where you can:** Formats and sums and required fields are checked exactly by code. A model might miss that two numbers do not add up.
- **Use the model for judgement:** Whether a reason is convincing or a tone is polite needs a model. Ask one narrow question for each.
- **Make each issue specific:** Cost lines add to 2,35,000 not 2,45,000 is far more useful than costs look wrong.
- **Build the list from real failures:** Every rejection reason from the receiver becomes a new item.
- **Keep it short:** Five to ten items that really matter work better than forty that the model skims.

---

## 5. How Many Rounds

Each round costs a model call or two. Reflection should end as soon as it stops paying off.

- **Review the whole draft every round:** A revision can break something that passed before. Draft two in the story did exactly that.
- **Stop when the list is empty:** Do not run another round just because rounds are left.
- **Stop when nothing improves:** If the same issue appears twice in a row the model cannot fix it alone.
- **Set a small limit:** Two or three rounds catch most problems. After that hand the draft and its issue list to a person.

Reflection also has a blind spot. The model reviewing the draft is the same model that wrote it. It may share the same wrong belief in both roles. **Generator and Critic Pattern** covers how a separate reviewer closes that gap.

> **Golden Rule**
> 
> Review the full draft after every revision. A fix in one place can break another place.

---

## 6. Build Reflection in Python

This example writes the cashless letter with three scripted drafts. The checks are real code and they decide what happens next.

### 6.1 The Full Code

```python
import re

COSTS = {"room 4 days": 24000, "angioplasty with stent": 160000, "medicines": 35000, "tests": 16000}

DRAFTS = [
    {
        "patient": "R. Selvam, 58, policy HS-7741902",
        "diagnosis": "Heart attack with a blocked artery",
        "costs": COSTS,
        "estimate": 245000,
        "doctor": "Dr. Anitha Paul, Cardiology",
        "reason": "ECG and troponin show a heart attack. Angioplasty and three days of monitoring in the cardiac unit are needed so care at home is not safe.",
    },
    {
        "patient": "R. Selvam, 58, policy HS-7741902",
        "diagnosis": "Heart attack with a blocked artery I21.4",
        "costs": COSTS,
        "estimate": 235000,
        "doctor": "Dr. Anitha Paul, Cardiology, Reg TNMC-61254",
        "reason": "Angioplasty is planned.",
    },
    {
        "patient": "R. Selvam, 58, policy HS-7741902",
        "diagnosis": "Heart attack with a blocked artery I21.4",
        "costs": COSTS,
        "estimate": 235000,
        "doctor": "Dr. Anitha Paul, Cardiology, Reg TNMC-61254",
        "reason": "ECG and troponin show a heart attack. Angioplasty and three days of monitoring in the cardiac unit are needed so care at home is not safe.",
    },
]


def fake_model_write(round_no, issues):
    return DRAFTS[round_no]


def fake_model_self_review(draft):
    return "The letter looks complete and professional."


def check_policy(d):
    if not re.search(r"policy [A-Z]{2}-\d{7}", d["patient"]):
        return "Policy number missing"


def check_icd(d):
    if not re.search(r"\b[A-Z]\d{2}\.\d\b", d["diagnosis"]):
        return "ICD code missing from the diagnosis"


def check_costs(d):
    total = sum(d["costs"].values())
    if total != d["estimate"]:
        return f"Cost lines add to {total} not {d['estimate']}"


def check_doctor(d):
    if not re.search(r"Reg [A-Z]+-\d+", d["doctor"]):
        return "Doctor registration number missing"


def check_reason(d):
    if not ("monitoring" in d["reason"] and "not safe" in d["reason"]):
        return "Reason does not say why a hospital stay is needed"


CHECKS = [check_policy, check_icd, check_costs, check_doctor, check_reason]


def reflect(draft):
    return [issue for issue in (check(draft) for check in CHECKS) if issue]


def write_with_reflection(max_rounds=3):
    issues = []
    for round_no in range(max_rounds):
        draft = fake_model_write(round_no, issues)
        issues = reflect(draft)
        print(f"Draft {round_no + 1}: {len(CHECKS) - len(issues)} of {len(CHECKS)} checks pass")
        for issue in issues:
            print(f"  fix: {issue}")
        if not issues:
            return draft, "send"
    return draft, "hand to Meena"


first = DRAFTS[0]
print("Vague self review")
print(f"  Model says: {fake_model_self_review(first)}")
print(f"  Checklist finds {len(reflect(first))} problems the model did not mention\n")
print("Reflection against the insurer checklist")
letter, outcome = write_with_reflection()
print(f"\nOutcome: {outcome}")
print(f"Estimate Rs {letter['estimate']} for {letter['patient']}")
```

### 6.2 What You Will See

Save the file as `cashless_letter.py` and run `python cashless_letter.py`.

```text
Vague self review
  Model says: The letter looks complete and professional.
  Checklist finds 3 problems the model did not mention

Reflection against the insurer checklist
Draft 1: 2 of 5 checks pass
  fix: ICD code missing from the diagnosis
  fix: Cost lines add to 235000 not 245000
  fix: Doctor registration number missing
Draft 2: 4 of 5 checks pass
  fix: Reason does not say why a hospital stay is needed
Draft 3: 5 of 5 checks pass

Outcome: send
Estimate Rs 235000 for R. Selvam, 58, policy HS-7741902
```

### 6.3 How the Code Works

1. **DRAFTS.** Three scripted drafts stand in for what a model writes in each round. The second one fixes three issues and weakens the reason.
2. **fake_model_self_review.** Shows the vague review. It approves a draft that fails three checks.
3. **CHECKS.** Five functions. Each returns an issue message or nothing. `check_reason` stands in for a narrow model judgement.
4. **reflect.** Runs every check on the full draft and returns the issue list.
5. **write_with_reflection.** Writes and reviews in rounds. It sends the letter when the list is empty and hands it to Meena when the limit is reached.

### 6.4 Try These Changes Yourself

1. Set `max_rounds` to 2 and see the letter go to Meena instead of the insurer.
2. Add a check that the admission date is present and add that date to the third draft.
3. Make the third draft identical to the second and add a rule that stops when the same issues repeat.

---

## 7. Common Mistakes

Reflection is easy to add and easy to add badly. These are the usual slips.

### 7.1 Mistakes Teams Make

- Asking the model whether its draft is good with no criteria.
- Reviewing only the lines that changed and missing new problems elsewhere.
- Using a model to check sums and formats that code checks exactly.
- Running reflection on every short reply so simple answers become slow.
- Allowing unlimited rounds when the model keeps failing the same item.
- Writing the checklist from guesses instead of from real rejection reasons.

> **Golden Rule**
> 
> Build the checklist from the receiver's real rejection reasons. Update it every time a new kind of rejection appears.

---

## 8. Interview Questions

Interviewers ask about reflection to see whether you know its limits as well as its value.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the Reflection pattern? | The agent reviews its own draft against criteria and revises it before sending. |
| Why does asking is this good fail? | The model tends to approve its own work and cannot see missing items. |
| What makes a good checklist? | Specific items from the receiver's rules. Code checks for facts and model checks for judgement. |
| Why review the whole draft each round? | A revision can break something that passed earlier. |
| When should reflection stop? | When the issue list is empty or nothing improves or the round limit is hit. |
| What is its main weakness? | The same model writes and reviews so it can share the same blind spot. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Reflection means draft and review and revise before the output leaves the agent.
- The review must use a checklist of named requirements.
- Code checks measurable items and the model checks judgement items.
- Review the full draft each round and stop early when the list is empty.
- Hand to a person when the round limit is reached or the same issue repeats.

### 9.2 What Comes Next

Reflection relies on the agent judging its own work. The next lesson **Self-Correction** covers fixing mistakes from outside signals such as error messages and failed checks from real systems.

