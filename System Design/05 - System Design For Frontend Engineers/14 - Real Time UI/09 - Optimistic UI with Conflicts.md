# Optimistic UI with Conflicts

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/optimistic-ui-with-conflicts

You rename a task card and the new title shows at once. Then a live event arrives because a teammate edited the same card. Should it wipe your title or should your title hide their change? Both answers are wrong.

![Confirmed server state with a version and my pending operations both feed a rebase step that produces the displayed card and a rejected operation keeps its text as a draft](../images/optimistic-ui-with-conflicts/overview.png)

*Keep two layers and compute the screen from both.*

This lesson covers the pending changes layer and rebasing on live events. It also covers which conflicts merge on their own and what to do when the server says no. A Node script plays the whole flow on one shared card.

---

## 1. Understanding the Terms

Learn these words first.

- **Server base:** The last state the server confirmed with its version number.
- **Pending op:** A change I made locally that the server has not acknowledged yet.
- **Rebase:** Replaying my pending ops on top of a newer server base.
- **Ack:** The server reply that confirms one of my ops with a new version.
- **Commutative op:** A change that gives the same result in any order such as plus one.
- **True conflict:** Two people chose different values for the same field at the same time.

> 💡 **Think of It Like This**
> 
> Picture a district cricket match. The official scorer sits in the pavilion with the scorebook. You sit by the boundary with a pencil and a pad of sticky notes.
> 
> Each run you see goes on a sticky note. When the scorer announces a new total you take his number and add your notes he has not counted yet. When he counts one of yours you peel that note off.
> 
> If your note says four runs and the scorer says caught you walk over and ask him.
> 
> **The scorebook is the server base and the sticky notes are pending ops. Adding notes to his total is rebasing and walking over to ask is the conflict notice.**

---

## 2. Why the Simple Approach Breaks

**Optimistic Updates and Rollback** assumed you were the only writer.

With live events a snapshot is stale within seconds. Naive code fails in two ways. It writes the event over the whole card and your pending title flickers back. Or it ignores events while a request is open and hides a teammate's change.

The fix is to stop treating the card as one value. It is a confirmed base plus a short list of your guesses.

---

## 3. The Pending Changes Layer

Two pieces of state and one pure function.

Keep the server base and the pending list apart. The screen reads only the result of replaying pending ops on the base. Ops are small and intent based such as increment likes by one.

![Two columns show that a live event writes into the base and replays pending ops while an ack drops the confirmed op and replays the rest](../images/optimistic-ui-with-conflicts/events.png)

*Both kinds of message end with the same replay.*

```js
const card = { base: null, pending: [] };

function displayed() {
  return card.pending.reduce(applyOp, { ...card.base });
}

socket.on("card", (event) => {
  if (event.version <= card.base.version) return;
  card.base = { ...card.base, [event.field]: event.value, version: event.version };
  render(displayed());
});

socket.on("ack", ({ opId, event }) => {
  card.pending = card.pending.filter((op) => op.id !== opId);
  if (event.version > card.base.version) {
    card.base = { ...card.base, [event.field]: event.value, version: event.version };
  }
  render(displayed());
});
```

This plugs into the store from **Syncing Real Time Data with the Client Store**. The version check comes from **Message Ordering and Deduplication on the Client**. Ops held in the **Offline Queue for Real Time Messages** rebase the same way.

> **Golden Rule**
> 
> Golden Rule: Never let a live event overwrite your pending op and never let a pending op hide a live event. Rebase every time.

---

## 4. Which Conflicts Merge on Their Own

Most overlaps are not real conflicts.

![Two columns contrast changes that merge cleanly such as counters and tags and edits to different fields with true conflicts such as two titles or a delete during an edit](../images/optimistic-ui-with-conflicts/kinds.png)

*Shape your ops so most overlaps fall in the left column.*

Send operations instead of absolute values. If two people tap like and each client sends likes equals four then one like is lost. If each sends increment by one the server adds both.

For plain fields keep a version per field. Edits to different fields never clash. On the same field the server picks a rule. Last writer wins suits a colour label. Typed text deserves a real check.

| Change | Rule |
|---|---|
| Like or view counter | Send increment and let the server add |
| Tags or watchers | Send add or drop of one item |
| Colour label | Last writer wins by field version |
| Title or description | Reject on version mismatch |
| Delete during an edit | Server decides and the client explains |

---

## 5. When the Server Says No

The server is the authority and the client accepts its answer.

![The server sees an op based on version 5 while the title is at version 9 and replies with a version mismatch so the client drops the op and shows a notice naming who changed it](../images/optimistic-ui-with-conflicts/reject.png)

*A rejection is a conversation and not a silent rollback.*

Each risky op carries the version it was based on. If that field moved on the server rejects it. The client drops the op and shows the latest value with a gentle notice naming who changed it. Offer keep theirs or use mine.

Never lose input. Copy the rejected text into a draft before the op leaves the pending list. If the card was deleted keep the draft and offer to restore it. Rich text merging is a separate problem covered later in **Collaborative Editing with OT vs CRDT**. **Offline First and Sync Conflicts** covers the same choice for long offline gaps.

---

## 6. A Real Story: The Saree Order Board That Lost Likes

A handloom weavers cooperative in Balangir in Odisha runs a web board where staff track saree orders on shared cards.

Frontend lead Tapaswini Bariha owned the board. Kunjabihari Suna managed the socket service and dispatch head Pujarini Sethy edited cards all day.

> 💡 **Step by Step**
> 
> - Weavers said likes jumped back after a live event and then jumped forward again.
> - Tapaswini found every event replaced the whole card and wiped optimistic changes.
> - She split the store into a server base and a pending list with a rebase step.
> - Kunjabihari saw the client sending the full like count. He switched it to increment by one.
> - Pujarini lost a long title once with no message. Rejected ops now keep a draft and show both values.

![Three bugs on the Balangir order board with the root cause and the fix for each](../images/optimistic-ui-with-conflicts/story.png)

*Two layers and intent based ops fixed all three bugs.*

---

## 7. Simulating the Shared Card in Node

This Node.js 18 script uses no packages. A tiny server checks field versions and three users edit one card.

```js
const server = {
  version: 5,
  fields: { title: "Pack 8 sarees", description: "Ship by Friday", likes: 3 },
  fieldVersion: { title: 5, description: 5, likes: 5 },
  changedBy: { title: "Tapaswini", description: "Tapaswini", likes: "Tapaswini" },
};

function serverApply(op, user) {
  if (op.type === "set" && server.fieldVersion[op.field] > op.baseVersion) {
    return {
      ok: false,
      reason: "version mismatch",
      field: op.field,
      current: server.fields[op.field],
      by: server.changedBy[op.field],
      version: server.version,
    };
  }
  if (op.type === "set") server.fields[op.field] = op.value;
  if (op.type === "increment") server.fields[op.field] += op.by;
  server.version += 1;
  server.fieldVersion[op.field] = server.version;
  server.changedBy[op.field] = user;
  return {
    ok: true,
    event: { version: server.version, field: op.field, value: server.fields[op.field], by: user },
  };
}

const client = {
  base: { version: server.version, fields: { ...server.fields } },
  pending: [],
  drafts: {},
  notices: [],
  nextId: 1,
};

function rebase() {
  const view = { ...client.base.fields };
  for (const op of client.pending) {
    if (op.type === "set") view[op.field] = op.value;
    if (op.type === "increment") view[op.field] += op.by;
  }
  return view;
}

function localOp(op) {
  const full = { id: "op" + client.nextId++, baseVersion: client.base.version, ...op };
  client.pending.push(full);
  return full;
}

function onLiveEvent(event) {
  if (event.version <= client.base.version) return;
  client.base.fields[event.field] = event.value;
  client.base.version = event.version;
  const clash = client.pending.find((op) => op.type === "set" && op.field === event.field);
  if (clash && event.by !== "me") {
    client.notices.push(`heads up: ${event.by} also changed ${event.field} while ${clash.id} is pending`);
  }
}

function onAck(op, event) {
  onLiveEvent(event);
  client.pending = client.pending.filter((p) => p.id !== op.id);
}

function onReject(op, res) {
  client.pending = client.pending.filter((p) => p.id !== op.id);
  client.drafts[op.field] = op.value;
  client.notices.push(
    `conflict on ${op.field}: ${res.by} saved "${res.current}" and your "${op.value}" is kept as a draft`
  );
}

function describe(op) {
  return op.type === "set"
    ? `${op.id} set ${op.field}="${op.value}" base v${op.baseVersion}`
    : `${op.id} increment ${op.field} by ${op.by}`;
}

function show(step) {
  const view = rebase();
  console.log(`\n${step}`);
  console.log(`  server base v${client.base.version}: ${JSON.stringify(client.base.fields)}`);
  console.log(`  displayed:      ${JSON.stringify(view)}`);
  console.log(`  pending: ${client.pending.length ? client.pending.map(describe).join(" | ") : "none"}`);
  if (Object.keys(client.drafts).length) console.log(`  drafts: ${JSON.stringify(client.drafts)}`);
  while (client.notices.length) console.log(`  notice: ${client.notices.shift()}`);
}

show("Step 1: card loaded");

const myTitle = localOp({ type: "set", field: "title", value: "Pack 12 sarees for Raipur" });
const myLike = localOp({ type: "increment", field: "likes", by: 1 });
show("Step 2: I edit the title and tap like (both optimistic)");

const kDesc = serverApply({ type: "set", field: "description", value: "Ship by Thursday", baseVersion: 5 }, "Kunjabihari");
onLiveEvent(kDesc.event);
const kLike = serverApply({ type: "increment", field: "likes", by: 1 }, "Kunjabihari");
onLiveEvent(kLike.event);
show("Step 3: live events from Kunjabihari (description and a like)");

const likeRes = serverApply(myLike, "me");
onAck(myLike, likeRes.event);
show("Step 4: server acks my like");

const pTitle = serverApply({ type: "set", field: "title", value: "Pack 10 sarees today", baseVersion: 8 }, "Pujarini");
onLiveEvent(pTitle.event);
show("Step 5: live event from Pujarini changes the title");

const titleRes = serverApply(myTitle, "me");
if (titleRes.ok) onAck(myTitle, titleRes.event);
else {
  console.log(`\n  server says: ${titleRes.reason} on ${titleRes.field} (now v${titleRes.version})`);
  onReject(myTitle, titleRes);
}
show("Step 6: server rejects my title op");

const retry = localOp({ type: "set", field: "title", value: client.drafts.title });
delete client.drafts.title;
show("Step 7: I pick Use mine and the draft is sent again");
const retryRes = serverApply(retry, "me");
onAck(retry, retryRes.event);
show("Step 8: server accepts the retry");
console.log(`\nfinal server: v${server.version} ${JSON.stringify(server.fields)}`);
```

Save it as card.mjs and run `node card.mjs` to see this output.

```plaintext

Step 1: card loaded
  server base v5: {"title":"Pack 8 sarees","description":"Ship by Friday","likes":3}
  displayed:      {"title":"Pack 8 sarees","description":"Ship by Friday","likes":3}
  pending: none

Step 2: I edit the title and tap like (both optimistic)
  server base v5: {"title":"Pack 8 sarees","description":"Ship by Friday","likes":3}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Friday","likes":4}
  pending: op1 set title="Pack 12 sarees for Raipur" base v5 | op2 increment likes by 1

Step 3: live events from Kunjabihari (description and a like)
  server base v7: {"title":"Pack 8 sarees","description":"Ship by Thursday","likes":4}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  pending: op1 set title="Pack 12 sarees for Raipur" base v5 | op2 increment likes by 1

Step 4: server acks my like
  server base v8: {"title":"Pack 8 sarees","description":"Ship by Thursday","likes":5}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  pending: op1 set title="Pack 12 sarees for Raipur" base v5

Step 5: live event from Pujarini changes the title
  server base v9: {"title":"Pack 10 sarees today","description":"Ship by Thursday","likes":5}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  pending: op1 set title="Pack 12 sarees for Raipur" base v5
  notice: heads up: Pujarini also changed title while op1 is pending

  server says: version mismatch on title (now v9)

Step 6: server rejects my title op
  server base v9: {"title":"Pack 10 sarees today","description":"Ship by Thursday","likes":5}
  displayed:      {"title":"Pack 10 sarees today","description":"Ship by Thursday","likes":5}
  pending: none
  drafts: {"title":"Pack 12 sarees for Raipur"}
  notice: conflict on title: Pujarini saved "Pack 10 sarees today" and your "Pack 12 sarees for Raipur" is kept as a draft

Step 7: I pick Use mine and the draft is sent again
  server base v9: {"title":"Pack 10 sarees today","description":"Ship by Thursday","likes":5}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  pending: op3 set title="Pack 12 sarees for Raipur" base v9

Step 8: server accepts the retry
  server base v10: {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  displayed:      {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
  pending: none

final server: v10 {"title":"Pack 12 sarees for Raipur","description":"Ship by Thursday","likes":5}
```

In step 3 the rebase showed my title and Kunjabihari's description together with five likes. Pujarini's title raised an early warning. Then the server rejected my op and my text stayed as a draft until I chose to send it again.

---

## 8. Common Mistakes

These appear in most shared boards.

- **One merged object.** A live event erases your pending change.
- **Ignoring events while saving.** Teammates' edits stay hidden.
- **Absolute counter values.** Two taps at once count as one.
- **Silent rollback.** Typed text disappears with no reason given.
- **Client wins locally.** The screen disagrees with the server forever.

---

## 9. Interview Questions

Expect these in Trello or Notion style design rounds.

| Question | Short Answer |
|---|---|
| What does the screen render? | The server base with pending ops replayed on top. |
| What happens on a live event? | Write it into the base and replay pending ops. |
| Why send increment by one? | Counters then merge in any order without loss. |
| How is a true conflict found? | The server compares the op base version with the field version. |
| What do you show on rejection? | Who changed it and both values with the draft kept. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Keep confirmed server state and pending ops apart.
- Compute the screen by replaying pending ops on the base.
- Live events move the base and acks shrink the pending list.
- Send intent based ops so counters and sets merge cleanly.
- Use field versions and let the server reject true conflicts.
- Name who changed it and never throw away typed input.

The next lesson is **Presence and Typing Indicators**.
