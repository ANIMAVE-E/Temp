# Digital Wallet System

*Low Level Design Interview Practice › E-commerce & Financial Systems*

Difficulty: **N/A** · Asked: **High** · Companies: PayPal, Razorpay, Stripe, Paytm · Full Access

Source: https://algorithmxlr8.io/lld-problems/digital-wallet-system

## Content

## 1. Problem Statement

Design the core money-movement engine behind a **digital wallet platform** (the kind that powers peer-to-peer transfers, top-ups, and withdrawals). Two guarantees make this problem genuinely different from a typical CRUD service: every transaction must be **recorded as a balanced double-entry ledger**, exactly the way real accounting systems work, and every transaction must be **safe to retry**, since a client's network request can time out even after the server successfully processed it, and retrying must never double-charge anyone.- **Actors:** User (sends transfers, tops up, withdraws), WalletService (the core orchestrator).
- **Scope:** peer-to-peer transfers, top-ups, withdrawals with fees, a double-entry ledger, and idempotency-key-based deduplication.

The distinguishing mechanic is exactly-once money movement: every transaction is deduplicated by an idempotency key before any balance changes, and every successful transaction writes a balanced set of debit and credit ledger entries, an accounting invariant no prior design in this series has needed.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Transfer funds:** move money from one wallet to another, identified by an idempotency key supplied by the caller.
- **Top up a wallet:** add funds from an external source into a wallet.
- **Withdraw funds:** move money out of a wallet to an external bank account, subject to a withdrawal fee.
- **Deduplicate retries:** if the same idempotency key is submitted again, return the original transaction's result without reprocessing it.
- **Maintain a ledger:** every successful transaction writes one or more balanced debit and credit entries that can reconstruct any wallet's balance.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/digital-wallet-system/1784923119675-440723080.png)

- **Scalability:** supporting millions of wallets and transactions must not require touching existing transfer logic.
- **Extensibility:** a new fee model or transaction type should plug in without rewriting the service.
- **Maintainability:** fee rules, notification, and id creation are isolated in their own classes.
- **Performance:** checking whether an idempotency key was already seen, and applying a balance update, are both constant-time lookups.
- **Thread safety:** two transfers touching the same wallet concurrently must never both read the same stale balance.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- How long should an idempotency key remain valid before it can be reused for a different request?
- Should transfers support multiple currencies, or is a single currency assumed?
- Is overdraft or a negative balance ever allowed, for any wallet?
- Should the ledger be the source of truth for balance, computed by summing entries, or is a cached running balance acceptable for fast reads?
- Should fees vary per user tier, or is a single fee model applied uniformly?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- A single currency is assumed throughout; multi-currency conversion is out of scope.
- An idempotency key never expires in this design, it is checked for the lifetime of the system, noted as a simplification versus a real TTL-bounded key store.
- A wallet's balance is maintained as a running total for fast reads, while the ledger independently records every movement for audit and integrity verification.
- No wallet may go negative; every transaction is validated against the current balance before it is applied.
- Peer-to-peer transfers are free; only withdrawals to an external bank incur a fee.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/digital-wallet-system/1784923121485-244438337.png)

- **Wallet:** an owner's running balance.
- **Transaction:** one transfer, top-up, or withdrawal request, keyed by its idempotency key.
- **LedgerEntry:** one debit or credit line item produced by a transaction.
- **IdempotencyRecord:** maps a previously-seen idempotency key back to its resulting transaction.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/digital-wallet-system/1784923122926-632687203.png)

- **Wallet to Transaction** is one-to-many, in either the sender or receiver role.
- **Transaction to LedgerEntry** always produces a balanced set: total debits equal total credits.
- **Transaction to IdempotencyRecord** is a one-to-one keying relationship.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/digital-wallet-system/1784923136668-476766612.png)

---

## 9. Design Patterns Used

Three patterns keep fee rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Fee Rules)

**Why needed:** a peer-to-peer transfer and a withdrawal to an external bank charge fundamentally different fees, free versus a percentage of the amount, and that is exactly the kind of decision that varies by transaction type.

![](../images/digital-wallet-system/1784923124445-639877109.png)

**Why it is the best fit:** a new fee model (a flat fee, a tiered fee by user level) is a new strategy implementation, with zero changes to the core transfer logic in WalletService. **What it solves:** it isolates fee-calculation rules from the shared, stable ledger-writing algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a transaction succeeding, being rejected, or being detected as a duplicate are all events a real wallet platform would want to react to (push notifications, fraud monitoring, analytics).

![](../images/digital-wallet-system/1784923126261-534917896.png)

**Why it is the best fit:** WalletService does not need to know who is listening. **What it solves:** it decouples the core transaction workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** transaction and ledger entry id generation should not be scattered across calling code.

![](../images/digital-wallet-system/1784923127895-856244914.png)

**Why it is the best fit:** every transaction and ledger entry is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Wallet:** attributes walletId, ownerName, balance; responsibility: track one owner's current spendable balance.
- **Transaction:** attributes transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, type, status; responsibility: represent one completed or rejected money movement.
- **LedgerEntry:** attributes entryId, walletId, transactionId, entryType, amount; responsibility: record one balanced debit or credit line.
- **WalletService:** the orchestrator; responsibility: deduplicate by idempotency key, validate balances, write the ledger, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/digital-wallet-system/1784923129489-25177399.png)

- **FeeStrategy:** calculateFee(amount): abstracts away exactly how much a transaction type costs to process.
- **WalletObserver:** onTransactionProcessed / onTransactionRejected / onDuplicateDetected: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful transfer**, a **deduplicated retry of that same transfer**, and a **withdrawal with a percentage fee**.

### 12.1 Successful Transfer

![](../images/digital-wallet-system/1784923138976-548791885.png)

### 12.2 Deduplicated Retry

![](../images/digital-wallet-system/1784923141538-256134000.png)

### 12.3 Withdrawal With a Fee

![](../images/digital-wallet-system/1784923143225-83809357.png)

---

## 13. Important Workflows

The **deduplicate-then-transfer workflow**, alongside its rejection branches, looks like this:

![](../images/digital-wallet-system/1784923131116-285934994.png)

- **Happy path, new key:** submit with a fresh idempotency key → balance covers amount plus fee → debit sender, credit receiver, write ledger entries → record the key → return the new transaction.
- **Happy path, duplicate key:** submit with a previously-seen idempotency key → return the exact same transaction from before, with zero balance changes.
- **Rejection path:** submit with a fresh idempotency key → balance does not cover amount plus fee → rejected, and this outcome is not remembered against the key, so a corrected retry with the same key can still succeed.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **transfer(fromWalletId, toWalletId, amount, idempotencyKey):** moves funds between two wallets, free of fees.
- **withdraw(walletId, amount, idempotencyKey):** moves funds to an external bank, applying the configured fee strategy.
- **verifyLedgerIntegrity():** confirms the system-wide invariant that total debits equal total credits across every ledger entry ever written.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/digital-wallet-system/1784923133240-293615939.png)

- **InsufficientBalanceException:** a wallet cannot cover the requested amount plus any applicable fee.
- **WalletNotFoundException:** an unknown wallet id was referenced.
- **InvalidTransactionException:** a self-transfer or a non-positive amount was requested.

---

## 16. Concurrency Considerations

The **critical race** is two transfers touching the same wallet at nearly the same moment.

![](../images/digital-wallet-system/1784923134946-35497551.png)

Synchronizing the validate-and-apply step per wallet ensures a balance is never read stale by a second transfer, which would otherwise let both transfers succeed against a balance that could only actually cover one of them.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new fee model (a flat withdrawal fee, a tiered fee by account level) is a new FeeStrategy implementation.
- A new notification channel (push notification, fraud alert) is a new WalletObserver implementation.
- Multi-currency support can be layered on by adding a currency field and a conversion step ahead of the existing balance checks.
- A time-bounded idempotency key expiry can be added by attaching a timestamp to each IdempotencyRecord and checking it before treating a key as still valid.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Wallet tracks balance, FeeStrategy decides fee rules, WalletObserver reacts to events, each for one reason to change.
- **Open/Closed:** new fee models or notification behavior extends via new classes, not edits to WalletService.
- **Liskov Substitution:** any FeeStrategy or WalletObserver implementation can replace another without breaking the service.
- **Interface Segregation:** WalletObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** WalletService depends on the FeeStrategy and WalletObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A retried request with the same idempotency key but a DIFFERENT amount or receiver is still treated as a duplicate and returns the original result, since the key alone identifies the request, an explicit assumption worth calling out.
- A rejected transaction is never recorded against its idempotency key, so a client can safely correct the request (for example, after topping up) and retry with the same key.
- A withdrawal whose fee alone would push the total above the balance is rejected exactly like an insufficient-balance transfer, since fee is included in the affordability check.
- verifyLedgerIntegrity must hold after every single transaction, not just at the end, since a bug that unbalances even one transaction should be caught immediately in testing.

---

## 20. Complexity Analysis

- **transfer / withdraw:** O(1) for the idempotency lookup, balance check, and balance update; O(k) to write k ledger entries, where k is small and fixed per transaction type.
- **verifyLedgerIntegrity:** O(n) where n is the total number of ledger entries ever written.
- **Space:** O(wallets + transactions + ledger entries) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/digital-wallet-system/1784923144870-272236951.png)

- A unique index on Transaction(idempotencyKey) makes the deduplication check itself an atomic, race-free database operation.
- LedgerEntry is append-only, rows are never updated or deleted, which is what makes it trustworthy for reconstructing balance history.

---

## 22. Improvements & Follow-Up Questions

- Add a time-bounded expiry to idempotency keys instead of retaining them forever.
- Support multi-currency wallets with a conversion step.
- Add tiered fee models based on account level or transaction volume.
- In a distributed deployment, shard wallets across multiple database nodes and use a distributed transaction or saga pattern for cross-shard transfers.

---

## Complete Code Implementation

TransactionType, TransactionStatus, EntryType, Wallet, LedgerEntry, Transaction, and TransactionIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        TransactionIdFactory factory = new TransactionIdFactory();
        Wallet alice = new Wallet("W1", "Alice", 500.0);
        alice.adjustBalance(-200.0);
        String transactionId = factory.nextTransactionId();
        LedgerEntry debit = new LedgerEntry(factory.nextLedgerEntryId(), "W1", transactionId, EntryType.DEBIT, 200.0);
        LedgerEntry credit = new LedgerEntry(factory.nextLedgerEntryId(), "W2", transactionId, EntryType.CREDIT, 200.0);
        Transaction transaction = new Transaction(transactionId, "IK1", "W1", "W2", 200.0, 0.0, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
        System.out.println("Wallet " + alice.getWalletId() + " owner " + alice.getOwnerName() + " balance " + alice.getBalance());
        System.out.println("Transaction " + transaction.getTransactionId() + " key " + transaction.getIdempotencyKey() + " amount " + transaction.getAmount() + " fee " + transaction.getFee() + " status " + transaction.getStatus());
        System.out.println("Ledger " + debit.getEntryType() + " " + debit.getAmount() + " and " + credit.getEntryType() + " " + credit.getAmount());
        System.out.println("Next ids: " + factory.nextTransactionId() + " " + factory.nextLedgerEntryId());
    }
}

// The kind of movement a transaction represents.
enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }

// The outcome of a transaction attempt.
enum TransactionStatus { SUCCESS, REJECTED }

// Which side of a balanced ledger line this entry represents.
enum EntryType { DEBIT, CREDIT }

// A single owner's spendable balance.
class Wallet {
    private final String walletId;   // unique id
    private final String ownerName;    // display name
    private double balance;              // current spendable balance

    public Wallet(String walletId, String ownerName, double balance) {
        this.walletId = walletId;     // store id
        this.ownerName = ownerName;     // store owner
        this.balance = balance;           // store starting balance
    }

    public String getWalletId() { return walletId; }         // id getter
    public String getOwnerName() { return ownerName; }          // owner getter
    public double getBalance() { return balance; }                // balance getter
    public void adjustBalance(double amount) { balance += amount; } // add or subtract balance
}

// One balanced debit or credit line produced by a transaction.
class LedgerEntry {
    private final String entryId;         // unique id, e.g. LE1
    private final String walletId;          // which wallet this line affects
    private final String transactionId;       // which transaction produced this line
    private final EntryType entryType;           // debit or credit
    private final double amount;                    // amount of this line

    public LedgerEntry(String entryId, String walletId, String transactionId, EntryType entryType, double amount) {
        this.entryId = entryId;             // store id
        this.walletId = walletId;             // store wallet
        this.transactionId = transactionId;     // store transaction
        this.entryType = entryType;               // store debit or credit
        this.amount = amount;                       // store amount
    }

    public EntryType getEntryType() { return entryType; } // entry type getter
    public double getAmount() { return amount; }             // amount getter
}

// One transfer, top-up, or withdrawal request.
class Transaction {
    private final String transactionId;    // unique id, e.g. TXN1
    private final String idempotencyKey;     // caller-supplied dedup key
    private final String fromWalletId;         // sender, null for a top-up
    private final String toWalletId;             // receiver, null for a withdrawal
    private final double amount;                    // requested amount
    private final double fee;                         // fee charged, if any
    private final TransactionType type;                  // transfer, top-up, or withdrawal
    private TransactionStatus status;                       // success or rejected

    public Transaction(String transactionId, String idempotencyKey, String fromWalletId, String toWalletId, double amount, double fee, TransactionType type, TransactionStatus status) {
        this.transactionId = transactionId;     // store id
        this.idempotencyKey = idempotencyKey;     // store dedup key
        this.fromWalletId = fromWalletId;           // store sender
        this.toWalletId = toWalletId;                 // store receiver
        this.amount = amount;                           // store amount
        this.fee = fee;                                   // store fee
        this.type = type;                                   // store type
        this.status = status;                                 // store status
    }

    public String getTransactionId() { return transactionId; } // id getter
    public String getIdempotencyKey() { return idempotencyKey; } // key getter
    public double getAmount() { return amount; }                  // amount getter
    public double getFee() { return fee; }                          // fee getter
    public TransactionStatus getStatus() { return status; }          // status getter
}

// Creates sequential, correctly-prefixed ids for transactions and ledger entries.
class TransactionIdFactory {
    private int transactionCounter = 0; // running id counter for transactions
    private int entryCounter = 0;         // running id counter for ledger entries

    public String nextTransactionId() {
        transactionCounter++;                  // bump id counter
        return "TXN" + transactionCounter;        // e.g. TXN1
    }

    public String nextLedgerEntryId() {
        entryCounter++;                       // bump id counter
        return "LE" + entryCounter;             // e.g. LE1
    }
}
```

**python**

```python
from enum import Enum

# The kind of movement a transaction represents.
class TransactionType(Enum):
    TRANSFER = "TRANSFER"
    TOPUP = "TOPUP"
    WITHDRAWAL = "WITHDRAWAL"

# The outcome of a transaction attempt.
class TransactionStatus(Enum):
    SUCCESS = "SUCCESS"
    REJECTED = "REJECTED"

# Which side of a balanced ledger line this entry represents.
class EntryType(Enum):
    DEBIT = "DEBIT"
    CREDIT = "CREDIT"

# A single owner's spendable balance.
class Wallet:
    def __init__(self, wallet_id, owner_name, balance):
        self.wallet_id = wallet_id      # unique id
        self.owner_name = owner_name      # display name
        self.balance = balance              # current spendable balance

    def adjust_balance(self, amount):
        self.balance += amount  # add or subtract balance

# One balanced debit or credit line produced by a transaction.
class LedgerEntry:
    def __init__(self, entry_id, wallet_id, transaction_id, entry_type, amount):
        self.entry_id = entry_id            # unique id, e.g. LE1
        self.wallet_id = wallet_id            # which wallet this line affects
        self.transaction_id = transaction_id    # which transaction produced this line
        self.entry_type = entry_type              # debit or credit
        self.amount = amount                        # amount of this line

# One transfer, top-up, or withdrawal request.
class Transaction:
    def __init__(self, transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, tx_type, status):
        self.transaction_id = transaction_id      # unique id, e.g. TXN1
        self.idempotency_key = idempotency_key      # caller-supplied dedup key
        self.from_wallet_id = from_wallet_id          # sender, None for a top-up
        self.to_wallet_id = to_wallet_id                 # receiver, None for a withdrawal
        self.amount = amount                               # requested amount
        self.fee = fee                                       # fee charged, if any
        self.type = tx_type                                    # transfer, top-up, or withdrawal
        self.status = status                                     # success or rejected

# Creates sequential, correctly-prefixed ids for transactions and ledger entries.
class TransactionIdFactory:
    def __init__(self):
        self.transaction_counter = 0  # running id counter for transactions
        self.entry_counter = 0          # running id counter for ledger entries

    def next_transaction_id(self):
        self.transaction_counter += 1  # bump id counter
        return f"TXN{self.transaction_counter}"  # e.g. TXN1

    def next_ledger_entry_id(self):
        self.entry_counter += 1  # bump id counter
        return f"LE{self.entry_counter}"  # e.g. LE1

def main():
    factory = TransactionIdFactory()
    alice = Wallet("W1", "Alice", 500.0)
    alice.adjust_balance(-200.0)
    transaction_id = factory.next_transaction_id()
    debit = LedgerEntry(factory.next_ledger_entry_id(), "W1", transaction_id, EntryType.DEBIT, 200.0)
    credit = LedgerEntry(factory.next_ledger_entry_id(), "W2", transaction_id, EntryType.CREDIT, 200.0)
    transaction = Transaction(transaction_id, "IK1", "W1", "W2", 200.0, 0.0, TransactionType.TRANSFER, TransactionStatus.SUCCESS)
    print(f"Wallet {alice.wallet_id} owner {alice.owner_name} balance {alice.balance}")
    print(f"Transaction {transaction.transaction_id} key {transaction.idempotency_key} amount {transaction.amount} fee {transaction.fee} status {transaction.status.name}")
    print(f"Ledger {debit.entry_type.name} {debit.amount} and {credit.entry_type.name} {credit.amount}")
    print(f"Next ids: {factory.next_transaction_id()} {factory.next_ledger_entry_id()}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <iomanip>
#include <cmath>
using namespace std;

// The kind of movement a transaction represents.
enum class TransactionType { TRANSFER, TOPUP, WITHDRAWAL };

// The outcome of a transaction attempt.
enum class TransactionStatus { SUCCESS, REJECTED };

// Which side of a balanced ledger line this entry represents.
enum class EntryType { DEBIT, CREDIT };

// A single owner's spendable balance.
class Wallet {
public:
    string walletId;      // unique id
    string ownerName;       // display name
    double balance;            // current spendable balance

    Wallet() : balance(0.0) {}
    Wallet(string id, string owner, double bal) : walletId(id), ownerName(owner), balance(bal) {}
    // constructor stores id, owner, and starting balance

    void adjustBalance(double amount) { balance += amount; } // add or subtract balance
};

// One balanced debit or credit line produced by a transaction.
class LedgerEntry {
public:
    string entryId;           // unique id, e.g. LE1
    string walletId;            // which wallet this line affects
    string transactionId;         // which transaction produced this line
    EntryType entryType;            // debit or credit
    double amount;                     // amount of this line

    LedgerEntry() : amount(0.0) {}
    LedgerEntry(string eid, string wid, string tid, EntryType et, double amt)
        : entryId(eid), walletId(wid), transactionId(tid), entryType(et), amount(amt) {}
    // constructor stores id, wallet, transaction, entry type, and amount
};

// One transfer, top-up, or withdrawal request.
class Transaction {
public:
    string transactionId;      // unique id, e.g. TXN1
    string idempotencyKey;       // caller-supplied dedup key
    string fromWalletId;           // sender, empty for a top-up
    string toWalletId;                // receiver, empty for a withdrawal
    double amount;                       // requested amount
    double fee;                             // fee charged, if any
    TransactionType type;                      // transfer, top-up, or withdrawal
    TransactionStatus status;                     // success or rejected

    Transaction() : amount(0.0), fee(0.0), type(TransactionType::TRANSFER), status(TransactionStatus::REJECTED) {}
    Transaction(string tid, string key, string from, string to, double amt, double f, TransactionType t, TransactionStatus s)
        : transactionId(tid), idempotencyKey(key), fromWalletId(from), toWalletId(to), amount(amt), fee(f), type(t), status(s) {}
    // constructor stores every field describing this transaction
};

// Creates sequential, correctly-prefixed ids for transactions and ledger entries.
class TransactionIdFactory {
    int transactionCounter = 0; // running id counter for transactions
    int entryCounter = 0;         // running id counter for ledger entries

public:
    string nextTransactionId() {
        transactionCounter++;                        // bump id counter
        return "TXN" + to_string(transactionCounter);   // e.g. TXN1
    }

    string nextLedgerEntryId() {
        entryCounter++;                             // bump id counter
        return "LE" + to_string(entryCounter);         // e.g. LE1
    }
};
string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) out << fixed << setprecision(1) << v;
    else out << v;
    return out.str();
}

string entryTypeName(EntryType t) { return t == EntryType::DEBIT ? "DEBIT" : "CREDIT"; }
string statusName(TransactionStatus s) { return s == TransactionStatus::SUCCESS ? "SUCCESS" : "REJECTED"; }

int main() {
    TransactionIdFactory factory;
    Wallet alice("W1", "Alice", 500.0);
    alice.adjustBalance(-200.0);
    string transactionId = factory.nextTransactionId();
    LedgerEntry debit(factory.nextLedgerEntryId(), "W1", transactionId, EntryType::DEBIT, 200.0);
    LedgerEntry credit(factory.nextLedgerEntryId(), "W2", transactionId, EntryType::CREDIT, 200.0);
    Transaction transaction(transactionId, "IK1", "W1", "W2", 200.0, 0.0, TransactionType::TRANSFER, TransactionStatus::SUCCESS);
    cout << "Wallet " << alice.walletId << " owner " << alice.ownerName << " balance " << formatAmount(alice.balance) << endl;
    cout << "Transaction " << transaction.transactionId << " key " << transaction.idempotencyKey << " amount " << formatAmount(transaction.amount) << " fee " << formatAmount(transaction.fee) << " status " << statusName(transaction.status) << endl;
    cout << "Ledger " << entryTypeName(debit.entryType) << " " << formatAmount(debit.amount) << " and " << entryTypeName(credit.entryType) << " " << formatAmount(credit.amount) << endl;
    string nextTransaction = factory.nextTransactionId();
    string nextEntry = factory.nextLedgerEntryId();
    cout << "Next ids: " << nextTransaction << " " << nextEntry << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        TransactionIdFactory factory = new TransactionIdFactory();
        Wallet alice = new Wallet("W1", "Alice", 500.0);
        alice.AdjustBalance(-200.0);
        string transactionId = factory.NextTransactionId();
        LedgerEntry debit = new LedgerEntry(factory.NextLedgerEntryId(), "W1", transactionId, EntryType.DEBIT, 200.0);
        LedgerEntry credit = new LedgerEntry(factory.NextLedgerEntryId(), "W2", transactionId, EntryType.CREDIT, 200.0);
        Transaction transaction = new Transaction(transactionId, "IK1", "W1", "W2", 200.0, 0.0, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
        Console.WriteLine("Wallet " + alice.WalletId + " owner " + alice.OwnerName + " balance " + Fmt.Num(alice.Balance));
        Console.WriteLine("Transaction " + transaction.TransactionId + " key " + transaction.IdempotencyKey + " amount " + Fmt.Num(transaction.Amount) + " fee " + Fmt.Num(transaction.Fee) + " status " + transaction.Status);
        Console.WriteLine("Ledger " + debit.EntryType + " " + Fmt.Num(debit.Amount) + " and " + credit.EntryType + " " + Fmt.Num(credit.Amount));
        string nextTransaction = factory.NextTransactionId();
        string nextEntry = factory.NextLedgerEntryId();
        Console.WriteLine("Next ids: " + nextTransaction + " " + nextEntry);
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        if (v == Math.Floor(v) && Math.Abs(v) < 1e7)
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString("R", CultureInfo.InvariantCulture);
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }
enum EntryType { DEBIT, CREDIT }

class Wallet
{
    private readonly string walletId;
    private readonly string ownerName;
    private double balance;

    public Wallet(string walletId, string ownerName, double balance)
    {
        this.walletId = walletId;
        this.ownerName = ownerName;
        this.balance = balance;
    }

    public string WalletId { get { return walletId; } }
    public string OwnerName { get { return ownerName; } }
    public double Balance { get { return balance; } }
    public void AdjustBalance(double amount) { balance += amount; }
}

class LedgerEntry
{
    private readonly string entryId;
    private readonly string walletId;
    private readonly string transactionId;
    private readonly EntryType entryType;
    private readonly double amount;

    public LedgerEntry(string entryId, string walletId, string transactionId, EntryType entryType, double amount)
    {
        this.entryId = entryId;
        this.walletId = walletId;
        this.transactionId = transactionId;
        this.entryType = entryType;
        this.amount = amount;
    }

    public EntryType EntryType { get { return entryType; } }
    public double Amount { get { return amount; } }
}

class Transaction
{
    private readonly string transactionId;
    private readonly string idempotencyKey;
    private readonly string fromWalletId;
    private readonly string toWalletId;
    private readonly double amount;
    private readonly double fee;
    private readonly TransactionType type;
    private TransactionStatus status;

    public Transaction(string transactionId, string idempotencyKey, string fromWalletId, string toWalletId, double amount, double fee, TransactionType type, TransactionStatus status)
    {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public string TransactionId { get { return transactionId; } }
    public string IdempotencyKey { get { return idempotencyKey; } }
    public double Amount { get { return amount; } }
    public double Fee { get { return fee; } }
    public TransactionStatus Status { get { return status; } }
}

class TransactionIdFactory
{
    private int transactionCounter = 0;
    private int entryCounter = 0;

    public string NextTransactionId()
    {
        transactionCounter++;
        return "TXN" + transactionCounter;
    }

    public string NextLedgerEntryId()
    {
        entryCounter++;
        return "LE" + entryCounter;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatAmount(v float64) string {
	if v == math.Floor(v) && math.Abs(v) < 1e7 {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type TransactionType int

const (
	TransferType TransactionType = iota
	TopUpType
	WithdrawalType
)

func (t TransactionType) String() string {
	switch t {
	case TransferType:
		return "TRANSFER"
	case TopUpType:
		return "TOPUP"
	default:
		return "WITHDRAWAL"
	}
}

type TransactionStatus int

const (
	StatusSuccess TransactionStatus = iota
	StatusRejected
)

func (s TransactionStatus) String() string {
	if s == StatusSuccess {
		return "SUCCESS"
	}
	return "REJECTED"
}

type EntryType int

const (
	Debit EntryType = iota
	Credit
)

func (e EntryType) String() string {
	if e == Debit {
		return "DEBIT"
	}
	return "CREDIT"
}

type Wallet struct {
	walletID  string
	ownerName string
	balance   float64
}

func NewWallet(walletID, ownerName string, balance float64) *Wallet {
	return &Wallet{walletID: walletID, ownerName: ownerName, balance: balance}
}

func (w *Wallet) WalletID() string             { return w.walletID }
func (w *Wallet) OwnerName() string            { return w.ownerName }
func (w *Wallet) Balance() float64             { return w.balance }
func (w *Wallet) AdjustBalance(amount float64) { w.balance += amount }

type LedgerEntry struct {
	entryID       string
	walletID      string
	transactionID string
	entryType     EntryType
	amount        float64
}

func NewLedgerEntry(entryID, walletID, transactionID string, entryType EntryType, amount float64) *LedgerEntry {
	return &LedgerEntry{entryID: entryID, walletID: walletID, transactionID: transactionID, entryType: entryType, amount: amount}
}

func (e *LedgerEntry) EntryType() EntryType { return e.entryType }
func (e *LedgerEntry) Amount() float64      { return e.amount }

type Transaction struct {
	transactionID  string
	idempotencyKey string
	fromWalletID   string
	toWalletID     string
	amount         float64
	fee            float64
	txType         TransactionType
	status         TransactionStatus
}

func NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID string, amount, fee float64, txType TransactionType, status TransactionStatus) *Transaction {
	return &Transaction{transactionID: transactionID, idempotencyKey: idempotencyKey, fromWalletID: fromWalletID, toWalletID: toWalletID, amount: amount, fee: fee, txType: txType, status: status}
}

func (t *Transaction) TransactionID() string     { return t.transactionID }
func (t *Transaction) IdempotencyKey() string    { return t.idempotencyKey }
func (t *Transaction) Amount() float64           { return t.amount }
func (t *Transaction) Fee() float64              { return t.fee }
func (t *Transaction) Status() TransactionStatus { return t.status }

type TransactionIdFactory struct {
	transactionCounter int
	entryCounter       int
}

func (f *TransactionIdFactory) NextTransactionID() string {
	f.transactionCounter++
	return "TXN" + strconv.Itoa(f.transactionCounter)
}

func (f *TransactionIdFactory) NextLedgerEntryID() string {
	f.entryCounter++
	return "LE" + strconv.Itoa(f.entryCounter)
}

func main() {
	factory := &TransactionIdFactory{}
	alice := NewWallet("W1", "Alice", 500.0)
	alice.AdjustBalance(-200.0)
	transactionID := factory.NextTransactionID()
	debit := NewLedgerEntry(factory.NextLedgerEntryID(), "W1", transactionID, Debit, 200.0)
	credit := NewLedgerEntry(factory.NextLedgerEntryID(), "W2", transactionID, Credit, 200.0)
	transaction := NewTransaction(transactionID, "IK1", "W1", "W2", 200.0, 0.0, TransferType, StatusSuccess)
	fmt.Println("Wallet " + alice.WalletID() + " owner " + alice.OwnerName() + " balance " + formatAmount(alice.Balance()))
	fmt.Println("Transaction " + transaction.TransactionID() + " key " + transaction.IdempotencyKey() + " amount " + formatAmount(transaction.Amount()) + " fee " + formatAmount(transaction.Fee()) + " status " + transaction.Status().String())
	fmt.Println("Ledger " + debit.EntryType().String() + " " + formatAmount(debit.Amount()) + " and " + credit.EntryType().String() + " " + formatAmount(credit.Amount()))
	nextTransaction := factory.NextTransactionID()
	nextEntry := factory.NextLedgerEntryID()
	fmt.Println("Next ids: " + nextTransaction + " " + nextEntry)
}

```

FeeStrategy, NoFeeStrategy, PercentageFeeStrategy, WalletObserver and ConsoleWalletObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        FeeStrategy transferFee = new NoFeeStrategy();
        FeeStrategy withdrawalFee = new PercentageFeeStrategy(0.02);
        System.out.println("Transfer fee on 200.0: " + transferFee.calculateFee(200.0));
        System.out.println("Withdrawal fee on 100.0: " + withdrawalFee.calculateFee(100.0));
        WalletObserver observer = new ConsoleWalletObserver();
        Transaction transaction = new Transaction("TXN1", "IK1", "Bob", "EXTERNAL_BANK", 100.0, withdrawalFee.calculateFee(100.0), TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
        observer.onTransactionProcessed(transaction);
        observer.onTransactionRejected("Alice", "Insufficient balance");
        observer.onDuplicateDetected("IK1");
    }
}

// Strategy interface: how much fee a transaction type charges.
interface FeeStrategy {
    double calculateFee(double amount); // returns the fee owed on this amount
}

// Peer-to-peer transfers are free.
class NoFeeStrategy implements FeeStrategy {
    @Override
    public double calculateFee(double amount) { return 0.0; } // always zero
}

// Withdrawals to an external bank charge a percentage of the amount.
class PercentageFeeStrategy implements FeeStrategy {
    private final double percentage; // e.g. 0.02 for 2 percent

    public PercentageFeeStrategy(double percentage) {
        this.percentage = percentage; // store the rate
    }

    @Override
    public double calculateFee(double amount) { return amount * percentage; } // proportional fee
}

// Observer interface: reacts to wallet lifecycle events.
interface WalletObserver {
    void onTransactionProcessed(Transaction transaction);      // a transaction succeeded
    void onTransactionRejected(String walletId, String reason);  // a transaction failed validation
    void onDuplicateDetected(String idempotencyKey);              // a retry was deduplicated
}

// Simple observer that prints events to the console.
class ConsoleWalletObserver implements WalletObserver {
    @Override
    public void onTransactionProcessed(Transaction transaction) {
        System.out.println("Transaction " + transaction.getTransactionId() + " processed: amount " + transaction.getAmount() + " fee " + transaction.getFee());
    }

    @Override
    public void onTransactionRejected(String walletId, String reason) {
        System.out.println("Transaction rejected for " + walletId + ": " + reason);
    }

    @Override
    public void onDuplicateDetected(String idempotencyKey) {
        System.out.println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }

class Transaction {
    private final String transactionId;
    private final String idempotencyKey;
    private final String fromWalletId;
    private final String toWalletId;
    private final double amount;
    private final double fee;
    private final TransactionType type;
    private TransactionStatus status;

    public Transaction(String transactionId, String idempotencyKey, String fromWalletId, String toWalletId, double amount, double fee, TransactionType type, TransactionStatus status) {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public String getTransactionId() { return transactionId; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public double getAmount() { return amount; }
    public double getFee() { return fee; }
    public TransactionStatus getStatus() { return status; }
}

```

**python**

```python
from enum import Enum

class TransactionType(Enum):
    TRANSFER = "TRANSFER"
    TOPUP = "TOPUP"
    WITHDRAWAL = "WITHDRAWAL"

class TransactionStatus(Enum):
    SUCCESS = "SUCCESS"
    REJECTED = "REJECTED"

class Transaction:
    def __init__(self, transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, tx_type, status):
        self.transaction_id = transaction_id
        self.idempotency_key = idempotency_key
        self.from_wallet_id = from_wallet_id
        self.to_wallet_id = to_wallet_id
        self.amount = amount
        self.fee = fee
        self.type = tx_type
        self.status = status

# Strategy interface: how much fee a transaction type charges.
class FeeStrategy:
    def calculate_fee(self, amount): raise NotImplementedError

# Peer-to-peer transfers are free.
class NoFeeStrategy(FeeStrategy):
    def calculate_fee(self, amount):
        return 0.0  # always zero

# Withdrawals to an external bank charge a percentage of the amount.
class PercentageFeeStrategy(FeeStrategy):
    def __init__(self, percentage):
        self.percentage = percentage  # e.g. 0.02 for 2 percent

    def calculate_fee(self, amount):
        return amount * self.percentage  # proportional fee

# Observer interface: reacts to wallet lifecycle events.
class WalletObserver:
    def on_transaction_processed(self, transaction): raise NotImplementedError
    def on_transaction_rejected(self, wallet_id, reason): raise NotImplementedError
    def on_duplicate_detected(self, idempotency_key): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleWalletObserver(WalletObserver):
    def on_transaction_processed(self, transaction):
        print(f"Transaction {transaction.transaction_id} processed: amount {transaction.amount} fee {transaction.fee}")

    def on_transaction_rejected(self, wallet_id, reason):
        print(f"Transaction rejected for {wallet_id}: {reason}")

    def on_duplicate_detected(self, idempotency_key):
        print(f"Duplicate detected for idempotency key {idempotency_key}, returning original result")

def main():
    transfer_fee = NoFeeStrategy()
    withdrawal_fee = PercentageFeeStrategy(0.02)
    print(f"Transfer fee on 200.0: {transfer_fee.calculate_fee(200.0)}")
    print(f"Withdrawal fee on 100.0: {withdrawal_fee.calculate_fee(100.0)}")
    observer = ConsoleWalletObserver()
    transaction = Transaction("TXN1", "IK1", "Bob", "EXTERNAL_BANK", 100.0, withdrawal_fee.calculate_fee(100.0), TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS)
    observer.on_transaction_processed(transaction)
    observer.on_transaction_rejected("Alice", "Insufficient balance")
    observer.on_duplicate_detected("IK1")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
#include <sstream>
#include <iomanip>
#include <cmath>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) out << fixed << setprecision(1) << v;
    else out << v;
    return out.str();
}

enum class TransactionType { TRANSFER, TOPUP, WITHDRAWAL };
enum class TransactionStatus { SUCCESS, REJECTED };

class Transaction {
public:
    string transactionId;
    string idempotencyKey;
    string fromWalletId;
    string toWalletId;
    double amount;
    double fee;
    TransactionType type;
    TransactionStatus status;

    Transaction() : amount(0.0), fee(0.0), type(TransactionType::TRANSFER), status(TransactionStatus::REJECTED) {}
    Transaction(string tid, string key, string from, string to, double amt, double f, TransactionType t, TransactionStatus s)
        : transactionId(tid), idempotencyKey(key), fromWalletId(from), toWalletId(to), amount(amt), fee(f), type(t), status(s) {}
};


// Strategy interface: how much fee a transaction type charges.
class FeeStrategy {
public:
    virtual double calculateFee(double amount) = 0;
    virtual ~FeeStrategy() {}
};

// Peer-to-peer transfers are free.
class NoFeeStrategy : public FeeStrategy {
public:
    double calculateFee(double amount) override { return 0.0; } // always zero
};

// Withdrawals to an external bank charge a percentage of the amount.
class PercentageFeeStrategy : public FeeStrategy {
    double percentage; // e.g. 0.02 for 2 percent

public:
    PercentageFeeStrategy(double p) : percentage(p) {} // store the rate

    double calculateFee(double amount) override { return amount * percentage; } // proportional fee
};

// Observer interface: reacts to wallet lifecycle events.
class WalletObserver {
public:
    virtual void onTransactionProcessed(const Transaction& transaction) = 0;
    virtual void onTransactionRejected(const string& walletId, const string& reason) = 0;
    virtual void onDuplicateDetected(const string& idempotencyKey) = 0;
    virtual ~WalletObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleWalletObserver : public WalletObserver {
public:
    void onTransactionProcessed(const Transaction& transaction) override {
        cout << "Transaction " << transaction.transactionId << " processed: amount " << formatAmount(transaction.amount) << " fee " << formatAmount(transaction.fee) << endl;
    }
    void onTransactionRejected(const string& walletId, const string& reason) override {
        cout << "Transaction rejected for " << walletId << ": " << reason << endl;
    }
    void onDuplicateDetected(const string& idempotencyKey) override {
        cout << "Duplicate detected for idempotency key " << idempotencyKey << ", returning original result" << endl;
    }
};

int main() {
    NoFeeStrategy transferFee;
    PercentageFeeStrategy withdrawalFee(0.02);
    cout << "Transfer fee on 200.0: " << formatAmount(transferFee.calculateFee(200.0)) << endl;
    cout << "Withdrawal fee on 100.0: " << formatAmount(withdrawalFee.calculateFee(100.0)) << endl;
    ConsoleWalletObserver consoleObserver;
    WalletObserver& observer = consoleObserver;
    Transaction transaction("TXN1", "IK1", "Bob", "EXTERNAL_BANK", 100.0, withdrawalFee.calculateFee(100.0), TransactionType::WITHDRAWAL, TransactionStatus::SUCCESS);
    observer.onTransactionProcessed(transaction);
    observer.onTransactionRejected("Alice", "Insufficient balance");
    observer.onDuplicateDetected("IK1");
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        FeeStrategy transferFee = new NoFeeStrategy();
        FeeStrategy withdrawalFee = new PercentageFeeStrategy(0.02);
        Console.WriteLine("Transfer fee on 200.0: " + Fmt.Num(transferFee.CalculateFee(200.0)));
        Console.WriteLine("Withdrawal fee on 100.0: " + Fmt.Num(withdrawalFee.CalculateFee(100.0)));
        WalletObserver observer = new ConsoleWalletObserver();
        Transaction transaction = new Transaction("TXN1", "IK1", "Bob", "EXTERNAL_BANK", 100.0, withdrawalFee.CalculateFee(100.0), TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
        observer.OnTransactionProcessed(transaction);
        observer.OnTransactionRejected("Alice", "Insufficient balance");
        observer.OnDuplicateDetected("IK1");
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        if (v == Math.Floor(v) && Math.Abs(v) < 1e7)
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString("R", CultureInfo.InvariantCulture);
    }
}

interface FeeStrategy
{
    double CalculateFee(double amount);
}

class NoFeeStrategy : FeeStrategy
{
    public double CalculateFee(double amount) { return 0.0; }
}

class PercentageFeeStrategy : FeeStrategy
{
    private readonly double percentage;

    public PercentageFeeStrategy(double percentage)
    {
        this.percentage = percentage;
    }

    public double CalculateFee(double amount) { return amount * percentage; }
}

interface WalletObserver
{
    void OnTransactionProcessed(Transaction transaction);
    void OnTransactionRejected(string walletId, string reason);
    void OnDuplicateDetected(string idempotencyKey);
}

class ConsoleWalletObserver : WalletObserver
{
    public void OnTransactionProcessed(Transaction transaction)
    {
        Console.WriteLine("Transaction " + transaction.TransactionId + " processed: amount " + Fmt.Num(transaction.Amount) + " fee " + Fmt.Num(transaction.Fee));
    }

    public void OnTransactionRejected(string walletId, string reason)
    {
        Console.WriteLine("Transaction rejected for " + walletId + ": " + reason);
    }

    public void OnDuplicateDetected(string idempotencyKey)
    {
        Console.WriteLine("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }

class Transaction
{
    private readonly string transactionId;
    private readonly string idempotencyKey;
    private readonly string fromWalletId;
    private readonly string toWalletId;
    private readonly double amount;
    private readonly double fee;
    private readonly TransactionType type;
    private TransactionStatus status;

    public Transaction(string transactionId, string idempotencyKey, string fromWalletId, string toWalletId, double amount, double fee, TransactionType type, TransactionStatus status)
    {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public string TransactionId { get { return transactionId; } }
    public string IdempotencyKey { get { return idempotencyKey; } }
    public double Amount { get { return amount; } }
    public double Fee { get { return fee; } }
    public TransactionStatus Status { get { return status; } }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatAmount(v float64) string {
	if v == math.Floor(v) && math.Abs(v) < 1e7 {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type TransactionType int

const (
	TransferType TransactionType = iota
	TopUpType
	WithdrawalType
)

type TransactionStatus int

const (
	StatusSuccess TransactionStatus = iota
	StatusRejected
)

type Transaction struct {
	transactionID  string
	idempotencyKey string
	fromWalletID   string
	toWalletID     string
	amount         float64
	fee            float64
	txType         TransactionType
	status         TransactionStatus
}

func NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID string, amount, fee float64, txType TransactionType, status TransactionStatus) *Transaction {
	return &Transaction{transactionID: transactionID, idempotencyKey: idempotencyKey, fromWalletID: fromWalletID, toWalletID: toWalletID, amount: amount, fee: fee, txType: txType, status: status}
}

func (t *Transaction) TransactionID() string     { return t.transactionID }
func (t *Transaction) IdempotencyKey() string    { return t.idempotencyKey }
func (t *Transaction) Amount() float64           { return t.amount }
func (t *Transaction) Fee() float64              { return t.fee }
func (t *Transaction) Status() TransactionStatus { return t.status }

type FeeStrategy interface {
	CalculateFee(amount float64) float64
}

type NoFeeStrategy struct{}

func (s NoFeeStrategy) CalculateFee(amount float64) float64 { return 0.0 }

type PercentageFeeStrategy struct {
	percentage float64
}

func NewPercentageFeeStrategy(percentage float64) *PercentageFeeStrategy {
	return &PercentageFeeStrategy{percentage: percentage}
}

func (s *PercentageFeeStrategy) CalculateFee(amount float64) float64 { return amount * s.percentage }

type WalletObserver interface {
	OnTransactionProcessed(transaction *Transaction)
	OnTransactionRejected(walletID, reason string)
	OnDuplicateDetected(idempotencyKey string)
}

type ConsoleWalletObserver struct{}

func (o ConsoleWalletObserver) OnTransactionProcessed(transaction *Transaction) {
	fmt.Println("Transaction " + transaction.TransactionID() + " processed: amount " + formatAmount(transaction.Amount()) + " fee " + formatAmount(transaction.Fee()))
}

func (o ConsoleWalletObserver) OnTransactionRejected(walletID, reason string) {
	fmt.Println("Transaction rejected for " + walletID + ": " + reason)
}

func (o ConsoleWalletObserver) OnDuplicateDetected(idempotencyKey string) {
	fmt.Println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result")
}

func main() {
	var transferFee FeeStrategy = NoFeeStrategy{}
	var withdrawalFee FeeStrategy = NewPercentageFeeStrategy(0.02)
	fmt.Println("Transfer fee on 200.0: " + formatAmount(transferFee.CalculateFee(200.0)))
	fmt.Println("Withdrawal fee on 100.0: " + formatAmount(withdrawalFee.CalculateFee(100.0)))
	var observer WalletObserver = ConsoleWalletObserver{}
	transaction := NewTransaction("TXN1", "IK1", "Bob", "EXTERNAL_BANK", 100.0, withdrawalFee.CalculateFee(100.0), WithdrawalType, StatusSuccess)
	observer.OnTransactionProcessed(transaction)
	observer.OnTransactionRejected("Alice", "Insufficient balance")
	observer.OnDuplicateDetected("IK1")
}

```

WalletService, including the transfer, withdraw and ledger integrity logic:

**java**

```java
public class Main {
    public static void main(String[] args) {
        WalletService service = new WalletService();
        service.addObserver(new ConsoleWalletObserver());
        TransactionIdFactory factory = new TransactionIdFactory();
        service.addWallet(new Wallet("Alice", "Alice", 500.0));
        service.addWallet(new Wallet("Bob", "Bob", 100.0));
        service.transfer("Alice", "Bob", 200.0, "IK1", factory);
        service.withdraw("Bob", 100.0, "IK2", factory);
        System.out.println("Alice=" + service.getWallet("Alice").getBalance() + " Bob=" + service.getWallet("Bob").getBalance());
        System.out.println("External bank=" + service.getWallet("EXTERNAL_BANK").getBalance() + " Fees=" + service.getWallet("FEE_COLLECTION").getBalance());
        System.out.println("Ledger balanced: " + service.verifyLedgerIntegrity());
    }
}

// Custom exceptions for the realistic failure modes.
class InsufficientBalanceException extends RuntimeException {
    public InsufficientBalanceException(String msg) { super(msg); }
}
class WalletNotFoundException extends RuntimeException {
    public WalletNotFoundException(String msg) { super(msg); }
}
class InvalidTransactionException extends RuntimeException {
    public InvalidTransactionException(String msg) { super(msg); }
}

// The core money-movement engine tying every piece together.
class WalletService {
    private final java.util.Map<String, Wallet> wallets = new java.util.HashMap<>();                     // walletId -> Wallet
    private final java.util.Map<String, Transaction> idempotencyStore = new java.util.HashMap<>();          // idempotencyKey -> Transaction
    private final java.util.List<LedgerEntry> ledger = new java.util.ArrayList<>();                            // every ledger line ever written
    private final java.util.List<WalletObserver> observers = new java.util.ArrayList<>();                        // listeners
    private static final String EXTERNAL_BANK = "EXTERNAL_BANK";                                                    // pseudo wallet for outbound funds
    private static final String FEE_COLLECTION = "FEE_COLLECTION";                                                     // pseudo wallet for collected fees

    public WalletService() {
        wallets.put(EXTERNAL_BANK, new Wallet(EXTERNAL_BANK, "External Bank", 0.0));   // register the external sink
        wallets.put(FEE_COLLECTION, new Wallet(FEE_COLLECTION, "Fee Collection", 0.0)); // register the fee sink
    }

    public void addWallet(Wallet wallet) { wallets.put(wallet.getWalletId(), wallet); } // register a real wallet
    public void addObserver(WalletObserver observer) { observers.add(observer); }          // register a listener

    private void writeEntry(String walletId, String transactionId, EntryType type, double amount, TransactionIdFactory factory) {
        ledger.add(new LedgerEntry(factory.nextLedgerEntryId(), walletId, transactionId, type, amount)); // append one ledger line
    }

    // Moves funds between two wallets, free of fees, deduplicated by idempotency key.
    public synchronized Transaction transfer(String fromWalletId, String toWalletId, double amount, String idempotencyKey, TransactionIdFactory factory) {
        if (idempotencyStore.containsKey(idempotencyKey)) {                     // already processed this exact request
            for (WalletObserver obs : observers) obs.onDuplicateDetected(idempotencyKey); // notify
            return idempotencyStore.get(idempotencyKey);                            // return the original result untouched
        }
        if (fromWalletId.equals(toWalletId)) throw new InvalidTransactionException("Cannot transfer to the same wallet"); // reject self-transfer
        if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");   // reject non-positive amount
        Wallet from = wallets.get(fromWalletId);                                                // sender
        Wallet to = wallets.get(toWalletId);                                                       // receiver
        if (from == null || to == null) throw new WalletNotFoundException("Unknown wallet");         // reject unknown wallet
        FeeStrategy feeStrategy = new NoFeeStrategy();                                                  // peer-to-peer transfers are free
        double fee = feeStrategy.calculateFee(amount);                                                    // compute fee, zero here
        if (from.getBalance() < amount + fee) {                                                              // not enough funds
            for (WalletObserver obs : observers) obs.onTransactionRejected(fromWalletId, "Insufficient balance"); // notify
            throw new InsufficientBalanceException("Not enough balance in " + fromWalletId);
        }
        String transactionId = factory.nextTransactionId();                                                    // build id
        from.adjustBalance(-amount);                                                                             // debit sender
        to.adjustBalance(amount);                                                                                  // credit receiver
        writeEntry(fromWalletId, transactionId, EntryType.DEBIT, amount, factory);                                   // ledger debit line
        writeEntry(toWalletId, transactionId, EntryType.CREDIT, amount, factory);                                      // ledger credit line
        Transaction transaction = new Transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
        idempotencyStore.put(idempotencyKey, transaction);                                                          // remember this key's result
        for (WalletObserver obs : observers) obs.onTransactionProcessed(transaction);                                  // notify
        return transaction; // hand back the completed transaction
    }

    // Moves funds out of a wallet to an external bank, applying a percentage fee, deduplicated by idempotency key.
    public synchronized Transaction withdraw(String walletId, double amount, String idempotencyKey, TransactionIdFactory factory) {
        if (idempotencyStore.containsKey(idempotencyKey)) {                     // already processed this exact request
            for (WalletObserver obs : observers) obs.onDuplicateDetected(idempotencyKey); // notify
            return idempotencyStore.get(idempotencyKey);                            // return the original result untouched
        }
        if (amount <= 0) throw new InvalidTransactionException("Amount must be positive"); // reject non-positive amount
        Wallet wallet = wallets.get(walletId);                                               // withdrawing wallet
        if (wallet == null) throw new WalletNotFoundException("Unknown wallet");               // reject unknown wallet
        FeeStrategy feeStrategy = new PercentageFeeStrategy(0.02);                                // withdrawals charge 2 percent
        double fee = feeStrategy.calculateFee(amount);                                              // compute fee
        if (wallet.getBalance() < amount + fee) {                                                     // not enough funds
            for (WalletObserver obs : observers) obs.onTransactionRejected(walletId, "Insufficient balance"); // notify
            throw new InsufficientBalanceException("Not enough balance in " + walletId);
        }
        String transactionId = factory.nextTransactionId();                                          // build id
        wallet.adjustBalance(-(amount + fee));                                                          // debit the full amount plus fee
        wallets.get(EXTERNAL_BANK).adjustBalance(amount);                                                  // funds leave to the external bank
        wallets.get(FEE_COLLECTION).adjustBalance(fee);                                                      // fee collected internally
        writeEntry(walletId, transactionId, EntryType.DEBIT, amount + fee, factory);                           // ledger debit line
        writeEntry(EXTERNAL_BANK, transactionId, EntryType.CREDIT, amount, factory);                             // ledger credit to external bank
        writeEntry(FEE_COLLECTION, transactionId, EntryType.CREDIT, fee, factory);                                 // ledger credit to fee collection
        Transaction transaction = new Transaction(transactionId, idempotencyKey, walletId, EXTERNAL_BANK, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
        idempotencyStore.put(idempotencyKey, transaction);                                                     // remember this key's result
        for (WalletObserver obs : observers) obs.onTransactionProcessed(transaction);                             // notify
        return transaction; // hand back the completed transaction
    }

    // Confirms the system-wide double-entry invariant: total debits equal total credits.
    public boolean verifyLedgerIntegrity() {
        double totalDebits = 0.0;                                    // running debit total
        double totalCredits = 0.0;                                     // running credit total
        for (LedgerEntry entry : ledger) {                                // scan every ledger line ever written
            if (entry.getEntryType() == EntryType.DEBIT) totalDebits += entry.getAmount();   // accumulate debits
            else totalCredits += entry.getAmount();                                             // accumulate credits
        }
        return Math.abs(totalDebits-totalCredits) < 0.0001; // true only if the books balance
    }

    public Wallet getWallet(String walletId) { return wallets.get(walletId); } // wallet lookup, used by the demo to print balances
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }
enum EntryType { DEBIT, CREDIT }

class Wallet {
    private final String walletId;
    private final String ownerName;
    private double balance;

    public Wallet(String walletId, String ownerName, double balance) {
        this.walletId = walletId;
        this.ownerName = ownerName;
        this.balance = balance;
    }

    public String getWalletId() { return walletId; }
    public String getOwnerName() { return ownerName; }
    public double getBalance() { return balance; }
    public void adjustBalance(double amount) { balance += amount; }
}

class LedgerEntry {
    private final String entryId;
    private final String walletId;
    private final String transactionId;
    private final EntryType entryType;
    private final double amount;

    public LedgerEntry(String entryId, String walletId, String transactionId, EntryType entryType, double amount) {
        this.entryId = entryId;
        this.walletId = walletId;
        this.transactionId = transactionId;
        this.entryType = entryType;
        this.amount = amount;
    }

    public EntryType getEntryType() { return entryType; }
    public double getAmount() { return amount; }
}

class Transaction {
    private final String transactionId;
    private final String idempotencyKey;
    private final String fromWalletId;
    private final String toWalletId;
    private final double amount;
    private final double fee;
    private final TransactionType type;
    private TransactionStatus status;

    public Transaction(String transactionId, String idempotencyKey, String fromWalletId, String toWalletId, double amount, double fee, TransactionType type, TransactionStatus status) {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public String getTransactionId() { return transactionId; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public double getAmount() { return amount; }
    public double getFee() { return fee; }
    public TransactionStatus getStatus() { return status; }
}

class TransactionIdFactory {
    private int transactionCounter = 0;
    private int entryCounter = 0;

    public String nextTransactionId() {
        transactionCounter++;
        return "TXN" + transactionCounter;
    }

    public String nextLedgerEntryId() {
        entryCounter++;
        return "LE" + entryCounter;
    }
}

interface FeeStrategy {
    double calculateFee(double amount);
}

class NoFeeStrategy implements FeeStrategy {
    @Override
    public double calculateFee(double amount) { return 0.0; }
}

class PercentageFeeStrategy implements FeeStrategy {
    private final double percentage;

    public PercentageFeeStrategy(double percentage) {
        this.percentage = percentage;
    }

    @Override
    public double calculateFee(double amount) { return amount * percentage; }
}

interface WalletObserver {
    void onTransactionProcessed(Transaction transaction);
    void onTransactionRejected(String walletId, String reason);
    void onDuplicateDetected(String idempotencyKey);
}

class ConsoleWalletObserver implements WalletObserver {
    @Override
    public void onTransactionProcessed(Transaction transaction) {
        System.out.println("Transaction " + transaction.getTransactionId() + " processed: amount " + transaction.getAmount() + " fee " + transaction.getFee());
    }

    @Override
    public void onTransactionRejected(String walletId, String reason) {
        System.out.println("Transaction rejected for " + walletId + ": " + reason);
    }

    @Override
    public void onDuplicateDetected(String idempotencyKey) {
        System.out.println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

```

**python**

```python
class TransactionType:
    TRANSFER = "TRANSFER"
    TOPUP = "TOPUP"
    WITHDRAWAL = "WITHDRAWAL"

class TransactionStatus:
    SUCCESS = "SUCCESS"
    REJECTED = "REJECTED"

class EntryType:
    DEBIT = "DEBIT"
    CREDIT = "CREDIT"

class Wallet:
    def __init__(self, wallet_id, owner_name, balance):
        self.wallet_id = wallet_id
        self.owner_name = owner_name
        self.balance = balance

    def adjust_balance(self, amount):
        self.balance += amount

class LedgerEntry:
    def __init__(self, entry_id, wallet_id, transaction_id, entry_type, amount):
        self.entry_id = entry_id
        self.wallet_id = wallet_id
        self.transaction_id = transaction_id
        self.entry_type = entry_type
        self.amount = amount

class Transaction:
    def __init__(self, transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, tx_type, status):
        self.transaction_id = transaction_id
        self.idempotency_key = idempotency_key
        self.from_wallet_id = from_wallet_id
        self.to_wallet_id = to_wallet_id
        self.amount = amount
        self.fee = fee
        self.type = tx_type
        self.status = status

class TransactionIdFactory:
    def __init__(self):
        self.transaction_counter = 0
        self.entry_counter = 0

    def next_transaction_id(self):
        self.transaction_counter += 1
        return f"TXN{self.transaction_counter}"

    def next_ledger_entry_id(self):
        self.entry_counter += 1
        return f"LE{self.entry_counter}"

class FeeStrategy:
    def calculate_fee(self, amount): raise NotImplementedError

class NoFeeStrategy(FeeStrategy):
    def calculate_fee(self, amount):
        return 0.0

class PercentageFeeStrategy(FeeStrategy):
    def __init__(self, percentage):
        self.percentage = percentage

    def calculate_fee(self, amount):
        return amount * self.percentage

class WalletObserver:
    def on_transaction_processed(self, transaction): raise NotImplementedError
    def on_transaction_rejected(self, wallet_id, reason): raise NotImplementedError
    def on_duplicate_detected(self, idempotency_key): raise NotImplementedError

class ConsoleWalletObserver(WalletObserver):
    def on_transaction_processed(self, transaction):
        print(f"Transaction {transaction.transaction_id} processed: amount {transaction.amount} fee {transaction.fee}")

    def on_transaction_rejected(self, wallet_id, reason):
        print(f"Transaction rejected for {wallet_id}: {reason}")

    def on_duplicate_detected(self, idempotency_key):
        print(f"Duplicate detected for idempotency key {idempotency_key}, returning original result")

# Custom exceptions for the realistic failure modes.
class InsufficientBalanceException(Exception): pass
class WalletNotFoundException(Exception): pass
class InvalidTransactionException(Exception): pass

# The core money-movement engine tying every piece together.
class WalletService:
    EXTERNAL_BANK = "EXTERNAL_BANK"    # pseudo wallet for outbound funds
    FEE_COLLECTION = "FEE_COLLECTION"    # pseudo wallet for collected fees

    def __init__(self):
        self.wallets = {}            # walletId -> Wallet
        self.idempotency_store = {}    # idempotencyKey -> Transaction
        self.ledger = []                 # every ledger line ever written
        self.observers = []                 # listeners
        self.wallets[self.EXTERNAL_BANK] = Wallet(self.EXTERNAL_BANK, "External Bank", 0.0)     # register the external sink
        self.wallets[self.FEE_COLLECTION] = Wallet(self.FEE_COLLECTION, "Fee Collection", 0.0)  # register the fee sink

    def add_wallet(self, wallet):
        self.wallets[wallet.wallet_id] = wallet  # register a real wallet

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _write_entry(self, wallet_id, transaction_id, entry_type, amount, factory):
        self.ledger.append(LedgerEntry(factory.next_ledger_entry_id(), wallet_id, transaction_id, entry_type, amount))  # append one ledger line

    def transfer(self, from_wallet_id, to_wallet_id, amount, idempotency_key, factory):
        if idempotency_key in self.idempotency_store:  # already processed this exact request
            for obs in self.observers:
                obs.on_duplicate_detected(idempotency_key)  # notify
            return self.idempotency_store[idempotency_key]  # return the original result untouched
        if from_wallet_id == to_wallet_id:
            raise InvalidTransactionException("Cannot transfer to the same wallet")  # reject self-transfer
        if amount <= 0:
            raise InvalidTransactionException("Amount must be positive")  # reject non-positive amount
        from_wallet = self.wallets.get(from_wallet_id)  # sender
        to_wallet = self.wallets.get(to_wallet_id)         # receiver
        if from_wallet is None or to_wallet is None:
            raise WalletNotFoundException("Unknown wallet")  # reject unknown wallet
        fee_strategy = NoFeeStrategy()  # peer-to-peer transfers are free
        fee = fee_strategy.calculate_fee(amount)  # compute fee, zero here
        if from_wallet.balance < amount + fee:  # not enough funds
            for obs in self.observers:
                obs.on_transaction_rejected(from_wallet_id, "Insufficient balance")  # notify
            raise InsufficientBalanceException(f"Not enough balance in {from_wallet_id}")
        transaction_id = factory.next_transaction_id()  # build id
        from_wallet.adjust_balance(-amount)  # debit sender
        to_wallet.adjust_balance(amount)  # credit receiver
        self._write_entry(from_wallet_id, transaction_id, EntryType.DEBIT, amount, factory)  # ledger debit line
        self._write_entry(to_wallet_id, transaction_id, EntryType.CREDIT, amount, factory)  # ledger credit line
        transaction = Transaction(transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS)
        self.idempotency_store[idempotency_key] = transaction  # remember this key's result
        for obs in self.observers:
            obs.on_transaction_processed(transaction)  # notify
        return transaction  # hand back the completed transaction

    def withdraw(self, wallet_id, amount, idempotency_key, factory):
        if idempotency_key in self.idempotency_store:  # already processed this exact request
            for obs in self.observers:
                obs.on_duplicate_detected(idempotency_key)  # notify
            return self.idempotency_store[idempotency_key]  # return the original result untouched
        if amount <= 0:
            raise InvalidTransactionException("Amount must be positive")  # reject non-positive amount
        wallet = self.wallets.get(wallet_id)  # withdrawing wallet
        if wallet is None:
            raise WalletNotFoundException("Unknown wallet")  # reject unknown wallet
        fee_strategy = PercentageFeeStrategy(0.02)  # withdrawals charge 2 percent
        fee = fee_strategy.calculate_fee(amount)  # compute fee
        if wallet.balance < amount + fee:  # not enough funds
            for obs in self.observers:
                obs.on_transaction_rejected(wallet_id, "Insufficient balance")  # notify
            raise InsufficientBalanceException(f"Not enough balance in {wallet_id}")
        transaction_id = factory.next_transaction_id()  # build id
        wallet.adjust_balance(-(amount + fee))  # debit the full amount plus fee
        self.wallets[self.EXTERNAL_BANK].adjust_balance(amount)  # funds leave to the external bank
        self.wallets[self.FEE_COLLECTION].adjust_balance(fee)  # fee collected internally
        self._write_entry(wallet_id, transaction_id, EntryType.DEBIT, amount + fee, factory)  # ledger debit line
        self._write_entry(self.EXTERNAL_BANK, transaction_id, EntryType.CREDIT, amount, factory)  # ledger credit to external bank
        self._write_entry(self.FEE_COLLECTION, transaction_id, EntryType.CREDIT, fee, factory)  # ledger credit to fee collection
        transaction = Transaction(transaction_id, idempotency_key, wallet_id, self.EXTERNAL_BANK, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS)
        self.idempotency_store[idempotency_key] = transaction  # remember this key's result
        for obs in self.observers:
            obs.on_transaction_processed(transaction)  # notify
        return transaction  # hand back the completed transaction

    def verify_ledger_integrity(self):
        total_debits = 0.0    # running debit total
        total_credits = 0.0     # running credit total
        for entry in self.ledger:  # scan every ledger line ever written
            if entry.entry_type == EntryType.DEBIT:
                total_debits += entry.amount  # accumulate debits
            else:
                total_credits += entry.amount  # accumulate credits
        return abs(total_debits-total_credits) < 0.0001  # true only if the books balance

    def get_wallet(self, wallet_id):
        return self.wallets.get(wallet_id)  # wallet lookup, used by the demo to print balances

def main():
    service = WalletService()
    service.add_observer(ConsoleWalletObserver())
    factory = TransactionIdFactory()
    service.add_wallet(Wallet("Alice", "Alice", 500.0))
    service.add_wallet(Wallet("Bob", "Bob", 100.0))
    service.transfer("Alice", "Bob", 200.0, "IK1", factory)
    service.withdraw("Bob", 100.0, "IK2", factory)
    print(f"Alice={service.get_wallet('Alice').balance} Bob={service.get_wallet('Bob').balance}")
    print(f"External bank={service.get_wallet('EXTERNAL_BANK').balance} Fees={service.get_wallet('FEE_COLLECTION').balance}")
    print(f"Ledger balanced: {'true' if service.verify_ledger_integrity() else 'false'}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <cmath>
#include <stdexcept>
#include <sstream>
#include <iomanip>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) out << fixed << setprecision(1) << v;
    else out << v;
    return out.str();
}

enum class TransactionType { TRANSFER, TOPUP, WITHDRAWAL };
enum class TransactionStatus { SUCCESS, REJECTED };
enum class EntryType { DEBIT, CREDIT };

class Wallet {
public:
    string walletId;
    string ownerName;
    double balance;

    Wallet() : balance(0.0) {}
    Wallet(string id, string owner, double bal) : walletId(id), ownerName(owner), balance(bal) {}

    void adjustBalance(double amount) { balance += amount; }
};

class LedgerEntry {
public:
    string entryId;
    string walletId;
    string transactionId;
    EntryType entryType;
    double amount;

    LedgerEntry() : amount(0.0) {}
    LedgerEntry(string eid, string wid, string tid, EntryType et, double amt)
        : entryId(eid), walletId(wid), transactionId(tid), entryType(et), amount(amt) {}
};

class Transaction {
public:
    string transactionId;
    string idempotencyKey;
    string fromWalletId;
    string toWalletId;
    double amount;
    double fee;
    TransactionType type;
    TransactionStatus status;

    Transaction() : amount(0.0), fee(0.0), type(TransactionType::TRANSFER), status(TransactionStatus::REJECTED) {}
    Transaction(string tid, string key, string from, string to, double amt, double f, TransactionType t, TransactionStatus s)
        : transactionId(tid), idempotencyKey(key), fromWalletId(from), toWalletId(to), amount(amt), fee(f), type(t), status(s) {}
};

class TransactionIdFactory {
    int transactionCounter = 0;
    int entryCounter = 0;

public:
    string nextTransactionId() {
        transactionCounter++;
        return "TXN" + to_string(transactionCounter);
    }

    string nextLedgerEntryId() {
        entryCounter++;
        return "LE" + to_string(entryCounter);
    }
};

class FeeStrategy {
public:
    virtual double calculateFee(double amount) = 0;
    virtual ~FeeStrategy() {}
};

class NoFeeStrategy : public FeeStrategy {
public:
    double calculateFee(double amount) override { return 0.0; }
};

class PercentageFeeStrategy : public FeeStrategy {
    double percentage;

public:
    PercentageFeeStrategy(double p) : percentage(p) {}

    double calculateFee(double amount) override { return amount * percentage; }
};

class WalletObserver {
public:
    virtual void onTransactionProcessed(const Transaction& transaction) = 0;
    virtual void onTransactionRejected(const string& walletId, const string& reason) = 0;
    virtual void onDuplicateDetected(const string& idempotencyKey) = 0;
    virtual ~WalletObserver() {}
};

class ConsoleWalletObserver : public WalletObserver {
public:
    void onTransactionProcessed(const Transaction& transaction) override {
        cout << "Transaction " << transaction.transactionId << " processed: amount " << formatAmount(transaction.amount) << " fee " << formatAmount(transaction.fee) << endl;
    }
    void onTransactionRejected(const string& walletId, const string& reason) override {
        cout << "Transaction rejected for " << walletId << ": " << reason << endl;
    }
    void onDuplicateDetected(const string& idempotencyKey) override {
        cout << "Duplicate detected for idempotency key " << idempotencyKey << ", returning original result" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class InsufficientBalanceException : public runtime_error {
public: InsufficientBalanceException(const string& msg) : runtime_error(msg) {}
};
class WalletNotFoundException : public runtime_error {
public: WalletNotFoundException(const string& msg) : runtime_error(msg) {}
};
class InvalidTransactionException : public runtime_error {
public: InvalidTransactionException(const string& msg) : runtime_error(msg) {}
};

// The core money-movement engine tying every piece together.
class WalletService {
    map<string, Wallet> wallets;                    // walletId -> Wallet
    map<string, Transaction> idempotencyStore;         // idempotencyKey -> Transaction
    vector<LedgerEntry> ledger;                          // every ledger line ever written
    vector<shared_ptr<WalletObserver>> observers;          // listeners
    const string EXTERNAL_BANK = "EXTERNAL_BANK";              // pseudo wallet for outbound funds
    const string FEE_COLLECTION = "FEE_COLLECTION";              // pseudo wallet for collected fees

    void writeEntry(string walletId, string transactionId, EntryType type, double amount, TransactionIdFactory& factory) {
        ledger.push_back(LedgerEntry(factory.nextLedgerEntryId(), walletId, transactionId, type, amount)); // append one ledger line
    }

public:
    WalletService() {
        wallets[EXTERNAL_BANK] = Wallet(EXTERNAL_BANK, "External Bank", 0.0);   // register the external sink
        wallets[FEE_COLLECTION] = Wallet(FEE_COLLECTION, "Fee Collection", 0.0); // register the fee sink
    }

    void addWallet(Wallet wallet) { wallets[wallet.walletId] = wallet; }         // register a real wallet
    void addObserver(shared_ptr<WalletObserver> observer) { observers.push_back(observer); } // register a listener

    Transaction transfer(string fromWalletId, string toWalletId, double amount, string idempotencyKey, TransactionIdFactory& factory) {
        if (idempotencyStore.find(idempotencyKey) != idempotencyStore.end()) {  // already processed this exact request
            for (auto& obs : observers) obs->onDuplicateDetected(idempotencyKey); // notify
            return idempotencyStore.at(idempotencyKey);                             // return the original result untouched
        }
        if (fromWalletId == toWalletId) throw InvalidTransactionException("Cannot transfer to the same wallet"); // reject self-transfer
        if (amount <= 0) throw InvalidTransactionException("Amount must be positive");   // reject non-positive amount
        if (wallets.find(fromWalletId) == wallets.end() || wallets.find(toWalletId) == wallets.end())
            throw WalletNotFoundException("Unknown wallet");                                // reject unknown wallet
        Wallet& from = wallets.at(fromWalletId);                                              // sender
        Wallet& to = wallets.at(toWalletId);                                                     // receiver
        NoFeeStrategy feeStrategy;                                                                 // peer-to-peer transfers are free
        double fee = feeStrategy.calculateFee(amount);                                               // compute fee, zero here
        if (from.balance < amount + fee) {                                                             // not enough funds
            for (auto& obs : observers) obs->onTransactionRejected(fromWalletId, "Insufficient balance"); // notify
            throw InsufficientBalanceException("Not enough balance in " + fromWalletId);
        }
        string transactionId = factory.nextTransactionId();                                              // build id
        from.adjustBalance(-amount);                                                                       // debit sender
        to.adjustBalance(amount);                                                                            // credit receiver
        writeEntry(fromWalletId, transactionId, EntryType::DEBIT, amount, factory);                            // ledger debit line
        writeEntry(toWalletId, transactionId, EntryType::CREDIT, amount, factory);                               // ledger credit line
        Transaction transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType::TRANSFER, TransactionStatus::SUCCESS);
        idempotencyStore[idempotencyKey] = transaction;                                                          // remember this key's result
        for (auto& obs : observers) obs->onTransactionProcessed(transaction);                                       // notify
        return transaction; // hand back the completed transaction
    }

    Transaction withdraw(string walletId, double amount, string idempotencyKey, TransactionIdFactory& factory) {
        if (idempotencyStore.find(idempotencyKey) != idempotencyStore.end()) {  // already processed this exact request
            for (auto& obs : observers) obs->onDuplicateDetected(idempotencyKey); // notify
            return idempotencyStore.at(idempotencyKey);                             // return the original result untouched
        }
        if (amount <= 0) throw InvalidTransactionException("Amount must be positive"); // reject non-positive amount
        if (wallets.find(walletId) == wallets.end()) throw WalletNotFoundException("Unknown wallet"); // reject unknown wallet
        Wallet& wallet = wallets.at(walletId);                                           // withdrawing wallet
        PercentageFeeStrategy feeStrategy(0.02);                                            // withdrawals charge 2 percent
        double fee = feeStrategy.calculateFee(amount);                                        // compute fee
        if (wallet.balance < amount + fee) {                                                    // not enough funds
            for (auto& obs : observers) obs->onTransactionRejected(walletId, "Insufficient balance"); // notify
            throw InsufficientBalanceException("Not enough balance in " + walletId);
        }
        string transactionId = factory.nextTransactionId();                                     // build id
        wallet.adjustBalance(-(amount + fee));                                                     // debit the full amount plus fee
        wallets.at(EXTERNAL_BANK).adjustBalance(amount);                                              // funds leave to the external bank
        wallets.at(FEE_COLLECTION).adjustBalance(fee);                                                   // fee collected internally
        writeEntry(walletId, transactionId, EntryType::DEBIT, amount + fee, factory);                      // ledger debit line
        writeEntry(EXTERNAL_BANK, transactionId, EntryType::CREDIT, amount, factory);                        // ledger credit to external bank
        writeEntry(FEE_COLLECTION, transactionId, EntryType::CREDIT, fee, factory);                             // ledger credit to fee collection
        Transaction transaction(transactionId, idempotencyKey, walletId, EXTERNAL_BANK, amount, fee, TransactionType::WITHDRAWAL, TransactionStatus::SUCCESS);
        idempotencyStore[idempotencyKey] = transaction;                                                    // remember this key's result
        for (auto& obs : observers) obs->onTransactionProcessed(transaction);                                 // notify
        return transaction; // hand back the completed transaction
    }

    bool verifyLedgerIntegrity() {
        double totalDebits = 0.0;                                    // running debit total
        double totalCredits = 0.0;                                     // running credit total
        for (auto& entry : ledger) {                                     // scan every ledger line ever written
            if (entry.entryType == EntryType::DEBIT) totalDebits += entry.amount;    // accumulate debits
            else totalCredits += entry.amount;                                          // accumulate credits
        }
        return abs(totalDebits-totalCredits) < 0.0001; // true only if the books balance
    }

    Wallet getWallet(string walletId) { return wallets.at(walletId); } // wallet lookup, used by the demo to print balances
};

int main() {
    WalletService service;
    service.addObserver(make_shared<ConsoleWalletObserver>());
    TransactionIdFactory factory;
    service.addWallet(Wallet("Alice", "Alice", 500.0));
    service.addWallet(Wallet("Bob", "Bob", 100.0));
    service.transfer("Alice", "Bob", 200.0, "IK1", factory);
    service.withdraw("Bob", 100.0, "IK2", factory);
    cout << "Alice=" << formatAmount(service.getWallet("Alice").balance) << " Bob=" << formatAmount(service.getWallet("Bob").balance) << endl;
    cout << "External bank=" << formatAmount(service.getWallet("EXTERNAL_BANK").balance) << " Fees=" << formatAmount(service.getWallet("FEE_COLLECTION").balance) << endl;
    cout << "Ledger balanced: " << (service.verifyLedgerIntegrity() ? "true" : "false") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        WalletService service = new WalletService();
        service.AddObserver(new ConsoleWalletObserver());
        TransactionIdFactory factory = new TransactionIdFactory();
        service.AddWallet(new Wallet("Alice", "Alice", 500.0));
        service.AddWallet(new Wallet("Bob", "Bob", 100.0));
        service.Transfer("Alice", "Bob", 200.0, "IK1", factory);
        service.Withdraw("Bob", 100.0, "IK2", factory);
        Console.WriteLine("Alice=" + Fmt.Num(service.GetWallet("Alice").Balance) + " Bob=" + Fmt.Num(service.GetWallet("Bob").Balance));
        Console.WriteLine("External bank=" + Fmt.Num(service.GetWallet("EXTERNAL_BANK").Balance) + " Fees=" + Fmt.Num(service.GetWallet("FEE_COLLECTION").Balance));
        Console.WriteLine("Ledger balanced: " + (service.VerifyLedgerIntegrity() ? "true" : "false"));
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        if (v == Math.Floor(v) && Math.Abs(v) < 1e7)
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString("R", CultureInfo.InvariantCulture);
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }
enum EntryType { DEBIT, CREDIT }

class Wallet
{
    private readonly string walletId;
    private readonly string ownerName;
    private double balance;

    public Wallet(string walletId, string ownerName, double balance)
    {
        this.walletId = walletId;
        this.ownerName = ownerName;
        this.balance = balance;
    }

    public string WalletId { get { return walletId; } }
    public string OwnerName { get { return ownerName; } }
    public double Balance { get { return balance; } }
    public void AdjustBalance(double amount) { balance += amount; }
}

class LedgerEntry
{
    private readonly string entryId;
    private readonly string walletId;
    private readonly string transactionId;
    private readonly EntryType entryType;
    private readonly double amount;

    public LedgerEntry(string entryId, string walletId, string transactionId, EntryType entryType, double amount)
    {
        this.entryId = entryId;
        this.walletId = walletId;
        this.transactionId = transactionId;
        this.entryType = entryType;
        this.amount = amount;
    }

    public EntryType EntryType { get { return entryType; } }
    public double Amount { get { return amount; } }
}

class Transaction
{
    private readonly string transactionId;
    private readonly string idempotencyKey;
    private readonly string fromWalletId;
    private readonly string toWalletId;
    private readonly double amount;
    private readonly double fee;
    private readonly TransactionType type;
    private TransactionStatus status;

    public Transaction(string transactionId, string idempotencyKey, string fromWalletId, string toWalletId, double amount, double fee, TransactionType type, TransactionStatus status)
    {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public string TransactionId { get { return transactionId; } }
    public string IdempotencyKey { get { return idempotencyKey; } }
    public double Amount { get { return amount; } }
    public double Fee { get { return fee; } }
    public TransactionStatus Status { get { return status; } }
}

class TransactionIdFactory
{
    private int transactionCounter = 0;
    private int entryCounter = 0;

    public string NextTransactionId()
    {
        transactionCounter++;
        return "TXN" + transactionCounter;
    }

    public string NextLedgerEntryId()
    {
        entryCounter++;
        return "LE" + entryCounter;
    }
}

interface FeeStrategy
{
    double CalculateFee(double amount);
}

class NoFeeStrategy : FeeStrategy
{
    public double CalculateFee(double amount) { return 0.0; }
}

class PercentageFeeStrategy : FeeStrategy
{
    private readonly double percentage;

    public PercentageFeeStrategy(double percentage)
    {
        this.percentage = percentage;
    }

    public double CalculateFee(double amount) { return amount * percentage; }
}

interface WalletObserver
{
    void OnTransactionProcessed(Transaction transaction);
    void OnTransactionRejected(string walletId, string reason);
    void OnDuplicateDetected(string idempotencyKey);
}

class ConsoleWalletObserver : WalletObserver
{
    public void OnTransactionProcessed(Transaction transaction)
    {
        Console.WriteLine("Transaction " + transaction.TransactionId + " processed: amount " + Fmt.Num(transaction.Amount) + " fee " + Fmt.Num(transaction.Fee));
    }

    public void OnTransactionRejected(string walletId, string reason)
    {
        Console.WriteLine("Transaction rejected for " + walletId + ": " + reason);
    }

    public void OnDuplicateDetected(string idempotencyKey)
    {
        Console.WriteLine("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(string msg) : base(msg) { }
}

class WalletNotFoundException : Exception
{
    public WalletNotFoundException(string msg) : base(msg) { }
}

class InvalidTransactionException : Exception
{
    public InvalidTransactionException(string msg) : base(msg) { }
}

class WalletService
{
    private readonly Dictionary<string, Wallet> wallets = new Dictionary<string, Wallet>();
    private readonly Dictionary<string, Transaction> idempotencyStore = new Dictionary<string, Transaction>();
    private readonly List<LedgerEntry> ledger = new List<LedgerEntry>();
    private readonly List<WalletObserver> observers = new List<WalletObserver>();
    private readonly object sync = new object();
    private const string ExternalBank = "EXTERNAL_BANK";
    private const string FeeCollection = "FEE_COLLECTION";

    public WalletService()
    {
        wallets[ExternalBank] = new Wallet(ExternalBank, "External Bank", 0.0);
        wallets[FeeCollection] = new Wallet(FeeCollection, "Fee Collection", 0.0);
    }

    public void AddWallet(Wallet wallet) { wallets[wallet.WalletId] = wallet; }
    public void AddObserver(WalletObserver observer) { observers.Add(observer); }

    private void WriteEntry(string walletId, string transactionId, EntryType type, double amount, TransactionIdFactory factory)
    {
        ledger.Add(new LedgerEntry(factory.NextLedgerEntryId(), walletId, transactionId, type, amount));
    }

    public Transaction Transfer(string fromWalletId, string toWalletId, double amount, string idempotencyKey, TransactionIdFactory factory)
    {
        lock (sync)
        {
            if (idempotencyStore.ContainsKey(idempotencyKey))
            {
                foreach (WalletObserver obs in observers) obs.OnDuplicateDetected(idempotencyKey);
                return idempotencyStore[idempotencyKey];
            }
            if (fromWalletId == toWalletId) throw new InvalidTransactionException("Cannot transfer to the same wallet");
            if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
            if (!wallets.ContainsKey(fromWalletId) || !wallets.ContainsKey(toWalletId)) throw new WalletNotFoundException("Unknown wallet");
            Wallet from = wallets[fromWalletId];
            Wallet to = wallets[toWalletId];
            FeeStrategy feeStrategy = new NoFeeStrategy();
            double fee = feeStrategy.CalculateFee(amount);
            if (from.Balance < amount + fee)
            {
                foreach (WalletObserver obs in observers) obs.OnTransactionRejected(fromWalletId, "Insufficient balance");
                throw new InsufficientBalanceException("Not enough balance in " + fromWalletId);
            }
            string transactionId = factory.NextTransactionId();
            from.AdjustBalance(-amount);
            to.AdjustBalance(amount);
            WriteEntry(fromWalletId, transactionId, EntryType.DEBIT, amount, factory);
            WriteEntry(toWalletId, transactionId, EntryType.CREDIT, amount, factory);
            Transaction transaction = new Transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
            idempotencyStore[idempotencyKey] = transaction;
            foreach (WalletObserver obs in observers) obs.OnTransactionProcessed(transaction);
            return transaction;
        }
    }

    public Transaction Withdraw(string walletId, double amount, string idempotencyKey, TransactionIdFactory factory)
    {
        lock (sync)
        {
            if (idempotencyStore.ContainsKey(idempotencyKey))
            {
                foreach (WalletObserver obs in observers) obs.OnDuplicateDetected(idempotencyKey);
                return idempotencyStore[idempotencyKey];
            }
            if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
            if (!wallets.ContainsKey(walletId)) throw new WalletNotFoundException("Unknown wallet");
            Wallet wallet = wallets[walletId];
            FeeStrategy feeStrategy = new PercentageFeeStrategy(0.02);
            double fee = feeStrategy.CalculateFee(amount);
            if (wallet.Balance < amount + fee)
            {
                foreach (WalletObserver obs in observers) obs.OnTransactionRejected(walletId, "Insufficient balance");
                throw new InsufficientBalanceException("Not enough balance in " + walletId);
            }
            string transactionId = factory.NextTransactionId();
            wallet.AdjustBalance(-(amount + fee));
            wallets[ExternalBank].AdjustBalance(amount);
            wallets[FeeCollection].AdjustBalance(fee);
            WriteEntry(walletId, transactionId, EntryType.DEBIT, amount + fee, factory);
            WriteEntry(ExternalBank, transactionId, EntryType.CREDIT, amount, factory);
            WriteEntry(FeeCollection, transactionId, EntryType.CREDIT, fee, factory);
            Transaction transaction = new Transaction(transactionId, idempotencyKey, walletId, ExternalBank, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
            idempotencyStore[idempotencyKey] = transaction;
            foreach (WalletObserver obs in observers) obs.OnTransactionProcessed(transaction);
            return transaction;
        }
    }

    public bool VerifyLedgerIntegrity()
    {
        double totalDebits = 0.0;
        double totalCredits = 0.0;
        foreach (LedgerEntry entry in ledger)
        {
            if (entry.EntryType == EntryType.DEBIT) totalDebits += entry.Amount;
            else totalCredits += entry.Amount;
        }
        return Math.Abs(totalDebits - totalCredits) < 0.0001;
    }

    public Wallet GetWallet(string walletId) { return wallets[walletId]; }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"sync"
)

func formatAmount(v float64) string {
	if v == math.Floor(v) && math.Abs(v) < 1e7 {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type TransactionType int

const (
	TransferType TransactionType = iota
	TopUpType
	WithdrawalType
)

type TransactionStatus int

const (
	StatusSuccess TransactionStatus = iota
	StatusRejected
)

type EntryType int

const (
	Debit EntryType = iota
	Credit
)

type Wallet struct {
	walletID  string
	ownerName string
	balance   float64
}

func NewWallet(walletID, ownerName string, balance float64) *Wallet {
	return &Wallet{walletID: walletID, ownerName: ownerName, balance: balance}
}

func (w *Wallet) WalletID() string             { return w.walletID }
func (w *Wallet) OwnerName() string            { return w.ownerName }
func (w *Wallet) Balance() float64             { return w.balance }
func (w *Wallet) AdjustBalance(amount float64) { w.balance += amount }

type LedgerEntry struct {
	entryID       string
	walletID      string
	transactionID string
	entryType     EntryType
	amount        float64
}

func NewLedgerEntry(entryID, walletID, transactionID string, entryType EntryType, amount float64) *LedgerEntry {
	return &LedgerEntry{entryID: entryID, walletID: walletID, transactionID: transactionID, entryType: entryType, amount: amount}
}

func (e *LedgerEntry) EntryType() EntryType { return e.entryType }
func (e *LedgerEntry) Amount() float64      { return e.amount }

type Transaction struct {
	transactionID  string
	idempotencyKey string
	fromWalletID   string
	toWalletID     string
	amount         float64
	fee            float64
	txType         TransactionType
	status         TransactionStatus
}

func NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID string, amount, fee float64, txType TransactionType, status TransactionStatus) *Transaction {
	return &Transaction{transactionID: transactionID, idempotencyKey: idempotencyKey, fromWalletID: fromWalletID, toWalletID: toWalletID, amount: amount, fee: fee, txType: txType, status: status}
}

func (t *Transaction) TransactionID() string     { return t.transactionID }
func (t *Transaction) IdempotencyKey() string    { return t.idempotencyKey }
func (t *Transaction) Amount() float64           { return t.amount }
func (t *Transaction) Fee() float64              { return t.fee }
func (t *Transaction) Status() TransactionStatus { return t.status }

type TransactionIdFactory struct {
	transactionCounter int
	entryCounter       int
}

func (f *TransactionIdFactory) NextTransactionID() string {
	f.transactionCounter++
	return "TXN" + strconv.Itoa(f.transactionCounter)
}

func (f *TransactionIdFactory) NextLedgerEntryID() string {
	f.entryCounter++
	return "LE" + strconv.Itoa(f.entryCounter)
}

type FeeStrategy interface {
	CalculateFee(amount float64) float64
}

type NoFeeStrategy struct{}

func (s NoFeeStrategy) CalculateFee(amount float64) float64 { return 0.0 }

type PercentageFeeStrategy struct {
	percentage float64
}

func NewPercentageFeeStrategy(percentage float64) *PercentageFeeStrategy {
	return &PercentageFeeStrategy{percentage: percentage}
}

func (s *PercentageFeeStrategy) CalculateFee(amount float64) float64 { return amount * s.percentage }

type WalletObserver interface {
	OnTransactionProcessed(transaction *Transaction)
	OnTransactionRejected(walletID, reason string)
	OnDuplicateDetected(idempotencyKey string)
}

type ConsoleWalletObserver struct{}

func (o ConsoleWalletObserver) OnTransactionProcessed(transaction *Transaction) {
	fmt.Println("Transaction " + transaction.TransactionID() + " processed: amount " + formatAmount(transaction.Amount()) + " fee " + formatAmount(transaction.Fee()))
}

func (o ConsoleWalletObserver) OnTransactionRejected(walletID, reason string) {
	fmt.Println("Transaction rejected for " + walletID + ": " + reason)
}

func (o ConsoleWalletObserver) OnDuplicateDetected(idempotencyKey string) {
	fmt.Println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result")
}

type InsufficientBalanceException struct{ msg string }

func (e *InsufficientBalanceException) Error() string { return e.msg }

type WalletNotFoundException struct{ msg string }

func (e *WalletNotFoundException) Error() string { return e.msg }

type InvalidTransactionException struct{ msg string }

func (e *InvalidTransactionException) Error() string { return e.msg }

const (
	externalBank  = "EXTERNAL_BANK"
	feeCollection = "FEE_COLLECTION"
)

type WalletService struct {
	mu               sync.Mutex
	wallets          map[string]*Wallet
	idempotencyStore map[string]*Transaction
	ledger           []*LedgerEntry
	observers        []WalletObserver
}

func NewWalletService() *WalletService {
	s := &WalletService{wallets: map[string]*Wallet{}, idempotencyStore: map[string]*Transaction{}}
	s.wallets[externalBank] = NewWallet(externalBank, "External Bank", 0.0)
	s.wallets[feeCollection] = NewWallet(feeCollection, "Fee Collection", 0.0)
	return s
}

func (s *WalletService) AddWallet(wallet *Wallet) { s.wallets[wallet.WalletID()] = wallet }
func (s *WalletService) AddObserver(observer WalletObserver) {
	s.observers = append(s.observers, observer)
}

func (s *WalletService) writeEntry(walletID, transactionID string, entryType EntryType, amount float64, factory *TransactionIdFactory) {
	s.ledger = append(s.ledger, NewLedgerEntry(factory.NextLedgerEntryID(), walletID, transactionID, entryType, amount))
}

func (s *WalletService) Transfer(fromWalletID, toWalletID string, amount float64, idempotencyKey string, factory *TransactionIdFactory) (*Transaction, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if existing, ok := s.idempotencyStore[idempotencyKey]; ok {
		for _, obs := range s.observers {
			obs.OnDuplicateDetected(idempotencyKey)
		}
		return existing, nil
	}
	if fromWalletID == toWalletID {
		return nil, &InvalidTransactionException{"Cannot transfer to the same wallet"}
	}
	if amount <= 0 {
		return nil, &InvalidTransactionException{"Amount must be positive"}
	}
	from, okFrom := s.wallets[fromWalletID]
	to, okTo := s.wallets[toWalletID]
	if !okFrom || !okTo {
		return nil, &WalletNotFoundException{"Unknown wallet"}
	}
	var feeStrategy FeeStrategy = NoFeeStrategy{}
	fee := feeStrategy.CalculateFee(amount)
	if from.Balance() < amount+fee {
		for _, obs := range s.observers {
			obs.OnTransactionRejected(fromWalletID, "Insufficient balance")
		}
		return nil, &InsufficientBalanceException{"Not enough balance in " + fromWalletID}
	}
	transactionID := factory.NextTransactionID()
	from.AdjustBalance(-amount)
	to.AdjustBalance(amount)
	s.writeEntry(fromWalletID, transactionID, Debit, amount, factory)
	s.writeEntry(toWalletID, transactionID, Credit, amount, factory)
	transaction := NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID, amount, fee, TransferType, StatusSuccess)
	s.idempotencyStore[idempotencyKey] = transaction
	for _, obs := range s.observers {
		obs.OnTransactionProcessed(transaction)
	}
	return transaction, nil
}

func (s *WalletService) Withdraw(walletID string, amount float64, idempotencyKey string, factory *TransactionIdFactory) (*Transaction, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if existing, ok := s.idempotencyStore[idempotencyKey]; ok {
		for _, obs := range s.observers {
			obs.OnDuplicateDetected(idempotencyKey)
		}
		return existing, nil
	}
	if amount <= 0 {
		return nil, &InvalidTransactionException{"Amount must be positive"}
	}
	wallet, ok := s.wallets[walletID]
	if !ok {
		return nil, &WalletNotFoundException{"Unknown wallet"}
	}
	var feeStrategy FeeStrategy = NewPercentageFeeStrategy(0.02)
	fee := feeStrategy.CalculateFee(amount)
	if wallet.Balance() < amount+fee {
		for _, obs := range s.observers {
			obs.OnTransactionRejected(walletID, "Insufficient balance")
		}
		return nil, &InsufficientBalanceException{"Not enough balance in " + walletID}
	}
	transactionID := factory.NextTransactionID()
	wallet.AdjustBalance(-(amount + fee))
	s.wallets[externalBank].AdjustBalance(amount)
	s.wallets[feeCollection].AdjustBalance(fee)
	s.writeEntry(walletID, transactionID, Debit, amount+fee, factory)
	s.writeEntry(externalBank, transactionID, Credit, amount, factory)
	s.writeEntry(feeCollection, transactionID, Credit, fee, factory)
	transaction := NewTransaction(transactionID, idempotencyKey, walletID, externalBank, amount, fee, WithdrawalType, StatusSuccess)
	s.idempotencyStore[idempotencyKey] = transaction
	for _, obs := range s.observers {
		obs.OnTransactionProcessed(transaction)
	}
	return transaction, nil
}

func (s *WalletService) VerifyLedgerIntegrity() bool {
	totalDebits := 0.0
	totalCredits := 0.0
	for _, entry := range s.ledger {
		if entry.EntryType() == Debit {
			totalDebits += entry.Amount()
		} else {
			totalCredits += entry.Amount()
		}
	}
	return math.Abs(totalDebits-totalCredits) < 0.0001
}

func (s *WalletService) GetWallet(walletID string) *Wallet { return s.wallets[walletID] }

func main() {
	service := NewWalletService()
	service.AddObserver(ConsoleWalletObserver{})
	factory := &TransactionIdFactory{}
	service.AddWallet(NewWallet("Alice", "Alice", 500.0))
	service.AddWallet(NewWallet("Bob", "Bob", 100.0))
	service.Transfer("Alice", "Bob", 200.0, "IK1", factory)
	service.Withdraw("Bob", 100.0, "IK2", factory)
	fmt.Println("Alice=" + formatAmount(service.GetWallet("Alice").Balance()) + " Bob=" + formatAmount(service.GetWallet("Bob").Balance()))
	fmt.Println("External bank=" + formatAmount(service.GetWallet("EXTERNAL_BANK").Balance()) + " Fees=" + formatAmount(service.GetWallet("FEE_COLLECTION").Balance()))
	fmt.Println("Ledger balanced: " + strconv.FormatBool(service.VerifyLedgerIntegrity()))
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful transfer, a deduplicated retry, an insufficient-balance rejection, a withdrawal with a fee, a self-transfer rejection, and a final ledger integrity check:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        WalletService service = new WalletService();
        service.addObserver(new ConsoleWalletObserver());
        TransactionIdFactory factory = new TransactionIdFactory();

        Wallet alice = new Wallet("Alice", "Alice", 500.0);
        Wallet bob = new Wallet("Bob", "Bob", 100.0);
        service.addWallet(alice);
        service.addWallet(bob);

        service.transfer("Alice", "Bob", 200.0, "IK1", factory);
        System.out.println("After transfer: Alice=" + service.getWallet("Alice").getBalance() + " Bob=" + service.getWallet("Bob").getBalance());

        service.transfer("Alice", "Bob", 200.0, "IK1", factory);
        System.out.println("After retry: Alice=" + service.getWallet("Alice").getBalance() + " Bob=" + service.getWallet("Bob").getBalance());

        try {
            service.transfer("Alice", "Bob", 1000.0, "IK2", factory);
        } catch (InsufficientBalanceException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.withdraw("Bob", 100.0, "IK3", factory);
        System.out.println("After withdrawal: Bob=" + service.getWallet("Bob").getBalance());

        try {
            service.transfer("Alice", "Alice", 50.0, "IK4", factory);
        } catch (InvalidTransactionException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Ledger balanced: " + service.verifyLedgerIntegrity());
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }
enum EntryType { DEBIT, CREDIT }

class Wallet {
    private final String walletId;
    private final String ownerName;
    private double balance;

    public Wallet(String walletId, String ownerName, double balance) {
        this.walletId = walletId;
        this.ownerName = ownerName;
        this.balance = balance;
    }

    public String getWalletId() { return walletId; }
    public String getOwnerName() { return ownerName; }
    public double getBalance() { return balance; }
    public void adjustBalance(double amount) { balance += amount; }
}

class LedgerEntry {
    private final String entryId;
    private final String walletId;
    private final String transactionId;
    private final EntryType entryType;
    private final double amount;

    public LedgerEntry(String entryId, String walletId, String transactionId, EntryType entryType, double amount) {
        this.entryId = entryId;
        this.walletId = walletId;
        this.transactionId = transactionId;
        this.entryType = entryType;
        this.amount = amount;
    }

    public EntryType getEntryType() { return entryType; }
    public double getAmount() { return amount; }
}

class Transaction {
    private final String transactionId;
    private final String idempotencyKey;
    private final String fromWalletId;
    private final String toWalletId;
    private final double amount;
    private final double fee;
    private final TransactionType type;
    private TransactionStatus status;

    public Transaction(String transactionId, String idempotencyKey, String fromWalletId, String toWalletId, double amount, double fee, TransactionType type, TransactionStatus status) {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public String getTransactionId() { return transactionId; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public double getAmount() { return amount; }
    public double getFee() { return fee; }
    public TransactionStatus getStatus() { return status; }
}

class TransactionIdFactory {
    private int transactionCounter = 0;
    private int entryCounter = 0;

    public String nextTransactionId() {
        transactionCounter++;
        return "TXN" + transactionCounter;
    }

    public String nextLedgerEntryId() {
        entryCounter++;
        return "LE" + entryCounter;
    }
}

interface FeeStrategy {
    double calculateFee(double amount);
}

class NoFeeStrategy implements FeeStrategy {
    @Override
    public double calculateFee(double amount) { return 0.0; }
}

class PercentageFeeStrategy implements FeeStrategy {
    private final double percentage;

    public PercentageFeeStrategy(double percentage) {
        this.percentage = percentage;
    }

    @Override
    public double calculateFee(double amount) { return amount * percentage; }
}

interface WalletObserver {
    void onTransactionProcessed(Transaction transaction);
    void onTransactionRejected(String walletId, String reason);
    void onDuplicateDetected(String idempotencyKey);
}

class ConsoleWalletObserver implements WalletObserver {
    @Override
    public void onTransactionProcessed(Transaction transaction) {
        System.out.println("Transaction " + transaction.getTransactionId() + " processed: amount " + transaction.getAmount() + " fee " + transaction.getFee());
    }

    @Override
    public void onTransactionRejected(String walletId, String reason) {
        System.out.println("Transaction rejected for " + walletId + ": " + reason);
    }

    @Override
    public void onDuplicateDetected(String idempotencyKey) {
        System.out.println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

class InsufficientBalanceException extends RuntimeException {
    public InsufficientBalanceException(String msg) { super(msg); }
}
class WalletNotFoundException extends RuntimeException {
    public WalletNotFoundException(String msg) { super(msg); }
}
class InvalidTransactionException extends RuntimeException {
    public InvalidTransactionException(String msg) { super(msg); }
}

class WalletService {
    private final Map<String, Wallet> wallets = new HashMap<>();
    private final Map<String, Transaction> idempotencyStore = new HashMap<>();
    private final List<LedgerEntry> ledger = new ArrayList<>();
    private final List<WalletObserver> observers = new ArrayList<>();
    private static final String EXTERNAL_BANK = "EXTERNAL_BANK";
    private static final String FEE_COLLECTION = "FEE_COLLECTION";

    public WalletService() {
        wallets.put(EXTERNAL_BANK, new Wallet(EXTERNAL_BANK, "External Bank", 0.0));
        wallets.put(FEE_COLLECTION, new Wallet(FEE_COLLECTION, "Fee Collection", 0.0));
    }

    public void addWallet(Wallet wallet) { wallets.put(wallet.getWalletId(), wallet); }
    public void addObserver(WalletObserver observer) { observers.add(observer); }

    private void writeEntry(String walletId, String transactionId, EntryType type, double amount, TransactionIdFactory factory) {
        ledger.add(new LedgerEntry(factory.nextLedgerEntryId(), walletId, transactionId, type, amount));
    }

    public synchronized Transaction transfer(String fromWalletId, String toWalletId, double amount, String idempotencyKey, TransactionIdFactory factory) {
        if (idempotencyStore.containsKey(idempotencyKey)) {
            for (WalletObserver obs : observers) obs.onDuplicateDetected(idempotencyKey);
            return idempotencyStore.get(idempotencyKey);
        }
        if (fromWalletId.equals(toWalletId)) throw new InvalidTransactionException("Cannot transfer to the same wallet");
        if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
        Wallet from = wallets.get(fromWalletId);
        Wallet to = wallets.get(toWalletId);
        if (from == null || to == null) throw new WalletNotFoundException("Unknown wallet");
        FeeStrategy feeStrategy = new NoFeeStrategy();
        double fee = feeStrategy.calculateFee(amount);
        if (from.getBalance() < amount + fee) {
            for (WalletObserver obs : observers) obs.onTransactionRejected(fromWalletId, "Insufficient balance");
            throw new InsufficientBalanceException("Not enough balance in " + fromWalletId);
        }
        String transactionId = factory.nextTransactionId();
        from.adjustBalance(-amount);
        to.adjustBalance(amount);
        writeEntry(fromWalletId, transactionId, EntryType.DEBIT, amount, factory);
        writeEntry(toWalletId, transactionId, EntryType.CREDIT, amount, factory);
        Transaction transaction = new Transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
        idempotencyStore.put(idempotencyKey, transaction);
        for (WalletObserver obs : observers) obs.onTransactionProcessed(transaction);
        return transaction;
    }

    public synchronized Transaction withdraw(String walletId, double amount, String idempotencyKey, TransactionIdFactory factory) {
        if (idempotencyStore.containsKey(idempotencyKey)) {
            for (WalletObserver obs : observers) obs.onDuplicateDetected(idempotencyKey);
            return idempotencyStore.get(idempotencyKey);
        }
        if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
        Wallet wallet = wallets.get(walletId);
        if (wallet == null) throw new WalletNotFoundException("Unknown wallet");
        FeeStrategy feeStrategy = new PercentageFeeStrategy(0.02);
        double fee = feeStrategy.calculateFee(amount);
        if (wallet.getBalance() < amount + fee) {
            for (WalletObserver obs : observers) obs.onTransactionRejected(walletId, "Insufficient balance");
            throw new InsufficientBalanceException("Not enough balance in " + walletId);
        }
        String transactionId = factory.nextTransactionId();
        wallet.adjustBalance(-(amount + fee));
        wallets.get(EXTERNAL_BANK).adjustBalance(amount);
        wallets.get(FEE_COLLECTION).adjustBalance(fee);
        writeEntry(walletId, transactionId, EntryType.DEBIT, amount + fee, factory);
        writeEntry(EXTERNAL_BANK, transactionId, EntryType.CREDIT, amount, factory);
        writeEntry(FEE_COLLECTION, transactionId, EntryType.CREDIT, fee, factory);
        Transaction transaction = new Transaction(transactionId, idempotencyKey, walletId, EXTERNAL_BANK, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
        idempotencyStore.put(idempotencyKey, transaction);
        for (WalletObserver obs : observers) obs.onTransactionProcessed(transaction);
        return transaction;
    }

    public boolean verifyLedgerIntegrity() {
        double totalDebits = 0.0;
        double totalCredits = 0.0;
        for (LedgerEntry entry : ledger) {
            if (entry.getEntryType() == EntryType.DEBIT) totalDebits += entry.getAmount();
            else totalCredits += entry.getAmount();
        }
        return Math.abs(totalDebits-totalCredits) < 0.0001;
    }

    public Wallet getWallet(String walletId) { return wallets.get(walletId); }
}
```

**python**

```python
class TransactionType:
    TRANSFER = "TRANSFER"
    TOPUP = "TOPUP"
    WITHDRAWAL = "WITHDRAWAL"

class TransactionStatus:
    SUCCESS = "SUCCESS"
    REJECTED = "REJECTED"

class EntryType:
    DEBIT = "DEBIT"
    CREDIT = "CREDIT"

class Wallet:
    def __init__(self, wallet_id, owner_name, balance):
        self.wallet_id = wallet_id
        self.owner_name = owner_name
        self.balance = balance

    def adjust_balance(self, amount):
        self.balance += amount

class LedgerEntry:
    def __init__(self, entry_id, wallet_id, transaction_id, entry_type, amount):
        self.entry_id = entry_id
        self.wallet_id = wallet_id
        self.transaction_id = transaction_id
        self.entry_type = entry_type
        self.amount = amount

class Transaction:
    def __init__(self, transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, tx_type, status):
        self.transaction_id = transaction_id
        self.idempotency_key = idempotency_key
        self.from_wallet_id = from_wallet_id
        self.to_wallet_id = to_wallet_id
        self.amount = amount
        self.fee = fee
        self.type = tx_type
        self.status = status

class TransactionIdFactory:
    def __init__(self):
        self.transaction_counter = 0
        self.entry_counter = 0

    def next_transaction_id(self):
        self.transaction_counter += 1
        return f"TXN{self.transaction_counter}"

    def next_ledger_entry_id(self):
        self.entry_counter += 1
        return f"LE{self.entry_counter}"

class FeeStrategy:
    def calculate_fee(self, amount): raise NotImplementedError

class NoFeeStrategy(FeeStrategy):
    def calculate_fee(self, amount):
        return 0.0

class PercentageFeeStrategy(FeeStrategy):
    def __init__(self, percentage):
        self.percentage = percentage

    def calculate_fee(self, amount):
        return amount * self.percentage

class WalletObserver:
    def on_transaction_processed(self, transaction): raise NotImplementedError
    def on_transaction_rejected(self, wallet_id, reason): raise NotImplementedError
    def on_duplicate_detected(self, idempotency_key): raise NotImplementedError

class ConsoleWalletObserver(WalletObserver):
    def on_transaction_processed(self, transaction):
        print(f"Transaction {transaction.transaction_id} processed: amount {transaction.amount} fee {transaction.fee}")

    def on_transaction_rejected(self, wallet_id, reason):
        print(f"Transaction rejected for {wallet_id}: {reason}")

    def on_duplicate_detected(self, idempotency_key):
        print(f"Duplicate detected for idempotency key {idempotency_key}, returning original result")

class InsufficientBalanceException(Exception): pass
class WalletNotFoundException(Exception): pass
class InvalidTransactionException(Exception): pass

class WalletService:
    EXTERNAL_BANK = "EXTERNAL_BANK"
    FEE_COLLECTION = "FEE_COLLECTION"

    def __init__(self):
        self.wallets = {}
        self.idempotency_store = {}
        self.ledger = []
        self.observers = []
        self.wallets[self.EXTERNAL_BANK] = Wallet(self.EXTERNAL_BANK, "External Bank", 0.0)
        self.wallets[self.FEE_COLLECTION] = Wallet(self.FEE_COLLECTION, "Fee Collection", 0.0)

    def add_wallet(self, wallet):
        self.wallets[wallet.wallet_id] = wallet

    def add_observer(self, observer):
        self.observers.append(observer)

    def _write_entry(self, wallet_id, transaction_id, entry_type, amount, factory):
        self.ledger.append(LedgerEntry(factory.next_ledger_entry_id(), wallet_id, transaction_id, entry_type, amount))

    def transfer(self, from_wallet_id, to_wallet_id, amount, idempotency_key, factory):
        if idempotency_key in self.idempotency_store:
            for obs in self.observers:
                obs.on_duplicate_detected(idempotency_key)
            return self.idempotency_store[idempotency_key]
        if from_wallet_id == to_wallet_id:
            raise InvalidTransactionException("Cannot transfer to the same wallet")
        if amount <= 0:
            raise InvalidTransactionException("Amount must be positive")
        from_wallet = self.wallets.get(from_wallet_id)
        to_wallet = self.wallets.get(to_wallet_id)
        if from_wallet is None or to_wallet is None:
            raise WalletNotFoundException("Unknown wallet")
        fee_strategy = NoFeeStrategy()
        fee = fee_strategy.calculate_fee(amount)
        if from_wallet.balance < amount + fee:
            for obs in self.observers:
                obs.on_transaction_rejected(from_wallet_id, "Insufficient balance")
            raise InsufficientBalanceException(f"Not enough balance in {from_wallet_id}")
        transaction_id = factory.next_transaction_id()
        from_wallet.adjust_balance(-amount)
        to_wallet.adjust_balance(amount)
        self._write_entry(from_wallet_id, transaction_id, EntryType.DEBIT, amount, factory)
        self._write_entry(to_wallet_id, transaction_id, EntryType.CREDIT, amount, factory)
        transaction = Transaction(transaction_id, idempotency_key, from_wallet_id, to_wallet_id, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS)
        self.idempotency_store[idempotency_key] = transaction
        for obs in self.observers:
            obs.on_transaction_processed(transaction)
        return transaction

    def withdraw(self, wallet_id, amount, idempotency_key, factory):
        if idempotency_key in self.idempotency_store:
            for obs in self.observers:
                obs.on_duplicate_detected(idempotency_key)
            return self.idempotency_store[idempotency_key]
        if amount <= 0:
            raise InvalidTransactionException("Amount must be positive")
        wallet = self.wallets.get(wallet_id)
        if wallet is None:
            raise WalletNotFoundException("Unknown wallet")
        fee_strategy = PercentageFeeStrategy(0.02)
        fee = fee_strategy.calculate_fee(amount)
        if wallet.balance < amount + fee:
            for obs in self.observers:
                obs.on_transaction_rejected(wallet_id, "Insufficient balance")
            raise InsufficientBalanceException(f"Not enough balance in {wallet_id}")
        transaction_id = factory.next_transaction_id()
        wallet.adjust_balance(-(amount + fee))
        self.wallets[self.EXTERNAL_BANK].adjust_balance(amount)
        self.wallets[self.FEE_COLLECTION].adjust_balance(fee)
        self._write_entry(wallet_id, transaction_id, EntryType.DEBIT, amount + fee, factory)
        self._write_entry(self.EXTERNAL_BANK, transaction_id, EntryType.CREDIT, amount, factory)
        self._write_entry(self.FEE_COLLECTION, transaction_id, EntryType.CREDIT, fee, factory)
        transaction = Transaction(transaction_id, idempotency_key, wallet_id, self.EXTERNAL_BANK, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS)
        self.idempotency_store[idempotency_key] = transaction
        for obs in self.observers:
            obs.on_transaction_processed(transaction)
        return transaction

    def verify_ledger_integrity(self):
        total_debits = 0.0
        total_credits = 0.0
        for entry in self.ledger:
            if entry.entry_type == EntryType.DEBIT:
                total_debits += entry.amount
            else:
                total_credits += entry.amount
        return abs(total_debits-total_credits) < 0.0001

    def get_wallet(self, wallet_id):
        return self.wallets.get(wallet_id)

def main():
    service = WalletService()
    service.add_observer(ConsoleWalletObserver())
    factory = TransactionIdFactory()

    alice = Wallet("Alice", "Alice", 500.0)
    bob = Wallet("Bob", "Bob", 100.0)
    service.add_wallet(alice)
    service.add_wallet(bob)

    service.transfer("Alice", "Bob", 200.0, "IK1", factory)
    print(f"After transfer: Alice={service.get_wallet('Alice').balance} Bob={service.get_wallet('Bob').balance}")

    service.transfer("Alice", "Bob", 200.0, "IK1", factory)
    print(f"After retry: Alice={service.get_wallet('Alice').balance} Bob={service.get_wallet('Bob').balance}")

    try:
        service.transfer("Alice", "Bob", 1000.0, "IK2", factory)
    except InsufficientBalanceException as e:
        print(f"Caught expected: {e}")

    service.withdraw("Bob", 100.0, "IK3", factory)
    print(f"After withdrawal: Bob={service.get_wallet('Bob').balance}")

    try:
        service.transfer("Alice", "Alice", 50.0, "IK4", factory)
    except InvalidTransactionException as e:
        print(f"Caught expected: {e}")

    print(f"Ledger balanced: {'true' if service.verify_ledger_integrity() else 'false'}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <cmath>
#include <stdexcept>
#include <sstream>
#include <iomanip>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) out << fixed << setprecision(1) << v;
    else out << v;
    return out.str();
}

enum class TransactionType { TRANSFER, TOPUP, WITHDRAWAL };
enum class TransactionStatus { SUCCESS, REJECTED };
enum class EntryType { DEBIT, CREDIT };

class Wallet {
public:
    string walletId;
    string ownerName;
    double balance;

    Wallet() : balance(0.0) {}
    Wallet(string id, string owner, double bal) : walletId(id), ownerName(owner), balance(bal) {}

    void adjustBalance(double amount) { balance += amount; }
};

class LedgerEntry {
public:
    string entryId;
    string walletId;
    string transactionId;
    EntryType entryType;
    double amount;

    LedgerEntry() : amount(0.0) {}
    LedgerEntry(string eid, string wid, string tid, EntryType et, double amt)
        : entryId(eid), walletId(wid), transactionId(tid), entryType(et), amount(amt) {}
};

class Transaction {
public:
    string transactionId;
    string idempotencyKey;
    string fromWalletId;
    string toWalletId;
    double amount;
    double fee;
    TransactionType type;
    TransactionStatus status;

    Transaction() : amount(0.0), fee(0.0), type(TransactionType::TRANSFER), status(TransactionStatus::REJECTED) {}
    Transaction(string tid, string key, string from, string to, double amt, double f, TransactionType t, TransactionStatus s)
        : transactionId(tid), idempotencyKey(key), fromWalletId(from), toWalletId(to), amount(amt), fee(f), type(t), status(s) {}
};

class TransactionIdFactory {
    int transactionCounter = 0;
    int entryCounter = 0;

public:
    string nextTransactionId() {
        transactionCounter++;
        return "TXN" + to_string(transactionCounter);
    }

    string nextLedgerEntryId() {
        entryCounter++;
        return "LE" + to_string(entryCounter);
    }
};

class FeeStrategy {
public:
    virtual double calculateFee(double amount) = 0;
    virtual ~FeeStrategy() {}
};

class NoFeeStrategy : public FeeStrategy {
public:
    double calculateFee(double amount) override { return 0.0; }
};

class PercentageFeeStrategy : public FeeStrategy {
    double percentage;

public:
    PercentageFeeStrategy(double p) : percentage(p) {}

    double calculateFee(double amount) override { return amount * percentage; }
};

class WalletObserver {
public:
    virtual void onTransactionProcessed(const Transaction& transaction) = 0;
    virtual void onTransactionRejected(const string& walletId, const string& reason) = 0;
    virtual void onDuplicateDetected(const string& idempotencyKey) = 0;
    virtual ~WalletObserver() {}
};

class ConsoleWalletObserver : public WalletObserver {
public:
    void onTransactionProcessed(const Transaction& transaction) override {
        cout << "Transaction " << transaction.transactionId << " processed: amount " << formatAmount(transaction.amount) << " fee " << formatAmount(transaction.fee) << endl;
    }
    void onTransactionRejected(const string& walletId, const string& reason) override {
        cout << "Transaction rejected for " << walletId << ": " << reason << endl;
    }
    void onDuplicateDetected(const string& idempotencyKey) override {
        cout << "Duplicate detected for idempotency key " << idempotencyKey << ", returning original result" << endl;
    }
};

class InsufficientBalanceException : public runtime_error {
public: InsufficientBalanceException(const string& msg) : runtime_error(msg) {}
};
class WalletNotFoundException : public runtime_error {
public: WalletNotFoundException(const string& msg) : runtime_error(msg) {}
};
class InvalidTransactionException : public runtime_error {
public: InvalidTransactionException(const string& msg) : runtime_error(msg) {}
};

class WalletService {
    map<string, Wallet> wallets;
    map<string, Transaction> idempotencyStore;
    vector<LedgerEntry> ledger;
    vector<shared_ptr<WalletObserver>> observers;
    const string EXTERNAL_BANK = "EXTERNAL_BANK";
    const string FEE_COLLECTION = "FEE_COLLECTION";

    void writeEntry(string walletId, string transactionId, EntryType type, double amount, TransactionIdFactory& factory) {
        ledger.push_back(LedgerEntry(factory.nextLedgerEntryId(), walletId, transactionId, type, amount));
    }

public:
    WalletService() {
        wallets[EXTERNAL_BANK] = Wallet(EXTERNAL_BANK, "External Bank", 0.0);
        wallets[FEE_COLLECTION] = Wallet(FEE_COLLECTION, "Fee Collection", 0.0);
    }

    void addWallet(Wallet wallet) { wallets[wallet.walletId] = wallet; }
    void addObserver(shared_ptr<WalletObserver> observer) { observers.push_back(observer); }

    Transaction transfer(string fromWalletId, string toWalletId, double amount, string idempotencyKey, TransactionIdFactory& factory) {
        if (idempotencyStore.find(idempotencyKey) != idempotencyStore.end()) {
            for (auto& obs : observers) obs->onDuplicateDetected(idempotencyKey);
            return idempotencyStore.at(idempotencyKey);
        }
        if (fromWalletId == toWalletId) throw InvalidTransactionException("Cannot transfer to the same wallet");
        if (amount <= 0) throw InvalidTransactionException("Amount must be positive");
        if (wallets.find(fromWalletId) == wallets.end() || wallets.find(toWalletId) == wallets.end())
            throw WalletNotFoundException("Unknown wallet");
        Wallet& from = wallets.at(fromWalletId);
        Wallet& to = wallets.at(toWalletId);
        NoFeeStrategy feeStrategy;
        double fee = feeStrategy.calculateFee(amount);
        if (from.balance < amount + fee) {
            for (auto& obs : observers) obs->onTransactionRejected(fromWalletId, "Insufficient balance");
            throw InsufficientBalanceException("Not enough balance in " + fromWalletId);
        }
        string transactionId = factory.nextTransactionId();
        from.adjustBalance(-amount);
        to.adjustBalance(amount);
        writeEntry(fromWalletId, transactionId, EntryType::DEBIT, amount, factory);
        writeEntry(toWalletId, transactionId, EntryType::CREDIT, amount, factory);
        Transaction transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType::TRANSFER, TransactionStatus::SUCCESS);
        idempotencyStore[idempotencyKey] = transaction;
        for (auto& obs : observers) obs->onTransactionProcessed(transaction);
        return transaction;
    }

    Transaction withdraw(string walletId, double amount, string idempotencyKey, TransactionIdFactory& factory) {
        if (idempotencyStore.find(idempotencyKey) != idempotencyStore.end()) {
            for (auto& obs : observers) obs->onDuplicateDetected(idempotencyKey);
            return idempotencyStore.at(idempotencyKey);
        }
        if (amount <= 0) throw InvalidTransactionException("Amount must be positive");
        if (wallets.find(walletId) == wallets.end()) throw WalletNotFoundException("Unknown wallet");
        Wallet& wallet = wallets.at(walletId);
        PercentageFeeStrategy feeStrategy(0.02);
        double fee = feeStrategy.calculateFee(amount);
        if (wallet.balance < amount + fee) {
            for (auto& obs : observers) obs->onTransactionRejected(walletId, "Insufficient balance");
            throw InsufficientBalanceException("Not enough balance in " + walletId);
        }
        string transactionId = factory.nextTransactionId();
        wallet.adjustBalance(-(amount + fee));
        wallets.at(EXTERNAL_BANK).adjustBalance(amount);
        wallets.at(FEE_COLLECTION).adjustBalance(fee);
        writeEntry(walletId, transactionId, EntryType::DEBIT, amount + fee, factory);
        writeEntry(EXTERNAL_BANK, transactionId, EntryType::CREDIT, amount, factory);
        writeEntry(FEE_COLLECTION, transactionId, EntryType::CREDIT, fee, factory);
        Transaction transaction(transactionId, idempotencyKey, walletId, EXTERNAL_BANK, amount, fee, TransactionType::WITHDRAWAL, TransactionStatus::SUCCESS);
        idempotencyStore[idempotencyKey] = transaction;
        for (auto& obs : observers) obs->onTransactionProcessed(transaction);
        return transaction;
    }

    bool verifyLedgerIntegrity() {
        double totalDebits = 0.0;
        double totalCredits = 0.0;
        for (auto& entry : ledger) {
            if (entry.entryType == EntryType::DEBIT) totalDebits += entry.amount;
            else totalCredits += entry.amount;
        }
        return abs(totalDebits-totalCredits) < 0.0001;
    }

    Wallet getWallet(string walletId) { return wallets.at(walletId); }
};

int main() {
    WalletService service;
    service.addObserver(make_shared<ConsoleWalletObserver>());
    TransactionIdFactory factory;

    Wallet alice("Alice", "Alice", 500.0);
    Wallet bob("Bob", "Bob", 100.0);
    service.addWallet(alice);
    service.addWallet(bob);

    service.transfer("Alice", "Bob", 200.0, "IK1", factory);
    cout << "After transfer: Alice=" << formatAmount(service.getWallet("Alice").balance) << " Bob=" << formatAmount(service.getWallet("Bob").balance) << endl;

    service.transfer("Alice", "Bob", 200.0, "IK1", factory);
    cout << "After retry: Alice=" << formatAmount(service.getWallet("Alice").balance) << " Bob=" << formatAmount(service.getWallet("Bob").balance) << endl;

    try {
        service.transfer("Alice", "Bob", 1000.0, "IK2", factory);
    } catch (InsufficientBalanceException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.withdraw("Bob", 100.0, "IK3", factory);
    cout << "After withdrawal: Bob=" << formatAmount(service.getWallet("Bob").balance) << endl;

    try {
        service.transfer("Alice", "Alice", 50.0, "IK4", factory);
    } catch (InvalidTransactionException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Ledger balanced: " << (service.verifyLedgerIntegrity() ? "true" : "false") << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        WalletService service = new WalletService();
        service.AddObserver(new ConsoleWalletObserver());
        TransactionIdFactory factory = new TransactionIdFactory();

        Wallet alice = new Wallet("Alice", "Alice", 500.0);
        Wallet bob = new Wallet("Bob", "Bob", 100.0);
        service.AddWallet(alice);
        service.AddWallet(bob);

        service.Transfer("Alice", "Bob", 200.0, "IK1", factory);
        Console.WriteLine("After transfer: Alice=" + Fmt.Num(service.GetWallet("Alice").Balance) + " Bob=" + Fmt.Num(service.GetWallet("Bob").Balance));

        service.Transfer("Alice", "Bob", 200.0, "IK1", factory);
        Console.WriteLine("After retry: Alice=" + Fmt.Num(service.GetWallet("Alice").Balance) + " Bob=" + Fmt.Num(service.GetWallet("Bob").Balance));

        try
        {
            service.Transfer("Alice", "Bob", 1000.0, "IK2", factory);
        }
        catch (InsufficientBalanceException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.Withdraw("Bob", 100.0, "IK3", factory);
        Console.WriteLine("After withdrawal: Bob=" + Fmt.Num(service.GetWallet("Bob").Balance));

        try
        {
            service.Transfer("Alice", "Alice", 50.0, "IK4", factory);
        }
        catch (InvalidTransactionException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Ledger balanced: " + (service.VerifyLedgerIntegrity() ? "true" : "false"));
    }
}

static class Fmt
{
    public static string Num(double v)
    {
        if (v == Math.Floor(v) && Math.Abs(v) < 1e7)
        {
            return v.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return v.ToString("R", CultureInfo.InvariantCulture);
    }
}

enum TransactionType { TRANSFER, TOPUP, WITHDRAWAL }
enum TransactionStatus { SUCCESS, REJECTED }
enum EntryType { DEBIT, CREDIT }

class Wallet
{
    private readonly string walletId;
    private readonly string ownerName;
    private double balance;

    public Wallet(string walletId, string ownerName, double balance)
    {
        this.walletId = walletId;
        this.ownerName = ownerName;
        this.balance = balance;
    }

    public string WalletId { get { return walletId; } }
    public string OwnerName { get { return ownerName; } }
    public double Balance { get { return balance; } }
    public void AdjustBalance(double amount) { balance += amount; }
}

class LedgerEntry
{
    private readonly string entryId;
    private readonly string walletId;
    private readonly string transactionId;
    private readonly EntryType entryType;
    private readonly double amount;

    public LedgerEntry(string entryId, string walletId, string transactionId, EntryType entryType, double amount)
    {
        this.entryId = entryId;
        this.walletId = walletId;
        this.transactionId = transactionId;
        this.entryType = entryType;
        this.amount = amount;
    }

    public EntryType EntryType { get { return entryType; } }
    public double Amount { get { return amount; } }
}

class Transaction
{
    private readonly string transactionId;
    private readonly string idempotencyKey;
    private readonly string fromWalletId;
    private readonly string toWalletId;
    private readonly double amount;
    private readonly double fee;
    private readonly TransactionType type;
    private TransactionStatus status;

    public Transaction(string transactionId, string idempotencyKey, string fromWalletId, string toWalletId, double amount, double fee, TransactionType type, TransactionStatus status)
    {
        this.transactionId = transactionId;
        this.idempotencyKey = idempotencyKey;
        this.fromWalletId = fromWalletId;
        this.toWalletId = toWalletId;
        this.amount = amount;
        this.fee = fee;
        this.type = type;
        this.status = status;
    }

    public string TransactionId { get { return transactionId; } }
    public string IdempotencyKey { get { return idempotencyKey; } }
    public double Amount { get { return amount; } }
    public double Fee { get { return fee; } }
    public TransactionStatus Status { get { return status; } }
}

class TransactionIdFactory
{
    private int transactionCounter = 0;
    private int entryCounter = 0;

    public string NextTransactionId()
    {
        transactionCounter++;
        return "TXN" + transactionCounter;
    }

    public string NextLedgerEntryId()
    {
        entryCounter++;
        return "LE" + entryCounter;
    }
}

interface FeeStrategy
{
    double CalculateFee(double amount);
}

class NoFeeStrategy : FeeStrategy
{
    public double CalculateFee(double amount) { return 0.0; }
}

class PercentageFeeStrategy : FeeStrategy
{
    private readonly double percentage;

    public PercentageFeeStrategy(double percentage)
    {
        this.percentage = percentage;
    }

    public double CalculateFee(double amount) { return amount * percentage; }
}

interface WalletObserver
{
    void OnTransactionProcessed(Transaction transaction);
    void OnTransactionRejected(string walletId, string reason);
    void OnDuplicateDetected(string idempotencyKey);
}

class ConsoleWalletObserver : WalletObserver
{
    public void OnTransactionProcessed(Transaction transaction)
    {
        Console.WriteLine("Transaction " + transaction.TransactionId + " processed: amount " + Fmt.Num(transaction.Amount) + " fee " + Fmt.Num(transaction.Fee));
    }

    public void OnTransactionRejected(string walletId, string reason)
    {
        Console.WriteLine("Transaction rejected for " + walletId + ": " + reason);
    }

    public void OnDuplicateDetected(string idempotencyKey)
    {
        Console.WriteLine("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result");
    }
}

class InsufficientBalanceException : Exception
{
    public InsufficientBalanceException(string msg) : base(msg) { }
}

class WalletNotFoundException : Exception
{
    public WalletNotFoundException(string msg) : base(msg) { }
}

class InvalidTransactionException : Exception
{
    public InvalidTransactionException(string msg) : base(msg) { }
}

class WalletService
{
    private readonly Dictionary<string, Wallet> wallets = new Dictionary<string, Wallet>();
    private readonly Dictionary<string, Transaction> idempotencyStore = new Dictionary<string, Transaction>();
    private readonly List<LedgerEntry> ledger = new List<LedgerEntry>();
    private readonly List<WalletObserver> observers = new List<WalletObserver>();
    private readonly object sync = new object();
    private const string ExternalBank = "EXTERNAL_BANK";
    private const string FeeCollection = "FEE_COLLECTION";

    public WalletService()
    {
        wallets[ExternalBank] = new Wallet(ExternalBank, "External Bank", 0.0);
        wallets[FeeCollection] = new Wallet(FeeCollection, "Fee Collection", 0.0);
    }

    public void AddWallet(Wallet wallet) { wallets[wallet.WalletId] = wallet; }
    public void AddObserver(WalletObserver observer) { observers.Add(observer); }

    private void WriteEntry(string walletId, string transactionId, EntryType type, double amount, TransactionIdFactory factory)
    {
        ledger.Add(new LedgerEntry(factory.NextLedgerEntryId(), walletId, transactionId, type, amount));
    }

    public Transaction Transfer(string fromWalletId, string toWalletId, double amount, string idempotencyKey, TransactionIdFactory factory)
    {
        lock (sync)
        {
            if (idempotencyStore.ContainsKey(idempotencyKey))
            {
                foreach (WalletObserver obs in observers) obs.OnDuplicateDetected(idempotencyKey);
                return idempotencyStore[idempotencyKey];
            }
            if (fromWalletId == toWalletId) throw new InvalidTransactionException("Cannot transfer to the same wallet");
            if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
            if (!wallets.ContainsKey(fromWalletId) || !wallets.ContainsKey(toWalletId)) throw new WalletNotFoundException("Unknown wallet");
            Wallet from = wallets[fromWalletId];
            Wallet to = wallets[toWalletId];
            FeeStrategy feeStrategy = new NoFeeStrategy();
            double fee = feeStrategy.CalculateFee(amount);
            if (from.Balance < amount + fee)
            {
                foreach (WalletObserver obs in observers) obs.OnTransactionRejected(fromWalletId, "Insufficient balance");
                throw new InsufficientBalanceException("Not enough balance in " + fromWalletId);
            }
            string transactionId = factory.NextTransactionId();
            from.AdjustBalance(-amount);
            to.AdjustBalance(amount);
            WriteEntry(fromWalletId, transactionId, EntryType.DEBIT, amount, factory);
            WriteEntry(toWalletId, transactionId, EntryType.CREDIT, amount, factory);
            Transaction transaction = new Transaction(transactionId, idempotencyKey, fromWalletId, toWalletId, amount, fee, TransactionType.TRANSFER, TransactionStatus.SUCCESS);
            idempotencyStore[idempotencyKey] = transaction;
            foreach (WalletObserver obs in observers) obs.OnTransactionProcessed(transaction);
            return transaction;
        }
    }

    public Transaction Withdraw(string walletId, double amount, string idempotencyKey, TransactionIdFactory factory)
    {
        lock (sync)
        {
            if (idempotencyStore.ContainsKey(idempotencyKey))
            {
                foreach (WalletObserver obs in observers) obs.OnDuplicateDetected(idempotencyKey);
                return idempotencyStore[idempotencyKey];
            }
            if (amount <= 0) throw new InvalidTransactionException("Amount must be positive");
            if (!wallets.ContainsKey(walletId)) throw new WalletNotFoundException("Unknown wallet");
            Wallet wallet = wallets[walletId];
            FeeStrategy feeStrategy = new PercentageFeeStrategy(0.02);
            double fee = feeStrategy.CalculateFee(amount);
            if (wallet.Balance < amount + fee)
            {
                foreach (WalletObserver obs in observers) obs.OnTransactionRejected(walletId, "Insufficient balance");
                throw new InsufficientBalanceException("Not enough balance in " + walletId);
            }
            string transactionId = factory.NextTransactionId();
            wallet.AdjustBalance(-(amount + fee));
            wallets[ExternalBank].AdjustBalance(amount);
            wallets[FeeCollection].AdjustBalance(fee);
            WriteEntry(walletId, transactionId, EntryType.DEBIT, amount + fee, factory);
            WriteEntry(ExternalBank, transactionId, EntryType.CREDIT, amount, factory);
            WriteEntry(FeeCollection, transactionId, EntryType.CREDIT, fee, factory);
            Transaction transaction = new Transaction(transactionId, idempotencyKey, walletId, ExternalBank, amount, fee, TransactionType.WITHDRAWAL, TransactionStatus.SUCCESS);
            idempotencyStore[idempotencyKey] = transaction;
            foreach (WalletObserver obs in observers) obs.OnTransactionProcessed(transaction);
            return transaction;
        }
    }

    public bool VerifyLedgerIntegrity()
    {
        double totalDebits = 0.0;
        double totalCredits = 0.0;
        foreach (LedgerEntry entry in ledger)
        {
            if (entry.EntryType == EntryType.DEBIT) totalDebits += entry.Amount;
            else totalCredits += entry.Amount;
        }
        return Math.Abs(totalDebits - totalCredits) < 0.0001;
    }

    public Wallet GetWallet(string walletId) { return wallets[walletId]; }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"sync"
)

func formatAmount(v float64) string {
	if v == math.Floor(v) && math.Abs(v) < 1e7 {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type TransactionType int

const (
	TransferType TransactionType = iota
	TopUpType
	WithdrawalType
)

type TransactionStatus int

const (
	StatusSuccess TransactionStatus = iota
	StatusRejected
)

type EntryType int

const (
	Debit EntryType = iota
	Credit
)

type Wallet struct {
	walletID  string
	ownerName string
	balance   float64
}

func NewWallet(walletID, ownerName string, balance float64) *Wallet {
	return &Wallet{walletID: walletID, ownerName: ownerName, balance: balance}
}

func (w *Wallet) WalletID() string             { return w.walletID }
func (w *Wallet) OwnerName() string            { return w.ownerName }
func (w *Wallet) Balance() float64             { return w.balance }
func (w *Wallet) AdjustBalance(amount float64) { w.balance += amount }

type LedgerEntry struct {
	entryID       string
	walletID      string
	transactionID string
	entryType     EntryType
	amount        float64
}

func NewLedgerEntry(entryID, walletID, transactionID string, entryType EntryType, amount float64) *LedgerEntry {
	return &LedgerEntry{entryID: entryID, walletID: walletID, transactionID: transactionID, entryType: entryType, amount: amount}
}

func (e *LedgerEntry) EntryType() EntryType { return e.entryType }
func (e *LedgerEntry) Amount() float64      { return e.amount }

type Transaction struct {
	transactionID  string
	idempotencyKey string
	fromWalletID   string
	toWalletID     string
	amount         float64
	fee            float64
	txType         TransactionType
	status         TransactionStatus
}

func NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID string, amount, fee float64, txType TransactionType, status TransactionStatus) *Transaction {
	return &Transaction{transactionID: transactionID, idempotencyKey: idempotencyKey, fromWalletID: fromWalletID, toWalletID: toWalletID, amount: amount, fee: fee, txType: txType, status: status}
}

func (t *Transaction) TransactionID() string     { return t.transactionID }
func (t *Transaction) IdempotencyKey() string    { return t.idempotencyKey }
func (t *Transaction) Amount() float64           { return t.amount }
func (t *Transaction) Fee() float64              { return t.fee }
func (t *Transaction) Status() TransactionStatus { return t.status }

type TransactionIdFactory struct {
	transactionCounter int
	entryCounter       int
}

func (f *TransactionIdFactory) NextTransactionID() string {
	f.transactionCounter++
	return "TXN" + strconv.Itoa(f.transactionCounter)
}

func (f *TransactionIdFactory) NextLedgerEntryID() string {
	f.entryCounter++
	return "LE" + strconv.Itoa(f.entryCounter)
}

type FeeStrategy interface {
	CalculateFee(amount float64) float64
}

type NoFeeStrategy struct{}

func (s NoFeeStrategy) CalculateFee(amount float64) float64 { return 0.0 }

type PercentageFeeStrategy struct {
	percentage float64
}

func NewPercentageFeeStrategy(percentage float64) *PercentageFeeStrategy {
	return &PercentageFeeStrategy{percentage: percentage}
}

func (s *PercentageFeeStrategy) CalculateFee(amount float64) float64 { return amount * s.percentage }

type WalletObserver interface {
	OnTransactionProcessed(transaction *Transaction)
	OnTransactionRejected(walletID, reason string)
	OnDuplicateDetected(idempotencyKey string)
}

type ConsoleWalletObserver struct{}

func (o ConsoleWalletObserver) OnTransactionProcessed(transaction *Transaction) {
	fmt.Println("Transaction " + transaction.TransactionID() + " processed: amount " + formatAmount(transaction.Amount()) + " fee " + formatAmount(transaction.Fee()))
}

func (o ConsoleWalletObserver) OnTransactionRejected(walletID, reason string) {
	fmt.Println("Transaction rejected for " + walletID + ": " + reason)
}

func (o ConsoleWalletObserver) OnDuplicateDetected(idempotencyKey string) {
	fmt.Println("Duplicate detected for idempotency key " + idempotencyKey + ", returning original result")
}

type InsufficientBalanceException struct{ msg string }

func (e *InsufficientBalanceException) Error() string { return e.msg }

type WalletNotFoundException struct{ msg string }

func (e *WalletNotFoundException) Error() string { return e.msg }

type InvalidTransactionException struct{ msg string }

func (e *InvalidTransactionException) Error() string { return e.msg }

const (
	externalBank  = "EXTERNAL_BANK"
	feeCollection = "FEE_COLLECTION"
)

type WalletService struct {
	mu               sync.Mutex
	wallets          map[string]*Wallet
	idempotencyStore map[string]*Transaction
	ledger           []*LedgerEntry
	observers        []WalletObserver
}

func NewWalletService() *WalletService {
	s := &WalletService{wallets: map[string]*Wallet{}, idempotencyStore: map[string]*Transaction{}}
	s.wallets[externalBank] = NewWallet(externalBank, "External Bank", 0.0)
	s.wallets[feeCollection] = NewWallet(feeCollection, "Fee Collection", 0.0)
	return s
}

func (s *WalletService) AddWallet(wallet *Wallet) { s.wallets[wallet.WalletID()] = wallet }
func (s *WalletService) AddObserver(observer WalletObserver) {
	s.observers = append(s.observers, observer)
}

func (s *WalletService) writeEntry(walletID, transactionID string, entryType EntryType, amount float64, factory *TransactionIdFactory) {
	s.ledger = append(s.ledger, NewLedgerEntry(factory.NextLedgerEntryID(), walletID, transactionID, entryType, amount))
}

func (s *WalletService) Transfer(fromWalletID, toWalletID string, amount float64, idempotencyKey string, factory *TransactionIdFactory) (*Transaction, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if existing, ok := s.idempotencyStore[idempotencyKey]; ok {
		for _, obs := range s.observers {
			obs.OnDuplicateDetected(idempotencyKey)
		}
		return existing, nil
	}
	if fromWalletID == toWalletID {
		return nil, &InvalidTransactionException{"Cannot transfer to the same wallet"}
	}
	if amount <= 0 {
		return nil, &InvalidTransactionException{"Amount must be positive"}
	}
	from, okFrom := s.wallets[fromWalletID]
	to, okTo := s.wallets[toWalletID]
	if !okFrom || !okTo {
		return nil, &WalletNotFoundException{"Unknown wallet"}
	}
	var feeStrategy FeeStrategy = NoFeeStrategy{}
	fee := feeStrategy.CalculateFee(amount)
	if from.Balance() < amount+fee {
		for _, obs := range s.observers {
			obs.OnTransactionRejected(fromWalletID, "Insufficient balance")
		}
		return nil, &InsufficientBalanceException{"Not enough balance in " + fromWalletID}
	}
	transactionID := factory.NextTransactionID()
	from.AdjustBalance(-amount)
	to.AdjustBalance(amount)
	s.writeEntry(fromWalletID, transactionID, Debit, amount, factory)
	s.writeEntry(toWalletID, transactionID, Credit, amount, factory)
	transaction := NewTransaction(transactionID, idempotencyKey, fromWalletID, toWalletID, amount, fee, TransferType, StatusSuccess)
	s.idempotencyStore[idempotencyKey] = transaction
	for _, obs := range s.observers {
		obs.OnTransactionProcessed(transaction)
	}
	return transaction, nil
}

func (s *WalletService) Withdraw(walletID string, amount float64, idempotencyKey string, factory *TransactionIdFactory) (*Transaction, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if existing, ok := s.idempotencyStore[idempotencyKey]; ok {
		for _, obs := range s.observers {
			obs.OnDuplicateDetected(idempotencyKey)
		}
		return existing, nil
	}
	if amount <= 0 {
		return nil, &InvalidTransactionException{"Amount must be positive"}
	}
	wallet, ok := s.wallets[walletID]
	if !ok {
		return nil, &WalletNotFoundException{"Unknown wallet"}
	}
	var feeStrategy FeeStrategy = NewPercentageFeeStrategy(0.02)
	fee := feeStrategy.CalculateFee(amount)
	if wallet.Balance() < amount+fee {
		for _, obs := range s.observers {
			obs.OnTransactionRejected(walletID, "Insufficient balance")
		}
		return nil, &InsufficientBalanceException{"Not enough balance in " + walletID}
	}
	transactionID := factory.NextTransactionID()
	wallet.AdjustBalance(-(amount + fee))
	s.wallets[externalBank].AdjustBalance(amount)
	s.wallets[feeCollection].AdjustBalance(fee)
	s.writeEntry(walletID, transactionID, Debit, amount+fee, factory)
	s.writeEntry(externalBank, transactionID, Credit, amount, factory)
	s.writeEntry(feeCollection, transactionID, Credit, fee, factory)
	transaction := NewTransaction(transactionID, idempotencyKey, walletID, externalBank, amount, fee, WithdrawalType, StatusSuccess)
	s.idempotencyStore[idempotencyKey] = transaction
	for _, obs := range s.observers {
		obs.OnTransactionProcessed(transaction)
	}
	return transaction, nil
}

func (s *WalletService) VerifyLedgerIntegrity() bool {
	totalDebits := 0.0
	totalCredits := 0.0
	for _, entry := range s.ledger {
		if entry.EntryType() == Debit {
			totalDebits += entry.Amount()
		} else {
			totalCredits += entry.Amount()
		}
	}
	return math.Abs(totalDebits-totalCredits) < 0.0001
}

func (s *WalletService) GetWallet(walletID string) *Wallet { return s.wallets[walletID] }

func main() {
	service := NewWalletService()
	service.AddObserver(ConsoleWalletObserver{})
	factory := &TransactionIdFactory{}

	alice := NewWallet("Alice", "Alice", 500.0)
	bob := NewWallet("Bob", "Bob", 100.0)
	service.AddWallet(alice)
	service.AddWallet(bob)

	service.Transfer("Alice", "Bob", 200.0, "IK1", factory)
	fmt.Println("After transfer: Alice=" + formatAmount(service.GetWallet("Alice").Balance()) + " Bob=" + formatAmount(service.GetWallet("Bob").Balance()))

	service.Transfer("Alice", "Bob", 200.0, "IK1", factory)
	fmt.Println("After retry: Alice=" + formatAmount(service.GetWallet("Alice").Balance()) + " Bob=" + formatAmount(service.GetWallet("Bob").Balance()))

	if _, err := service.Transfer("Alice", "Bob", 1000.0, "IK2", factory); err != nil {
		if e, ok := err.(*InsufficientBalanceException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.Withdraw("Bob", 100.0, "IK3", factory)
	fmt.Println("After withdrawal: Bob=" + formatAmount(service.GetWallet("Bob").Balance()))

	if _, err := service.Transfer("Alice", "Alice", 50.0, "IK4", factory); err != nil {
		if e, ok := err.(*InvalidTransactionException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	fmt.Println("Ledger balanced: " + strconv.FormatBool(service.VerifyLedgerIntegrity()))
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/wallet/
  TransactionType.java
  TransactionStatus.java
  EntryType.java
  Wallet.java
  LedgerEntry.java
  Transaction.java
  TransactionIdFactory.java
  FeeStrategy.java
  NoFeeStrategy.java
  PercentageFeeStrategy.java
  WalletObserver.java
  ConsoleWalletObserver.java
  WalletService.java
  exceptions/
    InsufficientBalanceException.java
    WalletNotFoundException.java
    InvalidTransactionException.java
  Main.java
```

**python**

```python
wallet/
  __init__.py
  wallet_model.py
  ledger_entry.py
  transaction.py
  transaction_id_factory.py
  fee_strategy.py
  wallet_observer.py
  exceptions.py
  wallet_service.py
  main.py
```

**cpp**

```cpp
wallet/
  include/
    Wallet.h
    LedgerEntry.h
    Transaction.h
    TransactionIdFactory.h
    FeeStrategy.h
    WalletObserver.h
    Exceptions.h
    WalletService.h
  src/
    TransactionIdFactory.cpp
    PercentageFeeStrategy.cpp
    WalletService.cpp
    main.cpp
```

**csharp**

```csharp
wallet/
  WalletModel.cs
  LedgerEntry.cs
  Transaction.cs
  TransactionIdFactory.cs
  FeeStrategy.cs
  WalletObserver.cs
  Exceptions.cs
  WalletService.cs
  Program.cs
```

**go**

```go
wallet/
  wallet_model.go
  ledger_entry.go
  transaction.go
  transaction_id_factory.go
  fee_strategy.go
  wallet_observer.go
  exceptions.go
  wallet_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/wallet/",
            "  TransactionType.java",
            "  TransactionStatus.java",
            "  EntryType.java",
            "  Wallet.java",
            "  LedgerEntry.java",
            "  Transaction.java",
            "  TransactionIdFactory.java",
            "  FeeStrategy.java",
            "  NoFeeStrategy.java",
            "  PercentageFeeStrategy.java",
            "  WalletObserver.java",
            "  ConsoleWalletObserver.java",
            "  WalletService.java",
            "  exceptions/",
            "    InsufficientBalanceException.java",
            "    WalletNotFoundException.java",
            "    InvalidTransactionException.java",
            "  Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why check the idempotency key before validating balance, rather than after? Because the entire point of the key is to make retries a complete no-op, and running balance checks against a request that has already succeeded once would risk observably different behavior (or worse, a race) on the retry.
- Why model a withdrawal as touching three wallets (the real one, an external bank sink, and a fee collection sink) instead of just debiting one balance? Because it keeps the accounting invariant strictly true for every transaction type, not just transfers, which is exactly what makes verifyLedgerIntegrity meaningful as a system-wide sanity check rather than a special case.
- How would you extend this to support a real, time-bounded idempotency window? Store a timestamp on each IdempotencyRecord and check it is still within the allowed window before treating a key as a valid duplicate, otherwise treat it as a brand new request.

---

## Trade-offs & Alternative Designs

- **Cached running balance vs balance-by-ledger-replay:** a cached balance on Wallet gives O(1) reads, at the cost of needing careful synchronization to keep it consistent with the ledger; recomputing balance by summing ledger entries on every read would be always-correct by construction but far slower at scale.
- **Idempotency keys never expiring vs a time-bounded window:** never expiring is simpler to reason about and impossible to get wrong by reusing a key too early, at the cost of an ever-growing store; a real system would need an expiry policy to bound memory.
- **Synchronous ledger writes vs asynchronous, eventually-consistent ledger writes:** synchronous writes (used here) guarantee the ledger and the balance are never out of sync, at the cost of coupling transaction latency to ledger write latency; an async approach would need a reconciliation process to catch drift.

---

## Production Considerations & Best Practices

- Persist wallets, transactions, ledger entries, and idempotency records in a relational database with the unique constraint on idempotencyKey enforced at the database level, not just in application code.
- Emit transaction events to a message queue so downstream systems (notifications, fraud detection, analytics) can consume them asynchronously instead of via in-process observers.
- Run a periodic reconciliation job that recomputes every wallet balance from the ledger and alerts on any drift from the cached balance.
- Rate-limit and monitor withdrawal requests per wallet to catch abuse patterns that a single-transaction validation cannot see.
