# Design Stock Exchange

*High Level Design Interview Practice › Payment & Financial Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Zerodha, Robinhood, Goldman Sachs · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-stock-exchange

## 1. Problem Statement

Design a stock exchange, the system that accepts buy and sell orders for a set of tradable symbols and matches them against each other fairly, at extremely low latency, to produce trades. This category's two prior problems both centered on a ledger, a durable record of money that already knows exactly where every unit belongs. This problem is different in kind: the hard part is not recording a known outcome, it is deciding the outcome itself, which two orders trade, at what price, in what order, fairly and deterministically, all while under a latency budget measured in microseconds rather than seconds.The technique that makes fair, low-latency matching possible is price-time priority over an in-memory order book, the best price always trades first, and among orders at an equal price, whoever arrived first trades first, combined with a durable write-ahead log that lets a crashed matching engine deterministically rebuild its exact in-memory state.

---

## 2. Functional Requirements

A trader should be able to submit a buy or sell order for a given symbol, at a given price and quantity. Orders should match against the resting order book using strict price-time priority, the best available price trades first, and ties at the same price are resolved by arrival order. A partially filled order should keep its place in the book for its remaining quantity. Every resulting trade should be published to a market data feed visible to subscribed participants.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the combination of the first two is what makes this problem genuinely hard.

![Strict price-time fairness, extremely low latency matching, no order ever lost, market integrity, and transparent market data](../images/design-stock-exchange/1785229679015-51582756.png)

Strict price-time fairness means the best price always trades first, and among orders at an equal price, whoever arrived first is guaranteed to trade first, with zero exceptions, this is the entire basis of trader trust in the exchange. Extremely low latency matching means a single match decision has to complete in microseconds to low single-digit milliseconds, since traders compete on exactly this timing. No order lost means a crash can never silently drop or duplicate an order that was already accepted, a much harder bar than most systems in this project, since a lost order here is a direct, disputable financial harm. Market integrity means the matching logic itself must resist deliberate manipulation, not just be technically bug-free. And transparent market data means every participant sees the same order book depth and trade prints, differing only by ordinary network delay.

---

## 4. Clarifying Questions

- Should this design support only limit orders, or also market orders and other order types?
- Is clearing and settlement, the actual post-trade transfer of money and securities, in scope, or handled by a separate downstream system?
- How many distinct symbols need to be supported concurrently, and what is the expected peak order rate per symbol?
- Should the design include any order-level risk checks, such as a maximum position limit, before an order reaches the matching engine?
- Is market manipulation detection, such as spoofing or wash trading, in scope for this design?

---

## 5. Assumptions & Constraints

This design focuses on limit orders, an order that only trades at its specified price or better, since that already captures the core matching problem; market orders are a straightforward variant covered briefly in section 28. Clearing and settlement, the actual transfer of money and securities after a trade, is assumed to be a separate downstream system this design hands trades off to, not something this design implements itself. Each symbol is assumed to be matched by exactly one dedicated, single-threaded matching engine instance, covered in depth in section 7.3, since this is the constraint the whole architecture is built around.

---

## 6. Capacity Estimation

A real exchange might see hundreds of thousands of orders per second across all symbols combined, spread across thousands of distinct tradable symbols, each handled independently by its own matching engine. A single match decision needs to complete in microseconds to low single-digit milliseconds, an extraordinarily tight budget compared to almost every other design in this project. Every trade also fans out to potentially thousands of subscribed market data consumers, traders, algorithmic trading systems, and data vendors all watching the same feed simultaneously.

![Hundreds of thousands of orders per second across all symbols, microsecond to low-single-digit-millisecond match latency, thousands of independently matched symbols, and trade fan-out to potentially thousands of market data subscribers](../images/design-stock-exchange/1785229680569-961576891.png)

---

## 7. High-Level Architecture

An order enters through the order gateway and is handed to a sequencer, which assigns it a strict position in its own symbol's order stream and durably logs it before anything else happens. The order then reaches that symbol's dedicated matching engine, an in-memory order book that attempts to match it against resting orders using price-time priority, publishing any resulting trade to a trade publisher, which feeds both the market data feed and downstream clearing and settlement.

![An order is sequenced and durably logged before reaching its symbol's dedicated in-memory matching engine, whose trades are published to both the market data feed and downstream clearing and settlement](../images/design-stock-exchange/1785229682247-507420001.png)

### 7.1 The Order Book

Each symbol's order book holds two sides, bids, buy orders sorted with the highest price first, and asks, sell orders sorted with the lowest price first. Within each individual price level, orders are held in a first-in-first-out queue, since arrival order is exactly what breaks a tie between two orders at the same price.

![Bids are sorted highest price first and asks lowest price first, with each individual price level holding its own first-in-first-out queue of orders](../images/design-stock-exchange/1785229683831-773611748.png)

### 7.2 Price-Time Priority Matching

An incoming order is matched against the best available price on the opposite side of the book first. If several resting orders share that same best price, whichever one arrived earliest matches first, and a partial fill keeps the remaining quantity of an order in its same queue position rather than moving it to the back.

![An incoming order matches the best opposite price first, and among ties at that price, the earliest-arrived order matches first, with a partial fill keeping its remaining quantity in place](../images/design-stock-exchange/1785396016276-199591504.png)

### 7.3 One Matching Engine Per Symbol

Exactly one matching engine instance owns each symbol, and it processes that symbol's orders strictly one at a time, in arrival order. This is not an implementation convenience, it is a structural requirement, splitting one symbol's order book across multiple concurrent matching threads would make the exact price-time priority guarantee itself impossible to uphold consistently.

![Exactly one matching engine instance owns each symbol and processes its orders strictly sequentially, since splitting one symbol's book across multiple threads would break price-time priority itself](../images/design-stock-exchange/1785396015193-463373262.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Order Gateway | Accepts incoming orders and routes them by symbol | A single, validated entry point for all order submissions | Scales horizontally, stateless |
| Sequencer | Assigns each order a strict position in its symbol's stream and logs it durably first | Establishes the exact, authoritative order that price-time priority depends on | Partitioned by symbol, one logical sequence per symbol |
| Write-Ahead Log | Durably and sequentially records every order before it is matched | Lets a crashed matching engine deterministically rebuild its exact prior state | Partitioned by symbol, append only |
| Matching Engine | The single, in-memory, per-symbol order book and matching algorithm | This is where price-time priority is actually enforced, order by order | One dedicated instance per symbol, never parallelized within one symbol |
| Trade Publisher | Publishes every completed trade to the market data feed and to clearing | Decouples the matching engine itself from everything downstream of a trade | Scales with trade volume, fans out independently of matching |
| Market Data Feed | Broadcasts order book depth and trade prints to subscribers | Every participant needs the same transparent view of the market | Scales by fan-out, read-only from the matching engine's point of view |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /orders | POST | Submit a new limit order for a given symbol, side, price, and quantity |
| /orders/:orderId | DELETE | Cancel a resting order that has not yet fully matched |
| /marketdata/:symbol/depth | GET | Fetch the current order book depth for a symbol |

Order cancellation has to pass through the exact same sequencer and matching engine as a new order, since a cancel racing against an in-flight match is itself a price-time-priority-sensitive event, not a simple, separate delete.

---

## 10. Database Design

![Instrument, Order carrying its own sequence number, and Trade recording the two matched orders, price, and quantity for every completed match](../images/design-stock-exchange/1785396016278-506224277.png)

The sequenceNumber column on Order is the durable record of the exact order the matching engine actually processed things in, which is what makes crash recovery in section 20 fully deterministic rather than an approximation of the original state.

---

## 11. Data Modeling Decisions

Prices and quantities are stored as integers, in the smallest meaningful unit, exactly like the payment system and digital wallet designs, to avoid floating-point rounding errors in a domain where an off-by-a-fraction price could itself constitute a real, disputable trading error. The order book itself is not a database table read on every match at all, it is an in-memory structure per symbol, for the same latency reasons the digital wallet's balance check could never tolerate a slow, disk-backed read on its hot path.

---

## 12. High-Level Data Flow

### 12.1 Match Flow

![An order is sequenced and durably logged before the matching engine attempts to match it against the resting book, publishing any resulting trade to the market data feed](../images/design-stock-exchange/1785229689954-259804251.png)

### 12.2 Crash Recovery Flow

![After a crash, a new matching engine instance replays every logged order in its original sequence, deterministically reconstructing the exact prior order book state before resuming normal matching](../images/design-stock-exchange/1785229691442-351897784.png)

---

## 13. Detailed Workflows

The happy path is the match flow above, a durably logged order matched against the book in strict price-time order, with any resulting trade published outward. The workflow worth walking through separately is crash recovery, since the matching engine's authoritative state lives in memory for speed, a crash would ordinarily mean losing the entire order book. Because every order was durably logged before it was ever matched, a fresh instance can simply replay that log from the beginning, in the exact original sequence, and arrive at the identical order book state the crashed instance had, before accepting a single new order.

---

## 14. Caching Strategy

![A trader viewing order book depth for display is served a very recent cached snapshot; the matching engine itself always reads its own authoritative, uncached book for an actual match decision](../images/design-stock-exchange/1785229692913-795915821.png)

This mirrors the same narrow caching discipline as the digital wallet design, a slightly stale depth snapshot shown to a viewer is harmless, but the matching engine's own internal decision of what matches what can never be based on anything but its own current, authoritative state.

---

## 15. Message Queues & Async Processing

![The sequencer writes every order to a durable, strictly ordered write-ahead log before the matching engine ever sees it, and the engine effectively reads from that same ordered stream](../images/design-stock-exchange/1785229694396-536118281.png)

The write-ahead log here plays a dual role no other queue in this project has: it is both the durability mechanism protecting against a crash, and the literal, authoritative definition of processing order that price-time priority depends on.

---

## 16. Load Balancing Strategy

![An incoming order is routed by its symbol to that symbol's own dedicated matching engine, never split across engines for the same symbol](../images/design-stock-exchange/1785229695865-991456836.png)

This is a sharper partitioning rule than anywhere else in this project, it is not merely a performance optimization, sending two orders for the same symbol to two different engines would make consistent price-time priority for that symbol impossible to guarantee at all.

---

## 17. Scaling Strategy

![A single symbol's engine falling behind is addressed by optimizing that engine's own code path, since it fundamentally cannot be parallelized; overall throughput instead scales by simply running more symbols, each on its own independent engine](../images/design-stock-exchange/1785229697578-127428333.png)

This is the sharpest scaling contrast in the whole project: every other design scaled a hot spot by adding more parallel workers behind it, here, one symbol's matching throughput has a hard, structural ceiling, and total system throughput instead comes from the sheer number of symbols running independently side by side.

---

## 18. Database Scaling

The write-ahead log is partitioned by symbol and replicated for durability, exactly matching the matching engine's own per-symbol ownership. Trade history, once trades are published downstream, scales the ordinary way a large, append-only, read-heavy historical record does, since it is no longer on the matching engine's own critical latency path.

---

## 19. Consistency & Availability

![The matching engine's own sequential order and trade decisions are strictly ordered and strongly consistent; the market data feed seen by outside subscribers is eventually consistent, arriving after a small, bounded network delay](../images/design-stock-exchange/1785229699111-2474888.png)

This split lets the matching engine itself stay maximally fast and simple, a single authoritative sequence per symbol with no coordination overhead, while accepting that any external view of that sequence, by definition, always lags it by at least the time it takes to actually deliver the update.

---

## 20. Reliability & Fault Tolerance

![An order is durably written to the log before matching even begins, so a crash at any later point can always be recovered from by replay, never silently losing the order](../images/design-stock-exchange/1785396015431-343837971.png)

Writing to the log before matching, not after, is the detail that makes this actually safe, if the order were logged only after a successful match, a crash between matching and logging would lose a trade that genuinely happened, an unrecoverable and unacceptable outcome for a system trades are settled against.

![After a crash, a fresh matching engine instance replays every logged order in its original sequence, deterministically rebuilding the exact same order book state the crashed instance had](../images/design-stock-exchange/1785396015193-854724672.png)

This replay is fully deterministic precisely because the matching algorithm itself has no hidden, non-reproducible inputs, given the same sequence of orders in the same order, it always arrives at the same book state and the same trades, which is exactly what turns an in-memory-only design from a durability risk into a safe, recoverable one.

---

## 21. Security Considerations

![An order pattern matching known manipulation tactics, such as spoofing or wash trading, is flagged for review or rejected, while an ordinary order is accepted and matched normally](../images/design-stock-exchange/1785229703657-182742966.png)

Market integrity is this design's defining security concern, distinct from every other category's concerns in this project, spoofing, placing orders with no intent to let them fill in order to manipulate visible market depth, and wash trading, trading with oneself to create fake volume, both directly corrupt the very fairness and transparency this exchange exists to provide, which is why detecting these patterns sits alongside, not instead of, ordinary technical correctness.

---

## 22. Monitoring & Observability

Per-symbol match latency is the single most important metric in the entire system, since it is both a direct fairness signal and the exact thing traders are most sensitive to. Write-ahead log write latency is watched closely too, since it sits directly on the critical path of every single order. Flagged manipulation-pattern rates are worth tracking as their own signal, distinct from ordinary error rates.

---

## 23. Bottlenecks & Single Points of Failure

![One extremely active symbol's single matching engine becoming a hard latency ceiling, write-ahead log write latency adding directly to every order's match latency, and market data fan-out to a huge subscriber count during a volatile, high-volume symbol](../images/design-stock-exchange/1785229705302-960514467.png)

The first of these is structural, not a scaling gap to be closed by adding more instances, since a single symbol fundamentally cannot be split across matching engines without breaking price-time priority, which is exactly why the scaling strategy in section 17 focuses on optimizing that one engine's code path rather than parallelizing it.

---

## 24. Trade-Offs

| Approach | Fairness guarantee | Throughput ceiling per symbol | Where it breaks down |
|---|---|---|---|
| One single-threaded matching engine per symbol | Exact, unambiguous price-time priority | Bounded by one engine's own processing speed | An extraordinarily active single symbol can hit that ceiling |
| Multiple matching threads sharing one symbol's book | Fairness becomes ambiguous under concurrent access | Higher, in theory | Price-time priority itself becomes impossible to guarantee consistently |
| A single matching engine for all symbols combined | Exact within that engine | Severely bounded, one engine for the entire exchange's volume | Cannot scale at all as more symbols and volume are added |

> One matching engine per symbol is the right default because fairness here is not negotiable, a design that traded a little of it away for more raw parallelism inside one symbol's book would be solving the wrong problem, since price-time priority is the exchange's entire reason for being trusted in the first place.

---

## 25. Cost Optimization

Keeping each symbol's order book entirely in memory, rather than reading from disk on every match, is the single largest latency and cost optimization in this design, at the cost of needing the write-ahead log for durability instead. Caching market data depth snapshots for display, rather than serving every viewer directly from the matching engine, keeps read traffic from ever competing with the engine's own latency-critical matching work.

---

## 26. Edge Cases

- An incoming order exactly exhausts one resting order's remaining quantity at a price level, correctly removing that resting order and moving to the next price-time-priority order if quantity remains.
- A cancel request races against an order that is already being matched, correctly resolved by the sequencer's own strict per-symbol ordering rather than an ambiguous outcome.
- The matching engine crashes mid-match, correctly recovered by replaying the write-ahead log from the last durably logged order, never losing or duplicating a trade.
- A burst of orders arrives for one symbol far faster than its single engine can process them, correctly queued and processed strictly in arrival order rather than dropped or reordered.

---

## 27. Production Considerations

A change to the matching algorithm itself demands an extraordinary level of testing and gradual rollout, far beyond an ordinary feature change, since a subtle bug here directly corrupts the fairness guarantee every participant is trusting the exchange to uphold. Any deployment that touches a live matching engine needs a clean, deterministic handoff, such as briefly pausing new orders for that symbol during the switch, rather than risking a window where two engine versions could process orders for the same symbol at once.

---

## 28. Future Improvements

Market orders, executing immediately against the best available price rather than a specified limit, would be a natural extension of the same underlying order book and matching logic. Smarter, adaptive risk checks at the order gateway, catching an obviously erroneous order, such as one wildly outside the current market price, before it ever reaches the matching engine, would add a further layer of protection beyond pattern-based manipulation detection.

---

## 29. Follow-Up Questions

- How would you extend this design to support market orders alongside limit orders?
- How would you detect an extremely active symbol approaching its single matching engine's throughput ceiling before it actually becomes a problem?
- How would you design a safe, zero-downtime way to deploy a change to the matching algorithm itself?

---

## 30. Final Architecture Diagram

![The complete system: orders are sequenced and durably logged before reaching their symbol's dedicated matching engine, whose trades feed both the market data feed and downstream clearing and settlement, all watched by monitoring](../images/design-stock-exchange/1785229707046-341700858.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of a price-time-priority order book and matching engine, exactly as you would actually copy, compile and run it, demonstrating price priority, partial fills across multiple resting orders, and first-in-first-out fairness among orders resting at the exact same price.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MatchingEngine engine = new MatchingEngine();

        // Two resting sell orders at different prices; S1 submitted before S2.
        engine.submit(new Order("S1", Side.SELL, 50, 100));
        engine.submit(new Order("S2", Side.SELL, 49, 50));

        // A buy order for 120 shares at 50: should match the better price (49) first, then 50.
        List<Trade> trades1 = engine.submit(new Order("B1", Side.BUY, 50, 120));
        System.out.println("Trades from B1 (expects price priority, then a partial fill):");
        for (Trade t : trades1) System.out.println("  " + t);
        System.out.println("Remaining resting quantity for S1 at price 50: " + engine.remainingQuantity("S1"));

        // A third sell order at the same price as S1's remainder, submitted after it.
        engine.submit(new Order("S3", Side.SELL, 50, 20));

        // A buy order for 40 shares at 50: should match S1's remainder FIRST (time priority), then S3.
        List<Trade> trades2 = engine.submit(new Order("B2", Side.BUY, 50, 40));
        System.out.println("Trades from B2 (expects time priority: S1's remainder before S3):");
        for (Trade t : trades2) System.out.println("  " + t);
        System.out.println("Remaining resting quantity for S3 at price 50: " + engine.remainingQuantity("S3"));
        System.out.println("S1 fully filled and removed from the book: " + (engine.remainingQuantity("S1") == 0));
    }
}

enum Side { BUY, SELL }

// One order: which side it is on, its limit price, and how much quantity remains unfilled.
class Order {
    String orderId;
    Side side;
    long price;
    long remainingQuantity;

    Order(String orderId, Side side, long price, long quantity) {
        this.orderId = orderId;
        this.side = side;
        this.price = price;
        this.remainingQuantity = quantity;
    }
}

// One completed match between a buy and a sell order.
class Trade {
    String buyOrderId;
    String sellOrderId;
    long price;
    long quantity;

    Trade(String buyOrderId, String sellOrderId, long price, long quantity) {
        this.buyOrderId = buyOrderId;
        this.sellOrderId = sellOrderId;
        this.price = price;
        this.quantity = quantity;
    }

    public String toString() {
        return "buy=" + buyOrderId + " sell=" + sellOrderId + " price=" + price + " qty=" + quantity;
    }
}

// A single-symbol, single-threaded order book and matching engine, enforcing
// price-time priority: best price matches first, and among equal prices,
// whichever order arrived earliest (first in the queue) matches first.
class MatchingEngine {
    // Bids: highest price first. Asks: lowest price first. Each price level is
    // its own first-in-first-out queue, preserving arrival order for ties.
    private final TreeMap<Long, Deque<Order>> bids = new TreeMap<>(Comparator.reverseOrder());
    private final TreeMap<Long, Deque<Order>> asks = new TreeMap<>();
    private final Map<String, Order> ordersById = new HashMap<>(); // for looking up remaining quantity by id

    // Submits a new order, matching it against the opposite side of the book
    // as far as possible, and resting any unfilled remainder in the book.
    List<Trade> submit(Order incoming) {
        ordersById.put(incoming.orderId, incoming);
        List<Trade> trades = new ArrayList<>();
        TreeMap<Long, Deque<Order>> oppositeSide = (incoming.side == Side.BUY) ? asks : bids;

        while (incoming.remainingQuantity > 0 && !oppositeSide.isEmpty()) {
            Map.Entry<Long, Deque<Order>> bestLevel = oppositeSide.firstEntry(); // best price on the opposite side
            long bestPrice = bestLevel.getKey();

            // A buy only matches at or below its limit price; a sell only matches at or above its limit price.
            boolean priceAcceptable = (incoming.side == Side.BUY) ? (bestPrice <= incoming.price) : (bestPrice >= incoming.price);
            if (!priceAcceptable) break; // no acceptable price left on this side; stop matching

            Deque<Order> queueAtLevel = bestLevel.getValue();
            Order resting = queueAtLevel.peekFirst(); // earliest-arrived order at this price level: time priority

            long fillQuantity = Math.min(incoming.remainingQuantity, resting.remainingQuantity);
            incoming.remainingQuantity -= fillQuantity;
            resting.remainingQuantity -= fillQuantity;

            String buyOrderId = (incoming.side == Side.BUY) ? incoming.orderId : resting.orderId;
            String sellOrderId = (incoming.side == Side.BUY) ? resting.orderId : incoming.orderId;
            trades.add(new Trade(buyOrderId, sellOrderId, bestPrice, fillQuantity)); // trade executes at the RESTING order's price

            if (resting.remainingQuantity == 0) {
                queueAtLevel.pollFirst(); // fully filled; remove from the front of the queue
                if (queueAtLevel.isEmpty()) {
                    oppositeSide.remove(bestPrice); // no orders left at this price level at all
                }
            }
        }

        if (incoming.remainingQuantity > 0) {
            // Unfilled remainder rests in the book, at the back of its own price level's queue.
            TreeMap<Long, Deque<Order>> sameSide = (incoming.side == Side.BUY) ? bids : asks;
            sameSide.computeIfAbsent(incoming.price, price -> new ArrayDeque<>()).addLast(incoming);
        }

        return trades;
    }

    long remainingQuantity(String orderId) {
        Order order = ordersById.get(orderId);
        return order == null ? 0 : order.remainingQuantity;
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <deque>
#include <iostream>
#include <map>
#include <string>
#include <vector>

enum class Side { BUY, SELL };

// One order: which side it is on, its limit price, and how much quantity remains unfilled.
struct Order {
    std::string orderId;
    Side side;
    long long price;
    long long remainingQuantity;
};

// One completed match between a buy and a sell order.
struct Trade {
    std::string buyOrderId;
    std::string sellOrderId;
    long long price;
    long long quantity;

    std::string toString() const {
        return "buy=" + buyOrderId + " sell=" + sellOrderId + " price=" + std::to_string(price) + " qty=" + std::to_string(quantity);
    }
};

// A single-symbol, single-threaded order book and matching engine, enforcing
// price-time priority: best price matches first, and among equal prices,
// whichever order arrived earliest (first in the queue) matches first.
class MatchingEngine {
public:
    // Submits a new order, matching it against the opposite side of the book
    // as far as possible, and resting any unfilled remainder in the book.
    std::vector<Trade> submit(Order incoming) {
        Order* stored = &(ordersById_[incoming.orderId] = incoming);
        std::vector<Trade> trades;
        // Bids: highest price first. Asks: lowest price first. Each price level is
        // its own first-in-first-out queue, preserving arrival order for ties.
        auto& oppositeSide = (incoming.side == Side::BUY) ? asks_ : bids_;

        while (stored->remainingQuantity > 0 && !oppositeSide.empty()) {
            long long bestPrice = (incoming.side == Side::BUY) ? oppositeSide.begin()->first : oppositeSide.rbegin()->first;   // best price on the opposite side

            // A buy only matches at or below its limit price; a sell only matches at or above its limit price.
            bool priceAcceptable = (incoming.side == Side::BUY) ? (bestPrice <= stored->price) : (bestPrice >= stored->price);
            if (!priceAcceptable) break;   // no acceptable price left on this side; stop matching

            auto& queueAtLevel = oppositeSide[bestPrice];
            Order* resting = queueAtLevel.front();   // earliest-arrived order at this price level: time priority

            long long fillQuantity = std::min(stored->remainingQuantity, resting->remainingQuantity);
            stored->remainingQuantity -= fillQuantity;
            resting->remainingQuantity -= fillQuantity;

            std::string buyOrderId = (incoming.side == Side::BUY) ? stored->orderId : resting->orderId;
            std::string sellOrderId = (incoming.side == Side::BUY) ? resting->orderId : stored->orderId;
            trades.push_back({ buyOrderId, sellOrderId, bestPrice, fillQuantity });   // trade executes at the RESTING order's price

            if (resting->remainingQuantity == 0) {
                queueAtLevel.pop_front();   // fully filled; remove from the front of the queue
                if (queueAtLevel.empty()) {
                    oppositeSide.erase(bestPrice);   // no orders left at this price level at all
                }
            }
        }

        if (stored->remainingQuantity > 0) {
            // Unfilled remainder rests in the book, at the back of its own price level's queue.
            auto& sameSide = (incoming.side == Side::BUY) ? bids_ : asks_;
            sameSide[stored->price].push_back(stored);
        }

        return trades;
    }

    long long remainingQuantity(const std::string& orderId) {
        auto it = ordersById_.find(orderId);
        return it == ordersById_.end() ? 0 : it->second.remainingQuantity;
    }

private:
    // Bids ordered highest-first via reverse iteration; asks ordered lowest-first naturally.
    std::map<long long, std::deque<Order*>> bids_;
    std::map<long long, std::deque<Order*>> asks_;
    std::map<std::string, Order> ordersById_;   // for looking up remaining quantity by id, and owns storage
};

int main() {
    std::cout << std::boolalpha;
    MatchingEngine engine;

    // Two resting sell orders at different prices; S1 submitted before S2.
    engine.submit({ "S1", Side::SELL, 50, 100 });
    engine.submit({ "S2", Side::SELL, 49, 50 });

    // A buy order for 120 shares at 50: should match the better price (49) first, then 50.
    auto trades1 = engine.submit({ "B1", Side::BUY, 50, 120 });
    std::cout << "Trades from B1 (expects price priority, then a partial fill):\n";
    for (auto& t : trades1) std::cout << "  " << t.toString() << "\n";
    std::cout << "Remaining resting quantity for S1 at price 50: " << engine.remainingQuantity("S1") << "\n";

    // A third sell order at the same price as S1's remainder, submitted after it.
    engine.submit({ "S3", Side::SELL, 50, 20 });

    // A buy order for 40 shares at 50: should match S1's remainder FIRST (time priority), then S3.
    auto trades2 = engine.submit({ "B2", Side::BUY, 50, 40 });
    std::cout << "Trades from B2 (expects time priority: S1's remainder before S3):\n";
    for (auto& t : trades2) std::cout << "  " << t.toString() << "\n";
    std::cout << "Remaining resting quantity for S3 at price 50: " << engine.remainingQuantity("S3") << "\n";
    std::cout << "S1 fully filled and removed from the book: " << (engine.remainingQuantity("S1") == 0) << "\n";
    return 0;
}

```

**python**

```python
from collections import deque
from enum import Enum
from typing import Deque, Dict, List


class Side(Enum):
    BUY = "buy"
    SELL = "sell"


# One order: which side it is on, its limit price, and how much quantity remains unfilled.
class Order:
    def __init__(self, order_id: str, side: Side, price: int, quantity: int):
        self.order_id = order_id
        self.side = side
        self.price = price
        self.remaining_quantity = quantity


# One completed match between a buy and a sell order.
class Trade:
    def __init__(self, buy_order_id: str, sell_order_id: str, price: int, quantity: int):
        self.buy_order_id = buy_order_id
        self.sell_order_id = sell_order_id
        self.price = price
        self.quantity = quantity

    def __str__(self) -> str:
        return f"buy={self.buy_order_id} sell={self.sell_order_id} price={self.price} qty={self.quantity}"


# A single-symbol, single-threaded order book and matching engine, enforcing
# price-time priority: best price matches first, and among equal prices,
# whichever order arrived earliest (first in the queue) matches first.
class MatchingEngine:
    def __init__(self):
        # Bids: highest price first. Asks: lowest price first. Each price level is
        # its own first-in-first-out queue, preserving arrival order for ties.
        self._bids: Dict[int, Deque[Order]] = {}
        self._asks: Dict[int, Deque[Order]] = {}
        self._orders_by_id: Dict[str, Order] = {}   # for looking up remaining quantity by id

    # Submits a new order, matching it against the opposite side of the book
    # as far as possible, and resting any unfilled remainder in the book.
    def submit(self, incoming: Order) -> List[Trade]:
        self._orders_by_id[incoming.order_id] = incoming
        trades: List[Trade] = []
        opposite_side = self._asks if incoming.side == Side.BUY else self._bids

        while incoming.remaining_quantity > 0 and opposite_side:
            best_price = min(opposite_side) if incoming.side == Side.BUY else max(opposite_side)   # best price on the opposite side

            # A buy only matches at or below its limit price; a sell only matches at or above its limit price.
            price_acceptable = (best_price <= incoming.price) if incoming.side == Side.BUY else (best_price >= incoming.price)
            if not price_acceptable:
                break   # no acceptable price left on this side; stop matching

            queue_at_level = opposite_side[best_price]
            resting = queue_at_level[0]   # earliest-arrived order at this price level: time priority

            fill_quantity = min(incoming.remaining_quantity, resting.remaining_quantity)
            incoming.remaining_quantity -= fill_quantity
            resting.remaining_quantity -= fill_quantity

            buy_order_id = incoming.order_id if incoming.side == Side.BUY else resting.order_id
            sell_order_id = resting.order_id if incoming.side == Side.BUY else incoming.order_id
            trades.append(Trade(buy_order_id, sell_order_id, best_price, fill_quantity))   # trade executes at the RESTING order's price

            if resting.remaining_quantity == 0:
                queue_at_level.popleft()   # fully filled; remove from the front of the queue
                if not queue_at_level:
                    del opposite_side[best_price]   # no orders left at this price level at all

        if incoming.remaining_quantity > 0:
            # Unfilled remainder rests in the book, at the back of its own price level's queue.
            same_side = self._bids if incoming.side == Side.BUY else self._asks
            same_side.setdefault(incoming.price, deque()).append(incoming)

        return trades

    def remaining_quantity(self, order_id: str) -> int:
        order = self._orders_by_id.get(order_id)
        return 0 if order is None else order.remaining_quantity


if __name__ == "__main__":
    engine = MatchingEngine()

    # Two resting sell orders at different prices; S1 submitted before S2.
    engine.submit(Order("S1", Side.SELL, 50, 100))
    engine.submit(Order("S2", Side.SELL, 49, 50))

    # A buy order for 120 shares at 50: should match the better price (49) first, then 50.
    trades1 = engine.submit(Order("B1", Side.BUY, 50, 120))
    print("Trades from B1 (expects price priority, then a partial fill):")
    for t in trades1:
        print(f"  {t}")
    print(f"Remaining resting quantity for S1 at price 50: {engine.remaining_quantity('S1')}")

    # A third sell order at the same price as S1's remainder, submitted after it.
    engine.submit(Order("S3", Side.SELL, 50, 20))

    # A buy order for 40 shares at 50: should match S1's remainder FIRST (time priority), then S3.
    trades2 = engine.submit(Order("B2", Side.BUY, 50, 40))
    print("Trades from B2 (expects time priority: S1's remainder before S3):")
    for t in trades2:
        print(f"  {t}")
    print(f"Remaining resting quantity for S3 at price 50: {engine.remaining_quantity('S3')}")
    print(f"S1 fully filled and removed from the book: {str(engine.remaining_quantity('S1') == 0).lower()}")

```

---

## Deliverables Recap

- Architecture: a durably sequenced, per-symbol single-threaded matching engine over an in-memory price-time-priority order book, feeding a market data feed and downstream clearing and settlement.
- Capacity: hundreds of thousands of orders per second across thousands of independently matched symbols, at microsecond to low-single-digit-millisecond match latency.
- The core techniques: a price-time-priority order book and matching algorithm, and a write-ahead log enabling deterministic crash recovery, both worked through with a real, verified implementation.
- Database: a symbol-partitioned, append-only write-ahead log as the durability mechanism behind an otherwise entirely in-memory matching engine.
- End-to-end workflows: a normal match flow and a crash recovery flow via log replay, both traced as sequence diagrams.
- Consistency: a strictly ordered, strongly consistent matching engine per symbol, paired with an eventually consistent, network-delayed external market data view.
- Trade-offs: one single-threaded engine per symbol versus multiple threads sharing one symbol's book versus a single engine for all symbols, compared directly on the fairness guarantee and throughput ceiling each provides.
