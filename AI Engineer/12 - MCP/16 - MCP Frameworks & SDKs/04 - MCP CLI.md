# MCP CLI

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-cli

The previous lesson covered the MCP Inspector the official browser based tool for manually testing a running MCP server. This lesson covers the MCP CLI: the mcp command that ships with the official Python SDK. With it you can run a server file open it inside the Inspector and register it with Claude Desktop straight from the terminal. We also look at the wider family of terminal tools around it and at how to script checks against a server for CI.

![A developer running a scaffold command that generates a server project running it and then testing it in a terminal chat session](../images/mcp-cli/1785840251773-399430500.png)

*This is the CLI’s job end to end: get a new server project on disk get it running and let you try it out all from a single terminal window.*

---

## 1. Introduction

### 1.1 What is it?

The MCP CLI is the mcp command installed by the cli extra of the Python SDK (pip install "mcp[cli]" or uv add "mcp[cli]"). It has four commands. mcp version prints the installed SDK version. mcp run imports a server file and starts it. mcp dev starts the same file under the MCP Inspector. mcp install adds the server to Claude Desktop’s configuration file. All four work on servers built with the SDK’s high level MCPServer class (called FastMCP in SDK 1.x).

### 1.2 Why does it exist?

Without it every developer repeats the same chores: create a virtual environment install the server’s dependencies work out the exact npx command for the Inspector and hand edit Claude Desktop’s JSON config with absolute paths. The CLI turns each of these into one command and gets the fiddly details right such as using uv so the server runs with the right packages.

### 1.3 Why should you learn it?

It is usually the first tool you reach for right after writing a server with the Python SDK from two lessons ago. Knowing what each command does under the hood also helps when something breaks because the CLI only wraps ordinary commands (uv npx and your server’s run method) that you can run by hand.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asha writes a small task server in tasks_server.py using the Python SDK. She runs uv run mcp dev tasks_server.py and the Inspector opens in her browser with her three tools listed. After fixing one schema mistake she runs uv run mcp install tasks_server.py restarts Claude Desktop and asks Claude to add a task. The whole loop takes about five minutes and she never opens the config file by hand.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Every team that writes its own server setup from scratch repeats the same small decisions: which transport to default to how to structure the project how to run it locally. That repeated effort multiplied across many teams and many servers adds up to real wasted time with no benefit.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A shared command line tool standardises the boring parts: how a server is started how it is opened in the Inspector and how it is registered with a host. Teams then spend their time on what the server actually does.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| mcp[cli] | The optional extra of the Python SDK that installs the mcp command and its dependencies |
| File spec | The server argument such as server.py or server.py:app. Without a name the CLI looks for a variable called mcp server or app |
| mcp run | Imports the file and calls the server object’s run method. -t picks the transport: stdio sse or streamable-http |
| mcp dev | Builds a uv run command for the server and starts the MCP Inspector with it |
| mcp install | Writes an entry into claude_desktop_config.json. --name sets the entry name and -v KEY=VALUE or -f .env adds environment variables |
| --with and --with-editable | Extra packages or a local project that dev and install add to the uv environment the server runs in |

### 3.2 Fundamental principles

The CLI never changes your server code. It imports the file you name finds the MCPServer object and calls the same run method you would call yourself. A project can drop the CLI at any time and start the server with python server.py. The only requirement is that the server object lives at module level (or you point to it with file.py:name) so the CLI can find it.

### 3.3 Important components

- The runner (mcp run) that imports a server file and starts it on the chosen transport.
- The dev launcher (mcp dev) that wraps the runner in uv and hands it to the Inspector.
- The installer (mcp install) that writes a ready to use entry into Claude Desktop’s config with the absolute path to your file.

![A CLI entry point connected to a project scaffolder a server runner a config file and an interactive session that can reach a connected language model and the target server](../images/mcp-cli/1785840254398-367703016.png)

*These four pieces cover the whole lifecycle a new server goes through: get created get run get configured and get tested.*

---

## 4. How It Works

### 4.1 Step-by-step workflow

Starting a brand new server with the CLI follows a short predictable sequence.

> 💡 **Step-by-step workflow**
> 
> - Create a project with uv init tasks-server and add the SDK with uv add "mcp[cli]".
> - Write tasks_server.py with a module level MCPServer object called mcp.
> - Run uv run mcp dev tasks_server.py and test each tool in the Inspector.
> - Run uv run mcp install tasks_server.py and fully restart Claude Desktop.
> - Add a scripted smoke test (section 7) so the same checks run in CI on every change.

### 4.2 Internal processing

mcp dev and mcp install both build a command of the form uv run --with mcp[cli] mcp run /path/to/server.py. dev passes that command to npx @modelcontextprotocol/inspector. install writes it into claude_desktop_config.json as the command and args of a new server entry. mcp run itself is the simplest piece: it imports the file and calls server.run() with the transport you chose.

- mcp dev needs both uv and Node (for npx) on your PATH.
- mcp install needs uv and an existing Claude Desktop config folder. It stores the full path to uv because desktop apps do not see your shell’s PATH.
- mcp run assumes the dependencies are already installed in the current environment.

### 4.3 Data flow

With mcp dev a click in the browser goes to the Inspector proxy then over stdio to the server process started by uv. With mcp install the host does the same at chat time: Claude Desktop starts uv which starts mcp run which starts your server. Community terminal clients go one step further and put a language model in the loop. You type a request the model decides whether to call a tool and the result flows back through the model as the diagram shows. That tests tool choice not only tool behaviour.

![A developer typing a request in the terminal a language model deciding to call a tool the request reaching the target server and the result flowing back through the model to the developer](../images/mcp-cli/1785840257487-289279395.png)

*This is the piece the Inspector does not cover on its own: seeing whether a model actually chooses to call your tool correctly not just whether the tool works when called directly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The official CLI is three small commands sharing one entry point. The diagram below also shows the broader idea used by community terminal clients that keep a list of servers in a config file.

![An MCP CLI connected to a scaffolder that generates project files a runner that starts a server process a config file listing servers and an interactive session reaching the server](../images/mcp-cli/1785840259378-834737629.png)

*Each piece can be used on its own. A team might only ever use the scaffolder once and rely on their own scripts afterward while another team uses the interactive session daily.*

### 5.2 Component interaction

The official mcp command has no config file of its own. Its install command writes to Claude Desktop’s config which uses the mcpServers JSON format. Many other hosts and community terminal clients read the same format so one server entry can usually be copied between tools.

### 5.3 Scalability considerations

Like the Inspector the CLI is a local development tool rather than a production service. Scalability in the sense covered in the earlier high availability module does not apply to it. What matters is that the commands stay fast and repeatable as the number of servers in a team grows.

### 5.4 Where it fits in production

In production you normally start the server directly (python server.py or a container entrypoint) instead of through mcp run. The CLI’s place near production is the CI pipeline where a scripted client like the one in section 7 starts the server and calls each tool before a deploy.

---

## 6. Examples

### 6.1 Beginner example

Create a project add the SDK write a tiny server and open it in the Inspector.

```bash
uv init tasks-server
cd tasks-server
uv add "mcp[cli]"

# check the install
uv run mcp version

# open tasks_server.py inside the MCP Inspector
uv run mcp dev tasks_server.py
```

### 6.2 Intermediate example

Run the same server over streamable HTTP and register it with Claude Desktop with a custom name and an environment variable.

```bash
# start on streamable HTTP instead of stdio
uv run mcp run tasks_server.py -t streamable-http

# point at a server object that is not called mcp server or app
uv run mcp dev tasks_server.py:task_server

# add the server to Claude Desktop with a name and secrets from .env
uv run mcp install tasks_server.py --name "Team Tasks" -f .env

# add an extra package the server imports
uv run mcp dev tasks_server.py --with httpx
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team keeps every internal server in its own uv project. Their onboarding note is three lines: uv sync then uv run mcp dev server.py to explore and uv run mcp install server.py to try it in Claude Desktop. A new engineer has a working testable server within minutes without reading a long setup guide.

---

## 7. Code Implementation

### 7.1 Complete implementation

The official CLI has no non-interactive call command so for CI you script a small client with the same SDK. The test below starts the server through mcp run over stdio exactly as Claude Desktop would. It calls each tool and exits with code 1 if any result is not what the test expects. Unlike separate Inspector CLI calls one session stays open so add_task then complete_task works on the same in-memory data. First the server:

```bash
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("task-server")
TASKS: dict[int, dict] = {}


@mcp.tool()
def add_task(title: str) -> dict:
    """Add a task to the list and return it with its new id."""
    task_id = len(TASKS) + 1
    TASKS[task_id] = {"id": task_id, "title": title, "done": False}
    return TASKS[task_id]


@mcp.tool()
def list_tasks() -> list[dict]:
    """Return every task with its id, title and done flag."""
    return list(TASKS.values())


@mcp.tool()
def complete_task(task_id: int) -> dict:
    """Mark one task as done."""
    if task_id not in TASKS:
        raise ToolError(f"no task with id {task_id}")
    TASKS[task_id]["done"] = True
    return TASKS[task_id]


if __name__ == "__main__":
    mcp.run()

```

And the smoke test that runs in CI:

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

SERVER = StdioServerParameters(command="mcp", args=["run", "tasks_server.py"])

CHECKS = [
    ("add_task", {"title": "write tests"}, False),
    ("list_tasks", {}, False),
    ("complete_task", {"task_id": 1}, False),
    ("complete_task", {"task_id": 99}, True),
]


async def main() -> int:
    failures = 0
    async with Client(SERVER, read_timeout_seconds=10) as client:
        names = sorted(t.name for t in (await client.list_tools()).tools)
        print("tools:", names)
        for tool, args, expect_error in CHECKS:
            result = await client.call_tool(tool, args)
            ok = result.is_error == expect_error
            failures += not ok
            text = " ".join(result.content[0].text.split())
            print("PASS" if ok else "FAIL", tool, args, "->", text)
    print("failures:", failures)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))

```

Running python smoke_test.py with the virtual environment active prints the lines below and exits with code 0. The server also logs the failed call to stderr which is expected.

```text
tools: ['add_task', 'complete_task', 'list_tasks']
PASS add_task {'title': 'write tests'} -> { "id": 1, "title": "write tests", "done": false }
PASS list_tasks {} -> { "id": 1, "title": "write tests", "done": false }
PASS complete_task {'task_id': 1} -> { "id": 1, "title": "write tests", "done": true }
PASS complete_task {'task_id': 99} -> Error executing tool complete_task: no task with id 99
failures: 0
```

### 7.2 Code explanation

- tasks_server.py keeps tasks in a dictionary and raises ToolError for an unknown id. A ToolError becomes a tool result with is_error set instead of crashing the server.
- StdioServerParameters(command="mcp" args=["run" "tasks_server.py"]) starts the server through the CLI the same way an mcp install entry does.
- CHECKS lists each tool call with its arguments and whether an error is expected. The last check proves bad input is reported cleanly.
- The loop compares result.is_error with the expectation and counts failures. sys.exit returns 1 on any failure so the CI step fails.

### 7.3 Best coding practices

- Keep the server object at module level and name it mcp so every CLI command finds it without extra arguments.
- Run CLI commands through uv run so they use the project’s locked dependencies.
- Check is_error on every tool result in tests not just whether the process exited cleanly. A server can exit cleanly while returning an error result.
- Never print to stdout from a stdio server. Use logging which writes to stderr.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mcp[cli] the official Python SDK extra that provides the mcp command covered in this lesson.
- fastmcp the standalone framework from the next lesson which ships its own CLI including fastmcp list and fastmcp call for listing and calling tools from the terminal.
- Community terminal clients (one popular open source project is literally named mcp-cli) that chat with a model and let it call tools from configured servers.

### 8.2 Frameworks

- The CLI works with the SDK’s MCPServer class. The low level Server class is not supported by mcp run so servers built on it are started directly.
- The mcpServers config format written by mcp install is shared by many hosts so the same entry can often be pasted into other tools.

### 8.3 Tools

- The MCP Inspector from the previous lesson which mcp dev launches for you and which also has a scriptable --cli mode.
- uv which every dev and install command relies on to create the server’s environment.

### 8.4 When to use each

- Use mcp dev while writing and fixing tools.
- Use mcp install when you want to try the server inside Claude Desktop.
- Use mcp run or python server.py to start a server on a chosen transport.
- Use a scripted SDK client or fastmcp call for checks in CI and a community chat client when you want to see whether a model picks your tools correctly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes the repetitive setup work around running testing and registering a server.
- Gets the Claude Desktop entry right including the absolute paths and the uv command.
- Works with any server built on MCPServer with no changes to the server code.

### 9.2 Drawbacks

- Only covers Python servers built on MCPServer. TypeScript servers use npx and their own scripts.
- Depends on uv and for mcp dev also on Node which some locked down machines do not have.
- Has no command for calling a tool from a script so CI checks need a small client or another tool.

### 9.3 Trade-offs

- The CLI trades a little control for speed. You give up hand tuning the exact command in exchange for one line that works.
- mcp install edits Claude Desktop’s config for you which is convenient but means you should still read the resulting entry once.

### 9.4 Common mistakes

- Creating the server inside a main function so the CLI cannot find a module level mcp server or app object.
- Running mcp install and then editing the config by hand with a relative path that breaks when Claude Desktop starts from a different folder.
- Using mcp run for a server whose packages are not installed in the current environment. mcp run does not install anything.
- Expecting mcp install to work for remote servers. It writes a local stdio entry only.

---

## 10. Best Practices

### 10.1 Industry standards

- Add mcp[cli] as a development dependency of each server project and commit the uv.lock file.
- Document the exact dev and install commands in the project README so every teammate runs the server the same way.

### 10.2 Optimization techniques

- Run the scripted smoke test in a pre-push hook for a fast automatic sanity check.
- Use --with-editable when the server imports a local package you are changing at the same time.

### 10.3 Performance recommendations

- Keep server start up fast since every mcp dev run and every Claude Desktop launch starts a fresh process.
- Avoid heavy imports at module level. The CLI imports the file to find the server object so slow imports slow every command.

---

## 11. Real Company Usage

### 11.1 The official Python SDK

The SDK’s README walks new users through uv add "mcp[cli]" then mcp dev and mcp install as the standard way to try a first server.

### 11.2 FastMCP

The standalone FastMCP project ships its own fastmcp CLI with run dev inspector install and list and call commands. Its install command can write entries for Claude Desktop Claude Code Cursor and other hosts.

### 11.3 Claude Desktop users

mcp install is a common way Python developers register a local server with Claude Desktop because it writes the absolute paths and uv command that hand written entries often get wrong.

### 11.4 Community terminal clients

Open source terminal clients let developers chat with a model and see which tools it calls. They are used to test tool descriptions before shipping a server.

### 11.5 CI pipelines

Teams commonly run a short SDK based smoke test like the one in section 7 on every pull request so a broken tool never reaches a shared host.

### 11.6 Internal templates

Platform teams often keep a starter repository with a uv project an MCPServer file and the dev install and test commands already documented so new servers start from a reviewed baseline.

### 11.7 Production architecture

Across these examples the CLI stays on developer machines. In CI a scripted client starts the server and checks it. In production the server is started directly and the CLI is not part of the running system.

![A code commit leading to a CLI generated project being built then a non-interactive test command checking it deploying only if checks pass and blocking deploy otherwise](../images/mcp-cli/1785840261458-565200097.png)

*The same gatekeeper pattern seen with the Inspector applies here too: test thoroughly before deploy and keep testing tools out of the deployed system.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take the task list server from the earlier SDK lessons and wire it up with the CLI: explore it in the Inspector register it with Claude Desktop and add the smoke test from section 7.

### 12.2 Step-by-step implementation

1. Create a uv project and add mcp[cli] as shown in section 6.1.
2. Copy tasks_server.py from section 7 and run uv run mcp dev tasks_server.py.
3. Call add_task list_tasks and complete_task in the Inspector and fix any schema problem you see.
4. Run uv run mcp install tasks_server.py --name "Tasks" then fully quit and reopen Claude Desktop and ask it to add a task.
5. Add smoke_test.py to the project and run it in CI on every push.

![A workflow starting from an empty folder scaffolding a server adding a tool running it opening an interactive session and successfully calling the tool](../images/mcp-cli/1785840263708-186456849.png)

*This mirrors the same task list project from the previous two lessons but starting from a generated baseline instead of a blank file.*

### 12.3 Production-ready approach

For production start the server directly with mcp.run(transport="streamable-http") behind your usual HTTP setup and keep the smoke test as a required CI step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- No server object found: the server is created inside a function or has a different name. Fix it with file.py:name.
- spawn uv ENOENT or a similar error in Claude Desktop logs: the uv binary recorded by mcp install has since moved or been reinstalled elsewhere.
- The server works in mcp dev but not in Claude Desktop because it needs an environment variable you only set in your shell. Pass it with -v or -f during install.

### 13.2 Debugging techniques

- Run the exact command from the config entry yourself in a terminal to see any import error or traceback.
- Fall back to the Inspector (mcp dev) when you need to see the raw protocol messages.
- Check Claude Desktop’s MCP log files for the server when it starts in the terminal but not in the app.

### 13.3 Monitoring

- The CLI itself needs no monitoring but the smoke test step in CI should be tracked like any other pipeline step.
- A rising rate of smoke test failures usually signals a regression in a recently changed tool.

### 13.4 Logging

- Keep the smoke test output in CI logs so a failing check shows exactly which tool and arguments were used.
- Use Python logging in the server. Its default handler writes to stderr which shows up in the terminal and in host log files without breaking stdio.

### 13.5 Security

- Never commit a .env file passed to mcp install -f. The values are copied into Claude Desktop’s config in plain text on your machine.
- Read what mcp install wrote before restarting Claude Desktop since the entry runs a process with your user permissions.

### 13.6 Cost optimization

- The official CLI itself is free. Cost only appears when a community chat client calls a paid model so keep those sessions short.
- Prefer direct scripted tool calls for checks that do not need a model’s decision making at all.

---

## 14. Summary

### 14.1 Key takeaways

- The MCP CLI is the mcp command from the Python SDK’s cli extra with version run dev and install.
- mcp dev opens a server in the Inspector and mcp install registers it with Claude Desktop using uv.
- For CI use a short SDK client or another scriptable tool since the official CLI has no call command.

### 14.2 Important points to remember

- The CLI does not change server code. It imports the file and runs the MCPServer object it finds.
- Use the CLI for speed and the Inspector for deep protocol detail.
- The next topic in this module is FastMCP a standalone framework that adds composition middleware and OpenAPI generation on top of the SDK.

### 14.3 Quick revision

The MCP CLI runs a Python server file opens it inside the Inspector and installs it into Claude Desktop with one command each. The next lesson covers the standalone FastMCP framework which goes further than the SDK with server composition middleware and tools generated from an OpenAPI spec.

![A stadium node for this lesson on the MCP CLI pointing to a circle node for the next lesson on FastMCP](../images/mcp-cli/1785840265940-184396096.png)

*From the terminal tools that scaffold and run a server to a framework that makes writing one even shorter.*

