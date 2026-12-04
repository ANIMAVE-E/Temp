# Routing Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-routing-pattern

A helpline gets very different kinds of messages. Some want a price. Some want to place an order. A few are emergencies that cannot wait a minute. One agent with one prompt and every tool tries to be good at all of them and ends up average at each. The Routing pattern first works out what kind of request has arrived. It then sends the request to a handler built only for that kind.

![A farmer message is first checked for emergency words. If found the vet on call is phoned at once. If not a router picks a route. The routes are a disease handler and a feed order handler and a price handler. A low confidence result asks the farmer one question](../images/aad-routing-pattern/overview.png)

*Emergency rules run first. Everything else is sorted by the router and sent to its own handler.*

This lesson explains how a router decides and why safety rules must run before it. You will see how confidence decides between handling a message and asking a question. You will also build a router in Python and compare its cost with one big agent handling everything.

---

## 1. Understanding Routing

Routing splits one hard job into a cheap decision followed by a focused one.

- **Router:** The part that reads a request and picks where it goes. It can be rules or a small model or both.
- **Route:** One kind of request such as disease or feed order or price.
- **Handler:** The agent or workflow for one route. It has its own prompt and tools and model.
- **Confidence:** How sure the router is about its choice. Low confidence should not be acted on blindly.
- **Fast path:** A rule that skips the router for urgent or risky requests.
- **Fallback:** Where a request goes when no route fits. Often a person.

> 💡 **Think of It Like This**
> 
> Think of the registration counter at the government hospital in Nellore. Hundreds of patients arrive every morning. The clerk asks one or two questions and sends each person to the right department. Skin problems go to dermatology and a child with fever goes to paediatrics.
> 
> A man clutching his chest does not stand in the line at all. A guard takes him straight to emergency. If a patient's problem is unclear the clerk asks one more question before writing the slip.
> 
> **The clerk is the router. Each department is a handler. The guard who takes chest pain straight in is the fast path. The extra question is what a router does when confidence is low.**

---

## 2. A Real Story: The Message That Waited Six Hours

The coast around Nellore has thousands of shrimp ponds. A disease or a drop in oxygen can kill a pond's whole crop in hours.

### 2.1 The Setup

Srinivas Reddy runs the WhatsApp helpline of an aqua farmers' cooperative near Nellore. About 1,500 messages come in each day. Most are about feed orders and market prices. Some report sick shrimp. A few each month report shrimp dying in large numbers.

### 2.2 What Went Wrong

The first agent was one large model with every tool and one long prompt. A farmer wrote at 6 AM that hundreds of shrimp were floating dead. The agent replied with general tips on water quality and asked for photos. The vet saw the case only at noon and two tonnes of shrimp were lost. The same agent used the costly model to answer simple price questions all day.

### 2.3 Rules First and Then a Router

The team rebuilt the helpline in two layers. A short list of emergency phrases is checked by code before any other step. Every other message goes to a small and cheap router. It picks one of three handlers or asks a question when it is unsure.

![Helpline chat. A 6:05 AM message about shrimp floating dead matches the emergency rule and the vet is phoned at once. A price question is routed to the price handler with full confidence. A message about finished feed and weak red shrimp gets one clarifying question](../images/aad-routing-pattern/helpline-chat.png)

*The emergency never reaches the router. The unclear message gets a question instead of a guess.*

> 💡 **Step by Step**
> 
> - A message arrives and code checks it for emergency phrases such as floating dead.
> - A match phones the vet on call at once and tells the farmer help is coming.
> - Without a match the router scores the message against each route.
> - A clear winner with confidence of 0.7 or more goes to that route's handler.
> - A close call between two routes gets one short question back to the farmer.
> - A message that fits no route goes to the office team.

---

## 3. Why Route at All

Routing adds a step so it needs to earn its place. It does that in five ways.

| Point | One Agent for Everything | Router and Handlers |
|---|---|---|
| Prompt | One long prompt that covers every case | A short focused prompt per handler |
| Model cost | The large model for every message | Large model only where it is needed |
| Urgent cases | Wait in the same queue as price questions | Caught by rules before the router |
| Tools | Every tool offered every time | Only the tools each route needs |
| Improving one area | A change for disease can break orders | Each handler changes on its own |

Fewer tools per handler also means fewer wrong tool calls. The price handler cannot place an order by mistake because it has no order tool.

> **Golden Rule**
> 
> Check for urgent and risky requests with plain rules before any model sees the message.

---

## 4. Building the Router

A router does not need to be clever. It needs to be fast and cheap and honest about when it is unsure.

- **Rules:** Keywords and patterns. Exact and free. Best for emergencies and for clear cases like order numbers.
- **Small model classifier:** A cheap model asked to pick one route from a fixed list and give a confidence. Handles varied wording.
- **Similarity search:** Compare the message with labelled examples of each route and pick the closest. Easy to improve by adding examples.
- **Mixed:** Rules for the fast path and a model for the rest. Most real routers work this way.

Confidence decides what happens after the scores come back.

![Route scores are checked. If no route matched the message gets a general reply or goes to a person. If the top route has confidence of 0.7 or more it goes to that handler. Otherwise the router asks one clarifying question](../images/aad-routing-pattern/confidence.png)

*Act on a clear winner. Ask when two routes are close. Hand over when nothing fits.*

The threshold is a choice you tune. Set it too low and messages land in the wrong handler. Set it too high and farmers get asked questions all day. Start around 0.7 and adjust after reading real misroutes.

Be careful with where the confidence number comes from. A score that a language model writes about itself is often poorly calibrated. It may say 0.9 and still be wrong one time in four. Scores from a trained classifier or from similarity to labelled examples are usually more trustworthy. Whichever you use check the threshold against logged messages where you know the right route.

> **Golden Rule**
> 
> A router that is unsure should ask one short question. A wrong route costs more than one extra message.

---

## 5. Designing the Handlers

Each handler is a small agent with exactly what its route needs. Here is how the four Nellore handlers differ.

| Handler | Model | Tools | Hands Over When |
|---|---|---|---|
| Emergency | None. A phone call | Vet on call roster | Always and at once |
| Disease | Large model with the vet guide | Photo upload and pond history | Symptoms match a notifiable disease |
| Feed order | Small model | Stock check and order placing | The amount is far above the usual |
| Price | Small model | Daily market price feed | The farmer asks for a forward contract |

Log the route and confidence for every message. Read a sample each week. Misroutes show where to add rules or examples.

---

## 6. Build a Router in Python

This example routes six farmer messages. Simple keyword scores stand in for a small classifier model. The emergency rule and the confidence threshold work exactly as described.

### 6.1 The Full Code

```python
import re

EMERGENCY = ["floating dead", "dying", "dead since", "mass death"]

ROUTES = {
    "disease": ["white", "spots", "sick", "weak", "red", "eating less"],
    "feed_order": ["feed", "bags", "order", "delivered"],
    "price": ["rate", "price", "count"],
}

HANDLERS = {
    "emergency": ("Vet on call phoned now", 0.00),
    "disease": ("Big model with the vet guide and photo tool", 1.20),
    "feed_order": ("Small model with the order tool", 0.10),
    "price": ("Small model with the market price tool", 0.05),
    "clarify": ("Ask one question to pick the route", 0.00),
    "general": ("Office team reply within the day", 0.00),
}

ROUTER_COST = 0.02
ONE_BIG_AGENT_COST = 1.20
THRESHOLD = 0.7

MESSAGES = [
    "Shrimp in pond 3 have white spots on the shell and are eating less",
    "Need 40 bags of grower feed 2 mm delivered to Thotapalli",
    "What is today's rate for 30 count vannamei at Nellore",
    "Hundreds of shrimp floating dead since morning in pond 2",
    "Feed is finished and shrimp look weak and red",
    "Can you tell me about the subsidy for aerators",
]


def has(text, phrase):
    return re.search(rf"\b{re.escape(phrase)}\b", text) is not None


def route(message):
    low = message.lower()
    if any(has(low, p) for p in EMERGENCY):
        return "emergency", 1.0
    scores = {name: sum(has(low, w) for w in words) for name, words in ROUTES.items()}
    total = sum(scores.values())
    if total == 0:
        return "general", 0.0
    best = max(scores, key=scores.get)
    confidence = scores[best] / total
    if confidence < THRESHOLD:
        return "clarify", confidence
    return best, confidence


routed_cost = 0.0
for msg in MESSAGES:
    name, confidence = route(msg)
    handler, cost = HANDLERS[name]
    routed_cost += ROUTER_COST + cost
    print(f"{msg}")
    print(f"  route {name:<10} confidence {confidence:.2f}  {handler}")

single_cost = ONE_BIG_AGENT_COST * len(MESSAGES)
print(f"\nCost for {len(MESSAGES)} messages: routed Rs {routed_cost:.2f}  one big agent Rs {single_cost:.2f}")
print(f"At 1500 messages a day: routed about Rs {routed_cost / len(MESSAGES) * 1500:.0f}  one big agent Rs {ONE_BIG_AGENT_COST * 1500:.0f}")
```

### 6.2 What You Will See

Save the file as `aqua_router.py` and run `python aqua_router.py`.

```text
Shrimp in pond 3 have white spots on the shell and are eating less
  route disease    confidence 1.00  Big model with the vet guide and photo tool
Need 40 bags of grower feed 2 mm delivered to Thotapalli
  route feed_order confidence 1.00  Small model with the order tool
What is today's rate for 30 count vannamei at Nellore
  route price      confidence 1.00  Small model with the market price tool
Hundreds of shrimp floating dead since morning in pond 2
  route emergency  confidence 1.00  Vet on call phoned now
Feed is finished and shrimp look weak and red
  route clarify    confidence 0.67  Ask one question to pick the route
Can you tell me about the subsidy for aerators
  route general    confidence 0.00  Office team reply within the day

Cost for 6 messages: routed Rs 1.47  one big agent Rs 7.20
At 1500 messages a day: routed about Rs 368  one big agent Rs 1800
```

### 6.3 How the Code Works

1. **EMERGENCY.** Phrases that skip the router and phone the vet. They are checked first.
2. **ROUTES.** Words that point to each route. A real system would use a small model or labelled examples here.
3. **HANDLERS.** Names each handler and its cost per message in rupees. Only the disease handler uses the large model.
4. **has.** Matches a whole word or phrase so that red does not match inside another word such as bred.
5. **route.** Scores each route and divides the top score by the total to get a confidence. Below 0.7 it asks a question. With no matches it goes to the office team.
6. **The cost lines.** Add the router cost to each handler cost and compare the total with sending every message to one large model.

### 6.4 Try These Changes Yourself

1. Lower `THRESHOLD` to 0.6 and see the weak and red message go straight to the disease handler.
2. Add a message that says shrimp are dying and check it reaches the vet without touching the router.
3. Add a route for subsidy questions with its own words and handler.

### 6.5 Swapping in a Small Model Router

Keyword scores break as soon as farmers use new words. In production the `route` function is usually a small and cheap model that must answer in a fixed format. The sketch below uses the OpenAI Responses API with a Pydantic schema. The `Literal` type means the model can only return one of the allowed route names. The emergency rule still runs in plain code before this function is ever called.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel, Field

ROUTER_MODEL = "gpt-5-mini"
THRESHOLD = 0.7


class RouteChoice(BaseModel):
    route: Literal["disease", "feed_order", "price", "none"]
    confidence: float = Field(ge=0, le=1)
    question: str = Field(description="One short question to ask if unsure. Empty if sure.")


INSTRUCTIONS = (
    "You sort WhatsApp messages from shrimp farmers. "
    "Pick disease for sick or weak shrimp. Pick feed_order for buying feed. "
    "Pick price for market rates. Pick none if nothing fits. "
    "Give a confidence from 0 to 1 and a short question if two routes are close."
)

client = OpenAI()


def llm_route(message):
    response = client.responses.parse(
        model=ROUTER_MODEL,
        instructions=INSTRUCTIONS,
        input=message,
        text_format=RouteChoice,
    )
    choice = response.output_parsed
    if choice.route == "none":
        return "general", choice
    if choice.confidence < THRESHOLD:
        return "clarify", choice
    return choice.route, choice


if __name__ == "__main__":
    name, choice = llm_route("Feed is finished and shrimp look weak and red")
    print(name, choice)
```

This needs an `OPENAI_API_KEY` and costs a few paise per message. Any small model that supports structured output works. The route names and the threshold stay the same as in the keyword version so the rest of the program does not change.

---

## 7. Common Mistakes

Routing mistakes usually show up as the wrong handler answering with full confidence.

### 7.1 Mistakes Teams Make

- Letting urgent messages wait for the model based router.
- Acting on low confidence instead of asking one question.
- Having no fallback so odd messages get forced into the nearest route.
- Giving every handler every tool which removes much of the benefit.
- Using a large model as the router when a small one does the job.
- Never reviewing misroutes so the same mistakes repeat for months.

> **Golden Rule**
> 
> Every router needs a fallback for requests that fit no route. Never force a message into the nearest handler.

---

## 8. Interview Questions

These questions test whether you can design routing that is cheap and safe.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the Routing pattern? | Classify each request first and send it to a handler built for that kind. |
| Why not one agent for everything? | Long prompts and every tool and the large model on every request. Quality and cost both suffer. |
| Where should emergency checks run? | In plain rules before the router so they never wait. |
| What should happen on low confidence? | Ask one clarifying question or send to a person. |
| How can a router be built? | Rules or a small classifier model or similarity to labelled examples. Often a mix. |
| How do you improve a router? | Log route and confidence and review misroutes regularly. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Routing picks the kind of request first and then a focused handler deals with it.
- Urgent and risky requests are caught by rules before any model.
- A clear winner goes to its handler and a close call gets one question.
- Each handler has only the prompt and tools and model its route needs.
- Review logged routes to find and fix misroutes.

### 9.2 What Comes Next

Handlers often need exact numbers and fresh facts. The next lesson **Tool-Augmented Reasoning** shows why an agent should hand maths and lookups to tools instead of working them out in its head.

