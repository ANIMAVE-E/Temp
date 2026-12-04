# AI Agents vs AI Chatbots

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ai-agents-vs-ai-chatbots

Open almost any bank or shopping website today and a chat window pops up in the corner. Many companies now call that window an AI agent. Most of the time it is not. It is a chatbot. Knowing the difference saves you from building the wrong thing and helps you answer one of the most common interview questions in this field.

![A scale from a FAQ bot to an LLM chatbot to a RAG chatbot to a chatbot with one tool and finally to an AI agent that plans and acts](../images/aad-ai-agents-vs-ai-chatbots/overview.png)

*Chat tools sit on a scale. Only the last step on the right is a true agent.*

This lesson walks along that scale from left to right. At each step you will see what the system can do and what it still cannot handle.

---

## 1. Understanding Chatbots and Agents

Both chatbots and agents can sit behind a chat window and both can use an LLM. The difference is not in how they look. It is in what they are able to finish.

### 1.1 What Is a Chatbot?

A chatbot is a program that holds a conversation. You send a message and it sends a reply. Its job ends when the reply is written. Whatever has to happen after that is done by you.

### 1.2 Three Kinds of Chatbots

| Kind | How It Replies | Example |
|---|---|---|
| FAQ bot | Matches keywords to fixed answers that someone wrote | A bot that shows the branch timings when you type timings |
| LLM chatbot | An LLM writes a fresh answer from its training | A general chat app answering a question about history |
| RAG chatbot | Searches your company documents and then the LLM answers from them | A bot that answers from the bank's current loan policy PDF |

Each kind is smarter than the one before it. Yet all three share one limit. They only **talk**. None of them changes anything in the real world.

### 1.3 What Turns a Chatbot Into an Agent

A chatbot becomes an agent when it can take actions through tools and decide a sequence of steps toward a goal. Block a card. Raise a refund. Book a slot. Check the result and carry on. The conversation becomes a means to finish a task and not the task itself.

> 💡 **Think of It Like This**
> 
> Picture the enquiry counter at Chennai Egmore station, where most trains to Madurai start. You ask when the next train to Madurai leaves and the clerk tells you the time and the platform. The clerk is helpful and correct. But you still have to walk to another counter and stand in line and buy the ticket yourself.
> 
> Now picture a good travel agent. You say that you need to reach Madurai by tomorrow morning. The agent checks trains and finds the sleeper class full and books a seat on a bus instead. You get a ticket in your hand.
> 
> **The enquiry counter is a chatbot. It answers. The travel agent is an agent. It gets the job done.**

---

## 2. A Real Story: The Lost Debit Card

Few moments are as stressful as losing a bank card late at night. This story shows clearly how far a chatbot can help in that moment and how far an agent can go.

### 2.1 The Problem

It is 11:40 PM in Chennai. Lakshmi gets out of an auto near her house and realises that her debit card is gone. It probably slipped out of her bag on the seat. Anyone who finds it could try to use it. She opens her bank app and types into the chat window: *I lost my debit card in an auto. Please help.*

### 2.2 What the Chatbot Did

The bank's chatbot recognises the word *lost* and replies at once: *Please call our helpline to block your card.* The answer is correct. It is also not much help. Lakshmi now has to find the number and call it and wait on hold and answer the same questions again on the phone. The chatbot did its job but the task is still not done.

### 2.3 What the Agent Did

A month later the bank replaces the chatbot with a card agent. Here is the same situation with the agent.

![Chat between Lakshmi and the bank card agent showing OTP verification and a confirmation question before the card is blocked and a new one is ordered](../images/aad-ai-agents-vs-ai-chatbots/card-chat.png)

*The agent verified Lakshmi and asked before blocking the card. Then it blocked the card and ordered a new one in the same chat.*

> 💡 **Step by Step**
> 
> - The agent understands that the goal is to stop misuse of a lost card.
> - It sends an OTP to Lakshmi's registered mobile and asks her to share it.
> - It verifies the OTP so it knows it is really talking to the card owner.
> - Blocking a card is a serious action so it asks Lakshmi to confirm first.
> - After her yes it blocks the card and orders a replacement.
> - It tells her the new card will arrive in 5 days and shares the order number.

Lakshmi never left the chat. The whole task was finished in under a minute. That is the gap between talking and doing.

---

## 3. The Key Differences

The card story showed four differences at once. Let us pull them apart one by one.

- **Talking vs Doing:** A chatbot produces words. An agent produces outcomes. The output of the chatbot was advice. The output of the agent was a blocked card and a new card order.
- **One Turn vs Many Steps:** A chatbot treats each message as one question with one reply. The agent carried a goal across six steps. It remembered the OTP result while asking for confirmation and it remembered the confirmation while blocking the card.
- **How Success Is Measured:** For a chatbot you measure answer quality. Was the reply correct and polite? For an agent you measure **task completion**. Was the card actually blocked? A perfect sounding reply that leaves the task undone counts as a failure.
- **Risk:** A chatbot with a wrong answer gives bad advice. An agent with a wrong action can block the wrong card or send money to the wrong person. That is why agents need identity checks and confirmations and limits that chatbots never needed.

| Point | Chatbot | AI Agent |
|---|---|---|
| Main output | A reply | A finished task |
| Steps per request | One | Many |
| Uses tools | Rarely and only for lookups | Yes to read and to change things |
| Success measure | Answer quality | Task completion |
| Risk of a mistake | Wrong advice | Wrong action in the real world |
| Safety needs | Content filters | Identity checks and confirmations and limits |

---

## 4. The Grey Zone

Some products sit between the two. A chatbot that can check your account balance does use a tool. So is it an agent? This section gives you a clear way to decide.

### 4.1 A Chatbot With One Tool

Suppose a bot can answer *What is my balance?* by calling a balance API. It takes your question and calls the same API every time and shows the number. The path is fixed. The LLM never plans and never chooses between tools and never loops. This is a chatbot with a tool. It is useful but it is not yet an agent.

### 4.2 A Simple Way to Decide

![A decision flow that asks whether a system takes any action and then whether the LLM picks its own series of actions](../images/aad-ai-agents-vs-ai-chatbots/grey-zone.png)

*Two questions place any chat product on the scale. Only a yes to both makes it an agent.*

Ask two questions. Does it take any action at all? Does the LLM plan its own series of actions to finish a job? A chatbot with a single fixed lookup answers yes to the first and no to the second.

### 4.3 Why the Label Matters

Calling a chatbot an agent sounds harmless. In practice it sets the wrong expectations. Teams skip the safety checks an agent needs or they build a heavy agent for a job that a simple chatbot could handle. Getting the label right leads to the right design.

---

## 5. When a Chatbot Is Enough

Agents are more powerful but power is not always needed. A good engineer picks the simplest tool that solves the problem.

### 5.1 Good Fits for a Chatbot

- Answering questions from a fixed policy or a help centre.
- Explaining how a feature works.
- Guiding a user to the right page or form.
- Any case where the user is happy to do the final action themselves.

### 5.2 Good Fits for an Agent

- Tasks that need several actions in order such as verify and then block and then reorder.
- Tasks where the next step depends on what the last tool returned.
- Work that a human support person would otherwise do by hand.
- Cases where finishing the task matters more than explaining it.

### 5.3 The Flow Behind the Card Agent

![The card agent flow from the lost card message through OTP verification and a red confirmation check to blocking the card and ordering a new one](../images/aad-ai-agents-vs-ai-chatbots/card-flow.png)

*Here is the flow behind the card agent. The red confirmation check sits before the risky action.*

> **Golden Rule**
> 
> Put a confirmation step before every action that is hard to undo. Blocking a card or sending money or deleting data must always wait for a clear yes.

---

## 6. Build Both in Python

Let us build Lakshmi's bank helper both ways in one file. Here the chatbot is a keyword lookup that returns advice. The agent has five tools and verifies identity and asks for confirmation before it blocks anything. The `ask_customer` tool uses scripted replies so the program runs without a real user. One more honest point: here the `decide` function is a set of plain if rules so you can run the file with no API key. In a real agent an LLM reads the goal and the memory and picks the next tool itself. The loop around it stays exactly the same.

### 6.1 The Full Code

```python
FAQ = {
    "lost": "Please call our helpline 1800 000 0000 to block your card.",
    "balance": "You can see your balance in the mobile app under Accounts.",
}

CARDS = {"CUST-88": {"last4": "4321", "status": "ACTIVE"}}
SENT_OTPS = {}
CUSTOMER_REPLIES = {"otp": "482913", "block": "yes"}


def chatbot(message):
    for word, answer in FAQ.items():
        if word in message.lower():
            return answer
    return "Sorry I did not understand. Please try again."


def send_otp(customer_id):
    SENT_OTPS[customer_id] = "482913"
    return {"sent": True, "to": "mobile ending 7781"}


def ask_customer(question):
    key = "otp" if "OTP" in question else "block"
    print(f"    Agent asks: {question}")
    print(f"    Customer says: {CUSTOMER_REPLIES[key]}")
    return CUSTOMER_REPLIES[key]


def verify_otp(customer_id, otp):
    return {"verified": SENT_OTPS.get(customer_id) == otp}


def block_card(customer_id):
    CARDS[customer_id]["status"] = "BLOCKED"
    return {"last4": CARDS[customer_id]["last4"], "status": "BLOCKED"}


def order_replacement(customer_id):
    return {"order_id": "RPL-5521", "delivery_days": 5}


TOOLS = {
    "send_otp": send_otp,
    "ask_customer": ask_customer,
    "verify_otp": verify_otp,
    "block_card": block_card,
    "order_replacement": order_replacement,
}


def decide(customer_id, memory):
    card = CARDS[customer_id]
    if "send_otp" not in memory:
        return {"tool": "send_otp", "args": {"customer_id": customer_id}}
    if "otp_reply" not in memory:
        return {"tool": "ask_customer", "args": {"question": "Please share the 6 digit OTP sent to your mobile."}, "save_as": "otp_reply"}
    if "verify_otp" not in memory:
        return {"tool": "verify_otp", "args": {"customer_id": customer_id, "otp": memory["otp_reply"]}}
    if not memory["verify_otp"]["verified"]:
        return {"finish": "I could not verify you. Please call the helpline."}
    if "block_reply" not in memory:
        question = f"Shall I block your card ending {card['last4']} now? Reply yes or no."
        return {"tool": "ask_customer", "args": {"question": question}, "save_as": "block_reply"}
    if memory["block_reply"] != "yes":
        return {"finish": "Okay. Your card is still active."}
    if "block_card" not in memory:
        return {"tool": "block_card", "args": {"customer_id": customer_id}}
    if "order_replacement" not in memory:
        return {"tool": "order_replacement", "args": {"customer_id": customer_id}}
    order = memory["order_replacement"]
    return {"finish": f"Your card ending {card['last4']} is blocked. A new card is on the way under order {order['order_id']} and should reach you in {order['delivery_days']} days."}


def run_agent(customer_id, max_steps=10):
    memory = {}
    for step in range(1, max_steps + 1):
        decision = decide(customer_id, memory)
        if "finish" in decision:
            return decision["finish"]
        name, args = decision["tool"], decision["args"]
        print(f"  Step {step}: {name}")
        memory[decision.get("save_as", name)] = TOOLS[name](**args)
    return "Stopped: step limit reached."


if __name__ == "__main__":
    print("Chatbot:", chatbot("I lost my debit card in an auto"))
    print()
    print("Agent run:")
    print("Final reply:", run_agent("CUST-88"))
```

### 6.2 What You Will See

Save the file as `card_agent.py` and run `python card_agent.py`.

```text
Chatbot: Please call our helpline 1800 000 0000 to block your card.

Agent run:
  Step 1: send_otp
  Step 2: ask_customer
    Agent asks: Please share the 6 digit OTP sent to your mobile.
    Customer says: 482913
  Step 3: verify_otp
  Step 4: ask_customer
    Agent asks: Shall I block your card ending 4321 now? Reply yes or no.
    Customer says: yes
  Step 5: block_card
  Step 6: order_replacement
Final reply: Your card ending 4321 is blocked. A new card is on the way under order RPL-5521 and should reach you in 5 days.
```

### 6.3 How the Code Works

1. **The chatbot.** `chatbot` looks for a keyword and returns a fixed answer. It never touches the card data.
2. **Talking to the user as a tool.** `ask_customer` lets the agent ask a question in the middle of a task. Real agents do this all the time.
3. **Identity first.** `decide` refuses to go further until `verify_otp` returns verified.
4. **Confirmation before risk.** Blocking happens only after the customer replies yes.
5. **Saving answers under clear names.** The `save_as` key stores the two replies separately so the agent does not mix up the OTP and the yes.
6. **Where the LLM fits.** In production you replace `decide` with an LLM call that receives the tool list and the memory and returns the next tool name and its arguments. The `run_agent` loop and the step limit do not change.

### 6.4 Try These Changes Yourself

1. Set the block reply in `CUSTOMER_REPLIES` to no. The agent should stop and say the card is still active.
2. Change the OTP reply to 111111. The agent should stop after verification fails.
3. Add a new FAQ entry for *timings* and test the chatbot with a question about branch timings.

---

## 7. Where You Meet Each One

Once you know the difference you will start spotting it in apps you use every day.

### 7.1 Everyday Examples

| Product | What It Really Is | Reason |
|---|---|---|
| Help bot on a bank website that shows branch timings | FAQ bot | Fixed answers matched by keywords |
| A general chat app answering a study doubt | LLM chatbot | Writes answers but takes no action |
| Company help bot answering from its own documents | RAG chatbot | Searches documents then answers |
| Shopping app bot that shows your order status | Chatbot with a tool | One fixed lookup every time |
| Support bot that checks your order and issues a refund | AI agent | Several actions chosen toward a goal |
| Coding tool that edits files and runs tests until they pass | AI agent | Plans and acts and checks in a loop |

---

## 8. Common Mistakes

These mistakes show up again and again when teams move from chatbots to agents.

### 8.1 Mistakes Teams Make

- Calling a FAQ bot an agent in product plans and then promising features it cannot deliver.
- Giving a chatbot write access to accounts without adding identity checks.
- Measuring an agent only by how nice its replies sound instead of whether tasks got done.
- Building a full agent for a help centre where a RAG chatbot was enough.
- Letting the agent take irreversible actions without a confirmation step.

> **Golden Rule**
> 
> Judge an agent by finished tasks and not by pleasant replies. A polite answer that leaves the problem unsolved is still a failure.

---

## 9. Interview Questions

Interviewers love this topic because many candidates mix up the two terms. Clear short answers make a strong impression.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the main difference between a chatbot and an agent? | A chatbot replies. An agent takes actions through tools to finish a task. |
| Is a RAG chatbot an agent? | No. It searches documents and answers but it does not act or plan several steps. |
| Is a chatbot that calls one API an agent? | Usually not. It follows one fixed lookup and the LLM never plans its own sequence of actions. |
| How do you measure an agent differently? | By task completion rate instead of answer quality alone. |
| Why do agents need confirmations? | Their mistakes change the real world. A confirmation stops a wrong action before it happens. |

---

## 10. Quick Revision

Run through these points once more and you will be ready for the next lesson.

### 10.1 Points to Remember

- A chatbot holds a conversation and its job ends with a reply.
- FAQ bots and LLM chatbots and RAG chatbots all talk but do not act.
- An agent takes actions through tools and plans several steps toward a goal.
- A chatbot with one fixed lookup sits in the grey zone and is not yet an agent.
- Agents are measured by task completion and must verify the user before risky actions.
- Use a chatbot when advice is enough and an agent when the task must be finished.

### 10.2 What Comes Next

There is one more term that people confuse with agents. In the next lesson **AI Agents vs AI Assistants** you will learn how much freedom each one has and who stays in control.

