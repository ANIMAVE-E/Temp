# Introduction to Agentic RAG

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agentic-rag

Retrieval augmented generation or RAG gives a model facts it does not know by searching your documents first. The usual pipeline is fixed. Every question is searched and the top few matches are pasted into the prompt. Then the model answers. **Agentic RAG** puts an agent in charge of that search. It judges whether a search is needed at all and where to look. It checks whether the results really answer the question. When they do not it searches again with better words. It answers only when it has good evidence and it names the source.

![An agentic RAG loop. A question first meets a check on whether a search is needed. If not the agent answers directly. If yes it retrieves documents and grades the results. Good results lead to an answer with sources. Poor results lead to a rewritten query and another retrieval](../images/aad-introduction-to-agentic-rag/overview.png)

*The agent decides whether to search and grades what comes back. Poor results trigger a better search instead of a wrong answer.*

This lesson explains what changes when retrieval becomes a tool the agent controls. You will see the decisions the agent takes over from the fixed pipeline. You will also meet the patterns that the rest of **Agentic RAG** covers. The basics of embeddings and vector search are covered in the **RAG and Vector Search** track of AI Engineering. Here the focus is on the agent around the search.

---

## 1. Understanding Agentic RAG

These words appear in every lesson of this module.

- **RAG:** Searching documents for relevant text and giving that text to the model before it answers.
- **Retriever:** The part that finds matching text. It can be keyword search or vector search or both.
- **Chunk:** A small piece of a document stored for search such as one paragraph.
- **Traditional RAG:** A fixed pipeline that always searches once and always uses the top results.
- **Agentic RAG:** RAG where an agent decides when and where and how to search and checks the results.
- **Retrieval grading:** A check on whether the retrieved text is relevant and current enough to answer.
- **Query rewriting:** Changing the search words so the next search finds better text.
- **Citation:** A pointer from the answer to the document it came from.

> 💡 **Think of It Like This**
> 
> Think of two ways to find a book in a library in Gaya. One is a machine near the door. You type a few words and it drops the three books whose titles match best. It does this even if you only typed thank you.
> 
> The other is the librarian. She first asks whether you need a book at all. Then she picks the right shelf and checks the edition year. If the first book does not answer your question she goes back for another. When she hands it over she tells you which book and which page.
> 
> **The machine is traditional RAG. The librarian is agentic RAG. Checking the edition year is retrieval grading. Going back to the shelf with a better idea is query rewriting.**

---

## 2. A Real Story: Last Year's Festival Dates

Bodh Gaya near Gaya draws pilgrims from Sri Lanka and Thailand and Japan and Bhutan all year. Winter prayer festivals bring the largest crowds and rooms fill up weeks before.

### 2.1 The Setup

A travel cooperative in Gaya ran a WhatsApp help desk for pilgrims. Coordinator Tenzin Dorje asked a developer named Ritesh Kumar to add an AI assistant. Ritesh built a standard RAG pipeline over the cooperative's notices. They covered temple rules and bus times and guest house rules and festival dates. Every message was searched and the top three matches were sent to the model with the question.

### 2.2 What Went Wrong

Small problems came first. A pilgrim who wrote thank you got a reply about leaving shoes at the temple gate. The pipeline always searched and always used whatever came back.

Then came a costly one. The festival notice from the previous year said the festival runs this year from 2 December. Pilgrims asking when is the festival this year matched that old notice better than the new one. About 40 pilgrims booked rooms for the wrong week. Nobody noticed until groups started arriving ten days early.

![Two rows. The fixed RAG row shows a thank you message answered with a temple shoe rule and last year's festival dates sent as this year's so 40 pilgrims booked the wrong week. The agentic RAG row shows a greeting answered without a search and the old notice graded and refused and the query rewritten so the right dates were found with a source](../images/aad-introduction-to-agentic-rag/fixed-vs-agentic.png)

*The documents and model were the same. Letting the agent decide and check every search stopped the wrong dates.*

### 2.3 Putting an Agent in Charge of Search

Ritesh kept the documents and the model and changed who controlled the search.

> 💡 **Step by Step**
> 
> - First the agent checks whether the message needs a search. Greetings and thanks do not.
> - It searches and then grades the top result. A notice dated an earlier year fails the check for a question about this year.
> - On a failed grade it rewrites the query. This year becomes the actual year and the search runs again.
> - It answers only from a result that passed the grade and adds the name of the notice it used.
> - If two searches still fail it admits it has no current answer and offers a phone number.

---

## 3. What the Agent Controls

A fixed pipeline makes the same choices for every question. Agentic RAG hands those choices to the agent.

![Five decisions the agent takes over. Whether to search. Where to search. What words to search with. Whether the results are good. When to stop and answer](../images/aad-introduction-to-agentic-rag/decisions.png)

*Each of these was fixed in a traditional pipeline. Each one becomes a decision the agent makes per question.*

Each decision has a lesson of its own in this module.

- **Whether to search:** Some questions need no documents. Others need a tool such as a calculator instead.
- **Where to search:** A question about fees belongs in the fee notices and not in the bus timetable.
- **What words to use:** The user's words are often not the best search words.
- **Whether results are good:** Text can match the words and still be old or off topic.
- **When to stop:** Searching forever wastes money. The agent stops when it has evidence or admits it has none.

In practice retrieval is given to the agent as a tool such as `search_notices(query)`. The model calls it through normal tool calling and can call it again with new words. Grading can be a rule on metadata like the year check in section 6. It can also be a small LLM call that answers relevant or not relevant for each chunk. Research papers gave some of these loops names you will meet later. Self-RAG trains a model to decide when to retrieve and to critique its own output. Corrective RAG grades results and falls back to another search when they are weak. Adaptive RAG picks no search or one search or many steps based on how hard the question is.

> **Golden Rule**
> 
> Never let retrieved text reach the answer without a check. Matching words is not the same as answering the question.

---

## 4. Traditional and Agentic RAG at a Glance

The next lesson compares the two in depth. Here is the short version.

| Question | Traditional RAG | Agentic RAG |
|---|---|---|
| When does it search? | For every question | Only when the agent decides it helps |
| How many searches? | One | One or more with a limit |
| Are results checked? | No | Yes before they are used |
| What if nothing fits? | It answers anyway | It searches again or says it does not know |
| Cost per question | Low and fixed | Higher and varies with the question |

---

## 5. The Patterns in This Module

Agentic RAG is built from a set of smaller techniques. Each one gets its own lesson.

| Technique | What It Adds | Lesson |
|---|---|---|
| Retrieval decisions | Choosing whether and where to search | Retrieval Decision-Making |
| Decomposition | Splitting a big question into smaller searches | Query Decomposition |
| Rewriting | Better search words than the user typed | Query Rewriting |
| Many queries | Several phrasings searched together | Multi-Query Retrieval |
| Hybrid search | Keyword and vector search combined | Hybrid Search |
| Reranking | A second pass that orders results by real relevance | Reranking Retrieved Documents |
| Iteration | Searching again based on what was found | Iterative Retrieval |
| Correction | Fixing a search that returned poor results | Corrective Retrieval Strategies |
| Evaluation | Measuring whether retrieval works | Retrieval Quality Evaluation |
| Filtering | Keeping only the documents that really help | Document Selection and Filtering |
| Compression | Cutting retrieved text down to the parts that matter | Context Compression |
| Verification | Checking that a source is trustworthy and supports the claim | Source Verification |
| Citations | Pointing each claim to the exact document | Citation Generation |
| Tools and search together | Mixing retrieval with calculators and APIs and databases | Combining RAG with Agent Tools |

The module ends with **Building an Agentic RAG System** where these pieces come together.

---

## 6. Compare Both Pipelines in Python

This example runs three pilgrim questions through a fixed RAG pipeline and an agentic one. Search is simple word matching so the code runs anywhere. The model is a scripted stand in that answers from the best sentence of the top document.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

TODAY_YEAR = 2026
STOP = {"the", "a", "an", "is", "are", "at", "to", "of", "in", "and", "i", "my", "can", "what", "when", "time", "you", "do", "it", "for", "there"}

DOCS = {
    "temple-hours": {"title": "Temple visiting rules", "year": None,
                     "text": "The Mahabodhi Temple opens at 5 AM and closes at 9 PM. Mobile phones are not allowed inside the main shrine. Shoes are left at the gate counter."},
    "festival-2025": {"title": "Festival notice 2025", "year": 2025,
                      "text": "The prayer festival this year runs from 2 December to 11 December. Guest houses fill up early."},
    "festival-2026": {"title": "Festival notice 2026", "year": 2026,
                      "text": "The prayer festival in 2026 runs from 14 December to 23 December. Book rooms before November."},
    "rajgir-bus": {"title": "Bus timetable", "year": None,
                   "text": "Buses to Rajgir leave Bodh Gaya at 6 AM and 10 AM and 2 PM. The trip takes about 2 hours."},
}

QUESTIONS = [
    "Hello, are you there?",
    "When is the prayer festival this year?",
    "What time is the first bus to Rajgir?",
]


def words(text):
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP]


def retrieve(query, k=2, min_score=1):
    q = set(words(query))
    scored = [(len(q & set(words(d["title"] + " " + d["text"]))), doc_id) for doc_id, d in DOCS.items()]
    return [doc_id for score, doc_id in sorted(scored, reverse=True)[:k] if score >= min_score]


def best_sentence(question, doc_id):
    q = set(words(question))
    sentences = re.split(r"(?<=\.)\s+", DOCS[doc_id]["text"])
    return max(sentences, key=lambda s: len(q & set(words(s))))


def llm_answer(question, doc_ids):
    if not doc_ids:
        return "Yes, I am here. Ask me about the temple or buses or the festival."
    top = doc_ids[0]
    return f"{best_sentence(question, top)} [source: {DOCS[top]['title']}]"


def traditional_rag(question):
    hits = retrieve(question, min_score=0)
    return llm_answer(question, hits), [f"RETRIEVE  {hits}"]


def needs_retrieval(question):
    return bool(words(question)) and not re.match(r"^(hi|hello|thanks|thank you)\b", question.lower())


def grade(question, doc_ids):
    if not doc_ids:
        return "nothing relevant found"
    year = DOCS[doc_ids[0]]["year"]
    if year and year != TODAY_YEAR:
        return f"top document is from {year} but it is {TODAY_YEAR} now"
    return "ok"


def agentic_rag(question):
    trace = []
    if not needs_retrieval(question):
        trace.append("DECIDE    greeting so no retrieval")
        return llm_answer(question, []), trace
    query = question
    for _ in range(2):
        hits = retrieve(query)
        verdict = grade(question, hits)
        trace.append(f"RETRIEVE  {query!r} -> {hits}")
        trace.append(f"GRADE     {verdict}")
        if verdict == "ok":
            return llm_answer(question, hits), trace
        query = question.replace("this year", str(TODAY_YEAR))
        trace.append(f"REWRITE   replace this year with {TODAY_YEAR} and search again")
    return "I could not find a current answer in the documents.", trace


for question in QUESTIONS:
    print(f"Q: {question}")
    for name, pipeline in [("traditional", traditional_rag), ("agentic", agentic_rag)]:
        answer, trace = pipeline(question)
        print(f"  {name}")
        for line in trace:
            print(f"    {line}")
        print(f"    ANSWER    {answer}")
    print()
```

### 6.2 What You Will See

Save the file as `pilgrim_rag.py` and run `python pilgrim_rag.py`.

```text
Q: Hello, are you there?
  traditional
    RETRIEVE  ['temple-hours', 'rajgir-bus']
    ANSWER    The Mahabodhi Temple opens at 5 AM and closes at 9 PM. [source: Temple visiting rules]
  agentic
    DECIDE    greeting so no retrieval
    ANSWER    Yes, I am here. Ask me about the temple or buses or the festival.

Q: When is the prayer festival this year?
  traditional
    RETRIEVE  ['festival-2025', 'festival-2026']
    ANSWER    The prayer festival this year runs from 2 December to 11 December. [source: Festival notice 2025]
  agentic
    RETRIEVE  'When is the prayer festival this year?' -> ['festival-2025', 'festival-2026']
    GRADE     top document is from 2025 but it is 2026 now
    REWRITE   replace this year with 2026 and search again
    RETRIEVE  'When is the prayer festival 2026?' -> ['festival-2026', 'festival-2025']
    GRADE     ok
    ANSWER    The prayer festival in 2026 runs from 14 December to 23 December. [source: Festival notice 2026]

Q: What time is the first bus to Rajgir?
  traditional
    RETRIEVE  ['rajgir-bus', 'temple-hours']
    ANSWER    Buses to Rajgir leave Bodh Gaya at 6 AM and 10 AM and 2 PM. [source: Bus timetable]
  agentic
    RETRIEVE  'What time is the first bus to Rajgir?' -> ['rajgir-bus']
    GRADE     ok
    ANSWER    Buses to Rajgir leave Bodh Gaya at 6 AM and 10 AM and 2 PM. [source: Bus timetable]
```

### 6.3 How the Code Works

1. **DOCS.** Four notices. Two festival notices carry the year they were written.
2. **retrieve.** Scores documents by shared words. The fixed pipeline accepts a score of zero like a plain vector search that always returns its top matches.
3. **traditional_rag.** Always searches once and always answers from the top result.
4. **needs_retrieval.** The agent's first decision. Greetings and thanks skip the search.
5. **grade.** Refuses a top result written in an earlier year.
6. **agentic_rag.** Searches and grades and rewrites with a limit of two searches. It admits failure when both fail.

Look at the festival question. The fixed pipeline sent last year's dates. The agent graded that result and rewrote this year as 2026 and found the right notice.

### 6.4 Try These Changes Yourself

1. Delete the 2026 notice and see the agent admit it has no current answer.
2. Ask a question about guest house check in and add a notice that answers it.
3. Change the grade so it also fails when the top result shares fewer than two words with the question.

---

## 7. Common Mistakes

Teams moving to agentic RAG often make these mistakes.

### 7.1 Mistakes Teams Make

- Searching for every message including greetings and thanks.
- Using the top result without checking that it is relevant or current.
- Letting the agent search again and again with no limit.
- Answering anyway when no good result was found.
- Leaving out sources so users cannot check the answer.
- Adding agent steps where a fixed pipeline already works well.

> **Golden Rule**
> 
> Give the agent a search limit and an honest way out. An answer that says I could not find this is better than a confident wrong one.

---

## 8. Interview Questions

These questions check whether you understand what agentic RAG adds.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is agentic RAG? | RAG where an agent decides when and where and how to search and checks the results. |
| What does a traditional pipeline do? | Searches once for every question and always uses the top results. |
| What is retrieval grading? | Checking that retrieved text is relevant and current before using it. |
| Why rewrite a query? | The user's words may not match the documents well. |
| What should happen when nothing good is found? | Search again within a limit and then admit it could not find an answer. |
| What does agentic RAG cost? | More model calls and time per question than a fixed pipeline. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agentic RAG puts an agent in charge of the search.
- The agent decides whether and where and what to search.
- Results are graded before they reach the answer.
- Poor results lead to a rewritten query within a limit.
- Answers name their sources and admit when nothing was found.

### 9.2 What Comes Next

The next lesson **Traditional RAG vs Agentic RAG** compares the two designs in depth and shows when each one is the right choice.

