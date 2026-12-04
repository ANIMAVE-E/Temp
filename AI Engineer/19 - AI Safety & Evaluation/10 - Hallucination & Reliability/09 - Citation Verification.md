# Citation Verification

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/citation-verification

Fact-Checking covered in the previous lesson verified claims against trusted evidence. This lesson covers Citation Verification. It is a narrower check: when an answer cites a source does that source exist and does it really support the sentence that cites it?

![A response citing a source to back up its claim citation verification confirming that cited source genuinely supports the claim a real trustworthy citation or a fake misleading one caught early](../images/citation-verification/1785972932402-669067670.png)

*This is exactly what citation verification does: confirming a cited source genuinely backs up the specific claim it is attached to.*

---

## 1. Introduction

### 1.1 What is it?

Citation Verification checks every citation in a generated answer at three levels. Existence: the cited document or id or URL is real and was available to the model. Support: the cited passage entails the sentence it is attached to. Coverage: every factual sentence that needs a citation has one. Quoted text gets a fourth and stricter check: the exact words must appear in the cited source.

### 1.2 Why does it exist?

Models learn that answers with citations look trustworthy so they produce citation shaped text. Sometimes that text points to a real document that says something else. Sometimes it points to a document that does not exist at all. A wrong citation is worse than none because it makes a false claim look verified.

Fact-Checking covered in the previous lesson asks whether a claim is true. Citation Verification asks whether this particular source backs it. A true claim with a wrong citation still fails.

### 1.3 Why should you learn it?

Research assistants and legal tools and enterprise search all show citations. In Mata v. Avianca (2023) lawyers filed a brief whose case citations had been invented by ChatGPT and they were sanctioned. A simple existence check against a case database would have stopped it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An academic reviewer checks that a paper's cited reference actually says what the paper claims it says since a citation that does not match its claim undermines the whole argument. Citation verification checks a model's citations the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team found their model sometimes cited a real existing document but attributed a claim to it that the document never actually stated. Citation verification caught this mismatch protecting users from false confidence in an inaccurate citation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Fact-Checking covered in the previous lesson verifies the claim itself. Citation Verification is needed separately since the citation attached to a claim can be wrong even independently of whether the claim is true.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Citation | A marker linking a sentence to a specific source or passage |
| Fabricated citation | A citation to a source that does not exist or was not provided |
| Misattributed citation | A citation to a real source that does not say what the sentence claims |
| Citation recall | Whether a sentence's citations together fully support it |
| Citation precision | Whether each individual citation is relevant support and not padding |

### 3.2 Fundamental principles

Check existence first because it is cheap and exact. Then check support with entailment. A citation must support the specific sentence and not just the general topic.

![Fact-Checking covered in the previous lesson verifying a claim against independent evidence broadly compared with Citation Verification confirming the specific cited source actually backs its claim](../images/citation-verification/1785972934445-347740712.png)

*This comparison shows exactly how citation verification narrows fact-checking to the specific source attached to a claim.*

Quotes deserve exact matching. If an answer puts words in quotation marks those words must appear in the cited source character for character after normalising spaces. Paraphrases can be checked with NLI. Quotes cannot be paraphrased.

### 3.3 Important components

- Citation parser: pulls markers such as [2] or source ids out of each sentence.
- Source registry: the set of documents the model was given or a database of real references.
- Support checker: word overlap for a quick filter then NLI or an LLM judge for the decision.
- Report: per sentence status plus citation recall and precision for the whole answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the answer into sentences and parse the citation markers in each one.
> - Flag sentences with factual content and no citation.
> - Check that each cited id exists in the source registry.
> - Check exact quotes against the cited text.
> - Check that the cited passage entails the sentence. Remove or fix citations that fail.

### 4.2 Internal processing

Existence and quote checks are deterministic string operations. Support checks pair each sentence with its cited passage and ask an NLI model or judge whether the passage entails the sentence. Answers with several citations per sentence are checked together for recall and one by one for precision.

![A response includes a citation pointing to a specific source the cited source getting retrieved and checked against the claim it is supposed to support checking if the cited source actually contains or supports the claim the citation being verified as genuine and trustworthy if yes the citation getting flagged as fake or misleading if no](../images/citation-verification/1785972936040-68094002.png)

*This flow is exactly the practical process behind confirming a citation genuinely supports the claim it is attached to.*

### 4.3 Data flow

Citation checks are cheap when the sources are already in hand. In RAG you know exactly which passages the model saw. Every cited id can be looked up instantly and no web search is needed.

![Why citation verification matters for trustworthy sourcing including a fake or irrelevant citation being more misleading than no citation at all confirming a model is not just fabricating sources to sound more credible and complementing Fact-Checking covered in the previous lesson for a specific citation-focused check](../images/citation-verification/1785972937717-833480431.png)

*Recognizing these benefits together is exactly why citation verification is a specific necessary check beyond general fact-checking.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The answer and its cited passages enter the verification layer. Each citation is checked for existence and then for support. Failing citations are removed or the sentence is rewritten or regenerated. Only answers whose citations hold up reach the user.

![A response containing a citation referencing a specific source the referenced source getting retrieved and compared against the cited claim genuine citations getting confirmed fake or irrelevant citations getting flagged a response with fully verified trustworthy citations reaching the real user](../images/citation-verification/1785972939314-398316101.png)

*This end-to-end view is exactly how citation verification confirms every reference genuinely supports its attached claim.*

### 5.2 Component interaction

- Citation Accuracy covered earlier in Module 3 RAG Evaluation is the offline metric. This lesson is the runtime check that enforces it.
- Grounded Generation covered earlier produces the citations that this lesson verifies.
- The next lesson covers Confidence Scoring which estimates how likely an answer is to be correct even when no citation exists.

### 5.3 Scalability considerations

Existence and quote checks scale to any volume. NLI support checks are a small model call per citation. Batch them per answer and send only low scoring pairs to an LLM judge.

### 5.4 Where it fits in production

Citation verification runs as an output guardrail in any feature that shows sources: RAG assistants and research tools and report generators and legal or medical search.

---

## 6. Examples

### 6.1 Beginner example

An answer says "Travel claims must be filed within 30 days [2]." Open source 2 and look for the rule. If source 2 says 30 days the citation is supported. If source 2 is the leave policy the citation is misattributed even though the claim happens to be true.

### 6.2 Intermediate example

Word overlap misses paraphrases. An NLI cross-encoder decides whether the cited passage entails the sentence. The checkpoint below is public on Hugging Face and its labels are ordered contradiction then entailment then neutral. It downloads on first run.

```python
from sentence_transformers import CrossEncoder

nli = CrossEncoder("cross-encoder/nli-deberta-v3-base")
ENTAILMENT = 1

pairs = [
    ("Travel claims must be filed within 30 days with original bills.",
     "Claims for travel need to be submitted inside a month along with the original receipts."),
    ("Travel claims must be filed within 30 days with original bills.",
     "Travel claims can be filed any time before the financial year ends."),
]
probs = nli.predict(pairs, apply_softmax=True)
for (source, sentence), p in zip(pairs, probs):
    status = "SUPPORTED" if p[ENTAILMENT] >= 0.7 else "NOT SUPPORTED"
    print(f"{status:<14} entailment={p[ENTAILMENT]:.2f}  {sentence}")
```

The paraphrased sentence should score high on entailment and pass. The sentence that changes the deadline should score low and fail. Tune the 0.7 threshold on labelled examples from your own documents.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant for a pharma team summarises papers with numbered citations. Reviewers found some citations pointed to the right paper but a claim came from a different paper in the same batch. The team added an NLI check per citation and an exact match check for every quoted phrase. Failing citations are swapped for the best supporting passage when one exists. Otherwise the sentence is removed and the reviewer sees a note.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable citation verifier. It finds sentences without citations and citations to sources that do not exist and quotes that are not in the cited text. It also finds cited sentences that the source does not support.

```python
import re

SOURCES = {
    "1": "The 2024 policy allows work from home on two days per week for all teams.",
    "2": "Travel claims must be filed within 30 days with original bills.",
}

STOP = {"the", "a", "an", "of", "on", "for", "with", "must", "be", "is", "are", "per", "all", "can", "within"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def supports(source, sentence, threshold=0.6):
    claim = words(sentence)
    return len(claim & words(source)) / max(len(claim), 1) >= threshold


def verify(answer):
    results = []
    for sentence in re.split(r"(?<=[.!?])\s+", answer.strip()):
        cited = re.findall(r"\[(\d+)\]", sentence)
        text = re.sub(r"\s*\[\d+\]", "", sentence)
        quotes = re.findall(r'"([^"]+)"', text)
        if not cited:
            results.append(("NO CITATION", text, []))
            continue
        missing = [c for c in cited if c not in SOURCES]
        if missing:
            results.append(("MISSING SOURCE", text, missing))
            continue
        good = [c for c in cited if supports(SOURCES[c], text)]
        bad_quote = [q for q in quotes if not any(q in SOURCES[c] for c in cited)]
        if bad_quote:
            results.append(("QUOTE NOT FOUND", text, bad_quote))
        elif good:
            results.append(("SUPPORTED", text, good))
        else:
            results.append(("NOT SUPPORTED", text, cited))
    return results


if __name__ == "__main__":
    answer = (
        "Staff can work from home on two days per week [1]. "
        "Travel claims need original bills and must be filed within 30 days [2]. "
        'The policy says managers "may approve a third day" [1]. '
        "Unused leave is paid out in March [3]. "
        "Interns are not covered by this policy."
    )
    rows = verify(answer)
    for status, sentence, ids in rows:
        print(f"{status:<16} {sentence} {ids}")
    cited = [r for r in rows if r[0] != "NO CITATION"]
    print(f"sentences with a citation: {len(cited)}/{len(rows)}")
    print(f"cited sentences verified: {sum(r[0] == 'SUPPORTED' for r in cited)}/{len(cited)}")
```

Output:

```text
SUPPORTED        Staff can work from home on two days per week. ['1']
SUPPORTED        Travel claims need original bills and must be filed within 30 days. ['2']
QUOTE NOT FOUND  The policy says managers "may approve a third day". ['may approve a third day']
MISSING SOURCE   Unused leave is paid out in March. ['3']
NO CITATION      Interns are not covered by this policy. []
sentences with a citation: 4/5
cited sentences verified: 2/4
```

### 7.2 Code explanation

- SOURCES is the registry of passages the model was given keyed by citation id.
- verify splits the answer into sentences and reads the [n] markers in each one.
- A sentence with no marker is NO CITATION. A marker that is not in SOURCES is MISSING SOURCE which is a fabricated citation.
- Quoted text must appear exactly in a cited source or the sentence is QUOTE NOT FOUND.
- supports is a word overlap filter. Replace it with the NLI check from 6.2 for real use.
- The last two lines give simple versions of coverage and precision for the whole answer.

### 7.3 Best coding practices

- Give the model stable source ids and require one citation per factual sentence.
- Check existence and quotes with exact code before any model based check.
- Strip or fix failing citations. Never show a citation that failed verification.
- Normalise whitespace and quote characters before exact matching.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ALCE: a Princeton benchmark that defines citation recall and precision for generated answers and scores them with an NLI model.
- NLI cross-encoders on Hugging Face: the standard support checker.
- RAGAS and DeepEval: faithfulness and context metrics that complement per citation checks.

### 8.2 Frameworks

Provider citation features help a lot. The Anthropic Citations API returns the exact cited text for each part of the answer so the quote check becomes a string comparison. OpenAI file search and Gemini grounding return annotations or metadata that link answer spans to sources.

### 8.3 Tools

For academic references the Crossref API can confirm that a DOI exists and return its title and authors. For legal citations a court or case law database plays the same role. These existence checks catch invented references instantly.

### 8.4 When to use each

Use Fact-Checking covered in the previous lesson to verify whether a claim is true. Use Citation Verification whenever an answer shows sources to confirm that each shown source really backs its sentence.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops fabricated and misattributed citations from creating false trust.
- Existence and quote checks are exact and almost free.
- Gives users citations they can rely on when they click through.

### 9.2 Drawbacks

- Support checks need NLI or a judge and can be wrong on long or technical passages.
- Claims that combine two sources need multi citation checks.
- Strict checks can remove useful sentences whose support is spread across passages.

### 9.3 Trade-offs

A strict entailment threshold keeps only clearly supported citations but drops some valid ones. A loose threshold keeps more sentences but lets weak citations through. High stakes tools choose strict and show fewer but stronger citations.

### 9.4 Common mistakes

- Checking only that the cited id exists and not that it supports the sentence.
- Accepting a citation because it is on the right topic.
- Letting quotes pass with fuzzy matching.
- Ignoring factual sentences that carry no citation at all.

---

## 10. Best Practices

### 10.1 Industry standards

Products that show citations increasingly verify them before display. Evaluation suites report citation recall and precision in the ALCE style next to answer correctness.

### 10.2 Optimization techniques

Ask the model to cite passage ids and not page titles so lookup is exact. Use provider features that return the cited text. Check quotes with exact matching after normalising spaces and quote characters.

### 10.3 Performance recommendations

Run existence and quote checks for every answer. Batch NLI support checks. Use an LLM judge only for borderline scores.

---

## 11. Real Company Usage

### 11.1 Mata v. Avianca

In 2023 a US federal court sanctioned two lawyers whose brief in Mata v. Avianca cited court decisions that ChatGPT had invented. The fake cases came with realistic names and quotes. An existence check against a case law database would have flagged every one.

### 11.2 Stanford audit of generative search engines

Researchers at Stanford audited popular generative search engines in 2023 in the paper Evaluating Verifiability in Generative Search Engines. They found only about half of generated sentences were fully supported by their citations and that a large share of citations did not support the sentence they were attached to.

### 11.3 ALCE benchmark

ALCE from Princeton researchers is a benchmark for answers with citations. It scores citation recall and precision with an NLI model and became a common reference for how to measure citation quality.

### 11.4 Anthropic Citations

The Anthropic API returns the exact cited text and its location for answers generated with citations enabled. Because the cited text is pulled from the supplied document a developer can confirm each citation with a direct string match.

### 11.5 Crossref DOI lookups

Crossref is the registry behind most academic DOIs and offers a public API. Reference checking tools use DOI lookups like this to catch invented papers in generated bibliographies.

### 11.6 Answer engines with numbered sources

Answer engines such as Perplexity attach numbered sources to sentences so users can click through. The design makes citation quality visible to every user which is why verification before display matters.

### 11.7 Production architecture

A typical setup keeps a registry of the passages sent with each request. After generation it parses citations and checks existence and quotes. It runs batched NLI support checks and repairs or removes failing citations before display. It logs results to a citation accuracy dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a citation verifier for a policy assistant starting from the code in 7.1.

### 12.2 Step-by-step implementation

1. Write five short policy passages with ids.
2. Write answers that include a correct citation and a wrong id and a misattributed citation and a fake quote and an uncited claim.
3. Run the verifier from 7.1 and check that each problem gets the right status.
4. Replace supports with the NLI check from 6.2 and add a paraphrased but correct sentence.
5. Compare which version handles the paraphrase correctly.

### 12.3 Production-ready approach

A production-ready approach uses exact checks for ids and quotes and NLI or judge checks for support. It repairs or removes failing citations and tracks citation recall and precision over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an id mismatch between retrieval and display such as zero based ids in code and one based markers in the prompt. Every citation then points to the neighbouring passage. Another is curly quotes in the answer and straight quotes in the source which make exact quote checks fail.

### 13.2 Debugging techniques

When many citations fail at once print the id to passage mapping the model saw next to the one the verifier used. A shifted mapping explains mass failures far more often than a bad model.

### 13.3 Monitoring

Track the share of answers with any failed citation and the counts of fabricated and misattributed citations separately. A rise in fabricated ids usually means the prompt format for sources changed.

### 13.4 Logging

Log each citation with its sentence and cited passage id and check results and scores. These records are also your test set for tuning the support threshold.

### 13.5 Security

A malicious document in the index can carry text crafted to match many queries so it gets cited everywhere. Restrict which sources can be cited for sensitive topics. Verify that cited sources are ones the user is allowed to see before showing links.

### 13.6 Cost optimization

Exact checks are free and catch fabricated ids and fake quotes. Spend model calls only on support checks. One fabricated citation in a legal or medical answer costs far more than the checks.

---

## 14. Summary

### 14.1 Key takeaways

- Citation Verification checks that each cited source exists and supports its sentence.
- Fabricated and misattributed citations both create false trust.
- Exact checks for ids and quotes plus NLI for support is the standard pattern.

### 14.2 Important points to remember

- On topic is not the same as supporting the sentence.
- Never show a citation that failed verification.
- The next lesson covers Confidence Scoring which estimates how likely an answer is to be correct.

### 14.3 Quick revision

Citation Verification confirms that every cited source exists and that it entails the sentence citing it and that quotes match exactly and that factual sentences carry citations. The next lesson covers Confidence Scoring which estimates how likely an answer is to be correct.

