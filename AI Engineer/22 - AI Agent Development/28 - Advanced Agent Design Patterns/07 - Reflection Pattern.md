# Reflection Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reflection-pattern-m28

An earlier lesson showed reflection inside one task where a model looks back at its draft and fixes it. As an architecture reflection reaches across runs. After a run ends the agent looks at what happened and writes a short lesson. The lesson is stored in memory and read before similar tasks later. Without this an agent makes the same mistake every week because each run starts fresh. Reflection has its own danger. A lesson drawn from a one time event becomes a false rule that hurts later runs. **The reflection pattern** works when lessons are tied to a clear cause and only lasting causes are kept. Stored lessons should also be capped and reviewed and allowed to expire.

![A run ends with an outcome. The agent reflects on the cause. Only lasting lessons are kept. They are stored in lesson memory. They are read before similar tasks](../images/aad-reflection-pattern-m28/overview.png)

*Learn from runs without learning the wrong thing.*

This lesson covers how to write and filter lessons and where to store them. It also covers how bad lessons creep in. A Python example then books sparring sessions for a boxing academy with no reflection and two kinds of reflection.

---

## 1. Understanding Reflection Across Runs

These words describe an agent that learns from its own history.

- **Reflection:** The agent reviewing a finished run to draw a lesson.
- **Lesson:** A short note such as Rohtak academy is closed on Tuesday.
- **Lesson memory:** The store where lessons are kept and searched.
- **Lasting cause:** A reason that will happen again such as a weekly holiday.
- **One off cause:** A reason that will not repeat such as an ill coach.
- **False rule:** A stored lesson that is wrong and makes later runs worse.

> 💡 **Think of It Like This**
> 
> Think of the office manager of a boxing academy in Bhiwani who keeps a small notebook. When a booking fails she writes why. Rohtak academy is shut on Tuesdays goes in the notebook.
> 
> When the Jind coach was ill one Wednesday she did not write never book Jind on Wednesday. Before every new booking she reads the notebook.
> 
> **Her notebook is lesson memory. The Tuesday note is a lasting lesson. Not writing about the ill coach avoids a false rule.**

---

## 2. A Real Story: Every Tuesday Again

Bhiwani is a district town in Haryana. It has produced so many Olympic and national boxers that it is often called the boxing town of India.

### 2.1 The Setup

A boxing academy in Bhiwani used an agent to book sparring sessions with academies in Rohtak and Hisar and Jind. Head coach Jagdish Sangwan wanted his fighters to spar with new partners every week. Developer Priyanka Phogat built an agent that tried the asked day and then the next day if it failed.

### 2.2 What Went Wrong

Rohtak academy was closed on Tuesdays and Hisar on Mondays. Every week the agent tried those days first and failed and then moved on. Each run started with no memory of the last one.

Partner academies grew tired of calls on their closed days. When Priyanka added memory of every failure the agent also stopped booking Jind on Wednesdays after one ill coach.

![A booking failed because Rohtak was closed on Tuesday. The next run started with no memory. The same Tuesday was tried again. There were three wasted calls a week](../images/aad-reflection-pattern-m28/repeat.png)

*No lessons meant the same failures.*

### 2.3 Lessons With Causes

Priyanka kept reflection but filtered what was stored.

> 💡 **Step by Step**
> 
> - After each failed booking the agent recorded the reason.
> - Reasons were sorted into lasting causes and one off causes.
> - Only lasting causes became lessons in memory.
> - Each lesson stored the academy and day and the evidence.
> - Before booking the agent read lessons for that academy.
> - Lessons were reviewed every month and old ones expired.

---

## 3. Lasting and One Off Causes

The key filter is whether the cause will come back.

![A lasting cause such as closed every Tuesday is stored as a lesson. A one off cause such as a coach ill that day is not stored](../images/aad-reflection-pattern-m28/kinds.png)

*Only causes that repeat become lessons.*

| Cause | Kind | Store It |
|---|---|---|
| Closed every Tuesday | Lasting | Yes |
| Coach ill that day | One off | No |
| API needs a date in DD MM YYYY | Lasting | Yes |
| Network timeout once | One off | No |
| Same failure three times | Likely lasting | Yes after checking |

> **Golden Rule**
> 
> Store a lesson only when its cause will come back. A lesson drawn from a one time event becomes a false rule that quietly hurts later runs.

---

## 4. Managing Lesson Memory

Lessons need care like any other data.

- **Keep evidence:** Store the run id and message that led to the lesson.
- **Scope lessons:** Tie each to an academy or tool or task type.
- **Cap the count:** Read only the few most relevant lessons.
- **Expire and review:** Old lessons may no longer hold.
- **Let people edit:** Staff can remove a wrong lesson.

---

## 5. Where Reflection Fits

Reflection inside a task and across runs solve different problems.

| Type | When | Stores |
|---|---|---|
| Within a task | Before giving the answer | Nothing lasting |
| Across runs | After a run ends | Lessons in memory |
| With people | After review of failures | Edited rules or prompts |

---

## 6. Reflection in Python

This example books eight sparring sessions. Rohtak is closed on Tuesdays and Hisar on Mondays. On one Wednesday the Jind coach is ill. The first run has no reflection. A second run stores a lesson from every failure. A third stores only lasting causes. Each run counts failed first tries and moves made for no real reason.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The booking service is a stand in.

```python
DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri"]
CLOSED = {"Rohtak": {"Tue"}, "Hisar": {"Mon"}, "Jind": set()}
ONE_OFF = {(2, "Jind", "Wed"): "coach ill that day"}

TASKS = [
    (1, "Rohtak", "Tue"), (2, "Jind", "Wed"), (3, "Rohtak", "Tue"), (4, "Hisar", "Mon"),
    (5, "Jind", "Wed"), (6, "Hisar", "Mon"), (7, "Rohtak", "Tue"), (8, "Jind", "Wed"),
]


def try_book(task_no, academy, day):
    if day in CLOSED[academy]:
        return False, f"{academy} closed on {day}"
    if (task_no, academy, day) in ONE_OFF:
        return False, ONE_OFF[(task_no, academy, day)]
    return True, f"booked {academy} {day}"


def next_day(day):
    return DAYS[(DAYS.index(day) + 1) % len(DAYS)]


def run(mode):
    notes = {}
    failures = 0
    moved_for_nothing = 0
    for task_no, academy, wanted in TASKS:
        day = wanted
        active = set(notes)
        if (academy, day) in active:
            day = next_day(day)
            if day not in CLOSED[academy] and wanted not in CLOSED[academy]:
                moved_for_nothing += 1
        ok, msg = try_book(task_no, academy, day)
        if not ok:
            failures += 1
            lasting = "closed" in msg
            if mode == "store every failure" or (mode == "store lasting causes" and lasting):
                notes[(academy, day)] = msg
            day = next_day(day)
            ok, msg = try_book(task_no, academy, day)
        print(f"    task {task_no} {academy:<7} asked {wanted}  {msg}")
    return failures, moved_for_nothing, notes


def main():
    for mode in ("none", "store every failure", "store lasting causes"):
        print(f"Reflection mode: {mode}")
        failures, moved, notes = run(mode)
        active = sorted(f"avoid {a} {d} ({why})" for (a, d), why in notes.items())
        print(f"  failed first tries {failures}  moved for no reason {moved}")
        print(f"  active lessons {active}")
        print()


main()
```

### 6.2 What You Will See

Save the file as reflection.py and run `python reflection.py`.

```text
Reflection mode: none
    task 1 Rohtak  asked Tue  booked Rohtak Wed
    task 2 Jind    asked Wed  booked Jind Thu
    task 3 Rohtak  asked Tue  booked Rohtak Wed
    task 4 Hisar   asked Mon  booked Hisar Tue
    task 5 Jind    asked Wed  booked Jind Wed
    task 6 Hisar   asked Mon  booked Hisar Tue
    task 7 Rohtak  asked Tue  booked Rohtak Wed
    task 8 Jind    asked Wed  booked Jind Wed
  failed first tries 6  moved for no reason 0
  active lessons []

Reflection mode: store every failure
    task 1 Rohtak  asked Tue  booked Rohtak Wed
    task 2 Jind    asked Wed  booked Jind Thu
    task 3 Rohtak  asked Tue  booked Rohtak Wed
    task 4 Hisar   asked Mon  booked Hisar Tue
    task 5 Jind    asked Wed  booked Jind Thu
    task 6 Hisar   asked Mon  booked Hisar Tue
    task 7 Rohtak  asked Tue  booked Rohtak Wed
    task 8 Jind    asked Wed  booked Jind Thu
  failed first tries 3  moved for no reason 2
  active lessons ['avoid Hisar Mon (Hisar closed on Mon)', 'avoid Jind Wed (coach ill that day)', 'avoid Rohtak Tue (Rohtak closed on Tue)']

Reflection mode: store lasting causes
    task 1 Rohtak  asked Tue  booked Rohtak Wed
    task 2 Jind    asked Wed  booked Jind Thu
    task 3 Rohtak  asked Tue  booked Rohtak Wed
    task 4 Hisar   asked Mon  booked Hisar Tue
    task 5 Jind    asked Wed  booked Jind Wed
    task 6 Hisar   asked Mon  booked Hisar Tue
    task 7 Rohtak  asked Tue  booked Rohtak Wed
    task 8 Jind    asked Wed  booked Jind Wed
  failed first tries 3  moved for no reason 0
  active lessons ['avoid Hisar Mon (Hisar closed on Mon)', 'avoid Rohtak Tue (Rohtak closed on Tue)']
```

### 6.3 How the Code Works

1. **CLOSED.** The weekly closed days of each academy.
2. **ONE_OFF.** A single ill coach on one task.
3. **try_book.** Returns success or the reason for failure.
4. **next_day.** Gives the following weekday so a failed booking can move one day on.
5. **run.** Reads lessons before booking and stores new ones by mode.
6. **main.** Runs the three modes and prints the active lessons.

Look at the counts. With no reflection six first tries failed. Storing every failure cut that to three but moved two Jind bookings off Wednesday for no reason. Storing only lasting causes also had three failures and moved nothing without cause. Its lessons were the two closed days.

In a real agent the reflection step is usually a model call. After the run the model reads the trace and writes the lesson. It also labels the cause as lasting or one off. Here a simple check for the word closed stands in for that call. Asking the model to quote the error that proves the cause keeps its labels honest. The idea of writing short verbal lessons after a failed attempt and reading them on the next attempt was described in the Reflexion paper by Shinn and others in 2023.

### 6.4 Try These Changes Yourself

1. Close Jind on Fridays and add tasks that ask for Friday.
2. Expire lessons after four tasks and count the failures again.
3. Store a lesson only after the same cause appears twice.

---

## 7. Common Mistakes

These mistakes fill memory with noise or false rules.

### 7.1 Mistakes Teams Make

- No memory between runs so mistakes repeat.
- Storing a lesson from every failure.
- Lessons with no evidence or scope.
- Reading every lesson into every prompt.
- Lessons that never expire.
- No way for people to remove a wrong lesson.

> **Golden Rule**
> 
> Keep the evidence with every lesson. When a lesson looks wrong you need to see the run that created it.

---

## 8. Interview Questions

These questions check whether you understand reflection across runs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is reflection across runs? | Drawing lessons from finished runs and storing them. |
| What is a false rule? | A wrong stored lesson that hurts later runs. |
| Which causes should become lessons? | Lasting ones that will come back. |
| What should a lesson store? | The rule and its scope and evidence. |
| Why cap lessons in the prompt? | Too many add noise and cost. |
| Why expire lessons? | Facts change over time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Reflect after runs and store lessons.
- Keep only lasting causes.
- Store evidence and scope.
- Read a few relevant lessons.
- Review and expire lessons.

### 9.2 What Comes Next

Some decisions must go to a person. The next lesson **Human-in-the-Loop Pattern** covers designing agents that pause for people at the right moments.

