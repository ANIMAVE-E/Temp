# Corrective RAG (CRAG)

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/corrective-rag-crag

The previous lesson covered modular RAG which arranges a pipeline as swappable modules. This lesson covers Corrective RAG or CRAG. CRAG adds one module that checks the quality of retrieved documents before the model sees them and takes a corrective action when that quality is poor.

![Retrieved results with quality evaluated automatically corrected or refined if results are poor as in Corrective RAG](../images/corrective-rag-crag/1785845211390-973841465.png)

*This is exactly what Corrective RAG does: it evaluates retrieval quality and actively fixes it when results are weak.*

---

## 1. Introduction

### 1.1 What is it?

Corrective RAG is a RAG design that puts a retrieval evaluator between retrieval and generation. The evaluator scores how relevant the retrieved documents are to the question. Based on that score the pipeline does one of three things. It uses and cleans up the documents when they are good. It throws them away and searches another source such as the web when they are bad. It mixes both sources when it is unsure.

The idea comes from the 2024 research paper Corrective Retrieval Augmented Generation by Yan and others. The paper calls the three outcomes Correct and Incorrect and Ambiguous. Most production versions you will see today are simplified versions of this design.

### 1.2 Why does it exist?

A plain RAG pipeline trusts whatever the retriever returns. If the top chunks are off topic the model either hallucinates an answer from them or gives a confident answer that is quietly wrong. The retriever has no way to say that it found nothing useful.

CRAG exists to catch that failure early. A cheap check on the documents is far cheaper than a wrong answer reaching a customer.

### 1.3 Why should you learn it?

Grading retrieved documents is one of the most widely copied ideas from advanced RAG research. The same grade then branch pattern shows up again in Self-RAG and adaptive RAG and agentic RAG later in this module. Once you understand CRAG those lessons become much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A CA preparing a tax note first pulls the circulars she thinks are relevant. Before writing she skims each one. If they clearly cover the client's case she highlights only the useful paragraphs and writes the note. If none of them apply she drops them and searches the CBIC website instead. If she is unsure she uses the useful paragraphs and also checks the website. CRAG follows exactly these three paths.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot answers from an internal help centre. A customer asks how to download a GST invoice but the help centre has no page on invoices. The retriever still returns the two closest chunks which are about refunds. A naive pipeline answers with refund timelines. CRAG notices that the refund chunks do not match the question and switches to another source or says it does not know.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrieval always returns the top k results even when none of them are relevant. Without a quality check there is no signal that separates a good retrieval from a useless one. CRAG adds that signal and a planned response for each case.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Corrective RAG (CRAG) | A RAG design that grades retrieved documents and then uses or refines or replaces them |
| Retrieval evaluator | A small model or prompt that scores how relevant each retrieved document is to the question |
| Correct action | Documents are relevant so they are refined and passed to generation |
| Incorrect action | Documents are irrelevant so they are discarded and an external search is used instead |
| Ambiguous action | The evaluator is unsure so refined internal documents and external results are combined |
| Knowledge refinement | Splitting documents into small strips and keeping only the strips that are relevant |

### 3.2 Fundamental principles

Retrieval and judgement are kept separate. The retriever is fast and recall oriented. The evaluator is slower but precision oriented. It looks at the question and each document together which a vector similarity score never does.

The evaluator output is turned into a decision using two thresholds. A high score means Correct. A very low score means Incorrect. Anything in between means Ambiguous.

![Retrieved results being graded for relevance quality using results directly if good and triggering correction action if poor](../images/corrective-rag-crag/1785794191215-453687542.png)

*This grading and branching step is exactly what defines corrective RAG adding a quality check that naive or advanced RAG both covered in earlier lessons do not include.*

### 3.3 Important components

- A retriever that returns candidate documents as usual. In the paper this was a standard dense retriever.
- A retrieval evaluator. The paper fine tuned a T5 large model for this job. In practice teams often use a small LLM with a yes or no grading prompt or a cross encoder reranker score.
- Two thresholds that map the evaluator score to Correct or Incorrect or Ambiguous.
- A knowledge refinement step that keeps only the relevant parts of good documents.
- A fallback source such as web search or a second index. The paper rewrote the question into search keywords before calling a web search API.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve the top k documents for the question.
> - Score each document with the retrieval evaluator.
> - If at least one document scores above the upper threshold take the Correct path and refine the documents.
> - If every document scores below the lower threshold take the Incorrect path. Discard the documents and rewrite the question for web search.
> - Otherwise take the Ambiguous path and combine refined documents with web results.
> - Generate the answer from the final knowledge only.

### 4.2 Internal processing

The Correct path does not pass full documents straight to the model. The paper uses a decompose then recompose step. Each document is split into small knowledge strips of a few sentences. Each strip is scored again and low scoring strips are dropped. The remaining strips are joined back together. This removes noise that would otherwise distract the generator.

The Incorrect path throws away internal results completely. An LLM rewrites the question into a short keyword query and a web search API fetches fresh pages. The Ambiguous path keeps both sets of knowledge so a borderline internal hit is not lost.

![Correction actions including rewrite query and retry retrieval fall back to web search or other source and discard irrelevant documents](../images/corrective-rag-crag/1785794192839-718507327.png)

*Choosing the right corrective action depends on exactly how and why the initial retrieval quality was judged poor.*

### 4.3 Data flow

Without a quality check a poor retrieval flows straight into the prompt and becomes a poor answer. With CRAG every retrieval passes through the evaluator first. Only refined internal knowledge or external knowledge or a mix of both reaches the generator.

![No quality check leading poor retrieval to a poor answer and corrective check correcting poor retrieval first](../images/corrective-rag-crag/1785794194390-723471937.png)

*This early correction is exactly the practical value corrective RAG adds catching problems before they propagate into the final answer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The evaluator sits on the hot path of every query so it must be fast. That is why the paper used a model under one billion parameters instead of the main LLM. A cross encoder or a small instruction tuned model keeps the added latency to tens or low hundreds of milliseconds per document.

![A lightweight grader model providing fast cheap relevance assessment](../images/corrective-rag-crag/1785794195956-240468288.png)

*This lightweight design is exactly what makes corrective RAG practical to add without significantly slowing down the overall pipeline.*

### 5.2 Component interaction

- In a modular RAG system from the previous lesson CRAG is simply an extra evaluator module and a routing rule after the retriever.
- Query transformation from the Retrieval module is reused on the Incorrect path to turn the question into a good search query.
- A cross encoder from the re-ranking module can double as the evaluator since it already scores a question and document pair.
- Self-RAG in the next lesson goes further. The model itself decides whether to retrieve at all and critiques its own answer.

### 5.3 Scalability considerations

Grading is done per document so cost grows with k. Grading five documents with a small model is cheap. Grading fifty with a large model is not. Batch the evaluator calls and keep k small. The web search fallback also has rate limits and per call pricing so track how often the Incorrect path fires.

### 5.4 Where it fits in production

CRAG fits help desks and internal assistants where the knowledge base has gaps and questions often fall outside it. It is less useful when the corpus is complete and retrieval quality is already high because the evaluator then almost always says Correct and only adds latency.

---

## 6. Examples

### 6.1 Beginner example

Start with a threshold check that needs no model at all. The function below scores documents by word overlap with the question and picks an action. The full runnable version is in section 7.

```python
def decide(best_score, upper=0.5, lower=0.2):
    if best_score >= upper:
        return "CORRECT"
    if best_score < lower:
        return "INCORRECT"
    return "AMBIGUOUS"

print(decide(0.8), decide(0.0), decide(0.25))
```

Output:

```text
CORRECT INCORRECT AMBIGUOUS
```

### 6.2 Intermediate example

Replace word overlap with an LLM grader that returns structured output. This version uses the OpenAI Responses API with a Pydantic schema so the grade is always yes or no. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Grade(BaseModel):
    relevant: Literal["yes", "no"]
    reason: str


def grade_document(question: str, document: str) -> Grade:
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "You grade one retrieved document for a RAG system. "
            "Answer yes only if the document contains facts needed to answer the question."
        ),
        input=f"Question: {question}\n\nDocument: {document}",
        text_format=Grade,
    )
    return response.output_parsed


def evaluate(question: str, documents: list[str]) -> str:
    votes = [grade_document(question, d).relevant for d in documents]
    if all(v == "yes" for v in votes):
        return "CORRECT"
    if all(v == "no" for v in votes):
        return "INCORRECT"
    return "AMBIGUOUS"
```

Keep the grading prompt strict and short. Ask only whether the document contains facts needed for the answer. Asking whether it is related to the topic makes the grader say yes far too often.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The LangGraph documentation includes a Corrective RAG tutorial that grades each retrieved document with an LLM and calls a web search tool when any document fails the grade. It is a simplified CRAG without strip level refinement and it is a good template for a first production version. Teams usually add a retry limit and a final fallback answer such as I could not find this in our documents.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable CRAG pipeline. A word overlap score stands in for the evaluator and a small list stands in for web search so it runs offline. Swap score with an LLM or cross encoder and web_search with a real search API for production.

```python
import re

STOP = {"the", "a", "an", "is", "are", "for", "of", "to", "in", "on", "my", "i", "do", "how", "what", "when", "can", "does", "will", "be", "from", "after", "within"}

DOCS = [
    "UPI refunds reach the source bank account within 5 to 7 working days.",
    "Card refunds are processed in 7 to 10 working days after approval.",
    "Our Pune office is open from 10 AM to 6 PM on weekdays.",
    "Returned items are picked up by a delivery partner within 48 hours.",
]

WEB = [
    "A GST invoice can be downloaded from the Orders page using the Invoice button.",
]


def tokens(text):
    return set(re.findall(r"[a-z0-9]+", text.lower())) - STOP


def score(query, text):
    q = tokens(query)
    return len(q & tokens(text)) / max(len(q), 1)


def retrieve(query, k=2):
    return sorted(DOCS, key=lambda d: score(query, d), reverse=True)[:k]


def evaluate(query, docs, upper=0.5, lower=0.2):
    best = max(score(query, d) for d in docs)
    if best >= upper:
        return "CORRECT", best
    if best < lower:
        return "INCORRECT", best
    return "AMBIGUOUS", best


def refine(query, docs):
    return [d for d in docs if score(query, d) >= 0.2]


def web_search(query):
    return sorted(WEB, key=lambda d: score(query, d), reverse=True)[:1]


def crag(query):
    docs = retrieve(query)
    verdict, best = evaluate(query, docs)
    if verdict == "CORRECT":
        knowledge = refine(query, docs)
    elif verdict == "INCORRECT":
        knowledge = web_search(query)
    else:
        knowledge = refine(query, docs) + web_search(query)
    return verdict, round(best, 2), knowledge


for q in ["When will my UPI refund reach my bank account?", "Where can I download my GST invoice?", "How many days for a refund invoice?"]:
    verdict, best, knowledge = crag(q)
    print(q)
    print(" ", verdict, best)
    for k in knowledge:
        print("  ->", k)
```

Output:

```text
When will my UPI refund reach my bank account?
  CORRECT 0.8
  -> UPI refunds reach the source bank account within 5 to 7 working days.
Where can I download my GST invoice?
  INCORRECT 0.0
  -> A GST invoice can be downloaded from the Orders page using the Invoice button.
How many days for a refund invoice?
  AMBIGUOUS 0.25
  -> UPI refunds reach the source bank account within 5 to 7 working days.
  -> Card refunds are processed in 7 to 10 working days after approval.
  -> A GST invoice can be downloaded from the Orders page using the Invoice button.
```

### 7.2 Code explanation

- score returns the share of question words found in a document. It plays the role of the retrieval evaluator.
- evaluate maps the best score to Correct or Incorrect or Ambiguous using an upper and a lower threshold.
- refine keeps only documents above a minimum score. This is a coarse version of strip level refinement.
- On the Correct path only refined internal documents are used. On the Incorrect path the office hours and refund chunks are discarded and the web result is used. On the Ambiguous path both are combined.
- The final generate step is left out so you can see exactly which knowledge would reach the model.

### 7.3 Best coding practices

- Use a small fast model or a cross encoder as the evaluator so grading does not double your latency.
- Tune the two thresholds on a labelled set of question and document pairs instead of guessing them.
- Allow at most one correction round per query so the pipeline always terminates.
- Return the chosen action with the answer so you can log and debug it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building the grade then branch flow as a graph with conditional edges. Its docs include a Corrective RAG tutorial.
- LlamaIndex which has a Corrective RAG workflow example in its documentation.
- sentence-transformers CrossEncoder models which make a fast evaluator for question and document pairs.

### 8.2 Frameworks

Most teams build CRAG themselves on top of a graph or workflow framework rather than using a packaged CRAG class. The pattern is small enough that owning the code is easier than configuring a black box.

### 8.3 Tools

Web search APIs such as Tavily or Bing style search endpoints serve as the external source. RAG evaluation tools such as Ragas measure context precision and answer faithfulness so you can compare the pipeline with and without the corrective step.

### 8.4 When to use each

Use a cross encoder score when you need the lowest latency. Use an LLM grader when the question needs reasoning to judge relevance. Add web search only when answers from public sources are acceptable for your product. For internal only data use a second internal index or a polite I do not know as the fallback.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops irrelevant chunks from reaching the generator which cuts hallucinated answers.
- Gives the system a clear fallback when the knowledge base has a gap.
- Refinement removes noisy sentences so the prompt is shorter and more focused.
- Works as a plug in on top of an existing RAG pipeline without retraining the main model.

### 9.2 Drawbacks

- Every query pays for the grading step and some pay for a second search.
- The evaluator can be wrong. A false Incorrect throws away good documents and a false Correct lets bad ones through.
- Web fallback brings in content you do not control which raises quality and compliance questions.

### 9.3 Trade-offs

CRAG trades a small fixed latency cost on every query for far fewer confidently wrong answers. The trade is worth it when wrong answers are expensive such as in banking or healthcare support. It is not worth it for a casual chatbot over a small complete document set.

### 9.4 Common mistakes

- Asking the grader whether a document is related instead of whether it answers the question.
- Not bounding the correction loop so a hard question keeps rewriting and searching.
- Using the main expensive model as the grader for every document.
- Sending web results to the user for questions that must only use internal policy documents.

---

## 10. Best Practices

### 10.1 Industry standards

A common production setup grades with a small model or cross encoder and allows one corrective retry. It logs the decision for every query and ends with an explicit I do not know answer when both internal and fallback sources fail.

### 10.2 Optimization techniques

Grade documents in parallel or in a single batched call. Cache grades for repeated question and document pairs. Skip grading entirely when the reranker score is already very high since those documents almost always pass.

### 10.3 Performance recommendations

Build a test set where you know which questions the knowledge base can answer. Measure how often the evaluator picks the right action and how answer accuracy changes with CRAG switched on and off. Keep CRAG only if the accuracy gain is worth the added latency.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

CRAG was introduced in the 2024 paper Corrective Retrieval Augmented Generation by Shi-Qi Yan and colleagues. It showed that adding a lightweight evaluator and web search fallback improved standard RAG and Self-RAG on question answering and long form generation benchmarks.

### 11.2 Open source implementations

LangGraph and LlamaIndex both publish Corrective RAG examples in their official documentation. These versions use an LLM grader per document and a web search tool for the Incorrect path. They are the most common starting point for teams adopting the pattern.

### 11.3 Production architecture

A typical production design runs retrieval then a reranker then a relevance gate. Documents that pass the gate go to generation. When nothing passes the system either searches a second source once or replies that the answer is not in the documents. Every decision is logged for offline review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a CRAG pipeline over a small help centre and measure how often it picks the right action for questions inside and outside the knowledge base.

### 12.2 Step-by-step implementation

1. Collect 20 help centre articles and split them into chunks.
2. Write 30 test questions. Make 20 answerable from the articles and 10 not answerable.
3. Start from the code in section 7 and replace score with a cross encoder or an LLM grader.
4. Tune the upper and lower thresholds so answerable questions mostly get Correct and the rest get Incorrect.
5. Add a fallback that returns I could not find this in our help centre for the Incorrect path.
6. Report action accuracy and final answer accuracy with and without the corrective step.

### 12.3 Production-ready approach

A production ready version allows one correction round and logs the evaluator scores and chosen action per query. It also reviews a sample of Incorrect decisions every week to find gaps in the knowledge base that should be filled with new documents.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a grader that parses free text badly. The model replies Yes it is relevant and the code checks for an exact match with yes so every document fails. Use structured output or a strict single word format and normalise case and punctuation.

### 13.2 Debugging techniques

When answers look wrong print the evaluator score for every retrieved document next to the question. If good documents score low the grader prompt or threshold is wrong. If bad documents score high the grader is too lenient.

### 13.3 Monitoring

Track the share of queries that take each of the three paths. A sudden jump in Incorrect usually means an ingestion job failed or new topics appeared that the knowledge base does not cover.

### 13.4 Logging

Log the question and retrieved document ids and each grade and the chosen action and the final knowledge sent to the model. This lets you replay any bad answer and see exactly where it went wrong.

### 13.5 Security

Web fallback can pull in pages that contain prompt injection text. Treat web results as untrusted data and keep them clearly separated from instructions in the prompt. For private data make sure the fallback never sends confidential question text to a public search API.

### 13.6 Cost optimization

Grade only the top three to five documents. Use a reranker score as a free first filter and call the LLM grader only for borderline documents. Cache web search results for popular questions.

---

## 14. Summary

### 14.1 Key takeaways

- CRAG grades retrieved documents before generation and chooses Correct or Incorrect or Ambiguous.
- Correct refines the documents. Incorrect discards them and uses web search. Ambiguous combines both.
- The evaluator must be small and fast because it runs on every query.

### 14.2 Important points to remember

- Ask the grader whether a document answers the question not whether it is related.
- Bound corrections to one round and end with an honest fallback answer.
- The next lesson covers Self-RAG where the model decides when to retrieve and critiques its own output.

### 14.3 Quick revision

Corrective RAG adds a retrieval evaluator after the retriever. Good documents are refined and used. Bad documents are dropped in favour of web search. Unclear cases use both. The next lesson covers Self-RAG where the language model itself decides when retrieval is needed and grades its own answer.

