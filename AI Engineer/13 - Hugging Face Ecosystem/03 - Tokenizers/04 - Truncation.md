# Truncation

*AI Engineer › Hugging Face Ecosystem › Tokenizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/truncation

The previous lesson covered padding which extends sequences that are too short. This lesson covers truncation the opposite operation. It cuts a tokenized sequence that is too long down to the maximum length a model can accept and it lets you choose which part to keep.

![A sequence longer than the model's maximum length truncation cutting it down to a model-compatible length resulting in sequence fits within the model's limit without erroring](../images/truncation/1785938648833-249732256.png)

*This is exactly what truncation does: taking a sequence that is too long and cutting it down to fit exactly within what the model can actually handle.*

---

## 1. Introduction

### 1.1 What is it?

Truncation removes tokens from a sequence until it fits a limit. In Transformers you turn it on with truncation=True in the tokenizer call and set the limit with max_length. If you leave out max_length the tokenizer uses tokenizer.model_max_length which is 512 for BERT and 1,024 for GPT-2. Special tokens such as [CLS] and [SEP] count toward the limit and are kept.

### 1.2 Why does it exist?

Every transformer has a fixed number of position embeddings. BERT has 512 so it simply has no position vector for token 513. Feeding a longer sequence causes an indexing error inside the model. Real text such as support emails and legal documents is often longer than that so you need a rule for what to cut.

### 1.3 Why should you learn it?

Padding from the previous lesson handles sequences that are too short. Truncation handles those that are too long. Almost every real batch uses both together and the next lesson on batch tokenization combines them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A book review limited to two hundred words forces a reviewer to focus on only the most important points cutting anything less essential. Truncation gives a model that same forced deliberate focus on a fixed amount of content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A ticket classification service used BERT and crashed with an index error whenever a customer pasted a long email thread. The tokenizer had only printed a warning that the sequence was longer than 512 tokens. Adding truncation=True fixed the crash. The team then switched to truncation_side="left" because the newest message at the end of each thread mattered most.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Padding extends sequences that are too short and truncation shortens those that are too long. Truncation is also a decision about content because whatever is cut is never seen by the model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| max_length | The number of tokens to cut down to including special tokens |
| model_max_length | The tokenizer's built in limit used when max_length is not given |
| truncation_side | Which end to cut from. "right" (the default) keeps the start and "left" keeps the end |
| Truncation strategy | For text pairs: longest_first (the default for truncation=True) or only_first or only_second |
| Overflow tokens | The tokens that were cut. return_overflowing_tokens=True turns them into extra windows instead of throwing them away |
| stride | How many tokens consecutive windows share so no sentence is lost at a boundary |

### 3.2 Fundamental principles

Without truncation a long input either triggers an error inside the model or gets rejected. With truncation every input fits and you decide whether the start or the end or a set of overlapping windows is what the model reads.

![Padding covered earlier extending a sequence that is too short compared with truncation shortening a sequence that is too long](../images/truncation/1785938650701-279144881.png)

*This comparison shows exactly how truncation and padding are complementary opposites both solving a length mismatch just in different directions.*

### 3.3 Important components

- max_length which sets the hard limit and should not exceed the model's real limit.
- truncation_side which chooses whether the start or the end of the text is kept.
- A strategy for pairs such as only_second which keeps a question whole and cuts only the passage.
- Overflow handling with return_overflowing_tokens and stride which splits a long text into overlapping windows.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenize the text and add special tokens.
> - Compare the length with max_length (or model_max_length).
> - If it is longer remove tokens from the chosen side or from the chosen text of a pair.
> - Optionally turn the removed tokens into extra overlapping windows.

### 4.2 Internal processing

The tokenizer encodes the text and checks its length against the limit. Anything over the limit is cut from the side you chose and can be returned as extra windows instead of being thrown away.

![Tokenizing text producing a sequence of a certain length comparing that length against the model's maximum allowed length if too long cutting the sequence down to that maximum sequence now fits within the model's compatible limit](../images/truncation/1785938652394-679222326.png)

*This flow is exactly the practical process behind truncating a sequence for model compatibility.*

### 4.3 Data flow

Truncation keeps inputs within the model's position limit so nothing crashes. It also caps memory and time per request. It forces you to decide which part of a long text matters most for your task.

![Why truncation matters for real-world text processing including preventing an error from a sequence exceeding the model's hard limit keeping processing time and memory usage predictable and bounded and forcing a deliberate choice about what content genuinely matters most](../images/truncation/1785938654091-662104400.png)

*Recognizing these benefits together is exactly what a developer needs to see why truncation is essential for safely handling genuinely unpredictable real-world text.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Real-world text of unpredictable sometimes excessive length has the tokenizer truncate any sequence exceeding the model's maximum length. Every input is guaranteed to fit within the model's compatible limit letting the model process input reliably without ever erroring on excessive length.

![Real-world text of unpredictable sometimes excessive length tokenizer truncating any sequence exceeding the model's maximum length every input guaranteed to fit within the model's compatible limit model processes input reliably without ever erroring on excessive length](../images/truncation/1785938655686-726545064.png)

*This end-to-end view is exactly how truncation fits into a real pipeline safely handling text of genuinely unpredictable length.*

### 5.2 Component interaction

- The next lesson covers batch tokenization which applies padding and truncation to many texts in one call.
- This builds directly on padding covered in the previous lesson.
- It also connects to dataset processing in the Datasets module where truncation is applied to a whole dataset with map.

### 5.3 Scalability considerations

Attention cost grows with the square of sequence length so capping length with truncation keeps the time and memory per request predictable.

### 5.4 Where it fits in production

Production text pipelines enable truncation for every request and log how often it fires so they know how much content the model never sees.

---

## 6. Examples

### 6.1 Beginner example

See what happens without truncation. The tokenizer only warns but the model would fail on this input. With truncation=True and no max_length the tokenizer cuts to BERT's limit of 512.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
long_text = "The monsoon reached Kerala early this year. " * 80

print(len(tokenizer(long_text)["input_ids"]))
print(len(tokenizer(long_text, truncation=True)["input_ids"]))
```

```text
[transformers] Token indices sequence length is longer than the specified maximum sequence length for this model (642 > 512). Running this sequence through the model will result in indexing errors
642
512
```

### 6.2 Intermediate example

Combine truncation with padding so every row of a batch has exactly the same length. The short review is padded and the long one is cut and both keep their special tokens.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
texts = ["Good phone.", "The battery lasts two days and the camera is sharp even at night in low light."]
batch = tokenizer(texts, padding="max_length", truncation=True, max_length=12, return_tensors="pt")
print(batch["input_ids"].shape)
for ids in batch["input_ids"]:
    print(tokenizer.convert_ids_to_tokens(ids))
```

```text
torch.Size([2, 12])
['[CLS]', 'good', 'phone', '.', '[SEP]', '[PAD]', '[PAD]', '[PAD]', '[PAD]', '[PAD]', '[PAD]', '[PAD]']
['[CLS]', 'the', 'battery', 'lasts', 'two', 'days', 'and', 'the', 'camera', 'is', 'sharp', '[SEP]']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A question answering service over long policy documents does not simply cut the document. It uses return_overflowing_tokens with a stride to split each document into overlapping 384 token windows. It runs the question against every window and keeps the best answer. That way an answer near the end of the document is still found.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below shows four ways to truncate the same review: keep the start and keep the end and keep a question whole while cutting the passage and split the review into overlapping windows. The output is from a real run.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
print("Model limit:", tokenizer.model_max_length)

review = "The train from Bhopal to Delhi was late by three hours but the staff were polite and the food was hot"

right = tokenizer(review, truncation=True, max_length=10)
print("Kept from the start:", tokenizer.convert_ids_to_tokens(right["input_ids"]))

tokenizer.truncation_side = "left"
left = tokenizer(review, truncation=True, max_length=10)
print("Kept from the end  :", tokenizer.convert_ids_to_tokens(left["input_ids"]))
tokenizer.truncation_side = "right"

question = "Was the food hot?"
pair = tokenizer(question, review, truncation="only_second", max_length=16)
print("Question kept whole:", tokenizer.convert_ids_to_tokens(pair["input_ids"]))

windows = tokenizer(
    review,
    truncation=True,
    max_length=12,
    stride=3,
    return_overflowing_tokens=True,
)
print("Windows made:", len(windows["input_ids"]))
for ids in windows["input_ids"]:
    print("  ", tokenizer.decode(ids, skip_special_tokens=True))
```

```text
Model limit: 512
Kept from the start: ['[CLS]', 'the', 'train', 'from', 'b', '##hop', '##al', 'to', 'delhi', '[SEP]']
Kept from the end  : ['[CLS]', 'staff', 'were', 'polite', 'and', 'the', 'food', 'was', 'hot', '[SEP]']
Question kept whole: ['[CLS]', 'was', 'the', 'food', 'hot', '?', '[SEP]', 'the', 'train', 'from', 'b', '##hop', '##al', 'to', 'delhi', '[SEP]']
Windows made: 3
   the train from bhopal to delhi was late
   delhi was late by three hours but the staff were
   the staff were polite and the food was hot
```

### 7.2 Code explanation

- max_length=10 includes [CLS] and [SEP] so only 8 word pieces fit.
- The default right side truncation kept the start about the late train. truncation_side="left" kept the end about polite staff and hot food. The same review gives the model a different story depending on this one setting.
- With a question and a passage truncation="only_second" cuts only the passage so the question is never damaged. The default longest_first would cut from whichever text is longer at each step.
- return_overflowing_tokens=True with stride=3 split the review into three windows of up to 10 word pieces. Each window repeats the last 3 tokens of the previous one so no phrase is split without context.
- The script sets truncation_side back to right at the end because it is a setting on the tokenizer object and would otherwise affect every later call.

### 7.3 Best coding practices

- Always pass truncation=True for user text and set max_length no higher than the model's real limit.
- Choose the side on purpose. Keep the end for chat history and email threads and keep the start for news articles.
- Use only_second for question and passage pairs.
- Use overflow windows with a stride when every part of a long document matters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers exposes truncation and max_length and truncation_side and stride on every tokenizer call.
- Datasets in the Datasets module applies the same tokenizer call with truncation across a whole dataset through map.
- Sentence Transformers sets a max_seq_length on each embedding model and truncates longer inputs silently.

### 8.2 Frameworks

The Trainer API in the Training Models module expects every example to fit the model. Truncation during dataset preprocessing is what guarantees that.

### 8.3 Tools

A simple histogram of token counts per input shows how often truncation will fire before you pick a max_length.

### 8.4 When to use each

Use plain truncation when the beginning or end clearly holds what matters. Use overflow windows when any part of a long document could hold the answer. Use a model with a longer context when truncation removes too much.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It prevents indexing errors from sequences longer than the model's position limit.
- It keeps time and memory per input bounded because attention cost grows quickly with length.
- It gives you control over which part of a text the model sees.

### 9.2 Drawbacks

- Whatever is cut is invisible to the model so important content can be lost.
- The default right side cut is wrong for tasks where the most recent text matters most.
- Overflow windows multiply compute because each window is a separate forward pass.

### 9.3 Trade-offs

Truncation trades possible loss of information for guaranteed safe processing within a model's fixed length.

### 9.4 Common mistakes

- Forgetting truncation=True and relying on the tokenizer's warning which does not stop the crash.
- Setting max_length larger than the model's limit. The tokenizer will not complain but the model will fail.
- Truncating question and passage pairs with the default strategy and cutting the question.

---

## 10. Best Practices

### 10.1 Industry standards

Teams always enable truncation matched to the model's real limit and choose the side and strategy for their task on purpose.

### 10.2 Optimization techniques

Measure token lengths on real data first. If most inputs are under 256 tokens a max_length of 256 is faster than 512 with almost no lost content.

### 10.3 Performance recommendations

For long documents prefer overlapping windows or a long context model over blind truncation when the answer could be anywhere.

---

## 11. Real Company Usage

### 11.1 Google

BERT has 512 position embeddings so bert-base-uncased reports model_max_length 512. Any longer input must be truncated or split.

### 11.2 OpenAI

GPT-2 has 1,024 position embeddings. Its tokenizer reports model_max_length 1024.

### 11.3 Meta

Llama 3.1 models support a context of 128K tokens. A long limit reduces how often truncation is needed but does not remove it since memory and cost still grow with length.

### 11.4 Hugging Face

The question answering chapter of the Hugging Face course preprocesses long SQuAD contexts with truncation="only_second" and return_overflowing_tokens and a stride. This is the same windowing shown above.

### 11.5 Sentence Transformers

The popular all-MiniLM-L6-v2 embedding model sets max_seq_length to 256 word pieces. Longer passages are cut so long documents are usually split into chunks before embedding.

### 11.6 Microsoft

Phi-3 mini was released in a 4K context version and a 128K context version. Teams choose between them partly based on how much truncation their documents would need.

### 11.7 Production architecture

A typical pipeline measures input lengths and picks max_length and truncation_side for the task. Long documents are chunked or windowed and truncation counts are logged as a metric.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Truncate the same long text in several ways and judge which version a model should see.

### 12.2 Step-by-step implementation

1. Write a 300 word customer email that states the real problem only in the last paragraph.
2. Encode it with max_length=64 using right side and then left side truncation and decode both.
3. Split it into overlapping windows with return_overflowing_tokens and stride=16 and count the windows.
4. Decide which approach a complaint classifier should use and explain why.

### 12.3 Production-ready approach

A production ready approach enables truncation with a max_length that matches the model and chooses truncation_side for the task. It uses overflow windows for long documents and logs how often truncation fires.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is seeing only the tokenizer warning in development and missing the crash it predicts. Long inputs then fail in production the first time a user pastes a long text.

### 13.2 Debugging techniques

When a pipeline fails on one input print the token count of that input and compare it with tokenizer.model_max_length and the model config's max_position_embeddings.

### 13.3 Monitoring

Track the share of requests that get truncated. If it is high consider a model with a longer context or a chunking approach.

### 13.4 Logging

Log the original and truncated token counts for each request so you can later see how much content was dropped.

### 13.5 Security

Always truncate untrusted input. Very long inputs can otherwise be used to slow down or crash a service on purpose.

### 13.6 Cost optimization

Truncation caps the tokens processed per request which keeps GPU time and API token bills predictable.

---

## 14. Summary

### 14.1 Key takeaways

- Truncation cuts a sequence down to max_length including special tokens.
- truncation_side decides whether the start or the end is kept and only_second protects the question in a pair.
- Overflow windows with a stride keep long documents without losing content.

### 14.2 Important points to remember

- Always enable truncation and match max_length to the model's real limit.
- Combine truncation with padding for batches.
- The next lesson covers batch tokenization encoding many pieces of text together efficiently.

### 14.3 Quick revision

Truncation cuts a sequence down to fit a model's maximum length so processing never fails on long text. Choose what to keep on purpose. The next lesson covers batch tokenization encoding many pieces of text together efficiently.

