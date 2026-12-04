# Multi-Step Retrieval

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/multi-step-retrieval

The previous lesson closed the Tool Usage Patterns module with tool retry. This module brings retrieval and agents together. It builds on agentic RAG from the RAG & Vector Search course where an agent decides when and what to retrieve. This lesson covers multi-step retrieval which is one specific capability that makes agentic RAG powerful: running more than one round of retrieval to fully answer a complex question.

![A complex question needing more than one retrieval round handled by multi-step retrieval searching again based on earlier results resulting in a complete answer assembled from several rounds of retrieval](../images/multi-step-retrieval/1785917910358-741655384.png)

*This is exactly what multi-step retrieval does: searching again based on what an earlier round revealed building toward a complete answer.*

---

## 1. Introduction

### 1.1 What is it?

Multi-step retrieval runs more than one round of search. It uses what an earlier round revealed to decide what to search for next and stops once the question is fully answered or a round budget runs out. In research papers this is often called multi-hop retrieval because the answer is reached by hopping from one document to the next.

### 1.2 Why does it exist?

Multi-step retrieval exists because some questions cannot be answered from a single search. Take the question which on-call lead should handle incident INC-482. The incident report names the service that failed. Only then can you search for the team that owns that service and only after that can you search the roster for its on-call lead. The second and third searches depend on words that were not in the original question. A single embedding search over the question cannot find them because the question never mentions the service or the team.

### 1.3 Why should you learn it?

This builds on agentic RAG from the RAG & Vector Search course and on similarity search from the Prompting & APIs course. It turns single round retrieval into an iterative loop. Most real enterprise questions about incidents and contracts and policies span several linked documents so this loop is often the difference between a half answer and a correct one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher who reads one source notices it references another important document and then goes and finds that one too builds a complete picture through several rounds of searching. Multi-step retrieval works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single-round RAG system gave incomplete answers to questions needing information from two different documents. Adding multi-step retrieval searching again based on the first round's results produced complete accurate answers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agentic RAG from the RAG & Vector Search course decides whether to retrieve at all. Multi-step retrieval goes further. It decides to search again and builds the next query from what an earlier round revealed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieval round | One complete search-and-retrieve step within a larger process |
| Gap detection | Recognizing what information is still missing after a retrieval round |
| Follow-up query | A new search built from what an earlier round revealed |
| Multi-hop question | A question whose answer needs facts from two or more documents linked by a shared entity |
| Bridge entity | The name found in one round (a service or a person or a clause) that becomes the search term of the next round |
| Stop condition | The rule that ends the loop such as evidence judged sufficient or no new documents found |
| Round budget | The hard maximum number of retrieval rounds allowed for one question |

### 3.2 Fundamental principles

Single-step retrieval runs one search and then answers whether or not the evidence is complete. Multi-step retrieval checks the evidence after every round. If something is missing it writes a new query from what it just learned and searches again. The loop is driven by the bridge entity. In the incident example the bridge entities are the service name from round one and the team name from round two.

![Single-step retrieval running one search then answering regardless of gaps compared with multi-step retrieval searching again based on what the first round revealed](../images/multi-step-retrieval/1785917912442-274048338.png)

*This comparison shows exactly what makes multi-step retrieval more thorough: continuing to search until the question is genuinely fully answered.*

### 3.3 Important components

- An initial retrieval round gathering the first set of relevant information.
- A gap detection step recognizing what is still missing from that first round.
- A follow-up retrieval round searching specifically for the missing piece.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run an initial retrieval for the question.
> - Review the results for gaps or follow-up needs.
> - Run an additional retrieval based on those gaps.
> - Combine all retrieval rounds into a complete answer.

### 4.2 Internal processing

The hard part is gap detection. There are three common ways to do it. Rule based checks look for explicit references such as see Appendix B or a ticket id. An LLM judge reads the question and the evidence so far and returns a small JSON object that says whether the evidence is sufficient and if not gives the next query. Entity extraction pulls names from the latest results and searches for the ones that the question needs but the evidence does not yet explain. Whatever the method the loop must also remove documents it has already seen. Otherwise each round brings back the same top results and the context fills with duplicates.

![Running an initial retrieval for the question reviewing the results for gaps or follow-up needs running an additional retrieval based on those gaps combining all retrieval rounds into a complete answer](../images/multi-step-retrieval/1785917914004-257535902.png)

*This flow is exactly the practical process behind fully answering a complex question through several rounds of retrieval.*

### 4.3 Data flow

Multi-step retrieval is needed when a question references something not found in the first search has multiple distinct parts needing separate searches or reveals a follow-up detail only visible from the first round's results.

![When multi-step retrieval is needed including a question referencing something not found in the first search a question with multiple distinct parts needing separate searches and a follow-up detail only revealed by the first round results](../images/multi-step-retrieval/1785917915580-766491504.png)

*Recognizing these situations together is exactly what a developer needs to see when multi-step retrieval genuinely helps.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex question a single retrieval round cannot fully answer runs an initial retrieval reviewed for gaps. Additional retrieval rounds run based on what was still missing and all rounds are combined into one complete grounded answer.

![A complex question a single retrieval round cannot fully answer initial retrieval run and reviewed for gaps additional retrieval rounds run based on what was still missing all rounds combined into one complete grounded answer](../images/multi-step-retrieval/1785917917228-504818919.png)

*This end-to-end view is exactly how multi-step retrieval fits into a real question requiring more than one round of search.*

### 5.2 Component interaction

- The next lesson covers query planning which decides upfront how to break a question into searches instead of discovering follow-ups one round at a time.
- This builds on agentic RAG from the RAG & Vector Search course and similarity search from the Prompting & APIs course.
- It also connects to multi-step reasoning from the Prompting & APIs course which applies the same iterative thinking to reasoning instead of retrieval.

### 5.3 Scalability considerations

Every round adds a search call and usually an LLM call for gap detection. Three rounds can easily triple the latency of a plain RAG answer. Set a round budget (two to four is typical) and stop early when a round returns nothing new. Cache retrieval results per query so repeated follow-up queries are cheap.

### 5.4 Where it fits in production

Production RAG systems use multi-step retrieval for genuinely complex questions spanning multiple documents or requiring follow-up context.

---

## 6. Examples

### 6.1 Beginner example

The beginner case is an explicit cross reference. The first search finds the termination clause which says see Appendix B. A simple rule spots that reference and runs a second search for Appendix B. It skips documents that are already in the evidence.

```python
DOCS = [
    "Termination clause: either party may end the agreement. See Appendix B for notice periods.",
    "Appendix B: notice periods are 30 days written notice for either party.",
    "Payment clause: invoices are due within 45 days.",
]


def search(query):
    q = query.lower()
    return [doc for doc in DOCS if q in doc.lower()]


evidence = search("termination clause")
for doc in list(evidence):
    if "see appendix b" in doc.lower():
        for extra in search("appendix b:"):
            if extra not in evidence:
                evidence.append(extra)

for doc in evidence:
    print("-", doc)
```

Output:

```text
- Termination clause: either party may end the agreement. See Appendix B for notice periods.
- Appendix B: notice periods are 30 days written notice for either party.
```

### 6.2 Intermediate example

In real systems the gap check is usually an LLM call with a structured output. The model reads the question and the evidence so far and returns whether it is sufficient and what to search next. The code below uses the OpenAI Responses API with a Pydantic schema. It needs an API key so it only defines the functions. The search argument is any function that takes a query and returns a list of text chunks such as your vector store retriever.

```python
from pydantic import BaseModel
from openai import OpenAI

client = OpenAI()


class GapCheck(BaseModel):
    sufficient: bool
    missing: str
    next_query: str


def check_gap(question: str, evidence: list[str]) -> GapCheck:
    notes = "\n".join(f"[{i}] {text}" for i, text in enumerate(evidence, 1))
    response = client.responses.parse(
        model="gpt-5-mini",
        input=[
            {"role": "system", "content": "Decide if the evidence fully answers the question. If not, say what is missing and write one short search query for it."},
            {"role": "user", "content": f"Question: {question}\n\nEvidence:\n{notes}"},
        ],
        text_format=GapCheck,
    )
    return response.output_parsed


def multi_step(question: str, search, max_rounds: int = 3) -> list[str]:
    evidence = search(question)
    for _ in range(max_rounds - 1):
        gap = check_gap(question, evidence)
        if gap.sufficient:
            break
        new = [doc for doc in search(gap.next_query) if doc not in evidence]
        if not new:
            break
        evidence += new
    return evidence
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research assistant retrieves an initial contract clause notices it references a defined term elsewhere in the document and runs a follow-up retrieval to pull that definition before answering completely.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete multi-hop loop over a small incident knowledge base. Each round retrieves the best new document. Gap detection then extracts a bridge entity (first the service and then the owning team) and builds the next query. The loop stops when the evidence contains an on-call lead or the round budget runs out.

```python
import re

DOCS = {
    "d1": "Incident INC-482 on 12 Nov: checkout latency spiked because the payments-gateway service exhausted its DB connection pool.",
    "d2": "Service catalogue: payments-gateway is owned by the Fintech Platform team.",
    "d3": "On-call roster: the Fintech Platform team on-call lead this week is Priya Nair.",
    "d4": "Service catalogue: search-api is owned by the Discovery team.",
}
STOPWORDS = {"the", "is", "of", "on", "a", "who", "which", "and", "this", "by", "its", "for", "what", "team"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9-]+", text.lower()) if w not in STOPWORDS}


def retrieve(query, k=1, exclude=()):
    q = words(query)
    scored = [(len(q & words(text)), doc_id) for doc_id, text in DOCS.items() if doc_id not in exclude]
    scored = [item for item in scored if item[0] > 0]
    scored.sort(key=lambda item: (-item[0], item[1]))
    return [doc_id for _, doc_id in scored[:k]]


def next_query(question, evidence_text):
    """Gap detection: return a follow-up query, or None when the evidence is enough."""
    if "on-call" in question and "on-call lead" not in evidence_text:
        owner = re.search(r"owned by the ([A-Z][\w ]+?) team", evidence_text)
        if owner:
            return f"{owner.group(1)} team on-call lead"
        service = re.search(r"the ([a-z]+-[a-z]+) service", evidence_text)
        if service:
            return f"{service.group(1)} is owned by"
    return None


def multi_step_retrieve(question, max_rounds=4):
    evidence, query = [], question
    for round_no in range(1, max_rounds + 1):
        new_ids = retrieve(query, exclude=evidence)
        evidence += new_ids
        print(f"Round {round_no}: query={query!r} -> {new_ids}")
        text = " ".join(DOCS[d] for d in evidence)
        query = next_query(question, text)
        if query is None or not new_ids:
            break
    return evidence


question = "Which on-call lead should handle incident INC-482?"
evidence = multi_step_retrieve(question)
print("Evidence used:", evidence)
print("Answer context:", DOCS[evidence[-1]])
```

Running the file prints:

```text
Round 1: query='Which on-call lead should handle incident INC-482?' -> ['d1']
Round 2: query='payments-gateway is owned by' -> ['d2']
Round 3: query='Fintech Platform team on-call lead' -> ['d3']
Evidence used: ['d1', 'd2', 'd3']
Answer context: On-call roster: the Fintech Platform team on-call lead this week is Priya Nair.
```

### 7.2 Code explanation

- retrieve scores documents by word overlap and skips the ones already in the evidence so every round adds something new.
- next_query is the gap detector. It returns None when the evidence already names an on-call lead. Otherwise it builds the next query from the bridge entity it finds.
- Round one finds the incident report. Its text names payments-gateway which becomes the round two query.
- Round two finds the owner Fintech Platform which becomes the round three query and round three finds the roster.
- multi_step_retrieve stops on whichever comes first: no gap left or no new document or max_rounds reached.

### 7.3 Best coding practices

- Set a maximum number of retrieval steps preventing an unbounded chain of follow-up searches.
- Combine all retrieval rounds clearly tracking which content came from which round for debugging.
- Exclude already retrieved document ids from later rounds so the context does not fill with duplicates.
- Stop early when a round returns no new documents since another round with the same query will not help.
- Keep the original question in every gap check so follow-up queries do not drift away from what the user asked.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex (introduced in the Prompting & APIs course) ships a MultiStepQueryEngine that rewrites the question into a sequence of sub questions and answers them one after another.
- Vector databases from the RAG & Vector Search course such as Chroma and Qdrant and pgvector serve each retrieval round. Filtering by document id lets you skip chunks you already have.

### 8.2 Frameworks

LangGraph (introduced in the Prompting & APIs course and taught fully in the LangGraph course) models multi-step retrieval as a loop. A retrieve node and a gap check node are joined by a conditional edge that either goes back to retrieve or moves on to the answer node. The graph state carries the evidence list and a round counter.

### 8.3 Tools

Evaluation tools such as Ragas and LangSmith let you compare single round and multi round answers on the same question set. Public multi-hop benchmarks such as HotpotQA and MuSiQue are built for exactly this kind of question and are good for sanity checks.

### 8.4 When to use each

Use multi-step retrieval for genuinely complex questions needing follow-up information and single-step retrieval for simpler self-contained questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multi-step retrieval produces genuinely more complete answers for complex multi-part questions.
- It adapts its search based on what earlier rounds actually reveal rather than guessing everything upfront.

### 9.2 Drawbacks

- Each additional retrieval round adds latency and cost compared to a single search.
- Without a clear step limit gap detection could trigger an excessive chain of follow-up searches.

### 9.3 Trade-offs

Multi-step retrieval trades some added latency and cost for genuinely more complete accurate answers on complex questions.

### 9.4 Common mistakes

- Not setting a maximum number of retrieval steps risking an unbounded chain of searches.
- Using multi-step retrieval for simple questions where a single search would have been sufficient.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets a clear maximum step limit and only triggers additional retrieval rounds when a genuine gap is detected.

### 10.2 Optimization techniques

Only trigger a follow-up round when gap detection finds something missing. Run cheap rule based checks (explicit references and ticket ids) before paying for an LLM judge. Retrieve fewer chunks per round (three to five) since later rounds will fill the gaps.

### 10.3 Performance recommendations

Evaluate answer completeness with and without multi-step retrieval confirming the added complexity genuinely improves results.

---

## 11. Real Company Usage

### 11.1 OpenAI deep research

OpenAI describes deep research in ChatGPT as an agent that runs many searches over several minutes. It reads results and decides what to look up next before writing a cited report. This is multi-step retrieval at a large scale.

### 11.2 Perplexity

Perplexity Pro Search breaks a hard question into steps and runs several searches in sequence. The interface shows each search step so users can see the rounds that led to the answer.

### 11.3 LlamaIndex

LlamaIndex offers the MultiStepQueryEngine in its core package. It feeds the answer of each sub question into the next one which is the same loop as section 7 built into a framework.

### 11.4 Research methods

Self-Ask (Press et al. 2022) and IRCoT (Trivedi et al. 2023) and FLARE (Jiang et al. 2023) are well known papers on this idea. They interleave reasoning with retrieval and show clear gains on multi-hop benchmarks such as HotpotQA and MuSiQue.

### 11.5 Production architecture

A typical production setup runs an initial retrieval and then a gap check. Follow-up rounds run up to a round budget with seen documents excluded. Everything is combined into one grounded answer with citations to each round's sources.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool running multi-step retrieval over a sample document collection with cross-references.

### 12.2 Step-by-step implementation

1. Write a function running a single retrieval round over a document collection.
2. Write a function detecting a gap or reference needing follow-up retrieval.
3. Write a function combining multiple retrieval rounds up to a step limit.
4. Test the tool with a sample question requiring two rounds of retrieval.

### 12.3 Production-ready approach

A production-ready approach sets a clear step limit only retrieves additional rounds when a genuine gap is detected and evaluates whether multi-step retrieval improves real answer quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Gap detection misses a real reference so the answer stays incomplete.
- Follow-up queries drift away from the original question and pull irrelevant documents.
- Every round returns the same top chunks because seen documents are not excluded.
- The loop always hits the round budget because the gap check never says sufficient. This is often a prompt that is too strict.

### 13.2 Debugging techniques

When an answer seems incomplete check whether gap detection correctly identified the missing information that needed a follow-up search.

### 13.3 Monitoring

Monitor how often multi-step retrieval is triggered and whether it genuinely leads to more complete accurate answers.

### 13.4 Logging

Log every retrieval round and the gap that triggered each follow-up supporting debugging of incomplete answers.

### 13.5 Security

Ensure every retrieval round not just the first respects the same access controls as the underlying content.

### 13.6 Cost optimization

Set a sensible step limit since each additional retrieval round adds directly to the overall cost of answering a question.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-step retrieval runs additional search rounds based on what earlier rounds revealed.
- Gap detection decides when a follow-up retrieval round is genuinely needed.
- A clear step limit keeps the process bounded and cost-effective.

### 14.2 Important points to remember

- Set a maximum number of retrieval steps.
- Only trigger follow-up retrieval when a genuine gap is detected.
- The next lesson covers query planning deciding upfront how to break a question into searches.

### 14.3 Quick revision

Multi-step retrieval runs additional search rounds based on gaps found in earlier results producing more complete answers to complex questions. The next lesson covers query planning deciding upfront how to break a question into searches.

