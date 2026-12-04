# Response Messages

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/response-messages

The previous lesson covered request messages in full technical depth. This lesson covers response messages with the same level of detail examining exactly how a server replies to a completed request.

![A response message carrying either a result or an error](../images/response-messages/1785824645808-693020347.png)

*This diagram shows the anatomy of a response message.*

---

## 1. Introduction

### 1.1 What is it?

A response message is a JSON-RPC object with a jsonrpc field a matching id and either a result field on success or an error field on failure never both. In MCP the result is always an object. A method with nothing useful to return such as ping still replies with an empty object {}.

### 1.2 Why does it exist?

A precisely structured response gives the client an unambiguous machine-parseable outcome for every single request it sends.

### 1.3 Why should you learn it?

Correctly handling every possible response shape including specific error codes is essential for building an MCP client or server that behaves reliably in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shipping confirmation email either includes a tracking number for a successful order or a clear explanation of why the order failed never a vague ambiguous mix of both. A response message follows this same strict either-or pattern.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application needs to reliably distinguish a successful tool result from a failure using a consistent machine-parseable structure rather than trying to infer success or failure from inconsistent ad hoc response shapes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Standard error codes covered later in this lesson let any MCP client handle common failure categories consistently without needing custom logic per server.

---

## 3. Core Concepts

### 3.1 Key terminology

| Field | Rule |
|---|---|
| jsonrpc | Always exactly the string 2.0 |
| id | Must exactly match the id of the original request. It is null only when the request's id could not be read such as after a parse error |
| result | Present only on success. Always an object whose shape depends on the method |
| error | Present only on failure. Contains a numeric code a message and optional data |

### 3.2 Fundamental principles

A full response message includes a fixed jsonrpc field an id matching the original request and either a result on success or an error on failure.

![A response message with jsonrpc fixed at 2.0 id matching the original request and either result on success or error on failure](../images/response-messages/1785822317990-36056553.png)

*This exact anatomy is precisely what every compliant MCP response must follow mirroring the same rigor covered for requests in the previous lesson.*

### 3.3 Important components

- The error object structure covered in this lesson as the standard shape for failure details.
- The result field covered here as flexible in shape depending on the originating method.
- Standard error codes covered here as a shared vocabulary for common failure categories.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server finishes processing a request either succeeding or encountering a failure.
> - On success it builds a response with the result field populated with the appropriate data.
> - On failure it builds a response with an error field containing a code a message and optionally extra data.
> - Either way the response includes the exact same id as the original request letting the client match it correctly.

### 4.2 Internal processing

An error object always includes a numeric code and a human readable message with an optional data field carrying additional detail.

![An error object with a code as a number a message as human readable text and optional data for extra detail](../images/response-messages/1785822319850-468849669.png)

*This structured error format is exactly what lets any MCP client handle failures consistently regardless of which server or specific handler produced the error.*

### 4.3 Data flow

The shape of the result field depends entirely on which method the original request called so a tools/call result looks different from a resources/read result.

![tools slash call result resources slash read result and tools slash list result each with a different result field shape](../images/response-messages/1785822321745-195340069.png)

*This flexibility is exactly why the client needs to know which method a response corresponds to before it can correctly interpret the result field's specific shape.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

JSON-RPC defines five standard error codes. -32700 is a parse error -32600 an invalid request -32601 method not found -32602 invalid params and -32603 an internal error. These give MCP a shared vocabulary for common failure categories.

![Parse error at negative 32700 method not found at negative 32601 and invalid params at negative 32602 as standard JSON-RPC error codes](../images/response-messages/1785822323349-481972956.png)

*These standard codes are what the error responses lesson later in this module builds on giving every MCP client a shared vocabulary for handling common failures.*

### 5.2 Component interaction

- The next lesson covers notifications messages with no expected reply contrasted directly against these request-response pairs.
- This connects directly to error responses covered later in this module examining MCP-specific error scenarios in more depth.
- It also connects to tool results covered in Module 7 MCP Tools where a failed tool run comes back as a normal result with isError set to true.

### 5.3 Scalability considerations

Standard error codes let client-side error handling logic stay generic and reusable across many different servers and methods.

### 5.4 Where it fits in production

Every single operation in a production MCP system produces exactly one of these precisely structured response messages whether successful or not.

---

## 6. Examples

### 6.1 Beginner example

Constructing a simple successful response for a completed tools/call request.

```json
{
  "jsonrpc": "2.0",
  "id": 7,
  "result": {
    "content": [{"type": "text", "text": "28 C and clear in Bengaluru"}],
    "isError": false
  }
}
```

The id 7 tells the client which pending tools/call request this answers. The result object follows the tools/call result shape with a content list and an isError flag.

### 6.2 Intermediate example

Constructing an error response using a standard error code for an invalid params scenario.

```json
{
  "jsonrpc": "2.0",
  "id": 8,
  "error": {
    "code": -32602,
    "message": "Invalid params",
    "data": {"missing": ["uri"]}
  }
}
```

Here a resources/read request arrived without its required uri. The server answers with the standard -32602 code and uses the optional data field to say exactly what was missing. There is no result field at all.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production MCP client maps standard error codes to specific retry behavior automatically retrying a transient failure but immediately surfacing a method not found error as a clear non-retryable bug.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration that builds a success response and two error responses then checks them with the official MCP Python SDK models.

```python
from mcp.types import JSONRPCError, JSONRPCResponse


def build_success_response(request_id, result):
    return {"jsonrpc": "2.0", "id": request_id, "result": result}


def build_error_response(request_id, code, message, data=None):
    error = {"code": code, "message": message}
    if data is not None:
        error["data"] = data
    return {"jsonrpc": "2.0", "id": request_id, "error": error}


success = build_success_response(1, {"content": [{"type": "text", "text": "28 C and clear"}], "isError": False})
bad_params = build_error_response(2, -32602, "Invalid params", {"missing": ["uri"]})
parse_failure = build_error_response(None, -32700, "Parse error")

JSONRPCResponse.model_validate(success)
for response in (bad_params, parse_failure):
    JSONRPCError.model_validate(response)


def describe(response):
    if "error" in response:
        error = response["error"]
        return f"id {response['id']} failed: {error['code']} {error['message']}"
    return f"id {response['id']} succeeded with keys {sorted(response['result'])}"


for response in (success, bad_params, parse_failure):
    print(describe(response))

# Output:
# id 1 succeeded with keys ['content', 'isError']
# id 2 failed: -32602 Invalid params
# id None failed: -32700 Parse error

```

### 7.2 Code explanation

- build_success_response wraps a method-specific result object with the matching id and jsonrpc version.
- build_error_response uses a standard JSON-RPC code and only adds data when there is extra detail to share.
- The parse error uses a null id because the server could not read the original request and so cannot know its id.
- JSONRPCResponse and JSONRPCError from mcp.types confirm that each message has a valid shape.

### 7.3 Best coding practices

- Use standard JSON-RPC error codes for common failure categories rather than inventing custom codes unnecessarily.
- Always include a clear human readable error message since it directly aids debugging.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs converting error responses into idiomatic exceptions automatically.
- General JSON-RPC libraries implementing this exact same standard error code vocabulary.

### 8.2 Frameworks

In the Python SDK 2.x MCPServer (the new name of FastMCP) turns an exception raised inside a tool into a tools/call result with isError set to true. Protocol-level problems such as an unknown resource URI come back as proper JSON-RPC error responses with a standard code.

### 8.3 Tools

MCP Inspector clearly displays whether a given response was a success or an error along with the full error details.

### 8.4 When to use each

Rely on the SDK's automatic error wrapping for normal development studying raw response anatomy specifically for protocol-level debugging.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A strict result-or-error structure removes any ambiguity about a request's outcome.
- Standard error codes let client error handling logic stay generic and reusable.

### 9.2 Drawbacks

- The result field's flexible method-dependent shape requires the client to know what to expect for each method.
- Overly generic error messages can make debugging a specific failure more difficult.

### 9.3 Trade-offs

Strict response structure trades some upfront rigor for dramatically more reliable predictable error handling across an entire system.

### 9.4 Common mistakes

- Constructing a response with both a result and an error field violating the strict either-or rule.
- Using a made-up error code instead of a standard one when a standard code already fits the situation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always uses standard JSON-RPC error codes for common failure categories reserving custom codes for MCP-specific scenarios.

### 10.2 Optimization techniques

Write clear specific error messages since they directly determine how quickly a failure can be diagnosed and fixed.

### 10.3 Performance recommendations

Fail fast with a clear error response rather than letting a request hang when a server already knows it cannot succeed.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and maintains the official Python and TypeScript SDKs. Their client sessions match every incoming response to its pending request by id and raise an error object as an exception.

### 11.2 OpenAI

The OpenAI Agents SDK connects agents to MCP servers and reads each tools/call response. A result with isError set to true is passed back to the model as tool output so the model can react to it.

### 11.3 Google

Google co-maintains the official Go SDK for MCP and Gemini CLI can connect to MCP servers. Both read the same result or error structure described in this lesson.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. A JSON-RPC error from a server reaches these clients with the same code message and data fields.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. Like every compliant server they answer each request with exactly one result or error response.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose relies on the strict result or error rule to tell a successful extension call from a failed one.

### 11.7 Production architecture

Every production MCP server constructs responses following this exact structure using standard error codes wherever they apply.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small server whose tool can fail and a client that handles all three outcomes correctly: a normal result a result with isError true and a JSON-RPC error response.

### 12.2 Step-by-step implementation

1. Build a tool that succeeds with valid input and raises a clear error for bad input such as dividing by zero.
2. Call it with valid input and confirm the response has a result with isError false.
3. Call it with bad input and confirm the response is still a result but with isError true and a readable message.
4. Read a resource URI that does not exist and confirm this time the response has an error field with a standard code instead of a result.

### 12.3 Production-ready approach

A production-ready approach uses standard error codes consistently and always includes a clear actionable error message.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a custom server implementation accidentally including both a result and an error field in the same response violating the strict either-or rule.

### 13.2 Debugging techniques

When a client behaves unexpectedly after a response validate the raw response against the strict result-or-error structure first.

### 13.3 Monitoring

Track error responses broken down by error code giving clear visibility into which failure categories are most common.

### 13.4 Logging

Log the full error object code message and any extra data for every failed request during debugging.

### 13.5 Security

Avoid leaking sensitive internal details through the error message or data fields especially for externally facing servers.

### 13.6 Cost optimization

Clear standard error responses reduce wasted engineering time diagnosing ambiguous or inconsistent failure scenarios.

---

## 14. Summary

### 14.1 Key takeaways

- A response message includes a matching id and either a result or an error never both.
- The error object includes a standard numeric code a message and optional extra data.
- The result field's shape depends entirely on the originating method.

### 14.2 Important points to remember

- Standard JSON-RPC error codes give every MCP client a shared vocabulary for common failures.
- Always include clear specific error messages to aid debugging.
- The next lesson covers notifications messages with no expected reply.

### 14.3 Quick revision

A response message always includes a matching id and either a result on success or a standard-format error on failure never both. The next lesson covers notifications messages with no expected reply contrasted directly against this request-response pattern.

