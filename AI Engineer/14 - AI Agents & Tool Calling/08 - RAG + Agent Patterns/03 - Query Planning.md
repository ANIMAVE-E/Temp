# Query Planning

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/query-planning

The previous lesson covered multi-step retrieval searching again based on earlier results. This lesson covers query planning a more deliberate approach: deciding upfront how to break a complex question into a set of focused searches before running any of them.

![A complex question with multiple distinct parts broken by query planning into a set of focused searches resulting in each part answered by its own well-targeted search](../images/query-planning/1785918003719-465410620.png)

*This is exactly what query planning does: breaking a complex question into focused searches upfront before any retrieval happens.*

---

## 1. Introduction

### 1.1 What is it?

Query planning analyzes a complex question and decides upfront how to break it into a set of focused searches. The output is a search plan: a short list of sub-queries and the order they must run in. Independent sub-queries run in parallel. A sub-query that needs an earlier answer waits for it.

### 1.2 Why does it exist?

Query planning exists because a single broad search often performs worse than several focused ones. An embedding of a question like Basic plan vs Pro plan pricing and support is a blend of four needs. The nearest chunk usually covers only one of them so the answer quietly misses the other three. Splitting the question gives each need its own embedding and its own top results.

### 1.3 Why should you learn it?

This builds on multi-step retrieval from the previous lesson and on query rewriting and planning prompts from the Prompting & APIs course. Multi-step retrieval reacts round by round. Query planning thinks first and then searches. Knowing both lets you pick the right one for each kind of question.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shopper with a list who plans exactly which aisle covers each item rather than wandering the whole store hoping to find everything at once shops far more efficiently. Query planning searches with that same upfront efficiency.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system struggled with comparison questions like "how does X differ from Y" since one broad search rarely retrieved good information about both. Planning two separate focused searches upfront fixed this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-step retrieval covered in the previous lesson decides to search again only after seeing a gap. Query planning instead decides upfront how to break the question into searches before running any of them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query decomposition | Breaking a complex question into its distinct separable parts |
| Search plan | The set of focused queries planned upfront to answer each part |
| Result combination | Merging the results of every planned search into one final answer |
| Sub-query | One focused search from the plan that targets a single part of the question |
| Dependent step | A sub-query that needs the answer of an earlier step before it can be written |
| Fan-out | Running independent sub-queries at the same time and collecting all results |

### 3.2 Fundamental principles

Multi-step retrieval from the previous lesson decides to search again only after it sees a gap. Query planning decides upfront how to break the question into searches. Planning works best when the parts are visible in the question itself such as comparisons and lists of aspects. Reactive retrieval works best when the next search depends on a name you only learn from the results. Many real systems plan first and still allow one reactive round when a planned search comes back empty.

![Reactive retrieval covered previously deciding to search again only after seeing a gap compared with query planning deciding upfront how to break the question into searches](../images/query-planning/1785918005592-854235010.png)

*This comparison shows exactly what makes query planning proactive: deciding the full search strategy before any retrieval begins not reacting after the fact.*

### 3.3 Important components

- Query decomposition identifying the distinct parts of a complex question.
- A search plan defining a focused query for each identified part.
- A combination step merging results from every planned search into one answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Analyze the question for its distinct parts.
> - Plan a focused search query for each part.
> - Run every planned search according to the plan.
> - Combine results from every planned search into one answer.

### 4.2 Internal processing

Decomposition is usually done by an LLM with a structured output so the plan comes back as data and not as free text. A good planner keeps shared context in every sub-query. In Basic plan vs Pro plan pricing the word pricing belongs to both plans. A naive split on vs gives Basic plan and Pro plan pricing and the first search loses the aspect. The planner also marks dependencies. Steps with no dependencies fan out in parallel and the combine step gets every sub-query paired with its results so the final answer can cite each part.

![Analyzing the question for its distinct parts planning a focused search query for each part running every planned search according to the plan combining results from every planned search into one answer](../images/query-planning/1785918007302-617661381.png)

*This flow is exactly the practical process behind planning and executing a set of focused searches upfront.*

### 4.3 Data flow

Query planning helps most with a question comparing two distinct things separately a question with clearly separable sub-questions and a question needing information from different parts of a knowledge base.

![When query planning helps most including a question comparing two distinct things separately a question with clearly separable sub-questions and a question needing information from different parts of a knowledge base](../images/query-planning/1785918009066-831284590.png)

*Recognizing these situations together is exactly what a developer needs to see when query planning genuinely improves retrieval.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex question with multiple distinct information needs is analyzed and broken into a plan of focused searches. Every planned search is executed according to that upfront plan and results are combined into one complete answer covering every part.

![A complex question with multiple distinct information needs question analyzed and broken into a plan of focused searches every planned search executed according to that upfront plan results combined into one complete answer covering every part](../images/query-planning/1785918010680-886899789.png)

*This end-to-end view is exactly how query planning fits into a real complex question needing information from several distinct areas.*

### 5.2 Component interaction

- The next lesson covers retrieval routing which sends each query or sub-query to the right knowledge source.
- This builds on multi-step retrieval from the previous lesson and on query rewriting from the Prompting & APIs course.
- It also connects to planning prompts from the Prompting & APIs course and to plan-and-execute from the Single-Agent Patterns module. Query planning is the same planning idea applied to retrieval.

### 5.3 Scalability considerations

Running independent sub-queries in parallel keeps latency close to one search even when the plan has four or five steps. Cap the number of sub-queries (five is a common limit) because each one adds tokens to the final context and a planner can over split simple questions.

### 5.4 Where it fits in production

Production RAG systems use query planning for comparison questions multi-part questions and any query that clearly benefits from being broken into focused searches upfront.

---

## 6. Examples

### 6.1 Beginner example

The beginner case is a comparison with a shared aspect. A naive split on vs drops the aspect from the first item. A small planner carries the aspect into both searches.

```python
question = "UPI vs NEFT settlement time"

naive = [part.strip() for part in question.split(" vs ")]
print("Naive split:", naive)

item_a, rest = question.split(" vs ")
item_b, aspect = rest.split(" ", 1)
planned = [f"{item_a} {aspect}", f"{item_b} {aspect}"]
print("Planned searches:", planned)
```

Output:

```text
Naive split: ['UPI', 'NEFT settlement time']
Planned searches: ['UPI settlement time', 'NEFT settlement time']
```

### 6.2 Intermediate example

In production the planner is an LLM call that returns a typed plan. Each step has an id and a query and the ids it depends on. ready_steps returns every step whose dependencies are finished so you can run them in parallel and then fill the answers into the next layer. The code needs an API key so it only defines the functions.

```python
from pydantic import BaseModel
from openai import OpenAI

client = OpenAI()


class Step(BaseModel):
    id: int
    query: str
    depends_on: list[int]


class SearchPlan(BaseModel):
    steps: list[Step]


PLANNER = (
    "Break the user question into the smallest set of focused search queries. "
    "Give each step an id. If a query needs the answer of an earlier step, list that id in depends_on "
    "and write {step_N} where the answer goes. If the question is simple return one step."
)


def plan_question(question: str) -> SearchPlan:
    response = client.responses.parse(
        model="gpt-5-mini",
        input=[{"role": "system", "content": PLANNER}, {"role": "user", "content": question}],
        text_format=SearchPlan,
    )
    return response.output_parsed


def ready_steps(plan: SearchPlan, done: set[int]) -> list[Step]:
    return [s for s in plan.steps if s.id not in done and all(d in done for d in s.depends_on)]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product comparison assistant plans a separate focused search for each product being compared retrieving accurate details on both before generating a fair complete comparison.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete plan and fan-out over a small pricing knowledge base. decompose builds one sub-query per item and aspect. The sub-queries run in parallel through a thread pool and the last line shows what a single broad search would have returned.

```python
import re
from concurrent.futures import ThreadPoolExecutor

DOCS = [
    "Basic plan pricing: Rs 499 per month for 3 users.",
    "Pro plan pricing: Rs 1,499 per month for 10 users.",
    "Pro plan includes SSO and audit logs.",
    "Basic plan support: email only with a 48 hour response time.",
    "Pro plan support: phone and chat with a 4 hour response time.",
]


def decompose(question):
    """Split 'X vs Y <aspects>' into one sub-question per item and aspect."""
    match = re.match(r"(.+?)\s+vs\s+(.+?)\s+(\w+(?:\s+and\s+\w+)*)$", question, re.IGNORECASE)
    if not match:
        return [question]
    item_a, item_b, aspects = match.groups()
    aspect_list = [a.strip() for a in re.split(r"\s+and\s+", aspects)]
    return [f"{item} {aspect}" for item in (item_a, item_b) for aspect in aspect_list]


def search(query):
    q = set(query.lower().split())
    best = max(DOCS, key=lambda doc: len(q & set(re.findall(r"[a-z]+", doc.lower()))))
    return best


def run_plan(question):
    plan = decompose(question)
    print("Plan:")
    for step, sub_query in enumerate(plan, 1):
        print(f"  {step}. {sub_query}")
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(search, plan))
    return dict(zip(plan, results))


answers = run_plan("Basic plan vs Pro plan pricing and support")
print("Results:")
for sub_query, doc in answers.items():
    print(f"  {sub_query} -> {doc}")
print("Single broad search ->", search("Basic plan vs Pro plan pricing and support"))
```

Running the file prints:

```text
Plan:
  1. Basic plan pricing
  2. Basic plan support
  3. Pro plan pricing
  4. Pro plan support
Results:
  Basic plan pricing -> Basic plan pricing: Rs 499 per month for 3 users.
  Basic plan support -> Basic plan support: email only with a 48 hour response time.
  Pro plan pricing -> Pro plan pricing: Rs 1,499 per month for 10 users.
  Pro plan support -> Pro plan support: phone and chat with a 4 hour response time.
Single broad search -> Pro plan support: phone and chat with a 4 hour response time.
```

### 7.2 Code explanation

- decompose matches the pattern X vs Y followed by one or more aspects joined by and. It returns one sub-query for every item and aspect pair so no aspect is lost.
- search is a stand-in for a vector search and returns the best matching chunk for one sub-query.
- run_plan prints the plan and sends all four sub-queries to a ThreadPoolExecutor so they run at the same time.
- The last printed line shows that one broad search returns only the Pro plan support chunk and would miss three of the four facts.

### 7.3 Best coding practices

- Only decompose a question when it genuinely has separable parts avoiding unnecessary complexity for simple questions.
- Run independent planned searches in parallel where possible keeping overall latency low.
- Carry shared context such as the aspect or the date range or the user's product into every sub-query.
- Return the plan as structured data and validate it (step count and dependency ids) before running it.
- Pair every result with the sub-query that produced it so the answer step can cover and cite each part.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex (introduced in the Prompting & APIs course) has a SubQuestionQueryEngine that splits a question into sub-questions and routes each to a chosen index before combining the answers.
- LangChain's MultiQueryRetriever (in langchain_classic for LangChain 1.x) generates several rewrites of one question. It is closer to query expansion than to planning but is often used alongside it.
- Provider SDKs with structured outputs (OpenAI Responses API with text_format or Anthropic tool use) return the plan as typed data.

### 8.2 Frameworks

LangGraph (introduced in the Prompting & APIs course and taught fully in the LangGraph course) models query planning as a planner node followed by parallel search branches. The Send API fans out one search node per sub-query and a combine node gathers the results from the shared state.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show the plan and every sub-query next to the final answer. That is the fastest way to see whether a wrong answer came from a bad plan or from bad retrieval.

### 8.4 When to use each

Use query planning for genuinely complex multi-part questions and a single direct search for simple self-contained ones.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Query planning produces more accurate results for complex multi-part questions than one broad search.
- Running planned searches in parallel can keep overall latency reasonable despite the added searches.

### 9.2 Drawbacks

- Decomposing a question incorrectly can miss the actual relationship between its parts.
- Planning and running multiple searches adds more cost than a single retrieval round.

### 9.3 Trade-offs

Query planning trades some added upfront analysis and cost for genuinely more accurate answers on complex multi-part questions.

### 9.4 Common mistakes

- Decomposing a simple single-part question unnecessarily adding cost without benefit.
- Missing a genuine sub-question during decomposition leaving part of the question unanswered.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice only decomposes a question when it genuinely has separable parts and runs planned searches in parallel where possible.

### 10.2 Optimization techniques

Cache the decomposition and search plan for common recurring question patterns avoiding redundant planning work.

### 10.3 Performance recommendations

Evaluate answer completeness and accuracy with and without query planning confirming the added complexity genuinely helps.

---

## 11. Real Company Usage

### 11.1 LlamaIndex

LlamaIndex documents the SubQuestionQueryEngine for questions that compare or combine several data sources. It plans sub-questions with an LLM and answers each one against its own index before writing the final response.

### 11.2 LangChain

LangChain's query analysis guides show how to turn one user question into several structured search queries. Its MultiQueryRetriever is a widely used building block for the same idea.

### 11.3 Microsoft Research

Microsoft's GraphRAG project answers broad global questions with a map and reduce plan. It asks the question of many community summaries of a knowledge graph in parallel and then combines the partial answers into one response.

### 11.4 Research methods

Least-to-Most prompting (Zhou et al. 2022) and Plan-and-Solve prompting (Wang et al. 2023) showed that asking a model to break a problem into ordered sub-problems before solving them improves accuracy. Query planning applies the same idea to search.

### 11.5 Production architecture

A typical production setup checks whether a question needs planning at all. If it does an LLM planner returns a typed plan. Independent sub-queries run in parallel and dependent ones wait. A combine step writes one answer that covers and cites every part.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that decomposes a comparison question and plans a focused search for each part.

### 12.2 Step-by-step implementation

1. Write a function decomposing a question into its distinct parts.
2. Write a function building a focused search query for each part.
3. Test the tool with a sample comparison question.
4. Discuss how you would combine the results from each planned search into one final answer.

### 12.3 Production-ready approach

A production-ready approach only decomposes questions that genuinely need it runs planned searches in parallel and evaluates the resulting answer quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Decomposition misses one sub-part so that part of the answer is missing.
- A naive split drops shared context such as the aspect being compared.
- The planner over splits a simple question into many near identical searches and the context fills with duplicates.
- A dependent step runs before its dependency finishes and searches with an empty placeholder.

### 13.2 Debugging techniques

When an answer seems incomplete review the decomposition step to check whether every genuine part of the question was actually identified.

### 13.3 Monitoring

Monitor how often query planning is triggered and whether it correlates with more complete accurate answers.

### 13.4 Logging

Log the decomposition and resulting search plan for every complex question supporting debugging of incomplete answers.

### 13.5 Security

Ensure every planned search respects the same access controls as a single direct search would.

### 13.6 Cost optimization

Only decompose genuinely complex questions since query planning adds cost that isn't justified for simple single-part questions.

---

## 14. Summary

### 14.1 Key takeaways

- Query planning decides upfront how to break a complex question into focused searches.
- Query decomposition a search plan and result combination are its core steps.
- It works best for questions with genuinely separable parts not simple single-part questions.

### 14.2 Important points to remember

- Only decompose questions that genuinely have separable parts.
- Run planned searches in parallel where possible.
- The next lesson covers retrieval routing sending each part of a query to the right knowledge source.

### 14.3 Quick revision

Query planning decides upfront how to decompose a complex question into focused searches producing more accurate answers than one broad search. The next lesson covers retrieval routing sending each part of a query to the right knowledge source.

