# Adaptive RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/adaptive-rag

The previous lesson covered Self-RAG where the model decides token by token whether to retrieve. This lesson covers adaptive RAG. Instead of one fixed pipeline it looks at each question first and sends it to the cheapest retrieval strategy that can answer it well.

![A simple query and a complex query each given a strategy chosen based on their complexity as in adaptive RAG](../images/adaptive-rag/1785845214996-402489105.png)

*This is exactly what adaptive RAG does: it adjusts how much retrieval effort to use based on how complex the query actually is.*

---

## 1. Introduction

### 1.1 What is it?

Adaptive RAG puts a query classifier in front of several retrieval strategies. The classifier predicts how complex the question is and a router sends it to the matching strategy. Simple questions skip retrieval. Moderate questions get one retrieval step. Complex questions get multi step retrieval where each step uses what the last step found.

The name comes from the 2024 NAACL paper Adaptive-RAG by Soyeong Jeong and colleagues at KAIST. Many frameworks also use the words adaptive RAG more loosely for any pipeline that routes questions between sources such as a vector store and web search.

### 1.2 Why does it exist?

No single strategy is right for every question. Multi step retrieval answers hard chained questions but it is slow and expensive and it can even confuse simple questions with extra context. Single step retrieval is fast but fails on questions that need two or three linked facts. Adaptive RAG gets the accuracy of multi step retrieval on hard questions and the speed of simple pipelines on easy ones.

### 1.3 Why should you learn it?

Routing by complexity is one of the most practical cost controls in LLM systems. The same idea is used to pick between a small and a large model and between RAG and plain chat. Learning it here prepares you for dynamic routing in the Agentic RAG module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital emergency desk uses triage. A small cut goes to the nurse. A fracture goes to the duty doctor. A chest pain case goes straight to the cardiac team. Nobody sends every patient to the cardiac team and nobody sends a heart attack to the nurse. Adaptive RAG triages questions the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A cricket stats assistant gets three kinds of questions. What is 12 times 12 needs no documents. Who was India's head coach in 2023 needs one lookup. Which state contains the birthplace of India's 2023 head coach needs three linked lookups. Running the three hop pipeline for every question triples the bill for the easy ones. Running a single lookup for everything gets the hard one wrong.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> With one fixed strategy you must choose between overspending on easy questions and underperforming on hard ones. A classifier in front of several strategies removes that forced choice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Adaptive RAG | A RAG design that classifies each question and routes it to a matching retrieval strategy |
| Query complexity | How much retrieval a question needs. The paper uses three levels called A and B and C |
| Level A | Answerable by the LLM alone with no retrieval |
| Level B | Answerable with a single retrieval step |
| Level C | Needs multi step retrieval where each step builds on the previous one |
| Router | The code that maps the predicted level to a strategy function |

### 3.2 Fundamental principles

A question is classified first and only then retrieved. The classifier must be much cheaper than the strategies it chooses between or the savings disappear. In the paper it is a small T5 model. In practice it can be a small LLM with structured output or a classic text classifier.

![A query being classified by complexity routed to direct answer for simple single-step retrieval for moderate and multi-hop retrieval for complex](../images/adaptive-rag/1785794364171-675499220.png)

*This classification and routing step is exactly what defines adaptive RAG matching effort level to actual query need.*

### 3.3 Important components

- A complexity classifier that outputs one of a few labels.
- Two or more strategies. In the paper these are no retrieval and single step retrieval and multi step retrieval based on IRCoT which interleaves retrieval with chain of thought reasoning.
- A router with a safe default. When the classifier is unsure send the question to single step retrieval.
- Training or evaluation data with known complexity labels.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the question to the complexity classifier.
> - Level A goes straight to the LLM with no retrieval.
> - Level B retrieves once and generates from those documents.
> - Level C runs multi step retrieval. Each step retrieves using what the previous step found until the chain is complete.
> - Return the answer and log the chosen level.

### 4.2 Internal processing

The clever part of the paper is how it gets training labels without humans. It runs all three strategies on each training question. If no retrieval already gives the right answer the label is A. Else if single step gives it the label is B. Else the label is C. Questions that no strategy answers fall back to a label based on their dataset. Questions from single hop datasets get B and questions from multi hop datasets get C.

Many production routers use plain naive RAG as the cheapest level and advanced or agentic RAG as the most expensive level as the diagram below shows. The principle is the same. Spend more only when the question needs it.

![An adaptive RAG router mapping naive RAG for simple queries advanced RAG for moderate queries and multi-hop or agentic RAG for complex queries](../images/adaptive-rag/1785794365689-293910839.png)

*This mapping shows exactly how adaptive RAG draws on the full range of techniques covered throughout this course applying each where it fits best.*

### 4.3 Data flow

With a fixed strategy every question follows the same path. With adaptive RAG the classifier output picks the path so easy questions finish in one LLM call while hard questions get several retrieval rounds.

![One fixed strategy being overkill for simple and insufficient for complex and adaptive strategy giving a right-sized approach per query](../images/adaptive-rag/1785794367158-240841014.png)

*This right-sizing is exactly the practical advantage that makes adaptive RAG more efficient overall than any single fixed strategy.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In the paper adaptive routing reached accuracy close to always using multi step retrieval while taking far less time per question. That combination of accuracy and efficiency is the main reason the pattern is popular.

![Matching strategy to complexity producing better overall efficiency and accuracy together](../images/adaptive-rag/1785794368660-766458595.png)

*This balanced improvement is exactly what makes adaptive RAG attractive for production systems facing a genuinely diverse mix of query types.*

### 5.2 Component interaction

- Each strategy can be a module from the modular RAG lesson so adding a new level is just adding a module.
- Self-RAG from the previous lesson decides inside the model. Adaptive RAG decides before the model runs using a separate cheap classifier.
- The multi step strategy builds on multi hop retrieval from the Retrieval module and multi-hop RAG later in this module.
- Fusion RAG in the next lesson takes the opposite approach. It runs several retrievers together on every query and merges their results.

### 5.3 Scalability considerations

Savings depend on your traffic mix. If most questions are level A or B adaptive RAG cuts cost a lot. If almost all questions are complex the classifier only adds latency. Check your real query mix before building it.

### 5.4 Where it fits in production

Adaptive RAG fits general assistants and support bots that see everything from greetings to detailed multi part questions. It is less useful for narrow tools where every question has the same shape.

---

## 6. Examples

### 6.1 Beginner example

The simplest router is a dictionary from label to function with a safe default. Unknown labels go to single step retrieval.

```python
STRATEGIES = {"A": "no retrieval", "B": "single step", "C": "multi step"}

for label in ["A", "C", "maybe"]:
    print(label, "->", STRATEGIES.get(label, STRATEGIES["B"]))
```

Output:

```text
A -> no retrieval
C -> multi step
maybe -> single step
```

### 6.2 Intermediate example

Here the classifier is an LLM with structured output so the label is always A or B or C. If parsing fails it defaults to B. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"

ROUTER_PROMPT = """Classify the user question for a RAG system.
A: can be answered without any documents, such as maths, translation or general knowledge.
B: needs one lookup in the company documents.
C: needs several lookups where one answer leads to the next question."""


class Route(BaseModel):
    label: Literal["A", "B", "C"]
    reason: str


def route(question: str) -> str:
    response = client.responses.parse(
        model=MODEL,
        instructions=ROUTER_PROMPT,
        input=question,
        text_format=Route,
    )
    parsed = response.output_parsed
    return parsed.label if parsed else "B"
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The LangGraph documentation has an Adaptive RAG tutorial where an LLM router sends questions about the indexed documents to the vector store and other questions to web search. Answers then pass through document and hallucination graders. It shows how routing and the self checking ideas from the last two lessons are combined in one graph.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable adaptive RAG router. A small scikit-learn classifier trained on twelve labelled questions plays the role of the complexity classifier. The three strategies are no retrieval and single step and multi step retrieval over four documents.

```python
import re

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

TRAIN = [
    ("What is 15 percent of 200?", "A"),
    ("Translate thank you into Hindi", "A"),
    ("What is the boiling point of water in Celsius?", "A"),
    ("Write a short birthday wish for my friend", "A"),
    ("Who was the head coach of India in 2022?", "B"),
    ("When did India win the T20 World Cup?", "B"),
    ("Where was Rahul Dravid born?", "B"),
    ("Who is the captain of the Indian team?", "B"),
    ("Which state contains the birthplace of the India head coach?", "C"),
    ("In which state was the coach who led India in 2023 born?", "C"),
    ("What is the largest city in the home state of the team captain?", "C"),
    ("Which state is the birthplace of the player who won the award located in?", "C"),
]

DOCS = [
    "Rahul Dravid was the head coach of India from 2021 to 2024.",
    "Rahul Dravid was born in Indore.",
    "Indore is the largest city in Madhya Pradesh.",
    "India won the T20 World Cup in 2007 and 2024.",
]

STOP = {"the", "a", "an", "is", "was", "of", "in", "to", "who", "which", "what", "where", "when", "did", "from", "and"}

router = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(C=10, max_iter=1000))
router.fit([q for q, _ in TRAIN], [label for _, label in TRAIN])


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower())) - STOP


def best_doc(query, exclude=()):
    pool = [d for d in DOCS if d not in exclude]
    return max(pool, key=lambda d: len(words(query) & words(d)))


def no_retrieval(question):
    return []


def single_step(question):
    return [best_doc(question)]


def multi_step(question, hops=3):
    query, seen, found = question, words(question), []
    for _ in range(hops):
        doc = best_doc(query, exclude=found)
        if not words(query) & words(doc):
            break
        found.append(doc)
        query = " ".join(sorted(words(doc) - seen))
        seen |= words(doc)
    return found


STRATEGIES = {"A": no_retrieval, "B": single_step, "C": multi_step}


def adaptive_rag(question):
    label = router.predict([question])[0]
    return label, STRATEGIES[label](question)


for q in [
    "What is 12 times 12?",
    "Who was the head coach of India in 2023?",
    "Which state contains the birthplace of the 2023 India head coach?",
]:
    label, context = adaptive_rag(q)
    print(f"{label} | {q}")
    for doc in context:
        print("    ", doc)
```

Output:

```text
A | What is 12 times 12?
B | Who was the head coach of India in 2023?
     Rahul Dravid was the head coach of India from 2021 to 2024.
C | Which state contains the birthplace of the 2023 India head coach?
     Rahul Dravid was the head coach of India from 2021 to 2024.
     Rahul Dravid was born in Indore.
     Indore is the largest city in Madhya Pradesh.
```

### 7.2 Code explanation

- TRAIN holds questions labelled A or B or C. The TF-IDF and logistic regression pipeline learns to predict the level from the wording.
- no_retrieval returns no context because the LLM can answer level A questions alone.
- single_step returns the one best matching document.
- multi_step retrieves a document and then searches again using only the new words it found. The coach document leads to Rahul Dravid which leads to Indore which leads to Madhya Pradesh.
- adaptive_rag predicts the level and calls the matching strategy. In a real system the returned context goes to the LLM for the final answer.

### 7.3 Best coding practices

- Always keep a default route for unknown or low confidence labels.
- Keep each strategy behind the same function signature so the router stays a simple dictionary lookup.
- Train or test the classifier on your own real questions. Labels from public datasets rarely match your traffic.
- Log the predicted level with every answer so misroutes can be found later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for routing with conditional edges. Its docs include an Adaptive RAG tutorial.
- LlamaIndex RouterQueryEngine which picks among several query engines using an LLM selector.
- scikit-learn or a small fine tuned transformer when you want a cheap trained classifier.

### 8.2 Frameworks

The original Adaptive-RAG code is published by the authors on GitHub. Most teams reimplement only the router and plug in their existing pipelines.

### 8.3 Tools

Use an evaluation set with complexity labels to measure router accuracy. Tracing tools such as LangSmith or Langfuse show which route each question took and how long it ran.

### 8.4 When to use each

Use a trained classifier when you have a few hundred labelled questions and need the lowest latency. Use an LLM router when you have little data or when routes depend on meaning that is hard to learn from a small set.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Saves cost and latency on easy questions.
- Keeps high accuracy on complex questions by sending them to multi step retrieval.
- Avoids hurting simple questions with unnecessary retrieved context.
- New strategies can be added as new routes without touching the others.

### 9.2 Drawbacks

- A misrouted complex question gets a weak strategy and a wrong answer.
- You must build and maintain several pipelines.
- The classifier needs labelled data and drifts as user questions change.

### 9.3 Trade-offs

Adaptive RAG trades extra system complexity for better cost and accuracy together. Routing a hard question too low is usually worse than routing an easy question too high. Tune the classifier so that mistakes lean towards the more capable strategy.

### 9.4 Common mistakes

- Using a large expensive model as the classifier so routing costs as much as it saves.
- No default route so an unexpected label crashes the request.
- Never measuring router accuracy after launch.
- Too many fine grained levels that the classifier cannot tell apart.

---

## 10. Best Practices

### 10.1 Industry standards

Teams usually start with three routes and a default. They log every route decision and review misroutes found through user feedback or failed answers.

### 10.2 Optimization techniques

Short cut obvious cases with rules before the classifier. Greetings and small talk can go to level A without any model call. Questions naming two or more entities with words like whose or which state can go straight to level C.

### 10.3 Performance recommendations

Report router accuracy and end to end answer accuracy and average latency per route. Compare them with always single step and always multi step baselines on the same test set.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

Adaptive-RAG was published at NAACL 2024 by Jeong and colleagues at KAIST. It was tested on single hop datasets such as SQuAD and Natural Questions and TriviaQA and on multi hop datasets such as MuSiQue and HotpotQA and 2WikiMultiHopQA.

### 11.2 Open source implementations

The authors released their code on GitHub. LangGraph publishes an Adaptive RAG tutorial that routes between a vector store and web search. LlamaIndex offers router query engines that follow the same idea.

### 11.3 Production architecture

A typical production design has a cheap router node followed by two or three pipelines of increasing cost. A default route and per route logging sit around them. Some teams also route to different model sizes so easy questions use a small model as well.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an adaptive RAG system with three routes over a small cricket or company knowledge base and compare it with fixed strategies.

### 12.2 Step-by-step implementation

1. Write 60 questions split evenly across levels A and B and C and label them.
2. Implement the three strategies from section 7.
3. Train the scikit-learn router on 40 questions and test it on the other 20.
4. Replace it with the LLM router from section 6.2 and compare accuracy.
5. Measure answer accuracy and latency against always single step and always multi step.

### 12.3 Production-ready approach

A production ready version uses a confidence threshold so low confidence predictions go to the safer route. It retrains the classifier every few months on logged questions and keeps a dashboard of route share and accuracy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is free text classifier output. The model replies Complex. or level C and the dictionary lookup fails. Use structured output with an enum of allowed labels and always call get with a default.

### 13.2 Debugging techniques

When a hard question gets a wrong answer check its route first. If it went to level B the fix is in the classifier not in retrieval. Add the question to the training set with the right label.

### 13.3 Monitoring

Watch the share of traffic per route. A sudden rise in level C often means a new kind of question appeared or the classifier broke after a model or prompt change.

### 13.4 Logging

Log the question and predicted label and confidence and route and latency and whether the user rated the answer as helpful.

### 13.5 Security

Every route must apply the same access control. A no retrieval route must not answer questions about private data from the model's memory and a web route must not leak private question text to an outside search API.

### 13.6 Cost optimization

Most savings come from level A and B traffic. Keep the classifier tiny and add rule based shortcuts for common easy questions so many requests never reach a model at all.

---

## 14. Summary

### 14.1 Key takeaways

- Adaptive RAG classifies each question as A or B or C and routes it to no retrieval or single step or multi step retrieval.
- The paper trains a small classifier using labels created automatically by running all three strategies.
- It keeps accuracy high on hard questions while saving cost on easy ones.

### 14.2 Important points to remember

- Keep the classifier much cheaper than the strategies.
- Always have a default route and lean towards the more capable route when unsure.
- The next lesson covers fusion RAG which runs several retrieval methods on the same query and merges their rankings.

### 14.3 Quick revision

Adaptive RAG puts a cheap complexity classifier in front of several retrieval strategies and sends each question to the cheapest one that can answer it. The next lesson covers fusion RAG which runs multiple retrievals together and combines their results with reciprocal rank fusion.

