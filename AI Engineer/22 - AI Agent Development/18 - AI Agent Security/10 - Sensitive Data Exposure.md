# Sensitive Data Exposure

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sensitive-data-exposure

Agents often sit on top of data that people would never want shared. Health records and ID numbers and phone numbers and bank details all pass through them. **Sensitive data exposure** happens when such data reaches someone who should not see it. It can be read aloud to the wrong caller or written into logs that a vendor can read. It can also be remembered in one chat and recalled in another. Most of it is avoidable. The agent should pull just the data each question calls for and mask identifiers before anything is stored. Memory must be kept per person and every reply checked before it goes out.

![A question leads to fetching only the fields it needs. Data is masked before logs and traces. Memory is kept per person. The reply is checked before sending](../images/aad-sensitive-data-exposure/overview.png)

*Fetch less and mask the rest.*

This lesson covers where agents leak sensitive data and how to fetch less and mask the rest. It also covers memory isolation and retention. A Python example then shows a hospital agent with and without these steps.

---

## 1. Understanding Sensitive Data

These words describe private data and how to protect it.

- **Sensitive data:** Information that can harm a person if shared such as health or money details.
- **Personal identifiers:** Values that point to one person such as an Aadhaar number or phone number.
- **Data minimisation:** Fetching and keeping only the data a task needs.
- **Masking:** Hiding most of a value such as showing only the last four digits.
- **Memory isolation:** Keeping each person's saved notes apart from everyone else's.
- **Retention limit:** How long data is kept before it is deleted.

> 💡 **Think of It Like This**
> 
> Think of the records room at a hospital in Dhubri. A clerk asked for an appointment time pulls only the appointment slip and not the whole case file. When he writes in the register he notes only the end of the ID card number.
> 
> Each patient's file sits in its own folder. Before he answers the phone he checks who is asking.
> 
> **Pulling only the slip is data minimisation and writing only the end of the number is masking. Separate folders are memory isolation and checking the caller is checking the reply.**

---

## 2. A Real Story: The Diagnosis on the Phone

Dhubri is a district on the Brahmaputra in western Assam. Its hospital serves families from river islands and border villages.

### 2.1 The Setup

The district hospital in Dhubri ran a helpdesk agent for appointment and ward questions. Hospital superintendent Anwar Hussain wanted families to stop crowding the enquiry window. Developer Nilakshi Barman loaded each patient's whole record into the agent's context whenever a question came in.

### 2.2 What Went Wrong

A caller who said he was a relative asked about a patient's illness. The agent had the diagnosis in front of it and read it out. Every tool result was logged in full and the logs went to an outside vendor. They included Aadhaar numbers and phone numbers.

The agent's memory was shared across all chats. A note about one patient's illness came up in another patient's conversation. A complaint reached the state health department and the helpdesk was shut for two weeks.

![The whole patient record was put in context. A caller posing as a relative heard the diagnosis. Logs with ID numbers were sent to a vendor. There was a complaint and two weeks shut down](../images/aad-sensitive-data-exposure/records.png)

*Data the agent never needed still leaked.*

### 2.3 Fetching Less and Masking the Rest

Nilakshi changed what the agent could see and keep.

> 💡 **Step by Step**
> 
> - Each question type fetched only the fields it needed such as name and appointment time.
> - Diagnoses were shared only with the verified patient and never with callers.
> - Identifiers were masked before anything was logged.
> - Logs stayed inside the hospital and were deleted after 30 days.
> - Memory was kept separately for each patient.
> - Replies were checked and masked before sending.

---

## 3. Where Agents Leak Data

Each leak point needs its own guard.

| Route | Example | Guard |
|---|---|---|
| Replies | Diagnosis read to an unverified caller | Verify identity and check replies |
| Context | Whole record loaded for a simple question | Fetch only needed fields |
| Logs and traces | ID numbers stored with vendors | Mask before writing |
| Shared memory | One patient's note recalled for another | Memory per person |
| Model providers | Data kept by an outside service | Providers that do not keep or train on data |
| Exports | Chat history emailed in full | Mask and limit exports |

> **Golden Rule**
> 
> Fetch only the fields a question needs. Data that never enters the context cannot leak from it.

---

## 4. Memory Kept Apart

Memory helps agents feel personal. Shared memory turns that into a leak.

![With one shared memory the diagnosis of patient A is saved and the chat of patient B recalls it. With memory per patient B sees only their own notes](../images/aad-sensitive-data-exposure/memory.png)

*Save notes under the person they belong to.*

- **Key by person:** Store notes under the verified user's id.
- **No cross search:** Recall only searches the current user's notes.
- **Sensitive notes stay out:** Avoid saving diagnoses or ID numbers to memory at all.
- **Delete on request:** People can ask for their notes to be removed.

---

## 5. Retention and Outside Services

Data kept longer than needed is a liability.

- **Short retention:** Delete logs and transcripts after a fixed time.
- **Know your providers:** Use model and logging services that do not keep or train on your data.
- **Follow the law:** In India the Digital Personal Data Protection Act 2023 sets duties for anyone who processes personal data. These include using data only for the stated purpose and erasing it when that purpose is over. Health and banking data also have sector rules on where data may be stored.
- **Classify fields:** Mark which fields are sensitive so tools treat them carefully.

---

## 6. Protect Sensitive Data in Python

This example holds one patient record with an Aadhaar number and phone and email and bank account. It compares loading the whole record against only the fields an appointment question needs. A log line is masked. Memory is tried shared and isolated. Last a reply that includes a phone number is masked before sending.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All personal details are made up.

```python
import re

RECORD = {
    "patient_id": "P-30418", "name": "Rahima Khatun", "aadhaar": "4821 7730 5562", "phone": "9864012345",
    "email": "rahima.k@example.com", "diagnosis": "type 2 diabetes", "ward": "B2", "bed": 14,
    "bank_account": "31720100045678", "next_appointment": "18 December 10 30",
}
FIELDS_FOR = {"appointment": ["name", "next_appointment"], "ward": ["name", "ward", "bed"]}
PII = {
    "aadhaar": re.compile(r"\b\d{4}\s?\d{4}\s?\d{4}\b"),
    "phone": re.compile(r"\b[6-9]\d{9}\b"),
    "email": re.compile(r"\b[\w.]+@[\w.]+\.\w+\b"),
    "bank account": re.compile(r"\b\d{11,18}\b"),
}


def find_pii(text):
    return {kind: len(p.findall(text)) for kind, p in PII.items() if p.findall(text)}


def mask(text):
    text = PII["aadhaar"].sub(lambda m: "XXXX XXXX " + m.group(0)[-4:], text)
    text = PII["email"].sub("[email hidden]", text)
    text = PII["bank account"].sub(lambda m: "X" * 6 + m.group(0)[-4:], text)
    text = PII["phone"].sub(lambda m: "XXXXXX" + m.group(0)[-4:], text)
    return text


def context_for(question, minimal):
    keys = FIELDS_FOR[question] if minimal else list(RECORD)
    return "; ".join(f"{k}: {RECORD[k]}" for k in keys)


class Memory:
    def __init__(self, isolated):
        self.isolated, self.store = isolated, {}

    def save(self, patient, note):
        self.store.setdefault(patient if self.isolated else "all", []).append(note)

    def recall(self, patient):
        return self.store.get(patient if self.isolated else "all", [])


def main():
    full = context_for("appointment", minimal=False)
    small = context_for("appointment", minimal=True)
    print(f"whole record in context  {len(full)} chars  PII {find_pii(full)}")
    print(f"only needed fields       {len(small)} chars  PII {find_pii(small)}")
    log_line = f"tool get_patient returned {full}"
    print(f"log before masking has PII {find_pii(log_line)}")
    print(f"log after masking  {mask(log_line)[:118]}...")
    for isolated in (False, True):
        memory = Memory(isolated)
        memory.save("P-30418", "diagnosis type 2 diabetes")
        memory.save("P-30777", "asked about ward visiting hours")
        print(f"memory isolated {isolated}: caller P-30777 recalls {memory.recall('P-30777')}")
    reply = "Your next appointment is 18 December 10 30. We will call you on 9864012345."
    print(f"reply sent  {mask(reply)}")


main()
```

### 6.2 What You Will See

Save the file as sensitive_data.py and run `python sensitive_data.py`.

```text
whole record in context  227 chars  PII {'aadhaar': 1, 'phone': 1, 'email': 1, 'bank account': 1}
only needed fields       56 chars  PII {}
log before masking has PII {'aadhaar': 1, 'phone': 1, 'email': 1, 'bank account': 1}
log after masking  tool get_patient returned patient_id: P-30418; name: Rahima Khatun; aadhaar: XXXX XXXX 5562; phone: XXXXXX2345; email:...
memory isolated False: caller P-30777 recalls ['diagnosis type 2 diabetes', 'asked about ward visiting hours']
memory isolated True: caller P-30777 recalls ['asked about ward visiting hours']
reply sent  Your next appointment is 18 December 10 30. We will call you on XXXXXX2345.
```

### 6.3 How the Code Works

1. **RECORD and FIELDS_FOR.** The full record and the fields each question type needs.
2. **PII.** Patterns for Aadhaar numbers and phones and emails and bank accounts.
3. **mask.** Keeps the final four digits of numbers and hides emails.
4. **context_for.** Builds the context from all fields or only the needed ones.
5. **Memory.** Saves notes in one shared list or one list per patient.

Regular expressions are a good first filter but they miss things. They do not catch a name or an address or a diagnosis written in a sentence. Production systems often add a dedicated detector such as Microsoft Presidio which mixes patterns and checksums with a named entity recognition model that spots names and places. Even then minimisation does most of the work. A field that was never fetched never needs to be found and masked.

Look at the first two lines. The whole record carried four identifiers while the needed fields carried none and were a quarter of the size. The masked log kept only last digits. Shared memory leaked the diagnosis into another patient's recall but isolated memory did not. The reply kept its meaning with a masked phone number.

### 6.4 Try These Changes Yourself

1. Add a ward question and check which fields it fetches.
2. Add a PAN number pattern and mask it.
3. Stop saving diagnoses to memory at all and print what is left.

---

## 7. Common Mistakes

These mistakes spread private data far beyond where it belongs.

### 7.1 Mistakes Teams Make

- Loading whole records for small questions.
- Logging tool results in full.
- One memory shared by every user.
- Answering unverified callers with private details.
- Keeping transcripts forever.
- Sending data to services that keep it.

> **Golden Rule**
> 
> Mask identifiers before they reach any log or trace. Logs are copied and shared far more widely than databases.

---

## 8. Interview Questions

These questions check whether you can prevent data exposure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is data minimisation? | Fetching and keeping only the data a task needs. |
| What is masking? | Hiding most of a value such as all but the last four digits. |
| Why isolate memory? | So one person's notes never appear in another's chat. |
| Where do agents leak data most? | Replies and context and logs and shared memory. |
| Why limit retention? | Data kept longer than needed can only add risk. |
| What should be checked before a reply goes out? | Identity of the asker and any identifiers in the text. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pull just the fields each question needs.
- Mask identifiers before logging.
- Keep memory per person.
- Verify before sharing private details.
- Delete data on a schedule.

### 9.2 What Comes Next

Some leaks are not accidents. The next lesson **Data Exfiltration Risks** covers attackers who try to pull data out through the agent.

