# Sequence-to-Sequence Learning

*AI Engineer › Deep Learning Fundamentals › Sequence Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/sequence-to-sequence-learning

The previous lesson covered time steps referencing individual positions within a sequence. Sequence-to-sequence learning builds on this transforming one whole sequence into another potentially different sequence.

![An input sequence processed by a model into an output sequence of possibly a different length](../images/sequence-to-sequence-learning/1785843623872-309429898.png)

*This is exactly what sequence to sequence learning does: it maps an input sequence to an output sequence even one of a different length.*

---

## 1. Introduction

### 1.1 What is it?

Sequence-to-sequence learning often shortened to seq2seq trains a model to map an input sequence to an output sequence whose length can differ from the input. The idea became popular in 2014 when Ilya Sutskever and colleagues at Google showed that neural networks could translate English to French this way. Kyunghyun Cho and colleagues published a similar model in the same year.

### 1.2 Why does it exist?

Sequence-to-sequence learning exists because many important tasks like translation take a sequence as input and need to produce a genuinely different sequence as output not just a single label or number.

### 1.3 Why should you learn it?

Sequence-to-sequence learning underlies many of the most impactful language applications including translation summarization and speech recognition.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A human translator reads an entire sentence in one language and produces a complete meaningful sentence in another often with a different number of words rather than translating word by word in isolation. Sequence-to-sequence learning automates exactly this kind of whole-sequence transformation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to build an automatic translation feature but realizes a simple classifier covered in earlier modules cannot handle input and output of different lengths and structures. Sequence-to-sequence learning directly solves this exact problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without sequence-to-sequence learning tasks like translation or summarization where output length differs from input length would have no natural modeling approach.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sequence-to-sequence learning | Mapping an input sequence to an output sequence of possibly different length |
| Source sequence | The input sequence such as a Hindi sentence |
| Target sequence | The desired output sequence such as its English translation |
| SOS and EOS | Special start of sequence and end of sequence tokens that tell the model where to begin output and when to stop |
| Autoregressive decoding | Producing the output one token at a time where each new token depends on the tokens already produced |
| Beam search | A decoding method that keeps the few best partial outputs at each step instead of only the single best |

### 3.2 Fundamental principles

An input sequence like a sentence in one language five words long can produce an output sequence the translated sentence seven words long. Input and output lengths do not need to match.

![An input sequence a sentence in one language five words long an output sequence the translated sentence seven words long and input and output lengths not needing to match](../images/sequence-to-sequence-learning/1785768456541-567039169.png)

*This flexibility in length is exactly what makes sequence-to-sequence learning suitable for tasks like translation where languages rarely map word for word.*

### 3.3 Important components

- The source sequence that is read in full before any output is produced.
- The target sequence wrapped with SOS at the start and EOS at the end so the model can learn when to stop.
- An encoder-decoder model covered two lessons from now that reads the source and writes the target.
- A decoding strategy such as greedy decoding or beam search used at inference time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Read the entire source sequence time step by time step as in the previous lesson.
> - Summarise it into an internal representation.
> - Start the output with the SOS token and predict the first output token.
> - Feed each predicted token back in and predict the next one.
> - Stop when the model predicts EOS or a maximum length is reached.

### 4.2 Internal processing

Internally the model first builds a representation of the whole source sequence. It then generates the target one token at a time. In the basic model each output step sees only that summary and the tokens produced so far. Attention covered in a later module lets each output step look back at every source position directly.

### 4.3 Data flow

A source sequence flows into the model producing an internal representation that then flows into a generation process that produces the target sequence one element at a time.

### 4.4 Decoding strategies

- Greedy decoding picks the single most likely token at every step. It is fast but one early bad choice cannot be undone.
- Beam search keeps the k best partial outputs at every step with k often between 4 and 10 for translation and returns the best complete one.
- A maximum output length is always set so a model that never predicts EOS cannot loop forever.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Translation transforms sentence to sentence summarization transforms long text to short text and speech recognition transforms audio to text. All are sequence-to-sequence tasks.

![Translation transforming sentence to sentence summarization transforming long text to short text speech recognition transforming audio to text and all being sequence-to-sequence tasks](../images/sequence-to-sequence-learning/1785768458404-95865197.png)

*This variety of applications shows just how broadly sequence-to-sequence learning applies across different real-world problems.*

### 5.2 Component interaction

- Seq2seq builds directly on sequence data and time steps from the previous two lessons.
- Teacher forcing in the next lesson is the standard way to train the decoder.
- The encoder-decoder architecture two lessons from now is the concrete structure that implements seq2seq.

### 5.3 Scalability considerations

Sequence-to-sequence models must handle both source and target sequences of varying lengths adding complexity compared to fixed-size input and output tasks.

### 5.4 Where it fits in production

Sequence-to-sequence learning powers production translation services text summarization tools and speech-to-text systems.

---

## 6. Examples

### 6.1 Beginner example

Real seq2seq tasks rarely keep the same length. Count source and target tokens for three tasks.

```python
pairs = [
    ("translation", "mujhe ek cup chai chahiye", "I want a cup of tea"),
    ("summarisation", "the match was delayed by rain and finally started at 9 pm", "rain delayed the match"),
    ("question to SQL", "how many orders came from Pune", "SELECT COUNT(*) FROM orders WHERE city = 'Pune'"),
]
for task, source, target in pairs:
    s, t = source.split(), target.split()
    print(f"{task:<16} source {len(s):>2} tokens -> target {len(t):>2} tokens")
```

Output: translation goes from 5 tokens to 6. Summarisation goes from 12 tokens to 4. Question to SQL goes from 6 tokens to 8. A model with a fixed output size cannot handle all three which is why seq2seq generates until EOS.

### 6.2 Intermediate example

See how one training example becomes decoder inputs and labels with SOS and EOS. The input is the target shifted right by one step.

```python
SOS, EOS = "<sos>", "<eos>"
target = ["I", "want", "tea"]

decoder_input = [SOS] + target
decoder_labels = target + [EOS]
for t, (fed, expected) in enumerate(zip(decoder_input, decoder_labels)):
    print(f"step {t}: decoder sees {fed:<6} and must predict {expected}")
```

Output: at step 0 the decoder sees SOS and must predict I. Then it sees I and must predict want. Then want and must predict tea. Finally it sees tea and must predict EOS.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google Translate switched to a neural seq2seq system in 2016. In India AI4Bharat at IIT Madras released IndicTrans2 an open seq2seq translation model covering all 22 scheduled Indian languages.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete seq2seq model in PyTorch that learns to reverse a list of five digits and then generates answers token by token with greedy decoding. It uses a GRU which is a recurrent layer you will study in the next modules. It trains on a laptop CPU in about ten seconds.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
SOS, EOS, VOCAB = 10, 11, 12

def make_batch(n, length=5):
    source = torch.randint(1, 10, (n, length))
    target = torch.cat([source.flip(1), torch.full((n, 1), EOS)], dim=1)
    return source, target

class Seq2Seq(nn.Module):
    def __init__(self, hidden=64):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, 32)
        self.encoder = nn.GRU(32, hidden, batch_first=True)
        self.decoder = nn.GRU(32, hidden, batch_first=True)
        self.out = nn.Linear(hidden, VOCAB)

    def forward(self, source, decoder_input):
        _, summary = self.encoder(self.embed(source))
        outputs, _ = self.decoder(self.embed(decoder_input), summary)
        return self.out(outputs)

    @torch.no_grad()
    def generate(self, source, max_len=10):
        _, state = self.encoder(self.embed(source))
        token = torch.full((source.size(0), 1), SOS)
        result = []
        for _ in range(max_len):
            output, state = self.decoder(self.embed(token), state)
            token = self.out(output).argmax(-1)
            if token.item() == EOS:
                break
            result.append(token.item())
        return result

model = Seq2Seq()
optimizer = torch.optim.Adam(model.parameters(), lr=0.005)
loss_fn = nn.CrossEntropyLoss()

for step in range(1500):
    source, target = make_batch(64)
    decoder_input = torch.cat([torch.full((64, 1), SOS), target[:, :-1]], dim=1)
    logits = model(source, decoder_input)
    loss = loss_fn(logits.reshape(-1, VOCAB), target.reshape(-1))
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
    if step % 500 == 0 or step == 1499:
        print(f"step {step} loss {loss.item():.3f}")

for example in ([3, 1, 4, 1, 5], [9, 2, 6, 5, 3]):
    print(example, "->", model.generate(torch.tensor([example])))
```

Output: the loss falls from 2.498 at step 0 to 0.112 at step 500 and 0.027 at step 1000 and 0.023 at step 1499. Then [3 1 4 1 5] becomes [5 1 4 1 3] and [9 2 6 5 3] becomes [3 5 6 2 9].

### 7.2 Code explanation

- make_batch builds source digits and a target that is the reversed digits followed by EOS.
- The encoder GRU reads the whole source and its final state is the summary passed to the decoder.
- During training the decoder input is SOS followed by the target shifted right which is teacher forcing from the next lesson.
- generate starts from SOS and feeds each predicted token back in until it predicts EOS which is greedy autoregressive decoding.

### 7.3 Best coding practices

- For real tasks fine-tune a pretrained seq2seq model such as T5 or mBART or an IndicTrans2 checkpoint instead of training from scratch.
- Track source and target lengths separately and always set a maximum output length.
- Evaluate with generated outputs and not with the training loss alone.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with pretrained seq2seq models such as T5 and BART and Marian translation models.
- OpenNMT and Fairseq libraries built for translation research.
- sacreBLEU for computing standard translation scores.

### 8.2 Frameworks

Most major deep learning frameworks provide dedicated support for sequence-to-sequence architectures given their widespread use in language tasks.

### 8.3 Tools

BLEU and chrF compare generated text with reference translations and ROUGE does the same for summaries. sacreBLEU makes BLEU scores comparable across papers by fixing tokenisation.

### 8.4 When to use each

Use sequence-to-sequence learning whenever a task requires transforming an entire input sequence into a genuinely different output sequence.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles input and output sequences of different lengths naturally.
- Applicable to a wide range of important tasks like translation and summarization.

### 9.2 Drawbacks

- More complex to train than simpler classification or regression tasks covered in earlier modules.
- Can struggle with very long sequences without additional techniques covered in later modules.

### 9.3 Trade-offs

Sequence-to-sequence learning trades some training complexity for the ability to handle genuinely flexible variable-length input and output transformations.

### 9.4 Common mistakes

- Assuming input and output sequences must be the same length when sequence-to-sequence learning is specifically designed to handle differences.
- Not evaluating model output using metrics appropriate for sequence generation tasks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice fine-tunes a pretrained seq2seq model such as T5 or mBART instead of training one from scratch. These use the encoder-decoder pattern covered two lessons from now.

### 10.2 Optimization techniques

Use teacher forcing covered in the next lesson during training to help sequence-to-sequence models converge more reliably.

### 10.3 Performance recommendations

Evaluate sequence-to-sequence models using task-appropriate metrics like translation quality scores rather than simple accuracy.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published the 2014 seq2seq translation paper and in 2016 moved Google Translate to its neural machine translation system.

### 11.2 Meta

Meta's NLLB-200 model released in 2022 is a seq2seq translation model covering 200 languages including many Indian ones.

### 11.3 OpenAI

Whisper is a seq2seq model that maps a sequence of audio frames to a sequence of text tokens.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicTrans2 an open seq2seq model for translation between English and the 22 scheduled Indian languages.

### 11.5 Production architecture

A production seq2seq service tokenises the input and runs the encoder once. It then runs the decoder step by step with beam search and a maximum length and finally detokenises the output. Caching the decoder state between steps keeps generation fast.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple sequence-to-sequence model that learns to reverse or transform short numeric sequences.

### 12.2 Step-by-step implementation

1. Generate a small dataset of input sequences and their corresponding transformed output sequences.
2. Build a simple encoder-decoder model to learn this transformation.
3. Train the model on this dataset.
4. Evaluate whether the model correctly transforms new unseen input sequences.

### 12.3 Production-ready approach

A production-ready approach uses an established pretrained sequence-to-sequence model fine-tuning it for the specific task rather than training entirely from scratch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not properly handling variable-length source and target sequences leading to shape mismatches or truncated output.

### 13.2 Debugging techniques

If generated sequences look truncated or malformed check how the model handles sequence length limits and end-of-sequence signals.

### 13.3 Monitoring

Monitor output sequence quality using task-appropriate metrics in production not just simple accuracy.

### 13.4 Logging

Log source and generated target sequences for every prediction made in production for auditing and quality review.

### 13.5 Security

Review generated output for inappropriate or unintended content before displaying it to users.

### 13.6 Cost optimization

Limiting maximum sequence length appropriately helps control the compute cost of both training and generating sequences.

---

## 14. Summary

### 14.1 Key takeaways

- Sequence-to-sequence learning transforms an entire input sequence into an entire output sequence.
- Input and output lengths do not need to match.
- It powers tasks like translation summarization and speech recognition.

### 14.2 Important points to remember

- It is implemented with the encoder-decoder architecture covered two lessons from now.
- Evaluate with task metrics such as BLEU or ROUGE and not simple accuracy.
- The next lesson covers teacher forcing the standard technique for training these models.

### 14.3 Quick revision

Sequence-to-sequence learning transforms an entire input sequence into an output sequence of potentially different length powering tasks like translation and summarization. The next lesson covers teacher forcing a specific technique used to train these sequence-to-sequence models more effectively.

