# CRDTs (Conflict-Free Replicated Data Types)

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/crdts

A family grocery app in Patna lets everyone in a household share one shopping cart. Many families use it from villages around Patna and Gaya where the internet comes and goes. A mother might add items on her phone in the kitchen while a son adds items on a tablet at the shop with no signal.

The first version stored the cart on the server and the last device to sync replaced the whole cart. When both devices had been offline one family's additions simply vanished. The son bought oil but not the rice his mother had added because her list was overwritten. Support tickets about missing items piled up every weekend.

The team rebuilt the cart as a **CRDT**. Each device can change its own copy while offline. When devices reconnect their copies merge automatically and always end up the same no matter who syncs first. Nothing is lost and no conflict screen ever appears.

![Starting from a cart with soap the phone adds rice while offline and the tablet adds oil while offline then their copies merge when both reconnect and every device shows soap and rice and oil](../images/crdts/merge.png)

*Each copy changes alone and merging always gives the same result*

This topic explains **CRDTs** or conflict free replicated data types. You will learn the properties that make a merge always safe and the two main styles of CRDT. You will also learn counters and registers and sets and text CRDTs with clear examples. Finally you will see the costs and the libraries and databases that use CRDTs today.

---

## 1. The Problem CRDTs Solve

When data is copied to many devices or regions each copy may change independently.

| Approach | What Happens |
|---|---|
| Last write wins for the whole object | Other changes are silently lost |
| Ask the user to resolve conflicts | Annoying and error prone |
| Lock before editing | Impossible while offline |
| CRDT | Copies merge automatically to the same state |

CRDTs give **strong eventual consistency**. Any two replicas that have received the same set of updates are in the same state. No coordination and no central server are required. The **Strong vs Eventual Consistency** topic explains the weaker general idea.

> 💡 **Think of a Family Wedding Guest List**
> 
> Two aunts in different towns each keep a copy of the wedding guest list. One adds three cousins from her side and the other adds two neighbours. Later they compare notes.
> 
> They simply combine both lists. It does not matter who reads her list first or whether they compare twice. The combined list always has everyone. Nobody needs to decide which aunt was right.
> 
> **A CRDT is data designed like that guest list. Combining copies in any order and any number of times always gives the same answer.**

---

## 2. Why Merges Always Work

The merge function of a CRDT has three mathematical properties.

| Property | Meaning | Guest List Example |
|---|---|---|
| Commutative | Order does not matter | List A plus list B equals list B plus list A |
| Associative | Grouping does not matter | Merging three lists in any grouping gives the same result |
| Idempotent | Repeating does not matter | Merging the same list twice changes nothing |

Together these mean replicas can exchange updates in any order with duplicates and delays and still agree. Networks reorder and duplicate messages all the time so these properties are exactly what is needed.

---

## 3. Two Styles of CRDT

CRDTs differ in what replicas send to each other.

| Style | What Is Sent | Requirement |
|---|---|---|
| State based | The whole state or a delta of it | Merge must be commutative and associative and idempotent |
| Operation based | Each operation such as add rice | Delivery must be exactly once and in causal order |

### 3.1 How Sync Happens

In the grocery app each device keeps its CRDT copy on the phone. When signal returns the device sends its changes to a small relay server and fetches changes from other devices in the household. The relay only forwards and stores data. It never needs to understand or resolve conflicts because the CRDT merge does that on every device.

State based CRDTs are simple and tolerate lost or repeated messages but can send a lot of data. Operation based CRDTs send small messages but need a reliable delivery layer. **Delta state CRDTs** combine the two by sending only the changed part of the state.

---

## 4. Counters

Counters are the simplest CRDTs and show the core trick.

![A table shows the Patna copy with 7 in the Patna slot and 3 in the Gaya slot for a total of 10 and the Gaya copy with 5 and 4 for a total of 9 and after merge taking the max of each slot gives 7 and 4 for a total of 11](../images/crdts/gcounter.png)

*A G-Counter merges by taking the larger value in each replica slot*

- **G-Counter:** each replica has its own slot and only increases its own slot. The total is the sum of all slots. Merge takes the maximum of each slot.
- **Why maximum:** a replica's own slot only grows so the larger value is always the newer one.
- **PN-Counter:** two G-Counters for increments and decrements. The value is increments minus decrements.

Simply adding totals would double count when the same update arrives twice. Taking the maximum per slot avoids that. The **Distributed Counters** topic uses these counters for multi region likes and views.

---

## 5. Registers

A register holds a single value such as a name or a price.

| Type | Rule | Trade Off |
|---|---|---|
| LWW register | Keep the value with the latest timestamp | Concurrent writes lose one value |
| MV register | Keep all concurrent values | The app must choose or show both |

LWW stands for last writer wins. It needs timestamps that compare reliably across devices. Many systems use hybrid logical clocks or a replica id as a tie breaker. The **Vector Clocks** and **Clock Skew** topics explain logical time and why device clocks drift.

---

## 6. Sets

The grocery cart is a collection of unique items. Sets show why careful design matters.

| Type | How It Works | Limit |
|---|---|---|
| G-Set | Items can only be added | No removal |
| 2P-Set | An add set and a remove set | A removed item can never be added again |
| OR-Set | Each add gets a unique tag and remove deletes the tags it has seen | Extra tags take memory |

Think of what each type does when the mother removes rice and the son adds rice at the same moment offline. A G-Set cannot remove at all. A 2P-Set would keep rice removed forever because the remove set wins. Only the OR-Set gives the result most families would expect.

The **OR-Set** or observed remove set is the most useful. If the mother removes rice while the son adds rice again offline the new add has a fresh tag that the removal never saw. After merging rice is in the cart which matches what the son intended. This is called **add wins** behaviour.

---

## 7. Maps and Documents

Real apps nest CRDTs inside each other.

![CRDT building blocks include counters such as G-Counter and PN-Counter and registers such as LWW and MV register and sets such as G-Set and 2P-Set and OR-Set and maps with a CRDT in every key and sequences for text and lists such as RGA and YATA](../images/crdts/types.png)

*Basic CRDTs combine into maps and documents*

- **Map of CRDTs:** each key holds its own CRDT such as a register or a counter.
- **JSON documents:** Automerge models a whole JSON document this way.
- **Field level merging:** two people editing different fields never conflict.
- **Same field edits:** resolved by the field's own rule such as last writer wins.

---

## 8. Text and Lists

Collaborative text is the hardest data to merge.

- **Unique id for every character:** made from a replica id and a counter.
- **Insert after an id:** a new character records which character it follows instead of a numeric position.
- **Deletes leave tombstones:** the character is hidden but its id stays so later inserts can still refer to it.
- **Ordering rule:** concurrent inserts after the same character are ordered by id so every replica agrees.

Interleaving is a known problem. If two people type whole words at the same place at the same time a naive text CRDT can mix their letters together. Newer algorithms order each person's run of characters together so words stay intact. This is one reason to use a mature library.

Algorithms such as RGA and YATA and Logoot follow this idea. Yjs uses a YATA based design and Automerge uses an RGA style list. The **Operational Transformation** topic shows the other main way to solve the same problem.

---

## 9. Costs and Trade Offs

CRDTs are not free.

| Cost | Why | Mitigation |
|---|---|---|
| Metadata | Ids and tags and tombstones for every item | Compact encodings in modern libraries |
| Tombstones grow | Deleted items stay forever by default | Garbage collection when all replicas agree |
| Surprising merges | Add wins or last writer wins may not match user intent | Pick the rule per field carefully |
| Invariants | Cannot enforce rules such as stock never below zero | Use coordination for those parts |

The last point is important. A CRDT cannot stop two offline devices from both selling the last item. Business rules that need a global check still need a single authority or a lock. The **Distributed Locking** topic covers that.

---

## 10. Where CRDTs Are Used

CRDTs now appear in libraries and databases and design tools.

| Example | Use |
|---|---|
| Yjs | Open source library for collaborative editors |
| Automerge | JSON CRDT library for local first apps |
| Riak | Database with built in counters and sets and maps |
| Redis Enterprise | CRDT based replication with writes in every region |
| Azure Cosmos DB | Offers conflict free merging options for multi region writes |
| Figma | Server based sync inspired by CRDT ideas |

CRDTs fit apps that must work offline and sync later such as notes and checklists and carts. They also fit databases that accept writes in many regions at once. The **Multi-Region Databases** topic explains why multi region writes need such merging.

---

## 11. A Worked Example

Here is the Patna grocery app after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 1.2 lakh households and around 3 devices per household.
> - **Before:** whole cart overwritten on sync. Missing item complaints every weekend.
> - **Cart:** an OR-Set of items so adds win over concurrent removes.
> - **Quantities:** a PN-Counter per item so two people adding one packet each gives two.
> - **Notes on items:** an LWW register per note.
> - **Library:** Automerge on phones with sync through a small relay server.
> - **Example:** phone adds rice and tablet adds oil while offline and both carts show soap and rice and oil after sync.
> - **Cleanup:** tombstones removed after checkout when all devices have synced.
> - **Result:** missing item complaints fell from about 300 a week to almost none.

| Measure | Last Sync Wins | CRDT Cart |
|---|---|---|
| Items lost after offline edits | Common | None |
| Conflict screens shown | Not handled | Never needed |
| Works without signal | Partly | Fully |
| Missing item complaints a week | About 300 | Almost none |

---

## 12. Common Mistakes

These mistakes make CRDT based systems behave strangely.

- **Adding totals instead of taking per replica maximums:** repeated updates are counted twice.
- **Using a 2P-Set when items can be added back:** removed items can never come back.
- **Trusting device clocks for LWW:** a phone with a wrong clock always wins.
- **Never collecting tombstones:** documents grow forever.
- **Expecting CRDTs to enforce stock limits:** overselling still happens.
- **Writing CRDTs from scratch:** subtle bugs in ordering and merging.
- **One rule for every field:** some fields need add wins and others need last writer wins.

---

## 13. Questions Interviewers Ask

CRDTs come up in offline sync and multi region design.

- **What is a CRDT?** A data type whose replicas always converge after receiving the same updates.
- **Which properties make merges safe?** Commutative and associative and idempotent.
- **State based or operation based?** State tolerates lost messages and operations need reliable causal delivery.
- **How does a G-Counter merge?** Maximum of each replica's slot then sum.
- **What is an OR-Set?** A set where adds get unique tags so adds win over concurrent removes.
- **How do text CRDTs work?** Unique ids per character and inserts relative to ids.
- **What are tombstones?** Markers for deleted items kept for correct merging.
- **When should you not use CRDTs?** When a global rule such as stock limits must be enforced.

> **Golden Rule**
> 
> Design data so copies can change alone and merge in any order. Choose counters and sets and registers to match what users expect and keep global rules under coordination.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| CRDT | Replicas always converge |
| Consistency | Strong eventual consistency |
| Merge rules | Commutative and associative and idempotent |
| State based | Send state or deltas |
| Operation based | Send ops with causal delivery |
| G-Counter | Max per slot then sum |
| PN-Counter | Increments minus decrements |
| LWW register | Latest timestamp wins |
| OR-Set | Tagged adds and add wins |
| Text | Ids per character and tombstones |
| Costs | Metadata and tombstones |
| Libraries | Yjs and Automerge |
