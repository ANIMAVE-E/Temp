# Traditional RAG vs Agentic RAG

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-traditional-rag-vs-agentic-rag

Agentic RAG is not always better than traditional RAG. It answers hard questions better. It also costs more and takes longer and is harder to predict. A question like what is today's rate needs a single lookup. A question that asks about two schemes and compares them needs a plan and several searches. This lesson puts the two designs side by side. You will learn which questions need an agent and how most real systems use both.

![Two pipelines in two rows. Traditional RAG searches once and pastes the top results and answers. Agentic RAG plans the searches and searches each part and checks whether results are good. Good results lead to an answer with sources and poor results lead back to searching](../images/aad-traditional-rag-vs-agentic-rag/overview.png)

*Traditional RAG is a straight line. Agentic RAG plans and checks and can loop back.*

The lesson **Introduction to Agentic RAG** showed what an agent adds to search. Here the focus is on the trade off. A Python example at the end runs five farmer questions through three builds. It counts right answers and model calls and time for each.

---

## 1. Understanding the Two Designs

These words help compare the two designs.

- **Single fact question:** A question one passage can answer such as a price or a rule.
- **Multi part question:** One message that asks two or more things at once.
- **Multi hop question:** A question where the answer to one search decides the next search.
- **Fixed pipeline:** The same steps for every question. Traditional RAG is one.
- **Agent loop:** Steps chosen per question with checks and possible retries.
- **Query router:** A step that sends each question to the pipeline that suits it.
- **Latency budget:** The longest time a user will wait for a reply.

> 💡 **Think of It Like This**
> 
> Think of the enquiry counter at Darbhanga railway station. Ask what time the train to Patna leaves and the clerk reads it off the board in two seconds.
> 
> Now ask how to reach Delhi by Friday with a stop in Patna and a sleeper berth. Here the clerk sends you to a travel agent. That agent checks several trains and compares timings and seats before answering.
> 
> **The enquiry counter is traditional RAG and the travel agent is agentic RAG. Sending every simple question to the travel agent would keep the whole queue waiting.**

---

## 2. A Real Story: Half Answers and Then Slow Answers

Darbhanga is the heart of India's makhana trade. Thousands of families grow fox nut in village ponds across the Mithila region.

### 2.1 The Setup

A farmer producer organisation in Darbhanga runs a WhatsApp helpline for about 3,000 makhana farmers. Coordinator Sunita Jha wanted quick answers about market rates and storage and government subsidies. Developer Abhishek Thakur first built traditional RAG over the scheme notices and the daily rate sheet.

### 2.2 What Went Wrong

Simple questions worked well. Two part questions did not. A farmer asked whether he could get a subsidy on a popping machine and what he needed to register with the organisation. The answer covered only the subsidy. He applied without his land papers and the application came back two weeks later.

Abhishek then read that agentic RAG was the modern way and moved every question to it. Answers became correct but slow. Replies took up to fifteen seconds and the model bill tripled. Most messages were still simple questions about the day's rate that needed one search.

![Three builds compared. Fixed RAG for every question got 3 of 5 right with 5 model calls in 5.1 seconds. Agentic RAG for every question got 5 of 5 right with 17 model calls in 16.1 seconds. A router that picks per question got 5 of 5 right with 11 model calls in 10.7 seconds](../images/aad-traditional-rag-vs-agentic-rag/three-builds.png)

*The router kept every answer right and used far fewer calls than sending everything to the agent.*

### 2.3 Using Both

Sunita and Abhishek looked at a week of messages. About eight in ten asked for one fact.

> 💡 **Step by Step**
> 
> - A router reads each message and marks it as one fact or as many parts or a comparison.
> - One fact questions go to traditional RAG. It makes a single search and a single model call.
> - Many part questions and comparisons go to agentic RAG. It splits them and searches each part.
> - A quick check runs on every traditional answer. If it fails the question moves to the agent.
> - The team tracks the share of questions each path gets every week.

---

## 3. Side by Side

The two designs differ on almost every measure.

| Measure | Traditional RAG | Agentic RAG |
|---|---|---|
| Steps | Fixed and the same every time | Chosen for each question |
| Model calls | One | Usually three or more |
| Time to answer | One model call so often one to three seconds | Several model calls so often five to fifteen seconds |
| Single fact questions | Usually right | Right but slower and costlier |
| Multi part questions | Often half answered | Split and answered in full |
| Stale or wrong results | Used as they are | Graded and searched again |
| Predictability | High | Lower because paths vary |
| Debugging | One search to inspect | A trace of several steps |

> **Golden Rule**
> 
> Measure what your users actually ask before choosing. A design that wins on hard questions can lose overall when most questions are easy.

---

## 4. Which Questions Need an Agent

Some kinds of question are hard for a fixed pipeline. Others are not worth an agent.

- **Many parts:** Two questions in one message need two searches.
- **Comparisons:** Which subsidy is bigger needs both facts and then a comparison.
- **Several sources:** A rate from the market sheet and a rule from a notice need two places.
- **Chained facts:** When the first answer decides what to search next.
- **Freshness:** Questions where old documents can mislead need a grade on dates.
- **Not worth it:** A single price or rule or timing from one clean document.

---

## 5. The Router Approach

Most production systems do not pick one design. They route each question to the cheaper path that can handle it.

![A router between two pipelines. A farmer's question is marked simple or complex. One fact questions go to traditional RAG which costs one call. Questions with many parts or a comparison go to agentic RAG. A traditional answer that fails its check is sent to agentic RAG. Both lead to the reply](../images/aad-traditional-rag-vs-agentic-rag/router.png)

*Easy questions take the cheap path. Hard ones and failed easy ones take the agent path.*

A few habits keep the router honest.

- **Simple signals first:** Phrases such as "and what" or words such as "compare" and "bigger" already mark many complex questions. A small classifier or a cheap model call can handle the rest.
- **Fallback path:** A traditional answer that fails a quick check moves to the agent instead of going out.
- **Traffic shares:** Track how many questions take each path. A sudden jump in agent traffic can mean the router has drifted.
- **Same documents:** Both paths search the same index so answers stay consistent.
- **Router as code:** A router is just a function that returns the name of the next step. In LangGraph it is a conditional edge added with `add_conditional_edges` that points to the traditional node or the agent node.

---

## 6. Compare Three Builds in Python

This example runs five helpline questions through traditional RAG and agentic RAG and a router. Search is word matching and the model is a scripted stand in. Each model call counts as 900 milliseconds and each search as 120 milliseconds.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

RETRIEVE_MS, LLM_MS = 120, 900
STOP = {"the", "a", "an", "is", "are", "what", "how", "should", "i", "can", "get", "do", "to", "on", "in", "of", "and", "with", "my", "which", "or", "need"}

DOCS = {
    "pond-subsidy": "Farmers get a subsidy of 50 percent on the cost of digging a new makhana pond up to Rs 60,000 per acre.",
    "machine-subsidy": "Processing units get a subsidy of 40 percent on popping machines up to Rs 2 lakh.",
    "fpo-registration": "Registration with the FPO needs an Aadhaar card and land papers and a fee of Rs 500.",
    "price-today": "Today's rate for graded makhana at the Darbhanga market is Rs 1,050 a kg.",
    "storage": "Popped makhana should be stored in airtight bags away from moisture.",
}

QUESTIONS = [
    ("What is today's makhana rate?", ["1,050"]),
    ("How should I store popped makhana?", ["airtight"]),
    ("What is the pond subsidy?", ["50 percent"]),
    ("Can I get a subsidy on a popping machine and what do I need to register with the FPO?", ["40 percent", "Aadhaar"]),
    ("Which subsidy is bigger, the pond subsidy or the machine subsidy?", ["pond subsidy is bigger"]),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def retrieve(query):
    return max(DOCS, key=lambda d: len(words(query) & words(d.replace("-", " ") + " " + DOCS[d])))


def traditional(question):
    doc = retrieve(question)
    return DOCS[doc], 1, RETRIEVE_MS + LLM_MS


def is_complex(question):
    return bool(re.search(r"\band what\b|\bbigger\b|\bsmaller\b|\bcompare\b", question.lower()))


def agentic(question):
    calls, ms = 1, LLM_MS
    q = question.lower()
    if "bigger" in q:
        parts = ["pond subsidy", "machine subsidy"]
    else:
        parts = [p.strip(" ?") for p in re.split(r"\band\b", question) if p.strip(" ?")]
    found = {}
    for part in parts:
        doc = retrieve(part)
        calls, ms = calls + 1, ms + RETRIEVE_MS + LLM_MS
        found[part] = DOCS[doc]
    calls, ms = calls + 1, ms + LLM_MS
    if "bigger" in q:
        pct = {p: int(re.search(r"(\d+) percent", t).group(1)) for p, t in found.items()}
        winner = max(pct, key=pct.get)
        return f"The {winner} is bigger at {pct[winner]} percent.", calls, ms
    return " ".join(found.values()), calls, ms


def routed(question):
    return agentic(question) if is_complex(question) else traditional(question)


def correct(answer, facts):
    return all(f.lower() in answer.lower() for f in facts)


print(f"{'question':<52} {'traditional':<12} {'agentic':<12} {'routed'}")
totals = {name: [0, 0, 0] for name in ("traditional", "agentic", "routed")}
for question, facts in QUESTIONS:
    row = []
    for name, fn in [("traditional", traditional), ("agentic", agentic), ("routed", routed)]:
        answer, calls, ms = fn(question)
        ok = correct(answer, facts)
        totals[name][0] += ok
        totals[name][1] += calls
        totals[name][2] += ms
        row.append(f"{'right' if ok else 'WRONG'} {calls}c")
    label = question if len(question) <= 50 else question[:47] + "..."
    print(f"{label:<52} {row[0]:<12} {row[1]:<12} {row[2]}")

print()
print(f"{'pipeline':<12} {'right':<7} {'model calls':<12} total time")
for name, (ok, calls, ms) in totals.items():
    print(f"{name:<12} {ok}/{len(QUESTIONS):<5} {calls:<12} {ms / 1000:.1f} s")
```

### 6.2 What You Will See

Save the file as `makhana_rag.py` and run `python makhana_rag.py`.

```text
question                                             traditional  agentic      routed
What is today's makhana rate?                        right 1c     right 3c     right 1c
How should I store popped makhana?                   right 1c     right 3c     right 1c
What is the pond subsidy?                            right 1c     right 3c     right 1c
Can I get a subsidy on a popping machine and wh...   WRONG 1c     right 4c     right 4c
Which subsidy is bigger, the pond subsidy or th...   WRONG 1c     right 4c     right 4c

pipeline     right   model calls  total time
traditional  3/5     5            5.1 s
agentic      5/5     17           16.1 s
routed       5/5     11           10.7 s
```

### 6.3 How the Code Works

1. **traditional.** Searches once and calls the model once. It answers with the single best document.
2. **agentic.** One planning call and then one search and check per part. A final call writes the answer. For a comparison it reads both percentages and compares them in code.
3. **is_complex.** The router's rule. It looks for a second question or a comparison word.
4. **routed.** Sends complex questions to the agent and the rest to the fixed pipeline.
5. **correct.** Checks that every expected fact appears in the answer.

Look at the summary. The router matched the agent on right answers and used 11 model calls instead of 17.

### 6.4 Try These Changes Yourself

1. Add three more simple questions and see how the gap between agentic and routed grows.
2. Remove the word bigger from the router rule and watch the comparison go wrong.
3. Add a fallback that sends a traditional answer to the agent when it shares fewer than two words with the question.

---

## 7. Common Mistakes

Teams often pick a side instead of matching the design to the question.

### 7.1 Mistakes Teams Make

- Moving every question to agentic RAG because it sounds more advanced.
- Keeping a fixed pipeline for two part questions and accepting half answers.
- Choosing a design without looking at real questions from users.
- Building a router with no fallback when its guess is wrong.
- Comparing designs only on accuracy and ignoring time and cost.
- Letting the two paths search different document sets.

> **Golden Rule**
> 
> Send each question down the cheapest path that can answer it fully. Keep a fallback so a wrong guess costs a little time and not a wrong answer.

---

## 8. Interview Questions

These questions check whether you can choose between the two designs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When is traditional RAG enough? | For single fact questions answered by one clean passage. |
| When does agentic RAG help most? | For questions with many parts or comparisons or several sources. |
| What does agentic RAG cost? | More model calls and more time and less predictable behaviour. |
| What is a query router? | A step that sends each question to the pipeline that suits it. |
| Why add a fallback to the router? | So a wrongly routed question can still get a full answer. |
| How do you choose a design? | Measure a sample of real questions and compare right answers and calls and time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Traditional RAG is fast and cheap and fine for single facts.
- Agentic RAG handles many parts and comparisons and stale results.
- Neither wins everywhere. Measure your real questions.
- A router sends each question down the cheaper path that can answer it.
- Keep a fallback from the cheap path to the agent.

### 9.2 What Comes Next

The first choice an agent makes is whether to search at all and where. The next lesson **Retrieval Decision-Making** shows how it decides.

