# Chat Models

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/chat-models

The previous lesson covered instruction following where the model handles one request and stops. Real assistants rarely get just one message. This lesson covers chat model fine-tuning. Here the model is trained on whole conversations with system and user and assistant turns so that each reply uses everything said earlier.

![A single-turn instruction model fine-tuned on multi-turn conversation data maintaining context across an entire conversation](../images/chat-models/1785872003741-481451557.png)

*This is exactly what chat model fine-tuning does: it trains a model on multi-turn conversation data so it can maintain context across an entire back-and-forth exchange.*

---

## 1. Introduction

### 1.1 What is it?

Chat model fine-tuning is supervised fine-tuning on multi-turn conversations. Each conversation is a list of messages with a role and content. A chat template turns the list into one token sequence. The model is trained to predict only the assistant turns while it reads every earlier turn as context. The result is a model that keeps track of what the user already said and follows the system prompt for the whole conversation.

### 1.2 Why does it exist?

A model trained only on single instruction and response pairs has never seen a second user message that depends on the first. Ask it "Book a ticket to Nagpur" and then "Make it for Friday" and it may not connect the two. It also has no idea where one speaker ends and the next begins unless the training data marks the roles in a fixed format. Chat fine-tuning teaches both: how to use history and how to respect role boundaries.

### 1.3 Why should you learn it?

Every chat API you use expects a list of messages. Every open chat model ships with a chat template. If you fine-tune a chat model on your own support transcripts you must format the data with that exact template and mask the right tokens. Getting this wrong is the single most common reason a custom chat fine-tune performs worse than the model you started from.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good counter clerk at a railway reservation office remembers that you already said Pune to Nagpur. When you then say "Friday" they do not ask for the route again. They also know the office rules set by their manager in the morning and follow them all day. In a chat model the earlier messages play the first role and the system prompt plays the second. Training on real conversations teaches both habits.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company fine-tunes a model on single question and answer pairs from its FAQ. In production a customer writes "My order is late" then "It's order 8842" then "Can I cancel it?". The model answers the last message as if it were the first. It asks for the order number again and ignores the delay already mentioned. Training on full support conversations with the assistant turns as targets fixes this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Instruction following from the previous lesson handles one request. The chat-templates and conversation-dataset lessons in Module 4 showed how conversations are stored and rendered. The chat-fine-tuning lesson in Module 5 introduced the training method. This lesson applies them together and shows the masking and template details that decide whether multi-turn training works.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Message | One turn with a role (system or user or assistant) and its content |
| System prompt | The first message that sets behaviour and rules for the whole conversation |
| Conversation history | All earlier turns the model reads as context before writing its next reply |
| Chat template | A Jinja template stored with the tokenizer that turns a message list into one string with role markers |
| Generation prompt | The assistant header added at the end so the model knows it should now write the reply |
| Assistant-only loss | Setting labels to -100 for every token except assistant replies |
| End-of-turn token | The token that closes each message so the model learns where its reply ends |

### 3.2 Fundamental principles

A chat model is still a next token predictor. The difference is entirely in the data and in which tokens are graded. Three principles matter. First the template used in training must be the one used at inference. Second only assistant tokens should carry loss because the model never has to write user messages. Third every assistant turn in a conversation is a training target and not just the last one. So one ten-turn conversation gives five supervised replies each with a different amount of history.

![A single-turn model handling one request at a time compared with a chat model tracking context across many conversation turns](../images/chat-models/1785872005659-248057120.png)

*This comparison is exactly why chat model fine-tuning requires different training data than simple single-turn instruction following.*

### 3.3 Important components

- Conversation data: lists of messages in the OpenAI style messages format usually stored as JSONL.
- The chat template: the model's own template applied through tokenizer.apply_chat_template.
- The end-of-turn token: it closes every message and is what the model emits to stop.
- Assistant-only labels: user and system tokens are masked with -100.
- A context length limit: long conversations must be truncated or split without cutting an assistant reply in half.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect multi-turn conversations such as real support transcripts or synthetic dialogues reviewed by people.
> - Clean them: remove personal data and merge consecutive messages from the same role and drop broken turns.
> - Render each conversation with the target model's chat template.
> - Build labels so that only assistant turns (including their end-of-turn token) are graded.
> - Fine-tune and then evaluate on held-out conversations where later answers depend on earlier turns.

### 4.2 Internal processing

The whole conversation goes through the model in one forward pass. Causal attention lets each assistant token attend to every earlier token including the system prompt and all previous turns. That is how history is used. There is no separate memory module. The labels decide what is learned. User text has label -100 so the model is not trained to imitate customers. Assistant text keeps its real token ids. The end-of-turn token after each reply is graded too so the model learns to hand control back to the user.

![Multi-turn conversation examples collected formatted using a consistent chat template model learning to use earlier turns as context](../images/chat-models/1785872007262-25559695.png)

*This flow is exactly how chat model fine-tuning teaches a model to maintain conversational coherence across many turns.*

### 4.3 Data flow

Most templates use three roles. The system message sets rules and persona. User and assistant messages alternate after it. Some templates also have a tool role for function results. Each model family renders roles differently: ChatML style models use "" and "" markers while Llama 3 uses header tokens. That is why you should never hand-write the markers and should always call apply_chat_template on the target model's tokenizer.

![Roles tracked in a chat conversation including system setting overall behavior and user and assistant alternating turns of dialogue](../images/chat-models/1785872008959-568822701.png)

*This is exactly the role structure most chat templates use to organize a multi-turn conversation for training.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The usual starting point is an instruct or chat model rather than a raw base model. Conversation data in messages format is rendered with that model's chat template. TRL SFTTrainer trains a LoRA adapter on it with assistant-only loss. At serving time the same tokenizer and template render incoming message lists. Engines such as vLLM read the template from the tokenizer config so it matches training automatically.

![A base instruction-tuned model fine-tuned on multi-turn chat data with roles tracking conversation history deployed as a conversational assistant](../images/chat-models/1785872010448-656865865.png)

*This end-to-end view is exactly how chat model fine-tuning turns an instruction-following model into a genuinely conversational assistant.*

### 5.2 Component interaction

- The previous lesson on instruction following covers single-turn tuning. Chat tuning generalises it to many turns.
- The chat-templates and conversation-dataset lessons in Module 4 cover template syntax and data formats used here.
- The chat-fine-tuning lesson in Module 5 covers the SFT method. The sequence-packing lesson explains how to batch short conversations efficiently.
- The next lesson covers summarisation where the target is a condensed version of a long input.

### 5.3 Scalability considerations

Sequence length grows with every turn. Attention cost grows roughly with the square of length and memory grows with it too. Set a max length that covers most of your conversations. Truncate very long ones from the start of the history while keeping the system prompt. Or split them into several training samples. Never cut through the middle of an assistant reply.

### 5.4 Where it fits in production

Chat fine-tuning is how general assistants are built and how companies adapt them to their own tone and policies and workflows. A typical product fine-tune uses a few thousand cleaned transcripts on top of an existing chat model. It is often followed by preference optimisation.

---

## 6. Examples

### 6.1 Beginner example

The beginner example renders a conversation with a chat template. GPT-2 has no template of its own so we attach a simple ChatML-like one. Here the role markers are plain text and the tokenizer's EOS token ends each turn. Real chat models register their markers as special tokens.

```python
from transformers import AutoTokenizer

tok = AutoTokenizer.from_pretrained("gpt2")
tok.chat_template = (
    "{% for m in messages %}"
    "<|im_start|>{{ m['role'] }}\n{{ m['content'] }}{{ eos_token }}\n"
    "{% endfor %}"
    "{% if add_generation_prompt %}<|im_start|>assistant\n{% endif %}"
)

conversation = [
    {"role": "system", "content": "You are a railway booking assistant."},
    {"role": "user", "content": "I want to go from Pune to Nagpur."},
    {"role": "assistant", "content": "Sure. Which date?"},
    {"role": "user", "content": "Next Friday."},
]

print(tok.apply_chat_template(conversation, tokenize=False, add_generation_prompt=True))
```

Output:

```text
<|im_start|>system
You are a railway booking assistant.<|endoftext|>
<|im_start|>user
I want to go from Pune to Nagpur.<|endoftext|>
<|im_start|>assistant
Sure. Which date?<|endoftext|>
<|im_start|>user
Next Friday.<|endoftext|>
<|im_start|>assistant
```

### 6.2 Intermediate example

The intermediate example builds assistant-only labels for a multi-turn conversation and checks that the rendered tokens match apply_chat_template exactly.

```python
from transformers import AutoTokenizer

tok = AutoTokenizer.from_pretrained("gpt2")
tok.chat_template = (
    "{% for m in messages %}"
    "<|im_start|>{{ m['role'] }}\n{{ m['content'] }}{{ eos_token }}\n"
    "{% endfor %}"
    "{% if add_generation_prompt %}<|im_start|>assistant\n{% endif %}"
)

def build_example(messages):
    input_ids, labels = [], []
    for m in messages:
        header = tok(f"<|im_start|>{m['role']}\n")["input_ids"]
        body = tok(m["content"] + tok.eos_token + "\n")["input_ids"]
        input_ids += header + body
        if m["role"] == "assistant":
            labels += [-100] * len(header) + body
        else:
            labels += [-100] * (len(header) + len(body))
    assert tok.decode(input_ids) == tok.apply_chat_template(messages, tokenize=False)
    return input_ids, labels

messages = [
    {"role": "user", "content": "My PNR is 4521."},
    {"role": "assistant", "content": "Noted. What do you need?"},
    {"role": "user", "content": "Repeat my PNR."},
    {"role": "assistant", "content": "Your PNR is 4521."},
]
ids, labels = build_example(messages)
print("total tokens:", len(ids))
print("trained tokens:", sum(l != -100 for l in labels))
print("trained text:", repr(tok.decode([t for t, l in zip(ids, labels) if l != -100])))
```

Output:

```text
total tokens: 73
trained tokens: 19
trained text: 'Noted. What do you need?<|endoftext|>\nYour PNR is 4521.<|endoftext|>\n'
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A telecom support team exports 20,000 resolved chat transcripts. They mask phone numbers and account ids and drop chats escalated to humans. They also add a system prompt with the current refund policy. They fine-tune an open chat model with LoRA and assistant-only loss. They evaluate on 500 held-out chats and check that the model does not ask again for information the customer already gave.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example trains GPT-2 on six short two-turn conversations. The second assistant reply needs the city mentioned in the first user turn. After training it is tested on a city and a service that were never in the training data.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tok = AutoTokenizer.from_pretrained("gpt2")
tok.chat_template = (
    "{% for m in messages %}"
    "<|im_start|>{{ m['role'] }}\n{{ m['content'] }}{{ eos_token }}\n"
    "{% endfor %}"
    "{% if add_generation_prompt %}<|im_start|>assistant\n{% endif %}"
)
model = AutoModelForCausalLM.from_pretrained("gpt2")

def build_example(messages):
    input_ids, labels = [], []
    for m in messages:
        header = tok(f"<|im_start|>{m['role']}\n")["input_ids"]
        body = tok(m["content"] + tok.eos_token + "\n")["input_ids"]
        input_ids += header + body
        labels += [-100] * len(header) + (body if m["role"] == "assistant" else [-100] * len(body))
    return torch.tensor([input_ids]), torch.tensor([labels])

def chat(city, item):
    return [
        {"role": "user", "content": f"I live in {city}."},
        {"role": "assistant", "content": "Got it. How can I help?"},
        {"role": "user", "content": f"Find me a {item}."},
        {"role": "assistant", "content": f"Searching for a {item} in {city}."},
    ]

train = [chat("Pune", "plumber"), chat("Indore", "tutor"), chat("Kochi", "dentist"),
         chat("Jaipur", "electrician"), chat("Patna", "carpenter"), chat("Surat", "tailor")]

def reply(messages):
    text = tok.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
    ids = tok(text, return_tensors="pt")
    out = model.generate(**ids, max_new_tokens=15, do_sample=False, pad_token_id=tok.eos_token_id)
    return tok.decode(out[0][ids["input_ids"].shape[1]:], skip_special_tokens=True).strip()

optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(6):
    total = 0.0
    for conv in train:
        input_ids, labels = build_example(conv)
        loss = model(input_ids=input_ids, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch + 1} mean loss {total / len(train):.2f}")

model.eval()
test = chat("Lucknow", "mechanic")[:3]
print("reply:", reply(test))
```

Output:

```text
epoch 1 mean loss 2.96
epoch 2 mean loss 0.53
epoch 3 mean loss 0.08
epoch 4 mean loss 0.05
epoch 5 mean loss 0.00
epoch 6 mean loss 0.00
reply: Searching for a mechanic in Lucknow.
```

### 7.2 Code explanation

- The chat template is attached to the tokenizer so apply_chat_template renders conversations at inference exactly as build_example does in training.
- build_example masks every header and every user turn. Only assistant replies and their EOS token are graded.
- Each conversation contains two assistant targets. The second one can only be correct if the model reads the city from the first user turn.
- The reply for Lucknow and mechanic shows the model copying both facts from history and then stopping at EOS. Six tiny conversations are only a demonstration. Real chat tuning uses thousands of varied dialogues.

### 7.3 Best coding practices

- Load the chat template from the model you are tuning and render with apply_chat_template. Do not hand-write role markers.
- Train on assistant turns only. In current TRL releases SFTTrainer with conversational data supports assistant_only_loss=True when the template marks assistant spans.
- Decode one rendered training example and check where loss is applied before every run.
- Include short and long conversations and some that start with a system prompt and some that do not if production traffic looks like that.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers stores chat templates in tokenizer_config.json and renders them with apply_chat_template.
- TRL SFTTrainer accepts datasets with a messages column and applies the template for you. PEFT adds LoRA adapters.
- Public multi-turn datasets include OpenAssistant OASST1 and UltraChat and LMSYS-Chat-1M.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth all have a chat dataset type where you name the template. They handle role mapping and masking from a config file.

### 8.3 Tools

Use a PII scrubbing step such as Microsoft Presidio before training on real transcripts. Annotation tools such as Argilla help reviewers fix bad assistant turns rather than throwing whole conversations away.

### 8.4 When to use each

Use chat fine-tuning when your product is conversational and users refer back to earlier turns. If every request is self-contained then single-turn instruction data is simpler and cheaper.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The model uses earlier turns and keeps following the system prompt across the conversation.
- Each multi-turn conversation yields several supervised replies so data is used efficiently.
- Templates are standard per model family so trained adapters drop straight into chat serving engines.

### 9.2 Drawbacks

- Long conversations raise memory and compute cost in both training and inference.
- Template or masking mistakes silently degrade quality instead of raising errors.
- Real transcripts contain personal data and agent mistakes that must be cleaned first.

### 9.3 Trade-offs

Longer context per sample gives better multi-turn behaviour but fewer samples per GPU hour. Teams usually cap length near the 95th percentile of their real conversations and accept truncating the rest.

### 9.4 Common mistakes

- Using a different chat template in training and deployment.
- Computing loss on user turns so the model learns to write like customers.
- Training only on the final assistant turn and wasting the earlier ones.
- Starting from a base model with a new template when a chat model of the same family already exists.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to fine-tune from the official chat or instruct checkpoint with its own template. Use the messages format for data and train on assistant turns only. Keep evaluation conversations completely separate from training ones.

### 10.2 Optimization techniques

Pack short conversations into full length sequences to save compute. Use LoRA or QLoRA for adapters. Add a small amount of general chat data to reduce forgetting of general skills.

### 10.3 Performance recommendations

Evaluate multi-turn behaviour directly. Write test conversations where turn three needs a fact from turn one and where the system prompt sets a rule the user later tries to break. Single-turn benchmarks do not catch these failures.

---

## 11. Real Company Usage

### 11.1 Meta

Meta's Llama 2 paper describes supervised fine-tuning and RLHF for Llama 2-Chat. It also introduced Ghost Attention to keep a system instruction respected over many turns.

### 11.2 OpenAI

OpenAI's fine-tuning API takes JSONL where each line is a messages list. An optional weight field on assistant messages controls whether a given reply is trained on. Azure OpenAI uses the same format.

### 11.3 LMSYS Vicuna

LMSYS trained Vicuna in 2023 by fine-tuning LLaMA on about 70,000 user-shared ChatGPT conversations from ShareGPT. The loss was computed only on assistant replies.

### 11.4 Hugging Face Zephyr

Hugging Face's Zephyr-7B was trained with supervised fine-tuning on UltraChat dialogues followed by DPO. The recipe and code are published in the alignment-handbook repository.

### 11.5 OpenAssistant

The LAION-led OpenAssistant project released OASST1 in 2023. It is a crowd-sourced dataset of conversation trees in many languages built for chat fine-tuning.

### 11.6 Amazon

Amazon Bedrock model customisation accepts conversational training data for supported models. Teams can fine-tune chat models on their own transcripts without managing GPUs.

### 11.7 Production architecture

A typical pipeline is: transcript export then PII scrubbing then template rendering with assistant-only labels then LoRA SFT then preference tuning then multi-turn evaluation then serving with the same tokenizer and template.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small multi-turn assistant for one narrow task such as booking a doctor's appointment. Write 30 conversations of three to five turns where later turns depend on earlier ones.

### 12.2 Step-by-step implementation

1. Store each conversation as a messages list in JSONL.
2. Render them with a chat template and build assistant-only labels as in the intermediate example. Print one example to check the masking.
3. Train GPT-2 or a small chat model as in section 7. Or train with TRL SFTTrainer on the messages column.
4. Test on new conversations and count how often the model repeats a question the user already answered.

### 12.3 Production-ready approach

A production version adds PII scrubbing and the model's own chat template and assistant-only loss in TRL and LoRA. It adds a held-out multi-turn evaluation set and logging of template and data versions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a template mismatch. One example is training with a hand-written format and then serving through an engine that applies the model's official template. Another is the model writing the next user turn itself. That usually means the end-of-turn token was not trained or the serving stop tokens are wrong.

### 13.2 Debugging techniques

Render one training example and one inference prompt and diff them as strings. Then print which tokens have labels. These two checks catch almost all chat fine-tuning bugs in minutes.

### 13.3 Monitoring

Monitor how often users repeat information. Monitor conversation length before escalation and how often replies break system prompt rules. These signal lost context.

### 13.4 Logging

Log the template string or its hash and the max length and the masking mode and the dataset version for each run. Template changes between model versions are a frequent hidden cause of regressions.

### 13.5 Security

Support transcripts contain names and phone numbers and addresses. Scrub them before training because models can memorise and repeat rare strings. Keep refusals for out-of-scope requests in the data.

### 13.6 Cost optimization

Cap sequence length and pack short conversations and use LoRA. Dropping very long rare conversations often costs little quality and saves a lot of memory.

---

## 14. Summary

### 14.1 Key takeaways

- Chat fine-tuning trains on whole conversations so each reply uses all earlier turns.
- The chat template must be identical in training and serving.
- Only assistant turns and their end-of-turn tokens should carry loss.

### 14.2 Important points to remember

- Render with apply_chat_template and print one example before training.
- Every assistant turn in a conversation is a training target.
- Evaluate with conversations where later turns depend on earlier ones.
- The next lesson covers summarisation fine-tuning.

### 14.3 Quick revision

Chat fine-tuning renders multi-turn conversations with the model's chat template and trains only on assistant turns. Each reply learns to use the full history and stop at the end-of-turn token. Template mismatches and wrong masking are the main things to check. The next lesson covers summarisation fine-tuning.

