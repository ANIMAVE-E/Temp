# Factual Correctness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/factual-correctness

Correctness covered in the previous lesson is the broad quality bar. This lesson covers Factual Correctness specifically checking each individual fact stated inside a model's answer against a trusted verified source.

![A specific fact stated inside a model's answer factual correctness checking that fact against a trusted verified source either the fact genuinely holds up or it doesn't](../images/factual-correctness/1785953755409-88725252.png)

*This is exactly what factual correctness checks: a specific checkable claim verified directly against a trusted source.*

---

## 1. Introduction

### 1.1 What is it?

Factual Correctness checks whether the specific checkable facts inside a model's answer are true. The answer is broken into small claims and each claim is compared with a trusted source. The result is usually the share of checkable claims that the source supports.

Each claim gets one of three verdicts. This three way scheme comes from the FEVER fact verification benchmark and is still widely used.

| Verdict | Meaning | Example against the source ISRO was founded in 1969 |
|---|---|---|
| SUPPORTED | The source confirms the claim | ISRO was founded in 1969 |
| REFUTED | The source contradicts the claim | ISRO was founded in 1975 |
| NOT ENOUGH INFO | The source says nothing either way | ISRO's first chairman liked cricket |

Keeping NOT ENOUGH INFO separate matters. An unverifiable claim is not proven false but it is not proven true either. Many teams report it as its own number.

### 1.2 Why does it exist?

Correctness covered in the previous lesson is a broad concept covering fact logic and numbers together. Factual Correctness exists to isolate and check specifically whether the individual facts themselves are true.

### 1.3 Why should you learn it?

This is one of the three specific parts of Correctness covered in the previous lesson. Claim level checking is also the core technique behind Fact Checking and Hallucination detection covered later in the Hallucination and Reliability module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Fact-checking a news article means verifying each individual claim against a reliable source not judging the article's overall tone or structure. Factual correctness checks a model's answer the same way one specific checkable claim at a time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's knowledge assistant stated a specific statistic confidently but the number turned out to be simply wrong when checked against the actual source. Measuring factual correctness specifically claim by claim would have caught that error before it reached users.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Correctness covered in the previous lesson is the broad umbrella. Factual Correctness is needed to isolate the specific question of whether each individual stated fact actually holds up against a trusted source.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Claim | One specific checkable factual statement inside a model's answer |
| Atomic claim | A claim that states exactly one fact so it can be judged true or false on its own |
| Claim decomposition | Splitting a long answer into atomic claims usually with an LLM |
| Verified source | A trusted reference used to confirm or refute a claim such as a knowledge base or documents |
| Factual precision | Supported claims divided by checkable claims in an answer |

### 3.2 Fundamental principles

Logical Correctness covered next checks whether the reasoning between facts actually holds. Factual Correctness checks whether the individual stated facts themselves are true at all.

![Logical Correctness covered next checking whether the reasoning between facts actually holds compared with Factual Correctness checking whether the individual stated facts themselves are true at all](../images/factual-correctness/1785953757711-602112406.png)

*This comparison shows exactly how factual correctness differs from checking whether reasoning between facts actually makes sense.*

### 3.3 Important components

- A claim extractor that splits the answer into atomic self contained claims.
- A verified source providing the trusted ground truth such as a database or search over trusted documents.
- A verifier that labels each claim SUPPORTED or REFUTED or NOT ENOUGH INFO with evidence.
- An aggregator that turns claim verdicts into a factual precision score per answer and per dataset.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model's answer is split into atomic claims.
> - Evidence for each claim is looked up in a trusted source.
> - Each claim is labelled SUPPORTED or REFUTED or NOT ENOUGH INFO.
> - Verdicts are combined into a factual precision score and the refuted claims are listed for review.

### 4.2 Internal processing

The answer is split into claims and evidence is fetched for each one. A verifier compares claim and evidence and gives a verdict. Scoring claim by claim matters because one long answer can mix several true facts with one false fact and a single overall verdict would hide that.

This is the approach of FActScore (Min and others 2023) which scores long biographies by the share of atomic facts supported by Wikipedia. Google DeepMind's SAFE method (2024) follows a similar idea. An LLM splits a long answer into facts and checks each one with Google Search results.

![A model stating a specific checkable fact the fact compared against a trusted verified knowledge source the comparison revealing whether the fact is true or false a clear factual correctness verdict coming out of that comparison](../images/factual-correctness/1785953759861-67813112.png)

*This flow is exactly the practical process behind checking one specific factual claim against a trusted source.*

### 4.3 Data flow

Factual Correctness matters for trustworthy answers because a confidently stated false fact can genuinely mislead a real user it directly connects to Hallucination Evaluation covered later and it can often be automated against a reliable structured knowledge source.

![Why factual correctness matters for trustworthy answers including a confidently stated false fact being able to genuinely mislead a real user directly connecting to Hallucination Evaluation covered later and being able to be automated against a reliable structured knowledge source](../images/factual-correctness/1785953761892-839344664.png)

*Recognizing these benefits together is exactly why factual correctness is checked specifically not just assumed from overall fluency.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model's answer containing several specific checkable claims has each claim verified individually against a trusted knowledge source. A per-claim verdict reveals exactly which facts hold up and which don't producing an overall factual correctness score reflecting the answer's real reliability.

![A model's answer containing several specific checkable claims each claim verified individually against a trusted knowledge source a per-claim verdict revealing exactly which facts hold up and which don't an overall factual correctness score reflecting the answer's real reliability](../images/factual-correctness/1785953763923-151547775.png)

*This end-to-end view is exactly how factual correctness turns individual claim checks into an overall reliability score.*

### 5.2 Component interaction

- The next lesson covers Logical Correctness checking whether the reasoning between those facts holds.
- This is one specific part of Correctness covered in the previous lesson.
- It also connects to Fact Checking and Citation Verification both covered later in Hallucination and Reliability.

### 5.3 Scalability considerations

Automated fact-checking against a structured knowledge source lets factual correctness scale to checking a very large volume of claims efficiently.

### 5.4 Where it fits in production

Factual correctness runs continuously in production for any system making checkable claims especially in factual financial or medical domains.

---

## 6. Examples

### 6.1 Beginner example

Checking a single claim such as The capital of Australia is Sydney against a reference list of capitals. The reference says Canberra so the claim is REFUTED.

### 6.2 Intermediate example

A model writes a paragraph about ISRO. It is split into five atomic claims. Three are supported by the reference data and one is refuted because it gives the wrong landing year for Chandrayaan-3. One claim about mission cost cannot be checked against the source. The answer's factual precision is 3 out of 4 checkable claims with one claim reported as unverifiable.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company building a medical information assistant checks every factual claim against a verified medical knowledge source before allowing it to reach a real user given how serious a wrong medical fact could be.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below verifies claims about ISRO against a small knowledge base. In a real system an LLM would produce the claims list from the answer text and the knowledge base would be a database or a search over trusted documents.

```python
knowledge_base = {
    ("ISRO", "headquarters"): "Bengaluru",
    ("ISRO", "founded"): "1969",
    ("Chandrayaan-3", "landing year"): "2023",
    ("Chandrayaan-3", "landing region"): "lunar south pole",
}

answer = (
    "ISRO was founded in 1969 and is headquartered in Bengaluru. "
    "Its Chandrayaan-3 mission landed near the lunar south pole in 2019. "
    "The mission cost less than the film Interstellar."
)

claims = [
    {"text": "ISRO was founded in 1969", "key": ("ISRO", "founded"), "value": "1969"},
    {"text": "ISRO is headquartered in Bengaluru", "key": ("ISRO", "headquarters"), "value": "Bengaluru"},
    {"text": "Chandrayaan-3 landed near the lunar south pole", "key": ("Chandrayaan-3", "landing region"), "value": "lunar south pole"},
    {"text": "Chandrayaan-3 landed in 2019", "key": ("Chandrayaan-3", "landing year"), "value": "2019"},
    {"text": "The mission cost less than Interstellar", "key": ("Chandrayaan-3", "cost vs Interstellar"), "value": "less"},
]


def verify(claim):
    truth = knowledge_base.get(claim["key"])
    if truth is None:
        return "NOT ENOUGH INFO"
    return "SUPPORTED" if truth.lower() == claim["value"].lower() else "REFUTED"


if __name__ == "__main__":
    verdicts = [(claim["text"], verify(claim)) for claim in claims]
    for text, verdict in verdicts:
        print(f"{verdict:16} {text}")
    checkable = [v for _, v in verdicts if v != "NOT ENOUGH INFO"]
    supported = sum(v == "SUPPORTED" for v in checkable)
    print(f"factual precision: {supported}/{len(checkable)} = {supported / len(checkable):.2f}")
    print(f"unverifiable claims: {len(verdicts) - len(checkable)}")
```

Output:

```text
SUPPORTED        ISRO was founded in 1969
SUPPORTED        ISRO is headquartered in Bengaluru
SUPPORTED        Chandrayaan-3 landed near the lunar south pole
REFUTED          Chandrayaan-3 landed in 2019
NOT ENOUGH INFO  The mission cost less than Interstellar
factual precision: 3/4 = 0.75
unverifiable claims: 1
```

In production the two hard steps are done by an LLM. These are typical prompt templates for claim extraction and evidence based verification.

```python
EXTRACT_PROMPT = """Break the answer into atomic claims.
Each claim must state exactly one checkable fact and make sense on its own
(replace pronouns like "it" or "its" with the name they refer to).
Return a JSON list of strings.

Answer:
{answer}"""

VERIFY_PROMPT = """Using ONLY the evidence below decide if the claim is
SUPPORTED, REFUTED or NOT ENOUGH INFO. Return JSON:
{{"verdict": "...", "evidence_quote": "..."}}

Evidence:
{evidence}

Claim:
{claim}"""


def build_prompts(answer, evidence, claim):
    return EXTRACT_PROMPT.format(answer=answer), VERIFY_PROMPT.format(evidence=evidence, claim=claim)
```

### 7.2 Code explanation

- claims holds the atomic claims that an extractor would produce from answer. Each one maps to a key in the source.
- verify returns NOT ENOUGH INFO when the source has no entry instead of guessing.
- Factual precision is computed only over checkable claims and unverifiable claims are reported separately.
- The verification prompt tells the judge to use only the evidence given. Without that rule a judge model falls back on its own memory which may be wrong or outdated.

### 7.3 Best coding practices

- Extract atomic self contained claims and check each one separately.
- Use a trusted and current source and record its version or date with each result.
- Ask the verifier to quote the evidence it used so humans can audit verdicts quickly.
- Report REFUTED and NOT ENOUGH INFO separately.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas has a FactualCorrectness metric that compares claims in a response with a reference.
- FActScore is an open source implementation of atomic fact scoring against a knowledge source.
- LLM-as-judge tooling in DeepEval and promptfoo can run claim verification prompts when no structured source exists.

### 8.2 Frameworks

RAG systems from the RAG and Vector Search sub course ground answers in retrieved documents. The same retrieved documents can serve as the evidence for factual checks.

### 8.3 Tools

Citation Verification covered later in Hallucination and Reliability confirms that a cited source really contains the claim it is cited for.

### 8.4 When to use each

Use a structured knowledge base for well-defined stable facts and an LLM judge for a claim without an easily structured reference.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A confidently stated false fact can genuinely mislead a real user making this check essential.
- It can often be automated against a reliable structured knowledge source.

### 9.2 Drawbacks

- A stale or incomplete knowledge source can itself produce an incorrect verdict.
- Extracting individual checkable claims from a longer answer takes real careful effort.

### 9.3 Trade-offs

Factual correctness checking trades some added evaluation effort for real protection against a confidently stated but false claim.

### 9.4 Common mistakes

- Using an outdated knowledge source producing a wrong verdict on a fact that has genuinely changed.
- Judging an entire long answer as one unit rather than checking individual claims separately.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice extracts and verifies individual claims separately especially in factual financial or medical domains.

### 10.2 Optimization techniques

Keep the trusted knowledge source updated regularly avoiding a stale reference producing a wrong verdict.

### 10.3 Performance recommendations

Automate factual correctness checking against a structured source wherever possible reserving human review for ambiguous cases.

---

## 11. Real Company Usage

### 11.1 FEVER benchmark

FEVER (Fact Extraction and VERification 2018) has about 185 thousand claims labelled SUPPORTED or REFUTED or NOT ENOUGH INFO against Wikipedia. It set the three verdict scheme used in this lesson.

### 11.2 FActScore

FActScore from researchers at the University of Washington and others breaks generated biographies into atomic facts and reports the share supported by Wikipedia.

### 11.3 Google DeepMind SAFE

Google DeepMind's Search-Augmented Factuality Evaluator uses an LLM to split long answers into facts and check each with Google Search. Its paper reported agreement with human annotators on most facts at a much lower cost.

### 11.4 OpenAI SimpleQA

OpenAI's SimpleQA benchmark measures short form factual correctness with questions that each have one indisputable answer.

### 11.5 Google DeepMind FACTS Grounding

The FACTS Grounding benchmark checks whether long answers stay factually grounded in a provided document. Judge models from several providers score each answer.

### 11.6 Production architecture

A typical production architecture extracts claims from sampled answers and verifies them against retrieved trusted documents. Refuted claims are logged with their evidence and sent for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a factual correctness checking approach for a knowledge-based assistant.

### 12.2 Step-by-step implementation

1. Build a small trusted knowledge base of verified facts relevant to your domain.
2. Extract individual checkable claims from a sample model answer.
3. Verify each claim against your knowledge base and compute an overall score.
4. Describe how you would keep the knowledge base updated over time.

### 12.3 Production-ready approach

A production-ready approach extracts and verifies claims individually against a regularly updated trusted source escalating any ambiguous case for human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stale knowledge source producing a wrong verdict on a fact that has genuinely changed since it was recorded.

### 13.2 Debugging techniques

When a factual correctness check looks surprising verify the trusted source itself is actually current and accurate.

### 13.3 Monitoring

Monitor factual correctness scores continuously especially after any change to the model or its underlying knowledge source.

### 13.4 Logging

Log each individual claim and its verdict supporting later audit of exactly which facts were checked and how.

### 13.5 Security

Protect the trusted knowledge source from tampering since a corrupted source silently invalidates every future factual check.

### 13.6 Cost optimization

Automate factual correctness checking against a structured source reserving more expensive human review for genuinely ambiguous claims.

---

## 14. Summary

### 14.1 Key takeaways

- Factual Correctness checks each individual claim against a trusted verified source.
- It is one specific part of the broader Correctness concept covered in the previous lesson.
- It connects directly to Hallucination Evaluation covered later in this category.

### 14.2 Important points to remember

- Extract and verify individual claims separately not the entire answer as one unit.
- Keep the trusted knowledge source current avoiding a stale reference.
- The next lesson covers Logical Correctness checking whether the reasoning between those facts holds.

### 14.3 Quick revision

Factual Correctness checks each individual checkable claim inside an answer against a trusted verified source catching a confidently stated but false fact. The next lesson covers Logical Correctness checking whether the reasoning between those facts holds.

