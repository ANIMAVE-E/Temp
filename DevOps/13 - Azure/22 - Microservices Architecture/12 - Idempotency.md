# Idempotency

*Azure › Microservices Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-idempotency

Harsh was the only platform engineer at a wallet and bill payments startup in Pune. The backend was a set of small services on Azure: a Wallet API on App Service, an Azure Functions app that credited money, and an Azure Service Bus queue in between. Then one Tuesday evening, during a routine deployment of the Functions app, the support inbox filled up. Customers were writing in with screenshots: they had added ₹500 to their wallet once, and the balance showed ₹1,000.

By midnight the count was clear. 312 top ups had been credited twice, a little over ₹1.8 lakh of money the company had not received. Nothing had crashed in a dramatic way. The deployment restarted the function workers while they were holding messages, Service Bus redelivered those messages as it is designed to do, and the code credited the wallet again. On top of that, the mobile app retried any request that took longer than 10 seconds, and a slow database that evening had produced a few duplicate API calls too.

The next morning finance asked Harsh how to make sure this never happens again, even if a server dies mid payment. The answer is **idempotency**.

![Map of this topic. At the top is a black header node, Idempotency, pointing to six parts. The one line idea, same request, same result. Why duplicates happen, retries and at least once delivery. Idempotency keys, safe API retries. Service Bus dedup, MessageId in a time window. Idempotent consumer, unique key plus transaction. And interview questions, what they really ask.](../images/azure-idempotency/1796034414755-5483650.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Idempotency Actually Means

> 💡 **In one line**
> 
> An operation is idempotent when doing it once or doing it many times leaves the system in the same final state, so a retry can never cause a second charge, a second email or a second order.

Setting a wallet balance to ₹1,000 is idempotent: run it five times and the balance is still ₹1,000. Adding ₹500 to a wallet is not: run it five times and you have given away ₹2,000. Most business actions look like the second kind, so we have to make them safe on purpose.

Idempotency does not mean the request runs only once. Networks, queues and servers will deliver some requests twice. Idempotency means the *effect* happens only once, no matter how many copies arrive.

---

## 2. Why Duplicates Happen on Azure

Harsh's first instinct was to look for a bug. There was no bug in the usual sense. Every Azure messaging service promises **at least once** delivery, not exactly once, because that is the only promise a distributed system can keep when machines fail.

| Source of the duplicate | How it happens | Who must handle it |
|---|---|---|
| Client retries | The app times out and sends the same POST again, but the first one already succeeded | The API, using an idempotency key |
| Service Bus peek lock | A consumer crashes or its lock expires before it completes the message, so the message is delivered again | The consumer code |
| Azure Functions retries | The Service Bus trigger abandons a failed message and it comes back, up to the max delivery count (10 by default) | The consumer code |
| Event Grid | Delivery is at least once, with retries using exponential backoff for up to 24 hours by default | The event handler, using the event id |
| Producer resends | The sender gets a network error after Service Bus accepted the message and sends it again | Service Bus duplicate detection |
| API gateway retry policies | An Azure API Management retry policy replays a request to the backend | The backend API |

Retries are a reliability feature. You cannot switch them off. You can only make every receiver safe to retry.

---

## 3. Which HTTP Methods Are Already Idempotent

HTTP itself defines some methods as idempotent. This matters because gateways, SDKs and browsers treat them differently when they retry.

| Method | Idempotent by definition? | Example | What to watch |
|---|---|---|---|
| GET | Yes, and also safe | GET /wallets/u_88231 | Should never change data |
| PUT | Yes | PUT /wallets/u_88231/limit with a full value | Send the full new state, not a change |
| DELETE | Yes | DELETE /cards/c_19 | A second call may return 404, but the state is the same |
| POST | No | POST /topups | Needs an idempotency key from the client |
| PATCH | Not guaranteed | PATCH with "balance += 500" | Only safe if it sets values instead of adding |

---

## 4. Idempotency Keys at the API

For a POST that moves money, the client generates a unique key, usually a UUID, once per user action and sends it in a header. A header named `Idempotency-Key` is the common convention, and an IETF draft describes it. If the same key arrives again, the API returns the saved response instead of doing the work again.

![Flow of an idempotent API call from top to bottom. The mobile app sends POST /topups with an Idempotency-Key header. The Wallet API on Azure App Service receives it. A yellow decision asks whether the key was seen before. If yes, the API returns the saved response, shown in black, and there is no second charge. If no, the API processes the top up and saves the key with its response, ending in a black 201 Created node, with the response kept for 24 hours.](../images/azure-idempotency/1796034415526-794375173.png)

*The key turns a dangerous retry into a cheap lookup.*

```bash
curl -i -X POST https://api.example.com/v1/topups \
  -H "Content-Type: application/json" \
  -H "Idempotency-Key: 4b7e9c2a-1f3d-4c8e-9a51-0d6f2e8b7c13" \
  -d '{"userId":"u_88231","amount":500}'
```

*Run it twice with the same key. Create the key once per tap of Pay, not once per retry.*

This is what Harsh saw from the team's staging API after the fix. The `idempotent-replayed` header is one the team added themselves so that support can spot replays in logs; your API may not have it.

```plaintext
HTTP/2 201
content-type: application/json

{"topupId":"tp_7731","status":"credited","amount":500}

HTTP/2 201
content-type: application/json
idempotent-replayed: true

{"topupId":"tp_7731","status":"credited","amount":500}
```

Three rules make keys work in production:

- **Store the key with the result:** in a table with a unique constraint on the key, for example in Azure SQL Database or Azure Cosmos DB, and keep it for a fixed time such as 24 hours.
- **Compare the request body:** if the same key comes with a different amount, reject it. The draft suggests 422 for a reused key with a different payload.
- **Handle in flight requests:** if a retry arrives while the first call is still running, return 409 Conflict and let the client try again shortly, instead of running both.

---

## 5. Service Bus Duplicate Detection

The second layer sits in the queue. Azure Service Bus can remember the `MessageId` of every message sent in a time window and silently drop any later message with the same id. The producer has to set a meaningful MessageId, such as `topup-` plus the order id; a random id per send defeats the feature.

```bash
az servicebus queue create \
  --resource-group rg-wallet-prod \
  --namespace-name sb-wallet-prod-cin \
  --name wallet-topups \
  --enable-duplicate-detection true \
  --duplicate-detection-history-time-window PT30M \
  --max-delivery-count 10
```

*Creates a queue that drops repeated MessageIds for 30 minutes. The window uses ISO 8601 duration format.*

```bash
az servicebus queue show \
  --resource-group rg-wallet-prod \
  --namespace-name sb-wallet-prod-cin \
  --name wallet-topups \
  --query "{duplicateDetection:requiresDuplicateDetection, maxDeliveryCount:maxDeliveryCount}"
```

```plaintext
{
  "duplicateDetection": true,
  "maxDeliveryCount": 10
}
```

Harsh's team manages infrastructure with Terraform, so the same queue went into code:

```hcl
resource "azurerm_servicebus_namespace" "wallet" {
  name                = "sb-wallet-prod-cin"
  location            = "centralindia"
  resource_group_name = "rg-wallet-prod"
  sku                 = "Standard"
}

resource "azurerm_servicebus_queue" "topups" {
  name                                    = "wallet-topups"
  namespace_id                            = azurerm_servicebus_namespace.wallet.id
  requires_duplicate_detection            = true
  duplicate_detection_history_time_window = "PT30M"
  max_delivery_count                      = 10
  lock_duration                           = "PT1M"
}
```

*Duplicate detection needs the Standard or Premium tier. Basic does not support it.*

> **Note**
> 
> You cannot turn duplicate detection on or off after a queue or topic is created. The window can be set from 20 seconds up to 7 days. If you forget it on day one, you create a new queue and move producers and consumers across.

The sender side in Python, using the `azure-servicebus` package, sets the id explicitly:

```python
import json
import os

from azure.servicebus import ServiceBusClient, ServiceBusMessage


def send_topup(order_id, user_id, amount):
    body = json.dumps({"orderId": order_id, "userId": user_id, "amount": amount})
    with ServiceBusClient.from_connection_string(os.environ["SERVICEBUS_CONN"]) as client:
        with client.get_queue_sender("wallet-topups") as sender:
            sender.send_messages(ServiceBusMessage(body, message_id=f"topup-{order_id}"))
```

*The same order always produces the same MessageId, so a resend inside the window is dropped by Service Bus.*

---

## 6. The Idempotent Consumer

Duplicate detection only covers repeats from the *sender* inside the window. It does nothing when Service Bus itself redelivers a message after a consumer crash, which was exactly Harsh's deployment problem. So the consumer must protect itself too.

![Pipeline in two rows. Top row from left to right: the producer builds the MessageId from the order id. Service Bus, in yellow, drops repeats. The Function reads with peek lock and may redeliver. Second row: a yellow SQL transaction marks the message id and credits the wallet together. It ends in a black node, money moves once, repeats are skipped.](../images/azure-idempotency/1796034416544-129573693.png)

*The queue drops sender repeats. The consumer drops redeliveries.*

The safe pattern is to record the message id and do the real work in **one database transaction**. Harsh created a table `processed_messages` in Azure SQL Database with `message_id` as its primary key, and changed the Python function like this:

```python
import json
import logging
import os

import azure.functions as func
import pyodbc

app = func.FunctionApp()


def apply_topup(conn, message_id, user_id, amount):
    cur = conn.cursor()
    try:
        cur.execute("INSERT INTO processed_messages (message_id) VALUES (?)", message_id)
    except pyodbc.IntegrityError:
        conn.rollback()
        return False
    cur.execute("UPDATE wallets SET balance = balance + ? WHERE user_id = ?", amount, user_id)
    conn.commit()
    return True


@app.service_bus_queue_trigger(arg_name="msg", queue_name="wallet-topups", connection="SERVICEBUS_CONN")
def topup(msg: func.ServiceBusMessage):
    data = json.loads(msg.get_body())
    with pyodbc.connect(os.environ["SQL_CONN"]) as conn:
        if apply_topup(conn, msg.message_id, data["userId"], data["amount"]):
            logging.info("credited %s", msg.message_id)
        else:
            logging.info("duplicate %s skipped", msg.message_id)
```

*pyodbc does not autocommit by default, so the insert and the balance update commit together or not at all.*

If the worker dies after the commit but before Service Bus hears about it, the message comes back. The insert hits the primary key, the function logs a skip and completes the message. If the worker dies before the commit, nothing was saved, so the retry does the work properly. Either way the money moves exactly once.

With Azure Cosmos DB, use the message id as the document `id`: a second `create_item` with the same id and partition key fails with a 409 conflict.

---

## 7. Harsh's Fix, Step by Step

1. **Count the damage:** query the wallet ledger for top ups with the same order id credited more than once, and reverse the 312 extra credits with proper ledger entries.
2. **Add keys to the app:** the mobile team generates one UUID per tap of Pay and reuses it on every retry.
3. **Store keys in the API:** a unique index on the key in Azure SQL, with the saved response kept for 24 hours.
4. **Recreate the queue:** a new `wallet-topups` queue with duplicate detection and a 30 minute window, since the setting cannot be added later.
5. **Make the consumer idempotent:** the processed_messages insert and the balance update in one transaction.
6. **Prove it:** in staging, kill the Functions app mid batch and replay 1,000 messages twice, then check that balances match the ledger.

> 💡 **What changed**
> 
> Harsh did not try to stop retries. The deployment still restarts workers and the app still retries slow calls. The next release went out on a busy Friday evening, Service Bus redelivered 41 messages during the restart, and all 41 were logged as skipped duplicates. Not a single rupee was credited twice.

---

## 8. Common Myths

**✅ Pros**

- Reality: Azure messaging promises at least once delivery, so your code must expect duplicates.
- Reality: Service Bus duplicate detection only catches sender repeats inside its window.
- Reality: an idempotency check and the real work must commit together, or a crash can lose or repeat work.
- Reality: idempotency keys come from the client once per user action, not from the server per request.

**❌ Cons**

- Myth: Service Bus delivers every message exactly once.
- Myth: turning on duplicate detection makes consumers safe.
- Myth: checking a cache for "already done" before working is enough.
- Myth: the API can generate the key itself when the request arrives.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Random MessageId on every send | Duplicate detection never sees a repeat | Build the id from a business key like the order id |
| New idempotency key on each retry | Every retry looks like a new payment | Create the key once per user action and reuse it |
| Marking done before doing the work | A crash in between loses the payment forever | Write the marker and the change in one transaction |
| Using PATCH with increments | Retries add the amount again | Set absolute values or add a key |
| Keeping keys forever | The table grows without limit | Expire keys after a fixed window such as 24 hours |

---

## 10. Interview Questions on This Topic

Idempotency comes up in almost every microservices or payments interview, often as a follow up to a question about retries.

| Question | What a strong answer includes |
|---|---|
| What is idempotency? | Same final state whether the operation runs once or many times |
| Which HTTP methods are idempotent? | GET, PUT, DELETE by definition, POST not, and why PATCH depends on the handler |
| How do you make a POST payment safe to retry? | Client generated key, unique storage, saved response, body check, 409 for in flight |
| Does Service Bus give exactly once delivery? | No, at least once; duplicate detection by MessageId in a window, plus an idempotent consumer |
| A consumer crashed after writing to the database. What happens? | The message is redelivered, so the write must be guarded by a unique key in the same transaction |

#### A weak answer and a strong one

> Idempotency means a request only runs once. We turn on duplicate detection in Service Bus so messages are not repeated.

> Idempotency means repeating an operation leaves the same final state. Azure messaging is at least once, so I protect each layer: the client sends an Idempotency-Key on POSTs and the API stores it with the response, Service Bus duplicate detection drops sender repeats by MessageId, and the consumer inserts the message id and does its update in one SQL transaction. In my last project that stopped double wallet credits during deployments.

The strong answer knows delivery is at least once and explains why the check and the work commit together.

---

## 11. Try This Today

You can see idempotency in action in under an hour without spending money.

- **Build locally:** write a tiny Python function that adds an amount to a SQLite table, call it twice with the same message id, and see the balance double.
- **Fix it:** add a `processed_messages` table with a primary key, wrap the insert and the update in one transaction, and run it twice again.
- **Break it on purpose:** raise an exception after the insert but before the commit, then retry, and confirm the balance is still right.
- **Read the docs:** open the Azure Service Bus duplicate detection page on Microsoft Learn and note the tier and window limits.

---

## 12. Key Takeaways

- Idempotent means doing it many times has the same effect as doing it once.
- Azure Service Bus, Event Grid and Functions retries are all at least once, so duplicates are normal.
- POST requests that move money need a client generated idempotency key stored with the response.
- Service Bus duplicate detection drops sender repeats by MessageId, but must be enabled when the queue is created.
- Consumers stay safe by writing the message id and the business change in one transaction.
- Next up is **Cloud Migration Fundamentals**, which explains how teams plan and move existing applications from data centres to Azure without breaking them.
