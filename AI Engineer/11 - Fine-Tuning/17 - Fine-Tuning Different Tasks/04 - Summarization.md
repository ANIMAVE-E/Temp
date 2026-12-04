# Summarization

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/summarization

The previous lesson covered chat models that keep context across many turns. This lesson covers summarisation fine-tuning. The model learns to turn a long input such as an article or a support ticket or a meeting transcript into a short summary that keeps the key facts and adds nothing that is not in the source.

![A long source document fine-tuned to produce a short summary capturing key points accurately and concisely](../images/summarization/1785872097144-749359635.png)

*This is exactly what summarization fine-tuning does: it trains a model to condense a long document into a short summary that accurately captures its key points.*

---

## 1. Introduction

### 1.1 What is it?

Summarisation fine-tuning trains a model on pairs of a source document and a reference summary. With an encoder-decoder model such as T5 or BART the document goes into the encoder and the decoder learns to write the summary. With a decoder-only model such as Llama or Qwen the document and summary are joined into one sequence and only the summary tokens are graded. Both approaches learn the same thing: what to keep and what to drop and how short to be.

### 1.2 Why does it exist?

A general model can summarise when prompted but its summaries often have the wrong length or the wrong focus for your use case. A bank wants the customer's complaint and the amount involved. A hospital wants diagnoses and medicines. Fine-tuning on a few thousand examples of the summaries you actually want teaches that focus and style. It also lets a much smaller and cheaper model do the job at high volume.

### 1.3 Why should you learn it?

Summarisation is one of the most requested features in real products: ticket summaries for support agents and call notes for sales teams and digests of long reports. It is also the task where hallucination does the most damage because readers trust a summary instead of reading the source. Knowing how to train for faithfulness and measure it is essential.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sub-editor at a Delhi newspaper turns a 900 word court report into a three line brief for the front page. They keep who and what and when and the decision. They drop the arguments and never add a fact that was not in the report. Summarisation fine-tuning trains a model on thousands of such report and brief pairs so that it learns the same judgement.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company's claims team reads 2,000 long emails a day. A prompted general model writes summaries of very different lengths. Sometimes it turns "claim amount pending verification" into "claim approved". The team fine-tunes a smaller model on 5,000 emails with summaries written by senior staff in a fixed format: issue then amount then next action. They add an automatic check that flags any amount in a summary that does not appear in the email.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The sequence-to-sequence-loss lesson in Module 9 explained how encoder-decoder models are trained. The causal-language-modeling-loss lesson covered decoder-only models. The ROUGE and hallucination-evaluation lessons in Module 15 covered how outputs are scored. Summarisation brings these together and is the clearest example of a task where the usual metric does not measure what matters most.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source document | The long input text to be summarised |
| Reference summary | The human-written target summary used for training and evaluation |
| Extractive summarisation | Selecting and joining sentences directly from the source |
| Abstractive summarisation | Writing new sentences that express the source's meaning. This is what fine-tuned generative models do |
| Faithfulness | Every claim in the summary is supported by the source |
| Hallucination | A detail in the summary that the source does not support such as a wrong number or name |
| ROUGE | Word overlap scores between a generated and a reference summary |
| Lead-3 | A simple baseline that takes the first three sentences of a news article |

### 3.2 Fundamental principles

Summarisation differs from open-ended generation because the source sets hard limits. The model should compress and must not invent. Three principles follow. First the quality of the reference summaries sets the ceiling. If references contain facts not in the source then the model learns to hallucinate. Second truncate the document and never the summary when inputs are too long. Third measure faithfulness separately because overlap metrics reward fluent summaries even when a key fact is wrong.

![Text generation producing new content in a given style compared with summarization condensing existing content without adding new facts](../images/summarization/1785872099008-518363704.png)

*This comparison is exactly why summarization requires special care to stay faithful to the source unlike more open-ended text generation.*

### 3.3 Important components

- Document and summary pairs: public sets such as CNN/DailyMail and XSum and SAMSum for dialogues or your own domain pairs.
- A model: encoder-decoder (T5 or BART or PEGASUS) or decoder-only with completion-only loss.
- A length policy: a max input length with document truncation or chunking and a target summary length.
- Evaluation: ROUGE for overlap plus a faithfulness check such as unsupported numbers or entities or an NLI or LLM judge.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect document and summary pairs. Remove pairs where the summary contains facts the document does not support.
> - Choose a model family and set max input and output lengths.
> - Format and tokenise. For decoder-only models mask the document tokens with -100. For seq2seq models put the summary in the labels.
> - Fine-tune for a few epochs usually with LoRA on larger models.
> - Evaluate on held-out documents with ROUGE and a faithfulness check and read a sample by hand.

### 4.2 Internal processing

In an encoder-decoder model the encoder reads the full document once. The decoder generates the summary token by token while cross-attending to the encoder output. The loss is cross entropy on summary tokens. In a decoder-only model the document sits in the prompt and the summary follows a separator such as "TL;DR:". Causal attention lets every summary token look back at the whole document. The labels mask the document so the model is graded only on the summary.

![Document and summary pairs used to fine-tune with sequence-to-sequence loss model learning to identify and condense key information](../images/summarization/1785872100583-399528547.png)

*This flow is exactly how summarization fine-tuning teaches a model to reliably extract and condense the most important content.*

### 4.3 Data flow

Extractive systems pick sentences from the source so they rarely invent facts but often read choppily. Abstractive systems such as fine-tuned T5 or Llama rewrite and compress. That reads better but brings the risk of hallucination. Most modern fine-tuned summarisers are abstractive. Teams often add an extractive step first for very long documents: select the relevant parts and then summarise them.

![Extractive summarization selecting key sentences directly from source compared with abstractive summarization generating new sentences capturing meaning](../images/summarization/1785872102227-461321662.png)

*This is exactly the two main approaches to summarization with modern language models typically favoring the abstractive style.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A document store feeds texts to a preprocessing step that cleans and truncates or chunks them. A fine-tuned summariser generates the summary. A faithfulness checker flags unsupported numbers or names. Flagged summaries go to a person or get regenerated. Clean ones are stored with the document.

![A base model plus document-summary pairs fine-tuned using sequence-to-sequence loss condensing long text accurately deployed for summarization](../images/summarization/1785872104327-926515697.png)

*This end-to-end view is exactly how summarization fine-tuning fits into building a practical document summarization tool.*

### 5.2 Component interaction

- The previous lesson on chat models covers multi-turn data. Summarisation goes back to single input and single output but with long inputs.
- The sequence-to-sequence-loss and causal-language-modeling-loss lessons in Module 9 explain the two training losses used here.
- The ROUGE and hallucination-evaluation lessons in Module 15 cover the metrics used to judge summaries.
- The next lesson covers translation which uses the same sequence-to-sequence setup across languages.

### 5.3 Scalability considerations

Input length is the main cost. Attention memory grows with sequence length so long reports need either a long context model with memory saving attention such as FlashAttention or a chunking strategy. A common chunking strategy is map-reduce: summarise each chunk and then summarise the summaries.

### 5.4 Where it fits in production

Fine-tuned summarisers are common where volume is high and format is fixed: support tickets and call transcripts and claims and news digests. A small fine-tuned model at that scale is often far cheaper than calling a large general model for every document.

---

## 6. Examples

### 6.1 Beginner example

The beginner example computes ROUGE-1 and ROUGE-L by hand to show what the metric measures. A summary with a wrong date still scores almost as high as the correct one.

```python
def lcs(a, b):
    dp = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            dp[i + 1][j + 1] = dp[i][j] + 1 if x == y else max(dp[i][j + 1], dp[i + 1][j])
    return dp[-1][-1]

def f1(overlap, pred_len, ref_len):
    if overlap == 0:
        return 0.0
    p, r = overlap / pred_len, overlap / ref_len
    return 2 * p * r / (p + r)

def rouge(pred, ref):
    p, r = pred.lower().split(), ref.lower().split()
    unigram_overlap = sum(min(p.count(w), r.count(w)) for w in set(p))
    return {"rouge1": round(f1(unigram_overlap, len(p), len(r)), 3),
            "rougeL": round(f1(lcs(p, r), len(p), len(r)), 3)}

reference = "monsoon to reach kerala on june 1 says imd"
faithful = "imd says monsoon will reach kerala on june 1"
wrong = "imd says monsoon will reach kerala on june 10"
print("faithful:", rouge(faithful, reference))
print("wrong date:", rouge(wrong, reference))
```

Output:

```text
faithful: {'rouge1': 0.889, 'rougeL': 0.667}
wrong date: {'rouge1': 0.778, 'rougeL': 0.556}
```

### 6.2 Intermediate example

The intermediate example is a simple faithfulness check. It flags any number in a summary that does not appear in the source. Real systems also check names and dates and use NLI models or an LLM judge.

```python
import re

def unsupported_numbers(source, summary):
    source_numbers = set(re.findall(r"\d+(?:\.\d+)?", source))
    return [n for n in re.findall(r"\d+(?:\.\d+)?", summary) if n not in source_numbers]

source = ("The Reserve Bank of India kept the repo rate unchanged at 6.5 percent on Friday. "
          "The governor said inflation is expected to ease in the second half of the year.")
summaries = {
    "faithful": "RBI held the repo rate at 6.5 percent and expects inflation to ease.",
    "hallucinated": "RBI cut the repo rate to 6.25 percent.",
}
for name, summary in summaries.items():
    print(name, "unsupported numbers:", unsupported_numbers(source, summary))
```

Output:

```text
faithful unsupported numbers: []
hallucinated unsupported numbers: ['6.25']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A SaaS support team fine-tunes a small open model on 8,000 tickets each with a two line summary written by senior agents: the problem and what has been tried. Tickets longer than the context are trimmed from the middle so that the first message and the latest replies are kept. Every summary passes a number and product name check before it is shown to agents. Weekly samples are read by a team lead.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example fine-tunes GPT-2 as a decoder-only summariser using the "TL;DR:" separator from the GPT-2 paper. The document is truncated and masked. Only the summary and EOS are graded. It is tested on a new article that was not in training.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tok = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
MAX_DOC_TOKENS = 200

pairs = [
    ("The Pune municipal corporation said water supply will be cut on Thursday in Kothrud and Warje for pipeline repairs. Supply will resume on Friday morning.",
     "Kothrud and Warje will have no water on Thursday."),
    ("Indian Railways announced that the Vande Bharat train between Chennai and Mysuru will run with two extra coaches from next month because of high demand.",
     "Chennai to Mysuru Vande Bharat gets two extra coaches."),
    ("Heavy rain flooded several roads in Guwahati on Monday. Schools in the city were closed and traffic police advised people to avoid low lying areas.",
     "Guwahati schools closed after heavy rain floods roads."),
    ("A Hyderabad startup that makes software for clinics raised 40 crore rupees from investors. It plans to hire 100 engineers this year.",
     "Hyderabad clinic software startup raises 40 crore rupees."),
]

def encode(document, summary):
    doc_ids = tok(document)["input_ids"][:MAX_DOC_TOKENS]
    prompt_ids = doc_ids + tok("\nTL;DR:")["input_ids"]
    target_ids = tok(" " + summary)["input_ids"] + [tok.eos_token_id]
    return torch.tensor([prompt_ids + target_ids]), torch.tensor([[-100] * len(prompt_ids) + target_ids])

def summarise(document):
    prompt = tok.decode(tok(document)["input_ids"][:MAX_DOC_TOKENS]) + "\nTL;DR:"
    ids = tok(prompt, return_tensors="pt")
    out = model.generate(**ids, max_new_tokens=20, do_sample=False, pad_token_id=tok.eos_token_id)
    return tok.decode(out[0][ids["input_ids"].shape[1]:], skip_special_tokens=True).strip()

new_doc = ("The Bengaluru metro said trains on the Purple Line will start at 4 am on Sunday "
           "for runners taking part in the city marathon.")

model.eval()
print("before:", summarise(new_doc))
optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(5):
    total = 0.0
    for document, summary in pairs:
        input_ids, labels = encode(document, summary)
        loss = model(input_ids=input_ids, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch + 1} mean loss {total / len(pairs):.2f}")
model.eval()
print("after:", summarise(new_doc))
```

Output:

```text
before: The Purple Line will run from the city to the city centre on Sunday.

The Purple Line
epoch 1 mean loss 2.65
epoch 2 mean loss 1.37
epoch 3 mean loss 0.60
epoch 4 mean loss 0.54
epoch 5 mean loss 0.30
after: Bengaluru metro trains will start at 4 am.
```

### 7.2 Code explanation

- encode truncates the document to MAX_DOC_TOKENS and never the summary. Then it masks the document and separator with -100.
- Before training GPT-2 rambles and repeats. After training on four pairs it writes a short headline style summary of an unseen article and stops at EOS.
- The summary keeps the place and the time from the source and adds nothing new. Four pairs only show the mechanics. Real training uses thousands of pairs and a held-out set.
- For an encoder-decoder model you would load AutoModelForSeq2SeqLM and pass the document as input_ids and the summary as labels. Seq2SeqTrainer handles this setup.

### 7.3 Best coding practices

- Clean the reference summaries first. Unfaithful references teach unfaithful summaries.
- Truncate or chunk the document. Keep the full summary and its EOS token.
- Report ROUGE together with a faithfulness metric and a small human review.
- Fix the summary length and format in the references if you need a fixed length and format in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides AutoModelForSeq2SeqLM and Seq2SeqTrainer for T5 and BART and PEGASUS. Decoder-only models train with TRL SFTTrainer.
- The rouge_score package and the evaluate library compute ROUGE. Hugging Face Datasets hosts CNN/DailyMail and XSum and SAMSum.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth train decoder-only summarisers as ordinary SFT on prompt and completion data. For classic seq2seq summarisation the Transformers example scripts are the usual starting point.

### 8.3 Tools

Faithfulness tools include NLI-based checkers such as SummaC and question answering based checks and LLM-as-judge prompts that ask whether each sentence is supported by the source.

### 8.4 When to use each

Use an encoder-decoder model such as Flan-T5 or BART when inputs are moderate and you want a small fast model. Use a decoder-only model with LoRA when you need long inputs or richer instructions such as summarise for a doctor. Use prompting without fine-tuning when volume is low and the format is flexible.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A fine-tuned small model can match the focus and format you need at a fraction of the cost of a large general model.
- Consistent length and structure make summaries easy to display and search.
- The training setup is simple: standard seq2seq or completion-only SFT.

### 9.2 Drawbacks

- Abstractive models can hallucinate numbers and names and negations.
- Long inputs need truncation or chunking and important details may be lost.
- Good reference summaries are expensive to write.

### 9.3 Trade-offs

Shorter summaries save reading time but drop more detail and are more likely to merge facts wrongly. Choose the target length from how the summary is used. A notification needs one line. A handover note may need five.

### 9.4 Common mistakes

- Truncating the summary instead of the document so the model learns to stop mid-sentence.
- Trusting ROUGE alone. The beginner example shows a wrong date scoring nearly as well as the right one.
- Training on references that contain outside knowledge.
- Evaluating only on short documents when production inputs are long.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to report ROUGE-1 and ROUGE-2 and ROUGE-L against a Lead-3 or prompted baseline. Add a faithfulness metric and a human evaluation of a sample for fluency and coverage and correctness.

### 10.2 Optimization techniques

Filter training pairs with a faithfulness check before training. Use LoRA on decoder-only models and pack short examples. For long inputs consider extract-then-abstract pipelines.

### 10.3 Performance recommendations

Test across the full range of input lengths. Track the share of summaries with unsupported numbers or entities as a release gate alongside ROUGE.

---

## 11. Real Company Usage

### 11.1 Google

Google Research released PEGASUS in 2020. It is pretrained by masking whole sentences and fine-tuned for summarisation. Google later described auto-generated summaries in Google Docs built on this line of work.

### 11.2 OpenAI

OpenAI's 2020 paper Learning to Summarize from Human Feedback fine-tuned models on Reddit TL;DR posts. It then improved them with a reward model trained on human preferences and showed that ROUGE did not track human judgement well.

### 11.3 Meta

Facebook AI released BART in 2019. Fine-tuned BART checkpoints on CNN/DailyMail and XSum are still common baselines for summarisation.

### 11.4 Samsung

Samsung R&D Institute Poland released SAMSum in 2019. It is a dataset of about 16,000 chat dialogues with human-written summaries and is widely used to fine-tune dialogue summarisers.

### 11.5 Amazon

Amazon shows AI-generated review highlights on product pages that summarise common themes from customer reviews. This is a high volume summarisation use case.

### 11.6 Hugging Face

Hugging Face hosts many fine-tuned summarisation checkpoints such as facebook/bart-large-cnn. It also maintains the example scripts most teams start from for seq2seq summarisation fine-tuning.

### 11.7 Production architecture

A typical pipeline is: document ingestion then cleaning and chunking then the fine-tuned summariser then a faithfulness check then human review for flagged items then storage alongside the source.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a news brief summariser for one domain such as city news. Collect 40 short articles and write a one line summary for each. Train GPT-2 or a small model as in section 7 and evaluate it with ROUGE and the number check.

### 12.2 Step-by-step implementation

1. Write the pairs as JSONL with document and summary fields and keep 10 aside for testing.
2. Train with the completion-only code from section 7 and a document token limit.
3. Score the test summaries with the ROUGE function from the beginner example.
4. Run the unsupported number check and read every flagged summary yourself.

### 12.3 Production-ready approach

A production version uses a stronger base model with LoRA and filtered references. It adds chunking for long inputs and automatic faithfulness gates. It logs ROUGE and hallucination rates per model version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are summaries that stop mid-sentence because the target was truncated or EOS was missing. Another is summaries that copy the first lines of the document because training data had lead-biased references. A third is wrong numbers that ROUGE did not catch.

### 13.2 Debugging techniques

Sort test outputs by faithfulness score and read the worst ten. Check whether the matching training references had the same problem. Compare against a Lead-3 baseline: if the model barely beats it then it may just be copying.

### 13.3 Monitoring

Track average summary length and the rate of unsupported numbers or names and user feedback such as how often agents open the full ticket after reading the summary.

### 13.4 Logging

Log the model version and input truncation length and the source document id with each summary. Then a bad summary can be reproduced and traced.

### 13.5 Security

Summaries can surface sensitive details from long documents in a place many more people see. Apply the same access rules to summaries as to the source and scrub personal data from training sets.

### 13.6 Cost optimization

Use a small fine-tuned model for high volume summaries and reserve large models for hard cases. Cache summaries so the same document is never summarised twice.

---

## 14. Summary

### 14.1 Key takeaways

- Summarisation fine-tuning learns from document and summary pairs with loss only on the summary.
- Encoder-decoder and decoder-only models both work. The masking and truncation rules matter most.
- ROUGE measures overlap not truth. Always add a faithfulness check.

### 14.2 Important points to remember

- Truncate the document and never the summary.
- Clean references before training.
- Read a sample of outputs by hand for every release.
- The next lesson covers translation fine-tuning.

### 14.3 Quick revision

Summarisation fine-tuning trains a model on document and summary pairs. It uses seq2seq loss or completion-only loss with the document masked. Faithful references and a faithfulness check matter more than a high ROUGE score. The next lesson covers translation fine-tuning.

