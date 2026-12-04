# ROUGE

*AI Engineer › Fine-Tuning › Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/rouge

The previous lesson covered BLEU commonly used for translation. This lesson covers ROUGE a related family of metrics that measures overlap between generated and reference text most commonly used for evaluating summarization tasks.

![A generated summary and reference summary with overlap measured from the reference's perspective higher overlap meaning higher ROUGE score](../images/rouge/1785870223648-437470807.png)

*This is exactly what ROUGE measures: how much of a reference summary's content gets captured by a generated summary with more overlap producing a higher score.*

---

## 1. Introduction

### 1.1 What is it?

ROUGE stands for Recall-Oriented Understudy for Gisting Evaluation. It is a family of metrics introduced by Chin-Yew Lin in 2004 that measures word overlap between a generated summary and one or more human written reference summaries.

It was designed around recall which asks how much of the reference content made it into the generated summary. Modern libraries report precision and recall and F1 for every variant. Most papers today quote the F1 value.

### 1.2 Why does it exist?

ROUGE exists because summaries are hard to score by hand at scale. A reference summary written by a person lists the points that matter. Counting how many of its words and word pairs appear in the model summary gives a fast and repeatable signal of whether the key content was captured.

### 1.3 Why should you learn it?

ROUGE is the standard metric reported for summarisation benchmarks such as CNN/DailyMail and XSum. If you fine-tune a model to summarise documents you will be asked for ROUGE numbers and you need to know which variant was used and what its limits are.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Checking whether a student's summary of a chapter captured the key points from a model answer rather than checking every word matches exactly measures the summary's real usefulness. ROUGE checks generated summaries the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech team in Bengaluru fine-tunes a model to summarise long court judgements into short case notes. Lawyers have written reference notes for a few hundred judgements. The team needs a quick way to see whether each new model version captures the same key points before lawyers spend time reviewing it. ROUGE gives that first check.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> BLEU covered in the previous lesson is precision based and was built for translation. ROUGE starts from recall which asks whether the important reference content was captured. That suits summarisation better because missing a key point is usually worse than adding a few extra words.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ROUGE-N | Overlap of n-grams. ROUGE-1 counts single words and ROUGE-2 counts word pairs |
| ROUGE-L | A score based on the longest common subsequence which is the longest in order sequence of words shared by both texts even with gaps |
| ROUGE-Lsum | A summary level ROUGE-L that splits text into sentences first. Often reported for multi sentence summaries |
| Recall | Matched n-grams divided by the number of n-grams in the reference |
| Precision | Matched n-grams divided by the number of n-grams in the generated text |
| F1 | The harmonic mean of precision and recall |

### 3.2 Fundamental principles

BLEU focuses on precision which asks how much of the generated output appears in the reference. ROUGE was built around recall which asks how much of the reference was captured. Recall alone can be gamed by writing a very long summary that contains every word so modern reports use ROUGE F1 which also rewards being concise.

![BLEU focusing on precision how much of the output is correct compared with ROUGE focusing on recall how much of the reference was captured](../images/rouge/1785870226550-499009996.png)

*This comparison is exactly why ROUGE suits summarization where capturing key reference content matters most better than BLEU does.*

### 3.3 Important components

- ROUGE-1 measures single word overlap and reflects content coverage.
- ROUGE-2 measures word pair overlap and rewards fluent phrases that match the reference.
- ROUGE-L uses the longest common subsequence so it rewards matching word order without needing consecutive matches.
- Precision and recall and F1 are computed for each variant.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Lowercase and tokenise the generated summary and the reference. Optionally apply stemming.
> - Count n-grams in both or find their longest common subsequence.
> - Count matches with clipping so a word only matches as many times as it appears in both.
> - Compute precision and recall and F1.
> - Average across the test set.

### 4.2 Internal processing

For ROUGE-N the generated and reference texts are turned into n-gram counts. The overlap is the sum of the minimum count of each shared n-gram. Recall divides the overlap by the reference n-gram count and precision divides it by the generated n-gram count. For ROUGE-L a dynamic programming table finds the longest common subsequence and its length takes the place of the overlap. When there are several references a library either takes the best score or averages depending on its settings.

![A generated summary compared with a human-written reference summary measuring how much reference content was captured combined into a ROUGE score](../images/rouge/1785870229908-765995244.png)

*This flow is exactly how ROUGE evaluates whether a generated summary successfully captured the important content from its reference.*

### 4.3 Data flow

Data flows from document and reference pairs to the model and then to generated summaries. Both texts go through the same tokeniser and optional stemmer. The scorer returns precision and recall and F1 per variant per example and these are averaged over the test set.

![Common ROUGE variants including ROUGE-N measuring overlap of word groups and ROUGE-L based on longest common subsequence overlap](../images/rouge/1785870233138-295111410.png)

*This is exactly the set of specific metrics typically reported together when evaluating a summarization system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A summarisation model generates summaries for a held out test set. A scorer compares each with its human reference and the averaged ROUGE-1 ROUGE-2 and ROUGE-L scores are stored per model version for comparison.

![A summarization model evaluated by comparing generated to human reference summaries ROUGE scores computed used to compare model quality](../images/rouge/1785870236882-989638263.png)

*This end-to-end view is exactly how ROUGE fits into evaluating and comparing summarization systems.*

### 5.2 Component interaction

- The next lesson covers BERTScore using embeddings to compare meaning rather than exact words.
- This connects directly to BLEU covered in the previous lesson as a related overlap based metric with a precision focus.
- It also connects to sequence-to-sequence loss covered in the Loss Functions module since encoder decoder summarisation models such as BART and T5 are trained with that loss.

### 5.3 Scalability considerations

ROUGE computes quickly across large test sets because it only counts tokens and needs no extra model. ROUGE-L uses an LCS table whose size is the product of the two lengths which is still cheap for summary sized texts.

### 5.4 Where it fits in production

Production summarisation teams report ROUGE across model versions as a quick regression check. Final decisions usually also include human review or an LLM judge because ROUGE cannot tell whether a summary is factually faithful.

---

## 6. Examples

### 6.1 Beginner example

Score one generated summary with the rouge-score package from Google Research. Note that the reference is passed first and the prediction second.

```python
from rouge_score import rouge_scorer

scorer = rouge_scorer.RougeScorer(["rouge1", "rouge2", "rougeL"], use_stemmer=True)

reference = "The quarterly report shows strong growth overall."
generated = "The report shows strong quarterly growth."

scores = scorer.score(reference, generated)
for name, s in scores.items():
    print(f"{name:<7} P={s.precision:.3f} R={s.recall:.3f} F1={s.fmeasure:.3f}")

```

Because the library lowercases and strips punctuation and stems both texts the same way this pair should give the same numbers as the manual version in section 7.

### 6.2 Intermediate example

For a full test set loop over every document and reference pair and average the F1 values for each variant. Keep the per example scores. Sorting by ROUGE-2 shows the summaries that differ most from the references which are the best ones to read by hand.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team tracks ROUGE-1 and ROUGE-2 and ROUGE-L F1 for each version of its summary model. A new version raised ROUGE by two points but human reviewers found it copied long sentences from the source. The team now also tracks summary length and a faithfulness check before release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an implementation of ROUGE-N with clipped counts and ROUGE-L with a longest common subsequence table. Both return precision and recall and F1.

```python
from collections import Counter

def ngrams(tokens, n):
    return Counter(tuple(tokens[i:i + n]) for i in range(len(tokens) - n + 1))

def prf(overlap, generated_total, reference_total):
    precision = overlap / generated_total if generated_total else 0.0
    recall = overlap / reference_total if reference_total else 0.0
    f1 = 2 * precision * recall / (precision + recall) if overlap else 0.0
    return precision, recall, f1

def rouge_n(generated, reference, n):
    gen, ref = ngrams(generated, n), ngrams(reference, n)
    overlap = sum((gen & ref).values())
    return prf(overlap, sum(gen.values()), sum(ref.values()))

def lcs_length(a, b):
    table = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(1, len(a) + 1):
        for j in range(1, len(b) + 1):
            if a[i - 1] == b[j - 1]:
                table[i][j] = table[i - 1][j - 1] + 1
            else:
                table[i][j] = max(table[i - 1][j], table[i][j - 1])
    return table[-1][-1]

def rouge_l(generated, reference):
    return prf(lcs_length(generated, reference), len(generated), len(reference))

if __name__ == "__main__":
    generated = "the report shows strong quarterly growth".split()
    reference = "the quarterly report shows strong growth overall".split()

    for name, (p, r, f) in [
        ("ROUGE-1", rouge_n(generated, reference, 1)),
        ("ROUGE-2", rouge_n(generated, reference, 2)),
        ("ROUGE-L", rouge_l(generated, reference)),
    ]:
        print(f"{name}  P={p:.3f} R={r:.3f} F1={f:.3f}")

```

Running the file prints:

```text
ROUGE-1  P=1.000 R=0.857 F1=0.923
ROUGE-2  P=0.400 R=0.333 F1=0.364
ROUGE-L  P=0.833 R=0.714 F1=0.769
```

### 7.2 Code explanation

- ngrams returns a Counter so repeated n-grams are counted correctly. The & operator keeps the minimum count which is the clipping step.
- rouge_n divides the overlap by the generated total for precision and by the reference total for recall.
- ROUGE-1 recall is 0.857 because six of the seven reference words appear. Precision is 1.0 because every generated word is in the reference.
- ROUGE-2 is much lower because the word order differs so only report shows and shows strong match as pairs.
- ROUGE-L finds the in order subsequence the report shows strong growth of length 5 giving recall 5 out of 7.

### 7.3 Best coding practices

- Use the rouge-score package or Hugging Face Evaluate rather than a manual version for reported numbers.
- Report ROUGE-1 and ROUGE-2 and ROUGE-L together and say whether you report F1 or recall.
- State whether stemming was used because it changes the scores.
- Use ROUGE-Lsum with newline separated sentences for multi sentence summaries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- rouge-score from Google Research is the most widely used Python implementation. Its RougeScorer supports stemming and ROUGE-Lsum.
- Hugging Face Evaluate provides a rouge metric that wraps rouge-score and returns aggregated F1 values.
- The original ROUGE-1.5.5 Perl script is still referenced in older papers. Scores from it can differ slightly from Python versions.

### 8.2 Frameworks

Summarisation evaluation frameworks usually include ROUGE as a built-in metric next to BERTScore and LLM judge metrics.

### 8.3 Tools

Summarisation benchmarks such as CNN/DailyMail and XSum report ROUGE-1 and ROUGE-2 and ROUGE-L F1 as their main scores.

### 8.4 When to use each

Use ROUGE for summarisation and other tasks where capturing reference content matters. Use BERTScore when paraphrasing is common. Use a faithfulness check when the summary must not add facts that the source does not support.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- ROUGE is fast to compute and widely used for summarization evaluation.
- Its recall focus suits summarization where capturing key content matters most.

### 9.2 Drawbacks

- ROUGE measures surface word overlap and not meaning.
- It undervalues a good summary that paraphrases the reference.
- It cannot detect factual errors. A summary that drops the word not and reverses the meaning can still score high.
- It depends on the quality of the reference summaries. A single reference covers only one valid way to summarise.

### 9.3 Trade-offs

ROUGE trades semantic understanding for a fast simple widely standardized comparison method suited to summarization.

### 9.4 Common mistakes

- Relying on ROUGE alone without semantic metrics like BERTScore covered in the next lesson.
- Comparing ROUGE numbers computed with different tokenisation or stemming settings.
- Comparing a recall number from one paper with an F1 number from another.
- Letting a model produce much longer summaries which inflates recall.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reports multiple ROUGE variants together like ROUGE-1 ROUGE-2 and ROUGE-L for a comprehensive summarization evaluation.

### 10.2 Optimization techniques

Use a standardized library for computing ROUGE to ensure scores are consistent and comparable across evaluations.

### 10.3 Performance recommendations

Pair ROUGE with semantic evaluation metrics and human review for a fuller picture of summarization quality.

---

## 11. Real Company Usage

### 11.1 Google

Google Research maintains the rouge-score Python package which is widely used to report ROUGE in papers including summarisation work such as PEGASUS.

### 11.2 OpenAI

OpenAI's 2020 paper Learning to Summarize from Human Feedback showed that optimising for human preference produced summaries people preferred even when ROUGE did not capture the improvement.

### 11.3 Meta

Meta's BART paper reported ROUGE-1 and ROUGE-2 and ROUGE-L on CNN/DailyMail and XSum to compare summarisation quality.

### 11.4 Hugging Face

Hugging Face summarisation examples and the Evaluate library use ROUGE as the default metric for summarisation fine-tuning.

### 11.5 Amazon

Amazon SageMaker Clarify foundation model evaluations include ROUGE as an accuracy metric for text summarisation tasks.

### 11.6 Microsoft

Microsoft research papers on summarisation report ROUGE scores on standard datasets such as CNN/DailyMail.

### 11.7 Production architecture

A typical production summarisation pipeline computes ROUGE F1 on a fixed test set for every model version and pairs it with BERTScore and a small human or LLM judge review of faithfulness.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that computes ROUGE-1 and ROUGE-2 and ROUGE-L with precision and recall and F1 and compare its output with the rouge-score package on ten summary pairs.

### 12.2 Step-by-step implementation

1. Implement clipped n-gram overlap and LCS as in section 7.
2. Test with several generated and reference summary pairs including very long and very short summaries.
3. Compare your numbers with rouge-score with and without stemming.
4. Note which variant best matches your own judgement of the summaries.

### 12.3 Production-ready approach

A production-ready approach uses a standardized library like rouge-score reports multiple ROUGE variants and pairs results with semantic metrics and human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing ROUGE with different tokenisation or stemming between runs which makes scores incomparable. Another is passing the prediction and reference in the wrong order which swaps precision and recall.

### 13.2 Debugging techniques

When ROUGE scores seem inconsistent across evaluations verify tokenization and preprocessing steps match exactly.

### 13.3 Monitoring

Track ROUGE scores across model versions and releases to monitor summarization quality trends.

### 13.4 Logging

Log the exact ROUGE variant tokenizer and reference set used for every evaluation.

### 13.5 Security

Ensure reference summary datasets are properly licensed and do not contain sensitive content.

### 13.6 Cost optimization

ROUGE's fast computation makes it a low-cost metric to track continuously across many model evaluation runs.

---

## 14. Summary

### 14.1 Key takeaways

- ROUGE measures overlap between generated and reference text focusing on recall.
- Common variants include ROUGE-N and ROUGE-L.
- It is the standard metric reported for summarization tasks.

### 14.2 Important points to remember

- Report multiple ROUGE variants together for a comprehensive evaluation.
- Pair ROUGE with semantic metrics and human review.
- The next lesson covers BERTScore using embeddings to compare meaning rather than exact words.

### 14.3 Quick revision

ROUGE measures overlap between generated and reference text focusing on recall making it the standard metric for evaluating summarization tasks. The next lesson covers BERTScore using embeddings to compare meaning rather than exact words.

