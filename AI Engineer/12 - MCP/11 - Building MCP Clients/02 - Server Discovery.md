# Server Discovery

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/server-discovery

The previous lesson covered client initialization. This lesson covers server discovery examining how a developer or host actually finds which servers exist and decides which ones to configure a client to connect to.

![A developer finding a server to connect to and configuring a client with its details](../images/server-discovery/1785829562967-311510719.png)

*This is exactly what server discovery is about: identifying which servers exist and gathering what a client needs to actually connect to them.*

---

## 1. Introduction

### 1.1 What is it?

Server discovery at the client-building level is how a developer or host finds which servers exist and gathers the details needed to configure a client to connect to them.

### 1.2 Why does it exist?

This kind of discovery exists because a client needs to know where a server actually is and how to connect to it before initialization covered in the previous lesson can even begin.

### 1.3 Why should you learn it?

This is distinct from the protocol-level resource tool and prompt discovery covered in earlier modules this lesson covers the practical upfront question of finding a server at all.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before calling a business you first need to find its phone number whether from a directory a website or a business card someone gave you. Server discovery is this same first step finding how to actually reach a server before ever connecting.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer wanting to add file system access to their AI application first needs to find or build an appropriate server and know exactly how to configure a client to reach it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a way to discover existing servers covered back in the mcp ecosystem lesson in Module 1 developers would need to build every integration from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Source | How It Helps |
|---|---|
| Host configuration file | Lists the servers a host should start or connect to with their command or URL and credentials |
| Official MCP Registry | An open catalogue run by the MCP project at registry.modelcontextprotocol.io where publishers describe their servers in a server.json file |
| Other directories | Catalogues such as GitHub's MCP Registry and the Docker MCP Catalog that list ready to use servers |
| Known URL | The address of a remote server your own team or a vendor gave you directly |

### 3.2 Fundamental principles

A client can be configured to connect to a server discovered from a configuration file a registry or directory or a directly known hardcoded URL.

![Config file registry or directory and hardcoded URL as server discovery sources](../images/server-discovery/1785829566292-465278568.png)

*These are exactly the practical sources a developer relies on to find and configure connections to the servers their application actually needs.*

### 3.3 Important components

- Configuration files covered in this lesson as the most common way hosts list their servers.
- Registries covered here as building on the mcp ecosystem concept from Module 1.
- Connection details covered here as what a client actually needs once a server is identified.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer identifies a need for a specific capability like file access or database queries.
> - They check an existing server registry covered in Module 1 for a pre-built option.
> - If found they add its connection details to their host's configuration file.
> - The host reads this configuration and creates a client for each configured server at startup.

### 4.2 Internal processing

A host configuration file lists each server under a name. A local server entry has a command and its args plus optional env values. A remote server entry has a URL and optional headers. Hosts read this file at startup and create one client per entry. The exact key names differ by host. Claude Desktop and Cursor use an mcpServers object while VS Code uses a servers object with an explicit type field.

![A host config file listing server name command or URL and credentials if needed](../images/server-discovery/1785829568267-367186832.png)

*This is exactly the practical shape of most real host configuration files giving the client everything it needs before initialization can begin.*

### 4.3 Data flow

A developer who needs a new capability first searches a registry. The official MCP Registry stores metadata only. It records the server name and description and where to get it such as an npm or PyPI package or a Docker image or a remote URL. The developer copies those details into the host configuration. No code is downloaded until the host actually starts the server.

![A developer browsing a server registry and finding an existing server to reuse](../images/server-discovery/1785829570172-123871232.png)

*This registry-based discovery first introduced in Module 1 is exactly the practical first step before ever writing client configuration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host reads its server configuration and creates a separate client for each discovered server matching the multi-server architecture covered back in Module 3.

![A host reading server configuration and creating a client for server A and a client for server B](../images/server-discovery/1785829571906-411595722.png)

*This end-to-end view is exactly how server discovery feeds directly into the multi-server host architecture covered in Module 3.*

### 5.2 Component interaction

- The next lesson covers session creation examining how a client establishes a working connection once a server is identified.
- This connects directly to the mcp ecosystem covered in Module 1 that is exactly what a registry-based discovery process relies on.
- It also connects to multi-server architecture covered in Module 3 that server discovery directly feeds into.

### 5.3 Scalability considerations

A well-organized configuration approach scales better as a host connects to a growing number of discovered servers.

### 5.4 Where it fits in production

Every production host relies on some form of server discovery whether through configuration files a registry or direct knowledge of a server's address.

---

## 6. Examples

### 6.1 Beginner example

The simplest form of discovery is one entry in a host configuration file. This is Claude Desktop's claude_desktop_config.json with the official filesystem server. On macOS the file lives in ~/Library/Application Support/Claude and on Windows in %APPDATA%\Claude.

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/Users/asha/projects"]
    }
  }
}
```

When Claude Desktop restarts it runs the npx command and launches the server as a child process. The last argument is the only folder the server is allowed to read and write.

### 6.2 Intermediate example

A VS Code workspace file .vscode/mcp.json that mixes a local stdio server and a remote HTTP server. The token for the remote server is not written in the file. VS Code asks for it once through an input variable and stores it securely.

```json
{
  "inputs": [
    {
      "type": "promptString",
      "id": "tools-token",
      "description": "Token for the internal tools MCP server",
      "password": true
    }
  ],
  "servers": {
    "filesystem": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "${workspaceFolder}"]
    },
    "internal-tools": {
      "type": "http",
      "url": "https://internal-tools.example.com/mcp",
      "headers": {"Authorization": "Bearer ${input:tools-token}"}
    }
  }
}
```

Notice the different shape from the Claude Desktop file. The top level key is servers and every entry declares its type. Always check the configuration format of the host you are targeting.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A development team discovers an existing pre-built database server through a public registry adding its connection details directly to their host's configuration file rather than building a custom integration from scratch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small host side loader in Python. It reads a configuration file in the common mcpServers format and fills credentials from environment variables. It then tries every entry and reports which servers are reachable and what tools they offer. Save the server.py file from the client initialization lesson next to it.

```json
{
  "mcpServers": {
    "weather": {
      "command": "python",
      "args": ["server.py"],
      "env": {"WEATHER_API_KEY": "${WEATHER_API_KEY}"}
    },
    "internal-tools": {
      "url": "http://127.0.0.1:9/mcp",
      "headers": {"Authorization": "Bearer ${INTERNAL_TOOLS_TOKEN}"}
    }
  }
}
```

```python
import asyncio
import json
import os
import sys
from string import Template

import httpx2
from mcp import Client, ClientSession, StdioServerParameters
from mcp.client.streamable_http import streamable_http_client


def expand(value: str) -> str:
    return Template(value).safe_substitute(os.environ)


def load_config(path: str) -> dict:
    with open(path) as f:
        return json.load(f)["mcpServers"]


async def probe_stdio(entry: dict) -> list[str]:
    command = sys.executable if entry["command"] == "python" else entry["command"]
    env = {k: expand(v) for k, v in entry.get("env", {}).items()}
    params = StdioServerParameters(command=command, args=entry.get("args", []), env=env or None)
    async with Client(params) as client:
        tools = await client.list_tools()
        return [t.name for t in tools.tools]


async def probe_http(entry: dict) -> list[str]:
    headers = {k: expand(v) for k, v in entry.get("headers", {}).items()}
    async with httpx2.AsyncClient(headers=headers, timeout=5) as http:
        async with streamable_http_client(entry["url"], http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                tools = await session.list_tools()
                return [t.name for t in tools.tools]


async def main():
    servers = load_config("mcp_servers.json")
    print("configured:", list(servers))
    for name, entry in servers.items():
        kind = "http" if "url" in entry else "stdio"
        try:
            async with asyncio.timeout(10):
                if kind == "http":
                    tools = await probe_http(entry)
                else:
                    tools = await probe_stdio(entry)
            print(f"{name} ({kind}): ok, tools {tools}")
        except Exception:
            print(f"{name} ({kind}): unreachable, check the command or URL")


asyncio.run(main())
```

Running WEATHER_API_KEY=demo INTERNAL_TOOLS_TOKEN=demo python load_servers.py prints the lines below. Nothing listens on port 9 so the HTTP entry fails on purpose and the loader keeps going.

```text
configured: ['weather', 'internal-tools']
weather (stdio): ok, tools ['get_temperature']
internal-tools (http): unreachable, check the command or URL
```

### 7.2 Code explanation

- mcp_servers.json is the discovery record. weather is a local server started with a command and internal-tools is a remote server known by its URL.
- Secrets appear as ${NAME} placeholders. expand fills them from the environment at runtime so the file can be committed without real keys.
- The loader maps the word python to sys.executable so the server runs with the same interpreter and packages as the host.
- probe_stdio uses the high level Client class. probe_http passes the Authorization header through an httpx2 client because streamable_http_client takes headers through the HTTP client it is given.
- Each entry gets a 10 second limit and its own try block so one dead server does not stop the rest.

### 7.3 Best coding practices

- Search the official MCP Registry or a trusted directory before building a custom server for a common need.
- Keep credentials out of configuration files. Use environment variables or the host's secret prompts.
- Prefer servers from known publishers and pin a version such as package@1.2.3 so an update cannot change behaviour silently.
- Validate every entry at startup and report the broken ones clearly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Registry API which other directories and clients can read to list published servers.
- JSON and environment variable handling in your language for reading host configuration files.
- The MCP SDKs which turn a configuration entry into a running client through StdioServerParameters or a URL.

### 8.2 Frameworks

Host applications define their own configuration formats. Claude Desktop and Cursor use an mcpServers object. VS Code uses a servers object in mcp.json with input variables for secrets. Claude Code stores shared project servers in a .mcp.json file at the root of a repository.

### 8.3 Tools

MCP Inspector can help verify a discovered server's connection details actually work before adding it to production configuration.

### 8.4 When to use each

Check a registry first for common needs and build a custom server only when nothing suitable already exists.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Discovering existing servers avoids duplicated integration effort.
- Configuration-based discovery keeps server connection details clear and centrally managed.

### 9.2 Drawbacks

- Not every capability has an existing pre-built server available.
- Configuration files containing credentials need careful handling to avoid accidental exposure.

### 9.3 Trade-offs

Relying on discovered pre-built servers trades some customization control for significant time savings compared to building everything from scratch.

### 9.4 Common mistakes

- Building a custom server without first checking whether a suitable one already exists in a registry.
- Committing credentials directly into a configuration file checked into source control.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks existing registries first keeping configuration files organized and credentials properly secured.

### 10.2 Optimization techniques

Organize a growing server configuration clearly grouping related servers logically as the list grows.

### 10.3 Performance recommendations

Server discovery itself adds negligible runtime overhead since it happens once during host configuration rather than repeatedly.

---

## 11. Real Company Usage

### 11.1 MCP Registry

The MCP project runs an official open registry at registry.modelcontextprotocol.io which launched in preview in September 2025. Publishers describe a server in a server.json file and prove ownership of their namespace through GitHub or their own domain. Other catalogues can read from it instead of keeping separate lists.

### 11.2 Anthropic

Claude Code lets a team commit project level servers in a .mcp.json file so every developer who opens the repository discovers the same servers. Claude Desktop reads its servers from claude_desktop_config.json.

### 11.3 Microsoft

VS Code reads MCP servers from .vscode/mcp.json in a workspace or from the user profile. Input variables let it ask for tokens instead of storing them in the file.

### 11.4 Docker

The Docker MCP Catalog lists MCP servers packaged as container images. Running a server from an image gives it the isolation of a container which suits servers found in public catalogues.

### 11.5 Production architecture

A typical organisation keeps an approved list of servers in version controlled configuration or an internal registry. Secrets come from a secrets manager at runtime and a startup check reports any server that cannot be reached.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a host configuration file discovering and listing two different servers one local and one remote.

### 12.2 Step-by-step implementation

1. Identify a simple local server to configure.
2. Identify a remote server real or simulated to configure alongside it.
3. Write a configuration file listing both with their correct connection details.
4. Confirm a host reading this configuration can successfully connect to both.

### 12.3 Production-ready approach

A production-ready approach checks existing registries before building custom servers and keeps configuration files well-organized with credentials properly secured.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an incorrect command or URL in server configuration causing a client to fail to connect during initialization.

### 13.2 Debugging techniques

When a client fails to connect verify its configured connection details are actually correct before investigating further.

### 13.3 Monitoring

Track which configured servers a host actually connects to successfully useful for catching misconfiguration early.

### 13.4 Logging

Log the server configuration a host loads at startup making misconfiguration easier to spot and diagnose.

### 13.5 Security

Never commit credentials directly into configuration files checked into source control using a secrets manager or environment variables instead.

### 13.6 Cost optimization

Discovering and reusing existing servers avoids the engineering cost of building and maintaining redundant custom integrations.

---

## 14. Summary

### 14.1 Key takeaways

- Server discovery finds which servers exist and gathers what a client needs to connect to them.
- Common sources include configuration files registries and directly known server addresses.
- Checking a registry first avoids duplicated integration effort for common needs.

### 14.2 Important points to remember

- This is distinct from protocol-level resource tool and prompt discovery covered in earlier modules.
- Keep credentials out of source-controlled configuration files.
- The next lesson covers session creation establishing a working connection once a server is identified.

### 14.3 Quick revision

Server discovery finds which servers exist often through a registry or configuration file and gathers the connection details a client needs before initialization can begin. The next lesson covers session creation establishing a working connection once a server is identified.

