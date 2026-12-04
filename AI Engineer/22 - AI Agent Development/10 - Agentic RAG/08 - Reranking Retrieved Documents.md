# Reranking Retrieved Documents

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reranking-retrieved-documents

A fast search is good at finding documents that are roughly on topic. It is not good at putting the single best one first. A document that repeats the query words often can rank above the one that actually answers the question. **Reranking** adds a second pass. The first search keeps a short list of candidates such as twenty. A slower and more careful model then reads the question together with each candidate and scores how well it answers. Only the best few go to the model that writes the reply.

![A two stage search. Thousands of chunks go through a fast first stage search that keeps 20. A reranker reads the question with each one. The best 3 are kept and the model answers from them](../images/aad-reranking-retrieved-documents/overview.png)

*The fast search finds candidates. The careful reranker decides which few the model sees.*

This lesson explains why two stages beat one and how rerankers judge relevance. You will also learn how to size each stage. A Python example then shows a reranker lifting the notice with the actual timings to the top for a visitor's question.

---

## 1. Understanding Reranking

These words describe the two stages.

- **First stage retrieval:** A fast search over everything that returns a candidate list.
- **Candidate set:** The short list the first stage returns such as the top 20.
- **Reranker:** A model that scores each candidate against the question and sorts them again.
- **Bi encoder:** Turns the question and each document into vectors separately. Documents are encoded ahead of time so search is fast.
- **Cross encoder:** Takes a question and a single document as one input and outputs a relevance score. Slower but sharper.
- **LLM reranker:** A general model asked to score or order the candidates.
- **Cut off:** How many reranked results to keep and the lowest score allowed.

> 💡 **Think of It Like This**
> 
> Think of the district cricket trials in Nanded. Five hundred boys turn up. A quick fitness test in the morning cuts the list to thirty. It is fast and rough and a few good players slip through it unnoticed.
> 
> In the afternoon the coach watches each of the thirty bat and bowl. He picks the final eleven. Watching all five hundred that carefully would take a week.
> 
> **The fitness test is the first stage search and the coach is the reranker. Those final eleven are the few documents the model sees.**

---

## 2. A Real Story: Forty Pilgrims in the Sun

Nanded is home to Takht Sachkhand Sri Hazur Sahib. Pilgrims arrive by the trainload during festival seasons and many are elderly.

### 2.1 The Setup

A volunteer group in Nanded helps pilgrims find rest houses and langar and transport. They added an assistant over their own notes about a gurdwara near the station where they serve. Coordinator Harpreet Kaur wanted quick answers for groups arriving at odd hours. A volunteer developer named Gurmeet Singh used one search and passed the top two notes to the model.

### 2.2 What Went Wrong

A group leader asked whether the langar hall was open in the afternoon. The notes had a general notice about langar and one about langar seva and one about the history of the hall. These repeated the words langar and hall many times. The short notice with the actual timings mentioned them once. It ranked fourth and never reached the model.

The reply said langar is served free to all visitors every day. So the group of forty arrived at 3:15 PM. Inside they found the hall closed for cleaning until 4 PM and many elderly pilgrims had to wait in the afternoon sun.

![Two rows of rankings. The first stage ranked langar general first and langar seva second and hall history third and langar timings fourth. After reranking langar timings was first followed by langar general and langar seva and hall history](../images/aad-reranking-retrieved-documents/before-after.png)

*The notice that answered the question was in the list all along. Reranking moved it from fourth to first.*

### 2.3 Adding a Second Pass

Gurmeet kept the fast search and added a reranker after it.

> 💡 **Step by Step**
> 
> - The first search now keeps the top five notes instead of the top two.
> - A reranker reads the question together with each of the five notes and gives each a score.
> - It rewards notes that answer what was asked. A question about the afternoon rewards a note that lists times.
> - The notes are sorted by the reranker's score and the top two go to the model.
> - The timings note now comes first and the reply warns about the cleaning hour.

---

## 3. Why Two Stages

The careful scorer is too slow to run on every document. The fast search is too rough to trust for the final order. Two stages give the best of both.

| Stage | Looks At | Speed | Job |
|---|---|---|---|
| First stage | Every chunk in the index | Milliseconds | Do not miss the answer. Keep a generous list |
| Reranker | Only the candidate list | Tens to hundreds of milliseconds | Put the true answer first |
| Model | Only the kept few | Seconds | Write the reply from the best evidence |

The first stage should aim for recall. It only needs the answer somewhere in its list. The reranker aims for precision so the answer ends up at the top.

> **Golden Rule**
> 
> Keep a wider list from the first stage when you add a reranker. A reranker can only promote a document that the first stage kept.

---

## 4. How Rerankers Judge

Rerankers see the question and the document together. That is what makes them sharper than the first stage.

![Two rows. A bi encoder turns the question into a vector and compares it with vectors stored ahead of time which is fast but rough. A cross encoder reads the question and one document together and gives a relevance score for that pair which is slow but sharp](../images/aad-reranking-retrieved-documents/bi-vs-cross.png)

*A bi encoder never sees the question and document side by side. A cross encoder always does.*

- **Cross encoder rerankers:** Small models trained to score a question and document pair. Fast enough for twenty to a hundred candidates.
- **LLM pointwise scoring:** The model scores each candidate on its own. For example zero to three for how well it answers.
- **LLM listwise ordering:** The model sees all candidates at once and returns them in order. Fewer calls but long prompts.
- **Rules on top:** Simple boosts help. A question about a time rewards documents with times in them.

In a real system the reranker is usually a trained model rather than rules. The sentence-transformers library loads open cross encoders in a few lines. The first run downloads a small model of about 90 MB from Hugging Face.

```python
from sentence_transformers import CrossEncoder

reranker = CrossEncoder("cross-encoder/ms-marco-MiniLM-L6-v2")

question = "Is the langar hall open in the afternoon?"
candidates = [
    "Langar is served free to all visitors every day.",
    "Visitors can join langar seva in the langar hall kitchen.",
    "Langar is served from 5 AM to 11 PM. The hall closes for cleaning from 3 PM to 4 PM.",
]

for hit in reranker.rank(question, candidates, top_k=2, return_documents=True):
    print(round(float(hit["score"]), 2), hit["text"])

```

`rank` scores every pair of question and candidate and returns them sorted with a `corpus_id` and `score` and with `return_documents=True` the text too. The scores are raw model outputs so a higher number is better but the scale is not a probability. Other common choices are the open BAAI bge-reranker models and hosted rerank APIs from Cohere and Voyage AI and Jina AI. All of them follow the same pattern of one query against a list of candidates.

---

## 5. Sizing the Stages

A few numbers control the cost and quality of reranking.

| Setting | Typical Value | Effect |
|---|---|---|
| First stage size | 20 to 100 | Bigger finds more answers but costs more to rerank |
| Kept after rerank | 3 to 5 | Fewer keeps the prompt focused and cheaper |
| Lowest score kept | Set from test data | Drops weak matches even if they rank in the top few |
| Time budget | Under half a second | Limits how many candidates can be reranked |

If every kept document scores low the agent should treat it as no good result. It can then rewrite the query or say it could not find an answer. This is covered in **Corrective Retrieval Strategies** later in this module.

---

## 6. Rerank Visitor Questions in Python

This example runs two visitor questions through a first stage that counts repeated words. It then runs a reranker that reads each candidate against the question. The reranker is a scripted stand in for a cross encoder or an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

FIRST_K, KEEP = 5, 2
STOP = {"the", "a", "is", "are", "for", "of", "to", "in", "at", "and", "can", "i", "do", "we", "on", "from", "with", "what", "where", "how"}

DOCS = {
    "langar-general": "Langar is served free to all visitors every day. Volunteers serve langar in the langar hall.",
    "langar-seva": "Visitors can join langar seva in the langar hall kitchen.",
    "hall-history": "The main hall was rebuilt in 2008 and the langar hall was expanded to seat 5,000.",
    "langar-timings": "Langar is served from 5 AM to 11 PM. The hall closes for cleaning from 3 PM to 4 PM.",
    "wheelchair": "Wheelchairs are available at Gate 1 for elderly visitors and visitors with a disability.",
    "stay-rules": "Visitors can stay in the yatri niwas for up to three nights. Rooms are booked near Gate 1.",
    "parking": "Parking for buses and cars is near the Gate 2 entrance. Parking is free.",
}

QUESTIONS = [
    ("Is the langar hall open in the afternoon?", "langar-timings"),
    ("Where can elderly visitors get a wheelchair?", "wheelchair"),
]


def words(text):
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP]


def first_stage(query, k=FIRST_K):
    q = set(words(query))
    scored = [(sum(words(t).count(w) for w in q), -i, d) for i, (d, t) in enumerate(DOCS.items())]
    return [d for s, _, d in sorted(scored, reverse=True)[:k]]


def llm_rerank_score(query, doc):
    q, text = query.lower(), DOCS[doc].lower()
    score = len(set(words(q)) & set(words(text))) / max(len(set(words(q))), 1)
    if re.search(r"\b(morning|afternoon|evening|night)\b|\d ?(am|pm)", q) and re.search(r"\d ?(am|pm)", text):
        score += 1.0
    if "where" in q and re.search(r"\bgate \d\b", text):
        score += 0.5
    return round(score, 2)


def rerank(query, candidates):
    scored = sorted(((llm_rerank_score(query, d), d) for d in candidates), key=lambda x: -x[0])
    return scored


for question, want in QUESTIONS:
    first = first_stage(question)
    reranked = rerank(question, first)
    kept = [d for _, d in reranked[:KEEP]]
    print(f"Q: {question}")
    print(f"  first stage top {FIRST_K}: {first}")
    print(f"  first stage would pass: {first[:KEEP]}  {'has the answer' if want in first[:KEEP] else 'MISSES the answer'}")
    print("  reranker scores")
    for score, d in reranked:
        print(f"    {d:<16} {score}")
    print(f"  after rerank pass: {kept}  {'has the answer' if want in kept else 'MISSES the answer'}")
    print()
```

### 6.2 What You Will See

Save the file as `langar_rerank.py` and run `python langar_rerank.py`.

```text
Q: Is the langar hall open in the afternoon?
  first stage top 5: ['langar-general', 'langar-seva', 'hall-history', 'langar-timings', 'wheelchair']
  first stage would pass: ['langar-general', 'langar-seva']  MISSES the answer
  reranker scores
    langar-timings   1.5
    langar-general   0.5
    langar-seva      0.5
    hall-history     0.5
    wheelchair       0.0
  after rerank pass: ['langar-timings', 'langar-general']  has the answer

Q: Where can elderly visitors get a wheelchair?
  first stage top 5: ['wheelchair', 'langar-general', 'langar-seva', 'stay-rules', 'hall-history']
  first stage would pass: ['wheelchair', 'langar-general']  has the answer
  reranker scores
    wheelchair       1.0
    stay-rules       0.75
    langar-general   0.25
    langar-seva      0.25
    hall-history     0.0
  after rerank pass: ['wheelchair', 'stay-rules']  has the answer
```

### 6.3 How the Code Works

1. **first_stage.** Counts how often query words appear in each note. Notes that repeat langar and hall score high even if they do not answer.
2. **llm_rerank_score.** Scores the share of query words a note covers. It adds a boost when a time question meets a note with times and when a where question meets a note with a gate.
3. **rerank.** Sorts the first stage candidates by the reranker score.
4. **KEEP.** Only the top two go forward. That is why the order matters so much.

Look at the first question. The timings note was fourth after the first stage and would not have reached the model. After reranking it was first. The second question was already right and the reranker kept it at the top.

### 6.4 Try These Changes Yourself

1. Set `FIRST_K` to 3 and see the reranker fail because the timings note was never kept.
2. Ask whether rooms can be booked at night and add a boost for notes about the reception.
3. Drop any note with a reranker score below 0.4 and see which questions end with fewer than two notes.

---

## 7. Common Mistakes

Reranking is one of the best value upgrades to RAG. These mistakes waste it.

### 7.1 Mistakes Teams Make

- Keeping only a few first stage results so the answer is gone before reranking.
- Running the slow reranker over the whole index instead of the candidates.
- Passing every reranked result to the model instead of the best few.
- Ignoring low reranker scores and answering from weak matches.
- Never testing whether reranking improves answers on real questions.
- Reranking with a model that never sees the question and document together.

> **Golden Rule**
> 
> Judge your reranker by how often the right document lands in the kept few. That number decides answer quality more than any prompt.

---

## 8. Interview Questions

These questions check whether you understand reranking.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why rerank? | The fast search finds candidates but does not put the best one first reliably. |
| What does the first stage optimise for? | Recall. The answer only needs to be somewhere in its list. |
| What is a cross encoder? | A model that scores a question and document pair by reading both at once. |
| Why not use a cross encoder for all documents? | It is too slow to run on the whole index. |
| How many results should you keep after reranking? | Usually three to five with a minimum score. |
| What should happen when all reranked scores are low? | Treat it as no good result and rewrite or say so. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use a fast first stage for recall and a reranker for precision.
- Rerankers read the question and document together.
- Keep a wide first stage list and a small reranked list.
- Drop low scoring results even if they rank near the top.
- Measure how often the right document lands in the kept few.

### 9.2 What Comes Next

Some questions need a second search based on what the first one found. The next lesson **Iterative Retrieval** shows how an agent searches in rounds.

