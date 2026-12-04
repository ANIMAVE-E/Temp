# Short-Term Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-short-term-memory

Some facts matter only for a short time. A pilgrim booking rooms needs the agent to remember the dates and the room count and the extra seats while the booking is being made. If the phone network drops for ten minutes those details should still be there when they come back. Two days later the half done booking should be gone and any rooms it was holding should be free again. Memory that lasts for one session and then cleans itself up is called short-term memory.

![A message arrives with a session ID. The agent loads the session or starts a new one if it expired. It fills or changes the slots and replies. The session is saved to the session store with a fresh 30 minute expiry and the store feeds the next load](../images/aad-short-term-memory/overview.png)

*Each message loads the session and changes its slots. Every save gives it a fresh expiry.*

This lesson explains how short-term memory differs from conversation memory and where it should live. You will learn how to choose an expiry and what must happen once a session runs out. At the end you will run two booking designs in Python through a network drop and a deploy and a session that is simply abandoned.

---

## 1. Understanding Short-Term Memory

These words describe memory that lives for one session.

- **Short-term memory:** Structured facts gathered during one session. They are kept until the task ends or the session sits idle past its limit.
- **Session:** One stretch of work with a user that can span several chats or a broken connection.
- **Slot:** One named field in the session. Dates and room count and adults are slots.
- **Session store:** A fast store that holds sessions by ID away from the servers that run the agent. Redis is a common choice.
- **Expiry:** The moment a session is deleted if nothing has touched it. Also called time to live.
- **Sliding expiry:** An expiry that moves forward every time the user sends a message.
- **Hold:** Something reserved for the session such as rooms or seats. It must be released when the session ends.

> 💡 **Think of It Like This**
> 
> Think of a saree shop in the Moti Bazaar of Haridwar. A customer picks four sarees and says she will come back after a visit to the ATM. The shopkeeper puts them aside on a shelf behind the counter with a slip that has her name and the time.
> 
> If she returns in half an hour the sarees are waiting and nothing needs to be chosen again. If she does not come back by closing time they go back on the display for other customers.
> 
> **The slip with her picks is the session. The sarees set aside are holds. Half an hour is the expiry. Putting them back on display is releasing the holds when the session expires.**

---

## 2. A Real Story: The Booking That Vanished at the Ghat

Haridwar fills up quickly during festival weeks. A small guest house can sell out in an afternoon.

### 2.1 The Setup

A guest house near Har Ki Pauri has eight rooms and takes bookings through a WhatsApp agent. Ramesh Tiwari was travelling with his family from Lucknow. At 4:02 PM he asked for three rooms from 12 to 14 March for six adults. Two minutes later he added evening aarti seats for everyone. The agent held three rooms for him while he decided.

### 2.2 What Went Wrong

The agent kept each session in a variable inside the server. Ramesh lost network near the ghat. While he was offline the team deployed a new version and the server restarted. At 4:16 PM he wrote yes confirm and the agent greeted him as a new guest. His three rooms were still marked as held in the room system. No session knew about them any more. Another family had also started a booking for two rooms and never returned. By evening the manager Neha Rawat saw the guest house shown as nearly full with five rooms sitting empty.

![A booking chat. Ramesh asks for 3 rooms for 6 adults and the agent holds them. He adds aarti seats. An alert says the network dropped near Har Ki Pauri and a new version was deployed. When he writes yes confirm the agent greets him as new and asks for the dates again](../images/aad-short-term-memory/ghat-chat.png)

*The session lived inside the server. A deploy wiped it and its rooms stayed on hold for nobody.*

### 2.3 A Session Store With Expiry

The team moved sessions into a session store outside the server and gave each one a thirty minute sliding expiry. An expired session releases its holds.

> 💡 **Step by Step**
> 
> - Each message carries the guest's phone number as the session ID.
> - The agent loads the session from the store and changes the slots the message talks about.
> - Every save sets the expiry to thirty minutes from now.
> - A deploy restarts the servers but the session store keeps every session.
> - At 4:16 PM Ramesh's session is still alive. The booking for three rooms and six aarti seats is confirmed without a single question.
> - The other family's session sits idle for thirty minutes and expires. Its two rooms go back on sale.

---

## 3. Short-Term Memory Versus Conversation Memory

Both last for a short time and both are about one user. They hold different things and are used in different ways.

| Point | Conversation Memory | Short-Term Memory |
|---|---|---|
| What it holds | The messages that were said | Named facts such as dates and room count |
| Shape | A list of messages | A small record of slots |
| Who reads it | Mostly the model | The model and your code |
| How long it lasts | One chat | One session which may span chats |
| Example | Add evening aarti seats for all of us | aarti seats equal 6 |

Slots are easier to trust than messages. Code can check that the room count is a number and the dates are valid. It can confirm a booking straight from the slots. The model never has to dig the details out of old messages.

> **A Word on Names**
> 
> Frameworks do not all use these words the same way. LangGraph calls everything saved for one thread short-term memory. That covers both the message list and any extra state fields such as slots. It is saved by a checkpointer and found again by the thread ID. Cross thread facts go into a separate store which LangGraph calls long-term memory. The idea in this lesson is the same. Only the labels differ.

> **Golden Rule**
> 
> Keep the facts a task depends on as named slots. Code should be able to act on them without reading the chat.

---

## 4. Choosing the Expiry

The expiry should match how long a real person might step away and still expect to carry on.

![A session starts and becomes active and each message resets the 30 minute timer. If no message comes for 30 minutes it expires and its holds are released and its slots dropped. If the booking is done the session ends and key facts are saved](../images/aad-short-term-memory/lifecycle.png)

*Every message keeps the session alive. Silence for thirty minutes ends it and releases what it held.*

| Kind of Session | Sensible Expiry | Why |
|---|---|---|
| Room or ticket booking with holds | 15 to 30 minutes sliding | Holds block stock that others want |
| Shopping cart with no holds | A few days | Nothing is blocked so keeping it longer is cheap |
| Form filling such as a loan application | A day or two | People leave to fetch documents |
| Payment in progress | 10 to 15 minutes fixed | Payment links should not stay open |

A sliding expiry suits most chats because each message proves the user is still there. A fixed expiry suits steps that must finish within a set time no matter how active the user is.

---

## 5. Cleaning Up When a Session Ends

Deleting the session record is only half the job. Anything the session reserved in other systems must be released too.

- **Release holds:** Rooms and seats and stock go back on sale.
- **Cancel open links:** Payment links made for the session are cancelled.
- **Drop half filled slots:** They describe a booking that never happened.
- **Promote what matters:** A finished booking or a stated preference may go to long-term memory first.
- **Tell the user next time:** If they return after expiry say the earlier booking expired and offer to check again.

In Redis a sliding expiry is simple. Every save writes the session with `SET session:<id> <json> EX 1800` so the thirty minute clock starts again. Redis can also publish an event when a key expires through keyspace notifications. Those events are fire and forget. If no listener is connected at that moment the event is lost and it can arrive a little after the expiry time. So teams also run a sweep every few minutes that releases any hold whose session is gone. The sweep catches anything the expiry event missed.

> **Golden Rule**
> 
> Every hold must belong to a session with an expiry. A hold that nothing will ever release is lost stock.

---

## 6. Build Short-Term Memory in Python

This example plays the Haridwar afternoon against two designs. One keeps sessions in server memory with no expiry. The other uses a session store with a thirty minute sliding expiry.

### 6.1 The Full Code

```python
import re

TOTAL_ROOMS = 8
TTL_MIN = 30

EVENTS = [
    (0, "S1", "3 rooms for 12 to 14 March"),
    (2, "S1", "We are 6 adults"),
    (4, "S1", "Add evening aarti seats for all of us"),
    (5, "S2", "2 rooms for 12 to 14 March"),
    (10, "DEPLOY", ""),
    (16, "S1", "Yes confirm"),
    (40, "SWEEP", ""),
    (60, "S3", "4 rooms for 12 to 14 March"),
]


class Inventory:
    def __init__(self):
        self.held = {}
        self.booked = {}

    def free(self):
        return TOTAL_ROOMS - sum(self.held.values()) - sum(self.booked.values())

    def hold(self, sid, rooms):
        if rooms > self.free():
            return False
        self.held[sid] = rooms
        return True

    def release(self, sid):
        return self.held.pop(sid, 0)

    def book(self, sid):
        self.booked[sid] = self.held.pop(sid)


class ServerDict:
    name = "Session in server memory with no expiry"

    def __init__(self):
        self.data = {}

    def load(self, sid, now, inv):
        return self.data.get(sid)

    def save(self, sid, slots, now):
        self.data[sid] = slots

    def deploy(self):
        self.data = {}

    def peek(self, sid):
        return self.data.get(sid) or {}

    def sweep(self, now, inv):
        return []


class SessionStore:
    name = f"Session store outside the server with a {TTL_MIN} minute sliding expiry"

    def __init__(self):
        self.data = {}

    def load(self, sid, now, inv):
        self.sweep(now, inv)
        rec = self.data.get(sid)
        return rec["slots"] if rec else None

    def save(self, sid, slots, now):
        self.data[sid] = {"slots": slots, "expires": now + TTL_MIN}

    def deploy(self):
        pass

    def peek(self, sid):
        return self.data.get(sid, {}).get("slots", {})

    def sweep(self, now, inv):
        gone = [sid for sid, rec in self.data.items() if rec["expires"] <= now]
        for sid in gone:
            del self.data[sid]
        return [(sid, inv.release(sid)) for sid in gone]


def handle(store, inv, sid, text, now):
    slots = store.load(sid, now, inv)
    fresh = slots is None
    slots = dict(slots or {})
    rooms = re.search(r"(\d+) rooms", text)
    adults = re.search(r"(\d+) adults", text)
    if rooms:
        slots["rooms"] = int(rooms.group(1))
        slots["dates"] = "12 to 14 March"
        if not inv.hold(sid, slots["rooms"]):
            return f"Only {inv.free()} rooms free for those dates"
    if adults:
        slots["adults"] = int(adults.group(1))
    if "aarti" in text:
        slots["aarti"] = True
    store.save(sid, slots, now)
    if "confirm" in text:
        if "rooms" not in slots:
            return "Welcome. Which dates and how many rooms do you need?" if fresh else "Which dates?"
        inv.book(sid)
        seats = f" and {slots.get('adults', 0)} aarti seats" if slots.get("aarti") else ""
        return f"Booked {slots['rooms']} rooms for {slots['dates']}{seats}"
    return f"Noted {', '.join(f'{k}={v}' for k, v in slots.items())}"


for store in (ServerDict(), SessionStore()):
    inv = Inventory()
    print(store.name)
    for now, sid, text in EVENTS:
        if sid == "DEPLOY":
            store.deploy()
            print(f"  min {now:>2}  new version deployed")
            continue
        if sid == "SWEEP":
            released = store.sweep(now, inv)
            what = ", ".join(f"{s} idle so {n} rooms released" for s, n in released) or "nothing expired"
            print(f"  min {now:>2}  sweep: {what}")
            continue
        reply = handle(store, inv, sid, text, now)
        print(f"  min {now:>2}  {sid}  {text:<38} -> {reply}")
    live = sum(n for sid, n in inv.held.items() if "rooms" in store.peek(sid))
    stuck = sum(n for sid, n in inv.held.items() if "rooms" not in store.peek(sid))
    print(f"  end: {sum(inv.booked.values())} booked  {live} held by live sessions  {stuck} stuck on holds nobody owns  {inv.free()} free")
    print()
```

### 6.2 What You Will See

Save the file as `short_term_memory.py` and run `python short_term_memory.py`.

```text
Session in server memory with no expiry
  min  0  S1  3 rooms for 12 to 14 March             -> Noted rooms=3, dates=12 to 14 March
  min  2  S1  We are 6 adults                        -> Noted rooms=3, dates=12 to 14 March, adults=6
  min  4  S1  Add evening aarti seats for all of us  -> Noted rooms=3, dates=12 to 14 March, adults=6, aarti=True
  min  5  S2  2 rooms for 12 to 14 March             -> Noted rooms=2, dates=12 to 14 March
  min 10  new version deployed
  min 16  S1  Yes confirm                            -> Welcome. Which dates and how many rooms do you need?
  min 40  sweep: nothing expired
  min 60  S3  4 rooms for 12 to 14 March             -> Only 3 rooms free for those dates
  end: 0 booked  0 held by live sessions  5 stuck on holds nobody owns  3 free

Session store outside the server with a 30 minute sliding expiry
  min  0  S1  3 rooms for 12 to 14 March             -> Noted rooms=3, dates=12 to 14 March
  min  2  S1  We are 6 adults                        -> Noted rooms=3, dates=12 to 14 March, adults=6
  min  4  S1  Add evening aarti seats for all of us  -> Noted rooms=3, dates=12 to 14 March, adults=6, aarti=True
  min  5  S2  2 rooms for 12 to 14 March             -> Noted rooms=2, dates=12 to 14 March
  min 10  new version deployed
  min 16  S1  Yes confirm                            -> Booked 3 rooms for 12 to 14 March and 6 aarti seats
  min 40  sweep: S2 idle so 2 rooms released
  min 60  S3  4 rooms for 12 to 14 March             -> Noted rooms=4, dates=12 to 14 March
  end: 3 booked  4 held by live sessions  0 stuck on holds nobody owns  1 free
```

### 6.3 How the Code Works

1. **EVENTS.** The afternoon minute by minute. Three guests and a deploy at minute 10 and a sweep at minute 40.
2. **Inventory.** The room system. It knows which rooms are held and booked but not why.
3. **ServerDict.** Keeps sessions in a dictionary inside the server. A deploy empties it and nothing ever expires.
4. **SessionStore.** Keeps sessions outside the server with an expiry time. Every save pushes the expiry forward and the sweep releases holds of expired sessions.
5. **handle.** Loads the session and fills slots from the message and holds or books rooms.
6. **peek.** Lets the final report find holds that no session knows about.

### 6.4 Try These Changes Yourself

1. Set `TTL_MIN` to 10 and see Ramesh lose his session even with the session store.
2. Move the sweep to minute 20 and check whether the second guest's rooms come back too early.
3. Add a message from the second guest at minute 30 and watch the sliding expiry keep the session alive.

---

## 7. Common Mistakes

Short-term memory problems hurt twice. The user loses progress and the business loses stock.

### 7.1 Mistakes Teams Make

- Keeping sessions in server memory so a restart or a second server loses them.
- Creating holds with no expiry so they block stock forever.
- Deleting the session record but not releasing what it held.
- Using one expiry for every kind of session.
- Greeting a returning user as new with no word about their expired booking.
- Keeping booking details only in chat messages instead of named slots.

> **Golden Rule**
> 
> Test the agent with a restart in the middle of a session. The user should not notice it happened.

---

## 8. Interview Questions

These questions check whether you can hold task state safely for a short time.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is short-term memory in an agent? | Named facts for one session that expire after the session goes idle. |
| Where should sessions live? | In a session store outside the server such as Redis. Never only in server memory. |
| What is a sliding expiry? | An expiry that moves forward each time the user sends a message. |
| What must happen at expiry? | Its holds are released and open links cancelled and its slots dropped. |
| How does it differ from conversation memory? | Conversation memory keeps messages. Short-term memory keeps named slots that code can act on. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Short-term memory keeps named slots for one session.
- Store sessions outside the server so restarts do not lose them.
- Give every session an expiry that fits its kind of task.
- Release holds and cancel links when a session expires.
- Promote anything worth keeping before the session is cleared.

### 9.2 What Comes Next

Some facts should outlive every session. The next lesson **Long-Term Memory** covers what an agent should keep about a user for months and how to keep it safe.

