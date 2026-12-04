# What Is an AI Agent?

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-what-is-an-ai-agent

Welcome to the first lesson of AI Agent Development. Everything in this course grows out of one idea and this lesson explains that idea from the ground up. Take your time with it. Once this lesson is clear the rest of the course becomes much easier.

![An AI agent takes a goal and then thinks with an LLM and acts with tools and remembers every step and repeats until the task is finished](../images/aad-what-is-an-ai-agent/overview.png)

*The whole lesson in one picture. A goal goes in. The agent thinks and acts and remembers and repeats. A finished task comes out.*

A note on colours before we start. In every diagram of this course **blue** boxes show the agent at work. **White** boxes show inputs and results. **Red** boxes show checks and limits.

---

## 1. Understanding AI Agents

Let us start with the basic picture. This section explains what an agent is and why we need one and what you will take away from this lesson.

### 1.1 What Is an AI Agent?

An AI agent is a program that is given a goal and then works out the steps to reach it on its own.

Inside the agent sits a large language model or LLM. The LLM is the brain. It reads the goal and decides what should happen next. Around the brain sit tools. A tool is a normal function or API that can read data or change something in the real world. The agent calls a tool and reads the result and then decides the next step. It keeps going like this until the goal is met.

**In short: an AI agent is an LLM that runs in a loop and uses tools to finish a task.**

> 💡 **Think of It Like This**
> 
> Suppose you ask a friend in Pune to book you a train ticket to Delhi for Friday. You do not tell them which buttons to press. They open the railway booking app and check which trains have seats. The first train is full so they look at the next one. They compare the fares and book the best option. If the payment fails they try once more. They call you back only when the ticket is booked or when there is truly no seat left.
> 
> Your friend is the agent. Their judgement is the LLM. The booking app is a tool. Checking seats and trying again after a failed payment is the loop. The phone call at the end is the final answer.
> 
> **You gave a goal and not a list of steps. Working out the steps was their job. That is exactly what an AI agent does.**

### 1.2 Why Do We Need Agents?

Normal software follows steps that a developer wrote in advance. That works well when every case is known. Real work is messy though. A customer message can be about a late order or a wrong item or a payment that was taken twice. Writing a rule for every possible case is not practical.

LLMs changed the picture. A model can read a messy request and understand what the person wants. But a model on its own can only write text. It cannot open your order or send an email. An agent connects the model to tools so that it can act. The model does the thinking and the tools do the work.

Agents as an idea are quite old. The well known AI textbook by Stuart Russell and Peter Norvig describes an agent as anything that senses its surroundings and acts on them. What is new is that LLMs made the thinking part good enough for real products.

### 1.3 What You Will Learn in This Lesson

- What an AI agent is and how to explain it in one line
- The parts every agent is made of
- The loop that every agent runs and when that loop stops
- How an agent differs from a chatbot and from normal software
- How to write a small working agent in plain Python
- Where real companies use agents today

---

## 2. A Real Story: The Late Food Order

Definitions make more sense with a real example. So let us follow one hungry customer and see how a chatbot and an agent each handle his problem.

### 2.1 The Problem

It is 9 PM in Bengaluru. Rohan ordered dinner on a food delivery app 70 minutes ago. The app had promised delivery in 30 minutes. He is hungry and annoyed. He opens the support chat and types one line: *My order OD1042 is very late. What is going on?*

To help Rohan properly the support system needs four things done. First it must find his order. Next it must see how late the order is. After that it must read the company rule for late orders. Finally it must decide whether he gets a coupon and reply to him clearly.

### 2.2 What a Plain Chatbot Does

A plain chatbot sends Rohan's message to an LLM and shows whatever comes back. The reply sounds polite: *We are very sorry for the delay. Your order will reach you soon.*

The chatbot never looked at the order. It does not know if the food is on the road or still sitting at the restaurant. It has no way to give a coupon. Rohan gets kind words and zero help.

### 2.3 What an Agent Does

Now give the same LLM three tools. The first reads an order. The second reads the late delivery rule. The third creates a coupon. Here is what happens when Rohan sends the same message.

![The agent run for order OD1042 with three tool calls and a final reply to Rohan](../images/aad-what-is-an-ai-agent/agent-run.png)

*A real agent run. Each round shows what the agent thought and which tool it called and what came back.*

> 💡 **Step by Step**
> 
> - The agent reads the goal: help Rohan with order OD1042.
> - It calls `get_order_status` and learns that the order is out for delivery and running 40 minutes late. The bill was ₹450.
> - Now it is unsure whether 40 minutes counts as late enough for a coupon. So it calls `get_refund_policy` and learns that any order 30 minutes late or more gets a 20 percent coupon.
> - Then it does the maths. 40 is more than 30 so Rohan qualifies. 20 percent of ₹450 is ₹90.
> - Next it calls `issue_coupon` and gets back the code SORRY90.
> - Finally it replies to Rohan with the order status and the coupon code.

Same message and same LLM. The only change is that the agent could look things up and take action. That one change is what this whole course is about.

---

## 3. The Building Blocks

Every agent is made from a small set of parts. Learn these words and parts once and every later lesson will feel familiar.

### 3.1 Key Words You Must Know

| Word | Simple Meaning | In Rohan's Story |
|---|---|---|
| Goal | The result the agent must reach | Sort out Rohan's late order |
| LLM | The language model that reads and decides | The brain that picks each step |
| Tool | A function or API the agent can call | get_order_status |
| Observation | What comes back after a tool runs | Order is 40 minutes late |
| Action | One step the agent takes | Calling issue_coupon |
| Memory | What the agent has seen so far | The order details it already fetched |
| Loop | Decide then act then check and repeat | Three tool calls before the reply |
| Stop condition | The rule that ends the loop | Reply sent or step limit reached |

### 3.2 The Four Parts of an Agent

Open up any agent and you will find the same four parts.

1. **The model.** This is the LLM that understands the goal and chooses the next step. It is the only part that thinks.
2. **The instructions.** This is the system prompt. It tells the agent its role and its rules and the actions it must never take.
3. **The tools.** These are functions and APIs that let the agent read data or change things. Without tools an agent can only talk.
4. **The memory.** This is the record of what has happened so far. It stops the agent from asking for the same data twice.

These four parts are held together by plain code called the **runtime**. The runtime sends the prompt to the LLM and runs the tool that the LLM picks. It stores the result and goes round again. It also enforces limits such as the maximum number of steps. You will build a runtime yourself in **Building AI Agents from Scratch**.

> **Golden Rule**
> 
> Never let an agent take a risky action without a check. These checks are called **guardrails**. They stop mistakes such as refunding ₹50,000 by accident. Guardrails are shown in red in the diagrams of this course.

### 3.3 A Quick Four Question Test

How do you tell if a product is really an agent or just a chatbot with a fancy name? Ask four questions.

1. Does it work toward a goal instead of answering one message and stopping?
2. Does the LLM choose the next step instead of following a fixed script?
3. Can it take actions through tools?
4. Does it look at the results and keep going until the job is done?

If the answer to all four is yes then you are looking at an agent. If even one answer is no then it is something simpler. Simpler is not bad. It is often the better choice as you will see later in this module.

---

## 4. How an Agent Thinks and Acts

Now we look at how an agent actually runs. You will see its loop in a picture and then follow Rohan's request through it round by round.

### 4.1 The Agent Loop

Every agent runs the same basic loop. The smallest demo agent and the largest coding agent both follow it. Learn it well because every later module adds something to this loop.

![The agent loop of observe then think then act then check with a path back to observe when the goal is not met](../images/aad-what-is-an-ai-agent/agent-loop.png)

*The loop at the heart of every agent. It keeps going round until the check says the goal is met.*

- **Observe:** read the goal and everything in memory.
- **Think:** the LLM decides the single best next step.
- **Act:** run that step. Usually this means calling a tool.
- **Check:** look at the result. When the goal is met give the final answer. When it is not met go back to Observe with the new result added to memory.

### 4.2 One Full Run Step by Step

Here is Rohan's request moving through the loop. Read each row from left to right.

| Round | Agent Thinks | Action | What Comes Back |
|---|---|---|---|
| 1 | I need the order details first | get_order_status for OD1042 | Out for delivery and 40 minutes late |
| 2 | Is 40 minutes late enough for a coupon? | get_refund_policy | Coupon after 30 minutes at 20 percent |
| 3 | 40 is more than 30 so a ₹90 coupon is due | issue_coupon for ₹90 | Coupon SORRY90 created |
| 4 | I have everything I need | Send the final reply | Task finished |

Notice that nobody told the agent to check the policy before giving a coupon. It chose that step itself because it was unsure in round 2. This ability to pick the next step is what makes it an agent.

### 4.3 When Does the Loop Stop?

An agent must know when to stop. Without a clear stop rule it can keep calling tools again and again and burn money on every LLM call. A good agent stops in any of these cases.

- The goal is met and it has a final answer.
- The step count has reached the limit you set such as 10.
- A time limit or a cost limit has been crossed.
- A risky action needs a human to approve it first.
- Retrying a failing tool will not help any more.

> **Golden Rule**
> 
> Always set a step limit. A missing limit is the most common reason a beginner's agent runs up a large API bill overnight.

---

## 5. Agent vs Chatbot vs Normal Software

People often mix up agents with chatbots and with normal software. This section puts the three side by side so the difference is clear.

### 5.1 Side by Side

| Point | Normal Software | Chatbot | AI Agent |
|---|---|---|---|
| Who decides the steps | The developer in advance | There are no steps. It gives one reply | The LLM while the task is running |
| Can it take actions | Yes but only the coded ones | No | Yes through tools |
| New situations | Breaks unless someone coded for it | Can talk about them | Can think about them and act |
| LLM calls per task | Zero | One per message | Many |
| How predictable | Very predictable | Mostly predictable | Less predictable so it needs limits |
| Example | A train booking form | A help bot that answers FAQs | A support agent that issues coupons |

### 5.2 The Difference in One Picture

![A chatbot path that goes from message to one LLM reply and an agent path that loops between the LLM and tools before finishing](../images/aad-what-is-an-ai-agent/chatbot-vs-agent.png)

*A chatbot makes one LLM call and stops. An agent keeps calling the LLM and tools until the task is done.*

The top path is a chatbot. It is a straight line with one LLM call. The bottom path is an agent. It has a loop in the middle and that loop is where the real work happens.

### 5.3 Agent or Workflow?

Anthropic makes a useful split in its guide called *Building Effective Agents*. In a **workflow** the LLM and the tools follow a path that a developer fixed in advance. In an **agent** the LLM chooses its own steps and its own tools.

Both are useful. A workflow is cheaper and easier to test. An agent is more flexible when the steps cannot be known ahead of time. **AI Agents vs Agentic Workflows** compares the two in detail.

---

## 6. Inside a Real Agent System

So far we have looked at an agent on its own. Here you will see where it sits inside a real product and how a single request moves through it.

### 6.1 The Big Picture

![A user request going through the backend API to the agent runtime which talks to the LLM and memory and passes a guardrail check before calling tools](../images/aad-what-is-an-ai-agent/architecture.png)

*How an agent sits inside a real product. The runtime is ordinary backend code that talks to the LLM and the tools.*

### 6.2 How One Request Flows

1. The user sends a request to your backend API.
2. The runtime builds a prompt from the instructions and the goal and the memory so far.
3. It sends that prompt to the LLM. The LLM replies with either a tool call or a final answer.
4. For a tool call the runtime first runs the guardrail check. When the action is allowed it runs the tool.
5. The tool result is saved to memory and the runtime goes back to step 2.
6. When the LLM gives a final answer the runtime sends it to the user and writes the logs.

### 6.3 It Is Still Backend Code

An agent is not a magic box that lives outside your system. It is normal code that runs inside your API server or a background worker. It calls the LLM provider over HTTPS. Its tools are services you already have such as the orders database or the payments API.

This is good news. Everything you know about backend engineering still applies. Timeouts and retries and logging and access control all matter here. **Agent Backend Engineering** covers agent backends in depth.

---

## 7. Build Your First Agent in Python

Let us build Rohan's support agent in plain Python. You do not need a framework or an API key. A small `decide` function plays the role of the LLM so the code runs on any laptop. In **Building AI Agents from Scratch** you will swap it for a real model and the rest of the code will stay the same.

### 7.1 The Full Code

```python
ORDERS = {
    "OD1042": {"status": "out for delivery", "minutes_late": 40, "amount": 450},
}

REFUND_POLICY = {"late_minutes_for_coupon": 30, "coupon_percent": 20}


def get_order_status(order_id):
    order = ORDERS.get(order_id)
    if order is None:
        return {"error": f"Order {order_id} not found"}
    return {"order_id": order_id, **order}


def get_refund_policy():
    return dict(REFUND_POLICY)


def issue_coupon(order_id, amount):
    return {"order_id": order_id, "code": f"SORRY{amount}", "amount": amount}


TOOLS = {
    "get_order_status": get_order_status,
    "get_refund_policy": get_refund_policy,
    "issue_coupon": issue_coupon,
}


def decide(goal, memory):
    order = memory.get("get_order_status")
    if order is None:
        return {"tool": "get_order_status", "args": {"order_id": goal["order_id"]}}
    if "error" in order:
        return {"finish": "I could not find that order. Please check the order ID."}

    policy = memory.get("get_refund_policy")
    if policy is None:
        return {"tool": "get_refund_policy", "args": {}}

    late = order["minutes_late"]
    coupon = memory.get("issue_coupon")
    if late >= policy["late_minutes_for_coupon"] and coupon is None:
        amount = order["amount"] * policy["coupon_percent"] // 100
        return {"tool": "issue_coupon", "args": {"order_id": order["order_id"], "amount": amount}}

    reply = f"Your order is {order['status']} and is running {late} minutes late."
    if coupon:
        reply += f" We have added coupon {coupon['code']} worth ₹{coupon['amount']} to your account."
    return {"finish": reply}


def run_agent(goal, max_steps=5):
    memory = {}
    for step in range(1, max_steps + 1):
        decision = decide(goal, memory)
        if "finish" in decision:
            print(f"Step {step}: finish")
            return decision["finish"]
        name, args = decision["tool"], decision["args"]
        result = TOOLS[name](**args)
        memory[name] = result
        print(f"Step {step}: {name}({args}) -> {result}")
    return "Stopped: the step limit was reached before the goal was met."


if __name__ == "__main__":
    goal = {"task": "Help the customer with a late order", "order_id": "OD1042"}
    answer = run_agent(goal)
    print("Final answer:", answer)
```

### 7.2 What You Will See

Save the file as `order_agent.py` and run `python order_agent.py`. You will see this output.

```text
Step 1: get_order_status({'order_id': 'OD1042'}) -> {'order_id': 'OD1042', 'status': 'out for delivery', 'minutes_late': 40, 'amount': 450}
Step 2: get_refund_policy({}) -> {'late_minutes_for_coupon': 30, 'coupon_percent': 20}
Step 3: issue_coupon({'order_id': 'OD1042', 'amount': 90}) -> {'order_id': 'OD1042', 'code': 'SORRY90', 'amount': 90}
Step 4: finish
Final answer: Your order is out for delivery and is running 40 minutes late. We have added coupon SORRY90 worth ₹90 to your account.
```

### 7.3 How the Code Works

1. **The fake data.** `ORDERS` and `REFUND_POLICY` stand in for a real database. Rohan's order is late by 40 minutes and the bill is ₹450.
2. **The tools.** Three plain functions. Each one does one job and returns a dictionary. Small structured results like these are easy for an LLM to read.
3. **The tool registry.** `TOOLS` maps each tool name to its function. The runtime uses it to call a tool by name.
4. **The brain.** `decide` looks at the goal and the memory and returns either a tool to call or a final answer. In a real agent the LLM makes this choice.
5. **The loop.** `run_agent` asks for the next step and runs the tool and saves the result in memory. Then it goes round again.
6. **The stop rule.** `max_steps` ends the loop even when the goal is not met. This protects you from an agent that never stops.

### 7.4 Try These Changes Yourself

1. Change `minutes_late` to 20 and run it again. The agent should skip the coupon because 20 is less than 30.
2. Run it with the order ID OD9999. The agent should stop after one tool call and say that the order was not found.
3. Set `max_steps` to 2. The agent should stop early and print the step limit message.

---

## 8. Where Agents Are Used Today

Agents are already inside real products. Here are a few well known ones and what makes each of them an agent.

- **GitHub Copilot Coding Agent:** You assign a GitHub issue to Copilot. It reads the code and makes the change in its own cloud environment and runs the tests. Then it opens a draft pull request for a developer to review. The goal is the issue. The tools are the code editor and the terminal and Git.
- **Claude Code:** Claude Code is a coding agent from Anthropic that runs in your terminal. You describe a task in plain English. It searches the codebase and edits files and runs commands. It asks for your permission before risky steps.
- **ChatGPT Agent:** OpenAI launched ChatGPT agent in July 2025. It works on its own virtual computer with a browser and a terminal. You can ask it to research a topic or fill a form or build a small slide deck. It asks before doing anything with real consequences such as making a purchase.
- **Salesforce Agentforce:** Salesforce launched Agentforce in 2024. Companies use it to build agents that answer customers and update records and hand over to a human when needed. The tools are the company's own Salesforce data and actions.
- **Klarna Customer Support:** In 2024 the payments company Klarna said its AI assistant handled two thirds of its customer service chats in its first month. In 2025 Klarna also said it would make sure customers can always reach a human. That shows a healthy pattern. Agents take the routine work and people handle the rest.

---

## 9. Limits and Common Mistakes

Agents are useful but they are not magic. This section is honest about what they do well and where they fall short and which mistakes to avoid.

### 9.1 What Agents Do Well

- **Messy requests.** They understand plain language and work out the right steps.
- **Tasks with many steps.** They can chain several tool calls without a human in between.
- **Changing situations.** They adjust the plan when a tool returns something unexpected.
- **Saving time.** They handle routine work so people can focus on hard cases.

### 9.2 Where Agents Struggle

- **Cost.** One task can need ten or twenty LLM calls instead of one.
- **Speed.** Each round adds a few seconds so long tasks feel slow.
- **Errors add up.** Suppose each step is right 95 percent of the time. Over 10 steps the chance that every step is right falls to about 60 percent.
- **Hard to test.** The same input can take a different path on another run.
- **Security.** A webpage or document can hide instructions that trick the agent. **AI Agent Security** covers this risk in detail.

### 9.3 Mistakes Beginners Make

- Building an agent when one LLM call or a simple workflow would do the job.
- Forgetting the step limit.
- Writing vague tool descriptions so the LLM picks the wrong tool.
- Giving the agent more access than it needs such as delete rights on the production database.
- Not logging each step. When something goes wrong there is nothing to debug.

> **Golden Rule**
> 
> Start with the simplest thing that works. Add agent behaviour only when the task truly needs the model to choose its own steps.

---

## 10. Interview Questions

These questions come up often in AI engineering interviews. Read each answer and then try to explain it in your own words.

### 10.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an AI agent? | A program that uses an LLM in a loop with tools to reach a goal on its own. |
| How is an agent different from a chatbot? | A chatbot gives one reply. An agent plans and takes actions through tools and checks results until the task is done. |
| What are the main parts of an agent? | The model and the instructions and the tools and the memory. A runtime ties them together. |
| Why does an agent need a stop condition? | Without one it can loop forever and waste money. Common limits are steps and time and cost. |
| When should you not use an agent? | When the steps are known in advance. A fixed workflow is cheaper and more predictable. |
| What is an observation? | The result that comes back after a tool runs. The agent uses it to decide the next step. |

---

## 11. Quick Revision

Here is the whole lesson on one page. Read it once before you move on and again before an interview.

### 11.1 Points to Remember

- An AI agent gets a goal and works out the steps by itself.
- The LLM is the brain and tools are the hands.
- Every agent runs the same loop: observe then think then act then check.
- Memory keeps track of what has already happened.
- Always set a step limit and add guardrails for risky actions.
- Use an agent only when the task really needs one.

### 11.2 What Comes Next

You now know what an agent is. In the next lesson **AI Agents vs Traditional Software** you will see in detail how building an agent is different from writing normal code.

