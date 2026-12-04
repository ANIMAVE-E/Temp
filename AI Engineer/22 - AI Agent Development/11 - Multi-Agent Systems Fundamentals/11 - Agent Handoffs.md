# Agent Handoffs

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-handoffs

A handoff is when one agent passes a conversation to another agent and steps out. The new agent takes over the job and talks to the user from then on. This differs from delegation where the first agent stays in charge. Handoffs let each agent stay focused. A sales agent can pass a broken scooter to a service agent and a service agent can pass a refund question to billing. A bad handoff makes the user repeat everything. It also loses promises the first agent made. Two agents can even pass the user back and forth with nobody answering.

![A customer talks to the sales agent first. It sends a handoff packet to the service agent which now talks to the customer and books the pickup as promised](../images/aad-agent-handoffs/overview.png)

*The conversation moves with the packet. The first agent steps out.*

This lesson shows how a handoff differs from delegation and what a handoff packet must carry. You will also learn how to stop handoff loops. A Python example then runs a handoff with no packet and with a packet and shows a loop being stopped.

---

## 1. Understanding Handoffs

These words describe how conversations move between agents.

- **Handoff:** Passing the conversation and the job to another agent.
- **Handoff packet:** The facts and promises sent with the conversation.
- **Warm handoff:** A handoff with a full packet and a short note to the user.
- **Cold handoff:** A handoff with no context so the new agent starts blank.
- **Hand back:** Returning the conversation to the earlier agent.
- **Handoff loop:** Two or more agents passing the same user around with no answer.
- **Handoff tool:** A tool such as transfer to service that an agent calls to hand off.

> 💡 **Think of It Like This**
> 
> Think of a scooter showroom in Hosur. A good salesman walks you to the service desk. He tells the advisor this is Mr Kumar with a Volt S and the battery drains fast. He adds that pickup was promised free. You never repeat a word.
> 
> A careless salesman just points at the desk and leaves. You explain everything again and nobody knows about the free pickup.
> 
> **Walking you over with the details is a warm handoff and what he says is the handoff packet. Pointing at the desk is a cold handoff.**

---

## 2. A Real Story: The Customer Who Explained Three Times

Hosur near Bengaluru has grown into a hub for two wheeler and electric scooter makers. Many sell online and support buyers over chat.

### 2.1 The Setup

An electric scooter maker in Hosur ran its support chat with a sales agent and a service agent. Support head Lakshmi Narayanan wanted each agent to stay on its own job. Developer Arun Prakash let the sales agent hand off any fault to the service agent by calling a transfer tool.

### 2.2 What Went Wrong

A buyer from Bengaluru said his battery drained after 30 km. He gave his chassis number. The sales agent told him pickup would be free because the scooter was under three months old. Then it handed off with no packet.

The service agent asked for the chassis number and the problem again. It then quoted Rs 500 for pickup because it had never heard the promise. When he asked whether the battery was covered by warranty the service agent sent him back to sales. Sales sent him back to service. He explained his problem three times and posted the chat on social media.

![Two rows. In a cold handoff the service agent gets nothing so the customer repeats and pays Rs 500. In a warm handoff a packet with the chassis and the promise means no repeats and free pickup](../images/aad-agent-handoffs/cold-warm.png)

*The promise was made by one agent and had to be kept by another.*

### 2.3 Making Handoffs Warm

Arun changed the transfer tool so it could not be called without a packet.

> 💡 **Step by Step**
> 
> - The transfer tool now needs a reason and the key facts and any promise made.
> - Now the service agent reads the packet first and asks only for what is missing.
> - The user sees a short line saying a service specialist is taking over.
> - No agent may send a user straight back to the agent he came from.
> - After two handoffs on one question the current agent must answer or call a person.

---

## 3. Handoff and Delegation Compared

Both move work between agents. They differ in who owns the job afterwards.

| Aspect | Delegation | Handoff |
|---|---|---|
| Who owns the job after | The first agent | The new agent |
| Who talks to the user | The first agent | The new agent |
| What comes back | A result for the first agent to check | Nothing unless there is a hand back |
| What is sent | A brief for one piece of work | A packet for the whole conversation |
| Good for | Getting one piece done | Moving the user to the right specialist |

Many frameworks express a handoff as a tool. You met frameworks in **Introduction to Agent Frameworks**. The model calls a tool such as transfer to service and the framework switches the active agent. In the OpenAI Agents SDK you list the agents in `handoffs` and each one becomes a tool named like `transfer_to_service_agent`. In LangGraph a node returns a `Command` with `goto` set to the next agent.

---

## 4. What a Handoff Packet Holds

A packet should let the new agent continue as if it had been in the conversation.

- **Reason:** Why the handoff is happening in one line.
- **Key facts:** Names and IDs and the problem as named fields.
- **Promises made:** Anything the user was told would happen such as a free pickup.
- **What was tried:** Steps already taken so they are not repeated.
- **Open questions:** What the user still wants answered.

A short summary of the chat can travel with the packet. The named fields matter more because the new agent and code can check them. The user should also see a short line saying who is taking over. Some frameworks pass the whole chat history to the new agent by default. That avoids repeats but it also carries private details and noise. A filter that keeps only what the new agent needs is often the better choice.

> **Golden Rule**
> 
> Carry every promise in the handoff packet as its own field. A promise made by one agent must be kept by the next.

---

## 5. Preventing Handoff Loops

Loops happen when each agent's rules point to the other for some part of a question.

![The sales agent hands off to the service agent when a message mentions battery. The service agent hands back to sales when it mentions warranty. A guard blocks the hand back so service answers](../images/aad-agent-handoffs/loop.png)

*A question that touches both agents' rules bounces until a guard stops it.*

- **No instant hand back:** An agent cannot return the user to the agent that just handed over unless something new was learned.
- **Limit handoffs per question:** After two the current agent must answer or call a person.
- **Give agents the tools to finish:** The service agent can read the warranty policy instead of sending warranty questions away.
- **Log every handoff:** Loops are easy to spot in a log of who passed what to whom.

---

## 6. Run Handoffs in Python

This example hands a battery complaint to a service agent twice. First with no packet and then with a packet. It then routes a warranty question with and without a loop guard. The packet builder and the routing are scripted stand ins for LLM decisions.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
MAX_BOUNCES = 8

CHAT = [
    ("user", "I bought the Volt S scooter last month and the battery drains in 30 km."),
    ("sales", "Sorry about that. Can you share the chassis number?"),
    ("user", "It is HS-77421."),
    ("sales", "Pickup from your home will be free because the scooter is under 3 months old."),
]


def llm_handoff_packet(chat):
    return {
        "reason": "battery fault needs service",
        "model": "Volt S",
        "chassis": "HS-77421",
        "problem": "battery drains in 30 km",
        "promised": "free pickup",
    }


def service_agent(packet):
    asks = [k for k in ("chassis", "problem") if k not in packet]
    pickup = "free" if packet.get("promised") == "free pickup" else "Rs 500"
    return asks, pickup


def llm_route(agent, message):
    if agent == "sales" and "battery" in message:
        return "service"
    if agent == "service" and "warranty" in message:
        return "sales"
    return agent


def route_message(message, guard):
    agent, previous, log = "sales", None, []
    for bounce in range(1, MAX_BOUNCES + 1):
        target = llm_route(agent, message)
        if target == agent:
            log.append(f"{agent} answers")
            return log
        if guard and target == previous:
            log.append(f"handoff to {target} blocked because {target} just handed it over")
            log.append(f"{agent} answers with the warranty tool")
            return log
        log.append(f"handoff {bounce}: {agent} -> {target}")
        previous, agent = agent, target
    log.append(f"still bouncing after {MAX_BOUNCES} handoffs")
    return log


print("== handoff with no packet")
asks, pickup = service_agent({})
print(f"  service agent asks again for: {', '.join(asks)}")
print(f"  pickup charge: {pickup}")
print()
print("== handoff with a packet")
packet = llm_handoff_packet(CHAT)
for k, v in packet.items():
    print(f"  {k:<9} {v}")
asks, pickup = service_agent(packet)
print(f"  service agent asks again for: {', '.join(asks) or 'nothing'}")
print(f"  pickup charge: {pickup}")
print()
question = "Is the battery covered by warranty?"
for name, guard in [("no loop guard", False), ("loop guard", True)]:
    print(f"== {name}: {question}")
    for line in route_message(question, guard):
        print(f"  {line}")
    print()
```

### 6.2 What You Will See

Save the file as scooter_handoff.py and run `python scooter_handoff.py`.

```text
== handoff with no packet
  service agent asks again for: chassis, problem
  pickup charge: Rs 500

== handoff with a packet
  reason    battery fault needs service
  model     Volt S
  chassis   HS-77421
  problem   battery drains in 30 km
  promised  free pickup
  service agent asks again for: nothing
  pickup charge: free

== no loop guard: Is the battery covered by warranty?
  handoff 1: sales -> service
  handoff 2: service -> sales
  handoff 3: sales -> service
  handoff 4: service -> sales
  handoff 5: sales -> service
  handoff 6: service -> sales
  handoff 7: sales -> service
  handoff 8: service -> sales
  still bouncing after 8 handoffs

== loop guard: Is the battery covered by warranty?
  handoff 1: sales -> service
  handoff to sales blocked because sales just handed it over
  service answers with the warranty tool
```

### 6.3 How the Code Works

1. **llm_handoff_packet.** The stand in for a model filling the packet from the chat.
2. **service_agent.** Asks for any fact missing from the packet and charges for pickup unless a free pickup was promised.
3. **llm_route.** The stand in routing rules. Sales sends battery questions to service and service sends warranty questions to sales.
4. **route_message.** Follows the handoffs. With the guard on it blocks any move back to the previous agent.

Look at the two handoffs. Without a packet the service agent asked for the chassis and the problem again and charged Rs 500. With a packet it asked nothing and kept the free pickup. Then look at the warranty question. With no guard it bounced eight times. With the guard it stopped at the first hand back.

### 6.4 Try These Changes Yourself

1. Remove the promised field from the packet and see the Rs 500 charge come back.
2. Add a billing agent and make warranty questions go there instead.
3. Change the guard so a hand back is allowed once if the packet gains a new fact.

---

## 7. Common Mistakes

Handoff mistakes are felt directly by users.

### 7.1 Mistakes Teams Make

- Handing off with no packet so the user repeats everything.
- Leaving promises out of the packet.
- Not telling the user that another agent is taking over.
- Letting agents hand users back and forth with no limit.
- Handing off when a delegation would keep the first agent in charge.
- Not logging handoffs so loops go unnoticed.

> **Golden Rule**
> 
> Block any instant return to the previous agent. That one rule stops most handoff loops.

---

## 8. Interview Questions

These questions check whether you can design handoffs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent handoff? | Passing the conversation to a new agent that takes over the work. |
| How is it different from delegation? | A handoff transfers ownership. Delegation keeps it. |
| What goes in a handoff packet? | Reason and key facts and promises and what was tried. |
| What is a warm handoff? | A handoff with a full packet and a note to the user. |
| How do you stop handoff loops? | Block instant hand backs and limit handoffs per question. |
| How do frameworks express handoffs? | As a transfer tool the model can call. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A handoff moves the conversation and its ownership to a new agent.
- Send a packet with facts and promises and what was tried.
- Tell the user who is taking over.
- Block instant hand backs and cap handoffs per question.
- Log every handoff.

### 9.2 What Comes Next

Packets and briefs are one way to share facts. The next lesson **Shared State vs Isolated State** compares a common store with keeping each agent's data apart.

