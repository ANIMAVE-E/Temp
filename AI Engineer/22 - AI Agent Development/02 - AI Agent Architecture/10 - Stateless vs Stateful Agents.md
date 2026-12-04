# Stateless vs Stateful Agents

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-stateless-vs-stateful-agents

Some agent requests can be answered on their own. When does the match start? Others only make sense as part of a longer conversation. Two tickets please. For which match? An agent that remembers nothing between requests is called stateless. An agent that carries information from one request to the next is called stateful. Choosing between them and choosing where the state lives decides how well the agent scales and how it behaves when things restart.

![A stateless request carries everything and any server can reply and a stateful request carries a session ID and any server reads and writes a shared state store before replying](../images/aad-stateless-vs-stateful-agents/overview.png)

*Stateless requests carry everything they need. Stateful requests carry a session ID and the state lives in a store any server can reach.*

This lesson compares the two and shows the pattern real systems usually follow to get the benefits of both.

---

## 1. Understanding Stateless and Stateful

The difference is about memory between requests. It has nothing to do with how clever the agent is.

- **What Is a Stateless Agent?** A stateless agent handles each request as if it were the first one. Everything it needs comes with the request or is fetched fresh. When the reply is sent nothing is kept. A question about match timings is a good fit for a stateless agent.
- **What Is a Stateful Agent?** A stateful agent keeps information between requests. It remembers which match the customer chose and how many tickets they want. Multi turn chats and long tasks always need some state.
- **Where State Can Live:** State can be kept inside the server's own memory or in an outside store such as a database or a fast cache like Redis. This choice matters even more than whether the agent is stateful at all.

> 💡 **Think of It Like This**
> 
> Think of a busy government office in Mumbai. In one office each clerk keeps the files of the people they served in their own desk drawer. If you come back the next day and a different clerk calls your token they have no idea who you are. If your clerk is on leave you start over from the beginning.
> 
> In a better office every file goes back to a central record room after each visit. Any clerk can call your token and fetch your file in a minute. Clerks can go on leave and new clerks can join without anyone losing progress.
> 
> **Files in a desk drawer are like state held inside one server. The central record room is a shared state store. The clerks who keep nothing in their drawers are stateless servers.**

---

## 2. A Real Story: The Ticket Chat That Forgot

Big ticket sales create huge traffic in a short time. That is exactly when state problems show up.

### 2.1 The Setup

A ticketing startup in Mumbai sells tickets for a big cricket match through a chat agent. To handle the rush it runs three servers behind a load balancer. The load balancer sends each incoming message to whichever server is free.

### 2.2 What Went Wrong

![A load balancer sends the first message to server 1 which remembers the match and the second message to server 2 which knows nothing and asks which match the customer wants](../images/aad-stateless-vs-stateful-agents/problem.png)

*The second message reached a server that had never seen the first one.*

The first version kept each chat's state in the memory of the server that handled it. A customer wrote *I want tickets for the Mumbai match*. Server 1 saved the match and asked how many tickets. The customer replied *2 tickets please*. That message went to server 2 which had no idea about the match and asked again. Then a deployment restarted all three servers and every half done booking vanished.

### 2.3 The Fix

The team moved all chat state into one shared store keyed by a session ID. The servers now keep nothing between messages.

![Comparison of state kept in each server's memory where the second message is lost and state kept in a shared store where any server can continue the booking](../images/aad-stateless-vs-stateful-agents/ticket-compare.png)

*Same chat and same three servers. Only the location of the state changed.*

> 💡 **Step by Step**
> 
> - The first message arrives with session ID S-7781 and goes to server 1.
> - Server 1 loads the empty state for S-7781 from the shared store and notes the Mumbai match.
> - It writes the updated state back to the store and asks how many tickets.
> - The second message goes to server 2. It loads the state for S-7781 and sees the match already chosen.
> - Server 2 adds two tickets and saves the state and holds the tickets.
> - If all servers restart now the booking is still safe in the store.

---

## 3. Trade Offs

Neither style is always better. Each one gives up one benefit to gain another.

### 3.1 Side by Side

| Point | Stateless | Stateful With Memory State | Stateful With a Shared Store |
|---|---|---|---|
| Multi turn chats | Only if the client resends the whole history | Supported | Supported |
| Adding more servers | Easy | Hard | Easy |
| Survives restarts | Nothing to lose | Loses state | Keeps state |
| Simplicity | Simplest | Simple at first | Needs a store |
| Speed per request | Fastest | Fast | One extra store read and write |

### 3.2 The Hidden Cost of Memory State

Keeping state in server memory feels simple in development where there is only one server. It breaks as soon as there are two servers or the first restart. Some teams patch this with sticky sessions that always send a user to the same server. That helps a little but a restart or a crash still loses everything.

---

## 4. The Best of Both

One common production pattern combines the strengths of both styles.

### 4.1 Stateless Servers With Shared State

![A load balancer spreading messages across three servers that all read and write one shared state store by session ID](../images/aad-stateless-vs-stateful-agents/fix.png)

*Every server is stateless. The shared store holds the state. Any server can handle any message.*

The servers themselves remember nothing. Every request carries a session ID. The server loads the state for that ID from a shared store and does its work and saves the updated state back. You can add servers or restart them freely because the state is never inside them.

### 4.2 Session IDs

A session ID is a unique key for one conversation or one task. The client sends it with every message. It must be long and random so nobody can guess it. The server should also check that the session belongs to the logged in user before loading it so one user can never read another user's session.

### 4.3 When You Can Skip State Entirely

Some requests need no state at all. A question about match timings or a single document check can be fully stateless. Keeping such requests stateless makes them cheaper and faster. Use state only where the task truly needs it. A stateless design can even hold a short chat if the client sends the whole conversation with every request. Most LLM chat APIs work this way because the model itself keeps nothing between calls. This gets slow and costly as the history grows and the client can lose it. Longer tasks still keep state in a server side store.

> **Golden Rule**
> 
> Never keep conversation state only in server memory. Put it in a shared store keyed by session ID so any server can continue the chat.

---

## 5. Choosing the Right Design

Ask these questions when you design a new agent.

### 5.1 Quick Checklist

- Does the request make sense on its own? Make it stateless.
- Does the task span several messages or steps? It needs state.
- Will it run on more than one server? Keep state in a shared store.
- Must it survive restarts and long waits? Save state in a durable database.
- Is the state personal data? Protect the store and expire old sessions.

---

## 6. Compare Both Designs in Python

Here is the ticket chat running on three servers with round robin routing. First each server keeps its own memory. Then the servers become stateless and share one store.

### 6.1 The Full Code

```python
import re


def process(server_name, state, message):
    low = message.lower()
    if "mumbai" in low:
        state["match"] = "Mumbai vs Chennai on 12 April"
    tickets = re.search(r"(\d+) tickets", low)
    if tickets:
        state["tickets"] = int(tickets.group(1))
    if "match" not in state:
        return f"[{server_name}] Which match would you like?"
    if "tickets" not in state:
        return f"[{server_name}] How many tickets for {state['match']}?"
    return f"[{server_name}] Holding {state['tickets']} tickets for {state['match']}."


class MemoryServer:
    def __init__(self, name):
        self.name = name
        self.sessions = {}

    def handle(self, session_id, message):
        state = self.sessions.setdefault(session_id, {})
        return process(self.name, state, message)


SHARED_STORE = {}


class StatelessServer:
    def __init__(self, name):
        self.name = name

    def handle(self, session_id, message):
        state = dict(SHARED_STORE.get(session_id, {}))
        reply = process(self.name, state, message)
        SHARED_STORE[session_id] = state
        return reply


def chat(servers, messages, session_id="S-7781"):
    for turn, message in enumerate(messages):
        server = servers[turn % len(servers)]
        print(f"  Customer: {message}")
        print(f"  Agent: {server.handle(session_id, message)}")


if __name__ == "__main__":
    messages = ["I want tickets for the Mumbai match", "2 tickets please"]
    print("State kept in each server's memory:")
    chat([MemoryServer("server-1"), MemoryServer("server-2"), MemoryServer("server-3")], messages)
    print()
    print("Stateless servers with a shared store:")
    chat([StatelessServer("server-1"), StatelessServer("server-2"), StatelessServer("server-3")], messages)
    print("  Shared store now holds:", SHARED_STORE)
```

### 6.2 What You Will See

Save the file as `ticket_chat.py` and run `python ticket_chat.py`.

```text
State kept in each server's memory:
  Customer: I want tickets for the Mumbai match
  Agent: [server-1] How many tickets for Mumbai vs Chennai on 12 April?
  Customer: 2 tickets please
  Agent: [server-2] Which match would you like?

Stateless servers with a shared store:
  Customer: I want tickets for the Mumbai match
  Agent: [server-1] How many tickets for Mumbai vs Chennai on 12 April?
  Customer: 2 tickets please
  Agent: [server-2] Holding 2 tickets for Mumbai vs Chennai on 12 April.
  Shared store now holds: {'S-7781': {'match': 'Mumbai vs Chennai on 12 April', 'tickets': 2}}
```

### 6.3 How the Code Works

1. **process.** The agent logic. It reads and updates a state dictionary and decides the reply. It is the same for both designs.
2. **MemoryServer.** Keeps sessions in its own dictionary. Other servers cannot see them.
3. **StatelessServer.** Loads the state from `SHARED_STORE` at the start and saves it back at the end. It keeps nothing itself.
4. **chat.** Sends each message to the next server in turn like a simple load balancer.

### 6.4 Try These Changes Yourself

1. Use a list with only one `MemoryServer`. The memory design now works which is why the bug hides during development.
2. Add a third message asking to change to 3 tickets and check that the stateless design still gets it right.
3. Clear `SHARED_STORE` between the two messages to see the effect of losing the store.

---

## 7. Common Mistakes

State bugs often appear only under real traffic. These are the usual causes.

### 7.1 Mistakes Teams Make

- Storing chat state inside each server because it worked on a single development machine.
- Relying on sticky sessions and losing everything on a restart.
- Making simple one shot requests stateful and paying for store reads that are not needed.
- Using guessable session IDs so users can see each other's chats.
- Never expiring old sessions so the store fills with abandoned chats.

> **Golden Rule**
> 
> Test your agent with at least two servers and a restart in the middle of a chat. If the chat survives the design is right.

---

## 8. Interview Questions

This topic often comes up in system design rounds for agent backends.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a stateless agent? | One that keeps nothing between requests. Each request carries or fetches what it needs. |
| Why is keeping state inside one server a problem? | Another server cannot see it and a restart loses it. |
| What pattern do most production agents use? | Stateless servers that load and save state in one shared store using a session ID. |
| What are sticky sessions and why are they not enough? | Routing a user to the same server every time. A restart or crash still loses the state. |
| When should a request stay stateless? | When it makes sense on its own such as a single question or lookup. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Stateless agents keep nothing between requests.
- Stateful agents carry information across messages or steps.
- State held inside a single server breaks with many servers and with restarts.
- Keep servers stateless and store state in a shared store by session ID.
- Keep one shot requests fully stateless.
- Use hard to guess session IDs and expire old sessions.

### 9.2 What Comes Next

Even with perfect state an agent can give different answers to the same question. In the next lesson **Deterministic vs Probabilistic Execution** you will learn why and how to control it.

