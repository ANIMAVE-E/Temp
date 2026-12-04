# BLEU

*AI Engineer › AI Safety & Evaluation › Generation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/bleu

Perplexity tells you how well a model predicts text but it does not compare a specific output with a correct answer. This lesson covers BLEU a metric that compares generated text against a reference text by counting overlapping word groups. It is most commonly used for evaluating machine translation.

![Generated text and reference text with overlapping word groups counted higher overlap meaning higher BLEU score](../images/bleu/1785870121605-57481310.png)

*This is exactly what BLEU does: it counts overlapping word groups between generated text and a reference with more overlap producing a higher score.*

---

## 1. Introduction

### 1.1 What is it?

BLEU stands for Bilingual Evaluation Understudy. It was introduced by Papineni and colleagues at IBM in 2002. It scores a generated text by checking how many of its word groups called n-grams also appear in one or more reference translations.

The score combines precision for 1-grams up to 4-grams using a geometric mean and multiplies it by a brevity penalty that punishes outputs shorter than the reference. It is usually reported on a 0 to 100 scale and computed over a whole test set rather than one sentence.

### 1.2 Why does it exist?

BLEU exists because human evaluation of translation is slow and expensive. Researchers needed an automatic score that roughly tracks human judgement so they could compare systems every day. Exact match is too strict because many phrasings are valid. Counting shared n-grams gives partial credit for close outputs.

### 1.3 Why should you learn it?

BLEU is still one of the most reported metrics in translation papers and model cards. If you fine-tune a model to translate between English and Hindi or Tamil you will need to compute it correctly and also know why newer metrics such as chrF and COMET are often preferred.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Grading an essay based on how many key phrases it shares with a model answer rather than requiring an exact word-for-word match gives credit for valid alternative phrasing. BLEU grades generated text this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building English to Hindi translation for railway announcements needs to compare model versions every week. Human review of thousands of sentences each time is not possible. BLEU against reference translations gives a fast first signal even when the generated wording differs slightly from the reference.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Perplexity covered earlier in this course measures how confidently a model predicts text. BLEU instead measures how closely an actual generated output matches a specific reference answer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| N-gram | A group of n consecutive words. Translation BLEU uses 1-grams to 4-grams |
| Clipped precision | Matched n-grams divided by generated n-grams where each n-gram can match only as many times as it appears in the reference |
| Geometric mean | The average of the log precisions turned back with exp. If any precision is zero the result is zero |
| Brevity penalty | A factor below 1 applied when the total output length is shorter than the reference length |
| Corpus BLEU | BLEU computed from counts summed over the whole test set. This is the standard way to report it |
| chrF | A related metric that uses character n-grams. It works better for languages with rich word forms such as Hindi and Tamil |

### 3.2 Fundamental principles

Exact match requires an identical output. BLEU rewards partial overlap in word sequences so close but imperfect outputs get credit. Precision alone could be gamed by outputting a few safe words so the brevity penalty keeps short outputs from scoring well. Clipping stops a model from scoring by repeating a common word such as the many times.

![Exact match requiring an identical output to count compared with BLEU rewarding partial overlap in word sequences](../images/bleu/1785870124336-858994161.png)

*This comparison is exactly why BLEU suits generation tasks better than a strict exact match requirement.*

### 3.3 Important components

- Clipped n-gram precision for n from 1 to 4.
- The geometric mean that combines the four precisions.
- The brevity penalty which is 1 when the output is longer than the reference and exp of 1 minus reference length over output length otherwise.
- The tokenisation scheme which must be fixed for scores to be comparable.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise every generated output and its reference in the same way.
> - For n from 1 to 4 count clipped n-gram matches and total generated n-grams across the test set.
> - Divide to get four precisions and take their geometric mean.
> - Multiply by the brevity penalty based on total lengths.
> - Multiply by 100 to report the score.

### 4.2 Internal processing

BLEU = BP x exp of the average of log p1 to log p4. Each p is a clipped precision summed over the test set. The brevity penalty BP is 1 if the total output length c is greater than the total reference length r and exp(1 minus r over c) otherwise. Because the geometric mean becomes zero when any precision is zero sentence level BLEU on short sentences is often zero. That is why BLEU is reported at corpus level and why smoothed variants exist for single sentences.

![A generated translation compared against a reference text matching word groups of different lengths counted combined into a single BLEU score](../images/bleu/1785870126432-249529113.png)

*This flow is exactly how BLEU converts a comparison between generated and reference text into one standardized number.*

### 4.3 Data flow

Data flows from source sentences to the model and then to outputs. Outputs and references are tokenised the same way. Counts are summed across the test set and turned into one score. BLEU is most commonly used for machine translation and sometimes for other tasks with a close reference such as code or data to text generation.

![BLEU most commonly used for machine translation evaluation and any task comparing generated text to a reference](../images/bleu/1785870129849-388037625.png)

*This is exactly the kind of task BLEU was originally designed for and remains widely used in today.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A translation model generates outputs for a fixed test set such as FLORES-200. A scorer like sacreBLEU computes corpus BLEU and chrF against the references and stores them with a signature that records tokenisation and settings. Scores are compared across model versions.

![A model generating text for a test set compared to reference text BLEU score computed used to compare translation or generation quality](../images/bleu/1785870131795-90738689.png)

*This end-to-end view is exactly how BLEU fits into evaluating a translation or text generation system against a labeled test set.*

### 5.2 Component interaction

- The next lesson covers ROUGE a similar metric commonly used for summarisation.
- This connects directly to sequence-to-sequence loss covered in the Loss Functions module since translation models are trained with that loss and evaluated with BLEU.
- It also connects to benchmark evaluation covered later in this module where BLEU is often one of several reported metrics.

### 5.3 Scalability considerations

BLEU computes quickly even across large test sets since it only counts n-grams and runs no extra model. The cost of an evaluation run is almost entirely the time spent generating translations.

### 5.4 Where it fits in production

Translation teams report BLEU and chrF in research and use them as regression checks. Release decisions increasingly rely on neural metrics such as COMET plus human evaluation because BLEU differences of one or two points often do not match human preference.

---

## 6. Examples

### 6.1 Beginner example

Compute BLEU and chrF with sacreBLEU the standard library. Printing the result shows the score and a signature that records the settings so others can reproduce it.

```python
import sacrebleu

hypotheses = [
    "the train to mumbai departs at six in the morning",
    "please keep the ticket ready for checking",
]
references = [[
    "the train to mumbai leaves at six in the morning",
    "please keep your ticket ready for checking",
]]

bleu = sacrebleu.corpus_bleu(hypotheses, references)
chrf = sacrebleu.corpus_chrf(hypotheses, references)

print(bleu)
print(chrf)

```

### 6.2 Intermediate example

For a full test set pass all outputs as one list and the references as one or more lists of the same length. Each extra list is another set of references. With several references an n-gram can match any of them so valid alternative phrasings get credit. Compare BLEU and chrF across model versions and read the sentences where the two metrics disagree.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A translation team tracks sacreBLEU and chrF on a fixed English to Hindi test set for every model version. A new version gains one BLEU point but a human review finds it often drops honorifics. The team adds a small human check before each release because BLEU could not see the problem.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete corpus BLEU implementation with clipped precision for 1-grams to 4-grams and a brevity penalty. It matches the standard formula though real libraries also fix tokenisation.

```python
import math
from collections import Counter

def ngrams(tokens, n):
    return Counter(tuple(tokens[i:i + n]) for i in range(len(tokens) - n + 1))

def corpus_bleu(hypotheses, references, max_n=4):
    matches = [0] * max_n
    totals = [0] * max_n
    hyp_len = ref_len = 0
    for hyp, ref in zip(hypotheses, references):
        hyp_len += len(hyp)
        ref_len += len(ref)
        for n in range(1, max_n + 1):
            hyp_counts = ngrams(hyp, n)
            ref_counts = ngrams(ref, n)
            matches[n - 1] += sum((hyp_counts & ref_counts).values())
            totals[n - 1] += sum(hyp_counts.values())
    precisions = [m / t if t else 0.0 for m, t in zip(matches, totals)]
    if min(precisions) == 0:
        return 0.0, precisions, 1.0
    log_avg = sum(math.log(p) for p in precisions) / max_n
    brevity_penalty = 1.0 if hyp_len > ref_len else math.exp(1 - ref_len / hyp_len)
    return 100 * brevity_penalty * math.exp(log_avg), precisions, brevity_penalty

if __name__ == "__main__":
    references = [
        "the train to mumbai leaves at six in the morning".split(),
        "please keep your ticket ready for checking".split(),
    ]
    hypotheses = [
        "the train to mumbai departs at six in the morning".split(),
        "please keep the ticket ready for checking".split(),
    ]
    score, precisions, bp = corpus_bleu(hypotheses, references)
    for n, p in enumerate(precisions, start=1):
        print(f"{n}-gram precision: {p:.3f}")
    print(f"Brevity penalty: {bp:.3f}")
    print(f"BLEU: {score:.2f}")

    short = [["the", "train", "to", "mumbai"]]
    score, _, bp = corpus_bleu(short, references[:1])
    print(f"Short output BLEU: {score:.2f} (brevity penalty {bp:.3f})")

```

Running the file prints:

```text
1-gram precision: 0.882
2-gram precision: 0.733
3-gram precision: 0.538
4-gram precision: 0.364
Brevity penalty: 1.000
BLEU: 59.66
Short output BLEU: 22.31 (brevity penalty 0.223)
```

### 7.2 Code explanation

- ngrams returns Counter objects and the & operator keeps the minimum count which is the clipping step.
- Counts are summed over both sentences before dividing which is what corpus BLEU means.
- Precision drops as n grows because one changed word breaks several longer n-grams. Here departs breaks four of the seven 4-grams in the first sentence and the breaks three of the four in the second.
- The total output length equals the reference length so the brevity penalty is 1.
- The short output matches perfectly at every n-gram level but is only 4 words against 10. The brevity penalty of 0.223 pulls its BLEU down to 22.31.

### 7.3 Best coding practices

- Use sacreBLEU for reported numbers and include its signature string.
- Never compare BLEU numbers computed with different tokenisation.
- Report chrF next to BLEU for Indian languages and other languages with many word forms.
- Use multiple references when available.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sacreBLEU is the standard library for BLEU and chrF and TER and prints a reproducibility signature.
- Hugging Face Evaluate provides bleu and sacrebleu metrics.
- Unbabel COMET is a neural metric trained on human ratings that is now widely used next to BLEU.

### 8.2 Frameworks

Most translation evaluation frameworks include BLEU as a standard built-in metric. Shared tasks such as WMT now rank systems mainly with human evaluation and neural metrics while still reporting BLEU.

### 8.3 Tools

Benchmarks such as FLORES-200 and WMT test sets are commonly reported with BLEU and chrF. FLORES-200 covers many Indian languages.

### 8.4 When to use each

Use BLEU when you need a number comparable with older papers. Use chrF for morphologically rich languages. Use COMET or human evaluation for release decisions. Use ROUGE from the next lesson for summarisation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- BLEU is fast to compute and widely understood across the field.
- It rewards partial overlap giving credit for close but not identical outputs.

### 9.2 Drawbacks

- BLEU measures surface word overlap and not meaning.
- It penalises valid outputs that use different wording from the reference.
- Sentence level BLEU is unstable and often zero on short sentences.
- Scores change with tokenisation so numbers from different setups are not comparable.

### 9.3 Trade-offs

BLEU trades semantic understanding for a fast simple widely standardized comparison method.

### 9.4 Common mistakes

- Relying on BLEU alone without semantic metrics like BERTScore covered later in this module.
- Comparing BLEU scores computed with different tokenisation or preprocessing.
- Averaging sentence level BLEU instead of computing corpus BLEU.
- Treating a one point BLEU gain as a clear quality improvement without human checks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a standardized library like sacreBLEU to ensure BLEU scores are computed consistently and comparably.

### 10.2 Optimization techniques

Use multiple reference translations when possible since BLEU becomes more reliable with a broader set of valid references.

### 10.3 Performance recommendations

Pair BLEU with semantic evaluation metrics for a fuller picture of generation quality rather than relying on it alone.

---

## 11. Real Company Usage

### 11.1 IBM

BLEU was introduced by researchers at IBM in the 2002 paper BLEU: a Method for Automatic Evaluation of Machine Translation.

### 11.2 Google

Google's 2017 Transformer paper Attention Is All You Need reported its translation results as BLEU on the WMT 2014 English to German and English to French tasks.

### 11.3 Meta

Meta's No Language Left Behind project reported spBLEU and chrF++ on the FLORES-200 benchmark which covers 200 languages.

### 11.4 OpenAI

The GPT-3 paper reported BLEU on WMT translation tasks to measure few shot translation ability.

### 11.5 AI4Bharat

AI4Bharat's IndicTrans2 models for the 22 scheduled Indian languages report chrF++ as the main metric along with BLEU.

### 11.6 Microsoft

Microsoft researchers published the 2021 study To Ship or Not to Ship which compared metrics against human judgements across many systems and recommended neural metrics such as COMET over BLEU for deciding between systems.

### 11.7 Production architecture

A typical production translation pipeline computes sacreBLEU and chrF and COMET on fixed test sets for every model version and adds human review for the final decision.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that computes corpus BLEU with clipping and a brevity penalty and check that it agrees with sacreBLEU on a small test set.

### 12.2 Step-by-step implementation

1. Implement clipped n-gram counting and the brevity penalty.
2. Test with good outputs and very short outputs and repeated word outputs.
3. Compare your score with sacreBLEU using the same tokenisation.
4. Compute chrF on the same data and note where the two disagree.

### 12.3 Production-ready approach

A production-ready approach uses sacreBLEU with a recorded signature and reports chrF and a neural metric next to BLEU with human review for release decisions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing BLEU with inconsistent tokenization between runs making scores incomparable across evaluations.

### 13.2 Debugging techniques

When BLEU scores seem inconsistent across evaluations verify tokenization and preprocessing steps match exactly.

### 13.3 Monitoring

Track BLEU scores across model versions and releases to monitor translation or generation quality trends.

### 13.4 Logging

Log the exact BLEU computation method tokenizer and reference set used for every evaluation.

### 13.5 Security

Ensure reference translation datasets are properly licensed and do not contain sensitive content.

### 13.6 Cost optimization

BLEU's fast computation makes it a low-cost metric to track continuously across many model evaluation runs.

---

## 14. Summary

### 14.1 Key takeaways

- BLEU compares generated text to a reference by counting overlapping n-grams.
- It rewards partial overlap giving credit for close but imperfect matches.
- It remains one of the most widely reported metrics for translation and generation tasks.

### 14.2 Important points to remember

- Use a standardized library like sacreBLEU for consistent comparable results.
- Pair BLEU with semantic metrics since it does not capture meaning directly.
- The next lesson covers ROUGE a similar metric commonly used for summarization.

### 14.3 Quick revision

BLEU compares generated text to a reference by counting overlapping word groups rewarding partial overlap and remaining a standard metric for translation and generation tasks. The next lesson covers ROUGE a similar metric commonly used for summarization.

