# Collaborative Editing with OT vs CRDT

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/collaborative-editing-with-ot-vs-crdt

In **Live Cursors** we showed where everyone is pointing. Now those people start typing in the same paragraph at the same moment. Every keystroke must survive and every screen must end with the same text.

![Two people type in one paragraph and raw positions drift so OT adjusts positions through a server while a CRDT gives each character an id](../images/collaborative-editing-with-ot-vs-crdt/overview.png)

*Two families of answers to one hard problem.*

This lesson covers why simple saving loses work and how Operational Transformation and CRDTs fix it. It then covers editor bindings and undo and how to choose. A Node script shows the bug and both fixes.

---

## 1. Understanding the Terms

Learn these words first.

- **Replica:** One copy of the document living in one browser tab.
- **Operation:** A small edit such as insert h at position 1 or delete at position 3.
- **Concurrent edits:** Two edits made before either person saw the other.
- **Convergence:** Every replica ends with the same text once all edits arrive.
- **OT:** Operational Transformation which shifts positions of concurrent operations.
- **CRDT:** Conflict free Replicated Data Type where every item has a unique id.
- **Tombstone:** A deleted item kept hidden so later edits can still find it.

> 💡 **Think of It Like This**
> 
> Picture a couple in Purnia writing the month's grocery list on two sheets of paper over a phone call.
> 
> The wife says add jaggery at line 3. The husband had just added rice at line 1 so his line 3 is now somebody else's item.
> 
> One fix is for him to shift her number by one because his line came earlier. Another fix is to say add jaggery right after mustard oil. That instruction works on any sheet in any order.
> 
> **Shifting the line number is OT. Naming the neighbour item is a CRDT.**

---

## 2. Why Simple Saving Loses Keystrokes

The easy approaches all fail the moment two people type together.

Sending the whole document on every change means the last save wins and the other sentence is gone. Field level merging from **Optimistic UI with Conflicts** does not help either because one paragraph is one field.

Sending small edits with raw positions is closer but still breaks. Positions shift when someone inserts text earlier in the line.

![Two columns show Alice and Bob starting with cat and applying each other's insert at the raw position so one ends with chast and the other with chats](../images/collaborative-editing-with-ot-vs-crdt/naive.png)

*Same edits and different results.*

---

## 3. Operational Transformation

OT keeps plain positions and fixes them when edits cross.

When two operations are concurrent one is transformed against the other. An insert before your position moves your position right by one. A delete before it moves your position left. Equal positions need a fixed tie break such as the smaller user id goes first.

![A client sends an operation with its revision and the server orders all operations and the client transforms its pending operations against incoming ones so every screen shows the same text](../images/collaborative-editing-with-ot-vs-crdt/ot.png)

*The server decides the order and clients adjust.*

In practice a central server orders every operation and stamps a revision. The client keeps its unacknowledged edits as pending and transforms them against each incoming operation. It is the rebasing idea from **Optimistic UI with Conflicts**. Google Docs works this way and ShareDB gives you the same model in JavaScript.

OT is strong for plain text with a server. Rich structures like tables and nested lists need many transform pairs and each one is easy to get wrong.

---

## 4. CRDTs

A CRDT removes positions from the protocol entirely.

Each character gets a unique id made of a counter and a user. It also records the id of its left neighbour. A replica inserts the character after that neighbour and uses the ids to break ties. The merge is deterministic so replicas agree in any order.

No central server is needed. Edits can wait offline for days or travel peer to peer. That fits the sync problems from **Offline First and Sync Conflicts**. Duplicate deliveries are harmless because an id already present is skipped. That is the trick from **Message Ordering and Deduplication on the Client**.

The cost is metadata. Every character carries an id and deleted characters stay as tombstones. Yjs and Automerge compact this well.

![Two columns compare OT with plain positions and a server and tricky transforms against CRDTs with ids and any order merges and extra metadata](../images/collaborative-editing-with-ot-vs-crdt/compare.png)

*OT needs a server and CRDTs need metadata.*

> **Golden Rule**
> 
> Golden Rule: Never send whole documents or raw positions for shared text. Use OT with a server or a CRDT so every replica converges.

---

## 5. Editor Bindings and Awareness and Undo

You rarely write the merge code yourself.

Yjs has bindings for ProseMirror and TipTap and CodeMirror and Monaco and Lexical. The binding turns editor transactions into CRDT updates and back.

```js
import * as Y from "yjs";
import { WebsocketProvider } from "y-websocket";
import { ySyncPlugin, yCursorPlugin, yUndoPlugin } from "y-prosemirror";

const ydoc = new Y.Doc();
const provider = new WebsocketProvider("wss://docs.example.in", "paper-42", ydoc);
const fragment = ydoc.getXmlFragment("body");

provider.awareness.setLocalStateField("user", { name: "Kanmani", color: "#FACC15" });

const plugins = [
  ySyncPlugin(fragment),
  yCursorPlugin(provider.awareness),
  yUndoPlugin(),
];
```

Cursors and selections travel on a separate awareness channel. They change often and should never enter document history. Undo must be per user so Ctrl Z only reverts your own edits. Persist the updates on the server and save snapshots so a new tab loads one compact state.

| Need | Pick |
|---|---|
| Classic docs with a server | OT through ShareDB or a hosted service |
| Offline first or local first | CRDT through Yjs or Automerge |
| Peer to peer with no server | CRDT over WebRTC |

---

## 6. A Real Story: The Question Paper That Lost Questions

A small edtech startup in Tenkasi in Tamil Nadu builds a shared editor where school teachers write exam papers together.

Frontend engineer Ilakkiya Marimuthu owned the editor. Karuppasamy Ponnusamy ran the socket service and Kanmani Sengottaiyan headed the maths department that used it.

> 💡 **Step by Step**
> 
> - Kanmani said questions typed by one teacher vanished when another saved.
> - Ilakkiya found the app saved the whole paper and the last save won.
> - She moved the editor to Yjs with the ProseMirror binding and small updates per keystroke.
> - Teachers then complained that Ctrl Z removed a colleague's question. A per user undo manager fixed it.
> - Karuppasamy saw cursor pings growing the stored history. Awareness moved to its own channel.

![Three bugs in the Tenkasi exam paper editor with the root cause and the fix for each](../images/collaborative-editing-with-ot-vs-crdt/story.png)

*Small updates and per user undo saved every question.*

---

## 7. Simulating OT and a CRDT in Node

This Node.js 18 script uses no packages and no timers.

```js
function applyInsert(text, op) {
  return text.slice(0, op.pos) + op.ch + text.slice(op.pos);
}

function show(label, a, b) {
  const verdict = a === b ? "same" : "differ";
  console.log(label.padEnd(30) + "A=" + a.padEnd(8) + "B=" + b.padEnd(8) + verdict);
}

console.log("Part 1: naive positions");
let a = "cat";
let b = "cat";
const alice = { user: "alice", pos: 1, ch: "h" };
const bob = { user: "bob", pos: 3, ch: "s" };
show("start", a, b);
a = applyInsert(a, alice);
b = applyInsert(b, bob);
show("local edits", a, b);
a = applyInsert(a, bob);
b = applyInsert(b, alice);
show("remote edits raw", a, b);

function transform(op, against) {
  const before = against.pos < op.pos || (against.pos === op.pos && against.user < op.user);
  return before ? { ...op, pos: op.pos + 1 } : op;
}

function runOT(title, start, opA, opB) {
  console.log("");
  console.log(title);
  let ra = start;
  let rb = start;
  show("start", ra, rb);
  ra = applyInsert(ra, opA);
  rb = applyInsert(rb, opB);
  show("local edits", ra, rb);
  const bForA = transform(opB, opA);
  const aForB = transform(opA, opB);
  console.log("  bob pos " + opB.pos + " becomes " + bForA.pos + " on A");
  console.log("  alice pos " + opA.pos + " becomes " + aForB.pos + " on B");
  ra = applyInsert(ra, bForA);
  rb = applyInsert(rb, aForB);
  show("remote edits transformed", ra, rb);
}

runOT("Part 2: OT different spots", "cat", alice, bob);
runOT("Part 2: OT same spot tie", "cat", { user: "alice", pos: 0, ch: "x" }, { user: "bob", pos: 0, ch: "y" });

function idKey(id) {
  return id.counter + id.user;
}

function greater(x, y) {
  if (x.counter !== y.counter) return x.counter > y.counter;
  return x.user > y.user;
}

function createReplica(user) {
  return { user, clock: 0, items: [] };
}

function integrate(rep, op) {
  if (op.type === "delete") {
    const item = rep.items.find((it) => idKey(it.id) === idKey(op.target));
    item.deleted = true;
    return;
  }
  rep.clock = Math.max(rep.clock, op.id.counter);
  let i = op.left === null ? 0 : rep.items.findIndex((it) => idKey(it.id) === idKey(op.left)) + 1;
  while (i < rep.items.length && greater(rep.items[i].id, op.id)) i++;
  rep.items.splice(i, 0, { id: op.id, ch: op.ch, deleted: false });
}

function localInsert(rep, leftKey, ch) {
  rep.clock += 1;
  const left = leftKey === null ? null : rep.items.find((it) => idKey(it.id) === leftKey).id;
  const op = { type: "insert", id: { counter: rep.clock, user: rep.user }, left, ch };
  integrate(rep, op);
  return op;
}

function localDelete(rep, key) {
  const op = { type: "delete", target: rep.items.find((it) => idKey(it.id) === key).id };
  integrate(rep, op);
  return op;
}

function textOf(rep) {
  return rep.items.filter((it) => !it.deleted).map((it) => it.ch).join("");
}

function showCRDT(label, ra, rb) {
  show(label, textOf(ra), textOf(rb));
}

console.log("");
console.log("Part 3: sequence CRDT");
const A = createReplica("a");
const B = createReplica("b");
const seed = [localInsert(A, null, "c")];
seed.push(localInsert(A, "1a", "a"));
seed.push(localInsert(A, "2a", "t"));
seed.forEach((op) => integrate(B, op));
showCRDT("start", A, B);
console.log("  ids " + A.items.map((it) => it.ch + "=" + idKey(it.id)).join(" "));

const a1 = localInsert(A, "1a", "h");
const b1 = localInsert(B, "3a", "s");
showCRDT("local edits", A, B);
console.log("  alice sends h id " + idKey(a1.id) + " after " + idKey(a1.left));
console.log("  bob sends s id " + idKey(b1.id) + " after " + idKey(b1.left));
integrate(A, b1);
integrate(B, a1);
showCRDT("merged in opposite orders", A, B);

const a2 = localInsert(A, null, "x");
const b2 = localInsert(B, null, "y");
showCRDT("both insert at start", A, B);
integrate(A, b2);
integrate(B, a2);
showCRDT("merged tie by id", A, B);

const b3 = localDelete(B, "2a");
integrate(A, b3);
showCRDT("bob deletes a", A, B);
const tombstones = A.items.filter((it) => it.deleted).length;
console.log("  items stored " + A.items.length + " visible " + textOf(A).length + " tombstones " + tombstones);
```

Save it as merge.mjs and run `node merge.mjs` to see this output.

```plaintext
Part 1: naive positions
start                         A=cat     B=cat     same
local edits                   A=chat    B=cats    differ
remote edits raw              A=chast   B=chats   differ

Part 2: OT different spots
start                         A=cat     B=cat     same
local edits                   A=chat    B=cats    differ
  bob pos 3 becomes 4 on A
  alice pos 1 becomes 1 on B
remote edits transformed      A=chats   B=chats   same

Part 2: OT same spot tie
start                         A=cat     B=cat     same
local edits                   A=xcat    B=ycat    differ
  bob pos 0 becomes 1 on A
  alice pos 0 becomes 0 on B
remote edits transformed      A=xycat   B=xycat   same

Part 3: sequence CRDT
start                         A=cat     B=cat     same
  ids c=1a a=2a t=3a
local edits                   A=chat    B=cats    differ
  alice sends h id 4a after 1a
  bob sends s id 4b after 3a
merged in opposite orders     A=chats   B=chats   same
both insert at start          A=xchats  B=ychats  differ
merged tie by id              A=yxchats B=yxchats same
bob deletes a                 A=yxchts  B=yxchts  same
  items stored 7 visible 6 tombstones 1
```

Raw positions ended as chast and chats. OT moved Bob's insert from 3 to 4 on Alice's side and settled the tie at position 0 the same way on both. The CRDT merged in opposite orders and still agreed. One delete left one tombstone behind.

---

## 8. Common Mistakes

These show up in many shared editors.

- **Last save wins.** A colleague's paragraph disappears without a warning.
- **Raw positions on the wire.** Text lands in the wrong place once edits cross.
- **Browser undo on shared text.** Ctrl Z deletes someone else's work.
- **Cursors inside document updates.** History grows with every mouse move.

---

## 9. Interview Questions

Expect these in Google Docs style design rounds.

| Question | Short Answer |
|---|---|
| Why not send the whole document? | The last save wins and concurrent keystrokes are lost. |
| What does an OT transform do? | It shifts a position when a concurrent edit landed before it. |
| Why can a CRDT skip the server? | Ids and neighbours make the merge the same in any order. |
| What does a CRDT cost? | Metadata per character and tombstones that libraries compact. |
| Where do cursors go? | On a separate awareness channel and never in history. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Whole document saves and raw positions both lose or misplace keystrokes.
- OT transforms concurrent operations and relies on a server for order.
- CRDTs give each character an id and merge in any order offline or peer to peer.
- Use Yjs or Automerge for CRDTs and ShareDB for OT with an editor binding.
- Keep awareness separate and make undo per user and persist snapshots.

The next lesson is **Real Time Notifications in the UI**.
