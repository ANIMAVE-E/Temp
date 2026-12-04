# Teacher Forcing

*AI Engineer › Deep Learning Fundamentals › Sequence Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/teacher-forcing

The previous lesson covered sequence-to-sequence learning transforming an entire input sequence into an output sequence. Teacher forcing is a specific technique for training this kind of transformation addressing a subtle problem in how these models learn.

![The true previous output used during training fed as the next input instead of the model's own prediction](../images/teacher-forcing/1785843625437-287970032.png)

*This is exactly what teacher forcing does: it feeds the correct previous output during training instead of the model's own possibly wrong prediction.*

---

## 1. Introduction

### 1.1 What is it?

Teacher forcing is a training technique for sequence generation. At each output step the decoder receives the correct previous token from the training data instead of the token it predicted itself. In practice the decoder input is the target sequence shifted right by one step with a start token at the front. The idea goes back to Williams and Zipser's 1989 work on training recurrent networks.

### 1.2 Why does it exist?

Teacher forcing exists because feeding a model's own mistakes back into itself during training can cause errors to compound making training unstable and slow to converge.

### 1.3 Why should you learn it?

Teacher forcing is a standard widely used training technique for sequence generation models essential for understanding how models like translators are actually trained.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A music teacher correcting a student note by note always starting the next note from the correct pitch rather than letting a single wrong note snowball into an entirely wrong melody helps the student learn each individual note correctly. Teacher forcing applies this same corrective approach during training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a translation model notices that early in training a single wrong word prediction causes the rest of the generated sentence to go completely off track making learning very slow. Teacher forcing directly solves this by preventing early mistakes from compounding.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without teacher forcing training sequence generation models would be much slower and less stable since early mistakes could derail learning for the entire rest of a sequence.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Teacher forcing | Feeding the correct previous token into the decoder during training |
| Free running | Feeding the model's own previous prediction back in which is what happens at inference |
| Error compounding | One wrong token pushing every later step further off track |
| Exposure bias | The mismatch between training on perfect inputs and inference on the model's own possibly wrong inputs |
| Teacher forcing ratio | The probability of using the true token instead of the prediction at each step |
| Scheduled sampling | Lowering the teacher forcing ratio over training so the model slowly gets used to its own outputs |

### 3.2 Fundamental principles

If a model makes a small mistake generating one word and then feeds this wrong word back in as its next input errors compound and the rest of the sequence goes wrong. Teacher forcing prevents this exact problem.

![A model making a small mistake generating one word then feeding this wrong word back in as its next input and errors compounding so the rest of the sequence goes wrong](../images/teacher-forcing/1785768587486-607326131.png)

*This exact compounding problem during training is precisely what teacher forcing was designed to prevent.*

### 3.3 Important components

- The correct target sequence covered in the previous lesson used to supply the correct previous output during training.
- The model's own predictions that are used instead at inference time once training is complete.
- Exposure bias the gap this creates between training and real-world use a known limitation of teacher forcing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build the decoder input by putting a start token in front of the target and dropping its last token.
> - At step t feed the true token from step t - 1 and ask the model to predict the true token at step t.
> - Compute the loss between each prediction and the true token at that step.
> - Repeat for every step so a mistake at one step never changes the input of the next.

### 4.2 Internal processing

Internally during training the model never actually sees its own previous mistake as input since the correct target value is substituted in its place at every single generation step.

### 4.3 Data flow

The true target sequence flows directly into the model at each generation step during training rather than the model's own previous output flowing back in as it would during actual use.

### 4.4 Teacher forcing in transformers and LLMs

Teacher forcing is not only an RNN trick. Because every decoder input is already known during training a transformer decoder can compute all steps at once with a causal mask that hides future tokens. This is how GPT style language models are pretrained. They predict every next token of the training text given the real tokens before it. In Hugging Face seq2seq models such as T5 and BART passing labels makes the model build the decoder inputs by shifting the labels right which is teacher forcing done for you.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Instead of feeding back its own prediction teacher forcing feeds in the correct answer each step keeping training stable and focused.

![Instead of feeding back its own prediction teacher forcing feeding in the correct answer each step and this keeping training stable and focused](../images/teacher-forcing/1785768590370-595071692.png)

*This substitution of correct answers for the model's own predictions is the entire mechanism behind teacher forcing.*

### 5.2 Component interaction

- Teacher forcing is used specifically when training sequence-to-sequence models covered in the previous lesson.
- It is applied within an encoder-decoder architecture covered in the next lesson.
- Exposure bias a known limitation of teacher forcing motivates variations like scheduled sampling in more advanced setups.

### 5.3 Scalability considerations

Teacher forcing does not add compute. For transformers it actually saves a lot because all output steps can be trained in parallel. Free running forces strictly step-by-step decoding during training which is much slower on a GPU.

### 5.4 Where it fits in production

Teacher forcing is used exclusively during training. In production at inference time models use their own generated outputs instead since the correct answer is not yet known.

---

## 6. Examples

### 6.1 Beginner example

Compare what the decoder sees at each step under teacher forcing and under free running for the same sentence.

```python
target = ["I", "want", "a", "cup", "of", "tea"]
model_guesses = ["I", "need", "two", "cups", "tea", "please"]

print("teacher forcing (training):")
previous = "<sos>"
for t, word in enumerate(target):
    print(f"  step {t}: input {previous:<6} -> should predict {word}")
    previous = word

print("free running (inference):")
previous = "<sos>"
for t, guess in enumerate(model_guesses):
    print(f"  step {t}: input {previous:<6} -> model predicts {guess}")
    previous = guess
```

Output: with teacher forcing every input is the true previous word starting from the start token and ending with of. In free running the model says need at step 1 and from then on every input is its own guess so it drifts to two cups tea please. Under teacher forcing that early mistake would cost loss at step 1 only and step 2 would still get want as input.

### 6.2 Intermediate example

Scheduled sampling from Bengio and colleagues at Google in 2015 slowly lowers the teacher forcing ratio during training. Here is the inverse sigmoid schedule from that paper with k = 200.

```python
import math

k = 200
for step in (0, 500, 1000, 1500, 2000):
    ratio = k / (k + math.exp(step / k))
    print(f"step {step:>4}: teacher forcing ratio {ratio:.2f}")
```

Output: the ratio is 1.00 at step 0 and 0.94 at step 500 then 0.57 at step 1000 and 0.10 at step 1500 and 0.01 at step 2000. Early training gets the easy correct inputs and late training mostly uses the model's own predictions.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Machine translation models are trained using teacher forcing then deployed to generate translations using their own predictions step by step at inference time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete experiment in PyTorch. The same small GRU seq2seq model learns to reverse five digits with a teacher forcing ratio of 1.0 then 0.5 then 0.0. Every model is evaluated in free-running mode which is how it would be used for real. It runs on a laptop CPU in a few seconds.

```python
import random
import torch
import torch.nn as nn

SOS, EOS, VOCAB = 10, 11, 12

def make_batch(n, length=5, generator=None):
    source = torch.randint(1, 10, (n, length), generator=generator)
    target = torch.cat([source.flip(1), torch.full((n, 1), EOS)], dim=1)
    return source, target

class Seq2Seq(nn.Module):
    def __init__(self, hidden=64):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, 32)
        self.encoder = nn.GRU(32, hidden, batch_first=True)
        self.decoder = nn.GRU(32, hidden, batch_first=True)
        self.out = nn.Linear(hidden, VOCAB)

    def forward(self, source, target, teacher_forcing_ratio):
        _, state = self.encoder(self.embed(source))
        token = torch.full((source.size(0), 1), SOS)
        all_logits = []
        for t in range(target.size(1)):
            output, state = self.decoder(self.embed(token), state)
            logits = self.out(output)
            all_logits.append(logits)
            if random.random() < teacher_forcing_ratio:
                token = target[:, t:t + 1]
            else:
                token = logits.argmax(-1)
        return torch.cat(all_logits, dim=1)

@torch.no_grad()
def exact_match(model, n=1000):
    source, target = make_batch(n, generator=torch.Generator().manual_seed(123))
    predictions = model(source, target, teacher_forcing_ratio=0.0).argmax(-1)
    return (predictions == target).all(dim=1).float().mean().item()

def train(teacher_forcing_ratio, steps=600, report_at=(100, 600)):
    torch.manual_seed(0)
    random.seed(0)
    model = Seq2Seq()
    optimizer = torch.optim.Adam(model.parameters(), lr=0.005)
    loss_fn = nn.CrossEntropyLoss()
    scores = []
    for step in range(1, steps + 1):
        source, target = make_batch(64)
        logits = model(source, target, teacher_forcing_ratio)
        loss = loss_fn(logits.reshape(-1, VOCAB), target.reshape(-1))
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        if step in report_at:
            scores.append(f"step {step}: {exact_match(model):.1%}")
    return scores

for ratio in (1.0, 0.5, 0.0):
    print(f"teacher forcing ratio {ratio} ->", " | ".join(train(ratio)))
```

Output: with ratio 1.0 exact match is 60.3 percent at step 100 and 90.6 percent at step 600. With 0.5 it is 33.5 percent then 97.6 percent. With 0.0 it is 8.3 percent then 99.5 percent. Teacher forcing learns far faster at the start. With longer training the models that saw their own predictions do better at inference which is exposure bias in action. On long and hard tasks such as translation free running from scratch often fails to learn at all which is why teacher forcing with a schedule is the usual choice.

### 7.2 Code explanation

- In forward each step either feeds the true token target[:, t:t + 1] or the model's own argmax depending on teacher_forcing_ratio.
- The input at step t is the token from step t - 1 and the prediction at step t is compared with target[:, t]. Feeding target[:, t] to predict target[:, t] would let the model simply copy its input.
- exact_match always uses ratio 0.0 so evaluation matches real inference.

### 7.3 Best coding practices

- Use teacher forcing during training but switch to using the model's own predictions during evaluation and actual inference.
- Consider gradually reducing reliance on teacher forcing during later training a technique called scheduled sampling to reduce exposure bias.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow where teacher forcing is a few lines in a custom decoder loop.
- Hugging Face Transformers where T5 and BART and Marian models build teacher-forced decoder inputs from labels automatically.

### 8.2 Frameworks

Most sequence-to-sequence training frameworks implement teacher forcing as a standard part of their training loop.

### 8.3 Tools

Training diagnostic tools can compare model performance using teacher forcing against performance using its own generated predictions to measure exposure bias.

### 8.4 When to use each

Use teacher forcing during training for sequence generation models. Never apply it during actual inference since the correct answer is not yet known there.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents early training mistakes from compounding across a generated sequence.
- Speeds up and stabilizes training for sequence generation models.

### 9.2 Drawbacks

- Creates exposure bias a mismatch between training conditions and actual inference conditions.
- A model trained only with teacher forcing may struggle when its own earlier mistakes appear during real use.

### 9.3 Trade-offs

Teacher forcing buys fast stable early training at the cost of exposure bias. The experiment above shows both sides. A common compromise is to start with full teacher forcing and lower it with scheduled sampling or to rely on strong pretraining and beam search at inference.

### 9.4 Common mistakes

- Accidentally using teacher forcing during evaluation or inference when the model should rely on its own predictions instead.
- Not considering techniques like scheduled sampling to reduce exposure bias in more demanding applications.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses teacher forcing during training as a default well-established technique for sequence generation models.

### 10.2 Optimization techniques

Consider gradually reducing teacher forcing usage during later training stages to help the model adapt to using its own predictions.

### 10.3 Performance recommendations

Always evaluate final model performance using its own generated predictions never using teacher forcing to get an honest measure of real-world quality.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers Samy Bengio and colleagues introduced scheduled sampling in 2015 to reduce exposure bias in teacher-forced sequence models.

### 11.2 OpenAI

GPT models are pretrained by predicting each next token given the real preceding tokens of the training text which is teacher forcing applied to every position in parallel.

### 11.3 Hugging Face

Transformers seq2seq models shift the labels right to build decoder inputs whenever labels are passed so fine-tuning uses teacher forcing by default.

### 11.4 Production architecture

Production training pipelines use teacher forcing for speed and then evaluate checkpoints with real decoding such as greedy or beam search. Only those decoded scores decide which checkpoint ships.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small sequence generation model with and without teacher forcing and compare their training speed and stability.

### 12.2 Step-by-step implementation

1. Build a small sequence generation model for a simple task like predicting the next number in a pattern.
2. Train one version using teacher forcing.
3. Train an identical version feeding the model's own predictions back in during training instead.
4. Compare training speed and stability between the two approaches.

### 12.3 Production-ready approach

A production-ready approach uses teacher forcing during training switches to the model's own predictions during evaluation and inference and considers scheduled sampling for improved robustness.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally leaving teacher forcing enabled during evaluation producing misleadingly good results that do not reflect real inference performance.

### 13.2 Debugging techniques

If a model performs much worse in production than during evaluation check whether evaluation accidentally used teacher forcing instead of the model's own predictions.

### 13.3 Monitoring

Monitor the gap between training performance and actual inference performance to detect exposure bias issues.

### 13.4 Logging

Log whether teacher forcing was used for each training run to keep experiments clearly distinguished from evaluation results.

### 13.5 Security

There are no special security concerns unique to teacher forcing.

### 13.6 Cost optimization

Teacher forcing lets transformer decoders train on all positions of a sequence in one pass so it cuts training cost sharply compared with step-by-step free running.

---

## 14. Summary

### 14.1 Key takeaways

- Teacher forcing feeds the correct previous output into the model during training.
- It prevents early mistakes from compounding across a generated sequence.
- It creates exposure bias a mismatch between training and actual inference conditions.

### 14.2 Important points to remember

- Only use teacher forcing during training never during evaluation or inference.
- Consider scheduled sampling to reduce exposure bias in demanding applications.
- The next lesson covers encoder-decoder architecture that actually uses this training technique.

### 14.3 Quick revision

Teacher forcing feeds the correct previous output into a model during training preventing early mistakes from compounding though it introduces exposure bias at inference time. The next lesson covers encoder-decoder architecture the structure that actually uses this training technique.

