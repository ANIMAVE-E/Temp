# Retrieval Quality Evaluation

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-retrieval-quality-evaluation

A RAG system can only answer well if retrieval brings back the right passage. When answers go wrong it is hard to tell whether the search failed or the model did. **Retrieval quality evaluation** measures the search on its own. You keep a set of real questions with the passage that answers each one. You run the retriever on them and check whether the right passage came back and how high it ranked. The numbers tell you whether a change to chunking or embeddings or search helped or hurt before users find out.

![Retrieval evaluation loop. The golden set of questions with right passages is run through the retriever. Its top 3 results are scored overall and per category. If any category dropped the change is blocked. If not it ships](../images/aad-retrieval-quality-evaluation/overview.png)

*The golden set acts as an exam for the retriever. A change that lowers any category does not ship.*

This lesson shows how to build a golden set and which numbers to track. You will also see how to use them as a gate before every change. A Python example then compares two chunking setups for a chemical plant's safety sheets. It finds a drop that a quick demo had missed.

---

## 1. Understanding Retrieval Evaluation

These words describe how retrieval is measured.

- **Golden set:** Real questions with the passage or passages that answer each one. Experts label them.
- **Relevant passage:** A passage that actually answers the question.
- **Hit rate at k:** The share of questions where a relevant passage appears in the top k results.
- **Recall at k:** When a question has several relevant passages this is the share of them found in the top k.
- **Precision at k:** The share of the top k results that are relevant.
- **MRR:** Mean reciprocal rank. Each question scores 1 divided by the rank of its first relevant result and the scores are averaged.
- **nDCG at k:** Normalised discounted cumulative gain. It handles passages that are more or less useful and gives less credit the lower a useful passage sits. A score of 1 means the best possible order.
- **Regression:** A drop in a number after a change.

> 💡 **Think of It Like This**
> 
> Think of how board exam answer sheets are checked. The paper setter writes an answer key. Before new examiners mark thousands of copies their marking is tested on sample copies already marked by the chief examiner.
> 
> If a new examiner's marks drift from the chief examiner's they are corrected before any result is announced. Nobody waits for students to complain.
> 
> **The sample copies with known marks work like the golden set for a retriever. Checking the new examiner is evaluation. Correcting them before results go out is the release gate.**

---

## 2. A Real Story: The Change That Looked Fine

The industrial estates around Bharuch hold many chemical plants. Shift operators there must find the right safety instructions fast.

### 2.1 The Setup

A chemical plant near Bharuch had a safety assistant built over its safety data sheets. Operators on every shift used it for first aid and storage and spill steps. Safety officer Meena Vasava checked it on a handful of questions before it went live and it worked well.

### 2.2 What Went Wrong

A vendor told developer Rohan Desai that smaller chunks would make answers sharper. Rohan split each sheet into pieces of eight words. He tried five questions by hand and the answers still looked right. The change went live on a Friday.

On the night shift an operator asked what to do if solvent X-12 splashed in the eyes. The top result was the first piece of the first aid section. It ended with the words splashes in. The piece with rinse with clean water for 15 minutes ranked lower and never reached the model. The reply told him to see the plant doctor. Luckily his supervisor knew to rinse first.

![Two rows. Whole sections had a hit rate of 100 percent and MRR 0.92 with first aid found 2 of 2 times. Small chunks had a hit rate of 50 percent and MRR 0.50 with first aid found 0 of 2 times](../images/aad-retrieval-quality-evaluation/two-setups.png)

*Five hand tests looked fine. A labelled set showed first aid had dropped to zero.*

### 2.3 Measuring Before Every Change

Meena and Rohan put a proper test in place.

> 💡 **Step by Step**
> 
> - Meena wrote 120 real operator questions and marked the passage that answers each one.
> - Each question carries a category such as first aid or storage or spill or fire.
> - Every retrieval change is run on all 120 questions before it can go live.
> - The team tracks hit rate at 3 and MRR overall and for every category.
> - Any drop in a category blocks the change until Rohan finds the cause. The small chunk change was rolled back.

---

## 3. Building a Golden Set

The golden set is only as good as its questions and labels.

| Question | Right Passage | Category |
|---|---|---|
| What should I do if X-12 splashes in the eyes? | Rinse with clean water for 15 minutes | First aid |
| How should X-12 drums be stored? | Below 30 degrees away from sunlight | Storage |
| How do we handle an X-12 spill? | Contain with dry sand and call the safety officer | Spill |
| Which extinguisher for an X-12 fire? | Foam and never water jets | Fire |

- **Use real questions:** Take them from logs and from the people who will use the system.
- **Let experts label:** The safety officer decides which passage is right and the developer does not.
- **Include hard cases:** Short forms and vague wording and questions that span two sections.
- **Cover every category:** A set full of storage questions cannot catch a first aid drop.
- **Refresh it:** Add new questions when documents or users change.

---

## 4. The Numbers to Track

A few numbers cover most needs. Each answers a slightly different question.

![A ranking example for the eye splash question. Rank 1 is the storage passage which is wrong and rank 2 is the first aid passage which is right and rank 3 is the spill passage which is wrong. This counts as a hit at 3 with a reciprocal rank of 0.5](../images/aad-retrieval-quality-evaluation/rank-example.png)

*Hit at 3 asks whether the right passage made the cut. Reciprocal rank also rewards putting it first.*

| Number | What It Answers | Example |
|---|---|---|
| Hit rate at 3 | Did a right passage reach the top 3? | Yes counts 1 and no counts 0 |
| Recall at 3 | How many of the right passages reached the top 3? | 2 of 3 gives 0.67 |
| Precision at 3 | How much of the top 3 is useful? | 1 right in 3 gives 0.33 |
| MRR | How high is the first right passage? | Rank 2 gives 0.5 and rank 1 gives 1 |
| nDCG at 3 | Are the most useful passages placed highest? | A highly useful passage at rank 1 scores more than at rank 3 |

Hit rate and recall show whether the answer is reachable at all. MRR shows whether it sits near the top. That matters because only the top few passages reach the prompt and models use text at the start of a long prompt more reliably than text buried in the middle. Use nDCG when your experts mark some passages as more useful than others.

> **Golden Rule**
> 
> Measure retrieval separately from the final answer. If the right passage never comes back no prompt can fix the reply.

---

## 5. Using the Numbers

Numbers only help if they change your decisions.

- **Look per category:** An overall number can stay flat while one category collapses. First aid dropping is worse than fees dropping.
- **Gate every change:** New chunking or a new embedding model or a new reranker must not lower any category.
- **Track over time:** Run the set every week. Documents change and numbers can drift without any code change.
- **Use a model judge with care:** A model can label relevance at scale when experts are busy. Have an expert check a sample of its labels.

You do not have to write every metric by hand. Open source libraries such as Ragas compute hit rate and MRR style scores and also model judged scores like context precision and context recall. They follow the same idea as the code below. A golden set labelled by your own experts is still the part no library can supply.

---

## 6. Evaluate Two Setups in Python

This example builds a golden set of six safety questions. It scores two chunking setups. One keeps whole sections. The other cuts each section into pieces of eight words. It prints the hit rate and MRR and a table per category with regressions marked.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

K = 3
STOP = {"the", "a", "an", "if", "to", "in", "of", "and", "is", "what", "how", "do", "should", "be", "which", "for", "on", "with", "where", "see", "from", "at", "never"}

SECTIONS = [
    ("X-12 first aid", "If the solvent splashes in the eyes rinse with clean water for 15 minutes and see the plant doctor."),
    ("X-12 storage", "Store drums below 30 degrees away from sunlight and oxidisers."),
    ("X-12 spill", "Contain the spill with dry sand and call the shift safety officer at once."),
    ("Acid A-7 first aid", "If the acid touches skin remove wet clothing and wash with water for 20 minutes."),
    ("Acid A-7 storage", "Keep the acid in lined tanks inside a bund wall."),
    ("X-12 fire", "Fight X-12 fires with foam extinguishers and never use water jets."),
]

GOLDEN = [
    ("What should I do if X-12 splashes in the eyes?", "rinse with clean water", "first aid"),
    ("How should X-12 drums be stored?", "below 30 degrees", "storage"),
    ("How do we handle an X-12 spill?", "dry sand", "spill"),
    ("Acid A-7 touched my skin what first aid?", "wash with water", "first aid"),
    ("Where should acid A-7 be kept?", "bund wall", "storage"),
    ("Which extinguisher for an X-12 fire?", "foam", "fire"),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def whole_sections():
    return [f"{head}: {body}" for head, body in SECTIONS]


def small_chunks(size=8):
    chunks = []
    for head, body in SECTIONS:
        toks = f"{head}: {body}".split()
        chunks += [" ".join(toks[i:i + size]) for i in range(0, len(toks), size)]
    return chunks


def search(query, chunks, k=K):
    q = words(query)
    order = sorted(range(len(chunks)), key=lambda i: (-len(q & words(chunks[i])), i))
    return [chunks[i] for i in order[:k]]


def evaluate(chunks):
    hits, rr, by_cat = 0, 0.0, {}
    for question, key, cat in GOLDEN:
        top = search(question, chunks)
        rank = next((i + 1 for i, c in enumerate(top) if key in c.lower()), None)
        hits += rank is not None
        rr += 1 / rank if rank else 0
        got, total = by_cat.get(cat, (0, 0))
        by_cat[cat] = (got + (rank is not None), total + 1)
    n = len(GOLDEN)
    return hits / n, rr / n, by_cat


results = {name: evaluate(fn()) for name, fn in [("whole sections", whole_sections), ("small chunks", small_chunks)]}
print(f"{'setup':<16} hit rate@{K}   MRR")
for name, (hit, mrr, _) in results.items():
    print(f"{name:<16} {hit:>8.0%}   {mrr:.2f}")
print()
print(f"{'category':<12} {'whole sections':<16} small chunks")
cats = results["whole sections"][2]
for cat in cats:
    a, b = results["whole sections"][2][cat], results["small chunks"][2][cat]
    flag = "  REGRESSION" if b[0] < a[0] else ""
    print(f"{cat:<12} {a[0]} of {a[1]:<11} {b[0]} of {b[1]}{flag}")
```

### 6.2 What You Will See

Save the file as `safety_eval.py` and run `python safety_eval.py`.

```text
setup            hit rate@3   MRR
whole sections       100%   0.92
small chunks          50%   0.50

category     whole sections   small chunks
first aid    2 of 2           0 of 2  REGRESSION
storage      2 of 2           1 of 2  REGRESSION
spill        1 of 1           1 of 1
fire         1 of 1           1 of 1
```

### 6.3 How the Code Works

1. **SECTIONS.** Six safety sheet sections each with a heading and a body.
2. **GOLDEN.** Six questions each with a key phrase from the right passage and a category.
3. **whole_sections and small_chunks.** The two setups. Small chunks puts the heading only on the first piece of each section.
4. **evaluate.** Searches each question and finds the rank of the first chunk that holds the key phrase. It totals hits and reciprocal ranks and counts per category. A passage outside the top 3 scores 0 so the MRR printed here is really MRR at 3.
5. **The category table.** Marks a regression wherever small chunks found fewer right passages.

Look at the first aid row. Small chunks found neither first aid answer. The pieces holding the instructions had lost the words X-12 and first aid that the questions used.

### 6.4 Try These Changes Yourself

1. Change `small_chunks` to repeat the heading on every piece and run the evaluation again.
2. Set `K` to 5 and see which regressions disappear.
3. Add two spill questions with short forms and check whether either setup handles them.

---

## 7. Common Mistakes

Teams often think they are evaluating when they are only demoing.

### 7.1 Mistakes Teams Make

- Testing a change on a few questions picked by hand.
- Letting developers label the right passages instead of domain experts.
- Looking only at the overall number and missing a category drop.
- Judging retrieval only by reading final answers.
- Never adding new questions as documents change.
- Trusting a model judge without checking a sample of its labels.

> **Golden Rule**
> 
> Block any change that lowers a category you care about. A better average does not excuse a worse first aid answer.

---

## 8. Interview Questions

These questions check whether you can measure retrieval.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a golden set? | Real questions with the passages that answer them labelled by experts. |
| What is hit rate at k? | The share of questions with a right passage in the top k. |
| What does MRR measure? | How high the first right passage ranks on average. |
| Why measure retrieval separately? | So you know whether a bad answer came from search or from the model. |
| Why look per category? | An average can hide a collapse in one important category. |
| When should the set run? | Before every retrieval change and on a regular schedule. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Measure retrieval on its own against a labelled golden set of questions.
- Use real questions labelled by domain experts.
- Track hit rate and recall and MRR overall and per category.
- Gate every retrieval change on no category dropping.
- Refresh the set and run it on a schedule.

### 9.2 What Comes Next

Good retrieval still brings back some text the model does not need. The next lesson **Document Selection and Filtering** shows how to choose what actually goes into the prompt.

