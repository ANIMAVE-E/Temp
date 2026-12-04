# Beam Search

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/beam-search

The previous lesson covered top-p sampling picking one token at a time flexibly. This lesson covers beam search a different approach that explores several possible sequences at once rather than committing to a single path early.

![Several candidate sequences tracked with the most promising ones expanded further and the best overall sequence selected at the end](../images/beam-search/1785844132100-219118298.png)

*This is exactly what beam search does: it tracks several promising sequences at once instead of committing to just one path early.*

---

## 1. Introduction

### 1.1 What is it?

Beam search is a decoding method that keeps the B best partial sequences at every step instead of only one. B is called the beam width. At each step every kept sequence is extended with possible next tokens and all the new candidates are ranked by their total log probability. Only the top B survive. When generation stops the highest scoring finished sequence is returned.

### 1.2 Why does it exist?

Greedy decoding picks the single most probable token at each step. That choice can look good locally but lead to a worse sentence overall because a slightly less likely early word may open up a much more likely continuation. Checking every possible sequence is impossible since the number of sequences grows as vocabulary size to the power of length. Beam search is the practical middle path that explores a few alternatives without exploding in cost.

### 1.3 Why should you learn it?

Beam search is the standard decoder for translation summarisation and speech recognition where there is one best answer. It is also a useful contrast with the sampling methods from the last few lessons and it explains settings such as num_beams length_penalty and no_repeat_ngram_size that you will meet in model configs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Planning a road trip by considering a few different promising routes at once rather than committing fully to the very first turn that looks good often leads to a better overall journey. Beam search applies this same idea exploring several promising sequences before settling on the best one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a translation system finds that picking the single best word at each step sometimes leads to an awkward overall sentence. Beam search solves this by considering several candidate sentences together and picking the best one at the end.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without beam search a model committed only to the locally best choice at each step could miss a better overall sequence that required a slightly less obvious early choice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Beam search | Keeping the B best partial sequences at each step and returning the best finished one |
| Beam width (B) | The number of partial sequences kept at each step. B = 1 is greedy decoding |
| Sequence score | The sum of log probabilities of all generated tokens in a sequence |
| Log probability | The natural log of a probability. Adding log probabilities is the same as multiplying probabilities but avoids tiny numbers |
| Length penalty | A normalisation that divides the score by length to the power of a factor so short outputs are not unfairly favoured |

### 3.2 Fundamental principles

Probabilities of a whole sequence multiply so long sequences get very small numbers. Beam search therefore adds log probabilities. Because every extra token adds a negative number longer sequences always score lower which makes beam search prefer short outputs. Length normalisation fixes this by dividing the total by the number of generated tokens raised to a length penalty.

![Starting text keeping the top few candidate sequences at each step continuing to extend only these and picking the best complete sequence at the end](../images/beam-search/1785775804337-725379289.png)

*This process of tracking multiple candidates simultaneously is exactly what sets beam search apart from the single-path sampling methods covered earlier.*

### 3.3 Important components

- The beam width controlling how many candidate sequences are tracked at once.
- A scoring method for ranking candidate sequences at each step.
- A final selection step choosing the best complete sequence among the beams.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with an initial set of candidate sequences often just the input prompt.
> - Extend each candidate sequence with several possible next tokens.
> - Keep only the top-scoring candidate sequences based on the chosen beam width.
> - Repeat this process until reaching a stopping point then select the best complete sequence.

### 4.2 Internal processing

Internally the B sequences are processed as a batch. For each one the model gives log probabilities for every vocabulary token. These are added to the running scores which gives B times vocabulary size candidates and the top B are kept. Finished sequences that produce the end token are moved to a list of hypotheses. Beam search is still a heuristic. It is not guaranteed to find the single most probable sequence.

### 4.3 Data flow

The prompt is copied into B beams. Each step runs one forward pass for all B beams together. The candidate scores are ranked and the KV cache of each surviving beam is reordered to follow its parent. This repeats until every beam has finished or the token limit is reached.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Sampling follows one path chosen step by step. Beam search follows several paths compared at the end. These are two different ways to generate text.

![Sampling following one path chosen step by step and beam search following several paths compared at the end as two ways to generate text](../images/beam-search/1785775805819-51076391.png)

*Choosing between these two approaches sampling or beam search is one of the most important generation decisions for any language model application.*

### 5.2 Component interaction

- Beam search uses the same next token prediction as greedy decoding and sampling but keeps several paths alive.
- Temperature top-k and top-p from earlier lessons only matter when sampling is on. Plain beam search ignores them.
- Repetition controls such as no_repeat_ngram_size are often added because beam search tends to repeat phrases.

### 5.3 Scalability considerations

Each step processes B sequences so compute and KV cache memory grow roughly in proportion to the beam width. A beam of 5 needs about five times the memory of greedy decoding for the cache. Larger beams also do not keep improving quality. Translation research has found that very wide beams can produce worse and shorter translations.

### 5.4 Where it fits in production

Beam search is common in machine translation summarisation and speech recognition systems. Chat assistants usually use sampling instead because beam search tends to produce dull and repetitive open ended text and major hosted chat APIs do not offer a beam search option.

---

## 6. Examples

### 6.1 Beginner example

This toy example uses a tiny hand made table of next token probabilities. Greedy decoding picks nice because 0.5 beats 0.4. Beam search with width 2 keeps dog as well and finds that The dog has is the more probable sentence overall.

```python
import math

next_probs = {
    ("The",): {"nice": 0.5, "dog": 0.4, "car": 0.1},
    ("The", "nice"): {"woman": 0.4, "house": 0.3, "guy": 0.3},
    ("The", "dog"): {"has": 0.9, "runs": 0.05, "and": 0.05},
    ("The", "car"): {"is": 0.6, "drives": 0.3, "turns": 0.1},
}

def greedy(start, steps):
    seq, logp = start, 0.0
    for _ in range(steps):
        token, p = max(next_probs[seq].items(), key=lambda kv: kv[1])
        seq, logp = seq + (token,), logp + math.log(p)
    return seq, logp

def beam_search(start, steps, beam_width):
    beams = [(start, 0.0)]
    for _ in range(steps):
        candidates = []
        for seq, logp in beams:
            for token, p in next_probs[seq].items():
                candidates.append((seq + (token,), logp + math.log(p)))
        beams = sorted(candidates, key=lambda c: c[1], reverse=True)[:beam_width]
        print("  kept:", [(" ".join(s), round(math.exp(l), 3)) for s, l in beams])
    return beams[0]

seq, logp = greedy(("The",), 2)
print("greedy:", " ".join(seq), round(math.exp(logp), 3))
print("beam search with width 2:")
seq, logp = beam_search(("The",), 2, beam_width=2)
print("beam:", " ".join(seq), round(math.exp(logp), 3))
```

```text
greedy: The nice woman 0.2
beam search with width 2:
  kept: [('The nice', 0.5), ('The dog', 0.4)]
  kept: [('The dog has', 0.36), ('The nice woman', 0.2)]
beam: The dog has 0.36
```

The sequence probability of The dog has is 0.4 times 0.9 which is 0.36. Greedy decoding only reaches 0.5 times 0.4 which is 0.2. The code adds log probabilities and converts back with exp only for printing.

### 6.2 Intermediate example

Now compare greedy decoding with real beam search on GPT-2 and ask for the top three beams with their scores. The code is in section 7.1 and one run printed this.

```text
greedy: The most important skill for a software engineer is to understand the code and how it works. This is the key to understanding the code.

The code is written in
beam score -1.297: The most important skill for a software engineer is to know how to use the tools that are available to you.

In this article, I will show you how you
beam score -1.352: The most important skill for a software engineer is to know how to use the tools that are available to you.

In this article, we will look at the most
beam score -1.355: The most important skill for a software engineer is to know how to use the tools that are available to you.

In this article, we'll look at the most
```

Greedy decoding repeats the code three times. Beam search finds a more fluent sentence but its three beams are almost identical which shows the low diversity problem of beam search. Each score is the average log probability per generated token because length_penalty defaults to 1.0.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The facebook/bart-large-cnn news summariser on the Hugging Face Hub ships a configuration with num_beams 4 and length_penalty 2.0 and no_repeat_ngram_size 3. When you call generate on it without extra arguments you already get beam search tuned for longer non repetitive summaries.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that compares greedy decoding with beam search on GPT-2 and prints the score of each returned beam. Its output is shown in section 6.2.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("The most important skill for a software engineer is", return_tensors="pt")

greedy_ids = model.generate(**inputs, max_new_tokens=25, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print("greedy:", tokenizer.decode(greedy_ids[0], skip_special_tokens=True))

beam_out = model.generate(
    **inputs,
    max_new_tokens=25,
    num_beams=5,
    num_return_sequences=3,
    no_repeat_ngram_size=2,
    early_stopping=True,
    do_sample=False,
    output_scores=True,
    return_dict_in_generate=True,
    pad_token_id=tokenizer.eos_token_id,
)
for seq, score in zip(beam_out.sequences, beam_out.sequences_scores):
    print(f"beam score {score.item():.3f}:", tokenizer.decode(seq, skip_special_tokens=True))
```

### 7.2 Code explanation

- num_beams=5 keeps five partial sequences at every step and do_sample=False makes it pure beam search.
- num_return_sequences=3 returns the three best finished beams. It must not be larger than num_beams.
- no_repeat_ngram_size=2 blocks any two token phrase from appearing twice which reduces the repetition beam search is known for.
- early_stopping=True stops as soon as num_beams finished candidates exist.
- return_dict_in_generate=True with output_scores=True gives sequences_scores which is the length normalised log probability of each beam.
- Passing **inputs sends the attention mask and pad_token_id avoids a warning because GPT-2 has no pad token.

### 7.3 Best coding practices

- Start with a beam width of 4 or 5. Going above 10 rarely helps and costs more memory and time.
- Add no_repeat_ngram_size or a repetition penalty when outputs repeat phrases.
- Tune length_penalty when summaries come out too short or too long.
- Use sampling and not beam search for chat and creative writing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers supports beam search in generate through num_beams length_penalty and early_stopping.
- Translation toolkits such as Marian NMT fairseq and Amazon's Sockeye use beam search as their standard decoder.
- OpenAI's open source Whisper package can decode with beam search through its beam_size option.

### 8.2 Frameworks

Sequence to sequence frameworks for translation summarisation and speech recognition support beam search as a first class option. Some LLM serving engines also offer it but it is used far less there than sampling.

### 8.3 Tools

To compare decoders measure them on your task with an automatic metric such as BLEU or chrF for translation or ROUGE for summarisation plus a small human review. Also record latency and memory for each beam width.

### 8.4 When to use each

Use beam search for tasks like translation and summarization where a single strong coherent answer matters most. Use sampling for tasks needing creative variety.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often finds a more coherent overall sequence than always choosing the locally best token.
- Well suited for tasks needing a single high-quality output rather than varied options.

### 9.2 Drawbacks

- Compute and memory grow roughly in proportion to the beam width.
- Beams are often near copies of each other so the returned options lack diversity.
- Open ended text from beam search tends to be generic and repetitive.
- It is a heuristic and can still miss the most probable sequence while very wide beams can even lower quality.

### 9.3 Trade-offs

Beam search gives a high probability and consistent answer at the cost of more compute and less variety. Sampling gives varied and more human sounding text at the cost of occasional odd choices. Greedy decoding is the cheapest of all and is simply beam search with width 1.

### 9.4 Common mistakes

- Using beam search for creative tasks where varied less predictable output is actually desired.
- Choosing an unnecessarily large beam width adding compute cost without meaningful quality improvement.

---

## 10. Best Practices

### 10.1 Industry standards

Translation and summarisation systems commonly use beam widths between 4 and 6 with some form of length normalisation. Conversational assistants use sampling with temperature and top-p instead.

### 10.2 Optimization techniques

Tune beam width carefully since increasing it beyond a certain point tends to offer diminishing quality improvements for significantly more compute.

### 10.3 Performance recommendations

Compare beam search against sampling-based methods on the actual target task before committing to one generation strategy.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2016 Neural Machine Translation system paper by Wu and colleagues describes beam search with length normalisation and a coverage penalty to produce its translations.

### 11.2 OpenAI

OpenAI's open source Whisper speech recognition package supports beam search through a beam_size setting. OpenAI's chat APIs do not offer beam search and rely on sampling controls instead.

### 11.3 Meta

Meta's open source fairseq toolkit which was used for much of its translation research generates translations with beam search controlled by its beam option.

### 11.4 Hugging Face

Many summarisation and translation checkpoints on the Hugging Face Hub such as facebook/bart-large-cnn store num_beams in their generation config so that generate uses beam search by default.

### 11.5 Amazon

Amazon's open source Sockeye toolkit for neural machine translation decodes with beam search and exposes the beam size as a setting.

### 11.6 Microsoft

Marian NMT a fast translation framework developed largely by Microsoft Translator researchers together with the University of Edinburgh uses beam search as its decoder.

### 11.7 Production architecture

A typical production translation service batches incoming sentences runs beam search with a small fixed beam width on GPUs and applies length normalisation before returning the top hypothesis.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that compares beam search output against sampling output for a summarization task.

### 12.2 Step-by-step implementation

1. Choose a piece of text to summarize.
2. Generate a summary using beam search with a moderate beam width.
3. Generate a summary using sampling instead.
4. Compare coherence and quality between the two summaries.

### 12.3 Production-ready approach

A production-ready approach chooses beam search or sampling deliberately based on testing for the specific target task rather than defaulting to one blindly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are setting num_return_sequences larger than num_beams which raises an error and passing temperature or top_p with beam search and expecting them to change anything while do_sample is False. Another is outputs that are cut too short because length normalisation was turned off.

### 13.2 Debugging techniques

If beam outputs repeat phrases add no_repeat_ngram_size. If they are too short raise length_penalty above 1. If all returned beams look the same that is expected behaviour so switch to sampling when you need varied options.

### 13.3 Monitoring

Monitor generation latency closely when using beam search since it scales with beam width and can meaningfully affect response time.

### 13.4 Logging

Log the beam width and generation strategy used for each request aiding future debugging and tuning.

### 13.5 Security

Validate generated content from beam search just as carefully as sampled content since quality issues can still occur.

### 13.6 Cost optimization

Choose the smallest beam width that still meets quality needs since larger beam widths directly increase compute cost per request.

---

## 14. Summary

### 14.1 Key takeaways

- Beam search tracks several candidate sequences at once rather than committing to a single path.
- It often produces more coherent output for tasks like translation and summarization.
- It requires more compute than single-path generation methods.

### 14.2 Important points to remember

- Beam width 1 is greedy decoding.
- Scores are sums of log probabilities usually divided by a length term.
- Temperature top-k and top-p do nothing in pure beam search.
- This wraps up the large language models module and the next module covers fine-tuning LLMs starting with full fine-tuning.

### 14.3 Quick revision

Beam search tracks several candidate sequences at once during generation often producing more coherent results than committing to a single path token by token. This wraps up the large language models module. The next module covers fine-tuning LLMs exploring how to adapt these models further for specific needs.

