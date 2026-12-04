# Router Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-router-pattern

Many agents start as one big agent with one long prompt and every tool attached. It handles water bills and property tax and certificates and complaints. As topics grow the prompt grows. The model starts mixing up instructions and picking the wrong tool. Every request pays for the whole prompt even when it needs a small part of it. **The router pattern** splits this into a small router and several focused specialists. The router reads the request and decides which kind it is. It sends the request to one specialist with its own short prompt and its own few tools. When the router is unsure it asks the user a question instead of guessing.

![A citizen request goes to a router that classifies it. It goes to the water agent or the property tax agent or the certificate agent. When unsure the router asks a question back](../images/aad-router-pattern/overview.png)

*One decision at the door and focused work inside.*

This lesson covers the parts of a router and how routers decide. It also covers when routing helps and when it does not. A Python example then routes twelve municipal requests and compares prompt size with one big agent.

---

## 1. Understanding the Router Pattern

These words describe an agent that sends work to the right place.

- **Router:** A component that picks which handler should take a request.
- **Route:** One path a request can take such as water or tax.
- **Specialist:** A handler with a focused prompt and a small set of tools.
- **Confidence:** How sure the router is about its choice.
- **Fallback route:** Where requests go when no route fits well.
- **Misroute:** A request sent to the wrong specialist.

> 💡 **Think of It Like This**
> 
> Think of the front desk at the municipal office in Nabha. A clerk listens to each visitor for a moment and points to a counter. Water bills go to counter one and house tax to counter two and certificates to counter three.
> 
> When a visitor says only I need help with a payment the clerk asks which payment. Nobody at counter two needs to know the rules for birth certificates.
> 
> **The front desk clerk is the router. Each counter is a specialist. The question back is the fallback route.**

---

## 2. A Real Story: One Desk for Everything

Nabha is an old princely town in Patiala district of Punjab. Its fort and its grain market draw people from nearby villages.

### 2.1 The Setup

The Nabha municipal council ran a chat agent for citizens. It answered water and property tax and certificate and civic complaint questions. Executive officer Gurpreet Sidhu wanted fewer people waiting at the office. Developer Simran Dhillon kept adding instructions and tools to one agent as new services came online.

### 2.2 What Went Wrong

After six months the prompt was thousands of tokens long with four tools. The model sometimes called the water bill tool for a house tax question. Replies slowed down and the monthly model bill kept climbing because every message carried the full prompt.

A simple certificate status check cost as much as a long tax question.

![One agent had every prompt and tool. It picked the wrong tool for tax. A huge prompt went with every call. Replies were slow and the bill was big](../images/aad-router-pattern/bloated.png)

*One agent doing everything did each job worse.*

### 2.3 Adding a Router

Simran split the agent into a router and four specialists.

> 💡 **Step by Step**
> 
> - Each service got its own specialist with a short prompt and one tool.
> - A small router read each message and picked a route.
> - The router scored how sure it was about the choice.
> - Below a set score it asked the citizen a short question.
> - Every route choice was logged with its score.
> - Wrong routes found in the logs were used to improve the router.

---

## 3. Parts of a Router

A router is a small decision with a few supporting pieces.

![Classify the request. Check the confidence. Send it to one specialist. Log the route choice. Use a fallback when unsure](../images/aad-router-pattern/parts.png)

*Small steps around one decision.*

| Part | What It Does |
|---|---|
| Classifier | Turns a request into a route name |
| Threshold | Sets how sure the router must be |
| Specialists | Do the real work with focused prompts |
| Fallback | Asks a question or sends to a general handler |
| Route log | Records choices so misroutes can be found |

> **Golden Rule**
> 
> Always give the router a way to say it is not sure. A forced choice on an unclear request sends it to the wrong specialist with full confidence.

---

## 4. How Routers Decide

There are several ways to build the classifier.

| Method | Good For | Watch Out For |
|---|---|---|
| Keyword rules | Few clear routes | New wording breaks them |
| Small model call | Free text in many styles | Adds a little time and cost |
| Embedding match | Many routes with examples | Needs good example sets |
| Trained classifier | High volume and stable routes | Needs labelled data |

### 4.1 A Model Based Router

In production the classifier is often one call to a small fast model with structured output. The model must return one name from a fixed list so the code can never receive a route that does not exist. Give it an explicit `unclear` choice. That works better than asking the model for a confidence number because self reported scores from a language model are often poorly calibrated.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

Route = Literal["water", "property", "certificate", "complaint", "unclear"]


class RouteChoice(BaseModel):
    route: Route
    reason: str


ROUTER_PROMPT = (
    "You route messages for a municipal help desk. "
    "Pick water for water supply and water bills. "
    "Pick property for house tax and plot tax. "
    "Pick certificate for birth and death certificates. "
    "Pick complaint for garbage and drains and streetlights and potholes. "
    "Pick unclear if the message could fit more than one route or none."
)

client = OpenAI()


def route_message(text: str) -> RouteChoice:
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=ROUTER_PROMPT,
        input=text,
        text_format=RouteChoice,
    )
    return response.output_parsed


if __name__ == "__main__":
    choice = route_message("Drain overflowing and water entering houses")
    print(choice.route, "-", choice.reason)
```

This code uses the OpenAI Python SDK and needs an `OPENAI_API_KEY`. Swap the model name for any small model your account offers. The `Literal` type limits the answer to five names and `output_parsed` returns a checked `RouteChoice` object. If the route is `unclear` your code asks the citizen a question instead of calling a specialist.

Graph frameworks express the same idea as a conditional edge. In LangGraph you add a router function with `add_conditional_edges`. It reads the state and returns the name of the next node so each specialist becomes its own node in the graph.

---

## 5. When Routing Helps

Routing is not always worth it.

- **Use it when:** Requests fall into clear groups that need different prompts or tools.
- **Use it when:** One prompt has grown too long and mixes up instructions.
- **Skip it when:** There are only one or two kinds of request.
- **Skip it when:** Most requests need several specialists at once.
- **Measure it:** Track route accuracy and cost per request before and after.

---

## 6. A Router in Python

This example routes twelve citizen requests to water or property or certificate or complaint specialists. A keyword scorer stands in for a small model and gives each route a score. Requests below a confidence of 0.6 go to a clarify route. The code then compares prompt tokens with one big agent that carries every prompt.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Token counts are made up figures for comparison.

```python
ROUTES = {
    "water": {"words": ["water", "tap", "pipeline", "supply"], "prompt_tokens": 600, "tools": ["water_bill_lookup"]},
    "property": {"words": ["property", "house tax", "plot", "tax"], "prompt_tokens": 700, "tools": ["tax_lookup"]},
    "certificate": {"words": ["birth", "death", "certificate"], "prompt_tokens": 500, "tools": ["certificate_status"]},
    "complaint": {"words": ["garbage", "streetlight", "drain", "pothole"], "prompt_tokens": 550, "tools": ["file_complaint"]},
}
GENERALIST_PROMPT = sum(r["prompt_tokens"] for r in ROUTES.values()) + 900
THRESHOLD = 0.6

REQUESTS = [
    ("No water in our tap since Monday", "water"),
    ("How much house tax do I owe for plot 14", "property"),
    ("Status of birth certificate for my daughter", "certificate"),
    ("Streetlight near the fort is broken", "complaint"),
    ("Water bill shows double amount", "water"),
    ("Garbage not collected in ward 6", "complaint"),
    ("Death certificate for my father", "certificate"),
    ("Property tax receipt lost", "property"),
    ("Drain overflowing and water entering houses", "complaint"),
    ("I need help with my payment", None),
    ("Pothole outside the school", "complaint"),
    ("Pipeline leak on Patiala road", "water"),
]


def classify(text):
    text = text.lower()
    scores = {name: sum(w in text for w in r["words"]) for name, r in ROUTES.items()}
    total = sum(scores.values())
    if total == 0:
        return None, 0.0
    best = max(scores, key=scores.get)
    return best, scores[best] / total


def router(text):
    route, confidence = classify(text)
    if route is None or confidence < THRESHOLD:
        return "clarify", confidence, 120
    return route, confidence, 150 + ROUTES[route]["prompt_tokens"]


def main():
    print(f"{'request':<46} {'route':<12} conf")
    correct = 0
    wrong = 0
    clarified = 0
    routed_tokens = 0
    for text, label in REQUESTS:
        route, conf, tokens = router(text)
        routed_tokens += tokens
        mark = ""
        if route == "clarify":
            clarified += 1
        elif route == label:
            correct += 1
        else:
            wrong += 1
            mark = "  <- wrong"
        print(f"{text:<46} {route:<12} {conf:.2f}{mark}")
    print()
    n = len(REQUESTS)
    print(f"routed correctly {correct}/{n}  misrouted {wrong}  sent to clarify {clarified}")
    print(f"prompt tokens with router         {routed_tokens}")
    print(f"prompt tokens with one big agent {GENERALIST_PROMPT * n}")
    print(f"tools offered per request: router 1  one big agent {sum(len(r['tools']) for r in ROUTES.values())}")


main()
```

### 6.2 What You Will See

Save the file as router.py and run `python router.py`.

```text
request                                        route        conf
No water in our tap since Monday               water        1.00
How much house tax do I owe for plot 14        property     1.00
Status of birth certificate for my daughter    certificate  1.00
Streetlight near the fort is broken            complaint    1.00
Water bill shows double amount                 water        1.00
Garbage not collected in ward 6                complaint    1.00
Death certificate for my father                certificate  1.00
Property tax receipt lost                      property     1.00
Drain overflowing and water entering houses    clarify      0.50
I need help with my payment                    clarify      0.00
Pothole outside the school                     complaint    1.00
Pipeline leak on Patiala road                  water        1.00

routed correctly 10/12  misrouted 0  sent to clarify 2
prompt tokens with router         7590
prompt tokens with one big agent 39000
tools offered per request: router 1  one big agent 4
```

### 6.3 How the Code Works

1. **ROUTES.** Each route has trigger words and its prompt size and its tool.
2. **classify.** Scores each route and returns the best one with its share of the score.
3. **router.** Sends to clarify when no route fits or confidence is low.
4. **REQUESTS.** Twelve messages with the route a person would pick.
5. **main.** Prints each choice and compares token totals.

Look at the drain request. It mentions both drain and water so confidence is only 0.50 and the router asks a question back. The payment message matches nothing and also goes to clarify. The score line keeps these two apart from correct routes. Ten requests were routed correctly and none were misrouted. A clarify is a cost to the citizen so count it separately instead of calling it a success. Routed requests used about 7,600 prompt tokens in total while one big agent would use 39,000. Each specialist also saw one tool instead of four.

### 6.4 Try These Changes Yourself

1. Lower THRESHOLD to 0.4 and see where the drain request goes.
2. Add a trade licence route with its own words.
3. Count misroutes when you remove the word tax from property.

---

## 7. Common Mistakes

These mistakes make routers worse than one agent.

### 7.1 Mistakes Teams Make

- No fallback so every request is forced into a route.
- Too many tiny routes that overlap.
- Never checking how often the router is wrong.
- Specialists that cannot hand a request back.
- Using a large slow model just to route.
- Routing when most requests need several specialists together.

> **Golden Rule**
> 
> Log every route choice with its confidence. Misroutes are invisible unless you can look back at what the router decided.

---

## 8. Interview Questions

These questions check whether you understand the router pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a router do? | Picks which specialist should handle a request. |
| Why split one agent into routes? | Shorter prompts and fewer tools mean fewer mistakes and lower cost. |
| What happens when the router is unsure? | It asks a question or uses a fallback route. |
| Name two ways to build a router. | Keyword rules and a small model call. |
| When should you skip routing? | When there are few kinds of request or most need many specialists. |
| How do you find misroutes? | Log route choices and review them. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A router sends each request to one specialist.
- Specialists keep prompts short and tools few.
- Low confidence goes to a fallback.
- Log choices and measure accuracy.
- Route only when request groups are clear.

### 9.2 What Comes Next

Some tasks need a manager that keeps checking workers. The next lesson **Supervisor Pattern** covers an agent that directs and reviews other agents.

