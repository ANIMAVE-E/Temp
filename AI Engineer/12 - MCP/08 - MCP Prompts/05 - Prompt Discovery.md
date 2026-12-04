# Prompt Discovery

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-discovery

The previous lesson covered prompt parameters. This lesson covers prompt discovery examining exactly how a client learns what prompts a server exposes so a user can actually select one to trigger.

![A client sending a prompts list request to a server and the server responding with a prompt list](../images/prompt-discovery/1785827263836-850195016.png)

*Prompt discovery is exactly this exchange: a client asking and a server answering what prompt templates are actually available.*

---

## 1. Introduction

### 1.1 What is it?

Prompt discovery is how a client finds out which prompts a server offers. After initialisation the client checks that the server declared the prompts capability and then sends prompts/list. The reply lists each prompt with its name and optional title and description and arguments.

### 1.2 Why does it exist?

Discovery exists so a host application knows what prompts to surface to the user without needing every prompt hardcoded into its interface in advance.

### 1.3 Why should you learn it?

Understanding discovery explains exactly how a growing prompt library becomes visible and selectable within a host application's user interface.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu lists every available dish so a customer can choose rather than requiring them to already know what to ask for. Prompt discovery gives a user this same kind of visible menu of available templates.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A host application connecting to a new server has no way of knowing what prompts to offer the user in its interface without asking and discovery is exactly the mechanism that answers this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without discovery every prompt would need to be hardcoded into the host's interface in advance breaking the moment a server added removed or updated a prompt.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| prompts capability | Declared by the server during initialisation to say it offers prompts |
| prompts/list | The request method used to discover available prompts |
| Discovery response | The list of prompts each with a name and optional title and description and arguments |
| nextCursor | A token in the response that means more prompts are available on the next page |
| List changed notification | A message a server can send when its set of prompts changes so clients list again |
| UI surfacing | How a host presents discovered prompts to the user |

### 3.2 Fundamental principles

A discovery response lists each prompt's name and description and arguments. The name is what the client sends back in prompts/get. The optional title is a friendlier label for menus. The arguments tell the host which boxes to show.

![A discovery response made up of name description and arguments](../images/prompt-discovery/1785827265751-267128201.png)

*This is exactly the information a discovery response provides for every single prompt a server exposes.*

### 3.3 Important components

- The prompts capability which tells the client that discovery is worth doing.
- The prompts/list method and its cursor based pagination.
- The discovery response shape which is what each prompt entry provides.
- Change notifications which tell the client when its cached list is out of date.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - After initialisation the client checks that the server declared the prompts capability.
> - The client sends prompts/list. If the response has a nextCursor it sends prompts/list again with that cursor until there are no more pages.
> - The host presents the discovered prompts to the user often as slash commands or a menu.
> - The user selects a prompt and fills in its arguments and the client sends prompts/get.
> - If the server later reports that its prompt list changed the client lists again and updates the menu.

### 4.2 Internal processing

Discovery fits into the same connect then initialise then discover order covered in the MCP workflow lesson in Module 1. Prompts are simply one of the lists a client fetches after the handshake alongside tools and resources.

![Connect initialize discover prompts and present to the user](../images/prompt-discovery/1785827268785-972503879.png)

*This ordering is exactly the same workflow pattern first introduced back in the mcp workflow lesson in Module 1 now applied specifically to prompts.*

### 4.3 Data flow

A host surfaces discovered prompts to the user commonly as selectable slash-style commands or a menu letting them choose which one to trigger.

![A host surfacing discovered prompts to the user who selects one to trigger](../images/prompt-discovery/1785827267265-426398747.png)

*This UI surfacing is exactly what makes prompt discovery visible and useful turning a raw discovery response into something a real user can actually interact with.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The full discovery flow runs from host through client to server returning a prompt list that ultimately gets surfaced in the user interface.

![A host connecting through a client to a server receiving a prompt list surfaced in the user interface](../images/prompt-discovery/1785827270290-831319958.png)

*This end-to-end view is exactly how discovery fits within the broader host client server architecture covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers prompt composition which examines how prompts can be built from smaller reusable parts.
- This connects to resource discovery in Module 6 and tool discovery in Module 7 which follow the same list and paginate and notify pattern.
- It also connects to prompt reusability later in this module since a prompt has to be discoverable before anyone can reuse it.

### 5.3 Scalability considerations

A very large prompt library is returned page by page with nextCursor so neither side has to handle one huge message. The host still needs good grouping or search because a long menu is hard to use.

### 5.4 Where it fits in production

Hosts usually discover prompts once per session right after connecting to each configured server. They refresh the list when the server reports a change.

---

## 6. Examples

### 6.1 Beginner example

A client that discovers two prompts from a small server and prints them as slash commands. Optional arguments are marked with a question mark. Section 7 shows this in full.

### 6.2 Intermediate example

A host that keeps the discovered list in a cache keyed by server. When it receives a prompts list changed notification it drops that server's cache and lists again before the user next opens the menu.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A developer connects a documentation server to their editor. The editor discovers its summarize and translate prompts and adds them to the slash command list next to prompts from other servers. No change to the editor was needed to support the new prompts.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable discovery example with MCP Python SDK 2.x. It connects an in-process client to a small server and reads every page of prompts/list. With a real server you would pass a URL or StdioServerParameters to Client instead of the server object.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Docs Server")


@mcp.prompt(title="Summarise a document")
def summarize(text: str) -> str:
    """Summarise any text in three bullet points"""
    return f"Summarise in three bullet points:\n\n{text}"


@mcp.prompt(title="Translate to Hindi")
def translate(text: str, tone: str = "friendly") -> str:
    """Translate English text into simple Hindi"""
    return f"Translate into {tone} everyday Hindi:\n\n{text}"


async def discover_prompts(client: Client) -> list:
    prompts, cursor = [], None
    while True:
        page = await client.list_prompts(cursor=cursor)
        prompts.extend(page.prompts)
        cursor = page.next_cursor
        if cursor is None:
            return prompts


async def main() -> None:
    async with Client(mcp) as client:
        caps = client.server_capabilities.prompts
        print("prompts capability:", caps is not None)
        for prompt in await discover_prompts(client):
            args = ", ".join(
                f"{a.name}{'' if a.required else '?'}" for a in prompt.arguments or []
            )
            print(f"/{prompt.name} ({prompt.title}) [{args}] - {prompt.description}")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
prompts capability: True
/summarize (Summarise a document) [text] - Summarise any text in three bullet points
/translate (Translate to Hindi) [text, tone?] - Translate English text into simple Hindi
```

### 7.2 Code explanation

- client.server_capabilities.prompts is set only if the server declared the prompts capability. A client should skip discovery when it is missing.
- discover_prompts keeps calling list_prompts with the last next_cursor until it is None so it works for servers that paginate.
- title is the human friendly label and name is the identifier used in prompts/get.
- The question mark marks arguments whose required flag is false.

### 7.3 Best coding practices

- Cache discovery results for the session rather than listing before every prompt run.
- Always follow nextCursor. A client that reads only the first page silently misses prompts.
- Show the title when there is one and fall back to the name.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs where list_prompts is a single client method that takes an optional cursor.
- The Python SDK's Client which connects to a URL or a local command or an in-process server with the same API.

### 8.2 Frameworks

Hosts decide how to show discovered prompts. Claude Code adds them as slash commands and Visual Studio Code with GitHub Copilot lets users run them from the chat input with a slash.

### 8.3 Tools

MCP Inspector performs discovery automatically when connecting displaying every prompt a server exposes.

### 8.4 When to use each

Perform discovery once per session and cache the result. List again only when the server reports a change or when the user reconnects.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Discovery lets a host learn about available prompts dynamically without hardcoding them in advance.
- It lets a growing prompt library become visible and usable within a host's interface automatically.

### 9.2 Drawbacks

- A very large discovered prompt set can be harder for a user to navigate without good organization.
- Re-discovering unnecessarily adds avoidable overhead compared to caching a stable result.

### 9.3 Trade-offs

Discovery trades a small upfront cost for the flexibility of not needing every prompt hardcoded in the host's interface.

### 9.4 Common mistakes

- Listing prompts before every single prompt run instead of caching the result for the session.
- Reading only the first page and ignoring nextCursor.
- Sending prompts/list to a server that never declared the prompts capability.

---

## 10. Best Practices

### 10.1 Industry standards

Discover once per session and refresh only when the server reports a change. Follow every page of results.

### 10.2 Optimization techniques

Group discovered prompts by server in the interface and show titles and descriptions. Prefix or namespace names when two servers offer prompts with the same name.

### 10.3 Performance recommendations

Cache discovery results and refresh them efficiently avoiding unnecessary repeated network round trips.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code discovers prompts from each configured MCP server and lists them as slash commands that include the server name. That naming avoids clashes between servers.

### 11.2 GitHub

GitHub Copilot in Visual Studio Code discovers prompts from configured MCP servers and makes them available from the chat input.

### 11.3 MCP Inspector

The official MCP Inspector lists every prompt a server returns from prompts/list in its Prompts tab. It is the quickest way to check what a host will discover.

### 11.4 Official SDKs

The official Python and TypeScript SDKs handle the prompts capability and pagination fields for you. Server authors only register prompts and the SDK answers prompts/list.

### 11.5 Internal platforms

Companies running many internal MCP servers often put a gateway in front of them. The gateway merges discovery results and filters them by user role. This is a common architecture rather than a claim about one company.

### 11.6 Microsoft

Visual Studio Code discovers MCP servers configured in its settings or in a workspace mcp.json file and then lists their prompts along with their tools and resources.

### 11.7 Production architecture

A typical production host discovers prompts once per session and follows every page. It groups them by server and refreshes when notified of a change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a host that discovers prompts from a server and presents them as a selectable menu for the user.

### 12.2 Step-by-step implementation

1. Build a server that exposes three different prompts with titles.
2. Write a client that checks the prompts capability and then discovers all three through prompts/list following nextCursor.
3. Present the discovered prompts as a numbered menu with their titles.
4. Let a user pick one and enter its arguments and then send prompts/get and print the messages.

### 12.3 Production-ready approach

A production-ready approach caches discovery results for the session and organizes discovered prompts clearly for the user.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client using a stale cached list after the server added or removed a prompt. The fix is to listen for the list changed notification and list again.

### 13.2 Debugging techniques

When an expected prompt is missing check three things. Did the server declare the prompts capability. Did the client follow nextCursor. Is the client's cache older than the server's latest change.

### 13.3 Monitoring

Track which discovered prompts users actually select giving visibility into which templates are genuinely valuable in practice.

### 13.4 Logging

Log every discovery response making it easy to audit exactly what prompts were available at a given point in time.

### 13.5 Security

A server can return a different prompt list for different users. Filter prompts/list by the caller's permissions so a user does not even see prompts they are not allowed to run and check again on prompts/get.

### 13.6 Cost optimization

Caching discovery results avoids the redundant cost of repeatedly listing prompts that have not actually changed.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt discovery uses prompts/list after the server declares the prompts capability.
- Each entry has a name and optional title and description and arguments.
- Large lists come in pages linked by nextCursor.

### 14.2 Important points to remember

- Cache discovery results for the session and refresh when the server reports a change.
- Group discovered prompts clearly as the library grows.
- The next lesson covers prompt composition which builds prompts from smaller reusable parts.

### 14.3 Quick revision

Prompt discovery lets a client learn what prompts a server exposes through prompts/list following nextCursor across pages. The host then shows these prompts to the user. The next lesson covers prompt composition which builds prompts from smaller reusable parts.

