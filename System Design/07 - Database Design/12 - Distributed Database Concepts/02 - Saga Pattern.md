# Saga Pattern

*Database Design › Distributed Database Concepts*

Source: https://algorithmxlr8.io/database-design/saga-pattern

One checkout often touches a stock service and a payment service and a courier service. Each has its own database so no single ACID transaction can wrap all three.

![A saga runs local steps in order and undoes finished ones in reverse when a later step fails](../images/saga-pattern/overview.png)

*Each step has an undo that runs backwards on failure.*

You will see why two phase commit is rarely used and how a saga keeps the business correct with steps and compensations.

---

## 1. Understanding the Words

Four terms carry this lesson.

- **Distributed transaction:** One business action that changes data in more than one database.
- **Two phase commit (2PC):** A protocol where a coordinator makes every database agree before anyone commits.
- **Saga:** A sequence of local transactions where each one commits on its own.
- **Compensating action:** A step that undoes an earlier step in business terms such as releasing stock.

> 💡 **Think of It Like This**
> 
> A teacher plans a school picnic. She books a bus and then pays the deposit for a picnic spot and then orders lunch. The lunch vendor cancels. She cannot rewind time so she cancels the spot booking and then lets the bus go.
> 
> **Each booking is a local transaction. Cancelling in reverse order is compensation. The teacher keeping a checklist is the orchestrator with saved saga state.**

---

## 2. Two Phase Commit in Brief

2PC tries to make many databases behave like one.

![Two phase commit asks every database to prepare and then commit while a dead coordinator leaves them blocked](../images/saga-pattern/twophase.png)

*A lost coordinator leaves every database stuck.*

Each database prepares and holds its locks and then the coordinator says commit. If the coordinator crashes in between the databases keep waiting. Extra round trips also slow every request so few microservice systems use 2PC.

---

## 3. How a Saga Works

A saga accepts that each step commits right away and plans the undo up front.

| Step | Local transaction | Compensation |
|---|---|---|
| 1 | Reserve 2 packs of stock | Release the stock |
| 2 | Charge the card | Void the charge |
| 3 | Book the courier | Cancel the booking |

If step 3 fails the compensations for steps 2 and 1 run in reverse order. No global rollback happens yet the business state ends correct.

- **Choreography**: Services react to events and publish their own. No central brain but long flows get hard to trace.
- **Orchestration**: One orchestrator tells each service what to run next and stores progress. The flow is easy to debug.

---

## 4. Rules That Keep a Saga Safe

Three rules matter in every saga.

- **Idempotent and retried:** Steps and compensations get retried so running one twice must be safe. This is the idempotency key idea from the API Design course.
- **Store saga state:** Save the saga id and current step so a restarted orchestrator can pick up the work.
- **No isolation between steps:** Other readers can see half done work. Use a pending state or a semantic lock as in the Status Management lesson.

> **Golden Rule**
> 
> Golden Rule: every step needs a compensation that is idempotent and saved state that says how far the saga got.

---

## 5. A Real Story: The Monsoon Courier

A tea estate shop in Munnar sells 250 gram packs online.

> 💡 **Step by Step**
> 
> - Owner Rosamma Mathew saw 60 orders stuck with stock held and cards charged after a landslide closed the courier routes.
> - Developer Vipin Kuttappan found the courier failure never undid the earlier steps.
> - He added an orchestrator that voids the charge and releases the stock in reverse order.
> - Orders now show PENDING until the courier confirms.

---

## 6. A Saga Orchestrator in Plain JavaScript

An orchestrator runs three steps twice. The second run fails at the courier step.

The code needs Node.js 18 or newer. No packages are needed.

```js
function makeSteps(s, courierUp) {
  return [
    {
      name: "reserveStock",
      run: () => { s.stock.packs -= 2; s.stock.held += 2; },
      undo: () => { s.stock.packs += 2; s.stock.held -= 2; console.log("  compensate: releaseStock"); },
    },
    {
      name: "chargeCard",
      run: () => { s.payment.charges.push({ id: "ch1", amount: 900, status: "captured" }); },
      undo: () => { s.payment.charges[0].status = "voided"; console.log("  compensate: voidCharge"); },
    },
    {
      name: "bookCourier",
      run: () => { if (!courierUp) throw new Error("no courier slot"); s.courier.bookings.push("bk1"); },
      undo: () => { s.courier.bookings.pop(); console.log("  compensate: cancelCourier"); },
    },
  ];
}

function runSaga(label, courierUp) {
  const s = { stock: { packs: 10, held: 0 }, payment: { charges: [] }, courier: { bookings: [] } };
  const steps = makeSteps(s, courierUp);
  const done = [];
  let state = "STARTED";
  console.log(label);
  for (const step of steps) {
    try {
      step.run();
      done.push(step);
      console.log(`  step ok: ${step.name}`);
    } catch (err) {
      console.log(`  step failed: ${step.name} (${err.message})`);
      state = "COMPENSATING";
      for (const d of [...done].reverse()) d.undo();
      state = "COMPENSATED";
      break;
    }
  }
  if (state === "STARTED") state = "COMPLETED";
  console.log(`  saga state: ${state}`);
  console.log(`  stock: ${JSON.stringify(s.stock)}`);
  console.log(`  payment: ${JSON.stringify(s.payment.charges)}`);
  console.log(`  courier: ${JSON.stringify(s.courier.bookings)}`);
}

runSaga("Run 1: every step succeeds", true);
runSaga("Run 2: courier step fails", false);
```

Save the file as saga-pattern.mjs and run `node saga-pattern.mjs` in a terminal.

```plaintext
Run 1: every step succeeds
  step ok: reserveStock
  step ok: chargeCard
  step ok: bookCourier
  saga state: COMPLETED
  stock: {"packs":8,"held":2}
  payment: [{"id":"ch1","amount":900,"status":"captured"}]
  courier: ["bk1"]
Run 2: courier step fails
  step ok: reserveStock
  step ok: chargeCard
  step failed: bookCourier (no courier slot)
  compensate: voidCharge
  compensate: releaseStock
  saga state: COMPENSATED
  stock: {"packs":10,"held":0}
  payment: [{"id":"ch1","amount":900,"status":"voided"}]
  courier: []
```

Here is what each part of the code does.

1. **makeSteps** pairs each step with its compensation.
2. **runSaga** runs the steps in order and records each finished one.
3. On a failure it walks the finished steps backwards and runs each undo.
4. The final lines print the saga state and every service.

![The successful run keeps stock held and the charge captured while the failed run releases stock and voids the charge](../images/saga-pattern/result.png)

*Compensations bring every service back to a clean state.*

Try these changes yourself.

1. Make the charge step fail and check that only the stock is released.
2. Run a compensation twice and make it idempotent.
3. Save the saga state in an array after every step.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why not use 2PC across services? | It blocks when the coordinator fails and adds latency on every request. |
| What is a compensating action? | A business undo such as releasing stock or voiding a charge. |
| Choreography or orchestration? | Events suit short flows while an orchestrator suits long flows that need tracing. |

---

## 8. Quick Revision

The lesson in five lines.

- No single ACID transaction spans several services.
- 2PC prepares and then commits but blocks if the coordinator dies.
- A saga is local transactions with compensations run in reverse.
- Choreography uses events and orchestration uses a central coordinator.
- Make steps idempotent and store saga state and show pending states.

This completes Module 12. The next lesson **CQRS** splits the model that writes data from the model that reads it.
