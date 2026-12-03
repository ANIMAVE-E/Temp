# Deduplicating Data

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Ensure idempotency and prevent duplicate records using bloom filters and unique constraints.

Source: https://algorithmxlr8.io/system-design/interview-pattern/deduplicating-data

## 1. What is Deduplicating Data?

**Deduplication means detecting and preventing the same logical thing from being processed, stored, or acted on more than once.** A retried payment charging twice, a queue redelivering the same event, two records for the same customer.

![Sequence diagram: a client retries a timed-out request; the service checks a seen-store, finds the first attempt already processed, and returns the same response instead of doing the work twice.](images/deduplicating-data/1785236380934-402497613.png)

> **One line definition:** prevent duplicate processing using idempotency keys for API retries, content hashes or event ids for exact duplicates, Bloom filters for scale, and fuzzy matching for near-duplicate entities.

#### 1.1 The cost of getting this wrong

The stakes vary enormously by context. A duplicate log line is a minor annoyance. A duplicate payment charge is a customer complaint and a refund. A duplicate inventory decrement can cause overselling. Understanding which category a given deduplication problem falls into should directly inform how much engineering rigor, database constraints vs a best-effort cache check, the solution deserves.

The general shape of the problem is always the same: some upstream process might deliver the same logical item more than once, and downstream logic needs a cheap, reliable way to tell whether it has already seen that exact item before doing something that should only happen once.

---

## 2. Why Duplicates Are Unavoidable

![Flowchart showing three unavoidable sources of duplicate requests, network timeout retries, queue redelivery after a crash, and user double-clicks, all converging on the need for a dedup layer.](images/deduplicating-data/1785236383111-633344779.png)

- **Networks are unreliable:** a client never truly knows if a timed-out request succeeded or failed, so retrying is the only safe client behavior.
- **Queues promise at-least-once delivery:** a consumer crash after processing but before acknowledging means the message is redelivered.
- **Users double-click:** impatience causes the same form to submit twice.
- The fix is never "stop retries", the fix is **make retries safe.**

#### 2.1 The three sources, in more detail

- Client-side retries: mobile apps on flaky networks retry aggressively, often more than developers expect
- Server-side retries: internal service-to-service calls also retry on timeout, multiplying the retry surface
- Message queue redelivery: any at-least-once queue will redeliver on consumer crash, slow processing, or even just normal rebalancing

- **At-least-once delivery:** a message queue would rather deliver a message twice than risk losing it, pushing the dedup responsibility to the consumer.
- **Client retries:** a client that never got a response has no way to know if the original request actually succeeded, so it retries, sometimes duplicating an action that already happened.
- **Multiple data sources:** the same real-world entity (a business, a person) can enter a system independently through different imports or integrations.

Trying to eliminate duplicates at the source (perfectly-once delivery) is far more expensive and complex than accepting at-least-once delivery and deduplicating on the receiving end, which is why nearly every real system chooses the latter.

---

## 3. Idempotency Keys: Making Retries Safe

**The client generates a unique key for an operation and sends it with every attempt, including retries.** The server remembers keys it has already processed and returns the same result instead of doing the work again.

![Sequence diagram of an idempotency key in action: a client sends a payment request with an Idempotency-Key, the API stores the result, and a retry with the same key returns the stored result instead of charging twice.](images/deduplicating-data/1785236384685-262075725.png)

```python
POST /charge
Idempotency-Key: order-101-attempt

// server logic
if seen(idempotency_key):
    return stored_result[idempotency_key]   // same response, no double charge
else:
    result = process_charge()
    store(idempotency_key, result, ttl=24h)
    return result
```

- This is the single most important pattern for payments, order creation, and any "do this exactly once" API.
- Keys are usually kept for 24 hours, long enough to cover realistic retry windows.

#### 3.1 Defense in depth: client and server

Good UX (disabling a submit button after the first click) helps, but **it is a UI nicety, not a real guarantee**, a user could have two tabs open, or a client bug could fire the request twice anyway. The idempotency key on the server is what actually prevents the double charge; the disabled button just makes it less likely to happen in the first place.

#### 3.2 Enforcing it at the database level

```sql
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    idempotency_key VARCHAR(64) UNIQUE NOT NULL,
    amount INT NOT NULL,
    status VARCHAR(20)
);
-- a duplicate INSERT with the same idempotency_key fails at the DB level,
-- which is a stronger guarantee than an application-level check-then-insert
```

Checking "have I seen this key" in application code before inserting has a race condition: two nearly-simultaneous requests can both check, both see nothing, and both insert. **A unique database constraint closes this gap completely**, since the database itself guarantees only one row can ever exist for a given key, regardless of timing.

#### 3.3 A complete payment retry example

1. Client generates a unique idempotency key (a UUID) once, before the first attempt.
2. Client sends the charge request with that key. Network times out, client does not know if it succeeded.
3. Client retries with the SAME key (critical: not a new one).
4. Server sees the key was already processed, returns the original result instead of charging again.
5. This exact flow is how Stripe, PayPal, and most payment gateways document their recommended retry behavior.

> **The one mistake that breaks everything**
> 
> Generating a NEW idempotency key on every retry defeats the entire purpose, the key only works if it stays the same across retries of the same logical operation. This is the most common implementation bug teams introduce when adding idempotency after the fact.

An idempotency key only works if it is generated once per logical operation and reused across every retry attempt of that same operation. Generating a new key on every retry defeats the entire mechanism, since the server would see each retry as a brand-new operation.

---

## 4. Exact Duplicate Detection: Content Hashing

When there is no client-supplied key, **hash the content itself.** Identical content produces an identical hash, so a hash you have seen before means a duplicate.

![Flowchart of exact duplicate detection by content hashing: compute a SHA-256 hash of the record, check it against previously seen hashes, and either reject the duplicate or store the new hash and record.](images/deduplicating-data/1785236386634-315513694.png)

- Compute a hash (SHA-256, MD5) of the record content, or of its defining fields.
- Check the hash against a set of previously seen hashes before storing or processing.
- **Use for:** file uploads (do not store the same file twice), log deduplication, exact duplicate detection in a data pipeline.

#### 4.1 Content-addressable storage for files

A particularly elegant application: **content-addressable storage**, where a file is identified and stored by its content hash rather than a filename. If two users upload the exact same image, the system detects the identical hash and stores it once, with both users pointer records referencing that single stored copy. This is exactly how Git stores objects internally, and how many cloud storage systems deduplicate at the block level to save enormous amounts of space.

```python
# content-addressable storage
def store_file(content):
    hash_id = sha256(content).hexdigest()
    if not exists_in_storage(hash_id):
        write_to_storage(hash_id, content)  # only stored once, ever
    return hash_id  # caller's "pointer" to this content
```

#### 4.2 Choosing a hash function

MD5 is fast but has known collision weaknesses, acceptable for deduplication (not for security) since accidental collisions are what matters here, not deliberate attacks. SHA-256 is slower but essentially collision-free for this purpose and is the safer default when in doubt. For very large files, some systems hash in chunks rather than the whole file, enabling partial-match detection for files that are mostly, but not completely, identical.

#### 4.1 Choosing what to hash

The hash needs to cover exactly the fields that define uniqueness for that entity, no more and no less. Hashing every field including a last-updated timestamp would make every edit look like a new, distinct item; hashing too little risks treating genuinely different items as duplicates.

---

## 5. Deduplicating Events from Queues

Message queues promise **at-least-once delivery**, which means every consumer must expect and handle duplicates.

![Sequence diagram of queue event deduplication: a consumer crashes before acknowledging an event, the queue redelivers it, and the processed-ids store lets the consumer skip the duplicate work and just acknowledge.](images/deduplicating-data/1785236388216-555858566.png)

- Every event carries a unique event_id, set once at creation.
- The consumer checks event_id against a processed-ids store (Redis set, or a unique constraint in the database) before acting.
- **Already processed:** skip the work, but still acknowledge the message so the queue stops redelivering it.

#### 5.1 The window for the processed-ids store

Storing every event id forever is wasteful and usually unnecessary. Most systems keep the processed-ids store with a **time-to-live matching the maximum realistic redelivery window** (often a few hours to a few days), old enough that any legitimate redelivery would have already happened, but not forever, so the store does not grow unbounded.

#### 5.2 A concrete Kafka example

Kafka specifically offers an exactly-once semantics mode for producers within its own ecosystem, using producer ids and sequence numbers internally, which prevents duplicate writes caused by producer retries. However, this guarantee is scoped to Kafka itself, once an event reaches an external consumer that calls another API or writes to another database, that downstream system still needs its own idempotency handling, Kafka exactly-once does not extend past its own boundary.

> **Windowed deduplication**
> 
> Keeping a full history of every event ID ever seen is usually unnecessary. Most systems only need to dedupe within a bounded recent window (the last few hours), since a duplicate delivered days later is exceedingly rare and can be tolerated.

The seen-set for a windowed check needs to live somewhere fast and shared across every consumer instance, typically Redis, so that two different consumer processes checking the same event ID at nearly the same moment both see a consistent answer.

---

## 6. Scaling the Seen-Check: Bloom Filters

Checking "have I seen this before" against billions of items in a normal database gets slow and expensive. **A Bloom filter answers that question in a tiny fraction of the space, almost instantly.**

![Flowchart of a Bloom filter scaling the seen-check: an incoming id is checked against the Bloom filter first, skipping the database entirely when definitely new, falling back to a real lookup only when maybe seen.](images/deduplicating-data/1785236389940-485522108.png)

- **The property that makes it useful:** a Bloom filter can have false positives (says "maybe seen" for something new) but **never false negatives** (never wrongly says "definitely new" for something actually seen).
- **Practical use:** check the Bloom filter first. If it says "definitely not seen," skip the expensive database check entirely (this is the common case). If it says "maybe seen," fall back to a real lookup to confirm.
- This is exactly how systems like Chrome Safe Browsing and Medium recommendation dedup check billions of URLs or article ids cheaply.

#### 6.1 The actual memory savings

Concretely: tracking one million seen items in a normal hash set might need 40 or more megabytes (storing full keys or hashes). **A Bloom filter tuned for a 1% false positive rate** can track the same one million items in roughly 1.2 megabytes, over 30 times less memory, which is exactly why Bloom filters are the standard choice when the seen-set itself would otherwise be enormous.

#### 6.2 When you need to remove items: Cuckoo filters

A genuine limitation of Bloom filters: **you cannot remove an item once added** without risking corrupting the filter for other items sharing the same bits. If your use case needs to expire old entries from the seen-set (not just grow it forever), a **Cuckoo filter** is the standard alternative, it supports deletion at a modest cost in space efficiency compared to a Bloom filter.

#### 6.3 Deduplication across multiple servers

If deduplication logic runs independently on each of many servers with only a local, in-memory seen-set, **the same duplicate could slip through on a different server** than the one that saw it first. Just like rate limiting, deduplication at scale needs a shared store, Redis is the common choice, so "have I seen this" is answered consistently regardless of which server handles the request.

A Bloom filter can say "definitely not seen before" with certainty, or "possibly seen before" with some tunable false-positive rate, but it can never say "definitely seen before" on its own. Systems that need a hard guarantee pair a Bloom filter with a slower, authoritative check that only runs on the rare possible match.

---

## 7. Fuzzy Duplicates: Same Entity, Different Text

Sometimes duplicates are not byte-identical: **"John Smith, 123 Main St"** and **"Jon Smith, 123 Main Street"** are almost certainly the same person, but no hash or exact match will catch that.

![Flowchart of fuzzy duplicate detection: two similar but not identical text records are compared with a similarity score, then flagged for review above a threshold or treated as distinct below it.](images/deduplicating-data/1785236391852-708365950.png)

- **Edit distance (Levenshtein):** counts how many character changes turn one string into another.
- **Phonetic matching (Soundex, Metaphone):** catches names that sound alike but are spelled differently.
- **Fuzzy matching threshold:** above a similarity score, treat as a likely duplicate, often flagged for human review rather than auto-merged.
- **Use for:** CRM contact deduplication, e-commerce catalog merging, entity resolution across data sources.

#### 7.1 A worked entity resolution example

Consider two CRM records: "J. Smith, 555-1234" and "John Smith, (555) 123-4567". A naive exact match sees no similarity at all. **A proper entity resolution pipeline normalizes both first** (strip formatting from phone numbers, expand initials where possible) before scoring similarity, at which point the two records show a very high match score and get flagged for review or automatic merging.

- **Normalize first:** lowercase, strip punctuation, standardize phone/address formats before comparing.
- **Score multiple fields:** name similarity, phone match, address match, each contributing to an overall confidence score.
- **Set a review threshold:** very high confidence auto-merges; medium confidence queues for human review; low confidence is left alone.

#### 7.2 Common algorithms in practice

- Levenshtein distance: counts single-character edits (insert, delete, substitute) needed to transform one string into another
- Jaro-Winkler: tuned specifically for short strings like names, weighting matching prefixes more heavily
- Soundex/Metaphone: phonetic algorithms that group words by how they sound, catching Smith vs Smyth
- Cosine similarity on n-grams: breaks strings into overlapping character chunks and compares the overlap, robust to word reordering

Fuzzy matching trades precision for recall: techniques like MinHash or embedding similarity catch near-duplicates that exact hashing would miss entirely, at the cost of occasionally flagging two genuinely different items as a possible match, requiring a human or a confidence threshold to resolve the ambiguous cases.

---

## 8. Choosing Your Deduplication Strategy

![Decision tree for choosing a deduplication strategy based on the kind of duplicate: idempotency keys, event id plus store, content hashing, Bloom filters, or fuzzy matching.](images/deduplicating-data/1785236393507-201575038.png)

- **API request retried by a client:** idempotency keys. The standard for payments and order creation.
- **Queue redelivers the same event:** event id plus a processed-ids store.
- **Exact duplicate content** (files, logs): content hashing.
- **Billions of items to check, need to save space and time:** a Bloom filter in front of the real store.
- **Same real-world entity, different text** (names, addresses): fuzzy matching, usually with human review.

#### 8.1 A quick self-check

1. Is this a client retrying an API call? Idempotency key, always.
2. Is this a queue redelivering the same message? Event id plus a processed-ids store.
3. Is this exact duplicate file or record content? Content hashing.
4. Is the seen-set going to be enormous (billions of entries)? Add a Bloom filter in front of the real store.
5. Are these near-duplicate real-world entities with different text? Fuzzy matching with a human review step for uncertain cases.

- **Retried requests (payments, order creation):** idempotency keys, enforced at the API layer.
- **Exact duplicate records or files:** content hashing, checked against a store of known hashes.
- **High-volume event streams:** a Bloom filter as a fast first pass, backed by an authoritative store for the rare uncertain case.
- **Same real-world entity written differently:** fuzzy matching, usually with a human review step for low-confidence matches.

---

## 9. How to Answer This in an Interview

1. Say why duplicates are unavoidable: unreliable networks and at-least-once delivery, not a bug to eliminate.
2. Lead with idempotency keys for the classic "client retried my API" case, this is the most commonly expected answer.
3. Mention event ids and a processed-set for queue-based systems.
4. Bring up Bloom filters specifically when the interviewer pushes on scale ("what if there are billions of items?").
5. Note fuzzy matching only when the question is about entity resolution, not exact technical retries.

The unifying principle across every technique in this topic: identify what makes two things the SAME (an exact key, a content hash, or a fuzzy similarity score), then check against that identity before acting, rather than trusting that duplicate requests simply will not happen.

- Idempotency keys are the single most commonly expected answer in interviews for API-level duplicates
- A database unique constraint is a stronger guarantee than an application-level check-then-insert
- Bloom filters trade a small false-positive rate for massive memory savings at scale
- Fuzzy matching always needs a confidence threshold and usually a human review path for uncertain cases

It helps to explicitly separate exact duplicates (same bytes, solved by hashing or idempotency keys) from fuzzy duplicates (same real-world thing, different representation, solved by similarity matching), interviewers often probe specifically for whether you see this as two different problems rather than one.

## 10. Key Takeaways

- Duplicates are a natural consequence of unreliable networks and at-least-once delivery, so design for them.
- Idempotency keys make client retries safe: same key, same stored result, no double effect.
- Content hashing catches exact duplicate records and files.
- Event ids plus a processed-ids store handle queue redelivery.
- Bloom filters answer "have I seen this" cheaply at massive scale, with no false negatives.
- Fuzzy matching (edit distance, phonetic) catches near-duplicate real-world entities that exact matching misses.
- Pick the technique based on the KIND of duplicate: retried request, redelivered event, exact content, or fuzzy entity.

This pattern leans directly on Generating Unique IDs and Handling Failures: idempotency keys are really just client-generated unique IDs, and the whole reason retries need to be deduplication-safe traces back to the retry logic covered in Handling Failures.
