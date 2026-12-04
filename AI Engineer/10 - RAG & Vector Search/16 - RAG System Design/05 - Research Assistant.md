# Research Assistant

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/research-assistant

The previous lesson covered code assistants designing a system for programming help. This lesson covers research assistants designing a RAG system for deep iterative investigative questions that go beyond a single retrieval pass.

![Research papers with RAG retrieving and synthesizing relevant findings to help answer research questions](../images/research-assistant/1785845554278-967900947.png)

*This is exactly what a research assistant does: it uses RAG over papers to help synthesize answers to research questions.*

---

## 1. Introduction

### 1.1 What is it?

A research assistant is a RAG system that investigates open-ended questions through several rounds of planning retrieval and reflection and then writes a report where every claim cites its source. A question such as why is UPI so popular and who pays for it cannot be answered by one search. It needs facts about volumes about fees and about bank costs gathered separately and then combined.

### 1.2 Why does it exist?

A research assistant exists because some questions genuinely need multiple rounds of investigation where each retrieved fact reveals new angles worth exploring further.

### 1.3 Why should you learn it?

A research assistant combines recursive RAG reflection and citation prompting all covered in earlier modules into one of the most sophisticated RAG application patterns.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled research analyst does not stop after finding one source. They keep digging following leads and cross-checking facts until they have a genuinely complete picture. A research assistant automates this same iterative investigation process.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user asks a genuinely open-ended research question that a single retrieval pass cannot fully address needing multiple rounds of investigation and synthesis. A research assistant solves this by iterating until it has gathered enough to answer thoroughly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a research assistant genuinely deep open-ended questions would be limited to whatever a single retrieval pass happens to find missing the thoroughness a real investigation requires.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Research assistant | A RAG system investigating complex questions through iterative retrieval |
| Iterative investigation | Repeatedly retrieving and refining understanding until a question is thoroughly addressed |
| Research synthesis | Combining multiple gathered facts into one coherent well-cited report |
| Sub-question | A narrower question the planner creates to cover one angle of the main question |
| Stopping criterion | The rule that ends the loop such as all angles covered or the step or token budget used up |
| Source ledger | The numbered list of every source gathered so the report can cite them as S1 S2 and so on |

### 3.2 Fundamental principles

A research question goes through planning and retrieval covered in an earlier module then reflecting on whether enough has been gathered looping back if not and producing a synthesized report if so.

![A research question going through plan and retrieve covered in earlier module reflecting on whether enough gathered looping back if not producing synthesized report if so](../images/research-assistant/1785798861309-275332881.png)

*This plan-retrieve-reflect loop directly combines the recursive RAG and reflection techniques covered in earlier modules into one cohesive research pattern.*

### 3.3 Important components

- Recursive or multi-hop RAG covered in an earlier module driving the iterative investigation.
- Reflection covered in an earlier module judging when enough information has been gathered.
- Citation prompting covered in an earlier module ensuring the final report is properly grounded and verifiable.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a complex open-ended research question.
> - Plan and retrieve information for the current sub-question or angle.
> - Reflect on whether enough information has been gathered to answer thoroughly.
> - Repeat this process until satisfied then synthesize findings into a coherent cited report.

### 4.2 Internal processing

A research assistant's technique stack includes recursive or multi-hop RAG reflection and citation prompting all covered in earlier modules.

![Research assistant technique stack including recursive or multi-hop RAG covered in earlier module reflection covered in earlier module and citation prompting covered in earlier module](../images/research-assistant/1785798862745-17340490.png)

*This combination of techniques covered throughout this course is exactly what makes a research assistant one of the most sophisticated application patterns to design well.*

### 4.3 Data flow

A quick factual question needs only a single retrieval pass. A deep research question needs multiple iterative retrieval passes.

![A quick factual question needing single retrieval pass and a deep research question needing multiple iterative retrieval passes](../images/research-assistant/1785798864285-664962638.png)

*This distinction is exactly why a research assistant needs adaptive logic using naive RAG for simple questions and iterative investigation for genuinely deep ones.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple gathered facts and sources get synthesized into a coherent well-cited report the final output of the entire research process.

![Multiple gathered facts and sources synthesized into a coherent well-cited report](../images/research-assistant/1785798865800-759922555.png)

*This synthesis step is exactly what turns a collection of gathered facts into a genuinely useful readable final answer for the user.*

### 5.2 Component interaction

- A research assistant combines recursive RAG and reflection both covered in an earlier module for its core iterative investigation.
- It relies on citation prompting covered in an earlier module to make the final report verifiable and trustworthy.
- Legal assistants covered in the next lesson often use similar deep research patterns applied to a specialized high-stakes domain.

### 5.3 Scalability considerations

Iterative research passes add significant latency and cost per query. Every step is at least one LLM call plus retrieval and parallel sub-agents multiply that. Anthropic reported that its multi-agent research system used about 15 times more tokens than a normal chat. Bound the number of steps the number of sources read and the total token budget as covered for recursive RAG in an earlier module.

### 5.4 Where it fits in production

A research assistant fits well into applications where users genuinely need thorough well-researched answers rather than quick single-fact responses.

---

## 6. Examples

### 6.1 Beginner example

The stopping decision is the heart of the loop. A check like if yes in the reply is brittle because a reply such as yes but we still lack bank costs would wrongly stop the research. Ask the model for structured JSON instead and validate it with Pydantic. Invalid output is treated as not enough so the loop continues safely until its step limit.

```python
from pydantic import BaseModel, ValidationError

class Reflection(BaseModel):
    enough: bool
    missing: list[str]
    next_query: str | None = None

def parse_reflection(raw):
    try:
        return Reflection.model_validate_json(raw)
    except ValidationError:
        return Reflection(enough=False, missing=["reflection output was not valid JSON"])

print(parse_reflection('{"enough": false, "missing": ["cost to banks"], "next_query": "UPI cost to banks"}'))
print(parse_reflection("Yes I think we have enough"))
```

```text
enough=False missing=['cost to banks'] next_query='UPI cost to banks'
enough=False missing=['reflection output was not valid JSON'] next_query=None
```

The missing list also tells the planner what to search next which makes each iteration more targeted.

### 6.2 Intermediate example

Before the report goes to the user check that every line cites a source that is really in the ledger. Lines without a citation or with a made up source id are flagged for removal or a fresh search.

```python
import re

def unsupported_lines(report, source_ids):
    bad = []
    for line in report.splitlines():
        cited = set(re.findall(r"\[(S\d+)\]", line))
        if not cited or not cited <= source_ids:
            bad.append(line)
    return bad

report = """UPI crossed 20 billion transactions in a month in 2025 [S1]
Zero merchant fees limit bank revenue from UPI [S4]
UPI will fully replace cards by 2027
Card networks earn a merchant discount rate [S9]"""

print(unsupported_lines(report, {"S1", "S2", "S4"}))
```

```text
['UPI will fully replace cards by 2027', 'Card networks earn a merchant discount rate [S9]']
```

The prediction about 2027 has no source and S9 was never gathered so both are flagged. This simple check catches many synthesis hallucinations.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Deep research products from OpenAI Google Perplexity and Anthropic run many search and reading steps for a single question often over several minutes and return a long report with citations. They are reserved for questions where thoroughness matters more than speed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable loop over a small corpus. The planner and the reflection step are simple stand-ins so the example runs offline. In production both are LLM calls with structured output like the one in 6.1.

```python
import re

CORPUS = [
    {"id": "S1", "text": "UPI processed about 20 billion transactions in a single month in 2025 according to NPCI"},
    {"id": "S2", "text": "UPI growth is driven by zero merchant fees on person to merchant payments"},
    {"id": "S3", "text": "Card networks earn a merchant discount rate on every card payment"},
    {"id": "S4", "text": "Zero merchant fees make it hard for banks to recover UPI infrastructure costs"},
]

def search(query, top_k=2):
    q = set(re.findall(r"[a-z0-9]+", query.lower()))
    scored = [(len(q & set(re.findall(r"[a-z0-9]+", d["text"].lower()))), d) for d in CORPUS]
    return [d for s, d in sorted(scored, key=lambda x: -x[0]) if s > 0][:top_k]

def plan_next(question, notes, open_angles):
    return open_angles[0] if open_angles else None

def reflect(notes, required_facets):
    covered = " ".join(n["text"].lower() for n in notes)
    return [f for f in required_facets if f not in covered]

def research(question, required_facets, max_steps=4):
    notes, seen = [], set()
    missing = list(required_facets)
    for step in range(1, max_steps + 1):
        sub_q = plan_next(question, notes, missing)
        if sub_q is None:
            break
        for doc in search(sub_q):
            if doc["id"] not in seen:
                seen.add(doc["id"])
                notes.append(doc)
        missing = reflect(notes, required_facets)
        print(f"step {step}: searched '{sub_q}' -> sources {sorted(seen)} missing {missing}")
        if not missing:
            break
    report = [f"- {n['text']} [{n['id']}]" for n in notes]
    return report, missing

report, gaps = research(
    "Why is UPI so popular and who pays for it?",
    required_facets=["transactions", "merchant fees", "infrastructure costs"],
)
print("\n".join(report))
print("gaps:", gaps)
```

```text
step 1: searched 'transactions' -> sources ['S1'] missing ['merchant fees', 'infrastructure costs']
step 2: searched 'merchant fees' -> sources ['S1', 'S2', 'S4'] missing []
- UPI processed about 20 billion transactions in a single month in 2025 according to NPCI [S1]
- UPI growth is driven by zero merchant fees on person to merchant payments [S2]
- Zero merchant fees make it hard for banks to recover UPI infrastructure costs [S4]
gaps: []
```

### 7.2 Code explanation

- plan_next picks the next uncovered angle as the sub-question. An LLM planner would write a better search query for it.
- Each new document is added to the ledger once using its id so the report can cite it and duplicates are skipped.
- reflect returns the angles still missing. The loop stops when nothing is missing or after max_steps whichever comes first.
- The second search also found S4 which covered infrastructure costs so the loop stopped after two steps instead of three.
- The function returns the remaining gaps so the final answer can say honestly what it could not find.

### 7.3 Best coding practices

- Bound the maximum number of iterations and the total token budget preventing runaway research loops.
- Use structured reflection output rather than searching the reply for words like yes.
- Keep a source ledger with ids from the first step and validate every citation in the final report.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building the plan retrieve reflect loop as a graph with explicit state and step limits.
- Open source deep research projects such as LangChain's open_deep_research GPT Researcher and Stanford's STORM as reference designs.
- LlamaIndex workflows for multi-step retrieval pipelines.

### 8.2 Frameworks

Advanced agentic RAG frameworks covered in an earlier module provide the underlying infrastructure for building research assistants.

### 8.3 Tools

Citation tracking tools help ensure every claim in a synthesized report traces back to a specific verifiable source.

### 8.4 When to use each

Build a research assistant for applications where users genuinely need thorough well-researched cited answers to complex questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces significantly more thorough answers than a single retrieval pass for genuinely complex questions.
- Synthesizes findings into a coherent well-cited report rather than a scattered set of facts.

### 9.2 Drawbacks

- Adds significant latency and cost compared to simpler single-pass RAG patterns.
- Requires careful bounding to prevent an unnecessarily long or unbounded research process.

### 9.3 Trade-offs

A research assistant trades significant added latency and cost for meaningfully more thorough well-researched answers on complex questions.

### 9.4 Common mistakes

- Not bounding the iteration count risking an unnecessarily long or costly research process.
- Not tracking sources carefully making the final synthesized report difficult or impossible to properly cite.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice bounds iterations carefully and tracks sources rigorously throughout the research process for accurate final citation.

### 10.2 Optimization techniques

Use adaptive RAG covered in an earlier module to route only genuinely complex questions into the full iterative research process.

### 10.3 Performance recommendations

Monitor the average number of iterations used tuning the bound and reflection criteria based on real usage patterns.

---

## 11. Real Company Usage

### 11.1 OpenAI deep research

OpenAI launched deep research in ChatGPT in February 2025. It searches and reads many sources over several minutes and returns a report with citations.

### 11.2 Google Gemini Deep Research

Google introduced Deep Research in Gemini in December 2024. It shows the user a research plan first then browses and writes a cited report.

### 11.3 Anthropic Research

Anthropic's engineering write-up on Claude's Research feature describes a lead agent that plans and launches parallel sub-agents for different angles. It reported that this multi-agent setup used about 15 times more tokens than a normal chat.

### 11.4 Perplexity Deep Research

Perplexity launched Deep Research in February 2025. It runs many searches and reads a large number of sources before writing a report.

### 11.5 Stanford STORM

Stanford's open source STORM system researches a topic by asking questions from several perspectives and then writes a Wikipedia style article with citations.

### 11.6 Microsoft 365 Copilot Researcher

Microsoft added a Researcher agent to Microsoft 365 Copilot in 2025 that combines web sources with the user's own work data for multi-step research.

### 11.7 Production architecture

A typical production research assistant uses adaptive routing to apply full iterative research only to genuinely complex questions keeping cost manageable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an iterative research assistant and test it on a genuinely open-ended research question.

### 12.2 Step-by-step implementation

1. Implement a bounded iterative research loop with planning retrieval and reflection.
2. Track sources carefully throughout each iteration.
3. Test on a complex multi-faceted research question.
4. Synthesize the gathered findings into a final properly cited report.

### 12.3 Production-ready approach

A production-ready approach uses adaptive routing to reserve full iterative research for genuinely complex questions monitoring cost and latency continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not bounding iterations allowing an unnecessarily long expensive research process for questions that did not need it.

### 13.2 Debugging techniques

If a final report seems incomplete trace through each research iteration to see whether reflection stopped the process too early.

### 13.3 Monitoring

Monitor iteration count and total research time watching for cases that consistently hit the maximum bound.

### 13.4 Logging

Log each research iteration's sub-question retrieved results and reflection decision providing full traceability.

### 13.5 Security

Ensure every retrieval within the iterative research process respects the same access control as any single-pass retrieval.

### 13.6 Cost optimization

Use adaptive routing to reserve the expensive iterative research process specifically for questions that genuinely need it.

---

## 14. Summary

### 14.1 Key takeaways

- A research assistant investigates complex questions through multiple iterative retrieval passes.
- It combines recursive RAG reflection and citation prompting all covered in earlier modules.
- It trades significant latency and cost for meaningfully more thorough well-researched answers.

### 14.2 Important points to remember

- Bound iterations carefully to prevent an unnecessarily long research process.
- Track sources rigorously for accurate final citation.
- The next lesson covers legal assistants designing a system for legal research and analysis.

### 14.3 Quick revision

A research assistant investigates complex questions through iterative retrieval reflection and synthesis combining recursive RAG and citation prompting for thorough well-researched answers. The next lesson covers legal assistants exploring how to apply similar deep research patterns to the specialized high-stakes domain of legal research.

