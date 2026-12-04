# Session Management

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-session-management

A chat with an agent spans many requests. The buyer says ten tonnes of Alphonso for Dubai and later says add two tonnes of Totapuri. The second message only makes sense with the first. That shared context is the session. Keeping it in the memory of one server works on a laptop and fails in production. A load balancer sends the next message to another server. A deploy restarts every server and the chat is gone. Old sessions pile up and long chats send ever more tokens to the model. **Session management** keeps each session in a shared store under a random id. It ties the session to one user and expires it after idle time and after a maximum age. It keeps only recent turns in full and a summary of older ones.

![A user message arrives with a session id. Any server loads the session. It checks the owner and expiry. The agent replies using recent turns. The session is saved back to the store](../images/aad-session-management/overview.png)

*Any server can carry on any chat.*

This lesson covers what a session holds and where to keep it. It also covers expiry and keeping sessions small. A Python example then runs a mango export chat across two servers and a deploy with and without a shared store.

---

## 1. Understanding Sessions

These words describe how a backend remembers a conversation.

- **Session:** The saved state of one user's ongoing conversation.
- **Session id:** A long random string that names a session and travels with each request.
- **Session store:** A shared database or cache that holds sessions for all servers.
- **Idle timeout:** Ending a session after a gap with no messages.
- **Absolute timeout:** Ending a session after a fixed time no matter how active it is.
- **Sticky sessions:** Sending a user to the same server every time which hides the problem until that server restarts.

> 💡 **Think of It Like This**
> 
> Think of the order desk of a mango exporter in Valsad with three clerks. If each clerk keeps his own notes a buyer must repeat everything when another clerk picks up the phone.
> 
> Instead the desk keeps one order book that any clerk opens by the buyer's order number. Pages untouched for a season are cleared out.
> 
> **The order book is the session store. The order number is the session id. Clearing old pages is expiry.**

---

## 2. A Real Story: Say It Again

Valsad is a district town in south Gujarat. Its orchards grow the Valsad Alphonso and Kesar mangoes that are shipped abroad in summer.

### 2.1 The Setup

A mango exporter in Valsad ran a chat agent for foreign buyers to place and change orders. Director Harshad Desai wanted buyers in Dubai and London served at any hour. Developer Foram Naik kept each chat in a dictionary in the server's memory.

### 2.2 What Went Wrong

Traffic grew so a second server was added behind a load balancer. Messages from one buyer landed on both servers in turn and each saw only half the chat. A deploy in the middle of the season wiped every chat. Buyers were asked to repeat quantities and ports and one order shipped with the wrong mango variety.

Memory also kept growing because chats were never cleared.

![The chat was kept in server memory. The next message hit another server. A deploy restarted every server. Buyers had to repeat their orders](../images/aad-session-management/forgot.png)

*Memory on one server is not a session store.*

### 2.3 A Shared Session Store

Foram moved sessions out of the servers.

> 💡 **Step by Step**
> 
> - Sessions moved to a shared database table.
> - Each session got a long random id from a secure generator.
> - Every session stored its owner and other users were refused.
> - Sessions ended after 30 idle minutes or 8 hours in total.
> - Only the last few turns were kept in full with a summary of older ones.
> - A sweep job deleted expired sessions every hour.

---

## 3. What a Session Holds

Keep the session small and useful. Everything in it is loaded on every message so a bloated session slows each reply and raises the token bill.

![A session record holds a random id and owner and created and last seen times and recent turns and a summary of older turns](../images/aad-session-management/parts.png)

*Enough to carry on and no more.*

| Field | Purpose |
|---|---|
| id | Long random name sent with each request |
| user | Owner so others cannot use it |
| created and seen | Times for absolute and idle expiry |
| turns | Last few messages in full |
| summary | Short notes from older messages |
| state | Facts like cart items or current order |

> **Golden Rule**
> 
> Store sessions where every server can read them. Then any server can answer any message and deploys lose nothing.

---

## 4. Where to Keep Sessions

The right store depends on how long sessions must last.

| Store | Good For | Watch Out |
|---|---|---|
| Server memory | Local tests only | Lost on restart and not shared |
| Redis or another cache | Fast reads with built in expiry | Set persistence if loss hurts |
| Database table | Durable sessions and audit | Index by id and clean up |
| Signed cookie | Tiny state with no server store | Size limits and no secrets |

Agent frameworks use the same idea under another name. In LangGraph you pass a `thread_id` in the config of each call and a checkpointer saves the graph state for that thread. The in memory saver is for tests. For production you pick a Postgres or Redis checkpointer so every server sees the same thread. The thread id is your session id and the owner and expiry checks are still your job.

---

## 5. Keeping Sessions Safe and Small

Sessions carry private data and grow with every turn.

- **Random ids:** Use a secure generator and never counters.
- **Protect the cookie:** When the id travels in a browser cookie mark it HttpOnly and Secure and SameSite so page scripts cannot read it and other sites cannot send it.
- **Bind to the user:** Refuse a session id sent by anyone other than its owner.
- **Rotate on login:** Issue a new id when a guest signs in. Otherwise an attacker who planted a known id before login shares the logged in session.
- **Expire twice:** Idle limit and absolute limit.
- **Trim history:** Keep the latest turns word for word and fold older ones into a summary to limit tokens.
- **Keep firm facts in state:** Quantities and varieties and ports belong in the structured state field and not only in the summary. A summary can drop a detail and that is how a wrong variety gets shipped.

---

## 6. Sessions in Python

This example sends a mango order chat to two servers in turn. In the first part each server keeps chats in its own memory and a deploy restarts both. In the second part both servers share a sqlite session store. It checks the owner and idle time and total age. It keeps four recent turns and folds older ones into a short summary. A sweep then removes expired sessions.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fake clock moves time forward so expiry can be shown at once. The summary is a simple stand in for a model written one.

```python
import json
import secrets
import sqlite3

IDLE_LIMIT = 30 * 60
MAX_AGE = 8 * 3600
KEEP_TURNS = 4
CLOCK = {"t": 0}


class MemoryServer:
    def __init__(self, name):
        self.name = name
        self.sessions = {}

    def handle(self, sid, user, text):
        history = self.sessions.setdefault(sid, [])
        history.append(text)
        return len(history)


class SessionStore:
    def __init__(self):
        self.db = sqlite3.connect(":memory:", check_same_thread=False)
        self.db.execute(
            "CREATE TABLE sessions (id TEXT PRIMARY KEY, user TEXT, created INTEGER, seen INTEGER, summary TEXT, turns TEXT)"
        )

    def create(self, user):
        sid = secrets.token_urlsafe(24)
        self.db.execute("INSERT INTO sessions VALUES (?, ?, ?, ?, '', '[]')", (sid, user, CLOCK["t"], CLOCK["t"]))
        return sid

    def load(self, sid, user):
        row = self.db.execute("SELECT user, created, seen, summary, turns FROM sessions WHERE id = ?", (sid,)).fetchone()
        if not row:
            return None, "no such session"
        owner, created, seen, summary, turns = row
        if owner != user:
            return None, "session belongs to another user"
        if CLOCK["t"] - seen > IDLE_LIMIT:
            return None, "idle too long"
        if CLOCK["t"] - created > MAX_AGE:
            return None, "session too old"
        return {"summary": summary, "turns": json.loads(turns)}, None

    def save(self, sid, data):
        self.db.execute(
            "UPDATE sessions SET seen = ?, summary = ?, turns = ? WHERE id = ?",
            (CLOCK["t"], data["summary"], json.dumps(data["turns"]), sid),
        )

    def sweep(self):
        cur = self.db.execute(
            "DELETE FROM sessions WHERE ? - seen > ? OR ? - created > ?", (CLOCK["t"], IDLE_LIMIT, CLOCK["t"], MAX_AGE)
        )
        return cur.rowcount


class StoreServer:
    def __init__(self, name, store):
        self.name = name
        self.store = store

    def handle(self, sid, user, text):
        data, err = self.store.load(sid, user)
        if err:
            return f"rejected ({err})"
        data["turns"].append(text)
        if len(data["turns"]) > KEEP_TURNS:
            old = data["turns"][:-KEEP_TURNS]
            data["summary"] = (data["summary"] + " " + " ".join(w.split()[0] for w in old)).strip()
            data["turns"] = data["turns"][-KEEP_TURNS:]
        self.store.save(sid, data)
        return f"{len(data['turns'])} recent turns + summary '{data['summary']}'"


MESSAGES = [
    "Alphonso 10 tonnes for Dubai",
    "Kesar 4 tonnes for London",
    "packing in 3 dozen boxes",
    "ship from Nhava Sheva",
    "ready by 15 May",
    "add Totapuri 2 tonnes",
]


def main():
    print("Sessions kept in each server's memory behind a load balancer")
    servers = [MemoryServer("A"), MemoryServer("B")]
    for i, msg in enumerate(MESSAGES[:4]):
        server = servers[i % 2]
        count = server.handle("buyer-1", "buyer-1", msg)
        print(f"  msg {i + 1} -> server {server.name} sees {count} message(s) of the chat")
    servers = [MemoryServer("A"), MemoryServer("B")]
    print("  deploy restarts both servers")
    print(f"  msg 5 -> server A sees {servers[0].handle('buyer-1', 'buyer-1', MESSAGES[4])} message(s) of the chat")
    print()

    print("Sessions in a shared store")
    store = SessionStore()
    servers = [StoreServer("A", store), StoreServer("B", store)]
    sid = store.create("buyer-1")
    print(f"  new session id with {len(sid)} random characters from secrets")
    for i, msg in enumerate(MESSAGES):
        CLOCK["t"] += 120
        if i == 3:
            servers = [StoreServer("A", store), StoreServer("B", store)]
            print("  deploy restarts both servers")
        server = servers[i % 2]
        print(f"  msg {i + 1} -> server {server.name}: {server.handle(sid, 'buyer-1', msg)}")
    print(f"  another user with the same id -> {servers[0].handle(sid, 'buyer-2', 'show me')}")
    CLOCK["t"] += 31 * 60
    print(f"  31 minutes later -> {servers[1].handle(sid, 'buyer-1', 'still there?')}")
    for n in range(3):
        store.create(f"guest-{n}")
    CLOCK["t"] += 40 * 60
    print(f"  sweep removed {store.sweep()} expired session(s)")
    print(f"  sessions left in the store: {store.db.execute('SELECT COUNT(*) FROM sessions').fetchone()[0]}")


main()
```

### 6.2 What You Will See

Save the file as sessions.py and run `python sessions.py`.

```text
Sessions kept in each server's memory behind a load balancer
  msg 1 -> server A sees 1 message(s) of the chat
  msg 2 -> server B sees 1 message(s) of the chat
  msg 3 -> server A sees 2 message(s) of the chat
  msg 4 -> server B sees 2 message(s) of the chat
  deploy restarts both servers
  msg 5 -> server A sees 1 message(s) of the chat

Sessions in a shared store
  new session id with 32 random characters from secrets
  msg 1 -> server A: 1 recent turns + summary ''
  msg 2 -> server B: 2 recent turns + summary ''
  msg 3 -> server A: 3 recent turns + summary ''
  deploy restarts both servers
  msg 4 -> server B: 4 recent turns + summary ''
  msg 5 -> server A: 4 recent turns + summary 'Alphonso'
  msg 6 -> server B: 4 recent turns + summary 'Alphonso Kesar'
  another user with the same id -> rejected (session belongs to another user)
  31 minutes later -> rejected (idle too long)
  sweep removed 4 expired session(s)
  sessions left in the store: 0
```

### 6.3 How the Code Works

1. **MemoryServer.** Keeps chats in a dictionary that belongs to one server.
2. **SessionStore.create** makes a random id and saves the owner and times.
3. **SessionStore.load.** Refuses wrong owners and idle or old sessions.
4. **StoreServer.handle.** Adds the message and folds old turns into the summary.
5. **SessionStore.sweep.** Deletes every expired session in one query.

Look at the first part. Each server saw only half the chat and after the deploy server A saw one message. In the second part every message saw the whole chat even across the deploy. Once a fifth turn arrived the oldest message moved into the summary and the sixth turn pushed one more. Another user with the same id was refused. After 31 idle minutes the session ended and the sweep cleared all four expired sessions.

### 6.4 Try These Changes Yourself

1. Set KEEP_TURNS to 2 and watch the summary grow faster.
2. Add a rotate function that gives a session a new id.
3. Store a cart dictionary in the session.

---

## 7. Common Mistakes

These mistakes lose chats or leak them.

### 7.1 Mistakes Teams Make

- Sessions in one server's memory.
- Relying on sticky routing instead of a shared store.
- Counters or short strings as session ids.
- No owner check on session ids.
- Sessions that never expire.
- Sending the whole chat history to the model every turn.

> **Golden Rule**
> 
> Expire sessions on idle time and on total age. Old sessions waste storage and give stolen ids a longer life.

---

## 8. Interview Questions

These questions check whether you understand session management.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not keep sessions in server memory? | Other servers cannot see them and restarts lose them. |
| What makes a good session id? | A long value from a secure random generator. |
| What are the two timeouts? | Idle timeout and absolute timeout. |
| Why bind a session to a user? | So a stolen or guessed id is refused. |
| How do you keep sessions small? | Recent turns in full and older ones as a summary. |
| What is wrong with sticky sessions alone? | A restart still loses the chat. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep sessions in a shared store.
- Use long random ids.
- Bind sessions to their owner.
- Expire on idle time and total age.
- Trim history with a summary.

### 9.2 What Comes Next

Many users chat at the same moment. The next lesson **Concurrent Agent Sessions** covers running many sessions at once without them clashing.

