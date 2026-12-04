# Tool Descriptions and Selection

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-descriptions-and-selection

When an agent has several tools the model must pick one for each step. It makes that choice almost entirely from the tool names and descriptions. A vague description or two tools that sound alike lead to wrong picks. A wrong pick looks like a model mistake but the real cause is how the tools were described.

![A good tool description covers four things. What it does. When to use it. When to avoid it which is shown in red. And what it returns](../images/aad-tool-descriptions-and-selection/overview.png)

*Four parts in every description. The part about what a tool is not for prevents most wrong picks.*

In this lesson you will learn how the model chooses between tools and how to write names and descriptions that make the right choice obvious.

---

## 1. Understanding Tool Selection

The model never sees your code. It only sees what you wrote about each tool.

### 1.1 How the Model Chooses

For each step the model compares the request with the name and description of every tool. It also reads the parameter descriptions inside each schema and any guidance in the system prompt. It picks the tool that seems to fit best. If two tools seem to fit equally well it may pick either. If none fits clearly it may pick a poor match or skip tools completely.

### 1.2 Why Overlap Hurts

Two tools called search_products and find_items look like the same job. The model has no way to know that one reads the current catalogue and the other reads an old one. Overlap turns every request into a coin toss.

> 💡 **Think of It Like This**
> 
> Think of a busy government office in Mysuru. One counter says Enquiry. The next says Information. A third says Help Desk. People join whichever queue is shortest and are often sent to another counter after waiting.
> 
> Now picture clear boards. Counter 1 is for new ration card applications only. For address changes go to counter 3. Counter 2 is for collecting printed cards. People walk to the right counter the first time.
> 
> **The counter boards are tool descriptions. Enquiry and Information and Help Desk are overlapping tools. Clear boards with what each counter is not for are good descriptions.**

---

## 2. A Real Story: The Saree That Was in Stock

Retail agents often grow tools over time. Old tools stay behind and confuse the model.

### 2.1 The Setup

Chaitra builds an agent for a silk saree shop in Mysuru with three branches. Over a year the team added four tools. search_products and find_items and lookup_stock and get_saree. Each had a one line description such as Search products.

### 2.2 What Went Wrong

A customer named Lakshmi asked for a red Mysore silk saree under ₹15,000 for a wedding. The model often picked find_items which still searched last year's catalogue. It replied that nothing matched. The shop had six such sarees in stock that day.

### 2.3 Clear Tools

Chaitra merged the three search style tools into one called search_sarees. She renamed lookup_stock to check_stock and added reserve_saree. Every description now says what the tool does and when to use it and when not to and what it returns.

![Comparison of four vague tools with one line descriptions where two seemed to do the same job against three clear tools that each say what they do and when to use them and what they return](../images/aad-tool-descriptions-and-selection/descriptions-compare.png)

*The functions barely changed. The names and descriptions made the right choice obvious.*

This is how the old tools map to the new ones.

![Three old search style tools merge into search_sarees. lookup_stock becomes check_stock. A new reserve_saree tool is added for holds](../images/aad-tool-descriptions-and-selection/merge.png)

*Three overlapping tools became one. Each remaining tool has a single clear job.*

> 💡 **Step by Step**
> 
> - Lakshmi asks for a red Mysore silk saree under ₹15,000.
> - The model reads three descriptions. Only search_sarees says use this when a customer describes the saree they want.
> - It calls `search_sarees` and gets five sarees with SKU and price.
> - Lakshmi likes one and asks if the Sayyaji Rao Road branch has it.
> - The description of check_stock says use this after search_sarees when you already have a SKU. The model calls it.
> - She confirms and the model calls `reserve_saree` to hold it for 24 hours.

---

## 3. Writing Good Descriptions

A description is a short instruction for the model. Write it as carefully as a prompt.

- **What it does:** One plain sentence such as search the current saree catalogue by colour and fabric and price.
- **When to use it:** The situation that calls for this tool such as when a customer describes the saree they want.
- **When not to use it:** Point to the right tool for nearby jobs such as do not use it to check branch stock.
- **What it returns:** The shape of the result such as up to 5 sarees with SKU and price.

> **Golden Rule**
> 
> Always say when not to use a tool. Pointing to the right tool for a nearby job removes most wrong choices.

---

## 4. Naming and Organising Tools

Names matter as much as descriptions. The model reads them first.

| Habit | Weak Example | Strong Example |
|---|---|---|
| Verb then object | products | search_sarees |
| One job per tool | find_items and search_products | search_sarees only |
| Specific verbs | get_saree | reserve_saree |
| Order hints | lookup_stock | check_stock used after search_sarees |

Keep the tool list as short as the job allows. Remove tools that are no longer used. Every extra tool is one more thing the model can pick by mistake and its description also takes up tokens in every call. When an agent truly needs dozens of tools load only the ones that fit the current request. The lesson **Dynamic Tool Selection** later in this module shows how.

### 4.1 Test the Choices Like Code

You cannot tell whether a description works by reading it. Collect 20 to 30 real customer messages and write down the tool each one should trigger. Run them through the agent after every change to a tool name or description and count how many picks were right. Chaitra's set includes tricky ones such as a message that names a SKU and a colour together. If a change raises the score keep it. If it lowers the score roll it back.

| Customer Message | Expected Tool |
|---|---|
| Red Mysore silk under ₹15,000 for a wedding | search_sarees |
| Is SKU MS-4471 at the Sayyaji Rao Road branch? | check_stock |
| Please hold MS-4471 at Sayyaji Rao Road till tomorrow | reserve_saree |
| Do you have more green ones like MS-4471? | search_sarees |

---

## 5. Build a Description Linter in Python

Here is a small linter Chaitra runs whenever a tool is added. It checks each description for the four parts and flags pairs of tools whose names describe the same job.

### 5.1 The Full Code

```python
import re

OLD_TOOLS = {
    "search_products": "Search products.",
    "find_items": "Find items in the catalogue.",
    "lookup_stock": "Look up stock.",
    "get_saree": "Gets a saree.",
}

NEW_TOOLS = {
    "search_sarees": ("Search the current saree catalogue by colour and fabric and price range. "
                      "Use this when a customer describes the saree they want. "
                      "Do not use it to check branch stock. Returns up to 5 sarees with SKU and price."),
    "check_stock": ("Check how many pieces of one saree are in stock at each branch. "
                    "Use this after search_sarees when you already have a SKU. "
                    "Do not use it to search by colour or price. Returns a count for each branch."),
    "reserve_saree": ("Hold one saree for a customer at one branch for 24 hours. "
                      "Use this only after the customer confirms the SKU and the branch. "
                      "Not for payments. Returns a hold ID and the time it ends."),
}

VERBS = {"search": "search", "find": "search", "lookup": "search", "look": "search",
         "get": "fetch", "check": "check", "reserve": "reserve"}
NOUNS = {"products": "item", "items": "item", "saree": "item", "sarees": "item", "stock": "stock"}


def job_of(name):
    verb, _, noun = name.partition("_")
    return VERBS.get(verb, verb), NOUNS.get(noun, noun)


def lint(tools):
    problems = []
    for name, text in tools.items():
        low = text.lower()
        if len(text.split()) < 12:
            problems.append(f"{name}: too short to explain anything")
        if not re.search(r"use this (when|after|only)", low):
            problems.append(f"{name}: does not say when to use it")
        if "do not use" not in low and "not for" not in low:
            problems.append(f"{name}: does not say when not to use it")
        if "returns" not in low:
            problems.append(f"{name}: does not say what it returns")
    names = list(tools)
    for i, first in enumerate(names):
        for second in names[i + 1:]:
            if job_of(first) == job_of(second):
                problems.append(f"{first} and {second}: both seem to {' '.join(job_of(first))}")
    return problems


if __name__ == "__main__":
    for label, tools in [("Old tool set", OLD_TOOLS), ("New tool set", NEW_TOOLS)]:
        problems = lint(tools)
        print(f"{label}: {len(tools)} tools and {len(problems)} problems")
        for problem in problems:
            print(f"  {problem}")
        print()
```

### 5.2 What You Will See

Save the file as `tool_lint.py` and run `python tool_lint.py`.

```text
Old tool set: 4 tools and 17 problems
  search_products: too short to explain anything
  search_products: does not say when to use it
  search_products: does not say when not to use it
  search_products: does not say what it returns
  find_items: too short to explain anything
  find_items: does not say when to use it
  find_items: does not say when not to use it
  find_items: does not say what it returns
  lookup_stock: too short to explain anything
  lookup_stock: does not say when to use it
  lookup_stock: does not say when not to use it
  lookup_stock: does not say what it returns
  get_saree: too short to explain anything
  get_saree: does not say when to use it
  get_saree: does not say when not to use it
  get_saree: does not say what it returns
  search_products and find_items: both seem to search item

New tool set: 3 tools and 0 problems
```

### 5.3 How the Code Works

1. **OLD_TOOLS and NEW_TOOLS.** The two tool sets with their descriptions.
2. **lint.** Checks length and looks for the use line and the avoid line and the returns line.
3. **job_of.** Splits a name at the first underscore into a verb and an object and maps words like find and lookup to search. A name with no underscore simply gets an empty object instead of crashing.
4. **The overlap check.** Two tools with the same verb and object are flagged as doing the same job.
5. **The result.** The old set has 17 problems. The new set has none.

### 5.4 Try These Changes Yourself

1. Add a tool called find_sarees to the new set and see the overlap flagged.
2. Remove the not for payments line from reserve_saree and run the linter again.
3. Add a rule that every description must name at least one input.
4. Add a tool named `refund` with no underscore and check that the linter still runs and reports its missing parts.

---

## 6. Common Mistakes

These mistakes make a good model look careless.

### 6.1 Mistakes Teams Make

- Writing one line descriptions such as Search products.
- Keeping old tools around after a new one replaces them.
- Giving two tools names that describe the same job.
- Never saying when a tool should not be used.
- Blaming the model for wrong picks without reading the descriptions it was given.

> **Golden Rule**
> 
> When the model picks the wrong tool read the descriptions before changing the prompt. Most wrong picks come from unclear or overlapping tools.

---

## 7. Interview Questions

Tool selection questions test whether you understand what the model actually sees.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does a model choose a tool? | It compares the request with every tool name and description and picks the best fit. |
| What should a tool description contain? | What it does and when to use it and what it is not for and what it returns. |
| Why are overlapping tools a problem? | The model cannot tell them apart so its choice becomes a guess. |
| How should tools be named? | Verb then object with one clear job per tool. |
| What should you check first when the wrong tool is picked? | The names and descriptions the model was given. |
| How do you know a description change helped? | Run a fixed set of sample requests with expected tools before and after and compare how many picks were right. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- The model picks tools from their names and descriptions.
- Every description says what and when and when not and returns.
- Merge tools that do the same job.
- Name tools as a verb and an object.
- Remove tools nobody uses any more.
- Lint descriptions whenever a tool is added.

### 8.2 What Comes Next

Even with the right tool the model can still send wrong inputs. In the next lesson **Tool Input Validation** you will check every input before the tool runs.

