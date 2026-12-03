# Design Google Docs

*High Level Design Interview Practice › Real-Time Communication*

Difficulty: **Hard** · Asked: **High** · Companies: Google, Microsoft, Notion · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-google-docs

## 1. Problem Statement

Design the real-time collaborative document editor behind something like Google Docs, where several people can open the same document and type at the same time, each seeing everyone else's changes appear live, and all of them ending up with the exact same final text no matter what order their keystrokes actually happened to arrive in. This is a genuinely different kind of problem from the messaging systems covered elsewhere in this category. WhatsApp and Slack move a message from one person to a group, and that message never has to be reconciled against another message, it just gets delivered. Google Docs has to reconcile two people's edits to the very same sentence, sometimes to the very same character, and still land on one document that both of them agree is correct.The centerpiece of this design is an algorithm called Operational Transformation, which is the actual technique the real Google Docs was built on. Everything else in this document, the architecture, the sharding, the consistency model, exists to support that one algorithm running correctly and fast.

---

## 2. Functional Requirements

Multiple users need to be able to edit the same document concurrently and see each other's edits appear in real time. Every user's cursor and selection position should be visible to everyone else currently in the document. A user who was editing offline should be able to reconnect and have their local changes merged cleanly into whatever happened while they were away. The system should keep a version history a user can browse and restore from. Access to a document should be controllable at three levels: view only, comment, and full edit.

---

## 3. Non-Functional Requirements

The five qualities that matter most here look almost like the mirror image of a chat system's priorities.

![Strong convergent consistency, low local-echo latency, per-document availability, durability, and offline tolerance](../images/design-google-docs/1785229400151-883548894.png)

Consistency is the one that flips hardest compared to a chat app: every single client absolutely must converge on the exact same document content, byte for byte, there is no such thing as an acceptable minor discrepancy the way there was with comment ordering in a live chat. At the same time, your own typing has to feel instantaneous, which means the client applies your own keystrokes to its local view before the server has even acknowledged them, and only reconciles afterward if a transform changes anything. Availability here is scoped per document rather than platform-wide, since one document's owning server crashing should never be able to affect a completely unrelated document. And offline tolerance matters because someone genuinely will lose their connection mid-sentence and expect their work to still be there when they reconnect.

---

## 4. Clarifying Questions

- Is Operational Transformation the expected approach, or is a CRDT-based design also on the table for this conversation?
- How many simultaneous editors does a single document realistically need to support, a handful of colleagues or hundreds of people on one shared public document?
- Does the system need to support rich formatting and embedded objects, or is plain text with basic formatting enough for this design?
- How far back does version history need to go, and does every keystroke need its own restorable version or only periodic checkpoints?
- Is real-time voice or video presence alongside the document in scope, or purely text and cursors?

---

## 5. Assumptions & Constraints

This design uses Operational Transformation rather than a CRDT, since OT keeps the per-operation metadata small and matches how the real product was originally built, at the cost of needing a central server per document to establish a global order, a trade-off examined in depth in section 24. Documents are assumed to be plain rich text with basic formatting, complex embedded objects like spreadsheets or drawings are out of scope. A typical document has a small number of concurrent editors, a handful to a few dozen, rather than thousands, though the design calls out explicitly what breaks if that assumption is wrong. Version history is checkpoint-based rather than a fully restorable state after every single keystroke.

---

## 6. Capacity Estimation

Say the platform stores a hundred million documents in total, the overwhelming majority of them sitting untouched at any given moment. Of those, only a few hundred thousand are being actively edited at once across the whole platform. The number that actually matters for this design is not the total document count, it is the concurrency on any one document: a typical actively edited document has a handful of simultaneous editors, rarely more than a few dozen, generating something on the order of ten operations per second between them. That is a tiny number compared to the million-viewer fan-out problem a live chat system faces, and it is exactly why this design can afford a single owning server per document rather than needing to shard a single document's traffic the way a viral livestream needs to shard its viewers.

![A hundred million stored documents, a few hundred thousand actively edited at once, typically a handful of concurrent editors per document, and roughly ten operations per second on a busy one](../images/design-google-docs/1785229401841-785136508.png)

---

## 7. High-Level Architecture

Every document has exactly one OT server instance that owns it for as long as it is being actively edited, and every operation for that document, from every connected client, is routed to that same instance. This single-owner-per-document model is the load-bearing architectural decision in this whole design, because Operational Transformation only works if there is one place establishing a single, agreed-upon order for every operation on a document. A client opens a document over a WebSocket, the router hashes the document id to find its owning instance, and every operation the client sends from then on goes to that same server. The owning server transforms incoming operations against anything that happened concurrently, assigns each one a new revision number, appends it to a durable operation log, and broadcasts the transformed operation to every other connected client. Cursor and presence updates travel a separate, lighter path, since they can tolerate being lossy in a way document edits never can.

![Clients route through a document router to the single OT server owning their document; that server persists operations and snapshots, broadcasts transformed edits back to every client, and a separate presence service carries best-effort cursor updates](../images/design-google-docs/1785229403474-4029056.png)

### 7.1 Operational Transformation in Action

The transform step is the actual heart of the system, and it is worth seeing with real numbers rather than only in the abstract. Say the document is "Hello World" and both Alice and Bob are editing from revision 0. Alice inserts "Beautiful " at position 6, meaning right before "World". Bob, at the exact same moment, inserts "!" at position 11, the very end of the original string. The server receives Alice's operation first, applies it, and the document becomes "Hello Beautiful World", now at revision 1. When Bob's operation arrives, it was generated against revision 0 and cannot simply be applied as-is, position 11 in the original string is now the middle of the word "Beautiful". The server transforms Bob's operation against Alice's: since Alice's insertion happened at position 6, which is at or before Bob's original position of 11, Bob's position shifts right by the length of Alice's insertion, 10 characters, landing at position 21, which is exactly the new end of the string. Applying Bob's transformed operation gives "Hello Beautiful World!", and once that transformed operation is broadcast back to both Alice and Bob, they both converge on that exact same final text.

![Alice and Bob both start from revision 0; the server applies Alice's insert first, then transforms Bob's insert position by the length of Alice's inserted text before applying it, so both clients converge on the same final document](../images/design-google-docs/1785229405226-634466937.png)

### 7.2 Single-Owner Routing

Because a document's operations must be serialized through one place, routing is sticky by document id rather than balanced round-robin the way a stateless API would be. Every operation for document D, from every client editing it, lands on the exact same OT server instance for the entire duration that document is being actively edited.

![A consistent hash of the document id always routes to the same owning instance for that document, while a different document is independently owned by a different instance](../images/design-google-docs/1785229406795-291864742.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| OT Server | Owns one document at a time, transforms and orders its operations, broadcasts results | Someone has to be the single source of truth for a document's operation order | Scales by adding instances for new documents, not by splitting one document across instances |
| Document Router | Routes every operation for a document to its one owning instance | Operational Transformation requires a single serialization point per document | Sticky by document id, unlike stateless round-robin routing elsewhere |
| Operation Log | Append-only durable record of every committed operation, in order | Lets a crashed owner's state be reconstructed exactly by replay | Partitioned by document id |
| Snapshot Store | Periodic full-content checkpoints of a document | Bounds how much of the operation log ever needs replaying to reconstruct state | Triggered on a revision-count interval per document |
| Presence Service | Broadcasts cursor and selection positions between connected clients | Cursor updates are far more frequent and far less critical than document edits | Best-effort, can drop and resend without correctness concerns |
| Document Metadata API | Handles document creation, permissions, and version history browsing | A stateless, ordinary REST surface for everything that is not a live edit | Scales like any other stateless service |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /documents/:documentId/edit | WebSocket | Submit local operations and receive transformed remote operations for this document |
| /documents/:documentId | GET | Fetch document metadata and the current permission level for the requesting user |
| /documents/:documentId/history | GET | List saved checkpoint versions available to restore |
| /documents/:documentId/permissions | PUT | Update a collaborator's access level, view, comment, or edit |

Every operation submitted over the WebSocket carries the revision number the client last knew about, which is exactly what lets the OT server decide whether that operation needs to be transformed against anything that committed after it.

---

## 10. Database Design

![Document, Operation, Snapshot, Permission, and User, with Operation carrying the revision number that anchors the whole transform algorithm](../images/design-google-docs/1785229408536-287882999.png)

The Operation table is append-only, mirroring the operation log directly, and the Snapshot table exists purely as a performance optimization so a freshly opened document does not need to replay its entire history from the very first keystroke ever typed.

---

## 11. Data Modeling Decisions

This is an event-sourced model: the operation log is the true, authoritative history of a document, and the current document content is a derived value, reconstructable at any point by replaying operations from the nearest snapshot forward. That is precisely what makes an OT server's failover recoverable in section 20, and it is also what version history in section 8 is built directly on top of, since a "version" is nothing more than a snapshot at a particular revision number.

---

## 12. High-Level Data Flow

### 12.1 Edit Submission Flow

![Alice submits an operation, the server applies and advances the revision, acknowledges Alice, and broadcasts the same operation to Bob](../images/design-google-docs/1785229410207-992028951.png)

### 12.2 Reconnect and Catch-Up Flow

![A reconnecting client tells the server its last known revision, and the server replays every operation committed since then before the client resumes sending new edits](../images/design-google-docs/1785229411675-273997062.png)

---

## 13. Detailed Workflows

The happy path is exactly the worked example from section 7.1: two concurrent inserts, transformed against each other, converging on one final document. The workflow worth walking through separately is what happens to a client that was offline. Suppose that client's last known revision is 5, but the document is now at revision 40 because other people kept editing while it was disconnected. On reconnect, the client does not resend its own already-applied local state as new operations, it sends only whatever it typed while offline, tagged against revision 5, and the server transforms those against everything from revision 6 through 40 before applying them, exactly the same transform machinery used for two clients editing a fraction of a second apart, just applied across a much larger gap.

---

## 14. Caching Strategy

![Opening an already-active document attaches directly to its in-memory state; opening a dormant one loads the latest snapshot and replays only the operations since it](../images/design-google-docs/1785229413593-168431588.png)

The real cache here is not a separate caching layer, it is the OT server's own in-memory representation of whichever documents it currently owns and are being actively edited. A document nobody has touched in an hour is not sitting in memory anywhere, it is reconstructed on demand the moment someone opens it again.

---

## 15. Message Queues & Async Processing

![The OT server writes accepted operations to persistence asynchronously and triggers snapshot generation on its own schedule, neither of which blocks the live broadcast to connected clients](../images/design-google-docs/1785229415200-540194977.png)

Persisting an operation durably and broadcasting it to other clients are decoupled on purpose: a client should see another editor's change the instant it is transformed, without waiting on a disk write to confirm first, as long as the write-behind queue itself is durable enough that an acknowledged operation is never actually lost.

---

## 16. Load Balancing Strategy

![A client opening a document is routed by an edge load balancer to a document router, which sends every operation for that document to its one sticky owning instance](../images/design-google-docs/1785229417997-742315903.png)

This is a deliberately different shape than balancing stateless HTTP traffic. There is no "any healthy instance will do" here, because only one instance is allowed to be authoritative for a given document's operation order at any moment.

---

## 17. Scaling Strategy

![New OT server instances absorb newly opened documents; an existing document's ownership never moves mid-session, since moving it would require pausing edits to transfer state safely](../images/design-google-docs/1785229419810-333668873.png)

Scaling this system is really about scaling the number of documents that can be actively owned across the fleet at once, not about scaling any single document's throughput, since a single document's edit volume is small by the numbers in section 6. The one case this does not comfortably cover, a single document with an enormous number of simultaneous editors, is called out directly as a bottleneck in section 23.

---

## 18. Database Scaling

![An ordinary document is fully owned and served by one instance; even an unusually large, heavily co-edited document still has exactly one owner, since operations cannot be split across two owners without breaking the single serialization guarantee](../images/design-google-docs/1785229421564-856971525.png)

This is the opposite of how a live chat system handles its hottest stream. A viral livestream can split its viewers across many gateway shards because delivering a comment to a viewer does not require coordinating with every other viewer. An edit to a document cannot be split that way, because every edit has to be ordered against every other edit to the same document, which is precisely why this is called out as a real, structural bottleneck rather than something scaling fixes.

---

## 19. Consistency & Availability

![Document content is strongly consistent, every client must converge to identical bytes; cursor and presence positions are best-effort, since a moment of staleness there causes no real harm](../images/design-google-docs/1785229423096-522638684.png)

This is the sharpest contrast with the rest of this HLD category. A chat message being slightly out of order is invisible to users. Two collaborators' documents silently diverging is not invisible, it is a broken product, someone's work either duplicating or disappearing. That is exactly why this design accepts a single point of coordination per document as the cost of the one guarantee that cannot be relaxed.

---

## 20. Reliability & Fault Tolerance

![When a document's owning instance crashes, the router elects a new owner, which reconstructs the document by loading the latest snapshot and replaying the operation log since it, before clients resume editing](../images/design-google-docs/1785396014486-585150155.png)

This recovery procedure is the direct payoff of treating the operation log as the authoritative source of truth in section 11. Nothing about a document's state lives only in one server's memory in a way that a snapshot and log replay cannot rebuild.

---

## 21. Security Considerations

![A user without at least view access is denied outright; a view-only or comment-only user can connect and watch live edits but has any operation they submit rejected; a full editor can both watch and submit](../images/design-google-docs/1785229426808-206796058.png)

Permission checks happen both when a client first opens a document and on every individual operation it submits afterward, since a user's access level can be downgraded by someone else while they are still connected, and that change needs to take effect immediately rather than only on the next reconnect.

---

## 22. Monitoring & Observability

The metric that matters most here is operation transform latency, the time from a client submitting an operation to receiving its acknowledgment, since that number creeping up is the first sign an OT server instance is overloaded with too many actively owned documents. Alongside it: operation log write lag, snapshot generation lag per document, and failover recovery time, since a slow replay directly extends how long a document is unreachable after its owner crashes.

---

## 23. Bottlenecks & Single Points of Failure

![A single document owner is an unavoidable serialization point for that document; a mega document with hundreds of simultaneous editors can overload one owner; and infrequent snapshots make failover replay slower than it needs to be](../images/design-google-docs/1785229428576-718552725.png)

The mega-document case is the one true structural limitation of this design, and it is worth naming honestly rather than papering over: if a single document genuinely needs hundreds or thousands of simultaneous editors, plain per-document OT on one owning instance stops being enough, and the system would need to either batch and coalesce operations more aggressively before they reach the owner, or move toward a CRDT-based model that does not require one serialization point at all.

---

## 24. Trade-Offs

![Operational Transformation needs a central server to establish ordering but keeps per-operation metadata small; a CRDT needs no central server at all but carries heavier per-character metadata](../images/design-google-docs/1785229430204-229922858.png)

Operational Transformation is the right choice here because it matches the concurrency levels from section 6, a handful of editors per document, where a single owning server is a perfectly reasonable coordination point and the metadata overhead per operation stays small. A CRDT-based design would remove the single-owner bottleneck entirely, letting clients merge edits peer to peer without any central authority, which matters far more for a fully offline-first or massively multi-editor product, at the cost of every character or block needing its own persistent identity and tombstone metadata that never fully goes away, a real storage and complexity cost that is hard to justify at this system's actual scale.

---

## 25. Cost Optimization

The overwhelming majority of stored documents are not being actively edited at any given moment, from section 6 only a few hundred thousand out of a hundred million are, so keeping an OT server instance's memory footprint tied only to documents someone currently has open, and evicting a document's in-memory state shortly after the last client disconnects, keeps compute cost proportional to actual activity rather than total storage. Snapshot frequency is itself a cost lever: snapshotting too often wastes storage on redundant checkpoints, too rarely makes every reconstruction and failover slower, and the right interval is tuned against how expensive replay actually turns out to be in practice.

---

## 26. Edge Cases

- Two users insert text at the literal same position at the same moment, which the transform algorithm resolves with a consistent tie-breaking rule, such as ordering by client id, so both clients still converge identically.
- A client pastes a very large block of text as a single operation, which the transform algorithm has to treat as one atomic insert rather than many tiny ones, to avoid an explosion of per-character operations.
- A user issues an undo immediately after someone else's concurrent edit landed, requiring the undo to be transformed against that intervening edit rather than blindly reverting to stale state.
- A client reconnects after being offline long enough that the document has been snapshotted several times since, requiring the catch-up flow to still work correctly starting from an old revision number.

---

## 27. Production Considerations

Deploying a new version of the OT server needs a drain-and-handoff strategy rather than an abrupt restart, since an instance being redeployed is actively holding live document state for every document it currently owns; ownership needs to transfer cleanly to another instance, with clients briefly reconnecting, rather than the in-flight document state simply being dropped. The transform algorithm itself deserves an especially thorough test suite of concurrent-edit scenarios before any change ships, since a subtle bug there causes silent document divergence rather than a loud, easily caught error.

---

## 28. Future Improvements

Migrating toward a CRDT-based model would directly remove the single-owner bottleneck discussed in section 23, at the cost of the metadata overhead discussed in section 24, and would be the natural next step if the product needed to support genuinely massive simultaneous editing on one document. Richer real-time presence, such as showing what paragraph each collaborator is currently reading rather than only where their cursor sits, is a comparatively low-risk addition once the core transform pipeline is solid. Fine-grained, comment-thread-level permissions, separate from document-level view or edit access, would round out the access control model.

---

## 29. Follow-Up Questions

- How would you redesign this around a CRDT instead of Operational Transformation, and what would actually get simpler versus harder?
- How would you support a single document with thousands of simultaneous editors without a single owning server becoming the bottleneck?
- How would undo and redo need to change if the document supported rich, nested formatting rather than plain text?

---

## 30. Final Architecture Diagram

![The complete system: clients route through a sticky document router to the single OT server owning their document, which persists operations and snapshots and broadcasts transformed edits, alongside an independent presence path and a stateless metadata API, all watched by monitoring](../images/design-google-docs/1785229431896-940182506.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the transform step itself, the exact piece of logic the whole system exists to run correctly, exactly as you would actually copy, compile and run it, demonstrating Alice and Bob's concurrent inserts from section 7.1 converging on the exact same final document.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OTServer server = new OTServer(); // starts at revision 0 with document "Hello World"
        System.out.println("Starting document: " + server.getDocument());

        // Alice inserts "Beautiful " at position 6, generated against revision 0.
        Operation aliceOp = new Operation(Operation.Type.INSERT, 6, "Beautiful ", 0);
        Operation aliceTransformed = server.applyOperation(aliceOp); // nothing committed yet, so no transform needed
        System.out.println("After Alice's insert: " + server.getDocument());
        System.out.println("Alice's operation landed at position: " + aliceTransformed.getPosition());

        // Bob concurrently inserts "!" at position 11, also generated against revision 0,
        // before he has seen Alice's change.
        Operation bobOp = new Operation(Operation.Type.INSERT, 11, "!", 0);
        Operation bobTransformed = server.applyOperation(bobOp); // transformed against Alice's already-committed insert
        System.out.println("After Bob's insert: " + server.getDocument());
        System.out.println("Bob's operation was transformed to position: " + bobTransformed.getPosition());

        System.out.println("Final revision: " + server.getCurrentRevision());
        System.out.println("Both clients converge on: " + server.getDocument());
    }
}

// One atomic edit: an insertion or a deletion at a position, anchored to a revision.
class Operation {
    enum Type { INSERT, DELETE }

    private final Type type;              // insert or delete
    private final int position;             // where in the document this applies
    private final String text;                // the inserted text, or the text being deleted
    private final int baseRevision;              // the revision this operation was generated against

    public Operation(Type type, int position, String text, int baseRevision) {
        this.type = type;                 // store the operation kind
        this.position = position;           // store the target position
        this.text = text;                     // store the text payload
        this.baseRevision = baseRevision;       // store which revision this was generated against
    }

    public Type getType() { return type; }                     // type getter
    public int getPosition() { return position; }                 // position getter
    public String getText() { return text; }                        // text getter
    public int getBaseRevision() { return baseRevision; }               // base revision getter
}

// Transforms one operation against another that was already committed first,
// so applying the transformed operation on top of the already-updated document
// produces the same final result every client will converge on.
class OperationalTransform {

    // Transforms incoming (not yet applied) against already (already committed).
    public static Operation transform(Operation incoming, Operation already) {
        if (incoming.getType() == Operation.Type.INSERT && already.getType() == Operation.Type.INSERT) {
            return transformInsertInsert(incoming, already); // both are inserts
        }
        if (incoming.getType() == Operation.Type.INSERT && already.getType() == Operation.Type.DELETE) {
            return transformInsertDelete(incoming, already); // incoming inserts, already deleted
        }
        if (incoming.getType() == Operation.Type.DELETE && already.getType() == Operation.Type.INSERT) {
            return transformDeleteInsert(incoming, already); // incoming deletes, already inserted
        }
        return transformDeleteDelete(incoming, already); // both are deletes
    }

    private static Operation transformInsertInsert(Operation incoming, Operation already) {
        // If the already-applied insert happened at or before incoming's position,
        // incoming's position shifts right by the length of what was inserted.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + already.getText().length(); // shift past the already-inserted text
            return new Operation(Operation.Type.INSERT, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // already's insert happened after incoming's position, no shift needed
    }

    private static Operation transformInsertDelete(Operation incoming, Operation already) {
        // A deletion before incoming's position shrinks the document, shifting incoming left.
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - already.getText().length(); // shrink by the deleted length
            return new Operation(Operation.Type.INSERT, Math.max(shifted, already.getPosition()), incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the deletion happened after incoming's position, no shift needed
    }

    private static Operation transformDeleteInsert(Operation incoming, Operation already) {
        // An insert before incoming's delete position shifts the delete right to still target the same text.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + already.getText().length(); // shift past the newly inserted text
            return new Operation(Operation.Type.DELETE, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the insert happened after incoming's delete position, no shift needed
    }

    private static Operation transformDeleteDelete(Operation incoming, Operation already) {
        // If both deletes target the same text, the second one becomes a no-op.
        if (already.getPosition() == incoming.getPosition()) {
            return new Operation(Operation.Type.DELETE, incoming.getPosition(), "", already.getBaseRevision()+1); // no-op, already deleted
        }
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - already.getText().length(); // shrink by the already-deleted length
            return new Operation(Operation.Type.DELETE, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the other deletion happened after incoming's position, no shift needed
    }
}

// The OT server's core loop: apply an incoming operation, transforming it
// against anything committed after the revision it was generated against.
class OTServer {
    private StringBuilder document = new StringBuilder("Hello World"); // starting document content
    private int currentRevision = 0;                                     // how many operations have been committed
    private final List<Operation> committedOperations = new ArrayList<>();  // every operation applied so far, in order

    public synchronized Operation applyOperation(Operation incoming) {
        Operation transformed = incoming; // start from the operation as submitted
        // Transform against every operation committed after the client's base revision.
        for (int i = incoming.getBaseRevision(); i < committedOperations.size(); i++) {
            transformed = OperationalTransform.transform(transformed, committedOperations.get(i)); // fold in each intervening op
        }
        applyToDocument(transformed);           // mutate the live document
        committedOperations.add(transformed);      // record it as committed
        currentRevision++;                            // advance the revision counter
        return transformed; // broadcast this exact transformed operation to every other client
    }

    private void applyToDocument(Operation op) {
        if (op.getType() == Operation.Type.INSERT) {
            document.insert(op.getPosition(), op.getText()); // splice the text in
        } else {
            document.delete(op.getPosition(), op.getPosition() + op.getText().length()); // remove the text
        }
    }

    public String getDocument() { return document.toString(); } // current document content getter
    public int getCurrentRevision() { return currentRevision; }    // current revision getter
}
```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <mutex>
#include <string>
#include <vector>

enum class OpType { INSERT, DELETE };

// One atomic edit: an insertion or a deletion at a position, anchored to a revision.
class Operation {
public:
    Operation(OpType type, int position, std::string text, int baseRevision)
        : type_(type), position_(position), text_(std::move(text)), baseRevision_(baseRevision) {}

    OpType getType() const { return type_; }
    int getPosition() const { return position_; }
    const std::string& getText() const { return text_; }
    int getBaseRevision() const { return baseRevision_; }

private:
    OpType type_;
    int position_;
    std::string text_;
    int baseRevision_;
};

// Transforms one operation against another that was already committed first,
// so applying the transformed operation on top of the already-updated document
// produces the same final result every client will converge on.
class OperationalTransform {
public:
    // Transforms incoming (not yet applied) against already (already committed).
    static Operation transform(const Operation& incoming, const Operation& already) {
        if (incoming.getType() == OpType::INSERT && already.getType() == OpType::INSERT)
            return transformInsertInsert(incoming, already);
        if (incoming.getType() == OpType::INSERT && already.getType() == OpType::DELETE)
            return transformInsertDelete(incoming, already);
        if (incoming.getType() == OpType::DELETE && already.getType() == OpType::INSERT)
            return transformDeleteInsert(incoming, already);
        return transformDeleteDelete(incoming, already);
    }

private:
    static Operation transformInsertInsert(const Operation& incoming, const Operation& already) {
        // If the already-applied insert happened at or before incoming's position,
        // incoming's position shifts right by the length of what was inserted.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + static_cast<int>(already.getText().size());
            return Operation(OpType::INSERT, shifted, incoming.getText(), already.getBaseRevision() + 1);
        }
        return incoming;   // already's insert happened after incoming's position, no shift needed
    }

    static Operation transformInsertDelete(const Operation& incoming, const Operation& already) {
        // A deletion before incoming's position shrinks the document, shifting incoming left.
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - static_cast<int>(already.getText().size());
            return Operation(OpType::INSERT, std::max(shifted, already.getPosition()), incoming.getText(), already.getBaseRevision() + 1);
        }
        return incoming;   // the deletion happened after incoming's position, no shift needed
    }

    static Operation transformDeleteInsert(const Operation& incoming, const Operation& already) {
        // An insert before incoming's delete position shifts the delete right to still target the same text.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + static_cast<int>(already.getText().size());
            return Operation(OpType::DELETE, shifted, incoming.getText(), already.getBaseRevision() + 1);
        }
        return incoming;   // the insert happened after incoming's delete position, no shift needed
    }

    static Operation transformDeleteDelete(const Operation& incoming, const Operation& already) {
        // If both deletes target the same text, the second one becomes a no-op.
        if (already.getPosition() == incoming.getPosition()) {
            return Operation(OpType::DELETE, incoming.getPosition(), "", already.getBaseRevision() + 1);
        }
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - static_cast<int>(already.getText().size());
            return Operation(OpType::DELETE, shifted, incoming.getText(), already.getBaseRevision() + 1);
        }
        return incoming;   // the other deletion happened after incoming's position, no shift needed
    }
};

// The OT server's core loop: apply an incoming operation, transforming it
// against anything committed after the revision it was generated against.
class OTServer {
public:
    OTServer() : document_("Hello World") {}

    Operation applyOperation(const Operation& incoming) {
        std::lock_guard<std::mutex> lock(mutex_);
        Operation transformed = incoming;                    // start from the operation as submitted
        // Transform against every operation committed after the client's base revision.
        for (int i = incoming.getBaseRevision(); i < static_cast<int>(committedOperations_.size()); i++) {
            transformed = OperationalTransform::transform(transformed, committedOperations_[i]);
        }
        applyToDocument(transformed);                        // mutate the live document
        committedOperations_.push_back(transformed);            // record it as committed
        currentRevision_++;                                       // advance the revision counter
        return transformed;   // broadcast this exact transformed operation to every other client
    }

    std::string getDocument() const { return document_; }               // current document content getter
    int getCurrentRevision() const { return currentRevision_; }             // current revision getter

private:
    void applyToDocument(const Operation& op) {
        if (op.getType() == OpType::INSERT) {
            document_.insert(op.getPosition(), op.getText());   // splice the text in
        } else {
            document_.erase(op.getPosition(), op.getText().size());   // remove the text
        }
    }

    std::string document_;                          // starting document content
    int currentRevision_ = 0;                            // how many operations have been committed
    std::vector<Operation> committedOperations_;             // every operation applied so far, in order
    std::mutex mutex_;
};

int main() {
    OTServer server;   // starts at revision 0 with document "Hello World"
    std::cout << "Starting document: " << server.getDocument() << "\n";

    // Alice inserts "Beautiful " at position 6, generated against revision 0.
    Operation aliceOp(OpType::INSERT, 6, "Beautiful ", 0);
    Operation aliceTransformed = server.applyOperation(aliceOp);   // nothing committed yet, so no transform needed
    std::cout << "After Alice's insert: " << server.getDocument() << "\n";
    std::cout << "Alice's operation landed at position: " << aliceTransformed.getPosition() << "\n";

    // Bob concurrently inserts "!" at position 11, also generated against revision 0,
    // before he has seen Alice's change.
    Operation bobOp(OpType::INSERT, 11, "!", 0);
    Operation bobTransformed = server.applyOperation(bobOp);   // transformed against Alice's already-committed insert
    std::cout << "After Bob's insert: " << server.getDocument() << "\n";
    std::cout << "Bob's operation was transformed to position: " << bobTransformed.getPosition() << "\n";

    std::cout << "Final revision: " << server.getCurrentRevision() << "\n";
    std::cout << "Both clients converge on: " << server.getDocument() << "\n";
    return 0;
}

```

**python**

```python
import threading
from enum import Enum
from typing import List


class OperationType(Enum):
    INSERT = "insert"
    DELETE = "delete"


# One atomic edit: an insertion or a deletion at a position, anchored to a revision.
class Operation:
    def __init__(self, op_type: OperationType, position: int, text: str, base_revision: int):
        self._type = op_type                      # insert or delete
        self._position = position                    # where in the document this applies
        self._text = text                               # the inserted text, or the text being deleted
        self._base_revision = base_revision                # the revision this operation was generated against

    def get_type(self) -> OperationType: return self._type
    def get_position(self) -> int: return self._position
    def get_text(self) -> str: return self._text
    def get_base_revision(self) -> int: return self._base_revision


# Transforms one operation against another that was already committed first,
# so applying the transformed operation on top of the already-updated document
# produces the same final result every client will converge on.
class OperationalTransform:
    # Transforms incoming (not yet applied) against already (already committed).
    @staticmethod
    def transform(incoming: Operation, already: Operation) -> Operation:
        if incoming.get_type() == OperationType.INSERT and already.get_type() == OperationType.INSERT:
            return OperationalTransform._transform_insert_insert(incoming, already)
        if incoming.get_type() == OperationType.INSERT and already.get_type() == OperationType.DELETE:
            return OperationalTransform._transform_insert_delete(incoming, already)
        if incoming.get_type() == OperationType.DELETE and already.get_type() == OperationType.INSERT:
            return OperationalTransform._transform_delete_insert(incoming, already)
        return OperationalTransform._transform_delete_delete(incoming, already)

    @staticmethod
    def _transform_insert_insert(incoming: Operation, already: Operation) -> Operation:
        # If the already-applied insert happened at or before incoming's position,
        # incoming's position shifts right by the length of what was inserted.
        if already.get_position() <= incoming.get_position():
            shifted = incoming.get_position() + len(already.get_text())
            return Operation(OperationType.INSERT, shifted, incoming.get_text(), already.get_base_revision() + 1)
        return incoming   # already's insert happened after incoming's position, no shift needed

    @staticmethod
    def _transform_insert_delete(incoming: Operation, already: Operation) -> Operation:
        # A deletion before incoming's position shrinks the document, shifting incoming left.
        if already.get_position() < incoming.get_position():
            shifted = incoming.get_position() - len(already.get_text())
            return Operation(OperationType.INSERT, max(shifted, already.get_position()), incoming.get_text(), already.get_base_revision() + 1)
        return incoming   # the deletion happened after incoming's position, no shift needed

    @staticmethod
    def _transform_delete_insert(incoming: Operation, already: Operation) -> Operation:
        # An insert before incoming's delete position shifts the delete right to still target the same text.
        if already.get_position() <= incoming.get_position():
            shifted = incoming.get_position() + len(already.get_text())
            return Operation(OperationType.DELETE, shifted, incoming.get_text(), already.get_base_revision() + 1)
        return incoming   # the insert happened after incoming's delete position, no shift needed

    @staticmethod
    def _transform_delete_delete(incoming: Operation, already: Operation) -> Operation:
        # If both deletes target the same text, the second one becomes a no-op.
        if already.get_position() == incoming.get_position():
            return Operation(OperationType.DELETE, incoming.get_position(), "", already.get_base_revision() + 1)
        if already.get_position() < incoming.get_position():
            shifted = incoming.get_position() - len(already.get_text())
            return Operation(OperationType.DELETE, shifted, incoming.get_text(), already.get_base_revision() + 1)
        return incoming   # the other deletion happened after incoming's position, no shift needed


# The OT server's core loop: apply an incoming operation, transforming it
# against anything committed after the revision it was generated against.
class OTServer:
    def __init__(self):
        self._document = list("Hello World")             # starting document content
        self._current_revision = 0                            # how many operations have been committed
        self._committed_operations: List[Operation] = []          # every operation applied so far, in order
        self._lock = threading.Lock()

    def apply_operation(self, incoming: Operation) -> Operation:
        with self._lock:
            transformed = incoming                        # start from the operation as submitted
            # Transform against every operation committed after the client's base revision.
            for i in range(incoming.get_base_revision(), len(self._committed_operations)):
                transformed = OperationalTransform.transform(transformed, self._committed_operations[i])
            self._apply_to_document(transformed)              # mutate the live document
            self._committed_operations.append(transformed)       # record it as committed
            self._current_revision += 1                             # advance the revision counter
            return transformed   # broadcast this exact transformed operation to every other client

    def _apply_to_document(self, op: Operation) -> None:
        if op.get_type() == OperationType.INSERT:
            self._document[op.get_position():op.get_position()] = list(op.get_text())   # splice the text in
        else:
            del self._document[op.get_position(): op.get_position() + len(op.get_text())]  # remove the text

    def get_document(self) -> str: return "".join(self._document)         # current document content getter
    def get_current_revision(self) -> int: return self._current_revision      # current revision getter


if __name__ == "__main__":
    server = OTServer()   # starts at revision 0 with document "Hello World"
    print(f"Starting document: {server.get_document()}")

    # Alice inserts "Beautiful " at position 6, generated against revision 0.
    alice_op = Operation(OperationType.INSERT, 6, "Beautiful ", 0)
    alice_transformed = server.apply_operation(alice_op)   # nothing committed yet, so no transform needed
    print(f"After Alice's insert: {server.get_document()}")
    print(f"Alice's operation landed at position: {alice_transformed.get_position()}")

    # Bob concurrently inserts "!" at position 11, also generated against revision 0,
    # before he has seen Alice's change.
    bob_op = Operation(OperationType.INSERT, 11, "!", 0)
    bob_transformed = server.apply_operation(bob_op)   # transformed against Alice's already-committed insert
    print(f"After Bob's insert: {server.get_document()}")
    print(f"Bob's operation was transformed to position: {bob_transformed.get_position()}")

    print(f"Final revision: {server.get_current_revision()}")
    print(f"Both clients converge on: {server.get_document()}")

```

```java
import java.util.*;

// One atomic edit: an insertion or a deletion at a position, anchored to a revision.
class Operation {
    enum Type { INSERT, DELETE }

    private final Type type;              // insert or delete
    private final int position;             // where in the document this applies
    private final String text;                // the inserted text, or the text being deleted
    private final int baseRevision;              // the revision this operation was generated against

    public Operation(Type type, int position, String text, int baseRevision) {
        this.type = type;                 // store the operation kind
        this.position = position;           // store the target position
        this.text = text;                     // store the text payload
        this.baseRevision = baseRevision;       // store which revision this was generated against
    }

    public Type getType() { return type; }                     // type getter
    public int getPosition() { return position; }                 // position getter
    public String getText() { return text; }                        // text getter
    public int getBaseRevision() { return baseRevision; }               // base revision getter
}

// Transforms one operation against another that was already committed first,
// so applying the transformed operation on top of the already-updated document
// produces the same final result every client will converge on.
class OperationalTransform {

    // Transforms incoming (not yet applied) against already (already committed).
    public static Operation transform(Operation incoming, Operation already) {
        if (incoming.getType() == Operation.Type.INSERT && already.getType() == Operation.Type.INSERT) {
            return transformInsertInsert(incoming, already); // both are inserts
        }
        if (incoming.getType() == Operation.Type.INSERT && already.getType() == Operation.Type.DELETE) {
            return transformInsertDelete(incoming, already); // incoming inserts, already deleted
        }
        if (incoming.getType() == Operation.Type.DELETE && already.getType() == Operation.Type.INSERT) {
            return transformDeleteInsert(incoming, already); // incoming deletes, already inserted
        }
        return transformDeleteDelete(incoming, already); // both are deletes
    }

    private static Operation transformInsertInsert(Operation incoming, Operation already) {
        // If the already-applied insert happened at or before incoming's position,
        // incoming's position shifts right by the length of what was inserted.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + already.getText().length(); // shift past the already-inserted text
            return new Operation(Operation.Type.INSERT, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // already's insert happened after incoming's position, no shift needed
    }

    private static Operation transformInsertDelete(Operation incoming, Operation already) {
        // A deletion before incoming's position shrinks the document, shifting incoming left.
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - already.getText().length(); // shrink by the deleted length
            return new Operation(Operation.Type.INSERT, Math.max(shifted, already.getPosition()), incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the deletion happened after incoming's position, no shift needed
    }

    private static Operation transformDeleteInsert(Operation incoming, Operation already) {
        // An insert before incoming's delete position shifts the delete right to still target the same text.
        if (already.getPosition() <= incoming.getPosition()) {
            int shifted = incoming.getPosition() + already.getText().length(); // shift past the newly inserted text
            return new Operation(Operation.Type.DELETE, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the insert happened after incoming's delete position, no shift needed
    }

    private static Operation transformDeleteDelete(Operation incoming, Operation already) {
        // If both deletes target the same text, the second one becomes a no-op.
        if (already.getPosition() == incoming.getPosition()) {
            return new Operation(Operation.Type.DELETE, incoming.getPosition(), "", already.getBaseRevision()+1); // no-op, already deleted
        }
        if (already.getPosition() < incoming.getPosition()) {
            int shifted = incoming.getPosition() - already.getText().length(); // shrink by the already-deleted length
            return new Operation(Operation.Type.DELETE, shifted, incoming.getText(), already.getBaseRevision()+1);
        }
        return incoming; // the other deletion happened after incoming's position, no shift needed
    }
}

// The OT server's core loop: apply an incoming operation, transforming it
// against anything committed after the revision it was generated against.
class OTServer {
    private StringBuilder document = new StringBuilder("Hello World"); // starting document content
    private int currentRevision = 0;                                     // how many operations have been committed
    private final List<Operation> committedOperations = new ArrayList<>();  // every operation applied so far, in order

    public synchronized Operation applyOperation(Operation incoming) {
        Operation transformed = incoming; // start from the operation as submitted
        // Transform against every operation committed after the client's base revision.
        for (int i = incoming.getBaseRevision(); i < committedOperations.size(); i++) {
            transformed = OperationalTransform.transform(transformed, committedOperations.get(i)); // fold in each intervening op
        }
        applyToDocument(transformed);           // mutate the live document
        committedOperations.add(transformed);      // record it as committed
        currentRevision++;                            // advance the revision counter
        return transformed; // broadcast this exact transformed operation to every other client
    }

    private void applyToDocument(Operation op) {
        if (op.getType() == Operation.Type.INSERT) {
            document.insert(op.getPosition(), op.getText()); // splice the text in
        } else {
            document.delete(op.getPosition(), op.getPosition() + op.getText().length()); // remove the text
        }
    }

    public String getDocument() { return document.toString(); } // current document content getter
    public int getCurrentRevision() { return currentRevision; }    // current revision getter
}

public class Main {
    public static void main(String[] args) {
        OTServer server = new OTServer(); // starts at revision 0 with document "Hello World"
        System.out.println("Starting document: " + server.getDocument());

        // Alice inserts "Beautiful " at position 6, generated against revision 0.
        Operation aliceOp = new Operation(Operation.Type.INSERT, 6, "Beautiful ", 0);
        Operation aliceTransformed = server.applyOperation(aliceOp); // nothing committed yet, so no transform needed
        System.out.println("After Alice's insert: " + server.getDocument());
        System.out.println("Alice's operation landed at position: " + aliceTransformed.getPosition());

        // Bob concurrently inserts "!" at position 11, also generated against revision 0,
        // before he has seen Alice's change.
        Operation bobOp = new Operation(Operation.Type.INSERT, 11, "!", 0);
        Operation bobTransformed = server.applyOperation(bobOp); // transformed against Alice's already-committed insert
        System.out.println("After Bob's insert: " + server.getDocument());
        System.out.println("Bob's operation was transformed to position: " + bobTransformed.getPosition());

        System.out.println("Final revision: " + server.getCurrentRevision());
        System.out.println("Both clients converge on: " + server.getDocument());
    }
}
```

---

## Deliverables Recap

- Architecture: a single-owner-per-document OT server model, with sticky routing, an append-only operation log, periodic snapshots, and a separate best-effort presence path.
- Capacity: a hundred million stored documents, a few hundred thousand actively edited at once, typically a handful of concurrent editors and roughly ten operations per second on a busy document.
- The core algorithm: Operational Transformation, worked through with real position arithmetic on a concrete two-user concurrent-edit example.
- Database: an event-sourced operation log with periodic snapshots, exactly mirroring how version history and crash recovery both work.
- End-to-end workflows: edit submission and reconnect-and-catch-up, both traced as sequence diagrams.
- Consistency: strong, byte-for-byte convergence for document content, deliberately the opposite trade from the loose consistency used elsewhere in this HLD category, with best-effort presence data kept separate.
- Trade-offs: Operational Transformation versus a CRDT-based design, and the honest limitation that a single document with an extreme number of simultaneous editors is a real structural bottleneck this design does not fully solve.
