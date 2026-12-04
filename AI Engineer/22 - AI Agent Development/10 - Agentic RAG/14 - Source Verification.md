# Source Verification

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-source-verification

A RAG answer can cite a source and still be wrong. The model may copy a number from a forum post or mix an old rule with a new one. It may add a detail that no source mentions at all. **Source verification** checks the answer against its sources before it goes out. The draft is split into separate claims. Each claim must point to a source the system trusts. Its numbers and key words must actually appear in that source. Claims that fail are dropped or marked. When two trusted sources disagree the system says so and picks the newer one.

![Source verification. A draft answer is split into claims. Each claim is checked for a cited source and then for an official source and then for matching numbers and words. A claim passing all three is kept. A claim failing any check is dropped with a note about the gap](../images/aad-source-verification/overview.png)

*Every claim passes three checks before it reaches the user. A claim that fails any one is dropped.*

This lesson shows how to check claims one by one and how to decide which sources to trust. You will also learn what to do when sources disagree. A Python example then checks a draft answer about building columns. It keeps two claims and drops three.

---

## 1. Understanding Source Verification

These words describe the checks.

- **Claim:** One statement of fact inside an answer such as columns must be at least 300 mm.
- **Grounded:** A claim is grounded when its source actually says it.
- **Citation check:** Confirming that the cited source contains the claim and its numbers.
- **Source trust:** How much a source can be relied on. An official note beats a forum post.
- **Recency:** How current a source is. A 2024 note beats a 2016 note on the same rule.
- **Conflict:** Two trusted sources that say different things about the same fact.
- **Unsupported claim:** A claim with no source or a source that does not back it.

> 💡 **Think of It Like This**
> 
> Think of the news desk at a small paper in Roorkee. A reporter files a story about a new bridge. The sub editor checks every number and name against the documents the reporter brought.
> 
> A figure heard at a tea stall is cut. If two official letters give different costs the newer letter is used and the story mentions that the cost was revised. Nothing goes to print until each fact has a document behind it.
> 
> **Each fact is a claim. The documents are sources. The tea stall is an untrusted source. Using the newer letter is how conflicts are settled.**

---

## 2. A Real Story: The Columns That Had to Be Thickened

Roorkee sits in a high seismic zone at the foot of the Himalayas. Home builders there are expected to follow the stricter rules for column size and concrete grade.

### 2.1 The Setup

A structural consultancy in Roorkee answered questions from home owners and small builders. Engineer Vivek Rawat had an assistant built over the firm's notes on the building code. Developer Neha Bisht also added a set of saved forum threads that builders often asked about.

### 2.2 What Went Wrong

A home owner asked about column size and bar sizes for a two storey house. The draft answer said columns of 230 mm were enough. That number came from an old 2016 note. It said 10 mm bars were fine which came from a forum post. It added a beam bar size that no source mentioned at all. Every sentence looked confident and some had citations.

The builder followed it. At inspection the town's engineer pointed out that the newer notes for the zone needed thicker columns of 300 mm. The columns had to be thickened with extra concrete and steel at a cost of about Rs 3 lakh.

![A conflict between two official notes. Notes from 2016 say columns at least 230 mm. Notes from 2024 say columns at least 300 mm in zone IV. A check on which is newer and official leads to using 300 mm and mentioning that the older rule changed](../images/aad-source-verification/conflict.png)

*Both notes were official. The newer one should have decided the answer and the change should have been mentioned.*

### 2.3 Checking Every Claim

Neha added a verification step after the model wrote its draft.

> 💡 **Step by Step**
> 
> - The draft is split into claims and each claim keeps the source it cited.
> - A claim with no source is dropped. A claim citing a forum post is dropped.
> - Every number in a claim must appear in its source. Key words must overlap too.
> - When official notes disagree the newest one wins and the answer says the rule changed.
> - Dropped claims are replaced with a line telling the user to consult an engineer for those details.

---

## 3. Checking Claims One by One

Checking a whole answer at once misses mixed answers where most claims are right and one is not. Claim by claim checks catch them.

- **Split the answer:** One claim per sentence or per fact. Keep each claim's citation with it.
- **Check the numbers:** Every number in the claim must appear in the cited source. A 6 that is not in the source is a made up 6.
- **Check the words:** Key words in the claim should appear in the source so the source is about the same thing.
- **Use a model for meaning:** When the claim paraphrases the source a model can judge whether the source supports it. A small entailment model (also called an NLI model) labels each claim and source pair as supported or contradicted or neutral. An LLM judge with a strict prompt does the same job. Tools such as the Ragas faithfulness metric are built on this idea. Numbers should still be checked in code.
- **Drop or mark:** Remove unsupported claims or label them clearly as not verified.

> **Golden Rule**
> 
> Check every number in an answer against its source in code. Models copy numbers from the wrong place more often than they misread words.

---

## 4. Deciding Which Sources to Trust

Not every document in an index deserves the same weight. Trust levels should be set when documents are added.

![Three trust levels. Current official notes are used first. Older official notes are used with care and only if no newer note exists. Forum posts and blogs are never cited on their own](../images/aad-source-verification/trust.png)

*Trust is set when a document is added. The answer uses the most trusted current source.*

| Source Type | Trust | How to Use It |
|---|---|---|
| Current official notes | High | Cite directly |
| Older official notes | Medium | Use only when no newer note covers the point |
| Manufacturer data sheets | Medium | Cite for that product only |
| Forum posts and blogs | Low | Never cite alone. Use only to find questions worth answering |

---

## 5. When Sources Disagree

Sources will sometimes disagree. Hiding the disagreement is the worst option.

- **Detect it:** Compare sources that state the same kind of fact such as a minimum size.
- **Prefer newer official sources:** The 2024 note beats the 2016 note.
- **Say it changed:** The answer mentions that an older rule said something different. Users who saw the old rule will understand.
- **Escalate ties:** When two sources of the same date and trust disagree send the question to a person.

---

## 6. Verify a Draft Answer in Python

This example checks a draft answer with five claims about columns and concrete. It drops claims with no source or an untrusted source or a number the source does not contain. It also detects that two official notes disagree on column size.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "in", "of", "for", "must", "be", "at", "is", "are", "and", "use", "on", "or", "it", "need"}

SOURCES = {
    "notes-2024": {"trust": "official", "year": 2024,
                   "text": "For buildings in seismic zone IV columns must be at least 300 mm on the shorter side."},
    "notes-2016": {"trust": "official", "year": 2016,
                   "text": "Columns must be at least 230 mm on the shorter side for low rise buildings."},
    "forum-post": {"trust": "forum", "year": 2023,
                   "text": "Most builders use 230 mm columns with 10 mm bars and it works fine."},
    "concrete": {"trust": "official", "year": 2024,
                 "text": "Use concrete of grade M25 or higher for columns in zone IV."},
}

DRAFT = [
    ("Columns in zone IV must be at least 300 mm on the shorter side.", "notes-2024"),
    ("10 mm bars are enough for the main column bars.", "forum-post"),
    ("Use concrete of grade M25 or higher.", "concrete"),
    ("Each column in zone IV needs at least 6 bars.", "notes-2024"),
    ("Beams need 12 mm bars at the bottom.", None),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def numbers(text):
    return set(re.findall(r"\d+", text))


def verify(claim, source_id):
    if source_id is None:
        return False, "no source cited"
    src = SOURCES[source_id]
    if src["trust"] != "official":
        return False, f"{source_id} is a {src['trust']} source"
    missing = numbers(claim) - numbers(src["text"])
    if missing:
        return False, f"{', '.join(sorted(missing))} not found in {source_id}"
    if len(words(claim) & words(src["text"])) < 2:
        return False, f"{source_id} does not say this"
    return True, f"supported by {source_id} ({src['year']})"


def conflicts():
    found = {}
    for sid, src in SOURCES.items():
        m = re.search(r"columns? must be at least (\d+) mm", src["text"].lower())
        if m and src["trust"] == "official":
            found[sid] = int(m.group(1))
    if len(set(found.values())) > 1:
        newest = max(found, key=lambda s: SOURCES[s]["year"])
        same_year = [s for s in found if SOURCES[s]["year"] == SOURCES[newest]["year"]]
        if len(same_year) > 1:
            return f"official notes from the same year disagree on column size: {', '.join(same_year)}. Sending to an engineer."
        older = [f"{s} says {v} mm" for s, v in found.items() if s != newest]
        return f"official notes disagree on column size: {newest} says {found[newest]} mm but {', '.join(older)}. Using the newest."
    return None


print("Checking each claim in the draft answer")
kept = []
for claim, source in DRAFT:
    ok, why = verify(claim, source)
    print(f"  {'KEEP' if ok else 'DROP'}  {claim}")
    print(f"        {why}")
    if ok:
        kept.append(f"{claim} [{source}]")
note = conflicts()
print()
if note:
    print(f"Conflict check: {note}")
print()
print("Verified answer")
for line in kept:
    print(f"  {line}")
print("  Bar sizes for columns and beams need an engineer's design. They are not in our notes.")
```

### 6.2 What You Will See

Save the file as `column_verify.py` and run `python column_verify.py`.

```text
Checking each claim in the draft answer
  KEEP  Columns in zone IV must be at least 300 mm on the shorter side.
        supported by notes-2024 (2024)
  DROP  10 mm bars are enough for the main column bars.
        forum-post is a forum source
  KEEP  Use concrete of grade M25 or higher.
        supported by concrete (2024)
  DROP  Each column in zone IV needs at least 6 bars.
        6 not found in notes-2024
  DROP  Beams need 12 mm bars at the bottom.
        no source cited

Conflict check: official notes disagree on column size: notes-2024 says 300 mm but notes-2016 says 230 mm. Using the newest.

Verified answer
  Columns in zone IV must be at least 300 mm on the shorter side. [notes-2024]
  Use concrete of grade M25 or higher. [concrete]
  Bar sizes for columns and beams need an engineer's design. They are not in our notes.
```

### 6.3 How the Code Works

1. **SOURCES.** Four documents each with a trust level and a year.
2. **DRAFT.** Five claims from the model each with the source it cited or none.
3. **verify.** Drops an uncited claim or one citing a non official source. It also drops one with a number missing from its source or too little shared wording.
4. **conflicts.** Finds official notes that state different column sizes and picks the newest. When the newest notes share a year it sends the question to an engineer instead.
5. **Verified answer.** Keeps only the passing claims with their sources and adds a line about what is missing.

Look at the claim about 6 bars. It cited the official 2024 note but the note never mentions 6. The number check caught a detail the model had made up.

### 6.4 Try These Changes Yourself

1. Change the first claim to say 230 mm and see which check drops it.
2. Add an official note about bar sizes and cite it from the second claim.
3. Give the 2016 note the year 2024 and check that the conflict is sent to a person.

---

## 7. Common Mistakes

Citations make answers look trustworthy. These mistakes break that trust.

### 7.1 Mistakes Teams Make

- Trusting an answer because it has citations without checking them.
- Checking the whole answer at once instead of each claim.
- Indexing forum posts next to official notes with equal trust.
- Letting an older rule and a newer rule both reach the answer silently.
- Not checking numbers in code.
- Removing unsupported claims without telling the user what is missing.

> **Golden Rule**
> 
> Never let a claim through just because it has a citation. The citation must point to a trusted current source that actually says it.

---

## 8. Interview Questions

These questions check whether you can verify RAG answers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is source verification? | Checking each claim in an answer against a trusted source before sending it. |
| Why check claim by claim? | One wrong claim can hide inside an answer that is mostly right. |
| How do you check numbers? | In code by confirming each number also appears in the source. |
| How should forum posts be used? | Never as a source on their own. |
| What do you do when sources disagree? | Prefer the newer official one and say the rule changed. Escalate ties. |
| What happens to unsupported claims? | They are dropped or marked and the user is told what is missing. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Split answers into claims and check each against its source.
- Numbers must appear in the cited source and are checked in code.
- Set trust levels for sources when they are added.
- Detect conflicts and prefer newer official sources.
- Drop or mark unsupported claims and tell the user.

### 9.2 What Comes Next

Verified claims still need to show where they came from. The next lesson **Citation Generation** shows how to attach clear citations to every part of an answer.

