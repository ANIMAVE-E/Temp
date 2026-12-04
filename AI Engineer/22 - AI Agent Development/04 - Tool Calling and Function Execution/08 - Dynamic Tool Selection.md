# Dynamic Tool Selection

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-dynamic-tool-selection

Small agents send every tool to the model on every call. That stops working when the tool list grows. Each tool spec costs tokens on every call. A long list also makes the model more likely to pick a wrong tool that only looks related. Dynamic tool selection sends the model a short list of tools that fit the current request instead of the whole catalogue.

![All tools in the registry and the farmer's request go into a tool selector that scores every tool. The top four tools plus the core tools go to the model which sees only a short list](../images/aad-dynamic-tool-selection/overview.png)

*The registry keeps everything. The model sees only what fits this request.*

This lesson shows when to filter tools and how to build a simple selector that picks them for each request.

---

## 1. Understanding Dynamic Tool Selection

Dynamic selection is a filter that sits between the tool registry and the model.

### 1.1 Why a Long Tool List Hurts

Every spec in the list is sent with every model call so a long list adds cost and delay to every step. Accuracy also drops because many tools share words with the request. A spray question can look a little like a loan question to a model that has sixty choices.

### 1.2 What a Selector Does

A selector reads the request and scores each tool for how well it fits. It keeps the best few and adds a small set of core tools that every conversation needs. Only that short list goes to the model.

> 💡 **Think of It Like This**
> 
> Think of a busy farm supplies shop in Nashik with six hundred products on its shelves. A farmer walks in and says the grape leaves have white powder on them.
> 
> The shopkeeper does not carry every bottle to the counter. He asks a question or two and brings out three sprays that suit the problem. He always keeps the bill book on the counter whatever the farmer needs.
> 
> **The shelves are the tool registry. The three bottles on the counter are the selected tools. The bill book is a core tool that is always included.**

---

## 2. A Real Story: Sixty Tools in Spray Season

Agricultural businesses add tools for every service they offer. The list grows season after season.

### 2.1 The Setup

Snehal builds the agent for a farm supplies company near Nashik that serves grape and onion farmers. Over two years the agent gained sixty tools. They covered crop care and store stock and orders and soil tests and loans and subsidies and accounts and mandi rates.

### 2.2 What Went Wrong

Every model call carried all sixty tool specs. Replies became slow in spray season when thousands of farmers wrote in. Accuracy dropped as well. A farmer asking about mildew spray sometimes got a reply about crop loans because the model picked a loan tool by mistake.

### 2.3 A Short List per Request

Snehal added a tool selector. It scores every tool against the farmer's message and picks the best four. It always adds a tool that passes the farmer to a person. The model now sees about five tools on each call.

![Comparison of sending all 60 tools on every call which was slow and led to loan tools for spray questions against a short list per request with the top matching tools plus core tools](../images/aad-dynamic-tool-selection/selection-compare.png)

*The registry still holds every tool. The model only sees the ones that fit.*

> 💡 **Step by Step**
> 
> - A farmer writes that the grape vines have downy mildew spots and asks for a spray in stock at Niphad.
> - The selector takes the useful words from the message such as grape and mildew and spray and stock and Niphad.
> - It scores every tool by how many of those words appear in its name and description.
> - It keeps the top four which include `recommend_spray` and `check_stock` and `diagnose_crop_issue`.
> - It adds the core tool `handoff_to_human`.
> - The model receives five tool specs instead of sixty and picks the spray and stock tools.

---

## 3. Ways to Choose Tools

There are several ways to build a selector. Many systems combine them.

![Four ways to choose tools. By category where a router picks the area. By search that matches the request text. By stage with tools for this step only. And core tools that are always included shown in red](../images/aad-dynamic-tool-selection/strategies.png)

*Mix these methods. Core tools are always included whatever else is chosen.*

Here is when each one fits best.

- **By category:** A first small step decides the area such as crop care or orders and then loads that area's tools.
- **By search:** Match the request against tool names and descriptions. Real systems often search by meaning using embeddings. Some model providers now offer this as a built in feature. Anthropic's API for example has a tool search tool where you mark tools as deferred and the model loads only the ones its search finds.
- **By stage:** A checkout step only needs payment tools. A support step only needs lookup tools.
- **Core tools:** A few tools that every chat may need are always sent so the agent never gets stuck.

> **Golden Rule**
> 
> Always include a way to reach a person in every selection. If the selector misses the right tool the agent can still pass the farmer to a person.

---

## 4. Tuning the Selector

A selector is a balance between sending too few tools and too many.

| Setting | Too Low | Too High |
|---|---|---|
| Number of tools kept | The right tool may be left out | The list grows long again |
| Match score needed | Unrelated tools slip in | Good tools are dropped for small wording changes |
| Core tools | Agent can get stuck | Core list becomes a second catalogue |

A few extra tools in the list are fine. Missing the one tool that the request needs is much worse. When unsure keep one or two more.

There is one more cost to watch. Tool specs sit at the start of every request. Prompt caching only helps when that start is exactly the same as before. If the selector changes the list on every turn of a conversation the cache keeps missing and each call pays full price for the specs again. Where you can choose the tools once per conversation or per stage and keep the list stable until the topic really changes.

---

## 5. Build a Tool Selector in Python

Here is a simple version of Snehal's selector. A catalogue of twenty tools stands in for the sixty. It scores tools by shared words and keeps the top four and adds the core tool.

### 5.1 The Full Code

```python
import json
import re

TOOLS = {
    "diagnose_crop_issue": "Identify a likely crop disease or pest from symptoms such as spots or yellow leaves on vines or onion",
    "recommend_spray": "Suggest a fungicide or pesticide spray for a crop disease such as mildew with the dose per litre",
    "weather_advisory": "Spray and irrigation advice from the 5 day weather forecast for a village",
    "check_stock": "Check stock of a spray or seed or fertiliser at a store branch such as Niphad or Pimpalgaon",
    "reserve_product": "Hold a product at a store branch for pickup within 2 days",
    "product_price": "Price of a product with any scheme discount",
    "track_order": "Track when a delivery order such as drip irrigation pipes will arrive",
    "create_order": "Place a home delivery order for products",
    "cancel_order": "Cancel a delivery order that has not shipped",
    "book_soil_test": "Book a soil test for a field and crop on a chosen date",
    "list_lab_slots": "Show free soil testing slots at the lab for next week",
    "soil_report": "Read a finished soil test report with nutrient levels",
    "loan_eligibility": "Check whether a farmer can get a crop loan and how much",
    "apply_crop_loan": "Start a crop loan application with a partner bank",
    "subsidy_schemes": "List government subsidy schemes for drip irrigation and solar pumps",
    "register_farmer": "Register a new farmer with name and village and land size",
    "update_phone": "Change the phone number on a farmer account",
    "farmer_profile": "Show the farmer's land and crops and past orders",
    "mandi_rates": "Today's mandi rates for onion and grapes and tomato",
    "export_grape_rules": "Residue limits and rules for exporting grapes to Europe",
}
CORE = ["handoff_to_human"]
STOP = {"my", "the", "a", "and", "do", "you", "have", "it", "in", "for", "which", "should", "i", "use", "when", "will", "is", "of", "to", "next"}


def words(text):
    return {w for w in re.findall(r"[a-z]+", text.lower()) if w not in STOP}


def spec(name):
    description = TOOLS.get(name, "Pass the conversation to a person at the help desk")
    return {"name": name, "description": description,
            "input_schema": {"type": "object", "properties": {"query": {"type": "string"}}, "required": ["query"]}}


def tokens(specs):
    return len(json.dumps(specs)) // 4


def select(request, top_k=4):
    asked = words(request)
    scored = []
    for name, description in TOOLS.items():
        score = len(asked & words(name.replace("_", " ") + " " + description))
        if score:
            scored.append((score, name))
    scored.sort(key=lambda pair: (-pair[0], pair[1]))
    return [name for _, name in scored[:top_k]] + CORE


if __name__ == "__main__":
    all_specs = [spec(name) for name in list(TOOLS) + CORE]
    print(f"Sending every tool: {len(all_specs)} tools and about {tokens(all_specs)} tokens per call")
    print()
    for request in [
        "My grape vines have downy mildew spots. Which spray should I use and do you have it in stock in Niphad?",
        "Book a soil test for my onion field next week",
        "When will my drip irrigation order arrive?",
    ]:
        chosen = select(request)
        print(f"Farmer: {request}")
        print(f"  chosen: {chosen}")
        print(f"  about {tokens([spec(n) for n in chosen])} tokens of tool specs")
        print()
```

### 5.2 What You Will See

Save the file as `tool_selector.py` and run `python tool_selector.py`.

```text
Sending every tool: 21 tools and about 1105 tokens per call

Farmer: My grape vines have downy mildew spots. Which spray should I use and do you have it in stock in Niphad?
  chosen: ['check_stock', 'diagnose_crop_issue', 'recommend_spray', 'export_grape_rules', 'handoff_to_human']
  about 289 tokens of tool specs

Farmer: Book a soil test for my onion field next week
  chosen: ['book_soil_test', 'list_lab_slots', 'soil_report', 'diagnose_crop_issue', 'handoff_to_human']
  about 267 tokens of tool specs

Farmer: When will my drip irrigation order arrive?
  chosen: ['track_order', 'subsidy_schemes', 'cancel_order', 'create_order', 'handoff_to_human']
  about 255 tokens of tool specs
```

### 5.3 How the Code Works

1. **TOOLS.** Twenty tool names with their descriptions. The descriptions matter because the selector matches against them.
2. **words.** Turns text into a set of useful words and drops small words such as my and the.
3. **select.** Scores each tool by the number of shared words and picks the best four before adding the core tools.
4. **tokens.** A rough size of the specs so you can compare the full list with the short one.
5. **The results.** Each request gets its key tools plus a few extras. The full list is about four times bigger.

### 5.4 Try These Changes Yourself

1. Ask about loan eligibility and see the finance tools rise to the top.
2. Lower top_k to 2 and check whether any request loses the tool it needs.
3. Add a category to each tool and pick the category first before scoring.

---

## 6. Common Mistakes

Selection mistakes are quiet. The agent simply cannot do something because its tool was never shown.

### 6.1 Mistakes Teams Make

- Sending every tool on every call long after the list has grown.
- Keeping so few tools that the right one is often left out.
- Forgetting the tool that reaches a person so the agent gets stuck.
- Writing short descriptions that a search based selector cannot match.
- Never logging which tools were offered so missed tools go unnoticed.

> **Golden Rule**
> 
> Log the tools offered on every call. When a request fails you can see at once whether the right tool was even on the list.

---

## 7. Interview Questions

Questions about large tool sets are common for senior agent roles.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not send every tool on every call? | It costs tokens on every call and makes wrong picks more likely. |
| What is dynamic tool selection? | Choosing a short list of tools that fit the current request before calling the model. |
| What are common ways to select tools? | By category and by search and by stage plus a few core tools. |
| What are core tools? | Tools that are always sent such as hand over to a person. |
| Is it worse to send too many or too few? | Too few is worse because the needed tool may be missing. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Long tool lists cost tokens and cause wrong picks.
- A selector sends a short list that fits the request.
- Choose by category or search or stage.
- Always include core tools such as hand over.
- Keep a little extra rather than miss the needed tool.
- Keep the selected list stable within a conversation so prompt caching keeps working.
- Log which tools were offered on every call.

### 8.2 What Comes Next

Once the right tools are chosen they often need to run one after another. In the next lesson **Sequential Tool Execution** you will chain tools where each result feeds the next.

