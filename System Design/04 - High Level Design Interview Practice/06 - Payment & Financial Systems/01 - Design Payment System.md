# Design Payment System

*High Level Design Interview Practice › Payment & Financial Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Stripe, PayPal, Razorpay · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-payment-system

## 1. Problem Statement

Design a payment system, the system that takes a customer's request to pay a merchant and reliably moves money from one side to the other, through an external payment gateway such as a card network or a bank, while guaranteeing that a customer is never charged twice for the same request and that every single unit of money moved is durably, exactly accounted for. This is the first design in this category built around a hard requirement that no prior HLD problem in this project has had to satisfy: correctness here is not approximate or best-effort in any part of its core money-movement path, an error is not a bad user experience, it is a real, disputable financial loss.The two techniques that make this reliable are idempotency keys, which make a retried request provably safe to repeat without double-charging, and a double-entry ledger, which makes every money movement self-verifying, since a debit without a matching credit is, by construction, always a bug.

---

## 2. Functional Requirements

A client should be able to submit a payment from a customer to a merchant and receive a definitive success or failure result. A retried request, using the same idempotency key, should never result in the customer being charged more than once. Every completed payment should be recorded as a balanced pair of ledger entries, a debit and a credit. The system should reflect the external gateway's own asynchronous confirmation of a charge, arriving later by webhook, updating the payment's state accordingly. A daily reconciliation process should compare the system's own ledger against the external gateway's settlement records and flag any discrepancy.

---

## 3. Non-Functional Requirements

Five qualities matter here, and every one of them is a hard requirement rather than a tunable trade-off.

![Exactly-once charging, strong ledger consistency, reliability under partial failure, PCI-compliant security, and full auditability](../images/design-payment-system/1785229646198-850058822.png)

Exactly-once charging means a network retry, a client-side double click, or a timeout followed by a resend must never cause a customer to be billed more than once for the same intended payment. Strong ledger consistency means the fundamental accounting invariant, every debit has a matching credit, holds with zero exceptions, ever, since this is the number regulators and auditors ultimately trust. Reliability under partial failure means a crash in the middle of a multi-step payment must leave the system in a clearly recoverable state, never one where it is unclear whether money actually moved. PCI-compliant security means raw card numbers are never stored by this system at all. And full auditability means every money movement has to remain traceable, potentially years later, for disputes, chargebacks, and regulatory review.

---

## 4. Clarifying Questions

- Does this design need to handle the full authorize-then-capture flow, or is a single combined charge sufficient?
- Should refunds and partial refunds be in scope for this design?
- Is card tokenization and PCI compliance itself in scope, or handled entirely by an external, already-compliant vault?
- What is the acceptable window between a payment being authorized and its final settlement being confirmed?
- Should this design support multiple external payment gateways, or one gateway integration at a time?

---

## 5. Assumptions & Constraints

This design assumes card data is tokenized by an external, already PCI-compliant vault, and this system only ever handles opaque tokens, never raw card numbers, covered further in section 21. The external payment gateway is assumed to confirm authorization synchronously but confirm final capture or settlement only asynchronously, through a webhook that can arrive anywhere from seconds to minutes later, which is why the ledger tracks both a pending and a settled state for money in flight. Idempotency keys are assumed to be generated once by the client and reused verbatim on any retry of the exact same logical payment attempt.

---

## 6. Capacity Estimation

A payment platform at real scale can process tens of thousands of transactions per second at peak, each one producing at least two ledger entries, a debit and a matching credit, so the ledger itself sees several times that write volume. Gateway webhooks confirming capture or final settlement can lag the original request by anywhere from seconds to minutes, which the design accepts as a normal, expected delay rather than an error condition. A daily reconciliation pass has to compare millions of individual ledger entries against the external gateway's own settlement reports, a batch job sized for thoroughness rather than speed.

![Tens of thousands of transactions per second at peak, at least two ledger entries posted per transaction, gateway webhooks arriving seconds to minutes later, and a daily reconciliation pass across millions of ledger entries](../images/design-payment-system/1785229647777-595841317.png)

---

## 7. High-Level Architecture

A payment request first passes through an idempotency store, which recognizes and short-circuits any retry of an already-processed request. A genuinely new request is handed to a payment orchestrator, which runs the payment as a sequence of saga steps, authorizing the charge through a gateway adapter and then posting a balanced debit and credit to the double-entry ledger. The external gateway's own asynchronous confirmation arrives later through a webhook receiver, which advances the payment's state further once capture or settlement is actually confirmed.

![A payment request is deduplicated by an idempotency store, then run through an orchestrator that authorizes it via a gateway adapter and posts entries to a double-entry ledger, with card data tokenized separately and the gateway's own async confirmation arriving via webhook](../images/design-payment-system/1785396014904-463381728.png)

### 7.1 Idempotency

Every payment request carries a client-generated idempotency key. Before doing any real work, the system checks whether that exact key has already been processed; if so, it returns the original result immediately rather than charging anything new, making retries provably safe.

![An incoming request's idempotency key is checked against previously-processed keys; a repeat returns the original result untouched, while a genuinely new key is processed for the first time](../images/design-payment-system/1785229650889-585692396.png)

### 7.2 The Double-Entry Ledger

Every payment transaction posts exactly one debit, money leaving the customer's account, and one matching credit, money entering the merchant's account, as a single atomic write. The fundamental invariant, total debits equal total credits, holds by construction, since the two entries are always written together or not at all.

![A payment produces a debit and a credit entry, checked against the invariant that they always balance, and posted as one atomic transaction or not posted at all](../images/design-payment-system/1785229652516-531865356.png)

### 7.3 The Payment Saga

A single payment moves through several steps across service and network boundaries, no single database transaction can span all of them, so the orchestrator runs it as a saga, a sequence of steps each with its own compensating action to undo it if a later step fails.

![Reserving funds, authorizing at the gateway, posting ledger entries, and notifying the client run as sequential saga steps; a failure at any step triggers the compensating action for whatever already completed](../images/design-payment-system/1785229653966-818681454.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Payment API | Accepts payment requests and returns their result | A single, well-defined entry point for clients to initiate a payment | Scales horizontally, stateless |
| Idempotency Store | Tracks which idempotency keys have already been processed and their results | Retries must never cause a duplicate charge | Partitioned by idempotency key, with a bounded retention window |
| Payment Orchestrator | Runs a payment as a saga, coordinating authorization, ledger posting, and compensation | A payment spans multiple services, no single local transaction covers all of it | Scales with transaction volume, partitioned by payment id |
| Payment Gateway Adapter | Translates internal payment requests into a specific external gateway's API | Isolates the rest of the system from any one gateway's specific integration details | Scales with transaction volume, stateless |
| Double-Entry Ledger | The durable, authoritative record of every debit and credit ever posted | This is the single source of truth for where money actually is | Partitioned by account id, strongly consistent per account |
| Webhook Receiver | Consumes the external gateway's asynchronous capture and settlement confirmations | The gateway confirms final settlement later, not synchronously with the original request | Scales with webhook volume, processes through a queue |
| Reconciliation Job | Periodically compares the internal ledger against the gateway's own settlement reports | Catches any discrepancy, such as a missed webhook, before it becomes a real accounting problem | Runs as a large periodic batch job, independent of live traffic |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /payments | POST | Submit a new payment, carrying a client-generated idempotency key |
| /payments/:paymentId | GET | Check the current state of a payment |
| /webhooks/gateway | POST | Receive an asynchronous capture or settlement confirmation from the external gateway |

The idempotency key is deliberately part of the request itself, not a separate, secondary concept, since it is what makes a client's retry logic safe to write without needing any special-case handling on the client side at all.

---

## 10. Database Design

![Account, Payment tracking its idempotency key and status, and LedgerEntry, the many-to-many record of each debit or credit direction and amount tied to both an account and the payment that produced it](../images/design-payment-system/1785229655616-998125273.png)

The idempotencyKey column on Payment is what the idempotency store's check ultimately relies on, giving the system a durable, queryable record of exactly which logical payment attempts have already been processed, independent of the in-memory idempotency cache's own retention window.

---

## 11. Data Modeling Decisions

Money amounts are stored as integer minor units, cents rather than floating-point dollars, specifically to avoid the rounding errors floating-point arithmetic can silently introduce into financial totals. The ledger is append-only, an existing entry is never edited or deleted, a correction is instead always a new, offsetting entry, since a mutable financial record would defeat the entire purpose of an auditable ledger.

---

## 12. High-Level Data Flow

### 12.1 Payment Flow

![A new payment is authorized at the gateway and posted to the ledger as a balanced debit and credit before the client is told it succeeded](../images/design-payment-system/1785229657101-842950699.png)

### 12.2 Retry Flow

![A retried request carrying the same idempotency key is recognized immediately, and the original result is returned without charging anything new](../images/design-payment-system/1785229658763-880848382.png)

---

## 13. Detailed Workflows

The happy path is the payment flow above, a new idempotency key, a successful gateway authorization, and a cleanly posted ledger entry. The workflow worth walking through separately is a saga failure partway through, if the gateway declines the charge, no ledger entries are posted at all and the payment is marked failed; if the gateway authorizes the charge but the ledger post itself then fails, the orchestrator's compensating action voids the authorization at the gateway, so the customer's funds are never held without a corresponding, successful internal record of why.

---

## 14. Caching Strategy

![A retried request with a still-cached idempotency key is served its original result instantly; one whose cache entry has expired is rejected, requiring a genuinely fresh key](../images/design-payment-system/1785229660239-143817314.png)

The idempotency cache has a deliberately bounded retention window, long enough to cover any realistic client retry delay, but not indefinite, since keeping every idempotency key forever in a fast lookup path would be wasteful; the durable Payment record in the database, not the cache, remains the ultimate source of truth for whether a given logical payment was ever actually processed.

---

## 15. Message Queues & Async Processing

![Incoming gateway webhooks are placed on a processing queue and consumed by a worker pool that advances each payment's state in the orchestrator](../images/design-payment-system/1785396015191-783578978.png)

Queueing webhooks, rather than processing them synchronously as they arrive, absorbs bursts in gateway confirmations without dropping any of them, and lets a slow or failing orchestrator update be retried safely rather than losing a confirmation outright.

---

## 16. Load Balancing Strategy

![A transaction is routed to a ledger partition by hashing its account id, so every transaction touching one account is always handled by the same partition](../images/design-payment-system/1785229663368-980927923.png)

Partitioning the ledger by account, rather than round-robin, is what lets each account's running balance be updated with strict, local consistency without needing cross-partition coordination for every single transaction.

---

## 17. Scaling Strategy

![Rising ledger write latency or a growing payment queue backlog triggers adding more ledger partitions or orchestrator workers](../images/design-payment-system/1785396014899-636834522.png)

The orchestrator and gateway adapter scale by simply adding more stateless instances as transaction volume grows; scaling the ledger itself means adding more account-partitioned shards, planned deliberately since resharding financial data demands extra care over an ordinary cache or index.

---

## 18. Database Scaling

The ledger is partitioned by account id and replicated for durability, since losing a financial record is never an acceptable failure mode. The idempotency store, by contrast, only needs to survive for its bounded retention window, and can be scaled more like an ordinary cache with a shorter durability requirement.

---

## 19. Consistency & Availability

![The ledger's own debit and credit entries are strongly consistent, posted atomically or not at all; confirmation from the external gateway is eventually consistent, arriving asynchronously by webhook or later reconciliation](../images/design-payment-system/1785229666531-119154013.png)

This split exists because the two pieces of state have fundamentally different owners, the ledger is this system's own record and can be made strongly consistent by design, while the external gateway's confirmation timing is entirely outside this system's control and must be treated as eventually consistent no matter what.

---

## 20. Reliability & Fault Tolerance

![A failure partway through the payment saga triggers the compensating action for every step that already completed, returning the system to a consistent state with no money lost or double counted](../images/design-payment-system/1785229668078-141610809.png)

This compensating-action discipline is what makes a partial failure recoverable rather than catastrophic, at no point does the system have to guess whether a half-finished payment left money in an ambiguous state, since every step's own undo action is defined up front alongside the step itself.

---

## 21. Security Considerations

![A raw card number is exchanged for an opaque token at a PCI-compliant vault, and only that token, never the raw number, is stored anywhere in this system](../images/design-payment-system/1785396015192-904060779.png)

Tokenization is the defining security requirement for this category, distinct from every prior HLD problem's security concerns, since a stored raw card number is both a severe regulatory liability and an enormous breach target; keeping this system entirely token-based means a breach of this system alone can never expose a usable card number.

---

## 22. Monitoring & Observability

Gateway decline rates and authorization latency are watched closely, a sudden spike often signals a problem with the gateway itself rather than with customers' payment methods. Reconciliation discrepancy counts are one of the most important metrics in the whole system, since even a single unexplained mismatch between the internal ledger and the gateway's settlement report needs investigation before it compounds. Webhook processing lag is tracked too, since a growing backlog delays how quickly a payment's final state becomes accurate.

---

## 23. Bottlenecks & Single Points of Failure

![A single ledger partition serving an unusually high-volume account, the external payment gateway itself becoming slow or unavailable, and a backlog of unprocessed webhooks delaying payment confirmation](../images/design-payment-system/1785229670962-210732603.png)

The second of these, gateway unavailability, is the one most outside this system's own control, mitigated by treating a slow or failed authorization call as a saga failure like any other, triggering the normal compensating action rather than leaving a payment stuck indefinitely.

---

## 24. Trade-Offs

| Approach | Duplicate charge risk | Cross-service atomicity | Where it breaks down |
|---|---|---|---|
| No idempotency key, charge on every request | High, any retry double-charges | Not applicable | Unacceptable, a network retry becomes a real, disputed duplicate charge |
| Idempotency key plus saga with compensation | None, retries are provably safe | Achieved through explicit compensating actions, not a real distributed transaction | Requires careful, correct compensating logic for every single saga step |
| A single distributed transaction across all services and the external gateway | None, in theory | True atomicity, in theory | Not achievable in practice, since an external gateway will never participate in this system's own transaction protocol |

> A true distributed transaction spanning an external payment gateway is not actually available as an option, no card network or bank will participate in someone else's two-phase commit, which is exactly why the saga-plus-compensation pattern, not a bigger transaction, is the real, practical answer here.

---

## 25. Cost Optimization

Keeping the idempotency cache's retention window bounded rather than indefinite avoids paying for fast-lookup storage far longer than any realistic retry would ever need. Batching the reconciliation job as a daily pass, rather than continuously comparing against the gateway in real time, keeps that comparison's considerable cost predictable and bounded.

---

## 26. Edge Cases

- A client retries a payment with the exact same idempotency key after a timeout, correctly returning the original result rather than charging a second time.
- The gateway authorizes a charge but the ledger post that should follow it fails, correctly triggering a compensating void of that authorization rather than leaving funds held with no matching internal record.
- A webhook confirming settlement is lost entirely and never arrives, correctly caught by the next reconciliation pass rather than leaving that payment's final state permanently unresolved.
- Two different idempotency keys are submitted for what is, in reality, the same intended payment due to a client-side bug, correctly processed as two separate charges, since idempotency can only protect against a literal key repeat, not a client-side logical duplicate.

---

## 27. Production Considerations

A change to the saga's step ordering or compensating logic needs extremely careful, gradual rollout with thorough testing of every failure branch, not just the happy path, since a bug in a compensating action can leave real money in an inconsistent state. Ledger schema changes are treated with particular caution, given the ledger's append-only, audit-critical nature, an incorrect migration here is far more consequential than in an ordinary application table.

---

## 28. Future Improvements

Supporting multiple external payment gateways behind the same gateway adapter interface would let the system route a payment to whichever provider offers the best success rate or cost for a given transaction. A real-time reconciliation stream, rather than only a daily batch pass, would catch a gateway-ledger discrepancy within minutes instead of up to a full day later.

---

## 29. Follow-Up Questions

- How would you design the compensating action for a saga step that itself fails while trying to undo an earlier step?
- How would you handle a payment whose gateway webhook never arrives at all, even after several days?
- How would you extend this design to support partial refunds against an already-settled payment?

---

## 30. Final Architecture Diagram

![The complete system: a payment request is deduplicated, run through an orchestrated saga that authorizes it via the gateway adapter and posts entries to the double-entry ledger, with asynchronous gateway confirmations and a daily reconciliation pass keeping everything correct, all watched by monitoring](../images/design-payment-system/1785229672462-912961125.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of idempotency-key deduplication and a double-entry ledger with its balance invariant enforced, exactly as you would actually copy, compile and run it, demonstrating a retried request correctly returning its original result without a second charge, and the ledger's total debits and credits always remaining equal.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Ledger ledger = new Ledger();
        PaymentService paymentService = new PaymentService(ledger);

        // A genuinely new payment: customer pays a merchant 5000 minor units (e.g. $50.00).
        PaymentResult first = paymentService.charge("idem-key-1", "customer-1", "merchant-1", 5000);
        System.out.println("First charge: " + first.status + ", paymentId=" + first.paymentId);

        // The exact same idempotency key is retried, simulating a client timeout-and-resend.
        PaymentResult retried = paymentService.charge("idem-key-1", "customer-1", "merchant-1", 5000);
        System.out.println("Retried charge: " + retried.status + ", paymentId=" + retried.paymentId);
        System.out.println("Same payment returned, not double charged: " + (first.paymentId.equals(retried.paymentId)));

        // A different, genuinely new payment for the same customer.
        PaymentResult second = paymentService.charge("idem-key-2", "customer-1", "merchant-1", 1500);
        System.out.println("Second charge: " + second.status + ", paymentId=" + second.paymentId);

        System.out.println("Customer balance change: " + ledger.balanceOf("customer-1"));
        System.out.println("Merchant balance change: " + ledger.balanceOf("merchant-1"));
        System.out.println("Ledger totals balance, debits equal credits: " + ledger.isBalanced());
        System.out.println("Total transactions actually posted (retry did not create a third): " + ledger.transactionCount());
    }
}

// The outcome of a charge attempt: either genuinely new, or the cached result
// of an already-processed idempotency key.
class PaymentResult {
    String paymentId;
    String status;

    PaymentResult(String paymentId, String status) {
        this.paymentId = paymentId;
        this.status = status;
    }
}

// Coordinates a payment: checks idempotency first, then posts a balanced debit
// and credit to the ledger only for a genuinely new request.
class PaymentService {
    private final Ledger ledger;
    private final Map<String, PaymentResult> resultsByIdempotencyKey = new HashMap<>(); // idempotency key -> original result
    private int nextPaymentId = 1;

    PaymentService(Ledger ledger) {
        this.ledger = ledger;
    }

    // Charges fromAccount and pays toAccount, unless idempotencyKey has already
    // been processed, in which case the original result is returned untouched.
    PaymentResult charge(String idempotencyKey, String fromAccount, String toAccount, long amountMinorUnits) {
        PaymentResult existing = resultsByIdempotencyKey.get(idempotencyKey);
        if (existing != null) {
            return existing; // a retry; return the original result, post nothing new to the ledger
        }

        String paymentId = "payment-" + (nextPaymentId++);
        ledger.postTransaction(paymentId, fromAccount, toAccount, amountMinorUnits); // one atomic debit and credit
        PaymentResult result = new PaymentResult(paymentId, "SUCCEEDED");
        resultsByIdempotencyKey.put(idempotencyKey, result); // remember this key's result for any future retry
        return result;
    }
}

// A durable, append-only double-entry ledger: every transaction posts exactly
// one debit and one matching credit, so total debits always equal total credits.
class Ledger {
    private final List<LedgerEntry> entries = new ArrayList<>(); // every entry ever posted, never edited or removed
    private int transactionCount = 0;

    // Posts one balanced transaction: a debit against fromAccount and an equal
    // credit against toAccount, as a single atomic operation.
    void postTransaction(String paymentId, String fromAccount, String toAccount, long amountMinorUnits) {
        entries.add(new LedgerEntry(paymentId, fromAccount, "DEBIT", amountMinorUnits));
        entries.add(new LedgerEntry(paymentId, toAccount, "CREDIT", amountMinorUnits));
        transactionCount++;
    }

    // Net balance change for one account: credits increase it, debits decrease it.
    long balanceOf(String accountId) {
        long balance = 0;
        for (LedgerEntry entry : entries) {
            if (!entry.accountId.equals(accountId)) continue;
            balance += entry.direction.equals("CREDIT") ? entry.amountMinorUnits : -entry.amountMinorUnits;
        }
        return balance;
    }

    // Verifies the fundamental accounting invariant across the whole ledger.
    boolean isBalanced() {
        long totalDebits = 0;
        long totalCredits = 0;
        for (LedgerEntry entry : entries) {
            if (entry.direction.equals("DEBIT")) totalDebits += entry.amountMinorUnits;
            else totalCredits += entry.amountMinorUnits;
        }
        return totalDebits == totalCredits;
    }

    int transactionCount() {
        return transactionCount;
    }
}

// One half of a balanced transaction: either a debit or a credit against one account.
class LedgerEntry {
    String paymentId;         // which payment produced this entry
    String accountId;         // which account this entry affects
    String direction;          // "DEBIT" or "CREDIT"
    long amountMinorUnits;      // the amount, in integer minor units to avoid rounding errors

    LedgerEntry(String paymentId, String accountId, String direction, long amountMinorUnits) {
        this.paymentId = paymentId;
        this.accountId = accountId;
        this.direction = direction;
        this.amountMinorUnits = amountMinorUnits;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

// The outcome of a charge attempt: either genuinely new, or the cached result
// of an already-processed idempotency key.
struct PaymentResult {
    std::string paymentId;
    std::string status;
};

// One half of a balanced transaction: either a debit or a credit against one account.
struct LedgerEntry {
    std::string paymentId;       // which payment produced this entry
    std::string accountId;       // which account this entry affects
    std::string direction;         // "DEBIT" or "CREDIT"
    long long amountMinorUnits;      // the amount, in integer minor units to avoid rounding errors
};

// A durable, append-only double-entry ledger: every transaction posts exactly
// one debit and one matching credit, so total debits always equal total credits.
class Ledger {
public:
    // Posts one balanced transaction: a debit against fromAccount and an equal
    // credit against toAccount, as a single atomic operation.
    void postTransaction(const std::string& paymentId, const std::string& fromAccount, const std::string& toAccount, long long amountMinorUnits) {
        entries_.push_back({ paymentId, fromAccount, "DEBIT", amountMinorUnits });
        entries_.push_back({ paymentId, toAccount, "CREDIT", amountMinorUnits });
        transactionCount_++;
    }

    // Net balance change for one account: credits increase it, debits decrease it.
    long long balanceOf(const std::string& accountId) {
        long long balance = 0;
        for (auto& entry : entries_) {
            if (entry.accountId != accountId) continue;
            balance += entry.direction == "CREDIT" ? entry.amountMinorUnits : -entry.amountMinorUnits;
        }
        return balance;
    }

    // Verifies the fundamental accounting invariant across the whole ledger.
    bool isBalanced() {
        long long totalDebits = 0;
        long long totalCredits = 0;
        for (auto& entry : entries_) {
            if (entry.direction == "DEBIT") totalDebits += entry.amountMinorUnits;
            else totalCredits += entry.amountMinorUnits;
        }
        return totalDebits == totalCredits;
    }

    int transactionCount() const { return transactionCount_; }

private:
    std::vector<LedgerEntry> entries_;   // every entry ever posted, never edited or removed
    int transactionCount_ = 0;
};

// Coordinates a payment: checks idempotency first, then posts a balanced debit
// and credit to the ledger only for a genuinely new request.
class PaymentService {
public:
    explicit PaymentService(Ledger* ledger) : ledger_(ledger) {}

    // Charges fromAccount and pays toAccount, unless idempotencyKey has already
    // been processed, in which case the original result is returned untouched.
    PaymentResult charge(const std::string& idempotencyKey, const std::string& fromAccount, const std::string& toAccount, long long amountMinorUnits) {
        auto it = resultsByIdempotencyKey_.find(idempotencyKey);
        if (it != resultsByIdempotencyKey_.end()) {
            return it->second;   // a retry; return the original result, post nothing new to the ledger
        }

        std::string paymentId = "payment-" + std::to_string(nextPaymentId_++);
        ledger_->postTransaction(paymentId, fromAccount, toAccount, amountMinorUnits);   // one atomic debit and credit
        PaymentResult result{ paymentId, "SUCCEEDED" };
        resultsByIdempotencyKey_[idempotencyKey] = result;   // remember this key's result for any future retry
        return result;
    }

private:
    Ledger* ledger_;
    std::map<std::string, PaymentResult> resultsByIdempotencyKey_;   // idempotency key -> original result
    int nextPaymentId_ = 1;
};

int main() {
    std::cout << std::boolalpha;
    Ledger ledger;
    PaymentService paymentService(&ledger);

    // A genuinely new payment: customer pays a merchant 5000 minor units (e.g. $50.00).
    PaymentResult first = paymentService.charge("idem-key-1", "customer-1", "merchant-1", 5000);
    std::cout << "First charge: " << first.status << ", paymentId=" << first.paymentId << "\n";

    // The exact same idempotency key is retried, simulating a client timeout-and-resend.
    PaymentResult retried = paymentService.charge("idem-key-1", "customer-1", "merchant-1", 5000);
    std::cout << "Retried charge: " << retried.status << ", paymentId=" << retried.paymentId << "\n";
    std::cout << "Same payment returned, not double charged: " << (first.paymentId == retried.paymentId) << "\n";

    // A different, genuinely new payment for the same customer.
    PaymentResult second = paymentService.charge("idem-key-2", "customer-1", "merchant-1", 1500);
    std::cout << "Second charge: " << second.status << ", paymentId=" << second.paymentId << "\n";

    std::cout << "Customer balance change: " << ledger.balanceOf("customer-1") << "\n";
    std::cout << "Merchant balance change: " << ledger.balanceOf("merchant-1") << "\n";
    std::cout << "Ledger totals balance, debits equal credits: " << ledger.isBalanced() << "\n";
    std::cout << "Total transactions actually posted (retry did not create a third): " << ledger.transactionCount() << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List


# The outcome of a charge attempt: either genuinely new, or the cached result
# of an already-processed idempotency key.
class PaymentResult:
    def __init__(self, payment_id: str, status: str):
        self.payment_id = payment_id
        self.status = status


# One half of a balanced transaction: either a debit or a credit against one account.
class LedgerEntry:
    def __init__(self, payment_id: str, account_id: str, direction: str, amount_minor_units: int):
        self.payment_id = payment_id            # which payment produced this entry
        self.account_id = account_id            # which account this entry affects
        self.direction = direction                 # "DEBIT" or "CREDIT"
        self.amount_minor_units = amount_minor_units   # the amount, in integer minor units to avoid rounding errors


# A durable, append-only double-entry ledger: every transaction posts exactly
# one debit and one matching credit, so total debits always equal total credits.
class Ledger:
    def __init__(self):
        self._entries: List[LedgerEntry] = []   # every entry ever posted, never edited or removed
        self._transaction_count = 0

    # Posts one balanced transaction: a debit against fromAccount and an equal
    # credit against toAccount, as a single atomic operation.
    def post_transaction(self, payment_id: str, from_account: str, to_account: str, amount_minor_units: int) -> None:
        self._entries.append(LedgerEntry(payment_id, from_account, "DEBIT", amount_minor_units))
        self._entries.append(LedgerEntry(payment_id, to_account, "CREDIT", amount_minor_units))
        self._transaction_count += 1

    # Net balance change for one account: credits increase it, debits decrease it.
    def balance_of(self, account_id: str) -> int:
        balance = 0
        for entry in self._entries:
            if entry.account_id != account_id:
                continue
            balance += entry.amount_minor_units if entry.direction == "CREDIT" else -entry.amount_minor_units
        return balance

    # Verifies the fundamental accounting invariant across the whole ledger.
    def is_balanced(self) -> bool:
        total_debits = 0
        total_credits = 0
        for entry in self._entries:
            if entry.direction == "DEBIT":
                total_debits += entry.amount_minor_units
            else:
                total_credits += entry.amount_minor_units
        return total_debits == total_credits

    def transaction_count(self) -> int:
        return self._transaction_count


# Coordinates a payment: checks idempotency first, then posts a balanced debit
# and credit to the ledger only for a genuinely new request.
class PaymentService:
    def __init__(self, ledger: Ledger):
        self._ledger = ledger
        self._results_by_idempotency_key: Dict[str, PaymentResult] = {}   # idempotency key -> original result
        self._next_payment_id = 1

    # Charges from_account and pays to_account, unless idempotency_key has already
    # been processed, in which case the original result is returned untouched.
    def charge(self, idempotency_key: str, from_account: str, to_account: str, amount_minor_units: int) -> PaymentResult:
        existing = self._results_by_idempotency_key.get(idempotency_key)
        if existing is not None:
            return existing   # a retry; return the original result, post nothing new to the ledger

        payment_id = f"payment-{self._next_payment_id}"
        self._next_payment_id += 1
        self._ledger.post_transaction(payment_id, from_account, to_account, amount_minor_units)   # one atomic debit and credit
        result = PaymentResult(payment_id, "SUCCEEDED")
        self._results_by_idempotency_key[idempotency_key] = result   # remember this key's result for any future retry
        return result


if __name__ == "__main__":
    ledger = Ledger()
    payment_service = PaymentService(ledger)

    # A genuinely new payment: customer pays a merchant 5000 minor units (e.g. $50.00).
    first = payment_service.charge("idem-key-1", "customer-1", "merchant-1", 5000)
    print(f"First charge: {first.status}, paymentId={first.payment_id}")

    # The exact same idempotency key is retried, simulating a client timeout-and-resend.
    retried = payment_service.charge("idem-key-1", "customer-1", "merchant-1", 5000)
    print(f"Retried charge: {retried.status}, paymentId={retried.payment_id}")
    print(f"Same payment returned, not double charged: {str(first.payment_id == retried.payment_id).lower()}")

    # A different, genuinely new payment for the same customer.
    second = payment_service.charge("idem-key-2", "customer-1", "merchant-1", 1500)
    print(f"Second charge: {second.status}, paymentId={second.payment_id}")

    print(f"Customer balance change: {ledger.balance_of('customer-1')}")
    print(f"Merchant balance change: {ledger.balance_of('merchant-1')}")
    print(f"Ledger totals balance, debits equal credits: {str(ledger.is_balanced()).lower()}")
    print(f"Total transactions actually posted (retry did not create a third): {ledger.transaction_count()}")

```

---

## Deliverables Recap

- Architecture: an idempotency-checked payment orchestrated as a saga across an external gateway adapter and a double-entry ledger, with asynchronous gateway confirmation and daily reconciliation.
- Capacity: tens of thousands of transactions per second at peak, at least two ledger entries posted per transaction, and a daily reconciliation pass across millions of entries.
- The core techniques: idempotency keys for exactly-once charging, and a double-entry ledger with a self-verifying balance invariant, both worked through with a real, verified implementation.
- Database: an append-only, account-partitioned ledger as the strongly consistent source of truth, alongside a bounded-retention idempotency store.
- End-to-end workflows: a normal payment flow and a retried request flow, both traced as sequence diagrams.
- Consistency: a strongly consistent internal ledger paired with eventually consistent, asynchronous confirmation from the external gateway.
- Trade-offs: no idempotency protection versus a saga with compensating actions versus an unachievable true distributed transaction, compared directly on duplicate-charge risk and cross-service atomicity.
