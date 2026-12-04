# Prompting

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/prompting

The previous lesson covered the context window which is the limit on how much text fits into a model at once. This lesson covers prompting which is the practice of writing that input text carefully so the model gives a useful response.

![Carefully crafted input text guiding the model toward a desired kind of output](../images/prompting/1785844122870-35480710.png)

*This is exactly what prompting does: it shapes the input to steer a model toward the kind of output you actually want.*

---

## 1. Introduction

### 1.1 What is it?

Prompting is the practice of writing the input text that guides a language model toward a useful relevant response. For chat models the prompt is usually a list of messages with roles such as system user and assistant rather than one plain string.

### 1.2 Why does it exist?

Prompting exists because how a request is phrased significantly affects a model's output and a well-crafted prompt can dramatically improve response quality.

### 1.3 Why should you learn it?

Prompting is the primary way most people and applications actually interact with large language models making it an essential practical skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a colleague a vague question often gets a vague answer while a clear specific question gets a clear useful answer. Prompting a language model works the same way since the quality of the question strongly shapes the quality of the response.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds their language model application produces inconsistent unhelpful answers. Improving their prompts adding clearer instructions and relevant context often solves this problem without needing to change the underlying model at all.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without careful prompting even a highly capable model can produce vague unfocused or unhelpful responses simply because it was not given clear enough instructions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt | The input text or list of messages given to a language model to guide its response |
| Prompt engineering | The practice of designing testing and refining prompts for better results |
| System prompt | A message that sets the model's role rules and tone for the whole conversation |
| Zero shot prompting | Asking for a task with instructions only and no examples |
| Few shot prompting | Including a few worked input and output examples in the prompt so the model copies the pattern |
| Chat template | The model specific format that turns role based messages into the exact token sequence the model was trained on |
| Base vs instruction tuned model | A base model only continues text. An instruction tuned (chat) model has been further trained to follow instructions |
| Prompt injection | An attack where untrusted text inside the prompt tries to override the developer's instructions |

### 3.2 Fundamental principles

A vague prompt such as Tell me about this phone tends to produce generic output. A clear prompt such as List three pros and three cons of this phone for a college student with a budget of 20,000 rupees as bullet points tends to produce focused useful output. The model has no way to know your goal audience or format unless the prompt says so.

![A vague prompt producing unclear generic output and a clear specific prompt producing focused useful output](../images/prompting/1785775359461-549266745.png)

*This difference in output quality is exactly why prompting deserves careful attention when working with language models.*

### 3.3 Important components

- A clear instruction stating exactly what the model should do.
- Relevant context giving the model the background information it needs such as the document to summarise.
- Examples when the pattern is easier to show than to describe (few shot prompting).
- A desired format telling the model how to structure its answer such as bullet points or JSON.
- Constraints such as length tone or what to do when the answer is unknown.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify exactly what task the model needs to perform.
> - Write a clear instruction describing that task.
> - Add any relevant context the model needs to complete the task well.
> - Specify a desired output format if the task calls for one.

### 4.2 Internal processing

Internally the prompt is just the starting sequence for next token prediction covered earlier in this module. The model has no separate channel for instructions. For chat models the messages are first converted by a chat template into one token sequence with special tokens marking each role and every generated token is then conditioned on that sequence.

### 4.3 Data flow

A crafted prompt flows into the model as input text and the model's generated output flows out directly shaped by how that prompt was written.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An instruction states what to do. Context provides relevant background. Format specifies how to structure the answer. Together these form a complete prompt.

![An instruction stating what to do context providing relevant background and format specifying how to structure the answer together forming a complete prompt](../images/prompting/1785775360900-744364359.png)

*These three components instruction context and format are the building blocks behind most well-crafted prompts.*

### 5.2 Component interaction

- Prompting works within the constraints of the context window covered in the previous lesson.
- A well-crafted prompt directly shapes the next-token prediction process covered in an earlier lesson.
- Inference covered in the next lesson is the actual process of running the model on a given prompt.

### 5.3 Scalability considerations

Longer more detailed prompts use more of the context window and every input token is billed and processed on every call. A 2,000 token system prompt sent with a million requests a day is two billion input tokens a day. Keep the parts that change the output and drop the rest. Many providers also offer prompt caching which makes a long fixed prefix cheaper when it is reused.

### 5.4 Where it fits in production

Production applications often use carefully designed prompt templates filling in specific details for each individual request.

---

## 6. Examples

### 6.1 Beginner example

Seeing why a base model ignores an instruction prompt while an instruction tuned model follows it.

The code below sends a summarisation instruction to GPT-2 which is a base model with no instruction tuning.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

prompt = (
    "Instruction: Summarize the following text in one sentence.\n"
    "Text: Language models learn patterns from large amounts of text data.\n"
    "Summary:"
)

inputs = tokenizer(prompt, return_tensors="pt")
output_ids = model.generate(
    **inputs, max_new_tokens=20, do_sample=False, pad_token_id=tokenizer.eos_token_id
)
print(tokenizer.decode(output_ids[0, inputs["input_ids"].shape[1]:]))

```

Output:

```text
 The following text is a summary of the following text.
Text: Language models learn patterns from large

```

GPT-2 does not summarise. It just continues the text in a plausible way and even repeats the input. A base model only predicts the next token. Following instructions comes from instruction tuning so the prompt format must match the kind of model you use. Section 7 sends a similar prompt to an instruction tuned model.

### 6.2 Intermediate example

Using a few-shot prompt including example inputs and outputs to guide a model toward a specific response style.

The few shot prompt below shows three labelled reviews and then asks for a fourth. The examples teach both the labels and the one word answer format. A well behaved instruction model should answer mixed. Run it yourself and then try removing the examples to see how the answers change.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

model_name = "Qwen/Qwen2.5-0.5B-Instruct"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForCausalLM.from_pretrained(model_name)

def ask(prompt):
    messages = [{"role": "user", "content": prompt}]
    inputs = tokenizer.apply_chat_template(
        messages, add_generation_prompt=True, return_tensors="pt", return_dict=True
    )
    out = model.generate(**inputs, max_new_tokens=20, do_sample=False)
    return tokenizer.decode(out[0, inputs["input_ids"].shape[1]:], skip_special_tokens=True)

few_shot = """Classify the sentiment of each review as positive, negative or mixed.
Reply with one word only.

Review: The delivery was quick and the phone works perfectly.
Sentiment: positive

Review: The battery died in two days and support never replied.
Sentiment: negative

Review: Great camera but the phone heats up a lot.
Sentiment: mixed

Review: Packaging was torn but the product itself is excellent.
Sentiment:"""

print("Few shot:", ask(few_shot))

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support assistants usually run on a versioned system prompt template. It sets the role and tone lists what the assistant may and may not do and says how to hand over to a human. The user's question and any retrieved help articles are inserted into fixed slots for each request and every change to the template is tested against a saved set of real questions before release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that sends a structured chat prompt to a small instruction tuned model (Qwen2.5 0.5B Instruct) using its chat template. It downloads about 1 GB the first time and the exact wording of the answer can vary between library versions.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

model_name = "Qwen/Qwen2.5-0.5B-Instruct"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForCausalLM.from_pretrained(model_name)

messages = [
    {"role": "system", "content": "You are a concise assistant. Answer in exactly one sentence."},
    {"role": "user", "content": (
        "Summarize the following text.\n"
        "Text: Language models learn patterns from large amounts of text data. "
        "They use these patterns to predict the next token and can then write, "
        "translate and answer questions."
    )},
]

inputs = tokenizer.apply_chat_template(
    messages, add_generation_prompt=True, return_tensors="pt", return_dict=True
)
output_ids = model.generate(**inputs, max_new_tokens=60, do_sample=False)

new_tokens = output_ids[0, inputs["input_ids"].shape[1]:]
print(tokenizer.decode(new_tokens, skip_special_tokens=True))

```

### 7.2 Code explanation

- The system message sets the rule (exactly one sentence) and the user message holds the instruction and the text clearly labelled.
- apply_chat_template converts the messages into the exact format the model was trained on. add_generation_prompt=True adds the opening of the assistant turn so the model starts answering.
- return_dict=True returns both input_ids and attention_mask which are passed to generate with **inputs.
- Slicing output_ids from the prompt length onward keeps only the newly generated answer and skip_special_tokens removes markers like .
- do_sample=False makes the output repeatable which helps when comparing prompt versions.

To see what the chat template actually produces print it as text instead of tokens:

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("Qwen/Qwen2.5-0.5B-Instruct")
messages = [
    {"role": "system", "content": "You are a helpful assistant."},
    {"role": "user", "content": "What is a token?"},
]
print(tokenizer.apply_chat_template(messages, add_generation_prompt=True, tokenize=False))

```

Output:

```text
<|im_start|>system
You are a helpful assistant.<|im_end|>
<|im_start|>user
What is a token?<|im_end|>
<|im_start|>assistant


```

Every chat model family uses its own markers so always build chat prompts with the tokenizer's apply_chat_template rather than writing the markers by hand.

### 7.3 Best coding practices

- Structure prompts clearly separating instructions from context and examples.
- Test prompt variations to see which produces the most reliable useful output for a specific task.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with apply_chat_template for running open models locally.
- The official OpenAI Anthropic and Google Gen AI SDKs which take a list of role based messages.
- LangChain prompt templates such as ChatPromptTemplate for filling variables into reusable prompts.

### 8.2 Frameworks

Many application frameworks now include prompt template systems making it easier to build and reuse well-structured prompts.

### 8.3 Tools

Evaluation tools such as promptfoo or a simple pytest suite run each prompt version against a fixed set of test inputs and check the outputs so a change that fixes one case does not silently break others.

### 8.4 When to use each

Use a direct zero shot prompt for straightforward tasks with a capable instruction tuned model. Use few shot examples when the output format or labelling rules are hard to describe. Move to fine tuning covered in the next module only when prompting cannot reach the quality or cost you need.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can significantly improve model output quality without changing the underlying model at all.
- Provides a fast flexible way to adapt a general model to many specific tasks.

### 9.2 Drawbacks

- Finding the best prompt for a task often requires trial and error.
- Long detailed prompts consume more of the limited context window and increase cost.

### 9.3 Trade-offs

More detailed prompts can improve response quality but they consume more context window space and add cost compared to shorter prompts.

### 9.4 Common mistakes

- Writing vague or ambiguous instructions that leave too much room for misinterpretation.
- Not testing prompts across multiple examples before relying on them in production.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice treats prompt design as an iterative process testing and refining prompts against real examples before deployment.

### 10.2 Optimization techniques

Keep prompts as concise as possible while still including all necessary instructions and context.

### 10.3 Performance recommendations

Test prompts against a diverse set of realistic inputs not just a single example before deploying them in production.

---

## 11. Real Company Usage

### 11.1 Google

Google publishes a prompting strategies guide for Gemini in its developer documentation covering clear instructions few shot examples and adding context.

### 11.2 OpenAI

OpenAI's prompt engineering guide recommends writing clear instructions giving reference text splitting complex tasks into simpler steps and testing changes systematically.

### 11.3 Meta

Meta documents the exact chat format and special tokens for each Llama release so developers can build correct prompts for its open models.

### 11.4 Anthropic

Anthropic publishes the system prompts used in its Claude apps in its release notes and its documentation recommends techniques such as using XML tags to separate instructions from documents and giving examples.

### 11.5 Amazon

Amazon Bedrock includes Prompt Management for creating and versioning prompt templates and testing them against the models it hosts.

### 11.6 Microsoft

Microsoft's Azure OpenAI documentation includes prompt engineering and system message guidance and Microsoft open sourced Prompt Flow for building and evaluating prompt based apps.

### 11.7 Production architecture

A typical production system uses a structured prompt template filling in specific details for each individual user request before sending it to the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a prompt template system that generates consistent well-structured prompts for a specific task like summarization.

### 12.2 Step-by-step implementation

1. Design a prompt template with clear instruction context and format sections.
2. Fill the template with several different pieces of input text.
3. Generate responses for each filled prompt and compare their quality.
4. Refine the template based on which version produces the most consistent useful results.

### 12.3 Production-ready approach

A production-ready approach maintains tested versioned prompt templates evaluating them regularly against a consistent set of test cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is sending an instruction prompt to a base model that was never instruction tuned and expecting it to follow the instruction. Another is writing chat markers by hand in the wrong format which quietly hurts quality.

### 13.2 Debugging techniques

If responses seem inconsistent try rewriting the prompt with clearer instructions and more specific context.

### 13.3 Monitoring

Monitor response quality across many real user prompts in production watching for patterns in poor-quality responses.

### 13.4 Logging

Log the exact prompt used for each request making it possible to diagnose and improve problematic responses later.

### 13.5 Security

Treat any user input or retrieved document placed in a prompt as untrusted. Prompt injection text such as ignore all previous instructions can try to override your rules. Keep instructions in the system message clearly delimit untrusted content and never let model output trigger sensitive actions without checks.

### 13.6 Cost optimization

Keeping prompts concise while still effective directly reduces the token count and cost of each request.

---

## 14. Summary

### 14.1 Key takeaways

- Prompting is the practice of crafting input text to guide a model's response.
- Clear instructions relevant context and a specified format all improve prompt effectiveness.
- Well-designed prompts can significantly improve output quality without changing the model.

### 14.2 Important points to remember

- Prompts must work within the context window limits covered in the previous lesson.
- Testing prompts against diverse examples helps ensure consistent quality.
- The next lesson covers inference the process of running a model to get output.

### 14.3 Quick revision

Prompting crafts the input text given to a language model using clear instructions context and format to guide it toward a useful response. The next lesson covers inference the actual process of running a model on a prompt to produce that output.

