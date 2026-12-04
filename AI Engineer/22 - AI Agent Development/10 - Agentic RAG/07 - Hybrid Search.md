# Hybrid Search

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-hybrid-search

There are two main ways to search text. Keyword search matches the exact words in the query. It is excellent for product codes and model numbers and names. Vector search turns text into numbers that capture meaning. It finds a document about a refrigerator when the user types fridge. Each one fails where the other is strong. **Hybrid search** runs both and blends their scores into one ranked list. An agent can also shift the blend depending on what the query looks like.

![Hybrid search. A technician query goes to keyword search for exact words and codes and to vector search for meaning and synonyms. Both sets of scores are scaled to 0 to 1 and blended with a weight into one ranked list](../images/aad-hybrid-search/overview.png)

*Both searches run on every query. Scaling makes their scores comparable before they are blended.*

This lesson shows what each search is good at and how to combine their scores. You will also see how an agent can adjust the blend per query. A Python example then runs four repair questions through keyword search and vector search and a hybrid of both. It needs no libraries.

---

## 1. Understanding Hybrid Search

These words describe the two searches and how they are joined.

- **Keyword search:** Scores documents by the exact words they share with the query. Rare words count more. BM25 is the common method.
- **Vector search:** Turns the query and each document into a list of numbers called an embedding. It scores them by how close their meanings are.
- **Exact match:** Finding the same token such as E4 or WM-7120. Keyword search does this well.
- **Semantic match:** Finding the same meaning in different words. Vector search does this well.
- **Score scaling:** Putting both sets of scores on the same range such as 0 to 1 so they can be added.
- **Blend weight:** How much the keyword score counts against the vector score. Often called alpha.

> 💡 **Think of It Like This**
> 
> Think of the fish market in Margao. One vendor knows every fish by its exact name. Ask for kingfish and he points straight to it. Describe a big fish with few bones that is good for frying and he shrugs.
> 
> Another vendor understands descriptions perfectly. She finds you the right fish from a description but mixes up two fish whose names sound alike. Shopping with both of them you almost never go home with the wrong fish.
> 
> **The first vendor is keyword search. The second is vector search. Shopping with both is hybrid search.**

---

## 2. A Real Story: The Wrong Part Replaced

Margao is the busiest commercial town in South Goa. Appliance service centres there send technicians to homes across the district every day.

### 2.1 The Setup

A service franchise in Margao gave its technicians a WhatsApp assistant built on the repair manuals. Manager Savio Fernandes wanted fewer calls to the head office. Developer Pooja Naik first used keyword search over the manuals.

### 2.2 What Went Wrong

Keyword search failed on everyday words. A technician typed washing machine halts halfway with beeping sound. The manual said washer stops in the middle of a wash and beeps. No important words matched and the assistant found nothing.

Pooja switched to vector search alone. Descriptions worked well now. Then a technician typed WM-7120 showing E4. Vector search treated E4 and E5 as almost the same thing and returned the fix for E5 which is a door lock fault. The technician replaced the door latch for Rs 1,400. The real fault was a blocked drain pump. A second visit was needed and the customer asked for a refund on the part.

![Two rows. Keyword search finds exact codes E4 and WM-7120 but misses fridge for refrigerator. Vector search knows fridge means refrigerator but treats E4 and E5 as the same](../images/aad-hybrid-search/strengths.png)

*Each search is strong exactly where the other is weak.*

### 2.3 Using Both

Pooja kept both searches and joined them.

> 💡 **Step by Step**
> 
> - Every query runs through keyword search and vector search together.
> - Each search's scores are scaled so the best document in that search scores 1.
> - Those scaled numbers are blended half and half into one ranking.
> - When a query contains a model number or an error code the agent raises the keyword weight.
> - The top result goes to the model with the query to write the repair steps.

---

## 3. What Each Search Is Good At

Knowing the strengths of each search makes the blend easier to tune.

| Kind of Query | Keyword Search | Vector Search |
|---|---|---|
| Error code E4 | Finds it exactly | Blurs it with E5 |
| Model number WM-7120 | Finds it exactly | Often weak on codes |
| fridge not getting cold | Misses refrigerator and cooling | Finds it by meaning |
| halts halfway with beeping | Misses stops and beeps | Finds it by meaning |
| Rare product names | Strong because rare words score high | Depends on training data |

Real support questions mix both kinds. A technician may type a model number and a description in the same message. That is why hybrid search has become a common default in production RAG systems. Search engines and vector databases such as Elasticsearch and OpenSearch and Weaviate and Qdrant offer it built in. With Postgres you can pair pgvector with the built in full text search.

---

## 4. Combining the Scores

Keyword scores and vector scores are on different scales. They must be put on the same range before they can be added.

- **Scale each search:** Divide every score by the best score in that search so the top result is 1. Many systems use min max scaling instead. It subtracts the lowest score first which matters when cosine scores can be negative.
- **Blend:** Hybrid score equals the weight times the keyword score plus one minus the weight times the vector score. Check which way your tool defines the weight. In Weaviate for example an alpha of 1 means pure vector search which is the opposite of the formula here.
- **Or fuse by rank:** Reciprocal rank fusion from **Multi-Query Retrieval** also works and needs no scaling.

You do not have to write BM25 yourself. The `rank_bm25` package scores a list of tokenised documents in a few lines. Here it ranks three manual entries for the E4 query.

```python
import re

from rank_bm25 import BM25Okapi

DOCS = {
    "e5-door": "WM-7120 error E5 means the door lock failed. Check the door latch.",
    "e4-drain": "WM-7120 error E4 means the drain pump is blocked. Clean the filter at the bottom front.",
    "stops-mid-wash": "If the washer stops in the middle of a wash and beeps the water inlet may be closed.",
}


def tokens(text):
    return re.findall(r"[a-z0-9]+", text.lower())


names = list(DOCS)
bm25 = BM25Okapi([tokens(DOCS[n]) for n in names])
scores = bm25.get_scores(tokens("WM-7120 showing E4"))
for name, score in sorted(zip(names, scores), key=lambda x: -x[1]):
    print(f"{name:<16} {score:.3f}")
```

```text
e4-drain         0.657
e5-door          0.180
stops-mid-wash   0.000
```

The E4 entry wins clearly because E4 is a rare token. The E5 entry gets a little credit for sharing WM-7120. The raw numbers have no fixed range. That is exactly why they must be scaled before they are blended with vector scores between minus 1 and 1.

Here is how the blend settled the E4 question with a weight of 0.5.

| Document | Keyword Scaled | Vector Scaled | Hybrid |
|---|---|---|---|
| E4 drain pump fix | 1.0 | 1.0 | 1.0 |
| E5 door lock fix | 0.58 | 1.0 | 0.79 |

Vector search could not tell the two apart. Keyword search could. The blend kept the vector search's sense of topic and used the keyword score to break the tie.

> **Golden Rule**
> 
> Scale scores before blending them. Adding raw keyword and vector scores lets whichever search uses bigger numbers decide every result.

---

## 5. Letting the Agent Tune the Blend

One fixed weight is a good start. An agent can do better by looking at the query first.

![Tuning the blend. The agent checks whether the query has codes or model numbers. If yes the keyword weight is 0.7. If no it is 0.3. Both lead to blend and rank](../images/aad-hybrid-search/weighting.png)

*Codes push the weight toward keyword search. Plain descriptions push it toward vector search.*

- **Codes and numbers:** Error codes and part numbers raise the keyword weight.
- **Plain descriptions:** Everyday language lowers it so meaning counts more.
- **Measure it:** Keep a test set of real queries and check that the tuned weights beat a fixed half and half.

---

## 6. Build Hybrid Search in Python

This example runs four technician queries through three searches. Keyword search weights rare words more like BM25. Vector search uses a tiny concept map in place of a real embedding model so the code runs without any library. Hybrid blends the two scaled scores half and half.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import math
import re

ALPHA = 0.5
STOP = {"the", "a", "is", "and", "on", "of", "if", "in", "not", "to", "my", "it", "or", "at", "may", "be", "means", "check", "getting", "makes"}

DOCS = {
    "e5-door": "WM-7120 error E5 means the door lock failed. Check the door latch.",
    "e4-drain": "WM-7120 error E4 means the drain pump is blocked. Clean the filter at the bottom front.",
    "spin-noise": "A loud noise during spin usually means the drum is overloaded or not level.",
    "stops-mid-wash": "If the washer stops in the middle of a wash and beeps the water inlet may be closed.",
    "fridge-cooling": "If the refrigerator is not cooling check the door seal and the vents.",
}

CONCEPTS = {
    "washer": {"washer", "washing", "wash", "machine", "wm"},
    "error": {"error", "e4", "e5", "code", "showing"},
    "drain": {"drain", "pump", "blocked", "filter"},
    "door": {"door", "lock", "latch"},
    "stop": {"stops", "stop", "halts", "halt", "middle", "halfway", "mid"},
    "beep": {"beeps", "beep", "beeping", "sound"},
    "noise": {"noise", "loud", "spin"},
    "fridge": {"fridge", "refrigerator"},
    "cold": {"cold", "cooling", "cool"},
}

QUERIES = [
    ("WM-7120 showing E4", "e4-drain"),
    ("washing machine halts halfway with beeping sound", "stops-mid-wash"),
    ("fridge not getting cold", "fridge-cooling"),
    ("E5 on the door", "e5-door"),
]


def tokens(text):
    return [t for t in re.findall(r"[a-z0-9]+", text.lower()) if t not in STOP]


DF = {}
for text in DOCS.values():
    for t in set(tokens(text)):
        DF[t] = DF.get(t, 0) + 1


def keyword_scores(query):
    q = set(tokens(query))
    return {d: sum(math.log(1 + len(DOCS) / DF[t]) for t in q & set(tokens(text))) for d, text in DOCS.items()}


def embed(text):
    toks = set(tokens(text))
    return {c for c, ws in CONCEPTS.items() if toks & ws}


def vector_scores(query):
    q = embed(query)
    return {d: len(q & embed(t)) / math.sqrt(len(q) * len(embed(t)) or 1) for d, t in DOCS.items()}


def normalise(scores):
    hi = max(scores.values())
    return {d: s / hi if hi else 0 for d, s in scores.items()}


def top(scores):
    best = max(scores, key=scores.get)
    return best if scores[best] > 0 else "nothing"


def hybrid_scores(query):
    k, v = normalise(keyword_scores(query)), normalise(vector_scores(query))
    return {d: ALPHA * k[d] + (1 - ALPHA) * v[d] for d in DOCS}


right = {"keyword": 0, "vector": 0, "hybrid": 0}
for query, want in QUERIES:
    picks = {"keyword": top(keyword_scores(query)), "vector": top(vector_scores(query)), "hybrid": top(hybrid_scores(query))}
    print(f"Q: {query}")
    for name, doc in picks.items():
        ok = doc == want
        right[name] += ok
        print(f"  {name:<8} {'right' if ok else 'WRONG'}  {doc}")
    print()
print("  ".join(f"{name} {n} of {len(QUERIES)}" for name, n in right.items()))
```

### 6.2 What You Will See

Save the file as `repair_hybrid.py` and run `python repair_hybrid.py`.

```text
Q: WM-7120 showing E4
  keyword  right  e4-drain
  vector   WRONG  e5-door
  hybrid   right  e4-drain

Q: washing machine halts halfway with beeping sound
  keyword  WRONG  nothing
  vector   right  stops-mid-wash
  hybrid   right  stops-mid-wash

Q: fridge not getting cold
  keyword  WRONG  nothing
  vector   right  fridge-cooling
  hybrid   right  fridge-cooling

Q: E5 on the door
  keyword  right  e5-door
  vector   right  e5-door
  hybrid   right  e5-door

keyword 2 of 4  vector 3 of 4  hybrid 4 of 4
```

### 6.3 How the Code Works

1. **keyword_scores.** Adds an inverse document frequency weight for every shared word. Rare tokens like E4 count more than common ones.
2. **CONCEPTS and embed.** A toy embedding. Each text becomes the set of concepts its words belong to. E4 and E5 both map to error.
3. **vector_scores.** Scores the overlap of concept sets like cosine similarity.
4. **normalise.** Divides each search's scores by its best score.
5. **hybrid_scores.** Mixes the scaled keyword and vector numbers using `ALPHA`.

Look at the summary line. Keyword search missed the two everyday descriptions. Vector search confused E4 with E5. Hybrid got all four right.

### 6.4 Try These Changes Yourself

1. Set `ALPHA` to 0.9 and then to 0.1 and see which queries break at each end.
2. Add a rule that sets `ALPHA` to 0.7 when the query contains a code like E4.
3. Add a document for error E6 and check that the E4 query still finds the right fix.

---

## 7. Common Mistakes

Hybrid search is standard now. These mistakes still appear often.

### 7.1 Mistakes Teams Make

- Using vector search alone for content full of codes and part numbers.
- Using keyword search alone for users who describe problems in their own words.
- Adding raw scores without scaling them first.
- Picking a blend weight by feel instead of testing it.
- Stripping codes like E4 during text cleaning so keyword search cannot see them.
- Forgetting that a new embedding model changes the vector scores and the best weight.

> **Golden Rule**
> 
> Test the blend weight on real queries with codes and with descriptions. A weight that works for one kind can quietly break the other.

---

## 8. Interview Questions

These questions check whether you understand hybrid search.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is hybrid search? | Running keyword and vector search together and blending their results. |
| What is keyword search good at? | Exact codes and model numbers and rare names. |
| What is vector search good at? | Matching meaning when the words differ. |
| Why scale scores before blending? | The two searches score on different ranges. |
| What is the blend weight? | How much the keyword score counts against the vector score. |
| How can an agent improve hybrid search? | Raise the keyword weight for queries with codes and lower it for plain descriptions. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keyword search wins on codes and exact names.
- Vector search wins on meaning and synonyms.
- Hybrid search runs both and blends their scaled scores.
- Rank fusion is a simple alternative to blending scores.
- Tune the weight per query and test it on real examples.

### 9.2 What Comes Next

Even a good hybrid search returns some weak results near the top. The next lesson **Reranking Retrieved Documents** shows how a second pass puts the best ones first.

