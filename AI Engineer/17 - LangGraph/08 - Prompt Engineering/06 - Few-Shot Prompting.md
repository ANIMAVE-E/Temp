# Few-Shot Prompting

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/few-shot-prompting-2

Every prompt built so far in this module relies only on written instructions that tell the model what to do. Few-shot prompting adds something different. It shows a handful of concrete input and output examples before the real question so the model picks up the exact pattern by demonstration and not only by description.

This matters for tasks where the output format or style or reasoning pattern is hard to describe precisely in words but easy to show with two or three clear examples. The idea comes from the GPT-3 paper Language Models are Few-Shot Learners which showed that large models can learn a task from examples placed inside the prompt with no training at all. This is called in-context learning.

![A few input-output examples shown before the real question the model following the demonstrated pattern](../images/few-shot-prompting-2/1786084837202-914986117.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team struggled to get a model to consistently format extracted data in a specific slightly unusual structure using written instructions alone. Adding two clear input-output examples showing exactly that format fixed the inconsistency immediately since the model could copy the demonstrated pattern directly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some output formats are hard to pin down in written instructions no matter how carefully you word them. A rule like keep it short and list pros and cons can be read in many ways. The model then returns a different shape on different calls and the code that parses the output breaks.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Few-shot prompting lets the model copy a pattern it can see. Two or three good examples often fix format drift that paragraphs of instructions could not. It needs no fine-tuning and you can change the examples any time.

---

## 2. Core Concepts

### 2.1 Zero-shot versus few-shot

Zero-shot prompting relies purely on instructions with no examples. Few-shot prompting adds a small number of concrete examples demonstrating the exact desired pattern.

### 2.2 Choosing good examples

Examples should look like the real inputs the model will see. They should cover every label or case the output can take. For a three-way sentiment task include at least one positive and one negative and one neutral example. If every example is positive the model is nudged toward answering positive.

### 2.3 How many examples is enough

Two to five well-chosen examples are often enough to set a clear pattern. More examples add tokens to every single call and the gain usually flattens out. Measure on a small test set before you add more.

### 2.4 Combining with everything else in this module

Few-shot examples fit inside a ChatPromptTemplate next to the system instructions and the dynamic input from earlier topics. For chat models the cleanest form is to send each example as a human message followed by an ai message. LangChain's FewShotChatMessagePromptTemplate builds those message pairs for you.

### 2.5 Order and balance of examples

Models give extra weight to the examples they see last. If the last two examples share the same label the model leans toward that label. Shuffle the order or rotate it and keep the labels balanced. Also keep the format of every example identical. One example with a trailing full stop and one without is enough to make the output inconsistent.

| Approach | Best Fit |
|---|---|
| Zero-shot | A genuinely simple task clearly describable in words |
| Few-shot | A specific format or pattern hard to describe precisely |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using few-shot prompting**
> 
> - Identify a task where the desired pattern is hard to describe precisely.
> - Choose two to five clear representative input-output examples.
> - Include them in the prompt before the actual question.
> - Test that the model reliably follows the demonstrated pattern on new inputs.

![Zero-shot relying purely on instructions versus few-shot showing the exact pattern wanted](../images/few-shot-prompting-2/1786084839152-950785061.png)

---

## 4. Architecture & System Design

### 4.1 Where the examples live

A few-shot prompt has three layers. The system message holds the instruction. The example messages come next as fixed human and ai pairs. The real user input comes last. In LangGraph the whole prompt is built inside one node and only the user input comes from state.

| Layer | Source | Changes per call |
|---|---|---|
| System instruction | Fixed text in code | No |
| Examples | Fixed list or an example selector | Only with a selector |
| User input | Graph state | Yes |

Keeping examples in a separate list makes them easy to version and test. You can swap the list without touching the node code.

---

## 5. Examples

### 5.1 A simple example

A chat-style few-shot prompt with three examples for sentiment classification. Each example becomes a human message and an ai reply so the model sees exactly what a correct answer looks like. This code only builds and prints the messages so it runs without an API key.

```python
from langchain_core.prompts import ChatPromptTemplate, FewShotChatMessagePromptTemplate

examples = [
    {"text": "Delivery came a day early and the packing was great", "label": "positive"},
    {"text": "The charger stopped working within a week", "label": "negative"},
    {"text": "It does the job and nothing more", "label": "neutral"},
]

example_prompt = ChatPromptTemplate.from_messages([
    ("human", "{text}"),
    ("ai", "{label}"),
])

few_shot = FewShotChatMessagePromptTemplate(
    examples=examples,
    example_prompt=example_prompt,
)

prompt = ChatPromptTemplate.from_messages([
    ("system", "Classify the sentiment of a customer review. Reply with one word: positive, negative or neutral."),
    few_shot,
    ("human", "{text}"),
])

messages = prompt.format_messages(text="Decent value for the price, would buy again")
for m in messages:
    print(f"{m.type}: {m.content}")

```

```text
system: Classify the sentiment of a customer review. Reply with one word: positive, negative or neutral.
human: Delivery came a day early and the packing was great
ai: positive
human: The charger stopped working within a week
ai: negative
human: It does the job and nothing more
ai: neutral
human: Decent value for the price, would buy again
```

The model receives a short conversation where every earlier answer is a single lower case word. That is a much stronger signal than the instruction alone.

### 5.2 A slightly bigger example

Section 6 places a few-shot prompt inside a LangGraph node. To compare it with zero-shot run the same node twice on ten test reviews. Use the examples once and leave them out once. Then count how many replies are exactly one of the three allowed labels. That simple count tells you whether the examples are worth their extra tokens.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A shopping catalogue team receives product descriptions from many sellers in different styles. Written rules alone gave uneven fields. Three examples that each turn a messy description into the same brand, colour and size layout gave far more consistent output. When a new product category appeared they added one example for it without touching the instructions.

---

## 6. Code Implementation

A few-shot prompt demonstrating a consistent sentiment classification format through two examples.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

FEW_SHOT_EXAMPLES = """Text: "This product exceeded my expectations!"
Sentiment: positive

Text: "Completely broken on arrival, very disappointed."
Sentiment: negative

Text: "It works fine, nothing special."
Sentiment: neutral"""

class State(TypedDict):
    text: str
    sentiment: str

def classify_sentiment(state: State) -> dict:
    prompt = f"{FEW_SHOT_EXAMPLES}\n\nText: \"{state['text']}\"\nSentiment:"
    response = model.invoke(prompt)
    return {"sentiment": response.content.strip().lower()}

builder = StateGraph(State)
builder.add_node("classify_sentiment", classify_sentiment)
builder.add_edge(START, "classify_sentiment")
builder.add_edge("classify_sentiment", END)

graph = builder.compile()
result = graph.invoke({"text": "Decent value for the price, would buy again", "sentiment": ""})
print(result["sentiment"])
```

---

## 7. Libraries & Ecosystem

- ChatPromptTemplate from earlier in this module for placing examples next to system instructions and dynamic content.
- FewShotChatMessagePromptTemplate in langchain_core.prompts which turns a list of example dicts into human and ai message pairs for chat models.
- FewShotPromptTemplate in langchain_core.prompts for plain text prompts.
- Example selectors in langchain_core.example_selectors such as SemanticSimilarityExampleSelector which picks the examples most similar to the current input from a larger pool.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Often more reliable than written instructions alone for a specific hard-to-describe pattern.
- Easy to demonstrate output format directly rather than describing it abstractly.
- Works well combined with everything else covered in this module templates dynamic content system prompts.

### 8.2 Limitations

- Adds length to every prompt increasing token cost on every single call.
- Poorly chosen or unrepresentative examples can teach the wrong pattern just as easily as a good one teaches the right pattern.

### 8.3 Alternatives to consider

When output must match an exact data shape and not just a demonstrated style use Structured Prompts which is the next and final topic in this module. Module 19 Structured Output then covers schema-enforced output with with_structured_output.

---

## 9. Best Practices

- Choose examples that are genuinely representative of real task variation not just the easiest cases.
- Keep the number of examples reasonable two to five is often enough more adds cost without proportional benefit.
- Test the few-shot prompt against genuinely new inputs not just cases resembling the examples too closely.

---

## 10. Real Company Usage

The GPT-3 paper by Brown and others in 2020 introduced the terms zero-shot and few-shot for prompts and showed that adding examples to the prompt raised accuracy on many tasks.

Anthropic's prompt engineering docs recommend multishot prompting with about three to five varied examples wrapped in example tags. OpenAI's prompt guides also suggest showing examples when a format is hard to describe.

In real systems teams keep a versioned set of examples for important prompts and review changes to it like code. Many also pick examples at runtime based on the input which is the dynamic prompts idea from earlier in this module.

---

## 11. Hands-on Project

Here is a working graph using few-shot examples to guide a consistent specific output format for extracting structured data from text.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

FEW_SHOT_EXAMPLES = """Review: "Great laptop, fast and lightweight, battery lasts all day"
Output: pros=fast,lightweight,good battery | cons=none mentioned

Review: "Screen is nice but it overheats and the fan is loud"
Output: pros=nice screen | cons=overheats,loud fan"""

class State(TypedDict):
    review: str
    extracted: str

def extract_pros_cons(state: State) -> dict:
    prompt = f"{FEW_SHOT_EXAMPLES}\n\nReview: \"{state['review']}\"\nOutput:"
    response = model.invoke(prompt)
    return {"extracted": response.content.strip()}

builder = StateGraph(State)
builder.add_node("extract_pros_cons", extract_pros_cons)
builder.add_edge(START, "extract_pros_cons")
builder.add_edge("extract_pros_cons", END)

graph = builder.compile()
result = graph.invoke({
    "review": "Comfortable keyboard and great value, but the speakers are weak",
    "extracted": "",
})
print(result["extracted"])
```

Run this script and check the printed output. The model should follow the pros=...|cons=... format shown in the two examples even though the prompt never describes that format in words. If it drifts add a short instruction line and a third example that covers a review with no cons.

---

## 12. Production Tips & Debugging

- If output format stays inconsistent despite few-shot examples check whether the examples themselves are genuinely consistent with each other.
- Test with inputs that differ meaningfully from the examples confirming the pattern generalizes rather than just memorizing surface similarity.
- Track token cost added by examples weighing it against the reliability improvement for genuinely high-volume use cases.

> **Common mistake**
> 
> Using examples that are too similar to each other or too narrow in scope teaching the model an overly specific pattern that fails to generalize to the real variety of inputs it will actually encounter in production.

---

## 13. Summary

Few-shot prompting demonstrates a desired pattern through concrete input-output examples often more reliable than written instructions alone for hard-to-describe formats.

- Choose two to five genuinely representative examples testing against new varied inputs.
- It combines naturally with templates dynamic prompts and system prompts from earlier in this module.
- The final topic in this module Structured Prompts covers more rigorous approaches for reliably matching a specific data shape.

