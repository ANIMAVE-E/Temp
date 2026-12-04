# Multi-Hop RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/multi-hop-rag

The previous lesson covered recursive RAG which fans a broad question out into a tree of narrower ones. This lesson covers multi-hop RAG. It handles questions that form a chain where each retrieval step needs the answer from the step before it.

![A first retrieved document leading to a second retrieval step chaining information across multiple documents as in multi-hop RAG](../images/multi-hop-rag/1785845223784-234121921.png)

*This is exactly what multi-hop RAG does: it chains retrieval across multiple documents to answer questions no single document could.*

---

## 1. Introduction

### 1.1 What is it?

Multi-hop RAG answers a question by running several retrieval and reading steps in sequence. Each step is called a hop. A hop asks one single fact sub question and retrieves documents for it and extracts a short answer. That answer is plugged into the next sub question. The final hop's answer or all the hop answers together produce the response.

Take the question in which state was the man who coached India in 2023 born. Hop 1 finds the coach. Hop 2 finds where he was born. Hop 3 finds the state of that city. No single document contains the whole chain.

### 1.2 Why does it exist?

Single shot retrieval embeds the full question and returns chunks similar to it. The chunk that answers the last hop often shares almost no words with the original question because it mentions an entity that only appears after earlier hops are solved. Multi-hop RAG fixes this by searching for each link separately with the right entity names.

### 1.3 Why should you learn it?

Multi-hop questions are common in real use such as which supplier of our top selling product had a compliance issue. They are also the standard test of advanced RAG through benchmarks such as HotpotQA and MuSiQue. This lesson turns the multi hop retrieval technique from the Retrieval module into a full RAG pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> To find which platform your train to Pune leaves from you first check your ticket for the train number. Then you check the station display for that train number to get the platform. You cannot read the display usefully until you know the train number. Multi-hop RAG solves questions in the same dependent order.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support agent asks which warehouse ships orders for the seller who sells the wireless earbuds listed on the home page. The product page names the seller. The seller page names the warehouse. A single search for the full question finds the product page and misses the warehouse note. Multi-hop RAG searches for the seller first and then for that seller's warehouse.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without explicit hops the model receives only part of the chain and fills the gap with a guess. Making each hop explicit means every link in the answer is backed by a retrieved document.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-hop RAG | RAG that answers a question through a chain of dependent retrieval and reading steps |
| Hop | One step that retrieves for a sub question and extracts a short answer |
| Bridge entity | An answer from one hop that is needed to form the next hop such as the coach's name |
| Decomposition | Splitting the question into ordered single fact sub questions |
| Placeholder | A slot such as {0} in a planned sub question that is filled with an earlier hop's answer |
| Interleaved retrieval | Deciding the next search after reading each result instead of planning all hops first |

### 3.2 Fundamental principles

Hops run in order and each one depends on earlier answers. The question is broken into sub questions. Hop 1 answers the first one. Its answer fills the placeholder in sub question 2 and so on until the last hop gives the final answer.

![A question decomposed into sub-questions Hop 1 answering sub-question 1 Hop 2 answering sub-question 2 combined into final answer](../images/multi-hop-rag/1785794816942-822477233.png)

*This planned ordered chain is exactly what defines multi-hop RAG executing a predetermined sequence rather than exploring open-endedly.*

### 3.3 Important components

- A decomposer that writes ordered sub questions with placeholders for bridge entities.
- A retriever called once per hop with the filled sub question.
- A reader that extracts a short answer from the hop's documents and says when nothing was found.
- A hop limit and a stop rule for missing answers.
- A final step that writes the answer and cites the document used at each hop.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decompose the question into ordered sub questions with placeholders.
> - Fill the placeholders in the next sub question with earlier answers.
> - Retrieve documents for that sub question.
> - Read a short answer from them. Stop and report if nothing is found.
> - Repeat until all hops are done.
> - Write the final answer with a citation for each hop.

### 4.2 Internal processing

There are two main styles. Planned multi-hop RAG writes all sub questions first with placeholders and then runs them in order. It is predictable and easy to debug. Interleaved methods such as Self-Ask and IRCoT decide the next search after reading each result. They are more flexible when the plan cannot be known in advance and they sit closer to the recursive and agentic RAG lessons.

![Chained retrieval approaches including recursive RAG covered previously as open-ended and multi-hop RAG using planned structured hops](../images/multi-hop-rag/1785794818447-371267032.png)

*This distinction places multi-hop RAG clearly relative to the more exploratory recursive RAG covered in the previous lesson.*

### 4.3 Data flow

The answer to each hop flows forward into the next sub question. Only short answers move forward rather than whole documents so the queries stay focused and the prompt stays small.

![A complex question decomposed into sub-questions upfront executing each hop in planned order](../images/multi-hop-rag/1785794819882-381809225.png)

*This upfront planning step is exactly what distinguishes multi-hop RAG from the step-by-step exploratory nature of recursive RAG or agentic RAG both covered in earlier lessons.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multi-hop RAG takes the multi hop retrieval technique from the Retrieval module and adds decomposition and reading and citation around it. The result is a complete pipeline that can be tested hop by hop.

![Multi-hop retrieval covered in an earlier module being formalized as a complete architecture](../images/multi-hop-rag/1785794821372-631816104.png)

*This formalization confirms exactly how multi-hop RAG builds directly on the multi-hop retrieval concept introduced earlier extending it into a full system design pattern.*

### 5.2 Component interaction

- It is the chain shaped partner of recursive RAG from the previous lesson which grows a tree of independent sub questions.
- An agent from the agentic RAG lesson can run multi hop chains when it decides each next search itself.
- Adaptive RAG routes level C questions to exactly this kind of multi step pipeline.
- Knowledge graph RAG in the next lesson makes each hop an exact graph query when the facts are stored as a graph.

### 5.3 Scalability considerations

Each hop adds a retrieval and usually one LLM call so latency grows linearly with hop count. Hops cannot run in parallel because each needs the previous answer. Most real questions need two to four hops so cap the plan at four.

### 5.4 Where it fits in production

Multi-hop RAG fits enterprise assistants and analyst tools and support bots where questions link people and products and organisations across separate documents. It is unnecessary when most questions are answered by one passage.

---

## 6. Examples

### 6.1 Beginner example

The key mechanic is filling a planned sub question with the answer of an earlier hop.

```python
plan = ["Who was the head coach of India in 2023?", "Where was {0} born?"]
answers = ["Rahul Dravid"]
print(plan[1].format(*answers))
```

Output:

```text
Where was Rahul Dravid born?
```

### 6.2 Intermediate example

With an LLM one structured call writes the plan and another reads each hop's answer and reports when it is not found. Placeholders are filled with a plain replace so stray braces in model output cannot crash the code. It needs an API key so run it in your own project. retrieve must return a list of strings.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Plan(BaseModel):
    hops: list[str]


class HopAnswer(BaseModel):
    answer: str
    found: bool


def plan_hops(question: str) -> list[str]:
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Split the question into the smallest ordered list of single fact questions. "
            "Refer to the answer of an earlier hop as {0}, {1} and so on."
        ),
        input=question,
        text_format=Plan,
    )
    return response.output_parsed.hops[:4]


def read_answer(sub_question: str, docs: list[str]) -> HopAnswer:
    response = client.responses.parse(
        model=MODEL,
        instructions="Answer only from the documents with a short phrase. Set found to false if they do not contain it.",
        input=f"Question: {sub_question}\n\nDocuments:\n" + "\n".join(docs),
        text_format=HopAnswer,
    )
    return response.output_parsed


def multi_hop_rag(question: str, retrieve) -> str:
    answers = []
    for template in plan_hops(question):
        sub_question = template
        for i, previous in enumerate(answers):
            sub_question = sub_question.replace("{" + str(i) + "}", previous)
        hop = read_answer(sub_question, retrieve(sub_question))
        if not hop.found:
            return f"Could not find: {sub_question}"
        answers.append(hop.answer)
    return answers[-1] if answers else "No plan was produced."
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Multi hop question answering is measured with public benchmarks such as HotpotQA and 2WikiMultiHopQA and MuSiQue. The MultiHop-RAG benchmark from 2024 tests the same skill on news articles. Teams building enterprise assistants usually create a similar internal set of chained questions from their own documents to check each hop separately.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable planned multi-hop pipeline. A word overlap retriever and regex readers stand in for the vector store and the LLM reader so the example runs offline. It first shows that one retrieval for the full question misses the document needed for the last hop.

```python
import re

DOCS = [
    "Rahul Dravid was the head coach of India from 2021 to 2024.",
    "Rahul Dravid was born in Indore.",
    "Indore is the largest city in Madhya Pradesh.",
    "Sachin Tendulkar was born in Mumbai.",
    "Mumbai is the capital of Maharashtra.",
]

PLAN = [
    ("Who was the head coach of India in 2023?", r"^(.+?) was the head coach"),
    ("Where was {0} born?", r"born in (\w+)"),
    ("Which state is {1} in?", r"city in (.+)\.$"),
]


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower()))


def retrieve(query, k=1):
    return sorted(DOCS, key=lambda d: len(words(query) & words(d)), reverse=True)[:k]


question = "In which state was the man who coached India in 2023 born?"
print("Single retrieval:", retrieve(question, k=2))
print()

answers = []
for hop, (template, pattern) in enumerate(PLAN, start=1):
    sub_question = template.format(*answers)
    doc = retrieve(sub_question)[0]
    answer = re.search(pattern, doc).group(1)
    answers.append(answer)
    print(f"Hop {hop}: {sub_question}")
    print(f"       doc: {doc}")
    print(f"       answer: {answer}")

print()
print("Final answer:", answers[-1])
```

Output:

```text
Single retrieval: ['Rahul Dravid was the head coach of India from 2021 to 2024.', 'Rahul Dravid was born in Indore.']

Hop 1: Who was the head coach of India in 2023?
       doc: Rahul Dravid was the head coach of India from 2021 to 2024.
       answer: Rahul Dravid
Hop 2: Where was Rahul Dravid born?
       doc: Rahul Dravid was born in Indore.
       answer: Indore
Hop 3: Which state is Indore in?
       doc: Indore is the largest city in Madhya Pradesh.
       answer: Madhya Pradesh

Final answer: Madhya Pradesh
```

### 7.2 Code explanation

- Single retrieval for the full question returns the coach and birthplace documents but never the document that says Indore is in Madhya Pradesh.
- PLAN holds three sub questions. {0} and {1} are filled with the answers of hop 1 and hop 2.
- Each hop retrieves with the filled sub question so hop 3 searches for Indore and finds the Madhya Pradesh document.
- The regex in each step plays the reader. In a real system an LLM extracts the short answer as in section 6.2.

### 7.3 Best coding practices

- Pass only the short answer forward and not the whole previous context.
- Let the reader say not found and stop the chain instead of guessing.
- Cap the number of hops at around four.
- Keep the document used at each hop so the final answer can cite every link.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex SubQuestionQueryEngine and MultiStepQueryEngine for decomposition based question answering.
- LangGraph for building the hop loop with state and a hop counter.
- DSPy which has well known multi hop retrieval examples that learn better hop queries from data.

### 8.2 Frameworks

The hop loop is short enough that many teams write it directly in Python as in section 7. Frameworks help with tracing and retries and parallel use of several retrievers within one hop.

### 8.3 Tools

HotpotQA and MuSiQue and 2WikiMultiHopQA provide labelled multi hop questions for testing. Tracing tools show each hop's sub question and documents so you can find the hop that broke.

### 8.4 When to use each

Use planned multi-hop when the chain shape is clear from the question. Use interleaved retrieval such as Self-Ask or IRCoT when the next step depends on what was found. Use recursive RAG from the previous lesson when the question fans out into independent parts rather than a chain.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers questions whose facts sit in separate documents.
- Every link in the chain is backed by a retrieved document.
- Each hop can be tested and debugged on its own.
- Cost is bounded by the hop limit.

### 9.2 Drawbacks

- An error in an early hop flows into every later hop.
- Hops run one after another so latency adds up.
- A bad decomposition sends the whole chain the wrong way.

### 9.3 Trade-offs

Multi-hop RAG trades extra sequential calls for answers that single retrieval cannot reach. Planned hops are cheaper and more predictable while interleaved hops are more flexible. Choose by how often your questions have a clear chain shape.

### 9.4 Common mistakes

- Planning sub questions that do not use earlier answers so later hops search blind.
- Appending all earlier context to every query which makes searches long and unfocused.
- Continuing after a hop found nothing.
- Using multi-hop for questions one retrieval already answers.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a planned chain of up to four hops with an LLM reader that can return not found. Every hop is logged with its sub question and documents and answer.

### 10.2 Optimization techniques

Cache hop answers for common bridge entities such as the current CEO or the head office city. Use a small model for planning and reading and a stronger one only for the final answer.

### 10.3 Performance recommendations

Measure accuracy per hop as well as final accuracy. If hop 1 is right 90 percent of the time and hop 2 is right 90 percent of the time the chain is right only about 81 percent of the time. Improve the weakest hop first.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

HotpotQA in 2018 made multi hop question answering a standard benchmark. Self-Ask by Press and others in 2022 taught models to ask and answer follow up questions with search. IRCoT by Trivedi and others at ACL 2023 interleaved retrieval with chain of thought reasoning and is the multi step strategy used inside Adaptive-RAG.

### 11.2 Open source implementations

LlamaIndex provides sub question and multi step query engines. DSPy includes multi hop retrieval programs. The MultiHop-RAG benchmark released in 2024 gives a public test set built from news articles.

### 11.3 Production architecture

A typical production design has a planner and a hop loop with a retriever and reader at each step. A hop limit and a not found exit guard the loop and a final writer cites each hop. A router sends only chained questions to this pipeline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-hop RAG pipeline over a small set of company or cricket documents and measure accuracy per hop.

### 12.2 Step-by-step implementation

1. Write 20 short documents where facts link through shared names.
2. Write ten two hop and ten three hop questions with the expected answer for every hop.
3. Run the planned pipeline from section 7 and record accuracy per hop.
4. Swap in the LLM planner and reader from section 6.2 and compare.
5. Compare final accuracy with single retrieval on the same questions.

### 12.3 Production-ready approach

A production ready version validates the plan before running it and stops on any not found hop. It logs every hop and returns citations per hop. Simple questions are routed to a single retrieval pipeline instead.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is placeholder filling. The planner writes {coach} in one hop and {0} in another and str.format raises an error or leaves the slot empty. Fix the placeholder format in the planning prompt and fill slots with a simple replace as in section 6.2.

### 13.2 Debugging techniques

When the final answer is wrong print each hop as section 7 does. Find the first hop with a wrong answer. Check whether its sub question was wrong or its retrieval missed or its reader misread the document.

### 13.3 Monitoring

Track the average number of hops and the share of chains that stop with not found. A rise in not found at one hop position often points to a missing document type in the index.

### 13.4 Logging

Log the plan and for each hop the filled sub question and document ids and extracted answer. This makes every final answer fully traceable.

### 13.5 Security

Apply document permissions at every hop. A bridge entity found in a document the user may see must not unlock a later hop document the user may not see.

### 13.6 Cost optimization

Keep hops short by passing only answers forward. Cap the hop count and cache answers for repeated bridge questions.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-hop RAG answers chained questions with dependent retrieval and reading steps.
- Each hop's short answer fills the next sub question so later searches use the right entity names.
- Planned hops are predictable while interleaved methods such as Self-Ask and IRCoT are more flexible.

### 14.2 Important points to remember

- Stop the chain when a hop finds nothing.
- Measure accuracy per hop because errors multiply along the chain.
- The next lesson covers knowledge graph RAG which stores facts as a graph and answers hops with exact graph queries such as Cypher.

### 14.3 Quick revision

Multi-hop RAG breaks a chained question into ordered sub questions and answers them one hop at a time using each answer to form the next search. The next lesson covers knowledge graph RAG which answers the same kind of chained question by querying a knowledge graph directly.

