# Query Rewriting

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-query-rewriting

People do not write search queries. They write messages. A student types mess fee for girls hstl with short forms and a typo. The notice that answers it says dining charges in the women's hostel. A search on the raw message shares almost no words with the right notice and finds nothing. **Query rewriting** turns the user's message into better search words before searching. It expands short forms and fixes spelling. Words like it and that are replaced with what they refer to. And the search uses the words your documents use.

![Query rewriting. A student message and the chat history both go into an LLM rewrite step. It produces search words in the language of the documents. The search then finds the right notice](../images/aad-query-rewriting/overview.png)

*The rewrite step reads the message and the chat so far. It searches with the words the documents actually use.*

This lesson covers the common ways to rewrite and how to use the conversation so far. You will also learn how to rewrite without changing what the user asked. A Python example then runs four student messages through search before and after rewriting.

---

## 1. Understanding Query Rewriting

These words describe the problem and the fixes.

- **Query rewriting:** Changing a user's message into search words that match the documents better.
- **Vocabulary mismatch:** The user and the documents use different words for the same thing. Mess fee and dining charges.
- **Short forms:** Abbreviations such as PG or hstl that documents spell out.
- **Coreference:** Words like it and that which point to something said earlier.
- **Conversation context:** The earlier messages that explain what a short follow up means.
- **Sample answer search:** Writing a short made up answer and searching with it because it looks like the real document. It is often called HyDE which stands for Hypothetical Document Embeddings. It works best with embedding search because the fake answer sits close to real answers in meaning.
- **Rewrite log:** A record of each original message and its rewrite for later checks.

> 💡 **Think of It Like This**
> 
> Think of the receptionist at a hospital in Itanagar. A patient says his stomach has been paining since yesterday after eating at a roadside stall. She writes abdominal pain since yesterday after outside food on the slip.
> 
> The doctor's records and the department lists use those words. She does not add a diagnosis of her own. She only puts the patient's words into the language the hospital uses.
> 
> **The patient's words are the message. The slip is the rewritten query. Adding no diagnosis is the rule that a rewrite must never add facts.**

---

## 2. A Real Story: The Deadline Nobody Found

Admission season at a university near Itanagar brings hundreds of questions a day from students across Arunachal Pradesh and the rest of the North East.

### 2.1 The Setup

The university's helpdesk added an AI assistant over its notices. These covered admissions and hostels and fees and rules. Helpdesk head Nabam Yania hoped it would answer students at night when the office was closed. Developer Toko Anu searched the notices directly with each student message.

### 2.2 What Went Wrong

Students wrote the way they text. Short forms like hstl and PG and typos like admisn were everywhere. The notices said dining charges and postgraduate admission. Many searches found nothing and the assistant said it could not help.

Follow up messages failed completely. One student asked about the postgraduate admission form and then wrote wats the last date 4 it. The search had no idea what it meant. So the assistant replied that it could not find the date. Waiting for a notice the student missed the deadline of 30 June by four days.

![Two rows. The raw message with short forms and a typo found nothing. The rewritten query dining charges for women's hostel found the hostel dining notice](../images/aad-query-rewriting/before-after.png)

*Same notices and same search. Only the words changed.*

### 2.3 Adding a Rewrite Step

Toko added a step that rewrites each message before it is searched.

> 💡 **Step by Step**
> 
> - A glossary of campus words maps what students say to what notices say. Mess becomes dining and PG becomes postgraduate.
> - Common misspellings and texting short forms are fixed.
> - When a message says it or that the step replaces it with the topic of the last answer.
> - The rewrite keeps the student's question and adds no facts of its own.
> - Every rewrite is logged next to the original so the team can review the strange ones each week.

---

## 3. Ways to Rewrite

Rewriting is not one trick. It is a small set of techniques that are often used together.

![Five ways to rewrite. Expand short forms. Fix spelling. Resolve it and that from chat. Use the words documents use. Search with a sample answer](../images/aad-query-rewriting/techniques.png)

*Most rewrites combine the first four. Searching with a sample answer is a separate trick for vague questions.*

- **Expand short forms:** PG becomes postgraduate and hstl becomes hostel.
- **Fix spelling:** admisn becomes admission.
- **Resolve references:** it becomes postgraduate admission when that was the last topic.
- **Use document words:** Mess fee becomes dining charges because that is what the notice says.
- **Search with a sample answer:** For a vague question the model writes a short possible answer. The search uses it because it reads like a real notice. The sample answer is never shown to the user.

---

## 4. Using the Conversation

Follow up messages are short because the user expects you to remember what came before. The rewrite step must read the chat.

- **Keep the last topic:** After an answer about postgraduate admission the topic is saved.
- **Fill in references:** it and that and the same one are replaced with the saved topic.
- **Carry filters forward:** If the student said this year or women's hostel earlier that filter stays.
- **Reset on a new topic:** When the student moves to a new subject the old topic is dropped so it cannot leak into the new search.

### 4.1 A Real Rewrite Prompt

In production the rewrite is one small LLM call made before every search. It gets the chat so far and the last message and returns one standalone query. Here is that call with the OpenAI Responses API. It needs an API key so run it only when you have one.

```python
from openai import OpenAI

client = OpenAI()

REWRITE_RULES = """Rewrite the student's last message as one standalone search query.
Use the words the university notices use: hostel, dining charges, postgraduate, admission.
Expand short forms and fix spelling.
Replace it, that and the same one with what they refer to in the chat.
Do not add any date, amount or fact that is not in the chat.
If the message is already clear, return it unchanged.
Return only the query."""


def rewrite(history, message):
    chat = "\n".join(f"{role}: {text}" for role, text in history)
    response = client.responses.create(
        model="gpt-5-mini",
        instructions=REWRITE_RULES,
        input=f"Chat so far:\n{chat}\n\nLast message: {message}",
    )
    return response.output_text.strip()


history = [("student", "PG admisn form open?"),
           ("assistant", "Yes. Postgraduate admission forms are online only.")]
print(rewrite(history, "wats the last date 4 it"))
```

With a working key it prints a query such as what is the last date for postgraduate admission. The exact words can vary from run to run. Three details matter. The rules list the document words so the model aims for them. The rules forbid new dates and amounts. And a small fast model is enough because the task is short. LangChain offers the same pattern as a history aware retriever and LangGraph builds often add it as the first node of the graph.

---

## 5. Rewrite Safely

A rewrite that changes the question is worse than no rewrite. A few rules keep it honest.

| Original | Good Rewrite | Bad Rewrite |
|---|---|---|
| mess fee for girls hstl | dining charges for women's hostel | dining charges Rs 3,200 women's hostel |
| PG admisn form open | postgraduate admission form open | postgraduate admission open till 30 June |
| is ragging punishable here | is ragging punishable here | ragging rules for first year boys |

- **Add no facts:** The bad rewrites above add an amount or a date the user never said. Search then looks for something that may not exist.
- **Keep good queries as they are:** A clear message should pass through unchanged.
- **Search both when unsure:** Run the original and the rewrite and keep the better graded result.
- **Log and measure:** Keep a test set of real messages and check how often the right notice is found before and after.

> **Golden Rule**
> 
> Rewrite the words and never the meaning. A rewrite that adds a fact the user did not say can find a confident wrong answer.

---

## 6. Rewrite Student Messages in Python

This example runs four student messages from one chat through search twice. Once with the raw message and once after rewriting. The rewrite step is a scripted stand in for an LLM. It uses a glossary and the last topic of the chat.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "is", "for", "what", "when", "do", "we", "it", "s", "are", "of", "on", "in", "and", "open"}

DOCS = {
    "hostel-dining": "Dining charges in the women's hostel are Rs 3,200 a month paid each semester.",
    "pg-admission": "Applications for postgraduate admission close on 30 June. Forms are online only.",
    "pg-syllabus": "The postgraduate entrance syllabus is on the admissions page under Notices.",
    "ragging": "Ragging is a punishable offence and leads to expulsion from the university.",
}

GLOSSARY = {"hstl": "hostel", "girls": "women's", "mess": "dining", "fee": "charges",
            "pg": "postgraduate", "admisn": "admission", "wats": "what is", "4": "for"}

CHAT = [
    ("mess fee for girls hstl?", "hostel-dining"),
    ("PG admisn form open?", "pg-admission"),
    ("wats the last date 4 it", "pg-admission"),
    ("is ragging punishable here", "ragging"),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9']+", text.lower().replace("'s", "")) if w not in STOP}


def retrieve(query, min_score=2):
    scores = {d: len(words(query) & words(t)) for d, t in DOCS.items()}
    best = max(scores, key=scores.get)
    return best if scores[best] >= min_score else None


def llm_rewrite(query, last_topic):
    notes, out = [], []
    for token in re.findall(r"[A-Za-z0-9']+", query):
        new = GLOSSARY.get(token.lower(), token)
        if new != token:
            notes.append(f"{token} -> {new}")
        out.append(new)
    text = " ".join(out)
    if re.search(r"\bit\b", text) and last_topic:
        text = re.sub(r"\bit\b", last_topic, text)
        notes.append(f"it -> {last_topic}")
    return text, notes


last_topic, raw_hits, new_hits = None, 0, 0
for query, want in CHAT:
    raw = retrieve(query)
    rewritten, notes = llm_rewrite(query, last_topic)
    new = retrieve(rewritten)
    raw_hits += raw == want
    new_hits += new == want
    if new == "pg-admission":
        last_topic = "postgraduate admission"
    elif new:
        last_topic = None
    print(f"student   {query}")
    print(f"  raw search        {raw or 'nothing found'}")
    print(f"  rewritten         {rewritten}")
    print(f"  changes           {'; '.join(notes) or 'none'}")
    print(f"  rewritten search  {new or 'nothing found'}")
    print()
print(f"right document found  raw {raw_hits} of {len(CHAT)}   rewritten {new_hits} of {len(CHAT)}")
```

### 6.2 What You Will See

Save the file as `campus_rewrite.py` and run `python campus_rewrite.py`.

```text
student   mess fee for girls hstl?
  raw search        nothing found
  rewritten         dining charges for women's hostel
  changes           mess -> dining; fee -> charges; girls -> women's; hstl -> hostel
  rewritten search  hostel-dining

student   PG admisn form open?
  raw search        nothing found
  rewritten         postgraduate admission form open
  changes           PG -> postgraduate; admisn -> admission
  rewritten search  pg-admission

student   wats the last date 4 it
  raw search        nothing found
  rewritten         what is the last date for postgraduate admission
  changes           wats -> what is; 4 -> for; it -> postgraduate admission
  rewritten search  pg-admission

student   is ragging punishable here
  raw search        ragging
  rewritten         is ragging punishable here
  changes           none
  rewritten search  ragging

right document found  raw 1 of 4   rewritten 4 of 4
```

### 6.3 How the Code Works

1. **retrieve.** Needs at least two shared words before it returns a notice. Weak matches count as nothing found.
2. **GLOSSARY.** Maps student words and short forms to the words the notices use.
3. **llm_rewrite.** Replaces glossary words and then replaces it with the last topic. It returns the notes of what changed.
4. **last_topic.** Saved after an answer about postgraduate admission and cleared after an answer on another subject.
5. **The summary line.** Counts how often each search found the right notice.

Look at the third message. Raw search found nothing. The rewrite turned it into what is the last date for postgraduate admission and found the right notice. The last message was already clear and passed through unchanged.

### 6.4 Try These Changes Yourself

1. Add a fifth message that says what about boys hstl and handle it with the glossary.
2. Remove the line that clears `last_topic` and send a follow up after the ragging question.
3. Search both the raw and the rewritten text and keep whichever finds a notice.

---

## 7. Common Mistakes

Rewriting is easy to add and easy to get wrong.

### 7.1 Mistakes Teams Make

- Searching raw chat messages full of short forms and typos.
- Ignoring the conversation so follow ups lose their meaning.
- Letting the rewrite add amounts or dates the user never said.
- Keeping an old topic after the user has moved on.
- Rewriting clear queries and making them worse.
- Never checking whether rewriting actually finds more right documents.

> **Golden Rule**
> 
> Measure retrieval on real messages before and after adding rewriting. Keep the rewrite only where the numbers show it helps.

---

## 8. Interview Questions

These questions check whether you can rewrite queries well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why rewrite a query? | User words often differ from document words so search misses. |
| How do you handle a follow up with it? | Replace it with the topic from the conversation before searching. |
| What should a rewrite never do? | Add facts such as dates or amounts the user did not give. |
| What is searching with a sample answer? | Searching with a short made up answer because it resembles the real document. |
| When should a query pass through unchanged? | When it is already clear and uses the document words. |
| How do you know rewriting helps? | Compare the right document rate on a test set before and after. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Rewrite messages into the words your documents use.
- Expand short forms and fix spelling before searching.
- Use the chat to resolve it and that and reset on a new topic.
- Never add facts that were not in the message.
- Log rewrites and measure their effect on a sample of real messages.

### 9.2 What Comes Next

One rewrite may still miss. The next lesson **Multi-Query Retrieval** shows how to search several phrasings at once and merge the results.

