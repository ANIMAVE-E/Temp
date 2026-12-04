# Data Deduplication

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/data-deduplication

The previous lesson covered dataset annotation: adding the labels a model learns from. This lesson covers data deduplication. It is the process of removing repeated and near identical examples from a dataset and making sure test examples do not leak into training data.

![Example A and a copy of example A identified as duplicates with one copy removed](../images/data-deduplication/1785847329308-37054143.png)

*This is exactly what data deduplication does: it finds and removes redundant copies of the same or very similar content.*

---

## 1. Introduction

### 1.1 What is it?

Data deduplication is the process of finding examples that are the same or almost the same and keeping only one copy. Exact duplicates are identical after simple normalisation such as lowercasing and removing punctuation. Near duplicates differ slightly such as "What's your refund policy?" and "What is your refund policy?" with the same answer.

### 1.2 Why does it exist?

Duplicates make a model see some examples many more times than others. During fine tuning that pushes the model to memorise those examples and repeat them word for word. Duplicates between the training set and the test set are worse: they make evaluation scores look better than the model really is.

### 1.3 Why should you learn it?

Data from overlapping sources such as tickets help articles and chat logs almost always contains repeats. Research on pretraining data by Lee and others in 2022 found that deduplicating training data reduced how often models output memorised text and made training more efficient. The same idea applies to small fine tuning sets.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A survey where the same person accidentally submitted five responses would skew the results toward that one person's opinion. Data deduplication prevents a training dataset from being skewed this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset collected from multiple overlapping sources can end up with the same example repeated many times deduplication solves this by ensuring each unique example is represented fairly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset annotation covered in the previous lesson adds correct labels deduplication is a separate but equally important check ensuring those labeled examples are not skewed by repetition.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exact duplicate | An example identical to another after normalisation |
| Near duplicate | An example very similar but not identical to another |
| Normalisation | Lowercasing and removing punctuation and extra spaces before comparing |
| Hash | A fixed length fingerprint such as SHA-256 used to spot exact duplicates fast |
| Shingles | Overlapping groups of n words used to compare texts |
| Jaccard similarity | Shared shingles divided by all distinct shingles of two texts. 1 means identical sets |
| MinHash LSH | An approximate method that finds near duplicates in millions of texts without comparing every pair |
| Contamination | Test or benchmark examples that also appear in training data |

### 3.2 Fundamental principles

A dataset with duplicates over represents some patterns. A deduplicated dataset gives each distinct example a fair weight. Two rules guide the work. Remove duplicates inside the training set. Then remove any training example that overlaps with the evaluation set so scores stay honest.

![A dataset with duplicates overrepresenting some patterns compared with a deduplicated dataset giving balanced representation](../images/data-deduplication/1785847331115-580679031.png)

*This comparison is exactly why deduplication matters: it keeps a model from learning a skewed unbalanced view of the data.*

### 3.3 Important components

- Normaliser: puts text into a standard form before comparison.
- Exact matcher: a set of hashes of normalised text.
- Near duplicate matcher: shingles with Jaccard similarity for small sets or MinHash LSH for large ones or embedding similarity for paraphrases.
- Contamination check: compares the evaluation set against the training set.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Normalise each example's text.
> - Hash the normalised text and drop any example whose hash was already seen.
> - Compare the remaining examples with shingle similarity and drop those above a threshold such as 0.6.
> - Compare every evaluation example with the training set and remove overlapping training examples.
> - Log what was removed and why.

### 4.2 Internal processing

Exact matching is cheap so it runs first. Near duplicate checks are more expensive so they only run on what survives. Every removal records the reason such as exact or near 0.75 so the threshold can be reviewed.

![Examples compared for similarity exact or near duplicates found and redundant copies removed](../images/data-deduplication/1785847332577-494070398.png)

*This flow is exactly the standard deduplication pattern keeping just one representative copy of each genuinely unique example.*

### 4.3 Data flow

Duplicates come in three forms: exact copies identical after normalisation near duplicates with small wording changes and paraphrases with the same meaning in different words. Hashing catches the first. Shingles catch the second. Only embedding similarity catches the third.

![Duplicates types including exact duplicates with identical text and near duplicates with very similar text](../images/data-deduplication/1785847334048-349251592.png)

*This is exactly why deduplication needs more than a simple exact match check near duplicates require a similarity-based comparison too.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset goes through normalisation then exact hashing then near duplicate detection then a contamination check against the test set. The outputs are a deduplicated training file and a removal report.

![A raw dataset going through deduplication comparing similarity across examples producing a deduplicated dataset](../images/data-deduplication/1785847335491-372782883.png)

*This end-to-end view is exactly how data deduplication fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers synthetic data generation which can add new examples when real data is too small. Synthetic data often contains many near duplicates so this lesson's methods are used again on it.
- Dataset cleaning earlier in this module fixes bad examples while deduplication removes repeated good ones.
- Embedding similarity from the RAG & Vector Search part of the course is the tool for catching paraphrase duplicates.

### 5.3 Scalability considerations

Comparing every pair of examples is O(n squared) which is fine for a few thousand examples but impossible for millions. MinHash with locality sensitive hashing groups likely duplicates into buckets so only those pairs are compared. For embedding based deduplication a FAISS index finds the nearest neighbours of each example quickly.

### 5.4 Where it fits in production

Production pipelines run exact and near duplicate removal after every new data pull and always run the contamination check before evaluation.

---

## 6. Examples

### 6.1 Beginner example

Removing "what is your refund policy" because after lowercasing and removing punctuation it is identical to "What is your refund policy?".

### 6.2 Intermediate example

Removing "What's your refund policy?" because its word shingles overlap 0.75 with an example already kept.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds a test set for its fine tuned support bot from the same ticket export as the training data. The first evaluation shows 95 percent accuracy. After running a contamination check they find that many test questions also appear in training. With those removed the real accuracy is much lower. The contamination check saved them from shipping on a false number.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a deduplicator that removes exact duplicates with SHA-256 hashes near duplicates with word shingle Jaccard similarity and checks a test set for leakage.

```python
import hashlib
import re

def normalise(text):
    text = text.lower()
    text = re.sub(r"[^\w\s]", "", text)
    return re.sub(r"\s+", " ", text).strip()

def shingles(text, n=3):
    words = normalise(text).split()
    return {" ".join(words[i:i + n]) for i in range(max(1, len(words) - n + 1))}

def jaccard(a, b):
    return len(a & b) / len(a | b)

def deduplicate(examples, threshold=0.6):
    seen_hashes, kept, kept_shingles, removed = set(), [], [], []
    for ex in examples:
        text = ex["prompt"] + " " + ex["response"]
        h = hashlib.sha256(normalise(text).encode()).hexdigest()
        if h in seen_hashes:
            removed.append((ex["prompt"], "exact"))
            continue
        sh = shingles(text)
        best = max((jaccard(sh, other) for other in kept_shingles), default=0.0)
        if best >= threshold:
            removed.append((ex["prompt"], f"near {best:.2f}"))
            continue
        seen_hashes.add(h)
        kept.append(ex)
        kept_shingles.append(sh)
    return kept, removed

if __name__ == "__main__":
    train = [
        {"prompt": "What is your refund policy?", "response": "Refunds are allowed within 30 days of delivery."},
        {"prompt": "what is your refund policy", "response": "Refunds are allowed within 30 days of delivery!"},
        {"prompt": "What's your refund policy?", "response": "Refunds are allowed within 30 days of delivery."},
        {"prompt": "How do I reset my password?", "response": "Use the Forgot password link on the login page."},
        {"prompt": "Can I pay with UPI?", "response": "Yes. UPI is available at checkout."},
    ]
    test = [
        {"prompt": "Can I pay with UPI?", "response": "Yes, UPI is available at checkout."},
        {"prompt": "Do you deliver to Mandla?", "response": "Yes. We deliver to all serviceable PIN codes."},
    ]

    kept, removed = deduplicate(train)
    print(f"Kept {len(kept)} of {len(train)}")
    for prompt, reason in removed:
        print(f"  removed ({reason}): {prompt}")

    train_sh = [shingles(e["prompt"] + " " + e["response"]) for e in kept]
    for t in test:
        score = max(jaccard(shingles(t["prompt"] + " " + t["response"]), s) for s in train_sh)
        print(f"Test '{t['prompt']}' max overlap {score:.2f} -> {'LEAK' if score >= 0.6 else 'ok'}")

```

Running the file prints:

```text
Kept 3 of 5
  removed (exact): what is your refund policy
  removed (near 0.75): What's your refund policy?
Test 'Can I pay with UPI?' max overlap 1.00 -> LEAK
Test 'Do you deliver to Mandla?' max overlap 0.00 -> ok
```

### 7.2 Code explanation

- normalise lowercases text removes punctuation and collapses spaces so trivial differences do not hide duplicates.
- shingles splits text into overlapping three word groups and jaccard measures how many groups two texts share.
- deduplicate first checks the SHA-256 hash of normalised text for exact duplicates and then compares shingles with every kept example for near duplicates.
- The output shows one exact duplicate removed and one near duplicate removed with a score of 0.75.
- The final loop flags the test example that also exists in training as a LEAK. A real paraphrase with different words would score low here which is why embedding similarity is used for paraphrases.

### 7.3 Best coding practices

- Normalise before hashing so case and punctuation do not hide exact duplicates.
- Run cheap exact matching first and expensive similarity checks second.
- Always check evaluation data against training data.
- Record the similarity score for every removal so the threshold can be tuned.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- datasketch: MinHash and MinHash LSH for near duplicate detection at scale.
- text-dedup: a collection of ready made deduplication scripts for Hugging Face datasets.
- sentence-transformers and FAISS: embedding similarity for paraphrase level duplicates.
- rapidfuzz: fast fuzzy string matching for short texts.

### 8.2 Frameworks

For very large corpora Hugging Face's datatrove and NVIDIA NeMo Curator provide distributed MinHash deduplication pipelines.

### 8.3 Tools

A removal report with counts per reason plus a sample of removed pairs is the main tool for checking that the threshold is sensible.

### 8.4 When to use each

Use hashing for every dataset. Add shingle or MinHash similarity once data comes from several overlapping sources. Add embedding similarity when paraphrases are common such as in synthetic data or crowd written questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deduplication stops the model from over learning repeated examples.
- It reduces dataset size and training cost without losing distinct information.
- Contamination checks keep evaluation scores honest.

### 9.2 Drawbacks

- Near duplicate detection can be expensive at large scale.
- An aggressive threshold can remove examples that look similar but have different correct answers.

### 9.3 Trade-offs

A lower similarity threshold removes more duplicates but risks deleting useful variety. A higher one keeps variety but leaves some repetition. Pick it by reading removed pairs near the threshold.

### 9.4 Common mistakes

- Only checking exact duplicates and missing near duplicates with small wording changes.
- Comparing only prompts so two examples with the same question but different correct answers are treated as duplicates.
- Skipping the train test contamination check.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies exact and near duplicate removal plus a contamination check against evaluation sets as standard steps.

### 10.2 Optimization techniques

Use MinHash LSH or a FAISS index instead of naive pairwise comparison for large datasets.

### 10.3 Performance recommendations

Tune the threshold on a sample by labelling a few dozen pairs as duplicate or not and choosing the value that separates them best.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers co authored the 2022 paper Deduplicating Training Data Makes Language Models Better which showed that removing duplicates reduces memorised output.

### 11.2 OpenAI

OpenAI's GPT-3 paper describes fuzzy deduplication of documents with MinHash LSH and a check for overlap between training data and benchmark test sets.

### 11.3 Meta

Meta's Llama papers describe deduplication of pretraining data at the line and document level as part of their data pipeline.

### 11.4 Hugging Face

Hugging Face's FineWeb dataset report explains its MinHash deduplication settings and released the code in the datatrove library.

### 11.5 Amazon

On AWS teams commonly run open source deduplication tools such as datasketch or NeMo Curator as SageMaker Processing jobs for large datasets.

### 11.6 Microsoft

Microsoft's Phi model reports describe decontamination checks to remove benchmark overlap from training data.

### 11.7 Production architecture

A typical production pipeline hashes normalised text runs MinHash or embedding near duplicate detection and checks contamination against every evaluation set before training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a deduplicator that catches exact duplicates near duplicates and train test leakage.

### 12.2 Step-by-step implementation

1. Write a normalise function and remove exact duplicates with SHA-256 hashes.
2. Add word shingles and Jaccard similarity for near duplicates.
3. Compare a test set against the kept training examples and flag leaks.
4. Print a removal report and read the removed pairs near your threshold.

### 12.3 Production-ready approach

A production version uses MinHash LSH or FAISS to scale runs after every data refresh and blocks evaluation if contamination is found.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing only the prompt so that two examples with the same question but different correct answers are merged and one valid answer is lost.

### 13.2 Debugging techniques

When evaluation scores look too good check contamination first. When the model lacks variety check whether the threshold removed too much.

### 13.3 Monitoring

Track what percentage of a dataset gets removed by deduplication watching for unexpected spikes.

### 13.4 Logging

Log which examples were identified as duplicates and why supporting later review of the deduplication logic.

### 13.5 Security

Hashes of sensitive text can still be matched against known values so treat hash lists as sensitive data too.

### 13.6 Cost optimization

Deduplication reduces dataset size which directly reduces training compute.

---

## 14. Summary

### 14.1 Key takeaways

- Deduplication removes exact and near duplicate examples.
- Run cheap hashing first then similarity checks.
- Always check evaluation data for overlap with training data.

### 14.2 Important points to remember

- Use similarity based detection as well as exact matching.
- Tune the threshold by reading removed pairs.
- The next lesson covers synthetic data generation which creates new examples when real data is scarce.

### 14.3 Quick revision

Data deduplication removes exact and near duplicate examples so the model does not over learn repeated patterns and checks that test data does not leak into training. The next lesson covers synthetic data generation which creates new examples when real data is scarce.

