# Online Stock Brokerage System

*Low Level Design Interview Practice › E-commerce & Financial Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: Zerodha, Robinhood, Goldman Sachs · Full Access

Source: https://algorithmxlr8.io/lld-problems/online-stock-brokerage-system

## Content

## 1. Problem Statement

Design the core matching engine behind an **online stock brokerage platform**. Traders place buy and sell orders for a stock, and the system needs to **match compatible orders against each other**, the way a real exchange does, rather than simply recording a wish list. A **limit order** only trades at its specified price or better and waits patiently in the order book if nothing matches yet; a **market order** trades immediately at whatever price is currently available, sweeping through the book until it is filled or the book runs dry.- **Actors:** Trader (places orders), BrokerageService (the core orchestrator).
- **Scope:** a price-time-priority order book per stock symbol, limit and market order matching, partial fills, and account cash and share tracking.

The distinguishing mechanic is a real matching engine: incoming orders sweep the opposite side of a live order book, execute trades at the resting order's price, and either rest the leftover quantity (limit orders) or cancel it (market orders), the same core algorithm every real stock exchange runs.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Place a limit order:** a trader specifies a symbol, side, quantity, and a price limit; it trades immediately against any acceptable resting orders and rests any leftover quantity in the book.
- **Place a market order:** a trader specifies a symbol, side, and quantity; it trades immediately at whatever prices are currently available, with no price limit.
- **Match orders:** a new order sweeps the opposite side of the book, executing one or more trades at the resting orders' prices, using price-time priority (best price first, earliest order first among equal prices).
- **Track holdings:** every executed trade updates both parties' cash balance and share holdings accordingly.
- **Validate before accepting:** a buy order is rejected if the account cannot afford it, and a sell order is rejected if the account does not hold enough shares.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/online-stock-brokerage-system/1784922677218-852229534.png)

- **Scalability:** supporting many symbols, each with its own order book, must not require touching existing matching logic.
- **Extensibility:** a new order type (stop orders, fill-or-kill) should plug in without rewriting the service.
- **Maintainability:** order-type execution rules, notification, and id creation are isolated in their own classes.
- **Performance:** finding the best matching price on one side of the book is proportional to the number of resting orders on that side.
- **Thread safety:** two orders on the same symbol submitted concurrently must resolve against a single, consistent view of that symbol's book.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should the matching price be the resting order's price, the incoming order's price, or the midpoint, when the two differ?
- Can a trader cancel or modify a resting order after placing it?
- Should short selling (selling shares the account does not currently hold) be supported?
- Is margin trading (buying with borrowed funds) in scope, or is every trade fully funded by cash on hand?
- Should the system support additional order types like stop-loss or fill-or-kill?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- A matched trade always executes at the **resting order's price**, the standard price-time-priority convention, never the incoming order's price.
- Order cancellation and modification are out of scope for this design, noted as a follow-up.
- Short selling is not supported; a sell order is rejected outright if the account does not currently hold enough shares.
- Every order is fully funded by cash on hand; margin trading is out of scope.
- Only limit and market order types are modeled; stop orders and other conditional order types are noted as future extensions.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/online-stock-brokerage-system/1784922682777-694126095.png)

- **Account:** a trader's cash balance and per-symbol share holdings.
- **Order:** a buy or sell request for a symbol, with a type, an optional price, and remaining quantity.
- **OrderBook:** one per symbol, holding every currently resting buy and sell order.
- **Trade:** the result of matching a buy order against a sell order at a specific price and quantity.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/online-stock-brokerage-system/1784922684665-484451782.png)

- **Account to Order** is one-to-many.
- **Order to OrderBook** is many-to-one, scoped by symbol.
- **OrderBook to Trade** is a production relationship: every match generates a trade referencing its buy and sell order.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/online-stock-brokerage-system/1784922698580-617095265.png)

---

## 9. Design Patterns Used

Three patterns keep order-type execution rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Order Execution Rules)

**Why needed:** a limit order and a market order fundamentally disagree on two questions: is this resting price acceptable to trade against, and should any unfilled leftover quantity wait in the book or simply cancel. Those two questions are exactly what varies by order type.

![](../images/online-stock-brokerage-system/1784922686945-140126459.png)

**Why it is the best fit:** a new order type (stop-loss, fill-or-kill) is a new strategy implementation, with zero changes to the core matching loop in BrokerageService. **What it solves:** it isolates order-type-specific rules from the shared, stable sweep-and-match algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** an order being placed, rejected, or matched into a trade are all events a real trading platform would want to react to (portfolio updates, trade confirmations, price alerts).

![](../images/online-stock-brokerage-system/1784922688471-665072317.png)

**Why it is the best fit:** BrokerageService does not need to know who is listening. **What it solves:** it decouples the core matching workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** order and trade id generation should not be scattered across calling code.

![](../images/online-stock-brokerage-system/1784922690648-566144001.png)

**Why it is the best fit:** every order and trade is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Account:** attributes accountId, cashBalance, holdings; responsibility: track one trader's buying power and share positions.
- **Order:** attributes orderId, accountId, symbol, side, type, price, remainingQuantity, status; responsibility: represent one order through its entire matching lifecycle.
- **OrderBook:** attributes symbol, buyOrders, sellOrders; responsibility: hold every resting order for one symbol.
- **Trade:** attributes tradeId, buyOrderId, sellOrderId, price, quantity; responsibility: record one executed match.
- **BrokerageService:** the orchestrator; responsibility: validate orders, run the sweep-and-match algorithm, update accounts, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/online-stock-brokerage-system/1784922692153-569631776.png)

- **OrderExecutionStrategy:** priceAcceptable(order, restingPrice) and restsInBookIfUnfilled(): abstract away exactly what makes a resting price tradeable for this order type, and what happens to any leftover quantity.
- **TradingObserver:** onOrderPlaced / onOrderRejected / onTradeExecuted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **limit order resting with no match**, a **limit order matching a resting order**, and a **market order sweeping across two price levels**.

### 12.1 Limit Order Rests With No Match

![](../images/online-stock-brokerage-system/1784922700529-307644773.png)

### 12.2 Limit Order Matches a Resting Order

![](../images/online-stock-brokerage-system/1784922702299-981967110.png)

### 12.3 Market Order Sweeps Across Two Price Levels

![](../images/online-stock-brokerage-system/1784922703960-290965080.png)

---

## 13. Important Workflows

The **sweep-and-match workflow**, alongside its rejection branches, looks like this:

![](../images/online-stock-brokerage-system/1784922693846-513679565.png)

- **Happy path with a match:** place order → affordable → a resting order at an acceptable price is found → execute a trade at the resting price → repeat until filled or no more acceptable matches.
- **Happy path with no match:** place order → affordable → no acceptable resting order found → for a limit order, rest the full quantity in the book; for a market order, cancel the unfilled quantity.
- **Rejection paths:** place order → cannot afford it (buy) or does not hold enough shares (sell) → rejected before any matching is attempted.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **placeOrder(accountId, symbol, side, type, price, quantity):** validates, matches, and either rests or resolves the order, returning its final state.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/online-stock-brokerage-system/1784922695430-429807482.png)

- **InsufficientFundsException:** a buy order's cost would exceed the account's available cash.
- **InsufficientSharesException:** a sell order's quantity exceeds the account's currently held shares.
- **InvalidOrderException:** an unknown order id.

---

## 16. Concurrency Considerations

The **critical race** is two orders on the same symbol submitted at nearly the same moment.

![](../images/online-stock-brokerage-system/1784922696866-706434053.png)

Synchronizing the sweep-and-match step per symbol ensures the order book is never read and updated inconsistently, so two concurrent orders can never both match against the exact same resting quantity.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new order type (stop-loss, fill-or-kill, all-or-none) is a new OrderExecutionStrategy implementation.
- A new notification channel (trade confirmation email, price alert) is a new TradingObserver implementation.
- Order cancellation can be added as a new service method that simply removes a resting order from its book without touching the matching algorithm.
- Short selling can be layered on by relaxing the share-sufficiency check for accounts opted into margin trading.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** OrderBook tracks resting orders, OrderExecutionStrategy decides order-type rules, TradingObserver reacts to events, each for one reason to change.
- **Open/Closed:** new order types or notification behavior extends via new classes, not edits to BrokerageService.
- **Liskov Substitution:** any OrderExecutionStrategy or TradingObserver implementation can replace another without breaking the service.
- **Interface Segregation:** TradingObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** BrokerageService depends on the OrderExecutionStrategy and TradingObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A market order placed against an empty opposite book simply fills zero shares and cancels entirely, since a market order never rests.
- A limit order whose price exactly equals a resting order's price is a valid match, using an inclusive price comparison.
- A single incoming order matches against multiple resting orders in sequence until fully filled, generating multiple trades from one placeOrder call.
- An account placing a buy order for a stock it already holds shares of is treated identically to any other buy order, cash affordability is the only gate.

---

## 20. Complexity Analysis

- **placeOrder:** O(k) where k is the number of resting orders matched against, bounded by the total resting orders on the opposite side in the worst case.
- **Space:** O(accounts + resting orders + trades) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/online-stock-brokerage-system/1784922705994-506873392.png)

- An index on Order(symbol, side, status) speeds up scanning the correct side of a symbol's book for matches.
- Holding is a separate table keyed by (accountId, symbol), since an account can hold many different symbols.

---

## 22. Improvements & Follow-Up Questions

- Support order cancellation and modification for resting orders.
- Add stop-loss and fill-or-kill order types as additional OrderExecutionStrategy implementations.
- Support short selling and margin trading with proper risk controls.
- In a distributed deployment, shard order books by symbol across multiple matching engine instances rather than a single in-process lock per symbol.

---

## Complete Code Implementation

OrderSide, OrderType, OrderStatus, Account, Order, Trade and OrderIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderIdFactory factory = new OrderIdFactory();
        Account alice = new Account("Alice", 1000.0);
        alice.adjustShares("ACME", 20);
        alice.adjustCash(-250.0);
        System.out.println(alice.getAccountId() + " cash " + alice.getCashBalance() + ", ACME shares " + alice.getShares("ACME"));

        Order buy = new Order(factory.nextOrderId(), "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 50.0, 10);
        Order sell = new Order(factory.nextOrderId(), "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 4);
        buy.reduceQuantity(4);
        buy.setStatus(OrderStatus.PARTIALLY_FILLED);
        sell.reduceQuantity(4);
        sell.setStatus(OrderStatus.FILLED);
        Trade trade = new Trade(factory.nextTradeId(), buy.getOrderId(), sell.getOrderId(), sell.getPrice(), 4);

        System.out.println(buy.getOrderId() + " " + buy.getSide() + " " + buy.getType() + " remaining " + buy.getRemainingQuantity() + " " + buy.getStatus());
        System.out.println(sell.getOrderId() + " " + sell.getSide() + " " + sell.getType() + " remaining " + sell.getRemainingQuantity() + " " + sell.getStatus());
        System.out.println("Trade " + trade.getTradeId() + ": " + trade.getQuantity() + " shares at " + trade.getPrice());
    }
}

// Which direction an order trades.
enum OrderSide { BUY, SELL }

// Whether an order has a price limit or trades at any available price.
enum OrderType { LIMIT, MARKET }

// Lifecycle status of a single order.
enum OrderStatus {
    OPEN,              // resting in the book, no fills yet
    PARTIALLY_FILLED,  // some quantity matched, some still resting
    FILLED,            // fully matched
    CANCELLED          // unfilled remainder cancelled, e.g. an unfilled market order
}

// A trader's cash balance and per symbol share holdings.
class Account {
    private final String accountId;                                       // unique id
    private double cashBalance;                                             // available cash
    private final java.util.Map<String, Integer> holdings = new java.util.HashMap<>(); // symbol -> shares held

    public Account(String accountId, double cashBalance) {
        this.accountId = accountId;   // store id
        this.cashBalance = cashBalance; // store starting cash
    }

    public String getAccountId() { return accountId; }               // id getter
    public double getCashBalance() { return cashBalance; }              // cash getter
    public void adjustCash(double amount) { cashBalance += amount; }      // add or subtract cash
    public int getShares(String symbol) { return holdings.getOrDefault(symbol, 0); } // shares getter
    public void adjustShares(String symbol, int amount) { holdings.merge(symbol, amount, Integer::sum); } // add or subtract shares
}

// A single buy or sell order for one symbol.
class Order {
    private final String orderId;   // unique id, e.g. ORD1
    private final String accountId;  // who placed it
    private final String symbol;      // which stock
    private final OrderSide side;       // buy or sell
    private final OrderType type;         // limit or market
    private final double price;             // limit price, ignored for market orders
    private int remainingQuantity;            // shares still unmatched
    private OrderStatus status;                // current lifecycle state

    public Order(String orderId, String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity) {
        this.orderId = orderId;         // store id
        this.accountId = accountId;       // store account
        this.symbol = symbol;               // store symbol
        this.side = side;                     // store side
        this.type = type;                       // store type
        this.price = price;                       // store limit price
        this.remainingQuantity = quantity;          // starts fully unfilled
        this.status = OrderStatus.OPEN;               // starts open
    }

    public String getOrderId() { return orderId; }                     // id getter
    public String getAccountId() { return accountId; }                    // account getter
    public String getSymbol() { return symbol; }                            // symbol getter
    public OrderSide getSide() { return side; }                               // side getter
    public OrderType getType() { return type; }                                // type getter
    public double getPrice() { return price; }                                  // price getter
    public int getRemainingQuantity() { return remainingQuantity; }               // remaining getter
    public void reduceQuantity(int amount) { remainingQuantity -= amount; }          // apply a fill
    public OrderStatus getStatus() { return status; }                                // status getter
    public void setStatus(OrderStatus status) { this.status = status; }                // status setter
}

// The result of matching a buy order against a sell order.
class Trade {
    private final String tradeId;      // unique id, e.g. TRD1
    private final String buyOrderId;     // the matched buy order
    private final String sellOrderId;      // the matched sell order
    private final double price;              // execution price, the resting order's price
    private final int quantity;                // shares exchanged in this trade

    public Trade(String tradeId, String buyOrderId, String sellOrderId, double price, int quantity) {
        this.tradeId = tradeId;         // store id
        this.buyOrderId = buyOrderId;     // store buy order
        this.sellOrderId = sellOrderId;     // store sell order
        this.price = price;                   // store execution price
        this.quantity = quantity;               // store executed quantity
    }

    public String getTradeId() { return tradeId; }         // id getter
    public double getPrice() { return price; }               // price getter
    public int getQuantity() { return quantity; }              // quantity getter
}

// Creates sequential, correctly-prefixed ids for orders and trades.
class OrderIdFactory {
    private int orderCounter = 0; // running id counter for orders
    private int tradeCounter = 0;   // running id counter for trades

    public String nextOrderId() {
        orderCounter++;                  // bump id counter
        return "ORD" + orderCounter;       // e.g. ORD1
    }

    public String nextTradeId() {
        tradeCounter++;                // bump id counter
        return "TRD" + tradeCounter;     // e.g. TRD1
    }
}

```

**python**

```python
from enum import Enum

# Which direction an order trades.
class OrderSide(Enum):
    BUY = "BUY"
    SELL = "SELL"

# Whether an order has a price limit or trades at any available price.
class OrderType(Enum):
    LIMIT = "LIMIT"
    MARKET = "MARKET"

# Lifecycle status of a single order.
class OrderStatus(Enum):
    OPEN = "OPEN"                          # resting in the book, no fills yet
    PARTIALLY_FILLED = "PARTIALLY_FILLED"  # some quantity matched, some still resting
    FILLED = "FILLED"                      # fully matched
    CANCELLED = "CANCELLED"                # unfilled remainder cancelled, e.g. an unfilled market order

# A trader's cash balance and per symbol share holdings.
class Account:
    def __init__(self, account_id, cash_balance):
        self.account_id = account_id      # unique id
        self.cash_balance = cash_balance    # available cash
        self.holdings = {}                    # symbol -> shares held

    def adjust_cash(self, amount):
        self.cash_balance += amount  # add or subtract cash

    def get_shares(self, symbol):
        return self.holdings.get(symbol, 0)  # shares getter

    def adjust_shares(self, symbol, amount):
        self.holdings[symbol] = self.holdings.get(symbol, 0) + amount  # add or subtract shares

# A single buy or sell order for one symbol.
class Order:
    def __init__(self, order_id, account_id, symbol, side, order_type, price, quantity):
        self.order_id = order_id          # unique id, e.g. ORD1
        self.account_id = account_id        # who placed it
        self.symbol = symbol                  # which stock
        self.side = side                        # buy or sell
        self.type = order_type                    # limit or market
        self.price = price                          # limit price, ignored for market orders
        self.remaining_quantity = quantity            # starts fully unfilled
        self.status = OrderStatus.OPEN                  # starts open

    def reduce_quantity(self, amount):
        self.remaining_quantity -= amount  # apply a fill

# The result of matching a buy order against a sell order.
class Trade:
    def __init__(self, trade_id, buy_order_id, sell_order_id, price, quantity):
        self.trade_id = trade_id          # unique id, e.g. TRD1
        self.buy_order_id = buy_order_id    # the matched buy order
        self.sell_order_id = sell_order_id    # the matched sell order
        self.price = price                      # execution price, the resting order's price
        self.quantity = quantity                  # shares exchanged in this trade

# Creates sequential, correctly-prefixed ids for orders and trades.
class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0  # running id counter for orders
        self.trade_counter = 0    # running id counter for trades

    def next_order_id(self):
        self.order_counter += 1  # bump id counter
        return f"ORD{self.order_counter}"  # e.g. ORD1

    def next_trade_id(self):
        self.trade_counter += 1  # bump id counter
        return f"TRD{self.trade_counter}"  # e.g. TRD1


def main():
    factory = OrderIdFactory()
    alice = Account("Alice", 1000.0)
    alice.adjust_shares("ACME", 20)
    alice.adjust_cash(-250.0)
    print(f"{alice.account_id} cash {alice.cash_balance}, ACME shares {alice.get_shares('ACME')}")

    buy = Order(factory.next_order_id(), "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 50.0, 10)
    sell = Order(factory.next_order_id(), "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 4)
    buy.reduce_quantity(4)
    buy.status = OrderStatus.PARTIALLY_FILLED
    sell.reduce_quantity(4)
    sell.status = OrderStatus.FILLED
    trade = Trade(factory.next_trade_id(), buy.order_id, sell.order_id, sell.price, 4)

    print(f"{buy.order_id} {buy.side.value} {buy.type.value} remaining {buy.remaining_quantity} {buy.status.value}")
    print(f"{sell.order_id} {sell.side.value} {sell.type.value} remaining {sell.remaining_quantity} {sell.status.value}")
    print(f"Trade {trade.trade_id}: {trade.quantity} shares at {trade.price}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <map>
using namespace std;

// Which direction an order trades.
enum class OrderSide { BUY, SELL };

// Whether an order has a price limit or trades at any available price.
enum class OrderType { LIMIT, MARKET };

// Lifecycle status of a single order.
enum class OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED };

// A trader's cash balance and per symbol share holdings.
class Account {
public:
    string accountId;         // unique id
    double cashBalance;          // available cash
    map<string, int> holdings;     // symbol -> shares held

    Account() : cashBalance(0.0) {}
    Account(string id, double cash) : accountId(id), cashBalance(cash) {}
    // constructor stores id and starting cash; holdings starts empty

    void adjustCash(double amount) { cashBalance += amount; } // add or subtract cash
    int getShares(string symbol) { return holdings.count(symbol) ? holdings[symbol] : 0; } // shares getter
    void adjustShares(string symbol, int amount) { holdings[symbol] = getShares(symbol) + amount; } // add or subtract shares
};

// A single buy or sell order for one symbol.
class Order {
public:
    string orderId;         // unique id, e.g. ORD1
    string accountId;          // who placed it
    string symbol;               // which stock
    OrderSide side;                 // buy or sell
    OrderType type;                   // limit or market
    double price;                       // limit price, ignored for market orders
    int remainingQuantity;                 // shares still unmatched
    OrderStatus status;                       // current lifecycle state

    Order() : price(0.0), remainingQuantity(0), status(OrderStatus::OPEN) {}
    Order(string id, string account, string sym, OrderSide s, OrderType t, double p, int qty)
        : orderId(id), accountId(account), symbol(sym), side(s), type(t), price(p), remainingQuantity(qty), status(OrderStatus::OPEN) {}
    // constructor stores every field and starts the order as OPEN

    void reduceQuantity(int amount) { remainingQuantity -= amount; } // apply a fill
};

// The result of matching a buy order against a sell order.
class Trade {
public:
    string tradeId;       // unique id, e.g. TRD1
    string buyOrderId;      // the matched buy order
    string sellOrderId;       // the matched sell order
    double price;                // execution price, the resting order's price
    int quantity;                   // shares exchanged in this trade

    Trade() : price(0.0), quantity(0) {}
    Trade(string id, string buyId, string sellId, double p, int qty)
        : tradeId(id), buyOrderId(buyId), sellOrderId(sellId), price(p), quantity(qty) {}
    // constructor stores id, both matched orders, price, and quantity
};

// Creates sequential, correctly-prefixed ids for orders and trades.
class OrderIdFactory {
    int orderCounter = 0; // running id counter for orders
    int tradeCounter = 0;   // running id counter for trades

public:
    string nextOrderId() {
        orderCounter++;                     // bump id counter
        return "ORD" + to_string(orderCounter); // e.g. ORD1
    }

    string nextTradeId() {
        tradeCounter++;                   // bump id counter
        return "TRD" + to_string(tradeCounter); // e.g. TRD1
    }
};

string toString(OrderSide side) { return side == OrderSide::BUY ? "BUY" : "SELL"; }
string toString(OrderType type) { return type == OrderType::LIMIT ? "LIMIT" : "MARKET"; }
string toString(OrderStatus status) {
    if (status == OrderStatus::OPEN) return "OPEN";
    if (status == OrderStatus::PARTIALLY_FILLED) return "PARTIALLY_FILLED";
    if (status == OrderStatus::FILLED) return "FILLED";
    return "CANCELLED";
}

string formatPrice(double value) {
    if (value == static_cast<long long>(value)) return to_string(static_cast<long long>(value)) + ".0";
    ostringstream out;
    out << value;
    return out.str();
}

int main() {
    OrderIdFactory factory;
    Account alice("Alice", 1000.0);
    alice.adjustShares("ACME", 20);
    alice.adjustCash(-250.0);
    cout << alice.accountId << " cash " << formatPrice(alice.cashBalance) << ", ACME shares " << alice.getShares("ACME") << endl;

    Order buy(factory.nextOrderId(), "Alice", "ACME", OrderSide::BUY, OrderType::LIMIT, 50.0, 10);
    Order sell(factory.nextOrderId(), "Bob", "ACME", OrderSide::SELL, OrderType::LIMIT, 50.0, 4);
    buy.reduceQuantity(4);
    buy.status = OrderStatus::PARTIALLY_FILLED;
    sell.reduceQuantity(4);
    sell.status = OrderStatus::FILLED;
    Trade trade(factory.nextTradeId(), buy.orderId, sell.orderId, sell.price, 4);

    cout << buy.orderId << " " << toString(buy.side) << " " << toString(buy.type) << " remaining " << buy.remainingQuantity << " " << toString(buy.status) << endl;
    cout << sell.orderId << " " << toString(sell.side) << " " << toString(sell.type) << " remaining " << sell.remainingQuantity << " " << toString(sell.status) << endl;
    cout << "Trade " << trade.tradeId << ": " << trade.quantity << " shares at " << formatPrice(trade.price) << endl;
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
        OrderIdFactory factory = new OrderIdFactory();
        Account alice = new Account("Alice", 1000.0);
        alice.AdjustShares("ACME", 20);
        alice.AdjustCash(-250.0);
        Console.WriteLine(alice.AccountId + " cash " + PriceFormat.Of(alice.CashBalance) + ", ACME shares " + alice.GetShares("ACME"));

        Order buy = new Order(factory.NextOrderId(), "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 50.0, 10);
        Order sell = new Order(factory.NextOrderId(), "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 4);
        buy.ReduceQuantity(4);
        buy.Status = OrderStatus.PARTIALLY_FILLED;
        sell.ReduceQuantity(4);
        sell.Status = OrderStatus.FILLED;
        Trade trade = new Trade(factory.NextTradeId(), buy.OrderId, sell.OrderId, sell.Price, 4);

        Console.WriteLine(buy.OrderId + " " + buy.Side + " " + buy.Type + " remaining " + buy.RemainingQuantity + " " + buy.Status);
        Console.WriteLine(sell.OrderId + " " + sell.Side + " " + sell.Type + " remaining " + sell.RemainingQuantity + " " + sell.Status);
        Console.WriteLine("Trade " + trade.TradeId + ": " + trade.Quantity + " shares at " + PriceFormat.Of(trade.Price));
    }
}

enum OrderSide { BUY, SELL }

enum OrderType { LIMIT, MARKET }

enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

static class PriceFormat
{
    public static string Of(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}

class Order
{
    public Order(string orderId, string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity)
    {
        OrderId = orderId;
        AccountId = accountId;
        Symbol = symbol;
        Side = side;
        Type = type;
        Price = price;
        RemainingQuantity = quantity;
        Status = OrderStatus.OPEN;
    }

    public string OrderId { get; private set; }
    public string AccountId { get; private set; }
    public string Symbol { get; private set; }
    public OrderSide Side { get; private set; }
    public OrderType Type { get; private set; }
    public double Price { get; private set; }
    public int RemainingQuantity { get; private set; }
    public OrderStatus Status { get; set; }

    public void ReduceQuantity(int amount)
    {
        RemainingQuantity -= amount;
    }
}

class Trade
{
    public Trade(string tradeId, string buyOrderId, string sellOrderId, double price, int quantity)
    {
        TradeId = tradeId;
        BuyOrderId = buyOrderId;
        SellOrderId = sellOrderId;
        Price = price;
        Quantity = quantity;
    }

    public string TradeId { get; private set; }
    public string BuyOrderId { get; private set; }
    public string SellOrderId { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }
}

class Account
{
    private readonly Dictionary<string, int> holdings = new Dictionary<string, int>();

    public Account(string accountId, double cashBalance)
    {
        AccountId = accountId;
        CashBalance = cashBalance;
    }

    public string AccountId { get; private set; }
    public double CashBalance { get; private set; }

    public void AdjustCash(double amount)
    {
        CashBalance += amount;
    }

    public int GetShares(string symbol)
    {
        int shares;
        return holdings.TryGetValue(symbol, out shares) ? shares : 0;
    }

    public void AdjustShares(string symbol, int amount)
    {
        holdings[symbol] = GetShares(symbol) + amount;
    }
}

class OrderIdFactory
{
    private int orderCounter = 0;
    private int tradeCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }

    public string NextTradeId()
    {
        tradeCounter++;
        return "TRD" + tradeCounter;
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

func main() {
	factory := &OrderIdFactory{}
	alice := NewAccount("Alice", 1000.0)
	alice.AdjustShares("ACME", 20)
	alice.AdjustCash(-250.0)
	fmt.Println(alice.GetAccountId() + " cash " + formatPrice(alice.GetCashBalance()) + ", ACME shares " + strconv.Itoa(alice.GetShares("ACME")))

	buy := NewOrder(factory.NextOrderId(), "Alice", "ACME", Buy, Limit, 50.0, 10)
	sell := NewOrder(factory.NextOrderId(), "Bob", "ACME", Sell, Limit, 50.0, 4)
	buy.ReduceQuantity(4)
	buy.SetStatus(PartiallyFilled)
	sell.ReduceQuantity(4)
	sell.SetStatus(Filled)
	trade := NewTrade(factory.NextTradeId(), buy.GetOrderId(), sell.GetOrderId(), sell.GetPrice(), 4)

	fmt.Printf("%s %s %s remaining %d %s\n", buy.GetOrderId(), buy.GetSide(), buy.GetType(), buy.GetRemainingQuantity(), buy.GetStatus())
	fmt.Printf("%s %s %s remaining %d %s\n", sell.GetOrderId(), sell.GetSide(), sell.GetType(), sell.GetRemainingQuantity(), sell.GetStatus())
	fmt.Println("Trade " + trade.GetTradeId() + ": " + strconv.Itoa(trade.GetQuantity()) + " shares at " + formatPrice(trade.GetPrice()))
}

type OrderSide int

const (
	Buy OrderSide = iota
	Sell
)

func (s OrderSide) String() string {
	if s == Buy {
		return "BUY"
	}
	return "SELL"
}

type OrderType int

const (
	Limit OrderType = iota
	Market
)

func (t OrderType) String() string {
	if t == Limit {
		return "LIMIT"
	}
	return "MARKET"
}

type OrderStatus int

const (
	Open OrderStatus = iota
	PartiallyFilled
	Filled
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Open:
		return "OPEN"
	case PartiallyFilled:
		return "PARTIALLY_FILLED"
	case Filled:
		return "FILLED"
	}
	return "CANCELLED"
}

func formatPrice(value float64) string {
	if value == math.Trunc(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

type Order struct {
	orderID           string
	accountID         string
	symbol            string
	side              OrderSide
	orderType         OrderType
	price             float64
	remainingQuantity int
	status            OrderStatus
}

func NewOrder(orderID, accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int) *Order {
	return &Order{
		orderID:           orderID,
		accountID:         accountID,
		symbol:            symbol,
		side:              side,
		orderType:         orderType,
		price:             price,
		remainingQuantity: quantity,
		status:            Open,
	}
}

func (o *Order) GetOrderId() string           { return o.orderID }
func (o *Order) GetAccountId() string         { return o.accountID }
func (o *Order) GetSymbol() string            { return o.symbol }
func (o *Order) GetSide() OrderSide           { return o.side }
func (o *Order) GetType() OrderType           { return o.orderType }
func (o *Order) GetPrice() float64            { return o.price }
func (o *Order) GetRemainingQuantity() int    { return o.remainingQuantity }
func (o *Order) ReduceQuantity(amount int)    { o.remainingQuantity -= amount }
func (o *Order) GetStatus() OrderStatus       { return o.status }
func (o *Order) SetStatus(status OrderStatus) { o.status = status }

type Trade struct {
	tradeID     string
	buyOrderID  string
	sellOrderID string
	price       float64
	quantity    int
}

func NewTrade(tradeID, buyOrderID, sellOrderID string, price float64, quantity int) *Trade {
	return &Trade{tradeID: tradeID, buyOrderID: buyOrderID, sellOrderID: sellOrderID, price: price, quantity: quantity}
}

func (t *Trade) GetTradeId() string { return t.tradeID }
func (t *Trade) GetPrice() float64  { return t.price }
func (t *Trade) GetQuantity() int   { return t.quantity }

type Account struct {
	accountID   string
	cashBalance float64
	holdings    map[string]int
}

func NewAccount(accountID string, cashBalance float64) *Account {
	return &Account{accountID: accountID, cashBalance: cashBalance, holdings: make(map[string]int)}
}

func (a *Account) GetAccountId() string                   { return a.accountID }
func (a *Account) GetCashBalance() float64                { return a.cashBalance }
func (a *Account) AdjustCash(amount float64)              { a.cashBalance += amount }
func (a *Account) GetShares(symbol string) int            { return a.holdings[symbol] }
func (a *Account) AdjustShares(symbol string, amount int) { a.holdings[symbol] += amount }

type OrderIdFactory struct {
	orderCounter int
	tradeCounter int
}

func (f *OrderIdFactory) NextOrderId() string {
	f.orderCounter++
	return "ORD" + strconv.Itoa(f.orderCounter)
}

func (f *OrderIdFactory) NextTradeId() string {
	f.tradeCounter++
	return "TRD" + strconv.Itoa(f.tradeCounter)
}

```

OrderExecutionStrategy, LimitOrderExecutionStrategy, MarketOrderExecutionStrategy, TradingObserver and ConsoleTradingObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order buyLimit = new Order("ORD1", "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8);
        Order sellLimit = new Order("ORD2", "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 5);
        Order buyMarket = new Order("ORD3", "Carol", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5);
        OrderExecutionStrategy limit = new LimitOrderExecutionStrategy();
        OrderExecutionStrategy market = new MarketOrderExecutionStrategy();

        System.out.println("Limit buy at 51.0 accepts 50.0: " + limit.priceAcceptable(buyLimit, 50.0));
        System.out.println("Limit buy at 51.0 accepts 52.0: " + limit.priceAcceptable(buyLimit, 52.0));
        System.out.println("Limit sell at 50.0 accepts 49.0: " + limit.priceAcceptable(sellLimit, 49.0));
        System.out.println("Market buy accepts 99.0: " + market.priceAcceptable(buyMarket, 99.0));
        System.out.println("Limit rests if unfilled: " + limit.restsInBookIfUnfilled());
        System.out.println("Market rests if unfilled: " + market.restsInBookIfUnfilled());

        TradingObserver observer = new ConsoleTradingObserver();
        observer.onOrderPlaced(buyLimit);
        observer.onTradeExecuted(new Trade("TRD1", "ORD1", "ORD2", 50.0, 5));
        observer.onOrderRejected("Eve", "Insufficient funds");
    }
}

// Strategy interface: the two questions that differ between order types.
interface OrderExecutionStrategy {
    boolean priceAcceptable(Order order, double restingPrice); // is this resting price tradeable for this order?
    boolean restsInBookIfUnfilled();                             // does leftover quantity wait, or cancel?
}

// A limit order only trades at its price or better, and rests if not fully filled.
class LimitOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        if (order.getSide() == OrderSide.BUY) return restingPrice <= order.getPrice();  // buyer accepts at or below their limit
        return restingPrice >= order.getPrice();                                          // seller accepts at or above their limit
    }

    @Override
    public boolean restsInBookIfUnfilled() { return true; } // unfilled quantity waits in the book
}

// A market order trades at any available price, and never rests unfilled.
class MarketOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        return true; // any price is acceptable, there is no limit
    }

    @Override
    public boolean restsInBookIfUnfilled() { return false; } // unfilled quantity simply cancels
}

// Observer interface: reacts to trading lifecycle events.
interface TradingObserver {
    void onOrderPlaced(Order order);                        // an order was accepted for matching
    void onOrderRejected(String accountId, String reason);    // an order could not be placed at all
    void onTradeExecuted(Trade trade);                          // a match produced a trade
}

// Simple observer that prints events to the console.
class ConsoleTradingObserver implements TradingObserver {
    @Override
    public void onOrderPlaced(Order order) {
        System.out.println("Order " + order.getOrderId() + " placed: " + order.getSide() + " " + order.getRemainingQuantity() + " " + order.getSymbol());
    }

    @Override
    public void onOrderRejected(String accountId, String reason) {
        System.out.println("Order rejected for " + accountId + ": " + reason);
    }

    @Override
    public void onTradeExecuted(Trade trade) {
        System.out.println("Trade " + trade.getTradeId() + " executed: " + trade.getQuantity() + " shares at " + trade.getPrice());
    }
}

enum OrderSide { BUY, SELL }
enum OrderType { LIMIT, MARKET }
enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

class Order {
    private final String orderId;
    private final String accountId;
    private final String symbol;
    private final OrderSide side;
    private final OrderType type;
    private final double price;
    private int remainingQuantity;
    private OrderStatus status;

    public Order(String orderId, String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity) {
        this.orderId = orderId;
        this.accountId = accountId;
        this.symbol = symbol;
        this.side = side;
        this.type = type;
        this.price = price;
        this.remainingQuantity = quantity;
        this.status = OrderStatus.OPEN;
    }

    public String getOrderId() { return orderId; }
    public String getAccountId() { return accountId; }
    public String getSymbol() { return symbol; }
    public OrderSide getSide() { return side; }
    public OrderType getType() { return type; }
    public double getPrice() { return price; }
    public int getRemainingQuantity() { return remainingQuantity; }
    public void reduceQuantity(int amount) { remainingQuantity -= amount; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class Trade {
    private final String tradeId;
    private final String buyOrderId;
    private final String sellOrderId;
    private final double price;
    private final int quantity;

    public Trade(String tradeId, String buyOrderId, String sellOrderId, double price, int quantity) {
        this.tradeId = tradeId;
        this.buyOrderId = buyOrderId;
        this.sellOrderId = sellOrderId;
        this.price = price;
        this.quantity = quantity;
    }

    public String getTradeId() { return tradeId; }
    public double getPrice() { return price; }
    public int getQuantity() { return quantity; }
}

```

**python**

```python
# Strategy interface: the two questions that differ between order types.
class OrderExecutionStrategy:
    def price_acceptable(self, order, resting_price): raise NotImplementedError
    def rests_in_book_if_unfilled(self): raise NotImplementedError

# A limit order only trades at its price or better, and rests if not fully filled.
class LimitOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        if order.side == OrderSide.BUY:
            return resting_price <= order.price  # buyer accepts at or below their limit
        return resting_price >= order.price  # seller accepts at or above their limit

    def rests_in_book_if_unfilled(self):
        return True  # unfilled quantity waits in the book

# A market order trades at any available price, and never rests unfilled.
class MarketOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        return True  # any price is acceptable, there is no limit

    def rests_in_book_if_unfilled(self):
        return False  # unfilled quantity simply cancels

# Observer interface: reacts to trading lifecycle events.
class TradingObserver:
    def on_order_placed(self, order): raise NotImplementedError
    def on_order_rejected(self, account_id, reason): raise NotImplementedError
    def on_trade_executed(self, trade): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleTradingObserver(TradingObserver):
    def on_order_placed(self, order):
        print(f"Order {order.order_id} placed: {order.side} {order.remaining_quantity} {order.symbol}")

    def on_order_rejected(self, account_id, reason):
        print(f"Order rejected for {account_id}: {reason}")

    def on_trade_executed(self, trade):
        print(f"Trade {trade.trade_id} executed: {trade.quantity} shares at {trade.price}")


class OrderSide:
    BUY = "BUY"
    SELL = "SELL"

class OrderType:
    LIMIT = "LIMIT"
    MARKET = "MARKET"

class OrderStatus:
    OPEN = "OPEN"
    PARTIALLY_FILLED = "PARTIALLY_FILLED"
    FILLED = "FILLED"
    CANCELLED = "CANCELLED"

class Order:
    def __init__(self, order_id, account_id, symbol, side, order_type, price, quantity):
        self.order_id = order_id
        self.account_id = account_id
        self.symbol = symbol
        self.side = side
        self.type = order_type
        self.price = price
        self.remaining_quantity = quantity
        self.status = OrderStatus.OPEN

    def reduce_quantity(self, amount):
        self.remaining_quantity -= amount

class Trade:
    def __init__(self, trade_id, buy_order_id, sell_order_id, price, quantity):
        self.trade_id = trade_id
        self.buy_order_id = buy_order_id
        self.sell_order_id = sell_order_id
        self.price = price
        self.quantity = quantity


def main():
    buy_limit = Order("ORD1", "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8)
    sell_limit = Order("ORD2", "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 5)
    buy_market = Order("ORD3", "Carol", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5)
    limit = LimitOrderExecutionStrategy()
    market = MarketOrderExecutionStrategy()

    print(f"Limit buy at 51.0 accepts 50.0: {str(limit.price_acceptable(buy_limit, 50.0)).lower()}")
    print(f"Limit buy at 51.0 accepts 52.0: {str(limit.price_acceptable(buy_limit, 52.0)).lower()}")
    print(f"Limit sell at 50.0 accepts 49.0: {str(limit.price_acceptable(sell_limit, 49.0)).lower()}")
    print(f"Market buy accepts 99.0: {str(market.price_acceptable(buy_market, 99.0)).lower()}")
    print(f"Limit rests if unfilled: {str(limit.rests_in_book_if_unfilled()).lower()}")
    print(f"Market rests if unfilled: {str(market.rests_in_book_if_unfilled()).lower()}")

    observer = ConsoleTradingObserver()
    observer.on_order_placed(buy_limit)
    observer.on_trade_executed(Trade("TRD1", "ORD1", "ORD2", 50.0, 5))
    observer.on_order_rejected("Eve", "Insufficient funds")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
#include <sstream>
#include <memory>
using namespace std;

enum class OrderSide { BUY, SELL };
enum class OrderType { LIMIT, MARKET };
enum class OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED };

string toString(OrderSide side) { return side == OrderSide::BUY ? "BUY" : "SELL"; }
string toString(OrderType type) { return type == OrderType::LIMIT ? "LIMIT" : "MARKET"; }
string toString(OrderStatus status) {
    if (status == OrderStatus::OPEN) return "OPEN";
    if (status == OrderStatus::PARTIALLY_FILLED) return "PARTIALLY_FILLED";
    if (status == OrderStatus::FILLED) return "FILLED";
    return "CANCELLED";
}

string formatPrice(double value) {
    if (value == static_cast<long long>(value)) return to_string(static_cast<long long>(value)) + ".0";
    ostringstream out;
    out << value;
    return out.str();
}

class Order {
public:
    string orderId;
    string accountId;
    string symbol;
    OrderSide side;
    OrderType type;
    double price;
    int remainingQuantity;
    OrderStatus status;

    Order() : price(0.0), remainingQuantity(0), status(OrderStatus::OPEN) {}
    Order(string id, string account, string sym, OrderSide s, OrderType t, double p, int qty)
        : orderId(id), accountId(account), symbol(sym), side(s), type(t), price(p), remainingQuantity(qty), status(OrderStatus::OPEN) {}

    void reduceQuantity(int amount) { remainingQuantity -= amount; }
};

class Trade {
public:
    string tradeId;
    string buyOrderId;
    string sellOrderId;
    double price;
    int quantity;

    Trade() : price(0.0), quantity(0) {}
    Trade(string id, string buyId, string sellId, double p, int qty)
        : tradeId(id), buyOrderId(buyId), sellOrderId(sellId), price(p), quantity(qty) {}
};

// Strategy interface: the two questions that differ between order types.
class OrderExecutionStrategy {
public:
    virtual bool priceAcceptable(const Order& order, double restingPrice) = 0;
    virtual bool restsInBookIfUnfilled() = 0;
    virtual ~OrderExecutionStrategy() {}
};

// A limit order only trades at its price or better, and rests if not fully filled.
class LimitOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        if (order.side == OrderSide::BUY) return restingPrice <= order.price; // buyer accepts at or below their limit
        return restingPrice >= order.price;                                     // seller accepts at or above their limit
    }

    bool restsInBookIfUnfilled() override { return true; } // unfilled quantity waits in the book
};

// A market order trades at any available price, and never rests unfilled.
class MarketOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        return true; // any price is acceptable, there is no limit
    }

    bool restsInBookIfUnfilled() override { return false; } // unfilled quantity simply cancels
};

// Observer interface: reacts to trading lifecycle events.
class TradingObserver {
public:
    virtual void onOrderPlaced(const Order& order) = 0;
    virtual void onOrderRejected(const string& accountId, const string& reason) = 0;
    virtual void onTradeExecuted(const Trade& trade) = 0;
    virtual ~TradingObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleTradingObserver : public TradingObserver {
public:
    void onOrderPlaced(const Order& order) override {
        cout << "Order " << order.orderId << " placed: " << toString(order.side) << " " << order.remainingQuantity << " " << order.symbol << endl;
    }
    void onOrderRejected(const string& accountId, const string& reason) override {
        cout << "Order rejected for " << accountId << ": " << reason << endl;
    }
    void onTradeExecuted(const Trade& trade) override {
        cout << "Trade " << trade.tradeId << " executed: " << trade.quantity << " shares at " << formatPrice(trade.price) << endl;
    }
};

int main() {
    Order buyLimit("ORD1", "Alice", "ACME", OrderSide::BUY, OrderType::LIMIT, 51.0, 8);
    Order sellLimit("ORD2", "Bob", "ACME", OrderSide::SELL, OrderType::LIMIT, 50.0, 5);
    Order buyMarket("ORD3", "Carol", "ACME", OrderSide::BUY, OrderType::MARKET, 0.0, 5);
    shared_ptr<OrderExecutionStrategy> limit = make_shared<LimitOrderExecutionStrategy>();
    shared_ptr<OrderExecutionStrategy> market = make_shared<MarketOrderExecutionStrategy>();

    cout << boolalpha;
    cout << "Limit buy at 51.0 accepts 50.0: " << limit->priceAcceptable(buyLimit, 50.0) << endl;
    cout << "Limit buy at 51.0 accepts 52.0: " << limit->priceAcceptable(buyLimit, 52.0) << endl;
    cout << "Limit sell at 50.0 accepts 49.0: " << limit->priceAcceptable(sellLimit, 49.0) << endl;
    cout << "Market buy accepts 99.0: " << market->priceAcceptable(buyMarket, 99.0) << endl;
    cout << "Limit rests if unfilled: " << limit->restsInBookIfUnfilled() << endl;
    cout << "Market rests if unfilled: " << market->restsInBookIfUnfilled() << endl;

    shared_ptr<TradingObserver> observer = make_shared<ConsoleTradingObserver>();
    observer->onOrderPlaced(buyLimit);
    observer->onTradeExecuted(Trade("TRD1", "ORD1", "ORD2", 50.0, 5));
    observer->onOrderRejected("Eve", "Insufficient funds");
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
        Order buyLimit = new Order("ORD1", "Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8);
        Order sellLimit = new Order("ORD2", "Bob", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 5);
        Order buyMarket = new Order("ORD3", "Carol", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5);
        OrderExecutionStrategy limit = new LimitOrderExecutionStrategy();
        OrderExecutionStrategy market = new MarketOrderExecutionStrategy();

        Console.WriteLine("Limit buy at 51.0 accepts 50.0: " + limit.PriceAcceptable(buyLimit, 50.0).ToString().ToLower());
        Console.WriteLine("Limit buy at 51.0 accepts 52.0: " + limit.PriceAcceptable(buyLimit, 52.0).ToString().ToLower());
        Console.WriteLine("Limit sell at 50.0 accepts 49.0: " + limit.PriceAcceptable(sellLimit, 49.0).ToString().ToLower());
        Console.WriteLine("Market buy accepts 99.0: " + market.PriceAcceptable(buyMarket, 99.0).ToString().ToLower());
        Console.WriteLine("Limit rests if unfilled: " + limit.RestsInBookIfUnfilled().ToString().ToLower());
        Console.WriteLine("Market rests if unfilled: " + market.RestsInBookIfUnfilled().ToString().ToLower());

        TradingObserver observer = new ConsoleTradingObserver();
        observer.OnOrderPlaced(buyLimit);
        observer.OnTradeExecuted(new Trade("TRD1", "ORD1", "ORD2", 50.0, 5));
        observer.OnOrderRejected("Eve", "Insufficient funds");
    }
}

enum OrderSide { BUY, SELL }

enum OrderType { LIMIT, MARKET }

enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

static class PriceFormat
{
    public static string Of(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}

class Order
{
    public Order(string orderId, string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity)
    {
        OrderId = orderId;
        AccountId = accountId;
        Symbol = symbol;
        Side = side;
        Type = type;
        Price = price;
        RemainingQuantity = quantity;
        Status = OrderStatus.OPEN;
    }

    public string OrderId { get; private set; }
    public string AccountId { get; private set; }
    public string Symbol { get; private set; }
    public OrderSide Side { get; private set; }
    public OrderType Type { get; private set; }
    public double Price { get; private set; }
    public int RemainingQuantity { get; private set; }
    public OrderStatus Status { get; set; }

    public void ReduceQuantity(int amount)
    {
        RemainingQuantity -= amount;
    }
}

class Trade
{
    public Trade(string tradeId, string buyOrderId, string sellOrderId, double price, int quantity)
    {
        TradeId = tradeId;
        BuyOrderId = buyOrderId;
        SellOrderId = sellOrderId;
        Price = price;
        Quantity = quantity;
    }

    public string TradeId { get; private set; }
    public string BuyOrderId { get; private set; }
    public string SellOrderId { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }
}

interface OrderExecutionStrategy
{
    bool PriceAcceptable(Order order, double restingPrice);
    bool RestsInBookIfUnfilled();
}

class LimitOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        if (order.Side == OrderSide.BUY) return restingPrice <= order.Price;
        return restingPrice >= order.Price;
    }

    public bool RestsInBookIfUnfilled()
    {
        return true;
    }
}

class MarketOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        return true;
    }

    public bool RestsInBookIfUnfilled()
    {
        return false;
    }
}

interface TradingObserver
{
    void OnOrderPlaced(Order order);
    void OnOrderRejected(string accountId, string reason);
    void OnTradeExecuted(Trade trade);
}

class ConsoleTradingObserver : TradingObserver
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " placed: " + order.Side + " " + order.RemainingQuantity + " " + order.Symbol);
    }

    public void OnOrderRejected(string accountId, string reason)
    {
        Console.WriteLine("Order rejected for " + accountId + ": " + reason);
    }

    public void OnTradeExecuted(Trade trade)
    {
        Console.WriteLine("Trade " + trade.TradeId + " executed: " + trade.Quantity + " shares at " + PriceFormat.Of(trade.Price));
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

func main() {
	buyLimit := NewOrder("ORD1", "Alice", "ACME", Buy, Limit, 51.0, 8)
	sellLimit := NewOrder("ORD2", "Bob", "ACME", Sell, Limit, 50.0, 5)
	buyMarket := NewOrder("ORD3", "Carol", "ACME", Buy, Market, 0.0, 5)
	var limit OrderExecutionStrategy = LimitOrderExecutionStrategy{}
	var market OrderExecutionStrategy = MarketOrderExecutionStrategy{}

	fmt.Printf("Limit buy at 51.0 accepts 50.0: %t\n", limit.PriceAcceptable(buyLimit, 50.0))
	fmt.Printf("Limit buy at 51.0 accepts 52.0: %t\n", limit.PriceAcceptable(buyLimit, 52.0))
	fmt.Printf("Limit sell at 50.0 accepts 49.0: %t\n", limit.PriceAcceptable(sellLimit, 49.0))
	fmt.Printf("Market buy accepts 99.0: %t\n", market.PriceAcceptable(buyMarket, 99.0))
	fmt.Printf("Limit rests if unfilled: %t\n", limit.RestsInBookIfUnfilled())
	fmt.Printf("Market rests if unfilled: %t\n", market.RestsInBookIfUnfilled())

	var observer TradingObserver = ConsoleTradingObserver{}
	observer.OnOrderPlaced(buyLimit)
	observer.OnTradeExecuted(NewTrade("TRD1", "ORD1", "ORD2", 50.0, 5))
	observer.OnOrderRejected("Eve", "Insufficient funds")
}

type OrderSide int

const (
	Buy OrderSide = iota
	Sell
)

func (s OrderSide) String() string {
	if s == Buy {
		return "BUY"
	}
	return "SELL"
}

type OrderType int

const (
	Limit OrderType = iota
	Market
)

func (t OrderType) String() string {
	if t == Limit {
		return "LIMIT"
	}
	return "MARKET"
}

type OrderStatus int

const (
	Open OrderStatus = iota
	PartiallyFilled
	Filled
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Open:
		return "OPEN"
	case PartiallyFilled:
		return "PARTIALLY_FILLED"
	case Filled:
		return "FILLED"
	}
	return "CANCELLED"
}

func formatPrice(value float64) string {
	if value == math.Trunc(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

type Order struct {
	orderID           string
	accountID         string
	symbol            string
	side              OrderSide
	orderType         OrderType
	price             float64
	remainingQuantity int
	status            OrderStatus
}

func NewOrder(orderID, accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int) *Order {
	return &Order{
		orderID:           orderID,
		accountID:         accountID,
		symbol:            symbol,
		side:              side,
		orderType:         orderType,
		price:             price,
		remainingQuantity: quantity,
		status:            Open,
	}
}

func (o *Order) GetOrderId() string           { return o.orderID }
func (o *Order) GetAccountId() string         { return o.accountID }
func (o *Order) GetSymbol() string            { return o.symbol }
func (o *Order) GetSide() OrderSide           { return o.side }
func (o *Order) GetType() OrderType           { return o.orderType }
func (o *Order) GetPrice() float64            { return o.price }
func (o *Order) GetRemainingQuantity() int    { return o.remainingQuantity }
func (o *Order) ReduceQuantity(amount int)    { o.remainingQuantity -= amount }
func (o *Order) GetStatus() OrderStatus       { return o.status }
func (o *Order) SetStatus(status OrderStatus) { o.status = status }

type Trade struct {
	tradeID     string
	buyOrderID  string
	sellOrderID string
	price       float64
	quantity    int
}

func NewTrade(tradeID, buyOrderID, sellOrderID string, price float64, quantity int) *Trade {
	return &Trade{tradeID: tradeID, buyOrderID: buyOrderID, sellOrderID: sellOrderID, price: price, quantity: quantity}
}

func (t *Trade) GetTradeId() string { return t.tradeID }
func (t *Trade) GetPrice() float64  { return t.price }
func (t *Trade) GetQuantity() int   { return t.quantity }

type OrderExecutionStrategy interface {
	PriceAcceptable(order *Order, restingPrice float64) bool
	RestsInBookIfUnfilled() bool
}

type LimitOrderExecutionStrategy struct{}

func (LimitOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	if order.GetSide() == Buy {
		return restingPrice <= order.GetPrice()
	}
	return restingPrice >= order.GetPrice()
}

func (LimitOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return true }

type MarketOrderExecutionStrategy struct{}

func (MarketOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	return true
}

func (MarketOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return false }

type TradingObserver interface {
	OnOrderPlaced(order *Order)
	OnOrderRejected(accountID, reason string)
	OnTradeExecuted(trade *Trade)
}

type ConsoleTradingObserver struct{}

func (ConsoleTradingObserver) OnOrderPlaced(order *Order) {
	fmt.Println("Order " + order.GetOrderId() + " placed: " + order.GetSide().String() + " " + strconv.Itoa(order.GetRemainingQuantity()) + " " + order.GetSymbol())
}

func (ConsoleTradingObserver) OnOrderRejected(accountID, reason string) {
	fmt.Println("Order rejected for " + accountID + ": " + reason)
}

func (ConsoleTradingObserver) OnTradeExecuted(trade *Trade) {
	fmt.Println("Trade " + trade.GetTradeId() + " executed: " + strconv.Itoa(trade.GetQuantity()) + " shares at " + formatPrice(trade.GetPrice()))
}

```

OrderBook and BrokerageService, including the core sweep-and-match algorithm:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        BrokerageService service = new BrokerageService();
        service.addObserver(new ConsoleTradingObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Account alice = new Account("Alice", 1000.0);
        Account bob = new Account("Bob", 1000.0);
        Account carol = new Account("Carol", 500.0);
        carol.adjustShares("ACME", 20);
        Account dave = new Account("Dave", 500.0);
        dave.adjustShares("ACME", 10);
        Account eve = new Account("Eve", 10.0);
        service.addAccount(alice);
        service.addAccount(bob);
        service.addAccount(carol);
        service.addAccount(dave);
        service.addAccount(eve);

        service.placeOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory);
        service.placeOrder("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory);
        service.placeOrder("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory);
        service.placeOrder("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory);

        try {
            service.placeOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory);
        } catch (InsufficientSharesException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.placeOrder("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory);
        } catch (InsufficientFundsException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// Holds every currently resting buy and sell order for one symbol.
class OrderBook {
    private final String symbol;                                              // which stock this book is for
    private final java.util.List<Order> buyOrders = new java.util.ArrayList<>();  // resting buy orders
    private final java.util.List<Order> sellOrders = new java.util.ArrayList<>();  // resting sell orders

    public OrderBook(String symbol) {
        this.symbol = symbol; // store symbol
    }

    public java.util.List<Order> getBuyOrders() { return buyOrders; }   // buy side getter
    public java.util.List<Order> getSellOrders() { return sellOrders; }   // sell side getter

    // Finds the best (lowest price, then earliest) resting sell order still open.
    public Order bestAsk() {
        Order best = null;                                          // best sell order found so far
        for (Order o : sellOrders) {                                   // scan every resting sell order
            if (o.getRemainingQuantity() <= 0) continue;                  // skip fully filled ones
            if (best == null || o.getPrice() < best.getPrice()) best = o;   // lower price wins
        }
        return best; // the cheapest resting sell order, or null if none remain
    }

    // Finds the best (highest price, then earliest) resting buy order still open.
    public Order bestBid() {
        Order best = null;                                          // best buy order found so far
        for (Order o : buyOrders) {                                    // scan every resting buy order
            if (o.getRemainingQuantity() <= 0) continue;                  // skip fully filled ones
            if (best == null || o.getPrice() > best.getPrice()) best = o;   // higher price wins
        }
        return best; // the most generous resting buy order, or null if none remain
    }
}

// Custom exceptions for the realistic failure modes.
class InsufficientFundsException extends RuntimeException {
    public InsufficientFundsException(String msg) { super(msg); }
}
class InsufficientSharesException extends RuntimeException {
    public InsufficientSharesException(String msg) { super(msg); }
}
class InvalidOrderException extends RuntimeException {
    public InvalidOrderException(String msg) { super(msg); }
}

// The core matching engine tying every piece together.
class BrokerageService {
    private final java.util.Map<String, Account> accounts = new java.util.HashMap<>();       // accountId -> Account
    private final java.util.Map<String, OrderBook> orderBooks = new java.util.HashMap<>();     // symbol -> OrderBook
    private final java.util.List<TradingObserver> observers = new java.util.ArrayList<>(); // listeners

    public void addAccount(Account account) { accounts.put(account.getAccountId(), account); } // register an account
    public void addObserver(TradingObserver observer) { observers.add(observer); }                // register a listener

    private OrderBook bookFor(String symbol) {
        return orderBooks.computeIfAbsent(symbol, OrderBook::new); // create the book on first use
    }

    private OrderExecutionStrategy strategyFor(OrderType type) {
        return type == OrderType.LIMIT ? new LimitOrderExecutionStrategy() : new MarketOrderExecutionStrategy();
    }

    // Places an order: validates funds or shares, sweeps the opposite book side for matches, then rests or cancels any remainder.
    public synchronized Order placeOrder(String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory factory) {
        Account account = accounts.get(accountId);                             // look up account
        if (side == OrderSide.BUY) {                                             // buying needs enough cash
            double estimatedCost = price * quantity; // worst case cost estimate
            if (account.getCashBalance() < estimatedCost) {                          // not enough cash
                for (TradingObserver obs : observers) obs.onOrderRejected(accountId, "Insufficient funds"); // notify
                throw new InsufficientFundsException("Not enough cash for " + accountId);
            }
        } else {                                                                    // selling needs enough shares
            if (account.getShares(symbol) < quantity) {                               // not enough shares
                for (TradingObserver obs : observers) obs.onOrderRejected(accountId, "Insufficient shares"); // notify
                throw new InsufficientSharesException("Not enough shares for " + accountId);
            }
        }
        String orderId = factory.nextOrderId();                                    // build id
        Order order = new Order(orderId, accountId, symbol, side, type, price, quantity); // build order
        OrderBook book = bookFor(symbol);                                             // this symbol's book
        OrderExecutionStrategy strategy = strategyFor(type);                             // order-type rules
        for (TradingObserver obs : observers) obs.onOrderPlaced(order);                   // notify

        while (order.getRemainingQuantity() > 0) {                                        // keep sweeping while unfilled
            Order restingMatch = side == OrderSide.BUY ? book.bestAsk() : book.bestBid();    // best available opposite order
            if (restingMatch == null || !strategy.priceAcceptable(order, restingMatch.getPrice())) break; // nothing left to match
            int fillQuantity = Math.min(order.getRemainingQuantity(), restingMatch.getRemainingQuantity()); // how much trades now
            double executionPrice = restingMatch.getPrice();                                  // always the resting order's price
            order.reduceQuantity(fillQuantity);                                                 // apply the fill to the incoming order
            restingMatch.reduceQuantity(fillQuantity);                                            // apply the fill to the resting order
            restingMatch.setStatus(restingMatch.getRemainingQuantity() == 0 ? OrderStatus.FILLED : OrderStatus.PARTIALLY_FILLED); // update resting order's status
            String buyOrderId = side == OrderSide.BUY ? order.getOrderId() : restingMatch.getOrderId();  // which side is the buyer
            String sellOrderId = side == OrderSide.BUY ? restingMatch.getOrderId() : order.getOrderId();   // which side is the seller
            Trade trade = new Trade(factory.nextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity); // record the trade
            Account buyerAccount = accounts.get(side == OrderSide.BUY ? accountId : restingMatch.getAccountId()); // the buying account
            Account sellerAccount = accounts.get(side == OrderSide.BUY ? restingMatch.getAccountId() : accountId); // the selling account
            buyerAccount.adjustCash(-executionPrice * fillQuantity);                                  // buyer pays cash
            buyerAccount.adjustShares(symbol, fillQuantity);                                            // buyer receives shares
            sellerAccount.adjustCash(executionPrice * fillQuantity);                                      // seller receives cash
            sellerAccount.adjustShares(symbol, -fillQuantity);                                              // seller gives up shares
            for (TradingObserver obs : observers) obs.onTradeExecuted(trade);                                 // notify
        }
        if (order.getRemainingQuantity() > 0) {                                            // still unfilled after sweeping
            if (strategy.restsInBookIfUnfilled()) {                                            // this order type rests
                order.setStatus(order.getRemainingQuantity() == quantity ? OrderStatus.OPEN : OrderStatus.PARTIALLY_FILLED); // open or partially filled
                (side == OrderSide.BUY ? book.getBuyOrders() : book.getSellOrders()).add(order);     // add to this order's own side
            } else {                                                                                 // this order type cancels
                order.setStatus(OrderStatus.CANCELLED);                                                // unfilled remainder cancels
            }
        } else {                                                                                    // fully filled
            order.setStatus(OrderStatus.FILLED);
        }
        return order; // hand back the final order state
    }
}

enum OrderSide { BUY, SELL }
enum OrderType { LIMIT, MARKET }
enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

class Account {
    private final String accountId;
    private double cashBalance;
    private final Map<String, Integer> holdings = new HashMap<>();

    public Account(String accountId, double cashBalance) {
        this.accountId = accountId;
        this.cashBalance = cashBalance;
    }

    public String getAccountId() { return accountId; }
    public double getCashBalance() { return cashBalance; }
    public void adjustCash(double amount) { cashBalance += amount; }
    public int getShares(String symbol) { return holdings.getOrDefault(symbol, 0); }
    public void adjustShares(String symbol, int amount) { holdings.merge(symbol, amount, Integer::sum); }
}

class Order {
    private final String orderId;
    private final String accountId;
    private final String symbol;
    private final OrderSide side;
    private final OrderType type;
    private final double price;
    private int remainingQuantity;
    private OrderStatus status;

    public Order(String orderId, String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity) {
        this.orderId = orderId;
        this.accountId = accountId;
        this.symbol = symbol;
        this.side = side;
        this.type = type;
        this.price = price;
        this.remainingQuantity = quantity;
        this.status = OrderStatus.OPEN;
    }

    public String getOrderId() { return orderId; }
    public String getAccountId() { return accountId; }
    public String getSymbol() { return symbol; }
    public OrderSide getSide() { return side; }
    public OrderType getType() { return type; }
    public double getPrice() { return price; }
    public int getRemainingQuantity() { return remainingQuantity; }
    public void reduceQuantity(int amount) { remainingQuantity -= amount; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class Trade {
    private final String tradeId;
    private final String buyOrderId;
    private final String sellOrderId;
    private final double price;
    private final int quantity;

    public Trade(String tradeId, String buyOrderId, String sellOrderId, double price, int quantity) {
        this.tradeId = tradeId;
        this.buyOrderId = buyOrderId;
        this.sellOrderId = sellOrderId;
        this.price = price;
        this.quantity = quantity;
    }

    public String getTradeId() { return tradeId; }
    public double getPrice() { return price; }
    public int getQuantity() { return quantity; }
}

class OrderIdFactory {
    private int orderCounter = 0;
    private int tradeCounter = 0;

    public String nextOrderId() {
        orderCounter++;
        return "ORD" + orderCounter;
    }

    public String nextTradeId() {
        tradeCounter++;
        return "TRD" + tradeCounter;
    }
}

interface OrderExecutionStrategy {
    boolean priceAcceptable(Order order, double restingPrice);
    boolean restsInBookIfUnfilled();
}

class LimitOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        if (order.getSide() == OrderSide.BUY) return restingPrice <= order.getPrice();
        return restingPrice >= order.getPrice();
    }

    @Override
    public boolean restsInBookIfUnfilled() { return true; }
}

class MarketOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        return true;
    }

    @Override
    public boolean restsInBookIfUnfilled() { return false; }
}

interface TradingObserver {
    void onOrderPlaced(Order order);
    void onOrderRejected(String accountId, String reason);
    void onTradeExecuted(Trade trade);
}

class ConsoleTradingObserver implements TradingObserver {
    @Override
    public void onOrderPlaced(Order order) {
        System.out.println("Order " + order.getOrderId() + " placed: " + order.getSide() + " " + order.getRemainingQuantity() + " " + order.getSymbol());
    }

    @Override
    public void onOrderRejected(String accountId, String reason) {
        System.out.println("Order rejected for " + accountId + ": " + reason);
    }

    @Override
    public void onTradeExecuted(Trade trade) {
        System.out.println("Trade " + trade.getTradeId() + " executed: " + trade.getQuantity() + " shares at " + trade.getPrice());
    }
}

```

**python**

```python
# Holds every currently resting buy and sell order for one symbol.
class OrderBook:
    def __init__(self, symbol):
        self.symbol = symbol      # which stock this book is for
        self.buy_orders = []        # resting buy orders
        self.sell_orders = []         # resting sell orders

    def best_ask(self):
        best = None                                                # best sell order found so far
        for o in self.sell_orders:                                    # scan every resting sell order
            if o.remaining_quantity <= 0:
                continue  # skip fully filled ones
            if best is None or o.price < best.price:
                best = o  # lower price wins
        return best  # the cheapest resting sell order, or None if none remain

    def best_bid(self):
        best = None                                                # best buy order found so far
        for o in self.buy_orders:                                     # scan every resting buy order
            if o.remaining_quantity <= 0:
                continue  # skip fully filled ones
            if best is None or o.price > best.price:
                best = o  # higher price wins
        return best  # the most generous resting buy order, or None if none remain

# Custom exceptions for the realistic failure modes.
class InsufficientFundsException(Exception): pass
class InsufficientSharesException(Exception): pass
class InvalidOrderException(Exception): pass

# The core matching engine tying every piece together.
class BrokerageService:
    def __init__(self):
        self.accounts = {}        # accountId -> Account
        self.order_books = {}       # symbol -> OrderBook
        self.observers = []           # listeners

    def add_account(self, account):
        self.accounts[account.account_id] = account  # register an account

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _book_for(self, symbol):
        if symbol not in self.order_books:
            self.order_books[symbol] = OrderBook(symbol)  # create the book on first use
        return self.order_books[symbol]

    def _strategy_for(self, order_type):
        return LimitOrderExecutionStrategy() if order_type == OrderType.LIMIT else MarketOrderExecutionStrategy()

    def place_order(self, account_id, symbol, side, order_type, price, quantity, factory):
        account = self.accounts[account_id]  # look up account
        if side == OrderSide.BUY:  # buying needs enough cash
            estimated_cost = price * quantity  # worst case cost estimate
            if account.cash_balance < estimated_cost:  # not enough cash
                for obs in self.observers:
                    obs.on_order_rejected(account_id, "Insufficient funds")  # notify
                raise InsufficientFundsException(f"Not enough cash for {account_id}")
        else:  # selling needs enough shares
            if account.get_shares(symbol) < quantity:  # not enough shares
                for obs in self.observers:
                    obs.on_order_rejected(account_id, "Insufficient shares")  # notify
                raise InsufficientSharesException(f"Not enough shares for {account_id}")
        order_id = factory.next_order_id()  # build id
        order = Order(order_id, account_id, symbol, side, order_type, price, quantity)  # build order
        book = self._book_for(symbol)  # this symbol's book
        strategy = self._strategy_for(order_type)  # order-type rules
        for obs in self.observers:
            obs.on_order_placed(order)  # notify

        while order.remaining_quantity > 0:  # keep sweeping while unfilled
            resting_match = book.best_ask() if side == OrderSide.BUY else book.best_bid()  # best available opposite order
            if resting_match is None or not strategy.price_acceptable(order, resting_match.price):
                break  # nothing left to match
            fill_quantity = min(order.remaining_quantity, resting_match.remaining_quantity)  # how much trades now
            execution_price = resting_match.price  # always the resting order's price
            order.reduce_quantity(fill_quantity)  # apply the fill to the incoming order
            resting_match.reduce_quantity(fill_quantity)  # apply the fill to the resting order
            resting_match.status = OrderStatus.FILLED if resting_match.remaining_quantity == 0 else OrderStatus.PARTIALLY_FILLED  # update resting order's status
            buy_order_id = order.order_id if side == OrderSide.BUY else resting_match.order_id  # which side is the buyer
            sell_order_id = resting_match.order_id if side == OrderSide.BUY else order.order_id  # which side is the seller
            trade = Trade(factory.next_trade_id(), buy_order_id, sell_order_id, execution_price, fill_quantity)  # record the trade
            buyer_account = self.accounts[account_id if side == OrderSide.BUY else resting_match.account_id]  # the buying account
            seller_account = self.accounts[resting_match.account_id if side == OrderSide.BUY else account_id]  # the selling account
            buyer_account.adjust_cash(-execution_price * fill_quantity)  # buyer pays cash
            buyer_account.adjust_shares(symbol, fill_quantity)  # buyer receives shares
            seller_account.adjust_cash(execution_price * fill_quantity)  # seller receives cash
            seller_account.adjust_shares(symbol, -fill_quantity)  # seller gives up shares
            for obs in self.observers:
                obs.on_trade_executed(trade)  # notify

        if order.remaining_quantity > 0:  # still unfilled after sweeping
            if strategy.rests_in_book_if_unfilled():  # this order type rests
                order.status = OrderStatus.OPEN if order.remaining_quantity == quantity else OrderStatus.PARTIALLY_FILLED  # open or partially filled
                (book.buy_orders if side == OrderSide.BUY else book.sell_orders).append(order)  # add to this order's own side
            else:  # this order type cancels
                order.status = OrderStatus.CANCELLED  # unfilled remainder cancels
        else:  # fully filled
            order.status = OrderStatus.FILLED
        return order  # hand back the final order state


class OrderSide:
    BUY = "BUY"
    SELL = "SELL"

class OrderType:
    LIMIT = "LIMIT"
    MARKET = "MARKET"

class OrderStatus:
    OPEN = "OPEN"
    PARTIALLY_FILLED = "PARTIALLY_FILLED"
    FILLED = "FILLED"
    CANCELLED = "CANCELLED"

class Account:
    def __init__(self, account_id, cash_balance):
        self.account_id = account_id
        self.cash_balance = cash_balance
        self.holdings = {}

    def adjust_cash(self, amount):
        self.cash_balance += amount

    def get_shares(self, symbol):
        return self.holdings.get(symbol, 0)

    def adjust_shares(self, symbol, amount):
        self.holdings[symbol] = self.holdings.get(symbol, 0) + amount

class Order:
    def __init__(self, order_id, account_id, symbol, side, order_type, price, quantity):
        self.order_id = order_id
        self.account_id = account_id
        self.symbol = symbol
        self.side = side
        self.type = order_type
        self.price = price
        self.remaining_quantity = quantity
        self.status = OrderStatus.OPEN

    def reduce_quantity(self, amount):
        self.remaining_quantity -= amount

class Trade:
    def __init__(self, trade_id, buy_order_id, sell_order_id, price, quantity):
        self.trade_id = trade_id
        self.buy_order_id = buy_order_id
        self.sell_order_id = sell_order_id
        self.price = price
        self.quantity = quantity

class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0
        self.trade_counter = 0

    def next_order_id(self):
        self.order_counter += 1
        return f"ORD{self.order_counter}"

    def next_trade_id(self):
        self.trade_counter += 1
        return f"TRD{self.trade_counter}"

class OrderExecutionStrategy:
    def price_acceptable(self, order, resting_price): raise NotImplementedError
    def rests_in_book_if_unfilled(self): raise NotImplementedError

class LimitOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        if order.side == OrderSide.BUY:
            return resting_price <= order.price
        return resting_price >= order.price

    def rests_in_book_if_unfilled(self):
        return True

class MarketOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        return True

    def rests_in_book_if_unfilled(self):
        return False

class TradingObserver:
    def on_order_placed(self, order): raise NotImplementedError
    def on_order_rejected(self, account_id, reason): raise NotImplementedError
    def on_trade_executed(self, trade): raise NotImplementedError

class ConsoleTradingObserver(TradingObserver):
    def on_order_placed(self, order):
        print(f"Order {order.order_id} placed: {order.side} {order.remaining_quantity} {order.symbol}")

    def on_order_rejected(self, account_id, reason):
        print(f"Order rejected for {account_id}: {reason}")

    def on_trade_executed(self, trade):
        print(f"Trade {trade.trade_id} executed: {trade.quantity} shares at {trade.price}")


def main():
    service = BrokerageService()
    service.add_observer(ConsoleTradingObserver())
    factory = OrderIdFactory()

    alice = Account("Alice", 1000.0)
    bob = Account("Bob", 1000.0)
    carol = Account("Carol", 500.0)
    carol.adjust_shares("ACME", 20)
    dave = Account("Dave", 500.0)
    dave.adjust_shares("ACME", 10)
    eve = Account("Eve", 10.0)
    service.add_account(alice)
    service.add_account(bob)
    service.add_account(carol)
    service.add_account(dave)
    service.add_account(eve)

    service.place_order("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory)
    service.place_order("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory)
    service.place_order("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory)
    service.place_order("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory)

    try:
        service.place_order("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory)
    except InsufficientSharesException as e:
        print(f"Caught expected: {e}")

    try:
        service.place_order("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory)
    except InsufficientFundsException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

enum class OrderSide { BUY, SELL };
enum class OrderType { LIMIT, MARKET };
enum class OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED };

string toString(OrderSide side) { return side == OrderSide::BUY ? "BUY" : "SELL"; }
string toString(OrderType type) { return type == OrderType::LIMIT ? "LIMIT" : "MARKET"; }
string toString(OrderStatus status) {
    if (status == OrderStatus::OPEN) return "OPEN";
    if (status == OrderStatus::PARTIALLY_FILLED) return "PARTIALLY_FILLED";
    if (status == OrderStatus::FILLED) return "FILLED";
    return "CANCELLED";
}

string formatPrice(double value) {
    if (value == static_cast<long long>(value)) return to_string(static_cast<long long>(value)) + ".0";
    ostringstream out;
    out << value;
    return out.str();
}

class Account {
public:
    string accountId;
    double cashBalance;
    map<string, int> holdings;

    Account() : cashBalance(0.0) {}
    Account(string id, double cash) : accountId(id), cashBalance(cash) {}

    void adjustCash(double amount) { cashBalance += amount; }
    int getShares(string symbol) { return holdings.count(symbol) ? holdings[symbol] : 0; }
    void adjustShares(string symbol, int amount) { holdings[symbol] = getShares(symbol) + amount; }
};

class Order {
public:
    string orderId;
    string accountId;
    string symbol;
    OrderSide side;
    OrderType type;
    double price;
    int remainingQuantity;
    OrderStatus status;

    Order() : price(0.0), remainingQuantity(0), status(OrderStatus::OPEN) {}
    Order(string id, string account, string sym, OrderSide s, OrderType t, double p, int qty)
        : orderId(id), accountId(account), symbol(sym), side(s), type(t), price(p), remainingQuantity(qty), status(OrderStatus::OPEN) {}

    void reduceQuantity(int amount) { remainingQuantity -= amount; }
};

class Trade {
public:
    string tradeId;
    string buyOrderId;
    string sellOrderId;
    double price;
    int quantity;

    Trade() : price(0.0), quantity(0) {}
    Trade(string id, string buyId, string sellId, double p, int qty)
        : tradeId(id), buyOrderId(buyId), sellOrderId(sellId), price(p), quantity(qty) {}
};

class OrderIdFactory {
    int orderCounter = 0;
    int tradeCounter = 0;

public:
    string nextOrderId() {
        orderCounter++;
        return "ORD" + to_string(orderCounter);
    }

    string nextTradeId() {
        tradeCounter++;
        return "TRD" + to_string(tradeCounter);
    }
};

class OrderExecutionStrategy {
public:
    virtual bool priceAcceptable(const Order& order, double restingPrice) = 0;
    virtual bool restsInBookIfUnfilled() = 0;
    virtual ~OrderExecutionStrategy() {}
};

class LimitOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        if (order.side == OrderSide::BUY) return restingPrice <= order.price;
        return restingPrice >= order.price;
    }

    bool restsInBookIfUnfilled() override { return true; }
};

class MarketOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        return true;
    }

    bool restsInBookIfUnfilled() override { return false; }
};

class TradingObserver {
public:
    virtual void onOrderPlaced(const Order& order) = 0;
    virtual void onOrderRejected(const string& accountId, const string& reason) = 0;
    virtual void onTradeExecuted(const Trade& trade) = 0;
    virtual ~TradingObserver() {}
};

class ConsoleTradingObserver : public TradingObserver {
public:
    void onOrderPlaced(const Order& order) override {
        cout << "Order " << order.orderId << " placed: " << toString(order.side) << " " << order.remainingQuantity << " " << order.symbol << endl;
    }
    void onOrderRejected(const string& accountId, const string& reason) override {
        cout << "Order rejected for " << accountId << ": " << reason << endl;
    }
    void onTradeExecuted(const Trade& trade) override {
        cout << "Trade " << trade.tradeId << " executed: " << trade.quantity << " shares at " << formatPrice(trade.price) << endl;
    }
};

// Holds every currently resting buy and sell order for one symbol.
class OrderBook {
public:
    string symbol;               // which stock this book is for
    vector<Order> buyOrders;        // resting buy orders
    vector<Order> sellOrders;         // resting sell orders

    OrderBook() {}
    OrderBook(string sym) : symbol(sym) {}

    Order* bestAsk() {
        Order* best = nullptr;                                        // best sell order found so far
        for (auto& o : sellOrders) {                                     // scan every resting sell order
            if (o.remainingQuantity <= 0) continue;                        // skip fully filled ones
            if (best == nullptr || o.price < best->price) best = &o;         // lower price wins
        }
        return best; // the cheapest resting sell order, or nullptr if none remain
    }

    Order* bestBid() {
        Order* best = nullptr;                                        // best buy order found so far
        for (auto& o : buyOrders) {                                      // scan every resting buy order
            if (o.remainingQuantity <= 0) continue;                        // skip fully filled ones
            if (best == nullptr || o.price > best->price) best = &o;         // higher price wins
        }
        return best; // the most generous resting buy order, or nullptr if none remain
    }
};

// Custom exceptions for the realistic failure modes.
class InsufficientFundsException : public runtime_error {
public: InsufficientFundsException(const string& msg) : runtime_error(msg) {}
};
class InsufficientSharesException : public runtime_error {
public: InsufficientSharesException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderException : public runtime_error {
public: InvalidOrderException(const string& msg) : runtime_error(msg) {}
};

// The core matching engine tying every piece together.
class BrokerageService {
    map<string, Account> accounts;         // accountId -> Account
    map<string, OrderBook> orderBooks;    // symbol -> OrderBook
    vector<shared_ptr<TradingObserver>> observers; // listeners

    OrderBook& bookFor(string symbol) {
        if (orderBooks.find(symbol) == orderBooks.end()) orderBooks[symbol] = OrderBook(symbol); // create on first use
        return orderBooks.at(symbol);
    }

    shared_ptr<OrderExecutionStrategy> strategyFor(OrderType type) {
        if (type == OrderType::LIMIT) return make_shared<LimitOrderExecutionStrategy>();
        return make_shared<MarketOrderExecutionStrategy>();
    }

public:
    void addAccount(Account account) { accounts.insert({account.accountId, account}); } // register an account
    void addObserver(shared_ptr<TradingObserver> observer) { observers.push_back(observer); } // register a listener

    Order placeOrder(string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory& factory) {
        Account& account = accounts.at(accountId); // look up account
        if (side == OrderSide::BUY) {                 // buying needs enough cash
            double estimatedCost = price * quantity;     // worst case cost estimate
            if (account.cashBalance < estimatedCost) {      // not enough cash
                for (auto& obs : observers) obs->onOrderRejected(accountId, "Insufficient funds"); // notify
                throw InsufficientFundsException("Not enough cash for " + accountId);
            }
        } else {                                        // selling needs enough shares
            if (account.getShares(symbol) < quantity) {     // not enough shares
                for (auto& obs : observers) obs->onOrderRejected(accountId, "Insufficient shares"); // notify
                throw InsufficientSharesException("Not enough shares for " + accountId);
            }
        }
        string orderId = factory.nextOrderId();          // build id
        Order order(orderId, accountId, symbol, side, type, price, quantity); // build order
        OrderBook& book = bookFor(symbol);                  // this symbol's book
        auto strategy = strategyFor(type);                    // order-type rules
        for (auto& obs : observers) obs->onOrderPlaced(order);  // notify

        while (order.remainingQuantity > 0) {                    // keep sweeping while unfilled
            Order* restingMatch = (side == OrderSide::BUY) ? book.bestAsk() : book.bestBid(); // best available opposite order
            if (restingMatch == nullptr || !strategy->priceAcceptable(order, restingMatch->price)) break; // nothing left to match
            int fillQuantity = min(order.remainingQuantity, restingMatch->remainingQuantity); // how much trades now
            double executionPrice = restingMatch->price;              // always the resting order's price
            order.reduceQuantity(fillQuantity);                          // apply the fill to the incoming order
            restingMatch->reduceQuantity(fillQuantity);                    // apply the fill to the resting order
            restingMatch->status = (restingMatch->remainingQuantity == 0) ? OrderStatus::FILLED : OrderStatus::PARTIALLY_FILLED; // update resting order's status
            string buyOrderId = (side == OrderSide::BUY) ? order.orderId : restingMatch->orderId;   // which side is the buyer
            string sellOrderId = (side == OrderSide::BUY) ? restingMatch->orderId : order.orderId;    // which side is the seller
            Trade trade(factory.nextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity);  // record the trade
            Account& buyerAccount = accounts.at((side == OrderSide::BUY) ? accountId : restingMatch->accountId);  // the buying account
            Account& sellerAccount = accounts.at((side == OrderSide::BUY) ? restingMatch->accountId : accountId);   // the selling account
            buyerAccount.adjustCash(-executionPrice * fillQuantity);          // buyer pays cash
            buyerAccount.adjustShares(symbol, fillQuantity);                    // buyer receives shares
            sellerAccount.adjustCash(executionPrice * fillQuantity);              // seller receives cash
            sellerAccount.adjustShares(symbol, -fillQuantity);                     // seller gives up shares
            for (auto& obs : observers) obs->onTradeExecuted(trade);                 // notify
        }
        if (order.remainingQuantity > 0) {                                      // still unfilled after sweeping
            if (strategy->restsInBookIfUnfilled()) {                              // this order type rests
                order.status = (order.remainingQuantity == quantity) ? OrderStatus::OPEN : OrderStatus::PARTIALLY_FILLED; // open or partially filled
                (side == OrderSide::BUY ? book.buyOrders : book.sellOrders).push_back(order); // add to this order's own side
            } else {                                                                // this order type cancels
                order.status = OrderStatus::CANCELLED;                                // unfilled remainder cancels
            }
        } else {                                                                   // fully filled
            order.status = OrderStatus::FILLED;
        }
        return order; // hand back the final order state
    }
};

int main() {
    BrokerageService service;
    service.addObserver(make_shared<ConsoleTradingObserver>());
    OrderIdFactory factory;

    Account alice("Alice", 1000.0);
    Account bob("Bob", 1000.0);
    Account carol("Carol", 500.0);
    carol.adjustShares("ACME", 20);
    Account dave("Dave", 500.0);
    dave.adjustShares("ACME", 10);
    Account eve("Eve", 10.0);
    service.addAccount(alice);
    service.addAccount(bob);
    service.addAccount(carol);
    service.addAccount(dave);
    service.addAccount(eve);

    service.placeOrder("Carol", "ACME", OrderSide::SELL, OrderType::LIMIT, 50.0, 10, factory);
    service.placeOrder("Dave", "ACME", OrderSide::SELL, OrderType::LIMIT, 52.0, 5, factory);
    service.placeOrder("Alice", "ACME", OrderSide::BUY, OrderType::LIMIT, 51.0, 8, factory);
    service.placeOrder("Bob", "ACME", OrderSide::BUY, OrderType::MARKET, 0.0, 5, factory);

    try {
        service.placeOrder("Carol", "ACME", OrderSide::SELL, OrderType::LIMIT, 55.0, 100, factory);
    } catch (InsufficientSharesException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.placeOrder("Eve", "ACME", OrderSide::BUY, OrderType::LIMIT, 52.0, 5, factory);
    } catch (InsufficientFundsException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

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
        BrokerageService service = new BrokerageService();
        service.AddObserver(new ConsoleTradingObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Account alice = new Account("Alice", 1000.0);
        Account bob = new Account("Bob", 1000.0);
        Account carol = new Account("Carol", 500.0);
        carol.AdjustShares("ACME", 20);
        Account dave = new Account("Dave", 500.0);
        dave.AdjustShares("ACME", 10);
        Account eve = new Account("Eve", 10.0);
        service.AddAccount(alice);
        service.AddAccount(bob);
        service.AddAccount(carol);
        service.AddAccount(dave);
        service.AddAccount(eve);

        service.PlaceOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory);
        service.PlaceOrder("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory);
        service.PlaceOrder("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory);
        service.PlaceOrder("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory);

        try
        {
            service.PlaceOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory);
        }
        catch (InsufficientSharesException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.PlaceOrder("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory);
        }
        catch (InsufficientFundsException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

enum OrderSide { BUY, SELL }

enum OrderType { LIMIT, MARKET }

enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

static class PriceFormat
{
    public static string Of(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}

class Order
{
    public Order(string orderId, string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity)
    {
        OrderId = orderId;
        AccountId = accountId;
        Symbol = symbol;
        Side = side;
        Type = type;
        Price = price;
        RemainingQuantity = quantity;
        Status = OrderStatus.OPEN;
    }

    public string OrderId { get; private set; }
    public string AccountId { get; private set; }
    public string Symbol { get; private set; }
    public OrderSide Side { get; private set; }
    public OrderType Type { get; private set; }
    public double Price { get; private set; }
    public int RemainingQuantity { get; private set; }
    public OrderStatus Status { get; set; }

    public void ReduceQuantity(int amount)
    {
        RemainingQuantity -= amount;
    }
}

class Trade
{
    public Trade(string tradeId, string buyOrderId, string sellOrderId, double price, int quantity)
    {
        TradeId = tradeId;
        BuyOrderId = buyOrderId;
        SellOrderId = sellOrderId;
        Price = price;
        Quantity = quantity;
    }

    public string TradeId { get; private set; }
    public string BuyOrderId { get; private set; }
    public string SellOrderId { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }
}

class Account
{
    private readonly Dictionary<string, int> holdings = new Dictionary<string, int>();

    public Account(string accountId, double cashBalance)
    {
        AccountId = accountId;
        CashBalance = cashBalance;
    }

    public string AccountId { get; private set; }
    public double CashBalance { get; private set; }

    public void AdjustCash(double amount)
    {
        CashBalance += amount;
    }

    public int GetShares(string symbol)
    {
        int shares;
        return holdings.TryGetValue(symbol, out shares) ? shares : 0;
    }

    public void AdjustShares(string symbol, int amount)
    {
        holdings[symbol] = GetShares(symbol) + amount;
    }
}

class OrderIdFactory
{
    private int orderCounter = 0;
    private int tradeCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }

    public string NextTradeId()
    {
        tradeCounter++;
        return "TRD" + tradeCounter;
    }
}

interface OrderExecutionStrategy
{
    bool PriceAcceptable(Order order, double restingPrice);
    bool RestsInBookIfUnfilled();
}

class LimitOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        if (order.Side == OrderSide.BUY) return restingPrice <= order.Price;
        return restingPrice >= order.Price;
    }

    public bool RestsInBookIfUnfilled()
    {
        return true;
    }
}

class MarketOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        return true;
    }

    public bool RestsInBookIfUnfilled()
    {
        return false;
    }
}

interface TradingObserver
{
    void OnOrderPlaced(Order order);
    void OnOrderRejected(string accountId, string reason);
    void OnTradeExecuted(Trade trade);
}

class ConsoleTradingObserver : TradingObserver
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " placed: " + order.Side + " " + order.RemainingQuantity + " " + order.Symbol);
    }

    public void OnOrderRejected(string accountId, string reason)
    {
        Console.WriteLine("Order rejected for " + accountId + ": " + reason);
    }

    public void OnTradeExecuted(Trade trade)
    {
        Console.WriteLine("Trade " + trade.TradeId + " executed: " + trade.Quantity + " shares at " + PriceFormat.Of(trade.Price));
    }
}

class OrderBook
{
    private readonly List<Order> buyOrders = new List<Order>();
    private readonly List<Order> sellOrders = new List<Order>();

    public OrderBook(string symbol)
    {
        Symbol = symbol;
    }

    public string Symbol { get; private set; }
    public List<Order> BuyOrders { get { return buyOrders; } }
    public List<Order> SellOrders { get { return sellOrders; } }

    public Order BestAsk()
    {
        Order best = null;
        foreach (Order o in sellOrders)
        {
            if (o.RemainingQuantity <= 0) continue;
            if (best == null || o.Price < best.Price) best = o;
        }
        return best;
    }

    public Order BestBid()
    {
        Order best = null;
        foreach (Order o in buyOrders)
        {
            if (o.RemainingQuantity <= 0) continue;
            if (best == null || o.Price > best.Price) best = o;
        }
        return best;
    }
}

class InsufficientFundsException : Exception
{
    public InsufficientFundsException(string msg) : base(msg) { }
}

class InsufficientSharesException : Exception
{
    public InsufficientSharesException(string msg) : base(msg) { }
}

class InvalidOrderException : Exception
{
    public InvalidOrderException(string msg) : base(msg) { }
}

class BrokerageService
{
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();
    private readonly Dictionary<string, OrderBook> orderBooks = new Dictionary<string, OrderBook>();
    private readonly List<TradingObserver> observers = new List<TradingObserver>();
    private readonly object sync = new object();

    public void AddAccount(Account account)
    {
        accounts[account.AccountId] = account;
    }

    public void AddObserver(TradingObserver observer)
    {
        observers.Add(observer);
    }

    private OrderBook BookFor(string symbol)
    {
        OrderBook book;
        if (!orderBooks.TryGetValue(symbol, out book))
        {
            book = new OrderBook(symbol);
            orderBooks[symbol] = book;
        }
        return book;
    }

    private OrderExecutionStrategy StrategyFor(OrderType type)
    {
        if (type == OrderType.LIMIT) return new LimitOrderExecutionStrategy();
        return new MarketOrderExecutionStrategy();
    }

    public Order PlaceOrder(string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory factory)
    {
        lock (sync)
        {
            Account account = accounts[accountId];
            if (side == OrderSide.BUY)
            {
                double estimatedCost = price * quantity;
                if (account.CashBalance < estimatedCost)
                {
                    foreach (TradingObserver obs in observers) obs.OnOrderRejected(accountId, "Insufficient funds");
                    throw new InsufficientFundsException("Not enough cash for " + accountId);
                }
            }
            else
            {
                if (account.GetShares(symbol) < quantity)
                {
                    foreach (TradingObserver obs in observers) obs.OnOrderRejected(accountId, "Insufficient shares");
                    throw new InsufficientSharesException("Not enough shares for " + accountId);
                }
            }
            string orderId = factory.NextOrderId();
            Order order = new Order(orderId, accountId, symbol, side, type, price, quantity);
            OrderBook book = BookFor(symbol);
            OrderExecutionStrategy strategy = StrategyFor(type);
            foreach (TradingObserver obs in observers) obs.OnOrderPlaced(order);

            while (order.RemainingQuantity > 0)
            {
                Order restingMatch = side == OrderSide.BUY ? book.BestAsk() : book.BestBid();
                if (restingMatch == null || !strategy.PriceAcceptable(order, restingMatch.Price)) break;
                int fillQuantity = Math.Min(order.RemainingQuantity, restingMatch.RemainingQuantity);
                double executionPrice = restingMatch.Price;
                order.ReduceQuantity(fillQuantity);
                restingMatch.ReduceQuantity(fillQuantity);
                restingMatch.Status = restingMatch.RemainingQuantity == 0 ? OrderStatus.FILLED : OrderStatus.PARTIALLY_FILLED;
                string buyOrderId = side == OrderSide.BUY ? order.OrderId : restingMatch.OrderId;
                string sellOrderId = side == OrderSide.BUY ? restingMatch.OrderId : order.OrderId;
                Trade trade = new Trade(factory.NextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity);
                Account buyerAccount = accounts[side == OrderSide.BUY ? accountId : restingMatch.AccountId];
                Account sellerAccount = accounts[side == OrderSide.BUY ? restingMatch.AccountId : accountId];
                buyerAccount.AdjustCash(-executionPrice * fillQuantity);
                buyerAccount.AdjustShares(symbol, fillQuantity);
                sellerAccount.AdjustCash(executionPrice * fillQuantity);
                sellerAccount.AdjustShares(symbol, -fillQuantity);
                foreach (TradingObserver obs in observers) obs.OnTradeExecuted(trade);
            }
            if (order.RemainingQuantity > 0)
            {
                if (strategy.RestsInBookIfUnfilled())
                {
                    order.Status = order.RemainingQuantity == quantity ? OrderStatus.OPEN : OrderStatus.PARTIALLY_FILLED;
                    (side == OrderSide.BUY ? book.BuyOrders : book.SellOrders).Add(order);
                }
                else
                {
                    order.Status = OrderStatus.CANCELLED;
                }
            }
            else
            {
                order.Status = OrderStatus.FILLED;
            }
            return order;
        }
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
	"sync"
)

func main() {
	service := NewBrokerageService()
	service.AddObserver(ConsoleTradingObserver{})
	factory := &OrderIdFactory{}

	alice := NewAccount("Alice", 1000.0)
	bob := NewAccount("Bob", 1000.0)
	carol := NewAccount("Carol", 500.0)
	carol.AdjustShares("ACME", 20)
	dave := NewAccount("Dave", 500.0)
	dave.AdjustShares("ACME", 10)
	eve := NewAccount("Eve", 10.0)
	service.AddAccount(alice)
	service.AddAccount(bob)
	service.AddAccount(carol)
	service.AddAccount(dave)
	service.AddAccount(eve)

	service.PlaceOrder("Carol", "ACME", Sell, Limit, 50.0, 10, factory)
	service.PlaceOrder("Dave", "ACME", Sell, Limit, 52.0, 5, factory)
	service.PlaceOrder("Alice", "ACME", Buy, Limit, 51.0, 8, factory)
	service.PlaceOrder("Bob", "ACME", Buy, Market, 0.0, 5, factory)

	if _, err := service.PlaceOrder("Carol", "ACME", Sell, Limit, 55.0, 100, factory); err != nil {
		if e, ok := err.(*InsufficientSharesException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if _, err := service.PlaceOrder("Eve", "ACME", Buy, Limit, 52.0, 5, factory); err != nil {
		if e, ok := err.(*InsufficientFundsException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}

type OrderSide int

const (
	Buy OrderSide = iota
	Sell
)

func (s OrderSide) String() string {
	if s == Buy {
		return "BUY"
	}
	return "SELL"
}

type OrderType int

const (
	Limit OrderType = iota
	Market
)

func (t OrderType) String() string {
	if t == Limit {
		return "LIMIT"
	}
	return "MARKET"
}

type OrderStatus int

const (
	Open OrderStatus = iota
	PartiallyFilled
	Filled
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Open:
		return "OPEN"
	case PartiallyFilled:
		return "PARTIALLY_FILLED"
	case Filled:
		return "FILLED"
	}
	return "CANCELLED"
}

func formatPrice(value float64) string {
	if value == math.Trunc(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

type Order struct {
	orderID           string
	accountID         string
	symbol            string
	side              OrderSide
	orderType         OrderType
	price             float64
	remainingQuantity int
	status            OrderStatus
}

func NewOrder(orderID, accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int) *Order {
	return &Order{
		orderID:           orderID,
		accountID:         accountID,
		symbol:            symbol,
		side:              side,
		orderType:         orderType,
		price:             price,
		remainingQuantity: quantity,
		status:            Open,
	}
}

func (o *Order) GetOrderId() string           { return o.orderID }
func (o *Order) GetAccountId() string         { return o.accountID }
func (o *Order) GetSymbol() string            { return o.symbol }
func (o *Order) GetSide() OrderSide           { return o.side }
func (o *Order) GetType() OrderType           { return o.orderType }
func (o *Order) GetPrice() float64            { return o.price }
func (o *Order) GetRemainingQuantity() int    { return o.remainingQuantity }
func (o *Order) ReduceQuantity(amount int)    { o.remainingQuantity -= amount }
func (o *Order) GetStatus() OrderStatus       { return o.status }
func (o *Order) SetStatus(status OrderStatus) { o.status = status }

type Trade struct {
	tradeID     string
	buyOrderID  string
	sellOrderID string
	price       float64
	quantity    int
}

func NewTrade(tradeID, buyOrderID, sellOrderID string, price float64, quantity int) *Trade {
	return &Trade{tradeID: tradeID, buyOrderID: buyOrderID, sellOrderID: sellOrderID, price: price, quantity: quantity}
}

func (t *Trade) GetTradeId() string { return t.tradeID }
func (t *Trade) GetPrice() float64  { return t.price }
func (t *Trade) GetQuantity() int   { return t.quantity }

type Account struct {
	accountID   string
	cashBalance float64
	holdings    map[string]int
}

func NewAccount(accountID string, cashBalance float64) *Account {
	return &Account{accountID: accountID, cashBalance: cashBalance, holdings: make(map[string]int)}
}

func (a *Account) GetAccountId() string                   { return a.accountID }
func (a *Account) GetCashBalance() float64                { return a.cashBalance }
func (a *Account) AdjustCash(amount float64)              { a.cashBalance += amount }
func (a *Account) GetShares(symbol string) int            { return a.holdings[symbol] }
func (a *Account) AdjustShares(symbol string, amount int) { a.holdings[symbol] += amount }

type OrderIdFactory struct {
	orderCounter int
	tradeCounter int
}

func (f *OrderIdFactory) NextOrderId() string {
	f.orderCounter++
	return "ORD" + strconv.Itoa(f.orderCounter)
}

func (f *OrderIdFactory) NextTradeId() string {
	f.tradeCounter++
	return "TRD" + strconv.Itoa(f.tradeCounter)
}

type OrderExecutionStrategy interface {
	PriceAcceptable(order *Order, restingPrice float64) bool
	RestsInBookIfUnfilled() bool
}

type LimitOrderExecutionStrategy struct{}

func (LimitOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	if order.GetSide() == Buy {
		return restingPrice <= order.GetPrice()
	}
	return restingPrice >= order.GetPrice()
}

func (LimitOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return true }

type MarketOrderExecutionStrategy struct{}

func (MarketOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	return true
}

func (MarketOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return false }

type TradingObserver interface {
	OnOrderPlaced(order *Order)
	OnOrderRejected(accountID, reason string)
	OnTradeExecuted(trade *Trade)
}

type ConsoleTradingObserver struct{}

func (ConsoleTradingObserver) OnOrderPlaced(order *Order) {
	fmt.Println("Order " + order.GetOrderId() + " placed: " + order.GetSide().String() + " " + strconv.Itoa(order.GetRemainingQuantity()) + " " + order.GetSymbol())
}

func (ConsoleTradingObserver) OnOrderRejected(accountID, reason string) {
	fmt.Println("Order rejected for " + accountID + ": " + reason)
}

func (ConsoleTradingObserver) OnTradeExecuted(trade *Trade) {
	fmt.Println("Trade " + trade.GetTradeId() + " executed: " + strconv.Itoa(trade.GetQuantity()) + " shares at " + formatPrice(trade.GetPrice()))
}

type OrderBook struct {
	symbol     string
	buyOrders  []*Order
	sellOrders []*Order
}

func NewOrderBook(symbol string) *OrderBook {
	return &OrderBook{symbol: symbol}
}

func (b *OrderBook) GetBuyOrders() []*Order  { return b.buyOrders }
func (b *OrderBook) GetSellOrders() []*Order { return b.sellOrders }

func (b *OrderBook) BestAsk() *Order {
	var best *Order
	for _, o := range b.sellOrders {
		if o.GetRemainingQuantity() <= 0 {
			continue
		}
		if best == nil || o.GetPrice() < best.GetPrice() {
			best = o
		}
	}
	return best
}

func (b *OrderBook) BestBid() *Order {
	var best *Order
	for _, o := range b.buyOrders {
		if o.GetRemainingQuantity() <= 0 {
			continue
		}
		if best == nil || o.GetPrice() > best.GetPrice() {
			best = o
		}
	}
	return best
}

type InsufficientFundsException struct{ msg string }

func (e *InsufficientFundsException) Error() string { return e.msg }

type InsufficientSharesException struct{ msg string }

func (e *InsufficientSharesException) Error() string { return e.msg }

type InvalidOrderException struct{ msg string }

func (e *InvalidOrderException) Error() string { return e.msg }

func minInt(a, b int) int {
	if a < b {
		return a
	}
	return b
}

type BrokerageService struct {
	mu         sync.Mutex
	accounts   map[string]*Account
	orderBooks map[string]*OrderBook
	observers  []TradingObserver
}

func NewBrokerageService() *BrokerageService {
	return &BrokerageService{accounts: make(map[string]*Account), orderBooks: make(map[string]*OrderBook)}
}

func (s *BrokerageService) AddAccount(account *Account) {
	s.accounts[account.GetAccountId()] = account
}

func (s *BrokerageService) AddObserver(observer TradingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *BrokerageService) bookFor(symbol string) *OrderBook {
	book, ok := s.orderBooks[symbol]
	if !ok {
		book = NewOrderBook(symbol)
		s.orderBooks[symbol] = book
	}
	return book
}

func (s *BrokerageService) strategyFor(orderType OrderType) OrderExecutionStrategy {
	if orderType == Limit {
		return LimitOrderExecutionStrategy{}
	}
	return MarketOrderExecutionStrategy{}
}

func (s *BrokerageService) PlaceOrder(accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int, factory *OrderIdFactory) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	account := s.accounts[accountID]
	if side == Buy {
		estimatedCost := price * float64(quantity)
		if account.GetCashBalance() < estimatedCost {
			for _, obs := range s.observers {
				obs.OnOrderRejected(accountID, "Insufficient funds")
			}
			return nil, &InsufficientFundsException{"Not enough cash for " + accountID}
		}
	} else {
		if account.GetShares(symbol) < quantity {
			for _, obs := range s.observers {
				obs.OnOrderRejected(accountID, "Insufficient shares")
			}
			return nil, &InsufficientSharesException{"Not enough shares for " + accountID}
		}
	}
	orderID := factory.NextOrderId()
	order := NewOrder(orderID, accountID, symbol, side, orderType, price, quantity)
	book := s.bookFor(symbol)
	strategy := s.strategyFor(orderType)
	for _, obs := range s.observers {
		obs.OnOrderPlaced(order)
	}

	for order.GetRemainingQuantity() > 0 {
		var restingMatch *Order
		if side == Buy {
			restingMatch = book.BestAsk()
		} else {
			restingMatch = book.BestBid()
		}
		if restingMatch == nil || !strategy.PriceAcceptable(order, restingMatch.GetPrice()) {
			break
		}
		fillQuantity := minInt(order.GetRemainingQuantity(), restingMatch.GetRemainingQuantity())
		executionPrice := restingMatch.GetPrice()
		order.ReduceQuantity(fillQuantity)
		restingMatch.ReduceQuantity(fillQuantity)
		if restingMatch.GetRemainingQuantity() == 0 {
			restingMatch.SetStatus(Filled)
		} else {
			restingMatch.SetStatus(PartiallyFilled)
		}
		buyOrderID, sellOrderID := order.GetOrderId(), restingMatch.GetOrderId()
		buyerID, sellerID := accountID, restingMatch.GetAccountId()
		if side == Sell {
			buyOrderID, sellOrderID = sellOrderID, buyOrderID
			buyerID, sellerID = sellerID, buyerID
		}
		trade := NewTrade(factory.NextTradeId(), buyOrderID, sellOrderID, executionPrice, fillQuantity)
		buyerAccount := s.accounts[buyerID]
		sellerAccount := s.accounts[sellerID]
		buyerAccount.AdjustCash(-executionPrice * float64(fillQuantity))
		buyerAccount.AdjustShares(symbol, fillQuantity)
		sellerAccount.AdjustCash(executionPrice * float64(fillQuantity))
		sellerAccount.AdjustShares(symbol, -fillQuantity)
		for _, obs := range s.observers {
			obs.OnTradeExecuted(trade)
		}
	}
	if order.GetRemainingQuantity() > 0 {
		if strategy.RestsInBookIfUnfilled() {
			if order.GetRemainingQuantity() == quantity {
				order.SetStatus(Open)
			} else {
				order.SetStatus(PartiallyFilled)
			}
			if side == Buy {
				book.buyOrders = append(book.buyOrders, order)
			} else {
				book.sellOrders = append(book.sellOrders, order)
			}
		} else {
			order.SetStatus(Cancelled)
		}
	} else {
		order.SetStatus(Filled)
	}
	return order, nil
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating resting limit orders, a limit-order match, a market-order sweep across two price levels, and both an insufficient-shares and an insufficient-funds rejection:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        BrokerageService service = new BrokerageService();
        service.addObserver(new ConsoleTradingObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Account alice = new Account("Alice", 1000.0);
        Account bob = new Account("Bob", 1000.0);
        Account carol = new Account("Carol", 500.0);
        carol.adjustShares("ACME", 20);
        Account dave = new Account("Dave", 500.0);
        dave.adjustShares("ACME", 10);
        Account eve = new Account("Eve", 10.0);
        service.addAccount(alice);
        service.addAccount(bob);
        service.addAccount(carol);
        service.addAccount(dave);
        service.addAccount(eve);

        service.placeOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory);
        service.placeOrder("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory);
        service.placeOrder("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory);
        service.placeOrder("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory);

        try {
            service.placeOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory);
        } catch (InsufficientSharesException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.placeOrder("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory);
        } catch (InsufficientFundsException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

enum OrderSide { BUY, SELL }
enum OrderType { LIMIT, MARKET }
enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

class Account {
    private final String accountId;
    private double cashBalance;
    private final Map<String, Integer> holdings = new HashMap<>();

    public Account(String accountId, double cashBalance) {
        this.accountId = accountId;
        this.cashBalance = cashBalance;
    }

    public String getAccountId() { return accountId; }
    public double getCashBalance() { return cashBalance; }
    public void adjustCash(double amount) { cashBalance += amount; }
    public int getShares(String symbol) { return holdings.getOrDefault(symbol, 0); }
    public void adjustShares(String symbol, int amount) { holdings.merge(symbol, amount, Integer::sum); }
}

class Order {
    private final String orderId;
    private final String accountId;
    private final String symbol;
    private final OrderSide side;
    private final OrderType type;
    private final double price;
    private int remainingQuantity;
    private OrderStatus status;

    public Order(String orderId, String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity) {
        this.orderId = orderId;
        this.accountId = accountId;
        this.symbol = symbol;
        this.side = side;
        this.type = type;
        this.price = price;
        this.remainingQuantity = quantity;
        this.status = OrderStatus.OPEN;
    }

    public String getOrderId() { return orderId; }
    public String getAccountId() { return accountId; }
    public String getSymbol() { return symbol; }
    public OrderSide getSide() { return side; }
    public OrderType getType() { return type; }
    public double getPrice() { return price; }
    public int getRemainingQuantity() { return remainingQuantity; }
    public void reduceQuantity(int amount) { remainingQuantity -= amount; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class Trade {
    private final String tradeId;
    private final String buyOrderId;
    private final String sellOrderId;
    private final double price;
    private final int quantity;

    public Trade(String tradeId, String buyOrderId, String sellOrderId, double price, int quantity) {
        this.tradeId = tradeId;
        this.buyOrderId = buyOrderId;
        this.sellOrderId = sellOrderId;
        this.price = price;
        this.quantity = quantity;
    }

    public String getTradeId() { return tradeId; }
    public double getPrice() { return price; }
    public int getQuantity() { return quantity; }
}

class OrderIdFactory {
    private int orderCounter = 0;
    private int tradeCounter = 0;

    public String nextOrderId() {
        orderCounter++;
        return "ORD" + orderCounter;
    }

    public String nextTradeId() {
        tradeCounter++;
        return "TRD" + tradeCounter;
    }
}

interface OrderExecutionStrategy {
    boolean priceAcceptable(Order order, double restingPrice);
    boolean restsInBookIfUnfilled();
}

class LimitOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        if (order.getSide() == OrderSide.BUY) return restingPrice <= order.getPrice();
        return restingPrice >= order.getPrice();
    }

    @Override
    public boolean restsInBookIfUnfilled() { return true; }
}

class MarketOrderExecutionStrategy implements OrderExecutionStrategy {
    @Override
    public boolean priceAcceptable(Order order, double restingPrice) {
        return true;
    }

    @Override
    public boolean restsInBookIfUnfilled() { return false; }
}

interface TradingObserver {
    void onOrderPlaced(Order order);
    void onOrderRejected(String accountId, String reason);
    void onTradeExecuted(Trade trade);
}

class ConsoleTradingObserver implements TradingObserver {
    @Override
    public void onOrderPlaced(Order order) {
        System.out.println("Order " + order.getOrderId() + " placed: " + order.getSide() + " " + order.getRemainingQuantity() + " " + order.getSymbol());
    }

    @Override
    public void onOrderRejected(String accountId, String reason) {
        System.out.println("Order rejected for " + accountId + ": " + reason);
    }

    @Override
    public void onTradeExecuted(Trade trade) {
        System.out.println("Trade " + trade.getTradeId() + " executed: " + trade.getQuantity() + " shares at " + trade.getPrice());
    }
}

class OrderBook {
    private final String symbol;
    private final List<Order> buyOrders = new ArrayList<>();
    private final List<Order> sellOrders = new ArrayList<>();

    public OrderBook(String symbol) {
        this.symbol = symbol;
    }

    public List<Order> getBuyOrders() { return buyOrders; }
    public List<Order> getSellOrders() { return sellOrders; }

    public Order bestAsk() {
        Order best = null;
        for (Order o : sellOrders) {
            if (o.getRemainingQuantity() <= 0) continue;
            if (best == null || o.getPrice() < best.getPrice()) best = o;
        }
        return best;
    }

    public Order bestBid() {
        Order best = null;
        for (Order o : buyOrders) {
            if (o.getRemainingQuantity() <= 0) continue;
            if (best == null || o.getPrice() > best.getPrice()) best = o;
        }
        return best;
    }
}

class InsufficientFundsException extends RuntimeException {
    public InsufficientFundsException(String msg) { super(msg); }
}
class InsufficientSharesException extends RuntimeException {
    public InsufficientSharesException(String msg) { super(msg); }
}
class InvalidOrderException extends RuntimeException {
    public InvalidOrderException(String msg) { super(msg); }
}

class BrokerageService {
    private final Map<String, Account> accounts = new HashMap<>();
    private final Map<String, OrderBook> orderBooks = new HashMap<>();
    private final List<TradingObserver> observers = new ArrayList<>();

    public void addAccount(Account account) { accounts.put(account.getAccountId(), account); }
    public void addObserver(TradingObserver observer) { observers.add(observer); }

    private OrderBook bookFor(String symbol) {
        return orderBooks.computeIfAbsent(symbol, OrderBook::new);
    }

    private OrderExecutionStrategy strategyFor(OrderType type) {
        return type == OrderType.LIMIT ? new LimitOrderExecutionStrategy() : new MarketOrderExecutionStrategy();
    }

    public synchronized Order placeOrder(String accountId, String symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory factory) {
        Account account = accounts.get(accountId);
        if (side == OrderSide.BUY) {
            double estimatedCost = price * quantity;
            if (account.getCashBalance() < estimatedCost) {
                for (TradingObserver obs : observers) obs.onOrderRejected(accountId, "Insufficient funds");
                throw new InsufficientFundsException("Not enough cash for " + accountId);
            }
        } else {
            if (account.getShares(symbol) < quantity) {
                for (TradingObserver obs : observers) obs.onOrderRejected(accountId, "Insufficient shares");
                throw new InsufficientSharesException("Not enough shares for " + accountId);
            }
        }
        String orderId = factory.nextOrderId();
        Order order = new Order(orderId, accountId, symbol, side, type, price, quantity);
        OrderBook book = bookFor(symbol);
        OrderExecutionStrategy strategy = strategyFor(type);
        for (TradingObserver obs : observers) obs.onOrderPlaced(order);

        while (order.getRemainingQuantity() > 0) {
            Order restingMatch = side == OrderSide.BUY ? book.bestAsk() : book.bestBid();
            if (restingMatch == null || !strategy.priceAcceptable(order, restingMatch.getPrice())) break;
            int fillQuantity = Math.min(order.getRemainingQuantity(), restingMatch.getRemainingQuantity());
            double executionPrice = restingMatch.getPrice();
            order.reduceQuantity(fillQuantity);
            restingMatch.reduceQuantity(fillQuantity);
            restingMatch.setStatus(restingMatch.getRemainingQuantity() == 0 ? OrderStatus.FILLED : OrderStatus.PARTIALLY_FILLED);
            String buyOrderId = side == OrderSide.BUY ? order.getOrderId() : restingMatch.getOrderId();
            String sellOrderId = side == OrderSide.BUY ? restingMatch.getOrderId() : order.getOrderId();
            Trade trade = new Trade(factory.nextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity);
            Account buyerAccount = accounts.get(side == OrderSide.BUY ? accountId : restingMatch.getAccountId());
            Account sellerAccount = accounts.get(side == OrderSide.BUY ? restingMatch.getAccountId() : accountId);
            buyerAccount.adjustCash(-executionPrice * fillQuantity);
            buyerAccount.adjustShares(symbol, fillQuantity);
            sellerAccount.adjustCash(executionPrice * fillQuantity);
            sellerAccount.adjustShares(symbol, -fillQuantity);
            for (TradingObserver obs : observers) obs.onTradeExecuted(trade);
        }
        if (order.getRemainingQuantity() > 0) {
            if (strategy.restsInBookIfUnfilled()) {
                order.setStatus(order.getRemainingQuantity() == quantity ? OrderStatus.OPEN : OrderStatus.PARTIALLY_FILLED);
                (side == OrderSide.BUY ? book.getBuyOrders() : book.getSellOrders()).add(order);
            } else {
                order.setStatus(OrderStatus.CANCELLED);
            }
        } else {
            order.setStatus(OrderStatus.FILLED);
        }
        return order;
    }
}
```

**python**

```python
class OrderSide:
    BUY = "BUY"
    SELL = "SELL"

class OrderType:
    LIMIT = "LIMIT"
    MARKET = "MARKET"

class OrderStatus:
    OPEN = "OPEN"
    PARTIALLY_FILLED = "PARTIALLY_FILLED"
    FILLED = "FILLED"
    CANCELLED = "CANCELLED"

class Account:
    def __init__(self, account_id, cash_balance):
        self.account_id = account_id
        self.cash_balance = cash_balance
        self.holdings = {}

    def adjust_cash(self, amount):
        self.cash_balance += amount

    def get_shares(self, symbol):
        return self.holdings.get(symbol, 0)

    def adjust_shares(self, symbol, amount):
        self.holdings[symbol] = self.holdings.get(symbol, 0) + amount

class Order:
    def __init__(self, order_id, account_id, symbol, side, order_type, price, quantity):
        self.order_id = order_id
        self.account_id = account_id
        self.symbol = symbol
        self.side = side
        self.type = order_type
        self.price = price
        self.remaining_quantity = quantity
        self.status = OrderStatus.OPEN

    def reduce_quantity(self, amount):
        self.remaining_quantity -= amount

class Trade:
    def __init__(self, trade_id, buy_order_id, sell_order_id, price, quantity):
        self.trade_id = trade_id
        self.buy_order_id = buy_order_id
        self.sell_order_id = sell_order_id
        self.price = price
        self.quantity = quantity

class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0
        self.trade_counter = 0

    def next_order_id(self):
        self.order_counter += 1
        return f"ORD{self.order_counter}"

    def next_trade_id(self):
        self.trade_counter += 1
        return f"TRD{self.trade_counter}"

class OrderExecutionStrategy:
    def price_acceptable(self, order, resting_price): raise NotImplementedError
    def rests_in_book_if_unfilled(self): raise NotImplementedError

class LimitOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        if order.side == OrderSide.BUY:
            return resting_price <= order.price
        return resting_price >= order.price

    def rests_in_book_if_unfilled(self):
        return True

class MarketOrderExecutionStrategy(OrderExecutionStrategy):
    def price_acceptable(self, order, resting_price):
        return True

    def rests_in_book_if_unfilled(self):
        return False

class TradingObserver:
    def on_order_placed(self, order): raise NotImplementedError
    def on_order_rejected(self, account_id, reason): raise NotImplementedError
    def on_trade_executed(self, trade): raise NotImplementedError

class ConsoleTradingObserver(TradingObserver):
    def on_order_placed(self, order):
        print(f"Order {order.order_id} placed: {order.side} {order.remaining_quantity} {order.symbol}")

    def on_order_rejected(self, account_id, reason):
        print(f"Order rejected for {account_id}: {reason}")

    def on_trade_executed(self, trade):
        print(f"Trade {trade.trade_id} executed: {trade.quantity} shares at {trade.price}")

class OrderBook:
    def __init__(self, symbol):
        self.symbol = symbol
        self.buy_orders = []
        self.sell_orders = []

    def best_ask(self):
        best = None
        for o in self.sell_orders:
            if o.remaining_quantity <= 0:
                continue
            if best is None or o.price < best.price:
                best = o
        return best

    def best_bid(self):
        best = None
        for o in self.buy_orders:
            if o.remaining_quantity <= 0:
                continue
            if best is None or o.price > best.price:
                best = o
        return best

class InsufficientFundsException(Exception): pass
class InsufficientSharesException(Exception): pass
class InvalidOrderException(Exception): pass

class BrokerageService:
    def __init__(self):
        self.accounts = {}
        self.order_books = {}
        self.observers = []

    def add_account(self, account):
        self.accounts[account.account_id] = account

    def add_observer(self, observer):
        self.observers.append(observer)

    def _book_for(self, symbol):
        if symbol not in self.order_books:
            self.order_books[symbol] = OrderBook(symbol)
        return self.order_books[symbol]

    def _strategy_for(self, order_type):
        return LimitOrderExecutionStrategy() if order_type == OrderType.LIMIT else MarketOrderExecutionStrategy()

    def place_order(self, account_id, symbol, side, order_type, price, quantity, factory):
        account = self.accounts[account_id]
        if side == OrderSide.BUY:
            estimated_cost = price * quantity
            if account.cash_balance < estimated_cost:
                for obs in self.observers:
                    obs.on_order_rejected(account_id, "Insufficient funds")
                raise InsufficientFundsException(f"Not enough cash for {account_id}")
        else:
            if account.get_shares(symbol) < quantity:
                for obs in self.observers:
                    obs.on_order_rejected(account_id, "Insufficient shares")
                raise InsufficientSharesException(f"Not enough shares for {account_id}")
        order_id = factory.next_order_id()
        order = Order(order_id, account_id, symbol, side, order_type, price, quantity)
        book = self._book_for(symbol)
        strategy = self._strategy_for(order_type)
        for obs in self.observers:
            obs.on_order_placed(order)

        while order.remaining_quantity > 0:
            resting_match = book.best_ask() if side == OrderSide.BUY else book.best_bid()
            if resting_match is None or not strategy.price_acceptable(order, resting_match.price):
                break
            fill_quantity = min(order.remaining_quantity, resting_match.remaining_quantity)
            execution_price = resting_match.price
            order.reduce_quantity(fill_quantity)
            resting_match.reduce_quantity(fill_quantity)
            resting_match.status = OrderStatus.FILLED if resting_match.remaining_quantity == 0 else OrderStatus.PARTIALLY_FILLED
            buy_order_id = order.order_id if side == OrderSide.BUY else resting_match.order_id
            sell_order_id = resting_match.order_id if side == OrderSide.BUY else order.order_id
            trade = Trade(factory.next_trade_id(), buy_order_id, sell_order_id, execution_price, fill_quantity)
            buyer_account = self.accounts[account_id if side == OrderSide.BUY else resting_match.account_id]
            seller_account = self.accounts[resting_match.account_id if side == OrderSide.BUY else account_id]
            buyer_account.adjust_cash(-execution_price * fill_quantity)
            buyer_account.adjust_shares(symbol, fill_quantity)
            seller_account.adjust_cash(execution_price * fill_quantity)
            seller_account.adjust_shares(symbol, -fill_quantity)
            for obs in self.observers:
                obs.on_trade_executed(trade)

        if order.remaining_quantity > 0:
            if strategy.rests_in_book_if_unfilled():
                order.status = OrderStatus.OPEN if order.remaining_quantity == quantity else OrderStatus.PARTIALLY_FILLED
                (book.buy_orders if side == OrderSide.BUY else book.sell_orders).append(order)
            else:
                order.status = OrderStatus.CANCELLED
        else:
            order.status = OrderStatus.FILLED
        return order

def main():
    service = BrokerageService()
    service.add_observer(ConsoleTradingObserver())
    factory = OrderIdFactory()

    alice = Account("Alice", 1000.0)
    bob = Account("Bob", 1000.0)
    carol = Account("Carol", 500.0)
    carol.adjust_shares("ACME", 20)
    dave = Account("Dave", 500.0)
    dave.adjust_shares("ACME", 10)
    eve = Account("Eve", 10.0)
    service.add_account(alice)
    service.add_account(bob)
    service.add_account(carol)
    service.add_account(dave)
    service.add_account(eve)

    service.place_order("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory)
    service.place_order("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory)
    service.place_order("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory)
    service.place_order("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory)

    try:
        service.place_order("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory)
    except InsufficientSharesException as e:
        print(f"Caught expected: {e}")

    try:
        service.place_order("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory)
    except InsufficientFundsException as e:
        print(f"Caught expected: {e}")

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
#include <algorithm>
#include <stdexcept>
#include <sstream>
using namespace std;

enum class OrderSide { BUY, SELL };
enum class OrderType { LIMIT, MARKET };
enum class OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED };

string toString(OrderSide side) { return side == OrderSide::BUY ? "BUY" : "SELL"; }
string toString(OrderType type) { return type == OrderType::LIMIT ? "LIMIT" : "MARKET"; }
string toString(OrderStatus status) {
    if (status == OrderStatus::OPEN) return "OPEN";
    if (status == OrderStatus::PARTIALLY_FILLED) return "PARTIALLY_FILLED";
    if (status == OrderStatus::FILLED) return "FILLED";
    return "CANCELLED";
}

string formatPrice(double value) {
    if (value == static_cast<long long>(value)) return to_string(static_cast<long long>(value)) + ".0";
    ostringstream out;
    out << value;
    return out.str();
}

class Account {
public:
    string accountId;
    double cashBalance;
    map<string, int> holdings;

    Account() : cashBalance(0.0) {}
    Account(string id, double cash) : accountId(id), cashBalance(cash) {}

    void adjustCash(double amount) { cashBalance += amount; }
    int getShares(string symbol) { return holdings.count(symbol) ? holdings[symbol] : 0; }
    void adjustShares(string symbol, int amount) { holdings[symbol] = getShares(symbol) + amount; }
};

class Order {
public:
    string orderId;
    string accountId;
    string symbol;
    OrderSide side;
    OrderType type;
    double price;
    int remainingQuantity;
    OrderStatus status;

    Order() : price(0.0), remainingQuantity(0), status(OrderStatus::OPEN) {}
    Order(string id, string account, string sym, OrderSide s, OrderType t, double p, int qty)
        : orderId(id), accountId(account), symbol(sym), side(s), type(t), price(p), remainingQuantity(qty), status(OrderStatus::OPEN) {}

    void reduceQuantity(int amount) { remainingQuantity -= amount; }
};

class Trade {
public:
    string tradeId;
    string buyOrderId;
    string sellOrderId;
    double price;
    int quantity;

    Trade() : price(0.0), quantity(0) {}
    Trade(string id, string buyId, string sellId, double p, int qty)
        : tradeId(id), buyOrderId(buyId), sellOrderId(sellId), price(p), quantity(qty) {}
};

class OrderIdFactory {
    int orderCounter = 0;
    int tradeCounter = 0;

public:
    string nextOrderId() {
        orderCounter++;
        return "ORD" + to_string(orderCounter);
    }

    string nextTradeId() {
        tradeCounter++;
        return "TRD" + to_string(tradeCounter);
    }
};

class OrderExecutionStrategy {
public:
    virtual bool priceAcceptable(const Order& order, double restingPrice) = 0;
    virtual bool restsInBookIfUnfilled() = 0;
    virtual ~OrderExecutionStrategy() {}
};

class LimitOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        if (order.side == OrderSide::BUY) return restingPrice <= order.price;
        return restingPrice >= order.price;
    }

    bool restsInBookIfUnfilled() override { return true; }
};

class MarketOrderExecutionStrategy : public OrderExecutionStrategy {
public:
    bool priceAcceptable(const Order& order, double restingPrice) override {
        return true;
    }

    bool restsInBookIfUnfilled() override { return false; }
};

class TradingObserver {
public:
    virtual void onOrderPlaced(const Order& order) = 0;
    virtual void onOrderRejected(const string& accountId, const string& reason) = 0;
    virtual void onTradeExecuted(const Trade& trade) = 0;
    virtual ~TradingObserver() {}
};

class ConsoleTradingObserver : public TradingObserver {
public:
    void onOrderPlaced(const Order& order) override {
        cout << "Order " << order.orderId << " placed: " << toString(order.side) << " " << order.remainingQuantity << " " << order.symbol << endl;
    }
    void onOrderRejected(const string& accountId, const string& reason) override {
        cout << "Order rejected for " << accountId << ": " << reason << endl;
    }
    void onTradeExecuted(const Trade& trade) override {
        cout << "Trade " << trade.tradeId << " executed: " << trade.quantity << " shares at " << formatPrice(trade.price) << endl;
    }
};

class OrderBook {
public:
    string symbol;
    vector<Order> buyOrders;
    vector<Order> sellOrders;

    OrderBook() {}
    OrderBook(string sym) : symbol(sym) {}

    Order* bestAsk() {
        Order* best = nullptr;
        for (auto& o : sellOrders) {
            if (o.remainingQuantity <= 0) continue;
            if (best == nullptr || o.price < best->price) best = &o;
        }
        return best;
    }

    Order* bestBid() {
        Order* best = nullptr;
        for (auto& o : buyOrders) {
            if (o.remainingQuantity <= 0) continue;
            if (best == nullptr || o.price > best->price) best = &o;
        }
        return best;
    }
};

class InsufficientFundsException : public runtime_error {
public: InsufficientFundsException(const string& msg) : runtime_error(msg) {}
};
class InsufficientSharesException : public runtime_error {
public: InsufficientSharesException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderException : public runtime_error {
public: InvalidOrderException(const string& msg) : runtime_error(msg) {}
};

class BrokerageService {
    map<string, Account> accounts;
    map<string, OrderBook> orderBooks;
    vector<shared_ptr<TradingObserver>> observers;

    OrderBook& bookFor(string symbol) {
        if (orderBooks.find(symbol) == orderBooks.end()) orderBooks[symbol] = OrderBook(symbol);
        return orderBooks.at(symbol);
    }

    shared_ptr<OrderExecutionStrategy> strategyFor(OrderType type) {
        if (type == OrderType::LIMIT) return make_shared<LimitOrderExecutionStrategy>();
        return make_shared<MarketOrderExecutionStrategy>();
    }

public:
    void addAccount(Account account) { accounts.insert({account.accountId, account}); }
    void addObserver(shared_ptr<TradingObserver> observer) { observers.push_back(observer); }

    Order placeOrder(string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory& factory) {
        Account& account = accounts.at(accountId);
        if (side == OrderSide::BUY) {
            double estimatedCost = price * quantity;
            if (account.cashBalance < estimatedCost) {
                for (auto& obs : observers) obs->onOrderRejected(accountId, "Insufficient funds");
                throw InsufficientFundsException("Not enough cash for " + accountId);
            }
        } else {
            if (account.getShares(symbol) < quantity) {
                for (auto& obs : observers) obs->onOrderRejected(accountId, "Insufficient shares");
                throw InsufficientSharesException("Not enough shares for " + accountId);
            }
        }
        string orderId = factory.nextOrderId();
        Order order(orderId, accountId, symbol, side, type, price, quantity);
        OrderBook& book = bookFor(symbol);
        auto strategy = strategyFor(type);
        for (auto& obs : observers) obs->onOrderPlaced(order);

        while (order.remainingQuantity > 0) {
            Order* restingMatch = (side == OrderSide::BUY) ? book.bestAsk() : book.bestBid();
            if (restingMatch == nullptr || !strategy->priceAcceptable(order, restingMatch->price)) break;
            int fillQuantity = min(order.remainingQuantity, restingMatch->remainingQuantity);
            double executionPrice = restingMatch->price;
            order.reduceQuantity(fillQuantity);
            restingMatch->reduceQuantity(fillQuantity);
            restingMatch->status = (restingMatch->remainingQuantity == 0) ? OrderStatus::FILLED : OrderStatus::PARTIALLY_FILLED;
            string buyOrderId = (side == OrderSide::BUY) ? order.orderId : restingMatch->orderId;
            string sellOrderId = (side == OrderSide::BUY) ? restingMatch->orderId : order.orderId;
            Trade trade(factory.nextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity);
            Account& buyerAccount = accounts.at((side == OrderSide::BUY) ? accountId : restingMatch->accountId);
            Account& sellerAccount = accounts.at((side == OrderSide::BUY) ? restingMatch->accountId : accountId);
            buyerAccount.adjustCash(-executionPrice * fillQuantity);
            buyerAccount.adjustShares(symbol, fillQuantity);
            sellerAccount.adjustCash(executionPrice * fillQuantity);
            sellerAccount.adjustShares(symbol, -fillQuantity);
            for (auto& obs : observers) obs->onTradeExecuted(trade);
        }
        if (order.remainingQuantity > 0) {
            if (strategy->restsInBookIfUnfilled()) {
                order.status = (order.remainingQuantity == quantity) ? OrderStatus::OPEN : OrderStatus::PARTIALLY_FILLED;
                (side == OrderSide::BUY ? book.buyOrders : book.sellOrders).push_back(order);
            } else {
                order.status = OrderStatus::CANCELLED;
            }
        } else {
            order.status = OrderStatus::FILLED;
        }
        return order;
    }
};

int main() {
    BrokerageService service;
    service.addObserver(make_shared<ConsoleTradingObserver>());
    OrderIdFactory factory;

    Account alice("Alice", 1000.0);
    Account bob("Bob", 1000.0);
    Account carol("Carol", 500.0);
    carol.adjustShares("ACME", 20);
    Account dave("Dave", 500.0);
    dave.adjustShares("ACME", 10);
    Account eve("Eve", 10.0);
    service.addAccount(alice);
    service.addAccount(bob);
    service.addAccount(carol);
    service.addAccount(dave);
    service.addAccount(eve);

    service.placeOrder("Carol", "ACME", OrderSide::SELL, OrderType::LIMIT, 50.0, 10, factory);
    service.placeOrder("Dave", "ACME", OrderSide::SELL, OrderType::LIMIT, 52.0, 5, factory);
    service.placeOrder("Alice", "ACME", OrderSide::BUY, OrderType::LIMIT, 51.0, 8, factory);
    service.placeOrder("Bob", "ACME", OrderSide::BUY, OrderType::MARKET, 0.0, 5, factory);

    try {
        service.placeOrder("Carol", "ACME", OrderSide::SELL, OrderType::LIMIT, 55.0, 100, factory);
    } catch (InsufficientSharesException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.placeOrder("Eve", "ACME", OrderSide::BUY, OrderType::LIMIT, 52.0, 5, factory);
    } catch (InsufficientFundsException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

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
        BrokerageService service = new BrokerageService();
        service.AddObserver(new ConsoleTradingObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Account alice = new Account("Alice", 1000.0);
        Account bob = new Account("Bob", 1000.0);
        Account carol = new Account("Carol", 500.0);
        carol.AdjustShares("ACME", 20);
        Account dave = new Account("Dave", 500.0);
        dave.AdjustShares("ACME", 10);
        Account eve = new Account("Eve", 10.0);
        service.AddAccount(alice);
        service.AddAccount(bob);
        service.AddAccount(carol);
        service.AddAccount(dave);
        service.AddAccount(eve);

        service.PlaceOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 50.0, 10, factory);
        service.PlaceOrder("Dave", "ACME", OrderSide.SELL, OrderType.LIMIT, 52.0, 5, factory);
        service.PlaceOrder("Alice", "ACME", OrderSide.BUY, OrderType.LIMIT, 51.0, 8, factory);
        service.PlaceOrder("Bob", "ACME", OrderSide.BUY, OrderType.MARKET, 0.0, 5, factory);

        try
        {
            service.PlaceOrder("Carol", "ACME", OrderSide.SELL, OrderType.LIMIT, 55.0, 100, factory);
        }
        catch (InsufficientSharesException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.PlaceOrder("Eve", "ACME", OrderSide.BUY, OrderType.LIMIT, 52.0, 5, factory);
        }
        catch (InsufficientFundsException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

enum OrderSide { BUY, SELL }

enum OrderType { LIMIT, MARKET }

enum OrderStatus { OPEN, PARTIALLY_FILLED, FILLED, CANCELLED }

static class PriceFormat
{
    public static string Of(double value)
    {
        if (value == Math.Floor(value) && Math.Abs(value) < 1e7)
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString("R", CultureInfo.InvariantCulture);
    }
}

class Order
{
    public Order(string orderId, string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity)
    {
        OrderId = orderId;
        AccountId = accountId;
        Symbol = symbol;
        Side = side;
        Type = type;
        Price = price;
        RemainingQuantity = quantity;
        Status = OrderStatus.OPEN;
    }

    public string OrderId { get; private set; }
    public string AccountId { get; private set; }
    public string Symbol { get; private set; }
    public OrderSide Side { get; private set; }
    public OrderType Type { get; private set; }
    public double Price { get; private set; }
    public int RemainingQuantity { get; private set; }
    public OrderStatus Status { get; set; }

    public void ReduceQuantity(int amount)
    {
        RemainingQuantity -= amount;
    }
}

class Trade
{
    public Trade(string tradeId, string buyOrderId, string sellOrderId, double price, int quantity)
    {
        TradeId = tradeId;
        BuyOrderId = buyOrderId;
        SellOrderId = sellOrderId;
        Price = price;
        Quantity = quantity;
    }

    public string TradeId { get; private set; }
    public string BuyOrderId { get; private set; }
    public string SellOrderId { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }
}

class Account
{
    private readonly Dictionary<string, int> holdings = new Dictionary<string, int>();

    public Account(string accountId, double cashBalance)
    {
        AccountId = accountId;
        CashBalance = cashBalance;
    }

    public string AccountId { get; private set; }
    public double CashBalance { get; private set; }

    public void AdjustCash(double amount)
    {
        CashBalance += amount;
    }

    public int GetShares(string symbol)
    {
        int shares;
        return holdings.TryGetValue(symbol, out shares) ? shares : 0;
    }

    public void AdjustShares(string symbol, int amount)
    {
        holdings[symbol] = GetShares(symbol) + amount;
    }
}

class OrderIdFactory
{
    private int orderCounter = 0;
    private int tradeCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }

    public string NextTradeId()
    {
        tradeCounter++;
        return "TRD" + tradeCounter;
    }
}

interface OrderExecutionStrategy
{
    bool PriceAcceptable(Order order, double restingPrice);
    bool RestsInBookIfUnfilled();
}

class LimitOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        if (order.Side == OrderSide.BUY) return restingPrice <= order.Price;
        return restingPrice >= order.Price;
    }

    public bool RestsInBookIfUnfilled()
    {
        return true;
    }
}

class MarketOrderExecutionStrategy : OrderExecutionStrategy
{
    public bool PriceAcceptable(Order order, double restingPrice)
    {
        return true;
    }

    public bool RestsInBookIfUnfilled()
    {
        return false;
    }
}

interface TradingObserver
{
    void OnOrderPlaced(Order order);
    void OnOrderRejected(string accountId, string reason);
    void OnTradeExecuted(Trade trade);
}

class ConsoleTradingObserver : TradingObserver
{
    public void OnOrderPlaced(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " placed: " + order.Side + " " + order.RemainingQuantity + " " + order.Symbol);
    }

    public void OnOrderRejected(string accountId, string reason)
    {
        Console.WriteLine("Order rejected for " + accountId + ": " + reason);
    }

    public void OnTradeExecuted(Trade trade)
    {
        Console.WriteLine("Trade " + trade.TradeId + " executed: " + trade.Quantity + " shares at " + PriceFormat.Of(trade.Price));
    }
}

class OrderBook
{
    private readonly List<Order> buyOrders = new List<Order>();
    private readonly List<Order> sellOrders = new List<Order>();

    public OrderBook(string symbol)
    {
        Symbol = symbol;
    }

    public string Symbol { get; private set; }
    public List<Order> BuyOrders { get { return buyOrders; } }
    public List<Order> SellOrders { get { return sellOrders; } }

    public Order BestAsk()
    {
        Order best = null;
        foreach (Order o in sellOrders)
        {
            if (o.RemainingQuantity <= 0) continue;
            if (best == null || o.Price < best.Price) best = o;
        }
        return best;
    }

    public Order BestBid()
    {
        Order best = null;
        foreach (Order o in buyOrders)
        {
            if (o.RemainingQuantity <= 0) continue;
            if (best == null || o.Price > best.Price) best = o;
        }
        return best;
    }
}

class InsufficientFundsException : Exception
{
    public InsufficientFundsException(string msg) : base(msg) { }
}

class InsufficientSharesException : Exception
{
    public InsufficientSharesException(string msg) : base(msg) { }
}

class InvalidOrderException : Exception
{
    public InvalidOrderException(string msg) : base(msg) { }
}

class BrokerageService
{
    private readonly Dictionary<string, Account> accounts = new Dictionary<string, Account>();
    private readonly Dictionary<string, OrderBook> orderBooks = new Dictionary<string, OrderBook>();
    private readonly List<TradingObserver> observers = new List<TradingObserver>();
    private readonly object sync = new object();

    public void AddAccount(Account account)
    {
        accounts[account.AccountId] = account;
    }

    public void AddObserver(TradingObserver observer)
    {
        observers.Add(observer);
    }

    private OrderBook BookFor(string symbol)
    {
        OrderBook book;
        if (!orderBooks.TryGetValue(symbol, out book))
        {
            book = new OrderBook(symbol);
            orderBooks[symbol] = book;
        }
        return book;
    }

    private OrderExecutionStrategy StrategyFor(OrderType type)
    {
        if (type == OrderType.LIMIT) return new LimitOrderExecutionStrategy();
        return new MarketOrderExecutionStrategy();
    }

    public Order PlaceOrder(string accountId, string symbol, OrderSide side, OrderType type, double price, int quantity, OrderIdFactory factory)
    {
        lock (sync)
        {
            Account account = accounts[accountId];
            if (side == OrderSide.BUY)
            {
                double estimatedCost = price * quantity;
                if (account.CashBalance < estimatedCost)
                {
                    foreach (TradingObserver obs in observers) obs.OnOrderRejected(accountId, "Insufficient funds");
                    throw new InsufficientFundsException("Not enough cash for " + accountId);
                }
            }
            else
            {
                if (account.GetShares(symbol) < quantity)
                {
                    foreach (TradingObserver obs in observers) obs.OnOrderRejected(accountId, "Insufficient shares");
                    throw new InsufficientSharesException("Not enough shares for " + accountId);
                }
            }
            string orderId = factory.NextOrderId();
            Order order = new Order(orderId, accountId, symbol, side, type, price, quantity);
            OrderBook book = BookFor(symbol);
            OrderExecutionStrategy strategy = StrategyFor(type);
            foreach (TradingObserver obs in observers) obs.OnOrderPlaced(order);

            while (order.RemainingQuantity > 0)
            {
                Order restingMatch = side == OrderSide.BUY ? book.BestAsk() : book.BestBid();
                if (restingMatch == null || !strategy.PriceAcceptable(order, restingMatch.Price)) break;
                int fillQuantity = Math.Min(order.RemainingQuantity, restingMatch.RemainingQuantity);
                double executionPrice = restingMatch.Price;
                order.ReduceQuantity(fillQuantity);
                restingMatch.ReduceQuantity(fillQuantity);
                restingMatch.Status = restingMatch.RemainingQuantity == 0 ? OrderStatus.FILLED : OrderStatus.PARTIALLY_FILLED;
                string buyOrderId = side == OrderSide.BUY ? order.OrderId : restingMatch.OrderId;
                string sellOrderId = side == OrderSide.BUY ? restingMatch.OrderId : order.OrderId;
                Trade trade = new Trade(factory.NextTradeId(), buyOrderId, sellOrderId, executionPrice, fillQuantity);
                Account buyerAccount = accounts[side == OrderSide.BUY ? accountId : restingMatch.AccountId];
                Account sellerAccount = accounts[side == OrderSide.BUY ? restingMatch.AccountId : accountId];
                buyerAccount.AdjustCash(-executionPrice * fillQuantity);
                buyerAccount.AdjustShares(symbol, fillQuantity);
                sellerAccount.AdjustCash(executionPrice * fillQuantity);
                sellerAccount.AdjustShares(symbol, -fillQuantity);
                foreach (TradingObserver obs in observers) obs.OnTradeExecuted(trade);
            }
            if (order.RemainingQuantity > 0)
            {
                if (strategy.RestsInBookIfUnfilled())
                {
                    order.Status = order.RemainingQuantity == quantity ? OrderStatus.OPEN : OrderStatus.PARTIALLY_FILLED;
                    (side == OrderSide.BUY ? book.BuyOrders : book.SellOrders).Add(order);
                }
                else
                {
                    order.Status = OrderStatus.CANCELLED;
                }
            }
            else
            {
                order.Status = OrderStatus.FILLED;
            }
            return order;
        }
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
	"sync"
)

func main() {
	service := NewBrokerageService()
	service.AddObserver(ConsoleTradingObserver{})
	factory := &OrderIdFactory{}

	alice := NewAccount("Alice", 1000.0)
	bob := NewAccount("Bob", 1000.0)
	carol := NewAccount("Carol", 500.0)
	carol.AdjustShares("ACME", 20)
	dave := NewAccount("Dave", 500.0)
	dave.AdjustShares("ACME", 10)
	eve := NewAccount("Eve", 10.0)
	service.AddAccount(alice)
	service.AddAccount(bob)
	service.AddAccount(carol)
	service.AddAccount(dave)
	service.AddAccount(eve)

	service.PlaceOrder("Carol", "ACME", Sell, Limit, 50.0, 10, factory)
	service.PlaceOrder("Dave", "ACME", Sell, Limit, 52.0, 5, factory)
	service.PlaceOrder("Alice", "ACME", Buy, Limit, 51.0, 8, factory)
	service.PlaceOrder("Bob", "ACME", Buy, Market, 0.0, 5, factory)

	if _, err := service.PlaceOrder("Carol", "ACME", Sell, Limit, 55.0, 100, factory); err != nil {
		if e, ok := err.(*InsufficientSharesException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if _, err := service.PlaceOrder("Eve", "ACME", Buy, Limit, 52.0, 5, factory); err != nil {
		if e, ok := err.(*InsufficientFundsException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}

type OrderSide int

const (
	Buy OrderSide = iota
	Sell
)

func (s OrderSide) String() string {
	if s == Buy {
		return "BUY"
	}
	return "SELL"
}

type OrderType int

const (
	Limit OrderType = iota
	Market
)

func (t OrderType) String() string {
	if t == Limit {
		return "LIMIT"
	}
	return "MARKET"
}

type OrderStatus int

const (
	Open OrderStatus = iota
	PartiallyFilled
	Filled
	Cancelled
)

func (s OrderStatus) String() string {
	switch s {
	case Open:
		return "OPEN"
	case PartiallyFilled:
		return "PARTIALLY_FILLED"
	case Filled:
		return "FILLED"
	}
	return "CANCELLED"
}

func formatPrice(value float64) string {
	if value == math.Trunc(value) && math.Abs(value) < 1e7 {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'g', -1, 64)
}

type Order struct {
	orderID           string
	accountID         string
	symbol            string
	side              OrderSide
	orderType         OrderType
	price             float64
	remainingQuantity int
	status            OrderStatus
}

func NewOrder(orderID, accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int) *Order {
	return &Order{
		orderID:           orderID,
		accountID:         accountID,
		symbol:            symbol,
		side:              side,
		orderType:         orderType,
		price:             price,
		remainingQuantity: quantity,
		status:            Open,
	}
}

func (o *Order) GetOrderId() string           { return o.orderID }
func (o *Order) GetAccountId() string         { return o.accountID }
func (o *Order) GetSymbol() string            { return o.symbol }
func (o *Order) GetSide() OrderSide           { return o.side }
func (o *Order) GetType() OrderType           { return o.orderType }
func (o *Order) GetPrice() float64            { return o.price }
func (o *Order) GetRemainingQuantity() int    { return o.remainingQuantity }
func (o *Order) ReduceQuantity(amount int)    { o.remainingQuantity -= amount }
func (o *Order) GetStatus() OrderStatus       { return o.status }
func (o *Order) SetStatus(status OrderStatus) { o.status = status }

type Trade struct {
	tradeID     string
	buyOrderID  string
	sellOrderID string
	price       float64
	quantity    int
}

func NewTrade(tradeID, buyOrderID, sellOrderID string, price float64, quantity int) *Trade {
	return &Trade{tradeID: tradeID, buyOrderID: buyOrderID, sellOrderID: sellOrderID, price: price, quantity: quantity}
}

func (t *Trade) GetTradeId() string { return t.tradeID }
func (t *Trade) GetPrice() float64  { return t.price }
func (t *Trade) GetQuantity() int   { return t.quantity }

type Account struct {
	accountID   string
	cashBalance float64
	holdings    map[string]int
}

func NewAccount(accountID string, cashBalance float64) *Account {
	return &Account{accountID: accountID, cashBalance: cashBalance, holdings: make(map[string]int)}
}

func (a *Account) GetAccountId() string                   { return a.accountID }
func (a *Account) GetCashBalance() float64                { return a.cashBalance }
func (a *Account) AdjustCash(amount float64)              { a.cashBalance += amount }
func (a *Account) GetShares(symbol string) int            { return a.holdings[symbol] }
func (a *Account) AdjustShares(symbol string, amount int) { a.holdings[symbol] += amount }

type OrderIdFactory struct {
	orderCounter int
	tradeCounter int
}

func (f *OrderIdFactory) NextOrderId() string {
	f.orderCounter++
	return "ORD" + strconv.Itoa(f.orderCounter)
}

func (f *OrderIdFactory) NextTradeId() string {
	f.tradeCounter++
	return "TRD" + strconv.Itoa(f.tradeCounter)
}

type OrderExecutionStrategy interface {
	PriceAcceptable(order *Order, restingPrice float64) bool
	RestsInBookIfUnfilled() bool
}

type LimitOrderExecutionStrategy struct{}

func (LimitOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	if order.GetSide() == Buy {
		return restingPrice <= order.GetPrice()
	}
	return restingPrice >= order.GetPrice()
}

func (LimitOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return true }

type MarketOrderExecutionStrategy struct{}

func (MarketOrderExecutionStrategy) PriceAcceptable(order *Order, restingPrice float64) bool {
	return true
}

func (MarketOrderExecutionStrategy) RestsInBookIfUnfilled() bool { return false }

type TradingObserver interface {
	OnOrderPlaced(order *Order)
	OnOrderRejected(accountID, reason string)
	OnTradeExecuted(trade *Trade)
}

type ConsoleTradingObserver struct{}

func (ConsoleTradingObserver) OnOrderPlaced(order *Order) {
	fmt.Println("Order " + order.GetOrderId() + " placed: " + order.GetSide().String() + " " + strconv.Itoa(order.GetRemainingQuantity()) + " " + order.GetSymbol())
}

func (ConsoleTradingObserver) OnOrderRejected(accountID, reason string) {
	fmt.Println("Order rejected for " + accountID + ": " + reason)
}

func (ConsoleTradingObserver) OnTradeExecuted(trade *Trade) {
	fmt.Println("Trade " + trade.GetTradeId() + " executed: " + strconv.Itoa(trade.GetQuantity()) + " shares at " + formatPrice(trade.GetPrice()))
}

type OrderBook struct {
	symbol     string
	buyOrders  []*Order
	sellOrders []*Order
}

func NewOrderBook(symbol string) *OrderBook {
	return &OrderBook{symbol: symbol}
}

func (b *OrderBook) GetBuyOrders() []*Order  { return b.buyOrders }
func (b *OrderBook) GetSellOrders() []*Order { return b.sellOrders }

func (b *OrderBook) BestAsk() *Order {
	var best *Order
	for _, o := range b.sellOrders {
		if o.GetRemainingQuantity() <= 0 {
			continue
		}
		if best == nil || o.GetPrice() < best.GetPrice() {
			best = o
		}
	}
	return best
}

func (b *OrderBook) BestBid() *Order {
	var best *Order
	for _, o := range b.buyOrders {
		if o.GetRemainingQuantity() <= 0 {
			continue
		}
		if best == nil || o.GetPrice() > best.GetPrice() {
			best = o
		}
	}
	return best
}

type InsufficientFundsException struct{ msg string }

func (e *InsufficientFundsException) Error() string { return e.msg }

type InsufficientSharesException struct{ msg string }

func (e *InsufficientSharesException) Error() string { return e.msg }

type InvalidOrderException struct{ msg string }

func (e *InvalidOrderException) Error() string { return e.msg }

func minInt(a, b int) int {
	if a < b {
		return a
	}
	return b
}

type BrokerageService struct {
	mu         sync.Mutex
	accounts   map[string]*Account
	orderBooks map[string]*OrderBook
	observers  []TradingObserver
}

func NewBrokerageService() *BrokerageService {
	return &BrokerageService{accounts: make(map[string]*Account), orderBooks: make(map[string]*OrderBook)}
}

func (s *BrokerageService) AddAccount(account *Account) {
	s.accounts[account.GetAccountId()] = account
}

func (s *BrokerageService) AddObserver(observer TradingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *BrokerageService) bookFor(symbol string) *OrderBook {
	book, ok := s.orderBooks[symbol]
	if !ok {
		book = NewOrderBook(symbol)
		s.orderBooks[symbol] = book
	}
	return book
}

func (s *BrokerageService) strategyFor(orderType OrderType) OrderExecutionStrategy {
	if orderType == Limit {
		return LimitOrderExecutionStrategy{}
	}
	return MarketOrderExecutionStrategy{}
}

func (s *BrokerageService) PlaceOrder(accountID, symbol string, side OrderSide, orderType OrderType, price float64, quantity int, factory *OrderIdFactory) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	account := s.accounts[accountID]
	if side == Buy {
		estimatedCost := price * float64(quantity)
		if account.GetCashBalance() < estimatedCost {
			for _, obs := range s.observers {
				obs.OnOrderRejected(accountID, "Insufficient funds")
			}
			return nil, &InsufficientFundsException{"Not enough cash for " + accountID}
		}
	} else {
		if account.GetShares(symbol) < quantity {
			for _, obs := range s.observers {
				obs.OnOrderRejected(accountID, "Insufficient shares")
			}
			return nil, &InsufficientSharesException{"Not enough shares for " + accountID}
		}
	}
	orderID := factory.NextOrderId()
	order := NewOrder(orderID, accountID, symbol, side, orderType, price, quantity)
	book := s.bookFor(symbol)
	strategy := s.strategyFor(orderType)
	for _, obs := range s.observers {
		obs.OnOrderPlaced(order)
	}

	for order.GetRemainingQuantity() > 0 {
		var restingMatch *Order
		if side == Buy {
			restingMatch = book.BestAsk()
		} else {
			restingMatch = book.BestBid()
		}
		if restingMatch == nil || !strategy.PriceAcceptable(order, restingMatch.GetPrice()) {
			break
		}
		fillQuantity := minInt(order.GetRemainingQuantity(), restingMatch.GetRemainingQuantity())
		executionPrice := restingMatch.GetPrice()
		order.ReduceQuantity(fillQuantity)
		restingMatch.ReduceQuantity(fillQuantity)
		if restingMatch.GetRemainingQuantity() == 0 {
			restingMatch.SetStatus(Filled)
		} else {
			restingMatch.SetStatus(PartiallyFilled)
		}
		buyOrderID, sellOrderID := order.GetOrderId(), restingMatch.GetOrderId()
		buyerID, sellerID := accountID, restingMatch.GetAccountId()
		if side == Sell {
			buyOrderID, sellOrderID = sellOrderID, buyOrderID
			buyerID, sellerID = sellerID, buyerID
		}
		trade := NewTrade(factory.NextTradeId(), buyOrderID, sellOrderID, executionPrice, fillQuantity)
		buyerAccount := s.accounts[buyerID]
		sellerAccount := s.accounts[sellerID]
		buyerAccount.AdjustCash(-executionPrice * float64(fillQuantity))
		buyerAccount.AdjustShares(symbol, fillQuantity)
		sellerAccount.AdjustCash(executionPrice * float64(fillQuantity))
		sellerAccount.AdjustShares(symbol, -fillQuantity)
		for _, obs := range s.observers {
			obs.OnTradeExecuted(trade)
		}
	}
	if order.GetRemainingQuantity() > 0 {
		if strategy.RestsInBookIfUnfilled() {
			if order.GetRemainingQuantity() == quantity {
				order.SetStatus(Open)
			} else {
				order.SetStatus(PartiallyFilled)
			}
			if side == Buy {
				book.buyOrders = append(book.buyOrders, order)
			} else {
				book.sellOrders = append(book.sellOrders, order)
			}
		} else {
			order.SetStatus(Cancelled)
		}
	} else {
		order.SetStatus(Filled)
	}
	return order, nil
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/brokerage/
  OrderSide.java
  OrderType.java
  OrderStatus.java
  Account.java
  Order.java
  Trade.java
  OrderIdFactory.java
  OrderBook.java
  OrderExecutionStrategy.java
  LimitOrderExecutionStrategy.java
  MarketOrderExecutionStrategy.java
  TradingObserver.java
  ConsoleTradingObserver.java
  BrokerageService.java
  exceptions/
    InsufficientFundsException.java
    InsufficientSharesException.java
    InvalidOrderException.java
  Main.java
```

**python**

```python
brokerage/
  __init__.py
  account.py
  order.py
  trade.py
  order_id_factory.py
  order_book.py
  execution_strategy.py
  trading_observer.py
  exceptions.py
  brokerage_service.py
  main.py
```

**cpp**

```cpp
brokerage/
  include/
    Account.h
    Order.h
    Trade.h
    OrderIdFactory.h
    OrderBook.h
    OrderExecutionStrategy.h
    TradingObserver.h
    Exceptions.h
    BrokerageService.h
  src/
    OrderIdFactory.cpp
    LimitOrderExecutionStrategy.cpp
    MarketOrderExecutionStrategy.cpp
    BrokerageService.cpp
    main.cpp
```

**csharp**

```csharp
brokerage/
  Account.cs
  Order.cs
  Trade.cs
  OrderIdFactory.cs
  OrderBook.cs
  ExecutionStrategy.cs
  TradingObserver.cs
  Exceptions.cs
  BrokerageService.cs
  Program.cs
```

**go**

```go
brokerage/
  account.go
  order.go
  trade.go
  order_id_factory.go
  order_book.go
  execution_strategy.go
  trading_observer.go
  exceptions.go
  brokerage_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/brokerage/",
            "  OrderSide.java",
            "  OrderType.java",
            "  OrderStatus.java",
            "  Account.java",
            "  Order.java",
            "  Trade.java",
            "  OrderIdFactory.java",
            "  OrderBook.java",
            "  OrderExecutionStrategy.java",
            "  LimitOrderExecutionStrategy.java",
            "  MarketOrderExecutionStrategy.java",
            "  TradingObserver.java",
            "  ConsoleTradingObserver.java",
            "  BrokerageService.java",
            "  exceptions/",
            "    InsufficientFundsException.java",
            "    InsufficientSharesException.java",
            "    InvalidOrderException.java",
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

- Why does a trade always execute at the resting order's price rather than the incoming order's price? Because the resting order was there first and already published its acceptable price to the market; the incoming order is the one choosing to trade against it, so it gets the better (or equal) deal, the standard convention on every real exchange.
- Why does a market order never rest in the book? Because a market order's entire purpose is immediate execution at whatever price is available right now; letting it wait would contradict what a trader is actually asking for, which is why it cancels its unfilled remainder instead.
- How would you extend this to support order cancellation? Add a cancelOrder method that removes a resting order from its book's list by id, with no interaction with the matching algorithm itself since a cancelled order is simply no longer scanned.

---

## Trade-offs & Alternative Designs

- **O(n) linear scan for the best price vs a sorted data structure (heap or balanced tree):** a linear scan is simple to implement correctly and reason about at small to moderate order book depth, at the cost of scaling worse than a proper price-indexed structure would at real-exchange volumes.
- **Resting-order-price execution vs midpoint pricing:** resting-order pricing is simple and matches real exchange convention, giving a clear, deterministic answer for every trade; midpoint pricing could arguably be "fairer" to both sides but is not how real order-driven markets actually work.
- **No short selling vs supporting it:** disallowing short selling keeps the share-sufficiency check simple and prevents an account from having negative holdings, at the cost of not supporting a real and common trading strategy that a production brokerage would need.

---

## Production Considerations & Best Practices

- Persist accounts, orders, and trades in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit order/trade events to a message queue so downstream systems (trade confirmations, portfolio recalculation, regulatory reporting) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to placeOrder so retried network requests cannot double-submit the same order.
- Expose metrics on order book depth and match latency per symbol, which reveal which symbols need dedicated matching engine capacity.
