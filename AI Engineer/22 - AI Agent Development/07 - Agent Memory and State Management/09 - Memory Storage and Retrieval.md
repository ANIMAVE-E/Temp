# Memory Storage and Retrieval

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-memory-storage-and-retrieval

Saving memories is easy. Finding the right one at the right moment is the hard part. A store with thousands of notes will always hold several that look like the question. Some are out of date and some belong to another user. Others repeat the same thing. If the agent simply takes the notes that look most similar it will often bring old or wrong ones into the context. Good memory has a careful way to write notes and a careful way to read them back.

![A new note is tagged and near copies are merged before it goes into the memory store. A question is first filtered by owner and expiry against the store. The remaining notes are ranked by meaning and age and weight and the top few go into the context](../images/aad-memory-storage-and-retrieval/overview.png)

*Notes are tagged and merged on the way in. On the way out they are filtered and then ranked before the best few reach the model.*

This lesson walks through the write path and the read path of agent memory. You will learn which tags every note needs and when two notes should be merged. You will also learn how to rank results by more than similarity. At the end you will build both paths in Python and see them fix a wrong discount.

---

## 1. Understanding Storage and Retrieval

These words describe how memories go in and come out.

- **Write path:** Everything that happens when a memory is saved. Tagging and merging and embedding.
- **Read path:** Everything that happens when memories are fetched. Filtering and ranking and choosing how many.
- **Tag:** A label stored with a note. Owner and topic and the date it stops being valid.
- **Near copy:** A note that says the same thing as one already stored in different words.
- **Filter:** A hard rule that removes notes before ranking. Wrong owner or expired.
- **Rank:** Order the remaining notes by a score that mixes similarity and recency and weight.
- **Weight:** How much a note matters regardless of the question. A dealer's price tier weighs more than a box size.

> 💡 **Think of It Like This**
> 
> Think of a key maker in the old lock market of Aligarh. He keeps spare keys for hundreds of customers on a big wooden board. Each key hangs from a tag with the customer's name and the date it was cut. When he cuts a second copy of the same key he ties it to the first one instead of hanging it on a new hook.
> 
> When a customer comes in he looks only at hooks with that customer's name. If the lock was changed last year he picks the newest key and not the old one.
> 
> **Hanging a key with its tag is the write path. Tying copies together is merging near copies. Looking only at that customer's hooks is filtering. Choosing the newest key for the lock is ranking by recency.**

---

## 2. A Real Story: Last Year's Diwali Scheme

Aligarh is known across India for its locks. Its makers sell through hardware dealers who stock up before every festival season.

### 2.1 The Setup

A lock maker in Aligarh runs a support agent for about 1,200 hardware dealers. The agent keeps notes on schemes and dealer tiers and products in a vector store. Imran Hardware in Moradabad is a gold tier dealer. In October he asked what discount he would get on the 7 lever padlock this Diwali.

### 2.2 What Went Wrong

The agent fetched the three notes most similar to the question. All three were copies of last year's Diwali scheme. The team had saved that scheme three times in slightly different words. This year's scheme and Imran's gold tier note did not make the top three. The agent told him 8 percent on orders above 500 pieces. He ordered 500 pieces when he needed 300. His real discount was 12 percent above 300 pieces. A sales officer found the mistake a week later.

![Comparison of plain retrieval and careful retrieval. Plain retrieval returned three copies of the 2024 Diwali scheme and pushed out this year's scheme and the dealer's gold tier note and quoted 8 percent above 500 pieces. Careful retrieval merged near copies and filtered out expired schemes and other dealers and ranked the 2025 scheme first and quoted the right 12 percent](../images/aad-memory-storage-and-retrieval/retrieval-compare.png)

*Both used the same store. Only careful retrieval brought the right notes into view.*

### 2.3 Fixing Both Paths

Sales head Farhan Qureshi asked the team to fix how notes are saved and how they are found.

> 💡 **Step by Step**
> 
> - Every note is now saved with its owner and the date it stops being valid and a weight.
> - Before saving the agent checks for a near copy with the same numbers. The three 2024 notes become one note with three copies.
> - At read time notes owned by other dealers are filtered out. So are schemes that have expired.
> - The remaining notes are ranked by a mix of similarity and recency and weight.
> - The 2025 scheme ranks first and Imran's tier note ranks second.
> - It adds 10 percent and 2 percent and tells him 12 percent on 300 pieces or more.

---

## 3. The Write Path

Most retrieval problems start when a note is saved without the information needed to find it well later.

![A new note is tagged with owner and topic and expiry. It is then checked for a near copy with the same numbers. A near copy is merged and its copies counted and anything else is embedded and saved](../images/aad-memory-storage-and-retrieval/write-path.png)

*Tag first. Merge true copies. Embed and save the rest.*

- **Tag the owner:** Every note says whether it belongs to one user or to everyone.
- **Tag the expiry:** Schemes and offers and temporary rules carry the date they stop being valid.
- **Set a weight:** Prices and tiers and safety facts weigh more than small details.
- **Merge only true copies:** Two notes are copies only when they mean the same and their numbers match. The 2025 scheme looks like the 2024 one but its numbers differ so it stays separate.
- **Embed what will be searched:** Store the embedding of the note text and keep the tags as plain fields beside it.

> **Golden Rule**
> 
> Never merge two notes whose numbers differ. A new scheme that reads like an old one is still a different scheme.

---

## 4. The Read Path

Reading is two steps. Hard filters remove what must never be used. A score then orders what is left.

| Signal | What It Measures | Weight in Our Agent |
|---|---|---|
| Owner filter | The note belongs to this user or to everyone | Hard rule |
| Expiry filter | The note is still valid today | Hard rule |
| Similarity | How close the note is in meaning to the question | 60 percent |
| Recency | How new the note is. Halves every 90 days | 25 percent |
| Weight | How much the note matters on its own | 15 percent |

Filters must come before ranking. A note from another dealer should not be pushed down the list. It should never be on the list at all. The split of 60 and 25 and 15 is a starting point that each team should tune against real questions.

- **Take a few and not many:** Three to five notes is usually enough. More notes crowd the context.
- **Keep variety:** If two top notes say the same thing keep one and take the next one. The standard method for this is maximal marginal relevance or MMR. It picks each next note by how relevant it is minus how much it repeats the notes already chosen. LangChain vector stores offer it as `max_marginal_relevance_search`.
- **Show the source:** Each note goes into the context with its date so the model can judge it.

> **Golden Rule**
> 
> Apply owner and expiry filters before ranking. A note that must not be used should never reach the ranked list.

---

## 5. Common Retrieval Problems

Most bad answers from memory trace back to one of a handful of retrieval problems.

| Problem | What You See | Fix |
|---|---|---|
| Duplicates crowd the top | Three copies of one note fill every slot | Merge on write and keep variety on read |
| Old beats new | Last year's scheme wins over this year's | Expiry filter and recency in the score |
| Another user's note | One dealer sees another dealer's tier | Owner filter before ranking |
| Short but vital note missed | The tier note is short so similarity is low | Weight in the score |
| Too many notes | The context fills and the model loses focus | Take only the top few |

Numbers and codes deserve special care. Embedding models capture meaning well but they are weak at exact tokens such as 7 lever or 2025 or a part number. Many teams use hybrid search for this. A keyword score such as BM25 is combined with the vector score so a note that contains the exact model name or year is not lost. Hybrid search does not replace the expiry filter. It only helps the right note rank higher.

Test retrieval on its own with real questions and known right notes. A wrong answer is far easier to fix when you know whether retrieval or the model caused it.

---

## 6. Build Both Paths in Python

This example saves seven dealer notes in two ways and answers Imran's question with plain and careful retrieval.

### 6.1 The Full Code

```python
import math
import re
from collections import Counter

STOP = {"the", "a", "on", "for", "of", "and", "is", "in", "do", "i", "what", "get", "this", "all", "to", "gets", "are"}
TODAY = 0

NOTES = [
    ("Diwali scheme 2024 gives 8 percent off the 7 lever padlock on orders above 500 pieces", "all", -380, 2, -330),
    ("Diwali scheme 2024 reminder: 7 lever padlock gets 8 percent off above 500 pieces", "all", -370, 2, -330),
    ("Diwali 2024 scheme: 7 lever padlock 8 percent discount on orders above 500 pieces", "all", -360, 2, -330),
    ("Diwali scheme 2025 gives 10 percent off the 7 lever padlock on orders above 300 pieces", "all", -20, 3, 25),
    ("Imran Hardware is a gold tier dealer and gets an extra 2 percent on every padlock", "Imran Hardware", -90, 3, None),
    ("Rakesh Traders is a silver tier dealer and gets an extra 1 percent on every padlock", "Rakesh Traders", -60, 3, None),
    ("7 lever padlock has a brass body of 60 mm and ships in boxes of 12", "all", -200, 1, None),
]
QUERY = ("What discount do I get on the 7 lever padlock this Diwali?", "Imran Hardware")
MERGE_AT = 0.75


def vec(text):
    return Counter(w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP)


def cosine(a, b):
    dot = sum(a[k] * b[k] for k in a)
    return dot / (math.sqrt(sum(v * v for v in a.values())) * math.sqrt(sum(v * v for v in b.values())) or 1)


def numbers(text):
    return set(re.findall(r"\d+", text))


def near_copy(a, b):
    return cosine(vec(a), vec(b)) >= MERGE_AT and numbers(a) == numbers(b)


def write_plain(notes):
    return [{"text": t, "owner": o, "day": d, "weight": w, "until": u, "copies": 1} for t, o, d, w, u in notes]


def write_careful(notes):
    store = []
    for text, owner, day, weight, until in notes:
        same = next((m for m in store if m["owner"] == owner and near_copy(m["text"], text)), None)
        if same:
            same["copies"] += 1
            same["day"] = max(same["day"], day)
            continue
        store.append({"text": text, "owner": owner, "day": day, "weight": weight, "until": until, "copies": 1})
    return store


def read_plain(store, query, k=3):
    q = vec(query[0])
    return sorted(store, key=lambda m: cosine(q, vec(m["text"])), reverse=True)[:k]


def score(m, q):
    similarity = cosine(q, vec(m["text"]))
    recency = 0.5 ** ((TODAY - m["day"]) / 90)
    return 0.6 * similarity + 0.25 * recency + 0.15 * m["weight"] / 3


def read_careful(store, query, k=3):
    text, dealer = query
    q = vec(text)
    allowed = [m for m in store if m["owner"] in ("all", dealer) and (m["until"] is None or m["until"] >= TODAY)]
    return sorted(allowed, key=lambda m: score(m, q), reverse=True)[:k]


plain = write_plain(NOTES)
careful = write_careful(NOTES)
print(f"Stored notes: plain {len(plain)}  careful {len(careful)} after merging near copies")
print()
print(f"Question from {QUERY[1]}: {QUERY[0]}")
print()
print("Plain retrieval: top 3 by similarity only")
q = vec(QUERY[0])
for m in read_plain(plain, QUERY):
    print(f"  sim {cosine(q, vec(m['text'])):.2f}  day {m['day']:>4}  {m['text']}")
print()
print("Careful retrieval: filter by owner and expiry then score similarity and recency and weight")
for m in read_careful(careful, QUERY):
    print(f"  score {score(m, q):.2f}  day {m['day']:>4}  copies {m['copies']}  {m['text']}")
print()
best = read_careful(careful, QUERY)
scheme = next((m for m in best if "2025" in m["text"]), None)
tier = next((m for m in best if m["owner"] == QUERY[1]), None)
if scheme and tier:
    total = int(re.search(r"(\d+) percent", scheme["text"]).group(1)) + int(re.search(r"(\d+) percent", tier["text"]).group(1))
    print(f"Answer built from the careful notes: {total} percent on orders above 300 pieces")
else:
    print("No valid scheme and tier found in memory. Ask a sales officer")
```

### 6.2 What You Will See

Save the file as `memory_retrieval.py` and run `python memory_retrieval.py`.

```text
Stored notes: plain 7  careful 5 after merging near copies

Question from Imran Hardware: What discount do I get on the 7 lever padlock this Diwali?

Plain retrieval: top 3 by similarity only
  sim 0.62  day -360  Diwali 2024 scheme: 7 lever padlock 8 percent discount on orders above 500 pieces
  sim 0.50  day -370  Diwali scheme 2024 reminder: 7 lever padlock gets 8 percent off above 500 pieces
  sim 0.48  day -380  Diwali scheme 2024 gives 8 percent off the 7 lever padlock on orders above 500 pieces

Careful retrieval: filter by owner and expiry then score similarity and recency and weight
  score 0.65  day  -20  copies 1  Diwali scheme 2025 gives 10 percent off the 7 lever padlock on orders above 300 pieces
  score 0.36  day  -90  copies 1  Imran Hardware is a gold tier dealer and gets an extra 2 percent on every padlock
  score 0.35  day -200  copies 1  7 lever padlock has a brass body of 60 mm and ships in boxes of 12

Answer built from the careful notes: 12 percent on orders above 300 pieces
```

### 6.3 How the Code Works

1. **NOTES.** Seven notes with owner and day saved and weight and the day each stops being valid.
2. **vec and cosine.** A word count stand in for real embeddings so the example runs offline. Common filler words are dropped first.
3. **near_copy.** Two notes are copies only if they are very similar and contain the same numbers.
4. **write_careful.** Merges near copies from the same owner and counts them.
5. **read_plain.** Returns the three most similar notes and nothing more.
6. **read_careful.** Filters by owner and expiry and then ranks by similarity and recency and weight.
7. **The last lines.** Add the scheme discount and the tier discount from the careful notes.

### 6.4 Try These Changes Yourself

1. Remove the numbers check from `near_copy`. The 2025 scheme now gets merged into the old note and keeps its 2024 expiry so the filter drops it and the agent has no scheme to quote.
2. Change the recency half life from 90 to 900 days and see how the ranking moves.
3. Ask the question as Rakesh Traders and check that his silver tier note replaces Imran's and the answer becomes 11 percent.

---

## 7. Common Mistakes

Retrieval mistakes are quiet. The agent sounds sure while it reads the wrong notes.

### 7.1 Mistakes Teams Make

- Saving notes with no owner or expiry tags.
- Saving the same fact again and again in new words.
- Merging notes that look alike but carry different numbers.
- Ranking by similarity alone so old notes win.
- Ranking before filtering so other users' notes can slip in.
- Testing only final answers and never retrieval on its own.

> **Golden Rule**
> 
> Measure retrieval separately from answers. Keep a set of real questions with the notes that should be found for each.

---

## 8. Interview Questions

These questions check whether you can make memory retrieval accurate.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What tags should every memory note have? | Owner and topic and an expiry date where it applies and a weight. |
| When should two notes be merged? | When they mean the same and their numbers match. |
| Why is similarity alone not enough? | Old and duplicate notes can look more similar than the right one. |
| Why filter before ranking? | Notes that must never be used should not reach the list at all. |
| How many notes should go into the context? | A few. Usually three to five with duplicates removed. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The write path tags and merges and embeds every note.
- Merge only true copies whose numbers match.
- The read path filters by owner and expiry before ranking.
- Rank by similarity and recency and weight together.
- Send only a few varied notes into the context.

### 9.2 What Comes Next

Memory is not only about users. An agent also has to keep its own progress safe on long tasks. The next lesson **Persistent Agent State** shows how a long running agent survives restarts and waits.

