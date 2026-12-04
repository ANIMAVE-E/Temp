# Responses API

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/responses-api

The previous lesson covered Chat Completions where you send a list of messages and manage all state yourself. This lesson covers the Responses API at POST /v1/responses. OpenAI released it in March 2025 and now recommends it for new projects. It can keep conversation state on the server and it has built in tools such as web search and file search.

![A complex multi-step interaction like tool use and reasoning handled natively by the Responses API resulting in simpler integration for agentic multi-turn behavior](../images/responses-api/1785911220335-283511849.png)

*Built in tools such as web search run inside the request. Your own function tools still come back to your code as function_call items.*

---

## 1. Introduction

### 1.1 What is it?

The Responses API is OpenAI's newer interface for generating model output. You send input (a string or a list of items) and optional instructions and tools. You get back a response object whose output is a list of typed items such as a message or a function_call or a web_search_call or a reasoning item. The output_text helper joins all the text for you.

### 1.2 Why does it exist?

Chat Completions was designed for text chat. Modern apps also need tool calls and reasoning models and file and web search and multi step work. On Chat Completions all of that falls on your code. The Responses API was designed around these needs. It also replaced the older Assistants API which OpenAI deprecated and announced would shut down on 26 August 2026.

### 1.3 Why should you learn it?

New OpenAI features such as built in tools and remote MCP servers and newer agent features arrive in the Responses API first and some arrive only there. The OpenAI Agents SDK uses it by default. If you build on OpenAI models today you will read and write Responses API code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> With Chat Completions you are a patient who carries the full medical file to every doctor visit. With the Responses API the hospital keeps the file and you just say continue from my last visit and give your patient id. The hospital can also do the blood test in house (a built in tool) instead of sending you to an outside lab. For tests the hospital cannot do it still hands you a slip (a function call) and you bring the result back.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Gurugram team built a research assistant on Chat Completions. They wrote their own web search wrapper and their own code to store and trim history and their own loop to pass tool results back. When they moved to the Responses API the hosted web_search tool replaced their search wrapper and previous_response_id replaced their history store for short sessions. They still kept their own loop for internal tools such as their CRM lookup because the API cannot run your private functions for you.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chat Completions is still supported and still widely copied by other providers. But it is a different request and response shape. Mixing the two up is a common source of bugs. You need to know what each one does and which one a library or tutorial is using.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| input | What you send. A plain string or a list of items such as messages or function_call_output items |
| instructions | Developer instructions for this request. They are not carried over automatically by previous_response_id |
| output | A list of typed items: message and function_call and reasoning and tool call items such as web_search_call |
| output_text | An SDK helper that joins the text of all message items in output |
| previous_response_id | Continue from a stored response so you do not resend the earlier turns |
| store | Whether OpenAI stores the response. It is true by default and stored responses are kept for 30 days |
| Built in tools | Tools that OpenAI runs for you such as web_search and file_search and code_interpreter and image_generation and remote MCP |

### 3.2 Fundamental principles

There are three key differences from Chat Completions. First the result is a list of typed items and not a list of choices with one message. Second state can live on the server through previous_response_id or the Conversations API. Third tools come in two kinds. Built in tools run on OpenAI's side in the same request. Function tools that you define still come back to you as function_call items and your code must run them.

![Chat completions being stateless with full history sent every turn compared with the Responses API having built-in support for state and multi-step tool use](../images/responses-api/1785911222290-834852558.png)

*Chat Completions needs the full history every turn. The Responses API can chain turns on the server with previous_response_id though earlier tokens are still billed.*

### 3.3 Important components

- Request fields: model and input and instructions and tools and max_output_tokens and reasoning (for example effort) and text (output format) and store.
- State options: send everything yourself or chain with previous_response_id or attach a long lived conversation with the conversation field.
- Response fields: id and status and output items and usage with input_tokens and output_tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Call responses.create with model and input and optional instructions and tools.
> - OpenAI runs any built in tools the model chooses such as web_search inside the same request.
> - Read response.output. If it contains function_call items run those functions in your code.
> - Send the results back as function_call_output items with the matching call_id and previous_response_id set to the last response id.
> - Repeat until there are no function calls and then read response.output_text.

### 4.2 Internal processing

When you pass previous_response_id the server loads the earlier input and output for you. You are still billed for those earlier tokens as input on every turn because the model must read them again. So server side state saves you code and bandwidth but not tokens. Instructions are also not inherited from the earlier response so send them again on each call if you need them. For conversations that must outlive the 30 day storage window use the Conversations API and pass its id in the conversation field.

![Sending an initial request to the Responses API API managing state and tool calls internally model reasoning through multiple steps final response returned with less manual orchestration](../images/responses-api/1785911223988-789909284.png)

*OpenAI runs built in tools during the request. Function tools still need a short loop in your code.*

### 4.3 Data flow

Compared with Chat Completions you send input instead of messages and instructions instead of a developer message (both still work as input items). You read output_text instead of choices[0].message.content. Function tools are defined with name and parameters at the top level of the tool object instead of nested under a function key. Structured output moves from response_format to text.format as the next lessons show.

![What the Responses API simplifies for developers including built-in state management across steps native support for multi-step tool calling and less manual orchestration code required](../images/responses-api/1785911225575-398076949.png)

*Server side state and built in tools and typed output items are the main simplifications.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Your application still owns the agent loop for its own functions and its own business rules. OpenAI owns the storage of responses and the execution of built in tools. A clean design has a thin service that calls the Responses API and runs your function tools and stores only the latest response id or conversation id per user.

![An application building an agentic experience Responses API handling state and tool orchestration internally developer focusing on application logic not low-level orchestration complex behavior achieved with simpler code](../images/responses-api/1785911227146-14865121.png)

*Your service keeps the business logic and runs your own functions while the API stores responses and runs hosted tools.*

### 5.2 Component interaction

- It follows Chat Completions from the previous lesson and keeps the same models but a different request and response shape.
- Function tools use the same JSON Schema ideas as the function calling and tool calling lessons in the Structured Outputs module.
- The next lesson covers streaming which works with both APIs but uses typed events in the Responses API.
- The structured outputs lesson after that shows the text.format field and responses.parse.

### 5.3 Scalability considerations

Server side state removes the need to ship the whole history over the network on each call. But it ties the conversation to OpenAI's storage. If you need to switch providers or keep a full audit trail you may still store history yourself and send it as input. For privacy sensitive data set store to false and pass history yourself.

### 5.4 Where it fits in production

Teams use the Responses API for agents and research assistants and tools that need web search or file search over their documents. Many keep Chat Completions for simple stateless calls and for code that must also run against other providers.

---

## 6. Examples

### 6.1 Beginner example

Here is a basic call and a follow up turn. The first call sends instructions and a question. The second call continues the conversation with previous_response_id so the earlier turn does not have to be sent again. The text will vary on each run.

```python
from openai import OpenAI

client = OpenAI()

first = client.responses.create(
    model="gpt-5-mini",
    instructions="You are a friendly tutor. Reply in at most three sentences.",
    input="What is gradient descent?",
)
print(first.output_text)

follow_up = client.responses.create(
    model="gpt-5-mini",
    previous_response_id=first.id,
    input="Explain it with a cricket example.",
)
print(follow_up.output_text)
print("tokens:", follow_up.usage.input_tokens, "in and", follow_up.usage.output_tokens, "out")
```

The output is two short answers followed by a tokens line. The second call's input_tokens includes the earlier turn even though your code did not send it. That is the billing rule from section 4.2 in action.

### 6.2 Intermediate example

Built in tools are the biggest practical gain. Add the hosted web_search tool and the model can search the web inside the same request and cite sources. No loop is needed on your side because OpenAI runs the tool.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    tools=[{"type": "web_search"}],
    input="What did RBI decide on the repo rate at its latest policy meeting? Cite sources.",
)

for item in response.output:
    print(item.type)

print(response.output_text)
```

The loop prints item types such as reasoning and web_search_call and message. Then output_text prints the answer. The message item also carries url_citation annotations that you can show as links. Hosted tools are billed per tool call on top of tokens so check the pricing page.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech company in Delhi uploads case files to a vector store and gives the model the file_search tool through the Responses API. Lawyers ask questions and get answers with file citations. For actions such as creating a case note in their own system they define a function tool. Their service runs that function and returns a function_call_output. Each user's latest conversation id is stored so a session can continue the next day.

---

## 7. Code Implementation

### 7.1 Complete implementation

Function tools are where you still write a loop. The code below is a complete function calling loop on the Responses API. It defines a train status function and sends a question and runs any function_call items and returns the results with the matching call_id and previous_response_id. To run offline a fake server plugged in through httpx.MockTransport plays the model. It prints what it receives so you can see that the second request carries only the function result.

```python
import json

import httpx
from openai import OpenAI

TRAINS = {"12951": "Mumbai Rajdhani is running 15 minutes late"}


def fake_responses_api(request):
    body = json.loads(request.content)
    print("server got:", {k: body[k] for k in ("input", "previous_response_id") if k in body})
    items = body["input"] if isinstance(body["input"], list) else []
    outputs = [i for i in items if i.get("type") == "function_call_output"]
    if outputs:
        text = f"Update: {outputs[0]['output']}."
        output = [{"type": "message", "id": "msg_2", "role": "assistant", "status": "completed",
                   "content": [{"type": "output_text", "text": text, "annotations": []}]}]
        response_id = "resp_2"
    else:
        output = [{"type": "function_call", "id": "fc_1", "call_id": "call_1", "status": "completed",
                   "name": "get_train_status", "arguments": json.dumps({"train_number": "12951"})}]
        response_id = "resp_1"
    return httpx.Response(200, json={
        "id": response_id, "object": "response", "created_at": 0, "status": "completed",
        "model": body["model"], "output": output, "parallel_tool_calls": True,
        "tool_choice": "auto", "tools": body.get("tools", []),
    })


def get_train_status(train_number):
    return TRAINS.get(train_number, "No live status found")


TOOLS = [{
    "type": "function",
    "name": "get_train_status",
    "description": "Live running status of an Indian Railways train",
    "parameters": {
        "type": "object",
        "properties": {"train_number": {"type": "string"}},
        "required": ["train_number"],
        "additionalProperties": False,
    },
    "strict": True,
}]

client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_responses_api)),
)

response = client.responses.create(
    model="gpt-5-mini",
    instructions="Answer questions about Indian trains. Use tools for live data.",
    input="Is train 12951 on time?",
    tools=TOOLS,
)

while True:
    calls = [item for item in response.output if item.type == "function_call"]
    if not calls:
        break
    results = []
    for call in calls:
        args = json.loads(call.arguments)
        print(f"model asked for {call.name}({args})")
        results.append({
            "type": "function_call_output",
            "call_id": call.call_id,
            "output": get_train_status(**args),
        })
    response = client.responses.create(
        model="gpt-5-mini",
        previous_response_id=response.id,
        input=results,
        tools=TOOLS,
    )

print("final answer:", response.output_text)
```

Output:

```text
server got: {'input': 'Is train 12951 on time?'}
model asked for get_train_status({'train_number': '12951'})
server got: {'input': [{'type': 'function_call_output', 'call_id': 'call_1', 'output': 'Mumbai Rajdhani is running 15 minutes late'}], 'previous_response_id': 'resp_1'}
final answer: Update: Mumbai Rajdhani is running 15 minutes late.
```

### 7.2 Code explanation

- TOOLS uses the Responses API function shape with type and name and parameters at the top level. strict true asks the model to follow the schema exactly.
- The first response contains a function_call item with a call_id and JSON arguments. The model does not run the function. Your code does.
- Each result goes back as a function_call_output item with the same call_id. previous_response_id lets the server remember the question and the call.
- The while loop handles models that call several tools or call tools in several rounds. It stops when the output has no function calls.
- To use the real API remove base_url and http_client and set OPENAI_API_KEY. The loop does not change.

### 7.3 Best coding practices

- Read response.output_text for plain answers and walk response.output when tools or reasoning are involved.
- Send instructions on every call because previous_response_id does not carry them over.
- Set store to false for sensitive data and send history yourself.
- Validate function arguments before running them because they come from the model.
- Cap the number of loop rounds or set max_tool_calls so a confused model cannot loop forever.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python and JavaScript SDKs with client.responses.create and responses.parse and responses.stream.
- The OpenAI Agents SDK which builds agents with handoffs and guardrails on top of the Responses API.
- LangChain's ChatOpenAI which can use the Responses API with use_responses_api=True.

### 8.2 Frameworks

Agent frameworks such as the OpenAI Agents SDK and LangGraph run the tool loop for you. Learn the raw loop first as shown in section 7 so you understand what the framework is doing.

### 8.3 Tools

The OpenAI Playground and the logs page in the dashboard show stored responses with every output item. This is the quickest way to see which tools ran and what they returned.

### 8.4 When to use each

Choose the Responses API for new OpenAI projects and anything that needs built in tools or reasoning models or server side state. Choose Chat Completions when the code must also run against other providers or local servers that only speak that format.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Built in tools such as web_search and file_search and code_interpreter run inside one request.
- Server side state through previous_response_id or conversations removes history plumbing from your code.
- Typed output items make tool calls and reasoning and citations easy to handle.
- New OpenAI features land here first.

### 9.2 Drawbacks

- Fewer non OpenAI servers support it than Chat Completions so portability is lower.
- Server side state is stored by OpenAI which may not fit strict data rules unless you set store to false.
- Chained turns still bill all earlier tokens as input so long conversations still get expensive.
- Your own function tools still need a loop in your code.

### 9.3 Trade-offs

The Responses API trades some portability for less plumbing and access to hosted tools. For OpenAI only apps this is usually a good trade. For multi provider apps a common pattern is the Responses API for OpenAI and a thin adapter for the others.

### 9.4 Common mistakes

- Assuming the API runs your own functions. It only runs built in tools.
- Reading choices[0].message.content out of habit. The Responses API has output and output_text instead.
- Expecting instructions to carry over with previous_response_id.
- Forgetting the call_id when returning a function result.
- Assuming server side state makes long chats free. Earlier turns are billed as input every time.

---

## 10. Best Practices

### 10.1 Industry standards

OpenAI's own guides and the Agents SDK use the Responses API for new work. The common pattern is instructions on every call and previous_response_id or a conversation for state and built in tools where they fit and your own function tools for private systems.

### 10.2 Optimization techniques

Keep instructions and tool definitions stable across calls so that prompt caching can reuse them. Use the compact endpoint or summarise old turns when a conversation grows very long.

### 10.3 Performance recommendations

Use built in tools only when needed because each hosted tool call adds cost and latency. Set max_output_tokens and choose a reasoning effort that matches the task.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI launched the Responses API in March 2025 together with built in web search and file search and computer use tools. It recommends the Responses API for new projects and continues to support Chat Completions.

### 11.2 OpenAI Agents SDK

OpenAI's open source Agents SDK for Python and JavaScript uses the Responses API by default. It adds an agent loop with handoffs between agents and guardrails and tracing.

### 11.3 Assistants API migration

OpenAI deprecated the older Assistants API and published a migration guide to the Responses API and Conversations API. Assistants threads map to conversations and runs map to responses.

### 11.4 Microsoft

Azure OpenAI supports the Responses API for OpenAI models deployed on Azure so the same code works with an Azure endpoint and credentials.

### 11.5 LangChain

LangChain's ChatOpenAI can switch to the Responses API with use_responses_api=True. This gives LangChain and LangGraph apps access to built in tools and reasoning items.

### 11.6 Open source servers

Some open source inference servers such as vLLM have added a /v1/responses endpoint particularly for OpenAI's open weight gpt-oss models. Support is narrower than for Chat Completions so check each server's documentation.

### 11.7 Production architecture

A typical production setup has an agent service that calls responses.create with instructions and tools. It runs function tools in a loop with a round limit and stores the latest response or conversation id per user. It logs output items and usage for every call.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Port a small Chat Completions chatbot to the Responses API and add one built in tool and one function tool.

### 12.2 Step-by-step implementation

1. Rewrite a basic chat call using input and instructions and output_text.
2. Replace your history list with previous_response_id and confirm the model remembers earlier turns.
3. Add the web_search tool and print the url_citation annotations of the answer.
4. Add a function tool for your own data such as a fake order status lookup and write the function_call loop from section 7.
5. Compare usage.input_tokens per turn with and without chaining to see that earlier tokens are still billed.

### 12.3 Production-ready approach

A production ready version sends instructions every time and limits loop rounds. It validates function arguments and decides store per data type. It logs response ids and tool calls and stores conversation ids so sessions survive restarts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are reading output_text when the model actually returned a function_call (output_text is then empty) and returning a function result with the wrong call_id. Another is losing instructions after the first turn because they were not resent.

### 13.2 Debugging techniques

Print the type of each item in response.output to see exactly what happened. Look up the response id in the dashboard logs when store is true. For a missing context check whether previous_response_id was actually passed.

### 13.3 Monitoring

Track tool calls per response and loop rounds per user request and input tokens per turn. A rise in rounds can mean a tool keeps failing and the model keeps retrying it.

### 13.4 Logging

Log the response id and status and output item types and usage and any tool errors. The response id lets you find the full stored response later.

### 13.5 Security

Treat function_call arguments as untrusted input and validate them. Be careful with web_search results and remote MCP servers because fetched content can carry prompt injection. Set store to false when you must not keep data with the provider.

### 13.6 Cost optimization

Chained turns re-bill earlier tokens so trim or compact long conversations. Hosted tools have their own per call price. Enable them only for requests that need them.

---

## 14. Summary

### 14.1 Key takeaways

- The Responses API returns a list of typed output items and an output_text helper.
- State can stay on the server with previous_response_id or conversations but earlier tokens are still billed.
- Built in tools run on OpenAI's side. Your own function tools come back as function_call items for your code to run.

### 14.2 Important points to remember

- OpenAI recommends the Responses API for new projects. Chat Completions remains supported.
- Resend instructions on every call and match each function result to its call_id.
- Responses are stored for 30 days by default. Set store to false for sensitive data.
- The next lesson covers streaming responses for both APIs.

### 14.3 Quick revision

The Responses API is OpenAI's recommended interface for new work. It returns typed output items and offers server side state and built in tools while your own functions still run in your loop. The next lesson covers streaming responses.

