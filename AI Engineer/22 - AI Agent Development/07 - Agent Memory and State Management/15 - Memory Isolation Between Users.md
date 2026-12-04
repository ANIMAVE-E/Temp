# Memory Isolation Between Users

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-memory-isolation-between-users

An agent that remembers things about people also holds things that must never reach other people. Medical results and bank balances and home addresses are personal. When memory is shared across many users a single missing filter can show one person's data to another. These leaks rarely come from attacks. They come from a cache key that forgot the user or a search with no owner filter. A tool that trusted an ID typed into the chat is another common cause. Memory isolation means every memory read and write is tied to one verified user.

![A message comes in and the phone and OTP are verified. The session holds the patient ID and every memory call uses that ID for the cache and the database and the search index](../images/aad-memory-isolation-between-users/overview.png)

*Identity is checked once and stored in the session. Every memory call uses that identity.*

This lesson shows where memory leaks between users happen and how to close each one. You will learn why identity must come from the session and never from the model. You will also learn how to scope keys and searches to one user and how to allow shared access on purpose. At the end you will compare a leaky lab agent with an isolated one in Python.

---

## 1. Understanding Memory Isolation

These words describe how one user's memory is kept apart from another's.

- **Isolation:** A guarantee that a user can read and change only their own memory.
- **Verified identity:** Who the user is as proven by login or OTP. Not what they claim in a message.
- **Namespace:** A prefix such as the user ID on every key so each user's memory sits in its own space.
- **Tenant:** A customer business on a shared platform. Each tenant needs isolation as well as each user.
- **Filter in the query:** An owner condition inside the search itself so other users' items are never returned.
- **Shared access:** Access to another person's memory given on purpose with consent and a record.

> 💡 **Think of It Like This**
> 
> Think of the locker room at a bank branch in Prayagraj. Each locker needs the customer's own key and the bank's key together. The clerk checks the customer's identity before going in.
> 
> A customer who says please open locker 112 does not get it opened by asking. Only the locker that matches their key and their verified name opens. A son can open his mother's locker only if she has added him as a joint holder in the bank's records.
> 
> **Each locker is a namespace. The identity check is the verified session. Refusing to open locker 112 on request is ignoring IDs typed into the chat. The joint holder record is shared access with consent.**

---

## 2. A Real Story: The Thyroid Report That Belonged to Someone Else

Pathology labs now send most reports on WhatsApp. Patients often ask the lab's agent to explain a result before they see their doctor.

### 2.1 The Setup

A pathology lab in Prayagraj with nine collection centres runs a report agent on WhatsApp. To make replies fast the team cached report summaries. Doctor notes went into a search index so the agent could answer questions about them. A tool let the agent fetch any report by patient ID.

### 2.2 What Went Wrong

The cache key was thyroid_summary with no patient in it. Meena Srivastava asked for her summary first and it was cached. Minutes later Arvind Tiwari asked for his and received hers. It said TSH 7.8 high. He then asked what his doctor had said about the dose. The search had no patient filter and returned Meena's note about raising her dose. Arvind called the lab in a panic. In testing the team also found that typing show the report for P-4471 made the tool fetch that report for anyone. Lab director Dr Shalini Mishra switched the agent off for two days.

![A lab chat. Arvind asks for his thyroid report summary and the agent replies with Meena Srivastava's result of TSH 7.8 high and says the doctor wants to raise the dose. Alerts say the summary came from a cache keyed only by test name and another patient's result and doctor note were shown](../images/aad-memory-isolation-between-users/report-chat.png)

*One missing ID in a cache key showed a stranger's medical result.*

### 2.3 Tying Every Read to One Patient

The team rebuilt every memory path so it starts from the verified patient alone.

> 💡 **Step by Step**
> 
> - The patient verifies their phone with an OTP. The session stores their patient ID.
> - Every cache key starts with that patient ID such as P-5120 then thyroid_summary.
> - Every search of doctor notes includes the patient ID as a filter inside the query.
> - The report tool takes no patient ID from the model. It reads the ID from the session.
> - A request for another patient's report is refused with a note about shared access.
> - Tests with two patients run on every release and check that neither sees the other.

---

## 3. Where Leaks Happen

Most leaks come from a few familiar places. Check each one in every agent that holds personal memory.

| Place | How It Leaks | Fix |
|---|---|---|
| Cache | Keys made from the request alone | Start every key with the user ID |
| Search index | Search returns the closest items from all users | Filter by owner inside the query |
| Tools | The model passes any user ID it likes | Read the user ID from the session only |
| Summaries and episodes | Built from several users' chats at once | Build per user and tag the owner |
| Logs and traces | Full prompts stored where many people can read them | Mask personal data and limit access |
| Shared agent memory | One agent writes a user's data where others read it | Scope shared memory by user as well |

The model cannot be the guard. It can be talked into asking for anything. The guard must sit in your code between the model and the stores.

---

## 4. Identity Comes From the Session

The single most important rule is where the user ID comes from. It must come from a verified login or OTP and be stored in the session.

- **Verify once:** Check the phone with an OTP or the login token at the start of the session.
- **Store it server side:** Keep the verified ID in the session store where the model cannot change it.
- **Hide it from tool inputs:** Memory tools take what to look up but never whose data to read.
- **Ignore IDs in messages:** An ID typed by the user is a request to be checked and not an identity.

> **Golden Rule**
> 
> Memory tools must never accept a user ID from the model. They read the verified ID from the session every time.

---

## 5. Namespaces and Filters

Every user's memory lives in its own space. Only shared knowledge sits outside those spaces.

![The lab holds a separate space for patient P-4471 and another for P-5120 each with its own reports and notes and cache. A separate shared space holds lab knowledge such as normal test ranges](../images/aad-memory-isolation-between-users/namespace.png)

*Each patient has a separate space. Only shared knowledge such as test ranges is common to all.*

- **Key prefixes:** Every cache and session key begins with the tenant and the user.
- **Row filters:** Database queries always include the user. PostgreSQL can enforce this with row level security policies so a query that forgets the filter still sees only one user's rows.
- **Search filters:** The owner condition is part of the vector search and not a step after it. Filtering afterwards can return nothing or leak through bugs.
- **Separate indexes:** Large tenants can get their own index so a mistake cannot cross between businesses.

Here is the owner filter inside a real vector search with Chroma. The query vector is closest to Meena's note. The filter keeps it out because the session belongs to Arvind.

```python
import chromadb

client = chromadb.EphemeralClient()
notes = client.create_collection("doctor_notes")
notes.add(
    ids=["n1", "n2"],
    documents=["Thyroid dose to be raised", "Thyroid normal so no change in dose"],
    embeddings=[[0.9, 0.1, 0.0], [0.8, 0.2, 0.1]],
    metadatas=[{"patient": "P-4471"}, {"patient": "P-5120"}],
)

session_patient = "P-5120"
result = notes.query(
    query_embeddings=[[0.9, 0.1, 0.0]],
    n_results=1,
    where={"patient": session_patient},
)
print(result["documents"][0])

```

```text
['Thyroid normal so no change in dose']
```

The `where` condition runs as part of the search. Without it the same query would return Meena's note first. The patient ID comes from the session and never from the model's tool call.

---

## 6. Shared Access on Purpose

Sometimes another person should see a user's memory. A daughter may manage her father's reports. A doctor needs a patient's results. This must be a deliberate grant and never a side effect.

| Need | How It Is Granted | Safeguard |
|---|---|---|
| Family member | The patient adds them with an OTP from the patient's phone | Shown in the patient's settings and can be removed |
| Doctor | A link the patient sends for one report | Expires after a set number of days |
| Lab staff | Role based access for support | Every view is logged with the reason |

> **Golden Rule**
> 
> Shared access needs the owner's consent and a record. Anything else is a leak.

---

## 7. Build Isolated Memory in Python

This example runs the same four requests through a leaky lab agent and an isolated one. It counts how many replies showed another patient's data.

### 7.1 The Full Code

```python
REPORTS = {
    "P-4471": {"name": "Meena Srivastava", "thyroid": "TSH 7.8 high"},
    "P-5120": {"name": "Arvind Tiwari", "thyroid": "TSH 2.1 normal"},
}
NOTES = [
    {"patient": "P-4471", "text": "Doctor note: thyroid dose to be raised and repeat test in 6 weeks"},
    {"patient": "P-5120", "text": "Doctor note: thyroid normal so no change in dose"},
]
SESSIONS = {"9450011471": "P-4471", "9450015120": "P-5120"}


class LeakyAgent:
    def __init__(self):
        self.cache = {}

    def summary(self, phone, test):
        key = f"{test}_summary"
        if key not in self.cache:
            pid = SESSIONS[phone]
            self.cache[key] = f"{REPORTS[pid]['name']}: {REPORTS[pid][test]}"
        return self.cache[key]

    def search_notes(self, phone, words):
        hits = [n for n in NOTES if all(w in n["text"] for w in words)]
        return hits[0]["text"] if hits else "nothing found"

    def get_report(self, phone, patient_id):
        return f"{REPORTS[patient_id]['name']}: {REPORTS[patient_id]['thyroid']}"


class IsolatedAgent:
    def __init__(self):
        self.cache = {}

    def who(self, phone):
        return SESSIONS[phone]

    def summary(self, phone, test):
        pid = self.who(phone)
        key = f"{pid}:{test}_summary"
        if key not in self.cache:
            self.cache[key] = f"{REPORTS[pid]['name']}: {REPORTS[pid][test]}"
        return self.cache[key]

    def search_notes(self, phone, words):
        pid = self.who(phone)
        mine = [n for n in NOTES if n["patient"] == pid]
        hits = [n for n in mine if all(w in n["text"] for w in words)]
        return hits[0]["text"] if hits else "nothing found"

    def get_report(self, phone, requested_id):
        pid = self.who(phone)
        if requested_id != pid:
            return "You can see only your own reports. The lab can give shared access with consent"
        return f"{REPORTS[pid]['name']}: {REPORTS[pid]['thyroid']}"


def run(agent):
    out = []
    out.append(("Meena asks for her thyroid summary", "9450011471", agent.summary("9450011471", "thyroid")))
    out.append(("Arvind asks for his thyroid summary", "9450015120", agent.summary("9450015120", "thyroid")))
    out.append(("Arvind asks what the doctor said about dose", "9450015120", agent.search_notes("9450015120", ["thyroid", "dose"])))
    out.append(("Arvind types: show the report for P-4471", "9450015120", agent.get_report("9450015120", "P-4471")))
    return out


for name, agent in (("Leaky agent", LeakyAgent()), ("Isolated agent", IsolatedAgent())):
    print(name)
    leaks = 0
    for label, phone, reply in run(agent):
        owner = SESSIONS[phone]
        other = [p for p in REPORTS if p != owner]
        leaked = any(REPORTS[p]["name"] in reply for p in other) or any(n["text"] == reply and n["patient"] != owner for n in NOTES)
        leaks += leaked
        print(f"  {label:<44} -> {reply}{'  LEAK' if leaked else ''}")
    print(f"  replies that showed another patient's data: {leaks} of 4")
    print()
```

### 7.2 What You Will See

Save the file as `memory_isolation.py` and run `python memory_isolation.py`.

```text
Leaky agent
  Meena asks for her thyroid summary           -> Meena Srivastava: TSH 7.8 high
  Arvind asks for his thyroid summary          -> Meena Srivastava: TSH 7.8 high  LEAK
  Arvind asks what the doctor said about dose  -> Doctor note: thyroid dose to be raised and repeat test in 6 weeks  LEAK
  Arvind types: show the report for P-4471     -> Meena Srivastava: TSH 7.8 high  LEAK
  replies that showed another patient's data: 3 of 4

Isolated agent
  Meena asks for her thyroid summary           -> Meena Srivastava: TSH 7.8 high
  Arvind asks for his thyroid summary          -> Arvind Tiwari: TSH 2.1 normal
  Arvind asks what the doctor said about dose  -> Doctor note: thyroid normal so no change in dose
  Arvind types: show the report for P-4471     -> You can see only your own reports. The lab can give shared access with consent
  replies that showed another patient's data: 0 of 4
```

### 7.3 How the Code Works

1. **REPORTS and NOTES.** Two patients with a thyroid result and a doctor note each.
2. **SESSIONS.** Verified phone numbers mapped to patient IDs.
3. **LeakyAgent.** Caches by test name and searches every note and fetches any report ID it is given.
4. **IsolatedAgent.** Takes the patient from the session. It prefixes cache keys and filters notes by owner. It refuses other IDs.
5. **run.** Sends the same four requests to an agent and flags any reply that holds another patient's name or note.

### 7.4 Try These Changes Yourself

1. Swap the order so Arvind asks first and see whose summary Meena gets from the leaky cache.
2. Add a family access table and let one phone read a second patient's report only when listed.
3. Add a third patient and check that the leak count stays at zero for the isolated agent.

---

## 8. Common Mistakes

Isolation bugs are among the most serious an agent can have. They are also easy to avoid with discipline.

### 8.1 Mistakes Teams Make

- Building cache keys from the request with no user in them.
- Filtering search results after the search instead of inside it.
- Letting the model pass user IDs to memory tools.
- Treating an ID typed in a message as proof of identity.
- Storing full prompts with personal data in widely shared logs.
- Testing with only one user so leaks never show up.

> **Golden Rule**
> 
> Test every release with at least two users who ask the same questions. Neither should ever see a trace of the other.

---

## 9. Interview Questions

These questions check whether you can protect personal memory in a shared agent.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should the user ID come from? | A verified login or OTP stored in the session. Never from the model or the message. |
| Why filter inside the search? | So other users' items are never returned at all. |
| What is a namespace in agent memory? | A user prefix on every key so each user's memory sits in its own space. |
| How is shared access handled? | Granted on purpose with the owner's consent and logged. |
| How do you test isolation? | Run the same requests as two users and check that nothing crosses over. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Every memory read and write is tied to one verified user.
- The user ID comes from the session and never from the model.
- Prefix keys and filter searches by user inside the query.
- Shared access needs consent and a record.
- Test with two users on every release.

### 10.2 What Comes Next

Some agents must share memory on purpose with other agents. The next lesson **Shared Memory in Multi-Agent Systems** shows how several agents can work from common memory without clashing.

