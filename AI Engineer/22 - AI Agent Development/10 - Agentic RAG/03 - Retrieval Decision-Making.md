# Retrieval Decision-Making

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-retrieval-decision-making

The first decision in agentic RAG comes before any search. What does this question actually need? Some questions need no search because the model already knows the answer. Others need your documents. A few need a live system because the fact changes every hour. And arithmetic needs a calculator and not a search at all. **Retrieval decision making** is the step where the agent picks the right source for each question. Sending everything to one search index is one of the most common mistakes in RAG systems.

![A retrieval decision. A staff question meets the question of what the answer needs. It can go to no search for general knowledge or the catalogue for product specs or policy documents for rules or the orders system for live status or the calculator for arithmetic](../images/aad-retrieval-decision-making/overview.png)

*One question and five possible sources. Picking the right one matters more than searching well in the wrong one.*

This lesson shows how to map where your facts live and how to describe each source so the agent can choose. You will also learn when the agent should stop looking. A Python example then answers five staff questions with an agent that decides. It compares that with a build that searches one big index every time.

---

## 1. Understanding Retrieval Decisions

These words describe the decision the agent makes.

- **Information need:** The kind of fact a question requires such as a rule or a live status or a number.
- **Source:** A place that holds facts. A document index or a database or an API or a calculator.
- **Knowledge boundary:** The line between what the model already knows and what only your systems know.
- **Source routing:** Sending a question to the source that holds its answer.
- **Tool description:** A short note telling the agent what a source covers and where its limits are.
- **Stopping rule:** When the agent has enough evidence or has tried enough sources.

> 💡 **Think of It Like This**
> 
> Think of the owner of a sweet shop in Howrah. A customer asks the price of rosogolla and he answers from memory. Another asks whether today's mishti doi is set and he calls out to the kitchen.
> 
> Someone asks whether he delivers to Salt Lake and he checks the delivery card pinned near the counter. For the total on three kilos at Rs 400 a kilo he works it out in his head. He never opens the recipe book to answer any of these.
> 
> **His memory is model knowledge. The kitchen is a live system. The delivery card is your documents. Working out the total is the calculator.**

---

## 2. A Real Story: The Order That Was Already Delivered

The jute mills of Howrah along the Hooghly have made sacks and bags for over a century. Many small firms there now export jute shopping bags.

### 2.1 The Setup

A jute bag wholesaler in Howrah gave its sales staff a WhatsApp assistant. Owner Debashis Saha wanted staff to answer buyers without calling the office. Developer Moumita Das put everything into one search index. That meant the product catalogue and the policy notes and two years of order emails. Every question searched that index and the model answered from the top match.

### 2.2 What Went Wrong

A buyer in Bengaluru asked whether order 4471 had been delivered. The index found an old email that said the order was shipped on 3 March. So the assistant said it was on the way. In fact it had been delivered on 6 March. The buyer filed a missing parcel complaint with the courier and held the payment for a week.

Other answers went wrong quietly. A salesman asked for the total on 250 bags at Rs 38. The assistant replied with the return policy because the words matched best. A trainee asked what plant jute comes from and got the size of a shopping bag.

### 2.3 Adding a Decision Step

Moumita kept the index for documents and added a decision before every search.

> 💡 **Step by Step**
> 
> - The team listed every kind of question staff asked and where its answer really lived.
> - Order status moved out of the index. A tool now reads it live from the order system.
> - The catalogue and the policy notes became two separate search tools with clear descriptions.
> - Totals and discounts went to a small calculator tool.
> - General questions about jute are answered by the model with no search.
> - Old order emails were removed from the index so they can never answer a status question again.

---

## 3. Where Facts Live

Before an agent can choose a source you have to know where each kind of fact lives. A simple map helps.

![Three places facts live with the tool for each. Model knowledge holds general facts that change rarely and needs no search. Your documents hold rules and specs that change monthly and need document search. Live systems hold orders and stock that change every minute and need a live API call](../images/aad-retrieval-decision-making/where-facts-live.png)

*Facts get more private and more current from left to right. Each place needs its own tool.*

| Kind of Fact | Where It Lives | How Often It Changes | Right Tool |
|---|---|---|---|
| What jute is made from | Model knowledge | Almost never | No search |
| Size of bag JB-14 | Catalogue | When a product changes | Catalogue search |
| Return rules | Policy notes | A few times a year | Policy search |
| Status of order 4471 | Order system | Every few hours | Live API call |
| Total for 250 bags | The question itself | Never stored | Calculator |

> **Golden Rule**
> 
> Never put fast changing facts like order status or stock into a document index. An index holds a snapshot and a snapshot of live data is wrong by tomorrow.

---

## 4. Describing Sources So the Agent Can Choose

The agent picks a source by reading its description. A good description says what the source holds and also what it does not hold.

```python
TOOLS = [
    {"name": "search_catalogue",
     "description": "Product sizes and materials by product code such as JB-14. Not prices or stock.",
     "parameters": {"type": "object",
                    "properties": {"code": {"type": "string", "description": "Product code such as JB-14"}},
                    "required": ["code"]}},
    {"name": "search_policies",
     "description": "Rules on returns and advances and delivery. Not the status of any order.",
     "parameters": {"type": "object",
                    "properties": {"query": {"type": "string"}},
                    "required": ["query"]}},
    {"name": "get_order_status",
     "description": "Live status of one order by its four digit number. Always current.",
     "parameters": {"type": "object",
                    "properties": {"order_id": {"type": "string", "pattern": "^[0-9]{4}$"}},
                    "required": ["order_id"]}},
    {"name": "calculate",
     "description": "Arithmetic on numbers already in the question such as totals and discounts.",
     "parameters": {"type": "object",
                    "properties": {"expression": {"type": "string", "description": "For example 250 * 38"}},
                    "required": ["expression"]}},
]

for tool in TOOLS:
    print(f"{tool['name']:<18} needs {tool['parameters']['required']}")
```

Each entry has a name and a description and a JSON Schema for its arguments. This is the shape every major tool calling API expects. OpenAI and Anthropic and Gemini wrap it slightly differently but the three parts are the same. Running the file prints each tool with the argument it needs.

```text
search_catalogue   needs ['code']
search_policies    needs ['query']
get_order_status   needs ['order_id']
calculate          needs ['expression']
```

- **Say what is inside:** Product sizes and materials by code.
- **Say what is not inside:** Not prices or stock. This stops the agent from searching the wrong place.
- **Say how fresh it is:** Always current tells the agent this source beats any document for status.
- **Keep sources separate:** One tool per kind of fact is easier to choose between than one big index.

In a real build the retrieval decision is simply the model's tool call. You send the question with this tool list and leave tool choice on auto. The model either answers directly or returns the name of one tool with its arguments. That is why the descriptions matter so much. They are the only thing the model reads when it picks a source.

---

## 5. Deciding When to Stop

Some questions need more than one source. The agent needs a rule for when it has enough.

![A stopping loop. The agent picks a source and fetches. It asks whether it has enough to answer. A yes leads to an answer with the source. A no with fewer than 3 sources used leads to another source. A no after 3 sources leads to saying what is missing](../images/aad-retrieval-decision-making/enough.png)

*The agent keeps looking only while it is short of evidence and under its limit.*

- **Enough evidence:** Every part of the question is covered by a fetched fact.
- **A source limit:** Three sources is a sensible cap for most staff questions.
- **Honest gaps:** When the limit is reached the agent says what it could not find instead of guessing.

---

## 6. Build a Retrieval Decision in Python

This example answers five staff questions two ways. One build searches a single index that mixes the catalogue and policies and old emails. The other lets the agent decide the source first. The decision step is a scripted stand in for an LLM so the code runs without an API key.

### 6.1 The Full Code

The code needs Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "an", "is", "what", "of", "for", "can", "at", "each", "does", "from", "come", "to", "order"}

CATALOGUE = {"JB-14": "Jute shopping bag JB-14 is 14 by 16 inches with a laminated inside.",
             "JB-20": "Jute shopping bag JB-20 is 18 by 20 inches with cotton handles."}
POLICY = ["Returns are accepted within 7 days only if the bags are unused and in the original carton.",
          "Orders above 1,000 bags need a 30 percent advance."]
OLD_EMAILS = ["Order 4471 has been shipped by road on 3 March."]
ORDERS_API = {"4471": "was delivered on 6 March", "4519": "is packed and leaves tomorrow"}

QUESTIONS = [
    ("Has order 4471 been delivered?", "delivered on 6 March"),
    ("What size is the JB-14 bag?", "14 by 16"),
    ("Can a customer return opened bags?", "unused"),
    ("What is the price of 250 bags at Rs 38 each?", "9,500"),
    ("What plant does jute come from?", "jute plant"),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def best(question, texts):
    return max(texts, key=lambda t: len(words(question) & words(t)))


def llm_decide(question):
    if m := re.search(r"order (\d{4})", question.lower()):
        return "orders_api", m.group(1), "an order number needs live status"
    if re.search(r"(\d+) bags at rs (\d+)", question.lower()):
        return "calculator", None, "this is arithmetic and not a lookup"
    if m := re.search(r"\b(JB-\d+)\b", question):
        return "catalogue", m.group(1), "a product code points to the catalogue"
    if re.search(r"\b(return|refund|advance|exchange)\b", question.lower()):
        return "policy_docs", None, "a rule question belongs in the policy documents"
    return "no_search", None, "general knowledge the model already has"


def run_source(source, key, question):
    if source == "orders_api":
        return f"Order {key} {ORDERS_API[key]}."
    if source == "calculator":
        n, price = map(int, re.search(r"(\d+) bags at rs (\d+)", question.lower()).groups())
        return f"{n} x Rs {price} = Rs {n * price:,}"
    if source == "catalogue":
        return CATALOGUE[key]
    if source == "policy_docs":
        return best(question, POLICY)
    return "Jute fibre comes from the stem of the jute plant."


def always_search(question):
    return best(question, list(CATALOGUE.values()) + POLICY + OLD_EMAILS)


score = {"always search one index": 0, "agent decides": 0}
for question, fact in QUESTIONS:
    source, key, why = llm_decide(question)
    decided = run_source(source, key, question)
    baseline = always_search(question)
    ok_a, ok_b = fact in decided, fact in baseline
    score["agent decides"] += ok_a
    score["always search one index"] += ok_b
    print(f"Q: {question}")
    print(f"  always search  {'right' if ok_b else 'WRONG'}  {baseline}")
    print(f"  agent decides  {'right' if ok_a else 'WRONG'}  {source} because {why}")
    print(f"                        {decided}")
    print()
for name, n in score.items():
    print(f"{name:<24} {n} of {len(QUESTIONS)} right")
```

### 6.2 What You Will See

Save the file as `jute_sources.py` and run `python jute_sources.py`.

```text
Q: Has order 4471 been delivered?
  always search  WRONG  Order 4471 has been shipped by road on 3 March.
  agent decides  right  orders_api because an order number needs live status
                        Order 4471 was delivered on 6 March.

Q: What size is the JB-14 bag?
  always search  right  Jute shopping bag JB-14 is 14 by 16 inches with a laminated inside.
  agent decides  right  catalogue because a product code points to the catalogue
                        Jute shopping bag JB-14 is 14 by 16 inches with a laminated inside.

Q: Can a customer return opened bags?
  always search  right  Returns are accepted within 7 days only if the bags are unused and in the original carton.
  agent decides  right  policy_docs because a rule question belongs in the policy documents
                        Returns are accepted within 7 days only if the bags are unused and in the original carton.

Q: What is the price of 250 bags at Rs 38 each?
  always search  WRONG  Returns are accepted within 7 days only if the bags are unused and in the original carton.
  agent decides  right  calculator because this is arithmetic and not a lookup
                        250 x Rs 38 = Rs 9,500

Q: What plant does jute come from?
  always search  WRONG  Jute shopping bag JB-14 is 14 by 16 inches with a laminated inside.
  agent decides  right  no_search because general knowledge the model already has
                        Jute fibre comes from the stem of the jute plant.

always search one index  2 of 5 right
agent decides            5 of 5 right
```

### 6.3 How the Code Works

1. **CATALOGUE and POLICY and OLD_EMAILS.** The documents. The old email is the snapshot that misleads.
2. **ORDERS_API.** Stands in for the live order system.
3. **llm_decide.** The decision step. It returns a source and a key and a reason for every question.
4. **run_source.** Calls the chosen source. The calculator works the total out in code.
5. **always_search.** The old design. It returns the best word match from one mixed index.

Look at the first question. The single index answered from the stale email. The agent went to the live order system and got the true status.

### 6.4 Try These Changes Yourself

1. Ask about order 4519 and check that the agent reports it as packed.
2. Add a stock source and a question about how many JB-20 bags are in the godown.
3. Make the decision step return two sources for a question about returning order 4471.

---

## 7. Common Mistakes

Most retrieval problems start with the source and not the search.

### 7.1 Mistakes Teams Make

- Putting every kind of data into one search index.
- Indexing live data such as order status or stock as documents.
- Searching for questions the model can already answer.
- Using search to do arithmetic.
- Writing source descriptions that say what is inside but not what is outside.
- Letting the agent try sources with no limit.

> **Golden Rule**
> 
> Decide the source before you tune the search. A perfect search in the wrong place still returns the wrong answer.

---

## 8. Interview Questions

These questions check whether you can design the retrieval decision.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is retrieval decision making? | Choosing whether to search and which source holds the answer. |
| Why not index order status? | It changes often so any stored copy goes stale. |
| What makes a good source description? | It names the contents and the limits and how fresh the data is. |
| When should the agent skip search? | For general knowledge the model already has or for pure arithmetic. |
| What is a stopping rule? | Stop when every part is covered or after a set number of sources. |
| What is a knowledge boundary? | The line between what the model knows and what only your systems know. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Decide what the answer needs before searching.
- Map where each kind of fact lives and how fast it changes.
- Live facts come from live systems and never from an index.
- Describe each source with its contents and its limits.
- Stop when the answer is covered or the source limit is reached.

### 9.2 What Comes Next

Some questions are too big for one search. The next lesson **Query Decomposition** shows how to split them into smaller searches.

