# Build Your Own Workflow Engine

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-workflow-engine

A single agent step is easy. Chaining ten of them together with some retried automatically and others branching based on what happened is where most home-grown agent code turns into spaghetti.

A workflow engine is the piece that keeps that chain manageable. It runs steps in order retries the ones that fail transiently branches on a step's result and carries one shared state object through the whole chain.

This project builds a small workflow engine that does all three: retries branching and shared state in plain Python you can trace step by step.

By the end you will have a WorkflowEngine that chains steps together a retry mechanism that gives up on a rule instead of a guess and a branch that sends the workflow down one of two paths based on what a step actually returned.

![A shared state flows into step one that retries itself on failure and once it succeeds a branch checks its result and sends the workflow down one of two paths both of which update the shared state](images/build-your-own-workflow-engine/1786048640356-953884671.png)

*What this project builds: chained steps with retries branching and one shared state.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> An order-processing agent needs to fetch inventory data check whether an order qualifies for a discount and email a receipt.
> 
> The inventory API times out occasionally so that step needs a retry not an instant failure. The discount check needs to send the order down one of two different paths depending on its total.
> 
> Every later step needs to know the order total and whatever the discount step decided that means state has to flow from one step into the next not disappear after each one runs.

Wire all of that by hand with nested if statements and try blocks and the code becomes unreadable within a few steps.

A workflow engine keeps that structure explicit instead of tangled so retries branches and state are each handled in exactly one place.

The same shape shows up anywhere an agent has to run more than two or three actions in sequence: a support ticket that touches billing and then account settings or a research task that fetches filters and then summarizes.

---

## 2. Core Concepts

A workflow engine is built from a handful of small ideas and most agent orchestration code is some combination of these.

A step is one concrete unit of work. It reads the shared state does something and returns an updated version of that state or reports that it failed.

Shared state is a single object usually a dictionary passed from step to step. Whatever one step writes into it the next step can read.

A retry is simply running a failed step again up to some limit before treating the failure as real. Most failures worth retrying are transient: a timeout a rate limit a dropped connection.

Branching means the workflow does not always run the same steps in the same order. A step's own result decides which step runs next.

- Step: one unit of work that reads the shared state and returns an updated version of it.
- Shared state: one object passed from step to step so later steps can see what earlier ones produced.
- Branching: choosing the next step to run based on what the current step's result actually was.
- Retry: re-running a step a fixed number of times before treating it as a real failure.
- Workflow definition vs execution: the list of steps is just data running it is a separate act.
- Terminal step: a step that returns no next step signalling the workflow is finished.

### 2.1 Chaining steps and passing shared state

![An empty state enters step one that writes a key that step two reads. Step two adds its own key and step three reads both keys before producing the final state](images/build-your-own-workflow-engine/1786048642940-142599544.png)

*Each step only needs to know the keys it reads and writes not the whole chain.*

### 2.2 Retrying a step before giving up on it

![A step runs and if it fails with retries left it waits and runs again. If it fails with no retries left the workflow stops and reports failure. If it succeeds the workflow moves to the next step](images/build-your-own-workflow-engine/1786048644919-879485511.png)

*The retry loop only ever wraps one step at a time never the whole workflow.*

```python
def step_fetch_numbers(state):
    state["numbers"] = [4, 8, 15, 16, 23, 42]
    return state


def step_sum_numbers(state):
    state["total"] = sum(state["numbers"])
    return state


def run_chain(steps, state):
    """Runs a fixed list of steps in order, passing one shared state
    dict from each step into the next."""
    for step in steps:
        state = step(state)
    return state


if __name__ == "__main__":
    chain = [step_fetch_numbers, step_sum_numbers]
    result = run_chain(chain, {})
    print("numbers:", result["numbers"])
    print("total:", result["total"])

# Output:
# numbers: [4, 8, 15, 16, 23, 42]
# total: 108

```

---

## 3. How It Works

### 3.1 Running steps in order step by step

> 💡 **Step-by-step workflow**
> 
> - Run the next step passing it the current shared state.
> - If the step fails and retries remain run it again.
> - If the step fails and no retries remain stop and report the failure.
> - If the step succeeds decide the next step based on its result.
> - Move to that next step carrying the updated shared state forward.
> - Repeat until a step signals there is nothing left to run.

![A step runs with the shared state retries itself if it fails and retries remain or stops the workflow if retries run out. On success a branch decides the next step and the loop continues until no steps remain](images/build-your-own-workflow-engine/1786048647670-446094598.png)

*Retries and branching both happen inside the same loop on every step.*

### 3.2 Branching on a step result

Retries handle a step that fails. Branching handles a step that succeeds but needs to send the workflow down a different path depending on what it found.

Instead of returning just an updated state a branching step also returns the name of whichever step should run next. Returning nothing there means the workflow is done.

That one design choice letting a step name its own successor is what makes the whole workflow traceable from outside any single step.

```python
def check_inventory(state):
    state["in_stock"] = state["requested_qty"] <= state["available_qty"]
    if state["in_stock"]:
        return state, "reserve_item"
    return state, "notify_backorder"


def reserve_item(state):
    state["reserved"] = True
    return state, None


def notify_backorder(state):
    state["backorder_notified"] = True
    return state, None


def run_branching_demo(start_step, steps, state):
    current = start_step
    while current is not None:
        state, current = steps[current](state)
    return state


if __name__ == "__main__":
    steps = {
        "check_inventory": check_inventory,
        "reserve_item": reserve_item,
        "notify_backorder": notify_backorder,
    }

    in_stock_state = run_branching_demo("check_inventory", steps, {"requested_qty": 2, "available_qty": 5})
    print("in stock case:", in_stock_state)

    out_of_stock_state = run_branching_demo("check_inventory", steps, {"requested_qty": 10, "available_qty": 5})
    print("out of stock case:", out_of_stock_state)

# Output:
# in stock case: {'requested_qty': 2, 'available_qty': 5, 'in_stock': True, 'reserved': True}
# out of stock case: {'requested_qty': 10, 'available_qty': 5, 'in_stock': False, 'backorder_notified': True}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A trigger starts the workflow engine that keeps shared state and a step log and checks an idempotency guard before running any side effect skipping it if it already ran or running it on the first attempt](images/build-your-own-workflow-engine/1786048650350-786151094.png)

*The idempotency guard sits between the engine and every side effect not just the risky ones.*

### 4.2 Retrying a failed step without repeating side effects

A retry that simply re-runs a step's code is fine for a pure computation. It is dangerous for a step that sends an email or charges a card because a retry after a false failure means doing that twice.

The fix is an idempotency guard: a record of which side effects already ran keyed by something stable like an order id. A retried step checks that record before doing the risky part again.

This is a real design decision not a detail to skip. A workflow engine that retries blindly looks fine in a demo and then double-charges a customer the first time a network call times out after actually succeeding.

```python
class IdempotencyGuard:
    """Tracks which side-effect keys have already run, so a retried step
    can skip the side effect itself while still returning a result."""

    def __init__(self):
        self.completed = set()

    def run_once(self, key, action):
        if key in self.completed:
            return f"skipped (already done): {key}"
        result = action()
        self.completed.add(key)
        return result


def send_receipt_email(order_id):
    return f"email sent for order {order_id}"


if __name__ == "__main__":
    guard = IdempotencyGuard()
    order_id = "ORD-4471"

    # Simulate the step being attempted twice, e.g. because the network
    # call after the email succeeded still looked like a failure.
    for attempt in (1, 2):
        outcome = guard.run_once(f"send_receipt:{order_id}", lambda: send_receipt_email(order_id))
        print(f"attempt {attempt}: {outcome}")

# Output:
# attempt 1: email sent for order ORD-4471
# attempt 2: skipped (already done): send_receipt:ORD-4471

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A payment workflow charges a card and the charge step gets its own retry budget since gateways occasionally time out under load.
> 
> Once the charge succeeds a branch checks the amount: orders over a threshold go to a fraud review step everything else goes straight to fulfillment.
> 
> Both paths eventually reach a shared "send confirmation" step that reads the shared state to know which path the order actually took.

A data pipeline agent chains a fetch step a transform step and a load step the same way retrying only the fetch step since that is the one talking to a flaky external API.

A support agent resolving a ticket branches on the ticket category: a billing issue goes to a refund step a technical issue goes to an escalation step and both share the same "close ticket" step at the end.

None of these examples need a different engine. They need the same three pieces retries branching shared state wired up with different steps.

---

## 6. Code Implementation

This section builds the engine from scratch in two layers: a retrying WorkflowEngine first then a branching version that lets a step choose its own successor.

Keeping them separate at first makes each piece easier to follow. In practice they combine into one engine that the extensions below show.

The retrying engine below chains a fixed list of steps and retries each one up to its own retry budget before giving up.

Every example in this section is shown exactly as tested including the printed output.

```python
class Step:
    def __init__(self, name, action, retries=0):
        self.name = name
        self.action = action  # callable(state) -> state
        self.retries = retries


class WorkflowEngine:
    """Runs steps in order, retrying a step a fixed number of times before
    giving up, and passing one shared state dict from step to step."""

    def run(self, steps, state):
        log = []
        for step in steps:
            attempts = 0
            while True:
                attempts += 1
                try:
                    state = step.action(state)
                    log.append(f"{step.name}: ok on attempt {attempts}")
                    break
                except Exception as e:
                    if attempts > step.retries:
                        log.append(f"{step.name}: failed after {attempts} attempts ({e})")
                        raise
                    log.append(f"{step.name}: attempt {attempts} failed ({e}), retrying")
        return state, log


def make_flaky_fetch():
    calls = {"count": 0}

    def fetch(state):
        calls["count"] += 1
        if calls["count"] < 3:
            raise RuntimeError(f"timeout on attempt {calls['count']}")
        state["data"] = [5, 12, 9, 20, 3]
        return state

    return fetch


def compute_total(state):
    state["total"] = sum(state["data"])
    return state


if __name__ == "__main__":
    steps = [
        Step("fetch_data", make_flaky_fetch(), retries=3),
        Step("compute_total", compute_total, retries=0),
    ]
    engine = WorkflowEngine()
    final_state, log = engine.run(steps, {})
    for line in log:
        print(line)
    print()
    print("final state:", final_state)

# Output:
# fetch_data: attempt 1 failed (timeout on attempt 1), retrying
# fetch_data: attempt 2 failed (timeout on attempt 2), retrying
# fetch_data: ok on attempt 3
# compute_total: ok on attempt 1
#
# final state: {'data': [5, 12, 9, 20, 3], 'total': 49}

```

fetch_data fails on its first two attempts and only succeeds on the third all within its retry budget of three. compute_total then reads the shared state fetch_data just wrote.

Retries alone are not enough once a workflow needs to make a decision. The engine below looks up steps by name and lets each one choose the next step based on its own result.

```python
class BranchingWorkflowEngine:
    """Steps are stored by name. Each step returns the updated shared state
    plus the name of the next step to run, or None to stop the workflow."""

    def __init__(self, steps):
        self.steps = steps  # name -> callable(state) -> (state, next_step_name)

    def run(self, start, state):
        log = []
        current = start
        while current is not None:
            action = self.steps[current]
            state, next_step = action(state)
            log.append(f"ran {current}, next -> {next_step}")
            current = next_step
        return state, log


def check_order_total(state):
    state["checked"] = True
    if state["order_total"] >= 100:
        return state, "apply_discount"
    return state, "charge_full_price"


def apply_discount(state):
    state["final_price"] = round(state["order_total"] * 0.9, 2)
    return state, "send_receipt"


def charge_full_price(state):
    state["final_price"] = state["order_total"]
    return state, "send_receipt"


def send_receipt(state):
    state["receipt_sent"] = True
    return state, None


if __name__ == "__main__":
    steps = {
        "check_order_total": check_order_total,
        "apply_discount": apply_discount,
        "charge_full_price": charge_full_price,
        "send_receipt": send_receipt,
    }
    engine = BranchingWorkflowEngine(steps)

    state_a, log_a = engine.run("check_order_total", {"order_total": 150})
    for line in log_a:
        print(line)
    print("final:", state_a)

    print()
    state_b, log_b = engine.run("check_order_total", {"order_total": 40})
    for line in log_b:
        print(line)
    print("final:", state_b)

# Output:
# ran check_order_total, next -> apply_discount
# ran apply_discount, next -> send_receipt
# ran send_receipt, next -> None
# final: {'order_total': 150, 'checked': True, 'final_price': 135.0, 'receipt_sent': True}
#
# ran check_order_total, next -> charge_full_price
# ran charge_full_price, next -> send_receipt
# ran send_receipt, next -> None
# final: {'order_total': 40, 'checked': True, 'final_price': 40, 'receipt_sent': True}

```

The same check_order_total step sends a 150 order down the discount path and a 40 order down the full-price path purely based on the shared state it read.

### 6.1 Going further: per-step retry budgets with backoff

A single fixed retry count treats every failure the same way. Giving each step its own policy with a growing delay between attempts matches how real transient failures actually clear up.

```python
class RetryPolicy:
    """Per-step retry budget with a growing delay between attempts,
    instead of one fixed retry count for every step in the workflow."""

    def __init__(self, max_attempts, base_delay=1):
        self.max_attempts = max_attempts
        self.base_delay = base_delay

    def delay_for_attempt(self, attempt):
        return self.base_delay * (2 ** (attempt - 1))


def run_with_backoff(action, policy):
    log = []
    attempt = 0
    while True:
        attempt += 1
        try:
            result = action(attempt)
            log.append(f"attempt {attempt}: ok")
            return result, log
        except RuntimeError as e:
            if attempt >= policy.max_attempts:
                log.append(f"attempt {attempt}: failed ({e}), out of retries")
                raise
            delay = policy.delay_for_attempt(attempt)
            log.append(f"attempt {attempt}: failed ({e}), waiting {delay}s before retry")


def flaky_payment_charge(attempt):
    if attempt < 3:
        raise RuntimeError("gateway busy")
    return "charge succeeded"


if __name__ == "__main__":
    policy = RetryPolicy(max_attempts=4, base_delay=1)
    result, log = run_with_backoff(flaky_payment_charge, policy)
    for line in log:
        print(line)
    print("result:", result)

# Output:
# attempt 1: failed (gateway busy), waiting 1s before retry
# attempt 2: failed (gateway busy), waiting 2s before retry
# attempt 3: ok
# result: charge succeeded

```

### 6.2 Persisting workflow state so a run can resume

A long workflow that crashes halfway through should not have to restart from step one. Saving which step last completed lets a new run pick up exactly where the old one stopped.

![A list of Step objects feeds WorkflowEngine.run that applies a per-step retry policy branches on each step result saves progress to disk and writes every outcome to a run log](images/build-your-own-workflow-engine/1786048652657-911394277.png)

*The retry policy and the saved progress are the two seams that make recovery possible.*

```python
import json


def save_workflow_state(path, step_name, state):
    with open(path, "w") as f:
        json.dump({"last_completed_step": step_name, "state": state}, f)


def load_workflow_state(path):
    with open(path) as f:
        return json.load(f)


if __name__ == "__main__":
    path = "/tmp/workflow_engine_progress_demo.json"
    save_workflow_state(path, "fetch_data", {"data": [5, 12, 9], "total": 26})

    saved = load_workflow_state(path)
    print("last completed step:", saved["last_completed_step"])
    print("state so far:", saved["state"])

    remaining_steps = ["fetch_data", "compute_total", "send_report"]
    resume_from = remaining_steps.index(saved["last_completed_step"]) + 1
    print("resuming at:", remaining_steps[resume_from])

# Output:
# last completed step: fetch_data
# state so far: {'data': [5, 12, 9], 'total': 26}
# resuming at: compute_total

```

---

## 7. Testing Your Code

A workflow engine is easy to test because every piece is a plain function or a small class with an obvious checkable outcome.

The tests below check three things: a step succeeds within its retry budget a step raises once its retry budget is exhausted and shared state actually flows from one step into the next.

None of these tests need mocking a language model. They only need the engine and a couple of small fake steps built for the test.

```python
class Step:
    def __init__(self, name, action, retries=0):
        self.name = name
        self.action = action
        self.retries = retries


class WorkflowEngine:
    def run(self, steps, state):
        for step in steps:
            attempts = 0
            while True:
                attempts += 1
                try:
                    state = step.action(state)
                    break
                except RuntimeError:
                    if attempts > step.retries:
                        raise
        return state


def test_step_succeeds_within_retry_budget():
    calls = {"count": 0}

    def flaky(state):
        calls["count"] += 1
        if calls["count"] < 2:
            raise RuntimeError("temporary failure")
        state["done"] = True
        return state

    engine = WorkflowEngine()
    result = engine.run([Step("flaky", flaky, retries=2)], {})
    assert result["done"] is True
    assert calls["count"] == 2


def test_step_raises_after_retries_exhausted():
    def always_fails(state):
        raise RuntimeError("permanent failure")

    engine = WorkflowEngine()
    raised = False
    try:
        engine.run([Step("broken", always_fails, retries=1)], {})
    except RuntimeError:
        raised = True
    assert raised is True


def test_shared_state_passes_between_steps():
    def step_a(state):
        state["a"] = 1
        return state

    def step_b(state):
        state["b"] = state["a"] + 1
        return state

    engine = WorkflowEngine()
    result = engine.run([Step("a", step_a), Step("b", step_b)], {})
    assert result == {"a": 1, "b": 2}


if __name__ == "__main__":
    test_step_succeeds_within_retry_budget()
    test_step_raises_after_retries_exhausted()
    test_shared_state_passes_between_steps()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| LangGraph | Graph-based steps with built-in state retries and conditional edges | Production agent workflows with real branching logic |
| Prefect | A general-purpose workflow engine with retries and scheduling | Workflows that mix agent steps with regular data pipeline work |
| Airflow | A mature DAG scheduler with retries backfills and a large operator ecosystem | Batch-oriented workflows that run on a fixed schedule |
| Temporal | Durable execution that survives process crashes mid-workflow | Long-running workflows where losing progress on a crash is not acceptable |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Reliability | Transient failures recover automatically instead of killing the whole run | A poorly set retry budget can mask a real permanent failure |
| Traceability | Branch decisions and retries are both logged easy to reconstruct after the fact | More moving parts than a single script more to reason about up front |
| Reusability | Steps are small and independent easy to reorder or reuse in a new workflow | Steps that quietly depend on undocumented state keys are hard to reuse safely |

---

## 10. Best Practices

- Keep the shared state a plain serializable structure so a workflow can be logged or resumed later.
- Give every step its own retry budget not one global number since steps fail for different reasons.
- Make branching decisions from the state not from hidden variables buried inside a step.
- Log which branch was taken and why branching logic that cannot be traced is impossible to debug.
- Guard any side effect with an idempotency check before letting a retry run it again.
- Persist progress on long workflows so a crash mid-run does not mean starting over.

---

## 11. Common Mistakes and How to Avoid Them

Most workflow engine bugs come from treating retries branching and state as afterthoughts instead of first-class parts of the design.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Retrying every step the same fixed number of times | A flaky network call and a step that is simply wrong get treated identically | Set retry counts per step based on how that step actually tends to fail |
| Mutating shared state in ways later steps cannot predict | A step reads a key another step already renamed or removed | Treat state keys as a contract between steps and document what each step reads and writes |
| Branching hidden inside deeply nested conditionals | Nobody can tell which path ran without reading every line | Make the next step an explicit return value as shown in section 6 |

---

## 12. Real Company Usage

Payment systems use exactly this pattern: charge the card with retries then branch into a fraud review path or a normal fulfillment path based on the result.

Data pipelines that feed a dashboard chain a fetch step a transform step and a load step together the same way retrying whichever one talks to a flaky external system.

---

## 13. Hands-on Project: Build and Extend It

Build the retrying engine from section 6 first then add the branching version and confirm both outputs match what is shown above before extending either one.

- Give each step its own retry count instead of one engine-wide default.
- Add a per-step timeout so a hang counts as a failure instead of blocking forever.
- Add an idempotency guard around any step that has a real side effect.
- Persist the shared state to disk after every step so a crashed workflow can resume where it left off.
- Add a logging step that runs after every branch recording which path was taken.
- Let two independent branches run at the same time and join their results back into one shared state.

![A base engine is extended in four directions: a per-step retry budget a per-step timeout persisted progress and parallel branches](images/build-your-own-workflow-engine/1786048657862-130339385.png)

*Each extension is independent add them one at a time and test after each.*

---

## 14. Production Tips and Debugging

Structured logs are the difference between debugging a failed run in five minutes and re-running it with print statements sprinkled in.

Log the step name whether it succeeded the attempt number and which step it branched to next as one JSON line per event. That format is easy to search and easy to ship to any log aggregator.

When a step fails repeatedly in production the attempt number is usually the fastest way to tell a transient issue like a timeout from a structural one like a missing permission that will never clear on its own.

```python
import json


def log_step_event(step_name, success, attempt, next_step=None):
    """Emits one structured JSON line per step outcome, including which
    step the workflow branches to next."""
    record = {
        "step": step_name,
        "success": success,
        "attempt": attempt,
        "next_step": next_step,
        "ts": 1732000000,  # fixed for deterministic output in this demo
    }
    print(json.dumps(record))


if __name__ == "__main__":
    log_step_event("fetch_inventory", False, attempt=1, next_step=None)
    log_step_event("fetch_inventory", True, attempt=2, next_step="check_discount")
    log_step_event("check_discount", True, attempt=1, next_step="apply_discount")

# Output:
# {"step": "fetch_inventory", "success": false, "attempt": 1, "next_step": null, "ts": 1732000000}
# {"step": "fetch_inventory", "success": true, "attempt": 2, "next_step": "check_discount", "ts": 1732000000}
# {"step": "check_discount", "success": true, "attempt": 1, "next_step": "apply_discount", "ts": 1732000000}

```

---

## 15. Performance at Scale

A single workflow running one step at a time is fine for one user. A platform running thousands of independent workflow instances at once needs a way to spread that work across a fixed pool of workers.

Each workflow instance is independent of every other one so this scales by batching run a fixed number of instances at a time and pull the next one as soon as a worker frees up.

```python
from collections import deque


def run_many_workflows(workflow_ids, worker_count):
    """Simulates running many independent workflow instances across a
    fixed pool of workers, batching so at most worker_count run at once."""
    queue = deque(workflow_ids)
    batches = []
    while queue:
        batch = [queue.popleft() for _ in range(min(worker_count, len(queue)))]
        batches.append(batch)
    return batches


if __name__ == "__main__":
    workflow_ids = [f"wf_{i}" for i in range(1, 8)]
    batches = run_many_workflows(workflow_ids, worker_count=3)

    for i, batch in enumerate(batches, start=1):
        print(f"batch {i}: {batch}")

# Output:
# batch 1: ['wf_1', 'wf_2', 'wf_3']
# batch 2: ['wf_4', 'wf_5', 'wf_6']
# batch 3: ['wf_7']

```

![Many independent workflow runs sit in a queue a worker pool pulls from that queue each worker runs its own engine instance and every instance writes its results to a shared results store](images/build-your-own-workflow-engine/1786048659804-179273474.png)

*Each engine instance stays independent only the results store is shared.*

---

## 16. Frequently Asked Questions

Q: Why retry a step instead of just letting it fail once?

A: Plenty of real failures are transient a timed-out network call or a rate limit that clears a second later. Retrying those a few times fixes most of them without any human involved.

Q: How is branching here different from a plain if statement in the calling code?

A: An if statement hides the decision inside whatever function happens to contain it. Making the next step an explicit return value like next_step in section 6 keeps the whole path traceable from outside the step itself.

Q: What happens to the shared state if a step raises an exception the retries never fix?

A: In this implementation the exception propagates up and the workflow stops. A production engine would usually also save the state at that point so the failure can be inspected or resumed later.

Q: Does every step need its own retry budget or is a shared default fine?

A: A shared default is fine to start with but a step calling an external API and a step doing pure computation fail for very different reasons. Splitting the budget per step as shown in section 6.1 pays off quickly.

Q: Can two branches run at the same time instead of one after another?

A: Yes if they do not depend on each other's output. The engine here runs one step at a time for clarity but nothing about shared state or branching requires that only a step waiting on another step's result does.

---

## 17. Quick Reference

The table below is a fast lookup for the core pieces built in this project useful when wiring a workflow engine into a bigger agent.

| Piece | Role |
|---|---|
| Step | One unit of work with a name an action and a retry budget |
| WorkflowEngine.run(steps state) | Runs steps in order retrying each one within its own budget |
| BranchingWorkflowEngine.run(start state) | Runs steps by name following whatever next step each one returns |
| RetryPolicy | Caps attempts per step and grows the delay between them |
| IdempotencyGuard | Skips a side effect on a retry if it already ran once |

---

## 18. Self-Check: Test Your Understanding

1. Explain in one sentence why a retry budget belongs on each step instead of on the whole workflow.

2. Walk through what happens step by step when check_order_total sees an order_total of exactly 100 in the section 6 example.

3. Describe what could go wrong if a payment step had no idempotency guard and its retry ran twice.

4. Explain why making the next step an explicit return value is easier to debug than a nested if statement.

5. Describe a real task from your own work that could be modeled as three or four steps and name one step that would need a retry.

---

## 19. Summary

A workflow engine is a small loop: run a step retry it if it fails branch to whichever step comes next based on the result and carry one shared state along the whole way.

That loop is what turns a pile of individual agent steps into something that behaves like a real recoverable pipeline instead of a fragile script.

The engine built here is deliberately small. Every extension in this project backoff persistence idempotency adds onto that same base instead of replacing it.

Once retries branching and shared state feel obvious the bigger agent frameworks in this course will look like variations on this same loop not entirely new ideas.

