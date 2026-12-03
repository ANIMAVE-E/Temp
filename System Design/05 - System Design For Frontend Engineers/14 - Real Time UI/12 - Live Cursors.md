# Live Cursors

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/live-cursors

In **Read Receipts and Delivery States** every event mattered and had to arrive. Live cursors are the opposite. Most updates are thrown away and nobody notices.

![A pointer fires about 100 moves a second and a throttle sends one update every 50 ms in world coordinates and the receiver glides the label in one frame loop](../images/live-cursors/overview.png)

*Send less and smooth more on the other side.*

This lesson covers sending cursors cheaply in shared coordinates and drawing them smoothly. Idle rules and colours and limits follow. A Node script plays both sides.

---

## 1. Understanding the Terms

Learn these words first.

- **Live cursor:** Another user's pointer drawn on your screen with a name label and a colour.
- **Screen coordinates:** Pixel positions inside one browser window.
- **World coordinates:** Positions on the shared document or canvas that every client agrees on.
- **Viewport transform:** The zoom and scroll that map world points to screen points.
- **Jitter:** Uneven gaps between updates caused by the network.
- **Interpolation:** Drawing in between positions so motion looks smooth.

> 💡 **Think of It Like This**
> 
> Picture yourself outside a metro station in Bengaluru waiting for an auto you booked on a ride app.
> 
> The driver's phone reports its location every few seconds. The app slides the little auto icon along the road until the next report comes in.
> 
> Your phone and the driver's phone have different screens. Both agree on the street because the location is a map position and not a pixel. When the ride ends the icon disappears.
> 
> **The location report is a cursor update and the map position is the world coordinate. The slide between reports is interpolation and the vanishing icon is presence ending.**

---

## 2. What Live Cursors Show

A live cursor answers one question. Where is everyone looking right now?

Figma and Miro draw an arrow for each collaborator with a small name tag in that person's colour. Google Docs shows the same idea as a coloured caret and a highlighted selection inside the text. Carets and selections are cursors anchored to text positions instead of x and y.

Cursors are hints and not data. A missing update costs nothing because the next one replaces it.

---

## 3. Sending Positions Without Flooding

The pointer produces far more events than anyone needs.

A pointermove handler can fire 100 times a second. Send at most one update every 50 ms which is about 20 a second. Send only when the position changed since the last send. Flush the latest position when the gap passes so the resting spot always goes out.

This is the conflation idea from **Throttling High Frequency Updates**. Only the newest position matters. That is also why **Offline Queue for Real Time Messages** coalesced cursor updates instead of queuing them. An unreliable or lossy channel is fine here because a lost packet is replaced 50 ms later.

| Choice | Effect on a 1 second drag |
|---|---|
| Send every pointermove | About 100 messages per peer |
| Throttle to 50 ms when changed | About 20 messages and none while still |

---

## 4. Sharing One Coordinate Space

Raw pixels break the moment two screens differ.

![Two columns show a laptop at zoom 2 and a phone at zoom half converting different screen points through the viewport transform to the same world point](../images/live-cursors/coords.png)

*Convert on both ends and the pointers line up.*

Never send clientX and clientY as they are. Screens differ in size and zoom and scroll. Convert the screen point to world coordinates with the sender's viewport transform. The receiver converts back with its own transform.

Infinite canvases use world units. A fixed size board can send normalised values between 0 and 1.

---

## 5. Smooth Motion on the Receiver

Updates arrive with gaps of 25 ms or 60 ms instead of a clean 50 ms.

![An update arrives with jitter and is dropped if its seq is old and otherwise the label glides from its current spot to the new target inside one frame loop](../images/live-cursors/receive.png)

*Every label moves inside the same animation frame.*

Drawing each update the moment it lands makes the label jump. Glide from where the label is now to the new target over the next expected interval. Linear interpolation is simple and a small spring feels softer.

```js
const cursors = new Map();

function onCursorMessage(msg, now) {
  const c = cursors.get(msg.userId);
  if (!c || msg.seq <= c.seq) return;
  c.seq = msg.seq;
  c.from = { ...c.pos };
  c.to = { x: msg.x, y: msg.y };
  c.start = now;
  c.lastSeen = now;
}

function frame(now) {
  for (const c of cursors.values()) {
    const k = reducedMotion ? 1 : Math.min(1, (now - c.start) / 50);
    c.pos.x = c.from.x + (c.to.x - c.from.x) * k;
    c.pos.y = c.from.y + (c.to.y - c.from.y) * k;
    const s = worldToScreen(c.pos);
    c.el.style.transform = "translate(" + s.x + "px, " + s.y + "px)";
    c.el.hidden = now - c.lastSeen > 3000;
  }
  requestAnimationFrame(frame);
}
```

Keep cursor positions outside React state or the board renders on every message. One requestAnimationFrame loop writes transform translate on each label. As **Animation Performance** showed, transform stays on the compositor. Users who ask for reduced motion get a jump instead of a glide as **Motion and Animation Guidelines** advised.

> **Golden Rule**
> 
> Golden Rule: Throttle on the sender and interpolate on the receiver. Positions live in world coordinates and labels move with transform inside one frame loop.

---

## 6. Idle Rules and Colours and Limits

A few small rules keep the board readable.

![Two columns list hiding after three seconds of silence and removing on leave and limiting labels and hashing the user id to a colour next to the reason for each](../images/live-cursors/rules.png)

*Cursors follow presence and never outlive it.*

Hide a label after three idle seconds and remove it when the user leaves the room. Tie that to the presence TTL from **Presence and Typing Indicators** so cursors are scoped to the same room.

Draw only users near your viewport or the first twenty. Pick each colour from a hash of the user id so a person looks the same on every screen.

---

## 7. A Real Story: The Whiteboard That Pointed Wrong

A tuition startup in Kalimpong in West Bengal runs an online whiteboard for school maths classes.

Frontend engineer Prerna Chhetri owned the board. Anmol Subba ran the socket service and Diki Yonzon taught the evening batch.

> 💡 **Step by Step**
> 
> - Diki said students on phones saw her pointer two lines below the sum she was explaining.
> - Prerna found raw screen pixels on the wire. She moved to board coordinates through the viewport transform.
> - Labels then jumped because each message set React state on the whole board.
> - She moved labels into one frame loop with transform and a 50 ms glide.
> - Anmol noticed labels of students who had left. An idle timer and the presence leave event fixed it.

![Three bugs on the Kalimpong whiteboard with the root cause and the fix for each](../images/live-cursors/story.png)

*Shared coordinates and one frame loop gave honest pointers.*

---

## 8. Simulating Live Cursors in Node

This Node.js 18 script uses no packages and a fake clock.

```js
const SEND_EVERY = 50;
const FRAME = 16;
const HIDE_AFTER = 3000;
const JITTER = [30, 45, 25, 60, 35];

const clientA = { name: "A", zoom: 2, scrollX: 100, scrollY: 50 };
const clientB = { name: "B", zoom: 0.5, scrollX: -40, scrollY: 20 };

function screenToWorld(c, sx, sy) {
  return { x: sx / c.zoom + c.scrollX, y: sy / c.zoom + c.scrollY };
}

function worldToScreen(c, wx, wy) {
  return { x: (wx - c.scrollX) * c.zoom, y: (wy - c.scrollY) * c.zoom };
}

const fmt = (p) => `(${p.x.toFixed(1)}, ${p.y.toFixed(1)})`;

console.log("Coordinate check");
const w = screenToWorld(clientA, 300, 250);
const onB = worldToScreen(clientB, w.x, w.y);
const back = screenToWorld(clientB, onB.x, onB.y);
console.log(`  A screen (300.0, 250.0) zoom 2 -> world ${fmt(w)}`);
console.log(`  B screen ${fmt(onB)} zoom 0.5 -> world ${fmt(back)}`);
console.log(`  same world point: ${w.x === back.x && w.y === back.y}`);

function screenAt(i) {
  if (i < 60) return { x: 100 + 6 * i, y: 300 + 2 * i };
  if (i < 80) return { x: 454, y: 418 };
  return { x: 454 + 5 * (i - 79), y: 418 };
}

const moves = [];
for (let i = 0; i < 100; i++) moves.push({ t: i * 10, ...screenAt(i) });

const sent = [];
let lastSentAt = -Infinity;
let lastSent = null;
let latest = null;
let seq = 0;
let moveIndex = 0;
for (let now = 0; now <= 1200; now += 10) {
  while (moveIndex < moves.length && moves[moveIndex].t <= now) {
    const m = moves[moveIndex++];
    latest = screenToWorld(clientA, m.x, m.y);
  }
  if (!latest) continue;
  const changed = !lastSent || lastSent.x !== latest.x || lastSent.y !== latest.y;
  if (changed && now - lastSentAt >= SEND_EVERY) {
    seq += 1;
    sent.push({ seq, sentAt: now, x: latest.x, y: latest.y, arriveAt: now + JITTER[(seq - 1) % JITTER.length] });
    lastSentAt = now;
    lastSent = latest;
  }
}

console.log("");
console.log("Sender");
console.log(`  pointer moves: ${moves.length}`);
console.log(`  messages sent: ${sent.length}`);
console.log(`  moves with no change: ${moves.filter((m, i) => i > 0 && m.x === moves[i - 1].x && m.y === moves[i - 1].y).length}`);

function run(reducedMotion) {
  const cursor = { visible: false, seq: 0, from: null, to: null, start: 0, pos: null, lastSeen: 0 };
  const inbox = [...sent].sort((a, b) => a.arriveAt - b.arriveAt);
  let next = 0;
  let painted = 0;
  const samples = [];
  const events = [];
  for (let now = 0; now <= 4500; now += FRAME) {
    while (next < inbox.length && inbox[next].arriveAt <= now) {
      const msg = inbox[next++];
      if (msg.seq <= cursor.seq) continue;
      cursor.seq = msg.seq;
      cursor.from = cursor.pos ? { ...cursor.pos } : { x: msg.x, y: msg.y };
      cursor.to = { x: msg.x, y: msg.y };
      cursor.start = now;
      cursor.lastSeen = now;
      if (!cursor.visible) {
        cursor.visible = true;
        events.push(`  t=${now}ms show cursor`);
      }
    }
    if (!cursor.visible) continue;
    if (now - cursor.lastSeen >= HIDE_AFTER) {
      cursor.visible = false;
      events.push(`  t=${now}ms hide cursor after ${now - cursor.lastSeen}ms idle`);
      continue;
    }
    const k = reducedMotion ? 1 : Math.min(1, (now - cursor.start) / SEND_EVERY);
    const pos = {
      x: cursor.from.x + (cursor.to.x - cursor.from.x) * k,
      y: cursor.from.y + (cursor.to.y - cursor.from.y) * k,
    };
    if (!cursor.pos || pos.x !== cursor.pos.x || pos.y !== cursor.pos.y) {
      painted += 1;
      if (now >= 160 && now <= 320 && samples.length < 6) samples.push(`  t=${now}ms world ${fmt(pos)}`);
    }
    cursor.pos = pos;
  }
  return { painted, samples, events };
}

const smooth = run(false);
console.log("");
console.log("Receiver with interpolation");
console.log(`  frames checked: ${Math.floor(4500 / FRAME) + 1}`);
console.log(`  frames that moved the cursor: ${smooth.painted}`);
smooth.samples.forEach((s) => console.log(s));
smooth.events.forEach((e) => console.log(e));

const jump = run(true);
console.log("");
console.log("Receiver with reduced motion");
console.log(`  frames that moved the cursor: ${jump.painted}`);
jump.samples.forEach((s) => console.log(s));
```

Save it as cursors.mjs and run `node cursors.mjs` to see this output.

```plaintext
Coordinate check
  A screen (300.0, 250.0) zoom 2 -> world (250.0, 175.0)
  B screen (145.0, 77.5) zoom 0.5 -> world (250.0, 175.0)
  same world point: true

Sender
  pointer moves: 100
  messages sent: 18
  moves with no change: 20

Receiver with interpolation
  frames checked: 282
  frames that moved the cursor: 38
  t=160ms world (170.9, 207.0)
  t=176ms world (179.0, 209.7)
  t=192ms world (180.0, 210.0)
  t=256ms world (189.6, 213.2)
  t=272ms world (199.2, 216.4)
  t=304ms world (207.5, 219.2)
  t=32ms show cursor
  t=4048ms hide cursor after 3008ms idle

Receiver with reduced motion
  frames that moved the cursor: 18
  t=224ms world (195.0, 215.0)
  t=240ms world (210.0, 220.0)
  t=288ms world (225.0, 225.0)
```

Both clients agreed on one world point. A hundred moves became 18 messages and the pause sent nothing. Interpolation spread motion over 38 frames while reduced motion jumped 18 times. Between 192 ms and 256 ms the label waited for a late packet.

---

## 9. Common Mistakes

These show up in many shared boards.

- **Sending raw pixels.** Pointers land in the wrong place on other screens.
- **Drawing every update as it lands.** Jitter turns into visible jumps.
- **React state per move.** The whole board renders many times a second.
- **No idle or leave rule.** Ghost labels sit on the canvas forever.

---

## 10. Interview Questions

Expect these in Figma style design rounds.

| Question | Short Answer |
|---|---|
| How often should a client send its cursor? | About every 50 ms and only when it changed. |
| Why not send screen pixels? | Screens differ in size and zoom and scroll so use world coordinates. |
| How do you hide network jitter? | Interpolate toward the newest target over the next interval. |
| Why is a lossy channel fine? | Only the latest position matters so a lost update is soon replaced. |
| How do you keep rendering cheap? | One frame loop moving labels with transform outside React state. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Live cursors are hints so dropping updates is fine.
- Throttle sends to about 50 ms and skip unchanged positions.
- Convert screen points to world coordinates on both ends.
- Interpolate in one frame loop with transform and jump for reduced motion.
- Hide idle labels and remove them on leave and give each user a stable colour.

The next lesson is **Collaborative Editing with OT vs CRDT**.
