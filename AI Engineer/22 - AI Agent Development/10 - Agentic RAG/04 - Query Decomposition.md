# Query Decomposition

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-query-decomposition

People rarely ask one thing at a time. A visitor writes one message that asks about a permit and a taxi and a place to stay near the festival. A single search on that whole message finds whichever document matches the most words. It answers one part and drops the rest. **Query decomposition** splits a big question into small questions that each need one search. Some parts can be searched at once. Some must wait for an earlier answer. The agent then combines the results and checks that every part was answered.

![Query decomposition. One long question goes to an LLM that plans the parts. Three parts run at once. Where is the venue and is a permit needed and how to come from Dimapur. The stay near the venue waits for the venue answer. All parts meet in a step that combines them and checks every part before the answer](../images/aad-query-decomposition/overview.png)

*Independent parts run together. The stay waits for the venue. Nothing is sent until every part is checked.*

This lesson shows how to split a question well and how to handle parts that depend on each other. You will also learn how to check coverage before replying. A Python example then answers a Hornbill Festival question with one search and with decomposition and counts what each covers.

---

## 1. Understanding Query Decomposition

These words describe the parts of decomposition.

- **Compound question:** One message that asks for several facts.
- **Sub question:** One small question that one search can answer.
- **Independent sub question:** A part that needs nothing from the others and can be searched at any time.
- **Dependent sub question:** A part that needs an earlier answer first. Near the venue needs the venue.
- **Plan:** The list of sub questions with what each one needs.
- **Synthesis:** Combining the answers to all parts into one reply.
- **Coverage check:** Confirming that every part of the original question has an answer.

> 💡 **Think of It Like This**
> 
> Think of a grandmother in Kohima sending her grandson to the market with one long instruction. Buy pork for tonight and bamboo shoot if it is fresh. If the bus to Dimapur runs tomorrow then buy two tickets.
> 
> A sensible boy turns this into separate errands. The pork and the bamboo shoot can be bought in any order. The tickets wait until he has checked that the bus runs. Before heading home he goes through the list once more to make sure nothing was missed.
> 
> **Each errand is a sub question. The tickets are a dependent part. Going through the list before heading home is the coverage check.**

---

## 2. A Real Story: The Group Stopped at the Check Gate

Every December the Hornbill Festival brings visitors from across India and abroad to Kisama near Kohima. Most fly into Dimapur and travel up by road.

### 2.1 The Setup

A tour desk in Kohima answered festival enquiries on WhatsApp. Its manager Atono Kire had an assistant built on RAG over the desk's notes. These covered festival dates and the venue and permits and transport and homestays. Developer Imkong Jamir sent each message as one search and answered from the best match.

### 2.2 What Went Wrong

A group of six from Pune sent one long message. Did they need a permit and how would they get there from Dimapur and where could they stay near the venue under Rs 2,000? The search matched the homestay notice best because it shared the most words. The reply listed homestays and said nothing about the permit or the taxi.

Visitors from outside Nagaland need an Inner Line Permit. The group reached the check gate without one and lost most of a day applying for it. Other replies had a quieter problem. Near the venue meant nothing to the search because the message never named the venue. Some visitors were sent to homestays in Kohima town about 12 km away.

![Two rows. One search matched the whole question to the homestay notice and covered 1 of 4 parts with no permit and no taxi. Decomposed ran four small searches with one waiting for another and covered 4 of 4 parts with venue and permit and taxi and stay](../images/aad-query-decomposition/one-vs-split.png)

*The same notes answered every part once the question was split.*

### 2.3 Splitting the Questions

Imkong added a planning step before any search.

> 💡 **Step by Step**
> 
> - The model reads the message and writes a short plan of sub questions with what each one needs.
> - Where is the festival and is a permit needed and how to travel from Dimapur need nothing else so they run together.
> - The stay question waits. Once the venue is known as Kisama the search becomes homestays beside Kisama under Rs 2,000.
> - Each answer is kept next to its sub question.
> - A final step writes one reply with a short part for each question and checks that none is missing.

---

## 3. How to Split a Question

A good plan is short and each part is clear. These habits help.

| Sub Question | Needs | Why It Is Separate |
|---|---|---|
| Where is the Hornbill Festival held? | Nothing | The venue is in the festival notice |
| Do visitors to Nagaland need a permit? | Nothing | Permits are in a separate notice |
| Shared taxi from Dimapur to Kohima | Nothing | Transport has its own notes |
| Homestays beside the venue within budget | The venue | Near the venue means nothing until the venue is known |

- **One fact per part:** Each sub question should be answerable by one search.
- **Keep conditions attached:** The Rs 2,000 budget belongs to the stay part and not to the taxi part.
- **Name the needs:** A dependent part says which earlier answer it needs.
- **Cap the parts:** Five parts is a sensible limit. More usually means the question should be asked in steps.
- **Keep the original:** The final answer is written against the original question and not the parts.

In a real build the planner is an LLM call that returns structured output. Asking for JSON that matches a schema keeps the plan easy to check in code. Here is a small **Pydantic** schema for the plan. It also enforces the five part cap.

```python
from pydantic import BaseModel, Field


class SubQuestion(BaseModel):
    id: str
    ask: str
    needs: list[str] = Field(default_factory=list)


class Plan(BaseModel):
    parts: list[SubQuestion] = Field(max_length=5)


raw = """{"parts": [
  {"id": "q1", "ask": "Where is the Hornbill Festival held?", "needs": []},
  {"id": "q2", "ask": "Do visitors to Nagaland need a permit?"},
  {"id": "q3", "ask": "Shared taxi from Dimapur to Kohima"},
  {"id": "q4", "ask": "Homestays beside {q1} under Rs 2,000", "needs": ["q1"]}
]}"""

plan = Plan.model_validate_json(raw)
for part in plan.parts:
    print(part.id, part.needs, part.ask)
```

Running it prints the four parts with their needs. A missing needs field becomes an empty list and a plan with six parts fails validation.

```text
q1 [] Where is the Hornbill Festival held?
q2 [] Do visitors to Nagaland need a permit?
q3 [] Shared taxi from Dimapur to Kohima
q4 ['q1'] Homestays beside {q1} under Rs 2,000
```

---

## 4. Independent and Dependent Parts

Parts that need nothing from each other can be searched at the same moment as in **Parallel Workflow Pattern**. Parts that need an earlier answer must wait for it.

- **Run independent parts together:** Venue and permit and taxi can all search at once. The reply is faster.
- **Fill in the gap:** A dependent part has a placeholder such as the venue. The agent fills it from the earlier answer before searching.
- **Check the order:** Code should refuse a plan where a part needs an answer that has not been found yet.
- **Stop a broken chain:** If the venue search fails the stay search should not run on a guess.

> **Golden Rule**
> 
> Never search a dependent part before its earlier answer exists. Filling a placeholder with a guess turns one wrong fact into two.

---

## 5. Combining and Checking

Splitting is only half the job. The answers must come back together without losing a part.

![A coverage check. A draft answer is checked for every part. When all are covered it is sent. Otherwise the missing part is searched once more and checked again. Success sends the answer and failure sends it with a note saying what is missing](../images/aad-query-decomposition/coverage.png)

*A missing part gets one more search. If it is still missing the reply says so honestly.*

- **One section per part:** The reply answers each part in turn so nothing hides inside a long paragraph.
- **A coverage list:** Code checks a key fact for each part before the reply goes out.
- **One retry:** A missing part gets one more search with clearer words.
- **Honest gaps:** If a part is still missing the reply says so and offers a phone number.

---

## 6. When Not to Decompose

Decomposition adds a planning call and more searches. It is not always worth it.

- **Single fact questions:** What time does the festival open needs one search.
- **Over splitting:** Breaking one fact into three parts wastes calls and can lose context.
- **Unclear questions:** If the parts are not clear ask the user one short question first.

---

## 7. Split a Festival Question in Python

This example answers one long visitor question two ways. One search uses the whole message. The decomposed build plans four parts and runs them in waves. Parts with no needs search together in the first wave using a thread pool. The stay part runs in the second wave once the venue is known. The planner is a scripted stand in for an LLM.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re
from concurrent.futures import ThreadPoolExecutor

STOP = {"i", "want", "to", "the", "a", "do", "how", "get", "there", "from", "and", "where", "can", "under", "is", "held", "for", "of", "in", "near", "see", "need", "go"}

DOCS = {
    "festival": "The Hornbill Festival runs from 1 to 10 December every year at Kisama Heritage Village about 12 km from Kohima.",
    "permit": "Visitors from outside Nagaland need an Inner Line Permit. Apply online at least 3 days before travel.",
    "transport": "Shared taxis from Dimapur to Kohima leave every hour and take about 3 hours. The fare is about Rs 400.",
    "stay-kohima": "Homestays in Kohima town cost Rs 1,800 to Rs 3,500 a night.",
    "stay-kigwema": "Homestays in Kigwema village beside Kisama cost Rs 1,500 to Rs 2,000 a night and fill up by October.",
    "weather": "December nights in Kohima drop to about 5 degrees so carry warm clothes.",
}

QUESTION = ("I want to see the Hornbill Festival. Do I need a permit, how do I get there from Dimapur "
            "and where can I stay near the venue under Rs 2,000?")
MUST_COVER = {"venue": "Kisama Heritage Village", "permit": "Inner Line Permit", "taxi fare": "Rs 400", "stay": "Kigwema"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def retrieve(query):
    return max(DOCS, key=lambda d: len(words(query) & words(DOCS[d])))


def llm_plan(question):
    return [
        {"id": "q1", "ask": "Where is the Hornbill Festival held?", "needs": []},
        {"id": "q2", "ask": "Do visitors to Nagaland need a permit?", "needs": []},
        {"id": "q3", "ask": "Shared taxi from Dimapur to Kohima", "needs": []},
        {"id": "q4", "ask": "Homestays beside {q1} under Rs 2,000", "needs": ["q1"]},
    ]


def venue_from(text):
    return re.search(r"at (\w+)", text).group(1)


def coverage(answer):
    return [k for k, fact in MUST_COVER.items() if fact in answer]


def one_search(question):
    doc = retrieve(question)
    return DOCS[doc], [f"search whole question -> {doc}"]


def decomposed(question):
    plan, results, trace = llm_plan(question), {}, []
    ids = {step["id"] for step in plan}
    if any(n not in ids for step in plan for n in step["needs"]):
        raise RuntimeError("plan needs a part that does not exist")
    pending, wave = list(plan), 0
    while pending:
        ready = [s for s in pending if all(n in results for n in s["needs"])]
        if not ready:
            raise RuntimeError("plan has a loop of needs")
        wave += 1
        asks = [s["ask"].format(**{n: venue_from(results[n]) for n in s["needs"]}) for s in ready]
        with ThreadPoolExecutor() as pool:
            docs = list(pool.map(retrieve, asks))
        for step, ask, doc in zip(ready, asks, docs):
            results[step["id"]] = DOCS[doc]
            after = f" after {', '.join(step['needs'])}" if step["needs"] else ""
            trace.append(f"wave {wave} {step['id']} {ask!r}{after} -> {doc}")
        pending = [s for s in pending if s not in ready]
    return " ".join(results[s["id"]] for s in plan), trace


for name, fn in [("one search", one_search), ("decomposed", decomposed)]:
    answer, trace = fn(QUESTION)
    got = coverage(answer)
    print(f"== {name}")
    for line in trace:
        print(f"  {line}")
    print(f"  covers {len(got)} of {len(MUST_COVER)}: {', '.join(got) or 'nothing'}")
    missing = [k for k in MUST_COVER if k not in got]
    print(f"  missing: {', '.join(missing) or 'none'}")
    print()
```

### 7.2 What You Will See

Save the file as `hornbill_split.py` and run `python hornbill_split.py`.

```text
== one search
  search whole question -> stay-kigwema
  covers 1 of 4: stay
  missing: venue, permit, taxi fare

== decomposed
  wave 1 q1 'Where is the Hornbill Festival held?' -> festival
  wave 1 q2 'Do visitors to Nagaland need a permit?' -> permit
  wave 1 q3 'Shared taxi from Dimapur to Kohima' -> transport
  wave 2 q4 'Homestays beside Kisama under Rs 2,000' after q1 -> stay-kigwema
  covers 4 of 4: venue, permit, taxi fare, stay
  missing: none
```

### 7.3 How the Code Works

1. **MUST_COVER.** One key fact for each part of the question. The coverage check looks for these.
2. **one_search.** Searches with the whole question and answers from the single best match.
3. **llm_plan.** The stand in planner. The stay part has a placeholder and names q1 as its need.
4. **decomposed.** First refuses a plan that needs a part that does not exist. Then it runs every part whose needs are met as one wave and searches that wave in parallel with `ThreadPoolExecutor`. It fills the placeholder with the venue from the q1 answer before the second wave. If no part is ready it stops because the needs form a loop.
5. **coverage.** Lists which parts the final answer covers and which are missing.

Look at the stay search. It became homestays beside Kisama only after q1 found the venue. That is why it found the homestays in Kigwema instead of Kohima town.

### 7.4 Try These Changes Yourself

1. Change q4 so it needs a part called q9 and see the plan check stop the run.
2. Add a fifth part about the weather and a fact for it in `MUST_COVER`.
3. Delete the permit notice and add a retry that reports the permit as missing.
4. Make q1 need q4 as well and see the loop check stop the run.

---

## 8. Common Mistakes

Decomposition fails in a few familiar ways.

### 8.1 Mistakes Teams Make

- Searching a long compound question as one query.
- Losing a condition such as a budget when splitting.
- Running a dependent part before the answer it needs.
- Splitting simple questions into many parts.
- Combining answers into one paragraph where a missing part goes unnoticed.
- Sending the reply without checking every part.

> **Golden Rule**
> 
> Check coverage against the original question before every reply. A reply that answers three of four parts looks complete to the person who asked.

---

## 9. Interview Questions

These questions check whether you can apply decomposition.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is query decomposition? | Turning one big question into small parts that a single search can answer. |
| What is a dependent sub question? | One that needs an earlier answer such as near the venue needing the venue. |
| How are independent parts run? | Together at the same time to save time. |
| Why keep conditions attached to parts? | So a budget or date stays with the part it limits. |
| What is a coverage check? | Confirming each part of the original question has an answer before replying. |
| When should you not decompose? | For single fact questions or when the parts are unclear. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Split compound questions into parts that one search can answer.
- Keep each condition with the part it belongs to.
- Run independent parts together and dependent parts after their needs.
- Fill placeholders from real answers and never from guesses.
- Check that every part is covered before replying.

### 10.2 What Comes Next

Even a single part can be phrased badly for search. The next lesson **Query Rewriting** shows how to turn a user's words into better search words.

