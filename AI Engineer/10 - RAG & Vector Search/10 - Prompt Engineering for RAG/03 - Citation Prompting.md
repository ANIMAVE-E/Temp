# Citation Prompting

*AI Engineer › RAG & Vector Search › Prompt Engineering for RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/citation-prompting

The previous lesson covered retrieval prompting which places retrieved documents into the prompt with clear labels. This lesson covers citation prompting. You instruct the model to reference exactly which source supports each part of its answer.

![A model instructed to cite sources linking claims back to retrieved documents making the answer verifiable](../images/citation-prompting/1785845135357-718048724.png)

*This is exactly what citation prompting does: it asks the model to link its claims back to the sources that support them.*

---

## 1. Introduction

### 1.1 What is it?

Citation prompting instructs a language model to reference the specific source of each claim in its answer using labels assigned to the retrieved context.

### 1.2 Why does it exist?

Citation prompting exists because users often need to verify where an answer's facts came from especially in domains where accuracy and trust matter greatly.

### 1.3 Why should you learn it?

Citation prompting builds user trust and makes RAG answers verifiable. It also gives your team a way to measure quality. If a cited source does not contain the claim you have caught a hallucination automatically.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-written research paper cites a specific source next to each claim letting readers verify facts rather than simply trusting the author's word. Citation prompting asks a language model to do this same thing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user receives an answer from a RAG system but has no way to verify which document actually supports it. Citation prompting solves this by having the model reference the specific source for each claim.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without citation prompting users would need to trust a RAG system's answers without any easy way to verify their accuracy against the original source material.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Citation prompting | Instructing a model to reference the source of each claim in its answer |
| Source ID | A label uniquely identifying a specific piece of retrieved context such as [Source 2] |
| Inline citation | A source marker placed right after the sentence it supports |
| Fabricated citation | A citation that points to a source which does not contain the claim or does not exist |
| Native citations | A provider feature where the API itself returns the exact quoted span for each claim |
| Verifiable answer | An answer that can be checked against its cited original source |

### 3.2 Fundamental principles

For a given question the model answers using labelled sources and adds a marker after each claim. For example: Refunds reach your account in 5 to 7 business days [Source 2]. The marker tells the reader and your code exactly where that fact came from.

A citation instruction does not guarantee a correct citation. The model generates the marker as ordinary text just like the rest of the answer. It can attach the right ID to a wrong claim or cite a source that only looks related. This is why serious systems pair citation prompting with an automatic check that each cited source really contains the claim.

![A question having the model answer using labeled sources producing refunds take 30 days source 2](../images/citation-prompting/1785793396173-655605143.png)

*This explicit source reference is exactly what citation prompting accomplishes making the answer verifiable against its origin.*

### 3.3 Important components

- Labelled context from the previous lesson on retrieval prompting providing source IDs to cite.
- A citation instruction telling the model the exact citation format and when to cite.
- A fallback rule for questions the sources cannot answer.
- A citation check in code that rejects or flags unsupported citations before the answer reaches the user.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Label each piece of retrieved context with a unique source ID as covered in the previous lesson.
> - Add an explicit citation instruction requiring the model to reference source IDs.
> - Have the model generate its answer including citations for each claim.
> - Check the citations in code and then present the answer with clickable sources.

### 4.2 Internal processing

A citation instruction typically tells the model to cite the source ID for each claim and to avoid citing claims not actually found in the context. Good instructions also fix the exact format so code can parse it. They say where the marker goes (after the sentence) and how to cite two sources at once.

![A citation instruction including cite the source ID for each claim and do not cite claims not in context](../images/citation-prompting/1785793397587-337259759.png)

*Both of these instructions together are exactly what produces reliable honest citations rather than fabricated or misleading ones.*

### 4.3 Data flow

An answer without citations is hard to verify against its original source. An answer with citations is easy to verify against the original source.

![An answer without citations being hard to verify and an answer with citations being easy to verify against the original source](../images/citation-prompting/1785793399224-333118039.png)

*This verifiability is exactly the trust-building benefit that makes citation prompting valuable in production RAG systems.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Citation prompting depends directly on the source labelling from the previous lesson on retrieval prompting. Without those labels there would be nothing to cite.

![Source labeling covered in the previous lesson being depended on by citation prompting](../images/citation-prompting/1785793400714-780799004.png)

*This dependency shows why retrieval prompting and citation prompting need to be designed together and not separately.*

### 5.2 Component interaction

- Citation prompting relies directly on the source labelling introduced in the previous lesson on retrieval prompting.
- It adds a citation rule to the system instructions covered in the System Prompt Design module.
- Few shot prompting from the Prompting Fundamentals module can reinforce a consistent citation format through example answers.
- The next lesson covers grounding techniques which keep the answer itself inside the retrieved context.

### 5.3 Scalability considerations

Citation prompting adds little overhead. The labels and instruction cost only a few dozen tokens. The citation check runs in code in milliseconds so it can run on every answer and not just on samples.

### 5.4 Where it fits in production

Citation prompting fits especially well into production RAG systems in domains like legal medical or enterprise search where answer verifiability matters greatly.

---

## 6. Examples

### 6.1 Beginner example

Add a citation instruction and ask the same question five times. Count how often every sentence carries a source ID in the exact format. If the format drifts add one short example answer to the prompt.

### 6.2 Intermediate example

Some providers return citations natively so you do not have to parse markers from text. Anthropic's Messages API accepts a document content block with citations enabled and returns the exact cited text for each claim. The sketch below uses the Anthropic Python SDK and needs an API key. The Anthropic APIs module later in this category covers the SDK in detail.

```python
import anthropic

client = anthropic.Anthropic()

policy = (
    "Customers can return products within 30 days of delivery. "
    "Approved refunds reach the original payment method within 5 to 7 business days."
)

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=512,
    messages=[
        {
            "role": "user",
            "content": [
                {
                    "type": "document",
                    "source": {"type": "text", "media_type": "text/plain", "data": policy},
                    "title": "Refund policy",
                    "citations": {"enabled": True},
                },
                {"type": "text", "text": "How long do refunds take?"},
            ],
        }
    ],
)

for block in response.content:
    if block.type == "text":
        print(block.text)
        for citation in block.citations or []:
            print("   cited:", citation.cited_text)
```

Native citations point to the exact span of the document. This is harder for the model to fake than a free text [Source 2] marker. OpenAI's file search tool similarly returns file citation annotations and Gemini's grounding with Google Search returns grounding metadata linking text to web sources.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Legal and medical RAG applications commonly require citations since users in these domains must verify every claim against its original source before relying on it. A legal research tool typically shows each cited passage next to the answer and refuses to answer when no source supports the claim.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example. It builds a citation prompt and then checks a model answer. The answer is hard coded so the file runs without an API key. It contains one fabricated citation and one uncited claim on purpose.

```python
import re

CITATION_INSTRUCTION = """Answer using only the sources below.
After every sentence add the ID of the source that supports it in this format: [Source 2].
If two sources support a sentence cite both like this: [Source 1][Source 3].
Never cite a source that does not contain the fact.
If no source answers the question reply: I could not find this in the provided sources."""

SOURCES = {
    1: "Customers can return products within 30 days of delivery.",
    2: "Approved refunds reach the original payment method within 5 to 7 business days.",
    3: "Refunds for cash on delivery orders are sent to the customer's bank account.",
}


def build_citation_prompt(question, sources):
    context = "\n".join(f"[Source {sid}] {text}" for sid, text in sources.items())
    return f"{CITATION_INSTRUCTION}\n\nSources:\n{context}\n\nQuestion: {question}"


def check_citations(answer, sources):
    problems = []
    for sentence in re.split(r"(?<=[.\]])\s+(?=[A-Z])", answer.strip()):
        cited = [int(n) for n in re.findall(r"\[Source (\d+)\]", sentence)]
        claim = re.sub(r"\[Source \d+\]", "", sentence).strip()
        if not cited:
            problems.append(f"No citation: {claim}")
        for sid in cited:
            if sid not in sources:
                problems.append(f"Unknown source {sid}: {claim}")
            else:
                numbers = set(re.findall(r"\d+", claim))
                if not numbers <= set(re.findall(r"\d+", sources[sid])):
                    problems.append(f"Source {sid} does not contain {sorted(numbers)}: {claim}")
    return problems


if __name__ == "__main__":
    print(build_citation_prompt("How long do refunds take?", SOURCES))
    model_answer = (
        "You can return a product within 30 days of delivery. [Source 1] "
        "Refunds reach your original payment method in 5 to 7 business days. [Source 2] "
        "Cash on delivery refunds take 10 days. [Source 3] "
        "Gift cards are refunded instantly."
    )
    print("\nCitation check:")
    for problem in check_citations(model_answer, SOURCES) or ["All citations look valid"]:
        print("-", problem)
```

Output:

```text
Answer using only the sources below.
After every sentence add the ID of the source that supports it in this format: [Source 2].
If two sources support a sentence cite both like this: [Source 1][Source 3].
Never cite a source that does not contain the fact.
If no source answers the question reply: I could not find this in the provided sources.

Sources:
[Source 1] Customers can return products within 30 days of delivery.
[Source 2] Approved refunds reach the original payment method within 5 to 7 business days.
[Source 3] Refunds for cash on delivery orders are sent to the customer's bank account.

Question: How long do refunds take?

Citation check:
- Source 3 does not contain ['10']: Cash on delivery refunds take 10 days.
- No citation: Gift cards are refunded instantly.
```

### 7.2 Code explanation

- CITATION_INSTRUCTION fixes the exact marker format and the rules for multiple sources and missing answers.
- build_citation_prompt puts each source on its own line with its ID so the model can refer to it.
- check_citations splits the answer into sentences and flags sentences with no citation and IDs that do not exist.
- It also checks a cheap but useful signal. Every number in the claim must appear in the cited source. The made up 10 days claim fails this check.
- Production systems often replace the number check with an embedding similarity or an LLM judge that asks whether the source supports the sentence.

### 7.3 Best coding practices

- Check every answer's citations in code rather than only a manual sample.
- Use a consistent machine readable citation format so the UI can turn markers into clickable links.
- Keep source IDs stable for the whole request so the same ID always means the same chunk.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex provide source tracking. LlamaIndex has a CitationQueryEngine that splits sources into numbered chunks and asks for inline citations.
- Provider features such as Anthropic citations and OpenAI file search annotations and Gemini grounding metadata return citations directly from the API.

### 8.2 Frameworks

RAG frameworks such as LlamaIndex and Haystack let you plug in a citation prompt template and return source nodes with each answer so you can render them in the UI.

### 8.3 Tools

Evaluation tools such as Ragas measure faithfulness which is how well the answer is supported by the retrieved context. A low faithfulness score often points to fabricated citations.

### 8.4 When to use each

Use citation prompting whenever answer verifiability matters especially in domains where users need to trust and check the source of information.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes answers verifiable letting users check claims against original sources.
- Builds user trust in a RAG system's output.

### 9.2 Drawbacks

- A model can occasionally fabricate a citation referencing a source that does not actually support the claim.
- Adds some complexity to prompt design and answer formatting.

### 9.3 Trade-offs

Citation prompting adds verifiability at the cost of slightly more complex prompt design and the need to occasionally verify citation accuracy.

### 9.4 Common mistakes

- Trusting citations blindly without ever verifying whether they actually match the referenced source.
- Not clearly instructing the model to avoid citing claims that are not actually supported by the context.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice includes explicit citation instructions and periodically audits citation accuracy against source content.

### 10.2 Optimization techniques

Add one short example answer that shows the exact citation format. Few shot examples from the Prompting Fundamentals module make the format far more consistent than instructions alone.

### 10.3 Performance recommendations

Periodically sample and verify a portion of generated citations catching cases where the model fabricates unsupported references.

---

## 11. Real Company Usage

### 11.1 Google

Google's AI Overviews show links to the web pages used next to the generated answer.

### 11.2 OpenAI

ChatGPT search shows inline source links in its answers and OpenAI's file search tool returns file citation annotations to developers.

### 11.3 Anthropic

Anthropic's API offers a Citations feature that returns the exact sentences from provided documents that support each claim.

### 11.4 Perplexity

Perplexity answers every question with numbered inline citations linking to the web pages it retrieved.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases returns citations with each generated response showing which retrieved chunks were used.

### 11.6 Microsoft

Microsoft Copilot in Bing shows numbered citations and links to the web pages behind each answer.

### 11.7 Production architecture

A typical production RAG system in a high-stakes domain includes citation prompting as a standard verified part of its answer generation process.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a citation prompting system and verify how accurately the model cites its sources.

### 12.2 Step-by-step implementation

1. Label a small set of retrieved documents with unique source IDs.
2. Add a citation instruction to the system prompt.
3. Generate answers for a set of test questions and check that citations are included.
4. Manually verify a sample of citations against their referenced sources for accuracy.

### 12.3 Production-ready approach

A production-ready approach periodically audits citation accuracy and refines the citation instruction based on observed issues.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a citation that points to the wrong source. It often happens when source IDs are renumbered between retrieval and display. Another is a parser that misses citations because the model wrote (Source 2) or [2] instead of the agreed format.

### 13.2 Debugging techniques

If citations look unreliable check the exact wording of the citation instruction and test with clearer more explicit rules.

### 13.3 Monitoring

Monitor citation accuracy over time through periodic sampling and verification.

### 13.4 Logging

Log both the generated answer and its citations together making it easier to audit accuracy after the fact.

### 13.5 Security

Ensure citations only reference sources the user is authorized to see respecting the same access control as the underlying retrieval.

### 13.6 Cost optimization

Citation instructions add minimal token overhead relative to the significant trust and verifiability benefit they provide.

---

## 14. Summary

### 14.1 Key takeaways

- Citation prompting instructs a model to reference the source of each claim in its answer.
- It relies on the source labeling covered in the previous lesson on context injection.
- It builds trust by making RAG answers verifiable against original sources.

### 14.2 Important points to remember

- Check citation accuracy automatically since models can fabricate references.
- Combine citation instructions with clear source labelling for reliable results.
- The next lesson covers grounding techniques keeping the answer itself inside the retrieved context.

### 14.3 Quick revision

Citation prompting instructs a model to reference the specific source of each claim. It builds trust by making answers verifiable and relies on the source labelling from the previous lesson. Always check citations in code. The next lesson covers grounding techniques which keep the model's answer inside the retrieved context.

