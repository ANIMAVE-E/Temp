# Request Messages

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/request-messages

The previous lesson covered JSON-RPC the foundation MCP is built on. This lesson examines request messages in full technical depth going well beyond the introductory coverage back in Module 2.

![A request message made up of an id a method and params](../images/request-messages/1785824644263-998385773.png)

*This diagram shows the anatomy of a request message.*

---

## 1. Introduction

### 1.1 What is it?

A request message is a JSON-RPC object that asks the other side to do something and expects exactly one reply. It has three required fields jsonrpc id and method plus an optional params object that carries the arguments. Clients send most requests but servers can send them too such as sampling/createMessage when a server asks the host's model for a completion.

### 1.2 Why does it exist?

Precise rules for each field ensure every MCP implementation regardless of language or SDK constructs and parses requests identically.

### 1.3 Why should you learn it?

Deep familiarity with request message anatomy is essential for anyone building a custom MCP client or server implementation or debugging protocol-level issues.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A legal contract has precisely defined fields each with its own strict format so it can be interpreted unambiguously by any party reading it. A request message has similarly precise field definitions so any MCP implementation can interpret it correctly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Two independently built MCP implementations one in Python and one in TypeScript need to construct and parse requests identically for interoperability. Precise field-level rules make this possible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every tool call resource read and discovery operation covered throughout this entire course is at the protocol level exactly one of these precisely structured request messages.

---

## 3. Core Concepts

### 3.1 Key terminology

| Field | Rule |
|---|---|
| jsonrpc | Always exactly the string 2.0 |
| id | A string or an integer. Never null and never reused by the same sender within a session |
| method | The operation name such as tools/call or resources/read or ping |
| params | Optional. In MCP it is always an object of named fields and it may carry a reserved _meta key |

### 3.2 Fundamental principles

A full request message has a fixed jsonrpc field a unique id and a method string. The params object is optional and is simply left out when a method needs no arguments.

![A request message with jsonrpc fixed at 2.0 id as a unique number or string method as a namespaced string and params as an object or array](../images/request-messages/1785822217044-549701824.png)

*This exact anatomy is precisely what every compliant MCP request must follow and understanding each field's rules is essential for protocol-level work.*

### 3.3 Important components

- Method namespacing covered in this lesson as how MCP organizes its many different method names.
- The params field covered here as it can take two different valid shapes.
- Id generation covered here as how a client ensures every request gets a unique identifier.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client determines which operation it needs such as calling a tool or reading a resource.
> - It selects the correct namespaced method name for that operation.
> - It generates a unique id ensuring no collision with any other currently pending request.
> - It builds the params object with the specific arguments that method requires and sends the complete request.

### 4.2 Internal processing

Most MCP method names follow a namespace/action pattern like tools/list resources/read and prompts/get which groups related operations together. A few core methods such as initialize and ping have no prefix at all. Method names are case sensitive and must match the specification exactly.

![tools slash list resources slash read and prompts slash get as namespaced method names](../images/request-messages/1785822218634-554002780.png)

*This namespacing convention is exactly what keeps MCP's growing set of method names organized and unambiguous as the protocol has grown across the primitives covered in Module 2.*

### 4.3 Data flow

Plain JSON-RPC 2.0 allows params to be an object of named values or an array of positional values. MCP uses only the object form so every argument is labelled by name. A request that sends params as an array is not a valid MCP request.

![Named params as an object and positional params as an array as the two params field shapes](../images/request-messages/1785822220187-828469376.png)

*Plain JSON-RPC allows both shapes but MCP requests always use the named object style. Every argument stays labelled and self-documenting and the order of fields never matters.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sender must give every request an id that it has not used before in the same session. A simple monotonic counter or a UUID both satisfy this rule. The MCP specification is stricter than plain JSON-RPC here since it forbids reusing an id even after the earlier request has been answered.

![A client generating a unique id per request using a monotonic counter or a UUID](../images/request-messages/1785822221768-548587899.png)

*This id generation strategy is exactly what enables the response matching mechanism first introduced in Module 2 now understood at its full technical depth.*

### 5.2 Component interaction

- The next lesson covers response messages examining the exact anatomy of a reply in similar technical depth.
- This connects directly to message ids covered later in this module examining id generation and uniqueness guarantees more deeply.
- It also connects to every tool resource and prompt operation covered throughout Modules 6 7 and 8 each ultimately a specific request method.

### 5.3 Scalability considerations

A well-designed id generation strategy avoids collisions even under high request volume with many concurrent in-flight requests.

### 5.4 Where it fits in production

Every single operation in a production MCP system from a simple discovery call to a complex tool invocation is built from a precisely structured request message like this.

---

## 6. Examples

### 6.1 Beginner example

Constructing a simple tools/list request with empty params.

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/list"
}
```

There is no params field because tools/list needs no arguments on the first page. To fetch the next page the client adds params with a cursor value that the previous response returned.

### 6.2 Intermediate example

Constructing a tools/call request with a nested params object carrying a tool name and its arguments.

```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "tools/call",
  "params": {
    "name": "get_weather",
    "arguments": {"city": "Bengaluru"},
    "_meta": {"progressToken": "weather-2"}
  }
}
```

The name field picks the tool and arguments holds the values that must match the tool's input schema. The optional _meta object is reserved for protocol metadata. Here it carries a progressToken so the server can send progress notifications tied to this request.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production MCP client library generates request ids using a simple thread-safe incrementing counter guaranteeing uniqueness even when many requests are constructed concurrently across different parts of an application.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration that builds two well-formed requests and checks each one against the JSONRPCRequest model from the official MCP Python SDK.

```python
import itertools
import json

from pydantic import ValidationError
from mcp.types import JSONRPCRequest

id_counter = itertools.count(1)


def build_request(method, params=None):
    request = {"jsonrpc": "2.0", "id": next(id_counter), "method": method}
    if params is not None:
        request["params"] = params
    return request


list_request = build_request("tools/list")
call_request = build_request("tools/call", {
    "name": "get_weather",
    "arguments": {"city": "Bengaluru"},
})

for request in (list_request, call_request):
    JSONRPCRequest.model_validate(request)
    print(json.dumps(request))

bad_request = {"jsonrpc": "2.0", "id": None, "method": "tools/list"}
try:
    JSONRPCRequest.model_validate(bad_request)
except ValidationError:
    print("rejected: id must be a string or an integer")

# Output:
# {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
# {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "get_weather", "arguments": {"city": "Bengaluru"}}}
# rejected: id must be a string or an integer

```

### 7.2 Code explanation

- itertools.count gives a monotonically increasing id so no id is ever reused within this session.
- build_request leaves params out when a method has no arguments instead of sending an empty or null value.
- JSONRPCRequest.model_validate checks each message against the SDK's own request model and it rejects the request whose id is null.

### 7.3 Best coding practices

- Use a collision-free id strategy and never reuse an id within a session even after its response has arrived.
- Always send params as an object since MCP does not accept positional arrays and omit params entirely when a method takes no arguments.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs handling id generation and request construction correctly and automatically.
- General JSON-RPC libraries that implement this exact same request anatomy for non-MCP use cases too.

### 8.2 Frameworks

Most frameworks hide request construction behind high-level methods. In the Python SDK 2.x for example Client.call_tool and Client.list_tools build the tools/call and tools/list requests and pick the ids for you.

### 8.3 Tools

MCP Inspector displays the exact request message sent for every operation useful for studying real request anatomy in practice.

### 8.4 When to use each

Rely on the SDK for request construction in normal development studying raw request anatomy specifically when doing protocol-level debugging or building custom tooling.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Precise field rules ensure interoperability between independently built MCP implementations.
- Namespaced method names keep a growing set of operations clearly organized.

### 9.2 Drawbacks

- Hand-constructing raw requests requires careful attention to these precise formatting rules.
- A poor id generation strategy can risk collisions under high concurrent request volume.

### 9.3 Trade-offs

Precise strict request formatting trades some added rigor for guaranteed interoperability across every compliant MCP implementation.

### 9.4 Common mistakes

- Reusing an id within the same session. MCP forbids this even after the earlier request has been answered.
- Sending a method the receiver does not implement or misspelling one such as tool/call instead of tools/call. The receiver answers with error -32601 Method not found.
- Sending params as an array or setting id to null. Neither is a valid MCP request and the receiver rejects it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always relies on SDK-level request construction never hand-building raw requests for production code.

### 10.2 Optimization techniques

Use a simple efficient id generation strategy like a monotonic counter avoiding unnecessary overhead like generating a full UUID when not needed.

### 10.3 Performance recommendations

Keep params payloads focused and minimal since large request bodies add unnecessary serialization and transmission overhead.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP and released it as an open standard in November 2024. Claude Desktop and Claude Code act as MCP hosts and every tool call they make reaches a server as a tools/call request message with exactly this anatomy.

### 11.2 OpenAI

The OpenAI Agents SDK can connect an agent to MCP servers over stdio or Streamable HTTP. It lists tools with a tools/list request and runs them with tools/call so the requests it sends follow the same rules covered here.

### 11.3 Google

Google co-maintains the official Go SDK for MCP and Gemini CLI can connect to MCP servers. Both build request messages with a jsonrpc field a unique id a method and an object params value.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. Whatever the language the request that leaves the client has the same JSON shape.

### 11.5 Amazon

AWS Labs publishes a set of open source MCP servers for AWS services on GitHub. Those servers receive standard request messages from any compliant client which is exactly why a precise request format matters.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose sends ordinary JSON-RPC request messages to each extension server so any server that follows the specification works with it.

### 11.7 Production architecture

Every production MCP client regardless of implementation constructs requests following this exact same precise anatomy.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple request builder that correctly generates unique ids and validates method names against a namespaced pattern.

### 12.2 Step-by-step implementation

1. Build a function that constructs a fully compliant request message.
2. Add a unique id generator using a monotonic counter.
3. Validate that the method field follows a proper namespaced pattern.
4. Construct requests for tools/list and tools/call and confirm both are correctly formatted.

### 12.3 Production-ready approach

A production-ready approach relies on the SDK for request construction treating manual request building strictly as a learning or debugging exercise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in custom implementations is an id generator that is not thread-safe causing collisions under concurrent request construction.

### 13.2 Debugging techniques

When investigating a mismatched response capture the raw request and confirm its id method and params are all correctly formed.

### 13.3 Monitoring

Track request volume broken down by method name giving visibility into which operations are used most frequently.

### 13.4 Logging

Log the full request anatomy id method and params for any request involved in a debugging investigation.

### 13.5 Security

Validate the params field strictly against the expected shape for each method rejecting malformed requests before they reach handler logic.

### 13.6 Cost optimization

Keep params payloads minimal and avoid unnecessary data in requests reducing serialization and transmission cost.

---

## 14. Summary

### 14.1 Key takeaways

- A request message has three required fields jsonrpc id and method plus an optional params object.
- Most method names follow a namespace/action pattern like tools/call or resources/read while a few core ones such as ping have no prefix.
- A unique id per request is essential for correct response matching and MCP never allows an id to be reused within a session.

### 14.2 Important points to remember

- MCP always sends params as an object of named fields never as a positional array.
- Rely on the SDK for request construction rather than hand-building requests in production code.
- The next lesson covers response messages the exact anatomy of a reply.

### 14.3 Quick revision

A request message has three required fields jsonrpc id and method plus an optional params object. Its id is a string or an integer that is never null and never reused within a session. Understanding this exact anatomy is essential for protocol-level MCP work. The next lesson covers response messages the exact anatomy of a reply.

