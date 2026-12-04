# Chatbots

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/chatbots

The previous lesson on observability covered how to see what an LLM application is doing in production using metrics logs and traces. This lesson starts a new module on building real applications with LLM APIs. It begins with chatbots which are the most common application built directly on top of an LLM API.

![A user sending a message that the chatbot understands generates a response for and replies with](../images/chatbots/1785915381435-796023886.png)

*This is exactly what a chatbot is: an application that understands a user's message and replies to it in natural language.*

---

## 1. Introduction

### 1.1 What is it?

A chatbot is an application that holds a back-and-forth conversation with a user understanding what they say and replying in natural language. Modern chatbots are built on top of an LLM API that generates each reply based on the conversation so far.

### 1.2 Why does it exist?

Chatbots exist because conversation is one of the easiest ways for people to get help get answers or get things done. Users do not need to learn menus or fill long forms. They just type or speak the way they would to a person.

### 1.3 Why should you learn it?

A chatbot is usually the first real application developers build on an LLM API. It brings together almost everything from the earlier modules: system prompts message roles the context window streaming retries and logging. Getting conversation history right is also the base for agents and RAG apps later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A customer visits an online bookstore at 11 PM and asks in the chat widget whether books can be delivered to Pune and how long it takes. No human agent is online. A chatbot answers both questions at once and remembers that the second question is about Pune.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Staffing human support around the clock is expensive and customers often abandon a purchase or task if they cannot get a quick answer. A chatbot solves this by handling common questions immediately any time of day freeing human agents for harder cases.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a chatbot every user question needs a human available to answer it that does not scale as a product grows. An LLM-powered chatbot can handle a large volume of routine conversations at once at a fraction of the cost.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chatbot | An application that holds a natural language conversation with a user typically backed by an LLM API |
| Message | One entry in the conversation with a role (system user or assistant) and content |
| Conversation history | The list of past messages in a session that you send back to the LLM on every call so it has context |
| System prompt | Instructions that shape the chatbot's role tone and limits across the whole conversation |
| Turn | One exchange in a conversation usually a user message and the chatbot's reply |
| Session ID | An ID that ties all messages of one conversation together in your history store |
| Stateless API | The model keeps no memory between calls so your code must resend the history each time |

### 3.2 Fundamental principles

LLM APIs are stateless. The model does not remember your last call. A chatbot feels like it remembers only because your code sends the system prompt plus recent history plus the new message on every call. A rule based chatbot matches keywords against a fixed script. An LLM powered chatbot reads the full conversation and writes a fresh reply each time so it can handle questions its designers never planned for.

![A rule-based chatbot matching keywords to fixed scripted replies compared with an LLM-powered chatbot understanding full context and generating natural replies](../images/chatbots/1785915384189-572976601.png)

*This is exactly the difference between older chatbots and modern LLM-powered ones: generating a fresh contextual reply instead of picking from a fixed script.*

### 3.3 Important components

- A conversation history store keeping track of previous turns in the session.
- A system prompt defining the chatbot's role tone and boundaries.
- An LLM API call generating the actual reply based on the conversation so far.
- A safety layer checking replies before they reach the user.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive the user's new message.
> - Load the conversation history for that session.
> - Build a prompt combining the system prompt history and new message.
> - Call the LLM API to generate a reply.
> - Check the reply send it to the user and save the turn to history.

### 4.2 Internal processing

Internally the chatbot loads recent conversation history builds a prompt that includes it and calls the LLM API. The reply passes through a safety check before it is sent back to the user and appended to the stored history for the next turn.

![A user message loading conversation history building a prompt calling the LLM API passing a safety check then being sent and saved](../images/chatbots/1785915386149-575445150.png)

*This step-by-step sequence is exactly how a chatbot turns one new message into a safe context-aware reply.*

### 4.3 Data flow

A chatbot pipeline has three core parts. Conversation memory stores and trims the history. Intent understanding happens inside the model when it reads that history. Response generation produces the reply which is usually streamed to the user.

![A chatbot pipeline broken into conversation memory intent understanding and response generation](../images/chatbots/1785915388127-676139078.png)

*These three pieces working together are exactly what let a chatbot hold a coherent natural conversation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full production system the chatbot service sits behind an API gateway and reads from a session memory store to keep context across turns. It can optionally call retrieval or tools before generating its final reply through the LLM API often streamed back to the user.

![A user interface calling an API gateway into a chatbot service that uses session memory optional retrieval optional tools and an LLM API to stream a response back](../images/chatbots/1785915389855-599301058.png)

*This is exactly how a chatbot fits into a full production system combining memory optional retrieval and tools and a streamed LLM reply.*

### 5.2 Component interaction

- AI agents covered in the next lesson extend a chatbot with the ability to take actions not just reply with text.
- RAG systems covered later in this module let a chatbot ground its replies in real documents instead of relying only on what the model already knows.
- Streaming covered earlier in this category lets a chatbot's reply appear to the user word by word instead of all at once.

### 5.3 Scalability considerations

Chatbot services scale by keeping conversation state outside the application server in a shared memory store so any server instance can handle any user's next message.

### 5.4 Where it fits in production

Chatbots fit into production wherever users need quick conversational answers from customer support widgets to internal helpdesk tools.

---

## 6. Examples

### 6.1 Beginner example

A stateless chatbot that sends each message straight to the API with only the system prompt. It needs the openai package and an OPENAI_API_KEY environment variable.

```python
from openai import OpenAI

client = OpenAI()

def ask(question):
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": "You are a support assistant for an online bookstore."},
            {"role": "user", "content": question},
        ],
    )
    return response.choices[0].message.content

print(ask("Do you deliver to Pune?"))
print(ask("How many days does it take?"))
```

The first answer is fine. The second answer goes wrong because the model never saw the question about Pune. It will ask what you mean or guess. This is the most common beginner mistake with chatbots.

### 6.2 Intermediate example

The same bot with conversation history and streaming. Every call sends the system prompt plus the last 10 messages and the reply is printed token by token as it arrives.

```python
from openai import OpenAI

client = OpenAI()
SYSTEM = "You are a support assistant for an online bookstore. Answer in at most two sentences."
history = []

def chat(user_message, max_messages=10):
    history.append({"role": "user", "content": user_message})
    messages = [{"role": "system", "content": SYSTEM}] + history[-max_messages:]
    stream = client.chat.completions.create(
        model="gpt-5-mini",
        messages=messages,
        stream=True,
    )
    parts = []
    for chunk in stream:
        if chunk.choices and chunk.choices[0].delta.content:
            piece = chunk.choices[0].delta.content
            print(piece, end="", flush=True)
            parts.append(piece)
    print()
    reply = "".join(parts)
    history.append({"role": "assistant", "content": reply})
    return reply

chat("Do you deliver to Pune?")
chat("How many days does it take?")
```

Now the second question is answered in the context of Pune because the earlier turn is part of the messages list. Note that max_messages counts messages not turns so 10 messages is 5 user and assistant pairs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support chatbots at scale combine a per session history store a strict system prompt grounding in the company's help articles and a safety layer. They hand the conversation to a human agent when the user asks for one or when the bot cannot answer with confidence. Intercom Fin and Zendesk AI agents work this way.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the chatbot core. It uses a mock LLM client so it runs without an API key. Swap MockLLMClient for a class that calls the real API and nothing else changes.

```python
class Chatbot:
    """A simple chatbot that keeps conversation history and calls an LLM API for each reply."""

    def __init__(self, system_prompt, llm_client, max_history=10):
        self.system_prompt = system_prompt
        self.llm_client = llm_client
        self.max_history = max_history
        self.history = []

    def _build_messages(self, user_message):
        messages = [{"role": "system", "content": self.system_prompt}]
        messages.extend(self.history[-self.max_history:])
        messages.append({"role": "user", "content": user_message})
        return messages

    def send(self, user_message):
        messages = self._build_messages(user_message)
        reply = self.llm_client.generate(messages)

        self.history.append({"role": "user", "content": user_message})
        self.history.append({"role": "assistant", "content": reply})
        return reply


class MockLLMClient:
    """Stands in for a real LLM API call during the demo."""

    def generate(self, messages):
        last_user_message = messages[-1]["content"]
        return f"Here is a helpful reply to: {last_user_message}"


if __name__ == "__main__":
    bot = Chatbot(system_prompt="You are a friendly support assistant.", llm_client=MockLLMClient())

    print(bot.send("How do I reset my password?"))
    print(bot.send("Thanks, and how long does that take?"))
    print(f"Turns stored in history: {len(bot.history) // 2}")

# Here is a helpful reply to: How do I reset my password?
# Here is a helpful reply to: Thanks, and how long does that take?
# Turns stored in history: 2
```

### 7.2 Code explanation

- _build_messages combines the system prompt the trimmed history and the new message into the messages list the chat API expects.
- send calls the LLM client and then appends both the user message and the reply to history for the next turn.
- max_history caps how many past messages are sent. It counts messages so the default of 10 keeps the last 5 turns. This stops the prompt from growing until it hits the context window.
- The history is saved only after a successful reply so a failed API call does not leave a dangling user message.

### 7.3 Best coding practices

- Trim or summarise conversation history instead of sending the entire session on every call.
- Keep the system prompt in the system role and never paste it together with user text.
- Store history outside the process keyed by session ID so a restart or a second server does not lose the conversation.
- Count tokens with a tokenizer such as tiktoken before sending so long sessions never exceed the context window.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI Python SDK and Anthropic Python SDK for calling the chat APIs directly. OpenAI's Responses API can also keep state on the server using previous_response_id or a conversation object.
- LangGraph for chatbots that need persistent memory through checkpointers. In LangChain 1.x the old ConversationBufferMemory classes live in the langchain_classic package.
- Redis or PostgreSQL to store conversation history per session with fast access.
- Streamlit Gradio or Chainlit to put a chat UI on top of your bot quickly.

### 8.2 Frameworks

Frameworks such as LangGraph and LlamaIndex provide ready made chat components including memory and prompt templates on top of raw LLM APIs. For a simple chatbot the plain SDK with your own history list is often clearer and easier to debug.

### 8.3 Tools

Customer support platforms such as Intercom and Zendesk provide the chat widget ticketing and human handover. Their AI agents call LLMs behind the scenes. For your own product you can build the widget yourself and call the API from your backend never from the browser so your API key stays secret.

### 8.4 When to use each

Build a chatbot when users need quick conversational answers to varied questions and reach for an AI agent instead once the task requires taking real actions not just answering.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles a large volume of routine conversations at once without a human for each one.
- Available at any hour and in many languages including Hindi and other Indian languages that modern LLMs handle well.
- Handles questions the designers never scripted because the reply is generated not picked from a list.

### 9.2 Drawbacks

- Can give confident but wrong answers if not grounded in real information.
- Every extra turn of history adds input tokens so long conversations cost more and respond slower.
- Behaviour can change when the provider updates the model so replies need regular testing.

### 9.3 Trade-offs

Chatbots trade some risk of incorrect answers for large gains in response speed and availability a trade-off best managed with grounding and clear escalation paths to a human.

### 9.4 Common mistakes

- Sending the entire conversation history on every call without any trimming driving up cost and latency.
- Not defining a clear system prompt letting the chatbot's tone and behavior drift.
- Failing to detect when a conversation needs to be escalated to a human agent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice trims history to a reasonable window keeps a clear system prompt and includes an escalation path to a human for conversations the chatbot cannot resolve.

### 10.2 Optimization techniques

Summarise older parts of a long conversation into a short note and send that plus the recent messages. You keep important facts such as the user's city or order number while the prompt stays small. Provider prompt caching also cuts cost when the system prompt and early history stay the same across calls.

### 10.3 Performance recommendations

Stream replies back to the user as they are generated so the chatbot feels responsive even while the full reply is still being produced.

---

## 11. Real Company Usage

### 11.1 Intercom

Intercom built Fin an LLM-powered chatbot that handles customer support conversations directly inside its messaging platform.

### 11.2 Zendesk

Zendesk offers AI chatbot features that answer support tickets automatically before escalating to a human agent.

### 11.3 Bank of America

Bank of America's virtual assistant Erica has handled billions of customer interactions since its 2018 launch. It shows how a conversational interface can become a main channel for routine banking questions.

### 11.4 Duolingo

Duolingo uses a chatbot-style conversational feature to let learners practice real conversations with an AI partner.

### 11.5 Slack

Slack AI adds an assistant inside Slack that answers questions and summarises channels and threads for the user.

### 11.6 Shopify

Shopify's Sidekick is an AI assistant inside the Shopify admin. Merchants chat with it to get answers about their store and to complete tasks.

### 11.7 Production architecture

A typical production chatbot system sits behind an API gateway reads and writes conversation history in a shared memory store and calls the LLM API through a service that can also invoke retrieval or tools as needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a working support chatbot that remembers conversation history across multiple turns and answers user questions naturally.

### 12.2 Step-by-step implementation

1. Set up a chatbot class that stores conversation history per session.
2. Write a system prompt that defines the chatbot's role and boundaries.
3. Call an LLM API with the system prompt trimmed history and new user message.
4. Add a simple safety check on the reply before sending it to the user.
5. Test the chatbot across several turns confirming it remembers earlier context correctly.

### 12.3 Production-ready approach

A production-ready version stores history in a shared database trims or summarizes long conversations streams replies to the user and escalates to a human agent when the chatbot cannot help.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing conversation history between messages. Typical causes are storing history in a local variable that resets on every request or using a session ID that changes on page reload. The bot then answers every message as if it were the first one.

### 13.2 Debugging techniques

When a chatbot gives an oddly generic or off-topic reply check exactly what history and system prompt were actually sent to the LLM API for that call.

### 13.3 Monitoring

Track reply latency escalation rate and user satisfaction per conversation since a rising escalation rate often signals the chatbot is falling short on certain topics.

### 13.4 Logging

Log the full messages list sent to the LLM API and the reply received along with the session ID model and token usage. This lets you rebuild exactly why the chatbot said what it said. Mask personal data such as phone numbers before logging.

### 13.5 Security

Never let user input override the system prompt. Treat any text pulled from documents or websites as untrusted because it can carry prompt injection. Keep the API key on the server and rate limit each user so one person cannot run up your bill.

### 13.6 Cost optimization

Trim or summarize conversation history to control cost since token usage grows with every additional turn sent to the LLM API.

---

## 14. Summary

### 14.1 Key takeaways

- A chatbot uses an LLM API to generate natural-language replies based on the ongoing conversation.
- Conversation history and a clear system prompt are what give a chatbot context and consistent behavior.
- Safety checks and human escalation paths keep a chatbot reliable in production.

### 14.2 Important points to remember

- Trim or summarize conversation history instead of sending everything on every call.
- Keep the system prompt separate from and protected against user input.
- The next lesson covers AI agents that extend a chatbot with the ability to take real actions.

### 14.3 Quick revision

A chatbot generates natural conversational replies by sending the system prompt trimmed history and the new message to an LLM API. The next lesson covers AI agents exploring how to extend a chatbot so it can take real actions instead of only replying with text.

![This lesson on chatbots leading to the next lesson on AI agents](../images/chatbots/1785915391737-127785931.png)

*Chatbots reply in conversation. The next lesson covers giving an AI application the ability to take real actions.*

