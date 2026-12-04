# Chain of Thought

*AI Engineer › RAG & Vector Search › Prompt Engineering for RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/chain-of-thought

The previous lesson covered system prompting which sets the model's role and its grounding and refusal rules. This lesson covers chain of thought prompting encouraging the model to reason step by step before giving its final answer.

![A complex question with the model reasoning step by step first then giving a final answer](../images/chain-of-thought/1785845138087-989251780.png)

*This is exactly what chain of thought does: it has the model reason through steps before committing to a final answer.*

---

## 1. Introduction

### 1.1 What is it?

Chain of thought prompting encourages a model to work through its reasoning in explicit steps before producing a final answer rather than jumping straight to a conclusion.

The idea was popularised by a 2022 Google research paper by Wei and others which showed that adding worked reasoning examples to a prompt sharply improved large models on maths and logic word problems. A follow up paper by Kojima and others showed that even one line such as "let's think step by step" helped without any examples. This zero shot form is what most RAG prompts use today.

### 1.2 Why does it exist?

Chain of thought exists because many questions especially those requiring combining multiple facts benefit from explicit step-by-step reasoning rather than an immediate guess.

In RAG the hard questions are rarely about one fact. "How many leave days does Priya get" needs the leave policy from one document and her joining date from another plus a small date calculation. A model asked to answer in one word can skip the middle step and pick the wrong slab. Writing the steps out gives the model room to connect the facts before it commits to an answer.

### 1.3 Why should you learn it?

Chain of thought is a well-proven technique for improving accuracy on complex questions particularly relevant for RAG systems combining multiple retrieved facts.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Showing your work on a math problem step by step rather than just writing down a final number both improves accuracy and lets someone check your reasoning. Chain of thought prompting asks a language model to do this same thing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A question requires combining two separate retrieved facts but the model sometimes jumps to a wrong conclusion without properly connecting them. Chain of thought prompting solves this by encouraging explicit step-by-step reasoning first.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without chain of thought prompting a model answering directly can sometimes skip important reasoning steps needed to correctly combine information from multiple retrieved sources.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chain of thought | Prompting a model to reason through explicit steps before answering |
| Reasoning step | One individual logical step in a chain of thought sequence |
| Direct answering | Producing a final answer immediately without explicit intermediate reasoning |
| Zero shot chain of thought | Asking for step by step reasoning with a single instruction and no worked examples |
| Few shot chain of thought | Including one or more worked examples whose answers show the reasoning steps |
| Reasoning model | A model trained to reason internally before answering such as OpenAI o series and GPT-5 or Claude with extended thinking |
| Self consistency | Sampling several reasoning chains and taking the majority final answer |

### 3.2 Fundamental principles

Given a question the model identifies relevant facts in step 1 combines facts logically in step 2 and produces a final answer after these reasoning steps.

![A question going through step 1 identify relevant facts step 2 combine facts logically and producing a final answer](../images/chain-of-thought/1785793560434-449037060.png)

*This explicit step sequence is exactly what chain of thought prompting encourages rather than jumping straight from question to answer.*

### 3.3 Important components

- A chain of thought instruction encouraging the model to reason before answering.
- The retrieved context covered throughout the retrieval and context management modules providing facts to reason over.
- The final answer produced only after the reasoning steps are complete.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Add an instruction encouraging step-by-step reasoning such as think through this step by step.
> - Let the model identify the relevant facts from the retrieved context.
> - Let the model combine these facts logically across explicit reasoning steps.
> - Have the model produce its final answer only after completing this reasoning process.

### 4.2 Internal processing

A direct answer jumps straight to a conclusion. Chain of thought reasons through steps first before reaching that same conclusion.

![Reasoning approach including direct answer jumping straight to conclusion and chain of thought reasoning through steps first](../images/chain-of-thought/1785793562033-506534069.png)

*This contrast is exactly the core idea behind chain of thought prompting encouraging deliberate reasoning over an immediate guess.*

### 4.3 Data flow

A direct answer alone is more likely to miss multi-fact reasoning. Chain of thought is more likely to correctly combine multiple facts together. One caution matters here. The written reasoning is not a guaranteed record of how the model reached its answer. Research from Anthropic and others has shown that models sometimes give a chain that looks sensible while the answer was driven by something else. Treat the chain as a useful debugging aid and not as proof that the answer is right.

![Direct answer only being more likely to miss multi-fact reasoning and chain of thought being more likely to correctly combine multiple facts](../images/chain-of-thought/1785793563655-616644792.png)

*This accuracy improvement is exactly why chain of thought is especially valuable for RAG questions requiring multiple pieces of retrieved information.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multi-hop retrieval covered in an earlier module gathers multiple connected facts and chain of thought prompting helps the model correctly combine these retrieved facts into a coherent answer.

![Multi-hop retrieval covered in an earlier module having chain of thought help combine retrieved facts](../images/chain-of-thought/1785793565167-153942493.png)

*This connection shows exactly why chain of thought prompting pairs so naturally with multi-hop retrieval both dealing with combining information across multiple steps.*

### 5.2 Component interaction

- Chain of thought works especially well alongside multi-hop retrieval covered in an earlier module that provides multiple facts to reason over.
- It can be combined with few-shot prompting from the Prompting and APIs course by showing one or two example questions whose answers include the reasoning steps.
- Structured output covered in the next lesson often follows chain of thought extracting a clean final answer from the reasoning process.

### 5.3 Scalability considerations

Chain of thought reasoning produces longer responses adding some token cost and latency compared to a direct answer. A visible chain can easily be five to ten times longer than the final answer and you pay for every output token.

### 5.4 Where it fits in production

Chain of thought fits well into production RAG systems handling complex questions that require combining multiple retrieved facts correctly. With reasoning models the picture changes. These models already reason internally before they answer and you control how much with a setting such as reasoning effort in the OpenAI API or a thinking budget in the Anthropic API. OpenAI guidance for its reasoning models says that adding "think step by step" to the prompt is unnecessary and can even hurt. For these models keep the prompt simple and raise the reasoning setting instead.

---

## 6. Examples

### 6.1 Beginner example

Here are the same documents and question written as a direct prompt and as a chain of thought prompt. Print both and compare what the model is asked to do.

```python
context = """[doc-1] Employees with 2 or more years of service get 24 days of paid leave a year. Others get 18 days.
[doc-2] Priya joined the company in March 2023."""
question = "As of December 2025 how many paid leave days does Priya get per year?"

direct_prompt = f"{context}\n\nQuestion: {question}\nAnswer with just the number."
cot_prompt = f"{context}\n\nQuestion: {question}\nThink step by step. First list the facts you need from the documents. Then combine them. End with a line that starts with Final Answer:"

print(direct_prompt)
print("=" * 40)
print(cot_prompt)
```

```text
[doc-1] Employees with 2 or more years of service get 24 days of paid leave a year. Others get 18 days.
[doc-2] Priya joined the company in March 2023.

Question: As of December 2025 how many paid leave days does Priya get per year?
Answer with just the number.
========================================
[doc-1] Employees with 2 or more years of service get 24 days of paid leave a year. Others get 18 days.
[doc-2] Priya joined the company in March 2023.

Question: As of December 2025 how many paid leave days does Priya get per year?
Think step by step. First list the facts you need from the documents. Then combine them. End with a line that starts with Final Answer:
```

With the direct prompt a non reasoning model may answer 18 because it never works out that March 2023 to December 2025 is more than two years. The chain of thought prompt forces it to list both facts and do the date step before answering.

### 6.2 Intermediate example

Self consistency is a simple upgrade for important multi-fact questions. Send the same chain of thought prompt several times with some randomness and keep the final answer that most chains agree on. The low agreement rate is also a useful signal to show a warning or hand the question to a human. The answers below are sample data that stand in for five model calls.

```python
from collections import Counter

sampled_final_answers = ["24 days", "24 days", "18 days", "24 days", "24 days"]

votes = Counter(sampled_final_answers)
answer, count = votes.most_common(1)[0]
agreement = count / len(sampled_final_answers)
print(votes)
print(f"majority answer: {answer} with {agreement:.0%} agreement")
```

```text
Counter({'24 days': 4, '18 days': 1})
majority answer: 24 days with 80% agreement
```

This costs five calls instead of one so use it only where a wrong answer is expensive.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An HR policy assistant routes simple lookups such as "what is the notice period" to a direct prompt on a small model. Questions that mention dates or eligibility or more than one policy go to a chain of thought prompt or a reasoning model. The full chain is stored in logs for reviewers while the employee sees only the final answer with its document citations.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It builds the chain of thought messages with the documents in tags and extracts the final answer from the model output so the user sees only the answer. A sample model output is used so the code runs without an API key.

```python
import re

COT_INSTRUCTION = """Think through this step by step:
1. Quote the facts you need from the documents with their ids.
2. Explain how these facts connect to answer the question.
3. On the last line write Final Answer: followed by a short answer."""


def build_cot_messages(system_prompt, context, question):
    return [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": f"<documents>\n{context}\n</documents>\n\nQuestion: {question}\n\n{COT_INSTRUCTION}"},
    ]


def extract_final_answer(model_output):
    match = re.search(r"Final Answer:\s*(.+)", model_output)
    if match is None:
        return None
    return match.group(1).strip()


system_prompt = "You are an HR assistant. Answer only from the documents."
context = """[doc-1] Employees with 2 or more years of service get 24 days of paid leave a year. Others get 18 days.
[doc-2] Priya joined the company in March 2023."""
question = "As of December 2025 how many paid leave days does Priya get per year?"

messages = build_cot_messages(system_prompt, context, question)
print(messages[1]["content"])

sample_output = """1. doc-1 says 2 or more years of service gives 24 days. doc-2 says Priya joined in March 2023.
2. From March 2023 to December 2025 is 2 years and 9 months so she has more than 2 years of service.
Final Answer: 24 days [doc-1] [doc-2]"""

print("---")
print("Shown to user:", extract_final_answer(sample_output))
print("Missing label:", extract_final_answer("She gets 24 days."))
```

```text
<documents>
[doc-1] Employees with 2 or more years of service get 24 days of paid leave a year. Others get 18 days.
[doc-2] Priya joined the company in March 2023.
</documents>

Question: As of December 2025 how many paid leave days does Priya get per year?

Think through this step by step:
1. Quote the facts you need from the documents with their ids.
2. Explain how these facts connect to answer the question.
3. On the last line write Final Answer: followed by a short answer.
---
Shown to user: 24 days [doc-1] [doc-2]
Missing label: None
```

With a reasoning model you do not need the step by step instruction. You set the reasoning level and the provider handles the thinking. The OpenAI Responses API takes a reasoning effort and the Anthropic Messages API takes a thinking budget in tokens. This block needs API keys so it is shown without output.

```python
from openai import OpenAI
from anthropic import Anthropic

question_with_docs = "<documents>\n[doc-1] 2 or more years of service gives 24 leave days.\n[doc-2] Priya joined in March 2023.\n</documents>\n\nQuestion: How many leave days does Priya get as of December 2025?"

openai_client = OpenAI()
response = openai_client.responses.create(
    model="gpt-5-mini",
    reasoning={"effort": "medium"},
    instructions="You are an HR assistant. Answer only from the documents and cite doc ids.",
    input=question_with_docs,
)
print(response.output_text)
print(response.usage.output_tokens_details.reasoning_tokens)

anthropic_client = Anthropic()
message = anthropic_client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=4000,
    thinking={"type": "enabled", "budget_tokens": 2000},
    system="You are an HR assistant. Answer only from the documents and cite doc ids.",
    messages=[{"role": "user", "content": question_with_docs}],
)
for block in message.content:
    if block.type == "text":
        print(block.text)
```

### 7.2 Code explanation

- The instruction explicitly structures the reasoning process into clear numbered steps and asks the model to quote facts with their document ids so every step can be checked against the source.
- A clearly labeled final answer makes it easy to extract just the conclusion from the full reasoning output.
- extract_final_answer returns None when the label is missing. Your code should treat that as a failed response and retry or fall back rather than showing the raw chain to the user.
- In the reasoning model block the internal reasoning is not returned as normal text. OpenAI reports how many reasoning tokens were used in usage.output_tokens_details.reasoning_tokens and bills them as output tokens. Anthropic returns thinking blocks separately from the text blocks so the loop prints only the text.

### 7.3 Best coding practices

- Always label the final answer clearly making it easy to extract programmatically from the full reasoning text.
- Use chain of thought selectively for genuinely complex questions since it adds latency and cost.
- Do not add "think step by step" to prompts for reasoning models. Tune the reasoning effort or thinking budget instead.
- Show the user the final answer and citations. Keep the full chain in logs for debugging.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI and Anthropic and Gemini SDKs all expose a reasoning control for their reasoning models such as reasoning effort or a thinking budget.
- LangChain and LlamaIndex let you put a chain of thought instruction into any prompt template. There is no special class needed because chain of thought is just an instruction in the prompt.
- DSPy has a ChainOfThought module that adds a reasoning field before the answer field of a task.

### 8.2 Frameworks

Agentic RAG covered in the next modules and agent patterns such as ReAct build directly on chain of thought by interleaving reasoning steps with tool calls such as a retrieval search.

### 8.3 Tools

Evaluation tools such as promptfoo and Ragas and LangSmith can run the same test questions with a direct prompt and a chain of thought prompt so you can see whether the extra tokens actually buy you accuracy for your data.

### 8.4 When to use each

Use chain of thought for complex multi-fact questions on standard chat models. Use direct answering for simple single fact lookups where reasoning overhead adds little value. Use a reasoning model with a tuned effort setting when many questions need multi-step logic and you would rather not manage the reasoning prompt yourself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves accuracy on questions requiring combining multiple facts.
- Provides transparency into how the model reached its answer.

### 9.2 Drawbacks

- Adds token cost and latency compared to a direct answer.
- Not always necessary or beneficial for simple single-fact questions.

### 9.3 Trade-offs

Chain of thought trades added latency and cost for improved accuracy on complex questions a trade worth making selectively rather than universally.

### 9.4 Common mistakes

- Applying chain of thought to every question regardless of complexity adding unnecessary cost.
- Not clearly labeling the final answer making it hard to extract programmatically.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to apply chain of thought selectively based on detected question complexity or to route complex questions to a reasoning model rather than adding reasoning to every request.

### 10.2 Optimization techniques

Combine chain of thought with one or two few-shot examples whose answers show the expected reasoning pattern. For important answers sample several chains and use self consistency voting as shown in the intermediate example.

### 10.3 Performance recommendations

Measure the actual accuracy improvement chain of thought provides for the specific application before applying it broadly.

---

## 11. Real Company Usage

The points below come from published research and public documentation.

### 11.1 Google

Google researchers published the original chain of thought prompting paper by Wei and others in 2022. Google researchers also published the self consistency paper by Wang and others. Gemini models now offer a thinking mode with configurable thinking settings.

### 11.2 OpenAI

OpenAI o series and GPT-5 reasoning models reason internally before answering. OpenAI documents a reasoning effort setting for them and advises keeping prompts simple and direct rather than asking these models to think step by step.

### 11.3 Anthropic

Anthropic documents chain of thought prompting for Claude including asking the model to reason inside tags so the answer can be separated. Claude models also offer extended thinking with a token budget set through the thinking parameter.

### 11.4 DeepSeek

DeepSeek published the R1 reasoning model in January 2025 with open weights. Its paper describes training long reasoning chains with reinforcement learning and the model shows its reasoning before its answer.

### 11.5 Kojima and others

The 2022 paper Large Language Models are Zero-Shot Reasoners by Kojima and others from the University of Tokyo and Google showed that the single phrase "let's think step by step" improved accuracy on several reasoning benchmarks without any examples.

### 11.6 Microsoft

Azure OpenAI offers the OpenAI reasoning models with the same reasoning effort setting. Microsoft documentation for these models gives the same advice to keep prompts direct.

### 11.7 Production architecture

A typical production RAG system applies chain of thought selectively for complex multi-fact questions detected during query processing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a chain of thought prompting system and measure its accuracy improvement on multi-fact questions.

### 12.2 Step-by-step implementation

1. Create a set of test questions requiring combining two or more retrieved facts.
2. Test these questions with direct answering first.
3. Test the same questions with chain of thought prompting.
4. Compare accuracy between the two approaches on this multi-fact test set.

### 12.3 Production-ready approach

A production-ready approach detects question complexity and applies chain of thought selectively avoiding unnecessary overhead for simple questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying chain of thought universally adding unnecessary latency and cost for simple questions that did not need it.

### 13.2 Debugging techniques

If final answers are hard to extract check whether the final answer is clearly and consistently labeled in the model's output.

### 13.3 Monitoring

Monitor accuracy improvement from chain of thought against its added latency cost confirming the trade-off remains worthwhile.

### 13.4 Logging

Log the full reasoning chain alongside the final answer providing transparency for debugging and review.

### 13.5 Security

Ensure chain of thought reasoning does not accidentally reveal sensitive information from context that should not be shown to the user. A chain may quote documents in full including parts the final answer leaves out. Show only the extracted final answer to users and treat stored chains like any other log that can contain personal data.

### 13.6 Cost optimization

Apply chain of thought selectively only for questions genuinely complex enough to benefit minimizing unnecessary token cost.

---

## 14. Summary

### 14.1 Key takeaways

- Chain of thought prompting encourages step-by-step reasoning before a final answer.
- It improves accuracy on complex multi-fact questions pairing especially well with multi-hop retrieval.
- It adds latency and cost so it should be applied selectively rather than universally.

### 14.2 Important points to remember

- Clearly label the final answer for easy extraction.
- Do not prompt reasoning models to think step by step. Use their reasoning setting.
- The next lesson covers structured output getting the model's answer in a predictable format.

### 14.3 Quick revision

Chain of thought prompting encourages a model to reason through explicit steps before answering improving accuracy on complex multi-fact questions at the cost of some added latency. The next lesson covers structured output exploring how to get the model's answer in a predictable machine-readable format.

