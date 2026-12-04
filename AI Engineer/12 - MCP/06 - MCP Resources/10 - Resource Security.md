# Resource Security

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-security

The previous lesson covered resource versioning. This final lesson of the module covers resource security. It shows why access control still matters for data that is strictly read-only.

![A client request going through an access control check returning content if allowed or an access denied error if not](../images/resource-security/1785825923621-466014072.png)

*Every read request passes an access check before any content is returned.*

---

## 1. Introduction

### 1.1 What is it?

Resource security is the practice of controlling which resources a given client can read and of validating every URI a client sends. Resources are read-only and have no side effects but they still decide what data leaves the server.

### 1.2 Why does it exist?

Security exists because read-only does not mean harmless. A resource can expose passwords customer records or salary sheets and whatever a resource returns may end up inside the AI model's context and from there in a reply or a log.

### 1.3 Why should you learn it?

Overlooking resource security is a common and serious mistake since developers often focus security effort on tools while treating resources as automatically safe.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library restricts access to its rare archives section even though simply reading a book causes no direct harm because not everyone should be able to view certain sensitive material. Resource security applies this same logic to read-only server data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A file system server exposing a files://path template without proper restriction could let a client read far more than intended including sensitive files well outside the originally intended project directory.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Treating resources as automatically safe simply because they are read-only is a common security gap that specifically needs deliberate attention.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Access control | Deciding whether a specific caller may read a specific resource |
| Path traversal | Using parts like ../ in a file based URI to reach files outside the intended folder |
| Symlink escape | A symbolic link inside the allowed folder that points to a file outside it. Only resolving the real path catches it |
| Prefix confusion | A naive startswith check that treats /srv/project_backup as inside /srv/project because the strings share a prefix |
| Scoping | Limiting each caller to the subset of resources it is meant to see |
| Least privilege | Giving a server and each caller only the access they actually need |

### 3.2 Fundamental principles

An unrestricted files://path template is vulnerable to a path traversal attack potentially granting access to files well outside the intended scope.

![An unrestricted file template vulnerable to a path traversal attack gaining access to files outside the intended scope](../images/resource-security/1785825925632-118854608.png)

*An unchecked file template lets a traversal request reach files outside the intended folder.*

### 3.3 Important components

- Access control as the check that runs before content is returned.
- URI validation as the defence against path traversal symlink escapes and prefix confusion in file based templates.
- Scoping as the way one server serves callers with different levels of trust.
- Content hygiene as the reminder that resource text reaches the model and can carry hidden instructions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a resources/read request for a specific URI.
> - The server works out who is calling. Over stdio the server runs as a local process with the user's own permissions. Over HTTP it identifies the caller from a verified OAuth access token (Module 12).
> - The server validates the URI and checks it against that caller's scope.
> - If allowed it returns the content. If not it returns an error that does not reveal whether the hidden resource exists.

### 4.2 Internal processing

Different clients can be scoped to different levels of access with client A restricted to project files only while client B has broader access including admin files.

![Client A scoped to project files only and client B scoped to project and admin files](../images/resource-security/1785825927301-988396714.png)

*Client A can read only project files while client B can also read admin files.*

### 4.3 Data flow

Every requested URI should be validated against the caller's allowed scope before the server decides to serve or reject it. The same rule applies to resources/list. Do not list resources the caller is not allowed to read because even a name like admin/salaries.csv leaks information.

![A requested URI being validated against the allowed scope resulting in serve or reject](../images/resource-security/1785825928803-929288036.png)

*The requested URI is checked against the allowed scope and then served or rejected.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 6 MCP Resources having now covered what resources are URIs static and dynamic resources templates discovery reading pagination versioning and finally security.

![Module 6 complete covering what are resources URIs static and dynamic templates and discovery reading pagination and versioning and resource security](../images/resource-security/1785825931951-476245539.png)

*Module 6 is complete: resources from URIs to security.*

### 5.2 Component interaction

- The next module MCP Tools covers the model controlled action primitive in the same full technical depth.
- This connects directly to authentication and authorization covered in Module 12 examining access control at a broader system level.
- It also connects to resource templates covered earlier in this module that are especially vulnerable without proper validation.

### 5.3 Scalability considerations

Efficient access control checks are essential as a server scales to serve many different clients with varying levels of authorized access.

### 5.4 Where it fits in production

Every production server exposing sensitive data through resources needs deliberate tested access control never relying on read-only status alone for safety.

---

## 6. Examples

### 6.1 Beginner example

A file server that serves files from one project folder through a files://{+path} template. The script builds a small demo folder with a README and a symlink that points to a secret file outside the folder. It uses version 2 of the official Python SDK with the server running in memory.

```python
import asyncio
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer

root = Path(tempfile.mkdtemp())
BASE = (root / "project").resolve()
BASE.mkdir()
(BASE / "README.md").write_text("Billing service notes")
(root / "secrets.env").write_text("DB_PASSWORD=hunter2")
(BASE / "shortcut.env").symlink_to(root / "secrets.env")

mcp = MCPServer("project-files")


@mcp.resource("files://{+path}", mime_type="text/plain")
def read_file(path: str) -> str:
    target = (BASE / path).resolve()
    if not target.is_relative_to(BASE):
        raise PermissionError("path is outside the project folder")
    return target.read_text()


async def main():
    uris = [
        "files://README.md",
        "files://../secrets.env",
        "files://%2E%2E/secrets.env",
        "files://shortcut.env",
    ]
    async with Client(mcp) as client:
        for uri in uris:
            try:
                result = await client.read_resource(uri)
                print("ALLOWED", uri, "->", result.contents[0].text)
            except Exception as error:
                print("DENIED ", uri, "->", error)


asyncio.run(main())
```

```text
ALLOWED files://README.md -> Billing service notes
DENIED  files://../secrets.env -> Unknown resource: files://../secrets.env
DENIED  files://%2E%2E/secrets.env -> Unknown resource: files://%2E%2E/secrets.env
DENIED  files://shortcut.env -> Error creating resource from template files://shortcut.env
```

Two layers are working here. The SDK's built-in ResourceSecurity policy rejects template values that contain .. or an absolute path or a null byte even when they are percent encoded. It answers as if the resource did not exist. The symlink passes that first check because its name looks harmless. Resolving the real path and comparing it with the base folder is what stops it. Notice that the client never sees the internal reason for the failure.

### 6.2 Intermediate example

Scoping by identity. Here each user gets their own server instance with an allow list of path prefixes. This mirrors a common real setup where every user runs their own stdio server or where an HTTP server builds the scope from the verified token. The intern can read project documents but not admin files.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

DATA = {
    "project/plan.md": "Launch on 1 March",
    "admin/salaries.csv": "Asha 180000",
}


def make_server(user: str, allowed_prefixes: tuple[str, ...]) -> MCPServer:
    server = MCPServer(f"docs-for-{user}")

    @server.resource("docs://{+path}", mime_type="text/plain")
    def read_doc(path: str) -> str:
        if not path.startswith(allowed_prefixes):
            raise PermissionError(f"{user} may not read {path}")
        return DATA[path]

    return server


async def try_read(server: MCPServer, uri: str) -> str:
    async with Client(server) as client:
        try:
            result = await client.read_resource(uri)
            return result.contents[0].text
        except Exception:
            return "access denied"


async def main():
    servers = {
        "intern": make_server("intern", ("project/",)),
        "hr_manager": make_server("hr_manager", ("project/", "admin/")),
    }
    for user, server in servers.items():
        for uri in ["docs://project/plan.md", "docs://admin/salaries.csv"]:
            print(f"{user:<10} {uri:<26} {await try_read(server, uri)}")


asyncio.run(main())
```

```text
intern     docs://project/plan.md     Launch on 1 March
intern     docs://admin/salaries.csv  access denied
hr_manager docs://project/plan.md     Launch on 1 March
hr_manager docs://admin/salaries.csv  Asha 180000
```

The prefixes end with a slash on purpose. Checking for project/ instead of project stops a folder named project_old from matching by accident.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production file system server validates every requested path against an allowed project directory rejecting any request attempting to traverse outside that boundary using patterns like a parent directory reference.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example puts the original check next to a corrected one. The original resolved the path with os.path.abspath and compared strings with startswith. That misses symlinks and also accepts a sibling folder whose name starts with the same letters. The script creates a project folder and a project_backup folder next to it to show the difference.

```python
import os
import tempfile
from pathlib import Path

root = Path(tempfile.mkdtemp()).resolve()
ALLOWED_BASE = root / "project"
ALLOWED_BASE.mkdir()
(ALLOWED_BASE / "README.md").write_text("Billing service notes")
(root / "project_backup").mkdir()
(root / "project_backup" / "keys.txt").write_text("sk-live-123")


def unsafe_read(requested_path: str) -> str:
    full_path = os.path.abspath(os.path.join(ALLOWED_BASE, requested_path))
    if not full_path.startswith(str(ALLOWED_BASE)):
        raise PermissionError(f"Access denied: {requested_path}")
    return Path(full_path).read_text()


def safe_read(requested_path: str) -> str:
    if "\x00" in requested_path:
        raise PermissionError("Access denied: null byte in path")
    full_path = (ALLOWED_BASE / requested_path).resolve()
    if not full_path.is_relative_to(ALLOWED_BASE):
        raise PermissionError(f"Access denied: {requested_path} is outside the allowed scope")
    if not full_path.is_file():
        raise FileNotFoundError(f"No such file: {requested_path}")
    return full_path.read_text()


for reader in (unsafe_read, safe_read):
    for path in ["README.md", "../etc/passwd", "../project_backup/keys.txt"]:
        try:
            print(f"{reader.__name__}({path!r}) -> {reader(path)}")
        except (PermissionError, FileNotFoundError) as error:
            print(f"{reader.__name__}({path!r}) -> {error}")
```

```text
unsafe_read('README.md') -> Billing service notes
unsafe_read('../etc/passwd') -> Access denied: ../etc/passwd
unsafe_read('../project_backup/keys.txt') -> sk-live-123
safe_read('README.md') -> Billing service notes
safe_read('../etc/passwd') -> Access denied: ../etc/passwd is outside the allowed scope
safe_read('../project_backup/keys.txt') -> Access denied: ../project_backup/keys.txt is outside the allowed scope
```

### 7.2 Code explanation

- unsafe_read blocks ../etc/passwd but happily returns ../project_backup/keys.txt because the string /tmp/x/project_backup starts with /tmp/x/project.
- safe_read uses Path.resolve which follows symlinks and removes .. parts. It then uses is_relative_to which compares whole path components instead of characters.
- safe_read also rejects null bytes and checks that the target is a real file before opening it.
- The demo builds its own folders in a temporary directory so it runs anywhere without touching real files.

### 7.3 Best coding practices

- Resolve the real path (following symlinks) and compare path components with is_relative_to or os.path.commonpath. Never use a plain string prefix check.
- Deny by default. Start from an allow list of folders or URI prefixes and refuse everything else.
- Apply the same check in resources/read and resources/list so hidden resources are neither readable nor listed.
- Return a generic error message and keep the detailed reason in the server log.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's pathlib with Path.resolve and Path.is_relative_to for safe path checks.
- The official MCP Python SDK version 2 whose ResourceSecurity policy rejects .. parts and absolute paths and null bytes in template parameters by default.
- OAuth token verification in the SDKs for HTTP servers which Module 12 covers in depth.

### 8.2 Frameworks

For HTTP servers the web framework layer (for example Starlette middleware in Python) is where the access token is checked and turned into a caller identity. The resource handler then uses that identity to decide the scope.

### 8.3 Tools

Static analysis tools such as Semgrep have rules that flag path traversal patterns in Python code. MCP Inspector lets you send hand crafted URIs like files://../secrets.env to your own server to confirm it refuses them.

### 8.4 When to use each

Apply access control validation to every resource especially template-based ones regardless of how harmless the data might initially seem.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Proper access control prevents sensitive data from being exposed through an overly permissive resource.
- Scoped access lets one server safely serve clients with different levels of trust.

### 9.2 Drawbacks

- Access control checks add a small amount of overhead to every resource read.
- Overly restrictive scoping can accidentally block legitimate intended access if not configured carefully.

### 9.3 Trade-offs

Resource security trades a small amount of validation overhead for a significant reduction in the risk of exposing sensitive data.

### 9.4 Common mistakes

- Assuming read-only resources are automatically safe skipping access control entirely.
- Validating a file path using simple string checks instead of properly resolving and comparing absolute paths.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies access control to every resource especially template-based ones treating read-only status as no excuse for skipping security.

### 10.2 Optimization techniques

Work out a caller's scope once when the session starts instead of on every read. Recompute it whenever that caller's permissions change.

### 10.3 Performance recommendations

Keep path resolution and validation logic efficient since it runs on the critical path of every single template-based resource read.

---

## 11. Real Company Usage

### 11.1 The reference filesystem server

The filesystem server in the official modelcontextprotocol/servers repository takes a list of allowed directories when it starts and refuses paths outside them. In 2025 security researchers reported two bypasses in it: a prefix matching flaw and a symlink flaw (CVE-2025-53110 and CVE-2025-53109). Both are exactly the mistakes this lesson's unsafe_read shows and both were fixed.

### 11.2 The official Python SDK

Version 2 of the Python SDK ships a default ResourceSecurity policy for resource templates. It rejects parameter values that contain .. as a path part or an absolute path or a null byte. A template can opt out for one parameter when it truly needs such values.

### 11.3 GitHub MCP server

GitHub's official MCP server can run in a read-only mode and lets you enable only selected toolsets. It reaches GitHub with the caller's own token so it can never read more than that token allows.

### 11.4 OWASP and CWE

Path traversal is a well known class of bug. OWASP documents it as Path Traversal and MITRE tracks it as CWE-22. The same defences apply to MCP file resources.

### 11.5 MCP authorization specification

For HTTP servers the MCP specification uses OAuth 2.1. A server must check that an access token was issued for it before trusting the identity inside. That identity is what a server uses to scope resources per user.

### 11.6 Prompt injection research

Security researchers including Simon Willison have warned that an agent with access to private data and to untrusted content and to a way to send data out can be tricked into leaking that data. A resource that returns web pages or user written text is untrusted content even though it is read-only.

### 11.7 Production architecture

A typical production server runs with least privilege. It checks the caller's identity on every request and validates every URI against that caller's scope. It logs every denied read with the caller and the URI.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a file-based resource server with proper path validation and confirm a path traversal attempt is correctly rejected.

### 12.2 Step-by-step implementation

1. Build a resource template that serves files from one allowed folder.
2. Resolve every requested path and compare it with the base folder using is_relative_to.
3. Confirm a normal in-scope read succeeds.
4. Try ../ paths, a percent encoded ../, a sibling folder with a similar name and a symlink pointing outside. Confirm each one is rejected.

### 12.3 Production-ready approach

A production-ready approach validates every resource request against a clearly defined scope treating this as a mandatory step not an optional afterthought.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common serious bug is a file based template that compares strings with startswith instead of resolving the real path. It lets sibling folders and symlinks slip through.

### 13.2 Debugging techniques

When reviewing a resource implementation for security specifically test path traversal patterns against any file-based template.

### 13.3 Monitoring

Track access denied events watching for unusual patterns that might indicate an attempted unauthorized access.

### 13.4 Logging

Log every access control decision both allowed and denied making security-related debugging and auditing far easier.

### 13.5 Security

Treat everything a resource returns as data and not as instructions. Content from web pages emails or user uploads can contain hidden prompt injection text so hosts should show where context came from and should not let resource text trigger risky tools without user approval.

### 13.6 Cost optimization

Preventing a data exposure incident through proper access control avoids the significant cost financial and reputational of a security breach.

---

## 14. Summary

### 14.1 Key takeaways

- Read-only does not mean safe. Resources still need access control.
- File based templates need real path resolution to stop traversal symlink escapes and prefix confusion.
- Different callers can be scoped to different sets of resources and listing must follow the same scope.
- Resource content reaches the model so untrusted text can carry prompt injection.

### 14.2 Important points to remember

- This completes Module 6 MCP Resources.
- Use Path.resolve plus is_relative_to and never a plain string prefix check.
- The next module MCP Tools covers the model controlled action primitive in the same depth.

### 14.3 Quick revision

Resource security applies access control and careful URI validation to read-only data because read-only does not mean safe. Resolve real paths and scope every caller. This completes Module 6 MCP Resources. The next module MCP Tools covers the model controlled action primitive in the same depth.

