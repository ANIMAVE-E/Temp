# AI Agents vs Traditional Software

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ai-agents-vs-traditional-software

In the last lesson you learned what an AI agent is. Now a natural question comes up. Software has run banks and railways and shops for decades without any LLM. So what is actually new about an agent and when should you use one?

![Traditional software runs fixed rules to give the same output while an AI agent decides its own steps and uses tools to reach a goal](../images/aad-ai-agents-vs-traditional-software/overview.png)

*The core difference in one picture. Traditional software follows a path written in advance. An agent chooses its path while it works.*

This lesson puts the two side by side. You will see one real claim handled both ways and you will learn a simple test to pick the right approach for any task.

---

## 1. Understanding the Difference

Before comparing them we need a clear meaning for each side. Let us define traditional software first and then see what an agent changes.

### 1.1 What Is Traditional Software?

Traditional software is code where a developer decides every step in advance. The developer writes rules such as *when the amount is above ₹5,000 reject the claim*. The computer follows those rules exactly. Give it the same input a hundred times and it gives the same output a hundred times.

Almost every app you use works this way. A UPI payment app checks your balance and moves money. A railway site checks seat availability and books a berth. These systems are fast and cheap and very predictable.

### 1.2 What Changes With an Agent?

With an agent the developer no longer writes every step. The developer gives a goal and some tools. The LLM reads the situation and picks the next step while the task is running. Two different inputs can lead to two completely different paths.

This makes an agent good at messy situations that nobody planned in advance. It also makes the agent slower and costlier and less predictable than plain code.

> 💡 **Think of It Like This**
> 
> Think about the Metro and an auto rickshaw in a city like Delhi. The Metro runs on a fixed track with a fixed timetable. It is cheap and fast and it never surprises you. But it cannot leave the track. If your office is two kilometres from the nearest station the Metro cannot help with that part.
> 
> An auto driver works differently. You only tell him the destination. He picks the route and avoids a blocked road and finds the right gate of your building. The fare and the time can change from day to day. That flexibility comes at a price.
> 
> **Traditional software is the Metro. An agent is the auto rickshaw. Smart travellers use both and so do smart engineers.**

### 1.3 What You Will Learn in This Lesson

- The five main differences between plain code and agents
- How one expense claim is handled by fixed rules and by an agent
- Why the best real systems mix both approaches
- Which parts of a product should stay in plain code
- How to write both versions in Python and compare them

---

## 2. A Real Story: The Expense Claim

A small example makes the difference very clear. Here is a claim that every finance team in India has seen in some form.

### 2.1 The Claim

Arjun works at an IT services company in Hyderabad. Last week he flew to Mumbai to meet a client. The meeting ran late so he took the client team out for dinner. The bill came to ₹6,200. He uploads the receipt and writes a short note: *Dinner with the client team in Mumbai after a long meeting.* His manager Kavya had already approved it over email.

### 2.2 What the Old System Did

The company expense portal is traditional software. It has two rules. A claim of up to ₹5,000 with a receipt is approved. Everything else is rejected.

The portal looks at ₹6,200 and rejects the claim at once. Nobody taught it to read the note. It does not know that client dinners have a different limit. Searching for Kavya's email is also beyond it. Arjun now has to raise a ticket and wait three days for someone in finance to look at it by hand.

### 2.3 What an Agent Did

Now the company tries an expense agent. It has the same data but it can also read the note and call a few tools.

![Side by side comparison of the old rule based system rejecting claim EXP-311 and the expense agent approving it after checking policy and manager email](../images/aad-ai-agents-vs-traditional-software/expense-claim.png)

*Both systems got the same claim. The rules only saw a number. The agent read the note and checked the facts.*

> 💡 **Step by Step**
> 
> - The agent reads the note and understands that this was a client dinner and not a normal meal.
> - It looks up the client entertainment policy. The limit there is ₹8,000 but a manager must approve it.
> - Since ₹6,200 is within the limit it searches for a manager approval and finds Kavya's email.
> - It approves the claim and writes down why it did so.

### 2.4 Where the Agent Must Not Be Used

Now look at the next step. Once a claim is approved the money must go into Arjun's bank account. The amount paid must match the approved amount to the rupee. The transfer must be recorded against the right claim and cost centre so the accounts team can audit it later. There is nothing messy about this work and a wrong rupee is a real problem.

So the payment step stays as plain code. The agent decides *whether* to approve. Plain code decides *how much* to pay and makes the transfer. This split is the most important idea in this lesson.

---

## 3. Five Core Differences

The expense story showed the difference in action. Now let us name each difference clearly so you can explain it in an interview.

- **Who Writes the Steps:** In traditional software the developer writes every step before the program runs. In an agent the LLM chooses the steps while the program runs. The developer only sets the goal and the tools and the limits.
- **What Kind of Input It Handles:** Plain code needs clean and structured input such as a form with fixed fields. An agent can work with messy input such as an email or a chat message or a scanned bill. Reading free text is where LLMs shine.
- **Whether the Output Is Repeatable:** Plain code is **deterministic**. The same input always gives the same output. An agent is **probabilistic**. The same input can take a slightly different path on another run because the LLM may choose differently.
- **Cost and Speed:** A normal function runs in a few milliseconds and costs almost nothing. An agent may call an LLM five or ten times for one task. Each call takes a second or more and costs money for every token.
- **How You Test It:** You test plain code with unit tests that expect one exact answer. Testing an agent is harder. You run many sample tasks and measure how often it reaches the right result. **Agent Evaluation and Testing** covers agent testing in detail later in this course.

| Point | Traditional Software | AI Agent |
|---|---|---|
| Who decides the steps | The developer in advance | The LLM at run time |
| Input it handles well | Clean forms and fixed fields | Free text and messy data |
| Same input twice | Exactly the same output | Output may differ a little |
| Speed per task | Milliseconds | Seconds |
| Cost per task | Almost zero | Paid per LLM call |
| Testing | Unit tests with exact answers | Many sample runs and success rates |
| Handles surprises | Only cases someone coded | Can reason about new cases |

---

## 4. How Each One Runs Inside

Let us open both systems and look at the path a request takes. This makes it easy to see where the decisions are made.

### 4.1 Inside the Rule Based Portal

![The old portal path from claim form to a field check to a single rule that approves or rejects](../images/aad-ai-agents-vs-traditional-software/fixed-rules.png)

*The old portal has one fixed decision point. Every claim takes the same short path.*

Every claim goes through the same three boxes. There is no step where the system can stop and ask a question or look for more facts. That is exactly why it is fast and also why it failed Arjun.

### 4.2 Inside the Agent

The agent runs the loop you learned in the lesson **What Is an AI Agent?** It observes the claim and thinks about what it needs and calls a tool and checks the result. The number of rounds depends on the claim. A simple lunch claim may take two rounds. An unusual claim may take four or five.

### 4.3 The Same Claim in Both

| Moment | Rule Based Portal | Expense Agent |
|---|---|---|
| Reads the claim | Amount and receipt only | Amount and receipt and the note |
| Understands the purpose | No | Yes. A client dinner |
| Looks up extra facts | No | Policy and manager email |
| Decision | Rejected | Approved |
| Time taken | Under a second | A few seconds |

---

## 5. Using Both Together

In real companies the answer is almost never one or the other. The strongest systems let the agent think and let plain code do the exact work.

### 5.1 The Hybrid Pattern

![The expense agent reading the claim and calling plain code tools for policy and email and then passing a guardrail before the payment API](../images/aad-ai-agents-vs-traditional-software/hybrid.png)

*The hybrid pattern. The agent is the brain in the middle. Every tool it calls is reliable plain code.*

Look at the white boxes in this picture. The policy lookup and the email search and the payment API are all ordinary code. The agent never calculates tax and never moves money by itself. It only decides which tool to call and in what order. The red guardrail makes sure no payment goes out above the limit.

### 5.2 What to Keep in Plain Code

- **Money and tax maths.** These must be exact to the paisa.
- **Login and permissions.** Who may see or change what must never depend on a guess.
- **Data checks.** Validating a PAN number or a date format is a job for code.
- **Legal rules.** Anything a regulator could audit should follow fixed and visible logic.

### 5.3 What to Give the Agent

- **Reading free text.** Notes and emails and chat messages.
- **Choosing the next step.** Deciding which check is needed for this claim.
- **Handling exceptions.** Cases that do not fit the normal rules.
- **Writing summaries.** Explaining the decision to a human in plain words.

> **Golden Rule**
> 
> When a wrong answer costs money or breaks the law keep that part in plain code. Let the agent decide what to do and let code do it exactly.

---

## 6. Build Both Versions in Python

Let us write Arjun's claim both ways in one file. The old system is a single function with one rule. The agent uses the loop from **What Is an AI Agent?** with four tools. As before a small `decide` function stands in for the LLM so you can run it without an API key.

### 6.1 The Full Code

```python
POLICY = {
    "meals": {"limit": 5000, "manager_ok_needed": False},
    "client_entertainment": {"limit": 8000, "manager_ok_needed": True},
}

MANAGER_EMAILS = {
    "EXP-311": "Approved. The client meeting ran late so the dinner was needed.",
}

CLAIM = {
    "id": "EXP-311",
    "amount": 6200,
    "has_receipt": True,
    "note": "Dinner with the client team in Mumbai after a long meeting",
}


def old_system(claim):
    if claim["amount"] <= 5000 and claim["has_receipt"]:
        return "APPROVED"
    return "REJECTED"


def get_policy(category):
    return POLICY[category]


def find_manager_email(claim_id):
    text = MANAGER_EMAILS.get(claim_id)
    return {"found": text is not None, "text": text}


def approve_claim(claim_id):
    return {"claim_id": claim_id, "status": "APPROVED"}


def send_for_review(claim_id, reason):
    return {"claim_id": claim_id, "status": "SENT FOR REVIEW", "reason": reason}


TOOLS = {
    "get_policy": get_policy,
    "find_manager_email": find_manager_email,
    "approve_claim": approve_claim,
    "send_for_review": send_for_review,
}


def decide(claim, memory):
    if "get_policy" not in memory:
        category = "client_entertainment" if "client" in claim["note"].lower() else "meals"
        return {"tool": "get_policy", "args": {"category": category}}
    policy = memory["get_policy"]

    problem = None
    if not claim["has_receipt"]:
        problem = "No receipt attached"
    elif claim["amount"] > policy["limit"]:
        problem = f"Amount is above the {policy['limit']} limit"
    elif policy["manager_ok_needed"]:
        if "find_manager_email" not in memory:
            return {"tool": "find_manager_email", "args": {"claim_id": claim["id"]}}
        if not memory["find_manager_email"]["found"]:
            problem = "No manager approval found"

    action = "send_for_review" if problem else "approve_claim"
    if action not in memory:
        args = {"claim_id": claim["id"]}
        if problem:
            args["reason"] = problem
        return {"tool": action, "args": args}
    return {"finish": memory[action]}


def run_agent(claim, max_steps=6):
    memory = {}
    for step in range(1, max_steps + 1):
        decision = decide(claim, memory)
        if "finish" in decision:
            return decision["finish"]
        name, args = decision["tool"], decision["args"]
        memory[name] = TOOLS[name](**args)
        print(f"  Step {step}: {name} -> {memory[name]}")
    return {"status": "STOPPED", "reason": "Step limit reached"}


if __name__ == "__main__":
    print("Old system:", old_system(CLAIM))
    print("Agent run:")
    print("Agent result:", run_agent(CLAIM))
```

### 6.2 What You Will See

Save the file as `expense_agent.py` and run it with `python expense_agent.py`.

```text
Old system: REJECTED
Agent run:
  Step 1: get_policy -> {'limit': 8000, 'manager_ok_needed': True}
  Step 2: find_manager_email -> {'found': True, 'text': 'Approved. The client meeting ran late so the dinner was needed.'}
  Step 3: approve_claim -> {'claim_id': 'EXP-311', 'status': 'APPROVED'}
Agent result: {'claim_id': 'EXP-311', 'status': 'APPROVED'}
```

### 6.3 How the Code Works

1. **The old system.** `old_system` is traditional software in its purest form. One fixed rule decides everything.
2. **The tools.** `get_policy` and `find_manager_email` and `approve_claim` and `send_for_review` are plain functions. Notice that they contain no guessing at all.
3. **The brain.** `decide` reads the note and picks a category. A real LLM would understand a note like *took the customer out after the demo* even without the word client. Our keyword check is a simple stand in for that skill.
4. **The safe ending.** When something is missing the agent does not reject the claim. It sends it to a human with a clear reason. This is a good habit for every agent.
5. **The loop.** `run_agent` runs until `decide` returns a finish or the step limit is reached.

### 6.4 Try These Changes Yourself

1. Empty the `MANAGER_EMAILS` dictionary and run again. The agent should send the claim for review with the reason *No manager approval found*.
2. Change the amount to 9000. The agent should send it for review because it is above the ₹8,000 limit.
3. Change the note to *Team lunch after the sprint review* and the amount to 4000. Both systems should now approve it.

---

## 7. Where Each One Wins in Real Life

Here is a quick guide you can use at work. For each task ask whether the input is messy and whether the steps change from task to task.

### 7.1 A Simple Decision Table

| Task | Best Choice | Why |
|---|---|---|
| Moving money in a UPI payment | Traditional software | Exact and fast and fully audited |
| Calculating salary and TDS | Traditional software | Pure maths with fixed rules |
| Booking a train berth | Traditional software | Clear inputs and a fixed process |
| Replying to a customer complaint email | Agent | Free text and every case is different |
| Fixing a bug from a GitHub issue | Agent | Needs reading and searching and testing |
| Approving unusual expense claims | Agent with plain code tools | Messy notes but exact money rules |

### 7.2 The Two Question Test

Ask two questions about any task. Is the input messy free text? Do the steps change from one case to the next? Answer no to both and plain code is the right choice. Answer yes to both and an agent is a good fit. When the answers are mixed use the hybrid pattern from section 5.

---

## 8. Common Mistakes

Teams that are new to agents often swing too far in one direction. Here are the mistakes to avoid.

### 8.1 Mistakes Teams Make

- Replacing a working rule based system with an agent just because agents are popular.
- Letting the agent do tax or interest calculations inside its own reasoning instead of calling exact code.
- Expecting the agent to give the same answer every time and writing tests that assume it.
- Forgetting the cost. A task that runs a million times a day can become very expensive with five LLM calls each.
- Writing hundreds of if conditions to handle free text when one agent step could read it properly.

> **Golden Rule**
> 
> Use an agent for judgement and plain code for calculation. Mixing up these two jobs is the root of most agent failures in production.

---

## 9. Interview Questions

These questions test whether you truly understand the trade off. Practise saying each answer aloud in under thirty seconds.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How is an AI agent different from traditional software? | Traditional software follows steps written in advance. An agent lets the LLM choose its steps while it runs. |
| What does deterministic mean? | Every run with the same input produces an identical result. Plain code is deterministic and an agent is not. |
| When would you avoid an agent? | When the input is clean and the steps are fixed. Plain code is cheaper and faster and easier to test there. |
| What is the hybrid pattern? | The agent decides what to do and calls plain code tools that do exact work such as payments. |
| Why is testing an agent harder? | Its path can change between runs so you measure success rates over many tasks instead of one exact answer. |

---

## 10. Quick Revision

Here are the key ideas of this lesson in one short list. Go through it once more before the next lesson.

### 10.1 Points to Remember

- Traditional software follows rules that a developer wrote in advance.
- An agent lets the LLM pick its steps while the task runs.
- Plain code is fast and cheap and repeatable. Agents are flexible but slower and costlier.
- Agents handle messy free text well. Plain code needs clean inputs.
- The best systems are hybrid. The agent decides and plain code tools do exact work.
- Keep money and permissions and legal rules in plain code.

### 10.2 What Comes Next

Many people call every chat window an agent. In the next lesson **AI Agents vs AI Chatbots** you will learn exactly where a chatbot ends and an agent begins.

