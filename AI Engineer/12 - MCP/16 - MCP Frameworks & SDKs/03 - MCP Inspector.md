# MCP Inspector

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-inspector

The previous lesson covered the MCP TypeScript SDK the official Node library for building MCP servers. Writing a server is only half the job: you also need a fast way to check that its tools actually behave correctly. This lesson covers the MCP Inspector the official tool for connecting to an MCP server and testing it manually without needing a full host application.

![A developer running an inspector command that spawns a target MCP server and opens a browser UI listing its tools and resources](../images/mcp-inspector/1785840113650-296230857.png)

*This is exactly what the Inspector is for: a direct window into a running MCP server letting a developer see and call its tools without wiring it into a real assistant first.*

---

## 1. Introduction

### 1.1 What is it?

The MCP Inspector is the official developer tool for connecting to an MCP server and inspecting it directly. It lives in the same modelcontextprotocol GitHub organisation as the protocol and the Python and TypeScript SDKs and ships as the npm package @modelcontextprotocol/inspector. It starts two local pieces: a browser UI (by default on http://localhost:6274) and a proxy (by default on port 6277) that talks to your server. The UI lists the server’s tools resources and prompts. It lets you invoke them with forms generated from their schemas and shows the JSON-RPC messages flowing back and forth.

### 1.2 Why does it exist?

Testing a new tool by wiring it into a full host application restarting that application and navigating its chat interface is slow and indirect. The Inspector exists to shorten that loop to seconds: point it at a server and immediately see and call every capability that server exposes.

### 1.3 Why should you learn it?

Whether a server is built with the Python SDK or the TypeScript SDK both covered in the previous two lessons the Inspector is usually the first tool used to confirm it works at all. It turns invisible protocol messages into something you can actually read and click through that makes debugging schema and logic issues dramatically faster.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A developer adds a new search_orders tool to a server built with the TypeScript SDK. Instead of opening a chat client and hoping the assistant decides to call the new tool they run the Inspector against the server select search_orders from the tools tab fill in a test query and see the exact response in under a minute.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Every extra minute spent restarting a full assistant application to test one small change adds up across a team shipping tools frequently. Slow feedback loops discourage thorough testing that means schema mistakes and bugs are more likely to reach production undetected.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A dedicated inspection tool separates testing a server’s correctness from testing an assistant’s reasoning about when to use it. The Inspector answers only the first question directly and quickly that is exactly what a developer needs while actively writing tool code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inspector proxy | The local Node process (port 6277 by default) that connects to the target MCP server and relays messages to the browser UI |
| Target server | The MCP server under test. It is either launched as a subprocess over stdio or reached at a URL over streamable HTTP |
| Session token | A random token the Inspector prints at startup. The browser must send it to the proxy so other web pages cannot drive the proxy |
| Tools tab | The UI panel listing a server’s tools with a generated form for calling each one |
| Resources and Prompts tabs | The UI panels for listing and reading resources and for rendering prompts with sample arguments |
| History pane | The UI panel showing every request sent during the session with the response that came back |
| CLI mode | Started with the --cli flag. It runs one method such as tools/list or tools/call prints the result as JSON and exits |

### 3.2 Fundamental principles

The Inspector treats the server under test exactly like any other MCP client would: it sends the same list tools call tool and list resources requests a real host application sends. This means anything that works correctly in the Inspector will behave the same way when a real assistant connects since both are speaking the identical protocol.

![An Inspector UI connected to a proxy process that reaches the target server over stdio or streamable HTTP alongside a message history and logs pane](../images/mcp-inspector/1785840115519-318218289.png)

*These are the pieces behind the UI: a proxy doing the actual protocol work and a browser interface that turns its messages into something readable.*

### 3.3 Important components

- The proxy process that speaks MCP to the target server the same way a Python or TypeScript SDK client would.
- The browser UI that renders forms generated from each tool’s schema the same schema covered in the previous two SDK lessons.
- The history pane that is often the fastest way to see exactly why a call failed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

Using the Inspector against a server you are building follows the same handful of steps every time.

> 💡 **Step-by-step workflow**
> 
> - Make sure the server starts correctly on its own. For a TypeScript server run npm run build first so the Inspector does not start stale code.
> - Run npx @modelcontextprotocol/inspector followed by the command that starts your server.
> - Open the address the Inspector prints. It already contains the session token so the UI can talk to the proxy.
> - Click Connect then browse the Tools Resources and Prompts tabs to confirm everything you expect is listed.
> - Select a tool fill in the generated form and run it to see the real response and the raw messages in the history pane.

### 4.2 Internal processing

When you click execute on a tool the browser sends a message to the local proxy that translates it into a proper MCP call tool request and sends it to the target server over whichever transport was configured. The response comes back the same way and the UI renders it alongside a raw view of the underlying JSON.

- The proxy spawns the target server as a subprocess when using stdio or opens a connection when using streamable HTTP.
- Every UI action becomes a real protocol message not a simulated one.
- Responses and any log messages the server emits are captured and displayed in the history pane.

### 4.3 Data flow

Requests flow from the browser through the local proxy to the target server and responses flow back the same path in reverse with the proxy translating between the browser’s UI events and real JSON-RPC messages.

![A browser UI sending a request through the inspector proxy to a target MCP server and the response flowing back through the proxy to the UI](../images/mcp-inspector/1785840117221-328315056.png)

*Nothing here is faked or mocked: every request you trigger in the UI is a genuine protocol message the target server actually has to handle.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The Inspector sits between a browser tab and the server being tested regardless of which transport that server uses.

![An Inspector UI connected to a proxy server that reaches a target server either as a spawned subprocess over stdio or as a remote server over streamable HTTP](../images/mcp-inspector/1785840118733-949037071.png)

*The same UI works whether the target server was built with the Python SDK or the TypeScript SDK since both expose the same protocol underneath.*

### 5.2 Component interaction

The proxy is deliberately thin. It does not know anything about what a tool does internally only how to speak the protocol to the target server and forward messages to and from the browser. This keeps the Inspector useful against any MCP server no matter what language or SDK built it.

### 5.3 Scalability considerations

The Inspector is a single user local development tool not a service designed to handle load. It is not meant to sit in a production request path and scalability in the usual sense covered in an earlier module on high availability simply does not apply to it.

### 5.4 Where it fits in production

The Inspector itself never touches production traffic but its CLI mode is often wired into a CI pipeline to run automated smoke checks against a server before it is deployed calling each tool once and confirming it responds as expected.

---

## 6. Examples

### 6.1 Beginner example

Point the Inspector at a local server over stdio. Everything after the package name is the command the proxy uses to start your server. The Python SDK also has a shortcut called mcp dev that starts the Inspector for a server file.

```bash
# a Python server started with the venv's python
npx @modelcontextprotocol/inspector python tasks_server.py

# the same thing through the Python SDK's own command (needs uv and Node)
uv run mcp dev tasks_server.py

# a TypeScript server after npm run build
npx @modelcontextprotocol/inspector node build/index.js

# pass environment variables to the server with -e
npx @modelcontextprotocol/inspector -e API_KEY=test-key python tasks_server.py
```

The terminal prints a URL such as http://localhost:6274/?MCP_PROXY_AUTH_TOKEN=... and opens it. Click Connect and call one tool from the Tools tab.

### 6.2 Intermediate example

CLI mode does the same calls from the terminal with no browser. Each run starts the server prints one JSON result and exits. Tool arguments are passed as key=value pairs.

```bash
# list every tool the server exposes
npx @modelcontextprotocol/inspector --cli python tasks_server.py --method tools/list

# call one tool with arguments
npx @modelcontextprotocol/inspector --cli python tasks_server.py \
  --method tools/call --tool-name add_task --tool-arg title="write tests"

# talk to a server that is already running over streamable HTTP
npx @modelcontextprotocol/inspector --cli http://localhost:8000/mcp --transport http --method tools/list
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team adds an Inspector CLI mode step to their deployment pipeline that calls every registered tool on a staging server with sample arguments right after a build. If any tool errors or returns an unexpected shape the pipeline fails before the change reaches production.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script uses CLI mode to smoke test the task server from the earlier SDK lessons. It fits straight into a CI job. One detail matters: every CLI call starts a fresh server process so in-memory state does not carry over from one call to the next. That is why the script checks that complete_task returns an error for an unknown id instead of completing a task added by an earlier call.

```bash
#!/usr/bin/env bash
set -euo pipefail

SERVER_CMD=(python tasks_server.py)

inspect_cli() {
  npx -y @modelcontextprotocol/inspector --cli "${SERVER_CMD[@]}" "$@"
}

expect_tool() {
  local expected="$1"
  local tool="$2"
  shift 2
  local result outcome
  result=$(inspect_cli --method tools/call --tool-name "$tool" "$@")
  if echo "$result" | jq -e '.isError == true' > /dev/null; then
    outcome="error"
  else
    outcome="ok"
  fi
  if [[ "$outcome" != "$expected" ]]; then
    echo "FAIL $tool expected $expected got $outcome"
    echo "$result"
    exit 1
  fi
  echo "PASS $tool ($outcome)"
}

echo "Tools on the server:"
inspect_cli --method tools/list | jq -r '.tools[].name'

expect_tool ok add_task --tool-arg title="write tests"
expect_tool ok list_tasks
expect_tool error complete_task --tool-arg task_id=99
echo "All Inspector checks passed"

```

### 7.2 Code explanation

- SERVER_CMD is a bash array holding the command the Inspector spawns over stdio. An array keeps arguments with spaces intact.
- inspect_cli wraps npx @modelcontextprotocol/inspector --cli so every call uses the same server command.
- expect_tool calls one tool and reads the isError field of the JSON result with jq. It compares the outcome with what the test expects (ok or error) and stops the script with exit code 1 on a mismatch.
- The first check lists tool names. The last check proves the server reports a bad task id as a tool error instead of crashing.
- Run it with bash check_tools.sh. A passing run prints the three tool names then PASS add_task (ok) PASS list_tasks (ok) PASS complete_task (error) and All Inspector checks passed.

### 7.3 Best coding practices

- Use realistic sample arguments in automated checks matching what a real client would actually send.
- Check the isError field of the result rather than searching the output text for the word error.
- Test error paths on purpose. A tool that rejects bad input with a clear tool error is as important as one that returns data.
- Remember that each CLI mode call is a new server process. Test stateful flows in the UI or in a Python client test that keeps one session open.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- @modelcontextprotocol/inspector the official npm package providing both the UI and the CLI mode.
- npx used to run the Inspector without a separate global install keeping it always up to date.

### 8.2 Frameworks

- The Inspector is not a framework itself but it works against servers built with any framework including the Python SDK the TypeScript SDK and the standalone FastMCP framework covered later in this module.

### 8.3 Tools

- The mcp command from the Python SDK covered in the next lesson. Its mcp dev command installs the server’s dependencies with uv and opens the Inspector for you.
- fastmcp dev inspector which does the same for servers built with the standalone FastMCP framework.
- Browser developer tools useful for inspecting the Inspector’s own network traffic when something in the UI itself seems wrong.

### 8.4 When to use each

- Use the full UI mode for exploratory testing while actively developing a new tool.
- Use CLI mode for quick one off checks from a terminal or wired into an automated pipeline.
- Reach for a real host application only once the Inspector confirms the server itself behaves correctly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives immediate protocol level visibility into a server without writing any client code.
- Works identically against servers built with the Python SDK the TypeScript SDK or any other compliant implementation.
- CLI mode makes it easy to automate smoke checks in a pipeline.

### 9.2 Drawbacks

- The UI mode is manual by nature and does not replace a proper automated test suite for regression testing.
- Requires Node and npx locally even when testing a server written in Python.

### 9.3 Trade-offs

- The UI trades automation for speed of exploration that is exactly right during active development.
- CLI mode trades the rich UI for scriptability that is exactly right in a pipeline.

### 9.4 Common mistakes

- Forgetting to rebuild a TypeScript server before pointing the Inspector at it and testing stale code.
- Pointing the Inspector at a production server with real credentials just to test a schema change.
- Mistaking a proxy connection error for a bug in the server itself when the target command was simply wrong.
- Printing debug output to stdout in a stdio server. The Inspector reads stdout as protocol messages so stray prints break the connection. Log to stderr instead.
- Running an old Inspector version. Versions before 0.14.1 had no authentication between the browser and the proxy (CVE-2025-49596) so always run a current version through npx.

---

## 10. Best Practices

### 10.1 Industry standards

- Run the Inspector against every new tool before considering it done the same way you would run a new API endpoint through a client once before shipping it.
- Keep a documented inspector command in the project readme so any teammate can start it the same way.

### 10.2 Optimization techniques

- Use CLI mode for repeated checks during a debugging session instead of clicking through the UI each time.
- Point the Inspector at a staging deployment over streamable HTTP to catch issues that only appear outside a local machine.

### 10.3 Performance recommendations

- Close unused Inspector sessions since each one keeps a subprocess or connection open to the target server.
- Prefer CLI mode in automation since it avoids the overhead of launching a full browser session.

---

## 11. Real Company Usage

### 11.1 The MCP project itself

The Inspector is maintained in the official modelcontextprotocol organisation on GitHub next to the SDKs. The protocol’s own debugging guide points developers to it as the first tool for testing a new server.

### 11.2 The official Python SDK

The Python SDK’s mcp dev command is a thin wrapper that starts the Inspector against a server file. Python developers often use the Inspector without ever typing the npm package name.

### 11.3 FastMCP

The standalone FastMCP framework covered two lessons later ships a fastmcp dev inspector command for the same purpose. Framework authors build on the Inspector instead of writing their own debugging UI.

### 11.4 Open source server authors

Many open source TypeScript servers add an npm script that runs the Inspector against the built server. Contributors can then test a change with one command before opening a pull request.

### 11.5 A real security lesson

In 2025 security researchers reported CVE-2025-49596. Older Inspector versions let a malicious web page reach the local proxy and run commands on the developer’s machine. Version 0.14.1 fixed it with a session token and localhost only binding. This is a reminder that a developer tool is still part of your attack surface.

### 11.6 Platform teams

Teams that run an internal catalogue of MCP servers commonly use CLI mode as a gate before a server is listed. Each tool is called once with sample arguments and the server is rejected if any call fails.

### 11.7 Production architecture

Across these examples the Inspector never sits in the live request path. It runs in development or in a CI pipeline and once a server passes those checks only the server itself not the Inspector is deployed to production.

![A code commit triggering a build then the inspector CLI mode calling each tool and checking responses deploying only if checks pass and blocking deploy otherwise](../images/mcp-inspector/1785840120383-82652057.png)

*This is the common pattern for using the Inspector near production: as a gate in the pipeline never as part of the running system itself.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take the task list server built in the previous two lessons run it and use the Inspector to verify all three of its tools behave correctly before considering it finished.

### 12.2 Step-by-step implementation

1. Start the task server so it is ready to be spawned over stdio.
2. Run the inspector command pointing it at the command that launches the task server.
3. Open the printed browser address and check the tools tab lists add_task list_tasks and complete_task.
4. Call add_task with a sample task then call list_tasks and confirm the new task appears.
5. Call complete_task with that task’s identifier and confirm list_tasks reflects the change.

![A workflow starting with a server running over stdio launching the inspector against it opening the browser UI listing tools calling one and inspecting the raw response](../images/mcp-inspector/1785840122019-933047776.png)

*Working through this sequence once is usually enough to catch the majority of schema and logic mistakes in a new server.*

### 12.3 Production-ready approach

Once manual testing looks correct convert the same three tool calls into an Inspector CLI mode script like the one in section seven and run it automatically every time the server’s code changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A tool missing from the tools tab usually meaning it was never registered or the server failed to start correctly.
- A call that hangs indefinitely often caused by a handler that never resolves its promise or return statement.
- A response that looks correct in the UI but fails schema validation on the real client caused by a mismatch between declared and actual return shape.

### 13.2 Debugging techniques

- Check the history pane first since it shows the exact request that was sent and the exact response or error that came back.
- Use the Restart or Reconnect button after any server code change. The proxy may still be holding a connection to the old process.
- Run the same call in CLI mode. If it works there but not in the UI the problem is in the browser session or token rather than in the server.
- Read the server’s stderr output in the terminal where the Inspector runs. Python tracebacks from a stdio server appear there.

### 13.3 Monitoring

- Monitoring in the traditional sense does not apply to the Inspector itself since it is a development tool not a running service.
- In CI track how often automated Inspector checks fail over time since a rising failure rate often points to an unstable server.

### 13.4 Logging

- Read server side logs alongside the Inspector’s history pane since the two together usually explain any unexpected behavior.
- Keep CLI mode script output in CI logs so a failed pipeline run shows exactly which tool call failed and why.

### 13.5 Security

- Avoid pointing the Inspector at a server holding real production credentials or data during casual testing.
- Keep proxy authentication on. Do not set DANGEROUSLY_OMIT_AUTH except in an isolated throwaway environment.
- Treat the session token and any OAuth or bearer tokens entered into the UI as secrets the same as any other credential.
- Keep the Inspector bound to localhost. Never expose ports 6274 or 6277 on a shared network.

### 13.6 Cost optimization

- Running the Inspector locally has no meaningful infrastructure cost since it runs entirely on a developer’s machine.
- In CI keep automated Inspector checks fast and focused so they do not meaningfully slow down the pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- The MCP Inspector is the official tool for connecting to and manually testing an MCP server.
- It works identically against servers built with the Python SDK the TypeScript SDK or any other compliant implementation.
- Its CLI mode turns the same tool calls into scripts that fit naturally into a CI pipeline.

### 14.2 Important points to remember

- The Inspector speaks the same protocol as any real client so what works there will work with a real assistant too.
- It is a development and testing tool never a component of a production request path.
- The next topic in this module is the MCP CLI: the mcp command that ships with the Python SDK for running testing and installing servers from the terminal.

### 14.3 Quick revision

The Inspector connects to a target MCP server over stdio or streamable HTTP. It gives a browser UI and a scriptable CLI mode for calling tools and reading raw protocol messages. The next lesson covers the MCP CLI which runs a server under the Inspector with mcp dev and also runs and installs servers from the command line.

![A stadium node for this lesson on the MCP Inspector pointing to a circle node for the next lesson on the MCP CLI](../images/mcp-inspector/1785840123551-745589050.png)

*From inspecting a running server to the command line tools that scaffold and run one in the first place.*

