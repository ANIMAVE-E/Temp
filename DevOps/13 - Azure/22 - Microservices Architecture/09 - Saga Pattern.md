# Saga Pattern

*Azure › Microservices Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-saga-pattern

Aadhya was a platform engineer at an online pharmacy in Pune that delivered medicines to about 60,000 customers a month. The backend ran as four microservices on Azure Container Apps: orders in Azure SQL, inventory in Cosmos DB, a payment service in front of the payment gateway, and a delivery service that booked couriers through a partner API. The order flow was a simple chain of HTTP calls, one service calling the next.

One Sunday evening in flu season the courier partner API went down for 70 minutes. By then 640 orders had already reserved stock and captured payment, and then simply stopped at the courier step. Nothing rolled back. Customers had paid about ₹4.1 lakh for medicines that were not coming, the support team got 1,100 tickets, and the finance team spent three days refunding orders by hand from a spreadsheet. In the review meeting someone asked for "one big transaction across all four services". Aadhya knew that was not possible, and went looking for the pattern that does work: the saga.

![Map of this topic. A black header node labelled Saga Pattern points to a dashed box with six parts. What a saga is, local steps plus undo, in yellow. Why not 2PC, no shared transaction. Orchestration, a Durable Functions saga. Choreography, Service Bus events. Good compensations, idempotent and semantic undo, in yellow. And interview questions, what they really ask, in grey.](../images/azure-saga-pattern/1796034420524-217382507.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Saga Pattern Is

> 💡 **In one line**
> 
> A saga is a business transaction split into a sequence of local transactions, one per service, where every step that can be undone has a compensating action, so a failure part way through is handled by running the compensations in reverse instead of leaving data half done.

Each service commits its own step in its own database, straight away. There is no global lock and no shared commit. If step three fails, the saga does not "roll back" in the database sense. It runs new forward actions that cancel the effect of steps one and two: a refund cancels a charge, a stock release cancels a reservation.

The idea comes from a 1987 database paper by Hector Garcia Molina and Kenneth Salem, and it fits microservices well because every service owns its data.

> A saga gives you eventual consistency with a plan for failure. It does not give you isolation, and you must design for that.

---

## 2. Why a Distributed Transaction Will Not Save You

The classic answer to "update several databases together" is two phase commit (2PC): a coordinator asks every participant to prepare, then tells all of them to commit. It works inside one database engine or with tightly linked resources. Across Aadhya's services it falls apart.

| Problem with 2PC here | What it means in practice |
|---|---|
| Different stores | Azure SQL, Cosmos DB and a payment gateway cannot join one shared commit |
| External APIs | A courier partner or payment gateway has no prepare and commit step |
| Locks held across the network | One slow service blocks rows in every other service |
| Coordinator failure | Participants can be stuck in doubt until it recovers |
| Tight coupling | Every service must be up at the same moment for any order to succeed |

The previous topic on distributed transactions showed these limits. A saga accepts that each step commits alone, and adds a reliable way to finish or undo the whole business action.

---

## 3. Two Ways to Run a Saga: Orchestration and Choreography

There are two styles, and both are common on Azure.

- **Orchestration:** one component, the orchestrator, holds the saga logic. It calls each service, waits for the result and decides the next step or the compensations. On Azure this is usually Durable Functions, Logic Apps, or Dapr Workflow on Azure Container Apps.
- **Choreography:** there is no central brain. Each service listens for events, does its local step and publishes a new event. Other services react to that. On Azure the events usually travel through Service Bus topics or Event Grid.

|  | Orchestration | Choreography |
|---|---|---|
| Where the flow lives | In one orchestrator | Spread across services |
| Visibility | One place shows the state of every order | You rebuild the story from events and logs |
| Coupling | Orchestrator knows every service | Services only know event names |
| Good for | Many steps, branching, timeouts | Two or three simple steps |
| Typical Azure tools | Durable Functions, Logic Apps, Dapr Workflow | Service Bus topics, Event Grid |
| Main risk | Orchestrator becomes a god service | Cyclic, hard to trace event chains |

---

## 4. Orchestration on Azure with Durable Functions

Aadhya picked orchestration for the order flow, because it had three steps, retries and a clear undo order. Durable Functions lets you write the orchestrator as ordinary code. The framework saves every step to a task hub in Azure Storage (or another configured backend), so if the function app restarts in the middle of an order, the orchestrator replays its history and carries on from the last completed step.

![Orchestrated saga on Azure. A black node, the Order API receiving POST /api/orders, starts a yellow node, the Durable orchestrator that runs order_saga. The orchestrator calls three white activity nodes: reserve_stock against Cosmos DB inventory, charge_payment against the payment gateway, and book_courier against the courier partner API.](../images/azure-saga-pattern/1796034422254-16082341.png)

*The orchestrator owns the order of steps. Services only do their own local work.*

```python
import azure.functions as func
import azure.durable_functions as df

app = df.DFApp(http_auth_level=func.AuthLevel.FUNCTION)

STEPS = [
    ("reserve_stock", "release_stock"),
    ("charge_payment", "refund_payment"),
    ("book_courier", None),
]


@app.route(route="orders")
@app.durable_client_input(client_name="client")
async def start_order(req: func.HttpRequest, client):
    order = req.get_json()
    instance_id = await client.start_new("order_saga", order["orderId"], order)
    return client.create_check_status_response(req, instance_id)


@app.orchestration_trigger(context_name="context")
def order_saga(context: df.DurableOrchestrationContext):
    order = context.get_input()
    retry = df.RetryOptions(first_retry_interval_in_milliseconds=5000, max_number_of_attempts=3)
    undo_list = []
    for action, undo in STEPS:
        try:
            yield context.call_activity_with_retry(action, retry, order)
        except Exception:
            for undo_step in reversed(undo_list):
                yield context.call_activity_with_retry(undo_step, retry, order)
            return {"orderId": order["orderId"], "status": "cancelled", "failedStep": action}
        if undo:
            undo_list.append(undo)
    return {"orderId": order["orderId"], "status": "confirmed"}


@app.activity_trigger(input_name="order")
def book_courier(order: dict) -> str:
    return f"courier booked for {order['orderId']}"
```

*function_app.py with the Python v2 programming model. The other activities (reserve_stock, release_stock, charge_payment, refund_payment) follow the same shape as book_courier and call their own service.*

Read the orchestrator line by line. `STEPS` pairs every action with its compensation. Each action runs with up to three attempts, five seconds apart. Only after an action succeeds is its undo added to `undo_list`. If an action still fails after its retries, the loop runs the collected compensations in reverse order and returns a cancelled result. The last step has no compensation because nothing comes after it.

Calling the status URL that `create_check_status_response` returns, for an order where the courier API was down, gives JSON like this. Your IDs and times will differ.

```plaintext
{
  "name": "order_saga",
  "instanceId": "ORD-48213",
  "runtimeStatus": "Completed",
  "input": "{\"orderId\": \"ORD-48213\", \"amount\": 1240}",
  "customStatus": null,
  "output": {"orderId": "ORD-48213", "status": "cancelled", "failedStep": "book_courier"},
  "createdTime": "2026-11-29T15:42:10Z",
  "lastUpdatedTime": "2026-11-29T15:42:41Z"
}
```

Notice that `runtimeStatus` is *Completed*, not Failed. The saga did its job: it cancelled the order cleanly. The business result lives in `output`, so dashboards should alert on cancelled orders, not only on failed instances.

---

## 5. Choreography on Azure with Service Bus

For a smaller flow, or when teams want no central component, choreography works with one Service Bus topic and one filtered subscription per service. Topics need the Standard or Premium tier; Basic has queues only.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG=rg-pharmacy-prod
NS=sb-medkart-prod
TOPIC=order-events

az servicebus namespace create --resource-group "$RG" --name "$NS" --location centralindia --sku Standard
az servicebus topic create --resource-group "$RG" --namespace-name "$NS" --name "$TOPIC"

listen() {
  az servicebus topic subscription create --resource-group "$RG" --namespace-name "$NS" \
    --topic-name "$TOPIC" --name "$1" --max-delivery-count 10
  az servicebus topic subscription rule delete --resource-group "$RG" --namespace-name "$NS" \
    --topic-name "$TOPIC" --subscription-name "$1" --name "\$Default"
  az servicebus topic subscription rule create --resource-group "$RG" --namespace-name "$NS" \
    --topic-name "$TOPIC" --subscription-name "$1" --name events \
    --filter-sql-expression "$2"
}

listen inventory-svc "eventType IN ('OrderPlaced', 'PaymentFailed', 'CourierFailed')"
listen payment-svc "eventType IN ('StockReserved', 'CourierFailed')"
listen delivery-svc "eventType = 'PaymentCaptured'"
```

*Every new subscription gets a $Default rule that matches all messages, so the script deletes it and adds a SQL filter on the eventType property.*

The flow becomes a chain of events: the order service publishes `OrderPlaced`, inventory reserves stock and publishes `StockReserved`, payment charges and publishes `PaymentCaptured`, delivery books a courier. If delivery fails it publishes `CourierFailed`, and both payment and inventory react by running their compensations. A message that keeps failing moves to the dead letter queue after 10 delivery attempts.

To see where messages are piling up, list the counts per subscription. This output is from a namespace during the courier outage; your numbers will differ.

```bash
az servicebus topic subscription list --resource-group rg-pharmacy-prod --namespace-name sb-medkart-prod \
  --topic-name order-events \
  --query "[].{name:name, active:countDetails.activeMessageCount, deadLetter:countDetails.deadLetterMessageCount}" -o table
```

```plaintext
Name           Active    DeadLetter
-------------  --------  ------------
delivery-svc   0         2
inventory-svc  0         0
payment-svc    3         0
```

---

## 6. Designing Compensations That Actually Work

The saga is only as good as its compensations. Most saga bugs live here, not in the happy path.

- **Make every step idempotent:** Service Bus and Durable Functions retries mean a step can run twice. Use the order ID as an idempotency key so a second charge or second refund is ignored.
- **Compensate semantically:** you cannot un-send an SMS or un-capture money. A compensation is a new action: a refund, a cancellation message, a stock release.
- **Compensations must not give up:** retry them with backoff and alert a human if they keep failing. A failed refund is worse than a failed order.
- **Order the steps by risk:** put steps that are easy to undo first and the hard to undo step, often called the pivot, last. After the pivot succeeds the saga only moves forward.
- **Use semantic locks:** mark the order as `PENDING` while the saga runs, so other requests and reports know it is not final yet.

> 💡 **Sagas have no isolation**
> 
> While a saga is running, other users can see its half finished state, such as stock that is reserved for an order that will be cancelled a minute later. That is the price of giving up a global transaction. Statuses like PENDING, commutative updates and rereading values before the pivot step keep this from hurting users.

---

## 7. Aadhya's Order Flow, Replayed Properly

Three weeks after the outage, the courier partner went down again for 40 minutes. This time the saga handled it.

![Compensation flow in two rows. Top row from left to right: stock reserved, step 1 done. Payment charged, step 2 done. Courier booking fails after 3 tries, in yellow. An arrow leads to the bottom row: refund payment, undo step 2, in yellow. Release stock, undo step 1. Order cancelled, customer told in minutes, in black.](../images/azure-saga-pattern/1796034423396-270963008.png)

*Compensations run in the reverse order of the steps that succeeded.*

1. **Start:** the Order API stores the order as `PENDING` and starts `order_saga` with the order ID as the instance ID.
2. **Steps 1 and 2:** stock is reserved in Cosmos DB and the payment is charged, each with the order ID as its idempotency key.
3. **Step 3 fails:** `book_courier` fails three times, five seconds apart.
4. **Compensate:** the orchestrator calls `refund_payment`, then `release_stock`.
5. **Finish:** the order becomes `CANCELLED` and the customer gets an SMS within about a minute.
6. **Watch:** an Azure Monitor alert fires when cancelled orders cross 20 in 10 minutes, so the team knows a partner is down.

212 orders were cancelled and refunded automatically during those 40 minutes. Support got 35 tickets instead of 1,100, and finance did no manual refunds at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: a saga gives eventual consistency, and users can briefly see in between states.
- Reality: compensations are new business actions such as refunds, not database rollbacks.
- Reality: choreography suits short flows; long flows are easier to run with an orchestrator.
- Reality: retries and duplicates are normal, so every step and compensation must be idempotent.

**❌ Cons**

- Myth: a saga is just a distributed transaction with a new name.
- Myth: a compensation simply rolls back the database row.
- Myth: choreography is always better because there is no central service.
- Myth: once the happy path works, the saga is finished.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No compensation for a step | Money or stock stays stuck when a later step fails | Pair every step with an undo before writing code |
| Non idempotent steps | A retry charges the customer twice | Use the order ID as an idempotency key |
| Irreversible step placed first | An SMS or email goes out for an order that gets cancelled | Put the pivot and notifications last |
| Alerting only on failed instances | Cancelled sagas look healthy in Durable Functions | Alert on business outcomes like cancelled orders |
| Calling APIs or random values in the orchestrator | Replay gives different results and breaks the instance | Keep orchestrators deterministic; do I/O in activities |

---

## 10. Interview Questions on This Topic

Sagas come up in almost every microservices design round, often right after a question about distributed transactions.

| Question | What a strong answer includes |
|---|---|
| What is the saga pattern? | Local transactions per service, compensations in reverse on failure, eventual consistency |
| Orchestration or choreography? | Trade offs in visibility and coupling, when each fits, Azure tools for each |
| Why not use 2PC? | Different stores, external APIs, locks across the network, coordinator failure |
| What makes a good compensation? | Idempotent, semantic, retried until it succeeds, alerted when stuck |
| What anomalies can a saga cause? | No isolation, dirty reads of PENDING data, fixes like semantic locks |

#### A weak answer and a strong one

> A saga is when you roll back all the services if something fails, like a transaction across microservices.

> A saga splits one business action into local transactions, one per service, each with a compensating action. If step three fails, we run the compensations for steps two and one in reverse. On Azure I built it with Durable Functions as the orchestrator, every step idempotent on the order ID, and the irreversible courier booking last. It gives eventual consistency, so the order stays PENDING until the saga ends.

The strong answer explains compensation instead of rollback, names a real Azure tool, mentions idempotency and isolation, and sounds like the candidate has run one.

---

## 11. Try This Today

Build a tiny saga on your laptop in about 45 minutes, at no cost.

- **Set up:** install Azure Functions Core Tools and Azurite, the local Azure Storage emulator, then create a Python function app with `func init saga-lab --python`.
- **Write:** add the orchestrator from section 4 and five activities that just log and return a string. Make `book_courier` raise an exception.
- **Run:** start Azurite, run `func start`, and POST an order like `{"orderId": "T1", "amount": 500}` to the orders route.
- **Check:** open the status URL and confirm the output says cancelled, and that the logs show refund before release.
- **Stretch:** remove the exception and confirm the same order now completes as confirmed.

---

## 12. Key Takeaways

- A saga is a chain of local transactions, each with a compensating action that runs in reverse on failure.
- Two phase commit does not work across different stores and external APIs, which is why sagas exist.
- Orchestration with Durable Functions suits longer flows; choreography over Service Bus topics suits short ones.
- Every step and every compensation must be idempotent, and the hard to undo step goes last.
- Sagas give eventual consistency, not isolation, so use PENDING states and alert on business outcomes.
- Next up is **Timeout**, which shows how to stop one slow service from holding every caller hostage.
