# Citation Accuracy

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/citation-accuracy

Groundedness covered in the previous lesson checked whether a claim is supported by context somewhere. This lesson covers Citation Accuracy a more specific check for systems that explicitly cite sources: whether the cited source actually matches the claim it is attached to.

![An answer citing source number three for a specific claim citation accuracy checking whether source three actually supports that specific claim a citation that genuinely points to the right place not just a random reference](../images/citation-accuracy/1785963421995-455883934.png)

*This is exactly what citation accuracy checks: whether an explicit citation genuinely points to the right supporting evidence not just any reference.*

---

## 1. Introduction

### 1.1 What is it?

Citation Accuracy checks whether each explicit source citation attached to a claim really points to a source that supports that claim. It is measured with two numbers. Citation recall asks how many cited sentences are actually supported by the sources they cite. Citation precision asks how many of the individual citations are correct and needed.

### 1.2 Why does it exist?

Groundedness covered in the previous lesson checks whether a claim is supported by context somewhere. Citation Accuracy exists for systems that go further explicitly citing a specific source checking whether that specific citation is actually correct.

### 1.3 Why should you learn it?

This builds directly on Groundedness covered in the previous lesson and Source Attribution covered earlier adding an even more specific check for systems that cite sources explicitly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A research paper citing the wrong reference number for a specific claim misleads any reader who actually checks that source even if the claim itself happens to be true elsewhere. Citation accuracy checks a RAG system's answer for that same kind of precise correct sourcing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's research assistant tool cited a specific document for each claim but a review found several citations pointed to the wrong source entirely even though the claims themselves were often accurate elsewhere. Measuring citation accuracy specifically caught this real misleading pattern.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Groundedness covered in the previous lesson checks whether a claim is supported somewhere. Citation Accuracy is needed specifically when a system claims a particular source supports a claim checking that specific pointer is actually correct.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Citation | An explicit marker such as [2] that points a claim to a specific source |
| Citation match | The cited source really contains the information the claim states |
| Mismatched citation | A citation pointing to a real source that does not support the claim |
| Invalid citation | A citation pointing to a source id that was never provided |
| Citation recall | Cited sentences that are fully supported by their citations divided by all sentences that need a citation |
| Citation precision | Correct citations divided by all citations produced |

### 3.2 Fundamental principles

Groundedness covered in the previous lesson checks whether a claim is supported by the context somewhere. Citation Accuracy checks the specific pointer. An answer can be fully grounded and still cite the wrong source: the fact is in source 1 but the model wrote [2]. The citation recall and citation precision pair was popularised by the ALCE benchmark from Princeton researchers in 2023 and most citation evaluations still follow that idea.

![Groundedness covered in the previous lesson checking whether a claim is supported by context somewhere compared with Citation Accuracy checking whether the specific cited source actually matches the right evidence](../images/citation-accuracy/1785963424115-774790923.png)

*This comparison shows exactly how citation accuracy adds a more specific check on top of groundedness for systems that cite explicit sources.*

### 3.3 Important components

- The citation itself an explicit pointer from a claim to a specific source.
- The citation match check confirming the source genuinely contains the claimed content.
- A mismatched citation flagged when the pointer is wrong.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A generated answer cites a specific source for a claim.
> - The cited source is checked against the actual content of that source.
> - A genuine match between the claim and its cited source is confirmed.
> - A citation accuracy score reflects whether citations actually point to the right evidence.

### 4.2 Internal processing

First the answer is split into sentences and the citation markers in each sentence are parsed into source ids. Any id that does not exist is flagged straight away as an invalid citation. For valid ids the text of each cited source is fetched and compared with the sentence using the same kind of verifier used for groundedness: an NLI model or an LLM judge. A sentence counts towards recall when its citations together support it. Each citation counts towards precision only when it actually backs the sentence it is attached to.

![A generated answer citing a specific source for a claim the cited source checked against the actual content of that source a genuine match between the claim and its cited source confirmed a citation accuracy score reflecting whether citations actually point to the right evidence](../images/citation-accuracy/1785963426128-970682060.png)

*This flow is exactly the practical process behind checking whether an explicit citation genuinely points to correct supporting evidence.*

### 4.3 Data flow

The inputs are the generated answer with its markers and the list of sources the model was shown with their ids. A parser turns the answer into pairs of sentence and cited ids. A lookup step fetches each cited source by id. The verifier returns a verdict per citation. Verdicts roll up into citation recall and citation precision for the answer and the full table of sentence and citation and verdict is logged for review.

![Why citation accuracy matters when a system provides sources including a wrong citation being able to mislead a user who trusts and checks the source directly building directly on Groundedness covered in the previous lesson at an even more specific level and being especially critical for research legal or academic-style RAG applications](../images/citation-accuracy/1785963427760-635656430.png)

*Recognizing these benefits together is exactly why citation accuracy matters for any system that explicitly cites its sources.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG system providing explicit source citations alongside its answer has each citation checked against the actual content of the source it points to. A mismatched citation pointing to the wrong source is flagged directly producing a score confirming whether users can actually trust the provided sources.

![A RAG system providing explicit source citations alongside its answer each citation checked against the actual content of the source it points to a mismatched citation pointing to the wrong source flagged directly a citation accuracy score confirming whether users can actually trust the provided sources](../images/citation-accuracy/1785963429521-834122605.png)

*This end-to-end view is exactly how citation accuracy confirms whether users can genuinely trust the sources a RAG system provides.*

### 5.2 Component interaction

- The next lesson covers Hallucination Rate measuring how often a system produces genuinely fabricated content.
- This builds directly on Groundedness covered in the previous lesson and Source Attribution covered earlier.
- It also relates to Citation Verification covered later in Hallucination and Reliability checking a related but broader concern.

### 5.3 Scalability considerations

An LLM judge covered earlier can check citation accuracy at scale comparing each cited source against its associated claim automatically.

### 5.4 Where it fits in production

Citation accuracy matters most for research legal or academic-style RAG applications where a user genuinely relies on and checks the provided citations.

---

## 6. Examples

### 6.1 Beginner example

The simplest citation check needs no model at all. Parse every marker and confirm that it points to a source the model was actually given. Invalid ids are surprisingly common when the prompt numbers sources one way and the answer template numbers them another way.

```python
import re

sources = {
    1: "Returns are accepted within 30 days of delivery.",
    2: "Standard shipping takes 3 to 5 business days.",
}
answer = "You can return an item within 30 days [1]. Delivery takes 3 to 5 business days [3]."

cited = [int(n) for n in re.findall(r"\[(\d+)\]", answer)]
for n in cited:
    status = "valid" if n in sources else "points to no source"
    print(f"[{n}] {status}")

# Output:
# [1] valid
# [3] points to no source
```

### 6.2 Intermediate example

When you audit many answers record which source each mismatched claim really came from. If most wrong citations are off by exactly one the model is not hallucinating sources. Your prompt or your numbering code has an off by one bug.

```python
from collections import Counter

audit = [
    {"cited": 2, "true_source": 1},
    {"cited": 3, "true_source": 2},
    {"cited": 1, "true_source": 1},
    {"cited": 4, "true_source": 3},
    {"cited": 2, "true_source": 2},
    {"cited": 5, "true_source": 4},
]

offsets = Counter(row["cited"] - row["true_source"] for row in audit)
mismatches = sum(count for offset, count in offsets.items() if offset != 0)
print("Citation accuracy:", round(1 - mismatches / len(audit), 2))
for offset, count in sorted(offsets.items()):
    print(f"offset {offset:+d}: {count} citations")

# Output:
# Citation accuracy: 0.33
# offset +0: 2 citations
# offset +1: 4 citations
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research tool audits citation accuracy across its generated answers regularly since a user relying on a wrong citation could make a real consequential mistake in their own work.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete citation checker. It parses [n] markers per sentence and checks each cited source with a word coverage rule plus an exact number match. It then reports citation recall and citation precision.

```python
import re

STOP = {"a", "an", "the", "is", "are", "of", "to", "in", "on", "for", "with", "and", "or", "you", "your", "can", "be"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def numbers(text):
    return set(re.findall(r"\d+", text))


def supports(source_text, claim, threshold=0.6):
    claim_words = words(claim)
    cover = len(claim_words & words(source_text)) / len(claim_words)
    return cover >= threshold and numbers(claim) <= numbers(source_text)


def split_cited_sentences(answer):
    sentences = re.split(r"(?<=[.!?])\s+", answer.strip())
    result = []
    for sentence in sentences:
        ids = [int(n) for n in re.findall(r"\[(\d+)\]", sentence)]
        claim = re.sub(r"\s*\[\d+\]", "", sentence).strip()
        result.append((claim, ids))
    return result


def citation_accuracy(answer, sources):
    supported_sentences = 0
    correct_citations = 0
    total_citations = 0
    report = []
    for claim, ids in split_cited_sentences(answer):
        verdicts = {n: n in sources and supports(sources[n], claim) for n in ids}
        total_citations += len(ids)
        correct_citations += sum(verdicts.values())
        if any(verdicts.values()):
            supported_sentences += 1
        report.append((claim, verdicts))
    sentence_count = len(report)
    return {
        "citation_recall": round(supported_sentences / sentence_count, 2),
        "citation_precision": round(correct_citations / total_citations, 2) if total_citations else 0.0,
        "report": report,
    }


if __name__ == "__main__":
    sources = {
        1: "Returns are accepted within 30 days of delivery.",
        2: "Standard shipping takes 3 to 5 business days.",
        3: "Refunds are credited to the original payment method within 7 working days.",
    }
    answer = (
        "Returns are accepted within 30 days of delivery [1]. "
        "Refunds are credited within 7 working days [2]. "
        "Standard shipping takes 3 to 5 business days [2][3]. "
        "Gift cards cannot be refunded."
    )
    result = citation_accuracy(answer, sources)
    for claim, verdicts in result["report"]:
        print(verdicts or "no citation", "|", claim)
    print("Citation recall:", result["citation_recall"])
    print("Citation precision:", result["citation_precision"])

# Output:
# {1: True} | Returns are accepted within 30 days of delivery.
# {2: False} | Refunds are credited within 7 working days.
# {2: True, 3: False} | Standard shipping takes 3 to 5 business days.
# no citation | Gift cards cannot be refunded.
# Citation recall: 0.5
# Citation precision: 0.5
```

### 7.2 Code explanation

- split_cited_sentences pairs every sentence with the source ids cited in it and strips the markers from the claim text.
- supports is a simple verifier. It needs most of the claim's content words in the source and every number in the claim to appear there.
- The refund sentence is true but cites source 2 about shipping so that citation is mismatched. Groundedness alone would have passed it.
- The shipping sentence cites [2] and [3]. Source 2 supports it and source 3 does not so the sentence still counts for recall while the extra citation lowers precision.
- The gift card sentence has no citation at all so it lowers recall. A real system would swap supports for an NLI model or an LLM judge to handle paraphrases.

### 7.3 Best coding practices

- Check each citation individually against the sentence it is attached to not the source document as a whole.
- Validate citation ids before anything else because invalid ids are cheap to catch and usually point to a pipeline bug.
- Use semantic matching to correctly credit a citation phrased differently but still accurate.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The ALCE benchmark code released by its authors computes citation recall and citation precision with an NLI model.
- Ragas and DeepEval provide LLM judge metrics that can be adapted to check a claim against one specific cited chunk.
- LLM judge prompts covered earlier are the typical mechanism for semantic citation matching at scale.

### 8.2 Frameworks

Source Attribution covered earlier provides the underlying citation mechanism this evaluation checks for accuracy.

### 8.3 Tools

Evaluation Datasets covered earlier can include claim-citation pairs specifically for this check.

### 8.4 When to use each

Use Citation Accuracy specifically for systems providing explicit source citations and Groundedness covered in the previous lesson more broadly for any RAG system.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A wrong citation can mislead a user who trusts and checks the source directly.
- It builds directly on Groundedness covered in the previous lesson at an even more specific level.

### 9.2 Drawbacks

- Checking every citation individually against its source adds real evaluation overhead.
- A semantically correct but loosely worded citation can be mistakenly flagged by a naive exact-match check.

### 9.3 Trade-offs

Citation accuracy checking trades some added evaluation cost for genuine trust in a system's explicit sourcing.

### 9.4 Common mistakes

- Trusting a citation exists without ever verifying it actually points to the correct supporting content.
- Using an overly strict exact-match check missing a correctly cited but differently worded source.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice audits citation accuracy specifically for research legal or academic-style applications where citations are genuinely relied upon.

### 10.2 Optimization techniques

Use semantic matching for citation checking correctly crediting a differently worded but genuinely accurate citation.

### 10.3 Performance recommendations

Flag and investigate every mismatched citation since a user genuinely relying on it could be misled.

---

## 11. Real Company Usage

### 11.1 ALCE benchmark

ALCE from Princeton researchers (2023) was one of the first benchmarks for LLM answers with citations. It scores answers on fluency and correctness and on citation quality using citation recall and citation precision checked by an NLI model.

### 11.2 Anthropic Citations

Anthropic's Claude API has a citations option for documents passed in the request. Each cited claim comes back with the exact cited text and its location in the source document so the pointer always refers to text that really exists. Teams still check whether that cited text supports the claim.

### 11.3 Cohere grounded generation

Cohere's chat API accepts a list of documents and returns citations that link spans of the answer to the ids of the documents that support them. That output is exactly the sentence and source pairing this lesson's checks consume.

### 11.4 Legal research tools

A 2024 Stanford study of leading AI legal research tools found that they still produced hallucinated or misgrounded answers on more than one in six queries. A misgrounded answer cites a real source that does not support the claim. That is precisely the failure citation accuracy measures and it is why legal products audit citations before release.

### 11.5 Production architecture

A typical production architecture audits citation accuracy regularly for any system providing explicit sources especially in research legal or academic contexts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a citation accuracy audit for a research-assistant-style RAG feature.

### 12.2 Step-by-step implementation

1. Gather a sample of generated answers with explicit source citations.
2. Check each citation against the actual content of its cited source.
3. Identify any mismatched citations and describe why they might have occurred.
4. Describe how you would fix the underlying citation generation process.

### 12.3 Production-ready approach

A production-ready approach audits citation accuracy regularly uses semantic matching and investigates every mismatched citation found.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model attaching a plausible-looking but incorrect citation number to a claim especially when multiple sources are provided together.

### 13.2 Debugging techniques

When a citation mismatch is found review whether the underlying prompt clearly associates each source with its identifying number or label.

### 13.3 Monitoring

Monitor citation accuracy continuously for any system providing explicit sources.

### 13.4 Logging

Log every claim alongside its cited source and match verdict supporting later audit.

### 13.5 Security

Treat a systematic citation mismatch pattern as a real trust and credibility risk not just a minor quality issue.

### 13.6 Cost optimization

Catching a citation mismatch early prevents the reputational cost of a user discovering it independently.

---

## 14. Summary

### 14.1 Key takeaways

- Citation Accuracy checks whether an explicit cited source actually matches its associated claim.
- A wrong citation can mislead a user who trusts and checks the source directly.
- It builds directly on Groundedness covered in the previous lesson at a more specific level.

### 14.2 Important points to remember

- Check each citation individually against its specific claimed content.
- Use semantic matching to correctly credit a differently worded but accurate citation.
- The next lesson covers Hallucination Rate measuring how often a system produces genuinely fabricated content.

### 14.3 Quick revision

Citation Accuracy checks whether an explicit cited source actually matches its associated claim ensuring users can genuinely trust the sources a RAG system provides. The next lesson covers Hallucination Rate measuring how often a system produces genuinely fabricated content.

