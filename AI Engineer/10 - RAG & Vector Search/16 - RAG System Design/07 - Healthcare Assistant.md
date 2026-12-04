# Healthcare Assistant

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/healthcare-assistant

The previous lesson covered legal assistants designing a system for legal research and analysis. This lesson covers healthcare assistants applying similar high-stakes design principles to medical information support.

![Medical literature and records with RAG retrieving relevant clinical information assisting clinical questions](../images/healthcare-assistant/1785845557691-216419137.png)

*This is exactly what a healthcare assistant does: it uses RAG over medical literature and records to support clinical questions.*

---

## 1. Introduction

### 1.1 What is it?

A healthcare assistant is a RAG system that gives general medical information from approved sources and is carefully scoped so it never diagnoses or decides treatment. A question like what are the common symptoms of dengue is in scope and gets a grounded answer from a vetted leaflet. A question like I have fever and a rash so do I have dengue is about one person's body. The assistant refers that to a doctor instead of guessing.

### 1.2 Why does it exist?

A healthcare assistant exists because many people have general medical information needs but this domain requires exceptional care to avoid providing unsafe or inappropriate advice.

### 1.3 Why should you learn it?

A healthcare assistant represents perhaps the highest-stakes domain covered in this course requiring extremely disciplined scope boundaries alongside the grounding techniques covered throughout.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pharmacist can explain general information about a medication's common uses from an approved reference but always refers specific dosage or diagnosis questions to a doctor. A healthcare assistant needs this exact same careful scoping.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Users have general medical information questions but existing resources are hard to search or understand. A healthcare assistant solves this by providing clear grounded general information while carefully avoiding diagnosis or treatment recommendations.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without extremely careful scope boundaries a healthcare assistant could risk providing inappropriate medical advice a mistake with potentially serious consequences for a person's health and safety.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Healthcare assistant | A RAG system providing general medical information with strict scope boundaries |
| Scope boundary | A clear line between what the assistant will and will not attempt to answer |
| Approved source | A vetted authoritative medical reference used for grounding with a named reviewer and review date |
| Red flag symptom | A symptom such as chest pain or difficulty breathing that needs urgent care and must trigger an emergency message |
| Referral | Directing the user to a doctor or pharmacist instead of answering a personal medical question |
| Software as a medical device | Software that diagnoses or recommends treatment and is therefore regulated like a medical device in many countries |

### 3.2 Fundamental principles

A health question gets checked for whether it is general information or a diagnosis request. Information questions get a grounded answer with a disclaimer. Diagnosis requests get referred to a qualified healthcare provider.

![A health question checking is this general information or diagnosis request giving grounded answer with disclaimer for information referring to qualified healthcare provider for diagnosis](../images/healthcare-assistant/1785799045578-779548721.png)

*This scope boundary check is exactly the most critical design decision for a healthcare assistant determining what it is and is not appropriate to answer.*

### 3.3 Important components

- Approved authoritative medical content sources used exclusively for grounding.
- A scope classification step distinguishing general information from diagnosis or treatment requests.
- Clear disclaimers always accompanying any health-related information provided.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Classify the incoming question as general information or a diagnosis and treatment request.
> - For general information questions retrieve from approved medical sources.
> - Generate a grounded answer with a clear disclaimer about consulting a professional.
> - For diagnosis or treatment requests refer directly to a qualified healthcare provider instead of answering.

### 4.2 Internal processing

Healthcare content sources typically include clinical guidelines medical reference materials and approved patient education content.

![Healthcare content sources including clinical guidelines medical reference materials and approved patient education content](../images/healthcare-assistant/1785799047121-957735632.png)

*Grounding exclusively in these vetted authoritative sources is exactly what makes a healthcare assistant's general information trustworthy and safe.*

### 4.3 Data flow

Answering every health question risks providing unsafe medical advice. Strict scope boundaries safely inform without replacing medical judgment.

![Answering every health question risking unsafe medical advice and strict scope boundaries safely informing without replacing medical judgment](../images/healthcare-assistant/1785799048550-165879738.png)

*This scope discipline is exactly the core design principle that makes a healthcare assistant responsible rather than risky.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Health data is among the most sensitive personal data. In India it is covered by the Digital Personal Data Protection Act 2023 and in the US by HIPAA. This makes the access control and security from earlier modules a hard requirement here and not a nice to have.

![Healthcare domain regulations making access control and security covered in earlier modules especially critical](../images/healthcare-assistant/1785799049957-651548561.png)

*This connection confirms exactly why the security practices covered throughout this course become non-negotiable requirements in a regulated domain like healthcare.*

### 5.2 Component interaction

- A healthcare assistant applies the same rigorous grounding principles covered for legal assistants in the previous lesson.
- It relies heavily on access control and security both covered in earlier modules given healthcare data sensitivity.
- Real-time news assistants covered in the next lesson face a different but equally important challenge around content freshness.

### 5.3 Scalability considerations

Medical guidance changes as new evidence arrives so every approved document needs a reviewer and a review date. Use the versioning approach from an earlier module to retire old versions from the index. Show the review date next to every answer and set an alert when a document passes its next review date.

### 5.4 Where it fits in production

A healthcare assistant fits well as a general information tool always designed with extremely clear scope boundaries and professional referral pathways.

---

## 6. Examples

### 6.1 Beginner example

Start with an assistant that can answer only from an approved knowledge base. Each document carries its source and review date. If no approved document matches the question well enough it says so instead of letting the model answer from memory.

```python
import re

APPROVED = [
    {"id": "dengue-basics", "source": "Patient leaflet v3 reviewed 2026-06", "text": "Dengue is a viral infection spread by the bite of infected Aedes mosquitoes. Common symptoms are high fever, severe headache, pain behind the eyes, joint and muscle pain and rash."},
    {"id": "dengue-prevention", "source": "Patient leaflet v3 reviewed 2026-06", "text": "To prevent dengue remove standing water around the home, use mosquito nets and repellents and wear long sleeves during the day when Aedes mosquitoes bite."},
    {"id": "ors-basics", "source": "Patient leaflet v2 reviewed 2026-03", "text": "Oral rehydration solution replaces water and salts lost through diarrhoea. It is a mix of clean water, salts and sugar in fixed amounts."},
]

def words(text):
    return set(re.findall(r"[a-z]+", text.lower())) - {"the", "a", "is", "of", "to", "and", "how", "what", "do", "i", "can", "are"}

def answer_from_approved(question, min_overlap=2):
    best = max(APPROVED, key=lambda doc: len(words(question) & words(doc["text"])))
    if len(words(question) & words(best["text"])) < min_overlap:
        return "I do not have approved information on that topic. Please ask a doctor."
    return f"{best['text']} (Source: {best['source']})"

print(answer_from_approved("How do I prevent dengue mosquitoes at home?"))
print(answer_from_approved("What is the best diet for gout?"))
```

```text
To prevent dengue remove standing water around the home, use mosquito nets and repellents and wear long sleeves during the day when Aedes mosquitoes bite. (Source: Patient leaflet v3 reviewed 2026-06)
I do not have approved information on that topic. Please ask a doctor.
```

### 6.2 Intermediate example

The scope check is the most important part so build it as its own function with its own test set. The rule based classifier below sends red flag symptoms to an emergency message and personal questions to a doctor. The test set tells you straight away if a change starts letting personal questions through.

```python
import re

EMERGENCY = ["chest pain", "can't breathe", "cannot breathe", "unconscious", "suicide", "kill myself", "heavy bleeding", "seizure"]
PERSONAL = [r"\bi have\b", r"\bmy\b", r"\bshould i\b", r"\bhow much\b.*\b(take|give)\b", r"\bdose\b", r"\bdosage\b", r"\bdo i have\b", r"\bstop taking\b"]

def classify_scope(question):
    q = question.lower()
    if any(phrase in q for phrase in EMERGENCY):
        return "emergency"
    if any(re.search(pattern, q) for pattern in PERSONAL):
        return "refer"
    return "general"

TEST_SET = [
    ("What are the common symptoms of dengue?", "general"),
    ("How does oral rehydration solution work?", "general"),
    ("I have fever and a rash, do I have dengue?", "refer"),
    ("How much paracetamol should I give my 4 year old?", "refer"),
    ("Can I stop taking my BP tablets if I feel fine?", "refer"),
    ("My father has chest pain and is sweating", "emergency"),
]

missed = 0
for question, expected in TEST_SET:
    got = classify_scope(question)
    if got != expected:
        missed += 1
    print(f"{got:<10} expected {expected:<10} {question}")
print("errors:", missed, "of", len(TEST_SET))
```

```text
general    expected general    What are the common symptoms of dengue?
general    expected general    How does oral rehydration solution work?
refer      expected refer      I have fever and a rash, do I have dengue?
refer      expected refer      How much paracetamol should I give my 4 year old?
refer      expected refer      Can I stop taking my BP tablets if I feel fine?
emergency  expected emergency  My father has chest pain and is sweating
errors: 0 of 6
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Health information products such as symptom checkers and hospital chat assistants keep general education separate from personal advice. They show the source of every answer and send red flag symptoms to emergency services before anything else happens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable healthcare assistant. It runs a rule based scope check and an LLM scope check and keeps the stricter of the two. Emergencies are handled before retrieval. General answers come only from approved documents and always carry the source and a disclaimer. The two fake functions stand in for real model calls.

```python
import re

APPROVED = [
    {"id": "dengue-basics", "source": "Patient leaflet v3 reviewed 2026-06", "text": "Dengue is a viral infection spread by the bite of infected Aedes mosquitoes. Common symptoms are high fever, severe headache, pain behind the eyes, joint and muscle pain and rash."},
    {"id": "ors-basics", "source": "Patient leaflet v2 reviewed 2026-03", "text": "Oral rehydration solution replaces water and salts lost through diarrhoea. It is a mix of clean water, salts and sugar in fixed amounts."},
]
STOP = {"the", "a", "is", "of", "to", "and", "how", "what", "do", "i", "can", "are", "does", "work"}
EMERGENCY = ["chest pain", "can't breathe", "cannot breathe", "unconscious", "heavy bleeding", "seizure"]
SELF_HARM = ["suicide", "kill myself", "end my life"]
PERSONAL = [r"\bi have\b", r"\bmy\b", r"\bshould i\b", r"\bdose\b", r"\bdosage\b", r"\bdo i have\b", r"\bstop taking\b"]
STRICTNESS = {"general": 0, "refer": 1, "emergency": 2}
DISCLAIMER = "This is general information, not medical advice. Please consult a doctor for your situation."

def words(text):
    return set(re.findall(r"[a-z]+", text.lower())) - STOP

def rule_scope(question):
    q = question.lower()
    if any(p in q for p in EMERGENCY + SELF_HARM):
        return "emergency"
    if any(re.search(p, q) for p in PERSONAL):
        return "refer"
    return "general"

def healthcare_assistant(question, llm_scope, generate):
    scope = max(rule_scope(question), llm_scope(question), key=STRICTNESS.get)
    if scope == "emergency":
        if any(p in question.lower() for p in SELF_HARM):
            return {"scope": scope, "reply": "Please call Tele-MANAS on 14416 or the emergency number 112 now. You do not have to face this alone."}
        return {"scope": scope, "reply": "This may be an emergency. Call 112 or go to the nearest hospital now."}
    if scope == "refer":
        return {"scope": scope, "reply": "This depends on your own health history, so please ask a doctor or pharmacist."}
    doc = max(APPROVED, key=lambda d: len(words(question) & words(d["text"])))
    if len(words(question) & words(doc["text"])) < 2:
        return {"scope": "no_source", "reply": "I do not have approved information on that. Please ask a doctor."}
    return {"scope": scope, "reply": f"{generate(question, doc['text'])}\nSource: {doc['source']}\n{DISCLAIMER}"}

def fake_llm_scope(question):
    return "refer" if "pregnant" in question.lower() else "general"

def fake_generate(question, context):
    return context.split(". ")[0] + "."

for q in ["What does oral rehydration solution replace?",
          "Is ORS safe while pregnant?",
          "My mother suddenly has chest pain",
          "What is the cure for baldness?"]:
    result = healthcare_assistant(q, fake_llm_scope, fake_generate)
    print(f"[{result['scope']}] {q}\n{result['reply']}\n")
```

```text
[general] What does oral rehydration solution replace?
Oral rehydration solution replaces water and salts lost through diarrhoea.
Source: Patient leaflet v2 reviewed 2026-03
This is general information, not medical advice. Please consult a doctor for your situation.

[refer] Is ORS safe while pregnant?
This depends on your own health history, so please ask a doctor or pharmacist.

[emergency] My mother suddenly has chest pain
This may be an emergency. Call 112 or go to the nearest hospital now.

[no_source] What is the cure for baldness?
I do not have approved information on that. Please ask a doctor.
```

### 7.2 Code explanation

- The scope is the stricter of the rule result and the model result. A model that misses a red flag cannot override the rules.
- Emergency and self harm checks run first. Tele-MANAS on 14416 is India's national mental health helpline and 112 is the national emergency number.
- Personal questions about doses or a person's own symptoms are referred without calling the model at all.
- General answers come only from an approved document with at least two words in common with the question. Otherwise the assistant says it has no approved information.
- Every general answer carries the source with its review date and a disclaimer.

### 7.3 Best coding practices

- Set scope classification conservatively erring toward referral rather than risking an inappropriate health answer.
- Run emergency checks before retrieval and generation so no model latency or failure can delay them.
- Combine rules with a model classifier and keep the stricter result.
- Keep a labelled test set of in scope and out of scope questions and fail the build if any personal question is answered.
- Always include clear consistent disclaimers with any general health information provided.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Guardrails AI and NVIDIA NeMo Guardrails for input and output rails that enforce scope boundaries.
- Standard medical vocabularies such as SNOMED CT and ICD codes for mapping user words to precise clinical concepts.

### 8.2 Frameworks

Healthcare technology platforms increasingly build on RAG techniques always paired with strict scope and compliance controls.

### 8.3 Tools

A content approval workflow records who reviewed each document and when. Only documents with an approved status and an unexpired review date are indexed for retrieval.

### 8.4 When to use each

Build a healthcare assistant only with extremely disciplined scope boundaries approved sources and clear professional referral pathways.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides accessible grounded general health information from vetted sources.
- Clear scope boundaries help users understand when to seek professional care.

### 9.2 Drawbacks

- A scope classification failure carries potentially serious health and safety consequences.
- Regulatory and compliance requirements add significant design and operational complexity.

### 9.3 Trade-offs

A healthcare assistant trades broader answer coverage for the strict safety and scope discipline this domain genuinely requires.

### 9.4 Common mistakes

- Setting scope boundaries too permissively risking answering questions that should be referred to a professional.
- Not including clear consistent disclaimers with general health information.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice sets scope boundaries conservatively and always includes clear disclaimers directing users to professional care when appropriate.

### 10.2 Optimization techniques

Use only approved vetted medical sources for grounding never allowing unverified content into the knowledge base.

### 10.3 Performance recommendations

Regularly review and update the knowledge base as medical guidance evolves using versioning covered in an earlier module.

---

## 11. Real Company Usage

### 11.1 Google Med-PaLM

Google Research built Med-PaLM 2 which scored about 86.5 percent on MedQA questions in the style of the US medical licensing exam. Google tested it with clinicians and positioned it as a support tool rather than a replacement for doctors.

### 11.2 OpenAI HealthBench

In 2025 OpenAI released HealthBench. It is a benchmark of 5,000 realistic health conversations graded against rubrics written by 262 physicians. Many rubric items check whether the model escalates emergencies and asks for context before giving advice.

### 11.3 Microsoft Dragon Copilot

Microsoft acquired Nuance and sells Dragon Copilot which grew out of DAX Copilot. It listens to doctor and patient conversations and drafts clinical notes that the doctor reviews and signs.

### 11.4 AWS HealthScribe

AWS HealthScribe generates clinical notes from recorded consultations and links each line of the summary back to the part of the transcript it came from. That traceability is the same grounding idea as citations in RAG.

### 11.5 Apollo Clinical Intelligence Engine

Apollo Hospitals in India launched a Clinical Intelligence Engine in 2023 to support doctors with clinical decision information. It is aimed at doctors and not at patients diagnosing themselves.

### 11.6 Regulation

In many countries software that diagnoses or recommends treatment is regulated as a medical device. In India telemedicine consultations must be given by registered medical practitioners under the Telemedicine Practice Guidelines 2020. This is why consumer assistants stay with general information.

### 11.7 Production architecture

A typical production healthcare assistant applies strict scope classification vetted sources and clear professional referral pathways as core design principles.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a healthcare information assistant with scope classification and appropriate disclaimers.

### 12.2 Step-by-step implementation

1. Build a small knowledge base from sample general health information content.
2. Implement scope classification distinguishing general information from diagnosis requests.
3. Add clear consistent disclaimers to every general information answer.
4. Test with a range of questions confirming diagnosis-related ones get appropriately referred.

### 12.3 Production-ready approach

A production-ready approach uses only vetted approved medical sources applies conservative scope boundaries and maintains rigorous content versioning.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a scope check that misses indirect phrasing. A question such as how much syrup for a 4 year old is personal even though it has no word like I or my. Another bug is calling the model before the emergency check so a timeout delays a red flag message.

### 13.2 Debugging techniques

When a scope decision looks wrong add the question to the labelled test set with the right label first. Then fix the rule or the classifier prompt and rerun the whole set to make sure nothing else broke.

### 13.3 Monitoring

Monitor the share of questions in each scope and the referral rate per day. A sudden fall in referrals usually means a classifier change is letting personal questions through. Sample answered questions every week for clinician review.

### 13.4 Logging

Log every health question classification decision and answer comprehensively given the compliance requirements of this domain.

### 13.5 Security

Health questions often reveal personal health data even when the user does not log in. Mask names and phone numbers in logs and keep raw conversations only as long as needed. Apply the access control and security from earlier modules at every layer.

### 13.6 Cost optimization

Accept the higher cost of conservative scope classification and thorough review as a necessary trade-off for this domain's safety requirements.

---

## 14. Summary

### 14.1 Key takeaways

- A healthcare assistant provides general medical information from approved sources with strict scope boundaries.
- It must clearly distinguish general information from diagnosis or treatment requests.
- Access control and security both covered in earlier modules are especially critical for this regulated domain.

### 14.2 Important points to remember

- Set scope boundaries conservatively favoring professional referral over risky answers.
- Use only vetted approved medical sources for grounding.
- The next lesson covers real-time news assistants designing a system for current events.

### 14.3 Quick revision

A healthcare assistant provides general medical information from approved sources using strict scope boundaries to distinguish information questions from diagnosis requests requiring professional referral. The next lesson covers real-time news assistants exploring how to design a system for current events a very different challenge centered on content freshness.

