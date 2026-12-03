# Operational Transformation

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/operational-transformation

A small wholesale trading firm in Surat keeps its daily purchase notes in a shared online notepad. Ankit in the office and Bhavna at the warehouse often type into the same note at the same moment. The first version simply sent each keystroke with its position and applied it on the other screen.

One morning the note read Order 12 kg rice. Ankit typed basmati before rice while Bhavna deleted the 1 to make it 2 kg. Ankit's screen showed the correct line. Bhavna's screen showed basmati stuck inside the word rice because Ankit's insert landed one place too far after her deletion. Small errors like this crept into notes every day and copies on different screens slowly drifted apart.

The team adopted **operational transformation**. Every edit is now an operation with a position and a version number. A server puts all operations in one order and adjusts each one against edits that happened at the same time. Both screens always end with the same text and nobody's edit is lost or misplaced.

![Starting from the same line Ankit inserts basmati at position 12 and Bhavna deletes 1 at position 6 then Ankit applies Bhavna's delete raw and gets the correct result while Bhavna applies Ankit's insert raw at position 12 and gets a corrupted line where basmati lands inside the word rice](../images/operational-transformation/diverge.png)

*Applying raw positions makes copies drift apart*

This topic explains **operational transformation** or OT. You will learn why raw positions break and how a transform function fixes them. You will also learn the role of the central server and how clients buffer their own edits. Finally you will see where OT gets hard and how it compares with CRDTs in real products such as Google Docs.

---

## 1. The Problem OT Solves

Each editor applies its own edit instantly for a smooth feel. A remote edit arrives later and refers to positions in the text as its author saw it.

| Step | Ankit's Screen | Bhavna's Screen |
|---|---|---|
| Start | Order 12 kg rice | Same text |
| Local edit | Order 12 kg basmati rice | Order 2 kg rice after delete |
| Apply remote edit raw | Order 2 kg basmati rice | Order 2 kg rbasmati ice |

Both people did the right thing but the screens now disagree. The goal of OT is **convergence**. Every copy must end with the same text after all operations are applied. It also aims to keep each author's **intention** such as adding basmati just before the word rice.

> 💡 **Think of Seat Numbers in a Bus**
> 
> A conductor notes that a passenger wants seat 12 at the back. Before the ticket is printed another passenger at seat 6 gets off and everyone behind shifts forward one seat. Seat 12 is now the wrong seat.
> 
> A smart conductor adjusts the request. Since someone ahead left the passenger now needs seat 11 to sit in the same spot behind the same people.
> 
> **OT is that adjustment. An edit position is shifted by the inserts and deletes that happened before it so it still lands in the intended place.**

---

## 2. Operations

For plain text two basic operations are enough.

| Operation | Fields | Example |
|---|---|---|
| Insert | position and text | Insert basmati at 12 |
| Delete | position and length | Delete 1 at 6 |

Rich documents add more types such as format and split paragraph and move. Each new type needs transform rules with every other type. That is a big reason OT becomes complex for rich editors.

---

## 3. The Transform Function

The heart of OT is a function that takes two concurrent operations and returns an adjusted version of one so it can be applied after the other.

| Case | Rule |
|---|---|
| Insert after an earlier insert | Shift position right by the inserted length |
| Insert after an earlier delete | Shift position left by the deleted length |
| Insert before the other operation | Leave position unchanged |
| Delete overlapping another delete | Remove only the characters not already deleted |
| Two inserts at the same position | Break the tie with a rule such as lower user id first |

In the Surat example Ankit's insert at 12 comes after the deletion at position 6 of length 1. Transforming Ankit's insert shifts it to 11. Applied on Bhavna's screen it puts basmati exactly before rice as intended.

### 3.1 The Convergence Property

For two concurrent operations a and b a correct transform must satisfy one rule. Applying a then the transformed b must give the same result as applying b then the transformed a. This is called transformation property one or TP1. Systems with a central server only need TP1 which keeps things manageable.

---

## 4. The Central Server

Most practical OT systems use a server that decides one official order.

![Ankit sends insert basmati at 12 based on version 5 and Bhavna sends delete 1 char at 6 based on version 5 then the server makes Ankit's op version 6 and keeps Bhavna's delete at 6 because it comes before 12 and sends Ankit's insert shifted to 11 to Bhavna and the deletion as version 7 to Ankit so both screens now match](../images/operational-transformation/transform.png)

*The server orders operations and transforms late arrivals*

1. Each operation carries the document version its author last saw.
2. The server keeps the official history of operations.
3. When an operation arrives based on an older version the server transforms it against every operation added since.
4. The transformed operation gets the next version number and is saved.
5. The server broadcasts it to all other clients and acknowledges the author.

Because the server decides the order clients never have to agree among themselves. This model was described in the Jupiter system from Xerox PARC and is the basis of Google Docs and the earlier Google Wave.

---

## 5. The Client Side

Clients must handle their own unconfirmed edits.

![When the user types the edit is applied locally at once and becomes a pending op waiting for ack while new keystrokes go into a buffer and when a remote op arrives from the server it is transformed against the pending op and the buffer and then applied to the local document](../images/operational-transformation/client.png)

*Clients transform remote operations against their own unconfirmed edits*

- **Pending operation:** one batch sent to the server and waiting for acknowledgement.
- **Buffer:** keystrokes typed since that batch was sent.
- **Remote operation arrives:** transform it against the pending and buffered edits before applying it.
- **Ack arrives:** the buffer becomes the next pending batch and is sent.

### 5.1 Transforming Cursors

Cursors and selections are positions too. When a remote insert lands before a user's cursor the cursor must move right by the inserted length or the user would suddenly be typing in the wrong place. The same transform rules that shift operations also shift every cursor and selection on the screen.

Sending only one batch at a time keeps the client logic simple. The client always knows exactly which of its edits the server has seen. Most OT libraries such as ShareDB and ot.js follow this pattern.

---

## 6. Where OT Gets Hard

OT is proven but has well known pain points.

| Challenge | Why |
|---|---|
| Many operation types | Every pair of types needs a transform rule |
| Rich text and tables | Splits and merges and moves interact in tricky ways |
| Peer to peer without a server | Needs stronger properties such as TP2 that are very hard to get right |
| Undo | Undoing one user's edit after others have edited needs more transforms |
| Offline for a long time | A long buffer must be transformed against many server operations |

### 6.1 Undo in a Shared Document

Pressing undo should remove only your own last edit and not your colleague's. The app keeps your recent operations and creates their inverse such as a delete for your insert. That inverse is then transformed against everything others did since so it removes exactly your text even if it has moved. This selective undo is one of the trickiest parts of OT.

Several published OT algorithms were later found to have bugs in rare cases. This history is one reason newer tools often choose CRDTs. The **CRDTs (Conflict-Free Replicated Data Types)** topic covers that alternative.

---

## 7. OT and CRDTs Compared

Both approaches aim for the same result with different trade offs.

| Aspect | OT | CRDT |
|---|---|---|
| Positions | Numeric positions adjusted by transforms | Unique ids for every item |
| Ordering | Central server decides | Any order merges correctly |
| Offline and peer to peer | Hard | Natural |
| Memory | Small document state | Extra metadata per item |
| Maturity | Decades of use in big editors | Fast growing with Yjs and Automerge |
| Example | Google Docs | Many local first apps |

Choose OT when there is always a central server and the document model is fixed. Choose a CRDT when offline editing or peer to peer sync matters. The **Real-Time Collaboration** topic puts both in context.

---

## 8. Storage and History

An OT server naturally keeps a log of operations.

- **Operation log:** every transformed operation with its version number.
- **Snapshots:** the document text every few hundred versions for fast loading.
- **Catch up:** a reconnecting client asks for operations after its last known version.
- **History view:** any version can be rebuilt from a snapshot plus later operations.

The **Event Sourcing** topic explains this log first way of storing state.

---

## 9. A Worked Example

Here is the Surat notepad after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 25 staff editing around 300 notes.
> - **Before:** raw positions caused small corruptions daily and screens drifted apart.
> - **Library:** ShareDB style OT with a Node.js server.
> - **Versions:** every operation carries the version it was based on.
> - **Server:** transforms late operations against newer ones and saves them in a log.
> - **Client:** one pending batch and a buffer for new keystrokes.
> - **Snapshots:** every 200 versions.
> - **Example:** Ankit's insert at 12 transformed to 11 on Bhavna's screen so both read Order 2 kg basmati rice.
> - **Result:** zero drift between copies in three months and edits appear on other screens in about 120 ms.

| Measure | Raw Positions | Operational Transformation |
|---|---|---|
| Copies match after concurrent edits | Often not | Always |
| Misplaced characters | Daily | None |
| Edit visible to others | About 100 ms | About 120 ms |
| History | None | Every version |

---

## 10. Real World Examples

OT has powered major editors for years.

| Example | Use |
|---|---|
| Google Docs | OT with a central server for documents |
| Google Wave | Popularised OT for real time collaboration in 2009 |
| Jupiter at Xerox PARC | Early client server OT design from the 1990s |
| ShareDB | Open source OT database for JSON documents |
| Etherpad | Open source collaborative text editor using changesets |

---

## 11. Common Mistakes

These mistakes break convergence.

- **Applying raw positions:** copies drift apart.
- **No version on operations:** the server cannot tell what to transform against.
- **Several unacknowledged batches:** client logic becomes error prone.
- **No tie breaker for same position inserts:** different screens order text differently.
- **Writing transform rules by hand for many types:** rare bugs hide for months.
- **Peer to peer OT without TP2:** copies diverge in rare races.
- **No snapshots:** loading replays the whole history.

---

## 12. Questions Interviewers Ask

OT comes up in collaborative editor designs.

- **What problem does OT solve?** Concurrent edits referring to stale positions.
- **What is a transform function?** It adjusts one operation so it applies correctly after another.
- **What is convergence?** All copies end with the same document.
- **Why use a central server?** It sets one order so only TP1 is needed.
- **What do clients keep?** The batch waiting for an ack plus a buffer of new edits.
- **How are same position inserts ordered?** A fixed tie breaker such as user id.
- **Where is OT hard?** Rich types and undo and peer to peer.
- **OT or CRDT?** OT with a central server and CRDT for offline or peer to peer.

> **Golden Rule**
> 
> Give every operation a version and let one server order them. Transform each late operation against what happened since so every screen ends with the same text.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Concurrent edits use stale positions |
| Goal | Convergence and intention |
| Operations | Insert and delete with positions |
| Transform | Shift positions by earlier edits |
| Ties | Fixed rule such as user id |
| TP1 | Both orders give the same result |
| Server | Sets one official order |
| Versions | Each op says what it was based on |
| Client | Unacked batch plus a buffer |
| Hard parts | Rich types and undo and peer to peer |
| Storage | Operation log and snapshots |
| Used by | Google Docs and ShareDB |
