# Replanning After Failures

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-replanning-after-failures

Steps fail. A supplier runs out of stock. A server times out. A ship is cancelled. A weak agent treats every failure the same way. It either retries again and again or throws away the whole plan and starts again. A good agent first asks what kind of failure it is facing. Then it repairs only the part of the plan that is actually broken and keeps everything that already worked.

![When a step fails the agent asks what kind of failure it is. A temporary failure means retry the same step. An option that is gone means switch to a backup. A broken plan means replan the remaining steps. An impossible goal means stop and ask a person](../images/aad-replanning-after-failures/overview.png)

*Four kinds of failure and four different responses.*

In this lesson you will learn to sort failures into four levels and respond to each one correctly. You will build an agent that keeps finished work through a retry and a supplier switch and a full replan of the remaining steps.

---

## 1. Understanding Failure Levels

Failures differ in how much of the plan they damage. Each level needs a different response.

- **Temporary failure:** The step should work if tried again soon. A power cut or a network timeout.
- **Unavailable option:** One way of doing the step no longer works but another way does. A supplier is out of stock.
- **Broken assumption:** Something the plan relied on has stopped holding. The vessel the plan was built around is cancelled.
- **Impossible goal:** No change of plan can reach the goal right now. A required document has expired.
- **Replan budget:** The most times the agent may rebuild the plan before it asks a person for help.

> 💡 **Think of It Like This**
> 
> Think of cooking for a family function in Tiruppur. The gas flame flickers out so you light it again. The usual shop has no paneer so you buy it from the next shop. The hall kitchen floods so you move the remaining cooking to a relative's house. You do not throw away the dishes already made.
> 
> If the function itself is called off you stop cooking and ask the family what to do with the food.
> 
> **Relighting the gas is a retry. The other shop is a backup option. Moving kitchens is replanning the remaining steps. Asking the family is stopping when the goal itself is gone.**

---

## 2. A Real Story: The Cancelled Vessel

Tiruppur exports knitwear to buyers across the world. Each order passes through dyeing and stitching and labelling and packing before it reaches a port.

### 2.1 The Setup

Karthik handles operations at a knitwear exporter in Tiruppur. The agent manages each order from dyeing to the shipping bill. This week's order is 5000 T shirts for a buyer in Leicester.

### 2.2 What Went Wrong

The first agent replanned from the start on every failure. When a vessel was cancelled it built a fresh plan and sent a second dyeing order for fabric that was already dyed. On another order it kept retrying a label supplier that had clearly run out of stock. Karthik's team lost lakhs of rupees in repeated work and lost days in waiting.

### 2.3 Four Kinds of Failure

The team taught the agent to sort each failure first. Retry what is temporary. Switch what is unavailable. Rebuild just what is left when an assumption breaks. Stop and ask Karthik when the goal cannot be reached.

![Comparison of an agent that restarted from scratch on every failure and caused a second dyeing order against an agent that sorted each failure and retried the power cut and switched the label supplier and rebuilt only the truck and papers for the new port](../images/aad-replanning-after-failures/repair-compare.png)

*Same failures on both sides. Sorting them first saved the finished work.*

> 💡 **Step by Step**
> 
> - Dyeing fails because of a power cut. The failure is temporary so the agent retries and it works.
> - Stitching finishes without trouble.
> - Kovai Labels has run out of woven labels. The agent switches to Erode Weaves.
> - Packing finishes and four steps are now done.
> - Booking the truck to Chennai fails because the vessel is cancelled and the next one sails from Tuticorin.
> - The agent keeps the four finished steps and rebuilds only the truck booking and the shipping bill for Tuticorin.

---

## 3. Choosing the Right Response

The response must match the level of the failure. Getting this wrong wastes either time or money.

| Failure | Example | Response | Finished Work |
|---|---|---|---|
| Temporary | Power cut or timeout | Retry a limited number of times | Kept |
| Unavailable option | Supplier out of stock | Switch to the next backup | Kept |
| Broken assumption | Vessel cancelled | Replan only the remaining steps | Kept unless it must be undone |
| Impossible goal | Letter of credit expired | Stop and ask a person | Kept and reported |

Tools help by returning clear error kinds. An error that says `TEMPORARY` or `PLAN_BROKEN` is far easier to act on than a plain failed message. **Tool Execution Errors** showed how to design these errors.

> **Golden Rule**
> 
> Sort a failure before you react to it. A retry cannot fix a broken plan and a new plan cannot fix a power cut.

---

## 4. Keeping Finished Work

Replanning means rebuilding what is left. It does not mean starting again. The agent passes its finished steps to the planner so they are not repeated. In an LLM agent this means the replanning prompt lists every finished step with its result. Code then drops any step in the new plan that is already finished because a model can still repeat one by mistake.

![Four finished steps dye fabric and stitch t shirts and order labels and pack cartons are kept. Below them the truck booking to Chennai failed and is shown in red. The replan adds two new steps book truck to Tuticorin and file shipping bill for Tuticorin](../images/aad-replanning-after-failures/keep-done.png)

*Blue steps on top are kept. Only the failed step and what follows it are rebuilt.*

Sometimes a finished step must be undone before the new plan can run. If the truck to Chennai had already been booked the agent would first cancel it. This undo step is called a compensating action and it belongs in the new plan like any other step.

A replan budget stops the agent from rebuilding the plan again and again. In the code the limit is two. After that the agent hands the problem to a person with a summary of what is finished and what failed.

---

## 5. Build Failure Repair in Python

Here is Karthik's agent. Scripted outcomes make some steps fail in different ways. The second run adds an expired letter of credit so the agent must stop and ask.

### 5.1 The Full Code

```python
MAX_TRIES = 2
MAX_REPLANS = 2


def make_plan(port):
    return [
        {"step": "dye_fabric", "options": ["Sri Murugan Dyeing"]},
        {"step": "stitch_tshirts", "options": ["own unit"]},
        {"step": "order_labels", "options": ["Kovai Labels", "Erode Weaves"]},
        {"step": "pack_cartons", "options": ["own unit"]},
        {"step": "book_truck", "options": [f"truck to {port} port"]},
        {"step": "file_shipping_bill", "options": [f"{port} customs"]},
    ]


def replan_rest(done_steps, new_facts):
    fresh = make_plan(new_facts["port"])
    return [s for s in fresh if s["step"] not in done_steps]


def run(outcomes):
    plan = make_plan("Chennai")
    done, tries, replans = [], {}, 0
    while plan:
        step = plan[0]
        option = step["options"][0]
        key = (step["step"], option)
        tries[key] = tries.get(key, 0) + 1
        kind, detail = outcomes.get((step["step"], option, tries[key]), ("OK", ""))
        if kind == "OK":
            print(f"  done   {step['step']} with {option}")
            done.append(step["step"])
            plan = plan[1:]
        elif kind == "TEMPORARY" and tries[key] < MAX_TRIES:
            print(f"  retry  {step['step']} because {detail}")
        elif kind == "UNAVAILABLE" and len(step["options"]) > 1:
            step["options"] = step["options"][1:]
            print(f"  switch {step['step']} from {option} to {step['options'][0]} because {detail}")
        elif kind == "PLAN_BROKEN" and replans < MAX_REPLANS:
            replans += 1
            new_facts = {"port": "Tuticorin"}
            plan = replan_rest(done, new_facts)
            print(f"  replan because {detail}")
            print(f"         kept {len(done)} finished steps and rebuilt {len(plan)}: {', '.join(s['step'] + ' via ' + s['options'][0] for s in plan)}")
        else:
            print(f"  STOP   {step['step']} failed because {detail}")
            print(f"         finished so far: {', '.join(done)}")
            print("         asking the export manager to decide")
            return "escalated"
    return "shipped"


normal_week = {
    ("dye_fabric", "Sri Murugan Dyeing", 1): ("TEMPORARY", "power cut at the dyeing unit"),
    ("order_labels", "Kovai Labels", 1): ("UNAVAILABLE", "woven label stock is finished"),
    ("book_truck", "truck to Chennai port", 1): ("PLAN_BROKEN", "the 14 June vessel from Chennai is cancelled and the next one sails from Tuticorin"),
}
print("Order 5000 T shirts for a buyer in Leicester")
print("Result:", run(normal_week))

bad_week = dict(normal_week)
bad_week[("file_shipping_bill", "Tuticorin customs", 1)] = ("IMPOSSIBLE", "the buyer's letter of credit expired on 12 June")
print("\nSame order in a week when the letter of credit has expired")
print("Result:", run(bad_week))
```

### 5.2 What You Will See

Save the file as `export_repair.py` and run `python export_repair.py`.

```text
Order 5000 T shirts for a buyer in Leicester
  retry  dye_fabric because power cut at the dyeing unit
  done   dye_fabric with Sri Murugan Dyeing
  done   stitch_tshirts with own unit
  switch order_labels from Kovai Labels to Erode Weaves because woven label stock is finished
  done   order_labels with Erode Weaves
  done   pack_cartons with own unit
  replan because the 14 June vessel from Chennai is cancelled and the next one sails from Tuticorin
         kept 4 finished steps and rebuilt 2: book_truck via truck to Tuticorin port, file_shipping_bill via Tuticorin customs
  done   book_truck with truck to Tuticorin port
  done   file_shipping_bill with Tuticorin customs
Result: shipped

Same order in a week when the letter of credit has expired
  retry  dye_fabric because power cut at the dyeing unit
  done   dye_fabric with Sri Murugan Dyeing
  done   stitch_tshirts with own unit
  switch order_labels from Kovai Labels to Erode Weaves because woven label stock is finished
  done   order_labels with Erode Weaves
  done   pack_cartons with own unit
  replan because the 14 June vessel from Chennai is cancelled and the next one sails from Tuticorin
         kept 4 finished steps and rebuilt 2: book_truck via truck to Tuticorin port, file_shipping_bill via Tuticorin customs
  done   book_truck with truck to Tuticorin port
  STOP   file_shipping_bill failed because the buyer's letter of credit expired on 12 June
         finished so far: dye_fabric, stitch_tshirts, order_labels, pack_cartons, book_truck
         asking the export manager to decide
Result: escalated
```

### 5.3 How the Code Works

1. **make_plan.** Builds the six steps for a given port. Each step lists the options it can use in order.
2. **outcomes.** Scripted results keyed by step and option and try number. Anything not listed works.
3. **TEMPORARY.** Retried until `MAX_TRIES` is reached.
4. **UNAVAILABLE.** Drops the failed option and moves to the next backup.
5. **PLAN_BROKEN.** Calls `replan_rest` with the new facts and skips every step already finished.
6. **IMPOSSIBLE.** Stops and reports what is finished so a person can decide.

### 5.4 Try These Changes Yourself

1. Make Erode Weaves fail too and see the agent stop at the label step.
2. Set `MAX_REPLANS` to 0 and watch the vessel cancellation become a stop.
3. Add a `cancel_truck` compensating step when the plan changes port after the truck is booked.

---

## 6. Common Mistakes

Failure handling mistakes are expensive because they repeat paid work or hide problems until a person finds them late.

### 6.1 Mistakes Teams Make

- Restarting the whole plan for every failure.
- Retrying forever when the option is clearly gone.
- Replanning without telling the planner which steps are already done.
- Forgetting to undo finished steps that the new plan no longer needs.
- Having no replan limit so the agent never gives up and never asks for help.

> **Golden Rule**
> 
> Always give the planner the list of finished steps. A replan that ignores them will repeat paid and completed work.

---

## 7. Interview Questions

Many agent designs fall apart at failure handling. Expect questions on it.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the main kinds of step failure? | Temporary and unavailable option and broken assumption and impossible goal. |
| When should an agent replan instead of retrying? | When something the plan relied on is no longer true. |
| Why keep finished steps when replanning? | Redoing them wastes money and time and can cause duplicates. |
| What is a compensating action? | A step that undoes earlier work the new plan no longer needs. |
| Why have a replan budget? | So the agent stops and asks a person instead of looping. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Sort every failure before acting on it.
- Retry temporary failures a limited number of times.
- Switch to a backup when one option is gone.
- Rebuild just the steps that are left when an assumption breaks.
- Stop and ask a person when the goal cannot be reached.
- Keep finished work and undo only what the new plan cannot use.

### 8.2 What Comes Next

Many failures can be avoided by looking at a plan before running it. In the next lesson **Evaluating Planned Actions** you will check steps for risk and cost before they happen.

