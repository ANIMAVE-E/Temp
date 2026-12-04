# Retrieval-Augmented Fine-Tuning (RAFT)

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/retrieval-augmented-fine-tuning

The previous lesson covered mixture of experts fine-tuning. This lesson covers retrieval-augmented fine-tuning or RAFT. RAFT trains a model to answer from retrieved documents. It learns to find the one useful document among several useless ones and to quote it before answering.

![A model given retrieved context plus a question fine-tuned to use that context effectively grounding its answers in the provided context](../images/retrieval-augmented-fine-tuning/1785875246958-629153982.png)

*RAFT trains a model on a question plus a mix of relevant and distractor documents so it learns to ground its answer in the right one.*

---

## 1. Introduction

### 1.1 What is it?

RAFT is a recipe from a 2024 UC Berkeley paper titled RAFT: Adapting Language Model to Domain Specific RAG. Each training example has a question and a set of documents. One document is the oracle that actually contains the answer. The rest are distractors that look related but do not help.

The target answer is a short chain of reasoning that quotes the relevant lines from the oracle and then gives the final answer. In a fixed share of examples the oracle is left out on purpose so the model also absorbs the domain knowledge and does not just copy text.

### 1.2 Why does it exist?

A plain RAG system feeds the top k retrieved chunks to a general model. Retrievers are never perfect. Some chunks are off topic and sometimes the right chunk is missing. A general model often blends a distractor into its answer. Plain fine-tuning on question and answer pairs ignores documents entirely. RAFT closes this gap by training on the same messy inputs the model will see in production.

### 1.3 Why should you learn it?

If you fine-tune a model for a company knowledge base you will face the open book exam problem. The RAFT recipe is simple to implement with the fine-tuning tools you already know and the paper reported clear gains over plain RAG and over domain fine-tuning followed by RAG on PubMed and HotpotQA and API documentation tasks.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an open book law exam. The student who simply carries the book still has to find the right section fast and must not get distracted by sections that look similar. The student who practised with the book by finding and quoting the right section for many questions does far better. The RAFT paper uses this same open book exam analogy.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank's support assistant retrieves five circulars for every customer question. For a question on RTGS limits it also retrieves circulars on NEFT and IMPS. The base model sometimes mixes up their rules and gives wrong limits. RAFT training on real retrieved sets with these near miss distractors teaches the model to quote the RTGS circular and ignore the rest.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> RAG lessons earlier in this course improved the retriever side with better chunking and embeddings and re-rankers. RAFT improves the reader side. It teaches the generator to cope with what the retriever actually returns rather than what we hope it returns.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RAFT | Retrieval-Augmented Fine-Tuning which trains a model on questions with oracle and distractor documents |
| Oracle document | The document that actually contains the answer to the question |
| Distractor document | A retrieved or sampled document that looks related but does not answer the question |
| P (oracle share) | The fraction of training examples that include the oracle. The best value varied by dataset in the paper so tune it. 0.8 is a common default |
| Chain-of-thought answer | A target answer that quotes the evidence with markers and then states the final answer |
| Context grounding | Basing an answer on the provided documents rather than on memory alone |

### 3.2 Fundamental principles

Standard fine-tuning learns from question and answer pairs alone. RAFT learns from question plus documents plus a reasoned answer that cites the right document.

Three design choices matter most. Distractors must be realistic so the model learns to tell near misses apart. Some examples must leave the oracle out so the model learns the domain and is not lost when retrieval fails. And the answer must quote its evidence because training on quoted reasoning gave a clear gain in the paper.

![Standard fine-tuning learning from question-answer pairs alone compared with RAFT learning to use retrieved context too](../images/retrieval-augmented-fine-tuning/1785875248884-997410544.png)

*This comparison is exactly why RAFT produces a model better prepared for the realities of a deployed RAG system.*

### 3.3 Important components

- Question set: real or generated questions for your domain documents. Many teams generate them with a strong model from each chunk.
- Oracle and distractors: the chunk that answers the question plus k other chunks. Distractors are best taken from your own retriever's top results.
- Reasoned answer: quotes wrapped in markers such as ##begin_quote## and ##end_quote## followed by the final answer.
- Training: ordinary supervised fine-tuning on chat formatted examples often with LoRA.
- Evaluation: answer accuracy and citation accuracy on held-out questions with real retrieval.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split your documents into chunks the same way your RAG system does.
> - Create questions for each chunk so that chunk becomes the oracle.
> - For each question pick k distractors from the retriever's results or from other chunks.
> - Keep the oracle in about P percent of examples and drop it in the rest.
> - Write a chain-of-thought answer that quotes the oracle and ends with the final answer.
> - Shuffle document order and fine-tune.
> - Evaluate with the real retriever on held-out questions.

### 4.2 Internal processing

During training the loss is computed on the answer tokens. To produce the quote the model must attend to the oracle among the distractors. Each example therefore rewards finding the right evidence and penalises copying from the wrong document.

Shuffling document order stops the model from learning that the answer always sits first. Dropping the oracle in some examples pushes the model to store domain facts in its weights. That helps when retrieval misses the right chunk at inference time.

![Training examples with retrieved context and a question model fine-tuned to answer using provided context learning to ignore irrelevant documents](../images/retrieval-augmented-fine-tuning/1785875250548-929380501.png)

*This flow is exactly how RAFT prepares a model to handle both good and imperfect retrieval results gracefully.*

### 4.3 Data flow

RAFT data generation can follow two policies for examples without the oracle. The paper still trains the correct answer so the model memorises domain knowledge. Many production teams instead train a refusal such as saying the documents do not contain the answer because a confident answer without evidence is risky in regulated domains like banking or health. Choose one policy deliberately and measure both accuracy and wrong answer rate.

![RAFT improving on standard RAG by explicitly training the model to handle retrieval imperfections reducing hallucination when context is incomplete or noisy](../images/retrieval-augmented-fine-tuning/1785875252180-40638816.png)

*This is exactly why RAFT-trained models tend to be more reliable in production RAG systems than models fine-tuned without this consideration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Domain documents go through the same chunker and retriever as production. A data generator creates questions and picks distractors and writes cited answers. The fine-tuned reader model is plugged back into the RAG pipeline behind the same retriever.

![A base model plus retrieved-context training examples fine-tuned to ground answers in context handling relevant and irrelevant documents deployed in RAG](../images/retrieval-augmented-fine-tuning/1785875253871-207321503.png)

*This end-to-end view is exactly how RAFT strengthens a model specifically for its role within a larger RAG system.*

### 5.2 Component interaction

- The retriever and re-ranker from earlier modules decide which distractors the model sees in production. Training distractors should come from that same retriever.
- This connects to hallucination evaluation from earlier modules because RAFT is judged on answers that are both correct and supported by the cited text.
- It connects to the previous lessons on continued pretraining and DAPT. Those add domain knowledge from raw text while RAFT teaches the model to use domain documents at answer time.
- The next lesson covers long context fine-tuning which lets the model read more retrieved documents at once.

### 5.3 Scalability considerations

Data generation cost scales with the number of chunks because each chunk needs generated questions and cited answers from a strong model. Training examples are long since each holds several documents so packing and sequence length settings matter. Four or five documents per example is a common starting point.

### 5.4 Where it fits in production

RAFT fits best when the domain is fixed and the document set is fairly stable such as product manuals or regulations or internal policies. If documents change daily keep RAG as the main source of truth and retrain the RAFT model on a schedule.

---

## 6. Examples

### 6.1 Beginner example

Take ten FAQ entries for a single product. For each question include its answer chunk plus three random other FAQ chunks. Fine-tune a small instruct model with LoRA and compare answers with and without fine-tuning on held-out questions.

### 6.2 Intermediate example

Run your real retriever on a few thousand generated questions. Use its top results that are not the oracle as hard distractors and set P to 0.8. Train with cited answers and measure exact match plus whether the quoted text really appears in the oracle.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team builds RAFT data from 2000 policy documents. A strong model writes three questions per chunk. Distractors come from the team's own hybrid retriever. After LoRA training the assistant quotes the right policy more often and the share of answers that mix rules from two policies drops on their held-out test set.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds RAFT training examples in the chat messages format that TRL SFTTrainer accepts. It uses a tiny corpus about Indian payment systems. Each example gets three documents. With probability 0.8 one of them is the oracle and the order is shuffled. The answer quotes the evidence and ends with the final answer as in the paper.

```python
import json
import random

corpus = {
    "d1": "UPI was launched by NPCI in April 2016.",
    "d2": "IMPS allows instant transfers at any hour of the day.",
    "d3": "NEFT settles transactions in half-hourly batches.",
    "d4": "RTGS is meant for high value transfers of two lakh rupees or more.",
    "d5": "Aadhaar Enabled Payment System works with fingerprint authentication.",
}
qa = [
    {"question": "When was UPI launched?", "oracle": "d1",
     "quote": "UPI was launched by NPCI in April 2016.", "answer": "April 2016"},
    {"question": "What is the minimum amount for RTGS?", "oracle": "d4",
     "quote": "RTGS is meant for high value transfers of two lakh rupees or more.", "answer": "Two lakh rupees"},
    {"question": "How does NEFT settle transactions?", "oracle": "d3",
     "quote": "NEFT settles transactions in half-hourly batches.", "answer": "In half-hourly batches"},
]


def build_example(item, rng, num_distractors=3, p_oracle=0.8):
    others = [k for k in corpus if k != item["oracle"]]
    docs = rng.sample(others, num_distractors)
    has_oracle = rng.random() < p_oracle
    if has_oracle:
        docs[0] = item["oracle"]
    rng.shuffle(docs)
    context = "\n".join(f"[{k}] {corpus[k]}" for k in docs)
    reasoning = (f"##begin_quote##{item['quote']}##end_quote## "
                 f"This sentence answers the question. <ANSWER>: {item['answer']}")
    return {
        "messages": [
            {"role": "user", "content": f"Documents:\n{context}\n\nQuestion: {item['question']}"},
            {"role": "assistant", "content": reasoning},
        ],
        "has_oracle": has_oracle,
    }


rng = random.Random(42)
dataset = [build_example(item, rng) for item in qa for _ in range(4)]
print(len(dataset), "examples,", sum(e["has_oracle"] for e in dataset), "with the oracle document")
print(json.dumps(dataset[0]["messages"], indent=1))

```

Output:

```text
12 examples, 11 with the oracle document
[
 {
  "role": "user",
  "content": "Documents:\n[d5] Aadhaar Enabled Payment System works with fingerprint authentication.\n[d3] NEFT settles transactions in half-hourly batches.\n[d1] UPI was launched by NPCI in April 2016.\n\nQuestion: When was UPI launched?"
 },
 {
  "role": "assistant",
  "content": "##begin_quote##UPI was launched by NPCI in April 2016.##end_quote## This sentence answers the question. <ANSWER>: April 2016"
 }
]
```

### 7.2 Code explanation

- corpus maps document ids to chunks. In practice these are chunks from your own knowledge base.
- qa holds each question with its oracle id and the exact quote and the short answer.
- build_example samples distractors from the other documents and replaces one with the oracle when the random draw is below p_oracle.
- rng.shuffle changes document order so the answer position varies.
- The assistant message follows the RAFT format with the quote inside ##begin_quote## and ##end_quote## and the final answer after :.
- random.Random(42) makes the run reproducible. With this seed 11 of 12 examples contain the oracle which is close to the 0.8 target.
- The dataset can be loaded with datasets.Dataset.from_list and passed to TRL SFTTrainer. Compute the loss on the assistant turn only.

### 7.3 Best coding practices

- Take distractors from your real retriever rather than random chunks.
- Keep the chunking identical between training data and production.
- Check that every quote really appears in its oracle before training.
- Hold out whole documents for evaluation so test questions are truly unseen.
- Pick a policy for no-oracle examples and keep it consistent.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL and PEFT: SFTTrainer with LoRA for the training step.
- Gorilla RAFT scripts from UC Berkeley: the reference code that generates RAFT data from documents.
- LlamaIndex RAFT dataset pack and the Azure AI RAFT distillation recipe on GitHub: ready-made pipelines for building RAFT datasets.

### 8.2 Frameworks

RAG frameworks such as LangChain and LlamaIndex supply the chunker and retriever used to pick distractors. Fine-tuning frameworks from the earlier module such as Axolotl or LLaMA-Factory or Unsloth train on the resulting chat data.

### 8.3 Tools

Use RAG evaluation tools such as Ragas or your own scripts to check faithfulness and answer correctness. Also check citation accuracy by testing whether the quoted span exists in the cited document.

### 8.4 When to use each

Use RAFT when you have a fixed domain and a RAG system whose generator is confused by noisy retrieval. If the problem is that the right document is never retrieved improve the retriever first. If the domain knowledge itself is missing consider DAPT before RAFT.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The model learns to ignore distractors and pick the right evidence.
- Quoted reasoning makes answers easier to verify.
- No-oracle examples add domain knowledge so the model degrades more gracefully when retrieval misses.
- It works with any retriever and needs only standard SFT tooling.

### 9.2 Drawbacks

- Generating questions and cited answers for every chunk costs time and API spend.
- Gains depend on how closely training distractors match real retrieval output.
- The model is tuned to one domain and may lose some general ability.
- When documents change the model's memorised knowledge can go stale.

### 9.3 Trade-offs

RAFT trades data preparation effort and some generality for more reliable answers inside one domain's RAG system.

### 9.4 Common mistakes

- Training only with the oracle and no distractors.
- Using random easy distractors that look nothing like real retrieval results.
- Always placing the oracle first.
- Answer targets without quoted evidence.
- Evaluating on questions from the same chunks used in training.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is to follow the published recipe. That means about four distractors and P near 0.8 and cited chain-of-thought answers. Then tune these values on a held-out set.

### 10.2 Optimization techniques

Use hard negatives from the retriever as distractors. Deduplicate near identical chunks so a distractor is not secretly another oracle. Try a few values of P and keep the one with the best held-out accuracy.

### 10.3 Performance recommendations

Measure exact match or a judge score and citation accuracy and the rate of answers given when the oracle is missing. Compare the RAFT model against the base model with the same retriever.

---

## 11. Real Company Usage

### 11.1 Google

Google Research's REALM and DeepMind's RETRO trained language models together with retrieval during pretraining. They are earlier steps toward models that learn to use retrieved text.

### 11.2 OpenAI

OpenAI's fine-tuning cookbook includes a RAG example that fine-tunes a model on questions with retrieved context and trains it to say it does not know when the context lacks the answer.

### 11.3 Meta

Meta researchers published RA-DIT in 2023 which fine-tunes both the language model to use retrieved passages and the retriever to return passages the model finds helpful.

### 11.4 UC Berkeley

The RAFT paper from the Berkeley Gorilla team in 2024 trained Llama 2 7B with oracle and distractor documents and reported gains on PubMed and HotpotQA and Gorilla API benchmarks.

### 11.5 LlamaIndex

LlamaIndex released a RAFT dataset pack that turns a document into RAFT training data so teams can try the method on their own files.

### 11.6 Microsoft

Microsoft promoted RAFT on its Azure AI blog in 2024 and published a RAFT distillation recipe that uses a large model to generate the training data for a smaller model.

### 11.7 Production architecture

A typical production setup generates RAFT data with the production retriever. It trains a LoRA adapter on a small open model and serves it behind the same RAG pipeline with citation checks on the output.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a RAFT data generator for a small document set such as twenty pages of a product manual. Train a small model on it and compare it with the base model.

### 12.2 Step-by-step implementation

1. Chunk the documents and write or generate two questions per chunk with the exact supporting quote.
2. Use a BM25 or embedding retriever to fetch the top five chunks per question and use the non-oracle ones as distractors.
3. Build examples with the program from section 7 using P of 0.8.
4. Fine-tune a small instruct model with LoRA on the messages data.
5. Compare exact match and citation accuracy against the base model on held-out documents.

### 12.3 Production-ready approach

A production-ready approach uses the production chunker and retriever for distractors. It validates quotes and holds out whole documents. It tracks accuracy and citation accuracy and wrong answer rate when the oracle is missing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is distractors that accidentally contain the answer because the same fact appears in several chunks. The model is then punished for a correct answer. Another bug is oracle chunks that differ from production chunks because a different splitter was used.

### 13.2 Debugging techniques

When a RAFT model still answers wrongly look at the retrieved set for failing questions. If the oracle is missing it is a retriever problem. If the oracle is present but the model quotes a distractor add more hard negatives of that kind to training.

### 13.3 Monitoring

Monitor answer correctness and the share of answers whose quote is found in the retrieved text. A drop often means documents have changed since training.

### 13.4 Logging

Log P and k and the distractor source and the chunking settings and the question generator model for every RAFT dataset version.

### 13.5 Security

Training documents and generated questions may contain customer or employee data. Mask such data before training because the no-oracle examples deliberately push facts into model weights where they cannot be removed easily.

### 13.6 Cost optimization

Generate data with a strong model once and train a small model with LoRA. A small RAFT model behind a good retriever can be cheaper to serve than a large general model.

---

## 14. Summary

### 14.1 Key takeaways

- RAFT trains a model on a question plus an oracle document and several distractors.
- In some examples the oracle is left out so the model also learns the domain.
- Target answers quote the evidence before giving the final answer.
- Realistic distractors from your own retriever are what make it work.

### 14.2 Important points to remember

- Take distractors from the production retriever and shuffle document order.
- Validate quotes and evaluate citation accuracy not just final answers.
- Decide whether no-oracle examples should answer or refuse.
- The next lesson covers long context fine-tuning which lets a model read much longer inputs.

### 14.3 Quick revision

RAFT trains a model to answer from retrieved documents by mixing the oracle with distractors and training cited answers. It makes the generator in a RAG system more robust to noisy retrieval. The next lesson covers long context fine-tuning which lets a model read much longer inputs.

