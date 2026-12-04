# Revalidation Before Execution

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-revalidation-before-execution

An approval or a confirmation is given at one moment. The action often runs later. In between the world moves. Prices change and stock gets sold to another buyer. A policy is updated or the approver is transferred. Someone edits the order. If the agent acts on the old picture it can sell too cheap or sell the same goods twice or use an approval that no longer counts. **Revalidation before execution** saves a snapshot of the key facts when approval is given. Right before acting it reads the live values and compares them. If anything important changed the action is held for a fresh approval.

![Approve and save a snapshot. Time passes. Read the live values. Compare with the snapshot. Act or ask for a fresh approval](../images/aad-revalidation-before-execution/overview.png)

*Check again at the last moment.*

This lesson covers what can change between approval and action and how to check it. It also covers practical habits such as version numbers and age limits. A Python example then runs one rubber sale order through five changing situations.

---

## 1. Understanding Revalidation

These words describe checking again right before acting.

- **Revalidation:** Checking that an approved action is still right just before it runs.
- **Check then use gap:** The time between checking something and acting on it.
- **Snapshot:** The key facts saved at the moment of approval.
- **Material change:** A change big enough to need a fresh approval.
- **Version number:** A counter that rises each time a record is edited.
- **Age limit:** How old an approval may be before it must be given again.

> 💡 **Think of It Like This**
> 
> Think of a rubber growers cooperative in Kailashahar. In the morning the secretary signs a sale at that day's price. Before the truck is loaded in the evening the store keeper checks the price board and the stock register again.
> 
> If the price has jumped or the sheets were already sold he holds the truck. He also holds it if the secretary has been transferred. Then he goes back for a new signature.
> 
> **The morning signature with its price is the snapshot. Checking the board and register before loading is revalidation. Holding the truck is asking for a fresh approval.**

---

## 2. A Real Story: The Morning Price

Kailashahar is a town in the Unakoti district of northern Tripura. Rubber is the main cash crop for many families there.

### 2.1 The Setup

A rubber growers cooperative in Kailashahar used an agent to sell rubber sheets to traders. Secretary Bimal Debbarma approved each sale in the morning. Developer Sangita Reang ran approved sales through a queue that often reached them hours later.

### 2.2 What Went Wrong

One week the market price rose sharply during the day. Sales approved at Rs 182 a kg in the morning went through at that price in the evening when the market paid Rs 195. Twice the same lot was sold to two traders because the queue ran an older approval after the stock had gone.

After the secretary was transferred his pending approvals still went through. The cooperative lost about Rs 78,000 that week.

![Morning approvals ran in the evening. Sheets sold at the old lower price. The same stock was sold to two buyers. About Rs 78,000 was lost in one week](../images/aad-revalidation-before-execution/old-price.png)

*Approvals outlived the facts they were based on.*

### 2.3 Checking at the Last Moment

Sangita added revalidation before every sale.

> 💡 **Step by Step**
> 
> - Each approval saved the price and stock and policy version and approver and order version.
> - Right before selling the agent read the live values.
> - A price move over 2 percent sent the sale back for approval.
> - Too little stock stopped the sale.
> - A new policy version or an approver who could no longer approve meant a fresh approval.
> - Edited orders and approvals older than four hours were held.

---

## 3. What Can Change

Each item needs its own check.

| Fact | How It Changes | Check |
|---|---|---|
| Price | Market moves during the day | Hold if it moved more than a set percent |
| Stock | Another order takes it | Stop if not enough remains |
| Policy | Rules are updated | Run the new policy again |
| Approver | Transferred or loses rights | Need a new approval |
| Record | Someone edits the order | Compare version numbers |
| Time | Approval sits in a queue | Hold if older than the age limit |

> **Golden Rule**
> 
> Read live values right before acting and compare them with what was approved. An approval is only as good as the facts it was based on.

---

## 4. Comparing at the Last Moment

The comparison is simple once the snapshot exists.

![Approved at 10 AM at Rs 182. Run at 1 PM when the price is Rs 195. If the price moved more than 2 percent the sale is held for a fresh approval. Otherwise it sells](../images/aad-revalidation-before-execution/gap.png)

*A small threshold catches costly moves.*

- **Save the right facts:** Anything that would change the approver's mind.
- **Set thresholds:** Small changes may pass and big ones need a person.
- **Stop on hard limits:** Missing stock or lost rights stop the action.
- **Tell the user:** Explain why the action was held.

---

## 5. Practical Habits

A few habits make revalidation cheap and reliable.

- **Version numbers:** Every edit raises the version so a change is easy to spot.
- **Age limits:** Old approvals expire even if nothing else changed.
- **Short queues:** The shorter the gap the fewer surprises.
- **Atomic updates:** Reserve stock in the same step as the sale so two orders cannot take it.
- **Log both sets:** Record the snapshot and the live values at execution.

In a real database the stock check and the update must be one statement. In SQL that looks like `UPDATE lots SET kg = kg - 2000 WHERE lot_id = 'L7' AND kg >= 2000`. If no row was updated the stock was already gone and the sale stops. MongoDB does the same with `find_one_and_update` and a filter such as `{"kg": {"$gte": 2000}}`. Two agents running at the same time can then never both take the last 2,000 kg.

---

## 6. Revalidate Before Acting in Python

This example approves a sale of 2,000 kg of rubber and saves a snapshot. Five situations follow. In the first the sale runs ten minutes later with nothing changed. In the others the price rises or the stock goes or the approver is transferred while the policy changes. In the last the order is edited and the approval grows old. Each time the code compares live values with the snapshot before selling.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is counted in minutes so the output stays the same.

```python
import copy

PRICE_MOVE_LIMIT = 0.02
MAX_AGE_MIN = 240


def snapshot(state, order):
    return {"price": state["price"], "stock": state["stock"], "policy": state["policy_version"],
            "approver_active": state["approvers"][order["approved_by"]], "version": state["order_versions"][order["id"]],
            "at": state["clock"]}


def revalidate(state, order, snap):
    problems = []
    if state["clock"] - snap["at"] > MAX_AGE_MIN:
        problems.append(f"approval is {state['clock'] - snap['at']} minutes old")
    move = abs(state["price"] - snap["price"]) / snap["price"]
    if move > PRICE_MOVE_LIMIT:
        problems.append(f"price moved from Rs {snap['price']} to Rs {state['price']} a kg")
    if state["policy_version"] != snap["policy"]:
        problems.append(f"policy changed from {snap['policy']} to {state['policy_version']}")
    if not state["approvers"][order["approved_by"]]:
        problems.append(f"{order['approved_by']} can no longer approve")
    if state["order_versions"][order["id"]] != snap["version"]:
        problems.append("the order was edited after approval")
    return problems


def execute(state, order, snap):
    if state["stock"] < order["kg"]:
        return f"stopped: only {state['stock']} kg left for an order of {order['kg']} kg"
    problems = revalidate(state, order, snap)
    if problems:
        return "held for a fresh approval: " + "; ".join(problems)
    state["stock"] -= order["kg"]
    return f"sold {order['kg']} kg at Rs {state['price']} a kg"


def main():
    base = {"clock": 600, "price": 182, "stock": 5000, "policy_version": "sales-v4",
            "approvers": {"secretary-debbarma": True}, "order_versions": {"SO-1": 1}}
    order = {"id": "SO-1", "kg": 2000, "approved_by": "secretary-debbarma"}
    cases = [
        ("run ten minutes later", lambda s: s.update(clock=610)),
        ("evening and the price rose", lambda s: s.update(clock=780, price=195)),
        ("another buyer took the stock", lambda s: s.update(clock=640, stock=1200)),
        ("approver transferred and policy updated", lambda s: (s["approvers"].update({"secretary-debbarma": False}), s.update(clock=650, policy_version="sales-v5"))),
        ("order edited and approval old", lambda s: (s["order_versions"].update({"SO-1": 2}), s.update(clock=900))),
    ]
    for label, change in cases:
        state = copy.deepcopy(base)
        snap = snapshot(state, order)
        change(state)
        print(f"{label:<42} {execute(state, order, snap)}")


main()
```

### 6.2 What You Will See

Save the file as revalidate.py and run `python revalidate.py`.

```text
run ten minutes later                      sold 2000 kg at Rs 182 a kg
evening and the price rose                 held for a fresh approval: price moved from Rs 182 to Rs 195 a kg
another buyer took the stock               stopped: only 1200 kg left for an order of 2000 kg
approver transferred and policy updated    held for a fresh approval: policy changed from sales-v4 to sales-v5; secretary-debbarma can no longer approve
order edited and approval old              held for a fresh approval: approval is 300 minutes old; the order was edited after approval
```

### 6.3 How the Code Works

1. **snapshot.** Saves price and stock and policy and approver status and order version and time.
2. **revalidate.** Compares price and policy and approver status and order version and age with the snapshot and lists problems.
3. **PRICE_MOVE_LIMIT and MAX_AGE_MIN.** The 2 percent and four hour thresholds.
4. **execute.** Stops at once when stock is short. Otherwise it sells only when there are no problems and takes the stock in the same step.
5. **main.** Runs five copies of the same state with different changes.

Look at the results. Only the first case sold. The price rise from 182 to 195 held the sale. Low stock stopped it. The transfer and the policy change were both reported together. The edited order was caught by its version number and the approval was also too old.

### 6.4 Try These Changes Yourself

1. Raise PRICE_MOVE_LIMIT to 10 percent and see which case changes.
2. Make only a price rise hold the sale since a fall favours the cooperative and decide if that is wise.
3. Add a check that the buyer is still in good standing.

---

## 7. Common Mistakes

These mistakes trust facts that have gone stale.

### 7.1 Mistakes Teams Make

- Acting on approvals hours later with no check.
- Saving no snapshot of what was approved.
- Checking stock and selling in separate steps.
- Ignoring policy updates for pending actions.
- Approvals that never expire.
- Holding actions without telling anyone why.

> **Golden Rule**
> 
> Reserve stock in the same step as the sale. Checking first and taking later lets two orders win the same goods.

---

## 8. Interview Questions

These questions check whether you can design revalidation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is revalidation before execution? | Checking an approved action is still right just before it runs. |
| What is the check then use gap? | The time between checking and acting when facts can change. |
| What goes in a snapshot? | The facts the approval depended on. |
| How do version numbers help? | They show whether a record was edited. |
| Why have an age limit? | Old approvals may rest on old facts. |
| What happens on a material change? | Hold the action for a fresh approval. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Save a snapshot when approving.
- Read live values just before acting.
- Hold on material changes.
- Use version numbers and age limits.
- Reserve and act in one step.

### 9.2 What Comes Next

Every decision should be reviewable later. The next lesson **Auditing Agent Decisions** covers checking why agents chose what they did.

