# Iterative Retrieval

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-iterative-retrieval

Some questions cannot be answered in one search because you do not know what to search for next until you have read the first result. A farmer asks what to spray on plot 3. First you must find out which pest is on plot 3. Only then can you look up the threshold and the action for that pest. That action points to an advisory which holds the waiting period before picking. **Iterative retrieval** searches in rounds. After each round the agent reads what came back and works out what is still missing. It then writes the next search from those findings.

![An iterative retrieval loop. A question meets a check for any gap. If a fact is missing the agent searches for it and reads the new facts and checks again. When nothing is missing it answers. When the round limit is hit it answers and names the gap](../images/aad-iterative-retrieval/overview.png)

*Each round fills one gap. The loop stops when nothing is missing or the round limit is reached.*

This lesson shows how the loop finds gaps and builds the next query. You will see how it differs from decomposition and how to keep it from wandering. A Python example then answers a cotton farmer's question in three rounds and compares it with a single search.

---

## 1. Understanding Iterative Retrieval

These words describe the parts of the loop.

- **Hop:** One search and read step in the chain.
- **Multi hop question:** A question that needs several hops where each depends on the one before.
- **Gap:** A fact the answer needs that has not been found yet.
- **Evidence store:** The facts collected so far with the document each came from.
- **Next query:** A search written from the facts already found such as the pest name.
- **Round limit:** The most hops allowed before the agent must answer.

> 💡 **Think of It Like This**
> 
> Think of tracing a lost parcel in Akola. You ask the courier office and learn it went to the hub at Murtizapur. A call to the hub tells you it was loaded on the wrong van. Then that van's driver finds it sitting in his godown.
> 
> You could not have called the driver first because you did not know which van it was. Each answer told you where to ask next.
> 
> **Each call is a hop. Learning the hub name is a fact that shapes the next query. Finding the parcel is the point where nothing is missing.**

---

## 2. A Real Story: Picking Too Soon

Akola is in the cotton belt of Vidarbha. Pink bollworm is one of the most serious pests for cotton growers in the region.

### 2.1 The Setup

A farmer producer company near Akola keeps field logs for its members' plots and a set of pest advisories. Agronomist Prashant Wankhede asked for a helpline assistant that could answer from both. Developer Snehal Deshmukh built it with one search per question.

### 2.2 What Went Wrong

A farmer wrote that the traps on plot 3 were high last week. What should he spray and how long before he could pick? The single search matched the field log for plot 3 because it shared the most words. The reply repeated the log. Traps caught 11 pink bollworm moths per trap on three nights in a row.

It gave no advice on the next step. The farmer bought a spray a shop owner suggested. He sent pickers into the field two days later. Several pickers complained of itching and he had to stop picking for the week. The advisory with the right spray and a seven day wait was in the notes. Reaching it needed the pest name first and then the advisory number.

![Three rounds of search. Round 1 searched the field log for plot 3 and found pink bollworm at 11 per trap. Round 2 used the pest name to search the bollworm threshold and found 8 per trap so Advisory 14. Round 3 used the advisory to search Advisory 14 and found wait 7 days to pick](../images/aad-iterative-retrieval/hops.png)

*Each round used something found in the round before. No single search could have reached the advisory.*

### 2.3 Searching in Rounds

Snehal changed the assistant to search in rounds.

> 💡 **Step by Step**
> 
> - The agent keeps a short list of facts the answer needs. Pest and count and threshold and advisory and waiting period.
> - Round one searches the field log for the plot named in the question and finds the pest and the count.
> - Round two searches the threshold for that pest and finds the action. It points to Advisory 14.
> - Round three searches Advisory 14 and finds the waiting period.
> - With nothing missing the agent answers. It never takes more than four rounds.

---

## 3. How the Loop Works

The loop is simple to describe. Its quality depends on how well it spots gaps and writes the next query.

- **Know what the answer needs:** A list of slots such as pest and threshold and waiting period makes gaps easy to see.
- **Read before searching again:** Each result is read for fresh facts that fill slots or point to another place.
- **Query from findings:** The next search uses what was found. Pink bollworm action threshold is a far better query than the farmer's words.
- **Skip what was seen:** A document already read should not come back in a later round.
- **Stop on time:** Stop when every slot is filled or when the round limit is reached.

> **Golden Rule**
> 
> Write each new query from facts the agent has found and never from the original question again. Repeating the original question returns the same documents every round.

---

## 4. Iterative Retrieval and Decomposition

Both split work into several searches. They differ in when the searches are decided.

![Two rows. Decomposition plans all parts at the start and searches them and combines the results. Iterative retrieval searches one thing and reads what came back and chooses the next search from the findings](../images/aad-iterative-retrieval/plan-vs-iterate.png)

*Decomposition knows its parts up front. Iterative retrieval discovers the next part from each result.*

| Question | Decomposition | Iterative Retrieval |
|---|---|---|
| When are searches chosen? | All at the start | One at a time after reading results |
| Best for | Several separate parts named in the question | Chains where each answer leads to the next |
| Can run searches together? | Yes for independent parts | No because each depends on the last |
| Typical example | Permit and taxi and homestay | Pest then threshold then advisory |

Real agents often mix the two. A plan splits a question into parts and one of those parts is answered by an iterative chain.

This loop is the idea behind research methods such as Self-Ask and IRCoT which interleave reasoning steps with retrieval. In LangGraph it is usually a retrieve node and a grade node with a conditional edge that loops back to retrieve while gaps remain and a round counter in the state stops it.

---

## 5. Keeping the Loop Safe

A loop that searches on its own can wander off or run up costs. Some simple limits keep it in line.

- **A round limit:** Three or four hops covers most questions. More usually means the agent is lost.
- **Stop on no progress:** If a round adds no new fact stop instead of trying again with similar words.
- **Keep the original question:** Every hop serves the farmer's question. The final answer is written against it.
- **Log each hop:** Save the query and the document and the facts found so a wrong answer can be traced.
- **Name the gaps:** At the limit name the unfound facts instead of guessing.

---

## 6. Search in Rounds in Python

This example answers one farmer question with a single search and then with iterative retrieval. The next query step is a scripted stand in for an LLM that looks at which facts are still missing.

### 6.1 The Full Code

The code needs Python 3.9 or newer.

```python
import re

MAX_ROUNDS = 4
STOP = {"the", "a", "is", "in", "on", "of", "for", "to", "and", "what", "how", "i", "can", "should", "were", "before", "it", "use", "after", "long"}

DOCS = {
    "log-plot1": "Field log plot 1: no pest above threshold. Light whitefly seen near the border.",
    "log-plot3": "Field log plot 3: traps caught 11 pink bollworm moths per trap on 3 nights in a row last week.",
    "traps": "Install 5 pheromone traps per acre to watch for bollworm moths.",
    "pbw-threshold": "Pink bollworm action threshold is 8 moths per trap for 3 nights in a row. Above it use the spray in Advisory 14.",
    "advisory-14": "Advisory 14 lists the approved bollworm spray. Wait 7 days after spraying before picking cotton.",
    "whitefly": "For whitefly start with yellow sticky traps before any spray.",
}
QUESTION = "Plot 3 traps were high last week. What should I spray and how long before I can pick?"
MUST = ["Advisory 14", "7 days"]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def retrieve(query, seen):
    options = [d for d in DOCS if d not in seen]
    return max(options, key=lambda d: len(words(query) & words(DOCS[d])))


def read_facts(doc, facts):
    text = DOCS[doc]
    if doc.startswith("log-"):
        facts["log"] = doc
    if m := re.search(r"(\d+) ([a-z ]+?) moths per trap", text):
        if doc.startswith("log-"):
            facts["pest"], facts["count"] = m.group(2), int(m.group(1))
    if m := re.search(r"threshold is (\d+)", text):
        facts["threshold"] = int(m.group(1))
    if m := re.search(r"(Advisory \d+)", text):
        facts["advisory"] = m.group(1)
    if m := re.search(r"Wait (\d+ days)", text):
        facts["wait"] = m.group(1)


def llm_next_query(question, facts):
    if "log" not in facts:
        plot = re.search(r"plot (\d+)", question.lower()).group(1)
        return f"field log plot {plot} traps"
    if "pest" not in facts:
        return None
    if "threshold" not in facts:
        return f"{facts['pest']} action threshold"
    if "wait" not in facts and "advisory" in facts:
        return f"{facts['advisory']} spray waiting days picking"
    return None


def write_answer(question, facts):
    plot = re.search(r"plot (\d+)", question.lower()).group(1)
    if "pest" not in facts:
        return f"The plot {plot} log shows no pest above threshold so no spray is needed."
    if facts.get("count", 0) <= facts.get("threshold", 99):
        return f"Not enough evidence to advise a spray for plot {plot}."
    answer = (f"Plot {plot} has {facts['pest']} at {facts['count']} per trap which is above the threshold of "
              f"{facts['threshold']}. Use the spray in {facts.get('advisory')}")
    if "wait" in facts:
        return answer + f" and wait {facts['wait']} before picking."
    return answer + ". The waiting period before picking was not found so check the advisory before picking."


def iterative(question):
    facts, seen, trace = {}, set(), []
    for n in range(1, MAX_ROUNDS + 1):
        query = llm_next_query(question, facts)
        if query is None:
            trace.append(f"round {n}: nothing missing so stop")
            break
        doc = retrieve(query, seen)
        seen.add(doc)
        before = len(facts)
        read_facts(doc, facts)
        trace.append(f"round {n}: {query!r} -> {doc}")
        if len(facts) == before:
            trace.append(f"round {n} found no new fact so stop")
            break
    return write_answer(question, facts), trace, facts


def one_search(question):
    doc = retrieve(question, set())
    return DOCS[doc], [f"one search: whole question -> {doc}"]


for name, run in [("one search", one_search), ("iterative", lambda q: iterative(q)[:2])]:
    answer, trace = run(QUESTION)
    print(f"== {name}")
    for line in trace:
        print(f"  {line}")
    print(f"  answer: {answer}")
    print(f"  has {', '.join(m for m in MUST if m in answer) or 'none'} of the needed facts")
    print()
```

### 6.2 What You Will See

Save the file as `cotton_hops.py` and run `python cotton_hops.py`.

```text
== one search
  one search: whole question -> log-plot3
  answer: Field log plot 3: traps caught 11 pink bollworm moths per trap on 3 nights in a row last week.
  has none of the needed facts

== iterative
  round 1: 'field log plot 3 traps' -> log-plot3
  round 2: 'pink bollworm action threshold' -> pbw-threshold
  round 3: 'Advisory 14 spray waiting days picking' -> advisory-14
  round 4: nothing missing so stop
  answer: Plot 3 has pink bollworm at 11 per trap which is above the threshold of 8. Use the spray in Advisory 14 and wait 7 days before picking.
  has Advisory 14, 7 days of the needed facts
```

### 6.3 How the Code Works

1. **retrieve.** Returns the best matching document that has not been seen yet in this run.
2. **read_facts.** Notes which field log was read and pulls the pest and count and threshold and advisory and waiting period out of a document when they are present.
3. **llm_next_query.** Looks at the missing facts and builds the next search. The first query takes the plot number from the question. Later queries use facts gathered earlier. It returns nothing when no gap is left or when the log shows no pest.
4. **write_answer.** Writes the reply from the facts. If the waiting period was never found it says so instead of guessing.
5. **iterative.** Runs up to four rounds and stops early when a round adds no new fact.
6. **one_search.** The old design. It searches once with the whole question.

Look at round two. Its query was pink bollworm action threshold. Those words came from the field log found in round one and not from the farmer's message.

### 6.4 Try These Changes Yourself

1. Set `MAX_ROUNDS` to 2 and see the answer name the missing waiting period instead of guessing.
2. Ask about plot 1 and check that the agent stops after the log and does not advise a spray.
3. Ask about plot 7 which has no field log. The search still returns the plot 3 log and the agent advises a spray for the wrong plot. Make `read_facts` accept a log only when its plot number matches the question.

---

## 7. Common Mistakes

Iterative loops fail in a few predictable ways.

### 7.1 Mistakes Teams Make

- Searching only once for questions that need a chain of facts.
- Repeating the original question every round and getting the same results.
- Having no round limit so the agent keeps searching.
- Not tracking which documents were already read.
- Answering after the limit as if every fact had been found.
- Not logging hops so a wrong chain cannot be traced.

> **Golden Rule**
> 
> Track what the answer still needs after every round. A loop that cannot say what it is missing does not know when to stop.

---

## 8. Interview Questions

These questions check whether you understand iterative retrieval.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is iterative retrieval? | Searching in rounds where each new search is written from what earlier rounds found. |
| What is a multi hop question? | One that needs several searches each depending on the one before. |
| How does it differ from decomposition? | Decomposition plans all parts up front. Iterative retrieval chooses each next search from results. |
| How do you write the next query? | From earlier findings such as a pest name or an advisory number. |
| When should the loop stop? | Once every slot is filled or the limit is hit or a round adds no fact. |
| What should happen at the round limit? | Answer with what was found and name what is still missing. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use iterative retrieval when each answer leads to the next search.
- Keep a list of facts the answer needs and fill it round by round.
- Write each new query from facts already found.
- Skip documents already read and stop when nothing new appears.
- Cap the rounds and name any gap that remains.

### 9.2 What Comes Next

Sometimes a search returns poor results and the agent must notice and recover. The next lesson **Corrective Retrieval Strategies** shows how.

