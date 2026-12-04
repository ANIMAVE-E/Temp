# Multi-Query Retrieval

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multi-query-retrieval

A single search uses one set of words. If the right documents use other words they are missed. Rewriting helps but one rewrite is still one guess. **Multi query retrieval** asks the model to write several phrasings of the same question. Each one looks at the question from a different angle. All of them are searched and the ranked lists are merged into one list. A document that several searches agree on rises to the top. A document only one search found still gets a chance.

![Multi query retrieval. A tourist question goes to an LLM that writes more phrasings. Four searches run. The original and where rhinos are seen and safari timings and open months. Their rankings are fused into top results for the answer](../images/aad-multi-query-retrieval/overview.png)

*Each phrasing finds different documents. Fusing the rankings keeps the best of all of them.*

This lesson shows how to write useful variants and how to merge their results with rank fusion. You will also see when the extra searches are worth their cost. A Python example then answers a Kaziranga question with one search and with four fused searches.

---

## 1. Understanding Multi-Query Retrieval

These words describe the technique.

- **Query variant:** Another phrasing of the same question written by the model.
- **Recall:** The share of the documents you needed that the search actually found.
- **Rank fusion:** Merging several ranked lists into one list.
- **Reciprocal rank fusion:** A fusion method that gives each document points based on its position in every list. Points add up across lists.
- **Deduplication:** Keeping each document once even when several searches found it.
- **Angle:** The part of the question a variant focuses on such as where or when or how.

> 💡 **Think of It Like This**
> 
> Think of asking for directions to a hotel in Tezpur. You ask a rickshaw driver and a shopkeeper and a college student. The driver tells you the main road. A landmark near the turn comes from the shopkeeper. And the student mentions the lane name.
> 
> Each answer covers a different part. The landmark that two of them mention is probably right. Put together the three answers get you to the door.
> 
> **Each person is a query variant. Combining their answers is rank fusion. The landmark two people agree on is the document that rises to the top.**

---

## 2. A Real Story: The Park Was Closed

Tezpur is a common base for trips to Kaziranga National Park. The park is famous for the one horned rhino. It closes to visitors during the monsoon months.

### 2.1 The Setup

A tour company in Tezpur added an assistant to its website for Kaziranga questions. Owner Pranab Bora wanted it to answer from the company's notes on seasons and safaris and rhino areas. Developer Juri Kalita built one search per question with the top results passed to the model.

### 2.2 What Went Wrong

A family from Chennai asked when the best time to see rhinos was. The single search matched the notice about rhino areas because it shared the word rhinos. The reply said rhinos are seen most often in the grasslands of the Central and Western Ranges. It said nothing about the park being closed in the monsoon months.

The family booked flights for June. They found out about the closure from a hotel in Guwahati two days before travel. They cancelled most of the trip and lost the flight fare. The notice on open months had never reached the model because its words did not match the question.

![Two rows. One search found only the rhino areas notice and missed the open months and the safari times. Four searches fused found rhino areas and safari times and open months so all 3 needed notices were in the top results](../images/aad-multi-query-retrieval/single-vs-multi.png)

*The open months notice was in the notes all along. Only a different phrasing could reach it.*

### 2.3 Searching From Several Angles

Juri added a step that writes several phrasings before searching.

> 💡 **Step by Step**
> 
> - The model writes three more phrasings of each question. Each one covers a different angle such as where and how and when.
> - The original question and the three variants are searched at the same time.
> - The four ranked lists are merged with reciprocal rank fusion. Each document appears once.
> - The top three fused results go to the model with the original question.
> - For the rhino question the open months notice now reaches the answer and the reply warns about the monsoon closure.

---

## 3. Writing Good Variants

Variants are only useful if they find different documents. Three near copies of the same words find the same thing three times.

![One question split into three angles. When is the best time to see rhinos leads to where rhinos are seen and how safari timings work and when the park is open](../images/aad-multi-query-retrieval/angles.png)

*Good variants look at different parts of the question. Each one can reach a different notice.*

- **Cover different angles:** Where and when and how are better than three synonyms of the same phrase.
- **Keep the original:** The user's own words are always one of the searches.
- **Keep conditions:** If the user said for a family with children every variant keeps it.
- **Three to five variants:** More rarely adds new documents and always adds cost.
- **Use document words:** Variants written in the language of your notes match better.

---

## 4. Merging Results With Rank Fusion

Each search returns its own ranked list. Each search scores on its own scale so their numbers cannot be compared directly. Rank fusion uses only positions.

Reciprocal rank fusion gives a document 1 divided by 60 plus its rank in each list. The points are added across lists. The constant 60 comes from the 2009 paper by Cormack and colleagues that introduced the method. It keeps the first few places from dominating completely and it works well without tuning.

| Document | Ranks in the Four Lists | Fused Score |
|---|---|---|
| rhino-areas | 1 and 1 and 2 | 0.0489 |
| jeep-central | 1 in the safari list | 0.0164 |
| season | 1 in the open months list | 0.0164 |
| fees | 2 in the open months list | 0.0161 |
| elephant-safari | 3 in the safari list | 0.0159 |

Rhino areas was found by three searches so it leads by a wide margin. Season and safari timings were each first in one list. They beat documents that were found lower down. Duplicates disappear because each document has one score.

> **Golden Rule**
> 
> Fuse by rank and not by raw score. Raw numbers from separate searches sit on different scales and adding them favours whichever search scores high.

---

## 5. Costs and When to Use It

Every variant is another search and the variants themselves need a model call. That cost is worth paying only sometimes.

- **Search in parallel:** Run all variants together so the time is close to one search.
- **Good for broad questions:** Questions like best time or how to plan touch several documents.
- **Not for exact lookups:** A question about one fee needs one search.
- **Watch the noise:** More variants can pull in loosely related documents. The top results still need grading or reranking.

Reranking the fused list with a stronger model is covered in **Reranking Retrieved Documents** later in this module.

### 5.1 In Frameworks

You rarely need to write this from scratch. LangChain has `MultiQueryRetriever` which asks an LLM for variants and searches each one. In LangChain 1.x it lives in the `langchain_classic.retrievers.multi_query` package. Note that it merges results as a plain unique union and does not rank them by fusion. The pattern of variants plus reciprocal rank fusion is often called **RAG Fusion**. To get it you fuse the lists yourself as in the example below or pass them through a fusion step such as the one inside `EnsembleRetriever`.

---

## 6. Fuse Four Searches in Python

This example answers one Kaziranga question with a single search and then with four searches fused by reciprocal rank fusion. The variants come from a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

RRF_K = 60
TOP = 3
STOP = {"the", "a", "is", "when", "to", "in", "of", "for", "best", "see", "and", "at", "are", "most", "from", "with"}

DOCS = {
    "season": "Kaziranga is open to visitors from November to April and closed in the monsoon months.",
    "jeep-central": "Jeep safaris in the Central Range at Kohora run at 7 AM and 1:30 PM daily.",
    "rhino-areas": "One horned rhinos are seen most often in the grasslands of the Central and Western Ranges.",
    "elephant-safari": "Elephant safaris start at 5:30 AM in the Western Range and must be booked a day ahead.",
    "birding": "The Eastern Range is best for bird watching with pelicans and storks in winter.",
    "fees": "Entry fees for Indian visitors are Rs 100 and jeep hire is extra.",
    "orchid-park": "The orchid park near Kohora shows local orchids and handloom every day.",
}
QUESTION = "When is the best time to see rhinos?"
NEEDED = {"rhino-areas", "season", "jeep-central"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def search(query, k=TOP):
    scored = [(len(words(query) & words(t)), -i, d) for i, (d, t) in enumerate(DOCS.items())]
    return [d for s, _, d in sorted(scored, reverse=True)[:k] if s > 0]


def llm_variants(question):
    return [
        question,
        "rhinos seen in grasslands early morning",
        "jeep safari timings in the Central Range",
        "months when Kaziranga is open to visitors",
    ]


def rrf(lists):
    scores = {}
    for ranked in lists:
        for rank, doc in enumerate(ranked, 1):
            scores[doc] = scores.get(doc, 0) + 1 / (RRF_K + rank)
    return sorted(scores.items(), key=lambda x: -x[1])


single = search(QUESTION)
print("Single query")
print(f"  {QUESTION!r} -> {single}")
print(f"  needed notices found {len(NEEDED & set(single))} of {len(NEEDED)}")
print()

print("Multi query")
lists = []
for v in llm_variants(QUESTION):
    hits = search(v)
    lists.append(hits)
    print(f"  {v!r} -> {hits}")
fused = rrf(lists)
top = [d for d, _ in fused[:TOP]]
print("  fused ranking")
for d, score in fused:
    mark = "*" if d in top else " "
    print(f"   {mark} {d:<16} {score:.4f}")
print(f"  needed notices found {len(NEEDED & set(top))} of {len(NEEDED)}   searches {len(lists)}")
```

### 6.2 What You Will See

Save the file as `rhino_fusion.py` and run `python rhino_fusion.py`.

```text
Single query
  'When is the best time to see rhinos?' -> ['rhino-areas']
  needed notices found 1 of 3

Multi query
  'When is the best time to see rhinos?' -> ['rhino-areas']
  'rhinos seen in grasslands early morning' -> ['rhino-areas']
  'jeep safari timings in the Central Range' -> ['jeep-central', 'rhino-areas', 'elephant-safari']
  'months when Kaziranga is open to visitors' -> ['season', 'fees']
  fused ranking
   * rhino-areas      0.0489
   * jeep-central     0.0164
   * season           0.0164
     fees             0.0161
     elephant-safari  0.0159
  needed notices found 3 of 3   searches 4
```

### 6.3 How the Code Works

1. **search.** Returns up to three documents ranked by shared words. Ties keep the order of the notes.
2. **llm_variants.** The stand in model. It returns the original and three variants from different angles.
3. **rrf.** Adds 1 divided by 60 plus the rank for every list a document appears in and sorts by the total.
4. **NEEDED.** The three notices a good answer must see. The summary counts how many reached the top three.

Look at the fused ranking. The season notice came from the variant about open months. No other search found it. It still reached the top three because it was first in its list.

### 6.4 Try These Changes Yourself

1. Replace the variants with three near copies of the original and see what reaches the top three.
2. Change `RRF_K` to 1 and watch how much the first place in a single list now counts.
3. Add a variant about elephant safaris and check whether it pushes a needed notice out.

---

## 7. Common Mistakes

Multi query retrieval is simple to add and easy to waste.

### 7.1 Mistakes Teams Make

- Writing variants that are near copies of each other.
- Dropping the user's original question from the searches.
- Adding raw search scores together instead of fusing by rank.
- Running variants one after another instead of together.
- Using many variants for simple lookups.
- Passing the fused list to the model without grading it.

> **Golden Rule**
> 
> Write variants that each cover a different angle of the question. Diversity finds new documents and repetition only adds cost.

---

## 8. Interview Questions

These questions check whether you understand multi query retrieval.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is multi query retrieval? | Searching several phrasings of one question and merging the ranked lists. |
| What makes a good variant? | It covers a different angle of the question and keeps its conditions. |
| How does reciprocal rank fusion score? | Adds 1 divided by k plus rank across every list a document appears in. |
| Why fuse by rank? | Scores from different searches are on different scales. |
| What does it improve? | Recall. More of the needed documents are found. |
| When is it not worth it? | For exact lookups that one search answers. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Search several phrasings when one set of words can miss documents.
- Make variants cover different angles and keep the original.
- Merge ranked lists with reciprocal rank fusion.
- Run the searches together to keep replies quick.
- Grade or rerank the fused list before answering.

### 9.2 What Comes Next

Word based search and meaning based search each miss different things. The next lesson **Hybrid Search** shows how to combine them.

