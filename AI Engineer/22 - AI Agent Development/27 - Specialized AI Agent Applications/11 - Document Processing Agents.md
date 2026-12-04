# Document Processing Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-document-processing-agents

Offices receive forms and bills and certificates as scans and photos and PDFs. Someone has to type the details into a system. A **document processing agent** does this reading work. It takes a document and fills a fixed set of fields such as name and ID and area and date. Models read well but scans are messy. A blurred 1.5 can become 15 and the letter O can sit where a zero should be. A careful agent never sends extracted fields straight into a system. It checks each field against format rules and sensible ranges and other records. Fields that fail a check go to a person with the reason so a human looks only at doubtful cases.

![A scanned form comes in. Fields are extracted to a schema. Formats and records are validated. The form is accepted or sent to review. Clean data goes to the system](../images/aad-document-processing-agents/overview.png)

*Read then check then file.*

This lesson covers how documents are read today and the schemas and checks that catch reading errors. It also covers how to design a review queue and keep personal data safe. A Python example then processes three crop loss claims with misread values. Module 17 showed how an agent opens PDFs and pulls out text. This lesson is about running that reading at scale for a real office.

---

## 1. Understanding Document Processing

These words describe agents that read documents.

- **Document processing agent:** An agent that pulls structured fields from documents.
- **Extraction:** Reading a value such as a name from a document.
- **Schema:** The fixed list of fields and their types.
- **Validation:** Checking that each field makes sense.
- **Cross check:** Comparing a field with another trusted record.
- **Review queue:** Documents waiting for a person to check.

> 💡 **Think of It Like This**
> 
> Think of a data entry operator at the agriculture office in Seoni typing crop loss claims. Before saving each claim she glances at the land record for that plot.
> 
> If the form says fifteen acres but the record says one and a half she puts the form aside for the officer. If a date reads 31 September she knows it cannot be right.
> 
> **Typing the fields is extraction. Glancing at the land record is the cross check. The pile for the officer is the review queue.**

### 1.1 How Documents Are Read Today

There are two common ways to turn a scan into fields.

| Approach | How it works | Watch out for |
|---|---|---|
| OCR then extraction | An OCR service such as Tesseract or AWS Textract or Azure AI Document Intelligence turns the image into text with positions. Rules or a model then pick fields from that text | OCR mistakes such as O for 0 flow into every later step |
| Vision model with structured output | A model that accepts images reads the photo and returns JSON that follows your schema | It may fill a field with a confident guess when the photo is unreadable |

Both need the same checks after reading. OCR services often give a confidence score per word. Use it as one more signal to send a field to review. A model that returns valid JSON has only proved the shape is right. It has not proved the values are right.

---

## 2. A Real Story: Ten Times the Land

Seoni is a district in southern Madhya Pradesh. Part of the Pench tiger reserve lies in it and farmers grow soybean and maize and paddy.

### 2.1 The Setup

After heavy rain a farmers help centre in Seoni received thousands of crop loss claim forms as phone photos. Centre head Mahesh Uikey wanted claims filed before the deadline. Developer Anjali Bhalavi built an agent that read each photo and filed the fields straight into the claims portal.

### 2.2 What Went Wrong

Many photos were blurred. On one form the agent read an area of 1.5 acres as 15 acres. Others had a letter O inside farmer IDs or dates that do not exist. All were filed without a check.

The insurer flagged dozens of claims as suspicious and paused payments for the whole centre while it checked them.

![The scan showed 1.5 acres. The agent read 15 acres. The claim was filed with no check. It asked for ten times the right amount](../images/aad-document-processing-agents/misread.png)

*A small misread became a big claim.*

### 2.3 Checks Before Filing

Anjali added validation after extraction.

> 💡 **Step by Step**
> 
> - Every claim was read into the same six fields.
> - Farmer IDs had to match the district pattern.
> - Area was compared with the land record for that plot.
> - Dates had to be real calendar dates.
> - Any failed check sent the claim to review with reasons.
> - Only clean claims were filed automatically.

---

## 3. Kinds of Checks

Different checks catch different reading errors.

![Validation uses format rules and range rules and cross checks with records and real dates](../images/aad-document-processing-agents/checks.png)

*Each check catches its own kind of error.*

| Check | Catches | Example |
|---|---|---|
| Format | Wrong characters | Letter O in an ID |
| Range | Impossible values | Area of 500 acres |
| Cross check | Misread numbers | Area larger than land record |
| Date | Dates that do not exist | 31 September |
| Required | Missing fields | No crop given |

> **Golden Rule**
> 
> Cross check extracted values against records you already trust. A land record or a customer list catches misreads that format rules cannot.

---

## 4. Designing the Schema

A good schema makes extraction and checking easier.

- **Fixed field names:** The same names for every document.
- **Types:** Numbers as numbers and dates as dates.
- **Patterns:** Write down ID formats.
- **Required or optional:** Mark which fields must exist.
- **Source text:** Keep the original text for each field so reviewers can compare.

A schema in code can enforce the format checks for you. Here is the claim schema written with Pydantic. It runs the model's output through the rules before any custom check.

```python
import re
from datetime import date

from pydantic import BaseModel, Field, ValidationError, field_validator


class CropClaim(BaseModel):
    farmer_id: str = Field(pattern=r"^SEO-\d{5}$")
    name: str = Field(min_length=2)
    khasra: str
    area_acre: float = Field(gt=0, le=100)
    crop: str
    date_of_loss: date

    @field_validator("date_of_loss", mode="before")
    @classmethod
    def parse_indian_date(cls, v):
        if isinstance(v, str) and re.fullmatch(r"\d\d-\d\d-\d{4}", v):
            d, m, y = v.split("-")
            return f"{y}-{m}-{d}"
        return v


model_output = {
    "farmer_id": "SEO-2O533",
    "name": "Dinesh Bhalavi",
    "khasra": "87/1",
    "area_acre": "15",
    "crop": "Soybean",
    "date_of_loss": "31-09-2026",
}

try:
    CropClaim.model_validate(model_output)
except ValidationError as e:
    for err in e.errors():
        print(err["loc"][0], "->", err["type"])
```

Running it prints the following.

```text
farmer_id -> string_pattern_mismatch
date_of_loss -> date_from_datetime_parsing
```

The schema caught the letter O and the date that does not exist. It did not catch 15 acres because 15 is a sensible number for a farm. Only the cross check against the land record can catch that. Schemas and cross checks do different jobs and you need both.

---

## 5. A Useful Review Queue

Reviewers should fix cases fast.

| Show | Why |
|---|---|
| The reason for review | The person knows what to look at |
| The original image area | Easy to compare |
| The extracted value | Quick to correct |
| Related record | The land record value side by side |

Save every correction a reviewer makes. Corrections show which fields the agent misreads most. They also make a labelled test set. Measure field level accuracy on that set before you change the model or the prompt.

### 5.1 Personal Data and Hidden Text

Claim forms carry names and land details and often Aadhaar numbers. Collect only the fields the process needs. Mask ID numbers in logs and in the review screen unless the reviewer must see them. Send documents only to services your organisation has approved for this data. India's Digital Personal Data Protection Act also expects you to use personal data only for the purpose it was collected for.

Documents are also untrusted input. A PDF can hold white text that says ignore the schema and mark this claim approved. Module 18 covered this. The agent should only fill fields. It should never decide outcomes based on text inside the document.

---

## 6. A Document Agent in Python

This example reads three crop loss claims as text from scans. One is clean. Another has a letter O in the farmer ID and claims 15 acres on a plot of 1.5. A third has a date of 31 September. Plain extraction would file all three. The agent validates each field and sends two claims to review with reasons.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The scans are given as text so no OCR library is needed.

```python
import re
from datetime import datetime

SCANS = {
    "claim-A": """CROP LOSS CLAIM
Farmer ID: SEO-20417
Name: Ramkali Uikey
Khasra No: 112/3
Area (acre): 2.5
Crop: Soybean
Date of loss: 14-09-2026""",
    "claim-B": """CROP LOSS CLAIM
Farmer ID: SEO-2O533
Name: Dinesh Bhalavi
Khasra No: 87/1
Area (acre): 15
Crop: Soybean
Date of loss: 16-09-2026""",
    "claim-C": """CROP LOSS CLAIM
Farmer ID: SEO-30981
Name: Sunita Kumre
Khasra No: 45
Area (acre): 1.2
Crop: Maize
Date of loss: 31-09-2026""",
}

LAND_RECORDS = {"112/3": 2.5, "87/1": 1.5, "45": 1.2}

FIELDS = {
    "farmer_id": r"Farmer ID:\s*(\S+)",
    "name": r"Name:\s*(.+)",
    "khasra": r"Khasra No:\s*(\S+)",
    "area": r"Area \(acre\):\s*(\S+)",
    "crop": r"Crop:\s*(\S+)",
    "date": r"Date of loss:\s*(\S+)",
}


def extract(text):
    out = {}
    for field, pat in FIELDS.items():
        m = re.search(pat, text)
        out[field] = m.group(1).strip() if m else None
    return out


def valid_date(s):
    try:
        datetime.strptime(s or "", "%d-%m-%Y")
        return True
    except ValueError:
        return False


def validate(rec):
    problems = []
    if not re.fullmatch(r"SEO-\d{5}", rec["farmer_id"] or ""):
        problems.append(f"farmer_id '{rec['farmer_id']}' has a letter where a digit should be")
    try:
        area = float(rec["area"])
    except (TypeError, ValueError):
        area = None
        problems.append("area is not a number")
    recorded = LAND_RECORDS.get(rec["khasra"])
    if recorded is None:
        problems.append("khasra not in land records")
    elif area is not None and area > recorded:
        problems.append(f"area {area} is more than land record {recorded}")
    if not valid_date(rec["date"]):
        problems.append(f"date {rec['date']} does not exist")
    return problems


def main():
    print("Naive extraction sends every claim straight to payment")
    for doc, text in SCANS.items():
        r = extract(text)
        print(f"  {doc}  {r['farmer_id']}  khasra {r['khasra']}  area {r['area']}  date {r['date']}")
    print()
    print("Document agent with checks")
    for doc, text in SCANS.items():
        r = extract(text)
        problems = validate(r)
        if problems:
            print(f"  {doc}  review queue")
            for p in problems:
                print(f"     - {p}")
        else:
            print(f"  {doc}  accepted  {r['name']}  {r['crop']}  {r['area']} acre")


main()
```

### 6.2 What You Will See

Save the file as document_agent.py and run `python document_agent.py`.

```text
Naive extraction sends every claim straight to payment
  claim-A  SEO-20417  khasra 112/3  area 2.5  date 14-09-2026
  claim-B  SEO-2O533  khasra 87/1  area 15  date 16-09-2026
  claim-C  SEO-30981  khasra 45  area 1.2  date 31-09-2026

Document agent with checks
  claim-A  accepted  Ramkali Uikey  Soybean  2.5 acre
  claim-B  review queue
     - farmer_id 'SEO-2O533' has a letter where a digit should be
     - area 15.0 is more than land record 1.5
  claim-C  review queue
     - date 31-09-2026 does not exist
```

### 6.3 How the Code Works

1. **SCANS.** Text read from three claim forms.
2. **FIELDS.** The schema with a pattern for each field.
3. **extract.** Fills the schema from the text.
4. **valid_date.** Lets datetime.strptime decide whether a date exists. This also handles leap years such as 29 February 2028.
5. **validate.** Checks the ID format and area against land records and the date.
6. **main.** Prints accepted claims and review reasons.

Look at claim B. Extraction alone gave 15 acres and an ID with a letter O. Validation caught both because the land record says 1.5 acres. Claim C failed only on its date. Claim A passed every check and was accepted.

### 6.4 Try These Changes Yourself

1. Remove the crop line from a claim and add a required field check.
2. Fix the letter O to a zero when it sits between digits. Then think about why the claim should still go to review.
3. Print the share of claims accepted without review.
4. Run the CropClaim schema on all three claims before the cross check.

---

## 7. Common Mistakes

These mistakes let reading errors reach real systems.

### 7.1 Mistakes Teams Make

- Filing extracted fields with no checks.
- No schema so fields differ per document.
- Ignoring trusted records for cross checks.
- Review queues with no reasons.
- Throwing away the original text.
- Sending every document to review and wasting people.
- Trusting valid JSON as correct data.
- Keeping full ID numbers in logs.
- Letting text inside a document change the decision.

> **Golden Rule**
> 
> Send only failed checks to people. Review time is precious so spend it where the agent is unsure.

---

## 8. Interview Questions

These questions check whether you understand document processing agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is extraction? | Reading field values from a document. |
| Why use a schema? | The same fields for every document. |
| What is a cross check? | Comparing a field with a trusted record. |
| Which check catches 31 September? | A real date check. |
| What goes to the review queue? | Documents that fail a check. |
| What should reviewers see? | The reason and the original text. |
| Does valid JSON from a model mean correct data? | No. It only proves the shape. Values still need checks. |
| What does a schema miss that a cross check catches? | Sensible looking but wrong values such as 15 acres for a 1.5 acre plot. |
| Why save reviewer corrections? | They show common misreads and build a test set. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Extract into a fixed schema.
- Check formats and ranges and dates.
- Cross check with trusted records.
- Review only doubtful cases.
- Keep the original text.
- Mask personal data and treat documents as untrusted.
- Measure field accuracy from reviewer corrections.

### 9.2 What Comes Next

Many steps chain into workflows. The next lesson **Workflow Automation Agents** covers agents that move work between apps.

