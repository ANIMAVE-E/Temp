# Multi-Hop Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/multi-hop-retrieval

The previous lesson covered self-query retrieval letting a model generate its own structured filters. This lesson covers multi-hop retrieval chaining several retrieval steps together to answer questions that need more than one lookup.

![A first retrieval step informing the next retrieval step repeated across multiple hops](../images/multi-hop-retrieval/1785844984496-359038470.png)

*This is exactly what multi-hop retrieval does: it chains several retrieval steps together each building on the last.*

---

## 1. Introduction

### 1.1 What is it?

Multi-hop retrieval answers a question with several retrieval steps in a row. Each step is called a hop. The fact found in one hop is used to write the query for the next hop. The loop stops when the collected passages are enough to answer or when a hop limit is reached.

### 1.2 Why does it exist?

Multi-hop retrieval exists because some questions name something that is not written in the document holding the answer. In which college did the founder of Kiranwala study the answer document talks about Meera Iyer and never mentions Kiranwala. A single search for the full question finds the Kiranwala page and stops there. You must first find the founder's name and then search again with that name.

### 1.3 Why should you learn it?

Real users ask chained questions all the time. Examples are which manager approved the policy that changed the refund window or what is the notice period in the contract signed by our largest client. These are the questions where a basic RAG system confidently answers from the wrong passage. Knowing multi-hop retrieval also prepares you for agentic RAG later in the course where an agent decides when to search again.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> To find out who was Prime Minister of India when the Bandra Worli Sea Link opened you first look up the opening year (2009). Then you look up who was Prime Minister in 2009 (Manmohan Singh). No single page needs to contain both facts. Multi-hop retrieval works through exactly this kind of chained lookup.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user asks a question that needs two separate facts connected together but a single retrieval pass only finds one piece of the puzzle. Multi-hop retrieval solves this by chaining retrieval steps using each answer to inform the next lookup.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without multi-hop retrieval a RAG system would fail on any question requiring connected facts spread across multiple separate documents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-hop retrieval | Chaining several retrieval steps where each step uses facts found earlier |
| Hop | One retrieval step plus the reasoning that decides what to search next |
| Bridge entity | The intermediate fact that links two hops such as the founder's name |
| Intermediate answer | A fact found during an earlier hop and used to build the next query |
| Question decomposition | Splitting a complex question into simpler sub-questions before or during retrieval |
| Stopping condition | The rule that ends the loop such as the model saying it can answer or a maximum hop count |

### 3.2 Fundamental principles

Hop 1 retrieves the company page and the founder's name is extracted. Hop 2 retrieves the founder's profile using that name. The final answer is written from the passages of both hops. The name found in Hop 1 is the bridge entity that connects the two hops.

![Hop 1 retrieving company founder extracting an answer Hop 2 retrieving the founders birth year extracting an answer and producing a final answer](../images/multi-hop-retrieval/1785791709165-11690063.png)

*This chained retrieval process is exactly what allows multi-hop retrieval to answer questions no single retrieval pass could handle alone.*

### 3.3 Important components

- A retriever such as BM25 dense or hybrid search covered in this module that runs once per hop.
- An LLM that reads the collected passages and either writes the next query or says it can answer.
- A context list that keeps passages from all hops without duplicates.
- A stopping condition such as can answer or a maximum of 2 to 4 hops.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Search with the original question and keep the passages found.
> - Ask the LLM whether these passages are enough to answer the question.
> - If not ask it for the next query using the facts already found such as a person's name.
> - Search again with that query and add the new passages.
> - Repeat until the LLM can answer or the hop limit is reached then write the final answer from all collected passages.

### 4.2 Internal processing

A complex question depends on Fact 1 needed first and Fact 2 that depends on Fact 1 before arriving at a final answer that depends on both facts together.

![A complex question depending on Fact 1 needed first and Fact 2 depending on Fact 1 producing a final answer depending on both](../images/multi-hop-retrieval/1785791710689-476571956.png)

*This dependency structure is exactly what multi-hop retrieval needs to navigate correctly hop by hop to reach the right final answer.*

### 4.3 Data flow

Single-hop retrieval answers simple direct questions. Multi-hop retrieval answers questions needing chained reasoning across multiple facts.

![Single-hop retrieval answering simple direct questions and multi-hop retrieval answering questions needing chained reasoning](../images/multi-hop-retrieval/1785791712060-249682579.png)

*This distinction highlights exactly when multi-hop retrieval becomes necessary beyond what simpler single-pass retrieval can handle.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An error in the first hop passes wrong context to the second hop making the final answer likely wrong a key risk in any multi-hop chain.

![An error in Hop 1 passing wrong context to Hop 2 making the final answer likely wrong](../images/multi-hop-retrieval/1785791713413-220444380.png)

*This error propagation risk is one of the most important things to guard against when designing a reliable multi-hop retrieval system.*

### 5.2 Component interaction

- Multi-hop retrieval reuses the same retrieval methods such as semantic search covered earlier in this module for each hop.
- It uses an LLM to write follow-up queries much like query transformation covered earlier in this module.
- Ensemble retrieval covered in the next lesson combines several retrieval methods in a single step instead of chaining steps one after another.

### 5.3 Scalability considerations

Every hop adds one retrieval call and usually one LLM call. A 3 hop question can take three to four times the latency of a single pass. Bound the number of hops. Run multi-hop only when a router or the first LLM check says the question needs it. Where sub-questions do not depend on each other run them in parallel instead of in sequence.

### 5.4 Where it fits in production

Multi-hop retrieval fits well in research-style or complex question-answering RAG systems where questions frequently require connecting multiple facts.

---

## 6. Examples

### 6.1 Beginner example

The beginner example shows the problem and the fix without any LLM. It uses BM25 on six short documents about a made up startup. Hop 1 finds the founder and a simple pattern pulls out the name. Hop 2 searches with that name.

```python
import re
from rank_bm25 import BM25Okapi

documents = [
    "Kiranwala is a grocery delivery startup founded by Meera Iyer in 2016.",
    "Meera Iyer studied computer science at IIT Madras before starting her first company.",
    "Kiranwala delivers groceries in Pune Nagpur and Indore within 30 minutes.",
    "Arjun Rao founded PaySetu in 2019 and studied at NIT Trichy.",
    "PaySetu offers UPI payment links for small shops.",
    "IIT Madras is located in Chennai.",
]
bm25 = BM25Okapi([re.findall(r"\w+", d.lower()) for d in documents])

def retrieve(query, k=1):
    scores = bm25.get_scores(re.findall(r"\w+", query.lower()))
    best = sorted(range(len(documents)), key=lambda i: scores[i], reverse=True)[:k]
    return [documents[i] for i in best]

question = "Which college did the founder of Kiranwala study at?"
print("Single hop:", retrieve(question))

hop1 = retrieve("who founded Kiranwala")[0]
founder = re.search(r"founded by (\w+ \w+)", hop1).group(1)
print("Hop 1:", hop1)
print("Intermediate answer:", founder)

hop2 = retrieve(f"college where {founder} studied")[0]
print("Hop 2:", hop2)
```

Output:

```text
Single hop: ['Kiranwala delivers groceries in Pune Nagpur and Indore within 30 minutes.']
Hop 1: Kiranwala is a grocery delivery startup founded by Meera Iyer in 2016.
Intermediate answer: Meera Iyer
Hop 2: Meera Iyer studied computer science at IIT Madras before starting her first company.
```

The single search returned a Kiranwala passage that has nothing about education. Only the second hop with the bridge entity Meera Iyer reaches the passage that answers the question.

### 6.2 Intermediate example

The intermediate version in section 7 replaces the hand written pattern with an LLM. The LLM decides after each hop whether it can answer and writes the next query itself. That makes the same loop work for questions you did not plan for.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Deep research style assistants such as OpenAI deep research and Gemini Deep Research search many times in a loop. They read results then decide what to search next. They are multi-hop retrieval at a large scale with many hops and many sources.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete multi-hop pipeline. Retrieval uses BM25 so it runs locally. The hop decision and the final answer use the OpenAI Responses API with structured output so the model returns a clean can_answer flag and next query. It needs an OPENAI_API_KEY.

```python
import re
from openai import OpenAI
from pydantic import BaseModel
from rank_bm25 import BM25Okapi

client = OpenAI()
MODEL = "gpt-5-mini"

documents = [
    "Kiranwala is a grocery delivery startup founded by Meera Iyer in 2016.",
    "Meera Iyer studied computer science at IIT Madras before starting her first company.",
    "Kiranwala delivers groceries in Pune Nagpur and Indore within 30 minutes.",
    "Arjun Rao founded PaySetu in 2019 and studied at NIT Trichy.",
    "PaySetu offers UPI payment links for small shops.",
    "IIT Madras is located in Chennai.",
]
bm25 = BM25Okapi([re.findall(r"\w+", d.lower()) for d in documents])

def retrieve(query, k=2):
    scores = bm25.get_scores(re.findall(r"\w+", query.lower()))
    best = sorted(range(len(documents)), key=lambda i: scores[i], reverse=True)[:k]
    return [documents[i] for i in best]

class HopDecision(BaseModel):
    can_answer: bool
    next_query: str

def multi_hop_answer(question, max_hops=3):
    context, query = [], question
    for hop in range(1, max_hops + 1):
        for passage in retrieve(query):
            if passage not in context:
                context.append(passage)
        print(f"hop {hop}: query={query!r} context_size={len(context)}")
        decision = client.responses.parse(
            model=MODEL,
            input=(
                "Context:\n" + "\n".join(context) + f"\n\nQuestion: {question}\n"
                "If the context is enough to answer, set can_answer to true. "
                "Otherwise set can_answer to false and write the next short search query "
                "that finds the missing fact, using names already found in the context."
            ),
            text_format=HopDecision,
        ).output_parsed
        if decision.can_answer:
            break
        query = decision.next_query
    answer = client.responses.create(
        model=MODEL,
        input="Answer using only this context.\n" + "\n".join(context) + f"\n\nQuestion: {question}",
    )
    return answer.output_text

print(multi_hop_answer("Which college did the founder of Kiranwala study at?"))
```

A typical run takes two hops. Hop 1 searches with the full question and finds the Kiranwala passages. The model then asks for something like Meera Iyer education. Hop 2 finds the IIT Madras passage and the final answer is IIT Madras. The exact wording of the next query can differ between runs.

### 7.2 Code explanation

- retrieve returns the top 2 passages and the loop adds only passages not already in context.
- responses.parse with text_format=HopDecision makes the model return a Pydantic object. This is safer than parsing yes or no out of free text.
- The prompt tells the model to use names already found. That is how the bridge entity flows from one hop to the next.
- max_hops stops runaway loops and the final call answers only from the collected context.

### 7.3 Best coding practices

- Set a maximum number of hops. Two or three covers most real questions.
- Ask for structured output for the hop decision instead of parsing free text.
- Deduplicate passages across hops and keep a log of every query so you can trace a wrong answer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building the retrieve then decide loop as an explicit graph with a hop counter in state.
- LlamaIndex offering SubQuestionQueryEngine and MultiStepQueryEngine for decomposition and step by step querying.
- DSPy which has well known multi-hop retrieval examples where the model writes a new search query in each hop.

### 8.2 Frameworks

Agentic RAG frameworks covered later in this course turn multi-hop retrieval into a general loop. The agent calls a search tool as many times as it needs instead of following a fixed number of hops.

### 8.3 Tools

HotpotQA 2WikiMultiHopQA and MuSiQue are standard multi-hop question answering benchmarks. Google's FRAMES benchmark tests multi-hop RAG with questions that need facts from several Wikipedia pages.

### 8.4 When to use each

Use multi-hop retrieval specifically for questions that clearly require connecting multiple separate facts to answer correctly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles complex questions that a single retrieval pass cannot answer.
- Mimics how a human researcher would naturally chain facts together to answer a difficult question.

### 9.2 Drawbacks

- Errors in an early hop can propagate and corrupt the final answer.
- Adds significant latency and cost since each hop requires its own retrieval and reasoning step.

### 9.3 Trade-offs

Multi-hop retrieval trades added latency and cost for the ability to answer genuinely complex multi-fact questions correctly.

### 9.4 Common mistakes

- Not bounding the maximum number of hops risking runaway chains on ambiguous questions.
- Not validating intermediate answers letting early errors silently corrupt the final result.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice sets a reasonable hop limit and monitors intermediate answer quality throughout the chain.

### 10.2 Optimization techniques

Only trigger multi-hop retrieval when a question is detected as genuinely needing it avoiding unnecessary overhead for simple questions.

### 10.3 Performance recommendations

Monitor how often multi-hop chains actually improve final answer accuracy compared to simpler single-hop retrieval.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook AI researchers published Multi-hop Dense Retrieval (MDR) in 2021. It encodes the question plus the passage found in the first hop to search for the second passage and reported strong results on HotpotQA.

### 11.2 OpenAI

OpenAI deep research launched in 2025 as an agent that searches the web many times over several minutes. It reads each result and plans the next search before writing a cited report.

### 11.3 Google

Google released the FRAMES benchmark in 2024 to measure retrieval and reasoning on questions needing several facts. Gemini Deep Research also runs repeated search and reading steps.

### 11.4 Microsoft

Microsoft Research released GraphRAG which builds a knowledge graph from documents. Following links between entities in the graph is another way to connect facts that sit in different documents.

### 11.5 Academic methods

Self-Ask (2022) has the model ask and answer follow-up questions with search. IRCoT (2023) interleaves retrieval with chain of thought so each reasoning step can trigger a new search.

### 11.6 HotpotQA

HotpotQA was released in 2018 by researchers from Carnegie Mellon Stanford and Université de Montréal. Its questions need two Wikipedia paragraphs and it made multi-hop retrieval a standard research problem.

### 11.7 Production architecture

A typical advanced production RAG system uses multi-hop retrieval selectively triggered specifically for questions detected as needing chained reasoning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a two-hop retrieval pipeline and test it on a question requiring two connected facts.

### 12.2 Step-by-step implementation

1. Create a small document set with two connected facts such as a founder's name in one document and their birth year in another.
2. Implement a first hop retrieving the founder's name.
3. Implement a second hop using this name to retrieve the birth year.
4. Combine both facts into a final answer to the original connected question.

### 12.3 Production-ready approach

A production-ready approach detects when a question likely needs multiple hops and bounds the maximum number of hops to control cost and latency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the bridge entity. The follow-up query is written without the name found in hop 1 so hop 2 searches for the same thing again. Another is appending the same passages on every hop which bloats the prompt.

### 13.2 Debugging techniques

If a final answer looks wrong trace back through each hop's intermediate answer to find where the chain went wrong.

### 13.3 Monitoring

Monitor the average number of hops used and final answer accuracy together watching for chains that run unnecessarily long.

### 13.4 Logging

Log every hop's query retrieved context and intermediate answer making the full chain traceable for debugging.

### 13.5 Security

Ensure every hop's retrieval still respects the same access control and filtering rules as any other search.

### 13.6 Cost optimization

Bound the maximum number of hops carefully since cost and latency scale directly with how many hops a chain actually takes.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-hop retrieval chains several retrieval steps together using each answer to inform the next query.
- It handles complex questions requiring connected facts that a single retrieval pass cannot answer.
- Errors in early hops can propagate and corrupt the final answer requiring careful monitoring.

### 14.2 Important points to remember

- Bound the maximum number of hops to control cost and latency.
- Trigger multi-hop retrieval only for questions genuinely needing it.
- The next lesson covers ensemble retrieval combining results from multiple retrieval methods.

### 14.3 Quick revision

Multi-hop retrieval chains several retrieval steps together using each intermediate answer to inform the next query handling complex questions that need connected facts from multiple sources. The next lesson covers ensemble retrieval exploring how combining results from multiple retrieval methods can further improve accuracy.

