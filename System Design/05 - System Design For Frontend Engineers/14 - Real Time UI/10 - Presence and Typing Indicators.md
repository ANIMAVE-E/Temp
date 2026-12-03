# Presence and Typing Indicators

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/presence-and-typing-indicators

A green dot says your friend is around and a small line says she is typing. Both feel tiny. Yet a dot that stays green on a shut laptop or a typing line that never goes away makes the whole chat feel broken.

![Client signals drive a regular presence ping and the server merges tabs with a TTL so the room shows a state](../images/presence-and-typing-indicators/overview.png)

*Presence is a guess the client keeps refreshing.*

This lesson covers presence states and heartbeat pings with a TTL. It also covers many tabs and typing indicators that expire. A Node script plays a room of three users.

---

## 1. Understanding the Terms

Learn these words first.

- **Presence:** Whether a person is online or away or offline right now.
- **Last seen:** The time a person was last known to be active.
- **Presence ping:** A small message a tab sends on a fixed interval to say it is alive.
- **TTL:** How long the server trusts a ping before it treats the user as gone.
- **Grace period:** A short wait after a socket drop before anyone is shown offline.
- **Typing indicator:** A line that says someone in the room is composing a message.

> 💡 **Think of It Like This**
> 
> Picture the paan shop at the corner of your lane. The regulars read its state without asking.
> 
> Light on and the owner at the counter means open. Light on but the owner off for tea means wait a bit. Shutter down for a while means closed. Nobody calls it closed if the shutter drops for a minute while he fetches a crate.
> 
> When he starts folding a paan your order is coming. If he stops halfway to chat you stop expecting it soon after.
> 
> **Light and counter are online and away. The shutter is offline and the short pause is the grace period. Folding a paan is the typing line and giving up on it is auto expiry.**

---

## 2. Presence States and What Drives Them

Presence is built from a few cheap browser signals.

![Two columns map client signals such as socket state and idle time to online or away or offline](../images/presence-and-typing-indicators/signals.png)

*Each state comes from a signal the client can measure.*

An open socket from **WebSocket Client, Reconnect and Heartbeat** is the base signal. The Page Visibility API tells you when the tab is hidden. Key presses and mouse moves reset an idle timer. After two minutes with no input the tab reports away.

Send a state change at once and do not wait for the next ping. Show text next to the dot such as Online or Last seen 10:42. A coloured dot alone fails for colour blind users and screen readers.

---

## 3. Heartbeat Presence With a TTL

Silence is the only signal a shut laptop can give.

![Tabs ping on an interval and the server waits a grace period on drops and marks the user offline after the TTL](../images/presence-and-typing-indicators/ttl.png)

*Offline is decided by missing pings and not by a goodbye message.*

A closed lid or a dead battery never sends a close message. So each tab sends a ping every quarter minute. The server marks the user offline when no ping arrives for 40 seconds. That TTL covers two missed pings and some network delay.

Short drops are common on trains. On a socket close the server waits 10 seconds before telling the room. A quick reconnect means no flicker.

> **Golden Rule**
> 
> Golden Rule: Treat presence as a lease that must be renewed. Never trust a single close event to decide that someone left.

---

## 4. Many Tabs, Many Devices and Scale

One person can be online from five places at once.

A user is online if any tab or device is active. Only the server sees every device so it merges them. Within one browser use **Shared Workers for One Connection Across Tabs** so five tabs open one socket. Closing one tab then keeps the user online.

Scope presence to the room on screen. A chat with 40 members needs 40 states and not the whole company list. Batch bursts of changes as **Throttling High Frequency Updates** showed.

| Situation | What the room shows |
|---|---|
| One tab closed and another active | Still online |
| All tabs idle for two minutes | Away |
| Socket drops for 5 s | No change thanks to grace |
| Laptop shut with no close | Offline after the 40 s TTL |
| User hides last seen | Online or nothing at all |

---

## 5. Typing Indicators That Never Get Stuck

Typing events are tiny and ephemeral.

![Two columns show the sender throttling typing start and sending stop while the receiver resets a 6 second expiry](../images/presence-and-typing-indicators/typing.png)

*The receiver never depends on the stop event alone.*

Send a start on the first keystroke and then no more than one per three seconds. Send a stop on submit or blur. The receiver keeps a timer per typer and clears the name after six seconds with no fresh start. A lost stop then fades on its own.

```js
const THROTTLE_MS = 3000;
const EXPIRE_MS = 6000;
let lastSent = 0;
const typers = new Map();

input.addEventListener("input", () => {
  const now = Date.now();
  if (now - lastSent < THROTTLE_MS) return;
  lastSent = now;
  socket.send({ type: "typing", state: "start", room });
});

function stopTyping() {
  if (lastSent === 0) return;
  lastSent = 0;
  socket.send({ type: "typing", state: "stop", room });
}
input.addEventListener("blur", stopTyping);
form.addEventListener("submit", stopTyping);

socket.on("typing", ({ user, state }) => {
  clearTimeout(typers.get(user));
  if (state === "stop") typers.delete(user);
  else typers.set(user, setTimeout(() => {
    typers.delete(user);
    renderTypingLine();
  }, EXPIRE_MS));
  renderTypingLine();
});
```

For several typers write Asha and Ravi are typing. From three people on use Asha and 2 others are typing. Respect settings that hide last seen. Never store typing events. **Offline Queue for Real Time Messages** already drops them. Keep the typing line out of any live region. Use **Live Regions for Dynamic Content** for real messages only.

---

## 6. A Real Story: The Doubt Chat That Showed Ghost Teachers

An online coaching startup in Dhubri in Assam runs a doubt chat where students message teachers in subject rooms.

Frontend lead Mridusmita Haloi owned the chat. Mrinal Barman ran the socket service and support head Jahnabi Pegu read student complaints.

> 💡 **Step by Step**
> 
> - Students told Jahnabi that teachers looked online at midnight and never replied.
> - Mridusmita found presence changed only on a socket close. Shut laptops never sent one.
> - Mrinal added regular pings and a 40 second TTL on the server.
> - Dots then blinked grey for students on trains. A 10 second grace period hid short drops.
> - A typing line stuck for ten minutes after a lost stop. Mridusmita added a six second expiry.

![Three bugs on the Dhubri doubt chat with the root cause and the fix for each](../images/presence-and-typing-indicators/story.png)

*Leases and timers fixed every ghost on the screen.*

---

## 7. Simulating a Room in Node

This Node.js 18 script uses no packages and a fake clock. Three users share a room and Mridusmita opens two tabs.

```js
const PING_EVERY = 15;
const TTL = 40;
const GRACE = 10;
const IDLE_AFTER = 120;
const TYPING_THROTTLE = 3;
const TYPING_EXPIRE = 6;
const END = 200;

const clock = (t) => `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
const log = (t, kind, text) => console.log(`${clock(t).padStart(5)}  ${kind.padEnd(8)}  ${text}`);

const server = { tabs: new Map(), lastSeen: new Map(), shown: new Map() };
const tabs = new Map();
const typing = { sent: 0, lastSent: new Map() };
const receiver = new Map();
let typingLine = "";

function ping(tab, now) {
  if (!tab.connected || tab.frozen) return;
  const entry = server.tabs.get(tab.id) || { user: tab.user };
  entry.lastPing = now;
  entry.state = tab.idle ? "idle" : "active";
  entry.connected = true;
  entry.droppedAt = null;
  server.tabs.set(tab.id, entry);
  server.lastSeen.set(tab.user, now);
}

function openTab(id, user, now) {
  const tab = { id, user, openedAt: now, lastInput: now, idle: false, connected: true, frozen: false };
  tabs.set(id, tab);
  ping(tab, now);
}

function input(id, now) {
  const tab = tabs.get(id);
  tab.lastInput = now;
  if (tab.idle) {
    tab.idle = false;
    ping(tab, now);
  }
}

function closeTab(id) {
  tabs.delete(id);
  server.tabs.delete(id);
}

function drop(id, now) {
  tabs.get(id).connected = false;
  server.tabs.get(id).connected = false;
  server.tabs.get(id).droppedAt = now;
}

function reconnect(id, now) {
  tabs.get(id).connected = true;
  ping(tabs.get(id), now);
}

function presenceOf(user, now) {
  const live = [...server.tabs.values()].filter(
    (e) => e.user === user && now - e.lastPing <= TTL && (e.connected || now - e.droppedAt < GRACE)
  );
  if (live.some((e) => e.state === "active")) return `online (${live.length} tab${live.length > 1 ? "s" : ""})`;
  if (live.length > 0) return "away";
  return `offline, last seen ${clock(server.lastSeen.get(user))}`;
}

function key(user, now, lost = false) {
  const last = typing.lastSent.get(user);
  if (last !== undefined && now - last < TYPING_THROTTLE) return;
  typing.lastSent.set(user, now);
  typing.sent++;
  if (!lost) receiver.set(user, now + TYPING_EXPIRE);
}

function stopTyping(user, lost) {
  typing.lastSent.delete(user);
  if (!lost) receiver.delete(user);
}

function renderTyping(names) {
  if (names.length === 0) return "(empty)";
  if (names.length === 1) return `${names[0]} is typing`;
  if (names.length === 2) return `${names[0]} and ${names[1]} are typing`;
  return `${names[0]} and ${names.length - 1} others are typing`;
}

const script = {
  0: () => {
    openTab("M1", "Mridusmita", 0);
    openTab("M2", "Mridusmita", 0);
    openTab("R1", "Mrinal", 0);
    openTab("J1", "Jahnabi", 0);
    return "three users join, Mridusmita in two tabs";
  },
  11: () => (stopTyping("Mrinal", false), "Mrinal sends, stop arrives"),
  20: () => (closeTab("M2"), "Mridusmita closes tab 2"),
  30: (t) => (drop("J1", t), "Jahnabi loses network"),
  35: (t) => (reconnect("J1", t), "Jahnabi reconnects after 5 s"),
  45: () => (stopTyping("Jahnabi", true), "Jahnabi blurs the box, stop event lost"),
  65: () => (stopTyping("Mridusmita", false), "Mridusmita sends"),
  66: () => (stopTyping("Mrinal", false), "Mrinal sends"),
  68: () => (stopTyping("Jahnabi", false), "Jahnabi sends"),
  100: () => {
    tabs.get("J1").frozen = true;
    return "Jahnabi closes her laptop, no close message";
  },
};

const keys = [
  ["Mrinal", "R1", 5, 10],
  ["Jahnabi", "J1", 40, 44],
  ["Mridusmita", "M1", 60, 64],
  ["Mrinal", "R1", 61, 65],
  ["Jahnabi", "J1", 62, 67],
];
const scrolls = { M1: [90, 120, 150, 180] };

console.log("Room presence and typing timeline");
console.log(`Ping ${PING_EVERY} s, TTL ${TTL} s, grace ${GRACE} s, idle ${IDLE_AFTER} s`);
console.log(`Typing throttle ${TYPING_THROTTLE} s, typing expiry ${TYPING_EXPIRE} s`);
console.log("");

for (let t = 0; t <= END; t++) {
  if (script[t]) log(t, "event", script[t](t));
  for (const [user, tab, from, to] of keys) {
    if (t >= from && t <= to) {
      input(tab, t);
      key(user, t);
    }
  }
  for (const [tab, times] of Object.entries(scrolls)) if (times.includes(t)) input(tab, t);
  for (const tab of tabs.values()) {
    if (!tab.idle && t - tab.lastInput >= IDLE_AFTER) {
      tab.idle = true;
      ping(tab, t);
    }
    if (t > tab.openedAt && (t - tab.openedAt) % PING_EVERY === 0) ping(tab, t);
  }
  for (const user of ["Mridusmita", "Mrinal", "Jahnabi"]) {
    const now = presenceOf(user, t);
    if (server.shown.get(user) !== now) {
      server.shown.set(user, now);
      log(t, "presence", `${user} ${now}`);
    }
  }
  for (const [user, expiresAt] of receiver) {
    if (t >= expiresAt) {
      receiver.delete(user);
      log(t, "expire", `${user} indicator expired with no refresh`);
    }
  }
  const line = renderTyping([...receiver.keys()]);
  if (line !== typingLine) {
    typingLine = line;
    log(t, "typing", line);
  }
}

console.log("");
const strokes = keys.reduce((sum, [, , from, to]) => sum + to - from + 1, 0);
console.log(`Typing start events sent: ${typing.sent} for ${strokes} keystrokes`);
```

Save it as room.mjs and run `node room.mjs` to see this output.

```plaintext
Room presence and typing timeline
Ping 15 s, TTL 40 s, grace 10 s, idle 120 s
Typing throttle 3 s, typing expiry 6 s

 0:00  event     three users join, Mridusmita in two tabs
 0:00  presence  Mridusmita online (2 tabs)
 0:00  presence  Mrinal online (1 tab)
 0:00  presence  Jahnabi online (1 tab)
 0:00  typing    (empty)
 0:05  typing    Mrinal is typing
 0:11  event     Mrinal sends, stop arrives
 0:11  typing    (empty)
 0:20  event     Mridusmita closes tab 2
 0:20  presence  Mridusmita online (1 tab)
 0:30  event     Jahnabi loses network
 0:35  event     Jahnabi reconnects after 5 s
 0:40  typing    Jahnabi is typing
 0:45  event     Jahnabi blurs the box, stop event lost
 0:49  expire    Jahnabi indicator expired with no refresh
 0:49  typing    (empty)
 1:00  typing    Mridusmita is typing
 1:01  typing    Mridusmita and Mrinal are typing
 1:02  typing    Mridusmita and 2 others are typing
 1:05  event     Mridusmita sends
 1:05  typing    Mrinal and Jahnabi are typing
 1:06  event     Mrinal sends
 1:06  typing    Jahnabi is typing
 1:08  event     Jahnabi sends
 1:08  typing    (empty)
 1:40  event     Jahnabi closes her laptop, no close message
 2:11  presence  Jahnabi offline, last seen 1:30
 3:05  presence  Mrinal away

Typing start events sent: 10 for 27 keystrokes
```

Closing tab 2 kept Mridusmita online and Jahnabi's 5 second drop never reached the room. Her lost stop expired at 0:49. Her shut laptop went offline at 2:11 with last seen 1:30. Throttling sent 10 start events for 27 keystrokes.

---

## 8. Common Mistakes

These appear in most chat apps.

- **Offline on socket close.** Ghost users stay online and short drops flicker.
- **A typing event per keystroke.** The socket floods for no visible gain.
- **Waiting for stop only.** One lost message leaves the line stuck.
- **Global presence lists.** Every client gets updates for thousands of people.
- **Dot without text.** Screen reader and colour blind users miss the state.

---

## 9. Interview Questions

Expect these in WhatsApp or Slack style design rounds.

| Question | Short Answer |
|---|---|
| How does a shut laptop go offline? | Pings stop and the server expires the user after the TTL. |
| How do you avoid flicker? | Wait a short grace period before showing offline. |
| When is a user with many tabs online? | When any tab or device is active. |
| How often is typing start sent? | At most once every few seconds while keys are pressed. |
| What if the stop event is lost? | The receiver clears the name after about six seconds. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Drive presence from the socket and visibility and an idle timer.
- Ping on an interval and let the server expire users after a TTL.
- Hide short drops with a grace period before offline.
- Merge tabs and devices and scope presence to the open room.
- Throttle typing start and expire every typing name on a timer.
- Show presence as text and keep typing out of live regions.

The next lesson is **Read Receipts and Delivery States**.
