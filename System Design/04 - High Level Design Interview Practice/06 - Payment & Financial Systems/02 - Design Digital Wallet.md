# Design Digital Wallet

*High Level Design Interview Practice › Payment & Financial Systems*

Difficulty: **Hard** · Asked: **High** · Companies: PayPal, Google Pay, Apple Pay · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-digital-wallet

## 1. Problem Statement

Design a digital wallet, the system that holds a running balance for each user and lets them transfer money to other users on the same platform instantly, alongside topping up from and withdrawing to the outside world through a bank or card. This category's previous problem, the payment system, solved moving money between a customer and a merchant through an external gateway on every single transaction. This one solves a related but distinct problem: most of its transaction volume, a peer to peer transfer between two wallets the platform itself already holds, never needs to leave the platform at all, and the defining hard problem becomes guaranteeing a wallet's balance can never go negative even when several transfers race to touch it at the exact same time.The technique that makes concurrent transfers safe without a heavyweight lock on every wallet is optimistic concurrency control, reading a wallet's balance together with a version number, and committing a change only if that version is still unchanged, retrying safely whenever it is not.

---

## 2. Functional Requirements

A user should be able to transfer money instantly to another user's wallet on the same platform. A user should be able to top up their wallet from an external bank account or card, and withdraw funds back out to one. A wallet's balance should never go negative, regardless of how many transfers are attempted against it concurrently. Funds involved in a pending operation, such as an outgoing withdrawal awaiting external confirmation, should be reserved so they cannot also be spent by an unrelated transfer in the meantime.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the single hardest guarantee the whole design exists to provide.

![No overdrafts ever, fast peer to peer transfers, strong balance consistency, reliability under concurrency, and auditability](../images/design-digital-wallet/1785207931791-526081096.png)

No overdrafts ever means a wallet's balance must never go negative, under any concurrent access pattern whatsoever, this is non-negotiable in the same way the payment system's exactly-once charging was. Fast peer to peer transfers means wallet to wallet movement should be dramatically faster than a payment through an external gateway, since it never has to leave the platform. Strong balance consistency means a transfer is atomic, money is never observed missing from one wallet without simultaneously appearing in the other. Reliability under concurrency means two transfers racing against the same wallet at the same instant must both be handled correctly, not just whichever happened to arrive first. And auditability means every balance change has to be traceable back to the exact transfer, top up, or withdrawal that produced it.

---

## 4. Clarifying Questions

- Should this design reuse the payment system's idempotency and saga patterns for top ups and withdrawals, or are those out of scope here?
- Do wallets need to support multiple currencies, or a single currency per wallet?
- Should holds, temporary reservations of funds for a pending operation, be a first class concept in this design?
- What is the expected ratio of internal wallet to wallet transfers versus external top ups and withdrawals?
- Is there a maximum wallet balance or per transfer limit that needs enforcing?

---

## 5. Assumptions & Constraints

This design assumes top ups and withdrawals reuse the payment system's external gateway integration, idempotency keys, and saga pattern directly rather than reinventing them, and focuses instead on what is genuinely new here: internal wallet to wallet transfers and the concurrency control that keeps them safe. Every wallet tracks both an actual balance and a held amount, and a transfer is only permitted against the available balance, actual minus held, covered in section 7. Optimistic concurrency control, not a pessimistic lock per wallet, is assumed as the default concurrency strategy, revisited as a trade-off in section 24.

---

## 6. Capacity Estimation

A digital wallet platform at real scale might hold hundreds of millions of active wallets, with tens of thousands of peer to peer transfers per second at peak. Only a small fraction of wallets ever see genuinely concurrent transfer attempts at the same instant, since most individual wallets are touched by, at most, one transaction at a time, which is exactly what makes optimistic concurrency control, rather than a pessimistic lock on every wallet, the right default. An internal transfer, never leaving the platform, completes in tens of milliseconds, dramatically faster than a payment routed through an external gateway.

![Hundreds of millions of active wallets, tens of thousands of peer to peer transfers per second at peak, genuine concurrency affecting only a small fraction of wallets, and internal transfers completing far faster than external gateway payments](../images/design-digital-wallet/1785207935228-612877530.png)

---

## 7. High-Level Architecture

A transfer request goes to the wallet service, which reads the sending wallet's balance and version, computes the new balance, and commits it with a compare-and-swap write, crediting the receiving wallet and recording the transfer in an internal ledger, all without ever touching an external gateway. Top ups and withdrawals branch off through the same external payment gateway integration the payment system design already covers. A separate hold service can reserve funds against a wallet's available balance ahead of a pending operation.

![Wallet to wallet transfers flow entirely through the internal wallet service and versioned balance store, while top ups and withdrawals branch off through the external payment gateway, with a hold service able to reserve funds against a wallet's available balance](../images/design-digital-wallet/1785207941717-661470735.png)

### 7.1 Available Versus Actual Balance

A wallet's actual balance is its true, settled amount. Its available balance is the actual balance minus anything currently held, reserved for a pending operation. Every transfer is checked against the available balance, not the actual one, so that funds already earmarked for something else can never also be spent by a second, unrelated transfer.

![A wallet's actual balance minus its currently held amount equals its available balance, and a transfer is only permitted if the available balance, not the actual balance alone, covers it](../images/design-digital-wallet/1785207949072-177983505.png)

### 7.2 Optimistic Concurrency Control

Rather than locking a wallet for the duration of every transfer, the wallet service reads its current balance together with a version number, computes the transfer's effect, and commits only if that version is still unchanged at write time. If another operation committed first and changed the version in between, the commit is rejected, and the transfer safely retries against freshly read state.

![A transfer reads a wallet's balance and version, computes the new balance, and commits only if the version is still unchanged, otherwise discarding the attempt and retrying against fresh state](../images/design-digital-wallet/1785207957660-75525357.png)

### 7.3 Internal Transfers Versus External Movement

A wallet to wallet transfer is a single atomic local operation, since both wallets already live inside this same platform. A top up or withdrawal, crossing to an outside bank or card, is a fundamentally different kind of operation, reusing the payment system's gateway integration and saga pattern rather than this design's own internal transfer path.

![A wallet to wallet transfer is one atomic local transaction with no external gateway involved, while a top up or withdrawal reuses the payment system's external gateway and saga pattern](../images/design-digital-wallet/1785207968416-144747594.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Wallet API | Accepts transfer, top up, and withdrawal requests | A single entry point for every kind of wallet operation | Scales horizontally, stateless |
| Wallet Service | Executes transfers via optimistic concurrency control, coordinates holds | This is where the core no-overdraft guarantee is actually enforced | Scales with transfer volume, partitioned by wallet id |
| Versioned Wallet Store | Durably holds each wallet's actual balance, held amount, and version number | The authoritative record a transfer's compare-and-swap reads and writes against | Partitioned by wallet id, strongly consistent per wallet |
| Hold Service | Reserves and releases funds against a wallet's available balance for pending operations | Prevents a pending operation's funds from also being spent by an unrelated transfer | Scales with pending-operation volume, tied to the wallet store |
| Transfer Ledger | Durable, append-only record of every completed transfer | Needed for auditability and dispute resolution, same role as the payment system's ledger | Partitioned by wallet id, append only |
| Payment Gateway Integration | Handles top ups and withdrawals through an external bank or card, reusing the payment system's saga pattern | External money movement needs the same idempotency and compensation guarantees already solved there | Shared infrastructure with the payment system design |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /wallets/:walletId/transfer | POST | Transfer an amount from this wallet to another wallet on the platform |
| /wallets/:walletId/balance | GET | Fetch this wallet's actual and available balance |
| /wallets/:walletId/topup | POST | Fund this wallet from an external bank account or card |
| /wallets/:walletId/withdraw | POST | Withdraw funds from this wallet to an external bank account |

Balance is deliberately returned as two numbers, actual and available, rather than one, so a client can distinguish genuine funds from funds temporarily tied up in a pending hold.

---

## 10. Database Design

![Wallet, tracking its balance, held amount, and version number, and Transfer, recording every completed movement between two wallets](../images/design-digital-wallet/1785396016277-239883017.png)

The version column on Wallet is not incidental metadata, it is the entire mechanism the compare-and-swap concurrency control in section 7.2 depends on, every single balance-changing write must check and increment it as part of the same atomic operation.

---

## 11. Data Modeling Decisions

Balances are stored as integer minor units, exactly like the payment system's ledger, to avoid floating-point rounding errors. Held amounts live on the wallet row itself rather than as a separate table, since a transfer's available-balance check needs to read both the balance and the held amount together, atomically, as part of the same version-checked read.

---

## 12. High-Level Data Flow

### 12.1 Transfer Flow

![A transfer reads the sending wallet's balance and version, commits a compare-and-swap debit, and credits the receiving wallet](../images/design-digital-wallet/1785209238519-552463861.png)

### 12.2 Concurrency Retry Flow

![A transfer's compare-and-swap attempt is rejected because a concurrent operation already changed the wallet's version, so it re-reads fresh state and retries, succeeding on the second attempt](../images/design-digital-wallet/1785209248091-913205132.png)

---

## 13. Detailed Workflows

The happy path is the transfer flow above, a version-checked read, a successful compare-and-swap debit, and a credit to the other side. The workflow worth walking through separately is the concurrency retry flow, where some other operation, another transfer, a top up, anything touching that same wallet, commits in the narrow window between this transfer's read and its own commit attempt. Rather than either overwriting that concurrent change or blocking behind a lock, the transfer's compare-and-swap simply fails, and the wallet service transparently retries against freshly read state, which is what lets the design avoid a pessimistic lock on every single wallet while still never risking an overdraft.

---

## 14. Caching Strategy

![A balance check for casual display purposes can be served from a brief cache; any actual transfer decision always reads the authoritative, versioned balance directly, never the cache](../images/design-digital-wallet/1785208022219-709902002.png)

This is a deliberately narrow use of caching, a slightly stale balance shown on a dashboard is a harmless cosmetic issue, but ever deciding whether to allow a transfer based on stale, cached data would directly risk the overdraft guarantee this entire design exists to uphold.

---

## 15. Message Queues & Async Processing

![A top up request is queued for external gateway confirmation, and a worker pool credits the wallet only once that confirmation actually arrives](../images/design-digital-wallet/1785208033649-957608535.png)

Wallet to wallet transfers, being purely internal, do not need this queue at all, they commit synchronously; only the external-facing top up and withdrawal paths need to tolerate the gateway's own asynchronous confirmation timing, exactly as in the payment system design.

---

## 16. Load Balancing Strategy

![A transfer is routed to a wallet store partition by hashing the wallet id, so every operation touching one wallet is always handled by the same partition](../images/design-digital-wallet/1785208046421-288600400.png)

This keeps a wallet's version-checked reads and compare-and-swap writes strictly local to one partition, avoiding any need for cross-partition coordination on what is otherwise a very hot, latency-sensitive write path.

---

## 17. Scaling Strategy

![A rising compare-and-swap retry rate or transfer latency triggers adding more wallet partitions to spread hot wallets across a wider set of shards](../images/design-digital-wallet/1785208055557-497604416.png)

Because most wallets see little to no genuine concurrency, scaling out mostly means spreading total wallet count across more partitions rather than solving contention on any single wallet, the rare exception being a small number of unusually active wallets, revisited in section 23.

---

## 18. Database Scaling

The wallet store is partitioned by wallet id and replicated for durability, since a lost balance is exactly as unacceptable here as a lost ledger entry was in the payment system design. The transfer ledger scales as an append-only, partitioned log, read far less often than it is written, mostly for audits and disputes rather than live traffic.

---

## 19. Consistency & Availability

![A wallet's actual and available balance stay strongly consistent, every transfer a real atomic compare-and-swap; a balance shown on a dashboard is allowed a brief cache lag, but never for an actual transfer decision](../images/design-digital-wallet/1785208068409-868936603.png)

This is a narrower, more absolute consistency requirement than most of this project's prior designs, there is no acceptable approximate mode for the balance a transfer decision is actually made against, only for how quickly a client's display happens to reflect the very latest number.

---

## 20. Reliability & Fault Tolerance

![A version mismatch caused by a genuinely concurrent update is correctly detected by the compare-and-swap check, and the transfer retries against fresh state rather than silently overwriting the concurrent change](../images/design-digital-wallet/1785208079886-973730329.png)

This retry loop is the entire reliability story for concurrent transfers, it guarantees a transfer either commits correctly against the true current state or is safely retried, with no in-between state where a stale read is allowed to overwrite a more recent, already-committed change.

---

## 21. Security Considerations

![A withdrawal or pending transfer places a hold on its funds first, reserving them so a second, unrelated transfer cannot also spend the same money before the first operation completes](../images/design-digital-wallet/1785208087605-519066251.png)

Holds are this design's defining security-adjacent concern, distinct from the payment system's card tokenization, without them, a user could initiate a withdrawal and, in the narrow window before it settles, also send that same money away in an internal transfer, spending it twice from two different operations that each individually looked valid.

---

## 22. Monitoring & Observability

Compare-and-swap retry rate, per wallet and in aggregate, is the clearest signal of genuine concurrency contention, a wallet retrying constantly is worth investigating even though the retries themselves are handled correctly. Hold age is tracked too, since a hold that is placed but never released, due to a bug or an abandoned operation, permanently locks funds unavailable for no legitimate reason.

---

## 23. Bottlenecks & Single Points of Failure

![One extremely active wallet suffering high compare-and-swap retry contention, top up confirmations backing up behind a slow external gateway, and a hold that is never released permanently locking funds unavailable](../images/design-digital-wallet/1785208093234-117438310.png)

The first of these, a genuinely hot wallet, such as a merchant account receiving payouts from thousands of transfers at once, is the one real case where optimistic concurrency's retry-under-contention cost starts to matter, and is exactly the scenario the trade-offs section weighs against a pessimistic lock.

---

## 24. Trade-Offs

| Approach | Cost when uncontended | Behavior under heavy contention | Where it breaks down |
|---|---|---|---|
| Optimistic concurrency control, compare-and-swap | Very low, no lock held at all | Retries increase, but correctness holds | A small number of extremely hot wallets see high retry overhead |
| Pessimistic per-wallet locking | Slightly higher, always acquires a lock | Serializes all activity on that wallet, no wasted retries | Ordinary, low-contention wallets pay lock overhead they never actually needed |
| No concurrency control at all | Lowest | Not applicable | A genuine race condition can allow an overdraft, unacceptable given the core requirement |

> Optimistic concurrency control is the right default specifically because most wallets are touched by one operation at a time, paying a real lock's overhead on every single transfer to guard against a race that almost never happens is the wrong trade for the common case, even though a small number of hot wallets do pay a real retry cost under it.

---

## 25. Cost Optimization

Optimistic concurrency control itself is the largest cost optimization in this design, avoiding a lock acquisition on the overwhelming majority of transfers that never actually contend with anything. Keeping wallet to wallet transfers entirely internal, with no external gateway round trip, avoids that cost for the majority of this platform's transaction volume entirely.

---

## 26. Edge Cases

- Two transfers attempt to debit the same wallet at nearly the same instant, correctly resolved as one commits and the other retries against fresh state, with no overdraft possible.
- A transfer is attempted against a wallet with enough actual balance but not enough available balance due to an active hold, correctly denied.
- A withdrawal's hold is never released due to an abandoned operation, correctly surfaced by hold-age monitoring rather than silently locking funds forever.
- A top up's external gateway confirmation is delayed, correctly leaving the wallet uncredited until confirmation actually arrives, rather than crediting optimistically and risking a later reversal.

---

## 27. Production Considerations

A change to the compare-and-swap retry logic needs careful testing under simulated concurrent load, not just the single-threaded happy path, since a subtle bug here risks either a false overdraft rejection or, far worse, an actual overdraft slipping through. Hold logic changes deserve the same caution, since a bug that fails to release a hold, or releases one too early, directly causes either permanently stuck funds or a genuine double-spend.

---

## 28. Future Improvements

Multi-currency wallets, with real-time conversion for cross-currency transfers, would extend this design well beyond a single-currency balance model. Scheduled or recurring transfers, building on the same underlying transfer mechanism, would let this system support subscriptions and automated payments on top of ad hoc peer to peer transfers.

---

## 29. Follow-Up Questions

- How would you detect a wallet that has become a genuine concurrency hotspot, and what would you do differently for it?
- How would you design hold expiration so an abandoned pending operation cannot permanently lock funds?
- How would you extend this design to support multi-currency wallets and cross-currency transfers?

---

## 30. Final Architecture Diagram

![The complete system: wallet to wallet transfers flow through the internal wallet service using optimistic concurrency control against a versioned balance store, while top ups and withdrawals branch through the external payment gateway, with a hold service protecting funds tied up in pending operations, all watched by monitoring](../images/design-digital-wallet/1785208100347-824993330.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of optimistic concurrency control with a version-checked compare-and-swap, an available-versus-actual balance model with holds, exactly as you would actually copy, compile and run it, demonstrating a transfer correctly denied when held funds make the available balance insufficient, and a transfer that hits a genuine version conflict correctly retrying and succeeding on its second attempt.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        WalletService walletService = new WalletService();
        walletService.createWallet("wallet-A", 1000);
        walletService.createWallet("wallet-B", 500);

        // A normal transfer with no contention and no holds in the way.
        TransferResult first = walletService.transfer("wallet-A", "wallet-B", 300);
        System.out.println("Transfer 1: " + first.status + ", attempts=" + first.attemptsUsed);
        System.out.println("  wallet-A balance=" + walletService.actualBalance("wallet-A") + " available=" + walletService.availableBalance("wallet-A"));
        System.out.println("  wallet-B balance=" + walletService.actualBalance("wallet-B"));

        // Place a hold on wallet-A, e.g. for a pending withdrawal, reducing its available balance.
        walletService.placeHold("wallet-A", 500);
        System.out.println("After a 500 hold, wallet-A available balance=" + walletService.availableBalance("wallet-A") + " (actual balance is still " + walletService.actualBalance("wallet-A") + ")");

        // This transfer should be denied: available balance (200) is less than the requested 300,
        // even though the actual balance (700) alone would be enough.
        TransferResult second = walletService.transfer("wallet-A", "wallet-B", 300);
        System.out.println("Transfer 2 (should be denied): " + second.status);

        // Release the hold, restoring wallet-A's available balance.
        walletService.releaseHold("wallet-A", 500);
        System.out.println("After releasing the hold, wallet-A available balance=" + walletService.availableBalance("wallet-A"));

        // Simulate a genuinely concurrent update landing between this transfer's read and its
        // own compare-and-swap commit attempt, e.g. a top up processed by another thread.
        walletService.debugInjectConcurrentUpdateOnce("wallet-A", 100);
        TransferResult third = walletService.transfer("wallet-A", "wallet-B", 300);
        System.out.println("Transfer 3 (hits one simulated version conflict, then retries): " + third.status + ", attempts=" + third.attemptsUsed);
        System.out.println("  wallet-A final balance=" + walletService.actualBalance("wallet-A"));
        System.out.println("  wallet-B final balance=" + walletService.actualBalance("wallet-B"));
    }
}

// The outcome of a transfer attempt, including how many compare-and-swap
// attempts it took to commit, to make the retry behavior visible.
class TransferResult {
    String status;
    int attemptsUsed;

    TransferResult(String status, int attemptsUsed) {
        this.status = status;
        this.attemptsUsed = attemptsUsed;
    }
}

// One wallet's durable state: its actual balance, any amount currently held
// for a pending operation, and a version number used for optimistic concurrency.
class Wallet {
    long balance;      // the true, settled balance
    long held;          // funds reserved for a pending operation, not spendable
    int version;          // incremented on every committed balance-changing write

    Wallet(long balance) {
        this.balance = balance;
        this.held = 0;
        this.version = 0;
    }
}

// Manages wallets with optimistic concurrency control: every balance-changing
// write reads a version number and commits only if it is still unchanged,
// retrying against fresh state whenever a concurrent update wins the race.
class WalletService {
    private final Map<String, Wallet> wallets = new HashMap<>();
    private String pendingRaceWalletId = null; // one-shot hook, armed by debugInjectConcurrentUpdateOnce
    private long pendingRaceAmount = 0;

    void createWallet(String walletId, long initialBalance) {
        wallets.put(walletId, new Wallet(initialBalance));
    }

    long actualBalance(String walletId) {
        return wallets.get(walletId).balance;
    }

    // Available balance is what a transfer is actually checked against, never
    // the actual balance alone, so held funds can never be double spent.
    long availableBalance(String walletId) {
        Wallet wallet = wallets.get(walletId);
        return wallet.balance - wallet.held;
    }

    void placeHold(String walletId, long amount) {
        wallets.get(walletId).held += amount; // reserve funds, reducing available balance without touching actual balance
    }

    void releaseHold(String walletId, long amount) {
        wallets.get(walletId).held -= amount; // release the reservation, restoring available balance
    }

    // Arms a one-time simulated concurrent update, purely to deterministically
    // demonstrate the compare-and-swap retry path in this single-threaded demo;
    // in production this same conflict would arise naturally from real concurrent requests.
    void debugInjectConcurrentUpdateOnce(String walletId, long simulatedConcurrentTopUp) {
        this.pendingRaceWalletId = walletId;
        this.pendingRaceAmount = simulatedConcurrentTopUp;
    }

    // Transfers amount from fromWalletId to toWalletId using optimistic concurrency
    // control: reads balance and version, then commits only if the version is
    // still unchanged, retrying with fresh state on a version mismatch.
    TransferResult transfer(String fromWalletId, String toWalletId, long amount) {
        int attempts = 0;
        while (true) {
            attempts++;
            Wallet from = wallets.get(fromWalletId);
            int seenVersion = from.version;                          // the version this attempt is based on
            long available = from.balance - from.held;                  // available balance at the moment of this read

            if (available < amount) {
                return new TransferResult("DENIED_INSUFFICIENT_AVAILABLE_BALANCE", attempts);
            }

            // Deterministically simulate a concurrent update landing between this
            // read and this attempt's own commit, exactly once, if armed.
            if (fromWalletId.equals(pendingRaceWalletId)) {
                from.balance += pendingRaceAmount; // some other operation's change, already committed
                from.version += 1;                    // its own version bump
                pendingRaceWalletId = null;             // fire only once
            }

            boolean committed = compareAndSwapDebit(fromWalletId, seenVersion, amount);
            if (committed) {
                creditWallet(toWalletId, amount);
                return new TransferResult("SUCCESS", attempts);
            }
            // Version mismatch: someone else committed first. Loop and retry with fresh state.
        }
    }

    private boolean compareAndSwapDebit(String walletId, int expectedVersion, long amount) {
        Wallet wallet = wallets.get(walletId);
        if (wallet.version != expectedVersion) {
            return false; // the version changed since this attempt's read; reject, caller will retry
        }
        wallet.balance -= amount; // commit the debit
        wallet.version++;           // advance the version so any other concurrent attempt now correctly fails
        return true;
    }

    private void creditWallet(String walletId, long amount) {
        Wallet wallet = wallets.get(walletId);
        wallet.balance += amount;
        wallet.version++;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>

// The outcome of a transfer attempt, including how many compare-and-swap
// attempts it took to commit, to make the retry behavior visible.
struct TransferResult {
    std::string status;
    int attemptsUsed;
};

// One wallet's durable state: its actual balance, any amount currently held
// for a pending operation, and a version number used for optimistic concurrency.
struct Wallet {
    long long balance;   // the true, settled balance
    long long held = 0;      // funds reserved for a pending operation, not spendable
    int version = 0;            // incremented on every committed balance-changing write

    explicit Wallet(long long balance) : balance(balance) {}
};

// Manages wallets with optimistic concurrency control: every balance-changing
// write reads a version number and commits only if it is still unchanged,
// retrying against fresh state whenever a concurrent update wins the race.
class WalletService {
public:
    void createWallet(const std::string& walletId, long long initialBalance) {
        wallets_.emplace(walletId, Wallet(initialBalance));
    }

    long long actualBalance(const std::string& walletId) { return wallets_.at(walletId).balance; }

    // Available balance is what a transfer is actually checked against, never
    // the actual balance alone, so held funds can never be double spent.
    long long availableBalance(const std::string& walletId) {
        Wallet& wallet = wallets_.at(walletId);
        return wallet.balance - wallet.held;
    }

    void placeHold(const std::string& walletId, long long amount) { wallets_.at(walletId).held += amount; }
    void releaseHold(const std::string& walletId, long long amount) { wallets_.at(walletId).held -= amount; }

    // Arms a one-time simulated concurrent update, purely to deterministically
    // demonstrate the compare-and-swap retry path in this single-threaded demo;
    // in production this same conflict would arise naturally from real concurrent requests.
    void debugInjectConcurrentUpdateOnce(const std::string& walletId, long long simulatedConcurrentTopUp) {
        pendingRaceWalletId_ = walletId;
        pendingRaceAmount_ = simulatedConcurrentTopUp;
        hasPendingRace_ = true;
    }

    // Transfers amount from fromWalletId to toWalletId using optimistic concurrency
    // control: reads balance and version, then commits only if the version is
    // still unchanged, retrying with fresh state on a version mismatch.
    TransferResult transfer(const std::string& fromWalletId, const std::string& toWalletId, long long amount) {
        int attempts = 0;
        while (true) {
            attempts++;
            Wallet& from = wallets_.at(fromWalletId);
            int seenVersion = from.version;                          // the version this attempt is based on
            long long available = from.balance - from.held;             // available balance at the moment of this read

            if (available < amount) {
                return { "DENIED_INSUFFICIENT_AVAILABLE_BALANCE", attempts };
            }

            // Deterministically simulate a concurrent update landing between this
            // read and this attempt's own commit, exactly once, if armed.
            if (hasPendingRace_ && fromWalletId == pendingRaceWalletId_) {
                from.balance += pendingRaceAmount_;   // some other operation's change, already committed
                from.version += 1;                       // its own version bump
                hasPendingRace_ = false;                     // fire only once
            }

            bool committed = compareAndSwapDebit(fromWalletId, seenVersion, amount);
            if (committed) {
                creditWallet(toWalletId, amount);
                return { "SUCCESS", attempts };
            }
            // Version mismatch: someone else committed first. Loop and retry with fresh state.
        }
    }

private:
    bool compareAndSwapDebit(const std::string& walletId, int expectedVersion, long long amount) {
        Wallet& wallet = wallets_.at(walletId);
        if (wallet.version != expectedVersion) {
            return false;   // the version changed since this attempt's read; reject, caller will retry
        }
        wallet.balance -= amount;   // commit the debit
        wallet.version++;              // advance the version so any other concurrent attempt now correctly fails
        return true;
    }

    void creditWallet(const std::string& walletId, long long amount) {
        Wallet& wallet = wallets_.at(walletId);
        wallet.balance += amount;
        wallet.version++;
    }

    std::map<std::string, Wallet> wallets_;
    std::string pendingRaceWalletId_;   // one-shot hook, armed by debugInjectConcurrentUpdateOnce
    long long pendingRaceAmount_ = 0;
    bool hasPendingRace_ = false;
};

int main() {
    WalletService walletService;
    walletService.createWallet("wallet-A", 1000);
    walletService.createWallet("wallet-B", 500);

    // A normal transfer with no contention and no holds in the way.
    TransferResult first = walletService.transfer("wallet-A", "wallet-B", 300);
    std::cout << "Transfer 1: " << first.status << ", attempts=" << first.attemptsUsed << "\n";
    std::cout << "  wallet-A balance=" << walletService.actualBalance("wallet-A") << " available=" << walletService.availableBalance("wallet-A") << "\n";
    std::cout << "  wallet-B balance=" << walletService.actualBalance("wallet-B") << "\n";

    // Place a hold on wallet-A, e.g. for a pending withdrawal, reducing its available balance.
    walletService.placeHold("wallet-A", 500);
    std::cout << "After a 500 hold, wallet-A available balance=" << walletService.availableBalance("wallet-A")
              << " (actual balance is still " << walletService.actualBalance("wallet-A") << ")\n";

    // This transfer should be denied: available balance (200) is less than the requested 300,
    // even though the actual balance (700) alone would be enough.
    TransferResult second = walletService.transfer("wallet-A", "wallet-B", 300);
    std::cout << "Transfer 2 (should be denied): " << second.status << "\n";

    // Release the hold, restoring wallet-A's available balance.
    walletService.releaseHold("wallet-A", 500);
    std::cout << "After releasing the hold, wallet-A available balance=" << walletService.availableBalance("wallet-A") << "\n";

    // Simulate a genuinely concurrent update landing between this transfer's read and its
    // own compare-and-swap commit attempt, e.g. a top up processed by another thread.
    walletService.debugInjectConcurrentUpdateOnce("wallet-A", 100);
    TransferResult third = walletService.transfer("wallet-A", "wallet-B", 300);
    std::cout << "Transfer 3 (hits one simulated version conflict, then retries): " << third.status << ", attempts=" << third.attemptsUsed << "\n";
    std::cout << "  wallet-A final balance=" << walletService.actualBalance("wallet-A") << "\n";
    std::cout << "  wallet-B final balance=" << walletService.actualBalance("wallet-B") << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, Optional


# The outcome of a transfer attempt, including how many compare-and-swap
# attempts it took to commit, to make the retry behavior visible.
class TransferResult:
    def __init__(self, status: str, attempts_used: int):
        self.status = status
        self.attempts_used = attempts_used


# One wallet's durable state: its actual balance, any amount currently held
# for a pending operation, and a version number used for optimistic concurrency.
class Wallet:
    def __init__(self, balance: int):
        self.balance = balance   # the true, settled balance
        self.held = 0               # funds reserved for a pending operation, not spendable
        self.version = 0              # incremented on every committed balance-changing write


# Manages wallets with optimistic concurrency control: every balance-changing
# write reads a version number and commits only if it is still unchanged,
# retrying against fresh state whenever a concurrent update wins the race.
class WalletService:
    def __init__(self):
        self._wallets: Dict[str, Wallet] = {}
        self._pending_race_wallet_id: Optional[str] = None   # one-shot hook, armed by debug_inject_concurrent_update_once
        self._pending_race_amount = 0

    def create_wallet(self, wallet_id: str, initial_balance: int) -> None:
        self._wallets[wallet_id] = Wallet(initial_balance)

    def actual_balance(self, wallet_id: str) -> int:
        return self._wallets[wallet_id].balance

    # Available balance is what a transfer is actually checked against, never
    # the actual balance alone, so held funds can never be double spent.
    def available_balance(self, wallet_id: str) -> int:
        wallet = self._wallets[wallet_id]
        return wallet.balance - wallet.held

    def place_hold(self, wallet_id: str, amount: int) -> None:
        self._wallets[wallet_id].held += amount   # reserve funds, reducing available balance without touching actual balance

    def release_hold(self, wallet_id: str, amount: int) -> None:
        self._wallets[wallet_id].held -= amount   # release the reservation, restoring available balance

    # Arms a one-time simulated concurrent update, purely to deterministically
    # demonstrate the compare-and-swap retry path in this single-threaded demo;
    # in production this same conflict would arise naturally from real concurrent requests.
    def debug_inject_concurrent_update_once(self, wallet_id: str, simulated_concurrent_top_up: int) -> None:
        self._pending_race_wallet_id = wallet_id
        self._pending_race_amount = simulated_concurrent_top_up

    # Transfers amount from from_wallet_id to to_wallet_id using optimistic concurrency
    # control: reads balance and version, then commits only if the version is
    # still unchanged, retrying with fresh state on a version mismatch.
    def transfer(self, from_wallet_id: str, to_wallet_id: str, amount: int) -> TransferResult:
        attempts = 0
        while True:
            attempts += 1
            from_wallet = self._wallets[from_wallet_id]
            seen_version = from_wallet.version                              # the version this attempt is based on
            available = from_wallet.balance - from_wallet.held                 # available balance at the moment of this read

            if available < amount:
                return TransferResult("DENIED_INSUFFICIENT_AVAILABLE_BALANCE", attempts)

            # Deterministically simulate a concurrent update landing between this
            # read and this attempt's own commit, exactly once, if armed.
            if from_wallet_id == self._pending_race_wallet_id:
                from_wallet.balance += self._pending_race_amount   # some other operation's change, already committed
                from_wallet.version += 1                              # its own version bump
                self._pending_race_wallet_id = None                     # fire only once

            committed = self._compare_and_swap_debit(from_wallet_id, seen_version, amount)
            if committed:
                self._credit_wallet(to_wallet_id, amount)
                return TransferResult("SUCCESS", attempts)
            # Version mismatch: someone else committed first. Loop and retry with fresh state.

    def _compare_and_swap_debit(self, wallet_id: str, expected_version: int, amount: int) -> bool:
        wallet = self._wallets[wallet_id]
        if wallet.version != expected_version:
            return False   # the version changed since this attempt's read; reject, caller will retry
        wallet.balance -= amount   # commit the debit
        wallet.version += 1           # advance the version so any other concurrent attempt now correctly fails
        return True

    def _credit_wallet(self, wallet_id: str, amount: int) -> None:
        wallet = self._wallets[wallet_id]
        wallet.balance += amount
        wallet.version += 1


if __name__ == "__main__":
    wallet_service = WalletService()
    wallet_service.create_wallet("wallet-A", 1000)
    wallet_service.create_wallet("wallet-B", 500)

    # A normal transfer with no contention and no holds in the way.
    first = wallet_service.transfer("wallet-A", "wallet-B", 300)
    print(f"Transfer 1: {first.status}, attempts={first.attempts_used}")
    print(f"  wallet-A balance={wallet_service.actual_balance('wallet-A')} available={wallet_service.available_balance('wallet-A')}")
    print(f"  wallet-B balance={wallet_service.actual_balance('wallet-B')}")

    # Place a hold on wallet-A, e.g. for a pending withdrawal, reducing its available balance.
    wallet_service.place_hold("wallet-A", 500)
    print(f"After a 500 hold, wallet-A available balance={wallet_service.available_balance('wallet-A')} (actual balance is still {wallet_service.actual_balance('wallet-A')})")

    # This transfer should be denied: available balance (200) is less than the requested 300,
    # even though the actual balance (700) alone would be enough.
    second = wallet_service.transfer("wallet-A", "wallet-B", 300)
    print(f"Transfer 2 (should be denied): {second.status}")

    # Release the hold, restoring wallet-A's available balance.
    wallet_service.release_hold("wallet-A", 500)
    print(f"After releasing the hold, wallet-A available balance={wallet_service.available_balance('wallet-A')}")

    # Simulate a genuinely concurrent update landing between this transfer's read and its
    # own compare-and-swap commit attempt, e.g. a top up processed by another thread.
    wallet_service.debug_inject_concurrent_update_once("wallet-A", 100)
    third = wallet_service.transfer("wallet-A", "wallet-B", 300)
    print(f"Transfer 3 (hits one simulated version conflict, then retries): {third.status}, attempts={third.attempts_used}")
    print(f"  wallet-A final balance={wallet_service.actual_balance('wallet-A')}")
    print(f"  wallet-B final balance={wallet_service.actual_balance('wallet-B')}")

```

---

## Deliverables Recap

- Architecture: internal wallet to wallet transfers via optimistic concurrency control against a versioned balance store, with top ups and withdrawals branching through the payment system's external gateway integration.
- Capacity: hundreds of millions of active wallets, tens of thousands of peer to peer transfers per second at peak, with genuine concurrency affecting only a small fraction of wallets.
- The core techniques: an available-versus-actual balance model with holds, and optimistic concurrency control with a compare-and-swap retry loop, both worked through with a real, verified implementation.
- Database: a versioned, wallet-id-partitioned balance store as the strongly consistent source of truth, alongside an append-only transfer ledger for auditability.
- End-to-end workflows: a normal transfer and a version-conflict retry, both traced as sequence diagrams.
- Consistency: strongly consistent actual and available balances for every real transfer decision, with only display-layer caching allowed any lag at all.
- Trade-offs: optimistic concurrency control versus pessimistic per-wallet locking versus no concurrency control at all, compared directly on uncontended cost, behavior under contention, and where each breaks down.
