# Document Selection and Filtering

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-document-selection-and-filtering

Retrieval finds documents that match the words of a question. It does not know who is asking or which documents still apply. A teacher in one district can get the circular for another district. Last year's replaced rule can outrank this year's rule. Notices meant only for principals can reach a teacher. The same circular forwarded five times can fill the prompt. **Document selection and filtering** is the step between retrieval and the model. It decides which retrieved documents are allowed into the prompt.

![A selection funnel in two rows. Seven documents are found. Same district leaves 6. Not superseded leaves 5. Allowed for this role leaves 4. Relevant enough leaves 3. No duplicates leaves 2. Within the word budget leaves 1 which is sent to the model](../images/aad-document-selection-and-filtering/overview.png)

*Each filter removes one kind of wrong document. What reaches the model is small and correct.*

This lesson covers filters that use document details like district and date and audience. It then covers the cleaning that follows such as removing duplicates. You will also see where in the system each filter should run. A Python example then takes seven circulars through the full funnel for one teacher's question.

---

## 1. Understanding Document Selection

These words describe the parts of selection.

- **Metadata:** Details stored with each document such as district and date and audience and status.
- **Metadata filter:** A rule that keeps or drops documents based on those details.
- **Supersession:** When a newer document replaces an older one. The older one should no longer answer questions.
- **Access filter:** A rule that drops documents the user is not allowed to see.
- **Near duplicate:** Two documents with the same content such as a circular and its forwarded copy.
- **Relevance floor:** The lowest score a document needs to stay among the results.
- **Token budget:** The most text the prompt can hold for documents.

> 💡 **Think of It Like This**
> 
> Think of the notice board in the corridor of a school in Jhansi. Every Monday the office staff take down last year's notices and any notice meant for another school. Staff only notices go to the staff room board.
> 
> When the same notice has been pinned three times two copies come down. The board only has room for a few sheets so the most important ones go up.
> 
> **Taking down old notices is supersession. Moving staff notices is the access filter. Removing extra copies is deduplication. The size of the board is the token budget.**

---

## 2. A Real Story: The Wrong District's Holiday

Schools in different districts of Uttar Pradesh often get slightly different winter vacation dates. Circulars from each district office arrive every year.

### 2.1 The Setup

A teachers association in Jhansi kept a shared library of circulars from the district offices. Its secretary Ramesh Pal asked developer Shalini Yadav to build an assistant so teachers could ask questions instead of searching through PDFs. Shalini searched the whole library and passed the top results to the model.

### 2.2 What Went Wrong

A teacher asked when the winter vacation started this year. The top result was the circular from Lalitpur district because it matched the words best. So the reply said 25 December. That teacher told parents in her class meeting that school would close on 25 December. The Jhansi circular said 31 December and the school had to send a correction home.

Other problems surfaced the same month. Last year's holiday circular sometimes ranked above this year's. A notice asking principals to submit duty rosters showed up in answers to teachers. One circular forwarded five times took up most of the prompt.

![Two rows. With no selection the Lalitpur circular ranked first and parents were told school closes 25 December. With selection only the Jhansi 2026 circular was sent and the correct date of 31 December was given](../images/aad-document-selection-and-filtering/before-after.png)

*The right circular was always in the library. Selection made sure it was the only one the model saw.*

### 2.3 Adding a Selection Step

Shalini added details to every circular and a selection step after search.

> 💡 **Step by Step**
> 
> - Every circular now carries its district and date and audience and whether a newer circular replaced it.
> - After search the step keeps only circulars for the teacher's own district.
> - Circulars marked as replaced are dropped. Principal only circulars are dropped for teachers.
> - Results below a relevance floor are dropped and forwarded copies are reduced to one.
> - The remaining circulars are added in order of relevance until the word budget is used.

---

## 3. Filters That Use Metadata

Most selection mistakes are caught by simple rules on document details. Those details must be stored when documents are indexed.

![What each selection filter protects against. The district filter stops the wrong place and the superseded filter stops old rules. Leaks are stopped by the role filter. Removing duplicates stops wasted space and a budget stops long prompts](../images/aad-document-selection-and-filtering/protects.png)

*Each filter guards against one kind of mistake. The role filter guards against the most serious one.*

- **Place:** District or branch or region filters keep local rules local.
- **Time:** Mark replaced documents at indexing time and drop them at query time.
- **Audience:** Drop documents meant for other roles.
- **Product or topic:** A question about one product should not pull in the manual for another.

> **Golden Rule**
> 
> Store place and date and audience and status with every document when you index it. Filters cannot use details that were never saved.

---

## 4. Cleaning What Remains

After the filters a few more steps keep the prompt small and useful.

- **Remove duplicates:** Strip forwarding marks and compare the text. Keep one copy of each.
- **Apply a relevance floor:** Drop documents that only touch the topic. A notice about sports week does not help with vacation dates.
- **Order sensibly:** Put the most relevant and newest documents first because models use text at the start of a long prompt more reliably than text buried in the middle.
- **Respect the budget:** Add documents until the budget is used and log the ones left out.

---

## 5. Where Filters Run

Some filters can run inside the search itself. Others run after it. The choice matters for both speed and safety.

| Filter | Best Place | Why |
|---|---|---|
| Access and role | In the database query | Documents a user may not see should never leave the database |
| District and product | Inside the search when supported | Search only the right slice and get better matches |
| Superseded documents | At indexing or inside the search | Old rules should never compete with new ones |
| Duplicates and relevance floor | After the search | They need the retrieved text and scores |
| Token budget | Just before the prompt | It depends on the final set and the prompt size |

Never rely on the model to ignore a document it should not see. Once text is in the prompt it can end up in the answer. Access rules belong in the search query.

Most vector stores accept these rules as part of the query. Here is the district and supersession and role filter written for Chroma. The `where` clause runs inside the database so a replaced or principal only circular never leaves it. Two number vectors stand in for real embeddings so the example runs without downloading a model. The question vector sits closest to the Lalitpur circular on purpose.

```python
import chromadb

client = chromadb.Client()
circulars = client.create_collection("circulars")
circulars.add(
    ids=["c1", "c2", "c3", "c5"],
    embeddings=[[0.9, 0.1], [0.9, 0.1], [0.95, 0.05], [0.7, 0.3]],
    documents=[
        "Winter vacation in Jhansi district runs from 31 December 2026 to 14 January 2027.",
        "Winter vacation in Jhansi district runs from 31 December 2025 to 14 January 2026.",
        "Winter vacation in Lalitpur district runs from 25 December 2026 to 10 January 2027.",
        "Principals must submit winter vacation duty rosters by 20 December.",
    ],
    metadatas=[
        {"district": "Jhansi", "superseded": False, "audience": "all"},
        {"district": "Jhansi", "superseded": True, "audience": "all"},
        {"district": "Lalitpur", "superseded": False, "audience": "all"},
        {"district": "Jhansi", "superseded": False, "audience": "principal"},
    ],
)

question_vector = [0.94, 0.06]
plain = circulars.query(query_embeddings=[question_vector], n_results=1)
print("no filter:  ", plain["ids"][0])

filtered = circulars.query(
    query_embeddings=[question_vector],
    n_results=1,
    where={"$and": [
        {"district": "Jhansi"},
        {"superseded": False},
        {"audience": {"$in": ["all", "teacher"]}},
    ]},
)
print("with filter:", filtered["ids"][0], filtered["documents"][0][0])

```

Run it with `pip install chromadb` and you will see this.

```text
no filter:   ['c3']
with filter: ['c1'] Winter vacation in Jhansi district runs from 31 December 2026 to 14 January 2027.
```

Without the filter the nearest circular is the Lalitpur one. With the filter the search only looks inside the Jhansi and current and teacher allowed slice. Pinecone and Qdrant and pgvector offer the same kind of filter with their own syntax.

---

## 6. Run the Selection Funnel in Python

This example takes seven circulars retrieved for one teacher's question. It applies the district and supersession and role filters. Then come the relevance floor and duplicate removal and a word budget. It prints what each step dropped.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "is", "when", "does", "this", "for", "in", "of", "to", "and", "by", "be", "will", "must", "from", "runs"}
USER = {"district": "Jhansi", "role": "teacher"}
MIN_SCORE, WORD_BUDGET = 2, 20

DOCS = [
    {"id": "c3", "district": "Lalitpur", "date": "2026-12-08", "audience": "all", "superseded": False,
     "text": "Winter vacation in Lalitpur district runs from 25 December 2026 to 10 January 2027."},
    {"id": "c2", "district": "Jhansi", "date": "2025-12-12", "audience": "all", "superseded": True,
     "text": "Winter vacation in Jhansi district runs from 31 December 2025 to 14 January 2026."},
    {"id": "c1", "district": "Jhansi", "date": "2026-12-10", "audience": "all", "superseded": False,
     "text": "Winter vacation in Jhansi district runs from 31 December 2026 to 14 January 2027."},
    {"id": "c4", "district": "Jhansi", "date": "2026-12-10", "audience": "all", "superseded": False,
     "text": "Fwd: Winter vacation in Jhansi district runs from 31 December 2026 to 14 January 2027."},
    {"id": "c5", "district": "Jhansi", "date": "2026-12-11", "audience": "principal", "superseded": False,
     "text": "Principals must submit winter vacation duty rosters by 20 December."},
    {"id": "c6", "district": "Jhansi", "date": "2026-11-02", "audience": "all", "superseded": False,
     "text": "Teachers must finish board exam training before the winter vacation starts."},
    {"id": "c7", "district": "Jhansi", "date": "2026-10-01", "audience": "all", "superseded": False,
     "text": "Sports week will be held in November at the district stadium."},
]
QUESTION = "When does the winter vacation start this year?"


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def score(doc):
    return len(words(QUESTION) & words(doc["text"]))


def normalise(text):
    return re.sub(r"^(fwd|fw|re):\s*", "", text.lower()).strip()


candidates = sorted(DOCS, key=score, reverse=True)
print(f"Teacher in {USER['district']} asks: {QUESTION}")
print(f"  without selection the top result is {candidates[0]['id']}: {candidates[0]['text']}")
print()

steps = [
    ("same district", lambda d: d["district"] == USER["district"]),
    ("not superseded", lambda d: not d["superseded"]),
    ("allowed for role", lambda d: d["audience"] in ("all", USER["role"])),
    (f"score at least {MIN_SCORE}", lambda d: score(d) >= MIN_SCORE),
]
kept = candidates
for name, rule in steps:
    dropped = [d["id"] for d in kept if not rule(d)]
    kept = [d for d in kept if rule(d)]
    print(f"  {name:<20} dropped {', '.join(dropped) or 'none':<12} left {len(kept)}")

seen, unique = set(), []
for d in kept:
    key = normalise(d["text"])
    if key not in seen:
        seen.add(key)
        unique.append(d)
print(f"  {'remove duplicates':<20} dropped {', '.join(d['id'] for d in kept if d not in unique) or 'none':<12} left {len(unique)}")

prompt, used = [], 0
for d in unique:
    n = len(d["text"].split())
    if used + n > WORD_BUDGET:
        print(f"  {'word budget':<20} dropped {d['id']:<12} it would pass {WORD_BUDGET} words")
        continue
    prompt.append(d)
    used += n
print()
print(f"  sent to the model ({used} words):")
for d in prompt:
    print(f"    {d['id']} {d['date']}  {d['text']}")
```

### 6.2 What You Will See

Save the file as `circular_select.py` and run `python circular_select.py`.

```text
Teacher in Jhansi asks: When does the winter vacation start this year?
  without selection the top result is c3: Winter vacation in Lalitpur district runs from 25 December 2026 to 10 January 2027.

  same district        dropped c3           left 6
  not superseded       dropped c2           left 5
  allowed for role     dropped c5           left 4
  score at least 2     dropped c7           left 3
  remove duplicates    dropped c4           left 2
  word budget          dropped c6           it would pass 20 words

  sent to the model (14 words):
    c1 2026-12-10  Winter vacation in Jhansi district runs from 31 December 2026 to 14 January 2027.
```

### 6.3 How the Code Works

1. **DOCS.** Seven circulars each with district and date and audience and a superseded flag.
2. **USER.** The teacher asking. Her district and role decide what she may see.
3. **steps.** Four rules applied in order. Each prints the circulars it dropped.
4. **normalise.** Strips forwarding marks so a forwarded copy matches the original.
5. **The budget loop.** Adds circulars until the word budget would be passed.

Look at the first line of output. Without selection the Lalitpur circular came first. After the funnel only the Jhansi circular for 2026 reached the model.

This demo applies every rule in Python so you can watch the funnel step by step. In a real system the district and supersession and role rules go into the vector store query as shown in section 5. Only the relevance floor and duplicate removal and the budget run in code after search. Real budgets also count tokens with the model's tokenizer such as tiktoken rather than counting words.

### 6.4 Try These Changes Yourself

1. Change the user's role to principal and see which circular now gets through.
2. Raise `WORD_BUDGET` to 40 and check that the training circular is added.
3. Add a circular for Jhansi dated 2026 that is marked superseded and confirm it is dropped.

---

## 7. Common Mistakes

Selection is often skipped because retrieval seems good enough.

### 7.1 Mistakes Teams Make

- Indexing documents without place or date or audience details.
- Leaving replaced documents in the index with nothing to mark them.
- Filtering access after search or asking the model to ignore restricted text.
- Letting forwarded copies fill the prompt.
- Sending every retrieved document regardless of score.
- Cutting documents at the budget without logging what was left out.

> **Golden Rule**
> 
> Enforce access rules inside the search query. A restricted document that reaches the prompt has already leaked.

---

## 8. Interview Questions

These questions check whether you can design selection and filtering.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does document selection do? | Decides which retrieved documents go into the prompt. |
| What is a metadata filter? | A rule on details like district or date or audience that keeps or drops documents. |
| How do you handle replaced documents? | Mark them when indexing and drop them at query time. |
| Where should access filters run? | In the database query itself so restricted documents never leave it. |
| Why remove near duplicates? | They waste prompt space and add nothing new. |
| What is a token budget? | The most document text the prompt can hold. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Store place and date and audience and status with every document.
- Filter by place and supersession and role before relevance.
- Remove duplicates and apply a relevance floor.
- Order by relevance and freshness and respect the budget.
- Run access filters inside the search and never trust the model to ignore text.

### 9.2 What Comes Next

Even selected documents carry sentences the question does not need. The next lesson **Context Compression** shows how to shrink them to what matters.

