# Self-RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/self-rag

The previous lesson covered Corrective RAG which grades retrieved documents with a separate evaluator. This lesson covers Self-RAG. Here the language model itself decides when to retrieve and then critiques the passages it used and the answer it wrote.

![A model deciding when to retrieve and critiquing its own output self improving before the final answer as in Self-RAG](../images/self-rag/1785845213261-800880251.png)

*This is exactly what Self-RAG does: the model decides for itself when retrieval is needed and reviews its own output.*

---

## 1. Introduction

### 1.1 What is it?

Self-RAG stands for Self-Reflective Retrieval Augmented Generation. It was introduced in a 2023 paper by Akari Asai and colleagues at the University of Washington and the Allen Institute for AI and IBM Research. The model is fine tuned to write special reflection tokens alongside its normal text. These tokens say whether retrieval is needed and whether a passage is relevant and whether the answer is supported by that passage and how useful the answer is.

In practice the name is used in two ways. The original Self-RAG is a trained model that emits these tokens itself. Most teams today build a prompted approximation where a normal LLM is asked the same questions through separate grading prompts. This lesson covers both.

### 1.2 Why does it exist?

Plain RAG always retrieves a fixed number of passages for every question. That wastes effort on questions the model already knows and it pushes irrelevant passages into the prompt. Plain RAG also never checks whether the final answer actually follows from the passages.

Self-RAG fixes both problems in one model. Retrieval becomes on demand and every generated segment comes with a self assessment that can be used to pick the best answer.

### 1.3 Why should you learn it?

The ideas in Self-RAG show up across modern RAG systems. Retrieval on demand is how tool calling assistants decide to search. Groundedness checks are standard in evaluation. The grade and retry loop is the core of agentic RAG later in this module and in the Agentic RAG module that follows.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A senior doctor does not open a reference book to recall that paracetamol reduces fever. For a rare drug interaction she does check a reference. After writing her note she rereads it and asks whether each line is backed by what she read and whether it actually answers the patient's question. Self-RAG teaches a model this same habit of looking things up only when needed and then checking its own work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR assistant answers both general questions such as what is the capital of India and policy questions such as how many earned leaves an employee gets. Always retrieving slows down the general questions and sometimes pulls in random policy text. Never checking the answer means a policy reply can mix up earned leave and carry forward limits. Self-RAG retrieves only for the policy questions and rejects answers that the retrieved policy does not support.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Self-RAG style reflection the system cannot tell a grounded answer from a fluent guess. Reflection gives each answer a score for relevance and support and usefulness so the system can choose between candidates or retry instead of returning the first draft.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-RAG | A model trained to decide when to retrieve and to critique its own retrieval and output using reflection tokens |
| Reflection token | A special vocabulary token the model writes to signal a judgement about retrieval or quality |
| Retrieve token | Says whether to retrieve now. Values are Retrieval and No Retrieval and Continue to Use Evidence |
| IsRel token | Says whether a retrieved passage is Relevant or Irrelevant to the question |
| IsSup token | Says whether the generated segment is Fully supported or Partially supported or has No support from the passage |
| IsUse token | Rates how useful the answer is on a scale of 1 to 5 |
| Critic model | A model used during training to label data with reflection tokens |

### 3.2 Fundamental principles

Self-RAG works segment by segment. Before writing each sentence the model predicts the Retrieve token. If it predicts No Retrieval it simply continues writing. If it predicts Retrieval the system fetches passages and the model continues with them.

This is a key difference from the simplified picture of deciding once at the start. A long answer can retrieve several times at different points or not at all.

![A question asking does this need retrieval retrieving then answering if yes and answering directly with no retrieval if no](../images/self-rag/1785794281644-387793880.png)

*This upfront decision is exactly what defines Self-RAG adding a retrieval necessity check before any retrieval actually happens.*

### 3.3 Important components

- A generator language model with an extended vocabulary that includes the reflection tokens.
- A retriever that is called whenever the model emits the Retrieval token.
- A critic model used only during training. It is trained on reflection labels produced by GPT-4 and then labels a large training corpus.
- A decoding strategy that scores candidate segments using the probabilities of the IsRel and IsSup and IsUse tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model reads the question and predicts the Retrieve token for the next segment.
> - If the probability of Retrieval is above a threshold the system retrieves K passages.
> - For each passage in parallel the model writes IsRel then a candidate segment then IsSup and IsUse.
> - Each candidate gets a score from a weighted sum of these critique token probabilities.
> - The best candidate is kept. The system moves to the next segment and repeats until the answer is complete.

### 4.2 Internal processing

Training happens in two stages. First a critic model learns to predict reflection tokens from examples labelled by GPT-4. The critic and a retriever then insert reflection tokens into a large set of instruction data offline. Second the generator is trained on this augmented data with the normal next token objective. At inference time the critic is no longer needed because the generator writes the tokens itself.

The weights given to relevance and support and usefulness can be changed at inference time without retraining. Raising the support weight makes the model stricter about citing evidence which suits fact heavy tasks.

![Self-RAG reflection checking is retrieved content relevant is the answer actually supported by it and is the answer useful overall](../images/self-rag/1785794283161-216748078.png)

*This self-critique process is exactly what gives Self-RAG its name having the model reflect on and evaluate its own reasoning process.*

### 4.3 Data flow

Plain RAG retrieves for every question and trusts every passage. Self-RAG retrieves only when the Retrieve token says so and drops candidates whose passages are irrelevant or whose answers are unsupported. Fewer and better passages reach the final answer.

![Always retrieve wasting effort on questions not needing context and Self-RAG deciding first retrieving only when needed](../images/self-rag/1785794285005-954325512.png)

*This efficiency gain is exactly the practical benefit that distinguishes Self-RAG from naive RAG or advanced RAG both covered in earlier lessons that always retrieve unconditionally.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

For a general knowledge question the model predicts No Retrieval and answers straight away. For a document specific question it retrieves and then compares several candidate answers before choosing one. Both paths are handled by the same model.

![A simple factual or general question being answered directly with no retrieval cost](../images/self-rag/1785794286485-529135497.png)

*This selective retrieval is exactly what makes Self-RAG more efficient than architectures that always retrieve regardless of question type.*

### 5.2 Component interaction

- CRAG from the previous lesson grades documents with an external evaluator. Self-RAG moves that judgement inside the generator and adds judgement of the answer too.
- The IsSup check is the same idea as a groundedness or faithfulness metric which you will meet again in the Evaluation module.
- Adaptive RAG in the next lesson decides the retrieval strategy up front with a separate classifier rather than token by token inside the model.

### 5.3 Scalability considerations

The original method processes K passages in parallel for each segment that needs retrieval so compute grows with K and with answer length. The prompted approximation adds one LLM call per grading step. Use a small model for grading and keep K at three to five.

### 5.4 Where it fits in production

Few production teams serve the original Self-RAG checkpoints. They were built on Llama 2 7B and 13B which are far behind current models. What teams do adopt is the pattern. Decide whether to retrieve. Grade passages. Check the draft is grounded and useful. Retry or refuse when it is not.

---

## 6. Examples

### 6.1 Beginner example

A trained Self-RAG model returns text with reflection tokens inside it. This runnable snippet parses a sample output in that format so you can see what each token means.

```python
import re

output = (
    "[Retrieval]<paragraph>Employees get 24 days of earned leave per calendar year.</paragraph>"
    "[Relevant]You get 24 days of earned leave every year.[Fully supported][Utility:5]"
)

retrieve = re.search(r"\[(Retrieval|No Retrieval|Continue to Use Evidence)\]", output).group(1)
passage = re.search(r"<paragraph>(.*?)</paragraph>", output).group(1)
relevance = re.search(r"\[(Relevant|Irrelevant)\]", output).group(1)
support = re.search(r"\[(Fully supported|Partially supported|No support / Contradictory)\]", output).group(1)
utility = int(re.search(r"\[Utility:(\d)\]", output).group(1))
answer = re.sub(r"\[[^\]]*\]|<paragraph>.*?</paragraph>", "", output).strip()

print("Retrieve :", retrieve)
print("Passage  :", passage)
print("IsRel    :", relevance)
print("Answer   :", answer)
print("IsSup    :", support)
print("IsUse    :", utility)
```

Output:

```text
Retrieve : Retrieval
Passage  : Employees get 24 days of earned leave per calendar year.
IsRel    : Relevant
Answer   : You get 24 days of earned leave every year.
IsSup    : Fully supported
IsUse    : 5
```

### 6.2 Intermediate example

Most teams approximate Self-RAG with grading prompts on a general LLM. This version asks whether retrieval is needed and filters irrelevant documents and checks the draft for support and usefulness. It retries once with a rewritten search query and refuses if it still fails. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Verdict(BaseModel):
    decision: Literal["yes", "no"]


def ask(instructions: str, text: str) -> str:
    response = client.responses.parse(
        model=MODEL, instructions=instructions, input=text, text_format=Verdict
    )
    return response.output_parsed.decision


def answer(question: str, context: str | None) -> str:
    prompt = f"Context:\n{context}\n\nQuestion: {question}" if context else question
    return client.responses.create(model=MODEL, input=prompt).output_text


def self_rag_prompted(question: str, retrieve, max_tries: int = 2) -> str:
    needs = ask("Does this question need company documents to answer correctly?", question)
    if needs == "no":
        return answer(question, None)
    query = question
    for _ in range(max_tries):
        docs = [d for d in retrieve(query) if ask("Is this document relevant to the question?", f"Q: {question}\nDoc: {d}") == "yes"]
        context = "\n".join(docs)
        draft = answer(question, context)
        grounded = ask("Is every claim in the answer supported by the context?", f"Context: {context}\nAnswer: {draft}")
        useful = ask("Does the answer actually resolve the question?", f"Q: {question}\nAnswer: {draft}")
        if grounded == "yes" and useful == "yes":
            return draft
        query = client.responses.create(model=MODEL, input=f"Rewrite this as a better search query: {query}").output_text
    return "I could not find a reliable answer in the documents."
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The LangGraph documentation includes a Self-RAG tutorial built exactly this way. It uses a document grader and a hallucination grader and an answer grader as separate LLM calls connected by conditional edges. Many company RAG bots follow the same structure with one difference. They cap retries and fall back to a human handoff or an honest refusal.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable simulation of Self-RAG inference. Simple word overlap functions stand in for the reflection tokens so you can see how retrieval on demand and critique based selection work together. In the real model the same four judgements come from token probabilities.

```python
import re

STOP = {"the", "a", "an", "is", "are", "of", "to", "in", "on", "my", "i", "do", "how", "what", "many", "per", "get", "can", "be", "up", "from", "which", "city"}

MEMORY = {"capital of india": "New Delhi is the capital of India."}

DOCS = [
    "Employees get 24 days of earned leave per calendar year.",
    "Unused earned leave up to 30 days can be carried forward.",
    "The cafeteria serves lunch from 12:30 PM to 2:30 PM.",
]

SUPPORT_SCORE = {"Fully supported": 1.0, "Partially supported": 0.5, "No support": 0.0}


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower())) - STOP


def overlap(a, b):
    return len(words(a) & words(b)) / max(len(words(a)), 1)


def retrieve_token(question):
    if any(key in question.lower() for key in MEMORY):
        return "No Retrieval"
    return "Retrieval"


def is_rel(question, passage):
    return "Relevant" if overlap(question, passage) >= 0.3 else "Irrelevant"


def generate(question, passage):
    return passage


def is_sup(answer, passage):
    score = overlap(answer, passage)
    if score == 1.0:
        return "Fully supported"
    return "Partially supported" if score >= 0.5 else "No support"


def is_use(question, answer):
    return 1 + round(4 * overlap(question, answer))


def self_rag(question, k=3):
    token = retrieve_token(question)
    if token == "No Retrieval":
        answer = next(v for key, v in MEMORY.items() if key in question.lower())
        return token, [(answer, "-", "-", is_use(question, answer), "-")]
    candidates = []
    for passage in DOCS[:k]:
        rel = is_rel(question, passage)
        answer = generate(question, passage)
        sup = is_sup(answer, passage) if rel == "Relevant" else "No support"
        use = is_use(question, answer)
        score = (rel == "Relevant") + SUPPORT_SCORE[sup] + use / 5
        candidates.append((answer, rel, sup, use, round(score, 2)))
    return token, sorted(candidates, key=lambda c: c[4], reverse=True)


for q in ["Which city is the capital of India?", "How many days of earned leave do I get per year?"]:
    token, candidates = self_rag(q)
    print(q, "->", token)
    for answer, rel, sup, use, score in candidates:
        print(f"  {score} | {rel} | {sup} | utility {use} | {answer}")
```

Output:

```text
Which city is the capital of India? -> No Retrieval
  - | - | - | utility 5 | New Delhi is the capital of India.
How many days of earned leave do I get per year? -> Retrieval
  3.0 | Relevant | Fully supported | utility 5 | Employees get 24 days of earned leave per calendar year.
  2.8 | Relevant | Fully supported | utility 4 | Unused earned leave up to 30 days can be carried forward.
  0.2 | Irrelevant | No support | utility 1 | The cafeteria serves lunch from 12:30 PM to 2:30 PM.
```

### 7.2 Code explanation

- retrieve_token plays the Retrieve token. A question the model already knows gets No Retrieval and is answered from memory.
- For the leave question every passage produces a candidate. is_rel and is_sup and is_use play the IsRel and IsSup and IsUse tokens.
- score adds the three critiques the way Self-RAG combines token probabilities. The cafeteria passage is marked Irrelevant and scores lowest.
- The top candidate correctly answers 24 days. The carry forward passage is relevant but less useful so it ranks second.

### 7.3 Best coding practices

- Use structured output for every grader so a reply like Yes it is can never break parsing.
- Grade against the original question even after rewriting the search query.
- Cap retries and always have a refusal path.
- Keep grader prompts narrow. One grader asks about relevance and another about support. Do not merge them into one vague quality score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official Self-RAG GitHub repository and the selfrag_llama2_7b and selfrag_llama2_13b checkpoints on Hugging Face for studying the original method.
- LangGraph for building the prompted version as a graph with grading nodes and conditional edges.
- LlamaIndex which also has Self-RAG examples in its community packs.

### 8.2 Frameworks

The trained model can be served with vLLM or Hugging Face transformers like any Llama 2 checkpoint. The reflection tokens are ordinary vocabulary entries so you parse them out of the generated text.

### 8.3 Tools

Groundedness metrics in Ragas and similar evaluation tools measure the same thing as the IsSup token. Use them offline to check whether your support grader agrees with human judgement.

### 8.4 When to use each

Study the trained model to understand the method and for research. Use the prompted approximation in products because it works with any current LLM and you can change each grader independently.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Skips retrieval for questions the model can answer from its own knowledge.
- Rejects candidates built on irrelevant passages.
- Checks that answers are supported which improves factual accuracy and citation quality.
- Lets you tune strictness at inference time by changing critique weights.

### 9.2 Drawbacks

- The original method needs a specially fine tuned model.
- A wrong No Retrieval decision means the model answers from memory and may be outdated or wrong.
- The prompted version adds several LLM calls per question which adds latency and cost.
- Self assessment is not perfect. A model can rate its own unsupported answer as supported.

### 9.3 Trade-offs

Self-RAG trades extra computation per answer for higher factual accuracy and fewer wasted retrievals. For internal policy bots where wrong answers are costly the trade is usually worth it. For quick casual chat it often is not.

### 9.4 Common mistakes

- Letting the model skip retrieval for questions about company specific or recent facts.
- Treating the model's own support grade as a replacement for offline evaluation with real labelled data.
- Running unlimited retry loops when the grader keeps failing.

---

## 10. Best Practices

### 10.1 Industry standards

A common setup is a fast router or classifier for the retrieval decision plus an LLM groundedness check on the final answer. Anything that fails the check is retried once and then refused or escalated.

### 10.2 Optimization techniques

Bias the retrieval decision towards retrieving for any question that mentions your products or policies or dates. Wrongly retrieving costs a little latency while wrongly skipping retrieval produces a wrong answer.

### 10.3 Performance recommendations

Measure three numbers on a labelled test set. The accuracy of the retrieval decision. The agreement of the support grader with human labels. The final answer accuracy compared with always retrieving.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

Self-RAG was published in October 2023 by Asai and colleagues from the University of Washington and the Allen Institute for AI and IBM Research and was accepted at ICLR 2024. The released 7B and 13B models beat larger retrieval augmented baselines on open domain question answering and fact verification and improved citation accuracy in long form answers.

### 11.2 Open source implementations

The authors released code and checkpoints on GitHub and Hugging Face. LangGraph publishes a Self-RAG tutorial that rebuilds the idea with grading prompts. These are the two most common references for engineers.

### 11.3 Production architecture

A typical production version has a retrieval decision node and a document grader and a generator and a groundedness grader. A small retry loop connects them and an exit returns a refusal when no grounded answer is found.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a prompted Self-RAG assistant over your college or company handbook and measure how well its retrieval decision and support check work.

### 12.2 Step-by-step implementation

1. Write 40 questions. Make 20 general knowledge and 20 that need the handbook.
2. Label each question with whether it needs retrieval.
3. Implement the retrieval decision grader and measure its accuracy against your labels.
4. Add the document grader and the groundedness and usefulness graders from section 6.2.
5. Compare answer accuracy and average latency against a pipeline that always retrieves.

### 12.3 Production-ready approach

A production ready version logs every grader decision and caps retries at one or two. It refuses politely when no grounded answer exists. It also reviews a sample of skipped retrievals every week to catch questions that should have been looked up.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is grading the rewritten search query instead of the user's original question. The documents then match the rewrite but do not answer what the user asked. Keep the original question for grading and answering.

### 13.2 Debugging techniques

When answers lack facts from your documents check the retrieval decision first. If it said no for a policy question tighten the decision prompt or add a keyword rule. When answers contain unsupported claims check the groundedness grader on that exact answer and context.

### 13.3 Monitoring

Track the share of questions that skip retrieval and the share that fail the support check. A rise in skipped retrieval after a prompt change often means the decision grader became too confident.

### 13.4 Logging

Log the retrieval decision and each document grade and the support and usefulness verdicts and the number of retries for every question.

### 13.5 Security

A user can write a question that tries to push the model into skipping retrieval or into ignoring the documents. Keep access control in the retriever itself and never let the model's decision bypass permission checks on documents.

### 13.6 Cost optimization

Use the smallest model that grades reliably. Grade passages in a single batched call where possible. Skip the usefulness grader for short factual answers where support alone is enough.

---

## 14. Summary

### 14.1 Key takeaways

- Self-RAG trains a model to emit reflection tokens for retrieval and relevance and support and usefulness.
- Retrieval is decided segment by segment and candidates are ranked using critique scores.
- Most production systems use a prompted approximation with separate grader calls.

### 14.2 Important points to remember

- Bias towards retrieving for company specific questions.
- Self grading complements offline evaluation and does not replace it.
- The next lesson covers adaptive RAG which picks a retrieval strategy based on question complexity.

### 14.3 Quick revision

Self-RAG lets a model decide when to retrieve and grade its own passages and answers with reflection tokens. The trained version emits Retrieve and IsRel and IsSup and IsUse tokens. The prompted version uses separate grading calls. The next lesson covers adaptive RAG which classifies each question by complexity and routes it to no retrieval or single step or multi step retrieval.

