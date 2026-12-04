# Embeddings

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/embeddings

The previous lesson covered positional encoding which tells the transformer where each token sits. This lesson covers the other half of the input: token embeddings. They turn each token ID into a vector that the encoder and decoder can work with. Position information is then added to these vectors.

![A token like cat mapped to a dense vector a numeric representation the model can use](../images/embeddings/1785843846645-16775211.png)

*This is exactly what embeddings are: dense numeric vectors that represent tokens in a form a model can actually compute with.*

---

## 1. Introduction

### 1.1 What is it?

An embedding is a learned vector of numbers that stands for one token. A transformer keeps an embedding table with one row per token in its vocabulary. A tokenizer first splits text into tokens and maps each one to an integer ID. The embedding layer then looks up row number ID and returns that row. For BERT-base each row has 768 numbers.

### 1.2 Why does it exist?

Neural networks need numbers but a token ID is just a label. ID 2341 is not "bigger" than ID 17 in any useful sense. A one-hot vector avoids that problem but has as many dimensions as the vocabulary and every pair of words is equally far apart. Embeddings are short dense vectors whose values are learned during training so tokens used in similar ways end up with similar vectors.

### 1.3 Why should you learn it?

Every transformer starts with an embedding lookup and many models end with the same table used in reverse to score the next token. The embedding table is often one of the largest single weight matrices in a model. Understanding it helps you reason about vocabulary size and memory and about why the same word can mean different things after the encoder layers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the PIN codes printed on Indian post. The number 411001 alone tells you nothing about Pune. Now imagine instead giving every town a GPS coordinate. Towns near each other get nearby coordinates and you can measure distance. Token IDs are like bare PIN codes. Embeddings are like coordinates in a learned space where tokens used in similar ways sit close together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app wants its search model to treat "chai" and "tea" and "cutting" as related queries. If each word is just an ID the model has no way to share what it learned about one with the others. With embeddings the model learns vectors for these tokens from the contexts they appear in so knowledge transfers between them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every later part of the transformer from attention to feed forward layers works on vectors of size d_model. The embedding layer is the bridge from discrete text to that vector world. Without it the model would have no trainable representation of what each token is.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding | A learned dense vector that represents one token |
| Vocabulary | The fixed set of tokens a model knows. BERT-base has 30522 tokens and GPT-2 has 50257 |
| Embedding table | A matrix of shape vocabulary size by d_model. Row i is the embedding of token i |
| Token ID | The integer a tokenizer assigns to a token. It is used as a row index into the table |
| Subword token | A piece of a word produced by BPE or WordPiece tokenizers. "unhappiness" may become "un" and "happi" and "ness" |
| Weight tying | Using the same matrix for the input embedding and the output layer that scores the next token |
| Static vs contextual | The table gives the same vector for a token everywhere. After the encoder layers the vector depends on the sentence |

### 3.2 Fundamental principles

Every token in the vocabulary gets its own row in a table. Looking up a token ID retrieves that row and this row is the token embedding. Mathematically the lookup is the same as multiplying a one-hot vector by the table but a direct row lookup is far cheaper.

![Every word in the vocabulary getting its own row in a table looking up a word retrieving its corresponding row and this row being the word's numeric embedding](../images/embeddings/1785772270946-316734374.png)

*This lookup table structure is exactly how embeddings convert discrete tokens into the numeric vectors the transformer actually processes.*

### 3.3 Important components

- The embedding table storing one learnable vector for every token in the vocabulary.
- The tokenizer that turns raw text into token IDs. Modern models use subword tokenizers covered in the Large Language Models module.
- The embedding dimension d_model which must match the width of the encoder and decoder layers.
- An optional padding index whose row is kept at zero and never updated.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split raw text into subword tokens and map them to IDs with the tokenizer.
> - Look up each ID in the embedding table to get a vector of size d_model.
> - Multiply by the square root of d_model as in the original transformer and add positional encoding from the previous lesson. Models that use RoPE skip the addition.
> - Feed the result into the first encoder or decoder layer covered in earlier lessons.

### 4.2 Internal processing

The embedding table is an ordinary weight matrix. During backpropagation covered in an earlier module only the rows for tokens present in the batch receive gradient. Tokens that are rare in the training data get few updates which is one reason rare words have weaker representations. In GPT-2 and BERT the same matrix is reused as the output layer so the logit for token i is the dot product of the final hidden vector with embedding row i.

### 4.3 Data flow

Token IDs flow into the embedding lookup and come out as vectors of shape (batch by sequence length by d_model). These combine with positional encoding from the previous lesson and then pass through the stack. The encoder layers turn these static vectors into contextual ones. So "bank" has one row in the table but different vectors after the encoder in "river bank" and in "bank loan".

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Tokens used in similar contexts learn similar embeddings so related tokens sit close together in the embedding space. The space captures usage and meaning rather than an arbitrary ID.

![Words with similar meanings learning to have similar embeddings this placing related words close together in the embedding space and capturing meaning numerically rather than just identity](../images/embeddings/1785772272322-938252480.png)

*This capturing of meaning rather than just arbitrary identity is exactly what makes embeddings so much more useful than simple token indices.*

### 5.2 Component interaction

- Embeddings combine with positional encoding from the previous lesson to form the transformer input.
- They are the first step before data enters the encoder or decoder covered in earlier lessons.
- In many language models the same table is reused as the output projection that scores the next token.

### 5.3 Scalability considerations

The table holds vocabulary size times d_model numbers. BERT-base has 30522 by 768 which is about 23.4 million parameters. Llama 3 8B has a vocabulary of 128256 and d_model of 4096 which is about 525 million parameters for the input table alone. Larger vocabularies shorten sequences because each token covers more text but they cost memory and a bigger output softmax.

### 5.4 Where it fits in production

In production the embedding table ships inside the pretrained checkpoint together with its tokenizer. The two must always match. Loading a tokenizer from one model and weights from another gives wrong or out of range IDs.

---

## 6. Examples

### 6.1 Beginner example

Look up embeddings for a few tokens and confirm that the lookup is the same as a one-hot vector times the table.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
vocab = ["<pad>", "chai", "coffee", "is", "hot", "train", "late"]
embedding = nn.Embedding(len(vocab), 4, padding_idx=0)

ids = torch.tensor([1, 3, 4])
vectors = embedding(ids)
print("vectors shape:", tuple(vectors.shape))
print("row for chai equals table row 1:", torch.equal(vectors[0], embedding.weight[1]))

one_hot = F.one_hot(ids, num_classes=len(vocab)).float()
print("one-hot times table gives the same vectors:", torch.allclose(one_hot @ embedding.weight, vectors))
print("pad row:", embedding.weight[0].tolist())
```

Output:

```text
vectors shape: (3, 4)
row for chai equals table row 1: True
one-hot times table gives the same vectors: True
pad row: [0.0, 0.0, 0.0, 0.0]
```

padding_idx=0 initialises the padding row to zeros and keeps it out of gradient updates.

### 6.2 Intermediate example

Train a tiny embedding table on templated sentences. Drinks appear in the same contexts and cities appear in other contexts. After training the cosine similarity shows that drinks cluster together and cities cluster together. No one told the model which words are drinks.

```python
import random
import torch
import torch.nn as nn
import torch.nn.functional as F

random.seed(0)
torch.manual_seed(0)
drinks = ["chai", "coffee", "lassi"]
cities = ["delhi", "mumbai", "pune"]
words = ["<s>", "i", "drink", "hot", "live", "in", "every", "day"] + drinks + cities
idx = {w: i for i, w in enumerate(words)}

sentences = []
for _ in range(400):
    sentences.append(f"<s> i drink hot {random.choice(drinks)} every day")
    sentences.append(f"<s> i live in {random.choice(cities)} every day")

pairs = []
for s in sentences:
    toks = s.split()
    for a, b in zip(toks, toks[1:]):
        pairs.append((idx[a], idx[b]))
pairs += [(b, a) for a, b in pairs]
x = torch.tensor([p[0] for p in pairs])
y = torch.tensor([p[1] for p in pairs])

emb = nn.Embedding(len(words), 8)
head = nn.Linear(8, len(words))
opt = torch.optim.Adam(list(emb.parameters()) + list(head.parameters()), lr=0.05)
for _ in range(200):
    loss = F.cross_entropy(head(emb(x)), y)
    opt.zero_grad()
    loss.backward()
    opt.step()

def sim(a, b):
    return F.cosine_similarity(emb.weight[idx[a]], emb.weight[idx[b]], dim=0).item()

print(f"chai vs coffee: {sim('chai', 'coffee'):.2f}")
print(f"delhi vs pune:  {sim('delhi', 'pune'):.2f}")
print(f"chai vs delhi:  {sim('chai', 'delhi'):.2f}")
```

Output:

```text
chai vs coffee: 0.83
delhi vs pune:  0.82
chai vs delhi:  0.25
```

This is the same principle that word2vec uses. The Embeddings module later in the course covers word2vec and sentence embeddings in depth.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every pretrained transformer such as BERT or Llama starts with its own token embedding table loaded from the checkpoint. Semantic search systems go one step further. They pass text through a full encoder and pool the output into a single sentence embedding that is stored in a vector database. That is a different use of the word embedding and is covered in the Embeddings module.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of a token embedding layer as used in a language model. It scales by the square root of d_model and ties the input table to the output layer. It also computes the embedding size of three real models.

```python
import math
import torch
import torch.nn as nn

class TinyLM(nn.Module):
    def __init__(self, vocab_size, d_model, pad_id=0):
        super().__init__()
        self.d_model = d_model
        self.embed = nn.Embedding(vocab_size, d_model, padding_idx=pad_id)
        self.lm_head = nn.Linear(d_model, vocab_size, bias=False)
        self.lm_head.weight = self.embed.weight

    def forward(self, ids):
        x = self.embed(ids) * math.sqrt(self.d_model)
        return self.lm_head(x)

model = TinyLM(vocab_size=1000, d_model=32)
token_ids = torch.tensor([[5, 42, 100, 0]])
print("Embeddings shape:", model.embed(token_ids).shape)
print("Logits shape:", model(token_ids).shape)
print("Weights are shared:", model.lm_head.weight is model.embed.weight)
print("Unique parameters:", sum(p.numel() for p in model.parameters()))

for name, vocab, dim in [("BERT-base", 30522, 768), ("GPT-2 small", 50257, 768), ("Llama 3 8B", 128256, 4096)]:
    print(f"{name}: {vocab * dim / 1e6:.1f}M embedding parameters")
```

Output:

```text
Embeddings shape: torch.Size([1, 4, 32])
Logits shape: torch.Size([1, 4, 1000])
Weights are shared: True
Unique parameters: 32000
BERT-base: 23.4M embedding parameters
GPT-2 small: 38.6M embedding parameters
Llama 3 8B: 525.3M embedding parameters
```

### 7.2 Code explanation

- nn.Embedding(vocab_size, d_model) creates a learnable table with one row per token.
- padding_idx keeps the padding row at zero so padding contributes nothing.
- Assigning lm_head.weight = embed.weight ties the two layers. The model has 32000 unique parameters instead of 64000.
- The real model sizes are vocabulary size times d_model from their published configs.

### 7.3 Best coding practices

- Always use the tokenizer that matches the pretrained checkpoint.
- When you add new tokens to a tokenizer call model.resize_token_embeddings(len(tokenizer)) in Hugging Face Transformers so the table grows to match.
- Set padding_idx when the model uses a padding token.
- Initialise new token rows near the mean of existing rows rather than with large random values.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.Embedding and TensorFlow providing tf.keras.layers.Embedding.
- Hugging Face Transformers exposing the table of any model through model.get_input_embeddings().
- Hugging Face tokenizers and tiktoken providing the fast tokenizers that produce token IDs.

### 8.2 Frameworks

Every major framework implements the embedding layer as an indexed lookup so its cost does not depend on vocabulary size. Only memory grows with the vocabulary.

### 8.3 Tools

The TensorFlow Embedding Projector and PCA or t-SNE from scikit-learn project embeddings into 2 or 3 dimensions to inspect clusters of related tokens.

### 8.4 When to use each

Use a trainable embedding layer whenever discrete IDs such as tokens or product IDs or user IDs feed a neural network. Use the pretrained table that comes with a model when fine-tuning that model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns discrete IDs into dense vectors where related tokens can share what they learn.
- Lookup is cheap: one row read per token.
- Weight tying reuses the table as the output layer and saves parameters.

### 9.2 Drawbacks

- Large vocabularies make the table one of the biggest matrices in a model.
- Rare tokens get few gradient updates and weaker vectors.
- A table alone gives one vector per token. Context needs the attention layers that follow.

### 9.3 Trade-offs

A bigger vocabulary means shorter token sequences and faster attention but a larger table and output layer. A larger d_model gives richer vectors but every layer in the stack grows with it because the embedding size must equal the model width.

### 9.4 Common mistakes

- Mixing a tokenizer from one model with weights from another.
- Adding special tokens without resizing the embedding table which causes index errors.
- Forgetting padding_idx so padding tokens get trained vectors.
- Confusing token embeddings from the input table with sentence embeddings from a full encoder.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to keep the embedding table of the pretrained model and fine-tune it with the rest of the model. Teams training from scratch choose the vocabulary size together with the tokenizer.

### 10.2 Optimization techniques

Weight tying saves memory in small models. For very large vocabularies some training setups freeze the input table during light fine-tuning to save optimizer memory.

### 10.3 Performance recommendations

Check embedding similarity for a few known related tokens during development to confirm the table learned sensible structure.

---

## 11. Real Company Usage

### 11.1 Google

Google released word2vec in 2013 which popularised learned word embeddings. BERT from Google uses a WordPiece vocabulary of 30522 tokens with a learned table of size 768.

### 11.2 OpenAI

OpenAI GPT-2 uses a byte pair encoding vocabulary of 50257 tokens and ties its input embedding table to its output layer. OpenAI also open sourced tiktoken which is the tokenizer library for its models.

### 11.3 Meta

Meta AI released fastText which learns embeddings for subword pieces so it can build vectors for words it never saw. Llama 3 from Meta uses a vocabulary of 128256 tokens.

### 11.4 Netflix

Netflix has written publicly on its tech blog about using learned embeddings of titles and members in its recommendation systems. The same lookup table idea is used for item IDs instead of word IDs.

### 11.5 Amazon

Amazon researchers described item to item collaborative filtering for Amazon.com recommendations. Today Amazon Bedrock offers embedding models such as Titan Text Embeddings for semantic search.

### 11.6 Microsoft

Microsoft Research released the E5 family of open text embedding models that are widely used for retrieval.

### 11.7 Production architecture

In production the token embedding table sits at the bottom of every language model and the same lookup idea powers recommendation systems where users and items get their own learned vectors.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small next-word model on a few thousand sentences and visualise its learned embedding table to see which tokens cluster together.

### 12.2 Step-by-step implementation

- Build a vocabulary from a small corpus such as short product reviews and map words to IDs.
- Train a model with nn.Embedding followed by a small transformer encoder or a linear layer to predict the next word.
- Extract embedding.weight and reduce it to 2 dimensions with PCA from scikit-learn.
- Plot the points and label common words. Check whether related words sit close together.
- Compare cosine similarity of a few word pairs before and after training.

### 12.3 Production-ready approach

A production-ready approach uses a pretrained model and its own tokenizer and resizes the table only when new domain tokens must be added.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a token ID that is outside the table. It happens when special tokens are added without resizing the table or when the tokenizer and model come from different checkpoints. On GPU this often shows up as a confusing CUDA device-side assert.

### 13.2 Debugging techniques

Print the maximum token ID in a batch and compare it with embedding.num_embeddings. Running the same batch on the CPU gives a clear index error instead of a CUDA assert.

### 13.3 Monitoring

Monitor the share of unknown or rare tokens in production text. A rising share means the vocabulary no longer fits the incoming data.

### 13.4 Logging

Log the tokenizer name and vocabulary size and d_model with every model version.

### 13.5 Security

Embeddings of user data can leak information about that data. Treat stored embedding vectors with the same care as the original text.

### 13.6 Cost optimization

The embedding table costs memory rather than compute. Choosing a sensible vocabulary size and weight tying keep it under control.

---

## 14. Summary

### 14.1 Key takeaways

- Embeddings turn token IDs into learned dense vectors of size d_model.
- The table has one row per vocabulary token and lookup is just indexing a row.
- Token embeddings are static. The attention layers make them contextual.

### 14.2 Important points to remember

- Table size is vocabulary size times d_model which can reach hundreds of millions of parameters.
- The tokenizer and the embedding table must come from the same model.
- The next lesson covers residual connections a shortcut that helps information flow through deep stacks.

### 14.3 Quick revision

Embeddings convert token IDs into learned dense vectors so tokens used in similar ways end up close together. Together with positional encoding they form the transformer input. The next lesson covers residual connections a shortcut that helps information flow smoothly through the deep stacks of encoder and decoder layers.

