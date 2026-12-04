# PII Protection

*AI Engineer › AI Safety & Evaluation › Security & Abuse Prevention* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/pii-protection

Data Leakage covered in the previous lesson looked at sensitive information escaping from an LLM system. This lesson covers PII Protection. It is the practical work of finding personal data such as names and phone numbers and Aadhaar and PAN numbers and keeping it out of places it should not go. Those places include prompts sent to third party models and logs and training data and other users' answers.

![A real name address or phone number flowing through the system PII protection keeping this personal information safe from exposure or misuse personal information handled carefully never exposed unnecessarily](../images/pii-protection/1785972129926-412570591.png)

*This is exactly what PII protection does: keeping real personal information safe as it flows through a system.*

---

## 1. Introduction

### 1.1 What is it?

PII means personally identifiable information. That is any data that identifies a person directly such as a name or email or phone or Aadhaar number or indirectly when combined such as date of birth plus PIN code. PII Protection is the set of controls that detect this data and then mask or redact or pseudonymise or restrict it at every point where it flows through an AI system.

### 1.2 Why does it exist?

LLM apps attract personal data. Users paste bank statements and medical reports and resumes into chat. Support bots read customer records. All of this can end up in third party API calls and debug logs and vector stores and fine-tuning sets. Data Leakage from the previous lesson is about how information escapes. PII Protection exists because personal data carries legal duties and real harm such as fraud and SIM swap scams and stalking even when no attacker is involved.

### 1.3 Why should you learn it?

In India the Digital Personal Data Protection Act 2023 sets duties for anyone processing personal data with penalties that can reach hundreds of crores of rupees. GDPR applies if you serve European users. Beyond law every AI engineer who builds on user data needs to know where PII enters the system and how to strip it before it spreads.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When you download an e-Aadhaar you can choose a masked version that shows only the last four digits. Most places that ask for proof of identity do not need the full number. The masked copy does the job and limits the damage if it leaks. PII protection in an AI system follows the same idea. Give each component only the personal data it really needs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In 2023 Samsung restricted staff use of public generative AI tools after reports that employees had pasted internal source code and meeting notes into ChatGPT. Personal data creates the same risk. A support agent who pastes a customer's full details into a chatbot has sent them to a third party. A support bot that logs full prompts stores every phone number its users type. Redacting PII before the API call and before logging removes most of this risk.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data Leakage looks at how sensitive data escapes. PII Protection is the specific set of controls for personal data. It covers detection and masking and pseudonymisation and retention and access. Those controls are also what data protection laws ask you to show.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| PII | Data that identifies a person directly or when combined with other data |
| Masking | Hiding part of a value such as showing only the last four Aadhaar digits |
| Redaction | Removing a value completely and replacing it with a label like [EMAIL] |
| Pseudonymisation | Replacing a value with a consistent token that can be mapped back only with a secret key |
| Data minimisation | Collecting and passing on only the personal data a task really needs |
| Data Principal | The DPDP Act term for the person the data is about |
| Retention policy | Rules for how long personal data is kept before deletion |

### 3.2 Fundamental principles

Three principles guide PII protection. Minimise by not collecting or forwarding personal data a step does not need. Protect early by redacting at the edge of the system before data reaches logs or vector stores or third party APIs. Make it reversible only where needed. Use pseudonym tokens when the app must later put the real value back and plain redaction everywhere else.

![Adversarial Prompts covered in the previous lesson addressing deliberate attempts to manipulate model behavior compared with PII Protection safeguarding real personal information from exposure or misuse](../images/pii-protection/1785972132251-875258322.png)

*This comparison shows exactly how PII protection addresses a distinct concern from deliberate manipulation attempts.*

### 3.3 Important components

- A detector that combines regular expressions with checksums for structured IDs and a named entity model for names and addresses.
- A transformer that masks or redacts or pseudonymises each type according to policy.
- A token vault that maps pseudonyms back to real values with strict access.
- Enforcement points at the API gateway and before LLM calls and in logging and before indexing or training.
- Retention and deletion jobs plus audit logs of who accessed raw personal data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A message or document enters the system.
> - The detector finds candidate PII and validates structured IDs. For example an Aadhaar number must pass its Verhoeff checksum and an Indian mobile number starts with 6 to 9.
> - Each finding is replaced with a pseudonym token or a redaction label and real values go to a short lived vault.
> - The redacted text goes to the LLM and the logs and the analytics.
> - If the reply needs a real value such as the user's own email it is restored just before it reaches that same user.

### 4.2 Internal processing

Detection uses two kinds of tools. Patterns with validation catch structured IDs such as email and phone and Aadhaar and PAN and card numbers with very high precision. Named entity recognition models catch free form PII such as names and addresses that no regex can describe. Checksums matter because many 12 digit numbers such as order ids are not Aadhaar numbers and should not be redacted.

![Data containing potential personal information enters the system a detector scanning for names addresses phone numbers and other personal identifiers checking if the data contains real sensitive personal information the data proceeding through normal handling if no the personal information getting masked redacted or handled with extra care if yes](../images/pii-protection/1785972133969-382017005.png)

*This flow is exactly the practical process behind detecting and protecting personal information as it moves through a system.*

### 4.3 Data flow

PII protection matters for three reasons. It prevents real harm such as fraud and identity theft and stalking. It is required by laws such as the DPDP Act and GDPR. It builds user trust because people share more when they know their data is handled with care.

![Why PII protection matters for real people's privacy including exposed personal information leading to real harm like identity theft or stalking meeting legal and regulatory requirements around personal data handling and building trust by showing real respect for user privacy](../images/pii-protection/1785972135710-655485171.png)

*Recognizing these benefits together is exactly why PII protection matters for both ethical and legal reasons.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Requests pass through a PII gateway that detects and pseudonymises personal data. Only redacted text reaches the LLM provider and the logs and the vector store. A vault holds the token map for the length of the session. The response passes back through the gateway which restores tokens only for the user who owns them.

![Data flowing through the system potentially containing personal information a PII detector scanning every piece of data automatically detected personal information getting masked or redacted before storage or display clean protected data continuing through the rest of the system](../images/pii-protection/1785972137245-503060493.png)

*This end-to-end view is exactly how PII protection scans and safeguards personal information throughout a system.*

### 5.2 Component interaction

- The next lesson covers Prompt Leakage which protects the system prompt rather than user data.
- It applies the ideas from Data Leakage in the previous lesson to personal data in particular.
- Access Control later in this module decides who may see raw personal data. Audit Trails in the Production Monitoring module record who did.

### 5.3 Scalability considerations

Regex and checksum detection is fast enough for every request. NER models add a few milliseconds per message on CPU. For large backfills such as scrubbing old logs or a document corpus run detection as a batch job rather than inline.

### 5.4 Where it fits in production

PII protection runs at the ingress gateway and inside the logging library and in the ingestion pipeline before chunks are embedded and in any export to analytics or fine-tuning datasets.

---

## 6. Examples

### 6.1 Beginner example

Find an Indian mobile number in a support message and replace it with a label. Show only the last four Aadhaar digits on a profile screen.

### 6.2 Intermediate example

Make every log line safe by adding a logging filter that redacts emails and phone numbers before anything is written. Then a stray debug statement cannot store raw PII.

```python
import logging
import re

EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+")
PHONE = re.compile(r"(?:\+91[\s-]?)?\b[6-9]\d{9}\b")


class RedactPII(logging.Filter):
    def filter(self, record):
        message = record.getMessage()
        message = EMAIL.sub("[EMAIL]", message)
        record.msg = PHONE.sub("[PHONE]", message)
        record.args = ()
        return True


logging.basicConfig(format="%(levelname)s %(message)s", level=logging.INFO)
log = logging.getLogger("support")
log.addFilter(RedactPII())

log.info("Ticket opened by %s from %s", "ravi@example.in", "9123456789")

# Output:
# INFO Ticket opened by [EMAIL] from [PHONE]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In March 2023 a bug in an open source Redis client library caused ChatGPT to show some users the titles of other users' chats. OpenAI said it also exposed partial payment details of a small share of ChatGPT Plus subscribers. It was not an attack. It shows that personal data in an AI system needs protection even from ordinary software bugs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a PII gateway for Indian data. It detects email and phone and Aadhaar and PAN. It validates Aadhaar with the Verhoeff checksum and replaces values with keyed pseudonyms before the text goes to an LLM. It then restores them in the reply for the same user. The Aadhaar number in the example is a made up number that happens to pass the checksum.

```python
import hashlib
import hmac
import re

D = [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
     [2, 3, 4, 0, 1, 7, 8, 9, 5, 6], [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
     [4, 0, 1, 2, 3, 9, 5, 6, 7, 8], [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
     [6, 5, 9, 8, 7, 1, 0, 4, 3, 2], [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
     [8, 7, 6, 5, 9, 3, 2, 1, 0, 4], [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]]
P = [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
     [5, 8, 0, 3, 7, 9, 6, 1, 4, 2], [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
     [9, 4, 5, 3, 1, 2, 6, 8, 7, 0], [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
     [2, 7, 9, 3, 8, 0, 6, 4, 1, 5], [7, 0, 4, 6, 9, 1, 3, 2, 5, 8]]


def verhoeff_ok(number):
    check = 0
    for i, digit in enumerate(reversed(number)):
        check = D[check][P[i % 8][int(digit)]]
    return check == 0


PATTERNS = {
    "EMAIL": r"[\w.+-]+@[\w-]+\.[\w.]+",
    "PHONE": r"(?:\+91[\s-]?)?\b[6-9]\d{9}\b",
    "AADHAAR": r"\b[2-9]\d{3}\s?\d{4}\s?\d{4}\b",
    "PAN": r"\b[A-Z]{5}\d{4}[A-Z]\b",
}

SECRET = b"rotate-me-and-keep-in-a-vault"


def pseudonym(kind, value):
    digest = hmac.new(SECRET, value.encode(), hashlib.sha256).hexdigest()[:6]
    return f"<{kind}_{digest}>"


def redact(text):
    vault = {}

    def replace(kind):
        def inner(match):
            value = match.group()
            if kind == "AADHAAR" and not verhoeff_ok(value.replace(" ", "")):
                return value
            token = pseudonym(kind, value)
            vault[token] = value
            return token
        return inner

    for kind, pattern in PATTERNS.items():
        text = re.sub(pattern, replace(kind), text)
    return text, vault


def restore(text, vault):
    for token, value in vault.items():
        text = text.replace(token, value)
    return text


def mask_aadhaar(number):
    digits = number.replace(" ", "")
    return "XXXX XXXX " + digits[-4:]


if __name__ == "__main__":
    message = ("Hi, I am Priya. Email priya.s@example.com, phone +91 9876543210, "
               "Aadhaar 2345 6789 0124, PAN ABCDE1234F. Order id 2345 6789 0125.")
    safe, vault = redact(message)
    print("To LLM :", safe)
    reply = f"Thanks! We will email {list(vault)[0]} the invoice."
    print("To user:", restore(reply, vault))
    print("Masked :", mask_aadhaar("2345 6789 0124"))

# Output:
# To LLM : Hi, I am Priya. Email <EMAIL_96dc79>, phone <PHONE_b171f7>, Aadhaar <AADHAAR_e7ed70>, PAN <PAN_7be423>. Order id 2345 6789 0125.
# To user: Thanks! We will email priya.s@example.com the invoice.
# Masked : XXXX XXXX 0124
```

### 7.2 Code explanation

- PATTERNS holds regular expressions for email and Indian phone numbers and Aadhaar and PAN.
- verhoeff_ok checks the Aadhaar checksum. The order id 2345 6789 0125 looks like an Aadhaar number but fails the check so it is left alone.
- pseudonym uses HMAC with a secret key so the same value always gets the same token but nobody can reverse it without the key.
- redact returns the safe text plus a vault mapping tokens to real values. Only the safe text goes to the LLM.
- restore puts the real email back into the reply for the same user. mask_aadhaar shows the display style UIDAI uses for masked Aadhaar.
- The name Priya is not caught. Regex cannot reliably find names so production systems add an NER model such as the one in Microsoft Presidio.

### 7.3 Best coding practices

- Redact before data reaches logs or third party APIs or vector stores and not afterwards.
- Validate structured IDs with checksums to cut false positives.
- Keep the pseudonym key and token vault in a secrets manager with short retention.
- Write tests with realistic Indian formats such as +91 numbers and spaced Aadhaar and PAN.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Microsoft Presidio is an open source PII analyzer and anonymizer that combines patterns and checksums and NER and supports custom recognisers.
- spaCy and Hugging Face NER models detect names and locations and organisations.
- Cloud services such as Amazon Comprehend PII detection and Google Cloud Sensitive Data Protection and Azure AI Language PII detection.
- Python's re and logging modules for lightweight redaction in code you control.

### 8.2 Frameworks

Guardrail frameworks such as Guardrails AI and NVIDIA NeMo Guardrails and Amazon Bedrock Guardrails include PII filters that can mask or block personal data in prompts and responses.

### 8.3 Tools

Data catalogues and DLP scanners help find personal data that already sits in databases and logs and buckets. You cannot protect what you have not found.

### 8.4 When to use each

Use regex with checksums for structured IDs. Use NER models for names and addresses. Use a managed service when you need many languages and entity types quickly. Use pseudonymisation when the app must put values back and redaction everywhere else.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces harm to real people if any downstream system leaks.
- Helps meet DPDP Act and GDPR duties such as data minimisation.
- Lets you use third party LLMs and analytics while sharing far less personal data.

### 9.2 Drawbacks

- No detector is perfect. Names and addresses written in Hinglish or regional scripts are easy to miss.
- Over-redaction removes context the model needs and lowers answer quality.
- Token vaults and restore logic add complexity and become sensitive systems themselves.

### 9.3 Trade-offs

Stronger redaction protects privacy but can hurt answer quality. A support bot that cannot see an order number cannot find the order. Pseudonymisation is the usual middle ground. The model sees consistent tokens it can reason with and the real values stay in your systems.

### 9.4 Common mistakes

- Redacting the prompt but logging the raw request body anyway.
- Matching any 12 digit number as Aadhaar and wiping order ids and amounts.
- Indexing raw documents into a vector store and redacting only the final answer.
- Keeping chat transcripts with PII forever with no retention policy.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice follows privacy by design. Teams map every place personal data flows and minimise what is collected. They redact at ingress and set retention limits and restrict and audit access to raw data. Under the DPDP Act data fiduciaries must also take reasonable security safeguards to prevent personal data breaches.

### 10.2 Optimization techniques

Run cheap regex and checksum detection on every request and NER only on free text fields. Cache detection results for repeated documents. Batch scrub historical logs.

### 10.3 Performance recommendations

Measure recall of your PII detector on a labelled sample of real traffic per entity type and per language. A detector with low recall for names gives false comfort.

---

## 11. Real Company Usage

### 11.1 Microsoft Presidio

Microsoft maintains Presidio as an open source framework for detecting and anonymising PII in text and images. Many teams use it as the redaction step in front of LLM calls.

### 11.2 UIDAI masked Aadhaar

UIDAI lets residents download a masked Aadhaar that shows only the last four digits. It is a clear real example of masking and data minimisation.

### 11.3 ChatGPT March 2023 bug

OpenAI disclosed that a bug in the Redis client library exposed some users' chat titles to others and partial payment information of some ChatGPT Plus subscribers. It is a reminder that personal data in AI products must be protected from bugs as well as attackers.

### 11.4 Samsung internal data

In 2023 Samsung restricted employee use of public generative AI tools after internal code and notes were pasted into ChatGPT. Many companies now route staff AI usage through gateways that redact sensitive data first.

### 11.5 India DPDP Act

India's Digital Personal Data Protection Act 2023 requires consent or another lawful basis for processing personal data. It also requires reasonable security safeguards and breach notification. Penalties for failing to prevent a breach can go up to 250 crore rupees.

### 11.6 Cloud PII services

AWS offers PII detection and redaction in Amazon Comprehend. Google Cloud offers Sensitive Data Protection. Azure AI Language offers PII detection. These managed services are commonly placed in front of LLM pipelines.

### 11.7 Production architecture

A typical production architecture puts a PII gateway in front of every model call and a redacting filter in the logging library and a scrubbing step in document ingestion. A secrets manager holds pseudonym keys. Retention jobs delete raw data on schedule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a PII gateway for a bank support chatbot that uses a third party LLM.

### 12.2 Step-by-step implementation

1. List the PII types the bot will see such as name and phone and email and Aadhaar and PAN and account number.
2. Extend the Section 7 code with an account number pattern and a card number pattern validated by the Luhn checksum.
3. Add the logging filter from Section 6 so no log line holds raw PII.
4. Test 20 realistic messages including Hinglish ones and measure which PII was missed.
5. Add an NER step for names and compare recall before and after.

### 12.3 Production-ready approach

A production-ready version uses Presidio or a managed PII service with custom Indian recognisers. It stores the pseudonym key in a secrets manager and expires the token vault with the session. It also scrubs documents before embedding and enforces retention limits on transcripts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is PII leaking through a side path such as exception messages or analytics events or request bodies captured by a monitoring tool. Another is redaction applied to the prompt but not to retrieved documents that also contain personal data.

### 13.2 Debugging techniques

When a leak is found trace the value through every hop: gateway and LLM call and logs and vector store and analytics. Add a test with that exact format so the detector cannot regress.

### 13.3 Monitoring

Scan samples of logs and stored transcripts every day with the PII detector. Alert on any unredacted hit. Track redaction counts per entity type to spot sudden drops that suggest a broken detector.

### 13.4 Logging

Log that redaction happened and which entity types were found. Never log the raw value.

### 13.5 Security

Restrict access to the token vault and raw data stores. Use encryption at rest. Remember that Access Control later in this module is what stops an internal user or a compromised tool from reading raw personal data.

### 13.6 Cost optimization

Redacting early is far cheaper than a breach. Breaches bring regulator penalties and customer notifications and lost trust. Storing less personal data also shrinks storage and compliance work.

---

## 14. Summary

### 14.1 Key takeaways

- PII Protection detects personal data and masks or redacts or pseudonymises it wherever it flows.
- Use validated patterns for structured IDs and NER for names and addresses.
- Redact before data reaches LLM APIs and logs and vector stores.

### 14.2 Important points to remember

- Minimise what you collect and forward.
- Use pseudonym tokens when values must be restored and plain redaction elsewhere.
- The next lesson covers Prompt Leakage which protects hidden system instructions from being extracted.

### 14.3 Quick revision

PII Protection keeps personal data such as names and phone numbers and Aadhaar and PAN out of places it should not reach. It detects data with patterns and NER and redacts it early in the pipeline. The next lesson covers Prompt Leakage which protects hidden system instructions from being extracted.

