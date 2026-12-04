# Special Tokens

*AI Engineer › Hugging Face Ecosystem › Tokenizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/special-tokens

The previous lesson covered tokenization which splits text into pieces. This lesson covers special tokens: reserved tokens such as [CLS] and [SEP] in BERT or  in GPT-2 or  in chat models. A model learned during training to treat them as structural signals rather than as words.

![Plain tokenized text no markers for start end or structure special tokens adding markers a model was trained to recognize resulting in model understands sentence boundaries and structural cues](../images/special-tokens/1785938553839-141629391.png)

*This is exactly what special tokens do: adding the exact structural markers a model was trained to expect and correctly interpret.*

---

## 1. Introduction

### 1.1 What is it?

Special tokens are entries in a tokenizer's vocabulary that never come from splitting ordinary text. The tokenizer adds them on its own (or a chat template adds them) to mark the start of an input or the boundary between two texts or padding or the end of a reply. Each model family has its own set and they are listed in the tokenizer's special_tokens_map.

### 1.2 Why does it exist?

A model sees only a flat list of IDs. Special tokens are how that list carries structure: where a sequence starts and where a question ends and a passage begins and which positions are padding and where generation should stop. A model was trained with these exact markers in these exact places so it expects them at inference time too.

### 1.3 Why should you learn it?

Tokenization from the previous lesson gives you the word pieces. Special tokens are what the tokenizer wraps around those pieces so the input matches what the model saw during training. They also explain behaviour you will meet in later lessons such as why GPT-2 needs a pad token for batching and why chat models need a chat template.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Punctuation marks like a period ending a sentence or a comma separating items give written language essential structure that pure words alone would lack. Special tokens give a model that same essential structural signal.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer built BERT inputs by calling tokenizer.convert_tokens_to_ids on the word pieces directly. That skipped [CLS] and [SEP]. The classifier head reads the vector at the [CLS] position so it was now reading the first word instead and accuracy fell by several points without any error. Calling the tokenizer normally fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tokenization splits text into pieces. Special tokens add the structure around those pieces. Without them the model cannot tell where an input starts or where two texts meet or when to stop generating.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| [CLS] | BERT's start token. Classification heads read the final vector at this position |
| [SEP] | BERT's separator placed after each text. A pair of texts gets one [SEP] after each |
| [PAD] | Filler used to make sequences in a batch the same length. The attention mask tells the model to ignore it |
| [MASK] | The token BERT learned to predict during masked language model pretraining |
| BOS and EOS | Begin and end of sequence tokens used by generative models. GPT-2 uses  for both |
| Chat template | A rule stored with a chat model's tokenizer that wraps messages in that model's role tokens such as |

### 3.2 Fundamental principles

Plain word tokens carry no information about boundaries. Special tokens are explicit markers with fixed IDs. For BERT [CLS] is always ID 101 and [SEP] is always ID 102 and the model learned what to do with them.

![Plain word tokens alone covered earlier having no sense of sentence boundaries compared with special tokens being explicit markers a model learned to interpret during training](../images/special-tokens/1785938555897-690057903.png)

*This comparison shows exactly what special tokens add: real learned structural meaning that plain tokens alone cannot provide.*

### 3.3 Important components

- [CLS] and [SEP] for BERT style encoders which mark the start and the boundaries between texts.
- token_type_ids which BERT uses alongside [SEP] to label the first text as segment 0 and the second as segment 1.
- [PAD] covered in the next lesson which fills shorter sequences in a batch.
- BOS and EOS tokens for decoder models. EOS also tells generation when to stop.
- Chat role tokens such as  and  added by apply_chat_template.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The tokenizer splits raw text into word or subword tokens.
> - It wraps them in the model's special tokens such as [CLS] and [SEP] (controlled by add_special_tokens which defaults to True).
> - For chat models apply_chat_template first wraps each message in role tokens.
> - The model receives the marked up IDs exactly as it did during training.

### 4.2 Internal processing

The tokenizer splits text into pieces then adds the model's special tokens around them. Chat models get an extra step where the chat template adds role markers. The model then receives input that looks just like its training data.

![Tokenizer encoding raw text into word or subword tokens special tokens like CLS and SEP automatically added around them model receiving this marked-up sequence during inference model correctly interprets sentence boundaries and structural cues](../images/special-tokens/1785938557552-684051542.png)

*This flow is exactly the practical process behind how special tokens get added and used by a model.*

### 4.3 Data flow

Special tokens matter because the model was trained with them in fixed positions. Leaving them out or doubling them changes the input the model sees. Different models also use completely different special tokens so code written for one model can break on another.

![Why special tokens matter for correct model behavior including a model being specifically trained expecting these exact markers omitting them able to silently produce incorrect predictions and different models using different special tokens for the same purpose](../images/special-tokens/1785938559254-87847476.png)

*Recognizing these benefits together is exactly what a developer needs to see why special tokens are never optional even if they seem invisible in everyday tokenizer use.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw text needing structure a model can correctly interpret has the tokenizer automatically insert the model's expected special tokens. The marked-up sequence matches exactly what the model was trained on letting it produce correct reliable predictions using that expected structure.

![Raw text needing structure a model can correctly interpret tokenizer automatically inserting the model's expected special tokens marked-up sequence matches exactly what the model was trained on model produces correct reliable predictions using that expected structure](../images/special-tokens/1785938561018-714967377.png)

*This end-to-end view is exactly how special tokens fit into a real pipeline ensuring a model gets input in exactly the structure it expects.*

### 5.2 Component interaction

- The next lesson covers padding which uses the pad token to make sequences of different lengths fit in one batch.
- This builds directly on tokenization covered in the previous lesson.
- It also connects to AutoTokenizer in the Transformers module which loads each model's special tokens from tokenizer_config.json.

### 5.3 Scalability considerations

Special tokens add only two or three tokens per sequence for encoders. Chat templates add more: a short system and user turn can gain ten or more role tokens which counts against the context window.

### 5.4 Where it fits in production

In production the tokenizer or chat template adds special tokens automatically. Teams still check them when switching models because a wrong template is a common cause of poor chat answers.

---

## 6. Examples

### 6.1 Beginner example

Print BERT's special tokens and their fixed IDs.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
print(tokenizer.special_tokens_map)
print(tokenizer.cls_token, tokenizer.cls_token_id, tokenizer.sep_token, tokenizer.sep_token_id)
```

```text
{'unk_token': '[UNK]', 'sep_token': '[SEP]', 'pad_token': '[PAD]', 'cls_token': '[CLS]', 'mask_token': '[MASK]'}
[CLS] 101 [SEP] 102
```

### 6.2 Intermediate example

Format a chat for a modern instruct model. Qwen2.5 uses ChatML role tokens. add_generation_prompt=True adds the opening of the assistant turn so the model knows it should answer next.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("Qwen/Qwen2.5-0.5B-Instruct")
messages = [
    {"role": "system", "content": "You are a helpful tutor."},
    {"role": "user", "content": "What is a token?"},
]
prompt = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
print(prompt)
```

```text
<|im_start|>system
You are a helpful tutor.<|im_end|>
<|im_start|>user
What is a token?<|im_end|>
<|im_start|>assistant
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An extractive question answering system encodes the question and the passage as a pair: [CLS] question [SEP] passage [SEP]. The token_type_ids mark which tokens belong to the passage so the model only predicts answer spans there. Without the separator and segment IDs the model cannot tell the question from the passage.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below compares the special tokens of BERT and GPT-2. It shows how BERT marks a single sentence and a sentence pair and how to turn special tokens off. It also shows how to add a new special token of your own. The output is from a real run.

```python
from transformers import AutoTokenizer

bert = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
gpt2 = AutoTokenizer.from_pretrained("gpt2")

print("BERT special tokens:", bert.all_special_tokens)
print("GPT-2 special tokens:", gpt2.all_special_tokens)
print("GPT-2 pad token:", gpt2.pad_token)

single = bert("Dosa is crispy.")
print("Single:", bert.convert_ids_to_tokens(single["input_ids"]))

pair = bert("Where is Mysore?", "Mysore is in Karnataka.")
print("Pair  :", bert.convert_ids_to_tokens(pair["input_ids"]))
print("Segment ids:", pair["token_type_ids"])

plain = bert("Dosa is crispy.", add_special_tokens=False)
print("Without specials:", bert.convert_ids_to_tokens(plain["input_ids"]))

print("Mask for special positions:", bert.get_special_tokens_mask(single["input_ids"], already_has_special_tokens=True))

before = len(bert)
bert.add_special_tokens({"additional_special_tokens": ["[PRODUCT]"]})
print("Vocab size before and after adding [PRODUCT]:", before, len(bert))
print(bert.tokenize("Rate [PRODUCT] out of five"))
```

```text
BERT special tokens: ['[UNK]', '[SEP]', '[PAD]', '[CLS]', '[MASK]']
GPT-2 special tokens: ['<|endoftext|>']
GPT-2 pad token: None
Single: ['[CLS]', 'dos', '##a', 'is', 'crisp', '##y', '.', '[SEP]']
Pair  : ['[CLS]', 'where', 'is', 'mysore', '?', '[SEP]', 'mysore', 'is', 'in', 'karnataka', '.', '[SEP]']
Segment ids: [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1]
Without specials: ['dos', '##a', 'is', 'crisp', '##y', '.']
Mask for special positions: [1, 0, 0, 0, 0, 0, 0, 1]
Vocab size before and after adding [PRODUCT]: 30522 30523
['rate', '[PRODUCT]', 'out', 'of', 'five']
```

### 7.2 Code explanation

- BERT has five special tokens while GPT-2 has only  and no pad token at all. That is why GPT-2 batching code sets tokenizer.pad_token = tokenizer.eos_token.
- A single sentence becomes [CLS] text [SEP]. A pair becomes [CLS] first [SEP] second [SEP] and token_type_ids mark the second text with 1.
- add_special_tokens=False returns only the word pieces. Use it when you build a longer input yourself and will add the markers once at the end.
- get_special_tokens_mask marks special positions with 1 which helps when you need to skip them for example when masking words for pretraining.
- add_special_tokens with a new token grows the vocabulary by one and keeps [PRODUCT] as a single unbroken token. Before training you must call model.resize_token_embeddings(len(tokenizer)) so the model gets an embedding row for it.

### 7.3 Best coding practices

- Call the tokenizer normally and let it add special tokens. Do not build ID lists by hand.
- Use apply_chat_template for chat models instead of writing role markers in a string.
- After adding new special tokens always resize the model's embeddings and fine tune.
- When you switch models print all_special_tokens to see what the new model expects.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers adds special tokens through the tokenizer call and apply_chat_template.
- Tokenizers the Rust library stores the post processing rule that wraps sequences in special tokens inside tokenizer.json.

### 8.2 Frameworks

Fine tuning libraries such as TRL apply the model's chat template to every training conversation so fine tuning data has exactly the same special tokens as inference prompts.

### 8.3 Tools

convert_ids_to_tokens and decode with skip_special_tokens=False are the quickest way to see the special tokens your model actually receives.

### 8.4 When to use each

Let the tokenizer add special tokens for single texts and pairs. Use apply_chat_template for chat. Use add_special_tokens=False only when you assemble inputs yourself and add the markers exactly once.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- They give the model the structural cues it was trained with.
- The tokenizer adds them automatically so normal code needs no manual work.
- Chat templates make role formatting consistent between training and inference.

### 9.2 Drawbacks

- Every model family uses different special tokens so code that hard codes [CLS] or  breaks on other models.
- Adding special tokens twice is easy. For example tokenizing a chat template string again with add_special_tokens=True can add a second BOS token on Llama style models.
- New special tokens start with random embeddings and need fine tuning before they mean anything.

### 9.3 Trade-offs

Special tokens cost a few positions of the context window in exchange for the structure the model needs to read its input correctly.

### 9.4 Common mistakes

- Building input IDs by hand and leaving out [CLS] and [SEP].
- Formatting chat prompts with a hand written string instead of the model's chat template.
- Adding a new special token without calling resize_token_embeddings which causes an index error.

---

## 10. Best Practices

### 10.1 Industry standards

Teams rely on the tokenizer and the chat template and they test the exact formatted prompt whenever they change models.

### 10.2 Optimization techniques

Decode one real input with skip_special_tokens=False when you first adopt a model and keep it as a reference in your tests.

### 10.3 Performance recommendations

Decode model outputs with skip_special_tokens=True before showing text to users so markers such as  do not leak into the reply.

---

## 11. Real Company Usage

### 11.1 Google

BERT introduced [CLS] and [SEP] and [MASK]. In bert-base-uncased [CLS] is ID 101 and [SEP] is ID 102 and every BERT based classifier reads its prediction from the [CLS] position.

### 11.2 OpenAI

GPT-2 has a single special token  (ID 50256) which marks document boundaries during training. It has no pad token which is why batching code reuses EOS as padding.

### 11.3 Meta

Llama 3 instruct models use tokens such as  and  and  to mark roles and the end of each turn.

### 11.4 Alibaba Qwen

Qwen chat models use the ChatML format with  and  as shown in the example above.

### 11.5 Mistral AI

Mistral instruct models wrap user messages in [INST] and [/INST] markers inside their chat template.

### 11.6 Hugging Face

Transformers stores each chat model's template as a Jinja template with the tokenizer files. apply_chat_template reads it so the same code formats prompts for Llama and Qwen and Mistral correctly.

### 11.7 Production architecture

A typical chat service passes a list of messages to apply_chat_template and tokenizes the result once. It stops generation at the model's EOS or end of turn token and decodes the reply with skip_special_tokens=True.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Inspect special tokens across three model families and see how each one marks structure.

### 12.2 Step-by-step implementation

1. Load tokenizers for google-bert/bert-base-uncased and gpt2 and Qwen/Qwen2.5-0.5B-Instruct and print all_special_tokens for each.
2. Encode a single sentence and a sentence pair with BERT and find the [SEP] positions and token_type_ids.
3. Format a two message chat with the Qwen tokenizer's apply_chat_template and count how many tokens the role markers add.
4. Add a new special token to BERT and explain why the model needs resize_token_embeddings and fine tuning.

### 12.3 Production-ready approach

A production ready approach uses the tokenizer and chat template for all formatting and keeps a test that compares a formatted prompt with a stored reference. It strips special tokens before showing output to users.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a double BOS token. The chat template already adds BOS and then the formatted string is tokenized again with special tokens on. Pass add_special_tokens=False when tokenizing a string that already came from apply_chat_template.

### 13.2 Debugging techniques

When outputs look off decode the exact input IDs with skip_special_tokens=False and compare them with the format in the model card.

### 13.3 Monitoring

Watch for replies that contain raw markers such as  or that never stop. Both point to the wrong template or a missing EOS token.

### 13.4 Logging

Log a decoded sample of real model inputs including special tokens when debugging so the formatting is visible.

### 13.5 Security

Strip or escape special token strings that users type into a chat box. Otherwise a user can inject fake role markers such as system into the prompt.

### 13.6 Cost optimization

Correct special tokens avoid hours of debugging subtle accuracy drops that produce no error message.

---

## 14. Summary

### 14.1 Key takeaways

- Special tokens are reserved markers such as [CLS] and [SEP] and  that a model learned to treat as structure.
- The tokenizer adds them by default and chat models add role tokens through apply_chat_template.
- Each model family has its own set. GPT-2 has no pad token and new special tokens need resized embeddings.

### 14.2 Important points to remember

- Let the tokenizer and chat template add special tokens and never hand build IDs.
- Inspect a new model's special tokens before using it.
- The next lesson covers padding which uses the pad token to make sequences of different lengths fit in one batch.

### 14.3 Quick revision

Special tokens are structural markers that a model was trained to recognise and the tokenizer adds them for you. Check them whenever you change models. The next lesson covers padding which makes sequences of different lengths fit together in one batch.

