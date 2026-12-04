# Transaction Lifecycle

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/transaction-lifecycle

The previous topic looked at the mechanisms behind ACID. This topic covers the transaction lifecycle, the actual sequence of states a transaction moves through, from the moment it begins to the moment it finally ends.

Understanding this lifecycle clearly helps you reason about exactly when a failure can happen, and what the database does differently at each stage.

![A transaction moving through active, partially committed, and ending in either committed or failed and aborted](../images/transaction-lifecycle/1786039657337-639511725.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer once assumed a transaction was either simply running or simply done, and was confused when a transaction failed at the very last moment, right after every individual statement inside it had already run successfully. Understanding the partially committed state explained this clearly, the transaction had finished running its operations, but still had to pass constraint checks before it could actually become committed, and it failed exactly at that checking stage.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a clear model of the states a transaction actually passes through, it is easy to misunderstand exactly when and why a transaction can still fail, even after its individual statements appeared to succeed.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the transaction lifecycle, active, partially committed, committed, failed, and aborted, gives you a precise, accurate mental model of exactly where things can go right or wrong.

---

## 2. Core Concepts

### 2.1 Active state

A transaction enters the active state as soon as it begins, and stays there while its individual operations are running.

### 2.2 Partially committed state

Once the final operation in a transaction has run, it enters the partially committed state, where the database still needs to verify every constraint before making anything permanent.

### 2.3 Committed state

If every constraint check passes, the transaction moves to the committed state, its changes are now permanent and durable, exactly as covered in the ACID deep dive topic.

### 2.4 Failed state

If a constraint check fails, or an error occurs at any point, the transaction moves to the failed state, meaning it cannot proceed to commit.

### 2.5 Aborted state

From the failed state, the transaction moves to aborted, where the database uses the undo log to reverse every change it made, returning the data to exactly how it was before the transaction began.

| State | Meaning |
|---|---|
| Active | Operations are currently running |
| Partially committed | Operations finished, constraints being checked |
| Committed | Every check passed, changes are now permanent |
| Failed | A check or error prevented the transaction from committing |
| Aborted | Every change has been undone, back to the starting state |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a transaction moving through its lifecycle**
> 
> - A transaction begins, entering the active state.
> - Its operations run one after another, still in the active state.
> - Once the last operation finishes, it enters the partially committed state.
> - Constraints are checked, if they all pass, it moves to committed, becoming permanent.
> - If any check fails, it moves to failed, and then aborted, undoing every change.

![A transaction beginning with BEGIN and entering the active state while its operations run](../images/transaction-lifecycle/1786039659329-146892935.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Once the last operation in a transaction finishes running, it moves into the partially committed state, where constraints are about to be checked before anything is made permanent.

![The last operation finishing, entering the partially committed state, about to have its constraints checked](../images/transaction-lifecycle/1786039660984-626746434.png)

If a constraint check fails during the partially committed state, the transaction moves to failed, and then aborted, where the undo log reverses every change that was made.

![A constraint check failing, moving the transaction to failed, then aborted, with the undo log reversing every change](../images/transaction-lifecycle/1786039662631-87912032.png)

If every constraint check passes instead, the transaction reaches the committed state, its final, durable, and permanent outcome.

![Every constraint check passing, the transaction reaching the committed state, durable and permanent](../images/transaction-lifecycle/1786039664248-359001985.png)

---

## 5. Examples

### 5.1 A simple example

A single INSERT that violates a UNIQUE constraint moves from active, to partially committed, to failed, and finally aborted, all within one attempt.

### 5.2 A slightly bigger example

A multi step order placement transaction runs through active while inserting order and order item rows, then partially committed while checking stock constraints, before finally committing.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payment processing system logs which lifecycle state a failed transaction reached, active, partially committed, or failed, since that detail genuinely helps engineers understand exactly what happened during an incident. A transaction that failed during partially committed, for instance, means every individual operation actually ran, but a constraint caught a problem right at the very end, a different situation than an error occurring mid-way through the active state.

---

## 6. Code Implementation

Observing a transaction moving from active through to failed and aborted.

```sql
BEGIN; -- Active state begins here.

INSERT INTO accounts (id, balance) VALUES (1, 500);
-- Still active, this operation succeeded.

INSERT INTO accounts (id, balance) VALUES (1, 300);
-- This fails, id 1 already exists, violating the primary key constraint.
-- The transaction moves to failed, then aborted automatically.
-- Both inserts are undone, as if neither had ever run.

COMMIT; -- This has no effect, the transaction already aborted.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both exposing transaction state information through system views and logs.
- Application performance monitoring tools, sometimes tracking transaction failure points for debugging.
- Database documentation for your specific system usually describes this lifecycle using very similar terminology.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A clear lifecycle model explains precisely when and why a transaction can still fail.
- It helps you reason correctly about partial failures, even after individual statements appeared to succeed.
- It connects directly and clearly to the ACID mechanisms covered in the previous topic.

### 8.2 Limitations

- Application code generally cannot observe every internal lifecycle state directly, only the final outcome, success or failure.
- Different database systems may use slightly different names for these same underlying states.
- This lifecycle model is a simplification, real database internals can have additional, more detailed internal states.

### 8.3 Alternatives to consider

For most everyday application development, you do not need to track this lifecycle explicitly, understanding it mainly helps when debugging genuinely unusual transaction failures.

---

## 9. Best Practices

- Handle both COMMIT and ROLLBACK explicitly in application code, do not assume a transaction always succeeds.
- Log enough detail on transaction failure to understand roughly where in the lifecycle it failed.
- Keep transactions short, minimizing time spent in the active state holding resources.

---

## 10. Real Company Usage

Payment and financial systems log detailed transaction failure information, connecting failures back to this lifecycle for faster debugging.

Database administrators monitor long running active transactions, since they can hold locks and resources for longer than intended.

Engineering teams use this lifecycle model when writing incident postmortems involving failed transactions.

---

## 11. Hands-on Project

Practice observing a transaction move through its full lifecycle.

1. Start a transaction and run a successful operation, observing the active state conceptually.
2. Attempt an operation that violates a constraint and observe the failure.
3. Confirm using SELECT that every change from that failed transaction was fully undone.
4. Run a fully successful transaction and confirm its changes are now permanent after COMMIT.

---

## 12. Production Tips & Debugging

- When investigating a failed transaction, check exactly which constraint or error caused the failure, not just that it failed.
- Watch for long running active transactions in production, they can be a sign of an application bug or a missing COMMIT.
- Use database logs to see how far a transaction progressed before failing, active operations versus a constraint check failure.

> **Common mistake**
> 
> Assuming that once every individual statement inside a transaction has run without an error, the transaction is guaranteed to succeed, without accounting for constraint checks that can still fail during the partially committed state.

---

## 13. Summary

A transaction moves through a clear lifecycle, active while running, partially committed while being checked, and finally either committed or failed and aborted.

- A transaction can still fail even after every individual operation inside it has run successfully.
- The aborted state relies on the undo log to fully reverse every change.
- The next topic covers concurrency problems, what can go wrong when multiple transactions run at the same time.

