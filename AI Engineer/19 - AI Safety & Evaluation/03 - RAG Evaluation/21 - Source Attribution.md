# Source Attribution

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/source-attribution

The previous lesson covered answer synthesis prompting producing one coherent answer. This final lesson of the RAG Prompting module covers source attribution making sure that coherent answer still lets a reader trace every individual claim back to exactly which source supports it.

![A synthesized answer with no source trace given each claim tagged with its supporting source resulting in the reader being able to verify exactly where each claim came from](../images/source-attribution/1785884020334-941644117.png)

*This is exactly what source attribution provides: letting a reader verify exactly where each individual claim in an answer actually came from.*

---

## 1. Introduction

### 1.1 What is it?

Source attribution means linking each claim in a generated answer to the specific retrieved document that supports it. A reader can then open that document and verify the claim.

Citation prompting earlier in this module taught the prompt side of asking for citations. Source attribution is the whole system around it. That covers how documents get ids and how the model returns references and how your code checks them and how the user interface shows them.

### 1.2 Why does it exist?

A smooth answer can be wrong in ways the reader cannot see. Without attribution the reader cannot tell whether a sentence came from the policy document or from the model's own training data. Attribution turns "trust me" into "check here".

### 1.3 Why should you learn it?

Users and auditors in banking and healthcare and legal work often will not accept an answer they cannot trace. Attribution is also your best debugging tool. When an answer is wrong the citation shows whether retrieval fetched the wrong document or the model misread the right one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-written research paper cites a specific source for every claim it makes letting a reader check the original material if they want more detail or want to verify accuracy. Source attribution brings that same traceability to a RAG system's answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's legal research tool produced smooth synthesized summaries that users could not verify against original case law without significant extra searching. Adding inline source attribution let users check every claim directly building real trust in the tool.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Answer synthesis prompting covered in the previous lesson produces one coherent answer. Source attribution ensures that coherence does not come at the cost of losing traceability back to the original supporting documents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source attribution | Linking a claim to the specific document that supports it |
| Inline citation | A source reference placed directly next to the claim it supports |
| Reference list | A list at the end of the answer mapping each citation number to a title or link |
| Quote grounding | Asking the model to copy the exact supporting sentence so code can check it |
| Invalid citation | A reference to a document id that was never in the prompt |
| Misattribution | A valid document id attached to a claim that document does not support |
| Traceability | The ability to follow a claim back to its original supporting source |

### 3.2 Fundamental principles

An untraced answer makes it impossible to tell which source supports which claim. Source attribution makes every claim traceable to a specific source. A citation is still only a claim by the model. The principle that matters most in production is to verify citations in code before you show them.

![An untraced answer making it impossible to tell which source supports which claim compared with source attribution making every claim traceable to a specific source](../images/source-attribution/1785884022937-848275871.png)

*This comparison shows exactly why source attribution matters: it is what makes a synthesized answer genuinely verifiable rather than a black box.*

### 3.3 Important components

- Document identifiers such as a number or tag assigned to each retrieved source.
- A mapping kept in your code from each id to the real title and URL and chunk.
- Inline references placed next to each claim in the generated answer.
- A consistent citation format such as [n] or a JSON field that code can parse.
- A validator that checks ids exist and ideally that the quoted text really appears in the document.
- A display layer that turns ids into clickable links or a reference list.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tag each retrieved document with an identifier.
> - Instruct the model to reference that identifier per claim.
> - The model generates an answer with inline attributions.
> - The reader can trace every claim back to its source.

### 4.2 Internal processing

The model does not look up sources when it writes [2]. It produces the characters "[2]" because the prompt showed documents labelled that way and asked for them. Usually the number points to the right document because the claim's words came from it. But nothing forces that. A model can attach [2] to a fact it actually took from document 3 or from memory. This is why attribution needs checking in code after generation.

Some model APIs now offer native citations. With Anthropic's Messages API you can pass documents with citations enabled and the response marks which document span supports each part of the text. Native citations reduce invalid ids but you should still log and spot check them.

![Tagging each retrieved document with an identifier instructing the model to reference it per claim model generating an answer with inline attributions reader tracing every claim back to its source](../images/source-attribution/1785884024695-225963005.png)

*This flow is exactly the practical process behind producing an answer that is not just coherent but genuinely verifiable claim by claim.*

### 4.3 Data flow

Data flows in a loop. Your code assigns ids and stores the id to source mapping. The prompt carries the ids to the model. The model returns text or JSON with ids. Your validator checks the ids against the mapping. Then the display layer replaces ids with links.

Common attribution formats are inline numbered citations and bracketed source labels and a separate sources list at the end. For machine checking a JSON list of claims with a doc id and an exact quote is the most reliable.

![Common attribution formats including inline numbered citations bracketed source labels and a separate sources list at the end of the answer](../images/source-attribution/1785884026733-324048006.png)

*Choosing among these formats is exactly the practical decision behind making source attribution both accurate and genuinely readable.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG system producing a synthesized answer uses attribution instructions to tag every claim to its source. The answer gets returned with traceable source references and the user can verify claims against the original documents.

![A RAG system producing a synthesized answer attribution instructions tagging every claim to its source answer returned with traceable source references user verifying claims against original documents](../images/source-attribution/1785884028370-590371726.png)

*This end-to-end view is exactly how source attribution completes a trustworthy RAG pipeline from retrieval through to a fully verifiable final answer.*

### 5.2 Component interaction

- The next module covers Agent Prompting starting with planning prompts.
- This connects directly to answer synthesis prompting from the previous lesson. It adds traceability on top of a coherently combined answer.
- It extends citation prompting from earlier in this module with ids and validation and display.

### 5.3 Scalability considerations

Validation in code is cheap and runs in microseconds per answer so it scales to any volume. Quote matching needs the original chunk text so keep the retrieved chunks for each request until the answer is validated.

### 5.4 Where it fits in production

Production RAG systems in high-trust domains like legal medical or research applications treat source attribution as a required non-negotiable feature.

---

## 6. Examples

### 6.1 Beginner example

Tag two retrieved documents as [1] and [2] and instruct the model to place the matching number after each sentence.

```python
documents = [
    "Free shipping applies to orders above 499 rupees.",
    "Standard delivery takes 3 to 5 working days.",
]

numbered = "\n".join(f"[{i}] {doc}" for i, doc in enumerate(documents, start=1))
prompt = (
    "Answer using only the numbered documents. "
    "After each sentence write the number of the document that supports it, like [1].\n\n"
    f"{numbered}\n\nQuestion: What are the shipping details?"
)
print(prompt)
```

```text
Answer using only the numbered documents. After each sentence write the number of the document that supports it, like [1].

[1] Free shipping applies to orders above 499 rupees.
[2] Standard delivery takes 3 to 5 working days.

Question: What are the shipping details?
```

### 6.2 Intermediate example

Turn inline numbers into a reference list. The code reads the citation numbers that the answer actually used and prints only those sources.

```python
import re

sources = {
    1: {"title": "Shipping policy", "url": "https://example.com/help/shipping"},
    2: {"title": "Delivery times", "url": "https://example.com/help/delivery"},
}

answer = "Orders above 499 rupees ship free [1]. Standard delivery takes 3 to 5 working days [2]."

used = sorted({int(n) for n in re.findall(r"\[(\d+)\]", answer)})
print(answer)
print("\nSources:")
for n in used:
    print(f"[{n}] {sources[n]['title']} - {sources[n]['url']}")
```

```text
Orders above 499 rupees ship free [1]. Standard delivery takes 3 to 5 working days [2].

Sources:
[1] Shipping policy - https://example.com/help/shipping
[2] Delivery times - https://example.com/help/delivery
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant tags every retrieved paper with a citation number. It asks the model to attribute every claim and then checks each number and quote in code. Claims that fail the check are dropped or shown with a warning. Every surviving claim links to the original paper in one click.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fuller version that asks for structured output and validates it. Each claim carries a doc id and an exact quote. The validator catches ids that do not exist and quotes that are not in the cited document. The model reply is simulated as a JSON string so the file runs without an API key.

```python
import re
from pydantic import BaseModel


class Claim(BaseModel):
    text: str
    doc_id: int
    quote: str


class AttributedAnswer(BaseModel):
    claims: list[Claim]


def build_attributed_prompt(question, documents):
    numbered = "\n".join(f'<doc id="{i}">{doc}</doc>' for i, doc in enumerate(documents, start=1))
    return (
        "Answer the question using only the documents below.\n"
        "Return JSON with a list called claims.\n"
        "Each claim has text, the doc_id that supports it, and quote: an exact sentence copied from that doc.\n"
        "If no document supports a statement, do not make it.\n\n"
        f"{numbered}\n\nQuestion: {question}"
    )


def normalise(s):
    return re.sub(r"\s+", " ", s).strip().lower()


def validate(answer, documents):
    problems = []
    for n, claim in enumerate(answer.claims, start=1):
        if not 1 <= claim.doc_id <= len(documents):
            problems.append(f"claim {n}: doc_id {claim.doc_id} does not exist")
        elif normalise(claim.quote) not in normalise(documents[claim.doc_id - 1]):
            problems.append(f"claim {n}: quote not found in doc {claim.doc_id}")
    return problems


if __name__ == "__main__":
    documents = [
        "Free shipping applies to orders above 499 rupees. Orders below that pay 40 rupees.",
        "Standard delivery takes 3 to 5 working days. Express delivery takes 1 day in metro cities.",
    ]
    print(build_attributed_prompt("What are the shipping details?", documents))

    model_json = """{"claims": [
      {"text": "Orders above 499 rupees ship free.", "doc_id": 1,
       "quote": "Free shipping applies to orders above 499 rupees."},
      {"text": "Express delivery takes 1 day in metro cities.", "doc_id": 1,
       "quote": "Express delivery takes 1 day in metro cities."},
      {"text": "Returns are free.", "doc_id": 3, "quote": "Returns are free."}
    ]}"""
    answer = AttributedAnswer.model_validate_json(model_json)
    print("\nValidation:")
    for problem in validate(answer, documents):
        print("-", problem)
```

Running it prints:

```text
Answer the question using only the documents below.
Return JSON with a list called claims.
Each claim has text, the doc_id that supports it, and quote: an exact sentence copied from that doc.
If no document supports a statement, do not make it.

<doc id="1">Free shipping applies to orders above 499 rupees. Orders below that pay 40 rupees.</doc>
<doc id="2">Standard delivery takes 3 to 5 working days. Express delivery takes 1 day in metro cities.</doc>

Question: What are the shipping details?

Validation:
- claim 2: quote not found in doc 1
- claim 3: doc_id 3 does not exist
```

### 7.2 Code explanation

- build_attributed_prompt wraps each document in a doc tag with an id and asks for JSON claims with a doc_id and an exact quote.
- The Pydantic models describe that JSON. model_validate_json parses the reply and rejects malformed output.
- validate checks two things. The doc_id must exist and the quote must appear in that document after whitespace and case are normalised.
- Claim 1 passes. Claim 2 quotes a real sentence but cites the wrong document so it is a misattribution. Claim 3 cites document 3 which was never provided so it is an invalid citation.
- In production you would send the prompt to a model with structured output enabled and pass its reply to validate.

### 7.3 Best coding practices

- Use a simple consistent identifier format like numbered brackets or a JSON doc_id field so attribution is easy to parse.
- Keep the id to source mapping in code and never ask the model to produce URLs itself.
- Verify that every citation id exists and check quotes when accuracy matters.
- Decide in advance what to do with failed claims such as drop them or regenerate or show a warning.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Anthropic's Messages API supports native citations when documents are passed with citations enabled.
- LlamaIndex provides a CitationQueryEngine that splits sources into numbered chunks and asks for inline citations.
- Pydantic and similar schema libraries validate structured citation output such as the claims list above.

### 8.2 Frameworks

LangChain and LangGraph RAG tutorials show citation patterns that return a structured answer with source ids. Haystack and LlamaIndex pipelines can carry document metadata through to the final answer so ids map back to sources.

### 8.3 Tools

Ragas and similar evaluation libraries score faithfulness which tells you whether answer claims are supported by the retrieved context. Combine that with your own citation validity rate.

### 8.4 When to use each

Apply source attribution for any RAG application where trust verifiability or compliance genuinely matter that is most production RAG use cases.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Source attribution makes an answer genuinely verifiable letting a reader check claims against original sources.
- It builds meaningfully more trust in a RAG system especially for high-stakes or professional applications.

### 9.2 Drawbacks

- A model can occasionally misattribute a claim to the wrong source requiring validation.
- Attribution formatting adds some extra tokens and complexity to the generated answer.

### 9.3 Trade-offs

Source attribution trades a small amount of added complexity for meaningfully more trustworthy verifiable answers especially valuable in high-stakes domains.

### 9.4 Common mistakes

- Not verifying that citation numbers in a response actually correspond to real included documents.
- Using inconsistent citation formats across different requests making downstream parsing unreliable.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requires source attribution for any RAG application in professional legal medical or research contexts where verifiability matters.

### 10.2 Optimization techniques

Use a simple consistent parseable citation format making it easy to validate and display attributions programmatically.

### 10.3 Performance recommendations

Validate that every citation in a response maps to a real source document catching misattribution before it reaches users.

---

## 11. Real Company Usage

### 11.1 Google

Google Search AI Overviews show links to the web pages used for the generated overview. The Gemini API also returns grounding metadata that links parts of a response to the web sources used when Google Search grounding is turned on.

### 11.2 Anthropic

Anthropic's Messages API has a citations feature. When documents are sent with citations enabled the response includes references to the exact passages that support each part of the answer.

### 11.3 Perplexity

Perplexity places numbered citations in its answers and lists the matching web sources so users can open each one.

### 11.4 Amazon

Amazon Bedrock Knowledge Bases returns citations with its RetrieveAndGenerate responses. Each citation links a span of the generated text to the retrieved references that support it.

### 11.5 Microsoft

Azure OpenAI On Your Data returns citations alongside answers so applications can show which indexed documents were used.

### 11.6 Production architecture

A typical production RAG architecture assigns ids at retrieval time and keeps the mapping server side. It then validates every citation in the answer and renders only verified citations as links.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small source-attributed question-answering tool that tags documents generates a response with inline citations and validates those citations.

### 12.2 Step-by-step implementation

1. Prepare and number a set of retrieved documents.
2. Build a prompt requiring inline citation numbers per claim.
3. Simulate a response with citations.
4. Write validation logic confirming every citation number maps to a real document.

### 12.3 Production-ready approach

A production-ready approach uses a consistent parseable citation format validates every citation programmatically and applies attribution across every response.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a citation number that does not correspond to any included document. That is attribution hallucination. A subtler bug is a valid number on the wrong claim. Only quote checking or a judge model catches that one. Another frequent bug is ids that shift between retrieval and display because the chunks were re-sorted after numbering.

### 13.2 Debugging techniques

When a citation appears invalid verify whether it maps to a real document number and treat this as a signal to review the attribution instruction's clarity.

### 13.3 Monitoring

Monitor the rate of invalid or missing citations over time treating a rising rate as a real reliability concern worth investigating.

### 13.4 Logging

Log the mapping between citation numbers and actual source documents for every response supporting thorough attribution audits.

### 13.5 Security

Validate citations programmatically before displaying them since an invalid citation presented as valid undermines the trust attribution is meant to build.

### 13.6 Cost optimization

Source attribution adds only a small fixed amount of extra tokens relative to the significant trust and verifiability benefit it provides.

---

## 14. Summary

### 14.1 Key takeaways

- Source attribution tags each claim in a synthesized answer with a reference to its supporting document.
- It makes an answer genuinely verifiable essential for high-trust high-stakes applications.
- Citations should always be validated programmatically to catch misattribution.

### 14.2 Important points to remember

- Use a consistent parseable citation format.
- Validate every citation against the actual retrieved documents.
- The next module covers Agent Prompting starting with planning prompts.

### 14.3 Quick revision

Source attribution tags each claim with a reference to its supporting document making a synthesized answer genuinely verifiable and trustworthy. This completes the RAG Prompting module. The next module covers Agent Prompting starting with planning prompts.

