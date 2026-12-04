# Long-Running Sessions

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/long-running-sessions

The previous lesson covered context security. This final lesson of the module covers long-running sessions. It shows how the techniques from this module combine to keep a session coherent over hours or even days.

![A session starting running through hours or days of activity and remaining coherent and reliable](../images/long-running-sessions/1785828508724-172160568.png)

*The goal of a long-running session: stay coherent and reliable however long it runs.*

---

## 1. Introduction

### 1.1 What is it?

A long-running session is one that continues over hours or days. It has to survive things a short chat never meets: the network dropping, the server restarting, the context window filling up and the user coming back the next morning. Persistence, memory management and connection management have to work together to keep it coherent.

### 1.2 Why does it exist?

Long-running sessions exist because valuable AI work such as a coding assistant on a large refactor or a multi-day research task naturally spans far more than one short exchange.

### 1.3 Why should you learn it?

This lesson ties together the techniques from Module 9 and the connection handling from Module 5. It also covers the MCP specific pieces: Streamable HTTP session ids, resuming a dropped stream and reporting progress on slow tool calls.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A long-term medical treatment plan requires ongoing tracking adjustment and continuity across many separate visits not just one isolated appointment. A long-running AI session needs this same kind of sustained careful management across an extended period.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A multi-day research project using an AI assistant needs the session to remain coherent across connection drops context window limits and simple passage of time none of which a short conversation ever needs to worry about.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every individual technique covered in this module addresses one piece of the puzzle but a genuinely long-running session needs all of them working together consistently.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Long-running session | A session continuing over hours or days, often across several separate work periods |
| Context drift | A session slowly losing track of earlier decisions because old context was dropped or never summarized |
| Rolling summary | A short summary of older turns that replaces them in the prompt while recent turns stay word for word |
| Mcp-Session-Id | The header a Streamable HTTP server uses to tie requests to one session |
| Resumability | Replaying missed stream events after a reconnect using the Last-Event-ID header and a server side event store |
| Progress notification | A message a server sends during a slow request so the client knows work is still happening |

### 3.2 Fundamental principles

A long-running session relies on three things. Persistence saves the session so it survives restarts. Memory management keeps the context inside the model's window. Connection management reconnects and resumes when the transport drops. Each one was covered on its own earlier in this course. Here they work as one system.

![A long-running session relying on context persistence memory management and connection management](../images/long-running-sessions/1785828510803-714321754.png)

*Persistence, memory management and connection management working together.*

### 3.3 Important components

- Context persistence from earlier in this module so a session survives interruptions and restarts.
- Memory management from earlier in this module so accumulated context stays within budget.
- Connection management from Module 5 so the transport reconnects and resumes after a drop.
- Progress reporting so slow tool calls inside a long session do not look like a hang.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host saves the session state after every turn using an atomic write so a crash never leaves half a file.
> - When the transcript grows past a limit older turns are folded into a rolling summary and only recent turns stay word for word.
> - If the connection drops the client reconnects with exponential backoff and jitter.
> - On Streamable HTTP it reuses its Mcp-Session-Id and can send Last-Event-ID so a server with an event store replays missed messages.
> - If the server says the session no longer exists the client starts a fresh MCP session and reloads its own saved state.

### 4.2 Internal processing

If a connection is lost the client should reconnect with backoff instead of hammering the server. On Streamable HTTP a server can keep an event store so a client that reconnects with the Last-Event-ID header gets the messages it missed. If the server answers 404 for the old session id the session has expired and the client must run initialize again and rebuild from its saved state.

![A connection lost reconnecting with backoff and the session resuming seamlessly](../images/long-running-sessions/1785828512570-233983949.png)

*Reconnection with backoff keeps a long session alive through network drops.*

### 4.3 Data flow

Without active management a long-running session drifts. After a few days the earliest decisions fall out of the window and the model contradicts work it did on day one. A rolling summary that keeps key decisions prevents this. Server side sessions also expire. In the Python SDK 2.x a Streamable HTTP session with no activity is closed after an idle timeout of 30 minutes by default which you can change with session_idle_timeout. So durable state must live in your own store and not only in the MCP session.

![No active management leading to context drift over days and the session becoming incoherent](../images/long-running-sessions/1785828514231-257626510.png)

*Context drift is the risk every technique in this module works to prevent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host combines a persistence layer, a memory manager and a connection manager. The MCP session can come and go. The host's own saved state is what carries the work across days.

![A host with a persistence layer memory manager and connection manager together keeping a session coherent across hours or days](../images/long-running-sessions/1785828515934-921216437.png)

*How the techniques from this module and Module 5 combine for long sessions.*

This lesson also completes Module 9 Context Management. The module covered context windows, propagation and persistence, session state and shared context, synchronization, memory and security, and finally long-running sessions.

![Module 9 complete covering context windows propagation and persistence session state and shared context synchronization memory and security and long-running sessions](../images/long-running-sessions/1785828517566-10560353.png)

*The full context management foundation that the next module builds on.*

### 5.2 Component interaction

- This lesson completes Module 9 Context Management tying together everything covered throughout the module.
- The next module Building MCP Servers shifts focus to the practical implementation side of everything covered so far.
- This connects directly to connection management and reconnection strategies both covered in Module 5 essential for any long-running session.

### 5.3 Scalability considerations

Supporting many concurrent long sessions needs shared storage for session state and, on HTTP, either sticky routing so a session always reaches the same server or a stateless setup where any server can answer.

### 5.4 Where it fits in production

Production applications supporting genuinely long-running work like extended coding assistance or research tasks rely on all these techniques working together.

---

## 6. Examples

### 6.1 Beginner example

Reconnecting with exponential backoff and jitter. The connect function fails twice to simulate a dropped network and then succeeds. The random seed is fixed so the waits print the same every run.

```python
import asyncio
import random

attempts = {"count": 0}


async def connect(session_id: str) -> str:
    attempts["count"] += 1
    if attempts["count"] < 3:
        raise ConnectionError("network dropped")
    return f"reconnected and resumed {session_id}"


async def connect_with_backoff(session_id: str, max_tries: int = 5) -> str:
    delay = 0.1
    for attempt in range(1, max_tries + 1):
        try:
            return await connect(session_id)
        except ConnectionError as e:
            wait = delay + random.uniform(0, delay / 2)
            print(f"attempt {attempt} failed ({e}), retrying in {wait:.2f}s")
            await asyncio.sleep(wait)
            delay *= 2
    raise RuntimeError("could not reconnect, start a new session from the saved state")


if __name__ == "__main__":
    random.seed(7)
    print(asyncio.run(connect_with_backoff("research-upi")))
```

Output:

```text
attempt 1 failed (network dropped), retrying in 0.12s
attempt 2 failed (network dropped), retrying in 0.22s
reconnected and resumed research-upi
```

### 6.2 Intermediate example

A long tool call inside a session. The tool reports progress every four months it scans. The client passes a progress callback and a generous read timeout so the call is not cut off while the work is still moving.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("research-server")


@mcp.tool()
async def scan_reports(year: int, ctx: Context) -> str:
    """Scan every monthly report of a year and count flagged transactions."""
    flagged = 0
    for month in range(1, 13):
        await asyncio.sleep(0.01)
        flagged += month % 3
        if month % 4 == 0:
            await ctx.report_progress(month, 12, f"scanned {month} of 12 months")
    return f"{year}: {flagged} flagged transactions"


async def on_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"progress {progress:.0f}/{total:.0f} {message}")


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool(
            "scan_reports", {"year": 2025}, read_timeout_seconds=600, progress_callback=on_progress
        )
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
progress 4/12 scanned 4 of 12 months
progress 8/12 scanned 8 of 12 months
progress 12/12 scanned 12 of 12 months
2025: 12 flagged transactions
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant runs a multi-day investigation. It saves state after every turn, folds old turns into a rolling summary that lists key decisions, reports progress on slow searches and reconnects with backoff after network drops. When the MCP server restarts overnight the client simply starts a new MCP session and reloads its saved state.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete session store that combines persistence and memory management. It simulates four work days. Each day it loads the session, adds a turn, folds older turns into a summary when needed and saves the result atomically.

```python
import json
import os
from pathlib import Path

STORE = Path("sessions.json")
MAX_RECENT = 6


def load_session(session_id: str) -> dict:
    if STORE.exists():
        sessions = json.loads(STORE.read_text())
        if session_id in sessions:
            return sessions[session_id]
    return {"summary": "", "messages": [], "runs": 0}


def save_session(session_id: str, session: dict) -> None:
    sessions = json.loads(STORE.read_text()) if STORE.exists() else {}
    sessions[session_id] = session
    tmp = STORE.with_suffix(".tmp")
    tmp.write_text(json.dumps(sessions, indent=1))
    os.replace(tmp, STORE)


def compact(session: dict) -> None:
    extra = len(session["messages"]) - MAX_RECENT
    if extra <= 0:
        return
    old = session["messages"][:extra]
    notes = [m["content"] for m in old if m["role"] == "user"]
    session["summary"] = (session["summary"] + " | " if session["summary"] else "") + "; ".join(notes)
    session["messages"] = session["messages"][extra:]


def build_context(session: dict) -> list[dict]:
    context = []
    if session["summary"]:
        context.append({"role": "user", "content": f"Earlier in this project: {session['summary']}"})
    return context + session["messages"]


if __name__ == "__main__":
    STORE.unlink(missing_ok=True)
    tasks = ["Find papers on UPI fraud", "Compare three detection methods", "Draft the summary table", "Add 2025 RBI data"]
    for day, task in enumerate(tasks, start=1):
        session = load_session("research-upi")
        session["runs"] += 1
        session["messages"].append({"role": "user", "content": task})
        session["messages"].append({"role": "assistant", "content": f"Done: {task.lower()}"})
        compact(session)
        save_session("research-upi", session)
        context = build_context(session)
        print(f"day {day}: {len(session['messages'])} recent messages, context size {len(context)}")
    print("summary:", load_session("research-upi")["summary"])
```

Output:

```text
day 1: 2 recent messages, context size 2
day 2: 4 recent messages, context size 4
day 3: 6 recent messages, context size 6
day 4: 6 recent messages, context size 7
summary: Find papers on UPI fraud
```

### 7.2 Code explanation

- load_session resumes a saved session or starts fresh with an empty summary.
- save_session writes to a temp file and then calls os.replace. That swap is atomic so a crash mid write never corrupts the store.
- compact moves the oldest turns out of the recent list and adds their user requests to the rolling summary instead of throwing them away.
- build_context sends the summary as a user message followed by the recent turns. That is the prompt the model would see.
- On day 4 the recent list stays at six while the context grows by one summary message. That is memory staying bounded.
- In production compact would ask a model to write the summary. Here a simple extract keeps the example runnable offline.

### 7.3 Best coding practices

- Combine persistence and memory management for any session expected to span several work periods.
- Save state atomically and after every turn, not only at the end.
- Keep durable state in your own store because MCP sessions can expire.
- Report progress on slow tools and set read timeouts to match the real work.
- Test with simulated drops and restarts rather than assuming short tests cover it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph checkpointers which save agent state after every step so long workflows can pause and resume.
- The official MCP SDKs which provide Streamable HTTP sessions, an EventStore interface for resumability and progress notifications.
- Redis or a database for shared session state when several server copies serve the same users.

### 8.2 Frameworks

LangGraph's durable execution and human in the loop interrupts are built for long interruptible agent workflows that may wait hours for a person to respond.

### 8.3 Tools

Track session length, context size, reconnect counts and summary size on a dashboard so you can see sessions that are drifting or growing without limit.

### 8.4 When to use each

Apply the full combination of persistence memory management and connection management for any session genuinely expected to run long or span multiple separate periods.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combined management lets an application support genuinely long-running valuable work.
- A well-managed long-running session stays coherent and reliable across interruptions and extended time.

### 9.2 Drawbacks

- Supporting long-running sessions well requires implementing and coordinating several distinct techniques together.
- Testing long-running behavior thoroughly takes more effort than testing short simple interactions.

### 9.3 Trade-offs

Supporting long-running sessions trades some added implementation and testing effort for the ability to handle genuinely valuable extended work.

### 9.4 Common mistakes

- Implementing only one technique like persistence while neglecting memory management or connection reliability.
- Only testing short sessions missing bugs that only surface after hours or days of accumulated state.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice combines persistence memory management and connection management deliberately for any genuinely long-running session.

### 10.2 Optimization techniques

Test long-running behavior explicitly simulating extended time interruptions and accumulated context rather than only testing short interactions.

### 10.3 Performance recommendations

Monitor long-running sessions actively in production since issues may only surface after extended real-world use.

---

## 11. Real Company Usage

### 11.1 LangGraph

LangGraph persists graph state with checkpointers keyed by a thread id. A conversation can resume days later from the last checkpoint which is the same idea as the session store in this lesson.

### 11.2 MCP Python SDK

The official Python SDK's Streamable HTTP transport assigns an Mcp-Session-Id, supports an optional event store for resumable streams and closes idle sessions after a configurable timeout.

### 11.3 Claude Code

Claude Code keeps long coding sessions going by compacting older conversation into a summary when the context fills up and lets you resume earlier sessions. It shows memory management and persistence working together in a real tool.

### 11.4 Production architecture

A typical production system combines every technique covered in this module to reliably support its most demanding long-running sessions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a session combining persistence memory management and simulated reconnection to demonstrate long-running reliability.

### 12.2 Step-by-step implementation

1. Build a session that persists its state across separate program runs.
2. Add memory management keeping accumulated context within a defined bound.
3. Simulate a connection drop and confirm reconnection restores the session correctly.
4. Run the full simulated session across several separate work periods confirming it stays coherent throughout.

### 12.3 Production-ready approach

A production-ready approach combines persistence memory management and connection management deliberately testing the full combination under realistic long-running conditions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a session that works in short tests but fails after hours because the saved transcript or summary keeps growing. Another is a client that keeps using an expired Mcp-Session-Id and treats every 404 as a network error instead of starting a new session.

### 13.2 Debugging techniques

When a long-running session misbehaves check persistence memory management and connection handling individually to isolate which piece is actually failing.

### 13.3 Monitoring

Track long-running session health continuously including context size connection stability and persistence success rates.

### 13.4 Logging

Log key events across a long-running session's full lifetime making it possible to reconstruct what happened over an extended period.

### 13.5 Security

Apply the context security practices covered in the previous lesson consistently throughout a long-running session's entire lifetime not just at the start.

### 13.6 Cost optimization

Effective memory management directly reduces the cost of a long-running session since accumulated context would otherwise grow unbounded over time.

---

## 14. Summary

### 14.1 Key takeaways

- A long-running session combines context persistence memory management and connection management to stay coherent.
- Without active management a long-running session risks context drift and eventual incoherence.
- This lesson ties together every technique covered throughout Module 9 and connection reliability from Module 5.

### 14.2 Important points to remember

- This completes Module 9 Context Management covering every aspect of managing information across a session.
- Test long-running behavior explicitly since issues may only surface after extended accumulated state.
- The next module Building MCP Servers shifts focus to the practical implementation side of everything covered so far.

### 14.3 Quick revision

A long-running session combines context persistence memory management and connection management to stay coherent and reliable across hours or days of activity. This completes Module 9 Context Management. The next module Building MCP Servers shifts focus to the practical implementation side of everything covered so far.

