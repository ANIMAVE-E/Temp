# Few-Shot Prompting

*AI Engineer › RAG & Vector Search › Prompt Engineering for RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/few-shot-prompting

The previous lesson covered one-shot prompting where a single worked example anchors the model's answer. This lesson covers few-shot prompting: showing the model a small number of examples so it can pick up a pattern that one example cannot fully show.

![Example input output pairs included directly in the prompt guiding the model's style and format](../images/few-shot-prompting/1785845136692-186265997.png)

*This is exactly what few-shot prompting does: it shows the model examples directly in the prompt to guide its response.*

---

## 1. Introduction

### 1.1 What is it?

Few-shot prompting shows a language model a small number of example input and output pairs (usually two to five) before the real input. The examples demonstrate the expected format style and decision rules.

Shot means example. Zero-shot uses none and one-shot uses one. Few-shot uses several. The model does not retrain on these examples. It reads them as part of the prompt for that single request and follows the pattern. This is called in-context learning and it was made famous by the 2020 GPT-3 paper titled Language Models are Few-Shot Learners.

### 1.2 Why does it exist?

Few-shot prompting exists because showing concrete examples is often more effective than describing a desired format in words. One example shows the format. Several examples also show the range: what changes between inputs and what stays the same. That matters for tasks such as classification where the model must see each possible label at least once.

### 1.3 Why should you learn it?

Few-shot prompting is one of the simplest and most widely used ways to improve consistency in any LLM application. It is used for classification extraction rewriting and answer formatting. You will reuse it in almost every later topic including RAG prompts and agent tool descriptions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Showing a new employee two or three completed examples of a report often teaches the expected format faster than a long written style guide alone. Few-shot prompting teaches a language model in this same example-driven way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model's answers vary inconsistently in format and structure even with clear written instructions. Few-shot prompting solves this by showing a couple of concrete example answers demonstrating exactly the expected format.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Some patterns are hard to describe in words. Where exactly does billing end and bug begin? How short is short? A few well-chosen examples answer these questions directly. When one example from the previous lesson leaves the model guessing about the other cases few-shot examples fill the gap.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Few-shot prompting | Showing a model a small number of example question-answer pairs before the real question |
| Zero-shot prompting | Prompting a model with only instructions no examples |
| In-context learning | A model adapting its behavior based on examples shown within the prompt itself |

### 3.2 Fundamental principles

Every example pair follows the same layout: an input line then an output line. The real input comes last in exactly the same layout with the output left empty. The model continues the pattern it has seen two or three times.

Research such as Min et al. (2022) found that the format of the examples and the set of possible labels they show influence the model strongly. So consistent formatting and covering every label usually matter more than adding many examples.

![Example Question 1 with Example Answer 1 in correct format and Example Question 2 with Example Answer 2 in correct format helping the model learn the pattern](../images/few-shot-prompting/1785793482252-804801279.png)

*This pattern demonstration is exactly what few-shot prompting relies on teaching format through concrete examples rather than abstract description alone.*

### 3.3 Important components

- A small set of example question-answer pairs demonstrating the desired format.
- The real question placed after these examples in the prompt.
- Consistent formatting across all examples reinforcing exactly one clear pattern.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a small number of representative example questions relevant to the application.
> - Write high-quality correctly formatted example answers for each.
> - Place these example pairs in the prompt before the real question.
> - Let the model use these examples as a pattern for answering the real question.

### 4.2 Internal processing

Zero-shot prompting uses only instructions. Few-shot prompting places a few examples before the real input. The model reads them as one long sequence and predicts the next tokens so that they fit the repeated pattern.

Two side effects are worth knowing. The model gives extra weight to the last example it saw (recency bias) and it can lean towards whichever label appears most often in the examples (majority label bias). So shuffle or balance the examples and do not put every example of one label at the end.

![Prompting approach including zero-shot no examples only instructions and few-shot a few examples shown before the real question](../images/few-shot-prompting/1785793483871-591309308.png)

*This distinction places few-shot prompting clearly relative to the simpler zero-shot approach used in earlier lessons of this module.*

### 4.3 Data flow

Your application keeps a fixed list of examples. For each request it builds the prompt as instruction then examples then the real input. With chat models each example becomes a user message followed by an assistant message. The model's reply is parsed and checked.

No examples shown often leads to inconsistent answer format. A few examples shown leads to consistent predictable answer format.

![No examples shown leading to inconsistent answer format and few examples shown leading to consistent predictable answer format](../images/few-shot-prompting/1785793485286-573585367.png)

*This consistency improvement is exactly the practical benefit that makes few-shot prompting worth its added token cost.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

More examples generally give a stronger pattern signal but also cost more tokens. After a point extra examples stop helping while the cost keeps rising on every request.

![More examples giving a stronger pattern signal but more token cost](../images/few-shot-prompting/1785793486687-930407395.png)

*This trade-off is exactly what needs tuning when deciding how many few-shot examples to include in a given application.*

### 5.2 Component interaction

- Few-shot prompting extends one-shot prompting from the previous lesson by adding more examples to show variety.
- The next lesson covers role prompting which can be combined with examples. A role sets who is answering and the examples set what the answer looks like.
- Chain of thought in the next module can be combined with few-shot examples that also show step by step reasoning.

### 5.3 Scalability considerations

Each additional example adds token cost to every single request so the number of examples should be chosen carefully at scale.

### 5.4 Where it fits in production

Few-shot prompting fits production tasks that need very consistent output such as ticket routing label extraction and fixed answer templates. Later in this course you will also see it inside RAG prompts to fix the citation style of answers.

---

## 6. Examples

### 6.1 Beginner example

Classify customer messages by sentiment using three examples with one for each label.

```text
Classify the sentiment as positive, negative or neutral.

Message: Delivery was super fast, thank you!
Sentiment: positive

Message: The charger stopped working in two days.
Sentiment: negative

Message: I received the parcel today.
Sentiment: neutral

Message: Customer care solved my issue in five minutes.
Sentiment:
```

Each label appears once so the model knows all three are allowed and knows to reply with a single lowercase word.

### 6.2 Intermediate example

Measure how consistency changes as you go from zero to one to three examples. Take 30 real messages and run each prompt version on them. Count how many replies are exactly one of the allowed labels. Zero-shot replies often add extra words such as "The sentiment is positive." One-shot fixes the format but may never produce the label it did not see. Three balanced examples usually give the cleanest results.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support desk routes thousands of tickets a day. Its prompt holds a fixed balanced set of examples covering every queue. The examples are versioned like code and the team reruns a labelled test set before changing any of them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable program that builds the same few-shot prompt in two forms: as one block of text and as chat messages. It needs no API key.

```python
EXAMPLES = [
    {"text": "Payment failed but money was debited from my account.", "label": "billing"},
    {"text": "The app crashes when I open my order history.", "label": "bug"},
    {"text": "Can you add a dark mode to the app?", "label": "feature_request"},
]

INSTRUCTION = "Classify each support ticket as billing, bug or feature_request. Reply with the label only."


def build_few_shot_prompt(examples, ticket):
    parts = [INSTRUCTION, ""]
    for ex in examples:
        parts.append(f"Ticket: {ex['text']}")
        parts.append(f"Label: {ex['label']}")
        parts.append("")
    parts.append(f"Ticket: {ticket}")
    parts.append("Label:")
    return "\n".join(parts)


def build_few_shot_messages(examples, ticket):
    messages = [{"role": "developer", "content": INSTRUCTION}]
    for ex in examples:
        messages.append({"role": "user", "content": ex["text"]})
        messages.append({"role": "assistant", "content": ex["label"]})
    messages.append({"role": "user", "content": ticket})
    return messages


if __name__ == "__main__":
    ticket = "I was charged twice for the same order."
    print(build_few_shot_prompt(EXAMPLES, ticket))
    print("---")
    messages = build_few_shot_messages(EXAMPLES, ticket)
    print(len(messages), "messages:", [m["role"] for m in messages])
```

Output:

```text
Classify each support ticket as billing, bug or feature_request. Reply with the label only.

Ticket: Payment failed but money was debited from my account.
Label: billing

Ticket: The app crashes when I open my order history.
Label: bug

Ticket: Can you add a dark mode to the app?
Label: feature_request

Ticket: I was charged twice for the same order.
Label:
---
8 messages: ['developer', 'user', 'assistant', 'user', 'assistant', 'user', 'assistant', 'user']
```

LangChain has a ready-made class for the chat form. FewShotChatMessagePromptTemplate turns each example into a human message and an AI message.

```python
from langchain_core.prompts import ChatPromptTemplate, FewShotChatMessagePromptTemplate

examples = [
    {"text": "Payment failed but money was debited from my account.", "label": "billing"},
    {"text": "The app crashes when I open my order history.", "label": "bug"},
]

example_prompt = ChatPromptTemplate.from_messages([("human", "{text}"), ("ai", "{label}")])
few_shot = FewShotChatMessagePromptTemplate(examples=examples, example_prompt=example_prompt)

prompt = ChatPromptTemplate.from_messages([
    ("system", "Classify each support ticket as billing, bug or feature_request. Reply with the label only."),
    few_shot,
    ("human", "{ticket}"),
])

for message in prompt.invoke({"ticket": "Please add UPI autopay."}).to_messages():
    print(f"{message.type}: {message.content}")
```

Output:

```text
system: Classify each support ticket as billing, bug or feature_request. Reply with the label only.
human: Payment failed but money was debited from my account.
ai: billing
human: The app crashes when I open my order history.
ai: bug
human: Please add UPI autopay.
```

### 7.2 Code explanation

- EXAMPLES holds one example for each label so the model sees the full label set.
- build_few_shot_prompt writes every example in the same Ticket then Label layout and ends with an empty Label for the real ticket.
- build_few_shot_messages sends each example as a user turn and an assistant turn. This is the usual form for chat APIs such as the OpenAI Responses API.
- The LangChain version does the same with FewShotChatMessagePromptTemplate from langchain_core.prompts.

### 7.3 Best coding practices

- Choose examples that are representative of typical real questions the system will face.
- Keep the number of examples small typically two to five balancing pattern strength against token cost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain: FewShotPromptTemplate and FewShotChatMessagePromptTemplate in langchain_core.prompts plus example selectors that pick the most relevant examples per input.
- LlamaIndex: prompt templates that accept example strings and functions to fill them per request.

### 8.2 Frameworks

Most prompt frameworks support few-shot prompting. Example selectors are worth knowing: instead of always sending the same examples they pick the examples most similar to the current input using embeddings. You will meet embeddings properly later in this course.

### 8.3 Tools

Prompt testing tools help identify how many and which specific examples produce the most consistent results.

### 8.4 When to use each

Use few-shot prompting when consistent formatting matters and instructions alone have not achieved sufficiently reliable results.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves answer format consistency more reliably than instructions alone.
- Can demonstrate nuanced expectations like citation style that are hard to fully describe in words.

### 9.2 Drawbacks

- Adds token cost to every request since examples must be included each time.
- Poorly chosen examples can accidentally teach the wrong pattern.

### 9.3 Trade-offs

More examples generally strengthen the pattern but increase token cost. Fewer examples reduce cost but provide a weaker signal.

### 9.4 Common mistakes

- Using inconsistent formatting across the example answers themselves confusing the intended pattern.
- Including too many examples adding unnecessary token cost without meaningful additional benefit.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses two to five carefully chosen consistently formatted examples for most few-shot prompting needs.

### 10.2 Optimization techniques

Select examples that closely represent the range of typical real questions the system will actually face.

### 10.3 Performance recommendations

Test different example sets and counts empirically measuring their effect on format consistency and answer quality.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini prompt design guide recommends always including a few examples in prompts and advises keeping their format consistent.

### 11.2 OpenAI

OpenAI's prompt engineering guide describes few-shot learning and shows example inputs and outputs placed in the messages before the real request.

### 11.3 Meta

Meta's Llama prompting guide explains zero-shot and few-shot prompting with worked examples.

### 11.4 Anthropic

Anthropic's Claude documentation recommends three to five diverse examples (it calls this multishot prompting) wrapped in  tags.

### 11.5 Amazon

Amazon Bedrock's prompt engineering guidelines include few-shot examples as a standard technique for guiding output format.

### 11.6 Microsoft

Microsoft's Azure OpenAI prompt engineering documentation describes few-shot learning with example pairs placed in the conversation.

### 11.7 Production architecture

A typical production RAG system uses a small carefully chosen set of few-shot examples to reinforce consistent expected answer formatting.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a few-shot prompting system and measure its effect on answer format consistency.

### 12.2 Step-by-step implementation

1. Write two or three example question-answer pairs demonstrating a consistent expected format.
2. Test a set of real questions with zero-shot prompting first.
3. Test the same questions with few-shot prompting using the example pairs.
4. Compare answer format consistency between the two approaches.

### 12.3 Production-ready approach

A production-ready approach maintains a well-tested versioned set of few-shot examples iterating on them based on evaluation results over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using inconsistently formatted examples accidentally teaching the model a confused or unclear pattern.

### 13.2 Debugging techniques

If answer format is still inconsistent after adding few-shot examples check whether the examples themselves are formatted consistently.

### 13.3 Monitoring

Monitor answer format consistency in production catching cases where the model drifts away from the demonstrated pattern.

### 13.4 Logging

Log which few-shot example set version was used for each request making format-related debugging easier.

### 13.5 Security

Ensure few-shot examples do not inadvertently include sensitive or inappropriate content that could leak into generated answers.

### 13.6 Cost optimization

Keep the number of few-shot examples as small as possible while still achieving reliable consistent formatting.

---

## 14. Summary

### 14.1 Key takeaways

- Few-shot prompting shows example question-answer pairs to guide a model's expected format.
- It improves answer consistency more reliably than instructions alone in many cases.
- It adds token cost so the number of examples should be chosen thoughtfully.

### 14.2 Important points to remember

- Keep examples consistently formatted reinforcing exactly one clear pattern.
- Cover every label and mix their order to avoid recency and majority label bias.
- Choose representative examples covering typical real inputs.
- The next lesson covers role prompting where you tell the model who it should act as.

### 14.3 Quick revision

Few-shot prompting shows a model a small number of consistently formatted example pairs before the real input. It shows the range of a task that one example cannot. Balance the labels keep the format identical and keep the count small to control token cost. The next lesson covers role prompting.

