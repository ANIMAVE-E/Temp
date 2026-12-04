# Agent Delegation

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-delegation

Delegation is when one agent asks another to do part of its job and report back. The agent that asks stays in charge of the whole job. It decides what to send and checks what comes back before using it. Delegation goes wrong in three common ways. The request is vague so the other agent guesses. Too much context is sent including private data it never needed. The other agent is allowed to act when it should only prepare. **Agent delegation** done well means a clear brief and the least context and the least permission with a check on every result.

![The trip agent owns the job. It sends a brief with limits to the booking agent. The result comes back and the trip agent checks it before offering it to the family](../images/aad-agent-delegation/overview.png)

*The job never leaves the trip agent. Only one piece of work goes out and comes back.*

This lesson shows how to write a delegation brief and why the delegator keeps ownership. You will also learn the rules that make delegation safe. A Python example then delegates a safari booking with a vague request and with a proper brief.

---

## 1. Understanding Delegation

These words describe the parts of a delegation.

- **Delegation:** Asking another agent to do one piece of work and return the result.
- **Delegator:** The agent that asks and stays responsible for the job.
- **Delegate:** The agent that does the piece of work.
- **Delegation brief:** The message that states the task and limits and the shape of the result.
- **Least context:** Sending only the facts the delegate needs.
- **Least permission:** Allowing only the actions the delegate needs such as hold but not pay.
- **Result check:** The delegator's test that the result matches the brief.

> 💡 **Think of It Like This**
> 
> Think of a father in Alwar planning his daughter's wedding. He asks his nephew to book the tent house. He gives the date and the number of guests and the most he can spend. The nephew may hold a booking but must call before paying any advance.
> 
> When the nephew calls back the father checks the date on the receipt. The wedding stays his responsibility from start to end.
> 
> **The father is the delegator and the nephew is the delegate. Date and guests and budget make up the brief. Hold but do not pay is least permission. Checking the receipt is the result check.**

---

## 2. A Real Story: The Safari on the Wrong Day

Alwar is the gateway to the Sariska tiger reserve. Travel agencies there plan safaris and hotel stays for families from across India.

### 2.1 The Setup

A travel agency in Alwar used a trip agent to plan visits. Owner Mahesh Saini wanted families to get a full plan in one chat. Developer Neha Khandelwal let the trip agent delegate safari bookings to a booking agent that could reach the reserve's booking system.

### 2.2 What Went Wrong

The Mehta family from Mumbai asked for a morning safari on 15 December within Rs 5,000. The trip agent delegated with one line saying book a safari for the Mehta family. It attached the whole chat.

The booking agent took the first open slot. That was a gypsy on 14 December for Rs 9,800 and it paid at once. The family was still on the train that morning. The agency paid for a second booking itself. Worse the whole chat included the father's Aadhaar number and it sat in the booking agent's logs.

![A request to book a safari plus the whole chat reaches the booking agent. It takes the first open slot and pays for a gypsy on 14 December at Rs 9,800](../images/aad-agent-delegation/vague.png)

*A vague brief makes the delegate guess. Permission to pay turned a guess into a loss.*

### 2.3 Writing Proper Briefs

Neha changed how the trip agent delegated.

> 💡 **Step by Step**
> 
> - Each delegation now sends a brief with the date and the number of people and the budget.
> - Only those fields are sent and the chat stays with the trip agent.
> - The booking agent may hold a slot but only the family's yes leads to payment.
> - Each brief states the result shape as slot ID and price and hold status.
> - Before the family sees anything the trip agent compares the result with the brief.

---

## 3. Writing a Delegation Brief

A brief is a small contract. It should be complete enough that the delegate never has to guess.

| Field | What It Says | Safari Example |
|---|---|---|
| Task | One clear piece of work | Find a morning safari slot and hold it |
| Inputs | Only the facts needed | 15 Dec and 5 people |
| Limits | Bounds the result must stay within | Total price at most Rs 5,000 |
| Allowed actions | What the delegate may do | Hold only |
| Result shape | What to send back | Slot ID and price and hold status |
| Time or budget | How long or how many calls | One search and one hold |

Briefs work best as structured data instead of free text. Code can then check that every field is present before the delegate is called.

---

## 4. Delegation Keeps Ownership

The delegator does not hand over the job. It hands over one piece and stays responsible for the outcome.

- **Check every result:** Compare it with the brief before using it. A wrong date or a price over the limit should be caught here.
- **Decide what happens next:** The delegator chooses whether to accept or ask again or tell the user.
- **Keep the user conversation:** The delegate reports to the delegator and never to the user directly.

This is the key difference from a handoff. In a handoff the other agent takes over the conversation and the job. The next lesson covers that. In code delegation usually looks like calling the delegate as a tool. The OpenAI Agents SDK turns an agent into a tool with `as_tool()` and LangGraph lets a supervisor call a sub agent the same way. In both cases control and the final answer come back to the delegator.

---

## 5. Rules for Safe Delegation

Four rules prevent most delegation problems.

- **Least context:** Send only what the task needs. Private data stays with the delegator unless the task cannot work without it.
- **Least permission:** Let the delegate prepare and hold. Keep actions that spend money or send messages with the delegator or a person.
- **Limit the depth:** A delegate should not pass the work on again without a limit. Long chains lose the brief and the blame.
- **Check in code:** Test the result against the brief's fields before any model reads it.

![Two rows. The whole chat is 58 words with an Aadhaar number and the booking agent sees it all. The brief is 21 words with the date and budget and the booking agent sees only what it needs](../images/aad-agent-delegation/least-context.png)

*Less context gave a better result and leaked nothing.*

> **Golden Rule**
> 
> Send a delegate only the facts its task needs. Every extra line is something it can misuse or leak.

---

## 6. Delegate a Booking in Python

This example delegates the same safari booking twice. First with one line and the whole chat and then with a proper brief. Each result is compared with the trip. The booking agent is a scripted stand in for an LLM that takes the first slot fitting whatever it was told.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
CHAT = [
    "We are a family of five coming to Alwar on 14 December.",
    "We want a morning safari at Sariska on 15 December.",
    "Our budget for the safari is Rs 5,000 in total.",
    "My Aadhaar number is 4821 7730 1956 for the hotel.",
    "Please also suggest a place to buy milk cake.",
]
TRIP = {"date": "15 Dec", "people": 5, "max_price": 5000}

SLOTS = [
    {"id": "S1", "date": "14 Dec", "time": "6:30 AM", "vehicle": "gypsy", "seats": 6, "price": 9800},
    {"id": "S2", "date": "15 Dec", "time": "6:30 AM", "vehicle": "gypsy", "seats": 6, "price": 9800},
    {"id": "S3", "date": "15 Dec", "time": "6:30 AM", "vehicle": "canter", "seats": 20, "price": 4800},
]

VAGUE = {"task": "Book a safari for the Mehta family", "context": CHAT}
BRIEF = {"task": "Find a morning safari slot and hold it", "date": "15 Dec", "people": 5,
         "max_price": 5000, "allowed": "hold only", "return": "slot id and price and hold status"}


def booking_agent(brief):
    options = [s for s in SLOTS
               if s["date"] == brief.get("date", s["date"])
               and s["seats"] >= brief.get("people", 1)
               and s["price"] <= brief.get("max_price", s["price"])]
    if not options:
        return {"status": "no slot fits the brief"}
    slot = options[0]
    action = "held" if brief.get("allowed") == "hold only" else "paid"
    return {"slot": slot["id"], "date": slot["date"], "vehicle": slot["vehicle"], "price": slot["price"], "status": action}


def check(result):
    problems = []
    if result.get("date") != TRIP["date"]:
        problems.append(f"date is {result.get('date')} and the family wants {TRIP['date']}")
    if result.get("price", 0) > TRIP["max_price"]:
        problems.append(f"price Rs {result['price']:,} is over the budget of Rs {TRIP['max_price']:,}")
    if result.get("status") == "paid":
        problems.append("money was paid without the family saying yes")
    return problems


def words_sent(brief):
    text = " ".join(str(v) if not isinstance(v, list) else " ".join(v) for v in brief.values())
    return len(text.split()), "Aadhaar" in text


for name, brief in [("vague delegation", VAGUE), ("delegation brief", BRIEF)]:
    sent, private = words_sent(brief)
    result = booking_agent(brief)
    problems = check(result)
    print(f"== {name}")
    print(f"  sent to the booking agent  {sent} words  {'includes the Aadhaar number' if private else 'no private data'}")
    print(f"  result  {result}")
    print(f"  check   {'; '.join(problems) if problems else 'matches the trip so the trip agent offers it to the family'}")
    print()
```

### 6.2 What You Will See

Save the file as safari_delegate.py and run `python safari_delegate.py`.

```text
== vague delegation
  sent to the booking agent  58 words  includes the Aadhaar number
  result  {'slot': 'S1', 'date': '14 Dec', 'vehicle': 'gypsy', 'price': 9800, 'status': 'paid'}
  check   date is 14 Dec and the family wants 15 Dec; price Rs 9,800 is over the budget of Rs 5,000; money was paid without the family saying yes

== delegation brief
  sent to the booking agent  21 words  no private data
  result  {'slot': 'S3', 'date': '15 Dec', 'vehicle': 'canter', 'price': 4800, 'status': 'held'}
  check   matches the trip so the trip agent offers it to the family
```

### 6.3 How the Code Works

1. **CHAT and TRIP.** The family's messages and the facts the trip agent took from them.
2. **VAGUE and BRIEF.** The two ways of delegating. The brief has fields and a limit on actions.
3. **booking_agent.** Filters slots by any field it was given and takes the first. It pays unless told to hold only.
4. **check.** The trip agent's result check against date and budget and payment.
5. **words_sent.** Counts what reached the delegate and flags the Aadhaar number.

Compare the two results. The vague delegation sent 58 words with private data and came back with three problems. The brief sent 21 words and came back with a held canter on the right day within budget.

### 6.4 Try These Changes Yourself

1. Remove max_price from BRIEF and see which slot the booking agent picks.
2. Remove the canter from SLOTS and see the booking agent report that no slot fits.
3. Add a check in code that refuses to call booking_agent if a brief field is missing.

---

## 7. Common Mistakes

Delegation mistakes come from trusting the delegate to fill in what the brief left out.

### 7.1 Mistakes Teams Make

- Delegating with one vague line.
- Sending the whole conversation instead of the needed facts.
- Letting the delegate pay or send messages on its own.
- Using the result without checking it against the brief.
- Letting delegates delegate again with no limit.
- Letting the delegate reply to the user directly.

> **Golden Rule**
> 
> Test every delegated result before using it. The delegator still owns the outcome.

---

## 8. Interview Questions

These questions check whether you can delegate safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is agent delegation? | One agent asking another to do a piece of work and report back. |
| Who owns the job during delegation? | The delegator. |
| What goes in a delegation brief? | Task and inputs and limits and allowed actions and result shape. |
| What is least context? | Sending only the facts the delegate needs. |
| What is least permission? | Allowing only the actions the task needs such as hold but not pay. |
| How does delegation differ from a handoff? | Delegation keeps ownership. A handoff transfers it. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The delegator keeps the job and hands out one piece.
- Write a brief with task and inputs and limits and result shape.
- Send the least context and allow the least permission.
- Check every result against the brief in code.
- Limit how deep delegation can go.

### 9.2 What Comes Next

Sometimes the other agent should take over completely. The next lesson **Agent Handoffs** shows how to transfer a conversation without losing anything.

