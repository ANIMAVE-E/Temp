# VS Code MCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/vs-code-mcp

The previous lesson claude-desktop-mcp covered running MCP servers as local subprocesses configured through Claude Desktop. This final lesson of the module covers vs-code-mcp the same kind of local editor integrated MCP support this time built into VS Code and its Copilot Chat agent mode.

![VS Code Copilot Chat agent mode reading an mcp.json config and talking to a local MCP server](../images/vs-code-mcp/1785840243369-372344471.png)

*This is the core idea of VS Code MCP support: agent mode reads a config file and gains access to whatever tools the configured local servers expose.*

---

## 1. Introduction

### 1.1 What is it?

VS Code has built in MCP support (generally available since version 1.102). Copilot Chat in agent mode reads an mcp.json file connects to the MCP servers listed there and can call their tools while helping with your code. A workspace file lives at .vscode/mcp.json and travels with the repository. A user file opened with the MCP: Open User Configuration command applies to every project. Servers can run locally over stdio or remotely over HTTP.

### 1.2 Why does it exist?

A coding assistant is far more useful when it can act on your actual project checking a database schema or querying an issue tracker rather than only reasoning over the code visible in open editor tabs.

### 1.3 Why should you learn it?

This closes the loop on this module showing MCP integrated directly into the tool many developers already use every day right where code gets written.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a mechanic with a diagnostic scanner plugged straight into a car versus one only looking at the dashboard from across the room. VS Code MCP support is the scanner plugged in directly letting the assistant reach into your actual project data instead of only seeing what is open on screen.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer using an AI coding assistant wants it to check the current database schema or look up an open issue before suggesting a fix but copying that information into the chat by hand every time is slow and easy to forget.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without editor integrated MCP support a coding assistant is limited to whatever context a developer manually pastes in missing live project data that an MCP server could otherwise provide directly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| mcp.json | The configuration file. Its top level servers object lists each server and an optional inputs array defines values VS Code asks you for |
| Server entry | type stdio with command args env (or envFile) or type http with url and optional headers |
| Input variable | ${input:id} in a server entry. VS Code prompts for the value once and stores it securely so secrets stay out of the file |
| Agent mode | The Copilot Chat mode that can plan steps and call tools including MCP tools |
| Tools picker | The Configure Tools button in the chat box where you turn individual servers and tools on or off |
| Workspace and user scope | .vscode/mcp.json applies to one project and the user configuration applies to every project |

### 3.2 Fundamental principles

VS Code is the MCP host here. It starts stdio servers as subprocesses or connects to HTTP servers and lists their tools. Agent mode sees those tools next to its built in ones such as reading files and running terminal commands. Before a server from a workspace file starts for the first time VS Code asks you to trust it because that file can launch any process.

### 3.3 Important components

- The mcp.json configuration file listing servers and any input prompts for secrets.
- Agent mode the part of Copilot Chat that decides when to call a configured MCP tool.
- The confirmation dialog that appears before a tool runs where you can allow it once for the session or always.
- The MCP: List Servers command for starting stopping restarting and reading the output of each server.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run MCP: Add Server from the Command Palette or create .vscode/mcp.json by hand.
> - Start the server from the Start link VS Code shows above its entry in mcp.json and trust it when asked.
> - Open Chat switch to Agent mode and check the server’s tools in the tools picker.
> - Ask a question that needs the tool. Agent mode calls it after you confirm and uses the result in its answer or edit.

### 4.2 Internal processing

When agent mode decides an MCP tool can help it shows the tool name and arguments and waits for your confirmation. VS Code then sends the tools/call request to the server and folds the result into the next model turn.

![A developer prompt reaching Copilot agent mode that decides to call an MCP server process and returns a suggested edit or answer](../images/vs-code-mcp/1785840248856-303561414.png)

*Tool calling with MCP covered in an earlier module applies here too now triggered from inside the coding assistant itself.*

### 4.3 Data flow

VS Code reads mcp.json and starts a server when you start it from the editor or when chat first needs it. It caches the tool list and refreshes it when the server reports a change or is restarted.

![A workspace opening mcp.json being read configured servers starting tools being listed and those tools becoming available in agent mode](../images/vs-code-mcp/1785840246546-649844176.png)

*This startup sequence mirrors the discovery flow covered in the previous lesson on Claude Desktop just triggered by opening a VS Code workspace.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single VS Code workspace can connect to several MCP servers at once each dedicated to a different part of the development environment such as the file system a database or an issue tracker.

![A VS Code workspace connected to a file system server a database server and an issue tracker server](../images/vs-code-mcp/1785840251572-290609673.png)

*Running several dedicated servers side by side here mirrors the same multi-server pattern covered for Claude Desktop in the previous lesson.*

### 5.2 Component interaction

- Workspace scoped servers travel with a project useful for tools specific to that codebase such as its own database.
- User scoped servers apply everywhere useful for general tools you want available no matter which project you open.
- This connects back to MCP architecture covered earlier in this course with VS Code itself playing the host role.

### 5.3 Scalability considerations

As a team adopts more MCP servers workspace level configuration lets each project only enable the servers relevant to it avoiding one bloated shared configuration.

### 5.4 Where it fits in production

This pattern targets individual developer machines during active coding complementing rather than replacing any production MCP infrastructure a team runs elsewhere.

![User settings scope and workspace settings scope both feeding into server availability resulting in either availability across all projects or in one project only](../images/vs-code-mcp/1785840254813-358231945.png)

*Choosing the right scope keeps project specific tools out of unrelated workspaces while still sharing genuinely general tools everywhere.*

---

## 6. Examples

### 6.1 Beginner example

A beginner setup adds GitHub’s remote MCP server so agent mode can read issues and pull requests. It is an HTTP entry and VS Code handles the GitHub sign in:

```json
{
  "servers": {
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/"
    }
  }
}
```

### 6.2 Intermediate example

An intermediate setup adds a server for the project database next to it. Agent mode can then check the current schema before it writes a migration. The database password goes in an input variable so it never lands in the repository.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An engineering team might configure a workspace level MCP server connecting to their issue tracker so agent mode can look up the details of a ticket by number while a developer works on the matching fix.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small project scoped issue server built with the MCP Python SDK 2.x. It keeps sample issues in memory where a real one would call the tracker’s API with TRACKER_TOKEN.

```python
import os
import sys

from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("issues")

ISSUES = {
    12: {"title": "Login fails for phone numbers with +91", "label": "bug", "open": True},
    15: {"title": "Update razorpay SDK", "label": "chore", "open": True},
    18: {"title": "Dark mode for invoices page", "label": "feature", "open": False},
}


@mcp.tool()
def get_open_issues(label: str | None = None) -> list[str]:
    """List open issues for this project, optionally only those with one label such as bug."""
    return [
        f"#{number} [{issue['label']}] {issue['title']}"
        for number, issue in ISSUES.items()
        if issue["open"] and (label is None or issue["label"] == label)
    ]


@mcp.tool()
def get_issue(number: int) -> dict:
    """Return the full details of one issue by its number."""
    if number not in ISSUES:
        raise ToolError(f"issue #{number} does not exist")
    return {"number": number, **ISSUES[number]}


if __name__ == "__main__":
    token_set = bool(os.environ.get("TRACKER_TOKEN"))
    print(f"issues server starting, tracker token set: {token_set}", file=sys.stderr)
    mcp.run()

```

Save it as tools/issues_server.py and add this .vscode/mcp.json. The token is asked for once and stored by VS Code instead of being written in the file:

```json
{
  "inputs": [
    {
      "type": "promptString",
      "id": "tracker-token",
      "description": "Issue tracker API token",
      "password": true
    }
  ],
  "servers": {
    "issues": {
      "type": "stdio",
      "command": "${workspaceFolder}/.venv/bin/python",
      "args": ["${workspaceFolder}/tools/issues_server.py"],
      "env": { "TRACKER_TOKEN": "${input:tracker-token}" }
    }
  }
}
```

Before opening chat check the server with the Inspector CLI from earlier in this module:

```bash
npx @modelcontextprotocol/inspector --cli .venv/bin/python tools/issues_server.py \
  --method tools/call --tool-name get_open_issues --tool-arg label=bug
```

The result contains ["#12 [bug] Login fails for phone numbers with +91"] in its structuredContent. In agent mode you can now ask list the open bugs and fix the first one.

### 7.2 Code explanation

- get_open_issues takes an optional label so agent mode can ask for only bugs. The type hint str | None becomes an optional field in the input schema.
- get_issue raises ToolError for a missing number so agent mode gets a clear tool error instead of a crash.
- The start up message goes to stderr which VS Code shows in the server’s output channel. stdout is reserved for protocol messages.
- In mcp.json ${workspaceFolder} keeps paths correct on every teammate’s machine and ${input:tracker-token} keeps the secret out of git.

### 7.3 Best coding practices

- Scope a workspace server to the project it belongs to rather than adding it at the user level for every project.
- Keep tool names specific and descriptive since agent mode chooses tools partly based on their names and descriptions.
- Avoid printing anything to standard output except protocol responses since agent mode reads that stream directly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python and TypeScript SDKs used to build servers referenced from mcp.json.
- FastMCP covered earlier in this module for building a workspace server quickly with decorators.

### 8.2 Frameworks

Copilot Chat agent mode itself acts as the framework here deciding when to call a configured MCP tool while assisting with a coding task.

### 8.3 Tools

The MCP Inspector covered earlier in this module is useful for testing a server on its own. Inside VS Code MCP: List Servers then Show Output shows each server’s log and errors. A dev section with a watch pattern in a server entry restarts the server when its files change.

### 8.4 When to use each

Use workspace scope for anything specific to one project such as its own database and user scope for genuinely general tools you want in every project you open.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Agent mode gains access to live project data instead of only whatever a developer manually pastes into chat.
- Workspace scoped configuration keeps project specific tools cleanly separated from unrelated projects.

### 9.2 Drawbacks

- Every configured server is another process or connection to manage and each one needs a trust decision.
- A request can only carry a limited number of tools (128 at the time of writing) so many large servers must be trimmed with the tools picker.
- A misconfigured mcp.json entry can quietly leave a whole workspace without expected tools.

### 9.3 Trade-offs

Editor integrated MCP trades a small amount of setup effort per project for agent mode having direct current access to that project data.

### 9.4 Common mistakes

- Writing mcpServers as the top level key out of habit from Claude Desktop. VS Code expects servers.
- Adding a server at user scope when it really only makes sense for one specific project.
- Never starting or trusting the server and then wondering why its tools do not show up in agent mode.
- Putting tokens directly in a committed mcp.json instead of using input variables or an envFile.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice keeps project specific servers at workspace scope and only promotes a server to user scope once it is genuinely useful everywhere.

### 10.2 Optimization techniques

Disable servers in a workspace you are not actively using reducing the number of subprocesses VS Code has to manage at once.

### 10.3 Performance recommendations

Keep workspace servers fast to start since a slow starting server can delay when its tools first become available to agent mode.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft builds MCP support directly into VS Code. It became generally available in version 1.102 and covers tools resources prompts sampling and elicitation in agent mode.

### 11.2 GitHub

GitHub publishes an official MCP server including a remote endpoint so Copilot in VS Code can read and act on issues pull requests and repositories.

### 11.3 Other editors

Cursor Windsurf JetBrains IDEs and Claude Code also read MCP server configs. The JSON shapes are close enough that a server entry usually moves between editors with small edits.

### 11.4 Shared team config

Teams commonly commit .vscode/mcp.json with input variables so every developer gets the same project servers and types their own token on first use.

### 11.5 Server authors

People building servers use VS Code’s dev mode with a watch pattern so the server restarts on every save while they test it from agent mode.

### 11.6 Discovery from other apps

VS Code can discover servers already configured in other apps such as Claude Desktop through the chat.mcp.discovery.enabled setting so developers do not maintain two copies.

### 11.7 Production architecture

A typical developer setup has two or three project scoped servers in .vscode/mcp.json and a few general servers such as GitHub in the user configuration.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Configure a VS Code workspace to connect to a local MCP server exposing an open issues tool then ask Copilot Chat agent mode a question that requires calling it.

### 12.2 Step-by-step implementation

1. Create an mcp.json entry in the workspace pointing at your local issue server.
2. Reload the workspace and confirm the new tool appears in agent mode.
3. Ask agent mode to list open issues for the current project.
4. Confirm the response reflects the data returned by your local server rather than a guess.

### 12.3 Production-ready approach

A production-ready version keeps every credential out of the committed mcp.json by using input variables or an envFile that is listed in .gitignore so the configuration can be shared safely with the team.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a workspace mcp.json entry with an incorrect command path that silently fails to start the server on that machine.

### 13.2 Debugging techniques

Run MCP: List Servers pick the server and choose Show Output. Start up errors such as a wrong command path or a Python import error appear there.

### 13.3 Monitoring

Watch for a workspace server that repeatedly fails to start since that quietly removes its tools from every coding session in that project.

### 13.4 Logging

Have each workspace server log its own activity to a file since VS Code mainly reports whether a server started successfully.

### 13.5 Security

Review any mcp.json entry that arrives through a repository before trusting it since it can start an arbitrary local process on your machine. Keep tool confirmations on for tools that change data.

### 13.6 Cost optimization

Keep unused servers disabled at both workspace and user scope since idle server processes still consume local machine resources.

---

## 14. Summary

### 14.1 Key takeaways

- VS Code MCP support connects Copilot Chat agent mode to MCP servers configured through mcp.json.
- Servers can be scoped to one workspace or shared across every project through user scope.
- This brings the same local server pattern covered for Claude Desktop directly into the coding editor.

### 14.2 Important points to remember

- Workspace scope keeps project specific tools separate from unrelated projects.
- Agent mode decides on its own when a configured MCP tool can help with the current coding task.
- This closes out the frameworks and SDKs module that covered FastMCP LangChain LangGraph OpenAI Claude Desktop and now VS Code.

### 14.3 Quick revision

VS Code MCP support reads mcp.json starts configured local servers and gives Copilot Chat agent mode their tools right inside the editor. This wraps up the MCP Frameworks and SDKs module. The next module Real World MCP Use Cases starts with file-system-server covering a complete file system MCP server end to end.

![This lesson on VS Code MCP leading into the next module on Real World MCP Use Cases starting with file-system-server](../images/vs-code-mcp/1785840257995-15667449.png)

*The next module shifts from frameworks and editor integrations to fully worked real world MCP server examples starting with a file system server.*

