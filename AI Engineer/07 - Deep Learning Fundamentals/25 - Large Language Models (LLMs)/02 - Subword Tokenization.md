# Subword Tokenization

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/subword-tokenization

The previous lesson covered whole word tokenization. This lesson covers subword tokenization splitting text into smaller pieces to handle rare and unseen words much better.

![The word unhappiness split into subword pieces un happy and ness](../images/subword-tokenization/1785844116537-418835531.png)

*This is exactly what subword tokenization does: it splits words into meaningful smaller pieces handling rare words gracefully.*

---

## 1. Introduction

### 1.1 What is it?

Subword tokenization splits words into smaller reusable pieces letting a model handle rare or entirely new words by combining familiar pieces.

### 1.2 Why does it exist?

Subword tokenization exists because whole-word tokenization covered in the previous lesson cannot handle words it never saw during training while subword pieces almost always can be reused.

### 1.3 Why should you learn it?

Subword tokenization is what virtually every modern large language model actually uses making it essential to understand how these models really process text.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone unfamiliar with the word unbelievability can still understand it by recognizing the familiar pieces un believe and ability inside it. Subword tokenization gives a model this same ability breaking unfamiliar words into recognizable smaller pieces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's language model keeps failing on rare product names typos and made-up words that whole-word tokenization cannot handle. Subword tokenization solves this by breaking these words into smaller familiar pieces the model has actually seen before.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without subword tokenization a model would need a separate token for every possible word an impossible requirement given how many words and word variations exist.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Subword | A piece of a word. It can be a whole common word a word part like ization or a single character or byte |
| Byte pair encoding (BPE) | An algorithm that starts from single characters (or bytes) and repeatedly merges the most frequent adjacent pair into a new token. Used by GPT models and Llama 3 |
| Byte level BPE | BPE that starts from the 256 possible bytes so any text in any script can always be encoded and no unknown token is ever needed |
| WordPiece | A close relative of BPE used by BERT. Pieces that continue a word are marked with ## |
| Unigram (SentencePiece) | A method that keeps a large set of candidate pieces and prunes them using a probability model. Used by T5 and many multilingual models |
| Merge rule | One learned instruction of the form join a and b into ab. A BPE tokenizer is mostly an ordered list of these rules |
| Unknown token | A placeholder for text a tokenizer cannot represent. Byte level tokenizers avoid it completely |

### 3.2 Fundamental principles

A word like playing goes into a subword tokenizer. It can split into subwords: play and ing. Very common words usually get their own single token so real tokenizers such as GPT-2 keep playing whole. Rarer forms are the ones that get split into reusable pieces.

![The word playing going into a subword tokenizer and splitting into subwords play and ing](../images/subword-tokenization/1785775047881-12401510.png)

*This kind of split lets the model reuse the same play and ing pieces across many different related words.*

### 3.3 Important components

- A subword vocabulary listing the reusable pieces the tokenizer can produce.
- A splitting algorithm like byte pair encoding deciding how to break words into subwords.
- A fallback that guarantees any text can be represented. Byte level BPE falls back to raw bytes so even emoji or a new script never becomes an unknown token.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a vocabulary of single characters or the 256 bytes.
> - Count every adjacent pair of symbols across a huge training corpus.
> - Merge the most frequent pair into a new symbol and add it to the vocabulary. Record this as a merge rule.
> - Repeat until the vocabulary reaches the target size such as 50,000 or 128,000 tokens.
> - To tokenize new text split it into characters or bytes and apply the learned merge rules in the same order they were learned.

### 4.2 Internal processing

Internally the method depends on the algorithm. A BPE tokenizer does not search for the longest piece. It applies its merge rules in the order they were learned so frequent pairs get joined first and common words end up as single tokens. WordPiece used by BERT does use a greedy longest match from the start of each word. A Unigram tokenizer picks the most probable split according to its piece probabilities.

### 4.3 Data flow

Text is first pre split into rough chunks such as words with their leading space. Each chunk is broken into characters or bytes and the learned merges or matching rules turn it into subword tokens. Those tokens are mapped to IDs and passed to the model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A rare word like unbelievability splits into familiar subword pieces such as un believ and ability. The real GPT-2 split is un bel iev ability as the code below shows. Either way the model handles the word without needing an unknown token.

![A rare word unbelievability splitting into familiar subword pieces un believ ability and the model handling it without an unknown token](../images/subword-tokenization/1785775049202-364696686.png)

*This graceful handling of rare words is exactly why subword tokenization became the standard approach for modern language models.*

### 5.2 Component interaction

- Subword tokenization directly improves on the whole-word tokenization covered in the previous lesson.
- The resulting subword tokens feed into the embeddings covered in an earlier module.
- The vocabulary covered in the next lesson defines every subword piece the tokenizer can use.

### 5.3 Scalability considerations

Subword tokenization keeps vocabulary size manageable since a moderate number of subword pieces can represent an enormous number of possible words.

### 5.4 Where it fits in production

Virtually every modern production language model uses subword tokenization as its standard text processing approach.

---

## 6. Examples

### 6.1 Beginner example

Training a tiny BPE tokenizer by hand to see where subword pieces come from.

The best way to understand BPE is to train it by hand on a tiny corpus. Each word is written as characters with an end of word marker and its frequency. The loop below finds the most frequent adjacent pair five times and merges it.

```python
from collections import Counter

corpus = {"l o w </w>": 5, "l o w e r </w>": 2, "n e w e s t </w>": 6, "w i d e s t </w>": 3}

def pair_counts(corpus):
    pairs = Counter()
    for word, freq in corpus.items():
        symbols = word.split()
        for a, b in zip(symbols, symbols[1:]):
            pairs[a, b] += freq
    return pairs

def merge(pair, corpus):
    a, b = pair
    merged = {}
    for word, freq in corpus.items():
        symbols = word.split()
        out, i = [], 0
        while i < len(symbols):
            if i < len(symbols) - 1 and symbols[i] == a and symbols[i + 1] == b:
                out.append(a + b)
                i += 2
            else:
                out.append(symbols[i])
                i += 1
        merged[" ".join(out)] = freq
    return merged

for step in range(1, 6):
    pairs = pair_counts(corpus)
    best = max(pairs, key=pairs.get)
    corpus = merge(best, corpus)
    print(f"merge {step}: {best} -> {''.join(best)}")

print(list(corpus))

```

Output:

```text
merge 1: ('e', 's') -> es
merge 2: ('es', 't') -> est
merge 3: ('est', '</w>') -> est</w>
merge 4: ('l', 'o') -> lo
merge 5: ('lo', 'w') -> low
['low </w>', 'low e r </w>', 'n e w est</w>', 'w i d est</w>']

```

After five merges the tokenizer has learned est (as a word ending) and low as single tokens. A new word such as lowest would now split as low plus est even though it never appeared in training. Real tokenizers run tens of thousands of such merges.

### 6.2 Intermediate example

Comparing how two real subword tokenizers split common words rare words and Indian names.

The real comparison below runs GPT-2 (byte level BPE) and BERT (WordPiece) on the same words. Common words stay whole while rare words and Indian names split into pieces. The ## prefix in BERT marks a piece that continues the previous one.

```python
from transformers import AutoTokenizer

gpt2 = AutoTokenizer.from_pretrained("gpt2")
bert = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")

for word in ["playing", "unbelievability", "tokenization", "Bengaluru", "chaiwala"]:
    print(f"{word:16} GPT-2: {gpt2.tokenize(word)}")
    print(f"{'':16} BERT:  {bert.tokenize(word)}")

```

Output:

```text
playing          GPT-2: ['playing']
                 BERT:  ['playing']
unbelievability  GPT-2: ['un', 'bel', 'iev', 'ability']
                 BERT:  ['un', '##bel', '##ie', '##va', '##bility']
tokenization     GPT-2: ['token', 'ization']
                 BERT:  ['token', '##ization']
Bengaluru        GPT-2: ['B', 'eng', 'al', 'uru']
                 BERT:  ['bengal', '##uru']
chaiwala         GPT-2: ['ch', 'ai', 'w', 'ala']
                 BERT:  ['cha', '##i', '##wala']

```

Neither tokenizer ever needs an unknown token here and each makes different splits. That is why token counts must always be measured with the tokenizer of the model you actually use.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every major large language model uses subword tokenization. OpenAI's GPT models and Meta's Llama 3 use byte level BPE while Google's Gemma models use SentencePiece. This lets them accept any text a user types including typos code emoji and Hinglish without failing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example showing subword tokenization of a rare word with the pretrained GPT-2 tokenizer. It also maps the pieces to IDs and joins them back into the original word.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")

text = "unbelievability"
tokens = tokenizer.tokenize(text)
ids = tokenizer.convert_tokens_to_ids(tokens)

print("Subword tokens:", tokens)
print("Token IDs:", ids)
print("Rebuilt:", tokenizer.convert_tokens_to_string(tokens))

```

Output:

```text
Subword tokens: ['un', 'bel', 'iev', 'ability']
Token IDs: [403, 6667, 11203, 1799]
Rebuilt: unbelievability

```

### 7.2 Code explanation

- tokenize splits even a rare word into recognizable subword pieces. Here one word became four tokens.
- convert_tokens_to_ids looks each piece up in the vocabulary.
- convert_tokens_to_string joins the pieces back so no information is lost. This round trip is a key property of byte level BPE.

### 7.3 Best coding practices

- Trust the tokenizer's own subword splitting rather than trying to guess splits manually.
- Be aware that different subword tokenizers can produce different splits for the same word.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Tokenizers providing fast implementations of common subword tokenization algorithms.
- SentencePiece a widely used library for training custom subword tokenizers.

### 8.2 Frameworks

Nearly every modern language model framework relies on some form of subword tokenization as its default text processing approach.

### 8.3 Tools

The Hugging Face tokenizers library and SentencePiece can both train a new subword vocabulary on your own text in a few minutes on a laptop.

### 8.4 When to use each

Use the pretrained tokenizer that ships with your model. A new vocabulary only makes sense when you train a model from scratch or for a highly specialised domain or language because a model cannot use token IDs it was never trained on.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles rare and entirely new words gracefully without needing a placeholder unknown token.
- Keeps vocabulary size manageable while covering a huge range of possible words.

### 9.2 Drawbacks

- Splitting a rare word into many small pieces uses more tokens than a whole-word representation would.
- Different subword tokenizers can split the same text differently complicating direct comparisons.

### 9.3 Trade-offs

Subword tokenization trades some token efficiency on rare words for the ability to represent virtually any text without failure.

### 9.4 Common mistakes

- Assuming subword splits are intuitive or predictable without checking the tokenizer's actual output.
- Mixing tokenizers from different models producing incompatible token sequences.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses subword tokenization by default for nearly all modern language model development.

### 10.2 Optimization techniques

For highly specialised text a general tokenizer may split key terms into many pieces. Training a new vocabulary only helps if you also train the model with it. With a pretrained model the usual option is to add a few domain tokens with tokenizer.add_tokens then resize the embedding matrix and fine tune so the new rows learn useful values.

### 10.3 Performance recommendations

Check how many tokens common domain-specific terms use since inefficient splitting can inflate token counts unexpectedly.

---

## 11. Real Company Usage

### 11.1 Google

Google released SentencePiece which trains BPE or Unigram subword vocabularies directly on raw text. T5 and the Gemma models use SentencePiece tokenizers.

### 11.2 OpenAI

OpenAI's GPT-2 introduced byte level BPE for language models and its tiktoken library implements the byte level BPE encodings used by later GPT models.

### 11.3 Meta

Meta's Llama 3 uses a byte level BPE tokenizer with about 128,000 tokens. Meta reported that it encodes text more efficiently than the 32,000 token SentencePiece vocabulary of Llama 2.

### 11.4 Google (BERT)

BERT released by Google in 2018 uses WordPiece with about 30,000 tokens. Its ## continuation marker is still seen in many search and classification models today.

### 11.5 Amazon

Amazon's Bedrock models all use subword tokenizers and its pricing is per token so the same text can cost a different number of tokens on different models.

### 11.6 Microsoft

Microsoft's Phi small language models use subword tokenizers and the same tokenizer must be loaded with the model for correct results.

### 11.7 Production architecture

Every production large language model deployment uses subword tokenization to reliably process arbitrary user input text.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that compares how different words including rare and made-up ones get split by a subword tokenizer.

### 12.2 Step-by-step implementation

1. Load a pretrained subword tokenizer.
2. Tokenize a mix of common words rare words and made-up words.
3. Compare the number of subword pieces each word produces.
4. Discuss why rare and made-up words tend to split into more pieces.

### 12.3 Production-ready approach

A production-ready approach always uses the exact subword tokenizer paired with the deployed model ensuring consistent correct token processing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming word count and token count are the same when subword tokenization often produces more tokens than words.

### 13.2 Debugging techniques

If token usage seems unexpectedly high inspect the actual subword splits to see which words are being broken into many pieces.

### 13.3 Monitoring

Monitor average tokens per word in production since a rising trend can signal more rare or unusual text is being submitted.

### 13.4 Logging

Log token counts alongside raw text length helping track how efficiently the tokenizer handles incoming data.

### 13.5 Security

Validate input length in terms of token count not just character count since subword tokenization can produce more tokens than expected.

### 13.6 Cost optimization

Since providers often bill per token understanding subword splitting behavior helps estimate and control costs more accurately.

---

## 14. Summary

### 14.1 Key takeaways

- Subword tokenization splits words into smaller reusable pieces.
- It handles rare and entirely new words gracefully without needing an unknown token.
- It is the standard tokenization approach for virtually all modern language models.

### 14.2 Important points to remember

- Different subword tokenizers can split the same text differently.
- Rare words typically use more tokens than common ones under subword tokenization.
- The next lesson covers vocabulary the full set of pieces a model knows.

### 14.3 Quick revision

Subword tokenization splits words into smaller reusable pieces letting a model handle rare and entirely new words gracefully. The next lesson covers vocabulary the complete set of subword pieces a tokenizer and model actually know.

