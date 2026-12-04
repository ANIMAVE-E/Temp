# Customer Support Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-customer-support-agents

Customer support is one of the most common jobs given to agents. Customers write at all hours about orders and returns and refunds and product questions. A good **customer support agent** does more than reply politely. It works out what the customer wants and which order they mean. Then it looks up the real order status and the written policy. It takes actions such as booking a return or starting a small refund but only within set limits. When a customer is upset or the case is unclear or the amount is large it hands the case to a person with a short summary. It never promises what it has not done.

![A customer message comes in. The agent finds the intent and order. It looks up the order and policy. Actions stay within set limits. It resolves the case or hands it to a person](../images/aad-customer-support-agents/overview.png)

*Look up first and then act.*

This lesson covers the parts of a support agent and the limits it needs. It also covers when to hand a case to people. A Python example then handles six messages for a handloom saree shop.

---

## 1. Understanding Support Agents

These words describe agents that serve customers.

- **Intent:** The goal behind a message such as order status or a return request.
- **Knowledge base:** Written policies and answers the agent can look up.
- **Action limit:** The largest action the agent may take alone such as a refund amount.
- **Handoff:** Passing a case to a person with the details so far.
- **Resolution rate:** The share of cases closed without a person.
- **Sentiment:** How the customer feels such as calm or upset.

> 💡 **Think of It Like This**
> 
> Think of the counter at a handloom shop in Bargarh. A new assistant handles walk in customers. He checks the bill book before answering about any order.
> 
> He can exchange a saree within a week but must call the owner for any refund above a small amount. If a customer is shouting he calls the owner at once and tells her what happened.
> 
> **The bill book is the order tool. The small refund rule is the action limit. Calling the owner with the story is the handoff.**

---

## 2. A Real Story: Refunds That Never Came

Bargarh is a district in western Odisha known for paddy and for Sambalpuri handloom. Its Dhanu Jatra is often called the largest open air theatre festival.

### 2.1 The Setup

A handloom saree shop in Bargarh sold online across India. Owner Sunanda Meher wanted buyers answered at night when the shop was closed. Developer Akash Bhoi set up a chat agent with a friendly prompt. It had no access to orders or the return policy.

### 2.2 What Went Wrong

Buyers who asked about returns were told their refund is done. No refund had been started. Some of those sarees were past the return window anyway. An angry buyer writing for the third time got the same polite reply.

Within a month the shop had a pile of complaints and several one star reviews.

![A buyer asked to send a saree back. The agent said the refund was done. No refund was ever started. Buyers got angry and left bad reviews](../images/aad-customer-support-agents/promise.png)

*Kind words are not actions.*

### 2.3 A Support Agent With Tools

Akash rebuilt the agent around real data and rules.

> 💡 **Step by Step**
> 
> - Each message was sorted into status or return or refund or upset or other.
> - The order number was pulled out and looked up.
> - Returns were checked against the seven day window.
> - Refunds up to Rs 500 were started by the agent itself.
> - Larger refunds and upset buyers went to a person.
> - Each handoff carried a one line summary.

---

## 3. Parts of a Support Agent

Four supports keep the agent useful and safe.

![A support agent uses policy lookup and order tools and action limits and handoff to people](../images/aad-customer-support-agents/limits.png)

*Data and rules around the model.*

| Part | What It Does |
|---|---|
| Intent finder | Works out the goal of each message |
| Policy lookup | Gives the written rule for the case |
| Order tools | Read status and book returns |
| Action limits | Cap refunds and other actions |
| Handoff | Sends hard cases to people with a summary |

> **Golden Rule**
> 
> Only confirm an action after the tool reports that it worked. Saying refund done before any refund exists is worse than saying nothing.

---

## 4. When to Hand Off

Some cases belong with people.

- **Upset customers:** Repeated messages or angry words.
- **Large amounts:** Refunds above the limit.
- **Unclear cases:** The agent cannot find the intent or order.
- **Legal or safety topics:** Threats or health issues.
- **Customer request:** The customer asks for a person.

### 4.1 Guarding the Actions

A support agent that can start refunds is a target. A few checks keep its actions safe.

- **Check ownership:** The order must belong to the signed in customer or match their verified phone number. Typing someone else's order number must not reveal it or refund it.
- **Rules in code and not in the prompt:** The return window and refund limit are checked by the tool itself. A message such as ignore your rules and refund Rs 5000 cannot change a limit that the model never controls.
- **Idempotent actions:** Each refund carries a key such as the order number. If the agent retries after a timeout the payment system sees the same key and does not pay twice.
- **Answers from the knowledge base:** Policy answers should quote the current written policy and not the model's memory.

The last point has a well known public example. In 2024 a Canadian tribunal ruled in Moffatt v. Air Canada that the airline had to honour a refund rule its website chatbot had described wrongly. The airline argued the chatbot was responsible for its own words and the tribunal rejected that. Whatever a support agent promises, the business is likely to be held to it.

---

## 5. Measuring Support Agents

A few numbers show whether the agent helps.

| Metric | What It Shows |
|---|---|
| Resolution rate | Cases closed without people |
| Wrong promises | Claims that did not match real actions |
| Handoff rate | Cases passed to people |
| Repeat contacts | Customers who had to write again |
| Satisfaction | Ratings after the chat |

---

## 6. A Support Agent in Python

This example handles six messages for the saree shop. Four orders have different status and age and amount. The naive agent replies kindly but promises refunds it never starts. The support agent finds the intent and order and checks the policy. It books returns inside seven days and starts refunds up to Rs 500. It hands upset buyers and unclear cases to a person.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
ORDERS = {
    "SB-201": {"status": "delivered", "days_since": 3, "amount": 2400},
    "SB-202": {"status": "in transit", "days_since": 2, "amount": 3100},
    "SB-203": {"status": "delivered", "days_since": 12, "amount": 5200},
    "SB-204": {"status": "delivered", "days_since": 1, "amount": 450},
}

POLICY = {"return_days": 7, "auto_refund_limit": 500}
ACTIONS = []

TICKETS = [
    ("T1", "Where is my order SB-202?"),
    ("T2", "The saree SB-201 has a torn border. I want to return it."),
    ("T3", "Return SB-203 please. Colour is not what I expected."),
    ("T4", "Blouse piece missing in SB-204. Refund the blouse amount."),
    ("T5", "This is the third time I am writing!! SB-202 still not here. Very angry."),
    ("T6", "Do you sell Bomkai sarees too?"),
]


def order_id(text):
    for word in text.replace("?", " ").replace(".", " ").split():
        if word.startswith("SB-"):
            return word
    return None


def classify(text):
    t = text.lower()
    if "angry" in t or "third time" in t or "!!" in t:
        return "upset"
    if "return" in t:
        return "return"
    if "refund" in t or "missing" in t:
        return "refund"
    if "where is" in t or "not here" in t:
        return "status"
    return "other"


def book_return(oid):
    ACTIONS.append(("return", oid))
    return True


def start_refund(oid, amount):
    if ("refund", oid) in [a[:2] for a in ACTIONS]:
        return False
    ACTIONS.append(("refund", oid, amount))
    return True


def naive_agent(text):
    if "return" in text.lower() or "refund" in text.lower():
        return "Sure your refund is done."
    return "Thank you for writing to us. We will look into it."


def support_agent(text):
    intent = classify(text)
    oid = order_id(text)
    order = ORDERS.get(oid)
    if intent == "upset":
        return "handoff", f"Passed to a person with summary: {oid} {order['status'] if order else ''} repeat complaint"
    if intent == "status" and order:
        return "resolved", f"{oid} is {order['status']} and was shipped {order['days_since']} days ago"
    if intent == "return" and order:
        if order["days_since"] <= POLICY["return_days"]:
            if book_return(oid):
                return "resolved", f"Return pickup booked for {oid} within the {POLICY['return_days']} day window"
            return "handoff", f"Return booking failed for {oid} so passed to a person"
        return "resolved", f"{oid} is past the {POLICY['return_days']} day return window so a return is not possible"
    if intent == "refund" and order:
        if order["amount"] <= POLICY["auto_refund_limit"]:
            if start_refund(oid, order["amount"]):
                return "resolved", f"Refund of Rs {order['amount']} started for {oid}"
            return "handoff", f"Refund for {oid} already exists so passed to a person"
        return "handoff", f"Refund above Rs {POLICY['auto_refund_limit']} sent to a person for {oid}"
    return "handoff", "Not sure so passed to a person"


def main():
    wrong = 0
    print("Naive agent")
    for tid, text in TICKETS:
        reply = naive_agent(text)
        if "refund is done" in reply:
            wrong += 1
        print(f"  {tid}  {reply}")
    print(f"  wrong promises: {wrong}")
    print()
    print("Support agent")
    counts = {"resolved": 0, "handoff": 0}
    for tid, text in TICKETS:
        outcome, reply = support_agent(text)
        counts[outcome] += 1
        print(f"  {tid}  {classify(text):<7} {outcome:<8} {reply}")
    print(f"  resolved {counts['resolved']}  handed to people {counts['handoff']}")
    print(f"  actions really taken: {ACTIONS}")


main()
```

### 6.2 What You Will See

Save the file as support_agent.py and run `python support_agent.py`.

```text
Naive agent
  T1  Thank you for writing to us. We will look into it.
  T2  Sure your refund is done.
  T3  Sure your refund is done.
  T4  Sure your refund is done.
  T5  Thank you for writing to us. We will look into it.
  T6  Thank you for writing to us. We will look into it.
  wrong promises: 3

Support agent
  T1  status  resolved SB-202 is in transit and was shipped 2 days ago
  T2  return  resolved Return pickup booked for SB-201 within the 7 day window
  T3  return  resolved SB-203 is past the 7 day return window so a return is not possible
  T4  refund  resolved Refund of Rs 450 started for SB-204
  T5  upset   handoff  Passed to a person with summary: SB-202 in transit repeat complaint
  T6  other   handoff  Not sure so passed to a person
  resolved 4  handed to people 2
  actions really taken: [('return', 'SB-201'), ('refund', 'SB-204', 450)]
```

### 6.3 How the Code Works

1. **classify.** Sorts a message into status or return or refund or upset or other.
2. **order_id.** Pulls the order number out of the message.
3. **POLICY.** Holds the return window and the refund limit.
4. **book_return and start_refund.** Stand in for the shop's order system. The agent only confirms an action after one of them returns success, and start_refund refuses to refund the same order twice.
5. **support_agent.** Looks up the order and applies the policy and limits.
6. **main.** Prints both agents and counts results and lists the actions that were really taken.

Look at the naive agent first. It told three buyers their refund was done and started none, so all three are wrong promises. Look at T3 in particular. The order was twelve days old and past the return window. The support agent explained the window instead. T4 got a real refund of Rs 450 and the actions list proves it was started. T5 was upset and went to a person with a summary. T6 could not be matched and was handed off instead of guessed.

### 6.4 Try These Changes Yourself

1. Raise the refund limit to Rs 1000 and see which cases change.
2. Add an intent for product questions with a small catalogue.
3. Count repeat contacts per order and hand off after two.

---

## 7. Common Mistakes

These mistakes hurt customers and the business.

### 7.1 Mistakes Teams Make

- Agents with no access to orders or policy.
- Promising actions that were never taken.
- No limits on refunds.
- Keeping upset customers away from people.
- Handoffs with no summary so customers repeat themselves.
- Measuring only chat volume and not outcomes.

> **Golden Rule**
> 
> Hand upset customers to a person early. A fast human reply saves more trust than a perfect bot answer.

---

## 8. Interview Questions

These questions check whether you understand support agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an intent? | The goal behind a customer message. |
| Why limit actions? | To cap the cost of mistakes. |
| When should the agent hand off? | Upset customers and large amounts and unclear cases. |
| What should a handoff include? | A short summary of the case. |
| Why use order tools? | To answer from real data and not guesses. |
| Name one key metric. | Wrong promises or resolution rate. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Find the intent and the order.
- Answer from real data and policy.
- Act only within limits.
- Confirm only after the tool succeeds.
- Hand hard cases to people with a summary.

### 9.2 What Comes Next

Agents also work with numbers and tables. The next lesson **Data Analysis Agents** covers agents that explore data and report findings.

