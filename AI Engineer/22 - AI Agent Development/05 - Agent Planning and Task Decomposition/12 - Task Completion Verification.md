# Task Completion Verification

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-completion-verification

A tool that returns ok has only told you that the call went through. It has not told you the work is done. Emails bounce after the send call succeeds. Database writes fail quietly. A file can be created with the wrong numbers inside it. An agent that reports success because every call returned ok will often be wrong. Verification means looking at the real result before calling a task complete.

![Verification flow. After a step runs and the tool says ok the agent reads the result from the real system and compares it with what was expected. If it matches the step is verified with evidence. If not it is fixed or reported as not done](../images/aad-task-completion-verification/overview.png)

*A step counts as done only after its result is read back and matches.*

This lesson shows how to verify each step by reading back from the system that holds the truth and how to check the whole goal. You will build a checker that finds four problems in a batch where every tool reported success.

---

## 1. Understanding Completion Verification

Verification depends on knowing the difference between what an agent claims and what it can prove.

- **Claimed done:** The agent or a tool says the step finished. Often based only on a call returning without error.
- **Verified done:** The result was checked in the real system and matched what was expected.
- **Read back:** Fetching the record or file or status after a change to see what actually happened.
- **Acceptance criteria:** The facts that must hold for the whole goal to count as met.
- **Evidence:** What the check found such as a portal status or a delivery receipt. Kept so anyone can see why a step was marked done.
- **Independent check:** A check that does not rely on the same component that did the work.

> 💡 **Think of It Like This**
> 
> Think of a parent in Warangal asking a child whether homework is finished. The child says yes. A careful parent opens the notebook and looks at the last page.
> 
> If the maths sums are there and the answers look right the homework is done. If half the page is blank the yes did not mean much.
> 
> **The child's yes is claimed done. Opening the notebook is reading back. The finished page is the evidence. The parent checking instead of the child is the independent check.**

---

## 2. A Real Story: All 400 Done

Engineering colleges confirm hundreds of admissions in a few days after counselling ends. Each one involves several systems.

### 2.1 The Setup

Prakash runs the admissions office at an engineering college in Warangal. When a student pays the fee the agent confirms the seat in the portal and makes a fee receipt and emails an admission letter and allots a hostel room when needed.

### 2.2 What Went Wrong

After the first counselling round the agent reported that all 400 admissions were complete. Every tool call had returned ok. Two weeks later 23 students came to the office. Some had no letter because their email had a typo. Some receipts showed the wrong amount. A few seats were still pending in the portal and had been offered to waitlisted students.

### 2.3 Read Back Every Step

Prakash's team changed what done means. After each step the agent reads the result from the real system. The portal status and the receipt amount and the mail delivery status and the hostel register. A student counts as done only when all of these match.

![Comparison of what the tools said where all six students were marked done against what reading back showed where Imran was still pending and Rakesh had the wrong receipt amount and Kiran's letter bounced and Divya had no hostel room](../images/aad-task-completion-verification/admission-compare.png)

*Every tool said ok. Reading back found four students who were not really done.*

> 💡 **Step by Step**
> 
> - The agent runs all steps for six students and every tool returns ok.
> - It reads the portal. Imran still shows pending because the write failed quietly.
> - It opens each receipt. Rakesh's says 45000 rupees instead of 48500.
> - It checks the mail service a few minutes later. Kiran's letter bounced because the address says mial instead of mail.
> - It checks the hostel register. Divya asked for a room but none was allotted.
> - It reports 2 of 6 verified with evidence and lists the four students who need attention.

---

## 3. How to Verify Each Kind of Step

Each kind of action has its own place where the truth lives. Verify there and not in the tool's reply.

| Step | The Tool Says | How to Verify |
|---|---|---|
| Database write | Saved | Read the record back and compare each field |
| Email | Sent | Check the delivery status after a short wait |
| File or receipt | Created | Open the file and check the key numbers |
| Payment | Initiated | Check the payment gateway or bank status |
| Booking | Booked | Fetch the booking by its ID and check the details |

Some systems take a little time to show a change. A delivery bounce may arrive minutes later. Verification should wait a sensible time and check again before deciding.

> **Golden Rule**
> 
> A step is done when its result is visible in the real system. A tool saying ok is a claim and not proof.

---

## 4. Checking the Whole Goal

Step checks prove each piece. A goal check proves the pieces add up to what the user wanted.

![Two levels of verification. Step checks run for each student. Then a goal check asks whether all students are done. If yes report the goal met with evidence. If not report what is verified and what needs fixing](../images/aad-task-completion-verification/two-levels.png)

*Steps are checked first and then the goal as a whole.*

Some results cannot be checked with exact rules. Whether an admission letter is polite and clear is one example. Here a model can act as a judge using a short written rubric. Use a different prompt from the one that wrote the letter and keep exact checks for anything that can be measured such as amounts and statuses.

When the goal is not fully met the report should be honest and useful. Say how many are verified and list each item that needs fixing with the reason. A vague report such as mostly done helps nobody. In an LLM agent the same rule applies to the model's final answer. A message saying all admissions are complete is only a claim. Run the verification code before the agent is allowed to report success and put its findings in the report.

---

## 5. Build a Completion Checker in Python

Here is Prakash's agent for six students. The tools always return ok. The checker reads the portal and receipts and mail log and hostel register to find out what really happened.

### 5.1 The Full Code

```python
FEE = 48500

STUDENTS = {
    "S-1": {"name": "Sravani", "email": "sravani@mail.in", "hostel": False},
    "S-2": {"name": "Rakesh", "email": "rakesh@mail.in", "hostel": False},
    "S-3": {"name": "Divya", "email": "divya@mail.in", "hostel": True},
    "S-4": {"name": "Imran", "email": "imran@mail.in", "hostel": False},
    "S-5": {"name": "Kiran", "email": "kiran@mial.in", "hostel": False},
    "S-6": {"name": "Lavanya", "email": "lavanya@mail.in", "hostel": True},
}

portal = {}
receipts = {}
mail_log = {}
hostel = {}


def confirm_admission(sid):
    if sid != "S-4":
        portal[sid] = "confirmed"
    return {"ok": True}


def make_receipt(sid):
    receipts[sid] = 45000 if sid == "S-2" else FEE
    return {"ok": True}


def send_letter(sid):
    mail_log[sid] = "bounced" if "mial" in STUDENTS[sid]["email"] else "delivered"
    return {"ok": True}


def allot_room(sid):
    if sid == "S-6":
        hostel[sid] = "Block B room 214"
    return {"ok": True}


def verify(sid):
    problems = []
    if portal.get(sid) != "confirmed":
        problems.append(f"portal shows {portal.get(sid, 'pending')}")
    if receipts.get(sid) != FEE:
        problems.append(f"receipt says Rs {receipts.get(sid)} instead of Rs {FEE}")
    if mail_log.get(sid) != "delivered":
        problems.append(f"letter {mail_log.get(sid, 'not sent')}")
    if STUDENTS[sid]["hostel"] and sid not in hostel:
        problems.append("hostel room missing")
    return problems


claimed = 0
for sid, s in STUDENTS.items():
    steps = [confirm_admission(sid), make_receipt(sid), send_letter(sid)]
    if s["hostel"]:
        steps.append(allot_room(sid))
    if all(step["ok"] for step in steps):
        claimed += 1
print(f"Tools reported success for {claimed} of {len(STUDENTS)} students\n")

verified, to_fix = 0, []
for sid, s in STUDENTS.items():
    problems = verify(sid)
    if problems:
        to_fix.append((sid, s["name"], problems))
        print(f"{sid} {s['name']:<8} NOT DONE  {'; '.join(problems)}")
    else:
        verified += 1
        evidence = f"portal confirmed, receipt Rs {receipts[sid]}, letter delivered"
        if s["hostel"]:
            evidence += f", {hostel[sid]}"
        print(f"{sid} {s['name']:<8} VERIFIED  {evidence}")

goal_met = verified == len(STUDENTS)
print(f"\nVerified {verified} of {len(STUDENTS)}. Goal met: {goal_met}")
print("Report to Prakash: these need attention")
for sid, name, problems in to_fix:
    print(f"  {sid} {name}: {'; '.join(problems)}")
```

### 5.2 What You Will See

Save the file as `admission_check.py` and run `python admission_check.py`.

```text
Tools reported success for 6 of 6 students

S-1 Sravani  VERIFIED  portal confirmed, receipt Rs 48500, letter delivered
S-2 Rakesh   NOT DONE  receipt says Rs 45000 instead of Rs 48500
S-3 Divya    NOT DONE  hostel room missing
S-4 Imran    NOT DONE  portal shows pending
S-5 Kiran    NOT DONE  letter bounced
S-6 Lavanya  VERIFIED  portal confirmed, receipt Rs 48500, letter delivered, Block B room 214

Verified 2 of 6. Goal met: False
Report to Prakash: these need attention
  S-2 Rakesh: receipt says Rs 45000 instead of Rs 48500
  S-3 Divya: hostel room missing
  S-4 Imran: portal shows pending
  S-5 Kiran: letter bounced
```

### 5.3 How the Code Works

1. **Tool functions.** Each returns ok even when the real result went wrong just like many real tools.
2. **portal and receipts and mail_log and hostel.** Stand in for the real systems that hold the truth.
3. **verify.** Reads each system for one student and lists every mismatch.
4. **Evidence.** For verified students the output records what was seen such as the receipt amount and room number.
5. **Goal check.** The goal is met only when every student is verified. Otherwise the report lists what needs fixing.

### 5.4 Try These Changes Yourself

1. Fix Kiran's email address and run again to see the verified count change.
2. Add a check that the letter mentions the right branch of engineering.
3. Make the agent retry the portal write once for any student still pending.

---

## 6. Common Mistakes

Most verification failures come from trusting the wrong signal.

### 6.1 Mistakes Teams Make

- Counting a step as done because the tool call returned ok.
- Asking the same model that did the work whether it did it well.
- Checking too soon before slow systems such as mail show the real status.
- Reporting a total without saying which items failed and why.
- Keeping no evidence so nobody can later see why a step was marked done.

> **Golden Rule**
> 
> Report verified work with evidence and list every item that is not done. An honest partial report is worth more than a false complete one.

---

## 7. Interview Questions

Verification questions test whether you understand the gap between a call succeeding and a task being done.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is a tool returning ok not enough? | The call went through but the real result may still be wrong or missing. |
| What is a read back check? | Fetching the changed record or status to see what really happened. |
| What are acceptance criteria? | The facts that must hold for the whole goal to count as met. |
| When is a model judge useful? | For quality checks that rules cannot measure such as tone. |
| What should a report contain when the goal is not met? | The verified count and each failed item with its reason. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A tool saying ok is a claim and not proof.
- Read results back from the system that holds the truth.
- Wait for slow systems before deciding.
- Check each step and then the whole goal.
- Keep evidence and report failed items clearly.

### 8.2 What Comes Next

Sometimes the plan itself has gaps because information is missing at the start. In the next lesson **Handling Incomplete Plans** you will plan and act even when some details are not yet known.

