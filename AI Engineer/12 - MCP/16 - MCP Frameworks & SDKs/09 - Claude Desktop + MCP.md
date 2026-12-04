# Claude Desktop MCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/claude-desktop-mcp

The previous lesson openai-mcp looked at how OpenAI built MCP support directly into its cloud based Responses API. This lesson covers claude-desktop-mcp a very different setting: running MCP servers as local processes on your own machine configured and launched by the Claude Desktop application.

![Claude Desktop reading a config file and starting two local MCP server processes it then talks to](../images/claude-desktop-mcp/1785840143511-874987376.png)

*This is the core idea of Claude Desktop MCP: the app reads a config file and launches MCP servers as local processes it manages directly.*

---

## 1. Introduction

### 1.1 What is it?

Claude Desktop MCP support lets the Claude Desktop app read a local configuration file called claude_desktop_config.json. It starts each server listed there as a subprocess on your machine and makes the server’s tools available inside a normal chat. On macOS the file lives at ~/Library/Application Support/Claude/claude_desktop_config.json and on Windows at %APPDATA%\Claude\claude_desktop_config.json. The quickest way to open it is Settings then Developer then Edit Config. This file is for local stdio servers. Remote servers are added separately as custom connectors and many servers can also be installed in one click as desktop extensions.

### 1.2 Why does it exist?

Many useful MCP servers work best close to your own machine such as ones reading local files or a local git repository. Claude Desktop MCP support gives Claude access to exactly that kind of local capability without any cloud hosting involved.

### 1.3 Why should you learn it?

This is the most common way individual developers first try MCP hands on since it needs no server hosting or API integration work only a small local configuration file.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of plugging a new peripheral into your laptop. You do not rebuild your laptop you just plug it in and your existing software can now use it. Adding an MCP server entry to the Claude Desktop config file works the same way giving Claude a new local capability without changing the app itself.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer wants Claude to read files from a specific project folder or check the status of a local git repository but does not want to stand up a hosted server or write custom API integration code just to try this out.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without local server support every MCP capability would need to be hosted somewhere reachable over the network even for tasks that only make sense on your own machine such as reading a local file.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| claude_desktop_config.json | The local file whose mcpServers object lists the servers Claude Desktop should start |
| Server entry | One key under mcpServers with a command args and optional env used to launch the server |
| stdio transport | The channel Claude Desktop uses to talk to each server process it starts: JSON-RPC over stdin and stdout |
| Tools menu | The control in the chat box that lists connected servers and their tools so you can turn them on or off. Older versions showed a hammer icon instead |
| Desktop extension | A packaged local server (an .mcpb file previously .dxt) that installs from Settings without editing JSON |
| Custom connector | A remote MCP server added by URL in Settings rather than in the config file |

### 3.2 Fundamental principles

Every server listed in the configuration file is started as a subprocess when Claude Desktop launches and Claude Desktop talks to it over the stdio transport covered in an earlier module on transports.

### 3.3 Important components

- The configuration file listing server names with the command args and env needed to start each one.
- The subprocess Claude Desktop spawns for each configured server.
- The tools menu in the chat box showing every connected server and tool with a switch to turn each one off.
- The permission prompt Claude shows before a tool runs where you can allow it once or always.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Open Settings then Developer then Edit Config and add an entry under mcpServers.
> - Fully quit Claude Desktop (closing the window is not enough) and open it again.
> - Claude Desktop starts each configured server as a subprocess and connects over stdio.
> - The server’s tools appear in the tools menu. When Claude wants to use one it asks for your permission first.

### 4.2 Internal processing

During a conversation when the model decides a configured tool would help Claude Desktop shows a permission prompt. Once you allow it Claude Desktop sends a tools/call request to the right local server process and gives the result back to the model.

![A user question reaching the Claude model that decides to call a tool forwards the request to a local MCP server process and continues once it responds](../images/claude-desktop-mcp/1785840148403-95310734.png)

*Tool calling with MCP covered in an earlier module works exactly the same way here just with the server running as a local process instead of a remote one.*

### 4.3 Data flow

At startup Claude Desktop reads each config entry spawns the matching subprocess sends an initialize request and receives back the list of tools that server exposes.

![A config file entry leading to a spawned subprocess an initialize request a tool list response and the hammer icon showing available tools](../images/claude-desktop-mcp/1785840152508-762715908.png)

*This discovery sequence runs once per server at startup and is exactly what makes a new tool appear behind the hammer icon.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single Claude Desktop installation can run several local servers at once each dedicated to a different local resource such as the file system a git repository or a notes folder.

![Claude Desktop running a file system server a git server and a notes server each reaching its own local resource](../images/claude-desktop-mcp/1785840150268-95090347.png)

*Running several dedicated local servers side by side mirrors the multi-server architecture covered earlier in this course just entirely on one machine.*

### 5.2 Component interaction

- Each server entry in the config file behaves like one client-server pair matching the MCP architecture covered earlier in this course.
- Claude Desktop itself plays the host role coordinating between the model and every locally running server.
- The next lesson looks at a similar local server pattern this time inside VS Code instead of Claude Desktop.

### 5.3 Scalability considerations

Running many local servers at once increases how many subprocesses Claude Desktop manages so it is worth only enabling servers you are actively using.

### 5.4 Where it fits in production

This setup is aimed at individual developer machines rather than shared production infrastructure since every server here runs locally under one person account.

---

## 6. Examples

### 6.1 Beginner example

A beginner config adds the official file system reference server scoped to one folder:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/Users/asha/projects/shop-api"
      ]
    }
  }
}
```

### 6.2 Intermediate example

An intermediate config adds the git reference server for the same repository next to it. It is a Python server run through uvx:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/Users/asha/projects/shop-api"]
    },
    "git": {
      "command": "uvx",
      "args": ["mcp-server-git", "--repository", "/Users/asha/projects/shop-api"]
    }
  }
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A developer working on a large codebase might run a file system server scoped to the project folder a git server for the same repository and a documentation search server all configured locally so Claude can answer detailed questions about that specific project.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small notes server of the kind a Claude Desktop entry would launch. It is built with the MCP Python SDK 2.x and only reads files inside the folder passed on the command line:

```python
import sys
from pathlib import Path

from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

NOTES_DIR = Path(sys.argv[1] if len(sys.argv) > 1 else "~/notes").expanduser().resolve()
mcp = MCPServer("notes")


def safe_path(name: str) -> Path:
    path = (NOTES_DIR / name).resolve()
    if not path.is_relative_to(NOTES_DIR):
        raise ToolError(f"{name} is outside the notes folder")
    return path


@mcp.tool()
def list_notes() -> list[str]:
    """List the markdown notes in the notes folder."""
    return sorted(p.name for p in NOTES_DIR.glob("*.md"))


@mcp.tool()
def read_note(name: str) -> str:
    """Read one note by file name such as standup.md."""
    path = safe_path(name)
    if not path.is_file():
        raise ToolError(f"no note named {name}")
    return path.read_text(encoding="utf-8")


if __name__ == "__main__":
    print(f"notes server reading {NOTES_DIR}", file=sys.stderr)
    mcp.run()

```

The matching entry in claude_desktop_config.json. Use absolute paths everywhere because Claude Desktop does not start in your project folder and does not see your shell’s PATH:

```json
{
  "mcpServers": {
    "notes": {
      "command": "/Users/asha/.local/bin/uv",
      "args": [
        "run", "--with", "mcp>=2.3", "python",
        "/Users/asha/mcp/notes_server.py", "/Users/asha/notes"
      ]
    }
  }
}
```

Before touching the config test the server the same way Claude Desktop will run it. This script starts it over stdio and calls both tools:

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

SERVER = StdioServerParameters(command=sys.executable, args=["notes_server.py", "notes"])


async def main():
    async with Client(SERVER) as client:
        print("tools:", [tool.name for tool in (await client.list_tools()).tools])
        notes = await client.call_tool("list_notes", {})
        print("notes:", notes.structured_content["result"])
        standup = await client.call_tool("read_note", {"name": "standup.md"})
        print(standup.content[0].text)
        escape = await client.call_tool("read_note", {"name": "../secret.txt"})
        print("blocked:", escape.is_error, "-", escape.content[0].text)


asyncio.run(main())

```

Run with a notes folder that holds ideas.md and standup.md it prints:

```text
tools: ['list_notes', 'read_note']
notes: ['ideas.md', 'standup.md']
# Standup
Ship the GST invoice fix today.

blocked: True - Error executing tool read_note: ../secret.txt is outside the notes folder
```

### 7.2 Code explanation

- NOTES_DIR comes from the first command line argument so the config decides which folder the server may read.
- safe_path resolves the requested name and rejects anything outside NOTES_DIR such as ../secret.txt. ToolError turns that into a clean tool error.
- list_notes and read_note are ordinary typed functions. The SDK builds their input schemas from the type hints.
- The start up message goes to stderr. Claude Desktop copies stderr into the server’s log file while stdout carries only protocol messages.
- check_notes.py is a real MCP client. If it works in the terminal the same server will work in Claude Desktop.

### 7.3 Best coding practices

- Keep a local server focused on one resource such as one folder or one repository.
- Never print to stdout from a stdio server. Use stderr or Python logging which Claude Desktop collects into the server’s log file.
- Resolve and check every path against the allowed folder before reading or writing a file.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python and TypeScript SDKs used to build the local servers Claude Desktop launches. The Python SDK’s mcp install command writes the config entry for you.
- FastMCP covered earlier in this module whose fastmcp install claude-desktop command does the same for FastMCP servers.

### 8.2 Frameworks

The reference servers in the official modelcontextprotocol/servers repository such as filesystem git fetch and memory and many community servers can be dropped straight into a Claude Desktop config without writing any code.

### 8.3 Tools

MCP Inspector covered earlier in this course is useful for testing a server on its own before adding it to the Claude Desktop configuration file.

### 8.4 When to use each

Use an existing reference server whenever one already covers the resource you need and build a custom server with FastMCP only for something genuinely specific to your own setup.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No hosting or network setup is needed since every server runs locally as a subprocess.
- Local servers can safely access local resources such as files that a remote server should never touch directly.

### 9.2 Drawbacks

- Local servers only run while your machine and Claude Desktop are open unlike a hosted server available at any time.
- Sharing a local server setup with a teammate means sharing configuration and setup steps not just a URL.

### 9.3 Trade-offs

Local servers trade always on availability for direct low latency access to resources that only make sense on one specific machine.

### 9.4 Common mistakes

- Editing the configuration file but not fully quitting Claude Desktop so the changes never take effect.
- Using a bare command like uv or npx that is not on the PATH Claude Desktop sees. Use the full path from which uv when that happens.
- Using relative paths for the server script or the folder it should open.
- Pointing a file system server at a folder far broader than the task actually needs.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice scopes every local server to the smallest folder or resource the current task actually needs rather than granting broad access by default.

### 10.2 Optimization techniques

Only keep servers enabled in the configuration file that you are actively using since each one adds a subprocess Claude Desktop must manage on startup.

### 10.3 Performance recommendations

Keep local servers lightweight since they run alongside Claude Desktop itself on the same machine and share its resources.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic introduced MCP in November 2024 and Claude Desktop was the first app to support local MCP servers through claude_desktop_config.json.

### 11.2 Desktop extensions

Anthropic later added desktop extensions: a packaged server in a single .mcpb file (originally .dxt) that installs from Settings with no JSON editing or local Python or Node setup.

### 11.3 Reference servers

The modelcontextprotocol/servers repository publishes reference servers such as filesystem git fetch and memory with ready to paste Claude Desktop config snippets in their READMEs.

### 11.4 SDK install commands

Both the Python SDK (mcp install) and FastMCP (fastmcp install claude-desktop) write Claude Desktop entries for you which shows how central this config format became.

### 11.5 Remote connectors

For servers that should not run on a laptop Claude supports custom connectors that point at a remote MCP server URL so the same tools work in Claude Desktop and on the web.

### 11.6 Individual developers

A very common personal setup is a file system server scoped to one project plus a git server so Claude can answer questions about that codebase.

### 11.7 Production architecture

A typical individual setup runs two or three local servers such as file system git and notes from one small config file plus any remote connectors the workspace has enabled.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Configure Claude Desktop to run a local file system server scoped to one project folder then ask Claude a question requiring it to read a specific file.

### 12.2 Step-by-step implementation

1. Open Settings then Developer then Edit Config to find claude_desktop_config.json.
2. Add a filesystem entry with the absolute path of the one folder it should be scoped to.
3. Fully quit and reopen Claude Desktop and confirm the server and its tools appear in the tools menu.
4. Ask Claude a question that requires reading a file from that folder and approve the tool call when asked.

### 12.3 Production-ready approach

A more careful setup scopes the file system server to the narrowest folder possible and removes servers from the configuration file as soon as a task no longer needs them.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a malformed configuration file that silently prevents every server in that file from starting not just the broken entry.

### 13.2 Debugging techniques

Check the logs when a tool never appears. On macOS they are in ~/Library/Logs/Claude where mcp.log covers connections and mcp-server-NAME.log holds each server’s stderr. On Windows look in %APPDATA%\Claude\logs. Running the exact command from the config in a terminal usually shows the error straight away.

### 13.3 Monitoring

Watch for a server subprocess that fails to start or exits immediately since Claude Desktop will simply show no tools for that entry.

### 13.4 Logging

Write server logs to stderr. Claude Desktop saves them in that server’s mcp-server-NAME.log file so you do not need a separate log file for most debugging.

### 13.5 Security

Never point a local server at a folder containing sensitive files outside the current project since anything inside its scope becomes readable through chat.

### 13.6 Cost optimization

Local servers add no per-call cost the way a hosted API does but keeping unused ones disabled still saves local machine resources.

---

## 14. Summary

### 14.1 Key takeaways

- Claude Desktop runs local MCP servers as subprocesses listed in claude_desktop_config.json.
- It connects to each one over stdio shows their tools in the tools menu and asks permission before a tool runs.
- Remote servers are added as custom connectors and packaged servers can be installed as desktop extensions.

### 14.2 Important points to remember

- Configuration changes require restarting Claude Desktop before they take effect.
- Local servers should be scoped as narrowly as possible to the resource a task actually needs.
- The next lesson vs-code-mcp covers a very similar local server pattern this time inside VS Code.

### 14.3 Quick revision

Claude Desktop reads a local configuration file launches MCP servers as subprocesses and connects to them over stdio so their tools are available in chat after your approval. The next lesson covers vs-code-mcp bringing the same local server pattern into VS Code for coding assistants.

![This lesson on Claude Desktop MCP leading into the next lesson on VS Code MCP](../images/claude-desktop-mcp/1785840155065-108177632.png)

*The next lesson applies this same local server configuration pattern inside VS Code instead of Claude Desktop.*

