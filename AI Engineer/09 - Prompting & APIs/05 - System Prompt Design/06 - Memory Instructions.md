# Memory Instructions

*AI Engineer › Prompting & APIs › System Prompt Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/memory-instructions

The previous lesson covered role definition. It sets what an assistant does. This lesson covers memory instructions. They are the rules for what an assistant should carry forward within a chat and across sessions. They also say what it must never keep or repeat.

![Unclear rules about what gets remembered given explicit memory instructions defined resulting in predictable behavior around what persists across turns](../images/memory-instructions/1785882132552-265901026.png)

*This is exactly what memory instructions provide: turning unclear implicit memory behavior into predictable deliberately defined rules.*

---

## 1. Introduction

### 1.1 What is it?

Memory instructions are rules in the system prompt about how the assistant uses remembered information. They say which facts to use for personalisation and how to treat earlier messages. They also say what must never be repeated and how to respond when a user asks it to forget something.

There is one key fact to understand first. A language model has no memory of its own between API calls. Every call is stateless. The model only "remembers" what your code sends again in the messages list. That includes earlier turns of the chat and any saved facts you inject. So memory has two halves. Your code decides what is stored and sent. Memory instructions in the prompt decide how the model uses what it receives.

### 1.2 Why does it exist?

Without clear rules the model uses whatever happens to be in its context. It may repeat a card number the user typed ten turns ago. It may forget a preference that was trimmed from history or bring up a personal detail at an awkward moment. Memory instructions together with code rules make this behaviour deliberate and predictable.

### 1.3 Why should you learn it?

Memory directly affects user experience and cost and privacy. Good memory makes an assistant feel personal. Bad memory either annoys users by forgetting everything or worries them by remembering too much. Under India's Digital Personal Data Protection Act 2023 and similar laws you also need to know what personal data you store and why.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good customer service representative remembers relevant details from earlier in the same call but does not carry over unrelated details from a completely different customer's previous call. Memory instructions define that same kind of appropriate bounded memory for an assistant.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A payments app's assistant kept the whole chat history in every call. A user typed their PAN number early in a chat. Later the assistant repeated it in a summary that the user then screenshotted and shared. The team made three changes. Code now masks identity numbers before storing a turn. Only the last few turns are sent. The system prompt says identity numbers must never be repeated.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every multi turn chat depends on some notion of what carries forward between turns. Memory instructions and memory code together make that behaviour a design decision instead of an accident.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Stateless model | A model that keeps nothing between API calls. Your code must resend anything it should remember |
| Memory instructions | Rules in the system prompt for how to use and not use remembered information |
| Session memory | Earlier turns of the current chat that your code sends again with each call |
| Cross-session memory | Facts saved by your app in a database and injected into future chats |
| History trimming | Sending only the last few turns to control tokens and old details |
| Redaction | Masking sensitive values such as PAN or Aadhaar numbers before storing them |

### 3.2 Fundamental principles

Enforce in code and guide in the prompt. Anything that must never be stored should be removed by code before it is saved. A prompt rule alone is not enough. The prompt rules then guide how the model uses what is left. For example it can use saved preferences quietly or treat a forgotten fact as gone.

Remember less by default. Every remembered turn costs tokens on every call and is one more thing that can leak. Keep only what clearly helps the user.

![No memory instructions leaving it unclear what carries forward or gets dropped compared with explicit memory instructions giving clear rules for what persists](../images/memory-instructions/1785882134347-845926790.png)

*This comparison shows exactly why leaving memory behavior implicit risks both a confusing user experience and real privacy concerns.*

### 3.3 Important components

- Session rules: how many recent turns to send and how to use them for follow up questions.
- Cross-session rules: which facts may be saved such as language or city and which may not.
- Exclusions: categories that are masked by code and never repeated by the model.
- Forget handling: what happens when a user asks the assistant to forget something.
- Written memory instructions in the system prompt that match the code rules.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide which facts are worth saving across sessions and list them as an allow list.
> - Decide what must never be stored and write code to mask it before saving.
> - Choose how many recent turns to resend in each call.
> - Write memory instructions in the system prompt that match these rules.
> - On each request build the messages from the system prompt and saved facts and trimmed history.
> - Test with long multi turn chats that include sensitive data and forget requests.

### 4.2 Internal processing

On every call your code rebuilds the full context. It puts the system prompt with the memory rules first. Saved preferences come next inside tags and then the recent turns and the new question. The model reads all of it fresh. It has no other memory. That is why trimming and redaction in code are reliable. Something that is not sent cannot be repeated.

![Deciding what should persist across turns deciding what should never be remembered writing both rules into system instructions assistant handling memory predictably and safely](../images/memory-instructions/1785882136385-494211064.png)

*This flow is exactly the deliberate process behind giving an assistant clear tested rules for how it handles memory.*

### 4.3 Data flow

Three kinds of rules work together. The first is what to use within one conversation. The second is what to save across sessions. The third is what should never be stored or recalled at all.

![Types of memory rules to consider including what to remember within a single conversation what to remember across separate sessions and what should never be stored or recalled](../images/memory-instructions/1785882138248-571704770.png)

*Considering all three of these together is exactly what produces genuinely thoughtful complete memory instructions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application managing a multi-turn conversation uses memory instructions to define what persists and what does not. Conversation history or an external memory store follows those rules and the user experiences predictable appropriate memory behavior.

![An application managing a multi-turn conversation memory instructions defining what persists and what does not conversation history or external memory store following those rules user experiencing predictable memory behavior](../images/memory-instructions/1785882140136-971553693.png)

*This end-to-end view is exactly how memory instructions connect a system design decision to real predictable user-facing behavior.*

### 5.2 Component interaction

- It continues role definition from the previous lesson. Role is what the assistant does and memory rules are what it may remember while doing it.
- Saved facts reach the model through context injection from earlier in this module.
- History size is limited by the context window. You met this in the Introduction to Prompt Engineering module.
- The next lesson covers safety instructions. They are explicit rules for avoiding harmful or inappropriate behaviour.

### 5.3 Scalability considerations

Session memory only needs the chat history that you already store. Cross-session memory needs a database keyed by user and rules for expiry and deletion. Long term memory based on search over past chats needs more infrastructure. You will build that in the agent memory lessons later in the course.

### 5.4 Where it fits in production

Memory rules sit in the backend chat service and in your privacy policy. The code that stores turns and preferences must follow the same rules the prompt describes. Legal or privacy teams usually review which fields may be saved.

---

## 6. Examples

### 6.1 Beginner example

Keep only the last few messages of a chat so old details drop out and token use stays steady.

```python
history = ["m1", "m2", "m3", "m4", "m5", "m6"]
MAX_TURNS = 4
print(history[-MAX_TURNS:])

```

Output:

```text
['m3', 'm4', 'm5', 'm6']
```

### 6.2 Intermediate example

Mask PAN and Aadhaar numbers before a turn is saved. Then add a prompt rule that the assistant must never repeat identity numbers. Code removes the data and the prompt covers anything code missed. The complete implementation below combines this with saved preferences and a forget action.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ChatGPT's memory feature saves selected facts across chats. Users can view and delete saved memories or turn memory off. They can also use a temporary chat that is not saved to memory. This shows the full pattern. Code controls what is saved and users can see and erase it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It keeps trimmed and redacted session history and an allow list of saved preferences. It supports a forget action and builds the final messages with memory instructions.

```python
import re

MEMORY_INSTRUCTIONS = """Memory rules:
- Use the facts in <saved_preferences> to personalise replies. Do not list them back unless asked.
- Use earlier messages in this chat to understand follow up questions.
- Never repeat identity numbers, card numbers or health details back to the user.
- If the user says "forget that" stop using that fact and confirm in one line."""

PAN_PATTERN = re.compile(r"\b[A-Z]{5}\d{4}[A-Z]\b")
AADHAAR_PATTERN = re.compile(r"\b\d{4}\s?\d{4}\s?\d{4}\b")
ALLOWED_PREFERENCES = {"language", "city", "diet"}
MAX_TURNS = 4


def redact(text):
    text = PAN_PATTERN.sub("[PAN]", text)
    return AADHAAR_PATTERN.sub("[AADHAAR]", text)


class Memory:
    def __init__(self):
        self.history = []
        self.preferences = {}

    def add_turn(self, role, text):
        self.history.append({"role": role, "content": redact(text)})
        self.history = self.history[-MAX_TURNS:]

    def save_preference(self, key, value):
        if key in ALLOWED_PREFERENCES:
            self.preferences[key] = value

    def forget(self, key):
        self.preferences.pop(key, None)

    def build_messages(self, base_prompt, new_question):
        prefs = "\n".join(f"{k}: {v}" for k, v in self.preferences.items())
        system = f"{base_prompt}\n\n{MEMORY_INSTRUCTIONS}\n\n<saved_preferences>\n{prefs}\n</saved_preferences>"
        return [{"role": "system", "content": system}, *self.history, {"role": "user", "content": new_question}]


memory = Memory()
memory.save_preference("city", "Indore")
memory.save_preference("diet", "vegetarian")
memory.save_preference("salary", "18 LPA")
memory.add_turn("user", "Hi")
memory.add_turn("assistant", "Hello! How can I help?")
memory.add_turn("user", "My PAN is ABCDE1234F, can you check my refund?")
memory.add_turn("assistant", "Your refund was issued on 2 March.")
memory.add_turn("user", "Suggest a dinner place near me")
memory.add_turn("assistant", "Try a thali place in Vijay Nagar.")
memory.forget("diet")

messages = memory.build_messages("You are a helpful assistant for a payments app.", "And open late?")
for m in messages:
    print(m["role"].upper(), "|", m["content"])
    print("---")

```

Output:

```text
SYSTEM | You are a helpful assistant for a payments app.

Memory rules:
- Use the facts in <saved_preferences> to personalise replies. Do not list them back unless asked.
- Use earlier messages in this chat to understand follow up questions.
- Never repeat identity numbers, card numbers or health details back to the user.
- If the user says "forget that" stop using that fact and confirm in one line.

<saved_preferences>
city: Indore
</saved_preferences>
---
USER | My PAN is [PAN], can you check my refund?
---
ASSISTANT | Your refund was issued on 2 March.
---
USER | Suggest a dinner place near me
---
ASSISTANT | Try a thali place in Vijay Nagar.
---
USER | And open late?
---
```

### 7.2 Code explanation

- MEMORY_INSTRUCTIONS are the prompt side rules. They say how to use saved facts and history and what never to repeat.
- redact masks PAN and Aadhaar style numbers before a turn is stored. So the raw value never reaches the model again.
- add_turn keeps only the last MAX_TURNS messages. The first greeting pair was dropped from the output.
- save_preference only accepts keys in ALLOWED_PREFERENCES. So salary was silently ignored.
- forget removed diet. So only city appears in saved_preferences.
- build_messages assembles the system prompt with memory rules and preferences. Then come the trimmed history and the new question.

### 7.3 Best coding practices

- Enforce exclusions in code before storage. Use the prompt only as a second layer.
- Use an allow list for saved facts rather than a block list.
- Trim history by turns or by a token budget.
- Give users a way to view and delete what is saved.
- Test memory with long chats and not only single turns.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph checkpointers such as InMemorySaver keep per thread chat state. Its store such as InMemoryStore keeps facts across threads.
- LangChain 1.x moved the old ConversationBufferMemory style classes into the langchain_classic package. New code usually uses LangGraph for memory.
- Vector databases such as Chroma or FAISS power search based long term memory. They are covered in the RAG modules.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK provide session objects that store and resend history for you. The same rules still apply. Decide what is stored and trimmed and redacted.

### 8.3 Tools

PII detection tools such as Microsoft Presidio can find and mask personal data in text before you store it. They are more thorough than a few regex patterns.

### 8.4 When to use each

Define explicit memory instructions for any assistant handling multi-turn conversations especially where sensitive information might come up.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Explicit memory rules produce predictable testable assistant behavior around what carries forward.
- They provide a clear mechanism for aligning assistant behavior with privacy requirements.

### 9.2 Drawbacks

- Implementing genuine cross-session memory requires meaningful additional infrastructure.
- Overly restrictive memory rules can make a conversation feel repetitive or frustrating for users.

### 9.3 Trade-offs

Well-defined memory instructions trade some added design and infrastructure complexity for predictable privacy-aligned assistant behavior.

### 9.4 Common mistakes

- Relying only on prompt instructions to exclude sensitive data from memory without enforcing it programmatically.
- Leaving memory behavior entirely implicit letting the assistant's handling of it vary unpredictably.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines memory rules explicitly and enforces sensitive exclusions programmatically not just through prompt instructions alone.

### 10.2 Optimization techniques

Balance memory against the context window from the Introduction to Prompt Engineering module. Every retained turn adds tokens to every later call. For long chats summarise older turns into a few lines instead of sending them all.

### 10.3 Performance recommendations

Test memory behavior explicitly across realistic multi-turn conversations including ones involving sensitive topics.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini app can remember details and past chats when the user allows it. Users can review and delete them in their settings.

### 11.2 OpenAI

OpenAI documents ChatGPT memory publicly. It covers saved memories and chat history reference and controls to view or delete or turn them off.

### 11.3 Meta

Meta AI can remember details users share in chats on some apps. Meta documents controls for users to review and delete them.

### 11.4 Anthropic

Anthropic added a memory feature to Claude that lets it reference past conversations. It gives users controls to view or edit or turn it off.

### 11.5 Amazon

Amazon lets Alexa users ask it to remember facts and review their voice history. They can delete that history in the Alexa app.

### 11.6 Microsoft

Microsoft Copilot offers personalisation and memory that users can manage or switch off in settings.

### 11.7 Production architecture

A typical production architecture defines memory instructions explicitly enforces sensitive exclusions at the system level and aligns memory behavior with formal privacy policy.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small chat memory manager. It should apply trimming and redaction and an allow list and a forget action to a simulated multi turn chat.

### 12.2 Step-by-step implementation

1. Simulate a ten turn chat that includes a phone number and a PAN number.
2. Write an allow list of three preferences that may be saved.
3. Write redaction and trimming code and a forget method.
4. Write matching memory instructions for the system prompt.
5. Print the final messages and confirm no sensitive value and no forgotten fact is sent.

### 12.3 Production-ready approach

A production-ready approach defines memory rules explicitly enforces sensitive exclusions programmatically and aligns behavior with formal privacy requirements.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is sensitive information persisting in conversation history despite prompt instructions saying it should not be retained.

### 13.2 Debugging techniques

When sensitive data appears to persist inappropriately check whether exclusion is enforced programmatically since prompt instructions alone are not a reliable guarantee.

### 13.3 Monitoring

Monitor for cases where sensitive content unexpectedly appears in later turns signaling a memory exclusion gap.

### 13.4 Logging

Logs are memory too. Apply the same redaction to logs as to stored history. Otherwise your log system becomes the place where sensitive data lives.

### 13.5 Security

Treat memory exclusion for sensitive categories as a genuine security and privacy requirement enforced at the system level not just requested in a prompt.

### 13.6 Cost optimization

Retain only what memory rules genuinely require since unnecessary retained history adds tokens to every subsequent turn.

---

## 14. Summary

### 14.1 Key takeaways

- Models are stateless. Your code decides what is remembered by what it sends.
- Memory instructions in the prompt guide how the model uses remembered information.
- Sensitive data must be masked in code before storage and not only by prompt rules.

### 14.2 Important points to remember

- Use an allow list for saved facts and trim session history.
- Give users a way to forget and make sure forgotten facts are no longer sent.
- Redact logs as well as stored chats.
- The next lesson covers safety instructions. They are explicit rules for avoiding harmful or inappropriate behaviour.

### 14.3 Quick revision

Memory instructions tell the model how to use what it remembers. Code decides what is remembered by trimming and redacting and saving only allowed facts. The next lesson covers safety instructions.

