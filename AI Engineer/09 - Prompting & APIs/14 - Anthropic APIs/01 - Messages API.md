# Messages API

*AI Engineer › Prompting & APIs › Anthropic APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/messages-api

The previous module covered OpenAI APIs in depth. This module shifts to Anthropic APIs starting with the Messages API the core way applications send conversations to Claude models.

![A list of conversation turns user and assistant sent through the Messages API to Claude that returns the next assistant message](../images/messages-api/1785912154042-1284224.png)

*This is exactly what the Messages API does: sending a structured conversation to Claude and receiving the next reply.*

---

## 1. Introduction

### 1.1 What is it?

The Messages API is Anthropic's core interface for Claude. You send a list of user and assistant turns plus optional system instructions and Claude returns the next assistant message.

In the Python SDK the call is client.messages.create on an anthropic.Anthropic() client. Three parameters are required. model names the Claude model. max_tokens caps the length of the reply. messages holds the conversation. The endpoint is POST /v1/messages and the SDK reads your key from the ANTHROPIC_API_KEY environment variable.

### 1.2 Why does it exist?

Claude does not remember earlier calls. Every request is independent. To hold a conversation your application must send the history each time. A structured list of turns makes that history clear so Claude knows who said what and can answer the latest message in context.

### 1.3 Why should you learn it?

This is the foundation for every other Anthropic API topic in this module including streaming tool use and vision support all built on top of the same Messages API structure.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A conversation with a colleague builds on everything said earlier in the discussion. The Messages API works the same way giving Claude the full turn-by-turn history to respond in context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a chat assistant found that sending only the latest question caused Claude to lose track of earlier context. Structuring the full conversation as a message list through the Messages API fixed this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chat completions covered in the OpenAI APIs module use a similar message-based structure. The Messages API is Anthropic's equivalent tailored to how Claude models are called.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Message | A single turn in the conversation with a role and content |
| Role | user or assistant. There is no system role inside messages |
| System prompt | Overall instructions passed in the separate system parameter |
| max_tokens | The required upper limit on tokens Claude may generate in this reply |
| Content block | A piece of a message. A reply's content is a list of blocks such as text blocks (and later tool_use blocks) |
| stop_reason | Why Claude stopped. end_turn means it finished naturally and max_tokens means it was cut off |
| usage | input_tokens and output_tokens counted for the request which is what you are billed for |

### 3.2 Fundamental principles

A single prompt style sends one block of text. The Messages API sends a structured list of turns. Conversations normally start with a user message and then alternate user and assistant. Claude always writes the next assistant turn.

If you know OpenAI chat completions from the previous module there are three differences to remember. The system prompt is a top level system parameter not a message with role system. max_tokens is required. The reply text is in message.content[0].text because content is a list of blocks rather than a single string.

![Single-prompt style sending one block of text as a whole compared with the Messages API sending a structured list of turns between user and assistant](../images/messages-api/1785912156599-382450624.png)

*This comparison shows exactly what makes the Messages API different: it structures a conversation instead of sending one flat block of text.*

### 3.3 Important components

- A messages list containing every turn of the conversation that you want Claude to see.
- A role on each message marking it as user or assistant.
- A system prompt passed separately to guide Claude's behaviour across the whole conversation.
- The response Message object with content blocks and stop_reason and usage.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a list of message turns user and assistant.
> - Send the list to the Messages endpoint.
> - Claude reads the full conversation history.
> - Claude returns the next assistant message as a reply.

### 4.2 Internal processing

The API turns your system prompt and message list into one long sequence of tokens with markers showing where each turn starts. Claude reads the whole sequence and then generates the assistant turn one token at a time until it decides it is done (end_turn) or hits max_tokens or a stop sequence. Nothing is stored between requests. That is why the second turn only makes sense if you send the first turn again.

![Building a list of message turns sending the list to the Messages endpoint Claude reading the full conversation history Claude returning the next assistant message](../images/messages-api/1785912158529-741621478.png)

*This flow is exactly the practical process behind having a structured multi-turn conversation with Claude.*

### 4.3 Data flow

Your request carries model and max_tokens and system and messages. The response is a Message with id and role assistant and content (a list of blocks) and stop_reason and usage. You read the text from the text blocks and append it to your list as an assistant message. On the next turn you add the new user message and send the whole list again.

![Message roles in the Messages API including user representing the human turn assistant representing Claude own prior reply and system set separately as overall instructions](../images/messages-api/1785912160390-850784305.png)

*Recognizing these roles together is exactly what a developer needs to correctly structure a conversation for the Messages API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application building a multi-turn conversation with Claude appends each new user message to the growing message list. The full message list is sent to the Messages endpoint each time and Claude's reply is appended back into the conversation history.

![An application building a multi-turn conversation with Claude each new user message appended to the growing message list full message list sent to the Messages endpoint each time Claude reply appended back into the conversation history](../images/messages-api/1785912162268-823434915.png)

*This end-to-end view is exactly how the Messages API supports an ongoing multi-turn conversation in a real application.*

### 5.2 Component interaction

- The next lesson covers streaming receiving a response as it is generated.
- This connects directly to chat completions covered in the OpenAI APIs module since both use a similar message-based structure.
- It also connects to system prompts covered later in this module that set instructions separately from the message list.

### 5.3 Scalability considerations

Every turn resends the full history so input tokens grow with each turn. Long chats get slower and costlier and can eventually exceed the model's context window. Common fixes are dropping the oldest turns or replacing them with a short summary. Prompt caching which comes up in later lessons also cuts the cost of resending the same long prefix.

### 5.4 Where it fits in production

Production applications use the Messages API as the core interface for any feature involving conversation with a Claude model from chat assistants to multi-step agents.

---

## 6. Examples

### 6.1 Beginner example

Send one user message and print the reply plus why Claude stopped and how many tokens were used. Model names change often so check Anthropic's models page or client.models.list() for the current ones.

```python
import anthropic

client = anthropic.Anthropic()

message = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=300,
    system="You are a helpful geography tutor. Keep answers short.",
    messages=[{"role": "user", "content": "What is the capital of Rajasthan?"}],
)

print(message.content[0].text)
print(message.stop_reason, message.usage.input_tokens, message.usage.output_tokens)
```

### 6.2 Intermediate example

Keep a growing list. After each reply append Claude's answer as an assistant message so the next question has context. The second question says "it" and Claude knows that means Jaipur only because the first exchange is in the list.

```python
import anthropic

client = anthropic.Anthropic()
system = "You are a helpful geography tutor. Keep answers short."
messages = []

for question in ["What is the capital of Rajasthan?", "Why is it called the Pink City?"]:
    messages.append({"role": "user", "content": question})
    reply = client.messages.create(
        model="claude-sonnet-4-5",
        max_tokens=300,
        system=system,
        messages=messages,
    )
    answer = reply.content[0].text
    messages.append({"role": "assistant", "content": answer})
    print("You:", question)
    print("Claude:", answer)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support assistant maintains the full conversation as a message list letting Claude reference something the customer said several turns earlier without losing context.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below is a small conversation manager. It enforces alternating roles and pulls the text out of a real anthropic Message object and trims old turns when the history gets long and builds the exact keyword arguments for client.messages.create. It runs offline by building Message objects from sample data with the installed SDK.

```python
from anthropic.types import Message

MODEL = "claude-sonnet-4-5"
SYSTEM = "You are a helpful geography tutor for Indian school students. Keep answers short."


class Conversation:
    def __init__(self, system, max_history_chars=400):
        self.system = system
        self.messages = []
        self.max_history_chars = max_history_chars

    def add_user(self, text):
        if self.messages and self.messages[-1]["role"] == "user":
            raise ValueError("Roles must alternate. Add the assistant reply first.")
        self.messages.append({"role": "user", "content": text})

    def add_reply(self, message):
        text = "".join(block.text for block in message.content if block.type == "text")
        self.messages.append({"role": "assistant", "content": text})
        return text

    def trimmed(self):
        kept = list(self.messages)
        while len(kept) > 2 and sum(len(m["content"]) for m in kept) > self.max_history_chars:
            kept = kept[2:]
        return kept

    def request(self, max_tokens=300):
        return {"model": MODEL, "max_tokens": max_tokens, "system": self.system, "messages": self.trimmed()}


def fake_reply(text, input_tokens, output_tokens, stop_reason="end_turn"):
    return Message.model_validate({
        "id": "msg_demo", "type": "message", "role": "assistant", "model": MODEL,
        "content": [{"type": "text", "text": text}],
        "stop_reason": stop_reason, "stop_sequence": None,
        "usage": {"input_tokens": input_tokens, "output_tokens": output_tokens},
    })


if __name__ == "__main__":
    chat = Conversation(SYSTEM)
    chat.add_user("What is the capital of Rajasthan?")
    print("Turn 1 sends", len(chat.request()["messages"]), "message")

    reply = fake_reply("The capital of Rajasthan is Jaipur.", 38, 11)
    print("Claude:", chat.add_reply(reply), "| stop:", reply.stop_reason, "| tokens:", reply.usage.input_tokens, reply.usage.output_tokens)

    chat.add_user("Why is it called the Pink City?")
    print("Turn 2 sends", len(chat.request()["messages"]), "messages")

    try:
        chat.add_user("And its population?")
    except ValueError as error:
        print("Error:", error)

    long_answer = "In 1876 the city was painted pink to welcome the Prince of Wales. " * 5
    chat.add_reply(fake_reply(long_answer, 70, 90))
    chat.add_user("Name one fort there.")
    print("History has", len(chat.messages), "messages, request sends", len(chat.request()["messages"]))
    print("First sent message:", chat.request()["messages"][0]["content"][:40])

    cut = fake_reply("Amber Fort is a famous fort near", 60, 8, stop_reason="max_tokens")
    if cut.stop_reason == "max_tokens":
        print("Warning: reply was cut off. Raise max_tokens.")
```

Output:

```text
Turn 1 sends 1 message
Claude: The capital of Rajasthan is Jaipur. | stop: end_turn | tokens: 38 11
Turn 2 sends 3 messages
Error: Roles must alternate. Add the assistant reply first.
History has 5 messages, request sends 3
First sent message: Why is it called the Pink City?
Warning: reply was cut off. Raise max_tokens.
```

### 7.2 Code explanation

- add_user refuses two user messages in a row which catches the bug of forgetting to store Claude's reply.
- add_reply joins the text from every text block in message.content because a reply can contain more than one block.
- trimmed drops the oldest user and assistant pair until the history fits a size budget. A tiny 400 character budget is used here so you can see it happen. Real apps budget in tokens and often summarise instead of dropping.
- request returns the exact arguments you would pass as client.messages.create(**chat.request()).
- The last check shows how to detect a reply cut off by max_tokens through stop_reason.

### 7.3 Best coding practices

- Append both user messages and Claude's replies to keep the history accurate.
- Put overall instructions in the system parameter rather than in the first user message.
- Always check stop_reason. Treat max_tokens as a truncated answer.
- Read text by checking block.type == "text" instead of assuming content[0] is always text. This matters once tools are added.
- Keep the model name in config so you can upgrade without code changes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official anthropic Python SDK (pip install anthropic) with sync and async clients.
- client.messages.count_tokens to measure a request's input tokens before sending it.
- LangChain's ChatAnthropic in the langchain-anthropic package when you want a provider neutral interface.

### 8.2 Frameworks

Agent frameworks covered later in the AI Agents part of the course build on the Messages API to run multi turn agent loops. Claude is also available through Amazon Bedrock and Google Cloud Vertex AI with the same message structure.

### 8.3 Tools

The Anthropic Console has a Workbench where you can try system prompts and conversations and then copy the matching code. It also shows usage and logs.

### 8.4 When to use each

Use client.messages.create for normal request and response calls. Use streaming from the next lesson when users should see text as it is written. Use the Message Batches API for large offline jobs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The Messages API structures a conversation clearly making multi-turn context easy to manage.
- Separating the system prompt from the message list keeps overall instructions distinct from the conversation itself.

### 9.2 Drawbacks

- A long history grows every request and eventually approaches the context window.
- Your application must store and resend the history correctly every time.
- Small format differences from OpenAI (system parameter and content blocks and required max_tokens) trip up code ported from one SDK to the other.

### 9.3 Trade-offs

The Messages API trades some application-side bookkeeping for a clear structured way to manage multi-turn conversation.

### 9.4 Common mistakes

- Forgetting to append Claude's reply and losing context on the next turn.
- Putting a message with role system inside messages. Use the system parameter instead.
- Leaving out max_tokens or setting it too low and getting cut off replies.
- Reading message.content as a string instead of a list of blocks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the system prompt separate from the message list and appends every turn accurately to preserve conversation context.

### 10.2 Optimization techniques

Trim or summarize older turns in a very long conversation to stay within context window limits without losing important context.

### 10.3 Performance recommendations

Keep the system prompt focused and stable across a conversation since it applies to every turn sent with the message list.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's own Claude apps and Claude Code are built on the same Messages API that developers use.

### 11.2 Notion

Notion has publicly named Anthropic's Claude among the models behind Notion AI.

### 11.3 Amazon

Amazon Bedrock serves Claude models to AWS customers using the same messages structure with a Bedrock specific client.

### 11.4 Zoom

Zoom announced a partnership with Anthropic in 2023 to bring Claude into its contact centre and AI Companion products.

### 11.5 GitHub

GitHub Copilot lets developers pick Claude models for chat and coding tasks.

### 11.6 Salesforce

Salesforce offers Claude models to its customers inside its AI platform through Amazon Bedrock.

### 11.7 Production architecture

A typical production architecture stores conversation history appends each new turn and sends the full message list to the Messages API on every request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a command line tutor bot. It keeps a conversation with a fixed system prompt and prints Claude's replies and token usage each turn and trims old turns once the history passes a token budget. Start from the Conversation class in section 7 and add the real API call.

### 12.2 Step-by-step implementation

1. Create an anthropic.Anthropic() client and a Conversation with your system prompt.
2. In a loop read input and call chat.add_user.
3. Call client.messages.create(**chat.request()) and pass the result to chat.add_reply.
4. Print usage.input_tokens each turn and watch it grow.
5. Switch trimming to use client.messages.count_tokens and compare.

### 12.3 Production-ready approach

A production-ready approach stores conversation history reliably sets a clear system prompt and trims or summarizes older turns as needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are a 400 error from a messages list that includes a message with role system and replies that end mid sentence because stop_reason was max_tokens. Another is Claude "forgetting" earlier turns because a reply was never appended to the list. If your code adds two user messages in a row the API merges them into one turn which hides that bug so check the order yourself.

### 13.2 Debugging techniques

When Claude seems to lose context print and review the exact message list sent with the request to confirm history is intact.

### 13.3 Monitoring

Monitor average conversation length and request size especially as usage grows and conversations get longer.

### 13.4 Logging

Log the full message list sent with each request supporting debugging of unexpected replies.

### 13.5 Security

Treat stored conversation history as potentially sensitive user data applying the same access controls as other user data.

### 13.6 Cost optimization

Input tokens are billed on every turn for the whole history. Trim or summarise old turns and keep the system prompt short. Use a smaller model such as a Haiku model for simple turns.

---

## 14. Summary

### 14.1 Key takeaways

- The Messages API sends a list of user and assistant turns to Claude through client.messages.create.
- model and max_tokens and messages are required. The system prompt is a separate parameter.
- Replies come as content blocks with a stop_reason and usage.
- Claude is stateless so you must store and resend the history each turn.

### 14.2 Important points to remember

- Append both user messages and Claude's replies to keep conversation history accurate.
- Keep the system prompt focused and separate from individual conversation turns.
- The next lesson covers streaming receiving a response as it is generated.

### 14.3 Quick revision

The Messages API structures a conversation as a list of user and assistant turns with a separate system prompt guiding overall behavior. The next lesson covers streaming receiving a response as it is generated.

