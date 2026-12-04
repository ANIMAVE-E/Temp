# Chat Completions

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/chat-completions

The last module covered requests and responses and errors and retries for any HTTP API. This module applies all of that to one provider. It starts with the Chat Completions API which is the endpoint at POST /v1/chat/completions. Its request format became so popular that many other providers and open source servers copy it.

![A list of messages system user and assistant sent to the chat completions endpoint resulting in the model returning the next assistant message](../images/chat-completions/1785911120046-975475734.png)

*This is exactly what chat completions does: taking a structured list of role-labeled messages and returning the model's next response to continue the conversation.*

---

## 1. Introduction

### 1.1 What is it?

The Chat Completions API takes a list of messages. Each message has a role and some content. The model reads the whole list and returns the next assistant message. The roles are developer (or system) for instructions and user for what the person typed and assistant for earlier model replies and tool for results of tool calls.

### 1.2 Why does it exist?

Before chat models the old Completions API took one plain text prompt and continued it. Conversations had to be squeezed into a single string with hand made markers such as User: and Bot:. The chat format makes the roles explicit so the model knows which text is an instruction and which text is untrusted user input and which text it said earlier.

### 1.3 Why should you learn it?

OpenAI now recommends the newer Responses API for new projects and it is the topic of the next lesson. Chat Completions is still fully supported and still everywhere. Most tutorials and open source projects use it. Ollama and vLLM and many other model servers expose the same format. Learning it once lets you talk to many models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a WhatsApp group chat with a pinned message from the admin at the top. The pinned message sets the rules. Then the members and the bot take turns. Anyone joining late scrolls up to read the whole thread before replying. A Chat Completions request is that thread. The developer message is the pinned rule and the user and assistant messages are the turns. The model reads all of it each time before it writes the next reply.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Kochi travel startup built a booking assistant. In testing it kept forgetting the city the user had mentioned two messages earlier. The bug was simple. Their code sent only the latest user message on each call. The API is stateless so the model had never seen the earlier turns. Sending the stored history with each request fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The lesson on system prompts versus user prompts in the first module explained roles as an idea. Chat Completions is where those roles become real JSON fields. Knowing the exact request and response shape lets you debug odd answers and count tokens and switch providers without surprises.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| messages | The ordered list of role and content objects that makes up the conversation |
| developer or system role | Instructions from the app builder. Newer OpenAI models use developer and system is still accepted for older code |
| user role | Text from the end user |
| assistant role | Earlier replies from the model that you send back so it remembers them |
| choices | The list of generated answers in the response. With the default n=1 there is one choice |
| finish_reason | Why generation stopped: stop or length or tool_calls or content_filter |
| usage | Token counts for the call: prompt_tokens and completion_tokens and total_tokens |

### 3.2 Fundamental principles

The most important idea is that the API is stateless. The server does not remember your last call. Every request must carry everything the model should know including instructions and earlier turns. If you leave a turn out the model has never seen it. This also means every turn costs input tokens for the whole history again.

![A generic text completion being a single block of text in and out compared with chat completions being a structured list of role-labeled messages](../images/chat-completions/1785911121873-31216708.png)

*This comparison shows exactly why chat completions became the standard replacing simpler unstructured text completion for conversational use cases.*

### 3.3 Important components

- model names the model such as gpt-5-mini. Check the models page for current names because they change over time.
- messages holds the conversation history with roles.
- max_completion_tokens caps the length of the reply. The older max_tokens is deprecated and reasoning models do not accept it.
- Optional controls such as temperature and n and stop and tools and response_format. Reasoning models such as the GPT-5 family accept fewer sampling controls and add reasoning_effort.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start the list with one developer message that holds your instructions.
> - Append the user's message.
> - Send model and messages and options to POST /v1/chat/completions.
> - Read choices[0].message.content and check finish_reason.
> - Append that assistant message to your stored history.
> - On the next user turn repeat from step 2 sending the whole list again.

### 4.2 Internal processing

The response is a chat.completion object. It has an id and the model that served it and a choices list. Each choice has a message with role assistant and content (or tool_calls when the model wants to call a tool) and a finish_reason. The usage block reports prompt_tokens and completion_tokens. For reasoning models completion_tokens also includes hidden reasoning tokens that you pay for but do not see in content.

![Assembling a list of messages with system user and assistant roles sending it to the chat completions endpoint model considering the full conversation history model returning the next assistant message](../images/chat-completions/1785911123436-896949543.png)

*This flow is exactly the standard pattern behind every multi-turn conversation built on OpenAI's chat completions endpoint.*

### 4.3 Data flow

finish_reason tells you how to treat the answer. stop means the model finished normally. length means it hit max_completion_tokens and the answer is cut off. tool_calls means it wants you to run a tool and send back the result. content_filter means the output was blocked. Always check it before you show or parse the content.

![Key parameters in a chat completions request including model specifying which model to use messages as the full conversation history and temperature and max tokens controlling generation behavior](../images/chat-completions/1785911125035-337201798.png)

*Understanding these parameters together is exactly what a developer needs to construct a complete correct chat completions request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Your application owns the conversation state. It stores the history per user in memory or Redis or a database. On each turn it builds the messages list from that history and calls the API and saves the new assistant message. The model is a pure function from a messages list to the next message.

![A chat application managing an ongoing conversation each turn sending the full message history to chat completions model generating the next assistant message new message appended to history for the next turn](../images/chat-completions/1785911126573-974397456.png)

*This end-to-end view is exactly how a real multi-turn chat application is built on top of the chat completions endpoint.*

### 5.2 Component interaction

- It applies the request body and response body and error handling lessons from the previous module to one real endpoint.
- The developer and user roles are the concrete form of system prompts versus user prompts from the first module.
- Function calling and structured outputs from the Structured Outputs module are sent through the tools and response_format fields of this same request.
- The next lesson covers the Responses API which OpenAI recommends for new projects and which can keep conversation state on the server.

### 5.3 Scalability considerations

Because the whole history is sent every turn the input grows with each message. A 40 turn chat can send thousands of tokens per call. Trim or summarise old turns using the context window optimisation ideas from the Prompt Optimization module. Keep the developer message at the start of the list so it never gets trimmed.

### 5.4 Where it fits in production

Chat Completions is used for chatbots and extraction and classification and any single step text task. Because so many servers speak the same format it is also the usual way to switch between providers or to run local models behind the same client code.

---

## 6. Examples

### 6.1 Beginner example

Here is a complete first call with the official Python SDK. It reads OPENAI_API_KEY from the environment. It sends a developer instruction and a user question and prints the reply and the stop reason and the token usage. The reply text will vary from run to run.

```python
from openai import OpenAI

client = OpenAI()

completion = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[
        {"role": "developer", "content": "You are a helpful tutor for Indian engineering students. Answer in two sentences."},
        {"role": "user", "content": "What is a REST API?"},
    ],
    max_completion_tokens=500,
)

message = completion.choices[0].message
print(message.role, ":", message.content)
print("finish_reason:", completion.choices[0].finish_reason)
print("tokens:", completion.usage.prompt_tokens, "in and", completion.usage.completion_tokens, "out")
```

The output has three lines: the assistant's answer and finish_reason: stop and a tokens line with the input and output counts. If finish_reason is length raise max_completion_tokens. With reasoning models part of that budget goes on hidden reasoning tokens so do not set it too low.

### 6.2 Intermediate example

A multi-turn conversation is just a list that keeps growing. After each reply you append the assistant message so that the next question makes sense. The second question below says how long does it take and only works because the earlier turns are sent again.

```python
from openai import OpenAI

client = OpenAI()

messages = [
    {"role": "developer", "content": "You help users plan train journeys in India. Keep answers short."},
]

for user_text in ["Best train from Delhi to Jaipur in the morning?", "How long does it take?"]:
    messages.append({"role": "user", "content": user_text})
    completion = client.chat.completions.create(
        model="gpt-5-mini",
        messages=messages,
        max_completion_tokens=800,
    )
    choice = completion.choices[0]
    if choice.finish_reason == "length":
        print("Warning: the answer was cut off by max_completion_tokens")
    messages.append({"role": "assistant", "content": choice.message.content})
    print("User:", user_text)
    print("Assistant:", choice.message.content)

print("messages sent on the last call:", len(messages) - 1)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's FAQ assistant keeps each customer's chat history in Redis with a one hour expiry. On every turn it loads the history and keeps the developer message plus the last 10 turns. It calls Chat Completions with max_completion_tokens set and checks finish_reason. If it gets length it asks the model to continue. If it gets content_filter it shows a polite fallback message. Every request id and usage figure is logged for cost tracking.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small chat session class that keeps history and trims it to the last few turns. To show that the API only knows what you send the code plugs a fake model into the real SDK through httpx.MockTransport. The fake model simply reports how many messages it received and which user questions it can see. It runs offline and the output below is exact.

```python
import json

import httpx
from openai import OpenAI


def fake_model(request):
    messages = json.loads(request.content)["messages"]
    users = [m["content"] for m in messages if m["role"] == "user"]
    reply = f"I can see {len(messages)} messages. Your questions so far: {users}"
    return httpx.Response(200, json={
        "id": "chatcmpl-demo",
        "object": "chat.completion",
        "created": 0,
        "model": "fake-model",
        "choices": [{
            "index": 0,
            "message": {"role": "assistant", "content": reply},
            "finish_reason": "stop",
        }],
        "usage": {"prompt_tokens": 10 * len(messages), "completion_tokens": 20, "total_tokens": 10 * len(messages) + 20},
    })


class ChatSession:
    def __init__(self, client, model, instructions, max_turns=2):
        self.client = client
        self.model = model
        self.instructions = {"role": "developer", "content": instructions}
        self.history = []
        self.max_turns = max_turns

    def ask(self, text):
        self.history.append({"role": "user", "content": text})
        recent = self.history[-(self.max_turns * 2 - 1):]
        completion = self.client.chat.completions.create(
            model=self.model,
            messages=[self.instructions, *recent],
        )
        answer = completion.choices[0].message.content
        self.history.append({"role": "assistant", "content": answer})
        return answer, completion.usage.prompt_tokens


client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_model)),
)

chat = ChatSession(client, "gpt-5-mini", "You are a cricket stats assistant.")
for question in ["Who has most Test runs?", "And in ODIs?", "Who is second?"]:
    answer, prompt_tokens = chat.ask(question)
    print(f"Q: {question}\nA: {answer}\n   prompt_tokens={prompt_tokens}")
print("stored history:", len(chat.history), "messages")
```

Output:

```text
Q: Who has most Test runs?
A: I can see 2 messages. Your questions so far: ['Who has most Test runs?']
   prompt_tokens=20
Q: And in ODIs?
A: I can see 4 messages. Your questions so far: ['Who has most Test runs?', 'And in ODIs?']
   prompt_tokens=40
Q: Who is second?
A: I can see 4 messages. Your questions so far: ['And in ODIs?', 'Who is second?']
   prompt_tokens=40
stored history: 6 messages
```

### 7.2 Code explanation

- ChatSession keeps the full history but sends only the developer message plus the last max_turns turns. With max_turns=2 that is the last three history messages.
- On the third question the first question has been trimmed. The fake model can no longer see Who has most Test runs. A real model would lose that context too.
- prompt_tokens stops growing once trimming kicks in. This is how you keep long chats affordable.
- To use a real model remove base_url and http_client and set OPENAI_API_KEY. The rest of the class stays the same.

### 7.3 Best coding practices

- Create one OpenAI client and reuse it. It keeps connections open and holds the retry and timeout settings.
- Keep instructions in a developer message and never mix user text into it.
- Always check finish_reason and handle length and content_filter.
- Store history per conversation on your side and trim or summarise it before it gets too long.
- Read model names from configuration so you can upgrade without code changes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python and JavaScript SDKs with typed request and response objects and built in retries.
- LangChain's ChatOpenAI which wraps this endpoint for chains and agents (covered in the Frameworks and Tools module).
- LiteLLM which takes the same messages format and routes it to many providers.
- tiktoken for counting tokens before you send a request.

### 8.2 Frameworks

Many model servers expose an OpenAI compatible /v1/chat/completions endpoint. Ollama and vLLM and LM Studio do this for local and self hosted models. Google's Gemini API and Anthropic's API also offer OpenAI compatibility layers. In each case you point the OpenAI SDK at a different base_url.

### 8.3 Tools

The OpenAI Playground lets you try messages and settings in the browser and then view the matching code. The usage dashboard shows the tokens each project used.

### 8.4 When to use each

Use Chat Completions when you want the widely supported format or need to switch providers or run local models. Use the Responses API from the next lesson for new OpenAI projects that need built in tools or server side conversation state.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A simple and well known format with clear roles for instructions and user input and model replies.
- Supported by OpenAI and by many other providers and open source servers.
- Stateless calls are easy to scale and easy to replay when debugging.

### 9.2 Drawbacks

- You must store and resend the whole history yourself which grows token cost with every turn.
- Built in tools such as web search and file search and newer agent features arrive first or only in the Responses API.
- Parameter support differs between models. For example reasoning models reject max_tokens and custom temperature values.

### 9.3 Trade-offs

Chat Completions trades convenience for control and portability. You manage the state yourself and pay to resend history. In return the same code can talk to many providers and every request is self contained.

### 9.4 Common mistakes

- Sending only the latest user message and expecting the model to remember earlier turns.
- Forgetting to append the assistant reply to history so the next turn has a gap.
- Ignoring finish_reason and showing a reply that was cut off at length.
- Using max_tokens or a custom temperature with a reasoning model and getting a 400 error.
- Putting user text inside the developer message which makes prompt injection easier.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is one developer message followed by alternating user and assistant messages. Usage is logged per request and history is trimmed or summarised. Model names and limits are kept in configuration.

### 10.2 Optimization techniques

Keep the developer message identical across calls and put it first. OpenAI applies prompt caching automatically to long repeated prefixes which lowers cost and latency. Summarise older turns into a short note instead of sending them word for word.

### 10.3 Performance recommendations

Set max_completion_tokens to fit the task. Pick the smallest model that does the job well. Stream long answers as shown in the streaming lesson so users see text sooner.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's API reference documents Chat Completions at POST /v1/chat/completions with the messages and choices and usage fields used in this lesson. OpenAI recommends the Responses API for new projects while continuing to support Chat Completions.

### 11.2 Google

The Gemini API offers an OpenAI compatible endpoint so you can call Gemini models with the OpenAI SDK by changing base_url and the API key. Its native API uses a similar list of contents with user and model roles.

### 11.3 Anthropic

Anthropic's native Messages API (covered in the Anthropic APIs module) uses the same idea of alternating user and assistant messages with the system prompt as a separate field. Anthropic also provides an OpenAI SDK compatibility layer for testing.

### 11.4 Open source model servers

Ollama and vLLM and LM Studio and llama.cpp's server expose an OpenAI compatible chat completions endpoint. This is why the same client code can run against a local Llama or Qwen model. They are covered in the Open Source Model APIs module.

### 11.5 Amazon Web Services

Amazon Bedrock's Converse API uses a list of user and assistant messages with a separate system field. It is the same conversation model under a different request shape.

### 11.6 Microsoft

Azure OpenAI in Microsoft Foundry serves OpenAI models with the same Chat Completions request and response format. The main difference is the endpoint and authentication.

### 11.7 Production architecture

A typical production setup has a chat service in front of the API. It loads history from a store and builds the messages list and calls Chat Completions through a shared client with retries. It checks finish_reason and saves the reply and logs usage per user.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a command line chat assistant on Chat Completions that remembers the conversation and keeps costs in check.

### 12.2 Step-by-step implementation

1. Create an OpenAI client and a developer message that describes your assistant.
2. Read user input in a loop and append each user and assistant message to a history list.
3. Trim history to the last 10 turns while always keeping the developer message.
4. Print usage.prompt_tokens and usage.completion_tokens after each turn and a running total.
5. Handle finish_reason length by asking the model to continue and handle API errors with the retry ideas from the previous module.

### 12.3 Production-ready approach

A production ready version stores history per user in Redis or a database and reads the model name from configuration. It logs request ids and usage and sets a timeout. It can switch base_url to a local OpenAI compatible server for testing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a model that forgets earlier turns because history was not sent and a 400 error from unsupported parameters on a reasoning model. Another is a context length error because history was never trimmed.

### 13.2 Debugging techniques

Log the exact messages list you sent for a bad answer and replay it in the Playground. Most odd answers come from what was in the list such as a missing turn or a duplicated instruction and not from the model.

### 13.3 Monitoring

Track tokens per request and per conversation and latency and the share of finish_reason values. A rising share of length means your token cap is too low. A rising prompt token average means history trimming is not working.

### 13.4 Logging

Log the request id and model and usage and finish_reason for every call. Log full message content only where your privacy policy allows it.

### 13.5 Security

Keep the API key on the server and never in a mobile app or web page. Keep user text in user messages and out of the developer message. Apply the prompt injection defences from the Prompt Security module.

### 13.6 Cost optimization

Cost grows with history length because every turn resends it. Trim history and keep a stable prefix to benefit from automatic prompt caching. Choose smaller models for simple tasks.

---

## 14. Summary

### 14.1 Key takeaways

- Chat Completions takes a list of role based messages and returns the next assistant message.
- The API is stateless so your app must store and resend the conversation history.
- Check finish_reason and usage on every response.

### 14.2 Important points to remember

- Use the developer role for instructions on newer models. System still works.
- Use max_completion_tokens and remember that reasoning models reject some sampling parameters.
- Many providers and local servers speak this same format.
- The next lesson covers the Responses API which OpenAI recommends for new projects.

### 14.3 Quick revision

Chat Completions sends a list of role based messages and gets back the next assistant message with a finish_reason and token usage. The app owns the history and resends it each turn. The next lesson covers the Responses API.

