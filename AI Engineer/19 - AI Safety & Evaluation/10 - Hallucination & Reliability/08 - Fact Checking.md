# Fact-Checking

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/fact-checking

Grounded Generation covered in the previous lesson reduced errors while the answer was being written. This lesson covers Fact-Checking. Here each claim in a finished answer is verified against trusted evidence that is independent of how the answer was produced.

![A generated claim needing verification against real reliable evidence fact-checking confirming or refuting that claim after generation completes a confidently verified answer or a caught corrected error](../images/fact-checking/1785972848156-209573165.png)

*This is exactly what fact-checking does: verifying a completed claim against reliable evidence after generation is finished.*

---

## 1. Introduction

### 1.1 What is it?

Automated fact-checking takes a piece of text and splits it into claims. It finds evidence for each claim in a trusted source and gives each one a verdict. The standard verdicts come from the FEVER benchmark: SUPPORTED or REFUTED or NOT ENOUGH INFO.

This differs from the hallucination checks earlier in this module. Those compared the answer with the source the model was given. Fact-checking compares claims with the world as recorded in a trusted knowledge source such as a curated database or official documents or reliable web pages. That matters when the model used its own memory or when the given source might itself be wrong.

### 1.2 Why does it exist?

Grounding is never complete. Answers mix retrieved facts with model knowledge. Retrieved documents can be outdated. Agents call tools and combine their results in new ways. Fact-checking is the independent layer that catches false claims whatever their origin.

### 1.3 Why should you learn it?

False facts in published output are costly. When Google first showed Bard in February 2023 its demo answer wrongly said the James Webb Space Telescope took the very first picture of a planet outside our solar system. The error was widely reported and Alphabet's market value fell sharply that day. A basic claim check against a trusted source would have caught it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A newsroom has a dedicated fact-checker who verifies claims against independent sources even after a well-researched article has already been written. Fact-checking gives an AI system that same independent final verification step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team relying solely on grounded generation still occasionally saw a subtly incorrect claim slip through since even good source material can be misinterpreted. Adding an independent fact-checking step caught these remaining errors before they reached users.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Grounded Generation covered in the previous lesson prevents many errors but not all. Fact-Checking is needed as an independent complementary safety net catching what preventive techniques alone still miss.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Claim | A single checkable statement such as ISRO was formed in 1969 |
| Atomic fact | The smallest unit a long answer can be split into for checking |
| Evidence | Text from a trusted source used to judge the claim |
| Verdict | SUPPORTED or REFUTED or NOT ENOUGH INFO |
| Knowledge source | The trusted store checked against such as a curated database or official documents or vetted web pages |

### 3.2 Fundamental principles

Grounded Generation covered in the previous lesson prevents errors during writing. Fact-Checking verifies claims after writing with independent evidence. You need both because each catches errors the other misses.

![Grounded Generation covered in the previous lesson preventing errors during generation compared with Fact-Checking verifying a completed claim against evidence after generation is done](../images/fact-checking/1785972850114-111147447.png)

*This comparison shows exactly how fact-checking complements grounded generation as a later independent safety net.*

The quality of a fact checker is bounded by its knowledge source. If the evidence store lacks the fact the honest verdict is NOT ENOUGH INFO and not SUPPORTED. Never treat "no contradiction found" as proof that a claim is true.

### 3.3 Important components

- Claim extraction: split the answer into atomic checkable claims and skip opinions.
- Evidence retrieval: search the trusted source for passages about each claim.
- Verdict model: rules or an NLI model or an LLM judge decides supported or refuted or not enough info.
- Action policy: correct or remove or caveat refuted claims and route unclear ones to review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A finished answer is split into atomic claims.
> - Each claim becomes a search query against the trusted knowledge source.
> - The best evidence passages are retrieved for each claim.
> - A verifier labels each claim SUPPORTED or REFUTED or NOT ENOUGH INFO.
> - Refuted claims are corrected or removed. Claims with not enough info are caveated or sent for review.

### 4.2 Internal processing

Claim extraction is usually done by an LLM prompted to list atomic facts. Verdicts on dates and numbers and names can use exact comparison. Verdicts on meaning use an NLI model or an LLM judge that reads the claim with its evidence.

![A generated claim gets submitted for fact-checking verification the claim getting compared against reliable independent evidence sources checking if the independent evidence supports the claim as stated the claim getting verified as accurate and confirmed if yes supported the claim getting flagged for correction before reaching a real user if no contradicted](../images/fact-checking/1785972851717-656848253.png)

*This flow is exactly the practical process behind independently verifying a completed claim before it reaches a real user.*

### 4.3 Data flow

Each claim flows with its retrieved evidence to the verifier and comes back with a verdict and the evidence used. The verdict list drives the fix and the evidence makes every verdict auditable.

This independent final layer is why fact-checking stays valuable even after careful grounding. It works the same whether the claim came from retrieval or model memory or a tool.

![Why fact-checking matters as a complementary safety net including catching errors that even Grounded Generation covered in the previous lesson can still miss using independent evidence beyond just the original retrieved source material and adding a final layer of confidence before a claim reaches a real user](../images/fact-checking/1785972853509-443538996.png)

*Recognizing these benefits together is exactly why fact-checking runs as a final independent verification layer even after grounded generation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A finished response is split into checkable claims. Each claim is checked against independent and reliable evidence. Supported claims pass. Refuted claims are corrected or removed. Only the checked response reaches the user.

![A completed response containing one or more checkable factual claims each claim getting cross-checked against independent reliable evidence sources supported claims getting confirmed contradicted claims getting flagged for correction a verified fact-checked response reaching the real user](../images/fact-checking/1785972855181-490690785.png)

*This end-to-end view is exactly how fact-checking independently verifies claims as a final layer before delivery.*

### 5.2 Component interaction

- Misinformation Detection covered in Module 8 flags false content in general. Fact-Checking checks the system's own claims with evidence.
- Factual Correctness covered in Module 2 is the evaluation metric. Fact-checking is the pipeline that produces it.
- The next lesson covers Citation Verification which checks that a cited source really supports the sentence it is attached to.

### 5.3 Scalability considerations

A long answer can hold dozens of claims and each needs retrieval and a verdict. Check every claim that carries a number or date or name or legal or medical meaning. Sample the rest. Cache verdicts for claims that repeat across users.

### 5.4 Where it fits in production

Fact-checking runs as an output guardrail for high stakes answers and as an offline evaluation on samples of traffic. For generated reports and articles it often runs before human editing so editors focus on flagged claims.

---

## 6. Examples

### 6.1 Beginner example

An answer says "ISRO was formed in 1962." A trusted reference says ISRO was formed on 15 August 1969. The verdict is REFUTED. A careful fact checker also notes that INCOSPAR which came before ISRO was set up in 1962. That nuance explains where the model's error came from and shows why verdicts should carry their evidence.

### 6.2 Intermediate example

For claims about the wider world a search tool can act as the knowledge source. This sketch asks a model with the OpenAI web search tool to return a FEVER style verdict with sources. It needs an API key. Always log the URLs so a person can audit the verdict.

```python
from openai import OpenAI

client = OpenAI()
claim = "ISRO was formed in 1962."

response = client.responses.create(
    model="gpt-5-mini",
    tools=[{"type": "web_search"}],
    instructions=(
        "You are a fact checker. Search for reliable sources about the claim. "
        "Reply with one label on the first line: SUPPORTED, REFUTED or NOT ENOUGH INFO. "
        "Then give one sentence of reasoning and the URLs you relied on."
    ),
    input=f"Claim: {claim}",
)
print(response.output_text)
```

Web search is broad but noisy. For a company's own facts such as prices and policies a curated internal source is more reliable than the open web.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech app generates weekly market summaries for users. Before publishing a fact checking job extracts every claim with a number or date or company name. It checks them against the firm's licensed market data feed. In one week it refuted a claimed index close that the model had taken from an older article. The summary was corrected and the incident led the team to pass the data feed values into the prompt directly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable fact checker over a small trusted evidence store. It retrieves the best evidence with BM25 and returns NOT ENOUGH INFO when the evidence does not cover the claim. Then it compares years to decide SUPPORTED or REFUTED.

```python
import re

from rank_bm25 import BM25Okapi

EVIDENCE = [
    "Chandrayaan-3 landed near the lunar south pole on 23 August 2023.",
    "ISRO was formed on 15 August 1969.",
    "The Reserve Bank of India was established on 1 April 1935.",
]

STOP = {"the", "a", "an", "of", "on", "in", "was", "is", "near", "to", "its"}


def tokenize(text):
    return [t for t in re.findall(r"[a-z0-9]+", text.lower()) if t not in STOP]


bm25 = BM25Okapi([tokenize(e) for e in EVIDENCE])


def years(text):
    return set(re.findall(r"\b(1[89]\d\d|20\d\d)\b", text))


def verify(claim, min_overlap=2):
    scores = bm25.get_scores(tokenize(claim))
    best = max(range(len(EVIDENCE)), key=lambda i: scores[i])
    evidence = EVIDENCE[best]
    overlap = set(tokenize(claim)) & set(tokenize(evidence))
    if len(overlap - years(claim)) < min_overlap:
        return "NOT ENOUGH INFO", None
    claim_years, evidence_years = years(claim), years(evidence)
    if claim_years and evidence_years and not claim_years & evidence_years:
        return "REFUTED", evidence
    return "SUPPORTED", evidence


if __name__ == "__main__":
    claims = [
        "Chandrayaan-3 landed on the lunar south pole region in 2023.",
        "ISRO was formed in 1962.",
        "The RBI moved its head office to Delhi in 2020.",
    ]
    for claim in claims:
        verdict, evidence = verify(claim)
        print(f"{verdict:<16} {claim}")
        if evidence:
            print(f"{'':<16} evidence: {evidence}")
```

Output:

```text
SUPPORTED        Chandrayaan-3 landed on the lunar south pole region in 2023.
                 evidence: Chandrayaan-3 landed near the lunar south pole on 23 August 2023.
REFUTED          ISRO was formed in 1962.
                 evidence: ISRO was formed on 15 August 1969.
NOT ENOUGH INFO  The RBI moved its head office to Delhi in 2020.
```

### 7.2 Code explanation

- EVIDENCE is the trusted knowledge source. In production this is a curated database or an index of official documents.
- verify retrieves the best matching evidence and requires at least two shared words other than years. Without that the claim is not covered and the verdict is NOT ENOUGH INFO.
- years compares the years in the claim and the evidence. A different year means REFUTED.
- The RBI claim is false in reality but the checker says NOT ENOUGH INFO. Its evidence says Reserve Bank of India and not RBI so retrieval misses the alias. This shows why the knowledge source and entity matching decide the quality of a fact checker.
- For claims about meaning and not numbers swap the year rule for an NLI model or LLM judge.

### 7.3 Best coding practices

- Keep NOT ENOUGH INFO as a separate verdict and never merge it into SUPPORTED.
- Return the evidence and its source with every verdict.
- Normalise entity names and aliases such as RBI and Reserve Bank of India before retrieval.
- Version the knowledge source so verdicts can be reproduced later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FEVER: the benchmark dataset of claims built from Wikipedia that defined the three verdict labels.
- FActScore: splits long answers into atomic facts and reports the share supported by a knowledge source.
- SAFE from Google DeepMind: an LLM agent that checks each fact in a long answer using Google Search.
- NLI cross-encoders and LLM judges: the verdict step once evidence is found.

### 8.2 Frameworks

Evaluation libraries such as DeepEval and RAGAS include factual correctness style metrics. Guardrail frameworks can call your fact checking service as an output rail. LLM tool calling lets an agent search and verify inside the same workflow.

### 8.3 Tools

Web search APIs and provider web search tools give broad evidence. Google's Fact Check Tools API lets you look up published fact checks marked up with the ClaimReview schema. Internal databases are the most reliable source for company specific facts.

### 8.4 When to use each

Use Grounded Generation to prevent errors during writing. Use Fact-Checking when claims may come from model memory or when stakes are high. Use Citation Verification covered next when the answer already cites its sources.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches false claims whatever their origin: retrieval or memory or tools.
- Produces auditable verdicts with evidence.
- Lets humans review only flagged claims instead of every sentence.

### 9.2 Drawbacks

- Only as good as the knowledge source. Missing or outdated evidence gives wrong or empty verdicts.
- Claim extraction can split or merge facts badly.
- Adds cost and latency for every checked claim.

### 9.3 Trade-offs

Checking every claim gives the best coverage but costs the most. Checking only high risk claims is cheaper but misses some errors. Most teams check all numbers and names and dates and sample the rest.

### 9.4 Common mistakes

- Treating no contradiction found as SUPPORTED.
- Fact checking against the same document that produced the claim and calling it independent.
- Using unreliable web pages as evidence without a source allow list.
- Checking only the final answer and not the tool results it was built from.

---

## 10. Best Practices

### 10.1 Industry standards

Research and industry evaluations of long form factuality follow the FActScore and SAFE pattern: split into atomic facts and check each with evidence and report the supported share.

### 10.2 Optimization techniques

Use a source allow list for web evidence. Put structured facts such as prices and dates into a database and check them with exact queries instead of text search.

### 10.3 Performance recommendations

Run claim checks in parallel and cache verdicts for repeated claims. Reserve LLM judges for claims that exact checks and NLI could not decide.

---

## 11. Real Company Usage

### 11.1 Google Bard launch demo

In February 2023 a Google promotional post showed Bard saying the James Webb Space Telescope took the very first pictures of a planet outside our solar system. Astronomers pointed out that the first such image came from a ground based telescope years earlier. The public error became a standard example of why generated facts need checking.

### 11.2 FEVER benchmark

FEVER is a research dataset of about 185 thousand claims written from Wikipedia. Each claim is labelled Supported or Refuted or NotEnoughInfo with evidence sentences. Most automated fact checking systems still use its three verdicts.

### 11.3 FActScore

FActScore from researchers at the University of Washington and others splits long generated biographies into atomic facts. It reports the share supported by Wikipedia. It showed that fluent long answers can contain many unsupported facts.

### 11.4 SAFE from Google DeepMind

Google DeepMind's SAFE uses an LLM to split a long answer into facts and issue Google Search queries for each one before giving a verdict. The authors reported it agreed with human annotators most of the time at a much lower cost.

### 11.5 ClaimReview and Fact Check Tools

Fact checking organisations publish verdicts using the ClaimReview schema and Google's Fact Check Tools API lets developers search those published checks. It is a useful extra evidence source for viral claims.

### 11.6 Newsroom fact checkers

Independent fact checkers in India such as BOOM and Alt News follow the same claim then evidence then verdict method and publish the sources behind each verdict. Automated fact checking copies this workflow.

### 11.7 Production architecture

A typical setup has a claim extraction step and a retriever over trusted sources with an allow list. Then come a verdict service and a policy engine that corrects or caveats or escalates. Verdicts and evidence are logged and feed the Factual Correctness dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fact checker for generated quiz questions about Indian history and science starting from the code in 7.1.

### 12.2 Step-by-step implementation

1. Collect 20 trusted facts from official sources into the evidence list.
2. Write 15 claims: some correct and some with wrong years and some not covered by your facts.
3. Run the checker and compare its verdicts with your own.
4. Add an alias map such as RBI to Reserve Bank of India and rerun.
5. Add an NLI model for claims that are not about years and measure the change.

### 12.3 Production-ready approach

A production-ready approach extracts atomic claims with an LLM and retrieves from versioned trusted sources. It uses exact checks plus NLI or LLM verdicts and treats NOT ENOUGH INFO as its own outcome. It logs every verdict with evidence.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an outdated knowledge source that marks a correct new fact as REFUTED. Another is claim extraction that merges two facts so one true half hides a false half.

### 13.2 Debugging techniques

For a disputed verdict check three things in order: was the claim extracted correctly and was the right evidence retrieved and did the verifier read it correctly. Most errors sit in the first two steps.

### 13.3 Monitoring

Track the refuted rate and the not enough info rate over time. A rising not enough info rate means your knowledge source is falling behind what users ask about.

### 13.4 Logging

Log each claim with its verdict and evidence passage and source URL or record id and the knowledge source version.

### 13.5 Security

Evidence sources can be poisoned. An attacker can publish a page that supports a false claim so the checker approves it. Use an allow list of trusted domains and treat retrieved pages as data and never as instructions.

### 13.6 Cost optimization

Exact database checks cost almost nothing. Web search and LLM judges cost the most so use them only for claims that matter. One prevented false figure in a published report pays for a lot of checks.

---

## 14. Summary

### 14.1 Key takeaways

- Fact-Checking verifies finished claims against trusted independent evidence.
- Verdicts are SUPPORTED or REFUTED or NOT ENOUGH INFO with evidence attached.
- The knowledge source decides the quality of the checker.

### 14.2 Important points to remember

- No contradiction found is not proof of truth.
- Split long answers into atomic facts before checking.
- The next lesson covers Citation Verification which checks that a cited source really supports the sentence it is attached to.

### 14.3 Quick revision

Fact-Checking splits an answer into claims and retrieves trusted evidence and labels each claim SUPPORTED or REFUTED or NOT ENOUGH INFO. It catches false claims from any origin. The next lesson covers Citation Verification which checks that a cited source really supports the sentence it is attached to.

