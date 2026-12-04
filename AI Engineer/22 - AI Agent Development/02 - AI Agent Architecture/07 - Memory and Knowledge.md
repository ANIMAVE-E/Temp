# Memory and Knowledge

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-memory-and-knowledge

An agent often needs information that is not in the current message. Some of it is about the person it is talking to. What did they ask last month? What have they already used? The rest is general information. What are the company rules? What is the schedule? These two kinds of information are called memory and knowledge. They live in different places and they are handled in different ways.

![A question goes to a memory store about this user and a knowledge base of shared documents and the brain combines both to give an answer with sources and writes useful new facts back to memory](../images/aad-memory-and-knowledge/overview.png)

*Memory is about this user. Knowledge is shared by everyone. The brain combines both and writes back what is worth remembering.*

In this lesson you will learn the difference between the two and how each fits into the agent architecture. **Agent Memory and State Management** goes much deeper into memory design and **Agentic RAG** into knowledge retrieval.

---

## 1. Understanding Memory and Knowledge

Both memory and knowledge help an agent answer better. The difference lies in whose information it is and who keeps it up to date.

### 1.1 What Is Memory?

Memory is what the agent has learned from its own interactions. Preferences and past requests and what has already happened with this person all count as memory. It is personal to one user and it changes often.

### 1.2 What Is Knowledge?

Knowledge is reference information that is the same for every user. Policies and product details and schedules and help articles are knowledge. It is written and checked by people and changes only when the business changes.

### 1.3 How They Differ

| Point | Memory | Knowledge |
|---|---|---|
| About whom | One user | Everyone |
| Who writes it | The agent through code | People in the business |
| How often it changes | Often. Almost any conversation can add to it | When rules or products change |
| How it is found | Looked up by user ID | Searched by meaning or keywords |
| Example | Aman already used his reschedule | One reschedule is allowed per term |

> 💡 **Think of It Like This**
> 
> Think of a good family doctor in Kota who has treated your family for years. When you walk in they already remember your allergy to penicillin and the knee injury from last year. That comes from their own experience with you.
> 
> When they decide on a treatment they also rely on medical guidelines and textbooks. Those are the same for every patient and every doctor.
> 
> **What the doctor remembers about you is memory. The medical guidelines are knowledge. A good decision needs both.**

---

## 2. A Real Story: The Test Reschedule

Coaching institutes handle hundreds of small requests from students every week. This one needs both memory and knowledge to answer correctly.

### 2.1 The Question

Aman studies at a coaching institute in Kota in the JEE batch B2. His sister's wedding falls on the day of his physics test on 22 March. He asks the student help agent whether he can reschedule the test. What Aman does not mention is that he already rescheduled a chemistry test in February.

### 2.2 How the Agent Answered

![Student help agent searching the rulebook and reading Aman's memory and then refusing a second reschedule while offering the online make up test with rulebook sources](../images/aad-memory-and-knowledge/student-run.png)

*The agent used the rulebook for the rule and its memory of Aman for the fact. Together they gave the right answer.*

> 💡 **Step by Step**
> 
> - The agent searches the institute's knowledge base for rules about rescheduling. It finds rule 4.2 and rule 4.5 and the March schedule.
> - Rule 4.2 says a student may reschedule one test per term.
> - The agent reads its memory of Aman and sees that his one reschedule was used in February.
> - So a second reschedule is not allowed. Rule 4.5 offers an online make up test within 7 days instead.
> - The agent explains this to Aman and names both rules as sources.
> - It writes a short note to Aman's memory so the next conversation knows what was offered.

### 2.3 Why Both Were Needed

Knowledge alone would have said yes because the rule allows one reschedule. Memory alone would have shown the earlier reschedule but not what the rule says. Only together do they give the correct answer.

---

## 3. Knowledge in the Architecture

Knowledge usually lives in a knowledge base that the agent searches through a tool.

### 3.1 The Knowledge Base

A knowledge base is a collection of trusted documents. Rulebooks and help articles and product sheets are split into small passages so each can be found and quoted on its own. People in the business own these documents and update them.

### 3.2 Retrieval

![A question is used to search the knowledge base which returns the top matching passages that are added to the context so the answer can cite them](../images/aad-memory-and-knowledge/retrieval.png)

*Retrieval finds the right passages and adds them to the context. This pattern is called retrieval augmented generation or RAG.*

When a question arrives the agent searches the knowledge base and adds the best matching passages to the context. The model then answers from those passages instead of from its own training. This pattern is called **retrieval augmented generation** or RAG. Good search matters a lot here. Simple keyword search makes mistakes. Real systems often search by meaning using embeddings.

### 3.3 Cite Your Sources

Every answer based on knowledge should name the passage it came from. Aman's answer named rules 4.2 and 4.5. Sources let people check the answer and they make it much harder for the model to invent a rule.

---

## 4. Memory in the Architecture

Memory is usually stored per user in a database and read through a tool or by the context builder.

### 4.1 The Memory Store

Each user gets their own memory record. Aman's record holds his batch and how many reschedules he has used and a short history of requests. It is looked up by his student ID. Nothing is searched across users.

### 4.2 What to Remember

![New information is stored only if it is useful in a later chat and goes to this user's memory if it is about them alone or to the team to update knowledge if it is a shared fact](../images/aad-memory-and-knowledge/what-to-remember.png)

*Not everything should be remembered. Personal facts go to memory. Shared facts go to the team to update knowledge.*

Not every detail is worth saving. Ask whether it will be useful in a later conversation. Then ask whether it is about this user alone. Personal facts such as a used reschedule go to memory. A shared fact such as a new rule should go to the people who own the knowledge base instead.

### 4.3 Fresh and Private

Memory can go stale. A preference from two years ago may no longer be true so older memories should expire or be checked. Memory also holds personal data. Keep each user's memory separate and store only what helps the task.

> **Golden Rule**
> 
> Never write shared rules into one user's memory and never answer a rule question from memory alone. Rules come from knowledge. Facts about the person come from memory.

---

## 5. Build Memory and Knowledge in Python

Here is the student help agent with a tiny knowledge base and a memory store. Search is a simple keyword match so you can see how retrieval works. The answer combines a rule from knowledge with a fact from memory and the agent writes a note back to memory.

### 5.1 The Full Code

```python
KNOWLEDGE = [
    {"id": "rulebook 4.2", "text": "A student may reschedule one test per term. The request must reach the office at least 3 days before the test."},
    {"id": "rulebook 4.5", "text": "A student who cannot reschedule may take the online make up test within 7 days of the original test date."},
    {"id": "fees 2.1", "text": "Fees can be paid in three instalments before the start of each term."},
    {"id": "schedule march", "text": "The physics test for batch JEE-B2 is on 22 March at 9 AM."},
]

MEMORY = {
    "STU-3381": {
        "name": "Aman",
        "batch": "JEE-B2",
        "reschedules_this_term": 1,
        "last_reschedule": "Chemistry test on 8 February",
        "history": [],
    }
}

STOP = {"can", "i", "my", "the", "of", "a", "because", "please"}


def search_knowledge(question, top_k=3):
    words = {w.strip("?.").lower() for w in question.split()} - STOP
    scored = []
    for doc in KNOWLEDGE:
        text = doc["text"].lower()
        score = sum(1 for w in words if w in text)
        if score:
            scored.append((score, doc))
    scored.sort(key=lambda pair: -pair[0])
    return [doc for score, doc in scored[:top_k]]


def answer(student_id, question):
    docs = search_knowledge(question)
    memory = MEMORY[student_id]
    print("Knowledge found:", [d["id"] for d in docs])
    print("Memory used:", {k: memory[k] for k in ("batch", "reschedules_this_term", "last_reschedule")})
    found = {d["id"] for d in docs}
    if "rulebook 4.2" not in found:
        return "I could not find the reschedule rule in the rulebook. Please check with the office."
    if memory["reschedules_this_term"] >= 1:
        reply = (
            f"Your one reschedule for this term was used for the {memory['last_reschedule']} (rulebook 4.2). "
            "You can take the online make up test within 7 days of 22 March instead (rulebook 4.5)."
        )
        outcome = "Offered make up test"
    else:
        reply = "You can reschedule this test once this term. Please send the request at least 3 days before 22 March (rulebook 4.2)."
        outcome = "Allowed reschedule"
    memory["history"].append(f"Asked to reschedule physics test of 22 March. {outcome}")
    return reply


if __name__ == "__main__":
    question = "Can I reschedule my physics test because of my sister's wedding?"
    print("Student:", question)
    print("Agent:", answer("STU-3381", question))
    print("Memory history now:", MEMORY["STU-3381"]["history"])
```

### 5.2 What You Will See

Save the file as `student_help.py` and run `python student_help.py`.

```text
Student: Can I reschedule my physics test because of my sister's wedding?
Knowledge found: ['rulebook 4.2', 'rulebook 4.5', 'schedule march']
Memory used: {'batch': 'JEE-B2', 'reschedules_this_term': 1, 'last_reschedule': 'Chemistry test on 8 February'}
Agent: Your one reschedule for this term was used for the Chemistry test on 8 February (rulebook 4.2). You can take the online make up test within 7 days of 22 March instead (rulebook 4.5).
Memory history now: ['Asked to reschedule physics test of 22 March. Offered make up test']
```

### 5.3 How the Code Works

1. **KNOWLEDGE.** Four short passages from the rulebook and the fee policy and the schedule. Each has an ID so it can be cited.
2. **MEMORY.** One record per student ID with personal facts and a history list.
3. **search_knowledge.** Counts how many question words appear in each passage and returns the best three.
4. **answer.** First checks that the reschedule rule was actually found. If it was not the agent says so instead of guessing. Otherwise it combines the rule from knowledge with the reschedule count from memory to decide the reply and names the rules it used.
5. **Writing memory.** After answering it adds a short note to the student's history.

### 5.4 Try These Changes Yourself

1. Set `reschedules_this_term` to 0. The agent should now allow the reschedule.
2. Search for *How can I pay fees in instalments?* Notice that rulebook 4.5 also appears because the word in sits inside within. This is why real systems use better search.
3. Add a new rule to the knowledge base and check whether the search finds it for a related question.
4. Remove rulebook 4.2 from `KNOWLEDGE`. The agent should now say it could not find the rule instead of answering from memory alone.

---

## 6. Common Mistakes

Memory and knowledge bugs often lead to answers that sound right and are wrong. Watch for these.

### 6.1 Mistakes Teams Make

- Letting the model answer policy questions from its own training instead of the knowledge base.
- Giving answers based on knowledge without citing the source passage.
- Storing everything in memory including details that will never matter again.
- Mixing different users' memories in one store.
- Never expiring old memories so outdated preferences keep coming back.

> **Golden Rule**
> 
> Every policy answer must come from the knowledge base with its source named. If the source cannot be found the agent should say so instead of guessing.

---

## 7. Interview Questions

Interviewers like to ask how memory and knowledge differ because many candidates mix them up.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between memory and knowledge? | Memory is personal and learned from interactions. Knowledge is shared reference information owned by people. |
| What is RAG? | Retrieval augmented generation. Search a knowledge base and add the best passages to the context before answering. |
| Why cite sources? | So people can check the answer and the model is less likely to invent rules. |
| What should an agent store in memory? | Personal facts that will be useful in later conversations and nothing more. |
| Where should a new company rule go? | Into the knowledge base through the people who own it. Not into a single student's personal record. |

---

## 8. Quick Revision

Here are the main points about memory and knowledge.

### 8.1 Points to Remember

- Memory is about one user and is written by the agent through code.
- Knowledge is shared reference information owned by people.
- Knowledge is searched and added to the context. This is RAG.
- Answers from knowledge should always cite their source.
- Store in memory only personal facts that will matter later.
- Keep memories separate per user and let old ones expire.

### 8.2 What Comes Next

You have now seen every part of the architecture. In the next lesson **Agent Control Flow** you will learn the different ways the controller can move between these parts.

