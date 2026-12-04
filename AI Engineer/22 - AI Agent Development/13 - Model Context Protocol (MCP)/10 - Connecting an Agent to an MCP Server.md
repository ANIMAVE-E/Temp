# Connecting an Agent to an MCP Server

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-connecting-an-agent-to-an-mcp-server

An MCP server on its own does nothing. It waits for calls. An agent gives it purpose. **Connecting an agent to an MCP server** means joining the agent loop you built earlier to a client. The agent lists tools when it starts instead of keeping a copy in its code. It shows them to the model and runs each tool the model picks. Every result goes back to the model including failures. That last part matters most. An agent that hides errors will happily report work it never did.

![List tools from the server. The model picks a tool and the client calls the server. The result goes to the model which can pick again or give the final reply](../images/aad-connecting-an-agent-to-an-mcp-server/overview.png)

*The loop from earlier in this course with MCP in the tool slot.*

This lesson walks through the loop with MCP in it and how to pass results back. It also covers using frameworks. A Python example then runs an agent against a real server and recovers from a bad tool call.

---

## 1. Understanding the Connection

These words describe how an agent uses a server.

- **Agent loop:** The cycle of model decision and tool call and result.
- **Tool list:** The tools fetched from the server at run time.
- **Tool format:** The shape your model provider wants tools in.
- **Tool result:** What the server returned including any error flag.
- **Connection lifetime:** How long the client stays connected.
- **Adapter:** Framework code that turns MCP tools into its own tool objects.

> 💡 **Think of It Like This**
> 
> Think of a new shift manager at a cold store near Balasore. Each morning he reads the board that lists which rooms are open. He does not rely on last month's list.
> 
> When a worker says a door is jammed he changes his plan. He does not tell the owner that all went well.
> 
> **Reading the board each morning is listing tools at the start. Last month's list is a copy kept in code. The jammed door is an error result and changing the plan is the model trying again.**

---

## 2. A Real Story: The Error Nobody Read

Balasore on the Odisha coast sends frozen prawns to buyers abroad. Cold stores there must keep each batch at the right temperature.

### 2.1 The Setup

A cold store in Balasore had an MCP server for room temperatures and bookings. Owner Sudhir Mohapatra wanted exporters to book space through an agent. Developer Itishree Behera copied the tool list into the agent's code and ignored the error flag on results to keep the loop short.

### 2.2 What Went Wrong

The server team renamed a tool. Every call to the old name now came back as an error. The agent treated those as normal text and told an exporter that a 5 tonne batch was booked in the coldest room.

No booking existed. The batch went into a warmer room and lost its export grade. The claim came to about Rs 3 lakh.

![A tool list is copied into the agent. The server renames a tool. An error result is ignored and the agent reports a false success](../images/aad-connecting-an-agent-to-an-mcp-server/ignored-error.png)

*Two shortcuts combined into one false report.*

### 2.3 Rebuilding the Loop

Itishree changed five things in the agent.

> 💡 **Step by Step**
> 
> - The agent listed tools from the server each time it started.
> - Every result went back to the model with its error flag.
> - A clear message told the model which room names were valid so it could try again.
> - A limit of eight steps stopped runaway loops.
> - Bookings above 10 tonnes needed a person's approval.

---

## 3. The Loop With MCP

The steps match the agent loop from **Building AI Agents from Scratch**. Only the source of the tools changes.

- **Connect:** Open a client and keep it for the whole run.
- **List:** Fetch the tools and turn them into your provider's format.
- **Ask:** Send the conversation and tools to the model.
- **Call:** Run the tool the model picked through the client.
- **Return:** Add the result to the conversation.
- **Repeat or stop:** Continue until the model gives a reply or the step limit is hit.

### 3.1 Turning MCP Tools Into Model Tools

An MCP tool arrives with a name and a description and an input schema in JSON Schema. Model APIs want almost the same three things with different key names. The conversion is a few lines.

| MCP Tool Field | OpenAI Responses Function Tool | Anthropic Messages Tool |
|---|---|---|
| name | name | name |
| description | description | description |
| input_schema | parameters | input_schema |

Keep the original MCP name. When the model picks a tool you pass that exact name to `call_tool`. If you rename tools for the model keep a map back to the server name or the call will fail.

### 3.2 How Long to Stay Connected

Open the client once at the start of a run and close it at the end. Each new connection repeats the start up handshake and for a stdio server it starts a whole new process. A long running agent service can keep one client per server and list tools again when the server says its list has changed.

---

## 4. Passing Results Back

How you handle results decides whether the agent can be trusted.

![Every tool result has text for the model and the is_error flag and structured data for code](../images/aad-connecting-an-agent-to-an-mcp-server/result.png)

*Pass all of it on. Do not drop the flag.*

- **Keep the error flag:** Mark failed results so the model knows they failed.
- **Let the model retry:** A clear message often leads to a correct second call.
- **Trim huge results:** A very long result can crowd out the rest of the prompt.
- **Check before changing things:** The host can ask a person before a tool runs.
- **Verify claims of success:** For bookings read the record back before telling the user.

### 4.1 What an Error Result Looks Like

A tool that fails in an expected way does not raise an exception in your agent. `call_tool` returns a normal result with `is_error` set to true and the reason in its text. This is easy to miss because the code path looks the same as success. In the story the agent read only the text and never looked at the flag.

A failure in the connection itself is different. A server that has crashed or a request that times out raises an exception in the client. Catch it around the call. Add a short note such as "the cold store server is not responding" to the history and let the model decide whether to stop. Never turn either kind of failure into a success message.

### 4.2 Asking a Person Before Risky Calls

The agent loop is the right place for an approval gate because every call passes through it. Before calling a tool the loop checks a rule. In the cold store the rule was simple. Any booking above 10 tonnes waited for a person to say yes.

MCP tools can carry annotations such as `read_only_hint` and `destructive_hint`. A host can use them to decide which calls need a prompt. Treat them as hints only. A server you do not control can label a dangerous tool as read only so your own rules must decide in the end.

### 4.3 Keeping Results a Sensible Size

Some tools return pages of text. Put a limit on what goes into the history such as the first few thousand characters. Add a line saying the result was cut so the model knows more exists. When a tool returns structured content you can pass only the fields the model needs.

> **Golden Rule**
> 
> Give every tool result to the model including errors. An agent that hides errors reports success it did not earn.

---

## 5. Using Frameworks

You rarely need to write this loop by hand in production.

| Option | What It Gives You |
|---|---|
| Your own loop | Full control and the clearest view while learning |
| Agent frameworks | Adapters that load MCP tools as normal tools such as the langchain-mcp-adapters package for LangChain and LangGraph or the MCP server classes in the OpenAI Agents SDK |
| Model provider connectors | Some model APIs such as the OpenAI Responses API and the Anthropic Messages API can call a remote MCP server for you |

The frameworks in **Agent Frameworks** offer MCP support through adapters or built in server classes. Check the version you use because these APIs change quickly. The rules in this lesson apply to all of them.

A framework saves you the conversion code and the loop. It does not choose your step limit or your approval rules or what counts as success. Read how your framework reports a tool error to the model and test it with a broken call before you trust it.

---

## 6. Run an Agent Against a Server in Python

This example runs a small agent loop against a real MCP server built with the official SDK. It converts the listed tools to a model format. A scripted stand in model then uses a wrong room name first. It reads the error and recovers. It books space and reads the room back to confirm the booking.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

logging.disable(logging.CRITICAL)
MAX_STEPS = 8
ROOMS = {"R1": {"temp": -8, "free": 10}, "R2": {"temp": -15, "free": 6}, "R3": {"temp": -20, "free": 5}}

server = MCPServer("cold-store", version="1.0")


def check_room(room):
    if room not in ROOMS:
        raise ToolError(f"unknown room {room}. Rooms are R1 and R2 and R3")
    return ROOMS[room]


@server.tool()
def room_temperature(room: str) -> str:
    """Current temperature and free tonnes of a cold room. Rooms are named R1 and R2 and R3."""
    r = check_room(room)
    return f"{room} is at {r['temp']} C with {r['free']} tonnes free"


@server.tool()
def book_space(room: str, tonnes: int) -> str:
    """Book cold room space for a batch of frozen prawns."""
    r = check_room(room)
    if tonnes <= 0 or tonnes > r["free"]:
        raise ToolError(f"{room} has {r['free']} tonnes free so {tonnes} tonnes cannot be booked")
    r["free"] -= tonnes
    return f"Booked {tonnes} tonnes in {room}"


def to_provider_format(tool):
    return {"type": "function", "name": tool.name, "description": tool.description, "parameters": tool.input_schema}


def llm(tools, history):
    names = [t["name"] for t in tools]
    results = [h["text"] for h in history if h["role"] == "tool"]
    if "room_temperature" not in names:
        return {"say": "I cannot check rooms with the tools I have."}
    if not results:
        return {"call": "room_temperature", "args": {"room": "Room 2"}}
    last = results[-1]
    if "unknown room" in last:
        return {"call": "room_temperature", "args": {"room": "R2"}}
    if last.startswith("R2 is at -15"):
        return {"call": "room_temperature", "args": {"room": "R3"}}
    if last.startswith("R3 is at -20 C with 5"):
        return {"call": "book_space", "args": {"room": "R3", "tonnes": 3}}
    if last.startswith("Booked"):
        return {"call": "room_temperature", "args": {"room": "R3"}}
    return {"say": f"Booked 3 tonnes in R3 at -20 C which keeps the prawns at -18 C or colder. Read back shows {last}."}


async def run_agent(question):
    async with Client(server) as client:
        tools = [to_provider_format(t) for t in (await client.list_tools()).tools]
        print(f"tools found at start: {[t['name'] for t in tools]}")
        print(f"book_space needs: {tools[1]['parameters']['required']}")
        history = [{"role": "user", "text": question}]
        for step in range(1, MAX_STEPS + 1):
            action = llm(tools, history)
            if "say" in action:
                print(f"step {step}  reply  {action['say']}")
                return
            result = await client.call_tool(action["call"], action["args"])
            text = result.content[0].text
            tag = "ERROR " if result.is_error else "      "
            print(f"step {step}  {action['call']}({action['args']})")
            print(f"        {tag}{text}")
            history.append({"role": "tool", "text": text, "is_error": result.is_error})
        print("step limit reached so a person takes over")


asyncio.run(run_agent("Book 3 tonnes of prawns in a room at -18 C or colder."))

```

### 6.2 What You Will See

Save the file as prawn_agent.py and run `python prawn_agent.py`.

```text
tools found at start: ['room_temperature', 'book_space']
book_space needs: ['room', 'tonnes']
step 1  room_temperature({'room': 'Room 2'})
        ERROR Error executing tool room_temperature: unknown room Room 2. Rooms are R1 and R2 and R3
step 2  room_temperature({'room': 'R2'})
              R2 is at -15 C with 6 tonnes free
step 3  room_temperature({'room': 'R3'})
              R3 is at -20 C with 5 tonnes free
step 4  book_space({'room': 'R3', 'tonnes': 3})
              Booked 3 tonnes in R3
step 5  room_temperature({'room': 'R3'})
              R3 is at -20 C with 2 tonnes free
step 6  reply  Booked 3 tonnes in R3 at -20 C which keeps the prawns at -18 C or colder. Read back shows R3 is at -20 C with 2 tonnes free.
```

### 6.3 How the Code Works

1. **list_tools at the start.** The agent learns its tools from the server.
2. **to_provider_format.** Turns each MCP tool into the flat function format a model API expects. The required inputs come straight from the server schema.
3. **llm.** The stand in model. It reads the tool list and past results and picks the next step.
4. **call_tool.** Runs the chosen tool through the client.
5. **history.** Every result goes back in with its error flag and no filtering.
6. **book_space checks.** The server refuses unknown rooms and bookings bigger than the free space with a clear ToolError.
7. **MAX_STEPS.** Stops the loop if the model never finishes.

Look at step 1. The wrong name came back as an error with the valid names in it. At step 2 the stand in model used R2. It checked R3 next because R2 was not cold enough and only then booked. At step 5 it read R3 again and saw the free space drop from 5 to 2 tonnes before it told the user.

### 6.4 Try These Changes Yourself

1. Rename room_temperature on the server and see the agent report it cannot check rooms.
2. Remove the step limit and make llm never finish to see why it matters.
3. Ask the stand in model to book 9 tonnes in R3 and watch the server refuse it.
4. Change to_provider_format to the Anthropic shape with input_schema.

---

## 7. Common Mistakes

These shortcuts make agents look fine in demos and fail later. Each one played a part in stories like the cold store booking.

### 7.1 Mistakes Teams Make

- **Copying the tool list into agent code.** It goes stale the day the server renames a tool.
- **Dropping the error flag from results.** The model reads an error as normal text and reports success.
- **Opening a new connection for every call.** Every call pays for a handshake and stdio servers restart each time.
- **Passing huge results straight into the prompt.** They push out the instructions and the question. Trim or summarise them.
- **Having no step limit.** A confused model keeps calling tools and spends money.
- **Trusting a claim of success without reading the record.** Important actions need a read back before you tell the user.

> **Golden Rule**
> 
> List tools from the server when the agent starts. A copied list goes stale the day someone renames a tool.

---

## 8. Interview Questions

These questions check whether you can join an agent to a server.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When should an agent list tools? | When it starts and not from a copy in code. |
| What should happen to an error result? | It goes back to the model with its flag. |
| Why keep the client open? | So the whole run shares one connection. |
| What does an adapter do? | Turns MCP tools into a framework's tool objects. |
| How can you verify a booking? | Read the record back before telling the user. |
| Why add a step limit? | So a confused model cannot loop forever. |
| How do you turn an MCP tool into a model tool? | Copy its name and description and use its input schema as the parameters. |
| How is a failed tool different from a failed connection? | A failed tool returns a result with is_error set. A failed connection raises an exception. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Fetch tools from the server at the start.
- Convert them to your provider's format.
- Pass every result back with its error flag.
- Limit steps and approve risky calls.
- Verify important actions by reading them back.

### 9.2 What Comes Next

Listing tools sounds simple until a server has hundreds or the list changes while the agent runs. The next lesson **Tool Discovery** covers both.

