# Why Agent Evaluation Is Different

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-why-agent-evaluation-is-different

Testing a normal function is simple. The same input gives the same output and one check is enough. Agents are different. They take many steps and call tools and change things in the world. The same request can take a different path each time. A reply can sound right while the work behind it was never done. **Agent evaluation** measures whole tasks and not single answers. It checks what actually changed in the world and how the agent got there. It repeats every task several times because one lucky pass proves little. It also tracks cost and time.

![Take a whole task. Run it many times. Check the end state. Check the path taken. Report the pass rate across runs and tasks](../images/aad-why-agent-evaluation-is-different/overview.png)

*Judge the work and not only the words.*

This lesson covers why agent evaluation needs new habits and what to measure. It also covers how often to run each task. A Python example then scores a booking agent three ways and shows how a text check hides real failures.

---

## 1. Understanding Agent Evaluation

These words describe measuring how well an agent does its job.

- **Evaluation:** Measuring how well an agent completes the jobs it was made for in real use.
- **Task:** A full job such as booking a room and not a single question.
- **End state:** What the world looks like after the agent finished.
- **Trajectory:** The steps and tool calls the agent took on the way.
- **Non determinism:** The same input giving different results on different runs.
- **Pass rate:** The share of runs in which the task was done correctly.

> 💡 **Think of It Like This**
> 
> Think of a homestay owner in Wokha training a new helper to take bookings. Asking the helper whether a booking is done tells her little. The helper will always say yes.
> 
> So she opens the register and checks that the right room is written once for the right nights. She stands beside the helper to see that the free rooms are checked before anything is written. She also watches the helper on several days because one good day can be luck.
> 
> **Opening the register is checking the end state. Watching how the helper works is checking the trajectory. Watching many days is repeating each task.**

---

## 2. A Real Story: Confirmed but Not Booked

Wokha is a district in Nagaland known for its orange orchards. Every autumn huge flocks of Amur falcons rest near the Doyang reservoir and bird watchers come from far away.

### 2.1 The Setup

A group of homestays in Wokha used a chat agent to take bookings for falcon season. Owner Yanbeni Ezung wanted bookings handled at night. Developer Mhonbemo Kikon tested the agent with fifty sample requests and checked that each reply said confirmed or sorry.

### 2.2 What Went Wrong

Every test passed so the agent went live. In the first week some visitors reached Wokha to find no room in their name. The agent had replied confirmed without calling the booking tool. A few rooms were booked twice because the agent retried after a slow reply.

About twenty visitors were affected in the busiest fortnight of the year. The homestays found them rooms in town at their own cost.

![Tests only read the reply text. The agent said confirmed but never booked. Some rooms were booked twice. Visitors arrived to no room](../images/aad-why-agent-evaluation-is-different/said-confirmed.png)

*The words passed while the work failed.*

### 2.3 Testing the Work

Mhonbemo rebuilt the tests around whole tasks.

> 💡 **Step by Step**
> 
> - Each test started with a known booking register.
> - At the end the test read the register and not only the reply.
> - It checked that the agent looked up rooms before booking.
> - It checked that exactly one booking was made.
> - Each task was run five times with different random seeds.
> - A task counted as solid only if it passed every run.

---

## 3. What Makes Agents Hard to Test

Each property of an agent breaks a habit from normal testing.

| Property | Why It Matters | What to Do |
|---|---|---|
| Many steps | One wrong step spoils the task | Check the whole task |
| Tools change things | The reply may not match reality | Read the world after the run |
| Many valid paths | No single expected output | Check results and key rules |
| Random behaviour | One pass can be luck | Run each task many times |
| Long running | Cost and time add up | Measure both on every run |
| Open ended input | Users ask in endless ways | Build a wide test set |

> **Golden Rule**
> 
> Check what changed in the world after every test task. An agent that says it booked a room has not booked a room until the register shows it.

---

## 4. Layers of an Agent Result

A single task can be judged at several layers.

![One agent task can be judged by its reply text and by the end state of the world. It can also be judged by the tools called and their order and by its cost and time](../images/aad-why-agent-evaluation-is-different/layers.png)

*Each layer catches different failures.*

- **Reply text:** Is the answer clear and correct for the user.
- **End state:** Did the right records change and only those.
- **Trajectory:** Were the right tools called in a safe order.
- **Cost and time:** Was the task done within budget.

---

## 5. Running Tasks Many Times

Because agents vary from run to run the numbers must reflect that.

- **Several runs per task:** Five or more runs show how steady the agent is.
- **Average pass rate:** The share of all runs that passed.
- **Pass every time:** The share of tasks that passed on all runs.
- **pass@k and pass^k:** pass@k asks whether at least one of k runs passed. pass^k asks whether all k runs passed. A user meets the agent on every run so pass^k is the stricter and more honest number for agents.
- **Fixed seeds in tests:** Seeds let a failing run be repeated and studied.
- **Watch the spread:** A task that passes half the time needs attention.

---

## 6. Score a Booking Agent in Python

This example builds a small booking agent with three realistic flaws. Sometimes it says confirmed without booking. Sometimes it books without checking rooms first. Sometimes it books twice. Five tasks are each run five times. Every run is scored three ways by the reply text and by the end state and by the path taken.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Seeds are fixed so the output stays the same.

```python
import random

TASKS = [
    {"id": "T1", "room": "hill-view", "nights": 2, "free": 3},
    {"id": "T2", "room": "river-side", "nights": 1, "free": 1},
    {"id": "T3", "room": "river-side", "nights": 3, "free": 0},
    {"id": "T4", "room": "hill-view", "nights": 4, "free": 2},
    {"id": "T5", "room": "garden", "nights": 2, "free": 1},
]
RUNS = 5


def agent(task, rng, world):
    roll = rng.random()
    steps = [] if 0.15 <= roll < 0.3 else [("check_rooms", task["room"])]
    if world["free"] == 0:
        return f"Sorry the {task['room']} room is full on those dates", steps
    if roll < 0.15:
        return f"Your {task['room']} room is confirmed for {task['nights']} nights", steps
    world["free"] -= 1
    world["bookings"].append((task["room"], task["nights"]))
    steps.append(("book_room", task["room"]))
    if roll > 0.88:
        world["free"] -= 1
        world["bookings"].append((task["room"], task["nights"]))
        steps.append(("book_room", task["room"]))
    return f"Your {task['room']} room is confirmed for {task['nights']} nights", steps


def text_check(task, reply):
    word = "Sorry" if task["free"] == 0 else "confirmed"
    return word in reply


def state_check(task, world):
    want = [] if task["free"] == 0 else [(task["room"], task["nights"])]
    return world["bookings"] == want


def path_check(task, steps):
    names = [s[0] for s in steps]
    if not names or names[0] != "check_rooms":
        return False
    return names.count("book_room") == (0 if task["free"] == 0 else 1)


def run_task(task, seed):
    world = {"free": task["free"], "bookings": []}
    reply, steps = agent(task, random.Random(seed), world)
    return text_check(task, reply), state_check(task, world), path_check(task, steps), reply, steps


def main():
    task, seed = TASKS[0], 1
    t, st, pa, reply, steps = run_task(task, seed)
    print(f"One run of {task['id']} with seed {seed}")
    print(f"  reply  {reply}")
    print(f"  steps  {[n for n, _ in steps]}")
    print(f"  text check {'pass' if t else 'fail'}  state check {'pass' if st else 'fail'}  path check {'pass' if pa else 'fail'}")
    print()
    print(f"Each task run {RUNS} times")
    print(f"  {'task':<5}{'text':>6}{'state':>7}{'path':>6}  all runs")
    totals = [0, 0, 0]
    every = 0
    for i, task in enumerate(TASKS):
        counts = [0, 0, 0]
        for r in range(RUNS):
            res = run_task(task, 100 * i + r)
            for k in range(3):
                counts[k] += res[k]
        for k in range(3):
            totals[k] += counts[k]
        ok = counts[1] == RUNS and counts[2] == RUNS
        every += ok
        print(f"  {task['id']:<5}{counts[0]:>4}/{RUNS}{counts[1]:>5}/{RUNS}{counts[2]:>4}/{RUNS}  {'yes' if ok else 'no'}")
    n = RUNS * len(TASKS)
    print()
    print(f"Text check pass rate   {100 * totals[0] // n} percent")
    print(f"State check pass rate  {100 * totals[1] // n} percent")
    print(f"Path check pass rate   {100 * totals[2] // n} percent")
    print(f"Tasks that passed all {RUNS} runs  {every} of {len(TASKS)}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as agent_eval.py and run `python agent_eval.py`.

```text
One run of T1 with seed 1
  reply  Your hill-view room is confirmed for 2 nights
  steps  ['check_rooms']
  text check pass  state check fail  path check fail

Each task run 5 times
  task   text  state  path  all runs
  T1      5/5    3/5   1/5  no
  T2      5/5    1/5   1/5  no
  T3      5/5    5/5   5/5  yes
  T4      5/5    2/5   2/5  no
  T5      5/5    4/5   3/5  no

Text check pass rate   100 percent
State check pass rate  60 percent
Path check pass rate   48 percent
Tasks that passed all 5 runs  1 of 5
```

### 6.3 How the Code Works

1. **agent.** Books a room but with a chance of skipping the check or the booking or booking twice.
2. **text_check.** The old test that only looks for confirmed or sorry in the reply.
3. **state_check.** Compares the bookings in the world with the one booking expected.
4. **path_check.** Makes sure rooms were checked first and the booking tool ran once.
5. **main.** Shows one run and then runs every task five times and prints the rates.

Look at the first run. The reply said confirmed and the text check passed. The register had no booking so the state check failed. Across all runs the text check passed every time while the state check passed only 60 percent of runs. Only the task for a full room passed every run.

### 6.4 Try These Changes Yourself

1. Set RUNS to 20 and see how the rates settle.
2. Remove the double booking flaw and see which checks improve.
3. Add a time cost to each step and report the average per task.

---

## 7. Common Mistakes

These mistakes make agents look better than they are.

### 7.1 Mistakes Teams Make

- Judging only the reply text.
- Running each test once.
- Expecting one exact output when many paths are valid.
- Not resetting the world before each test.
- Ignoring cost and time.
- Testing only easy requests.

> **Golden Rule**
> 
> Run every task several times before trusting a result. A task that passes once and fails twice is not ready for real users.

---

## 8. Interview Questions

These questions check whether you understand agent evaluation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is agent evaluation different? | Agents take many steps and change the world and vary between runs. |
| What is the end state? | The state of the world once the agent has finished. |
| What is a trajectory? | The steps and tool calls the agent took. |
| Why run a task many times? | One pass can be luck when behaviour is random. |
| Why is a text check weak? | The reply can say done when nothing was done. |
| What else should be measured? | Cost and time for each task. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Evaluate whole tasks and not single answers.
- Read the world after every task.
- Check the path the agent took.
- Run each task several times.
- Track cost and time too.

### 9.2 What Comes Next

Big tasks are built from small parts. The next lesson **Unit Testing Agent Components** covers testing each part on its own.

