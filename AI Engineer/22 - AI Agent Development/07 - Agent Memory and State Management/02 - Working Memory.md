# Working Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-working-memory

Watch a good engineer work through a fault. They keep a few things in their head the whole time. What are they trying to find? Which checks are done? What did each check show and what is left? They do not memorise every line of every log they read. They keep the one number that mattered and move on. An agent needs the same thing while it works through a task. This short lived space is called working memory.

![A scratchpad starts from the task goal and holds the goal and facts and the next step. The model reads it and picks the next step. A tool runs and the key fact is pulled out and written back to the scratchpad. When the task is done the scratchpad is cleared](../images/aad-working-memory/overview.png)

*Each step starts from the scratchpad. The key fact from every tool result goes back into it.*

This lesson explains what belongs in working memory and why a growing transcript of raw tool results is a poor substitute. You will see how to turn a long tool result into one useful fact and what to do with working memory once the job is over. You will then build two fault finding agents in Python and watch one of them go in circles.

---

## 1. Understanding Working Memory

These words come up whenever an agent works through a task in progress.

- **Working memory:** Everything the agent needs to finish the current task. It lives only as long as the task.
- **Scratchpad:** A small structured record that holds the working memory. The goal and the plan and the facts found so far.
- **Raw result:** The full output of a tool. Often long and mostly noise.
- **Key fact:** The one line from a raw result that matters for the goal. Such as a reading and its limit.
- **Context budget:** The most text the agent is allowed to send the model in one call. Models measure it in tokens (roughly three quarters of an English word each). The hard ceiling is the model's context window. Teams usually set a much smaller budget of their own to keep each call fast and cheap.
- **Promote:** Copy a fact from working memory into long-term memory before the scratchpad is cleared.

> 💡 **Think of It Like This**
> 
> Think of a student in a board exam solving a long maths problem. The answer sheet has a rough work column on the side. The student does not copy the whole question paper into it. They write the numbers they have worked out so far and what is left to find.
> 
> They glance at that column before every step. Once the final answer is written in the box the rough work is no longer needed.
> 
> **The rough work column is the scratchpad. The numbers in it are key facts. Writing the final answer in the box is promotion. Leaving the rough work behind is clearing working memory.**

---

## 2. A Real Story: The Conveyor That Kept Tripping

A steel plant runs on conveyors that move raw material between units day and night. When one trips the units behind it slow down within minutes.

### 2.1 The Setup

A steel plant in Durgapur gave its maintenance team an agent that reads sensor logs. Conveyor SC-3 carries sinter to the blast furnace. One night it tripped six times in a day. Shift engineer Arindam Ghosh asked the agent to find the cause. The agent had eight checks to run and each tool returned about 200 words of log lines.

### 2.2 What Went Wrong

The agent kept every raw log in its context. To keep each call fast and cheap the team had capped the history sent to the model at about 600 words. Only three logs fitted at a time. The bearing temperature alarm from step one was pushed out by step four. Without it the agent no longer knew that check was done and ran it again. It went round the same four checks until it hit its step limit. It never read the vibration sensor. Its final advice was to raise the overload relay setting. Senior fitter Tapas Mondal did not trust that. He pointed a temperature gun at the drive end bearing and found it at 92 C.

![Comparison of two ways to keep notes. The raw transcript kept every 200 word log and lost the bearing alarm from step one and ran the same four checks three times and advised raising the overload relay. The scratchpad kept a single line for each check and ran all eight checks once and found the failing drive end bearing](../images/aad-working-memory/notes-compare.png)

*Same tools and same model. The scratchpad kept the alarm in view and the raw transcript lost it.*

Raising the relay setting would have let the motor keep driving a failing bearing until it seized. A seized bearing on a loaded belt can start a fire.

### 2.3 A Scratchpad for Each Task

The team changed what the agent keeps between steps. Each tool result is now reduced to one line in a scratchpad. The model sees the scratchpad and only the latest raw result.

> 💡 **Step by Step**
> 
> - The scratchpad starts with the goal. Find why conveyor SC-3 keeps tripping.
> - Step one reads the bearing log. The line kept is drive end bearing at 92 C against a limit of 80 C with an alert mark.
> - Each later check adds one line and its name goes on the done list.
> - By step eight the scratchpad holds about 100 words. The context never goes past about 300.
> - The vibration check shows 7.1 mm/s against a limit of 4.5. Two alerts now point at the same bearing.
> - The agent concludes the drive end bearing is failing and should be replaced at the next shutdown.
> - One line is promoted to long-term memory and the scratchpad is cleared.

---

## 3. What Goes Into Working Memory

A scratchpad is small and it has a fixed shape. Each field answers a question the model asks before every step.

| Field | What It Holds | Example From the Plant |
|---|---|---|
| Goal | What this task must achieve | Find why SC-3 keeps tripping |
| Plan | The steps still to run | Pull cord switches then belt tension then gearbox oil |
| Done | Steps already finished | Bearing temperature and motor current |
| Facts | One line from each result with its source | Motor current 41 A against a limit of 45 A |
| Alerts | Facts that point toward the answer | Bearing at 92 C and vibration at 7.1 mm/s |
| Open questions | Things still unknown | Is the bearing hot from lack of grease or from wear? |

The done list is the field that stops loops. An agent that can see what it has already checked has no reason to check it again. The goal field matters just as much on long tasks because it keeps every step pointed at the same target.

> **Golden Rule**
> 
> Keep the goal and the done list in every call. An agent that cannot see what it has finished will repeat it.

---

## 4. Raw Results Versus Key Facts

Most of a tool result is noise for the task at hand. Two hundred words of log lines held one reading that mattered.

Modern models accept hundreds of thousands of tokens so you may wonder why the budget matters at all. There are three reasons. Every token in the context is paid for on every call so a long transcript costs more at each step. Long calls are slower. And models use information in a very long context unevenly. Research such as the 2023 paper *Lost in the Middle* found that facts buried in the middle of a long input are used less reliably than facts near the start or the end. A short scratchpad avoids all three problems.

![A raw tool result of about 200 words goes through a step that pulls out the key reading. The result is a one line fact with the reading and its limit which is written to the scratchpad](../images/aad-working-memory/extract.png)

*Two hundred words come in and one line goes into the scratchpad.*

- **Who pulls out the fact:** Code does it when the tool has a fixed format. A small model call does it when the result is free text.
- **Keep numbers exact:** Write 92 C against a limit of 80 C. Never write that the bearing is a bit warm.
- **Keep the source:** Every fact says which tool and which step it came from so it can be checked later.
- **Mark what matters:** An alert mark on a fact lets the model find it at a glance.
- **Keep the raw result nearby:** Store it outside the context with an ID. The agent can fetch it again only when it needs a detail.

> **Golden Rule**
> 
> Write facts into the scratchpad with their exact numbers and their source. A vague summary loses the very detail the answer depends on.

---

## 5. When the Task Ends

Working memory is meant to be thrown away. Before it goes the agent decides what deserves to live on.

| Item in the Scratchpad | What Happens to It |
|---|---|
| The conclusion and its key evidence | Kept in long-term memory for this conveyor |
| Normal readings | Cleared. They describe one night only |
| Raw logs | Left in the log store and never copied to memory |
| The plan and the done list | Cleared. They belonged to this task alone |
| Open questions with no answer | Handed to a person or saved as a follow up task |

The Durgapur agent promoted one line. SC-3 drive end bearing failing and found on 14 Nov by vibration and temperature. The next time SC-3 trips the agent starts with that line in view. **Long-Term Memory** covers how such lines are stored and found again.

---

## 6. Build a Scratchpad Agent in Python

This example runs the SC-3 fault search twice. The first agent keeps every raw log and drops the oldest when it runs out of room. The second keeps a scratchpad with one line per check.

### 6.1 The Full Code

```python
LIMIT_WORDS = 600
MAX_STEPS = 12
GOAL = "Find why conveyor SC-3 keeps tripping"
PLAN = ["bearing_temp", "motor_current", "plc_trip_log", "belt_alignment", "pull_cord_switch", "belt_tension", "gearbox_oil", "vibration"]

READINGS = {
    "bearing_temp": ("drive end bearing at 92 C against a limit of 80 C", "ALERT"),
    "motor_current": ("motor current 41 A against a limit of 45 A", "ok"),
    "plc_trip_log": ("6 trips in 24 hours and every one says motor overload", "ALERT"),
    "belt_alignment": ("belt drift 4 mm against a limit of 10 mm", "ok"),
    "pull_cord_switch": ("all 14 pull cord switches closed", "ok"),
    "belt_tension": ("take up weight in its normal band", "ok"),
    "gearbox_oil": ("gearbox oil level normal and clean", "ok"),
    "vibration": ("drive end vibration 7.1 mm/s against a limit of 4.5 mm/s", "ALERT"),
}


def words(text):
    return len(text.split())


def tool(check):
    reading, status = READINGS[check]
    log = " ".join(f"06:{(i * 7) % 60:02d} SC-3 {check} sample {i} ok" for i in range(30))
    return f"{check} raw log {log} status {status} summary {reading}"


def key_fact(raw):
    status = raw.split(" status ")[1].split(" summary ")[0]
    return raw.split(" summary ")[1], status


def diagnose(facts):
    alerts = {check for check, (_, status) in facts.items() if status == "ALERT"}
    if {"bearing_temp", "vibration"} <= alerts:
        return "Drive end bearing is failing. Replace it at the next shutdown"
    if "bearing_temp" in alerts:
        return "Drive end bearing is running hot. Check its grease"
    if "plc_trip_log" in alerts:
        return "Overload trips with normal current. Raise the overload relay setting"
    return "No cause found. Call the vendor"


def transcript_agent():
    context, calls = [], []
    print(f"Transcript agent keeps every raw result and drops the oldest past {LIMIT_WORDS} words")
    while len(calls) < MAX_STEPS:
        seen = {check for check, _ in context}
        todo = [check for check in PLAN if check not in seen]
        if not todo:
            break
        check = todo[0]
        repeat = check in calls
        calls.append(check)
        context.append((check, tool(check)))
        while sum(words(raw) for _, raw in context) > LIMIT_WORDS:
            context.pop(0)
        size = sum(words(raw) for _, raw in context)
        status = key_fact(context[-1][1])[1]
        print(f"  step {len(calls):>2}  {check:<17} {status:<6} context {size} words{'  REPEAT' if repeat else ''}")
    facts = {check: key_fact(raw) for check, raw in context}
    missed = [check for check in PLAN if check not in calls]
    print(f"  {len(calls)} calls with {len(calls) - len(set(calls))} repeats. Never checked {', '.join(missed)}")
    print(f"  Still in context at the end: {', '.join(facts)}")
    print(f"  Conclusion: {diagnose(facts)}")


def render(pad):
    lines = [f"goal: {pad['goal']}", f"done: {', '.join(pad['done'])}"]
    lines += [f"{check}: {reading} {status}" for check, (reading, status) in pad["facts"].items()]
    return "\n".join(lines)


def scratchpad_agent():
    pad = {"goal": GOAL, "done": [], "facts": {}}
    print("Scratchpad agent keeps one line per check and only the latest raw result")
    for check in PLAN:
        raw = tool(check)
        pad["facts"][check] = key_fact(raw)
        pad["done"].append(check)
        size = words(render(pad)) + words(raw)
        print(f"  step {len(pad['done']):>2}  {check:<17} {pad['facts'][check][1]:<6} scratchpad {words(render(pad)):>3} words  context {size} words")
    print(f"  {len(pad['done'])} calls with 0 repeats")
    print(f"  Conclusion: {diagnose(pad['facts'])}")
    return pad


transcript_agent()
print()
pad = scratchpad_agent()
print()
print("Scratchpad at the end of the task")
alerts = [f"{check}: {reading}" for check, (reading, status) in pad["facts"].items() if status == "ALERT"]
normal = [check for check, (_, status) in pad["facts"].items() if status == "ok"]
for line in alerts:
    print(f"  ALERT  {line}")
print(f"  normal {len(normal)} checks: {', '.join(normal)}")
print("Promoted to long-term memory: SC-3 drive end bearing failing. Found 14 Nov by vibration and temperature")
print("Working memory cleared")
```

### 6.2 What You Will See

Save the file as `working_memory.py` and run `python working_memory.py`.

```text
Transcript agent keeps every raw result and drops the oldest past 600 words
  step  1  bearing_temp      ALERT  context 198 words
  step  2  motor_current     ok     context 394 words
  step  3  plc_trip_log      ALERT  context 591 words
  step  4  belt_alignment    ok     context 589 words
  step  5  bearing_temp      ALERT  context 591 words  REPEAT
  step  6  motor_current     ok     context 590 words  REPEAT
  step  7  plc_trip_log      ALERT  context 591 words  REPEAT
  step  8  belt_alignment    ok     context 589 words  REPEAT
  step  9  bearing_temp      ALERT  context 591 words  REPEAT
  step 10  motor_current     ok     context 590 words  REPEAT
  step 11  plc_trip_log      ALERT  context 591 words  REPEAT
  step 12  belt_alignment    ok     context 589 words  REPEAT
  12 calls with 8 repeats. Never checked pull_cord_switch, belt_tension, gearbox_oil, vibration
  Still in context at the end: motor_current, plc_trip_log, belt_alignment
  Conclusion: Overload trips with normal current. Raise the overload relay setting

Scratchpad agent keeps one line per check and only the latest raw result
  step  1  bearing_temp      ALERT  scratchpad  23 words  context 221 words
  step  2  motor_current     ok     scratchpad  36 words  context 232 words
  step  3  plc_trip_log      ALERT  scratchpad  50 words  context 247 words
  step  4  belt_alignment    ok     scratchpad  63 words  context 259 words
  step  5  pull_cord_switch  ok     scratchpad  72 words  context 264 words
  step  6  belt_tension      ok     scratchpad  82 words  context 275 words
  step  7  gearbox_oil       ok     scratchpad  91 words  context 283 words
  step  8  vibration         ALERT  scratchpad 105 words  context 302 words
  8 calls with 0 repeats
  Conclusion: Drive end bearing is failing. Replace it at the next shutdown

Scratchpad at the end of the task
  ALERT  bearing_temp: drive end bearing at 92 C against a limit of 80 C
  ALERT  plc_trip_log: 6 trips in 24 hours and every one says motor overload
  ALERT  vibration: drive end vibration 7.1 mm/s against a limit of 4.5 mm/s
  normal 5 checks: motor_current, belt_alignment, pull_cord_switch, belt_tension, gearbox_oil
Promoted to long-term memory: SC-3 drive end bearing failing. Found 14 Nov by vibration and temperature
Working memory cleared
```

### 6.3 How the Code Works

1. **READINGS.** The key reading and status for each of the eight checks.
2. **tool.** Returns a raw result of about 200 words. Thirty lines of log noise with the reading at the end.
3. **key_fact.** Pulls the reading and the status out of a raw result.
4. **transcript_agent.** Keeps raw results and drops the oldest past 600 words. It decides what is done only from what it can still see.
5. **scratchpad_agent.** Writes one line per check into the scratchpad and sees only the latest raw result.
6. **diagnose.** Draws the conclusion from whatever facts each agent can see at the end.

### 6.4 Try These Changes Yourself

1. Raise `LIMIT_WORDS` to 2000 and see the transcript agent find the bearing. Then think about what happens with forty checks.
2. Move vibration to the front of `PLAN` and see how the transcript agent's conclusion changes.
3. Add an open questions list to the scratchpad and fill it when an alert has no matching second alert.

---

## 7. Common Mistakes

Working memory bugs rarely crash the agent. They make it slow and repetitive and sometimes dangerously wrong.

### 7.1 Mistakes Teams Make

- Keeping every raw tool result in the context until the oldest fall off.
- Leaving out the done list so the agent repeats finished steps.
- Summarising readings in vague words and losing the numbers.
- Dropping the source of each fact so nobody can check it later.
- Copying the whole scratchpad into long-term memory after the job is done.
- Sharing one scratchpad between two tasks running at the same time.

> **Golden Rule**
> 
> Give every task its own scratchpad and clear it when the task ends.

---

## 8. Interview Questions

These questions check whether you can design the memory an agent uses during a long task.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is working memory in an agent? | The goal and plan and facts it needs to finish the current task. It lives only as long as the task. |
| Why not keep every raw tool result? | Every call gets slower and costlier and early facts get cut or buried. The agent then repeats steps or misses alarms. |
| What stops an agent repeating a step? | A done list in the scratchpad that it reads before every step. |
| What should a key fact contain? | The exact number and its limit and the tool it came from. |
| What happens to working memory at the end? | Useful conclusions are promoted to long-term memory and the rest is cleared. |
| Does a huge context window remove the need for a scratchpad? | No. Long inputs cost more per call and facts in the middle of a long input are used less reliably. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Working memory holds what the agent needs for the current task only.
- A scratchpad with goal and plan and done and facts beats a raw transcript.
- Reduce each tool result to one exact line with its source.
- The done list stops loops and the goal keeps steps on target.
- At the end promote what matters and clear the rest.

### 9.2 What Comes Next

Working memory covers one task. Users talk to agents across many messages in a chat. The next lesson **Conversation Memory** shows how an agent keeps track of a chat as it grows.

