# Encoder-Decoder Architecture

*AI Engineer › Deep Learning Fundamentals › Sequence Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/encoder-decoder-architecture

The previous lesson covered teacher forcing a training technique for sequence generation models. Encoder-decoder architecture closes out this module by describing the actual structure that uses this technique to perform sequence-to-sequence learning.

![An input sequence compressed by an encoder into a representation with a decoder generating the output sequence from it](../images/encoder-decoder-architecture/1785843626931-292930758.png)

*This is exactly what an encoder decoder architecture does: it compresses the input into a representation then generates the output from that.*

---

## 1. Introduction

### 1.1 What is it?

Encoder-decoder architecture splits a sequence-to-sequence model into two networks. The encoder reads the input sequence and turns it into a representation. The decoder generates the output sequence from that representation one token at a time. The name RNN Encoder-Decoder was used by Kyunghyun Cho and colleagues in 2014 and the same split is still used by models such as T5 and BART and Whisper.

### 1.2 Why does it exist?

Encoder-decoder architecture exists to provide a clean general structure for sequence-to-sequence learning covered in an earlier lesson separating the job of understanding input from the job of generating output.

### 1.3 Why should you learn it?

The encoder-decoder pattern is behind translation and summarisation and speech recognition systems. The original 2017 Transformer is also an encoder-decoder. Once you understand it you can see GPT style decoder-only models and BERT style encoder-only models as the same idea with one half removed.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator first reads and fully understands an entire sentence forming a complete mental summary of its meaning before starting to write out the translation in the new language. Encoder-decoder architecture splits a model into these same two roles understanding then generating.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a translation system needs a clean modular way to separate understanding the source sentence from generating the target sentence. Encoder-decoder architecture provides exactly this clean separation of responsibilities.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the encoder-decoder pattern sequence-to-sequence learning covered in an earlier lesson would lack a clean general reusable structure for implementation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder | The network that reads the source sequence and summarises it |
| Decoder | The network that generates the target sequence from the encoder's summary |
| Context vector | The fixed-size summary passed from encoder to decoder in the basic design |
| Bidirectional encoder | An encoder that reads the source left to right and right to left and combines both |
| Bridge | A small layer that reshapes the encoder's final state to fit the decoder's starting state |
| Bottleneck | The limit caused by squeezing a source of any length into one fixed-size vector |

### 3.2 Fundamental principles

The encoder reads the entire input sequence and summarizes it and this summary passes between the two halves. The decoder then generates the output sequence from that summary.

![The encoder reading the entire input sequence and summarizing it this summary passing between the two and the decoder generating the output sequence from that summary](../images/encoder-decoder-architecture/1785768892706-272195755.png)

*This clean two-part division is exactly what gives encoder-decoder architecture its name and its structural clarity.*

### 3.3 Important components

- The encoder processing the source sequence covered in an earlier lesson time step by time step.
- The context vector the compact summary bridging the encoder and decoder.
- The decoder generating the target sequence often trained using teacher forcing covered in the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Feed the source sequence into the encoder one time step at a time covered in an earlier lesson.
> - Let the encoder produce a final context vector summarizing the entire source sequence.
> - Initialize the decoder using this context vector as its starting point.
> - Generate the target sequence one element at a time optionally using teacher forcing covered in the previous lesson during training.

### 4.2 Internal processing

Internally the encoder builds up an internal state as it processes each time step of the input with its final state serving as the context vector passed to the decoder.

### 4.3 Data flow

A source sequence flows through the encoder to produce a context vector that flows into the decoder that then produces the target sequence one element at a time.

### 4.4 Three families built from this idea

Modern language models keep one or both halves of this design. Knowing which half a model uses tells you what it is good at.

| Family | What it keeps | Examples | Typical use |
|---|---|---|---|
| Encoder-decoder | Both halves | T5 and BART and Whisper and NLLB | Translation and summarisation and speech to text |
| Encoder-only | Only the encoder | BERT | Classification and search embeddings |
| Decoder-only | Only the decoder | GPT and Llama | Chat and open-ended text generation |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The encoder compresses an entire input sequence into one vector called the context vector and the decoder uses it as its starting point for generation.

![The encoder compressing an entire input sequence into one vector called the context vector and the decoder using it as its starting point for generation](../images/encoder-decoder-architecture/1785768894421-965180287.png)

*This single context vector bridging the two halves is both the key strength and a known limitation of the basic encoder-decoder design.*

### 5.2 Component interaction

- Encoder-decoder architecture implements sequence-to-sequence learning covered in an earlier lesson as a concrete reusable structure.
- It is commonly trained using teacher forcing covered in the previous lesson.
- This closes out the sequence models covered in this module before moving to recurrent neural networks the specific layer type typically used to build encoders and decoders in the next module.

### 5.3 Scalability considerations

A basic encoder squeezes a source of any length into the same fixed-size context vector. Bahdanau and colleagues showed in 2014 that translation quality of such models drops as sentences get longer. Their fix was attention which lets the decoder look at every encoder output instead of one vector. You will study it in a later module.

### 5.4 Where it fits in production

Encoder-decoder architecture underlies production translation summarization and speech recognition systems though modern systems often add refinements to address the context vector bottleneck.

---

## 6. Examples

### 6.1 Beginner example

Feed sources of length 3 and 30 and 300 into a GRU encoder and look at the shape of the context vector.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
embed = nn.Embedding(1000, 32)
encoder = nn.GRU(32, 64, batch_first=True)

for length in (3, 30, 300):
    tokens = torch.randint(0, 1000, (1, length))
    outputs, context = encoder(embed(tokens))
    print(f"source length {length:>3}: encoder outputs {tuple(outputs.shape)} context {tuple(context.shape)}")
```

Output: the encoder outputs grow from (1 3 64) to (1 30 64) to (1 300 64) but the context is (1 1 64) every time. Three tokens and three hundred tokens must fit into the same 64 numbers.

### 6.2 Intermediate example

Measure the bottleneck. Train the same small encoder-decoder with a 32-number context to reverse sequences of 5 and 10 and 20 digits for the same number of steps. Accuracy is measured per token with the true previous tokens fed in.

```python
import torch
import torch.nn as nn

SOS, EOS, VOCAB = 10, 11, 12

class EncoderDecoder(nn.Module):
    def __init__(self, hidden=32):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, 16)
        self.encoder = nn.GRU(16, hidden, batch_first=True)
        self.decoder = nn.GRU(16, hidden, batch_first=True)
        self.out = nn.Linear(hidden, VOCAB)

    def forward(self, source, decoder_input):
        _, context = self.encoder(self.embed(source))
        outputs, _ = self.decoder(self.embed(decoder_input), context)
        return self.out(outputs)

def run(length, steps=800):
    torch.manual_seed(0)
    model = EncoderDecoder()
    optimizer = torch.optim.Adam(model.parameters(), lr=0.005)
    loss_fn = nn.CrossEntropyLoss()
    for _ in range(steps):
        source = torch.randint(1, 10, (64, length))
        target = source.flip(1)
        decoder_input = torch.cat([torch.full((64, 1), SOS), target[:, :-1]], dim=1)
        loss = loss_fn(model(source, decoder_input).reshape(-1, VOCAB), target.reshape(-1))
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        source = torch.randint(1, 10, (500, length), generator=torch.Generator().manual_seed(1))
        target = source.flip(1)
        decoder_input = torch.cat([torch.full((500, 1), SOS), target[:, :-1]], dim=1)
        accuracy = (model(source, decoder_input).argmax(-1) == target).float().mean().item()
    return accuracy

for length in (5, 10, 20):
    print(f"reverse {length:>2} digits through a 32-number context: token accuracy {run(length):.1%}")
```

Output: token accuracy is 99.2 percent for 5 digits and 88.3 percent for 10 digits and 60.5 percent for 20 digits. Nothing changed except source length so the drop comes from the fixed-size context.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's 2016 neural machine translation system used an LSTM encoder and an LSTM decoder with attention between them and replaced older phrase-based translation in Google Translate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete encoder-decoder in PyTorch with the encoder and decoder as separate modules. The encoder is bidirectional and a bridge layer turns its two final states into the decoder's starting state. It is trained with teacher forcing from the previous lesson and then decodes greedily. It runs on a laptop CPU in about ten seconds.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
SOS, EOS, VOCAB = 10, 11, 12

class Encoder(nn.Module):
    def __init__(self, hidden=64):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, 32)
        self.rnn = nn.GRU(32, hidden, batch_first=True, bidirectional=True)
        self.bridge = nn.Linear(2 * hidden, hidden)

    def forward(self, source):
        _, final = self.rnn(self.embed(source))
        both_directions = torch.cat([final[0], final[1]], dim=-1)
        return torch.tanh(self.bridge(both_directions)).unsqueeze(0)

class Decoder(nn.Module):
    def __init__(self, hidden=64):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, 32)
        self.rnn = nn.GRU(32, hidden, batch_first=True)
        self.out = nn.Linear(hidden, VOCAB)

    def forward(self, tokens, state):
        output, state = self.rnn(self.embed(tokens), state)
        return self.out(output), state

class EncoderDecoder(nn.Module):
    def __init__(self):
        super().__init__()
        self.encoder = Encoder()
        self.decoder = Decoder()

    def forward(self, source, target):
        context = self.encoder(source)
        start = torch.full((source.size(0), 1), SOS)
        decoder_input = torch.cat([start, target[:, :-1]], dim=1)
        logits, _ = self.decoder(decoder_input, context)
        return logits

    @torch.no_grad()
    def generate(self, source, max_len=12):
        state = self.encoder(source)
        token = torch.full((1, 1), SOS)
        result = []
        for _ in range(max_len):
            logits, state = self.decoder(token, state)
            token = logits.argmax(-1)
            if token.item() == EOS:
                break
            result.append(token.item())
        return result

model = EncoderDecoder()
optimizer = torch.optim.Adam(model.parameters(), lr=0.005)
loss_fn = nn.CrossEntropyLoss()

for step in range(2000):
    source = torch.randint(1, 10, (64, 6))
    target = torch.cat([source.flip(1), torch.full((64, 1), EOS)], dim=1)
    loss = loss_fn(model(source, target).reshape(-1, VOCAB), target.reshape(-1))
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

print(f"final training loss {loss.item():.3f}")
print("context shape:", tuple(model.encoder(torch.tensor([[1, 2, 3, 4, 5, 6]])).shape))
print([2, 7, 1, 8, 2, 8], "->", model.generate(torch.tensor([[2, 7, 1, 8, 2, 8]])))
```

Output: final training loss 0.021 and context shape (1 1 64). The source [2 7 1 8 2 8] is generated as [8 2 8 1 7 2] which is the correct reversal.

### 7.2 Code explanation

- Encoder reads the source in both directions and the bridge maps the 128 combined numbers to a 64-number context with tanh.
- Decoder is a separate module that takes tokens and a state so the same code works for training and for step-by-step generation.
- forward builds the teacher-forced decoder input by putting SOS in front of the target and dropping its last token.
- generate starts from the context and feeds back its own predictions until EOS which is how the model is used for real.

### 7.3 Best coding practices

- Use established encoder-decoder implementations from major libraries rather than building one entirely from scratch for production tasks.
- Be aware of the context vector bottleneck for long sequences and consider attention mechanisms covered in a later module when this becomes a limitation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow with recurrent and transformer layers for building custom encoders and decoders.
- Hugging Face Transformers with pretrained encoder-decoder models such as T5 and BART and Marian and an EncoderDecoderModel class that joins any pretrained encoder with a pretrained decoder.

### 8.2 Frameworks

Most sequence modeling frameworks organize their sequence-to-sequence tools around the encoder-decoder pattern.

### 8.3 Tools

Architecture visualization tools can clearly show the encoder and decoder halves of a model along with the context vector connecting them.

### 8.4 When to use each

Use encoder-decoder architecture whenever implementing a sequence-to-sequence task covered in an earlier lesson like translation or summarization.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a clean general structure for sequence-to-sequence learning.
- Separates the responsibilities of understanding input and generating output clearly.

### 9.2 Drawbacks

- The single context vector can become a bottleneck for very long source sequences.
- Basic encoder-decoder models can struggle to retain information from early parts of a long input sequence.

### 9.3 Trade-offs

Encoder-decoder architecture provides a clean general structure at the cost of a potential information bottleneck through its single context vector a limitation later techniques covered in future modules directly address.

### 9.4 Common mistakes

- Using a basic encoder-decoder model for very long sequences without considering enhancements for the context vector bottleneck.
- Not properly separating encoder and decoder responsibilities when implementing a custom sequence-to-sequence model.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses the encoder-decoder pattern as the foundational structure for sequence-to-sequence tasks often enhanced with additional techniques.

### 10.2 Optimization techniques

Train encoder-decoder models using teacher forcing covered in the previous lesson for faster more stable convergence.

### 10.3 Performance recommendations

Consider attention mechanisms covered in a later module when working with long sequences where the basic context vector becomes a limiting bottleneck.

---

## 11. Real Company Usage

### 11.1 Google

Google used LSTM encoder-decoder models in its 2014 seq2seq paper and in Google Translate from 2016. Its T5 model released in 2019 is a transformer encoder-decoder that treats every task as text to text.

### 11.2 Meta

Meta released BART in 2019 as a pretrained encoder-decoder for summarisation and generation and NLLB-200 in 2022 as an encoder-decoder translation model for 200 languages.

### 11.3 OpenAI

OpenAI's Whisper speech recognition model is a transformer encoder-decoder. Its GPT models on the other hand are decoder-only.

### 11.4 Production architecture

In production the encoder runs once per request and its output is cached. The decoder then runs step by step reusing that cached output so long inputs do not slow down every generated token.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a simple encoder-decoder model on a sequence transformation task and inspect the context vector it produces.

### 12.2 Step-by-step implementation

1. Build a small encoder-decoder model for a simple sequence transformation task like reversing a sequence.
2. Train the model using teacher forcing covered in the previous lesson.
3. Inspect the context vector produced by the encoder for several different input sequences.
4. Evaluate the trained model's performance using its own generated predictions rather than teacher forcing.

### 12.3 Production-ready approach

A production-ready approach uses an established encoder-decoder implementation trains with teacher forcing and considers attention mechanisms covered in a later module for long sequences.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not properly passing the encoder's final state as the decoder's initial state breaking the connection between the two halves.

### 13.2 Debugging techniques

If generated sequences seem disconnected from the input verify the context vector is correctly passed from encoder to decoder.

### 13.3 Monitoring

Monitor output quality specifically on longer input sequences where the context vector bottleneck is most likely to cause problems.

### 13.4 Logging

Log source and target sequence lengths alongside model performance to identify where the context vector bottleneck affects results.

### 13.5 Security

Review generated output for inappropriate content before displaying it to users similar to other sequence generation tasks.

### 13.6 Cost optimization

A well-designed encoder-decoder model avoids unnecessary complexity keeping training and inference cost manageable for the task at hand.

---

## 14. Summary

### 14.1 Key takeaways

- Encoder-decoder architecture splits a model into an encoder that summarizes input and a decoder that generates output.
- The context vector bridges the two halves but can become a bottleneck for long sequences.
- It is typically trained using teacher forcing covered in the previous lesson.

### 14.2 Important points to remember

- The context vector bottleneck is a known limitation addressed by later techniques.
- Encoder-decoder architecture is the foundation for translation summarization and speech systems.
- This closes out the sequence models covered in this module.

### 14.3 Quick revision

Encoder-decoder architecture splits a sequence-to-sequence model into an encoder that summarizes input into a context vector and a decoder that generates output from it trained using teacher forcing. This closes out sequence models. The next module covers recurrent neural networks the specific layer type most commonly used to build these encoders and decoders.

