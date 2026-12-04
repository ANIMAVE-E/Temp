# Build Your Own Planner

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-planner

Ask an agent to plan a product launch and it either freezes or tries to do everything in one giant step. Neither works because a launch is not one action it is dozens of smaller ones in a specific order.

A planner is the piece that turns a big vague goal into a short list of concrete steps an agent can actually run one at a time. Without it an agent either guesses wildly or needs a human to hand it every single step by hand.

This project builds a small planner that breaks a goal into ordered steps runs them one by one and re-plans the moment a step fails instead of giving up on the whole goal.

By the end you will have a Planner that decomposes a goal and an Executor that runs the resulting steps and recovers when one of them breaks.

![A user goal is broken into an ordered step list. Each step is executed in turn a failure triggers re-planning of the remaining steps and success moves toward a completed goal](images/build-your-own-planner/1786048278160-241341167.png)

*What this project builds: turn a goal into steps run them and recover when one fails.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> An engineer asks an agent to get the staging environment ready for tomorrow's demo. Nothing about that request is one action.
> 
> The agent has to work out that this means pulling the latest code running migrations seeding test data and restarting the service in that order.
> 
> Halfway through the migration step fails because a table already exists. A planner does not crash the whole run it drops that one step works out a fix and keeps the rest of the plan intact.

Without a planner the agent either tries to do all of that in a single reply or stops and asks a human what to do next after every single action.

A planner turns that vague request into a plan the agent can actually execute and recover from when something breaks.

The same shape shows up anywhere a goal is bigger than one action: onboarding a new employee migrating a database or closing out a support ticket that touches three different systems.

---

## 2. Core Concepts

A planner works with a handful of small ideas and almost every planning agent boils down to combinations of these.

A goal is what the user actually wants achieved usually described in plain language with no fixed structure. Turning that into something executable is the planner's entire job.

A step is one concrete executable action with a clear result either it worked or it failed. If a step cannot report success or failure on its own it is still too big.

A plan is an ordered list of steps that if every step succeeds achieves the goal. Order matters because later steps often depend on earlier ones finishing first.

Re-planning means producing a new plan for whatever is left of the goal once a step fails instead of abandoning the whole thing. It is what separates a planner from a script that just crashes on the first error.

- Task decomposition: splitting one big goal into smaller named subtasks.
- Step ordering and dependencies: deciding which steps must happen before which others.
- Execution loop: running one step checking the result then moving to the next.
- Failure detection: recognizing when a step did not do what it was supposed to.
- Re-planning: producing a fix for the part of the plan that broke.
- Goal completion check: knowing when every required step has actually succeeded.

### 2.1 Breaking a goal into ordered subtasks

![A big goal is split into subtasks those subtasks are ordered by dependency and the result is an ordered list of individual steps](images/build-your-own-planner/1786048280229-532130706.png)

*Decomposition alone is not enough the steps also need a valid order.*

### 2.2 The execution loop and failure detection

![The loop picks the next step runs it checks whether it succeeded advances the pointer on success and flags a failure to be handled before picking the next step again](images/build-your-own-planner/1786048281728-996804391.png)

*Every iteration of the loop ends with either progress or a flagged failure never silence.*

```python
def decompose_goal(goal):
    """A minimal goal-to-steps demo: splits a goal into ordered steps
    by matching keywords against a fixed set of building blocks."""
    goal_lower = goal.lower()
    steps = []
    if "research" in goal_lower:
        steps.append("gather_sources")
        steps.append("summarize_findings")
    if "report" in goal_lower:
        steps.append("draft_report")
        steps.append("review_report")
    if "publish" in goal_lower:
        steps.append("publish_report")
    return steps


if __name__ == "__main__":
    goal = "Research the topic, write a report, and publish it"
    steps = decompose_goal(goal)
    print(f"Goal: {goal}")
    print(f"Steps ({len(steps)}):")
    for i, step in enumerate(steps, start=1):
        print(f"  {i}. {step}")

# Output:
# Goal: Research the topic, write a report, and publish it
# Steps (5):
#   1. gather_sources
#   2. summarize_findings
#   3. draft_report
#   4. review_report
#   5. publish_report

```

---

## 3. How It Works

### 3.1 Decomposing a goal into steps step by step

> 💡 **Step-by-step workflow**
> 
> - Break the goal into an ordered list of steps.
> - Execute the next step in the plan.
> - Check whether that step succeeded.
> - If it succeeded move to the next step.
> - If it failed re-plan the remaining work instead of stopping.
> - Repeat until every step has run or the plan is abandoned.

![A goal is broken into ordered steps each step is executed a success moves to the next step or finishes the plan and a failure triggers re-planning of the remaining steps before execution continues](images/build-your-own-planner/1786048283465-391353020.png)

*Re-planning only touches the part of the plan that broke.*

### 3.2 Executing steps and detecting failure

Producing a plan is the easy half. Actually running it means calling each step's action one at a time and looking at what comes back.

A step reports a simple pair: whether it succeeded and a short detail string explaining what happened. That pair is all the executor needs to decide what to do next.

The moment a step reports failure the executor stops moving forward and hands control to whatever failure-handling logic is in place rather than pretending nothing went wrong.

```python
def run_steps(steps, actions):
    """Executes steps in order and stops at the first failure it detects."""
    completed = []
    for step in steps:
        success, detail = actions[step]()
        if not success:
            print(f"FAILED at '{step}': {detail}")
            return completed, step
        completed.append(step)
        print(f"ok: {step} -> {detail}")
    return completed, None


if __name__ == "__main__":
    steps = ["gather_sources", "summarize_findings", "draft_report"]
    actions = {
        "gather_sources": lambda: (True, "found 4 sources"),
        "summarize_findings": lambda: (False, "summary model timed out"),
        "draft_report": lambda: (True, "draft written"),
    }

    completed, failed_at = run_steps(steps, actions)
    print()
    print(f"Completed: {completed}")
    print(f"Failed at: {failed_at}")

# Output:
# ok: gather_sources -> found 4 sources
# FAILED at 'summarize_findings': summary model timed out
#
# Completed: ['gather_sources']
# Failed at: summarize_findings

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A goal enters the planner that produces a step queue. The executor pulls from that queue and writes run state sends failures to a re-planner that feeds back into the queue and returns a result on success](images/build-your-own-planner/1786048284960-954785041.png)

*The re-planner only ever touches the queue never the state already written.*

### 4.2 Avoiding infinite re-planning loops

A step that fails for a structural reason like a missing permission will keep failing no matter how many times it is retried. Without a limit re-planning becomes an infinite loop instead of a recovery mechanism.

The fix is a per-step cap on re-plan attempts. Once a step has been re-planned that many times without success the executor stops and reports the failure instead of trying again.

This is a design decision not an implementation detail. A planner without a cap looks fine in a demo and then hangs forever the first time it meets a failure it cannot actually fix.

```python
class ReplanGuard:
    """Tracks how many times each step name has been re-planned, and
    refuses another attempt once a per-step cap is reached. This is what
    stops a broken step from triggering re-plans forever."""

    def __init__(self, max_attempts=2):
        self.max_attempts = max_attempts
        self.attempts = {}

    def allow(self, step_name):
        used = self.attempts.get(step_name, 0)
        if used >= self.max_attempts:
            return False
        self.attempts[step_name] = used + 1
        return True


if __name__ == "__main__":
    guard = ReplanGuard(max_attempts=2)
    step_name = "book_hotel"

    for attempt in range(1, 5):
        if guard.allow(step_name):
            print(f"attempt {attempt}: re-plan allowed for {step_name}")
        else:
            print(f"attempt {attempt}: re-plan BLOCKED for {step_name}, cap reached")

# Output:
# attempt 1: re-plan allowed for book_hotel
# attempt 2: re-plan allowed for book_hotel
# attempt 3: re-plan BLOCKED for book_hotel, cap reached
# attempt 4: re-plan BLOCKED for book_hotel, cap reached

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding agent asked to fix a failing test does not write one giant patch. It plans: read the failing test find the relevant source file make a targeted change re-run the test suite.
> 
> If the fix does not make the test pass the agent does not throw away the whole attempt. It re-plans just the "make a targeted change" step using what it learned from the failed run.
> 
> That loop repeats a bounded number of times before the agent gives up and reports back to the developer instead of looping forever.

The same shape applies to a support agent closing a multi-part ticket: process a refund update the account then send a confirmation each one its own step with its own success or failure.

A data pipeline agent plans a backfill the same way: identify the missing date range pull the source data transform it and load it re-planning the pull step alone if the source API times out.

In every case the goal was too big to run as one action. Breaking it into steps is what made it something an agent could actually attempt watch and recover from.

---

## 6. Code Implementation

This section builds the two pieces from scratch: a Planner that turns a goal into an ordered list of Step objects and an Executor that runs that list one step at a time.

Both pieces are deliberately small. A planner does not need a framework to be useful it needs a clear contract between decomposition and execution.

The Planner below uses a small set of registered capabilities. Each capability fires when its keyword shows up in the goal text and contributes its own steps in order.

Capabilities are just functions that return a list of Step objects. Registering a new one is as simple as adding an entry to the capabilities dictionary.

```python
class Step:
    """One concrete, executable unit of work with a clear pass or fail outcome."""

    def __init__(self, name, action):
        self.name = name
        self.action = action  # a callable that returns (success, detail)
        self.status = "pending"


class Planner:
    """Breaks a goal into an ordered list of steps, using a small set of
    registered capabilities. Each capability fires when its keyword shows
    up in the goal text, and contributes its own steps in order."""

    def __init__(self, capabilities):
        self.capabilities = capabilities  # keyword -> list of step factories

    def plan(self, goal):
        goal_lower = goal.lower()
        steps = []
        for keyword, step_factories in self.capabilities.items():
            if keyword in goal_lower:
                for factory in step_factories:
                    steps.extend(factory())
        return steps


def flight_steps():
    return [
        Step("search_flights", lambda: (True, "found 3 flights under budget")),
        Step("book_flight", lambda: (True, "booked flight AX204")),
    ]


def hotel_steps():
    return [
        Step("search_hotels", lambda: (True, "found 2 hotels near the venue")),
        Step("book_hotel", lambda: (True, "booked Hotel Meridian")),
    ]


def email_steps():
    return [
        Step("send_confirmation_email", lambda: (True, "email sent to user")),
    ]


if __name__ == "__main__":
    capabilities = {
        "flight": [flight_steps],
        "hotel": [hotel_steps],
        "confirmation": [email_steps],
    }
    planner = Planner(capabilities)
    goal = "Book a flight and hotel for the conference, then send a confirmation email"
    plan = planner.plan(goal)

    print(f"Goal: {goal}")
    print(f"Plan has {len(plan)} steps:")
    for i, step in enumerate(plan, start=1):
        print(f"  {i}. {step.name}")

# Output:
# Goal: Book a flight and hotel for the conference, then send a confirmation email
# Plan has 5 steps:
#   1. search_flights
#   2. book_flight
#   3. search_hotels
#   4. book_hotel
#   5. send_confirmation_email

```

Five steps come back in order: two for the flight two for the hotel and one for the confirmation email exactly matching the order capabilities were registered in.

Producing a plan is only half the job. The Executor below runs it one step at a time and re-plans automatically when a step fails.

```python
class Step:
    def __init__(self, name, action):
        self.name = name
        self.action = action  # callable returning (success, detail)
        self.status = "pending"


class Executor:
    """Runs a plan one step at a time. When a step fails, it asks a
    re-plan function for a replacement step instead of stopping outright."""

    def __init__(self, replan_fn=None, max_replans=2):
        self.replan_fn = replan_fn
        self.max_replans = max_replans

    def run(self, plan):
        log = []
        replans_used = 0
        i = 0
        while i < len(plan):
            step = plan[i]
            success, detail = step.action()
            step.status = "done" if success else "failed"
            log.append(f"{step.name}: {'ok' if success else 'FAILED'} ({detail})")

            if success:
                i += 1
                continue

            if self.replan_fn and replans_used < self.max_replans:
                replacement = self.replan_fn(step)
                replans_used += 1
                if replacement is not None:
                    log.append(f"re-planning after {step.name} failed")
                    plan[i] = replacement
                    continue

            log.append(f"stopping: no way to recover from {step.name}")
            break
        return log


def book_hotel_fails():
    return (False, "hotel API timed out")


def book_hotel_backup():
    return (True, "booked via backup provider")


def replan_on_hotel_failure(failed_step):
    if failed_step.name == "book_hotel":
        return Step("book_hotel_backup_provider", book_hotel_backup)
    return None


if __name__ == "__main__":
    plan = [
        Step("search_flights", lambda: (True, "found 3 flights under budget")),
        Step("book_flight", lambda: (True, "booked flight AX204")),
        Step("book_hotel", book_hotel_fails),
        Step("send_confirmation_email", lambda: (True, "email sent to user")),
    ]

    executor = Executor(replan_fn=replan_on_hotel_failure)
    for line in executor.run(plan):
        print(line)

    print()
    print("final plan:", [s.name for s in plan])

# Output:
# search_flights: ok (found 3 flights under budget)
# book_flight: ok (booked flight AX204)
# book_hotel: FAILED (hotel API timed out)
# re-planning after book_hotel failed
# book_hotel_backup_provider: ok (booked via backup provider)
# send_confirmation_email: ok (email sent to user)
#
# final plan: ['search_flights', 'book_flight', 'book_hotel_backup_provider', 'send_confirmation_email']

```

The booking failed once on book_hotel. The executor asked for a replacement step got one and the rest of the plan continued without ever restarting from the top.

### 6.1 Going further: adding a per-step timeout

A step that hangs is just as bad as one that fails outright except nothing ever reports the failure. Wrapping a step's action with a duration check turns a hang into a normal handleable failure.

```python
def run_with_timeout(action, timeout_seconds):
    """Runs a step action against a declared duration and treats it as a
    failure if that duration exceeds the allowed timeout."""
    success, detail, duration = action()
    if duration > timeout_seconds:
        return False, f"timed out after {duration}s (limit {timeout_seconds}s)"
    return success, detail


def slow_step():
    return True, "finished slow work", 4.5


def fast_step():
    return True, "finished fast work", 0.2


if __name__ == "__main__":
    print(run_with_timeout(fast_step, timeout_seconds=1.0))
    print(run_with_timeout(slow_step, timeout_seconds=1.0))

# Output:
# (True, 'finished fast work')
# (False, 'timed out after 4.5s (limit 1.0s)')

```

### 6.2 Persisting plan progress so a run can resume

A long plan that dies halfway through should not have to start over. Saving which steps already completed lets a new run pick up exactly where the old one stopped.

![A goal string is passed to Planner.plan that produces a list of Step objects consumed by Executor.run. The executor calls a replan_fn hook on failure and writes every outcome to a run log](images/build-your-own-planner/1786048286460-337694141.png)

*The replan hook and the run log are the two seams that make recovery and debugging possible.*

```python
import json


def save_progress(path, plan_name, completed_steps):
    with open(path, "w") as f:
        json.dump({"plan": plan_name, "completed": completed_steps}, f)


def load_progress(path):
    with open(path) as f:
        return json.load(f)


if __name__ == "__main__":
    path = "/tmp/planner_progress_demo.json"
    save_progress(path, "book_trip", ["search_flights", "book_flight"])

    progress = load_progress(path)
    print(f"resuming plan: {progress['plan']}")
    print(f"already completed: {progress['completed']}")

    remaining = ["book_hotel", "send_confirmation_email"]
    todo = [s for s in remaining if s not in progress["completed"]]
    print(f"still to run: {todo}")

# Output:
# resuming plan: book_trip
# already completed: ['search_flights', 'book_flight']
# still to run: ['book_hotel', 'send_confirmation_email']

```

---

## 7. Testing Your Code

A planner is easy to test because a plan is just a list and a list is easy to make assertions about. No mocking a language model is required for the decomposition logic itself.

The tests below check three things: matching capabilities show up in the plan unmatched capabilities are left out and an empty goal produces an empty plan rather than an error.

Running the executor's recovery path is just as testable feed it a step that always fails and confirm the replacement step actually gets picked up.

```python
class Step:
    def __init__(self, name, action):
        self.name = name
        self.action = action
        self.status = "pending"


class Planner:
    def __init__(self, capabilities):
        self.capabilities = capabilities

    def plan(self, goal):
        goal_lower = goal.lower()
        steps = []
        for keyword, step_factories in self.capabilities.items():
            if keyword in goal_lower:
                for factory in step_factories:
                    steps.extend(factory())
        return steps


def test_plan_picks_up_matching_capabilities():
    capabilities = {
        "flight": [lambda: [Step("book_flight", lambda: (True, "ok"))]],
        "hotel": [lambda: [Step("book_hotel", lambda: (True, "ok"))]],
    }
    planner = Planner(capabilities)
    plan = planner.plan("Book a flight and a hotel")
    assert [s.name for s in plan] == ["book_flight", "book_hotel"]


def test_plan_ignores_unmatched_capabilities():
    capabilities = {
        "flight": [lambda: [Step("book_flight", lambda: (True, "ok"))]],
        "car": [lambda: [Step("rent_car", lambda: (True, "ok"))]],
    }
    planner = Planner(capabilities)
    plan = planner.plan("Book a flight only")
    assert [s.name for s in plan] == ["book_flight"]


def test_empty_goal_produces_empty_plan():
    capabilities = {"flight": [lambda: [Step("book_flight", lambda: (True, "ok"))]]}
    planner = Planner(capabilities)
    plan = planner.plan("")
    assert plan == []


if __name__ == "__main__":
    test_plan_picks_up_matching_capabilities()
    test_plan_ignores_unmatched_capabilities()
    test_empty_goal_produces_empty_plan()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| LangGraph | A graph-based way to define steps and the transitions between them | Planning workflows with real branching and retries in production |
| LangChain plan-and-execute | A built-in agent pattern that separates planning from step execution | Prototyping a planner without writing the loop yourself |
| AutoGPT-style loops | A simple loop that asks a model to think act and observe repeatedly | Fast prototypes where a full planning framework is overkill |
| CrewAI | Built-in task planning across multiple agents with shared goals | Coordinating several specialized agents around one plan |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Reliability | Failures are isolated to one step instead of the whole run | Adds bookkeeping overhead compared to a single free-form prompt |
| Debuggability | Every step logs its own success or failure easy to trace | A poorly decomposed plan is just as hard to debug as no plan at all |
| Recovery | Re-planning fixes only the broken part of the goal | Re-planning still needs a cap or it can loop on unfixable failures |

---

## 10. Best Practices

- Keep each step small enough that success or failure is unambiguous.
- Re-plan only the part of the goal that broke not the whole plan.
- Cap the number of re-plans an agent that keeps re-planning forever is stuck not adapting.
- Log every step and its outcome a plan that fails silently is impossible to debug later.
- Give steps a timeout a hang should count as a failure instead of blocking the whole plan.
- Persist progress on long plans so an interrupted run can resume instead of starting over.

---

## 11. Common Mistakes and How to Avoid Them

Most planner bugs come from treating steps as bigger or more permanent than they actually are.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Treating the whole goal as one giant step | Nothing about a monolithic step is retryable or debuggable | Break the goal into steps small enough that each one can succeed or fail on its own |
| Giving up the entire plan after one failure | Work already completed gets thrown away for no reason | Re-plan only the remaining steps keep everything already done |
| No limit on re-planning attempts | A step that keeps failing the same way loops forever | Cap re-plans per step and stop cleanly once the cap is hit |

---

## 12. Real Company Usage

Coding agents that fix a bug use exactly this pattern: plan a fix run it and re-plan if a test still fails afterward until a bounded number of attempts is used up.

Customer support agents that resolve a multi-part ticket break it into ordered steps the same way a refund first then an account update then a confirmation message each one logged and independently retryable.

---

## 13. Hands-on Project: Build and Extend It

Build the Planner and Executor from section 6 first and confirm your output matches what is shown above before extending it.

- Add a capability for a new kind of goal like renting a car and confirm the planner picks up its steps.
- Make the re-plan function try more than one fallback before giving up.
- Add a step timeout so a step that hangs counts as a failure instead of blocking the whole plan.
- Persist the plan and its progress to a file so an interrupted run can resume instead of starting over.
- Add structured logging so every step outcome is a single parseable line.
- Cap total re-plans across the whole run not just per step and confirm the executor stops cleanly when it is hit.

![A base planner is extended in four directions: adding a new capability chaining multiple fallbacks adding a per-step timeout and persisting progress](images/build-your-own-planner/1786048287960-173431224.png)

*Each extension is independent add them one at a time and test after each.*

---

## 14. Production Tips and Debugging

Structured logs are the difference between debugging a failed run in five minutes and re-running it with print statements sprinkled in.

Log the step name whether it succeeded a short detail string and the attempt number as one JSON line per outcome. That format is easy to search and easy to ship to any log aggregator.

When a step fails repeatedly in production the detail string is usually the fastest way to tell a transient issue like a timeout from a structural one like a missing permission.

```python
import json


def log_step_outcome(step_name, success, detail, attempt=1):
    """Emits one structured log line per step outcome, ready to ship to
    any log aggregator that can parse JSON lines."""
    record = {
        "step": step_name,
        "success": success,
        "detail": detail,
        "attempt": attempt,
        "ts": 1732000000,  # fixed for deterministic output in this demo
    }
    print(json.dumps(record))


if __name__ == "__main__":
    log_step_outcome("search_flights", True, "found 3 flights under budget")
    log_step_outcome("book_hotel", False, "hotel API timed out", attempt=1)
    log_step_outcome("book_hotel", True, "booked via backup provider", attempt=2)

# Output:
# {"step": "search_flights", "success": true, "detail": "found 3 flights under budget", "attempt": 1, "ts": 1732000000}
# {"step": "book_hotel", "success": false, "detail": "hotel API timed out", "attempt": 1, "ts": 1732000000}
# {"step": "book_hotel", "success": true, "detail": "booked via backup provider", "attempt": 2, "ts": 1732000000}

```

---

## 15. Performance at Scale

A single plan running one step at a time is fine for one user. A platform running thousands of independent plans at once needs a way to spread that work across a fixed pool of workers.

Each plan is independent of every other plan so this scales by batching run a fixed number of plans at a time and pull the next one as soon as a worker frees up.

```python
from collections import deque


def run_many_plans(plans, worker_count):
    """Simulates running many independent plans across a fixed pool of
    workers, batching them so at most worker_count run at once."""
    queue = deque(plans)
    batches = []
    while queue:
        batch = [queue.popleft() for _ in range(min(worker_count, len(queue)))]
        batches.append(batch)
    return batches


if __name__ == "__main__":
    plans = [f"goal_{i}" for i in range(1, 8)]
    batches = run_many_plans(plans, worker_count=3)

    for i, batch in enumerate(batches, start=1):
        print(f"batch {i}: {batch}")

# Output:
# batch 1: ['goal_1', 'goal_2', 'goal_3']
# batch 2: ['goal_4', 'goal_5', 'goal_6']
# batch 3: ['goal_7']

```

![Many independent goals sit in a queue a worker pool pulls from that queue each worker runs its own planner instance and every instance writes its results to a shared results store](images/build-your-own-planner/1786048289547-381955517.png)

*Each planner instance stays independent only the results store is shared.*

---

## 16. Frequently Asked Questions

Q: How is a planner different from just writing a long prompt with numbered instructions?

A: A numbered prompt still runs as one shot with no way to react if step three fails. A planner treats each step as its own attempt with its own success or failure the agent can act on.

Q: Does re-planning always mean asking a language model for a brand new plan?

A: Not necessarily. Small well-understood failures often have a fixed fallback like the backup hotel provider in section 6. Bigger unexpected failures are where asking a model to re-plan actually earns its cost.

Q: What stops a planner from re-planning forever?

A: A cap on re-plan attempts per step shown as max_replans in the Executor. Once it is hit the executor stops and reports the failure instead of looping.

Q: Do steps have to run one after another never in parallel?

A: No independent steps with no dependency between them can run in parallel. The planner just needs to know which steps depend on which so it does not parallelize something that should not be.

Q: Is a planner only useful for agents that call external tools?

A: No a planner is just as useful for breaking down a pure reasoning task like writing a long document section by section with each section treated as its own step.

---

## 17. Quick Reference

The table below is a fast lookup for the core pieces built in this project useful when wiring a planner into a bigger agent.

| Piece | Role |
|---|---|
| Step | One concrete action with a name a callable and a status |
| Planner.plan(goal) | Turns a goal string into an ordered list of Step objects |
| Executor.run(plan) | Runs the plan one step at a time logging every outcome |
| replan_fn | Produces a replacement step when the current one fails |
| max_replans | Caps how many times a run will attempt to re-plan |

---

## 18. Self-Check: Test Your Understanding

1. Explain in one sentence why a single giant step is worse than several small ones.

2. Walk through what happens step by step when book_hotel fails in the Executor example from section 6.

3. Describe what would go wrong if the Executor had no max_replans limit at all.

4. Explain why the run log in section 6.2 matters more once a planner is running in production than during a demo.

5. Describe a goal from your own work that could be broken into at least four ordered steps and name one step that could plausibly fail.

---

## 19. Summary

A planner is nothing more than break the goal into steps run them one at a time and re-plan the part that breaks.

That loop plan execute check re-plan is the same shape underneath far more complicated looking agent frameworks.

The Planner and Executor built here are small on purpose. Every extension timeouts persistence structured logging adds onto that same base instead of replacing it.

Once this loop feels obvious the harder agent patterns in this course will look like variations on it not entirely new ideas.

