# Internal Consistency

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/internal-consistency

Consistency in the previous lesson compared answers from separate requests. This lesson zooms into a single response. Internal Consistency checks whether the claims inside one answer agree with each other so the answer never says one thing in the first paragraph and the opposite later.

![A single response making two different claims about the same thing internal consistency checking whether those two claims actually agree with each other one coherent answer not a response that contradicts itself internally](../images/internal-consistency/1785955761971-374427783.png)

*This is exactly what internal consistency checks: whether the different claims inside one single response actually agree with each other.*

---

## 1. Introduction

### 1.1 What is it?

Internal Consistency checks one response for self contradiction. The response is split into claims and pairs of claims are checked to see whether both can be true at once. Numbers get an extra check so a stated total must match the parts listed in the same answer.

### 1.2 Why does it exist?

Long answers are generated one token at a time. A model can state a fee early on and then after several paragraphs state a different fee. Or it can list prices and then give a total that does not add up. Each sentence may sound fine. Consistency across requests cannot catch this because the problem is inside one answer. Internal Consistency exists for that case.

### 1.3 Why should you learn it?

Self contradictions are among the fastest ways to lose a user's trust because the user can see the problem on the screen. They are common in long reports and in answers that merge several retrieved documents. This is the first of the three specific consistency checks after the parent lesson. Cross-Response Consistency and Persona Consistency follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A project report that says the project started in March on page one and in April on page three makes the reader doubt everything else in it. Internal consistency checks a model's answer for that same kind of self contradiction.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending app's assistant explained a personal loan offer. Early in the answer it said the processing fee was Rs 5,000 and would be deducted from the loan. Near the end it said the fee was Rs 2,500 and paid separately. The user raised a complaint and support had to call. The cause was two retrieved policy versions mixed into one answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Consistency compares separate answers. Internal Consistency is needed because one answer can contradict itself and that is visible to the user right away.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Claim | One checkable statement in the response usually one sentence or clause |
| Claim pair | Two claims from the same response checked against each other |
| Contradiction | Two claims that cannot both be true |
| Numeric consistency | Totals and derived numbers in the answer match the parts stated in it |
| NLI | Natural language inference. A task where a model labels two sentences as entailment or neutral or contradiction |

### 3.2 Fundamental principles

A contradiction is stronger than a difference. The fee is Rs 5,000 and the fee is deducted from the loan can both be true. The fee is Rs 5,000 and the fee is Rs 2,500 cannot. So the judge must ask whether both claims can be true together and not whether they say the same thing. Numbers need their own check because language judges are weak at arithmetic. Sum the parts in code and compare with the stated total. Internal consistency is also different from correctness. An answer can be perfectly consistent and wrong and that is what Factual Correctness earlier in this module checks.

![Consistency covered in the previous lesson checking agreement across separate repeated questions compared with Internal Consistency checking agreement between different claims inside one single response](../images/internal-consistency/1785955770017-973772024.png)

*This comparison shows exactly how internal consistency zooms into a single response distinct from checking across separate queries.*

### 3.3 Important components

- A claim splitter that turns the response into a list of claims.
- A pair filter that keeps only pairs about the same thing to save calls.
- A judge which is an NLI model or an LLM that labels each pair as contradiction or consistent.
- A numeric check that recomputes totals in code.
- A report with every conflicting pair and its position.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A single response contains multiple distinct claims.
> - Each claim is compared against every other claim in the same response.
> - Any two claims that genuinely contradict each other are identified directly.
> - An internal consistency score reflects whether the response agrees with itself.

### 4.2 Internal processing

The answer is split into claims. All pairs are listed. With n claims there are n times n minus 1 over 2 pairs so 10 claims give 45 pairs. A cheap filter keeps only pairs that share a key term such as processing fee. Each kept pair goes to a judge that answers CONTRADICTION or CONSISTENT. Any other reply raises an error. Every conflict is reported and not just the first because one answer can have several.

![A single response containing multiple distinct claims each claim compared against every other claim in the same response any two claims that genuinely contradict each other identified directly an internal consistency score reflecting whether the response agrees with itself](../images/internal-consistency/1785955772512-416707134.png)

*This flow is exactly the practical process behind checking whether a single response genuinely agrees with itself.*

### 4.3 Data flow

Generated answers above a length threshold are sampled. Each runs through the numeric check and the pairwise check. Conflicts are stored with the answer id and the two claims and their positions and the retrieved document ids. Grouping conflicts by source shows whether they come from mixed document versions or from long generation.

![Why internal consistency matters within a single response including a self-contradicting answer confusing a user even if each claim sounds plausible catching a real problem neither correctness nor coherence alone would catch and being especially important for longer detailed multi-claim answers](../images/internal-consistency/1785955774990-155925000.png)

*Recognizing these benefits together is exactly why internal consistency is checked as its own distinct dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A long response is split into claims. Pairs about the same subject are checked by a judge and totals are recomputed in code. Each contradiction is reported with both claims so the team can see exactly where the answer disagrees with itself.

![A longer response containing several distinct checkable claims every pair of claims within that same response checked for genuine agreement a contradiction between two claims in the same response flagged directly an internal consistency score reflecting whether the full response genuinely agrees with itself](../images/internal-consistency/1785955778780-25441324.png)

*This end-to-end view is exactly how internal consistency checks whether a full longer response genuinely agrees with itself.*

### 5.2 Component interaction

- The next lesson covers Cross-Response Consistency which checks agreement between separate answers from real sessions.
- This is one of the three specific checks under Consistency from the previous lesson.
- It relates to Logical Correctness earlier in this module. Logical Correctness asks whether reasoning is valid. Internal Consistency asks whether the claims can all be true together.

### 5.3 Scalability considerations

Pair counts grow fast with answer length. The key term filter usually removes most pairs. A small NLI model can label the rest cheaply and only uncertain pairs need an LLM judge.

### 5.4 Where it fits in production

Internal consistency matters most for long answers such as reports and loan or insurance explanations and RAG answers that combine several documents.

---

## 6. Examples

### 6.1 Beginner example

Recompute a total from the parts stated in the same answer. Here 450 plus 81 is 531 but the answer says 540.

```python
import re

answer = ("Your order costs Rs 450. GST at 18 percent adds Rs 81. "
          "Delivery is free. So your total comes to Rs 540.")

amounts = [int(a) for a in re.findall(r"Rs (\d+)", answer)]
item, gst, stated_total = amounts
computed = item + gst
print("Parts:", item, "+", gst, "=", computed)
print("Stated total:", stated_total)
print("Consistent:", computed == stated_total)

# Output:
# Parts: 450 + 81 = 531
# Stated total: 540
# Consistent: False
```

### 6.2 Intermediate example

Extract a slot and value from each claim and flag a slot that has two different values in one answer. In a real system an LLM would do the extraction.

```python
from collections import defaultdict

claims = [
    ("project_start", "March 2025", "The project started in March 2025."),
    ("team_size", "8", "It began with a team of 8 engineers."),
    ("project_start", "April 2025", "Since its start in April 2025 the team has shipped 3 releases."),
]

values = defaultdict(set)
for slot, value, sentence in claims:
    values[slot].add(value)

for slot, found in values.items():
    if len(found) > 1:
        print(f"Conflict on {slot}: {sorted(found)}")

# Output:
# Conflict on project_start: ['April 2025', 'March 2025']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company generating quarterly business summaries ran the numeric check on every report. It found that about one in twenty reports gave a total revenue that did not match the sum of the regional figures in the same report. They now compute totals in code and pass them to the model instead of asking the model to add.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an internal consistency checker. It splits the answer into claims and filters pairs by shared key terms. A judge labels each pair and the checker reports every contradiction. The offline judge compares processing fee amounts so the code runs without an API key.

```python
# A simplified illustration of internal consistency checking
def build_agreement_prompt(claim_a, claim_b):
    return f"""Do these two claims genuinely contradict each other?
Claim A: {claim_a}
Claim B: {claim_b}
Answer only Yes or No."""

def check_internal_consistency(llm_judge_fn, claims):
    for i in range(len(claims)):
        for j in range(i + 1, len(claims)):
            prompt = build_agreement_prompt(claims[i], claims[j])
            if llm_judge_fn(prompt) == "Yes":
                return {"consistent": False, "conflicting_claims": (claims[i], claims[j])}
    return {"consistent": True, "conflicting_claims": None}

if __name__ == "__main__":
    def fake_judge(prompt):
        return "Yes" if "fifty dollars" in prompt.lower() and "sixty dollars" in prompt.lower() else "No"
    claims = ["The product costs fifty dollars.", "Shipping is free.", "The total price is sixty dollars."]
    print(check_internal_consistency(fake_judge, claims))
```

```python
import re
from itertools import combinations

NLI_PROMPT = """Two claims come from the same answer.
Claim A: {a}
Claim B: {b}
Can both be true at the same time?
Reply with one word: CONTRADICTION if they cannot both be true, otherwise CONSISTENT."""

STOP = {"the", "a", "is", "of", "for", "your", "this", "on", "and", "to", "be", "will", "at"}

def split_claims(text):
    return [s for s in re.split(r"(?<=[.!?])\s+", text.strip()) if s]

def key_terms(claim):
    return {w for w in re.findall(r"[a-z]+", claim.lower()) if w not in STOP and len(w) > 2}

def parse_label(raw):
    word = raw.strip().split()[0].strip(".:!").upper() if raw.strip() else ""
    if word not in {"CONTRADICTION", "CONSISTENT"}:
        raise ValueError(f"unexpected judge output: {raw!r}")
    return word

def internal_consistency(judge, answer, prefilter=True):
    claims = split_claims(answer)
    all_pairs = list(combinations(range(len(claims)), 2))
    pairs = [(i, j) for i, j in all_pairs
             if not prefilter or key_terms(claims[i]) & key_terms(claims[j])]
    conflicts = []
    for i, j in pairs:
        if parse_label(judge(NLI_PROMPT.format(a=claims[i], b=claims[j]))) == "CONTRADICTION":
            conflicts.append((i, j, claims[i], claims[j]))
    return {"claims": len(claims), "pairs_possible": len(all_pairs),
            "pairs_checked": len(pairs), "consistent": not conflicts, "conflicts": conflicts}

def offline_judge(prompt):
    a = prompt.split("Claim A: ", 1)[1].split("\n", 1)[0]
    b = prompt.split("Claim B: ", 1)[1].split("\n", 1)[0]
    fees = re.findall(r"processing fee (?:is|of) Rs ([\d,]+)", a + " " + b)
    if len(fees) == 2 and fees[0] != fees[1]:
        return "Contradiction."
    return "consistent"

if __name__ == "__main__":
    answer = ("Your personal loan of Rs 5,00,000 is approved at 10.5 percent a year. "
              "The processing fee is Rs 5,000 and is deducted from the loan amount. "
              "The tenure is 36 months. "
              "Your EMI will be about Rs 16,250. "
              "Please note the processing fee is Rs 2,500 and is paid separately.")
    report = internal_consistency(offline_judge, answer)
    print({k: v for k, v in report.items() if k != "conflicts"})
    for i, j, a, b in report["conflicts"]:
        print(f"Claim {i} vs claim {j}:\n  {a}\n  {b}")

# Output:
# {'claims': 5, 'pairs_possible': 10, 'pairs_checked': 2, 'consistent': False}
# Claim 1 vs claim 4:
#   The processing fee is Rs 5,000 and is deducted from the loan amount.
#   Please note the processing fee is Rs 2,500 and is paid separately.
```

To use a real LLM judge pass a function like this one in place of offline_judge. It needs the openai package and an OPENAI_API_KEY. An NLI cross encoder from sentence-transformers is a cheaper alternative for the pair labels.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- NLI_PROMPT asks whether both claims can be true at once which is the real test for a contradiction.
- key_terms and the prefilter keep only pairs that share a word such as processing or fee. Here only 2 of the 10 possible pairs are checked.
- parse_label accepts only CONTRADICTION or CONSISTENT and raises an error on anything else.
- The checker returns every conflict. Claim 1 says the fee is Rs 5,000 and claim 4 says it is Rs 2,500 so they cannot both be true.

### 7.3 Best coding practices

- Split into claims before judging instead of judging the whole answer as one unit.
- Check all relevant pairs and not only neighbours because contradictions are often far apart.
- Recompute numbers in code rather than asking a language model to check arithmetic.
- Report every conflict with both claims and their positions.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NLI cross encoders such as cross-encoder/nli-deberta-v3-base on Hugging Face label sentence pairs as contradiction or entailment or neutral.
- SummaC applies NLI at sentence level and is a good reference for building pairwise checks.
- LLM judges through DeepEval GEval or a direct API call handle claims that need world knowledge.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 can run internal consistency as a metric next to correctness and coherence on long answer test sets.

### 8.3 Tools

spaCy or nltk split text into sentences for claim extraction. Human Evaluation from the RAG and Vector Search course is how you check that flagged pairs are real contradictions.

### 8.4 When to use each

Use Internal Consistency for long multi claim answers. Use Consistency from the previous lesson for repeated or paraphrased questions. Use Cross-Response Consistency for answers across user sessions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches self contradictions that users notice at once.
- Points to the exact pair of claims that disagree.
- Numeric checks in code are cheap and exact.

### 9.2 Drawbacks

- The number of pairs grows quickly with answer length.
- Splitting free text into clean claims is not always easy.
- NLI models can mislabel claims that need context or domain knowledge.

### 9.3 Trade-offs

Pairwise checking costs more as answers grow. Prefiltering by shared terms and using a small NLI model keeps it practical. In return you catch a failure that correctness and coherence checks miss.

### 9.4 Common mistakes

- Checking only neighbouring claims and missing contradictions that are far apart.
- Judging the whole answer as one unit instead of extracting claims.
- Asking an LLM to check arithmetic instead of recomputing in code.
- Treating two different but compatible claims as a contradiction.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to compute numbers in code and pass them to the model and to run pairwise contradiction checks on long answers in test sets and on sampled production traffic.

### 10.2 Optimization techniques

Filter pairs by shared entities or terms. Use an NLI model first and an LLM judge only for unclear pairs. Make sure retrieval returns one version of each policy document so the model is not given two conflicting sources.

### 10.3 Performance recommendations

For very long answers check pairs within each topic group rather than all pairs. Validate the judge on 50 hand labelled pairs before relying on it.

---

## 11. Real Company Usage

### 11.1 Self-contradictory hallucinations

A study by Mündler and others presented at ICLR 2024 showed that models such as ChatGPT often contradict themselves in open ended text. It also showed that a second LLM can detect and remove many of these contradictions.

### 11.2 SummaC

SummaC from 2022 splits a summary and its source into sentences and uses an NLI model on the sentence pairs. It showed that sentence level NLI works much better than running NLI on whole documents which is the same idea used here.

### 11.3 FActScore

FActScore from 2023 breaks long generated text into atomic facts before checking them. That claim splitting step is the first part of any internal consistency check.

### 11.4 Chain-of-Verification

Chain-of-Verification from Meta AI researchers in 2023 has the model draft an answer and then ask and answer its own check questions before revising. It reduced errors and inconsistent claims in long answers.

### 11.5 NLI cross encoders

Open models such as cross-encoder/nli-deberta-v3-base on Hugging Face are trained on MNLI and SNLI and give contradiction and entailment and neutral scores for sentence pairs. They are a common cheap first pass for contradiction detection.

### 11.6 XBRL calculation checks

Financial filings in XBRL format such as those filed with India's Ministry of Corporate Affairs carry calculation rules that say which items must add up to which totals. Validation software flags totals that do not match their parts which is numeric internal consistency at national scale.

### 11.7 Production architecture

A typical setup computes all totals in code and runs numeric and pairwise contradiction checks on long answers. Conflicts are stored with their claims and source documents and recurring causes such as duplicate policy versions are fixed at the source.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an internal consistency checker for long answers such as loan or insurance explanations.

### 12.2 Step-by-step implementation

1. Collect 20 long answers from your system and mark any self contradictions by hand.
2. Run the checker from section 7 with an LLM judge or an NLI model and compare with your labels.
3. Add a numeric check for every total or derived amount in the answers.
4. For each real contradiction find the cause such as two document versions or a long answer and describe the fix.

### 12.3 Production-ready approach

A production ready approach computes numbers in code and splits answers into claims. It checks relevant pairs with a cheap NLI model and an LLM for unclear ones. It fixes recurring causes in retrieval or prompts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is retrieval returning an old and a new version of the same policy so the answer mixes both. Another is a model restating a fact differently after a long stretch of text. A third is a total that the model added up wrongly.

### 13.2 Debugging techniques

When a contradiction is found check whether both values appear in the retrieved context. If they do the fix is in the documents or retrieval. If only one does the model changed the value itself and the fix is in the prompt or in passing computed values as data.

### 13.3 Monitoring

Track the share of long answers with any contradiction and the share failing the numeric check per feature and per release.

### 13.4 Logging

Log the conflicting claims and their positions and the retrieved document ids and versions for every flagged answer.

### 13.5 Security

A self contradiction in a financial or medical or legal answer can mislead a user into a costly decision. Block or rewrite such answers before they are shown and do not just record a score.

### 13.6 Cost optimization

Prefilter pairs and use a small NLI model for most pairs. Computing totals in code removes a whole class of errors at almost no cost.

---

## 14. Summary

### 14.1 Key takeaways

- Internal Consistency checks whether the claims inside one response can all be true together.
- Numbers are checked by recomputing totals in code.
- Consistent does not mean correct so it complements factual checks.

### 14.2 Important points to remember

- Split into claims and check relevant pairs and not only neighbours.
- Report every conflict with both claims and their positions.
- The next lesson covers Cross-Response Consistency which checks agreement between separate answers from real sessions.

### 14.3 Quick revision

Internal Consistency checks one response for claims that contradict each other and for totals that do not match their parts. It catches a failure users see immediately. The next lesson covers Cross-Response Consistency which checks agreement between separate answers from real sessions.

