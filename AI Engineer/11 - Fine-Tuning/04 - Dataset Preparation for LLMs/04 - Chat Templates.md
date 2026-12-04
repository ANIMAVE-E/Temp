# Chat Templates

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/chat-templates

The previous lesson covered conversation datasets which store dialogue as a list of messages with roles. This lesson covers chat templates. A chat template turns that list into the exact text and special tokens a particular model was trained to read.

![Raw conversation turns wrapped in a consistent template structure ready for the model to process](../images/chat-templates/1785860612508-374364801.png)

*This is exactly what a chat template does: it wraps raw conversation turns in a consistent structure the model can reliably interpret.*

---

## 1. Introduction

### 1.1 What is it?

A chat template is a small program that converts a list of messages into one string. It wraps each message in role markers such as user and  so the model can tell where each turn starts and ends and who wrote it. In Hugging Face the template is a Jinja template stored with the tokenizer and applied with tokenizer.apply_chat_template.

### 1.2 Why does it exist?

A model only ever sees a flat stream of tokens. It has no built in idea of a user or an assistant. During its own chat training it learned one exact layout of markers. If you feed it a different layout it may ignore the system message or keep talking as the user or never stop generating. The chat template keeps your data in the layout the model already understands.

### 1.3 Why should you learn it?

Using the wrong template or a slightly different one at inference time is one of the most common and easily avoided causes of poor fine-tuning results. The model trains fine and the loss looks normal but the deployed model behaves oddly because the prompt it sees in production does not match the text it was trained on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A script for a play clearly labels which character speaks each line avoiding any confusion about who said what. A chat template gives conversation data this same clear unambiguous labeling.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model trained on conversations without a clear role structure gets confused about who said what. It may answer its own question or continue the user's sentence. A chat template fixes this by marking every turn's role with the same special tokens every time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The conversation dataset from the previous lesson stores the turns as data. The chat template is the step that turns that data into the exact model ready text. Every fine-tuning run and every inference call for that model must use the same template.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Role | Who is speaking in a turn such as system or user or assistant. Some models use other names such as model in Gemma |
| Role marker | Special tokens that open and close a turn and name its role such as  and  in ChatML |
| Special token | A token added to the vocabulary that is never split into pieces. Role markers should be special tokens |
| Generation prompt | The opening marker of an empty assistant turn added at inference so the model knows it should reply now |
| End of turn token | The token the model emits when its reply is done. Generation stops when it appears |
| Template consistency | Using the exact same template for every example in training and for every request at inference |

### 3.2 Fundamental principles

Without a template a model has to guess who is speaking from loose text such as "User:" which can also appear inside a message. With a template each role is marked by special tokens that never appear in normal text. Three principles follow. Use the template the model was trained with. Use it in exactly the same way for training and inference. Make sure the role markers are single special tokens so the model sees one clear signal for each boundary.

![No template leaving a model confused about who said what compared with a consistent template clearly marking roles](../images/chat-templates/1785860614538-631984639.png)

*This comparison is exactly why chat templates matter: they remove ambiguity about who is actually speaking in each part of a conversation.*

### 3.3 Important components

- Roles covered in this lesson as who is speaking in a given turn.
- Role markers covered here as the specific tags identifying each role.
- Template consistency covered here as why every conversation must follow the exact same structure.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the conversation turns from a dataset.
> - Wrap each turn with a role marker identifying who said it.
> - Clearly separate system user and assistant roles throughout.
> - Produce a single structured text ready for the model to process.

### 4.2 Internal processing

When you call apply_chat_template the tokenizer renders its Jinja template with your messages list. The result is one string with every message wrapped in markers. With tokenize=True it is also turned into token IDs in the same call. When add_generation_prompt=True the template appends the opening marker of an assistant turn. At training time you leave it off because the assistant reply is already part of the text. At inference time you turn it on so the model starts writing the reply.

![Conversation turns wrapped with role markers roles clearly separated producing structured text for the model](../images/chat-templates/1785860616319-768451718.png)

*This flow is exactly the standard chat template pattern turning raw turns into text the model can reliably interpret.*

### 4.3 Data flow

Most templates use three roles. System sets behaviour and rules. User asks or requests. Assistant responds. Agent models add a tool role for tool results. The same three roles look different in each model family as the examples in section 6 show. Some older templates had no system role and folded the system text into the first user message.

![Common roles including system setting behavior user asking or requesting and assistant responding](../images/chat-templates/1785860617977-567859883.png)

*These are exactly the standard roles most chat templates rely on to structure a conversation clearly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A conversation has a chat template applied producing structured role marked text fed into tokenization and training.

![A conversation with a chat template applied producing structured role marked text fed into tokenization and training](../images/chat-templates/1785860619628-212658094.png)

*This end-to-end view is exactly how chat templates fit within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the prompt completion format which is a simpler structure for single exchanges without roles.
- It turns the conversation dataset from the previous lesson into model ready text.
- The tokenization pipeline lesson later in this module takes this templated text and turns it into token IDs and loss masks.
- The special tokens lesson in the Hugging Face Ecosystem course goes deeper into how tokens like  are added to a vocabulary.

### 5.3 Scalability considerations

At scale the template must be applied by code and never by hand. Store the template with the tokenizer you save after training so inference servers such as vLLM pick it up automatically. If you add new special tokens remember to resize the model's embedding matrix with model.resize_token_embeddings(len(tokenizer)) or training will fail on unknown IDs.

### 5.4 Where it fits in production

In production the fine-tuning pipeline saves the tokenizer with its chat template next to the model weights. The serving stack reads that same template so every request is formatted exactly like the training data.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is the ChatML layout used by Qwen models and many fine-tunes. Each turn starts with  and the role and ends with .

```text
<|im_start|>system
You are a helpful assistant.<|im_end|>
<|im_start|>user
What is the capital of India?<|im_end|>
<|im_start|>assistant
New Delhi.<|im_end|>
```

### 6.2 Intermediate example

An intermediate example is the same conversation in two other families. Llama 3 uses header tokens and . Gemma uses  and  and calls the assistant role model. This is why you must never reuse one model's template for another.

```text
Llama 3
<|begin_of_text|><|start_header_id|>user<|end_header_id|>

What is the capital of India?<|eot_id|><|start_header_id|>assistant<|end_header_id|>

New Delhi.<|eot_id|>

Gemma
<bos><start_of_turn>user
What is the capital of India?<end_of_turn>
<start_of_turn>model
New Delhi.<end_of_turn>
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes an instruct model with LoRA. The training script calls apply_chat_template from the base model's own tokenizer for every conversation. After training it saves the tokenizer with the adapter. The vLLM server loads that tokenizer so production prompts are rendered by the same template. A test in CI renders one sample conversation and compares it with a stored expected string so any template change is caught before deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below gives the small GPT-2 tokenizer a ChatML template and renders a conversation with a generation prompt. It then counts tokens before and after registering the role markers as special tokens. GPT-2 is a base model with no chat template so this is exactly the situation you face when you chat fine-tune a base model.

```python
from transformers import AutoTokenizer

CHATML_TEMPLATE = (
    "{% for message in messages %}"
    "{{ '<|im_start|>' + message['role'] + '\n' + message['content'] + '<|im_end|>' + '\n' }}"
    "{% endfor %}"
    "{% if add_generation_prompt %}{{ '<|im_start|>assistant\n' }}{% endif %}"
)

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.chat_template = CHATML_TEMPLATE

messages = [
    {"role": "system", "content": "You are a helpful assistant for an online store."},
    {"role": "user", "content": "What is your refund window?"},
]

prompt = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
print(prompt)

ids = tokenizer.apply_chat_template(messages, add_generation_prompt=True)["input_ids"]
print("tokens before adding special tokens:", len(ids))
print(tokenizer.convert_ids_to_tokens(ids[:6]))

tokenizer.add_special_tokens({"additional_special_tokens": ["<|im_start|>", "<|im_end|>"]})
ids = tokenizer.apply_chat_template(messages, add_generation_prompt=True)["input_ids"]
print("tokens after adding special tokens:", len(ids))
print(tokenizer.convert_ids_to_tokens(ids[:3]))
print("vocabulary size is now", len(tokenizer))
```

```text
<|im_start|>system
You are a helpful assistant for an online store.<|im_end|>
<|im_start|>user
What is your refund window?<|im_end|>
<|im_start|>assistant

tokens before adding special tokens: 59
['<', '|', 'im', '_', 'start', '|']
tokens after adding special tokens: 30
['<|im_start|>', 'system', 'Ċ']
vocabulary size is now 50259
```

### 7.2 Code explanation

- CHATML_TEMPLATE is a Jinja template. It loops over messages and wraps each one in  role and . The final if block adds the generation prompt.
- apply_chat_template with tokenize=False returns the rendered text. With the default tokenize=True it returns a dict with input_ids.
- Before the markers are special tokens GPT-2 splits  into six pieces. The model would have to learn the boundary from a noisy pattern.
- add_special_tokens registers the two markers so each becomes one token and the count drops from 59 to 30. With a real model you must then call model.resize_token_embeddings(len(tokenizer)).

### 7.3 Best coding practices

- Use the tokenizer's own chat template through apply_chat_template instead of building strings with f-strings.
- Use add_generation_prompt=True at inference and leave it False when the assistant reply is already in the training text.
- Do not tokenize templated text again with add_special_tokens=True. Templates such as Llama 3 already include the begin of text token and you would get it twice.
- Save the tokenizer with the model so the template travels with it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face transformers stores chat templates in the tokenizer and applies them with apply_chat_template.
- Hugging Face TRL SFTTrainer applies the chat template automatically to a messages dataset.
- Unsloth and Axolotl ship ready made templates such as ChatML and Llama 3 and let you pick one in config.

### 8.2 Frameworks

Each model card on the Hugging Face Hub documents the prompt format and the tokenizer_config.json file holds the actual template. Serving engines such as vLLM and Ollama and llama.cpp read the template from the model files so the same layout is used at inference.

### 8.3 Tools

The simplest validation tool is to print a rendered example and read it. A unit test that compares the rendered text of a fixed conversation with an expected string catches silent template changes between library versions.

### 8.4 When to use each

Use the instruct model's own template when you fine-tune an instruct model. When you fine-tune a base model that has no template pick a standard one such as ChatML and add its markers as special tokens. Use the same template everywhere that model is served.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Consistent chat templates remove ambiguity about who said what in a conversation.
- Matching the target model's exact template keeps training and inference aligned.

### 9.2 Drawbacks

- Different model families expect different and incompatible chat templates.
- A mismatched template between training and inference can silently degrade the model without any error.
- Adding new special tokens to a base model adds new untrained embeddings which need enough training data to learn.

### 9.3 Trade-offs

Chat templates trade some added formatting complexity for a model that reliably understands conversation structure.

### 9.4 Common mistakes

- Using a generic template instead of the one the target model expects.
- Writing templates by hand with string formatting so small differences in spaces and newlines creep in.
- Forgetting add_generation_prompt=True at inference so the model continues the user turn.
- Adding special tokens without resizing the model embeddings.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to use the template that ships with the model's tokenizer and to keep it with the model when it is saved and served.

### 10.2 Optimization techniques

Apply templates in code and add a test that renders a known conversation and compares it with an expected string. This guarantees consistency across the whole dataset and across library upgrades.

### 10.3 Performance recommendations

Before starting a long run decode a few tokenized training examples back to text and read them. Check the role markers and the end of turn token and the absence of a doubled begin of text token.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma models use  and  markers and name the assistant role model. The format is documented on the Gemma model cards and in the tokenizer template.

### 11.2 OpenAI

OpenAI introduced ChatML (Chat Markup Language) in 2023 with  and  markers. Its API now takes structured messages instead of raw markup but the ChatML layout was adopted by many open models.

### 11.3 Meta

Meta documents the Llama 3 prompt format with  and header tokens and  in its model cards and ships the template in the tokenizer.

### 11.4 Hugging Face

Hugging Face added chat templates to transformers in 2023 so each tokenizer can carry its own Jinja template. This replaced the error prone practice of every project writing its own prompt formatting code.

### 11.5 Alibaba

Alibaba's Qwen models use the ChatML layout and their tokenizer template also handles tool calls and a default system message.

### 11.6 Microsoft

Microsoft's Phi-3 models use their own markers such as  and  and . The format is documented on the Phi-3 model cards.

### 11.7 Production architecture

A typical production system takes the template from the model's tokenizer and applies it in the training pipeline. It saves the tokenizer with the fine-tuned weights and has the serving engine read the same template.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that renders the same conversation with three different chat templates such as ChatML and a Llama 3 style and a Gemma style and compares the token counts.

### 12.2 Step-by-step implementation

1. Write one three turn conversation with a system message in the messages format.
2. Write a Jinja template for each of the three layouts and set it on a tokenizer.
3. Render each with and without add_generation_prompt and print the results.
4. Add the role markers as special tokens and compare token counts before and after.
5. Write a test that compares one rendered conversation with an expected string.

### 12.3 Production-ready approach

A production ready approach uses the model's own template through apply_chat_template. It tests the rendered text in CI and saves the tokenizer with the model so training and inference can never drift apart.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between the template used in training and the one used at inference. Others are a doubled begin of text token and a missing generation prompt and role markers that were never registered as special tokens.

### 13.2 Debugging techniques

When a fine-tuned model behaves oddly decode one training example and one production prompt back to text and compare them character by character. Most template bugs become obvious this way.

### 13.3 Monitoring

Track chat template version alongside model version ensuring the two never silently drift apart.

### 13.4 Logging

Log the exact chat template applied to training data for every fine-tuning run.

### 13.5 Security

User input can contain text that looks like role markers such as system. Make sure user text is not parsed into special tokens so a user cannot fake a system turn. Hugging Face tokenizers have a split_special_tokens option for encoding untrusted text.

### 13.6 Cost optimization

Getting the chat template right the first time avoids the wasted cost of retraining due to a template mismatch.

---

## 14. Summary

### 14.1 Key takeaways

- Chat templates format conversations consistently clearly marking who said what.
- Matching the target model's exact expected template is essential.
- Training and inference must use the same chat template to stay aligned.

### 14.2 Important points to remember

- Always use the specific chat template documented for the target model.
- Apply the template with perfect consistency across the entire dataset.
- The next lesson covers the prompt completion format a simpler structure for single exchanges.

### 14.3 Quick revision

Chat templates format conversations consistently with clear role markers matched exactly between training and inference. The next lesson covers the prompt completion format a simpler structure for single exchanges.

