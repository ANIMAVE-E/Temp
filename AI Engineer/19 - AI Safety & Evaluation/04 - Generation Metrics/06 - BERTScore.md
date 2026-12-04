# BERTScore

*AI Engineer › AI Safety & Evaluation › Generation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/bertscore

The previous lesson covered ROUGE measuring word overlap for summarization. This lesson covers BERTScore a metric that compares generated and reference text using embeddings capturing semantic meaning rather than just exact word overlap.

![Generated and reference text converted into embeddings capturing meaning compared by semantic similarity rather than exact words](../images/bertscore/1785870330841-403865707.png)

*This is exactly what BERTScore does: it converts text into embeddings that capture meaning then compares generated and reference text by semantic similarity rather than exact word matches.*

---

## 1. Introduction

### 1.1 What is it?

BERTScore measures how similar a generated text is to a reference text by comparing contextual embeddings of their tokens. It was introduced in a 2019 research paper by Zhang and others. Instead of asking whether the same words appear it asks whether each word in one text has a word with similar meaning in the other.

It returns three numbers. Precision checks how well each candidate token is covered by the reference. Recall checks how well each reference token is covered by the candidate. F1 combines the two and is the number most people report.

### 1.2 Why does it exist?

BERTScore exists because metrics like BLEU and ROUGE only count matching words or n-grams. A correct answer that says vehicle instead of car or quick instead of fast loses points even though the meaning is the same. Contextual embeddings map such words close together so the metric can give credit for paraphrases.

### 1.3 Why should you learn it?

BERTScore is widely used to evaluate summarisation and translation and data to text generation where many wordings are valid. Knowing how it works also teaches you its blind spots. For example it can give a high score to a sentence that flips the meaning with one word such as slow instead of fast.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Recognizing that "the car is fast" and "the vehicle is quick" mean essentially the same thing despite sharing no common words requires understanding meaning not just matching words. BERTScore evaluates text with this same understanding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a model to rewrite long Hindi and English customer complaints into short English summaries. Agents write the reference summaries in their own words. BLEU and ROUGE give low scores to model summaries that say the same thing in different words. BERTScore gives a fairer signal of whether the meaning matches.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> BLEU and ROUGE covered in earlier lessons only compare exact word overlap. BERTScore fills the gap by comparing actual meaning using embeddings.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Contextual embedding | A vector for a token that depends on the surrounding words so bank in river bank and bank loan get different vectors |
| Cosine similarity | A score from minus 1 to 1 measuring how closely two vectors point in the same direction |
| Greedy matching | Pairing each token with its single most similar token in the other text |
| BERTScore precision | Average best match similarity of candidate tokens against the reference |
| BERTScore recall | Average best match similarity of reference tokens against the candidate |
| IDF weighting | Optional weighting that gives rare informative words more influence than common words |
| Baseline rescaling | Optional linear rescaling that spreads raw scores out because raw scores tend to sit in a narrow high range |

### 3.2 Fundamental principles

BLEU and ROUGE compare exact word overlap. BERTScore compares meaning at the token level using embeddings so differently worded text can still score well. It is still a reference based metric. It only tells you how close the output is to the reference and not whether the output is factually true.

![BLEU and ROUGE comparing exact word overlap compared with BERTScore comparing meaning using embeddings](../images/bertscore/1785870341846-749411054.png)

*This comparison is exactly why BERTScore can fairly reward correct answers that BLEU or ROUGE alone might unfairly penalize.*

### 3.3 Important components

- A pretrained encoder such as RoBERTa or a multilingual BERT model produces the contextual token embeddings.
- A cosine similarity matrix compares every candidate token with every reference token.
- Greedy matching turns that matrix into precision and recall and F1.
- Optional IDF weighting and baseline rescaling make scores more informative and easier to read.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise the candidate and the reference.
> - Pass both through a pretrained encoder and take token embeddings from a chosen layer.
> - Compute cosine similarity between every candidate token and every reference token.
> - For precision take each candidate token's best match and average. For recall do the same from the reference side.
> - Combine precision and recall into F1.

### 4.2 Internal processing

Both texts are turned into one vector per token. Normalising the vectors means a simple matrix product gives the cosine similarity for every token pair. Taking the maximum across each row gives each candidate token its best match in the reference and the mean of those values is precision. Taking the maximum across each column and averaging gives recall. The library uses a layer of the encoder that the original authors found to correlate well with human judgement rather than always using the last layer.

![Generated and reference text converted into embeddings similarity measured between them reflecting semantic closeness not just word match](../images/bertscore/1785870344078-247061956.png)

*This flow is exactly how BERTScore captures meaning-level similarity that simple word overlap metrics would miss.*

### 4.3 Data flow

Data flows from candidate and reference strings to tokens and then to embeddings and a similarity matrix and finally to precision and recall and F1 per pair. Scores are averaged over the test set. BERTScore handles paraphrasing better than BLEU because words with similar meaning in context have similar embeddings.

![BERTScore handling paraphrasing better because similar meaning words have similar embeddings rewarding correct meaning with different wording](../images/bertscore/1785870346770-953820760.png)

*This is exactly the key advantage BERTScore offers over purely word-overlap-based metrics like BLEU and ROUGE.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an evaluation pipeline the generated outputs and the references go through the same frozen encoder. The resulting scores are stored next to BLEU and ROUGE for each model version so the team can see both surface overlap and meaning level similarity.

![Generated text evaluated against reference through an embedding model semantic similarity computed reflecting meaning-level quality not just wording](../images/bertscore/1785870348817-236855741.png)

*This end-to-end view is exactly how BERTScore fits into evaluating generation quality with a focus on actual meaning.*

### 5.2 Component interaction

- The next lesson covers exact match a stricter metric requiring an identical correct answer.
- This connects directly to BLEU and ROUGE covered in earlier lessons as complementary word overlap metrics.
- It also connects to word embeddings and transformer embeddings from the Deep Learning Fundamentals part of this course which explain the contextual token vectors BERTScore relies on.

### 5.3 Scalability considerations

BERTScore requires a forward pass of an encoder model for every candidate and reference so it is far more expensive than BLEU or ROUGE. On a GPU with batching it handles thousands of pairs quickly. On a CPU with a large encoder such as roberta-large it can be slow so teams use a smaller model for quick checks.

### 5.4 Where it fits in production

Production evaluation pipelines often report BERTScore alongside BLEU or ROUGE for summarisation and rewriting tasks. Many teams now also use an LLM judge for open ended answers and keep BERTScore as a cheap and reproducible signal.

---

## 6. Examples

### 6.1 Beginner example

Score a paraphrase against a reference with the bert-score library. The snippet below downloads a pretrained model on first run. Rescaling with the baseline makes unrelated sentences score near zero instead of around 0.8 which makes the numbers easier to compare.

```python
from bert_score import score

candidates = [
    "The order will reach you in two days.",
    "Your parcel ships tomorrow.",
]
references = [
    "Your package will be delivered within 2 days.",
    "Your package will be delivered within 2 days.",
]

P, R, F1 = score(candidates, references, lang="en", rescale_with_baseline=True)

for cand, f in zip(candidates, F1.tolist()):
    print(f"{f:.3f}  {cand}")
print(f"Mean F1: {F1.mean().item():.3f}")

```

### 6.2 Intermediate example

Run BLEU and BERTScore on the same test set and sort the examples by the difference between the two scores. Rows where BLEU is low but BERTScore is high are usually valid paraphrases. Rows where BERTScore is high but a human says the answer is wrong often contain a negation or a wrong number. Those rows show you where each metric fails.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team finds that BLEU penalises valid paraphrases in their summary model. They add BERTScore with baseline rescaling and also keep a small human review set because BERTScore alone missed summaries that reversed a refund decision.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified implementation of BERTScore's core calculation using toy token embeddings. A real encoder would produce these vectors from context but the matching logic is the same.

```python
import numpy as np

toy_embeddings = {
    "the": [0.1, 0.9, 0.0, 0.0],
    "car": [0.9, 0.1, 0.1, 0.0],
    "vehicle": [0.85, 0.15, 0.2, 0.0],
    "is": [0.0, 0.8, 0.1, 0.2],
    "fast": [0.1, 0.0, 0.9, 0.3],
    "quick": [0.15, 0.05, 0.85, 0.35],
    "slow": [0.1, 0.0, -0.8, 0.4],
}

def embed(sentence):
    vectors = np.array([toy_embeddings[w] for w in sentence.lower().split()], dtype=float)
    return vectors / np.linalg.norm(vectors, axis=1, keepdims=True)

def bert_score(candidate, reference):
    cand = embed(candidate)
    ref = embed(reference)
    sim = cand @ ref.T
    precision = sim.max(axis=1).mean()
    recall = sim.max(axis=0).mean()
    f1 = 2 * precision * recall / (precision + recall)
    return precision, recall, f1

if __name__ == "__main__":
    reference = "the car is fast"
    for candidate in ["the vehicle is quick", "the car is slow", "the car is fast"]:
        p, r, f = bert_score(candidate, reference)
        print(f"{candidate:<22} P={p:.3f} R={r:.3f} F1={f:.3f}")

```

Running the file prints:

```text
the vehicle is quick   P=0.996 R=0.996 F1=0.996
the car is slow        P=0.753 R=0.802 F1=0.777
the car is fast        P=1.000 R=1.000 F1=1.000
```

### 7.2 Code explanation

- embed looks up one vector per word and normalises each vector so a dot product equals cosine similarity.
- sim is the similarity matrix with one row per candidate token and one column per reference token.
- Precision averages the best match of each candidate token and recall averages the best match of each reference token.
- The vehicle is quick scores close to the exact copy because each word has a near synonym in the reference.
- The car is slow still scores 0.777 although it means the opposite. Three of its four words match perfectly. This is a real weakness of BERTScore with negations and antonyms.

### 7.3 Best coding practices

- Use the bert-score library or Hugging Face Evaluate rather than a manual implementation for real evaluation.
- Pick the encoder with the lang or model_type argument and keep it fixed across all runs.
- Turn on rescale_with_baseline when you want readable scores and say so when you report them.
- Report the library version and model name because scores from different encoders are not comparable.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bert-score is the original Python package from the paper authors. Its score function returns precision and recall and F1 tensors.
- Hugging Face Evaluate wraps the same package as the bertscore metric.
- TorchMetrics also provides a BERTScore implementation for PyTorch training loops.

### 8.2 Frameworks

Evaluation frameworks for summarisation and translation often include BERTScore next to BLEU and ROUGE so all three can be computed in one call.

### 8.3 Tools

Newer learned metrics such as BLEURT and COMET for translation go further by training a model on human ratings. BERTScore needs no training and works with any pretrained encoder.

### 8.4 When to use each

Use BLEU or ROUGE for a quick surface overlap check. Use BERTScore when many wordings are valid. Use COMET for machine translation quality. Use an LLM judge or human review when correctness and reasoning matter more than closeness to one reference.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- BERTScore captures semantic meaning fairly rewarding correct paraphrases.
- It often correlates better with human judgment than pure word-overlap metrics.

### 9.2 Drawbacks

- BERTScore is more expensive than BLEU or ROUGE since it runs an encoder model.
- Results depend on the chosen encoder and layer so scores from different setups are not comparable.
- Raw scores sit in a narrow high range which makes small differences hard to read without rescaling.
- It can miss negations and wrong numbers because most tokens still match closely.

### 9.3 Trade-offs

BERTScore trades some computational efficiency for a more accurate meaning-aware evaluation than simple word overlap.

### 9.4 Common mistakes

- Using an English only encoder to score Hindi or other non English text.
- Comparing raw scores from one setup with rescaled scores from another.
- Treating a high BERTScore as proof of factual correctness.
- Relying on BERTScore alone without BLEU or ROUGE or human checks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice increasingly reports BERTScore alongside traditional overlap metrics for a more complete evaluation picture.

### 10.2 Optimization techniques

Choose an embedding model well-matched to the evaluation language and domain for the most accurate BERTScore results.

### 10.3 Performance recommendations

Validate BERTScore results against human judgment periodically to confirm it is genuinely capturing meaningful quality differences.

---

## 11. Real Company Usage

### 11.1 Research community

BERTScore was published at ICLR 2020 and has since become a standard metric in summarisation and translation papers.

### 11.2 Hugging Face

Hugging Face Evaluate includes bertscore as a ready metric so it can be computed with one load call.

### 11.3 Meta

Meta's research papers on text generation commonly report BERTScore next to ROUGE for summarisation results.

### 11.4 Lightning AI

TorchMetrics maintained by Lightning AI ships a BERTScore metric that can run inside PyTorch evaluation loops.

### 11.5 Amazon

Amazon Bedrock model evaluation uses BERTScore as one of its automatic metrics for some tasks such as text summarisation.

### 11.6 Google

Google researchers built BLEURT a learned metric that addresses some limits of embedding similarity metrics like BERTScore by training on human ratings.

### 11.7 Production architecture

A typical production evaluation pipeline reports BERTScore with a fixed encoder and baseline rescaling alongside ROUGE and a small human review sample.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that implements the greedy matching in section 7 and then compare its rankings with the bert-score library on ten paraphrase pairs and ten pairs with a negation or wrong number.

### 12.2 Step-by-step implementation

1. Implement cosine similarity and greedy matching with numpy.
2. Create paraphrase pairs and meaning flipping pairs.
3. Score them with your version and with bert-score using rescale_with_baseline.
4. List the cases where a human would disagree with the score.

### 12.3 Production-ready approach

A production-ready approach uses an established library's BERTScore implementation chooses an appropriate embedding model and pairs results with traditional overlap metrics.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using an English encoder for another language which produces unreliable scores. Another is mixing rescaled and raw scores in the same report.

### 13.2 Debugging techniques

When BERTScore results seem unreliable verify the embedding model matches the language and domain being evaluated.

### 13.3 Monitoring

Track BERTScore alongside traditional metrics over time to monitor generation quality trends comprehensively.

### 13.4 Logging

Log the exact embedding model and BERTScore configuration used for every evaluation.

### 13.5 Security

Ensure reference text datasets used for BERTScore evaluation are properly licensed and reviewed.

### 13.6 Cost optimization

Use a smaller encoder for frequent quick checks and the default large encoder for final reports. Cache reference embeddings when the same references are scored many times.

---

## 14. Summary

### 14.1 Key takeaways

- BERTScore measures similarity between generated and reference text using embeddings.
- It captures semantic meaning fairly rewarding correct paraphrases that word-overlap metrics might miss.
- It is more computationally expensive than BLEU or ROUGE but often correlates better with human judgment.

### 14.2 Important points to remember

- Pair BERTScore with traditional overlap metrics for a complete evaluation.
- Choose an embedding model suited to the evaluation language and domain.
- The next lesson covers exact match a stricter metric requiring an identical correct answer.

### 14.3 Quick revision

BERTScore measures similarity between generated and reference text using embeddings capturing semantic meaning and fairly rewarding correct paraphrases. The next lesson covers exact match a stricter metric requiring an identical correct answer.

