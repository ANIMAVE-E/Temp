# One-Shot Prompting

*AI Engineer › Prompting & APIs › Prompting Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/one-shot-prompting

The previous lesson covered zero-shot prompting. This lesson covers the next step up: one-shot prompting adding exactly one worked example to a prompt to anchor the model's response more precisely.

![A task instruction plus one example the model anchoring its response to that example resulting in a far more predictable output shape](../images/one-shot-prompting/1785878600101-626227444.png)

*This is exactly what one-shot prompting adds over zero-shot: a single example that anchors the model's response to a specific predictable shape.*

---

## 1. Introduction

### 1.1 What is it?

One-shot prompting means including exactly one example of the task showing a sample input and its correct output before asking the model to handle the real input.

The word shot simply means example. Zero-shot gives the model no example. One-shot gives one. Few-shot gives several. The model does not learn or change its weights from that example. It only reads the example as part of the input for that one request and copies the pattern while answering. This ability to pick up a pattern from text inside the prompt is called in-context learning.

### 1.2 Why does it exist?

One-shot prompting exists because a single well-chosen example can resolve ambiguity that a plain instruction leaves open. This is especially true for format and style. An instruction like "return the product and price" can be read in many ways. Should the price have a currency symbol? Should the keys be capitalised? Is the answer a sentence or JSON? One example answers all of these questions at once.

### 1.3 Why should you learn it?

One-shot prompting is a lightweight fix for the situations where zero-shot prompting tends to fail: unclear or unusual output formatting. It costs only a few dozen extra tokens per request and it is often the first thing an engineer tries when a zero-shot prompt gives inconsistent results.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Showing a new employee one completed example of a report rather than just describing it usually gets a far more accurately formatted result than a description alone. One-shot prompting works the same way for a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's zero-shot data extraction prompt kept returning inconsistent field names. Adding a single worked example showing the exact expected field names fixed the inconsistency immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Describing a format in words is slow and still leaves gaps. Showing one finished answer is faster and removes most of those gaps. When one example is not enough to cover the variety in real inputs the next lesson on few-shot prompting extends the same idea with several examples.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| One-shot | Providing exactly one example of the task before the real input |
| Anchor | How an example fixes the model's expectation of format or style |
| Worked example | A sample input paired with its correct demonstrated output |

### 3.2 Fundamental principles

With zero-shot there is no anchor and the model guesses the exact format on its own. With one-shot a single example anchors format and style directly.

![Zero-shot having no anchor and the model guessing the exact format on its own compared with one-shot where a single example anchors format and style directly](../images/one-shot-prompting/1785878601958-564980216.png)

*This comparison shows exactly why a single example can resolve the ambiguity zero-shot prompting sometimes leaves open.*

### 3.3 Important components

- The instruction still stating the task clearly just as in zero-shot prompting.
- The worked example showing a representative input and its correct output.
- The real input following the same pattern as the example ready for the model to respond to.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the task instruction.
> - Add one worked example of input and output.
> - Add the real input to respond to.
> - The model follows the pattern shown in that one example.

### 4.2 Internal processing

The model reads the instruction the example and the real input as one continuous sequence of tokens. When it starts writing the answer the most recent strong pattern it has seen is the example output. So it tends to copy that output's shape: the same keys in the same order the same length and the same tone.

This copying is both the strength and the risk of one-shot prompting. The model copies the format you wanted but it can also copy things you did not want such as the example's exact wording or its values. If the example price is 349 and the real text has no price the model may wrongly reuse 349. Choosing an example that differs clearly from real inputs in content but matches them in format reduces this risk.

![Writing the task instruction adding one worked example adding the real input model following the pattern shown in the example](../images/one-shot-prompting/1785878603492-730974143.png)

*This flow is exactly the lightweight structure one-shot prompting adds on top of a plain zero-shot instruction.*

### 4.3 Data flow

In code the data moves in four steps. Your application fills in the instruction the fixed example and the user's real input. It sends this to the model API either as one block of text or as chat messages where the example input is a user message and the example output is an assistant message. The model returns text that follows the example. Your code then parses and validates that text before using it.

One-shot prompting helps most when the format is specific or unusual when zero-shot results were inconsistent or when there is only room for a single example.

![When one-shot prompting helps most including when format is specific or unusual zero-shot results were inconsistent or there is only room for a single example](../images/one-shot-prompting/1785878605028-911500664.png)

*Recognizing these situations is exactly what tells you when a single example is worth the extra tokens it costs.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application assembles a prompt from instruction one example and the real input. The model pattern-matches against the example and the response follows the demonstrated format closely.

![An application assembling instruction plus one example plus real input model pattern-matching against the example response following the demonstrated format closely](../images/one-shot-prompting/1785878606599-176005184.png)

*This end-to-end view is exactly how one-shot prompting shapes a request to get a more predictable well-formatted response.*

### 5.2 Component interaction

- This builds on zero-shot prompting covered in the previous lesson. One-shot is the direct upgrade when zero-shot alone is not reliable enough.
- The next lesson covers few-shot prompting which is the natural extension when one example cannot show enough variety.
- Later in this module role prompting and template-based prompting show how to combine an example with a role and how to store the example inside a reusable template.

### 5.3 Scalability considerations

One-shot prompts add only a small fixed amount of extra tokens compared to zero-shot keeping cost impact minimal while improving consistency.

### 5.4 Where it fits in production

Production teams often reach for one-shot prompting first when zero-shot testing reveals format inconsistency before jumping straight to few-shot.

---

## 6. Examples

### 6.1 Beginner example

Show one example of a properly formatted product review summary before asking the model to summarise a new review the same way.

```text
Summarise the customer review in one line starting with the sentiment.

Review: Delivery was late by two days but the shoes fit perfectly.
Summary: Mixed: good fit but late delivery.

Review: The pressure cooker stopped working after one week.
Summary:
```

The model now knows the summary must be one line and must start with a sentiment word. A likely answer is "Negative: stopped working within a week."

### 6.2 Intermediate example

Provide one example of extracted structured data with exact field names before asking the model to extract data from new text.

```text
Extract the order details as JSON with keys order_id, city and amount.

Text: Order 4471 shipped to Pune for Rs 1,299.
JSON: {"order_id": "4471", "city": "Pune", "amount": 1299}

Text: Your order 9012 worth Rs 560 is out for delivery in Indore.
JSON:
```

The example fixes three things a plain instruction leaves open: order_id is a string the amount is a plain number without commas or a currency sign and the key names are exactly order_id city and amount even though the second text lists the fields in a different order.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data extraction pipeline includes one carefully chosen worked example in every prompt. This keeps extracted field names and formatting consistent across a large volume of varied documents. The code still validates every response because one example makes the format far more likely but never guaranteed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small runnable program that builds a one-shot prompt and validates the model's JSON reply. It needs no API key.

```python
import json


def build_one_shot_prompt(instruction, example_input, example_output, real_input):
    return (
        f"{instruction}\n\n"
        f"Example:\nInput: {example_input}\nOutput: {example_output}\n\n"
        f"Now respond to this:\nInput: {real_input}\nOutput:"
    )


def parse_output(text):
    data = json.loads(text)
    if set(data) != {"product", "price"}:
        raise ValueError(f"unexpected keys: {sorted(data)}")
    return data


if __name__ == "__main__":
    prompt = build_one_shot_prompt(
        instruction="Extract the product name and price in rupees from the text. Reply with JSON only.",
        example_input="The Blue Mug costs Rs 349.",
        example_output='{"product": "Blue Mug", "price": 349}',
        real_input="The Red Notebook is priced at Rs 55.",
    )
    print(prompt)
    print("---")
    print(parse_output('{"product": "Red Notebook", "price": 55}'))
```

Output:

```text
Extract the product name and price in rupees from the text. Reply with JSON only.

Example:
Input: The Blue Mug costs Rs 349.
Output: {"product": "Blue Mug", "price": 349}

Now respond to this:
Input: The Red Notebook is priced at Rs 55.
Output:
---
{'product': 'Red Notebook', 'price': 55}
```

With a chat model the same example is usually sent as a pair of messages. The example input goes in a user message and the example output goes in an assistant message so the model sees it as an answer it already gave. This version uses the OpenAI Responses API and needs an OPENAI_API_KEY.

```python
import os

from openai import OpenAI

client = OpenAI()
MODEL = os.environ.get("OPENAI_MODEL", "gpt-5-mini")

messages = [
    {"role": "developer", "content": "Extract the product name and price in rupees. Reply with JSON only."},
    {"role": "user", "content": "The Blue Mug costs Rs 349."},
    {"role": "assistant", "content": '{"product": "Blue Mug", "price": 349}'},
    {"role": "user", "content": "The Red Notebook is priced at Rs 55."},
]

response = client.responses.create(model=MODEL, input=messages)
print(response.output_text)
```

### 7.2 Code explanation

- build_one_shot_prompt assembles an instruction one worked example and the real input the model should respond to.
- The example output demonstrates the exact expected structure. Here it is a small JSON object with two keys.
- parse_output checks the reply really is JSON with the expected keys. One example improves consistency but your code should still validate.
- The second program sends the same one-shot pattern as chat messages. The fake assistant turn is the example. response.output_text holds the model's reply.

### 7.3 Best coding practices

- Choose an example that is representative of typical real input not an unusual edge case.
- Keep the example concise since a long example adds tokens without necessarily improving results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain's PromptTemplate and ChatPromptTemplate in langchain_core.prompts for filling an example and the real input into one reusable prompt.
- Prompt evaluation tools covered later in this course for comparing zero-shot and one-shot results on the same test inputs.

### 8.2 Frameworks

LangChain's FewShotPromptTemplate and FewShotChatMessagePromptTemplate in langchain_core.prompts work with a list of examples. Pass a list with just one example and you get a one-shot prompt.

### 8.3 Tools

Prompt playgrounds let you quickly test whether adding one example actually improves results for a given task.

### 8.4 When to use each

Use one-shot prompting when zero-shot results are inconsistent but you want to keep the prompt short. Move to few-shot if one example alone is not enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A single example often resolves format ambiguity that a plain instruction leaves open.
- One-shot prompts stay short and cheap compared to prompts with many examples.

### 9.2 Drawbacks

- One example may not capture enough variation for genuinely complex or varied tasks.
- A poorly chosen example can bias the model toward that example's specific style even when it is not appropriate.

### 9.3 Trade-offs

One-shot prompting trades a small increase in prompt length for meaningfully better format consistency than zero-shot alone.

### 9.4 Common mistakes

- Choosing an atypical or overly complex example that does not represent common real input well.
- Assuming one example fully solves consistency when the task actually needs more variety covered next under few-shot prompting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reaches for one-shot prompting as a lightweight first fix when zero-shot alone produces inconsistent formatting.

### 10.2 Optimization techniques

Pick the single most representative typical example available rather than an edge case or unusually simple one.

### 10.3 Performance recommendations

Compare one-shot results against zero-shot results directly confirming the added example actually improves consistency before keeping it.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini prompt design guide recommends including examples in prompts and shows how they steer the format and phrasing of the response.

### 11.2 OpenAI

OpenAI's prompt engineering guide shows how to give the model example inputs and outputs inside the prompt so it follows the demonstrated pattern.

### 11.3 Meta

Meta's Llama prompting guide explains zero-shot and few-shot prompting and shows examples placed inside the prompt to set the format.

### 11.4 Anthropic

Anthropic's Claude documentation recommends giving examples (it calls this multishot prompting) and wrapping each one in tags such as  so the model can tell examples apart from instructions.

### 11.5 Amazon

Amazon Bedrock's prompt engineering guidelines describe adding example input and output pairs to a prompt to guide the format of the answer.

### 11.6 Microsoft

Microsoft's Azure OpenAI prompt engineering documentation names one-shot and few-shot learning directly and shows example pairs placed in the conversation before the real question.

### 11.7 Production architecture

A typical production architecture keeps a single well-tested example embedded in a prompt template whenever format consistency matters.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small data extraction tool that uses one-shot prompting to keep extracted output in a consistent predictable format.

### 12.2 Step-by-step implementation

1. Choose a task like extracting structured data from text.
2. Write a zero-shot version and test it for consistency.
3. Add one representative worked example and retest.
4. Compare the consistency of both versions.

### 12.3 Production-ready approach

A production-ready approach tests zero-shot first adds a single well-chosen example if needed and validates the improvement before deploying.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an outdated example that no longer matches the current expected output format after a downstream change.

### 13.2 Debugging techniques

When output format drifts unexpectedly check whether the embedded example itself needs to be updated to match new requirements.

### 13.3 Monitoring

Monitor output format consistency over time since a one-shot prompt can still drift if input patterns shift significantly.

### 13.4 Logging

Log the exact example used in each prompt version making it easy to trace format issues back to a specific example choice.

### 13.5 Security

Avoid using real sensitive data as the embedded example since it becomes part of every request sent to the model.

### 13.6 Cost optimization

Keep the worked example concise since it gets included in the token count of every single request using that template.

---

## 14. Summary

### 14.1 Key takeaways

- One-shot prompting adds exactly one worked example to anchor format and style.
- It works well when zero-shot alone produces inconsistent formatting without needing many examples.
- A well-chosen representative example matters more than a long or unusual one.

### 14.2 Important points to remember

- Pick a typical representative example not an edge case.
- Compare against zero-shot results to confirm the example actually helps.
- Watch for the model copying values from the example and always validate the output.
- The next lesson covers few-shot prompting which uses several examples instead of one.

### 14.3 Quick revision

One-shot prompting adds exactly one worked example to anchor a model's response format and style. It helps most when zero-shot alone is inconsistent. The model copies the example's shape so choose a typical one and validate the output. The next lesson covers few-shot prompting which uses several examples.

