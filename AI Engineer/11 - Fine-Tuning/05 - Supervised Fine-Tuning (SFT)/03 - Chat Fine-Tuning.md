# Chat Fine-Tuning

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/chat-fine-tuning

The previous lesson explained what SFT is: training a pretrained model on prompt and response pairs with the loss on the response only. This lesson covers chat fine-tuning which applies the same idea to multi turn conversations so the model learns to act as the assistant in a dialogue.

![Multi-turn conversations with a model fine-tuned to hold coherent dialogue becoming a chat ready model](../images/chat-fine-tuning/1785861377359-269666012.png)

*This is exactly what chat fine-tuning does: it trains a model specifically to hold genuinely coherent multi-turn conversations.*

---

## 1. Introduction

### 1.1 What is it?

Chat fine-tuning is supervised fine-tuning on whole conversations. Each training example is a list of messages with roles such as system and user and assistant. The conversation is rendered with the model's chat template into one token sequence and the model is trained to produce only the assistant messages.

This is how base models become chat models such as Llama 3 Instruct or Qwen Instruct. It is also how you adapt an existing chat model to your own assistant with its own tone and rules and typical conversations.

### 1.2 Why does it exist?

A model trained on single prompt and response pairs never learns that a reply can depend on something said three turns earlier. It also does not know where its own turn starts and ends. Chat fine-tuning teaches both. The template gives every turn clear boundaries using special tokens. Training on full conversations teaches the model to use earlier turns such as a UTR number the user gave before or a rule in the system message.

### 1.3 Why should you learn it?

Most AI products in India today are chat products such as support bots and banking assistants and internal help desks. Building or adapting one well means getting the message format and the chat template and the loss masking right. Small mistakes in any of these give a model that talks for the user or never stops or ignores its system prompt.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A trainee at a telecom call centre learns from full call recordings not from single questions. They hear how a good agent asks for the mobile number first. The agent remembers it for the rest of the call and closes politely. Chat fine-tuning gives the model the same full conversation examples so it learns the flow of a dialogue and not just isolated answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company's bot answers single questions well but forgets the policy number the customer gave two messages ago and sometimes continues writing the customer's next message itself. Chat fine-tuning on real multi turn support chats with a proper template and assistant only loss fixes both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson trained on one prompt and one response. Real assistants see a system message and many alternating user and assistant turns. Chat fine-tuning extends SFT to that shape using the conversation datasets and chat templates from the previous module.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Messages format | A list of turns each with a role and content. The common JSONL format for chat data |
| Roles | system sets rules and persona. user is the human. assistant is the model. Some formats add tool |
| Chat template | A Jinja template stored with the tokenizer that turns messages into one string with special tokens |
| Special tokens | Markers such as  and  that show where each turn begins and ends |
| Assistant only loss | Training only on assistant tokens. System and user tokens get label -100 |
| Generation prompt | The opening of an assistant turn added at inference so the model knows it should reply |
| Persona | The consistent tone and behaviour the assistant keeps across turns |

### 3.2 Fundamental principles

Three principles make chat fine-tuning work. First the same chat template must be used in training and in serving. Second the loss must cover every assistant turn including its end of turn token and nothing else so the model learns to answer and to stop. Third the data must contain real context dependence. If every turn could be answered without the history the model will not learn to use history.

![A base model that may not naturally hold a conversation well compared with a chat fine-tuned model reliably holding multi-turn dialogue](../images/chat-fine-tuning/1785861379552-647387899.png)

*This comparison is exactly why chat fine-tuning is treated as its own distinct step: conversational skill does not automatically come for free.*

### 3.3 Important components

- The conversation dataset in the messages format with system and user and assistant turns.
- The chat template that renders the messages with special tokens. It must match the one used at inference.
- The assistant mask that marks which tokens are trained. In Transformers this comes from apply_chat_template with return_assistant_tokens_mask=True when the template marks assistant text with generation tags.
- The end of turn token which the model must learn to emit so generation stops at the end of its reply.
- The context length limit which decides how long a conversation can be before it must be truncated or split.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect conversations and store each as a messages list in JSONL.
> - Validate the data: roles alternate correctly and the last turn is from the assistant.
> - Render each conversation with the tokenizer's chat template.
> - Build labels from the assistant mask so only assistant tokens are trained.
> - Run SFT on these sequences and check outputs on held out multi turn chats.
> - Serve the model with the same template and add_generation_prompt=True.

### 4.2 Internal processing

Inside the model nothing new happens. A whole conversation is one sequence and causal attention lets every assistant token see all earlier turns. That is how the model learns to use history. The difference from plain SFT is in the labels. A conversation with three assistant turns gives three trained spans in a single forward pass which is more efficient than turning each turn into a separate example.

![A base model trained on conversation datasets learning to maintain context and persona across turns producing a chat fine-tuned model](../images/chat-fine-tuning/1785861381509-175248599.png)

*This flow is exactly the standard chat fine-tuning pattern specifically targeting the skill of coherent multi-turn dialogue.*

### 4.3 Data flow

Data flows from raw chat logs to the messages format. Then the chat template turns it into text with special tokens and the tokenizer turns that into input IDs plus an assistant mask. The trainer turns the mask into labels. At inference the same template renders the conversation so far and adds the generation prompt so the model continues as the assistant.

![Good chat fine-tuning teaching a consistent persona correct use of conversation history and natural helpful responses](../images/chat-fine-tuning/1785861383411-485812421.png)

*These are exactly the qualities a well chat fine-tuned model should genuinely demonstrate.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A conversation dataset drives a chat fine-tuning process teaching multi-turn behavior deployed as a chat assistant.

![A conversation dataset driving chat fine-tuning teaching multi-turn behavior deployed as a chat assistant](../images/chat-fine-tuning/1785861385059-101452981.png)

*This end-to-end view is exactly how chat fine-tuning fits within the broader supervised fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers task specific fine-tuning where SFT targets one narrow task such as classification or extraction instead of open conversation.
- This connects to the conversation dataset and chat templates lessons in the previous module which define the data and format used here.
- It builds on the previous lesson on what SFT is since chat fine-tuning is SFT with a conversation format and assistant only loss.
- It connects to the PEFT module next since most chat fine-tuning of open models uses LoRA.

### 5.3 Scalability considerations

Long conversations cost more because attention and memory grow with sequence length. Teams set a maximum length and either truncate old turns or split long chats into overlapping windows that always end with an assistant turn. The training data should still include long chats if the product will see long chats in production.

### 5.4 Where it fits in production

Most teams start from an existing instruct model rather than a base model because it already knows the chat format. They then chat fine-tune it on their own conversations to teach tone and policies and domain workflows. The fine-tuned model is served behind the same chat API as before.

---

## 6. Examples

### 6.1 Beginner example

Before training validate the conversation file. This short script checks that roles alternate and that every conversation ends with an assistant turn so there is something to learn.

```python
import json

lines = [
    '{"messages": [{"role": "user", "content": "Is my UPI refund done?"}, {"role": "assistant", "content": "Please share the UTR number."}, {"role": "user", "content": "It is 4521."}, {"role": "assistant", "content": "Refund for 4521 was sent today."}]}',
    '{"messages": [{"role": "user", "content": "Hi"}, {"role": "user", "content": "Hello?"}, {"role": "assistant", "content": "Hi! How can I help?"}]}',
    '{"messages": [{"role": "system", "content": "Be brief."}, {"role": "user", "content": "Card lost"}]}',
]


def check(record):
    msgs = [m for m in record["messages"] if m["role"] != "system"]
    if not msgs or msgs[-1]["role"] != "assistant":
        return "last turn must be from the assistant"
    for a, b in zip(msgs, msgs[1:]):
        if a["role"] == b["role"]:
            return f"two {a['role']} turns in a row"
    return "ok"


for n, line in enumerate(lines, 1):
    record = json.loads(line)
    turns = sum(m["role"] == "assistant" for m in record["messages"])
    print(f"row {n}: {check(record)} | assistant turns: {turns}")

# Output:
# row 1: ok | assistant turns: 2
# row 2: two user turns in a row | assistant turns: 1
# row 3: last turn must be from the assistant | assistant turns: 0
```

### 6.2 Intermediate example

For longer support chats you have two choices. Train on the whole conversation with an assistant mask so every assistant turn is learned in one sequence. Or split the chat into one example per assistant turn with all previous turns as context. The first is cheaper. The second lets you drop weak assistant turns while still using them as context. Both are valid as long as only assistant tokens are trained.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank team takes 15,000 resolved chat transcripts. They remove account numbers and personal data and rewrite weak agent replies. They add the same system message to every chat and train a 7B instruct model with LoRA and assistant only loss. Evaluation uses 300 held out chats where reviewers check that the model asks for missing details and uses details given earlier and never writes the customer's turn.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below builds a tiny tokenizer with a ChatML style template so nothing is downloaded. It renders a two turn bank chat and uses the real Transformers apply_chat_template API to get the assistant mask. Then it builds labels so only assistant tokens are trained.

```python
from tokenizers import Tokenizer, models, pre_tokenizers
from transformers import PreTrainedTokenizerFast

words = ["<|im_start|>", "<|im_end|>", "system", "user", "assistant", "\n",
         "You", "are", "a", "bank", "helper.", "Block", "my", "card.",
         "Done.", "Your", "card", "is", "blocked.", "Thanks!", "Welcome.", "<unk>"]
backend = Tokenizer(models.WordLevel({w: i for i, w in enumerate(words)}, unk_token="<unk>"))
backend.pre_tokenizer = pre_tokenizers.Sequence([
    pre_tokenizers.Split("\n", behavior="isolated"),
    pre_tokenizers.Split(" ", behavior="removed"),
])
tok = PreTrainedTokenizerFast(tokenizer_object=backend, unk_token="<unk>")
tok.add_special_tokens({"additional_special_tokens": ["<|im_start|>", "<|im_end|>"]})

tok.chat_template = (
    "{% for m in messages %}"
    "{{ '<|im_start|>' + m['role'] + '\n' }}"
    "{% if m['role'] == 'assistant' %}{% generation %}{{ m['content'] + '<|im_end|>' }}{% endgeneration %}"
    "{% else %}{{ m['content'] + '<|im_end|>' }}{% endif %}{{ '\n' }}"
    "{% endfor %}"
    "{% if add_generation_prompt %}{{ '<|im_start|>assistant\n' }}{% endif %}"
)

chat = [
    {"role": "system", "content": "You are a bank helper."},
    {"role": "user", "content": "Block my card."},
    {"role": "assistant", "content": "Done. Your card is blocked."},
    {"role": "user", "content": "Thanks!"},
    {"role": "assistant", "content": "Welcome."},
]

print(tok.apply_chat_template(chat, tokenize=False))

enc = tok.apply_chat_template(chat, tokenize=True, return_dict=True, return_assistant_tokens_mask=True)
ids, mask = enc["input_ids"], enc["assistant_masks"]
labels = [i if m else -100 for i, m in zip(ids, mask)]
trained = [tok.convert_ids_to_tokens(i) for i, l in zip(ids, labels) if l != -100]
print("tokens:", len(ids), "| trained on:", len(trained))
print("trained tokens:", trained)

# Output:
# <|im_start|>system
# You are a bank helper.<|im_end|>
# <|im_start|>user
# Block my card.<|im_end|>
# <|im_start|>assistant
# Done. Your card is blocked.<|im_end|>
# <|im_start|>user
# Thanks!<|im_end|>
# <|im_start|>assistant
# Welcome.<|im_end|>
#
# tokens: 40 | trained on: 8
# trained tokens: ['Done.', 'Your', 'card', 'is', 'blocked.', '<|im_end|>', 'Welcome.', '<|im_end|>']
```

### 7.2 Code explanation

- The chat template wraps every message in role and . The {% generation %} tags around assistant content tell Transformers which tokens belong to the assistant.
- apply_chat_template with return_assistant_tokens_mask=True returns assistant_masks alongside input_ids.
- labels copies the token ID where the mask is 1 and uses -100 elsewhere. Only 8 of the 40 tokens are trained.
- Both assistant turns and their  tokens are trained. Learning  is what makes the model stop after its reply.
- The system and user text and the role headers are never trained so the model does not learn to write user messages.

### 7.3 Best coding practices

- Always render data with tokenizer.apply_chat_template rather than hand written string formatting.
- Check a decoded sample of trained tokens before every run.
- Make sure each assistant turn ends with the end of turn token.
- At inference pass add_generation_prompt=True so the model starts an assistant turn.
- Keep the system message in training the same as the one you will use in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for tokenizers with chat templates and apply_chat_template.
- TRL SFTTrainer which accepts datasets with a messages column and applies the chat template automatically.
- Axolotl and LLaMA-Factory which support conversation datasets with per role training settings.
- Unsloth which provides fast LoRA chat fine-tuning with ready chat templates for many models.

### 8.2 Frameworks

TRL can train only on assistant turns with assistant_only_loss=True. This needs a chat template that marks assistant text with generation tags. If the model's template does not have them TRL raises an error and you must use a template that does. The snippet needs a GPU and downloads a small model so it is a template only.

```python
from trl import SFTConfig, SFTTrainer
from datasets import load_dataset

dataset = load_dataset("json", data_files="support_chats.jsonl", split="train")

config = SFTConfig(
    output_dir="chat-sft",
    assistant_only_loss=True,
    max_length=2048,
    num_train_epochs=2,
    learning_rate=1e-5,
)
trainer = SFTTrainer(model="Qwen/Qwen2.5-0.5B-Instruct", args=config, train_dataset=dataset)
trainer.train()
```

### 8.3 Tools

For evaluation use held out multi turn conversations. LLM judge tools and frameworks such as MT-Bench style two turn tests check whether the model uses earlier context. Read full transcripts too because many chat bugs only appear in later turns.

### 8.4 When to use each

Use TRL when you want Python control. Use Axolotl or LLaMA-Factory for config driven runs. Use Unsloth when GPU memory is tight. Use a managed fine-tuning API such as OpenAI fine-tuning which also takes data in the messages format when you need to adapt a closed chat model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The model learns to use context from earlier turns and to keep one persona.
- Clear turn boundaries and a trained end of turn token stop the model from writing user turns or running on.
- Training many assistant turns in one sequence uses compute efficiently.
- Tone and policies and workflows can be taught with examples instead of long system prompts.

### 9.2 Drawbacks

- Good multi turn data is hard to collect and must be cleaned of personal information.
- Template or mask mistakes silently produce a broken model.
- Long conversations raise training cost and may need truncation.
- Fine-tuning an instruct model on narrow chats can weaken its general abilities if the data is too small or too repetitive.

### 9.3 Trade-offs

Starting from an instruct model needs less data but you inherit its template and habits. Starting from a base model gives full control but needs far more conversation data. Whole conversation training is cheaper while per turn examples give finer control over which replies are learned.

### 9.4 Common mistakes

- Computing loss on user turns so the model learns to write the user's messages.
- Forgetting the end of turn token so the model never stops.
- Using a different chat template at inference than in training.
- Training only on two turn chats when real users have long conversations.
- Mixing different personas or system messages without meaning to.

---

## 10. Best Practices

### 10.1 Industry standards

The accepted practice is to store chat data in the messages format and render it with the model's own chat template. Training uses assistant only loss. Then evaluate on held out multi turn conversations.

### 10.2 Optimization techniques

Train all assistant turns of a conversation in one sequence when they are all good. Drop or mask weak historical turns when they are not. Pack short conversations only if the packing keeps each conversation's attention separate.

### 10.3 Performance recommendations

Include long conversations in both training and evaluation. Test on chats longer than the typical training example to see how the model behaves near the context limit.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's fine-tuning API takes chat training data as JSONL with a messages list per line using system and user and assistant roles. Each assistant message can be given a weight of 0 or 1 to control whether it is trained.

### 11.2 Meta

Meta's Llama 3 Instruct models use a documented chat format with header tokens for each role and an end of turn token. Fine-tuning these models correctly means using that exact format.

### 11.3 Hugging Face

Hugging Face introduced chat templates stored in the tokenizer config so apply_chat_template can render any model's format. Its TRL library supports assistant only loss for chat fine-tuning.

### 11.4 Alibaba (Qwen)

Alibaba's Qwen chat models use the ChatML style format with  and  tokens. The tiny template in section 7 follows the same pattern.

### 11.5 LMSYS (Vicuna)

The Vicuna model from LMSYS was trained on user shared multi turn ChatGPT conversations and computed the loss only on the assistant replies. It is a well known early example of open chat fine-tuning.

### 11.6 Microsoft

Microsoft Azure AI Foundry accepts chat fine-tuning data in the same JSONL messages format for Azure OpenAI models.

### 11.7 Production architecture

A typical production setup collects chats from support tools and cleans and validates them. It renders them with the serving model's template and fine-tunes with LoRA and assistant only loss. The same template and system message are then used by the serving API.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a chat data checker and masking tool for a small set of support conversations.

### 12.2 Step-by-step implementation

1. Write ten support conversations in JSONL with a system message and two to four turns each.
2. Run the validator from section 6.1 and fix any rows it flags.
3. Render every conversation with the template from section 7 and print the assistant masks.
4. Count trained tokens per conversation and confirm that every assistant turn ends with .
5. Add a broken row with two assistant turns in a row and make your checker catch it.
6. If you have a GPU run the TRL snippet with assistant_only_loss=True on your file.

### 12.3 Production-ready approach

A production ready approach validates every conversation and uses the serving model's chat template. It trains only on assistant tokens and evaluates on held out long chats with both automatic and human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a model that continues writing the user's next message. It means user turns were trained or the end of turn token was not. Another is an answer that is fine in testing but strange in production because the serving code builds the prompt by hand instead of using the chat template.

### 13.2 Debugging techniques

Decode one training batch and print only the tokens with labels other than -100. You should see assistant replies and end of turn tokens and nothing else. Then render a production prompt with the same tokenizer and compare it character by character with what the training data looked like.

### 13.3 Monitoring

Track conversation length and the turn at which users give up. Also track the rate of replies that ignore earlier details. Compare these with the length mix of the training data.

### 13.4 Logging

Log full conversations with the rendered prompt and model version. Mark the turns where users complained so they can become new training examples after review.

### 13.5 Security

Chat logs contain phone numbers and account details and addresses. Remove or mask them before training because a fine-tuned model can repeat memorised text in later chats.

### 13.6 Cost optimization

Train all assistant turns of a chat in one sequence instead of one example per turn. Set a sensible maximum length and use LoRA so long conversations stay affordable.

---

## 14. Summary

### 14.1 Key takeaways

- Chat fine-tuning is SFT on whole conversations in the messages format.
- The chat template turns messages into one sequence with special tokens and must match serving.
- Only assistant tokens including the end of turn token are trained.
- Real context dependent multi turn data teaches the model to use history.

### 14.2 Important points to remember

- Validate roles and make every conversation end with an assistant turn.
- Use apply_chat_template and add_generation_prompt=True at inference.
- Check decoded trained tokens before each run.
- The next lesson covers task specific fine-tuning for one narrow task.

### 14.3 Quick revision

Chat fine-tuning trains a model on full conversations rendered with its chat template and teaches it to produce only assistant turns and to stop at the end of turn token. The next lesson covers task specific fine-tuning where SFT targets one narrow task.

