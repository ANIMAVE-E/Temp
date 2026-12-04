# Local MCP Servers

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/local-mcp-servers

The previous lesson covered remote MCP servers that run centrally and are reached over the network. This lesson covers the opposite pattern: local MCP servers that run on the same machine as the host. The stdio lesson explained the transport. This one is about how local servers are installed and configured and kept safe in real hosts.

![A host connecting to a local server with direct access to local files](../images/local-mcp-servers/1785824675444-224399481.png)

*A local server runs on the same machine as its host.*

---

## 1. Introduction

### 1.1 What is it?

A local MCP server is a program that runs on the user's own machine next to the host application. Almost always the host starts it as a subprocess and talks to it over stdio. A few local servers instead listen on a localhost HTTP port. Either way nothing leaves the machine and the server can use local resources such as files and Git repositories and other installed apps.

### 1.2 Why does it exist?

Many useful tools only make sense on the user's machine. An AI assistant that edits your code must read your project files. One that runs your tests must use your local toolchain. A remote server cannot see those things. A local server can and it needs no hosting or login or network setup.

### 1.3 Why should you learn it?

Local servers are the first kind most developers install. The filesystem and Git and database helpers that power coding assistants are usually local. Knowing how hosts find and start them and what access they get is essential both for using them and for building your own safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A personal notebook kept on your own desk needs no mailing address or postal service since only you ever use it directly. A local MCP server works the same way serving just its one host on the same machine with no network infrastructure required.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer wants their editor's AI assistant to read files in one project folder and nothing else. A remote server cannot reach the laptop's disk and uploading the code elsewhere is not allowed by company policy. A local server started by the editor with access to just that folder solves it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Not every MCP use case needs the operational overhead of a remote server and recognizing when a local server is genuinely sufficient keeps a project simple.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Local server | An MCP server running on the same machine as its host usually started by the host over stdio |
| Host configuration file | A JSON file where the host lists the servers to start with their command and args and env |
| Launcher | A command such as npx or uvx or docker run that fetches and starts a published server package |
| Allowed directory | A folder the server is told it may use. Good local servers refuse paths outside it |
| Roots | An MCP feature where the client tells the server which folders or URIs the user is working in |
| User permissions | A local server runs as the logged in user so it can do anything that user can do |

### 3.2 Fundamental principles

A local server runs with the same operating system permissions as the user who started the host. That gives it direct access to local files and programs. It also means the server itself must limit what it touches because the operating system will not stop it.

![A host connecting to a local server that accesses the local file system and local applications](../images/local-mcp-servers/1785823644758-330773477.png)

*The server can reach local files and apps directly.*

### 3.3 Important components

- The host configuration file that lists each local server.
- The launcher command that starts the server package.
- Arguments and environment variables that tell the server which folder or repository or API key to use.
- The server's own checks that keep it inside the folders it was given.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user adds a server entry to the host's configuration file with a command and args and optional env.
> - When the host starts it launches each configured server as a subprocess and runs the MCP initialize handshake over stdio.
> - The host lists each server's tools and offers them to the model.
> - When the model calls a tool the server works directly on local files or programs and returns the result.
> - When the host quits it closes each server's stdin and the servers exit.

### 4.2 Internal processing

A local server needs no network and no authentication server and no deployment pipeline. A remote server needs all three. The trade is that the local server is only available on that one machine.

![A local server needing no network layer or auth server compared with a remote server requiring network auth and deployment](../images/local-mcp-servers/1785823646262-28158833.png)

*No network or auth server is needed for a local server.*

### 4.3 Data flow

Typical local servers include file system access and Git and local databases such as SQLite and browser automation with a local browser and helpers for desktop apps. Each one needs something that exists only on the user's machine.

![Personal dev tools editor extensions and desktop AI assistants as common local server use cases](../images/local-mcp-servers/1785823647995-822953642.png)

*Typical local servers work with files and Git and local apps.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host such as Claude Desktop reads its configuration file at startup and launches one subprocess per configured server. On macOS this file is ~/Library/Application Support/Claude/claude_desktop_config.json and on Windows it is %APPDATA%\Claude\claude_desktop_config.json. VS Code reads .vscode/mcp.json in a workspace or a user level mcp.json. Cursor and Gemini CLI use similar files.

![A Claude Desktop config file specifying a server command and arguments spawned as a local subprocess on startup](../images/local-mcp-servers/1785823649509-540489122.png)

*The host reads its config file and starts each server.*

### 5.2 Component interaction

- The stdio transport lesson earlier in this module explains the pipes local servers talk over.
- The next lesson covers connection management: how a host starts and tracks and cleans up connections to local and remote servers.
- Roots and permissions come back in Module 12 (sandboxing and permission management).
- The Claude Desktop MCP and VS Code MCP lessons in Module 16 walk through those hosts' configuration in detail.

### 5.3 Scalability considerations

A local server serves one user so there is no load balancing to plan. What does grow is the number of servers. Each configured server is a separate process with its own memory and each host starts its own copy. Ten servers in two editors means twenty processes. Keep the list to servers you actually use.

### 5.4 Where it fits in production

Local servers are standard for developer machines and desktop assistants even in large companies. Companies often publish an approved list of local servers and pin their versions so every developer runs the same reviewed code.

---

## 6. Examples

### 6.1 Beginner example

The quickest start is a ready made server. This Claude Desktop configuration adds the official filesystem server with access to one folder:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/Users/asha/projects"
      ]
    }
  }
}
```

npx downloads the package the first time and runs it. The last argument is the allowed directory and the server refuses paths outside it. After saving the file restart Claude Desktop and the server's tools appear in the app.

### 6.2 Intermediate example

Several local servers can run side by side and each can get its own settings. Here the official Git server is pointed at one repository and a custom Python server gets an API key through env:

```json
{
  "mcpServers": {
    "git": {
      "command": "uvx",
      "args": ["mcp-server-git", "--repository", "/Users/asha/projects/shop-api"]
    },
    "local-files": {
      "command": "/Users/asha/.venvs/mcp/bin/python",
      "args": ["/Users/asha/tools/file_server.py", "/Users/asha/projects"],
      "env": { "LOG_LEVEL": "INFO" }
    }
  }
}
```

Notice the absolute paths. A desktop app does not start in your project folder and often has a shorter PATH than your terminal. Pointing at the exact Python inside a virtual environment makes sure the server finds its installed packages.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A developer uses VS Code with a workspace .vscode/mcp.json that lists the filesystem and Git servers for that repository. The file is committed so every teammate who opens the project gets the same local servers. Each teammate's editor starts its own copies on their own machine.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the local-files server from the configuration above. It takes the allowed folder as an argument and refuses any path that resolves outside it. Save it as file_server.py.

```python
import sys
from pathlib import Path

from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

if len(sys.argv) != 2:
    print("usage: file_server.py <allowed-folder>", file=sys.stderr)
    sys.exit(1)

ROOT = Path(sys.argv[1]).expanduser().resolve()
mcp = MCPServer("local-files")


def safe_path(relative: str) -> Path:
    path = (ROOT / relative).resolve()
    if not path.is_relative_to(ROOT):
        raise ToolError(f"{relative} is outside the allowed folder")
    return path


@mcp.tool()
def list_files(folder: str = ".") -> list[str]:
    """List files under a folder inside the allowed root."""
    base = safe_path(folder)
    return sorted(str(p.relative_to(ROOT)) for p in base.rglob("*") if p.is_file())


@mcp.tool()
def read_file(path: str) -> str:
    """Read a text file inside the allowed root."""
    return safe_path(path).read_text(encoding="utf-8")


if __name__ == "__main__":
    print(f"serving files from {ROOT}", file=sys.stderr)
    mcp.run()
```

This client starts the server exactly as a host would and tries a normal read and an escape attempt. Put a projects folder next to it with shop-api/README.md inside and a secret.txt outside it.

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["file_server.py", "projects"])


async def main():
    async with Client(params) as client:
        files = await client.call_tool("list_files", {})
        print("files:", files.structured_content)
        readme = await client.call_tool("read_file", {"path": "shop-api/README.md"})
        print(readme.content[0].text)
        escape = await client.call_tool("read_file", {"path": "../secret.txt"})
        print("is_error:", escape.is_error)
        print(escape.content[0].text)


asyncio.run(main())
```

```text
files: {'result': ['shop-api/README.md']}
FastAPI service for the shop backend.
Run with: uvicorn app:app --reload

is_error: True
Error executing tool read_file: ../secret.txt is outside the allowed folder
```

The server's stderr also shows its startup line and a log entry for the refused call. The path check happens inside the server. Nothing in the operating system would have stopped it from reading secret.txt.

### 7.2 Code explanation

- The allowed folder comes from sys.argv so the host configuration decides what the server may touch.
- resolve() turns ../ and symbolic links into a real absolute path. is_relative_to then checks that path is still inside ROOT. Checking the raw string instead would miss tricks like shop-api/../../secret.txt.
- Raising ToolError returns a clean error result (is_error true) with a readable message instead of crashing the call.
- The startup message and usage errors go to stderr so stdout stays clean for the protocol.
- list_files returns a list so the SDK also sends it as structured content which the client reads from structured_content.

### 7.3 Best coding practices

- Take the allowed folders or resources as explicit arguments and refuse anything outside them.
- Use absolute paths in host configuration for both the command and its arguments.
- Start fast. Load heavy indexes or models on the first tool call that needs them.
- Write all logs to stderr.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Reference servers from the MCP project such as @modelcontextprotocol/server-filesystem (npm) and mcp-server-git (PyPI).
- The official SDKs where MCPServer.run() in Python uses stdio by default.
- Launchers: npx for Node packages and uvx for Python packages and docker run -i for containerised servers.

### 8.2 Frameworks

Hosts provide the configuration layer. Claude Desktop uses claude_desktop_config.json. VS Code uses mcp.json with a type of stdio. Cursor uses its own mcp.json and Gemini CLI uses settings.json. Claude Code adds local servers with claude mcp add.

### 8.3 Tools

MCP Inspector starts a local server with the same command a host would use, for example npx @modelcontextprotocol/inspector python file_server.py ~/projects. It is the best way to test a server before adding it to a host.

### 8.4 When to use each

Use a local server when the tool needs the user's machine: their files or repositories or local apps. Use a remote server when the tool wraps a shared system or must serve many users.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No hosting or network or authentication setup.
- Direct access to local files and tools that a remote server cannot reach.
- Very low latency and data never leaves the machine.

### 9.2 Drawbacks

- Each user installs and updates the server themselves so versions drift.
- It runs with the user's full permissions so a buggy or malicious server can do real damage.
- It only works on that one machine and only while the host is running.

### 9.3 Trade-offs

Local servers trade central control and sharing for simplicity and direct access to the user's own environment. They are the right choice for personal and machine specific tools.

### 9.4 Common mistakes

- Relative paths or a bare python command in the host configuration that break when the host starts from a different folder.
- Giving a filesystem server your whole home folder when it needs one project.
- Installing servers from unknown packages without reading what they do.
- Building a local server for something the whole team needs which should be one remote server.

---

## 10. Best Practices

### 10.1 Industry standards

Teams publish an approved list of local servers with pinned versions. They commit workspace configuration such as .vscode/mcp.json so everyone gets the same setup and keep secrets out of those files.

### 10.2 Optimization techniques

Keep startup time short because the host waits for every server to finish initialize before its tools appear. Remove servers you no longer use since each one is a running process.

### 10.3 Performance recommendations

The transport is already fast. Focus on what the tools do: limit how many files a search walks and cap the size of results so a single call does not flood the model's context.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI starts local servers listed under mcpServers in its settings.json with a command and args and env.

### 11.2 OpenAI

OpenAI's Codex CLI and the Agents SDK (through MCPServerStdio) start local MCP servers as subprocesses.

### 11.3 Anthropic

Claude Desktop starts local servers from claude_desktop_config.json and also supports one click desktop extensions that bundle a local server. Claude Code adds local servers with claude mcp add.

### 11.4 Cursor

Cursor reads local server entries from an mcp.json file in the project or in the user's home folder and starts them for its agent.

### 11.5 Amazon

AWS Labs publishes open source MCP servers whose install guides run them locally with uvx and pass AWS profile settings through env.

### 11.6 Microsoft

VS Code starts local servers of type stdio from mcp.json for Copilot agent mode and can ask the user for secret values the first time a server starts.

### 11.7 Production architecture

A typical developer setup runs a few local servers for files and Git and the local database. It also connects to a few company remote servers for tickets and docs. The host shows all their tools together.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the local-files server from section 7 and add it to a real host such as Claude Desktop or VS Code.

### 12.2 Step-by-step implementation

1. Build the server with list_files and read_file and the allowed folder check.
2. Test it with MCP Inspector using the same command a host would use.
3. Add it to your host configuration with absolute paths and restart the host.
4. Ask the assistant to read a file inside the folder and then one outside it. Confirm the second is refused.
5. Find the host's MCP log and check your stderr messages appear there.

### 12.3 Production-ready approach

A production ready local server takes its allowed scope as arguments and enforces it. It starts quickly and logs only to stderr. It is published as a versioned package that users install through a launcher.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a configuration that works in your terminal but not in the host: a relative path or a command not on the host's PATH or a virtual environment that is not used. JSON syntax errors in the configuration file such as a trailing comma also stop every server from loading.

### 13.2 Debugging techniques

Run the exact command and arguments from the configuration in a terminal. If it fails there fix the server first. If it works there check the host's MCP logs. Claude Desktop writes per server log files and VS Code shows them in its Output panel. The server's stderr is in those logs.

### 13.3 Monitoring

There is little to monitor beyond whether the process starts and stays up. Hosts show a status for each server. A server that keeps restarting usually crashes on startup.

### 13.4 Logging

Write logs to stderr as covered in the stdio transport lesson. The host collects them into its log files without corrupting the protocol channel.

### 13.5 Security

A local server can do anything your user account can do. Install servers only from sources you trust and pin their versions. Give each one the narrowest folder or repository it needs. If a local server listens on HTTP it must bind to 127.0.0.1 and check the Origin header so websites in your browser cannot call it.

### 13.6 Cost optimization

Local servers have no hosting cost. They use local CPU and memory so remove unused servers and avoid heavy startup work.

---

## 14. Summary

### 14.1 Key takeaways

- A local MCP server runs on the user's machine and is usually started by the host over stdio.
- Hosts list local servers in a configuration file with command and args and env.
- Local servers run with the user's permissions so they must limit their own scope.

### 14.2 Important points to remember

- Use absolute paths in host configuration.
- Give each server only the folders or repositories it needs and check paths after resolving them.
- Local servers cannot be shared across machines or users.
- The next lesson covers connection management.

### 14.3 Quick revision

A local MCP server runs on the same machine as its host and is configured with a command and args in the host's configuration file. It gets direct access to local files and tools with no network setup but runs with the user's full permissions so it must enforce its own limits. The next lesson covers connection management for both local and remote servers.

