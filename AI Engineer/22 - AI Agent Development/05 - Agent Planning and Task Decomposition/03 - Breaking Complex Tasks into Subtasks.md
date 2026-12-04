# Breaking Complex Tasks into Subtasks

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-breaking-complex-tasks-into-subtasks

Users give agents large goals. Take my shop online. Prepare for the audit. Move our office to the new building. No single tool call can do any of these. The agent must split the goal into smaller pieces and keep splitting until every piece is something it can actually do and check. This skill is called task decomposition and almost every planning agent depends on it.

![Decomposition loop. For any task ask whether a single tool call can finish it and be checked. If yes keep it as a leaf task. If no break it into smaller parts and ask the same question for each part](../images/aad-breaking-complex-tasks-into-subtasks/overview.png)

*Keep splitting until every piece is one tool call that can be checked.*

In this lesson you will break a real goal into a tree of subtasks and learn how to tell a good subtask from a poor one. You will also check a breakdown written by a model before trusting it.

---

## 1. Understanding Task Decomposition

Decomposition has its own small set of words. They make the rest of the lesson easier to follow.

- **Compound task:** A task too large to run directly. Such as build the catalogue.
- **Leaf task:** A task small enough to run as one action with a clear done check. Such as register the domain.
- **Breakdown:** The rule that says which smaller tasks make up a compound task.
- **Task tree:** The picture you get when every compound task is broken down until only leaves remain at the bottom.
- **Depth:** How many levels sit between the main goal and a leaf. Very deep trees are hard to follow.

These words come from classical AI planning. A Hierarchical Task Network or HTN planner works exactly this way. It holds a list of methods that say how each compound task splits and keeps applying them until only primitive tasks remain. An LLM agent does the same job but the model can invent a breakdown for a goal nobody wrote a method for. That flexibility is why the breakdown must be checked in code.

> 💡 **Think of It Like This**
> 
> Think of an Onam sadya for sixty guests at a family home in Kozhikode. Nobody is told to make the sadya. The head cook splits it into dishes such as rice and sambar and avial and payasam. Each dish is then split into jobs such as cutting the vegetables or grating the coconut.
> 
> A job is small enough when one person can do it and everyone can see when it is done. Grate four coconuts is a good job. Help with the food is not.
> 
> **The sadya is the main goal. The dishes are compound tasks. Grating four coconuts is a leaf task. The head cook's way of splitting the meal is the breakdown.**

---

## 2. A Real Story: Taking the Halwa Shop Online

Many old family shops in Kerala now sell across India through their own websites and WhatsApp. Getting there involves a surprising number of small jobs.

### 2.1 The Setup

Fathima runs her family's halwa and banana chips shop on SM Street in Kozhikode. Customers from Bengaluru and the Gulf keep asking whether they can order online. She asks the agent to take the shop online.

### 2.2 What Went Wrong

The first agent split the goal into three pieces. Build a website and do marketing and handle logistics. None of these matched a tool. The agent wrote long advice about each one and then stopped. A week later nothing had been registered or uploaded or ordered.

### 2.3 Splitting Until Each Piece Can Run

The team changed the rule. The agent keeps breaking a task down until a single tool can finish each piece and the result can be verified. Take the shop online became three parts and those became nine leaf tasks.

![Task tree for taking the shop online. The goal splits into set up the store and arrange delivery and tell customers. Next the store splits into register domain and build catalogue and UPI payments. The catalogue splits into photos and descriptions and upload. Delivery splits into choose courier and airtight packs. Customers splits into WhatsApp catalogue and Maps listing](../images/aad-breaking-complex-tasks-into-subtasks/shop-tree.png)

*Red is the goal. White boxes are compound tasks and blue boxes are leaves that one tool call can finish.*

> 💡 **Step by Step**
> 
> - The agent asks whether the main goal is a single tool call. It is not so the agent breaks it into store and delivery and customers.
> - Set up the store is still too large. It becomes the domain and the catalogue and UPI payments.
> - Register the domain matches `register_domain` and has a check. The domain opens in a browser. That makes it a leaf.
> - Build the catalogue becomes photos and descriptions and upload. All three are leaves.
> - Delivery and customers each split into two leaves.
> - Nine leaves remain. Each has one tool and one done check so the agent can start working.

---

## 3. What Makes a Good Subtask

A breakdown is only as good as its pieces. Run each leaf through these tests.

| Test | Question to Ask | Fails | Passes |
|---|---|---|---|
| Runnable | Does one tool or one action finish it? | Do marketing | Share the WhatsApp catalogue |
| Checkable | Can the agent see that it is done? | Make the photos nice | 40 photos in the shared folder |
| Clear inputs | Does it say what it works on? | Upload products | Upload the 40 approved products |
| No overlap | Does any other leaf do the same work? | Upload products listed twice | Each job appears once |
| One owner | Is one tool or person responsible? | Courier and packing handled together | Choose courier and order packs apart |

If a leaf fails any test it either needs more breaking down or a clearer description. Vague verbs such as handle and manage and do are a warning sign.

One leaf needs a closer look. The tool book_photographer only books the shoot but the done check is 40 photos in the shared folder. That is deliberate. Some tools start work that finishes later. The done check must still describe the result the goal needs and not just the call. The agent then waits or checks back before it marks the leaf done and moves on to the upload.

> **Golden Rule**
> 
> Every leaf task must be runnable and checkable. If you cannot name its tool and its done check it is not a leaf yet.

---

## 4. How Deep to Go

Breaking down too little leaves pieces nobody can run. Breaking down too much buries the agent in tiny steps. Both are common.

![Comparison of pieces that are too big such as do marketing which no tool can run and nobody can check against pieces that are too small such as open the camera app which create hundreds of steps. The right size is a single action whose result can be verified](../images/aad-breaking-complex-tasks-into-subtasks/size-compare.png)

*Too big and too small both hurt. One tool call with a check is the right size.*

A depth limit helps. If a branch is still not runnable after three or four levels the task is probably vague rather than large. The agent should ask the user what they mean instead of splitting further.

---

## 5. Letting the Model Break Down Tasks

In practice the model usually writes the breakdown. Give it the goal and the list of tools and ask for a tree in a fixed JSON shape.

```text
Break this goal into subtasks: Take the shop online
Keep splitting until each leaf is one call to a tool from this list:
register_domain, book_photographer, write_descriptions, upload_products,
enable_upi_payments, compare_couriers, order_packing,
share_whatsapp_catalogue, update_maps_listing
Return JSON. Each node has "task" and either "children" or both "tool" and "done_when".
Go no deeper than 3 levels below the goal.
```

Models follow this shape most of the time. They still make mistakes such as vague leaves and duplicates and made up tool names. The agent must check the breakdown in code and send any problems back to the model to fix.

> **Golden Rule**
> 
> Never run a breakdown written by a model until code has checked it. Each leaf needs a known tool and a done check.

---

## 6. Build a Task Breakdown in Python

Here is the shop breakdown in code. It expands the goal into a tree and prints every leaf with its tool and done check. Then it checks a breakdown suggested by a model and finds six problems.

### 6.1 The Full Code

```python
MAX_DEPTH = 3

BREAKDOWNS = {
    "Take the shop online": ["Set up the store", "Arrange delivery", "Tell customers"],
    "Set up the store": ["Register the domain", "Build the catalogue", "Turn on UPI payments"],
    "Build the catalogue": ["Photograph 40 products", "Write product descriptions", "Upload products to the store"],
    "Arrange delivery": ["Choose a courier", "Order airtight packs"],
    "Tell customers": ["Share the WhatsApp catalogue", "Update the Google Maps listing"],
}

ACTIONS = {
    "Register the domain": ("register_domain", "domain opens in a browser"),
    "Photograph 40 products": ("book_photographer", "40 photos in the shared folder"),
    "Write product descriptions": ("write_descriptions", "40 descriptions approved"),
    "Upload products to the store": ("upload_products", "40 products live with price and photo"),
    "Turn on UPI payments": ("enable_upi_payments", "test payment of 1 rupee received"),
    "Choose a courier": ("compare_couriers", "courier picked for Kerala and other states"),
    "Order airtight packs": ("order_packing", "500 packs ordered"),
    "Share the WhatsApp catalogue": ("share_whatsapp_catalogue", "catalogue sent to 1200 customers"),
    "Update the Google Maps listing": ("update_maps_listing", "listing shows the store link"),
}
TOOLS = {tool for tool, _ in ACTIONS.values()}


class CannotBreakDown(Exception):
    pass


def expand(task, depth=0, lines=None, leaves=None):
    lines = [] if lines is None else lines
    leaves = [] if leaves is None else leaves
    if depth > MAX_DEPTH:
        raise CannotBreakDown(f"'{task}' is still too big at depth {depth}")
    if task in ACTIONS:
        tool, done = ACTIONS[task]
        lines.append(f"{'    ' * depth}- {task}  [{tool} | done when {done}]")
        leaves.append(task)
    elif task in BREAKDOWNS:
        lines.append(f"{'    ' * depth}+ {task}")
        for part in BREAKDOWNS[task]:
            expand(part, depth + 1, lines, leaves)
    else:
        raise CannotBreakDown(f"no way to break down or run '{task}'")
    return lines, leaves


def check_breakdown(node, depth=0, seen=None, problems=None):
    seen = set() if seen is None else seen
    problems = [] if problems is None else problems
    task = node["task"]
    if depth > MAX_DEPTH:
        problems.append(f"'{task}' sits at depth {depth} which is deeper than {MAX_DEPTH}")
    if task in seen:
        problems.append(f"'{task}' appears twice")
    seen.add(task)
    children = node.get("children", [])
    if children:
        for child in children:
            check_breakdown(child, depth + 1, seen, problems)
        return problems
    if "tool" not in node:
        problems.append(f"'{task}' has no parts and no tool so nobody can run it")
    elif node["tool"] not in TOOLS:
        problems.append(f"'{task}' uses unknown tool {node['tool']}")
    if "done_when" not in node:
        problems.append(f"'{task}' has no done check")
    return problems


lines, leaves = expand("Take the shop online")
print("Breakdown written by the team")
print("\n".join(lines))
print(f"{len(leaves)} leaf tasks and each one is a single tool call\n")

model_breakdown = {
    "task": "Take the shop online",
    "children": [
        {"task": "Do marketing"},
        {"task": "Upload products to the store", "tool": "upload_products", "done_when": "40 products live"},
        {"task": "Upload products to the store", "tool": "upload_products", "done_when": "40 products live"},
        {"task": "Turn on UPI payments", "tool": "enable_upi"},
        {"task": "Handle logistics", "children": [
            {"task": "Sort out delivery", "children": [
                {"task": "Find a courier", "children": [
                    {"task": "Call three couriers", "tool": "compare_couriers", "done_when": "courier picked"}]}]}]},
    ],
}
print("Breakdown suggested by a model")
for problem in check_breakdown(model_breakdown):
    print("  problem:", problem)

BREAKDOWNS["Tell customers"].append("Go viral on Instagram")
try:
    expand("Take the shop online")
except CannotBreakDown as error:
    print("\nAfter adding a vague task")
    print("  planner says:", error)
```

### 6.2 What You Will See

Save the file as `shop_breakdown.py` and run `python shop_breakdown.py`.

```text
Breakdown written by the team
+ Take the shop online
    + Set up the store
        - Register the domain  [register_domain | done when domain opens in a browser]
        + Build the catalogue
            - Photograph 40 products  [book_photographer | done when 40 photos in the shared folder]
            - Write product descriptions  [write_descriptions | done when 40 descriptions approved]
            - Upload products to the store  [upload_products | done when 40 products live with price and photo]
        - Turn on UPI payments  [enable_upi_payments | done when test payment of 1 rupee received]
    + Arrange delivery
        - Choose a courier  [compare_couriers | done when courier picked for Kerala and other states]
        - Order airtight packs  [order_packing | done when 500 packs ordered]
    + Tell customers
        - Share the WhatsApp catalogue  [share_whatsapp_catalogue | done when catalogue sent to 1200 customers]
        - Update the Google Maps listing  [update_maps_listing | done when listing shows the store link]
9 leaf tasks and each one is a single tool call

Breakdown suggested by a model
  problem: 'Do marketing' has no parts and no tool so nobody can run it
  problem: 'Do marketing' has no done check
  problem: 'Upload products to the store' appears twice
  problem: 'Turn on UPI payments' uses unknown tool enable_upi
  problem: 'Turn on UPI payments' has no done check
  problem: 'Call three couriers' sits at depth 4 which is deeper than 3

After adding a vague task
  planner says: no way to break down or run 'Go viral on Instagram'
```

### 6.3 How the Code Works

1. **BREAKDOWNS.** Lists the parts of each compound task.
2. **ACTIONS.** Maps each leaf to its tool and its done check.
3. **expand.** Walks down the tree. It stops at leaves and raises an error for a task that is neither a leaf nor broken down.
4. **MAX_DEPTH.** Stops a branch that keeps going without reaching a runnable task.
5. **check_breakdown.** Reviews a model's tree and reports vague leaves and duplicates and unknown tools and missing done checks and branches that go too deep.

### 6.4 Try These Changes Yourself

1. Break Go viral on Instagram into two leaves with real tools and run the code again.
2. Fix the model's breakdown so `check_breakdown` reports no problems.
3. Lower `MAX_DEPTH` to 2 and see which part of the team's tree breaks.

---

## 7. Common Mistakes

Most breakdown problems show up as an agent that looks busy but finishes nothing.

### 7.1 Mistakes Teams Make

- Stopping at vague pieces such as do marketing or handle payments.
- Breaking simple jobs into dozens of tiny steps.
- Letting the same work appear in two branches.
- Allowing leaves that use tools the agent does not have.
- Splitting a vague goal deeper and deeper instead of asking the user what they mean.
- Writing done checks that describe the call such as photographer booked instead of the result such as 40 photos in the folder.

> **Golden Rule**
> 
> When a branch will not reach a runnable task within a few levels stop splitting and ask the user. The goal is unclear rather than large.

---

## 8. Interview Questions

Interviewers use decomposition questions to see whether you can turn a fuzzy goal into work an agent can carry out.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is task decomposition? | Splitting a large goal into smaller tasks until each one can be run and checked. |
| When should you stop breaking a task down? | When a single tool can finish it and you can confirm the result. |
| Why limit the depth of a task tree? | A branch that keeps going is usually vague and needs a question to the user. |
| How do you check a breakdown from a model? | Confirm every leaf has a known tool and a done check and that nothing repeats. |
| What words suggest a task is too vague? | Handle and manage and do and sort out. |
| How does this relate to HTN planning? | HTN planners split compound tasks with hand written methods. An LLM can propose the split itself so code must check it. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Large goals must be split into a tree of smaller tasks.
- A leaf is one action whose outcome the agent can confirm.
- Pieces too big cannot run and pieces too small waste effort.
- Limit depth and ask the user when a branch stays vague.
- Check a model's breakdown in code before running any of it.

### 9.2 What Comes Next

The leaves of a tree often depend on each other. Photos must exist before products can be uploaded. In the next lesson **Task Dependency Management** you will order subtasks by what they need.

