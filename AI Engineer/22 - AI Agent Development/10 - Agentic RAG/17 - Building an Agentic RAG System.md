# Building an Agentic RAG System

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-an-agentic-rag-system

Each lesson in this module added one skill. This lesson joins them into one working system. A question comes in and the agent plans its parts. Each part is rewritten and searched with filters. Results are graded and corrected. Live facts come from tools. Every claim is verified and every sentence carries a citation. When something cannot be found the system says so. **Building an agentic RAG system** is mostly about putting these steps in a sensible order with limits around them. No single step is hard. The value comes from how they fit together.

![The full pipeline in two rows. A question goes to plan the parts then rewrite each part then search and filter. Next comes grade and correct then tools for live data then verify claims and finally an answer with citations](../images/aad-building-an-agentic-rag-system/overview.png)

*Each stage comes from an earlier lesson. The order runs from cheap checks to careful ones.*

This lesson walks through the stages and the limits around them. It also covers how to test the whole system. A Python example then runs a complete pipeline on two questions for a steel stockist. One gets a full cited answer and the other gets an honest gap.

---

## 1. Understanding the Full System

These words describe the system as a whole.

- **Pipeline:** The ordered stages from question to answer.
- **Part:** One piece of the question handled on its own.
- **Evidence:** Facts collected from documents and tools with their sources.
- **Gap:** A part the system could not answer.
- **Run budget:** The caps on searching and calling the model and time for one question.
- **Run trace:** The record of every stage for one question.

> 💡 **Think of It Like This**
> 
> Think of an experienced purchase manager at a steel yard in Hisar. A buyer calls with three questions at once. She splits them on her notepad. Next comes the grade chart and she ignores last year's rate card. A call to the mill gives today's price and the certificate rule comes from the file.
> 
> Before calling back she checks each number once more and notes where it came from. If she cannot find something she says so and promises to call back.
> 
> **The notepad is the plan. Ignoring the old rate card is the filter. Phoning the mill is the live tool. Checking each number is verification and noting where it came from is citation.**

---

## 2. A Real Story: The Quote at the Old Price

Hisar is one of India's main centres for stainless steel. Stockists there sell sheet and coil to fabricators across North India.

### 2.1 The Setup

A stainless steel stockist in Hisar answered buyers' technical and price questions on WhatsApp. Owner Sandeep Mittal had a simple RAG assistant built over the grade guide and sales policy and price lists. Developer Anjali Godara planned to improve it step by step.

### 2.2 What Went Wrong

A fabricator asked three things in one message. Which grade for a kitchen sink and today's price for 1 mm sheet and a certificate for 300 kg. The assistant found the old 2024 price list and quoted Rs 190 a kg. The live price was Rs 228. It said the certificate was free which is true only above 500 kg. Sandeep honoured the quote on two tonnes of sheet and lost money on the order.

![Two rows. The old assistant quoted Rs 190 from a 2024 list and sold 2 tonnes at a loss. The new system dropped the old list and used the live price and quoted Rs 228 with its source](../images/aad-building-an-agentic-rag-system/old-new.png)

*The price came from the wrong place. The new system filters it out and uses a live tool.*

### 2.3 Joining the Pieces

Anjali rebuilt the assistant using every skill in this module.

> 💡 **Step by Step**
> 
> - A plan splits each message into parts such as grade and price and certificate.
> - Each part is rewritten into document words. MTC becomes mill test certificate.
> - Search skips documents marked as old. The 2024 price list can no longer answer.
> - Results are graded. The certificate rule is matched to the order size of 300 kg.
> - Price comes from the live system and uses the grade found earlier.
> - Every number is checked against its source and each sentence gets a reference.

---

## 3. The Stages of the System

Each stage was covered in an earlier lesson. Here is how they line up.

| Stage | Job | Lesson |
|---|---|---|
| Decide | Choose whether to search and which source | Retrieval Decision-Making |
| Plan | Split the question and order the parts | Query Decomposition |
| Rewrite | Turn messages into document words | Query Rewriting |
| Search | Find candidates with keywords and meaning | Hybrid Search |
| Filter | Drop wrong place and old and restricted documents | Document Selection and Filtering |
| Rerank | Put the best candidates first | Reranking Retrieved Documents |
| Grade and correct | Catch wrong results and try again | Corrective Retrieval Strategies |
| Tools | Get live data and exact numbers | Combining RAG with Agent Tools |
| Compress | Keep only what the question needs | Context Compression |
| Verify and cite | Check claims and point to sources | Source Verification |

Not every question needs every stage. A greeting stops at the first stage. A single fact question skips the plan. Add stages only where measurements show they help.

> **Golden Rule**
> 
> Start with the simplest pipeline that passes your test set and add stages one at a time. Each stage should earn its place in the numbers.

---

## 4. Budgets and Limits

An agent that can search and retry needs firm limits. Without them one strange question can run up a large bill.

![Limits on every run. Searches 6 at most. Rewrites 1 per part. Prompt size with a word budget. Model calls with a fixed budget. Time of a few seconds](../images/aad-building-an-agentic-rag-system/limits.png)

*Each limit stops one kind of runaway. All of them end in an honest partial answer.*

- **Hard limits:** Cap searches and rewrites and model calls per question.
- **Partial answers:** When a limit is reached answer what was found and name the gap.
- **One trace per run:** Every stage writes to one trace so any answer can be explained.
- **Cheap first:** Filters and code checks run before model calls.

---

## 5. Testing the Whole System

Test the system at three levels. Each catches different problems.

- **Stage tests:** The planner and the rewriter and the grader each have their own examples.
- **Retrieval tests:** A golden set measures hit rate per category as in **Retrieval Quality Evaluation**.
- **Answer tests:** Real questions with the key facts each answer must contain and the sources it must cite.
- **Gap tests:** Questions with no answer in your data must end in an honest gap.
- **Cost checks:** Track searches and model calls per question and watch for growth.

---

## 6. Build the Full System in Python

This example runs the full pipeline on two questions. One has three parts and uses search and a live price and a certificate rule. Another asks about a product the stockist does not hold. The plan step is a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

MAX_SEARCHES = 6
STOP = {"the", "a", "an", "is", "for", "of", "to", "and", "in", "do", "i", "get", "what", "which", "should", "use", "on", "at", "with", "can", "you", "because", "it", "every", "are"}

DOCS = {
    "d1": {"source": "Grade Guide page 4", "current": True, "text": "Grade 304 stainless steel suits kitchen sinks and food contact because it resists rust."},
    "d2": {"source": "Grade Guide page 6", "current": True, "text": "Grade 430 stainless steel suits dry indoor trim and is not advised for wet kitchens."},
    "d3": {"source": "Sales Policy page 2", "current": True, "text": "A mill test certificate is free with every order above 500 kg."},
    "d4": {"source": "Sales Policy page 3", "current": True, "text": "Orders up to 500 kg can get a mill test certificate copy for Rs 250."},
    "d5": {"source": "Price List 2024 page 1", "current": False, "text": "Grade 304 sheet of 1 mm is Rs 190 a kg."},
}
LIVE_PRICES = {("304", "1 mm"): 228}
GLOSSARY = {"sink": "kitchen sinks", "mtc": "mill test certificate"}


class Run:
    def __init__(self):
        self.trace, self.searches, self.evidence = [], 0, []

    def log(self, stage, detail):
        self.trace.append(f"{stage:<10} {detail}")


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def rewrite(run, ask):
    out = ask
    for short, full in GLOSSARY.items():
        out = re.sub(rf"\b{short}\b", full, out, flags=re.I)
    if out != ask:
        run.log("rewrite", f"{ask!r} -> {out!r}")
    return out


def search(run, query):
    run.searches += 1
    hits = [(len(words(query) & words(d["text"])), i) for i, d in DOCS.items() if d["current"]]
    skipped = [i for i, d in DOCS.items() if not d["current"] and words(query) & words(d["text"])]
    if skipped:
        run.log("filter", f"dropped old document {', '.join(skipped)}")
    hits = sorted((h for h in hits if h[0] >= 2), reverse=True)
    run.log("search", f"{query!r} -> {[i for _, i in hits[:2]] or 'nothing'}")
    return [i for _, i in hits[:2]]


def llm_plan(question):
    q = question.lower()
    if "titanium" in q:
        return [{"id": "stock", "ask": "titanium sheet stock"}]
    return [{"id": "grade", "ask": "best grade for sink"},
            {"id": "price", "needs": "grade"},
            {"id": "certificate", "ask": "mtc for an order of 300 kg"}]


def grade_part(run, ask):
    hits = search(run, rewrite(run, ask))
    if not hits:
        return None
    doc = hits[0]
    grade = re.search(r"Grade (\d+)", DOCS[doc]["text"]).group(1)
    run.evidence.append((f"Grade {grade} suits kitchen sinks.", doc))
    run.log("grade", f"{doc} answers the part")
    return grade


def certificate_part(run, ask):
    hits = search(run, rewrite(run, ask))
    qty = int(re.search(r"(\d+) kg", ask).group(1))
    chosen = next((d for d in hits if ("up to 500" in DOCS[d]["text"]) == (qty <= 500)), None)
    if chosen:
        fee = re.search(r"Rs (\d+)", DOCS[chosen]["text"])
        claim = f"A mill test certificate copy for this order costs Rs {fee.group(1)}." if fee else "A mill test certificate is free with this order."
        run.evidence.append((claim, chosen))
        run.log("grade", f"{chosen} fits {qty} kg")
    return chosen


def price_tool(run, grade):
    price = LIVE_PRICES[(grade, "1 mm")]
    run.log("tool", f"live price of grade {grade} 1 mm is Rs {price} a kg")
    run.evidence.append((f"Today's price for 1 mm is Rs {price} a kg.", "live price"))


def verify(claim, source):
    if source == "live price":
        return True
    return set(re.findall(r"\d+", claim)) <= set(re.findall(r"\d+", DOCS[source]["text"]))


def answer(question):
    run, gaps, found = Run(), [], {}
    for part in llm_plan(question):
        if part["id"] != "price" and run.searches >= MAX_SEARCHES:
            gaps.append(part["id"])
            continue
        if part["id"] == "grade":
            found["grade"] = grade_part(run, part["ask"])
        elif part["id"] == "price":
            if found.get("grade"):
                price_tool(run, found["grade"])
            else:
                gaps.append("price")
        elif part["id"] == "certificate":
            if not certificate_part(run, part["ask"]):
                gaps.append("certificate")
        else:
            if not search(run, part["ask"]):
                gaps.append(part["id"])
    numbers, parts, refs = {}, [], []
    for claim, src in run.evidence:
        if not verify(claim, src):
            run.log("verify", f"dropped {claim!r}")
            continue
        label = "Live price system" if src == "live price" else DOCS[src]["source"]
        if src not in numbers:
            numbers[src] = len(numbers) + 1
            refs.append(f"[{numbers[src]}] {label}")
        parts.append(f"{claim[:-1]} [{numbers[src]}].")
    if gaps:
        parts.append(f"I could not find {' or '.join(gaps)} in our records. Please call the sales desk.")
    return run, " ".join(parts), refs


for q in ["Which grade should I use for a kitchen sink, what is today's price for a 1 mm sheet and do I get an MTC for 300 kg?",
          "Do you stock titanium sheet?"]:
    run, text, refs = answer(q)
    print(f"Q: {q}")
    for line in run.trace:
        print(f"  {line}")
    print(f"  ANSWER {text}")
    for r in refs:
        print(f"  {r}")
    print(f"  searches used {run.searches} of {MAX_SEARCHES}")
    print()
```

### 6.2 What You Will See

Save the file as `steel_rag.py` and run `python steel_rag.py`.

```text
Q: Which grade should I use for a kitchen sink, what is today's price for a 1 mm sheet and do I get an MTC for 300 kg?
  rewrite    'best grade for sink' -> 'best grade for kitchen sinks'
  filter     dropped old document d5
  search     'best grade for kitchen sinks' -> ['d1']
  grade      d1 answers the part
  tool       live price of grade 304 1 mm is Rs 228 a kg
  rewrite    'mtc for an order of 300 kg' -> 'mill test certificate for an order of 300 kg'
  filter     dropped old document d5
  search     'mill test certificate for an order of 300 kg' -> ['d3', 'd4']
  grade      d4 fits 300 kg
  ANSWER Grade 304 suits kitchen sinks [1]. Today's price for 1 mm is Rs 228 a kg [2]. A mill test certificate copy for this order costs Rs 250 [3].
  [1] Grade Guide page 4
  [2] Live price system
  [3] Sales Policy page 3
  searches used 2 of 6

Q: Do you stock titanium sheet?
  filter     dropped old document d5
  search     'titanium sheet stock' -> nothing
  ANSWER I could not find stock in our records. Please call the sales desk.
  searches used 1 of 6
```

### 6.3 How the Code Works

1. **Run.** Holds the trace and the search count and the evidence for one question.
2. **rewrite.** Swaps short forms and everyday words using a glossary.
3. **search.** Skips documents not marked current and needs two shared words for a match.
4. **llm_plan.** Splits the question into parts. Price needs the grade found first.
5. **certificate_part.** Picks the rule that fits the order size.
6. **verify.** Checks that every number in a claim appears in its source.
7. **answer.** Runs the parts within the search limit. The limit applies only to parts that search so the live price still runs. It then builds cited sentences and names any gap.

Look at the first question's trace. The old price list was dropped twice. Its price came from the live system using the grade found in the first part. For the second question nothing was found and the answer said so.

### 6.4 Try These Changes Yourself

1. Change the order in `llm_plan` to 800 kg and check that the free certificate rule is picked and cited.
2. Set `MAX_SEARCHES` to 1 and see the certificate part reported as a gap.
3. Add a claim with a wrong number and watch the verify step drop it.

---

## 7. Common Mistakes

Most failures in full systems come from how the stages fit together.

### 7.1 Mistakes Teams Make

- Building every stage before testing whether each one helps.
- Running model calls before cheap filters and code checks.
- Having no limits on searches or retries.
- Losing track of sources between stages.
- Testing only the final answer and never the stages.
- Hiding gaps instead of answering what was found.

> **Golden Rule**
> 
> Give every run one trace from question to answer. When an answer is wrong the trace shows which stage to fix.

---

## 8. Interview Questions

These questions check whether you can design the whole pipeline.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the main stages? | Decide and plan and rewrite and search and filter and grade and verify and cite. |
| Do all questions use all stages? | No. Simple questions skip most of them. |
| Why add limits? | So one question cannot run up an endless bill. |
| What happens when a limit is reached? | Answer what was found and name the gap. |
| How do you test the system? | At stage level and retrieval level and answer level with gap tests. |
| What should a run trace hold? | Every stage with its input and result and sources. |

---

## 9. Quick Revision

You have finished **Agentic RAG**. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Join the stages in order from cheap checks to careful ones.
- Use each stage only where it earns its place.
- Put firm limits on every run and end in honest gaps.
- Keep one trace and carry sources through every stage.
- Test stages and retrieval and answers and gaps.

### 9.2 Agentic RAG on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agentic RAG | An agent decides when and where to search and checks results |
| Traditional RAG vs Agentic RAG | Route each question to the cheapest path that answers it |
| Retrieval Decision-Making | Pick the source first because facts live in different places |
| Query Decomposition | Split compound questions and keep conditions with their parts |
| Query Rewriting | Turn messages into document words and add no facts |
| Multi-Query Retrieval | Search several angles and fuse the rankings |
| Hybrid Search | Blend keyword and vector search for codes and meaning |
| Reranking Retrieved Documents | A second careful pass puts the best documents first |
| Iterative Retrieval | Search in rounds where each finding shapes the next query |
| Corrective Retrieval Strategies | Grade results and climb a ladder of fixes |
| Retrieval Quality Evaluation | Measure with a golden set and block regressions |
| Document Selection and Filtering | Filter by place and date and role before the prompt |
| Context Compression | Shrink text around the question and protect conditions |
| Source Verification | Check every claim and number against a trusted source |
| Citation Generation | Cite passage IDs and check them in code |
| Combining RAG with Agent Tools | Search is one tool and numbers come from code |
| Building an Agentic RAG System | Join the stages with limits and one trace |

### 9.3 What Comes Next

Next comes **Multi-Agent Systems Fundamentals**. It starts with **Introduction to Multi-Agent Systems** where you will see when one agent is not enough and how several agents can share a job.

