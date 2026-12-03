# Real-Time Collaboration

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/real-time-collaboration

A restaurant chain in Indore runs 40 outlets across Madhya Pradesh. Every Monday the outlet managers and the head chef edit a shared menu and price sheet. In the first version the app saved the whole document whenever someone clicked save.

Two managers often edited at the same time. The second save quietly replaced the first. One Monday the head chef added three new dishes while a manager in Ujjain fixed prices. The manager saved last and the new dishes vanished. Printed menus went out without them and customers asked for dishes that were not listed. People started calling each other before editing which defeated the point of a shared sheet.

The team rebuilt the editor for **real time collaboration**. Each keystroke now becomes a small operation sent to a collaboration server. The server merges operations from everyone in a consistent order and sends them back to all editors. Everyone sees each other's cursors and edits within a fraction of a second. Nothing is lost and nobody needs to call before editing.

![Editor A and editor B and editor C exchange operations with a collaboration server for document 88 which appends them to an operation log and saves a snapshot every 500 operations while cursors and presence are relayed but not stored](../images/real-time-collaboration/arch.png)

*A server merges small operations from all editors and stores them as a log*

This topic explains **real time collaboration**. You will learn why saving whole documents fails and how operations replace them. You will also learn how conflicting edits are merged and the difference between operational transformation and CRDTs. Finally you will see cursors and presence and history and offline editing and how tools such as Google Docs and Figma do it.

---

## 1. Why Saving Whole Documents Fails

Traditional apps load a document and save it back as a whole.

| Approach | What Happens with Two Editors |
|---|---|
| Last save wins | The later save silently erases the other person's work |
| Locking | Only one person can edit at a time |
| Version check | The second saver gets a conflict error and must redo work |
| Operations merged live | Both edits are kept and everyone sees them at once |

Locking and version checks avoid data loss but make collaboration painful. Real time collaboration keeps everyone editing freely and merges changes automatically. The **Optimistic vs Pessimistic Locking** topic covers the first two approaches.

> 💡 **Think of a Shared Shopping List on a Fridge**
> 
> A family keeps a shopping list on the fridge. One person adds milk at the top while another crosses out sugar at the bottom. Both changes simply happen on the same paper and nobody's edit is lost.
> 
> Now imagine each person copied the list to their own paper and later pinned their copy on top of the old one. Whoever pinned last would hide the other person's changes.
> 
> **Real time collaboration works like the single shared paper. Each small change is applied to the same document instead of replacing the whole thing.**

---

## 2. Operations Instead of Snapshots

Editors send small descriptions of what changed.

| Operation | Example |
|---|---|
| Insert | Insert Masala at position 0 |
| Delete | Delete 2 characters at position 12 |
| Format | Make characters 0 to 6 bold |
| Set field | Set price of item 7 to 180 |
| Move | Move row 4 above row 2 |

- **Small:** a few bytes instead of the whole document.
- **Ordered:** the server gives each operation a sequence number.
- **Applied locally first:** the editor shows the change instantly and sends it in the background.
- **Broadcast:** other editors apply the same operation to their copy.

### 2.1 Sending and Confirming

Each editor keeps a small queue of operations it has sent but the server has not yet confirmed. It sends one batch at a time and waits for the server to confirm before sending the next. Meanwhile new keystrokes go into a buffer. This keeps the protocol simple and gives the server one clear batch at a time from each editor.

Applying a change locally before the server confirms is called **optimistic UI**. It is why typing feels instant even on a slow network.

---

## 3. The Conflict Problem

Two people edit at the same moment. Their operations refer to positions in the document as each of them saw it.

![Meera and Imran both see the text Tea 50 then Meera inserts Masala at position 0 and Imran changes 50 to 60 at position 4 so the server transforms Imran's edit to position 11 after Meera's insert and sends Imran's edit at position 11 to Meera and Meera's insert at position 0 to Imran so both now see Masala Tea 60](../images/real-time-collaboration/conflict.png)

*Positions must be adjusted so both edits land in the right place*

If Imran's change were applied at position 4 after Meera's insert it would land inside the word Masala and corrupt the text. The position must be shifted by the length of Meera's insert. Getting every editor to the same final text despite such races is the core challenge. The two main families of solutions are **operational transformation** and **CRDTs**.

---

## 4. Operational Transformation

Operational transformation or OT adjusts each incoming operation against operations that happened concurrently.

- **Central server:** decides the official order of operations.
- **Transform function:** shifts positions so an operation still means what its author intended.
- **Client buffers:** each editor keeps its unconfirmed operations and transforms incoming ones against them.
- **Used by:** Google Docs and many classic collaborative editors.

OT works well with a central server and is proven at huge scale. Writing correct transform functions for rich documents is hard. The **Operational Transformation** topic explains the algorithm in depth.

---

## 5. CRDTs

Conflict free replicated data types or CRDTs take a different approach.

- **Unique ids for every character or item:** positions are described relative to ids and not numbers.
- **Merge rules built into the data type:** any two copies can merge in any order and reach the same result.
- **No central ordering needed:** works peer to peer and offline.
- **Libraries:** Yjs and Automerge are popular open source choices.

CRDTs are easier to make correct for offline and peer to peer use. They can use more memory because they keep metadata for every item. The **CRDTs (Conflict-Free Replicated Data Types)** topic covers them in detail.

---

## 6. Choosing an Approach

Not every feature needs the most powerful technique. Start from how people edit.

![A new collaborative feature asks whether it needs offline editing or peer to peer and if yes uses a CRDT such as Yjs or Automerge and if not asks whether it edits simple fields rather than long text and if yes uses last writer wins per field and otherwise uses operational transformation with a central server](../images/real-time-collaboration/choose.png)

*Pick the simplest model that fits the editing pattern*

| Approach | Strengths | Weaknesses |
|---|---|---|
| Latest value per field | Very simple for forms and spreadsheet cells | Concurrent edits to one field lose one value |
| Operational transformation | Proven for text with a central server | Complex transforms and needs the server online |
| CRDT | Offline and peer to peer friendly | More metadata and memory |

Figma uses a server based approach inspired by CRDTs where each property of an object is merged with last writer wins. That works well because designers usually edit different objects or properties. A price sheet can use the same idea per cell. Long text needs OT or a text CRDT.

---

## 7. Cursors and Presence

Seeing where others are working prevents collisions before they happen.

- **Cursor positions:** each editor sends its cursor and selection a few times a second.
- **Names and colours:** show who is where.
- **Not stored:** cursors are relayed but never saved in the document history.
- **Throttled:** send at most about 10 updates a second.
- **Transformed:** cursor positions shift when others insert text before them.

Some tools also show a soft lock. When someone is editing a cell or a shape others see a coloured border and avoid touching it. Nothing stops them but the hint prevents most clashes. This social signal often matters more than clever merging.

Cursor traffic often exceeds edit traffic so it should travel on a lighter path. The **Presence, Online Status and Typing Indicators** topic covers the same ideas for chat.

---

## 8. Storage and History

The document is stored as a log of operations plus regular snapshots.

- **Operation log:** every change in order with author and time.
- **Snapshots:** the full document every few hundred operations so loading is fast.
- **Load:** latest snapshot plus operations after it.
- **Version history:** rebuild any past version from snapshots and the log.
- **Compaction:** merge old operations to save space while keeping named versions.

This is the same idea as event sourcing where state is rebuilt from a sequence of events. The **Event Sourcing** topic explains the pattern.

---

## 9. Scaling Collaboration Servers

All editors of one document must reach the same server so it can order their operations.

- **Route by document id:** consistent hashing sends everyone editing document 88 to the same server.
- **Many documents per server:** one server can host thousands of small documents.
- **Failover:** if a server dies another loads the snapshot and log and editors reconnect.
- **Large audiences:** view only users can receive updates through a broadcast tier.
- **Offline edits:** queued on the device and merged on reconnect.

### 9.1 Permissions

Every operation must be checked against the editor's rights before it is applied. A viewer may receive operations but never send them. A commenter may add comments but not change text. The server enforces this because a modified client could send anything. Sharing links should carry their own permission level and expiry.

The **Consistent Hashing** topic explains how documents map to servers and move when servers change.

---

## 10. A Worked Example

Here is the Indore menu editor after the change.

> 💡 **Dry Run**
> 
> - **Users:** 40 outlet managers and 6 chefs editing about 120 documents.
> - **Before:** whole document saves. One Monday three new dishes vanished when a later save overwrote them.
> - **Text sections:** dish descriptions use Yjs so offline edits in the kitchen merge later.
> - **Price cells:** the newest value wins for each cell and the editor's name is shown on each change.
> - **Server:** documents routed by id to one of 3 collaboration servers.
> - **Storage:** operation log plus a snapshot every 500 operations.
> - **Cursors:** sent up to 10 times a second and never stored.
> - **History:** named versions every Monday at noon for printing.
> - **Result:** no lost edits in six months and edits appear on other screens in about 150 ms.

| Measure | Whole Document Saves | Real Time Collaboration |
|---|---|---|
| Lost edits | Several a month | None |
| Time to see others' changes | After refresh | About 150 ms |
| Editing at the same time | Risky | Normal |
| Version history | None | Every change |

---

## 11. Real World Examples

Collaboration tools use different techniques.

| Example | Approach |
|---|---|
| Google Docs | Operational transformation with central servers |
| Figma | Server ordered changes with per property last writer wins inspired by CRDTs |
| Notion | Block based documents with server synchronisation |
| Apple Notes and many local first apps | CRDT style merging across devices |
| VS Code Live Share | Shared editing sessions with a host |

---

## 12. Common Mistakes

These mistakes cause lost or corrupted edits.

- **Saving whole documents:** later saves erase earlier work.
- **Applying raw positions without transforming:** text gets scrambled.
- **Waiting for the server before showing edits:** typing feels laggy.
- **Storing cursors in history:** the log fills with noise.
- **Editors of one document on different servers:** no single order exists.
- **No snapshots:** loading replays the entire history.
- **Choosing CRDTs for simple forms:** extra complexity with no benefit.

---

## 13. Questions Interviewers Ask

Collaborative editing is a popular design question.

- **Why not save the whole document?** Concurrent saves overwrite each other.
- **What is sent instead?** Small operations such as insert and delete with positions.
- **Why do positions need adjusting?** Concurrent inserts shift where later text sits.
- **What is OT?** Transforming operations against concurrent ones with a central server.
- **What is a CRDT?** A data type whose copies always converge to the same result.
- **How do you route editors?** By document id to one collaboration server.
- **How do you store documents?** Operation log plus snapshots.
- **How are cursors handled?** Relayed and throttled but not stored.

> **Golden Rule**
> 
> Send small operations and apply them locally at once. Merge them with OT or a CRDT so every editor reaches the same document and keep history as a log with snapshots.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Whole saves overwrite each other |
| Operations | Small inserts and deletes and sets |
| Optimistic UI | Apply locally then send |
| Conflict | Concurrent positions shift |
| OT | Transform with a central order |
| CRDT | Copies converge without a central order |
| Simple fields | Last writer wins per field |
| Cursors | Relayed and not stored |
| Storage | Log plus snapshots |
| Routing | One server per document |
| History | Rebuild any version |
| Libraries | Yjs and Automerge |
