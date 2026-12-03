# Read Receipts and Delivery States

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/read-receipts-and-delivery-states

In **Presence and Typing Indicators** we showed who is around. Now the sender wants to know what happened to one message. A clock turns into one tick and then two and then two blue. Those small icons carry a whole state machine.

![A message moves from pending with a clock to sent with one tick to delivered with two ticks to read with blue ticks](../images/read-receipts-and-delivery-states/overview.png)

*Each tick is earned by a separate acknowledgement.*

This lesson covers the delivery states and why they only move forward. It covers when to send delivered and read and how to batch reads. Groups and badges and privacy follow. A Node script plays a sender and a recipient.

---

## 1. Understanding the Terms

Learn these words first.

- **Delivery state:** Where one outgoing message stands right now from the sender's view.
- **Server ack:** The server reply that confirms it stored the message.
- **Delivered receipt:** A note from the recipient device saying the message arrived.
- **Read receipt:** A note saying the recipient actually saw the message on screen.
- **Read marker:** The highest message number a user has read in a conversation.
- **Unread count:** The number of messages after the read marker.

> 💡 **Think of It Like This**
> 
> Picture a sister in Nagpur posting a rakhi to her brother in Pune a week before the festival.
> 
> While the envelope sits in her bag it is still with her. The counter clerk hands her a booking slip and now the post office has it. The tracking page says delivered once his landlady signs for it. She only knows he opened it when he calls with the rakhi on his wrist.
> 
> Sometimes his call comes before the tracking page updates. She does not decide the rakhi is unopened.
> 
> **The bag is pending and the booking slip is one tick. The landlady's signature is delivered and his call is read. A late tracking update never undoes the call.**

---

## 2. The Delivery State Machine

Each state has exactly one event that moves it forward.

![Two columns map pending and sent and delivered and read and failed to the event that moves a message into each state](../images/read-receipts-and-delivery-states/states.png)

*Pending and failed sit at the bottom and read sits at the top.*

Pending and the clientMsgId come from **Offline Queue for Real Time Messages**. A failed message goes back to pending when the user taps retry.

Give each state a rank from pending 0 to read 3. Accept an event only if its rank is higher than the current one. Events travel on different paths and a read can land before its delivered. Read implies delivered so the message jumps to read. The late delivered then does nothing.

> **Golden Rule**
> 
> Golden Rule: Delivery states only move forward. Compare ranks and drop any event that would move a message backwards.

---

## 3. When the Recipient Sends Delivered and Read

These two receipts have very different triggers.

![The recipient device sends delivered as soon as a message lands and sends read only when the tab is visible with the chat open and the message in view](../images/read-receipts-and-delivery-states/visible.png)

*Delivered is about the device and read is about the eyes.*

Send delivered the moment the client stores the message even in a background tab. Read needs proof that a human could see it. The tab is visible and the conversation is open and the bubble is in the viewport.

```js
let pendingReadSeq = 0;
let lastSentReadSeq = 0;

const observer = new IntersectionObserver((entries) => {
  for (const entry of entries) {
    if (!entry.isIntersecting) continue;
    const seq = Number(entry.target.dataset.seq);
    pendingReadSeq = Math.max(pendingReadSeq, seq);
  }
  scheduleReadFlush();
}, { threshold: 0.6 });

function canMarkRead() {
  return document.visibilityState === "visible" && chatIsOpen && document.hasFocus();
}

function flushRead() {
  if (!canMarkRead() || pendingReadSeq <= lastSentReadSeq) return;
  lastSentReadSeq = pendingReadSeq;
  socket.send({ type: "read", room, upToSeq: lastSentReadSeq });
}

socket.on("message", (msg) => {
  socket.send({ type: "delivered", room, seq: msg.seq });
});
```

An IntersectionObserver watches each bubble. The client keeps the highest seq it saw and flushes after a pause. Seq numbers come from **Message Ordering and Deduplication on the Client**. Pausing the flush follows **Throttling High Frequency Updates**.

---

## 4. Batching With a Read Up To Marker

One number replaces hundreds of events.

A read event per message floods the socket when someone scrolls past 200 messages. Send one event saying read up to message 120. The sender marks every message with seq 120 or lower as read. Skipped messages during a fast scroll are covered too. The server keeps only the highest value so reconnects are safe.

| Approach | Events for a 200 message scroll |
|---|---|
| One read per message | 200 events and 200 renders |
| One read marker | One or two events after the pause |
| Marker that moves backwards | Never sent because it is ignored |

---

## 5. Groups and Badges and Privacy

Groups turn one state into one state per member.

![Two columns show group rules such as two ticks only when every member has the message next to labels like delivered to 2 of 3 and seen by 1](../images/read-receipts-and-delivery-states/group.png)

*The aggregate tick is the slowest member's state.*

Store a delivered and read marker per member. The bubble shows the lowest state and a label says seen by 3. A tap opens the list of names.

The unread badge is the latest seq minus the last read seq. Never keep a separate counter that drifts. A read marker from another tab or device clears the badge everywhere. Store it next to the conversation as **Syncing Real Time Data with the Client Store** showed.

Users who turn read receipts off still send delivered and still keep their own marker for badges. They just stop sharing read.

Never rely on colour alone. Give each icon a text label such as Delivered or Read at 10:42 for screen readers.

---

## 6. A Real Story: The Trader Chat That Lied About Reading

A small startup in Hingoli in Maharashtra runs a chat app that links turmeric farmers with buyers at the market yard.

Frontend lead Mayuri Gholap owned the chat screen. Vishwajeet Tidke ran the socket service and Bhagyashree Sarode handled support calls from traders.

> 💡 **Step by Step**
> 
> - Farmers told Bhagyashree that buyers ignored them after their messages showed blue ticks.
> - Mayuri found the app sent read the moment a message landed. Phones in pockets marked everything read.
> - She gated read on visibility and an IntersectionObserver on each bubble.
> - Ticks then flashed blue and back to grey. A late delivered event was overwriting read and a rank check stopped it.
> - Vishwajeet saw 200 events per scroll in long chats. One read marker per flush cut that to one or two.

![Three bugs on the Hingoli trader chat with the root cause and the fix for each](../images/read-receipts-and-delivery-states/story.png)

*Honest blue ticks came from visibility checks and a forward only rank.*

---

## 7. Simulating Ticks in Node

This Node.js 18 script uses no packages and no timers. It plays a direct chat and then a group of three.

```js
const RANK = { pending: 0, failed: 0, sent: 1, delivered: 2, read: 3 };
const ICON = { pending: "clock", failed: "failed", sent: "1 tick", delivered: "2 ticks", read: "2 blue" };

const outbox = new Map();
let step = 0;

function advance(seq, next) {
  const msg = outbox.get(seq);
  if (next === "failed" || next === "pending") {
    if (msg.state === "pending" || msg.state === "failed") msg.state = next;
    return true;
  }
  if (RANK[next] <= RANK[msg.state]) return false;
  msg.state = next;
  return true;
}

function show(label, note = "") {
  step += 1;
  console.log(`${String(step).padStart(2)}. ${label}${note ? `  (${note})` : ""}`);
  const row = [...outbox.values()].map((m) => `${m.seq} ${ICON[m.state]}`).join(" | ");
  console.log(`    ${row}`);
}

const recipient = { lastReadSeq: 117, latestSeq: 117 };
const unread = () => recipient.latestSeq - recipient.lastReadSeq;

console.log("Direct chat from Vishwajeet to Bhagyashree");
console.log("");
for (const seq of [118, 119, 120, 121, 122]) outbox.set(seq, { seq, state: "pending" });
show("five messages queued while offline");

for (const seq of [118, 119, 120, 121]) advance(seq, "sent");
advance(122, "failed");
show("server acks 118 to 121 and 122 times out");

advance(122, "pending");
show("tap retry on 122");
advance(122, "sent");
show("server acks 122");

for (const seq of [118, 119, 120]) {
  advance(seq, "delivered");
  recipient.latestSeq = seq;
}
show("phone in pocket receives 118 to 120", `recipient unread ${unread()}`);

for (const seq of [118, 119, 120]) advance(seq, "read");
recipient.lastReadSeq = 120;
show("chat opened and one read up to 120 is sent", `recipient unread ${unread()}`);

recipient.latestSeq = 122;
console.log(`    recipient gets 121 and 122 on screen, unread ${unread()}`);

const marked = [121, 122].filter((seq) => advance(seq, "read"));
recipient.lastReadSeq = 122;
show("read up to 122 arrives before delivered", `marked ${marked.join(" and ")} read, recipient unread ${unread()}`);

const moved = [121, 122].filter((seq) => advance(seq, "delivered"));
show("late delivered for 121 and 122 arrives", moved.length ? "moved back" : "ignored, state never moves back");

const stale = advance(119, "sent");
show("duplicate ack for 119 arrives", stale ? "moved back" : "ignored");

console.log("");
console.log("Group chat from Mayuri to Vishwajeet, Bhagyashree and Pratik");
console.log("");

const members = ["Vishwajeet", "Bhagyashree", "Pratik"];
const group = { seq: 340, sent: false, delivered: new Set(), read: new Set() };

function groupLine(label) {
  step += 1;
  const n = members.length;
  let state = "pending";
  if (group.sent) state = "sent";
  if (group.delivered.size === n) state = "delivered";
  if (group.read.size === n) state = "read";
  const seen = group.read.size ? `seen by ${group.read.size}` : "seen by none";
  console.log(`${String(step).padStart(2)}. ${label}`);
  console.log(`    ${group.seq} ${ICON[state]} | delivered to ${group.delivered.size} of ${n} | ${seen}`);
}

function groupDelivered(name) { group.delivered.add(name); }
function groupRead(name) { group.delivered.add(name); group.read.add(name); }

groupLine("message 340 created");
group.sent = true;
groupLine("server acks 340");
groupDelivered("Vishwajeet");
groupDelivered("Bhagyashree");
groupLine("two phones confirm receipt");
groupRead("Bhagyashree");
groupLine("Bhagyashree scrolls 340 into view");
groupDelivered("Bhagyashree");
groupLine("late delivered from Bhagyashree arrives");
console.log("    details list: " + members.map((m) => `${m} ${group.read.has(m) ? "read" : group.delivered.has(m) ? "delivered" : "sent"}`).join(", "));
groupRead("Pratik");
groupLine("Pratik reads 340 before his delivered event");
groupRead("Vishwajeet");
groupLine("Vishwajeet reads 340");
```

Save it as ticks.mjs and run `node ticks.mjs` to see this output.

```plaintext
Direct chat from Vishwajeet to Bhagyashree

 1. five messages queued while offline
    118 clock | 119 clock | 120 clock | 121 clock | 122 clock
 2. server acks 118 to 121 and 122 times out
    118 1 tick | 119 1 tick | 120 1 tick | 121 1 tick | 122 failed
 3. tap retry on 122
    118 1 tick | 119 1 tick | 120 1 tick | 121 1 tick | 122 clock
 4. server acks 122
    118 1 tick | 119 1 tick | 120 1 tick | 121 1 tick | 122 1 tick
 5. phone in pocket receives 118 to 120  (recipient unread 3)
    118 2 ticks | 119 2 ticks | 120 2 ticks | 121 1 tick | 122 1 tick
 6. chat opened and one read up to 120 is sent  (recipient unread 0)
    118 2 blue | 119 2 blue | 120 2 blue | 121 1 tick | 122 1 tick
    recipient gets 121 and 122 on screen, unread 2
 7. read up to 122 arrives before delivered  (marked 121 and 122 read, recipient unread 0)
    118 2 blue | 119 2 blue | 120 2 blue | 121 2 blue | 122 2 blue
 8. late delivered for 121 and 122 arrives  (ignored, state never moves back)
    118 2 blue | 119 2 blue | 120 2 blue | 121 2 blue | 122 2 blue
 9. duplicate ack for 119 arrives  (ignored)
    118 2 blue | 119 2 blue | 120 2 blue | 121 2 blue | 122 2 blue

Group chat from Mayuri to Vishwajeet, Bhagyashree and Pratik

10. message 340 created
    340 clock | delivered to 0 of 3 | seen by none
11. server acks 340
    340 1 tick | delivered to 0 of 3 | seen by none
12. two phones confirm receipt
    340 1 tick | delivered to 2 of 3 | seen by none
13. Bhagyashree scrolls 340 into view
    340 1 tick | delivered to 2 of 3 | seen by 1
14. late delivered from Bhagyashree arrives
    340 1 tick | delivered to 2 of 3 | seen by 1
    details list: Vishwajeet delivered, Bhagyashree read, Pratik sent
15. Pratik reads 340 before his delivered event
    340 2 ticks | delivered to 3 of 3 | seen by 2
16. Vishwajeet reads 340
    340 2 blue | delivered to 3 of 3 | seen by 3
```

Message 122 recovered through retry. One marker at step 6 turned three messages blue. The read at step 7 beat its delivered and the late delivered was ignored. The group stayed at one tick until all three phones confirmed.

---

## 8. Common Mistakes

These show up in many chat apps.

- **Read on receipt.** Blue ticks appear while the phone is locked.
- **Last event wins.** A late delivered moves a read message back to two grey ticks.
- **One read event per message.** Long scrolls flood the socket and the renderer.
- **Colour only ticks.** Screen reader users cannot tell delivered from read.

---

## 9. Interview Questions

Expect these in WhatsApp style design rounds.

| Question | Short Answer |
|---|---|
| What if read arrives before delivered? | Jump to read and ignore the late delivered by rank. |
| When should a client send read? | When the tab is visible and the chat is open and the bubble is in view. |
| How do you batch read receipts? | Send one read up to seq marker after a short pause. |
| How is the group tick decided? | It shows the lowest state across all members. |
| What does turning off receipts change? | Read stops being shared but delivered still goes out. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Rank the states and only ever move a message forward.
- Send delivered on receipt and read only when the message is truly visible.
- Batch reads with one marker for the highest seq seen.
- Groups keep markers per member and show the lowest state with a seen by count.
- Derive badges from the read marker and give every tick a text label.

The next lesson is **Live Cursors**.
