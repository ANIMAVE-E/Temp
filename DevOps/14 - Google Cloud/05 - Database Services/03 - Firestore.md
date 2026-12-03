# Firestore

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-firestore

Kartik was a DevOps engineer at a cloud kitchen brand in Hyderabad that ran 40 kitchens across the city. The order tracking screen in the app showed *Placed*, *Preparing*, *Out for delivery* and *Delivered*. To keep it fresh, the app asked the API for the order status every 5 seconds. On a normal evening about 30,000 people had the screen open, which meant around 6,000 requests per second hitting the API and a Cloud SQL read replica, almost all of them returning the same status as last time.

During a Friday dinner rush the replica fell 25 seconds behind, customers saw *Placed* while the rider was already at their door, and support got over 700 "where is my food" chats in an hour. The API fleet and the replica together were costing about ₹3.1 lakh a month, mostly to answer a question whose answer rarely changed. Kartik's lead asked a simple question: why does the phone keep asking, instead of being told when something changes? The answer the team landed on was Firestore.

![Map of this topic. At the top is Firestore. Below it are six parts: what Firestore is, a serverless document database. Data model, collections and documents. Queries and indexes, including composite indexes. Real time listeners, push instead of polling. Security and limits, covering rules, IAM and hotspots. And interview questions, what they really ask.](../images/gcp-firestore/1796026890167-295458108.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Firestore Actually Is

> 💡 **In one line**
> 
> Firestore is Google Cloud's serverless NoSQL document database that stores data as documents inside collections, scales automatically, and can push changes to web and mobile clients in real time.

There are no instances, nodes or disks to size. You create a database in a location, start writing documents, and Firestore scales reads and writes for you. You pay for document reads, writes and deletes, for stored data and for network egress, so an idle database costs almost nothing.

Firestore is also the database behind Firebase, which is why mobile developers often know it first. The same database is reachable from Firebase client SDKs for Android, iOS and the web, and from Google Cloud server client libraries for Python, Java, Go, Node.js and others.

A Firestore database runs in **Native mode** or **Datastore mode**. Native mode gives real time listeners, offline support and security rules, and it is the right choice for new apps. Datastore mode exists for server side workloads built on the older Datastore API. Firestore also has an **Enterprise edition** that adds MongoDB compatibility for teams that want to use MongoDB drivers.

| Need | Better choice | Why |
|---|---|---|
| App data per user, live updates to phones | Firestore | Documents, listeners, offline cache |
| Complex joins and reporting across tables | Cloud SQL | Full SQL and relational joins |
| Relational data at huge write scale | Spanner | Scales out with SQL and ACID |
| Billions of time series rows, very high throughput | Bigtable | Wide column store built for it |
| Sub millisecond cache for sessions | Memorystore | In memory Redis or Valkey |

---

## 2. The Data Model: Collections and Documents

A **document** is a set of fields, like a small JSON object, with a maximum size of 1 MiB. Field types include strings, numbers, booleans, timestamps, maps, arrays, geo points and references. A **collection** is a group of documents. A document can hold **subcollections**, which lets you nest related data without making a parent document huge.

![Data model from top to bottom. A collection called orders, shown in black, is a group of documents. Inside it is the document o_9f2c1, in yellow, with fields up to 1 MiB. Below it, side by side, are three fields: status set to PREPARING, a string. customerId set to u_81, a string. And createdAt, a timestamp. Under the document is a subcollection called events, holding one document per status change.](../images/gcp-firestore/1796026895471-959339447.png)

*Collections hold documents, documents hold fields and can hold subcollections.*

- **Collections have no schema:** two documents in `orders` can have different fields. The app, and your rules, keep data consistent.
- **Document IDs:** Firestore can generate random IDs, which spread writes well. Avoid IDs like `order_000001` that grow in sequence.
- **Design for the screen:** you cannot join collections, so store what one screen needs in one document, even if a few fields are repeated.

---

## 3. Creating a Database and Setting Protection

Kartik created the database in Mumbai, next to the rest of the stack. The location **cannot be changed** after creation, so it is the one decision to get right on day one.

```bash
gcloud firestore databases create \
  --location=asia-south1 \
  --type=firestore-native \
  --delete-protection \
  --enable-pitr
gcloud firestore databases list --format="table(name,locationId,type)"
```

*Without `--database`, this creates the `(default)` database. `--enable-pitr` keeps 7 days of history for point in time recovery.*

```plaintext
NAME                                         LOCATION_ID  TYPE
projects/kitchen-prod/databases/(default)    asia-south1  FIRESTORE_NATIVE
```

That is the listing from a project with one database; your project ID will differ. Next come scheduled backups and a TTL policy that removes old carts automatically.

```bash
gcloud firestore backups schedules create --database='(default)' \
  --recurrence=daily --retention=14d
gcloud firestore fields ttls update expireAt \
  --collection-group=carts --enable-ttl
```

*TTL deletes a document some time after the timestamp in its `expireAt` field passes, typically within a day, so it is for cleanup, not exact timing.*

---

## 4. Queries and Indexes

Every Firestore query is served from an index, which is why queries stay fast no matter how big the collection grows. Single field indexes are created automatically. A query that filters or sorts on several fields needs a **composite index**, which you define yourself.

```python
from google.cloud import firestore
from google.cloud.firestore_v1.base_query import FieldFilter

db = firestore.Client()

query = (
    db.collection("orders")
    .where(filter=FieldFilter("kitchenId", "==", "hyd-kondapur"))
    .where(filter=FieldFilter("status", "==", "PREPARING"))
    .order_by("createdAt", direction=firestore.Query.DESCENDING)
    .limit(20)
)

for doc in query.stream():
    print(doc.id, doc.get("status"))
```

*The kitchen dashboard query: the latest 20 orders being prepared in one kitchen.*

The first time this ran, it failed with an error, trimmed here, from the Python client:

```plaintext
google.api_core.exceptions.FailedPrecondition: 400 The query requires an index. You can create it here: https://console.firebase.google.com/v1/r/project/kitchen-prod/firestore/indexes?create_composite=...
```

The link builds the index in a click, but clicking in production is how configuration drifts. Kartik keeps indexes in a file in Git and deploys them with the Firebase CLI.

```json
{
  "indexes": [
    {
      "collectionGroup": "orders",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "kitchenId", "order": "ASCENDING" },
        { "fieldPath": "status", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": []
}
```

*firestore.indexes.json: field order matters and must match the query.*

---

## 5. Real Time Listeners: Push Instead of Polling

A **listener** subscribes to a document or a query. Firestore sends the current result once, then pushes a new snapshot every time a matching document changes. The mobile SDKs also keep a local cache, so the screen still shows the last known status when the phone loses signal.

![Real time flow in two rows. First row: the kitchen service updates the status. Firestore commits and indexes the write, in yellow. Firestore matches listeners to find who watches this document. Second row: the snapshot is pushed with security rules checked per user, in yellow. The customer screen updates in under a second, shown in black.](../images/gcp-firestore/1796026896339-515005378.png)

*One write fans out to every screen that is listening, with no polling.*

Here the kitchen service moves an order forward inside a transaction, so two cooks tapping at once cannot skip a step, while a listener prints each change. The Python listener stands in for the customer app.

```python
import threading

from google.cloud import firestore

db = firestore.Client()
order_ref = db.collection("orders").document("o_9f2c1")
done = threading.Event()


@firestore.transactional
def advance_status(transaction, ref, expected, new_status):
    snapshot = ref.get(transaction=transaction)
    if snapshot.get("status") != expected:
        return False
    transaction.update(ref, {
        "status": new_status,
        "updatedAt": firestore.SERVER_TIMESTAMP,
        "version": firestore.Increment(1),
    })
    return True


def on_change(doc_snapshots, changes, read_time):
    for doc in doc_snapshots:
        print(f"{read_time}: {doc.id} is now {doc.get('status')}")
        if doc.get("status") == "PREPARING":
            done.set()


watch = order_ref.on_snapshot(on_change)
advance_status(db.transaction(), order_ref, "PLACED", "PREPARING")
done.wait(timeout=10)
watch.unsubscribe()
```

```plaintext
2026-11-30 13:42:10.118342+00:00: o_9f2c1 is now PLACED
2026-11-30 13:42:10.402917+00:00: o_9f2c1 is now PREPARING
```

Run against a real database, the output looks like this; the times will differ. Billing follows changes: a listener is charged for the documents in its first result, and then one read for each document that changes, not for every 5 second poll.

---

## 6. Security Rules, IAM and Limits

Firestore has two doors. Server client libraries, like the Python code above, authenticate with IAM and a service account, and they are not checked by security rules. Mobile and web SDKs are checked by **security rules** on every request. A screen talking to the database directly makes rules your only line of defence.

```bash
cat > firestore.rules <<'EOF'
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /orders/{orderId} {
      allow read: if request.auth != null
                  && request.auth.uid == resource.data.customerId;
      allow write: if false;
    }
  }
}
EOF
firebase deploy --only firestore:rules,firestore:indexes
```

*Customers can read only their own orders. All writes come from the backend through IAM.*

```plaintext
=== Deploying to 'kitchen-prod'...

i  deploying firestore
i  firestore: reading indexes from firestore.indexes.json...
i  cloud.firestore: checking firestore.rules for compilation errors...
✔  cloud.firestore: rules file firestore.rules compiled successfully
i  firestore: deploying indexes...
✔  firestore: deployed indexes in firestore.indexes.json successfully
✔  firestore: released rules firestore.rules to cloud.firestore

✔  Deploy complete!
```

| Limit or guideline | Value | What it means for you |
|---|---|---|
| Maximum document size | 1 MiB | Move long lists into a subcollection |
| Sustained writes to one document | About 1 per second | Use distributed counters for hot totals |
| Writes with a sequential indexed field | About 500 per second per collection | Avoid ever increasing values in indexed fields, or exempt them |
| New traffic ramp | 500/50/5 rule | Start at 500 ops per second, add 50% every 5 minutes |
| Daily free quota | 50,000 reads, 20,000 writes, 20,000 deletes, 1 GiB | Enough to learn and prototype |

> 💡 **Why rules matter so much**
> 
> With a REST API, a bug in auth is hidden behind your server. With Firestore, the client talks to the database directly, so a rule like `allow read, write: if true` publishes your whole database to anyone who opens the app's network tab.

---

## 7. Kartik's Friday Rush, Replayed Properly

1. **Write path:** the order service still owns orders in Cloud SQL, and on every status change it also writes the status document to Firestore.
2. **Read path:** the app drops the 5 second poll and attaches a listener to `orders/{id}`.
3. **Security:** rules allow each customer to read only their own order, and nothing else.
4. **Load:** 6,000 polling requests per second turn into a few hundred status writes per second during the rush.
5. **Result:** status changes reach phones in under a second, and the replica lag alarm stays quiet.
6. **Cost:** the tracking API fleet shrinks from 12 VMs to 2, and the monthly bill for tracking drops by more than half.

---

## 8. Common Myths

**✅ Pros**

- Reality: Firestore supports ACID transactions and batched writes across documents.
- Reality: it runs production apps with millions of users and scales without capacity planning.
- Reality: every query uses an index, so performance depends on result size, not collection size.
- Reality: server libraries use IAM, and rules protect direct client access.

**❌ Cons**

- Myth: NoSQL means Firestore has no transactions.
- Myth: Firestore is only for hobby projects and prototypes.
- Myth: queries get slower as a collection grows to millions of documents.
- Myth: security rules also restrict your backend service account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving test mode rules in production | Anyone can read or change data | Write real rules and test them in the emulator |
| Polling with get() every few seconds | Read bill grows with every poll | Use a listener |
| One counter document for all likes | Writes beyond about 1 per second get contention | Use distributed counters |
| Creating indexes by clicking error links | Dev and prod indexes drift apart | Keep firestore.indexes.json in Git |
| Picking the wrong location | Location cannot be changed later | Choose the region next to your users and backend |
| Deeply nested arrays of orders in a user document | Document hits 1 MiB and every read is heavy | Use a subcollection |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Firestore? | Serverless document database, collections and documents, real time listeners |
| Native mode vs Datastore mode? | Native has listeners, offline support and rules; Datastore mode for server side Datastore apps |
| Why did my query fail with an index error? | Multi field filters and sorts need a composite index |
| How do you secure client access? | Security rules with request.auth, tested in the emulator; IAM for servers |
| When not to use Firestore? | Heavy joins, ad hoc reporting, very high writes to one document |

#### A weak answer and a strong one

> Firestore is Firebase's database. It is NoSQL so it is fast and scales automatically.

> Firestore is a serverless document database. I model data by screen, use listeners instead of polling, keep composite indexes in Git and lock client access with security rules. We moved an order tracking screen from 5 second polling to listeners and cut thousands of requests per second to a few hundred writes, while Cloud SQL stayed the system of record.

The strong answer shows when Firestore fits, how it is secured, and that it can sit beside a relational database.

---

## 11. Try This Today

Everything here fits in the free daily quota.

- **Create:** a Native mode database in a new project with `gcloud firestore databases create --location=asia-south1`.
- **Write:** a few order documents from Cloud Shell using the Python client.
- **Listen:** run the listener script, then change a status in the console and watch it print.
- **Break a query:** run the three field query, read the index error, and fix it with `firestore.indexes.json`.
- **Test rules:** run the Firebase emulator suite locally and check that one user cannot read another user's order.

---

## 12. Key Takeaways

- Firestore is a serverless document database: collections, documents up to 1 MiB, and subcollections.
- Listeners push changes to clients, which replaces polling and cuts cost.
- Multi field queries need composite indexes; keep them in code.
- Security rules guard client access, IAM guards server access.
- Watch hot documents, sequential indexed fields and the one time location choice.
- Next up is **Bigtable**, which covers Google's wide column database for massive time series and analytics workloads.
