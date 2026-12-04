# Slack Server

*AI Engineer › MCP › Real-World MCP Use Cases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/slack-server

The previous lesson covered the Google Drive server which lets an agent search and read documents scoped to what a user can already see. This lesson covers the Slack server: an MCP server that wraps the Slack API so an agent can read channels search conversation history and send messages.

![An AI agent calling a Slack MCP server that lists channels reads messages and sends messages into a Slack workspace](../images/slack-server/1785840242221-706873756.png)

*A Slack MCP server sits between the agent and the Slack workspace exposing channel listing message reading and message sending as tools scoped to specific channels.*

---

## 1. Introduction

### 1.1 What is it?

A Slack MCP server is an MCP server that exposes Slack operations as tools an AI agent can call: listing channels reading recent messages searching conversation history and sending a message. The server authenticates with a Slack bot token and typically limits itself to a specific set of channels rather than the entire workspace.

### 1.2 Why does it exist?

Teams communicate and coordinate through Slack and a lot of useful context such as decisions incidents and questions lives only in that conversation history. An agent that can read and post into Slack can summarise discussions answer questions using past conversations and notify people directly where they already work. The Slack server exists to give an agent that access without handing it a token that can read or post anywhere in the workspace.

### 1.3 Why should you learn it?

The Slack server is one of the most common ways an agent reaches people directly whether posting an alert answering a question in a channel or summarizing a thread. Learning how it scopes access to specific channels similar to the repository scoping seen in the GitHub server is essential for building any agent that needs to communicate with a team safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An on call engineer wants an assistant that watches an incidents channel and when asked summarizes what has happened so far in the current incident thread. Without a Slack server someone has to scroll back and read every message manually. With a Slack server the assistant calls read_messages on that one channel summarizes the thread and can post the summary back if asked.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Companies want agents that can participate in team communication answering questions and sending updates without a bot that can read or message every private channel in the workspace. A Slack server solves this by scoping the bot token and its allowed channels explicitly so an agent only sees and posts into conversations it has been given access to.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a structured Slack server teams either avoid connecting agents to Slack at all fearing an overly broad bot or install one with default access to everything. A standard MCP Slack server means channel access and message sending permissions are explicit and reviewable consistent across every agent that connects to the workspace.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| list_channels | Tool that returns the channels the bot has been added to |
| read_messages | Tool that returns recent messages from a channel or thread |
| send_message | Tool that posts a new message into a channel or thread |
| search_messages | Tool that searches message history for matching text. Slack’s search.messages method only works with a user token (xoxp) that has the search:read scope not with a bot token |
| Bot token | A Slack credential starting with xoxb that represents the app. It can read only channels the bot has been invited to and only with the scopes the app was granted such as channels:history and chat:write |
| Channel scope | The explicit list of channels the server is configured to read from or post into |

### 3.2 Fundamental principles

The core principle is scoping by channel mirroring the repository scoping seen in the GitHub server earlier in this module. A Slack bot only ever sees channels it has been explicitly invited into and a well designed server further limits which of those channels it will read from or post into on the agent’s behalf rather than treating every joined channel as fair game for every action.

![A server with a bot token active in every channel risking unwanted messages or data exposure compared with a server scoped to named channels and actions](../images/slack-server/1785840245943-283254903.png)

*Scoping the bot to specific channels and specific actions is what keeps a Slack server safe to expose to an agent.*

### 3.3 Important components

- Tool registry typically list_channels read_messages send_message and search_messages.
- Bot token and channel scope guard checking the requested channel and action against what is allowed.
- Rate limit tracker respecting Slack’s per method rate limits.
- Message formatter converting Slack rich message structures into plain text for the agent and back again when sending.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent calls a tool for example send_message with a channel name and message text.
> - The server checks the channel is within its configured scope and that sending is an allowed action.
> - The server calls the Slack Web API using its bot token.
> - The server checks Slack rate limits and handles any API error such as the bot not being in that channel.
> - The server returns confirmation or an error back to the agent.

### 4.2 Internal processing

Internally the server translates each tool call into a specific Slack Web API method such as conversations.history for reading a channel conversations.replies for reading a thread and chat.postMessage for sending. Slack groups methods into rate limit tiers and returns HTTP 429 with a Retry-After header when a limit is hit so the server tracks limits per method. Since 2025 Slack has applied much tighter limits on conversations.history and conversations.replies for commercially distributed apps that are not listed in the Slack Marketplace while internal apps a company builds for its own workspace keep the standard limits. Check the current limits for your app type before designing a server that reads a lot of history.

### 4.3 Data flow

A request flows from the agent through the channel and action scope check to the Slack API and back as messages or a send confirmation. If the scope check fails the flow stops before any Slack API call is made so an out of scope channel request never reaches Slack at all.

![A tool call flowing through a channel and action scope check before reaching the Slack API with rejected requests returning an error immediately](../images/slack-server/1785840248301-242844553.png)

*The scope guard sits directly in the request path so an out of scope channel or action never reaches the Slack API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Slack server typically has a tool registry a bot token and channel scope guard a rate limit tracker and the underlying Slack Web API it calls on the agent’s behalf.

![A Slack MCP server built from a bot token and channel scope guard a tool registry and a rate limit tracker calling the Slack Web API](../images/slack-server/1785840251607-823181586.png)

*Every tool call passes through the bot token and channel scope guard before reaching the Slack Web API.*

### 5.2 Component interaction

- The MCP host sends a tool call for example read_messages with a channel name to the server.
- The scope guard checks the channel and action are allowed for this deployment.
- The rate limit tracker confirms there is quota remaining for that Slack API method.
- The tool registry formats the Slack API response into the MCP tool result.

### 5.3 Scalability considerations

Slack rate limits apply per method and per workspace so a server handling many agent requests should batch reads where possible and cache channel metadata like channel names and ids rather than looking them up on every call. For very active channels read_messages should paginate rather than trying to fetch entire history at once.

### 5.4 Where it fits in production

In production a Slack server usually runs as a dedicated Slack app with a bot token invited only into the specific channels it needs such as an incidents channel or a support channel. It commonly sits alongside the human in the loop workflows covered in the Advanced MCP Concepts module where an agent drafts a message but a human approves it before it is sent to a wider audience.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a read only server scoped to one channel exposing read_messages and list_channels. An agent can read recent messages and summarize them but cannot post anything.

### 6.2 Intermediate example

An intermediate example adds send_message and search_messages still scoped to one or two named channels. An agent can search past discussions for context then post a reply summarizing what it found.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An on call assistant is connected to a Slack server scoped to the incidents channel. When a new incident is reported the assistant calls search_messages to find similar past incidents read_messages to gather the current thread context and send_message to post a summary and suggested next steps all within that one scoped channel.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below implements a small Slack MCP server in Python on the MCP Python SDK version 2 (MCPServer). It is scoped to a fixed allow list of channel ids reads the bot token from the SLACK_BOT_TOKEN environment variable and exposes read_messages and send_message. The bot needs the channels:history and chat:write scopes and must be invited into each allowed channel.

```python
import os

import requests
from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

# Only these channel ids are allowed, everything else is rejected.
ALLOWED_CHANNELS = {"C012INCIDENT", "C034SUPPORT"}
# Bot token (xoxb-...) read from the environment, never hard coded.
BOT_TOKEN = os.environ.get("SLACK_BOT_TOKEN", "")
API_BASE = "https://slack.com/api"

mcp = MCPServer("slack-scoped")


def _call(method: str, payload: dict) -> dict:
    if payload.get("channel") not in ALLOWED_CHANNELS:
        raise ToolError(f"Channel not in allowed scope: {payload.get('channel')}")
    response = requests.post(
        f"{API_BASE}/{method}",
        headers={"Authorization": f"Bearer {BOT_TOKEN}"},
        data=payload,  # form encoded works for every Web API method
        timeout=10,
    )
    if response.status_code == 429:
        wait = response.headers.get("Retry-After", "a few")
        raise ToolError(f"Slack rate limit hit, retry after {wait} seconds")
    data = response.json()
    # Slack reports most errors with HTTP 200 and ok: false.
    if not data.get("ok"):
        raise ToolError(f"Slack API error: {data.get('error')}")
    return data


@mcp.tool()
def read_messages(channel_id: str, limit: int = 20) -> list[dict]:
    """Return recent messages from an allowed channel, newest first."""
    data = _call("conversations.history", {"channel": channel_id, "limit": min(limit, 100)})
    return [
        {"user": m.get("user", m.get("bot_id", "")), "ts": m["ts"], "text": m.get("text", "")}
        for m in data["messages"]
    ]


@mcp.tool()
def send_message(channel_id: str, text: str, thread_ts: str | None = None) -> dict:
    """Post a message to an allowed channel, optionally as a thread reply."""
    payload = {"channel": channel_id, "text": text}
    if thread_ts:
        payload["thread_ts"] = thread_ts
    data = _call("chat.postMessage", payload)
    return {"channel": channel_id, "ts": data["ts"]}


if __name__ == "__main__":
    mcp.run()

```

The server needs a real Slack workspace so it is not run against Slack here. With the Slack API mocked read_messages on C012INCIDENT returns [{'user': 'U1', 'ts': '1.0', 'text': 'db down'}] and a send that Slack rejects returns the tool error Slack API error: not_in_channel. A call to C999UNKNOWN is refused with Channel not in allowed scope: C999UNKNOWN before any request leaves the server.

### 7.2 Code explanation

- ALLOWED_CHANNELS defines exactly which channel ids the server is permitted to touch and _call checks it before every Slack request.
- _call checks the ok field because Slack returns most errors with HTTP 200 and ok false. It also turns a 429 response into a clear message using the Retry-After header.
- read_messages returns the user ts and text of each message. The ts value is the message id and is what send_message needs as thread_ts to reply inside a thread.
- The token comes from an environment variable and every error is raised as ToolError so the agent sees a readable reason.

### 7.3 Best coding practices

- Keep an explicit allow list of channel ids rather than trusting whatever channels the bot happens to be in.
- Always check the ok field in Slack API responses a non 200 error is not the only failure mode.
- Separate read actions from send actions so a read only deployment cannot post messages.
- Log every sent message with its channel and the calling agent identity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP project’s original Slack reference server is now in the archived servers repository. Slack has since announced its own MCP server for AI apps and community servers also exist so check which one is maintained before adopting it.
- slack_sdk in Python and the Slack Bolt framework are common wrappers for building Slack apps and bots.
- @slack/web-api in Node is the equivalent official client for JavaScript and TypeScript.

### 8.2 Frameworks

The MCP Python SDK and MCP TypeScript SDK covered in the previous module handle the protocol layer while Slack Bolt or slack_sdk typically handle authentication retries and the underlying API calls.

### 8.3 Tools

The app settings page at api.slack.com controls which OAuth scopes a bot token gets and workspace admins decide which apps can be installed. Channel access is then controlled by inviting the bot only into the channels it needs.

### 8.4 When to use each

Use read only scopes for assistants that only summarize or search conversation history. Add message sending scope only for channels where an agent posting directly such as an incidents channel has been explicitly approved.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets an agent read and participate in team communication where it already happens.
- Channel scoping keeps agent activity contained to approved conversations.
- Sent messages are visible in Slack’s normal history making agent activity easy to review.

### 9.2 Drawbacks

- Slack rate limits can constrain how much reading or posting an agent can do in a short period.
- An overly broad channel scope can still let an agent post into conversations it should not.
- Rich Slack message formatting threads reactions attachments needs careful handling to convert cleanly.

### 9.3 Trade-offs

Read only access is safe but limits the agent to summarizing and answering questions. Send access is more useful letting an agent notify people directly but requires careful scoping and often a human review step for anything posted into a wide audience channel. Most teams start read only and add send access to narrow well understood channels.

### 9.4 Common mistakes

- Giving the bot a token with access to every channel it could be invited into rather than an explicit allow list.
- Not checking the ok field in Slack API responses and treating a failed call as successful.
- Letting an agent post into a general wide audience channel without any human review step.
- Planning search_messages around a bot token. search.messages needs a user token with search:read so search runs with that user’s visibility.

---

## 10. Best Practices

### 10.1 Industry standards

The common standard is an explicit channel allow list separate read and send permissions and a human review step for any message posted into a broadly visible channel.

### 10.2 Optimization techniques

Cache channel metadata like names and ids to avoid repeated lookups and paginate read_messages instead of fetching an entire channel history in one call.

### 10.3 Performance recommendations

Respect Slack rate limits per method with backoff and retry logic and batch related reads such as fetching a full thread in as few calls as the API allows.

---

## 11. Real Company Usage

### 11.1 Slack AI

Slack’s own AI features summarise channels and threads and answer questions from conversation history. They only use messages the requesting user already has access to.

### 11.2 Anthropic Claude in Slack

Anthropic offers a Claude app for Slack that teams install into their workspace. It can be mentioned in channels or used in direct messages and it only sees conversations it has been given access to.

### 11.3 incident.io

incident.io runs incident response inside Slack by creating a dedicated channel for each incident and posting updates there. This is the narrow channel scope pattern from this lesson used for a real on call workflow.

### 11.4 MCP reference servers

The MCP project’s early Slack reference server offered tools such as list channels get channel history reply to thread and post message using a bot token and an optional channel id list. It is archived now but it shows the same allow list idea as section 7.

### 11.5 Microsoft Teams Copilot

Microsoft 365 Copilot in Teams summarises chats and channel conversations for the signed in user. Access follows that user’s Teams membership just as a Slack bot is limited to channels it has joined.

### 11.6 Google Chat with Gemini

Gemini in Google Chat can summarise conversations in spaces the user belongs to. It is Google’s equivalent of the same scoped messaging pattern.

### 11.7 Production architecture

Across these products the shared pattern is scoped channel access: an agent can read and in approved channels post but broad workspace wide access and unreviewed messages into wide audience channels are avoided.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small Slack MCP server scoped to one test channel exposing read_messages search_messages and send_message then connect it to an agent and ask it to summarize recent messages and post the summary back.

### 12.2 Step-by-step implementation

1. Create a Slack app give its bot the channels:history and chat:write scopes install it and invite the bot into one test channel only.
2. Implement read_messages and send_message following the code implementation section above scoped to that channel id.
3. Add search_messages using the search.messages method. It needs a user token with search:read so filter the results to the allowed channel before returning them.
4. Register the tools on an MCPServer from the MCP Python SDK covered in the previous module and start the server.
5. Connect an agent host to the server and ask it to summarise recent messages and post the summary back into the channel.

### 12.3 Production-ready approach

For production keep an explicit reviewed channel allow list separate read and send permissions clearly add a human approval step for messages posted into any wide audience channel and log every sent message with its channel and calling agent identity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is not checking the ok field in a Slack API response and assuming a 200 status means success when Slack returns most errors with a 200 status and ok false. Another is forgetting that conversations.history needs cursor pagination for channels with long histories. A third is passing a channel name like #incidents where the API expects a channel id like C012INCIDENT.

### 13.2 Debugging techniques

Log the full Slack API response not just the status code for every call during development since the error field carries the actual failure reason.

### 13.3 Monitoring

Monitor Slack API rate limit responses and message send failures a rising failure rate can mean the bot was removed from a channel or a scope was misconfigured.

### 13.4 Logging

Log every message sent with its channel timestamp and the calling agent identity so any unexpected post can be traced back to its source.

### 13.5 Security

Keep the bot token scoped to only the channels it needs store it securely rotate it periodically and require human review before an agent can post into any channel with a wide audience.

### 13.6 Cost optimization

Cache channel metadata and avoid re-fetching long message histories repeatedly since Slack rate limits not compute cost are usually the binding constraint for a busy Slack server.

---

## 14. Summary

### 14.1 Key takeaways

- A Slack server exposes reading channels searching history and sending messages as MCP tools scoped to specific channels.
- An explicit channel allow list and separated read versus send permissions keep it safe for an agent to use.
- The next lesson covers the Gmail server reading and sending email as MCP tools.

### 14.2 Important points to remember

- Always scope a Slack bot to an explicit list of channels never assume every joined channel is fair game.
- Keep sending messages into wide audience channels behind human review even when an agent can post directly.
- The next lesson covers the Gmail server applying the same scoped reviewed messaging pattern to email.

### 14.3 Quick revision

The Slack server gives an agent scoped access to read channels search conversation history and send messages backed by a channel scoped bot token. The next lesson covers the Gmail server exposing reading and sending email as MCP tools.

![A stadium shape for this lesson on the Slack server pointing to a circle for the next lesson on the Gmail server](../images/slack-server/1785840257439-257479775.png)

*This lesson covered the Slack server. The next lesson moves to the Gmail server covering reading and sending email.*

