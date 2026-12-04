# MCP TypeScript SDK

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-typescript-sdk

The previous lesson covered the MCP Python SDK the official library for building MCP servers and clients in Python. This lesson covers its sibling the MCP TypeScript SDK the official library for building MCP servers and clients in Node and TypeScript that brings the same ideas to teams working in a JavaScript based stack.

![A TypeScript developer writing a typed function registered as a tool the SDK generating a schema from its types and a host application receiving protocol messages](../images/mcp-typescript-sdk/1785839950986-719486012.png)

*This is what the TypeScript SDK does at its core: it turns a typed function into a fully described protocol correct MCP tool using the same type information the compiler already checks.*

---

## 1. Introduction

### 1.1 What is it?

The MCP TypeScript SDK is the official library published on npm for building MCP servers and clients in Node and TypeScript. It provides a McpServer class with methods for registering tools resources and prompts along with a Client class for connecting to other MCP servers. All of it is built on the same protocol described in the specification that the Python SDK also implements.

One naming detail matters when you read older tutorials. Version 1 of the SDK shipped as a single npm package called @modelcontextprotocol/sdk with deep imports such as @modelcontextprotocol/sdk/server/mcp.js. The current stable line is version 2 and it is split into separate packages: @modelcontextprotocol/server for building servers and @modelcontextprotocol/client for building clients with optional adapters such as @modelcontextprotocol/express and @modelcontextprotocol/node. The ideas are the same in both versions but the import paths differ so always check which version a code sample was written for.

### 1.2 Why does it exist?

A large share of web and backend tooling is written in TypeScript not Python. Rather than every JavaScript team reimplementing MCP’s JSON-RPC messages schema generation and transport handling from scratch the TypeScript SDK exists to give that ecosystem the same reference quality implementation Python developers already had.

### 1.3 Why should you learn it?

If a team’s existing services are written in Node building the MCP server in TypeScript avoids introducing a second language just for that one integration. Learning this SDK also makes it far easier to read and evaluate the many community MCP servers published as npm packages since a large share of them are built on it directly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A frontend platform team already runs a Node backend for their internal admin dashboard. When they want an AI assistant to answer questions about deployment status they add a small MCP server directly in TypeScript reusing the same database client and internal libraries their existing backend already uses.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Forcing a Node focused team to write and maintain a separate Python service just to expose one or two tools to an assistant adds real overhead: a new deployment pipeline a new runtime to patch and a new set of internal libraries to reimplement or wrap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Because the TypeScript SDK implements the same protocol as the Python SDK an assistant cannot tell which language a server was built in. Teams can pick whichever SDK matches their existing stack without giving up any protocol capability.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| McpServer | The main class representing an MCP server with methods to register tools resources and prompts |
| Zod schema | A runtime validation schema used by the SDK to describe a tool’s expected arguments and generate JSON schema from it |
| registerTool | The method used to add a tool handler to an McpServer instance along with its Zod schema and description |
| Transport | The object handling how JSON-RPC messages move between server and client such as stdio or streamable HTTP |
| Client | The SDK class used to connect to and call another MCP server useful when building an MCP aware application |

### 3.2 Fundamental principles

Where the Python SDK generates schemas from type hints the TypeScript SDK generates them from runtime schema objects since TypeScript’s own types disappear at compile time and cannot be inspected the way Python’s can. Zod is the usual choice and version 2 of the SDK also accepts other Standard Schema libraries. A developer defines a schema such as z.object({ item: z.string() }) for a tool’s arguments once and the SDK uses it both to validate incoming calls and to produce the JSON schema clients see. Zod also infers the TypeScript type of the handler’s arguments from that same schema so the compiler checks your handler code too.

![An McpServer instance connected to tool handlers resource handlers prompt handlers and a transport layer supporting stdio and streamable HTTP](../images/mcp-typescript-sdk/1785839952968-96065402.png)

*The shape is the same as the Python SDK from the previous lesson: handlers registered on a central server object with a transport layer the SDK manages underneath them.*

### 3.3 Important components

- The McpServer instance created once per server and configured with a name and version.
- Zod schemas attached to each tool that double as both validation and documentation.
- The transport chosen when the server starts mirroring the stdio and HTTP options covered in the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

Setting up a TypeScript SDK server follows a short repeatable sequence.

> 💡 **Step-by-step workflow**
> 
> - Install the SDK package from npm alongside Zod.
> - Create an McpServer instance with a name and version.
> - Define a Zod schema and handler function for each tool.
> - Register each tool resource or prompt on the server instance.
> - Connect a transport and start the server.

### 4.2 Internal processing

When a call tool request arrives the SDK finds the registered handler by name parses the incoming arguments through that tool’s Zod schema and rejects the call with a clear error if validation fails. Only validated arguments ever reach the actual handler function.

- Incoming JSON-RPC messages are parsed and dispatched to the matching handler.
- Zod validates arguments before the handler function executes.
- The handler’s return value is wrapped into the JSON-RPC response format automatically.

### 4.3 Data flow

As with the Python SDK every call is a simple round trip: a request comes in gets routed to a handler the handler runs and returns and the SDK serializes that return value back to the caller.

![An MCP client sending a JSON-RPC request through the SDK router to a TypeScript tool handler then back through a serializer to a JSON-RPC response](../images/mcp-typescript-sdk/1785839954493-331558222.png)

*This request and response cycle matches the Python SDK’s exactly since both implement the same underlying protocol.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An McpServer holds registered handlers behind whichever transport the process chooses to use.

![An McpServer instance with registered tool resource and prompt handlers connected to a transport layer that supports stdio or streamable HTTP reaching a host application](../images/mcp-typescript-sdk/1785839956117-706142780.png)

*A server built this way can switch from local stdio to remote HTTP with a small code change since the handlers themselves do not know which transport is active.*

### 5.2 Component interaction

Handlers are plain async functions so they can call any existing Node library hit a database or call another internal service exactly as a normal Express or Fastify route handler would. The McpServer instance simply calls the function and waits for a promise to resolve.

### 5.3 Scalability considerations

Node’s single threaded event driven model means a TypeScript SDK server handles many concurrent tool calls well as long as handlers avoid blocking synchronous work. This is the same guidance that applies to any Node service. When one process is not enough the horizontal scaling patterns from the Production MCP module apply unchanged.

### 5.4 Where it fits in production

In production a TypeScript SDK server commonly runs as just another service in a Node based backend. It is deployed the same way as existing APIs and an MCP gateway or host application routes assistant requests to it over HTTP. In version 2 the createMcpHandler function turns a server factory into an HTTP handler with a web standard fetch face for Cloudflare Workers Deno or Bun and the @modelcontextprotocol/node adapter mounts it inside Express or plain node:http.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful server creates an McpServer and registers one tool that adds two numbers. The tool’s Zod schema has two numeric arguments and the server listens on a stdio transport. Running it and pointing the MCP Inspector covered in the next lesson at it shows the add tool immediately.

```typescript
import { McpServer } from "@modelcontextprotocol/server";
import { StdioServerTransport } from "@modelcontextprotocol/server/stdio";
import { z } from "zod";

const server = new McpServer({ name: "calculator", version: "1.0.0" });

server.registerTool(
  "add",
  {
    description: "Add two numbers and return the sum",
    inputSchema: z.object({ a: z.number(), b: z.number() }),
  },
  async ({ a, b }) => ({
    content: [{ type: "text", text: String(a + b) }],
  })
);

await server.connect(new StdioServerTransport());

// Calling add with { "a": 2, "b": 3 } returns:
// { "content": [{ "type": "text", "text": "5" }] }
```

Top level await works here because the file is an ES module. Set "type": "module" in package.json and compile with tsc using module NodeNext or run the file with a tool such as tsx.

### 6.2 Intermediate example

A more complete server registers tools for searching a product catalog and fetching order details backed by real database calls. It also exposes a resource such as a readme or a JSON snapshot of data through registerResource. All handlers are async functions that call the team’s existing internal data access layer. The complete implementation in section 7 shows the tool plus resource pattern in runnable form.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team building on an existing Node monorepo adds an MCP server package that reuses their internal API client library directly. Tools expose read only operations against their user management service running behind the same reverse proxy and authentication middleware as their other internal APIs.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a small McpServer with one tool and one resource then runs it over stdio. It uses version 2 of the SDK so install it with npm install @modelcontextprotocol/server zod and run it as an ES module.

```typescript
import { McpServer } from "@modelcontextprotocol/server";
import { StdioServerTransport } from "@modelcontextprotocol/server/stdio";
import { z } from "zod";

// Create the server instance with a name and version clients will see
const server = new McpServer({ name: "inventory-server", version: "1.0.0" });

// In-memory data standing in for a real database
const inventory: Record<string, number> = { widget: 42, gadget: 7 };

server.registerTool(
  "check_stock",
  {
    description: "Check how many units of an item are in stock",
    // The Zod schema drives validation and the JSON schema clients see
    inputSchema: z.object({
      item: z.string().describe("Item name such as widget or gadget"),
    }),
  },
  async ({ item }) => {
    const count = inventory[item];
    const text = count === undefined
      ? `No item named ${item} in inventory`
      : `${item} has ${count} units in stock`;
    return { content: [{ type: "text", text }] };
  }
);

// A read only resource the client can fetch by URI
server.registerResource(
  "inventory-list",
  "inventory://all",
  { title: "Full inventory", mimeType: "application/json" },
  async (uri) => ({
    contents: [{ uri: uri.href, text: JSON.stringify(inventory) }],
  })
);

async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport); // Starts listening on stdio for a client
  console.error("inventory-server running on stdio");
}

main();

```

Calling check_stock with item widget returns the text widget has 42 units in stock. Calling it with item set to the number 5 never reaches the handler: the SDK replies with isError true and the message Input validation error: Invalid arguments for tool check_stock: item: Invalid input: expected string, received number. Reading inventory://all returns the JSON text {"widget":42,"gadget":7}.

### 7.2 Code explanation

- new McpServer creates the server instance taking a name and version the client can display.
- registerTool attaches a description a Zod object schema and an async handler function to the tool name. The handler’s argument type is inferred from the schema.
- The handler returns a content array which is the shape the SDK expects for a tool result.
- registerResource exposes read only data at a URI and its callback returns a contents array.
- server.connect with a StdioServerTransport starts the server listening on standard input and output. The log line goes to console.error because stdout carries protocol messages.

### 7.3 Best coding practices

- Write a specific Zod schema for every tool argument rather than a loose object type so validation actually catches bad input. Add .describe() to fields so the model knows what each argument means.
- Keep handler functions async and avoid blocking synchronous work inside them following normal Node performance practice.
- Give every tool a clear description since it is what the client and ultimately the assistant sees when deciding whether to call it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- @modelcontextprotocol/server and @modelcontextprotocol/client are the version 2 packages containing McpServer Client and the transports. Older projects use the single version 1 package @modelcontextprotocol/sdk.
- zod used to define tool schemas and validate arguments at runtime.
- @modelcontextprotocol/node and @modelcontextprotocol/express adapters for mounting an HTTP MCP endpoint inside an existing Node web server.

### 8.2 Frameworks

- The SDK itself is the primary framework for TypeScript MCP servers playing the same role the Python SDK plays in that ecosystem.
- Existing Node web frameworks integrate underneath the HTTP transport when a server needs to sit behind normal middleware.

### 8.3 Tools

- The MCP Inspector covered in the next lesson works identically against TypeScript and Python servers since both speak the same protocol.
- The MCP CLI covered later in this module ships with the Python SDK. For TypeScript servers the usual loop is npm scripts for building plus npx @modelcontextprotocol/inspector for testing.
- Standard TypeScript tooling such as tsc and eslint applies directly since an MCP server is just a normal TypeScript project.

### 8.4 When to use each

- Choose the TypeScript SDK when the surrounding system is already Node based to avoid a second language and runtime.
- Choose the Python SDK covered in the previous lesson when the surrounding system is Python based such as a data or ML platform.
- Use the Inspector during development regardless of language since it works the same way against either SDK.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets Node and TypeScript teams build MCP servers without introducing a second runtime.
- Zod schemas give compile time types for handler arguments and runtime validation of incoming calls from one definition.
- Full interoperability with the Python SDK and every other MCP compatible client since both implement the same protocol.

### 9.2 Drawbacks

- Requires writing an explicit schema object for every tool which is slightly more upfront work than Python’s type hint based approach.
- Not the right choice for teams whose existing tooling and libraries are all in Python.
- The jump from version 1 to version 2 changed package names and import paths so older blog posts and samples need translating.

### 9.3 Trade-offs

- Explicit Zod schemas add a small amount of boilerplate in exchange for validation that works correctly at runtime unlike TypeScript types alone.
- Picking stdio keeps local development simple while HTTP adds setup cost but supports multiple concurrent clients.

### 9.4 Common mistakes

- Skipping Zod validation and trusting TypeScript types alone that offer no protection once code is compiled to JavaScript.
- Blocking the Node event loop with heavy synchronous computation inside a tool handler.
- Forgetting to await asynchronous calls inside a handler causing a response to be sent before real work completes.

---

## 10. Best Practices

### 10.1 Industry standards

- Version the server explicitly using the version field so clients and logs can distinguish deployed versions.
- Treat tool arguments as untrusted input and validate them as carefully as any public API endpoint would.

### 10.2 Optimization techniques

- Reuse existing connection pools and clients from the surrounding Node application rather than creating new ones per tool call.
- Batch or cache expensive lookups inside resource handlers when the underlying data changes infrequently.

### 10.3 Performance recommendations

- Keep handlers short and async offloading truly heavy work to a background job if needed.
- Prefer an HTTP transport in production so a single deployment can serve many clients concurrently.

---

## 11. Real Company Usage

### 11.1 Anthropic reference servers

The official modelcontextprotocol/servers repository maintained by the MCP project includes reference servers such as filesystem memory and everything. Most of them are written in TypeScript on the official SDK and are a good place to read real tool and resource registration code.

### 11.2 Microsoft Playwright MCP

Microsoft publishes Playwright MCP as the npm package @playwright/mcp. It is a TypeScript MCP server that lets an assistant drive a real browser through tools such as navigate click and snapshot.

### 11.3 Google Chrome DevTools MCP

The Chrome DevTools team at Google publishes chrome-devtools-mcp on npm. It is a TypeScript server that gives coding assistants tools for inspecting pages network requests and performance traces in Chrome.

### 11.4 Cloudflare remote servers

Cloudflare’s Agents SDK lets developers host remote MCP servers on Workers. Its McpAgent class builds on the official TypeScript SDK so tool registration looks the same as in this lesson.

### 11.5 Stripe and Notion

Stripe ships an MCP server as part of its agent toolkit on npm and Notion publishes notion-mcp-server. Both are Node packages which shows how product companies use the TypeScript SDK to expose their public APIs to assistants.

### 11.6 OpenAI Agents SDK for JavaScript

OpenAI’s Agents SDK for TypeScript can attach MCP servers to an agent over stdio or streamable HTTP. This means a server written with the TypeScript SDK can be consumed by agents built on OpenAI models without any changes.

### 11.7 Production architecture

As with the Python SDK the production shape is consistent across these examples: an assistant talks to a gateway or host and the gateway forwards to a TypeScript SDK based server. That server calls into whatever internal system it wraps while auth and logging are handled at the gateway.

![An AI assistant talking through an MCP gateway to a TypeScript SDK based server that reaches an internal database and API and reports to logging and monitoring](../images/mcp-typescript-sdk/1785839957830-721972745.png)

*The architecture is identical to the Python SDK’s from the previous lesson since the protocol not the language defines the shape of the system.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the same task list server from the previous lesson this time in TypeScript: a tool to add a task a tool to list open tasks and a tool to mark a task complete backed by an in-memory array.

### 12.2 Step-by-step implementation

1. Initialize a new Node project and install the SDK and Zod.
2. Create an McpServer instance named task-server.
3. Define addTask listTasks and completeTask handlers with Zod schemas for their arguments.
4. Register each as a tool and connect a stdio transport to run the server.
5. Test with the MCP Inspector covered in the next lesson then switch to the streamable HTTP transport.

![A project workflow starting at initializing a Node project defining handlers with Zod schemas registering them running over stdio testing with the Inspector and deploying over HTTP](../images/mcp-typescript-sdk/1785839959511-113297709.png)

*The workflow mirrors the Python SDK project from the previous lesson closely that is exactly the point: the same mental model applies across both SDKs.*

### 12.3 Production-ready approach

For production back the task list with a real database add structured logging around each tool call and deploy the server as part of the existing Node backend rather than as a standalone process.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A Zod schema that is looser than intended letting malformed arguments through to the handler.
- Returning a plain string from a handler instead of the expected content array shape.
- Registering the same tool name twice. The SDK throws Tool  is already registered at startup so give every tool a unique name.

### 13.2 Debugging techniques

- Use the MCP Inspector covered in the next lesson to call a tool directly and inspect the raw request and response.
- Log handler entry and exit with console.error since stdout is reserved for protocol messages on the stdio transport.
- Run the server locally over stdio first to rule out network issues before testing the HTTP transport.

### 13.3 Monitoring

- Track per tool call counts latencies and error rates using the same monitoring stack as other Node services.
- Watch for a spike in schema validation failures that often signals a client sending unexpected arguments.

### 13.4 Logging

- Log to stderr not stdout when using the stdio transport since stdout carries protocol JSON-RPC messages.
- Include the tool name and a short summary of arguments in each log line without logging full sensitive payloads.

### 13.5 Security

- Treat Zod validated arguments as a baseline not a substitute for sanitizing values used in database queries.
- Apply authentication at the transport or gateway layer as covered in the Authentication & Security module the same way as for any Node service.

### 13.6 Cost optimization

- Reuse existing service connections rather than opening new ones per request reducing overhead on backend systems.
- Keep the server process small and stateless so it scales cheaply behind a gateway.

---

## 14. Summary

### 14.1 Key takeaways

- The MCP TypeScript SDK is the official Node and TypeScript implementation of the same protocol the Python SDK implements.
- Zod schemas drive both runtime validation and the JSON schema exposed to clients.
- The same stdio and streamable HTTP transports from the Python SDK apply here as well.

### 14.2 Important points to remember

- Pick the SDK that matches the surrounding stack Python or TypeScript since both are equally capable.
- Always validate tool arguments with Zod rather than relying on TypeScript’s compile time types alone.
- The next topic in this module is the MCP Inspector the official tool for manually testing servers built with either SDK.

### 14.3 Quick revision

The TypeScript SDK provides an McpServer class and Zod based schemas for building MCP servers and clients in Node implementing the same protocol as the Python SDK from the previous lesson. The next lesson covers the MCP Inspector the official tool for manually invoking tools and inspecting protocol messages during development.

![A stadium node for this lesson on the MCP TypeScript SDK pointing to a circle node for the next lesson on the MCP Inspector](../images/mcp-typescript-sdk/1785839961031-524792807.png)

*Same protocol either way and next comes the tool for testing servers built with it.*

