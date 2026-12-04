# File System Server

*AI Engineer › MCP › Real-World MCP Use Cases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/file-system-server

The previous module ended with VS Code + MCP wiring an MCP server into an editor so an AI agent inside VS Code could call tools directly. This lesson starts a new module on real-world MCP servers and the first one to look at is the file system server: a server that gives an agent controlled access to files and folders on disk.

![An AI agent calling a filesystem MCP server that reads and writes files inside a sandboxed directory](../images/file-system-server/1785839825156-631647096.png)

*A file system MCP server sits between the agent and the disk exposing read write list and search as tools while keeping access inside one directory.*

---

## 1. Introduction

### 1.1 What is it?

A file system MCP server is an MCP server that exposes local file operations as tools an AI agent can call: reading a file writing a file listing a directory and searching for files. Instead of the agent generating shell commands and hoping they run safely it calls a named tool like read_file with a path argument and the server does the actual disk operation on its behalf.

### 1.2 Why does it exist?

Agents are often useful specifically because they can look at real files such as a codebase a folder of reports or a set of logs and reason about them. But giving an agent raw shell access is dangerous because a single bad command can delete a directory or read something it should not. The file system server exists to give agents that same file access through a narrow sandboxed interface where every operation is a specific auditable tool call.

### 1.3 Why should you learn it?

The file system server is usually the first real-world MCP server developers connect to an agent because almost every agent workflow eventually needs to read or write a file. Understanding how it sandboxes access and how its tools map to plain file operations sets the pattern you will reuse when building any MCP server that touches a sensitive resource.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A developer asks an AI coding assistant to summarize every markdown file in a project and suggest which ones are outdated. Without a file system server the assistant has no way to see the files at all it can only work with text pasted into the chat. With a file system server pointed at the project folder the assistant calls list_dir to find the markdown files then read_file on each one and produces the summary directly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Companies want AI agents to work with real documents code and configuration files that already exist on disk or in a repository. Copying every file into a chat window does not scale and giving an agent unrestricted shell access is a security risk that most companies will not accept. A dedicated file system server solves this by offering exactly the operations needed read write list search inside a boundary the company controls.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a structured file system server teams end up writing one off scripts that give an agent ad hoc file access each with its own bugs and security gaps. A standard MCP file system server means every agent that speaks MCP gets the same well tested tools and every team can sandbox it the same way instead of reinventing file access safety per project.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sandbox root | The one directory the server is allowed to touch everything outside it is off limits |
| read_file | Tool that returns the contents of a file at a given path |
| write_file | Tool that creates or overwrites a file with given content |
| list_dir | Tool that lists files and subfolders inside a directory |
| search_files | Tool that finds files matching a name pattern or containing given text |
| Path traversal | An attempt to escape the sandbox root using patterns like going up a parent directory |
| Allowed directories | The official reference server’s name for its sandbox roots passed on the command line or supplied by the client through MCP Roots |

The tool names in this lesson are generic teaching names. The official reference server uses similar but longer names such as read_text_file list_directory search_files write_file edit_file and directory_tree so check the tool list of whichever server you connect to.

### 3.2 Fundamental principles

The core principle behind a file system server is sandboxing by default. Every path the agent sends is resolved against the sandbox root and if the resolved path falls outside that root the server rejects the request before touching disk. This is different from a general purpose shell tool where the boundary depends entirely on what commands the agent happens to generate.

![A server with unrestricted disk access risking data leaks compared with a server that resolves every path inside a sandboxed root](../images/file-system-server/1785839827015-110199206.png)

*Resolving every path against a fixed root and rejecting anything that resolves outside it is what makes a file system server safe to expose to an agent.*

### 3.3 Important components

- Tool registry the list of file operations the server exposes typically read_file write_file list_dir and search_files.
- Path resolver the code that turns a relative path from the agent into an absolute path and checks it against the sandbox root.
- Permission model deciding which tools are read only and which are allowed to write or delete.
- Resource layer optionally exposing file contents as MCP resources so an agent can browse them without a tool call.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent decides it needs to read or write a file and calls the matching tool with a path argument.
> - The server resolves that path against its configured sandbox root.
> - The server checks the resolved path is still inside the root rejecting it otherwise.
> - The server performs the actual file operation reading writing listing or searching.
> - The server returns the result file contents a directory listing or a confirmation back to the agent.

### 4.2 Internal processing

Internally the server keeps almost no state between calls. Each tool call is handled independently: path in then validation then the disk operation then the result out. This statelessness matches what the Tool Calling with MCP lesson in the MCP for AI Agents module expects from tools in general: they should behave predictably regardless of what happened in previous calls.

### 4.3 Data flow

Data flows from the agent as a tool call with arguments through the path resolver into the actual disk operation and back out as a tool result. If the path check fails the flow short circuits and an error goes straight back to the agent without ever touching the disk.

![A tool call flowing through a sandbox check before reaching the disk with rejected paths returning an error immediately](../images/file-system-server/1785839828666-814241937.png)

*The sandbox check sits directly in the data path so an out of bounds request never reaches the actual file system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical file system server has three parts: the tool registry that the MCP host sees the path resolver and sandbox guard that enforces the boundary and the underlying directory it is allowed to touch.

![A filesystem MCP server built from a path resolver and sandbox guard a tool registry and a resource provider all pointed at one project directory](../images/file-system-server/1785839830447-829723369.png)

*Every tool call passes through the same path resolver and sandbox guard before reaching the project directory.*

### 5.2 Component interaction

- The MCP host sends a tool call for example read_file with a path to the server.
- The path resolver and sandbox guard validate the path before any disk access happens.
- The tool registry maps the call to the right internal function read write list or search.
- The resource provider if enabled exposes selected files directly as MCP resources.

### 5.3 Scalability considerations

A file system server is usually lightweight most of its cost is disk input and output rather than compute. For very large directories list_dir and search_files should support pagination or limits so one call does not try to return thousands of entries at once. Running the server close to the disk it serves rather than over a slow network mount keeps latency low.

### 5.4 Where it fits in production

In production a file system server usually runs as a local process next to the codebase or document store it exposes often inside the same container or machine. It sits behind the same authentication and access boundary as the rest of the agent stack and its sandbox root is set explicitly in configuration never left to default to the whole disk.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a server sandboxed to a single notes folder exposing just read_file and list_dir. An agent can list the notes and read any one of them but cannot write or touch anything outside that folder. The easiest way to try this without writing code is the official reference server: running npx -y @modelcontextprotocol/server-filesystem ~/notes starts it with ~/notes as the only allowed directory.

### 6.2 Intermediate example

An intermediate example adds write_file and search_files sandboxed to a project repository. An agent can search for a function by name across the codebase read the matching file and write back an edited version all inside that one repository directory.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI coding assistant embedded in an IDE uses a file system server sandboxed to the open workspace. When a developer asks it to rename a function everywhere it is used the assistant calls search_files to find every occurrence read_file to check each usage and write_file to apply the edits all without ever leaving the workspace folder.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below implements a small file system MCP server in Python on the MCP Python SDK version 2 where the server class is MCPServer (it was called FastMCP in version 1). The sandbox check uses pathlib: resolve() turns the request into an absolute path and follows .. segments and symbolic links and is_relative_to() compares path components instead of raw strings.

```python
from pathlib import Path

from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

# The one directory this server is allowed to touch.
SANDBOX_ROOT = Path("./workspace").resolve()
SANDBOX_ROOT.mkdir(exist_ok=True)

mcp = MCPServer("filesystem")


def resolve_path(relative_path: str) -> Path:
    # resolve() makes the path absolute and follows symlinks and "..".
    full_path = (SANDBOX_ROOT / relative_path).resolve()
    # Compare path components, not raw strings. ToolError sends the message to the client.
    if not full_path.is_relative_to(SANDBOX_ROOT):
        raise ToolError(f"Path escapes sandbox: {relative_path}")
    return full_path


@mcp.tool()
def read_file(path: str) -> str:
    """Return the text of a file inside the workspace."""
    return resolve_path(path).read_text(encoding="utf-8")


@mcp.tool()
def write_file(path: str, content: str) -> str:
    """Create or overwrite a text file inside the workspace."""
    target = resolve_path(path)
    target.write_text(content, encoding="utf-8")
    return f"Wrote {len(content)} characters to {path}"


@mcp.tool()
def list_dir(path: str = ".") -> list[str]:
    """List the entries of a directory inside the workspace."""
    return sorted(p.name for p in resolve_path(path).iterdir())


if __name__ == "__main__":
    mcp.run()  # stdio transport by default

```

Why not a plain string check such as full_path.startswith(SANDBOX_ROOT)? If the root is /srv/workspace then /srv/workspace2/secrets.txt also starts with that string and would pass. And os.path.abspath does not follow symbolic links so a link inside the workspace that points to /etc would slip through. The pathlib version above rejects both cases.

You can test the server without any host app by connecting the SDK’s Client to it in memory. Save the server as fs_server.py and run this script next to it.

```python
import anyio
from mcp import Client

from fs_server import mcp


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("write_file", {"path": "notes.txt", "content": "hello from the sandbox"})
        print(result.content[0].text)
        result = await client.call_tool("read_file", {"path": "notes.txt"})
        print(result.content[0].text)
        result = await client.call_tool("list_dir", {})
        print(result.structured_content)
        result = await client.call_tool("read_file", {"path": "../outside.txt"})
        print(result.is_error, result.content[0].text)


anyio.run(main)

# Output:
# Wrote 22 characters to notes.txt
# hello from the sandbox
# {'result': ['notes.txt']}
# True Error executing tool read_file: Path escapes sandbox: ../outside.txt

```

### 7.2 Code explanation

- resolve_path joins the requested path onto the sandbox root resolves it fully and rejects anything that is not inside the root.
- read_file write_file and list_dir all call resolve_path first so no operation can bypass the check.
- Raising ToolError marks the result as an error and sends the message back to the agent so it can correct the path. Any other exception is hidden behind a generic error message.
- The docstrings become tool descriptions and the type hints become the JSON input schema the agent sees.
- The test script writes a file reads it back lists the directory then shows a blocked path traversal attempt.

### 7.3 Best coding practices

- Always resolve and validate paths before any disk operation never after.
- Reject symbolic links that point outside the sandbox root not just plain path traversal.
- Keep write operations behind an explicit flag or separate tool so read only deployments cannot accidentally allow writes.
- Log every write and delete operation with the path and the calling agent identity for later audit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- @modelcontextprotocol/server-filesystem is the official reference server from the MCP project. It takes one or more allowed directories as command line arguments and can also accept them from the client at runtime through MCP Roots.
- Python pathlib and Node fs and path modules used to implement the underlying file operations.
- watchdog in Python or chokidar in Node for servers that also need to watch for file changes.

### 8.2 Frameworks

The MCP Python SDK and MCP TypeScript SDK covered in the previous module are the usual foundations for building a file system server. They handle the protocol plumbing so the implementation only needs to define the tools and the sandbox logic.

### 8.3 Tools

Coding agents such as Claude Code Codex CLI and Gemini CLI ship their own built in file tools scoped to the project folder so they do not need a separate file system server. A standalone server is useful for chat based assistants such as Claude Desktop and for automation agents that run outside an editor.

### 8.4 When to use each

Use the reference or SDK based server when you want a well tested starting point. Build a custom one when you need extra rules for example restricting file types adding size limits or integrating with your own audit logging system.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets an agent work with real files instead of pasted text.
- Sandboxing keeps access contained to one directory limiting the blast radius of any mistake.
- Every operation is a named tool call that is easy to log and audit.

### 9.2 Drawbacks

- Only as safe as the sandbox implementation a bug in path resolution can undermine the whole boundary.
- Large directories or huge files can be slow or expensive to list and read in full.
- Does not understand file content so it cannot tell the agent whether an edit is semantically correct.

### 9.3 Trade-offs

A tighter sandbox is safer but less flexible an agent restricted to one small folder cannot help with tasks that span multiple projects. A wider sandbox is more useful but riskier. Most teams start narrow and widen the sandbox only as trust in the agent and its guardrails grows.

### 9.4 Common mistakes

- Setting the sandbox root to the whole disk or home directory instead of one project folder.
- Trusting string based path checks instead of resolving to an absolute path before comparing.
- Forgetting to also check symbolic links that can point outside the sandbox even with a correct path check.

---

## 10. Best Practices

### 10.1 Industry standards

The common standard is a single explicit sandbox root passed in as configuration rather than inferred with read and write tools clearly separated so a read only deployment can disable writes entirely.

### 10.2 Optimization techniques

Cache directory listings briefly for large folders that do not change often and stream large file reads instead of loading an entire file into memory when only a portion is needed.

### 10.3 Performance recommendations

Add limits to search_files and list_dir so a single call cannot scan an enormous tree unexpectedly and return truncated results with a note that more exist rather than blocking on a full scan.

---

## 11. Real Company Usage

### 11.1 Anthropic Claude Desktop

The official MCP documentation uses the filesystem reference server as its first example of connecting Claude Desktop to a local server. The user lists allowed folders such as Desktop and Downloads in the server arguments and Claude asks for approval before each tool call.

### 11.2 OpenAI Codex CLI

Codex CLI runs with sandbox modes such as read only and workspace write. In workspace write mode the agent can edit files inside the current project but writes outside it need explicit approval which is the same boundary idea as a sandbox root.

### 11.3 Google Gemini CLI

Gemini CLI has built in file tools such as read_file write_file list_directory and glob that are restricted to the project’s root directory. It also connects to external MCP servers when a team needs more tools.

### 11.4 Microsoft VS Code

VS Code supports MCP Roots and shares the open workspace folders with MCP servers. A file system server that respects roots automatically limits itself to the folders the developer has open.

### 11.5 JetBrains IDEs

Recent IntelliJ based IDEs include a built in MCP server that external agents can connect to. Its tools read and create files inside the open project rather than anywhere on disk.

### 11.6 Docker MCP Catalog

Docker publishes the reference servers including filesystem as container images. Running the server in a container and mounting only one host folder adds an operating system level sandbox on top of the server’s own path checks.

### 11.7 Production architecture

Across these products the shared pattern is the same: an agent never gets raw disk access. It gets a narrow set of file tools scoped to one workspace or a list of allowed folders and every operation is visible to the user or logged for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small file system MCP server sandboxed to a notes folder exposing read_file write_file list_dir and search_files then connect it to an agent and ask it to summarize and reorganize the notes.

### 12.2 Step-by-step implementation

1. Create a notes folder and add a handful of plain text files with different topics.
2. Implement the four tools with a shared resolve_path function following the code implementation section above.
3. Register the tools on an MCPServer from the MCP Python SDK covered in the previous module and start it over stdio.
4. Connect an agent host to the server and ask it to list the notes read each one and summarize them.
5. Ask the agent to write a new summary file back into the notes folder and confirm it lands inside the sandbox.

### 12.3 Production-ready approach

For production add logging of every call with the path and result add size limits on read and write and consider a read only mode that disables write_file entirely for agents that should only be able to look not change anything.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a sandbox check that compares raw strings instead of resolved absolute paths letting a crafted path traversal string slip through. Another is forgetting that symbolic links can point outside the sandbox even when the link itself lives inside it.

### 13.2 Debugging techniques

Log the requested path the resolved absolute path and the sandbox root on every call during development so a rejected or unexpectedly accepted request is easy to trace.

### 13.3 Monitoring

Monitor the rate of rejected path requests a sudden spike can indicate an agent stuck in a loop trying paths outside the sandbox or a bug in how it is constructing paths.

### 13.4 Logging

Log every write and delete with a timestamp the path and which agent or session made the call so any unwanted change can be traced back and if needed reverted.

### 13.5 Security

Treat the sandbox root as the single most important line of defense review its configuration in code review and add automated tests that specifically try path traversal patterns to confirm they are rejected.

### 13.6 Cost optimization

File operations are cheap compared to model calls so cost here is mostly about avoiding wasted round trips batch related reads where the tool supports it instead of one file per call when many are needed.

---

## 14. Summary

### 14.1 Key takeaways

- A file system server exposes read write list and search as MCP tools instead of raw shell access.
- Sandboxing to one root directory with strict path resolution is what makes it safe to hand to an agent.
- The next lesson covers the database server exposing safe scoped database queries as MCP tools.

### 14.2 Important points to remember

- Always validate paths against an absolute sandbox root never trust a raw string comparison.
- Separate read tools from write tools so access can be scoped down when needed.
- The next lesson covers the database server following the same idea of scoped tool based access applied to a database instead of a disk.

### 14.3 Quick revision

The file system server gives an agent sandboxed tool based access to files read_file write_file list_dir and search_files all checked against one root directory. The next lesson covers the database server applying the same scoped access pattern to database queries.

![A stadium shape for this lesson on the file system server pointing to a circle for the next lesson on the database server](../images/file-system-server/1785839833855-783306909.png)

*This lesson covered the file system server. The next lesson moves from files to a database covering the database server.*

