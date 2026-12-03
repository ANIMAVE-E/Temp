# CRUD API Design Deep Dive

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/crud-api-design

Every API you have ever used, whether it manages users, orders, or blog posts, comes down to four operations underneath: create a thing, read a thing, update a thing, delete a thing. That is CRUD, and it sounds almost too simple to deserve a deep dive.

Yet CRUD is where most real API bugs actually live. Wrong status codes, updates that silently overwrite fields nobody meant to touch, deletes that are not really deletes, retries that create the same order twice. Getting the mechanics of Create, Read, Update, and Delete right is the difference between an API that feels solid and one that quietly corrupts data in production.

This platform already has separate lessons on **REST API Design**, **Idempotency**, and **Pagination and Filtering**. We lean on those rather than repeat them. Here we go one level deeper into CRUD itself: the exact verb and status code for each operation, how partial updates should behave, bulk operations, soft versus hard delete, and how to stop two people from silently overwriting each other's changes.

![The four CRUD operations mapped to HTTP verbs and status codes](../images/crud-api-design/1785396529742-393450332.png)

---

## 1. The Four Operations and Their Verbs

CRUD maps cleanly onto HTTP, but not as a one to one translation. Create becomes **POST**, Read becomes **GET**, Update splits across **PUT** and **PATCH** depending on whether you are replacing or merging, and Delete becomes **DELETE**. Four operations, five verbs, because update genuinely has two different meanings.

Picking the right verb is only half the job. The status code you return afterward is what actually tells the client what happened: whether something was created, whether it already existed, whether the request even made sense. A CRUD API that always returns 200 for everything forces every client to guess.

| Operation | Verb | Typical status |
|---|---|---|
| Create | POST | 201 Created |
| Read one | GET | 200 OK or 404 Not Found |
| Read many | GET | 200 OK, empty array if none |
| Replace | PUT | 200 OK or 204 No Content |
| Partial update | PATCH | 200 OK or 204 No Content |
| Delete | DELETE | 204 No Content |

> **Verb plus status code, not verb alone**
> 
> The verb tells the server what kind of operation this is. The status code tells the client what actually happened. You need both to be correct, and a surprising number of production APIs get the second one wrong even when the first is right.

---

## 2. Create: POST and the 201 Status

A well behaved create endpoint accepts a POST with the new resource's fields in the body, and on success returns **201 Created**, not 200. The 201 status specifically means a new resource now exists, and the response should include that resource along with a **Location** header pointing at its new URL.

**text**

```text
POST /users
{ "name": "Riya", "email": "riya@example.com" }

HTTP/1.1 201 Created
Location: /users/482
{ "id": 482, "name": "Riya", "email": "riya@example.com", "createdAt": "..." }
```

> **The missing Location header**
> 
> Returning 201 without a Location header is one of the most common create mistakes. The client just made something new and now has to guess where it lives. Always point at it.

Not every POST is a create, though. POST is also used for actions that are not resource creation at all, things like triggering a password reset or cancelling an order. Those endpoints should return **200 OK** with a result body, since nothing new was actually created. Reserve 201 for the moment a new resource genuinely comes into existence.

Duplicate creates deserve a real answer too. If a client tries to create a user with an email that already exists, returning 500 or a generic 400 leaves them guessing. Return **409 Conflict** with a message that names the conflicting field, so the client can decide whether to retry with different data or treat it as success.

---

## 3. Read: GET, 404, and the Null Question

GET is the simplest verb and the one with the strictest rules: it must be safe, meaning it never changes state, and it should be cacheable. A GET that quietly increments a view counter or writes an audit row is technically fine, but a GET that modifies the resource it is reading is a design smell.

For a single resource, the rule is clean: the resource exists, so return **200** with its data, or it does not, so return **404**. The mistake to avoid is returning 200 with a null or empty body when a resource is missing. That forces every client to inspect the body just to learn what an HTTP status code already exists to communicate.

A 200 with a null field is different from a 200 with a null resource, and this distinction trips people up. If a user resource exists but its optional middle name is unset, that is a normal 200 with a null field inside a real object. If the user does not exist at all, that is a 404, full stop.

Collections behave differently. A GET on a list endpoint that matches zero results is not an error, it is a completely successful query that happens to have no results, so it returns **200** with an empty array, never a 404. Pagination, filtering, and sorting on list endpoints are covered in depth in the Pagination and Filtering lesson.

GET also supports conditional requests. A server can attach an **ETag** to a resource, and a client can send that value back in an **If-None-Match** header on the next read. If nothing changed, the server replies with **304 Not Modified** and an empty body instead of resending data the client already has. We come back to ETags shortly, since the same header does double duty for concurrency control on writes.

> **304 saves bandwidth, it is not an error**
> 
> A 304 response means the client's cached copy is still correct. Treat it as a successful read, not a failure, and skip re-parsing the body entirely.

---

## 4. Full Replace with PUT

**PUT** means replace. The client sends the entire representation of the resource as they want it to exist, and the server overwrites the existing resource with exactly that. Anything the client omits from the body is treated as absent, not as unchanged.

**text**

```text
PUT /users/482
{ "name": "Riya Sharma", "email": "riya@example.com", "role": "admin" }

HTTP/1.1 200 OK
{ "id": 482, "name": "Riya Sharma", "email": "riya@example.com", "role": "admin" }
```

The mistake teams make constantly is using PUT as if it were a partial update. A client sends only the two fields it wants to change, the server dutifully replaces the whole resource with just those two fields, and every field the client did not mention silently gets wiped out or reset to a default. This is a real, common source of data loss bugs, not a theoretical one.

PUT is idempotent by definition: sending the exact same PUT request five times in a row leaves the resource in the same final state as sending it once. That property is genuinely useful, and it is worth preserving by never letting PUT accept a partial body.

PUT has one more trick worth knowing: because the client, not the server, typically decides the resource's identifier in a PUT request, PUT can double as an **upsert**, creating the resource if it does not yet exist at that URL and replacing it if it does. This only makes sense when the client is allowed to choose the id, such as a key value store or a file path style resource, and it should return 201 for the create case and 200 for the replace case.

> **PUT upsert is the exception, not the rule**
> 
> Most resource oriented APIs let the server assign ids, in which case PUT can only ever replace, never create, and a PUT to an unknown id should return 404. Only offer upsert semantics when the client genuinely owns the identifier.

---

## 5. Partial Update with PATCH

**PATCH** exists precisely for the case PUT handles badly: changing a couple of fields without having to resend the entire resource. The client sends only what is changing, and the server merges those fields into the existing resource rather than replacing it wholesale.

**text**

```text
PATCH /users/482
{ "role": "admin" }

HTTP/1.1 200 OK
{ "id": 482, "name": "Riya Sharma", "email": "riya@example.com", "role": "admin" }
```

#### JSON Merge Patch

Most APIs implement PATCH informally as a merge: whatever keys are present in the body get updated, everything else stays as it was. This loose style, formalized as **RFC 7396**, is called **JSON Merge Patch**. It is easy to read, easy to generate on the client, and covers the overwhelming majority of real world partial update needs.

#### JSON Patch

A stricter alternative, **RFC 6902**'s **JSON Patch**, describes a literal sequence of operations such as replace, add, and remove against specific paths in the document, for example replacing the value at /role or removing an item at /tags/2. It gives precise, order sensitive edits, including operations a merge cannot express cleanly like reordering an array, at the cost of a more verbose and less human friendly body.

There is a classic trap hiding in merge style patches: how do you tell the server "clear this field" versus "I did not mention this field, leave it alone"? If your merge logic treats a missing key and a null value the same way, a client trying to explicitly clear a field cannot do it. The usual fix is to treat an explicit null in the body as "set to null," and a genuinely absent key as "leave unchanged."

> **Merge patch needs a real diff, not a blind overwrite**
> 
> A naive implementation that just does Object.assign on the stored document and the incoming body will misbehave on nested objects and arrays. Decide field by field how a partial update should combine with what is already stored.

---

## 6. PUT vs PATCH: Choosing Correctly

![PUT replaces the whole resource, PATCH merges only the fields it receives](../images/crud-api-design/1785276136202-507156015.png)

The choice is really a question about what the client is trying to say. If the client has the full picture of what the resource should look like and wants to declare it outright, PUT is correct. If the client only knows about, and only wants to touch, a couple of fields, PATCH is correct.

| Aspect | PUT | PATCH |
|---|---|---|
| Body content | Entire resource | Only changed fields |
| Missing fields | Cleared or defaulted | Left untouched |
| Idempotent | Yes, by definition | Usually, if merge logic is deterministic |
| Typical use | Settings forms, full edits | Toggling a status, updating one field |

A practical rule that avoids most confusion: never let PUT accept a partial body, and never let PATCH silently behave like PUT by requiring the whole object. If your frontend team keeps sending partial PUT requests, that is usually a sign the API should expose PATCH instead.

---

## 7. Delete: 204, 200, and Idempotency

A successful DELETE typically returns **204 No Content**. The resource is gone, there is nothing left to describe, and an empty body communicates that cleanly. Returning 200 with a body is also valid when you want to hand back a summary, such as the deleted resource itself for an undo feature, or a count of how many related rows were also removed.

The interesting question is what happens on the second DELETE of the same resource. DELETE is supposed to be idempotent, meaning the end state after calling it once or five times should be identical: the resource does not exist. Some APIs return 404 on the second call because the resource is genuinely gone. Others return 204 again, reasoning that the client's desired end state, a missing resource, was already achieved and there is nothing to complain about.

Either answer is defensible, but pick one and apply it consistently across your whole API. Returning 204 for a repeat delete is the friendlier choice for clients that retry on network failure, since a retried delete then never looks like an error.

Deleting a resource that other rows reference is where DELETE gets genuinely hard. Deleting a user who has orders, comments, and payment records means deciding whether related rows cascade with them, get their foreign key nulled out, or block the delete entirely until the caller removes the dependents first. This decision belongs in the API's documented behavior, not left to whatever the database's default foreign key constraint happens to do.

---

## 8. Idempotency Across the Four Verbs

The Idempotency lesson on this platform covers the full mechanism, including idempotency keys, in depth, so we will not repeat it here. What matters for CRUD specifically is knowing which verbs are idempotent by specification and which are not.

| Verb | Idempotent by spec | Notes |
|---|---|---|
| GET | Yes | Reading twice returns the same result and changes nothing |
| PUT | Yes | Replacing with the same body twice yields the same final state |
| DELETE | Yes | The end state, a missing resource, does not change on repeat |
| PATCH | Usually | Depends on the merge logic; incrementing a counter in a patch would not be |
| POST | No | Each call is meant to create a new resource by default |

POST is the one that causes real damage when it is not idempotent and the network retries it anyway. A payment POST retried after a timeout can charge a customer twice even though the request body was identical both times. That is exactly the problem **idempotency keys** solve, and it is the subject of the dedicated Idempotency lesson.

---

## 9. Shaping Request and Response Bodies

#### Naming and typing consistency

Consistency across endpoints matters more than any single convention you pick. A field named userId on one endpoint and user_id on another forces every client to special case your API. Choose one casing convention and hold the line everywhere, and never let a field change type between endpoints, such as an id that arrives as a number from one route and a string from another.

#### Envelope or bare resource

Some APIs wrap every response in an envelope, such as a top level data key alongside meta and error keys. Others return the resource directly with no wrapper at all. Both are legitimate choices, but an envelope tends to pay for itself once you need to attach pagination metadata or request tracing information alongside the actual payload, which a bare resource has no natural place for.

A create or update should return the resulting resource in the response body, not just a success flag. If a client has to make a follow up GET just to see what the server actually stored, including any server generated fields like timestamps or computed values, that is an extra round trip your API is forcing on every single caller.

**json**

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "email is required",
    "field": "email"
  }
}
```

- Use one casing convention for field names across every endpoint, not just within one resource.
- Return the full resulting resource after a create, update, or patch, so no follow up GET is needed.
- Use one consistent error object shape everywhere, with a machine readable code and a human readable message.
- Never change a field's type between endpoints or versions, such as an id that is a number in one place and a string in another.

---

## 10. Bulk Operations

A client that needs to create, update, or delete a hundred resources should not have to make a hundred requests. Bulk endpoints exist to collapse that into one round trip, but they introduce a question that single item endpoints never have to answer: what happens when some items succeed and others fail?

![A bulk request where individual items can succeed or fail independently](../images/crud-api-design/1785276137864-152600563.png)

Two designs are common. An all or nothing bulk endpoint wraps every item in a single transaction, so either all of them apply or none do, which is simple to reason about but means one bad item blocks everyone else's valid work. A best effort bulk endpoint processes each item independently and reports a per item result, which is more forgiving but pushes the responsibility of checking each result back onto the client.

**text**

```text
POST /users/bulk
{ "users": [ {...}, {...}, {...} ] }

HTTP/1.1 207 Multi-Status
{
  "results": [
    { "status": 201, "id": 501 },
    { "status": 409, "error": "email already exists" },
    { "status": 201, "id": 502 }
  ]
}
```

The **207 Multi-Status** code, borrowed from WebDAV, exists exactly for this mixed outcome case, though plenty of production APIs simply return 200 with a per item results array instead, since 207 is unfamiliar to many client libraries. Elasticsearch's bulk API and Stripe's batch endpoints both follow this best effort, per item result shape.

Ordering matters too. If item three in a bulk request depends on item one having already been created, a best effort implementation needs to process the batch sequentially rather than in parallel, or make dependencies explicit and reject batches that reference something not yet created. Document whether your bulk endpoint preserves request order in its results array, since a client matching results back to inputs by position will break silently if it does not.

---

## 11. Soft Delete vs Hard Delete

A **hard delete** physically removes the row. A **soft delete** instead sets a deletedAt timestamp on the row and leaves the data in place, while every normal read query filters out rows where deletedAt is set. From the outside, a soft deleted resource looks gone; internally, it is still sitting there.

![Soft delete keeps the row and flags it, hard delete removes it entirely](../images/crud-api-design/1785276139424-613209394.png)

Soft delete buys you an audit trail, the ability to undo a mistaken delete, and safety against foreign key references pointing at rows that suddenly vanish. The cost is that every single query touching that table now needs the deletedAt filter, and unique constraints get awkward: if a user's email must be unique but the user is only soft deleted, a new signup with that same email will collide against a row nobody can see anymore.

Regulations like GDPR's right to be forgotten mean soft delete alone is sometimes not legally sufficient, since the data still physically exists. A common pattern is to soft delete immediately for the everyday undo case, then run a scheduled job that hard deletes anything past a retention window, giving you both the convenience and the compliance.

> **Pick per resource, not per API**
> 
> Not every table needs soft delete. Audit heavy resources like orders or user accounts usually benefit from it. Purely transient data, like a rate limit counter, gains nothing from keeping a tombstone around.

---

## 12. Concurrency Control on Updates

Two people open the same record, both edit different fields, and both save. Without any protection, whichever write lands second silently overwrites the first person's change, and nobody gets an error. This is the **lost update problem**, and it is one of the most underrated bugs in CRUD APIs.

![Two clients editing the same version conflict, the second write is rejected](../images/crud-api-design/1785276141156-415143349.png)

**Optimistic concurrency control** solves this without locking anything. Every resource carries a version, often a simple integer or an **ETag**. When a client updates a resource, it sends back the version it originally read, typically via an **If-Match** header. The server checks that the current version still matches before writing, and rejects the update with **409 Conflict** or **412 Precondition Failed** if someone else updated it in between.

**text**

```text
PATCH /documents/9
If-Match: "v7"
{ "title": "New title" }

HTTP/1.1 412 Precondition Failed
{ "error": "resource has changed, refetch and retry" }
```

**Pessimistic concurrency control** takes the opposite approach: acquire a lock on the row before reading it for update, hold that lock until the write commits, and make every other writer wait. It fully prevents the lost update problem but at the cost of throughput, and a slow or stuck request can hold a lock far longer than intended. In web APIs, optimistic concurrency is by far the more common choice; pessimistic locking tends to live inside a single database transaction rather than across an HTTP request.

| Aspect | Optimistic | Pessimistic |
|---|---|---|
| Mechanism | Version check on write | Lock held during the operation |
| Blocking | None, conflicts are rejected after the fact | Other writers wait for the lock |
| Best for | Web APIs, low contention resources | Short database transactions, high contention |
| Failure mode | Client must refetch and retry | Client waits or times out |

Not every resource needs this. A single user's private notes are rarely edited by two clients at once, so adding version checks there is often unnecessary complexity. Reach for optimistic concurrency specifically on resources multiple actors realistically touch at the same time, such as shared documents, inventory counts, or account balances.

---

## 13. Common CRUD Mistakes

Most CRUD bugs are not exotic. They are the same handful of mistakes repeated across companies and codebases, and most of them are easy to catch once you know to look for them.

- Using POST for every operation and returning 200 for everything, so the client cannot tell a create from an action from an error.
- Returning 201 without a Location header, leaving the client to guess the URL of what it just created.
- Letting PUT accept a partial body, silently wiping out fields the client never intended to touch.
- Returning 200 with a null body instead of 404 for a missing single resource.
- Treating an empty list result the same as a missing resource and returning 404 from a collection endpoint.
- No version field or ETag on frequently edited resources, so the lost update problem goes completely unnoticed.
- Hard deleting a resource that other records still reference, leaving orphaned foreign keys behind.
- Inconsistent field casing or shape between endpoints, forcing every client to special case each one.
- Not returning the updated resource after a write, forcing an extra GET just to see the result.

> CRUD looks deceptively simple because the operations are simple. The status codes, the concurrency, and the partial update semantics are where the real design work happens.

---

## 14. CRUD API Design in an Interview

CRUD rarely gets asked about directly in a system design interview, but it shows up constantly as the underlying contract for whatever resource you are designing, whether that is a post, an order, or a document. Handling it cleanly, without being asked, signals real production experience.

1. State the verb and status code for each operation explicitly, rather than waving at REST in general terms.
2. Call out idempotency for the write path, especially POST, and mention how retries are made safe.
3. Mention concurrency control when the resource is something users are likely to edit simultaneously.
4. Decide soft versus hard delete out loud, and justify it based on audit or compliance needs.
5. Show the shape of a bulk endpoint if the scenario involves high volume writes, and explain the per item result approach.

---

## 15. Common Questions

**Should PATCH always be preferred over PUT?** Not always. PATCH is right when a client is changing a couple of fields. PUT is right when a client genuinely has, and wants to declare, the full state of a resource, such as a settings form that submits every field every time.

**Is it ever fine for POST to return 200 instead of 201?** Yes, whenever the POST is not literally creating a new resource, such as an action endpoint like cancelling an order or triggering a password reset. Reserve 201 for the moment something new actually comes into existence.

**Do I need an idempotency key for every POST?** No, only for POST requests that have a real cost if duplicated, such as payments or order creation. Low stakes creates, like adding a comment, usually do not need one. See the Idempotency lesson for the full mechanism.

**Is soft delete always the safer default?** Not automatically. It is safer for audit and undo, but it adds a filter to every query and complicates unique constraints. Choose it deliberately per resource rather than applying it everywhere out of habit.

**What HTTP status should a failed partial update return?** A validation failure returns 400 with details about which field failed. A version mismatch under optimistic concurrency returns 409 or 412. A missing resource returns 404. Each failure mode deserves its own distinct status.

**Can PUT be used to create a resource?** Only when the client, not the server, chooses the resource's identifier. In that case PUT can double as an upsert, returning 201 the first time and 200 on every replace after that. If the server assigns ids, a PUT to an id that does not exist should return 404 instead.

---

## 16. Key Takeaways

- Create returns 201 with a Location header, not a bare 200.
- GET returns 404 for a missing single resource, but 200 with an empty array for an empty collection.
- PUT replaces the whole resource and must never accept a partial body, PATCH merges only what it receives.
- DELETE returns 204 in the normal case, and repeat deletes should behave consistently across the whole API.
- GET, PUT, and DELETE are idempotent by specification, POST is not, which is exactly why idempotency keys exist.
- Bulk endpoints need a per item result shape, since partial success is the common case, not the exception.
- Soft delete trades query complexity for an audit trail and undo capability, choose it per resource.
- Optimistic concurrency with a version field or ETag is the standard defense against the lost update problem in web APIs.

Master these mechanics and CRUD stops being four simple verbs and becomes what it actually is: the contract that every client of your API depends on to behave predictably, request after request.
