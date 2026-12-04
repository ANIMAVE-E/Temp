# System Prompts vs User Prompts

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompts-vs-user-prompts

The previous lesson covered output format completing the four core parts of prompt anatomy. This lesson steps back to a related practical question: system prompts vs user prompts where these parts typically live in a real API call.

![A system prompt holding persistent rules alongside a user prompt holding the specific request each turn together shaping every response](../images/system-prompts-vs-user-prompts/1785878333747-84747271.png)

*This is exactly the relationship this lesson covers: a persistent system prompt working together with a varying user prompt on every turn.*

---

## 1. Introduction

### 1.1 What is it?

A system prompt sets persistent behavior and rules for a model while a user prompt carries the specific request for a given turn.

### 1.2 Why does it exist?

This distinction exists because most real applications need consistent behavior across many different user requests without repeating the same rules in every single message.

### 1.3 Why should you learn it?

Understanding this split is essential for building any real chat-based application since it determines where persistent instructions belong versus where specific requests belong.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store's standing policies like return rules apply to every customer interaction automatically. A specific customer's question that day is separate and different each time. System prompts work like the standing policy user prompts like the specific question.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team pasted the same tone and policy rules at the top of every user message. In a long chat every earlier message is sent again with each new request so those copies piled up in the history and wasted tokens. Small differences between copies also caused inconsistent replies. Moving the rules into one fixed system prompt fixed both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> System prompt design covered as an entire later module builds directly on this distinction focusing specifically on how to write effective system prompts.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| System prompt | Instructions from the developer that set the model behaviour for the whole conversation and are sent with every request |
| User prompt | The specific message or request sent for a given turn |
| Role | A label like system user or assistant marking who a message in an API call is from |
| Developer message | The name newer OpenAI models use for the system level message from the application developer |

### 3.2 Fundamental principles

Putting everything in one prompt mixes rules and requests together every single time. Separating system and user prompts sets rules once while requests vary per turn.

![Everything in one prompt mixing rules and requests together each time compared with system and user separated rules set once and requests varying per turn](../images/system-prompts-vs-user-prompts/1785878335695-433259733.png)

*This comparison shows exactly why separating persistent rules from specific requests is more efficient and consistent than repeating everything each time.*

### 3.3 Important components

- The system role setting persistent behaviour for the conversation.
- The user role carrying the specific request for each turn.
- The assistant role representing the model's own earlier replies in a multi turn conversation.
- The API is stateless. Your application must send the system prompt and the full history again on every request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Set persistent behavior in the system prompt.
> - Send the specific request as the user prompt.
> - The model combines both when generating a response.
> - This produces consistent behavior across many different user requests.

### 4.2 Internal processing

An LLM API does not remember earlier requests. On every turn your application sends the system prompt the earlier user and assistant messages and the new user message. The provider then joins them into one token sequence using a chat template with special tokens that mark where each role starts and ends. Models are trained to give the system part higher priority than user turns. This is why a rule like never promise a refund in the system prompt usually holds even when a user asks for one. It is a strong habit learned in training not a hard guarantee.

![Setting persistent behavior in the system prompt sending the specific request as the user prompt model combining both consistent behavior across many requests](../images/system-prompts-vs-user-prompts/1785878337245-663544991.png)

*This flow is exactly how a well-structured chat application maintains consistent behavior without repeating rules in every message.*

### 4.3 Data flow

A typical LLM API call uses a few roles: system setting persistent behaviour and rules user sending the specific request and assistant representing the model's earlier replies. Providers place the system prompt in slightly different spots. OpenAI Chat Completions takes it as the first message with role system or developer and the Responses API also accepts it as an instructions parameter. Anthropic's Messages API takes it as a separate top level system parameter. Google's Gemini API takes it as a system instruction setting. The idea is the same everywhere.

![Typical roles in an LLM API call including system setting persistent behavior and rules user sending the specific request and assistant representing prior responses](../images/system-prompts-vs-user-prompts/1785878339045-972873955.png)

*Recognizing these roles is exactly what you need to structure a real multi-turn conversation correctly with any LLM API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application sending a chat request keeps the system prompt fixed while the user prompt varies per turn. The model reads both together with the conversation history and returns a reply that follows the system rules.

![An application sending a chat completion request with a fixed system prompt and varying user prompt model combining both respecting system rules consistent on-policy response returned](../images/system-prompts-vs-user-prompts/1785878340667-684733867.png)

*This end-to-end view is exactly how a real production chat application structures every single request it sends.*

### 5.2 Component interaction

- The next lesson covers prompt lifecycle how a prompt moves from draft to production.
- This connects directly to output format and instruction covered earlier in this module since both commonly live in the system prompt for consistency.
- It also connects to system prompt design covered as an entire later module focusing specifically on writing effective system prompts.

### 5.3 Scalability considerations

Keeping persistent rules in a fixed system prompt scales efficiently since it avoids repeating the same instructions in every single user message.

### 5.4 Where it fits in production

Nearly every production chat application relies on this exact split with a carefully maintained system prompt and dynamically generated user messages.

---

## 6. Examples

### 6.1 Beginner example

The same system prompt stays in place while the user question changes.

```text
System: You are a friendly maths tutor for class 6 students. Use simple words.

Turn 1 user: What is a fraction?
Turn 2 user: Is 3/4 bigger than 2/3?
```

The tutor style and reading level come from the system prompt on both turns. The user never has to repeat them.

### 6.2 Intermediate example

The system prompt can also enforce format and tone while the user prompt carries only the customer question.

```text
System: You are a support agent for a broadband company.
Reply in at most three short sentences.
If the user asks about a refund say a human agent will call within 24 hours.

User: My internet has been down since morning and I want my money back.
```

The user message is short and changes every time. The length rule and the refund rule live in the system prompt so they apply to every customer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support chatbot keeps its brand tone escalation rules and safety guidelines in one carefully tested system prompt. Every customer message flows in as a user prompt. When the rules change the team edits only the system prompt and tests it again.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same conversation built in two provider styles. The system prompt stays fixed and the history plus the new question are sent on every turn.

```python
# Keeping one fixed system prompt while user messages change every turn
import json

SYSTEM_PROMPT = "You are a support assistant for an online bookstore. Answer in two sentences or fewer. Never promise a refund."

def openai_style_messages(history, user_message):
    return [{"role": "system", "content": SYSTEM_PROMPT}] + history + [{"role": "user", "content": user_message}]

def anthropic_style_request(history, user_message):
    return {"system": SYSTEM_PROMPT, "messages": history + [{"role": "user", "content": user_message}]}

if __name__ == "__main__":
    history = [
        {"role": "user", "content": "Where is my order 4417?"},
        {"role": "assistant", "content": "Order 4417 left our Delhi warehouse today. It should reach you in three days."},
    ]
    new_question = "Can I change the delivery address?"

    print("OpenAI Chat Completions style:")
    for message in openai_style_messages(history, new_question):
        print(f"  {message['role']:9} | {message['content']}")

    print("Anthropic Messages style:")
    print(json.dumps(anthropic_style_request(history, new_question), indent=2))

```

Running it prints:

```text
OpenAI Chat Completions style:
  system    | You are a support assistant for an online bookstore. Answer in two sentences or fewer. Never promise a refund.
  user      | Where is my order 4417?
  assistant | Order 4417 left our Delhi warehouse today. It should reach you in three days.
  user      | Can I change the delivery address?
Anthropic Messages style:
{
  "system": "You are a support assistant for an online bookstore. Answer in two sentences or fewer. Never promise a refund.",
  "messages": [
    {
      "role": "user",
      "content": "Where is my order 4417?"
    },
    {
      "role": "assistant",
      "content": "Order 4417 left our Delhi warehouse today. It should reach you in three days."
    },
    {
      "role": "user",
      "content": "Can I change the delivery address?"
    }
  ]
}
```

### 7.2 Code explanation

- SYSTEM_PROMPT holds the rules that must apply on every turn.
- openai_style_messages puts the system prompt first then the earlier turns then the new user message. This is the list Chat Completions expects.
- anthropic_style_request keeps the system prompt outside the messages list as a separate system field which is how Anthropic's Messages API works.
- No API is called here. The LLM APIs module later in this sub course shows how to send these payloads with the official SDKs.

### 7.3 Best coding practices

- Keep the system prompt fixed and well tested and change it deliberately rather than per request.
- Do not paste persistent rules into user messages. They pile up in the history on every later turn and drift out of sync with the system prompt.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI Anthropic and Google Gen AI SDKs covered later in this sub course. All support a system level instruction but each places it differently.
- LangChain's SystemMessage HumanMessage and AIMessage classes covered later which convert to the right shape for each provider.

### 8.2 Frameworks

Most chat-based frameworks and agent libraries covered later in this category build directly on this system and user prompt separation.

### 8.3 Tools

Prompt playgrounds provided by model vendors let you test system and user prompts together interactively.

### 8.4 When to use each

Put persistent rules tone and constraints in the system prompt. Put the specific varying request in the user prompt.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Separating system and user prompts avoids repeating persistent rules in every message.
- A well-tested system prompt gives consistent behavior across a huge range of different user requests.

### 9.2 Drawbacks

- A poorly written system prompt affects every single conversation making mistakes there especially costly.
- The system prompt is sent with every request so a very long one adds cost and delay to every turn.
- Models usually but not always follow the system prompt over the user and behaviour can differ between providers.

### 9.3 Trade-offs

Investing effort in a strong system prompt trades some upfront design work for consistent efficient behavior across every subsequent request.

### 9.4 Common mistakes

- Repeating persistent instructions inside every user message instead of the system prompt.
- Never testing the system prompt against a wide range of realistic user messages.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats the system prompt as a carefully reviewed versioned artifact since it shapes every single conversation.

### 10.2 Optimization techniques

Keep the system prompt focused and not overly long since it gets included in every single request and adds to cost accordingly.

### 10.3 Performance recommendations

Test system prompt changes against a broad range of realistic user messages before deploying them broadly.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API supports a dedicated system instruction field separate from user turns.

### 11.2 OpenAI

OpenAI's Chat Completions API uses system user and assistant roles and newer models also accept a developer role for the application's instructions. Its Responses API also takes an instructions parameter.

### 11.3 Meta

Meta's Llama chat models use a chat template with a system header so the same system and user split works when you run them yourself.

### 11.4 Anthropic

Anthropic's Messages API takes the system prompt as a separate top level system parameter rather than as a message in the list.

### 11.5 Amazon

Amazon's AI platform supports system and user role separation across its supported models.

### 11.6 Microsoft

Microsoft's Azure AI services follow the same system and user prompt structure for chat-based models.

### 11.7 Production architecture

A typical production architecture stores the system prompt centrally versioned and tested while user prompts flow through dynamically per request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small chat message builder that separates a fixed system prompt from varying user messages across a simulated conversation.

### 12.2 Step-by-step implementation

1. Write a system prompt defining persistent behavior and tone.
2. Write a function accepting different user messages.
3. Combine them into properly role-labeled message lists.
4. Test with several different user messages to confirm the system prompt stays consistent.

### 12.3 Production-ready approach

A production-ready approach maintains one carefully tested system prompt reused across every request with only the user message varying per turn.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is accidentally duplicating persistent instructions in both the system prompt and every user message wasting tokens.

### 13.2 Debugging techniques

When behavior seems inconsistent across users check whether persistent rules are actually living in the system prompt rather than scattered across user messages.

### 13.3 Monitoring

Monitor for behavior drift after any system prompt change since it affects every single conversation going forward.

### 13.4 Logging

Log the exact system prompt version used for each conversation making it possible to trace behavior issues back to a specific change.

### 13.5 Security

Never place secrets or sensitive internal logic directly in the system prompt without considering that it may be extractable through certain prompt attacks.

### 13.6 Cost optimization

Keep the system prompt concise since it is sent with every request. Providers such as OpenAI and Anthropic also offer prompt caching which makes a long unchanging system prompt cheaper on repeat calls. Prompt caching has its own lesson later in this sub course.

---

## 14. Summary

### 14.1 Key takeaways

- System prompts set persistent behavior once while user prompts carry the specific request each turn.
- This separation avoids repeating rules and keeps behavior consistent across many requests.
- Nearly every production chat application relies on this exact structure.

### 14.2 Important points to remember

- Keep persistent rules in the system prompt not repeated in user messages.
- Test system prompt changes broadly since they affect every conversation.
- The next lesson covers prompt lifecycle how a prompt moves from draft to production.

### 14.3 Quick revision

System prompts set persistent behavior once while user prompts carry the specific request each turn together shaping every response consistently. The next lesson covers prompt lifecycle how a prompt moves from draft to production.

