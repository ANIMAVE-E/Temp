# Retrieval Quality

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-retrieval-quality

Many agents answer from documents. First a retriever searches for the passages that look relevant. Then the model writes an answer from them. If the search brings back the wrong passage the best model in the world will still give a wrong answer. It might bring an old rule or miss the one page that matters. **Retrieval quality** measures how well that search step works on its own. A set of questions is labelled with the documents that truly answer them. The retriever runs on each question and its top few results are scored. Recall shows whether the right documents were found. Precision shows how much noise came with them. Mean reciprocal rank shows how high the first right one appeared.

![Questions with known right documents go to the retriever. Its top k results are scored with recall and precision and MRR. Fix search before blaming the model](../images/aad-retrieval-quality/overview.png)

*Good answers need good passages.*

This lesson covers how to label retrieval tests and which measures to use. It also covers common causes of poor search. A Python example then scores two retrievers on travel permit questions.

---

## 1. Understanding Retrieval Quality

These words describe measuring the search step of an agent.

- **Retriever:** The part that finds passages for the model to read.
- **Relevant document:** A document that truly answers the question.
- **Top k:** The first k results the retriever returns such as the top 3.
- **Recall at k:** The share of relevant documents found in the top k.
- **Precision at k:** The share of the top k results that are relevant.
- **MRR:** Mean reciprocal rank which is higher when the first right result sits near the top.

> 💡 **Think of It Like This**
> 
> Think of a clerk at the tourism office in Mangan who answers questions from a cupboard of circulars. When a traveller asks about permits he pulls three files and reads from the top one.
> 
> If the top file is an old circular his answer is wrong however carefully he reads. So the officer tests him with questions whose right circular she already knows.
> 
> **Pulling three files is top k retrieval. Checking whether the right circular was among them is recall. Checking whether it was on top is what MRR measures.**

---

## 2. A Real Story: The Old Circular

Mangan is the headquarters of the Mangan district in North Sikkim. It is the gateway to Lachen and Lachung and is known for large cardamom.

### 2.1 The Setup

A travel agency in Mangan used an agent to answer permit and road questions from its documents. Owner Ugen Lepcha wanted quick replies for tour groups. Developer Chewang Bhutia judged the agent only by reading its final answers.

### 2.2 What Went Wrong

A group of foreign tourists asked whether they could visit Gurudongmar lake. The search ranked a 2019 circular first because it shared more words with the question. The agent said yes. The current rule says foreign nationals cannot go to the lake.

The group was turned back at the check post after a long drive. The agency refunded part of the tour and lost a good review.

![The 2019 permit rule was ranked first. The agent said foreigners may visit the lake. The group was stopped at the check post. The trip was ruined and a refund was paid](../images/aad-retrieval-quality/old-rule.png)

*The answer was only as good as the passage.*

### 2.3 Scoring the Search

Chewang tested retrieval on its own.

> 💡 **Step by Step**
> 
> - Real questions were labelled with their correct sources.
> - The retriever's top 3 results were recorded for each question.
> - Recall and precision and MRR were worked out.
> - Old circulars were marked stale and left out of search.
> - Common words travellers use were linked to the words in documents.
> - Matches in titles were given extra weight.

---

## 3. Measures of Retrieval

Each measure answers a different question about the results.

![From the top 3 results the hit rate checks for any right document. Recall is the share of right documents found. Precision is the share of results that are right. MRR checks how high the first right one sits](../images/aad-retrieval-quality/metrics.png)

*Use more than one measure.*

| Measure | Question It Answers |
|---|---|
| Hit rate | Was any right document found |
| Recall at k | Were all the right documents found |
| Precision at k | How much noise came with them |
| MRR | How near the top a correct result appeared |

> **Golden Rule**
> 
> Test retrieval separately from the final answer. When an answer is wrong you need to know whether search or the model failed.

---

## 4. Why Search Goes Wrong

Most retrieval problems have a few common causes.

- **Stale documents:** Old rules still sit in the index and match well.
- **Word mismatch:** Users say foreigner while documents say foreign national.
- **Poor chunks:** A key line is split away from its heading.
- **Too few results:** The right passage sits at rank 6 when only 3 are read.
- **Too many results:** Noise crowds out the useful passage.

---

## 5. Building Retrieval Tests

Retrieval tests need labels that point to exact documents.

- **Real questions:** Take them from logs with their real wording.
- **Label every right document:** Some questions need two passages.
- **Include tricky ones:** Questions where an old document looks right.
- **Rerun on every index change:** New documents can push good ones down.
- **Watch precision with care:** With one right document per question precision at 3 cannot pass 0.33.

---

## 6. Scoring Real Retrievers

Production agents rarely rank by shared words alone. Most use BM25 keyword search or embedding search or a hybrid of both. Many then pass the top 20 or so passages through a reranker model and keep only the best few. The good news is that the scoring in this lesson does not care how the ranking was made. It only needs the ranked list of document ids for each question. So the same test set can compare BM25 with embeddings or check whether a reranker is worth its extra time.

- **Score each stage:** Measure recall at 20 for the first search and MRR at 3 after the reranker. A reranker cannot bring back a document the first stage never found.
- **Graded relevance:** Some passages answer fully and some only partly. nDCG gives each document a grade and rewards putting the best ones on top.
- **Labels at scale:** When there are too many questions to label by hand an LLM can grade whether each passage answers the question. Check a sample of its grades by hand first.
- **Chunk level labels:** If you split documents into chunks label the chunk that holds the answer. A whole document marked right hides a chunk that cut the key line away.

Here is nDCG at 3 for the foreign tourist question. D2 answers it fully so it gets grade 2. D3 only covers Indian citizens so it gets grade 1. Everything else is grade 0.

```python
import math


def dcg(gains):
    return sum(g / math.log2(i + 2) for i, g in enumerate(gains))


def ndcg_at_k(ranked, grades, k=3):
    gains = [grades.get(d, 0) for d in ranked[:k]]
    ideal = dcg(sorted(grades.values(), reverse=True)[:k])
    return dcg(gains) / ideal if ideal else 0.0


grades = {"D2": 2, "D3": 1}

for ranked in (["D1", "D2", "D3"], ["D3", "D2"], ["D2", "D3"]):
    print(f"{' '.join(ranked):<10}nDCG@3 {ndcg_at_k(ranked, grades):.2f}")
```

```text
D1 D2 D3  nDCG@3 0.67
D3 D2     nDCG@3 0.86
D2 D3     nDCG@3 1.00
```

Each position counts a little less than the one above it because the gain is divided by the log of the rank plus one. The score is then divided by the best possible order so a perfect ranking gets 1.00. The version 1 order with the stale rule on top scores 0.67. Putting the partial answer above the full one still costs something. MRR would miss that difference because it only looks at the first relevant result.

---

## 7. Score Retrieval in Python

This example has seven travel documents including a stale 2019 permit rule. Five questions are labelled with their correct sources. Version 1 ranks documents by shared words. Version 2 adds common synonyms and gives title matches extra weight and skips stale documents. Both are scored on hit rate and recall and precision and MRR at 3.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import re

DOCS = {
    "D1": ("Permit rules 2019", "foreign tourists may visit lachen and lachung with a permit", True),
    "D2": ("Permit rules 2025", "foreign nationals may visit lachung and yumthang with a protected area permit but not gurudongmar lake", False),
    "D3": ("Gurudongmar lake", "gurudongmar lake is open to indian citizens with an inner line permit issued in gangtok", False),
    "D4": ("Road status", "the road from mangan to chungthang closes after landslides in heavy rain", False),
    "D5": ("Homestays in Lachung", "lachung homestays serve local food and arrange heaters in winter", False),
    "D6": ("Altitude sickness", "acute mountain sickness causes headache and breathlessness above 3000 m so rest a day in lachen", False),
    "D7": ("Monsoon travel", "between june and september landslides often block north sikkim roads", False),
}

QUERIES = [
    ("can foreign tourists visit gurudongmar", {"D2"}),
    ("is the mangan road open after rain", {"D4", "D7"}),
    ("permit needed for indians at gurudongmar lake", {"D3"}),
    ("headache at high altitude what to do", {"D6"}),
    ("where to stay in lachung", {"D5"}),
]

SYNONYMS = {"tourists": ["nationals"], "indians": ["indian", "citizens"],
            "stay": ["homestays"], "high": ["mountain"], "open": ["closes", "block"], "rain": ["landslides"]}
STOP = {"a", "to", "the", "is", "at", "in", "for", "can", "go", "what", "do", "after", "where"}


def words(text):
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP]


def retrieve_v1(query, k=3):
    q = set(words(query))
    scored = [(len(q & set(words(t + " " + b))), d) for d, (t, b, _) in DOCS.items()]
    scored.sort(key=lambda x: (-x[0], x[1]))
    return [d for s, d in scored[:k] if s > 0]


def retrieve_v2(query, k=3):
    q = set(words(query))
    for w in list(q):
        q.update(SYNONYMS.get(w, []))
    scored = []
    for d, (title, body, stale) in DOCS.items():
        if stale:
            continue
        score = len(q & set(words(body))) + 2 * len(q & set(words(title)))
        scored.append((score, d))
    scored.sort(key=lambda x: (-x[0], x[1]))
    return [d for s, d in scored[:k] if s > 0]


def scores(retrieve, k=3):
    rec, prec, rr, hits = 0, 0, 0, 0
    rows = []
    for query, relevant in QUERIES:
        got = retrieve(query, k)
        found = relevant & set(got)
        rec += len(found) / len(relevant)
        prec += len(found) / k
        rank = next((i + 1 for i, d in enumerate(got) if d in relevant), None)
        rr += 1 / rank if rank else 0
        hits += bool(found)
        rows.append((query, got, relevant, rank))
    n = len(QUERIES)
    return rows, rec / n, prec / n, rr / n, hits / n


def show(name, retrieve):
    rows, rec, prec, mrr, hit = scores(retrieve)
    print(name)
    for query, got, relevant, rank in rows:
        mark = f"first relevant at {rank}" if rank else "no relevant doc"
        stale = "  stale doc shown" if any(DOCS[d][2] for d in got) else ""
        print(f"  {query:<48}{' '.join(got):<10}{mark}{stale}")
    print(f"  hit rate {hit:.2f}  recall@3 {rec:.2f}  precision@3 {prec:.2f}  MRR {mrr:.2f}")
    print()


def main():
    show("Retriever v1  word overlap", retrieve_v1)
    show("Retriever v2  synonyms and title boost and no stale docs", retrieve_v2)


if __name__ == "__main__":
    main()
```

### 7.2 What You Will See

Save the file as retrieval_quality.py and run `python retrieval_quality.py`.

```text
Retriever v1  word overlap
  can foreign tourists visit gurudongmar          D1 D2 D3  first relevant at 2  stale doc shown
  is the mangan road open after rain              D4 D3     first relevant at 1
  permit needed for indians at gurudongmar lake   D2 D3 D1  first relevant at 2  stale doc shown
  headache at high altitude what to do            D6        first relevant at 1
  where to stay in lachung                        D1 D2 D5  first relevant at 3  stale doc shown
  hit rate 1.00  recall@3 0.90  precision@3 0.33  MRR 0.67

Retriever v2  synonyms and title boost and no stale docs
  can foreign tourists visit gurudongmar          D2 D3     first relevant at 1
  is the mangan road open after rain              D4 D7 D3  first relevant at 1
  permit needed for indians at gurudongmar lake   D3 D2     first relevant at 1
  headache at high altitude what to do            D6        first relevant at 1
  where to stay in lachung                        D5 D2     first relevant at 1
  hit rate 1.00  recall@3 1.00  precision@3 0.40  MRR 1.00
```

### 7.3 How the Code Works

1. **DOCS.** Each document has a title and text and a stale flag.
2. **QUERIES.** Questions with the set of documents that answer them.
3. **retrieve_v1.** Counts shared words and returns the top 3.
4. **retrieve_v2.** Adds synonyms and title weight and drops stale documents.
5. **scores.** Works out hit rate and recall and precision and MRR over all questions.

Look at version 1. Its hit rate was a perfect 1.00 yet the stale 2019 rule ranked first for the foreign tourist question. The homestay question found its answer only at rank 3. MRR was 0.67. Version 2 put a right document first every time and reached an MRR of 1.00.

### 7.4 Try These Changes Yourself

1. Remove the stale flag from D1 in version 2 and rerun.
2. Change k to 1 and compare the two versions.
3. Add a question about winter road closures and label it.

---

## 8. Common Mistakes

These mistakes hide search problems behind the model.

### 8.1 Mistakes Teams Make

- Judging only the final answer.
- Relying on hit rate alone.
- Leaving old documents in the index.
- Labelling only one right document when two exist.
- Not rerunning tests after adding documents.
- Ignoring where the right document ranks.

> **Golden Rule**
> 
> Remove or mark stale documents in the index. An old rule that matches the question well will beat the current rule every time.

---

## 9. Interview Questions

These questions check whether you can measure retrieval quality.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why test retrieval separately? | To know whether search or the model caused a wrong answer. |
| What is recall at k? | The share of right documents found in the top k. |
| What is precision at k? | The share of the top k that are right. |
| What does MRR show? | How near the top the first right result appears. |
| Why is hit rate not enough? | A right document at rank 3 still counts as a hit. |
| What is a common cause of bad search? | Stale documents and word mismatch. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Label each question with its correct sources.
- Measure recall and precision and MRR.
- Do not rely on hit rate alone.
- Keep stale documents out of search.
- Rerun tests after every index change.

### 10.2 What Comes Next

Even with good passages a model can add things that are not there. The next lesson **Groundedness and Factuality** covers checking answers against their sources.

