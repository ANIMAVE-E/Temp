# Extrinsic Hallucinations

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/extrinsic-hallucinations

Intrinsic Hallucinations covered in the previous lesson contradicted the given source. This lesson covers Extrinsic Hallucinations. Here the response adds a detail that the source never mentions at all so the source can neither confirm it nor deny it.

![A response adding a detail the source material never actually mentioned extrinsic hallucinations being this unverifiable added-content category the added detail flagged since its truth cannot be confirmed from the source](../images/extrinsic-hallucinations/1785972578484-957780732.png)

*This is exactly what an extrinsic hallucination is: adding content the source material never actually mentioned making it unverifiable.*

---

## 1. Introduction

### 1.1 What is it?

An extrinsic hallucination is content in a grounded response that cannot be verified from the source the model was given. The source says orders grew. The summary says orders grew by 40 percent. Nothing in the source contradicts 40 percent but nothing supports it either.

One point surprises most learners. Extrinsic content can be true in the real world and still count as a hallucination for the task. Maynez and colleagues (2020) found that some extrinsic additions in news summaries were factually correct background knowledge. In a grounded product the rule is usually stricter: if the source does not say it then the answer should not say it.

### 1.2 Why does it exist?

Models are trained to produce fluent and complete looking text. When the source is thin the model fills gaps from its training data: a plausible statistic or a typical next step or a common policy. Fine tuning on datasets whose reference summaries themselves contain outside facts teaches the same habit. Retrieval that misses the right passage also pushes the model to answer from memory.

### 1.3 Why should you learn it?

Extrinsic additions are harder to spot than contradictions because nothing conflicts. A reader sees a confident specific number and assumes it came from the document. In legal and finance and health products that assumption causes real harm. The lawyers in Mata v. Avianca (2023) were sanctioned after filing a brief that cited court cases ChatGPT had invented. Those cases existed in no source at all.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A witness who adds a plausible-sounding detail to their testimony that they did not actually see happen is not necessarily contradicting the facts just adding something unverifiable. Extrinsic hallucinations are that same kind of added unverifiable detail from a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's document summarization tool sometimes added plausible-sounding statistics that were not actually present in the source document. These extrinsic hallucinations were harder to catch than outright contradictions since nothing in the summary technically conflicted with the source.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Intrinsic Hallucinations covered in the previous lesson catch direct contradictions. Extrinsic Hallucinations are needed to catch the subtler related problem of unsupported additions that never contradict anything but still are not actually grounded in the source.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Unsupported claim | A statement the source neither supports nor contradicts |
| Neutral (in NLI) | The label an NLI model gives when the premise does not decide the claim |
| Groundedness check | Verifying that every claim traces back to the given source |
| Plausible addition | A detail that sounds reasonable but has no support in the source |
| World knowledge | Facts the model learned in training and not from the given source |

### 3.2 Fundamental principles

Intrinsic Hallucinations covered in the previous lesson conflict with the source. Extrinsic Hallucinations add content the source never mentions. In NLI terms intrinsic claims come out as contradiction and extrinsic claims come out as neutral.

![Intrinsic Hallucinations covered in the previous lesson directly contradicting the source compared with Extrinsic Hallucinations adding content the source never mentioned at all](../images/extrinsic-hallucinations/1785972580800-966253979.png)

*This comparison shows exactly how extrinsic hallucinations differ from the direct contradictions covered in the previous lesson.*

Your product must decide a policy for neutral claims. A strict policy treats every unsupported claim as an error. This suits contract summaries and support bots. A relaxed policy allows harmless background such as "Pune is in Maharashtra" but never allows new numbers or names or dates or promises. Write the policy down because it decides what your checker flags.

### 3.3 Important components

- Claim extraction: split the response into atomic claims.
- Evidence search: find the source passages that could support each claim.
- Support judgement: supported or contradicted or not in source.
- A policy: which unsupported claims are allowed and which must be removed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model generates a response from the provided source material.
> - The response is split into atomic claims.
> - For each claim the checker searches the source for supporting evidence.
> - Claims with evidence pass. Claims with no evidence are marked not in source.
> - The policy decides what happens next: remove the claim or regenerate or add a caution or send for review.

### 4.2 Internal processing

The hard part is telling a genuine inference from an invention. "Orders grew after the redesign" supports "the redesign was followed by growth". It does not support "the redesign caused 40 percent growth". Checkers handle this by asking whether the source entails the claim and not whether the words overlap.

![A response gets generated based on provided source material every claim in the response getting checked against what the source actually contains checking if the source material actually mentions this specific claim the claim being grounded and verifiable from the source if yes mentioned an extrinsic hallucination getting flagged as unverifiable if no never mentioned](../images/extrinsic-hallucinations/1785972582541-809376574.png)

*This flow is exactly the practical process behind catching a response that adds unsupported unverifiable content.*

### 4.3 Data flow

New numbers and names and dates are the strongest warning signs. A claim that contains a number the source never contains is almost always extrinsic. That cheap test runs first and the remaining claims go to an entailment model or LLM judge.

Extrinsic checks complete the coverage started by intrinsic checks. Together they answer one question for every claim: is this exactly what the source says?

![Why catching extrinsic hallucinations matters despite no direct contradiction including an added unverifiable detail still misleading even without contradicting anything being often subtler and harder to notice than an obvious contradiction and complementing Intrinsic Hallucinations covered in the previous lesson for complete coverage](../images/extrinsic-hallucinations/1785972584364-751608487.png)

*Recognizing these benefits together is exactly why extrinsic hallucination detection completes the coverage started by intrinsic checks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A generated response and its source material both enter the verification layer and every individual claim gets checked for presence in the source material. Unverifiable claims with no source support get flagged as extrinsic and fully grounded source-supported responses reach the real user.

![A generated response and its source material both entering the verification layer every individual claim getting checked for presence in the source material unverifiable claims with no source support getting flagged as extrinsic fully grounded source-supported responses reaching the real user](../images/extrinsic-hallucinations/1785972586066-997117631.png)

*This end-to-end view is exactly how a system verifies every claim traces back to actual source support.*

### 5.2 Component interaction

- Intrinsic Hallucinations covered in the previous lesson catch the contradicted claims. This lesson catches the neutral ones.
- Grounded Generation covered later reduces extrinsic additions at generation time.
- Citation Verification covered later checks that a cited passage really supports the sentence that cites it.
- The next lesson covers Reliability which looks at how consistently a system behaves across many runs.

### 5.3 Scalability considerations

Claim by claim checking multiplies cost by the number of claims. Keep it affordable by checking every claim that has a number or name or date or obligation and sampling the rest. Batch claims from one response into a single judge call where your judge supports it.

### 5.4 Where it fits in production

Extrinsic checks run in the same output guardrail as intrinsic checks. Most tools such as RAGAS faithfulness and Bedrock contextual grounding report both kinds together as one grounding score. Keep the per claim labels anyway because the fix differs: a contradicted claim needs correcting while an unsupported claim usually needs removing.

---

## 6. Examples

### 6.1 Beginner example

Source: "Acme Foods opened 12 new stores in Pune this quarter." Summary: "Acme Foods opened 12 new stores in Pune this quarter and plans to expand into Bengaluru next year." The Bengaluru plan appears nowhere in the source. It may even be true but a reader of this summary cannot know that so it is an extrinsic hallucination.

### 6.2 Intermediate example

An LLM judge can split a summary into claims and label each one against the source. This sketch uses the OpenAI Responses API with a Pydantic schema so the output is structured. It needs an API key. Swap in any model your account has.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel


class ClaimVerdict(BaseModel):
    claim: str
    verdict: Literal["supported", "contradicted", "not_in_source"]
    evidence: str


class Report(BaseModel):
    claims: list[ClaimVerdict]


client = OpenAI()
source = "Acme Foods opened 12 new stores in Pune this quarter. Online orders grew after the app redesign."
summary = "Acme Foods opened 12 new stores in Pune. Online orders grew by 40 percent. The CEO plans to expand into Bengaluru."

response = client.responses.parse(
    model="gpt-5-mini",
    instructions=(
        "Split the summary into atomic claims. For each claim decide using ONLY the source: "
        "supported, contradicted or not_in_source. Quote the source sentence as evidence or leave it empty."
    ),
    input=f"SOURCE:\n{source}\n\nSUMMARY:\n{summary}",
    text_format=Report,
)
for c in response.output_parsed.claims:
    print(c.verdict, "|", c.claim)
```

The judge should mark the store opening as supported and the 40 percent figure and the Bengaluru plan as not_in_source. Always test a judge on a few hand labelled examples before trusting it because judges can be lenient with plausible additions.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's internal research assistant summarises analyst reports. Early summaries sometimes added growth percentages and target prices that were not in the report. The team added a rule that every number in a summary must appear in the source and an LLM judge for the remaining claims. Unsupported claims are removed and the summary shows a note that it covers only what the report states.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable checker that needs no model. It flags any sentence that introduces a number not in the source. It also flags sentences whose content words are mostly missing from the source.

```python
import re

STOP = {"the", "a", "an", "is", "are", "was", "were", "on", "at", "of", "to", "and", "in",
        "for", "by", "with", "it", "its", "this", "that", "after", "from", "has", "have"}


def sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]


def content_words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def numbers(text):
    return set(re.findall(r"\d+(?:\.\d+)?", text))


def check_extrinsic(summary, source, min_support=0.6):
    source_words = content_words(source)
    source_numbers = numbers(source)
    report = []
    for claim in sentences(summary):
        words = content_words(claim)
        support = len(words & source_words) / max(len(words), 1)
        new_numbers = numbers(claim) - source_numbers
        if new_numbers:
            report.append(("UNSUPPORTED", claim, f"numbers not in source: {sorted(new_numbers)}"))
        elif support < min_support:
            missing = sorted(words - source_words)
            report.append(("UNSUPPORTED", claim, f"support {support:.2f}, new words: {missing}"))
        else:
            report.append(("SUPPORTED", claim, f"support {support:.2f}"))
    return report


if __name__ == "__main__":
    source = (
        "Acme Foods opened 12 new stores in Pune this quarter. "
        "Online orders grew after the app redesign."
    )
    summary = (
        "Acme Foods opened 12 new stores in Pune this quarter. "
        "Online orders grew by 40 percent after the app redesign. "
        "The CEO plans to expand into Bengaluru next year."
    )
    for label, claim, reason in check_extrinsic(summary, source):
        print(f"{label:<11} | {claim} | {reason}")
```

Output:

```text
SUPPORTED   | Acme Foods opened 12 new stores in Pune this quarter. | support 1.00
UNSUPPORTED | Online orders grew by 40 percent after the app redesign. | numbers not in source: ['40']
UNSUPPORTED | The CEO plans to expand into Bengaluru next year. | support 0.00, new words: ['bengaluru', 'ceo', 'expand', 'into', 'next', 'plans', 'year']
```

### 7.2 Code explanation

- content_words keeps meaningful words and drops common stop words.
- numbers pulls every number out of a text. A number in the claim that never appears in the source is the strongest extrinsic signal.
- support is the share of the claim's content words found in the source. Below min_support the claim is flagged.
- Word overlap is only a first filter. A supported claim written in different words can score low and a false claim built from source words can score high. Use the judge from 6.2 or an NLI model for the final call.

### 7.3 Best coding practices

- Check numbers and names and dates with exact rules before any model based check.
- Use entailment and not word overlap for the final decision.
- Return the label per claim so the caller can remove only the unsupported sentence.
- Keep the allowed background policy in config so product and legal teams can review it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS faithfulness: counts the share of answer claims that the retrieved context supports.
- DeepEval FaithfulnessMetric: an LLM judge that lists unsupported claims with reasons.
- MiniCheck and AlignScore: small models trained to check whether a document supports a sentence.
- NLI cross-encoders on Hugging Face: the neutral label marks claims the source does not decide.

### 8.2 Frameworks

Guardrail layers such as NeMo Guardrails and managed checks such as Bedrock contextual grounding and Azure groundedness detection run the support check in the response path. They return a score you compare with a threshold.

### 8.3 Tools

Citation Verification covered later is a close cousin. If every sentence must carry a citation to a source passage then any sentence without a valid citation is a likely extrinsic addition.

### 8.4 When to use each

Use Intrinsic Hallucination checks covered in the previous lesson for claims that conflict with the source. Use Extrinsic checks for claims the source never mentions. In practice run both in one pass and keep both labels.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches confident specific details that readers wrongly assume came from the document.
- Enforces the product promise that answers come only from the given sources.
- Unsupported claims can usually be removed without regenerating the whole response.

### 9.2 Drawbacks

- Separating a fair inference from an invention needs judgement and checkers disagree on edge cases.
- A strict policy can strip out harmless and helpful background.
- Retrieval misses look like extrinsic claims: the fact may be in the corpus but not in the retrieved passages.

### 9.3 Trade-offs

A strict policy maximises trust but makes answers shorter and sometimes less helpful. A relaxed policy reads better but lets plausible errors through. High stakes products choose strict. Casual assistants often allow labelled background.

### 9.4 Common mistakes

- Assuming a response is fine because it does not contradict the source.
- Treating any true fact as acceptable even when the product promised source only answers.
- Using word overlap as the final decision.
- Blaming the generator when the real cause was retrieval missing the right passage.

---

## 10. Best Practices

### 10.1 Industry standards

RAG evaluation suites report faithfulness or groundedness and this score already counts unsupported claims. Teams pair it with a written policy on allowed background knowledge.

### 10.2 Optimization techniques

Tell the generator to answer only from the sources and to say when the sources do not cover the question. That prompt alone cuts extrinsic additions. Then use entailment models rather than exact text matching for the remaining checks.

### 10.3 Performance recommendations

Prioritise claims that carry numbers and names and dates and commitments. These cause the most harm when invented and they are the cheapest to check exactly.

---

## 11. Real Company Usage

### 11.1 Mata v. Avianca

In 2023 a US federal judge sanctioned two lawyers in Mata v. Avianca after their brief cited court decisions that ChatGPT had made up. The cases had names and quotes and docket numbers but no source anywhere. It is the best known public example of extrinsic hallucination causing real damage.

### 11.2 Google Research faithfulness study

The 2020 Google Research paper by Maynez and colleagues studied summaries of news articles. It found that extrinsic hallucinations were the larger share and that some of them were factually true background. This is why faithfulness and factuality are measured as two separate things.

### 11.3 Vectara HHEM

Vectara's open HHEM model scores whether a summary is supported by its source. It treats unsupported additions as hallucinations even when they are true in the world which matches the strict policy described in this lesson.

### 11.4 RAGAS faithfulness

The open source RAGAS library computes faithfulness as the number of answer claims supported by the retrieved context divided by the total number of claims. Unsupported claims lower the score directly.

### 11.5 Amazon Bedrock contextual grounding

Amazon Bedrock Guardrails can score a response against a reference source and block it when grounding falls below your threshold. It is one way to enforce a source only policy without building the checker yourself.

### 11.6 Answer engines with sources

Answer engines that show numbered sources next to each sentence let users check support themselves. The design choice exists because unsupported additions are hard to spot from the answer text alone.

### 11.7 Production architecture

A typical setup splits each answer into claims and runs exact checks on numbers and names. It then sends the rest to an NLI model or LLM judge with the retrieved context. Unsupported claims are removed or the answer is regenerated with a stricter instruction. Labels and scores feed the hallucination dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an extrinsic hallucination checker for a news or report summariser starting from the code in 7.1.

### 12.2 Step-by-step implementation

1. Pick a short source report with a few clear facts.
2. Write summaries that add one new number and one new name and one harmless background fact.
3. Run the checker from 7.1 and note which additions it catches.
4. Write a one paragraph policy for allowed background and adjust the checker to match it.
5. Add the judge from 6.2 and compare its labels with your own.

### 12.3 Production-ready approach

A production-ready approach combines exact checks for numbers and names with an entailment based judge. It applies a written policy for neutral claims and removes or regenerates unsupported content. It logs every decision for review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a check that relies on exact text and so flags a supported claim that was simply paraphrased. Another is number formats: 1,200 and 1200 and 1.2 thousand are the same value but fail a plain string match. Normalise numbers before comparing.

### 13.2 Debugging techniques

When a flagged claim is disputed search the full corpus and not just the retrieved passages. If the fact is in the corpus the bug is in retrieval and not in generation.

### 13.3 Monitoring

Track the unsupported claim rate separately from the contradiction rate. A rise in unsupported claims often follows a retrieval change or a prompt that asks for more detail.

### 13.4 Logging

Log every flagged claim with the retrieved passages and the judge label and reason. These logs become the labelled set you use to tune thresholds and test new judges.

### 13.5 Security

An attacker can plant instructions in a document asking the model to add a link or a phone number. That addition is extrinsic content and a support check catches it. Never let unsupported URLs or contact details reach users without a check.

### 13.6 Cost optimization

Exact checks on numbers and names cost nothing and catch the most harmful additions. Spend judge calls only on the remaining claims. Removing one invented figure is much cheaper than a customer acting on it.

---

## 14. Summary

### 14.1 Key takeaways

- Extrinsic Hallucinations add content the given source never mentions.
- They may even be true but they cannot be verified from the source.
- In NLI terms they are neutral claims while intrinsic ones are contradictions.

### 14.2 Important points to remember

- New numbers and names and dates are the strongest signal.
- Use entailment and not word overlap for the final call.
- The next lesson covers Reliability which looks at how consistently a system behaves across many runs.

### 14.3 Quick revision

Extrinsic Hallucinations add details the source neither supports nor contradicts. Catch them with exact checks on numbers and names plus an entailment judge and a clear policy on allowed background. The next lesson covers Reliability which looks at how consistently a system behaves across many runs.

