# Online Auction System

*Low Level Design Interview Practice › E-commerce & Financial Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: eBay, Amazon · Full Access

Source: https://algorithmxlr8.io/lld-problems/online-auction-system

## Content

## 1. Problem Statement

Design the core bidding engine behind an **online auction platform like eBay**. A bidder does not manually type "I bid one dollar more than the last person" over and over. Instead, they enter the **maximum they are willing to pay**, and the system automatically bids on their behalf, just enough to stay in the lead, up to that maximum, whenever someone else places a competing bid. To keep a bidder from winning by sniping in the final second, a bid placed very close to the scheduled end time **automatically extends the auction**, giving everyone a fair chance to respond.- **Actors:** Bidder (places a maximum proxy bid), AuctionService (the core orchestrator).
- **Scope:** proxy (automatic) bidding with correct price computation, a minimum bid increment, and anti-sniping deadline extension.

The distinguishing mechanic is a real proxy-bidding algorithm: the system never reveals a bidder's true maximum, only bids the minimum necessary over the previous leader's maximum, combined with a dynamic deadline that extends itself whenever a late bid threatens to end the auction unfairly.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Place a proxy bid:** a bidder submits the maximum amount they are willing to pay for an item.
- **Automatic price computation:** the displayed current price is always just enough to beat the previous leader's maximum, never revealing anyone's true ceiling.
- **Minimum bid increment:** a new bid must clear the current price by at least a minimum increment to be accepted.
- **Anti-sniping extension:** a bid placed within a short window of the scheduled end time automatically pushes the end time later.
- **Auction closure:** once the end time passes with no further extension-triggering bids, the auction ends and the current leader wins at the current price.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/online-auction-system/1784922079190-512363723.png)

- **Scalability:** supporting many concurrent auctions and bidders must not require touching existing bidding logic.
- **Extensibility:** a different minimum-increment scheme (scaling with price range) should plug in without rewriting the service.
- **Maintainability:** increment rules, notification, and id creation are isolated in their own classes.
- **Performance:** recomputing the leader and displayed price on a new bid is O(1).
- **Thread safety:** two bids on the same auction submitted concurrently must resolve to one consistent leader and price.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Can a bidder raise their own existing maximum bid later, or is one proxy bid per bidder per auction final?
- Should the minimum increment scale with the current price, or stay fixed regardless of how high the bidding goes?
- How close to the end time should a bid trigger an extension, and by how much should the deadline extend?
- Is there a hidden reserve price the item must meet to actually sell, separate from the starting price?
- Should a bidder be notified in real time when they have been outbid, or is that outside this design's scope?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- **Each bidder places at most one proxy bid per auction** in this design; a bidder who is already the current leader attempting to bid again is rejected, rather than supporting raising one's own existing maximum, which is noted as a follow-up.
- The minimum increment is a fixed value (5) for this design, via a pluggable strategy that could scale with price in a more advanced version.
- A bid within 5 time units of the scheduled end time extends the auction by 10 time units; these are configurable constants.
- There is no separate hidden reserve price in this design; the starting price is the only floor.
- Real-time outbid notifications to a bidder are handled through the same Observer mechanism used for every other lifecycle event, not a separate subsystem.

---

## 6. Core Entities

The design centers on **three core entities**:

![](../images/online-auction-system/1784922080828-926275494.png)

- **Item:** the thing being sold, with a starting price.
- **Auction:** tracks the current leader, the leader's true maximum, the currently displayed price, and the end time.
- **Bid:** one bidder's submitted maximum for a specific auction.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/online-auction-system/1784922082530-51159428.png)

- **Item to Auction** is one-to-one.
- **Auction to Bid** is one-to-many.
- **Bid to Bidder** is many-to-one.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/online-auction-system/1784922100443-742499836.png)

---

## 9. Design Patterns Used

Three patterns keep increment rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Bid Increment)

**Why needed:** how large a minimum increment is required above the current price is a policy decision that could plausibly scale with price range (a real auction site often requires a larger increment on a thousand-dollar item than a ten-dollar one) independently of the core proxy-bidding algorithm.

![](../images/online-auction-system/1784922085055-560371451.png)

**Why it is the best fit:** a new increment scheme (tiered by price range) is a new strategy implementation, with zero changes to AuctionService. **What it solves:** it isolates a business rule likely to change from stable bidding mechanics.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a bid being placed, a bid being rejected, an auction being extended, and an auction ending are all events a real auction platform would want to react to (outbid alerts, closing-soon notifications).

![](../images/online-auction-system/1784922088501-211473072.png)

**Why it is the best fit:** AuctionService does not need to know who is listening. **What it solves:** it decouples the core bidding workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** auction and bid id generation should not be scattered across calling code.

![](../images/online-auction-system/1784922090310-622713941.png)

**Why it is the best fit:** every auction and bid is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Item:** attributes itemId, title, startingPrice; responsibility: describe what is being sold.
- **Auction:** attributes auctionId, itemId, sellerId, highestBidderId, highestMax, currentPrice, endTime, status; responsibility: track the live state of one auction.
- **Bid:** attributes bidId, auctionId, bidderId, maxAmount; responsibility: represent one submitted proxy bid.
- **AuctionIdFactory:** methods nextAuctionId, nextBidId; responsibility: generate sequential, correctly-prefixed ids.
- **AuctionService:** the orchestrator; responsibility: validate bids, run the proxy-bidding price algorithm, extend deadlines, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/online-auction-system/1784922091901-950846952.png)

- **BidIncrementStrategy:** minIncrement(currentPrice): returns the minimum amount a new bid must clear the current price by.
- **AuctionObserver:** onBidPlaced / onBidRejected / onAuctionExtended / onAuctionEnded: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **new bidder taking the lead**, a **bid rejected for being too low**, and a **late bid triggering an anti-sniping extension**.

### 12.1 New Bidder Takes the Lead

![](../images/online-auction-system/1784922107286-216323246.png)

### 12.2 Bid Rejected for Being Too Low

![](../images/online-auction-system/1784922109786-892550877.png)

### 12.3 Late Bid Triggers Anti-Sniping Extension

![](../images/online-auction-system/1784922114583-832046035.png)

---

## 13. Important Workflows

The **proxy-bidding workflow**, alongside its rejection branches, looks like this:

![](../images/online-auction-system/1784922093650-956626367.png)

- **Happy path, new leader:** bid → active, clears minimum → new max beats the current leader's max → new bidder leads, price set just above the old leader's ceiling.
- **Happy path, leader unchanged:** bid → active, clears minimum → new max does not beat the leader's max → leader stays, price rises just above the new challenger's ceiling.
- **Rejection paths:** bid → auction already ended → rejected, or → does not clear the minimum → rejected.
- **Extension path:** any accepted bid arriving within the anti-snipe window of the end time → deadline pushed later.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **placeBid(auctionId, bidderId, maxAmount, currentTime):** validates and applies a proxy bid, recomputing the leader and price, or throws if disallowed.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/online-auction-system/1784922095659-823482374.png)

- **BidNotAllowedException:** the bid does not clear the required minimum, or the bidder is already the current leader.
- **AuctionEndedException:** a bid is placed after the auction's end time has passed.
- **InvalidAuctionException:** an unknown auction id.

---

## 16. Concurrency Considerations

The **critical race** is two bids on the same auction submitted at nearly the same moment.

![](../images/online-auction-system/1784922097464-386969003.png)

Synchronizing the read-compare-update step per auction ensures the leader and price are always updated **atomically**, so two concurrent bids can never both believe they are the leader.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A tiered increment strategy (a larger minimum increment on higher-priced items) is a new BidIncrementStrategy implementation.
- A new notification channel (real-time outbid alerts, closing-soon push notifications) is a new AuctionObserver implementation.
- Supporting a bidder raising their own existing maximum can be added by relaxing the same-bidder rejection and handling that case as an update rather than a new competing bid.
- A hidden reserve price can be layered on by adding a check at auction-end time comparing the final price against the reserve.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Auction tracks live bidding state, BidIncrementStrategy decides the minimum increment, AuctionObserver reacts to events, each for one reason to change.
- **Open/Closed:** new increment or notification behavior extends via new classes, not edits to AuctionService.
- **Liskov Substitution:** any BidIncrementStrategy or AuctionObserver implementation can replace another without breaking the service.
- **Interface Segregation:** AuctionObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** AuctionService depends on the BidIncrementStrategy and AuctionObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- The very first bid on an auction sets the leader and true maximum, but the displayed price stays at the starting price until a second bidder creates real competition.
- A new challenger's max exactly equals the current leader's max: the existing leader keeps the lead, since they were there first, and the price is capped at the leader's own true maximum.
- A bid arriving exactly at the anti-snipe window boundary is treated as within the window, extending the deadline, using an inclusive comparison.
- Multiple bids in a row each fall within the anti-snipe window, extending the deadline more than once, which is expected behavior, not a bug.

---

## 20. Complexity Analysis

- **placeBid:** O(1) for the validity checks, the leader-and-price recomputation, and the anti-snipe extension check.
- **Space:** O(auctions + bids) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/online-auction-system/1784922116841-589293677.png)

- An index on Bid(auctionId) supports building a full bid history for a given auction.
- The Auction row itself holds the live, frequently-updated leader and price fields, kept separate from the append-only Bid history.

---

## 22. Improvements & Follow-Up Questions

- Support a bidder raising their own existing maximum bid rather than rejecting a second bid from the current leader outright.
- Add a hidden reserve price that must be met for the item to actually sell.
- Support a tiered increment strategy scaling with the current price range.
- In a distributed deployment, move auction-state locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

AuctionStatus, Item, Auction, Bid and AuctionIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        AuctionIdFactory factory = new AuctionIdFactory();
        Item item = new Item("ITEM1", "Vintage Camera", 100.0);
        Auction auction = new Auction(factory.nextAuctionId(), item.getItemId(), "Seller", item.getStartingPrice(), 20);
        System.out.println("Auction " + auction.getAuctionId() + " status " + auction.getStatus() + ", price " + auction.getCurrentPrice() + ", ends at " + auction.getEndTime());
        Bid bid = new Bid(factory.nextBidId(), auction.getAuctionId(), "Alice", 150.0);
        auction.setHighestBidderId(bid.getBidderId());
        auction.setHighestMax(bid.getMaxAmount());
        System.out.println("Bid " + bid.getBidId() + " by " + bid.getBidderId() + " with max " + bid.getMaxAmount());
        System.out.println("Leader " + auction.getHighestBidderId() + ", price still " + auction.getCurrentPrice());
        auction.setStatus(AuctionStatus.ENDED);
        System.out.println("Auction " + auction.getAuctionId() + " status " + auction.getStatus());
    }
}

// Lifecycle status of a single auction.
enum AuctionStatus {
    ACTIVE, // still accepting bids
    ENDED   // closed, no further bids accepted
}

// The item being sold, with its starting price.
class Item {
    private final String itemId;      // unique id
    private final String title;        // display title
    private final double startingPrice; // the floor, shown before any real competition exists

    public Item(String itemId, String title, double startingPrice) {
        this.itemId = itemId;             // store id
        this.title = title;                 // store title
        this.startingPrice = startingPrice;   // store starting price
    }

    public String getItemId() { return itemId; }            // id getter
    public double getStartingPrice() { return startingPrice; } // starting price getter
}

// Tracks the live bidding state of one auction.
class Auction {
    private final String auctionId;   // unique id, e.g. A1
    private final String itemId;        // which item this sells
    private final String sellerId;        // who is selling it
    private String highestBidderId;         // current leader, null until the first bid
    private double highestMax;                // the leader's true maximum, never shown to anyone
    private double currentPrice;                // what a winner would actually pay right now
    private int endTime;                          // the virtual time this auction is scheduled to close
    private AuctionStatus status;                   // current lifecycle state

    public Auction(String auctionId, String itemId, String sellerId, double startingPrice, int endTime) {
        this.auctionId = auctionId;       // store id
        this.itemId = itemId;               // store item
        this.sellerId = sellerId;             // store seller
        this.highestBidderId = null;            // nobody has bid yet
        this.highestMax = 0.0;                    // no true maximum yet
        this.currentPrice = startingPrice;          // starts at the item's floor
        this.endTime = endTime;                       // store initial deadline
        this.status = AuctionStatus.ACTIVE;             // starts active
    }

    public String getAuctionId() { return auctionId; }           // id getter
    public String getHighestBidderId() { return highestBidderId; } // leader getter
    public void setHighestBidderId(String id) { this.highestBidderId = id; } // leader setter
    public double getHighestMax() { return highestMax; }            // leader's max getter
    public void setHighestMax(double max) { this.highestMax = max; }  // leader's max setter
    public double getCurrentPrice() { return currentPrice; }           // price getter
    public void setCurrentPrice(double price) { this.currentPrice = price; } // price setter
    public int getEndTime() { return endTime; }                          // end time getter
    public void setEndTime(int endTime) { this.endTime = endTime; }        // end time setter
    public AuctionStatus getStatus() { return status; }                     // status getter
    public void setStatus(AuctionStatus status) { this.status = status; }    // status setter
}

// One bidder's submitted maximum for a specific auction.
class Bid {
    private final String bidId;      // unique id, e.g. B1
    private final String auctionId;    // which auction this targets
    private final String bidderId;       // who placed it
    private final double maxAmount;        // the true maximum, never revealed to other bidders

    public Bid(String bidId, String auctionId, String bidderId, double maxAmount) {
        this.bidId = bidId;             // store id
        this.auctionId = auctionId;       // store auction
        this.bidderId = bidderId;           // store bidder
        this.maxAmount = maxAmount;           // store true maximum
    }

    public String getBidId() { return bidId; }           // id getter
    public String getBidderId() { return bidderId; }       // bidder getter
    public double getMaxAmount() { return maxAmount; }        // max getter
}

// Creates sequential, correctly-prefixed ids for auctions and bids.
class AuctionIdFactory {
    private int auctionCounter = 0; // running id counter for auctions
    private int bidCounter = 0;       // running id counter for bids

    public String nextAuctionId() {
        auctionCounter++;                  // bump id counter
        return "A" + auctionCounter;        // e.g. A1
    }

    public String nextBidId() {
        bidCounter++;                // bump id counter
        return "B" + bidCounter;      // e.g. B1
    }
}
```

**python**

```python
from enum import Enum

# Lifecycle status of a single auction.
class AuctionStatus(Enum):
    ACTIVE = "ACTIVE"  # still accepting bids
    ENDED = "ENDED"    # closed, no further bids accepted

# The item being sold, with its starting price.
class Item:
    def __init__(self, item_id, title, starting_price):
        self.item_id = item_id            # unique id
        self.title = title                  # display title
        self.starting_price = starting_price  # the floor, shown before any real competition exists

# Tracks the live bidding state of one auction.
class Auction:
    def __init__(self, auction_id, item_id, seller_id, starting_price, end_time):
        self.auction_id = auction_id      # unique id, e.g. A1
        self.item_id = item_id              # which item this sells
        self.seller_id = seller_id            # who is selling it
        self.highest_bidder_id = None           # nobody has bid yet
        self.highest_max = 0.0                    # no true maximum yet
        self.current_price = starting_price         # starts at the item's floor
        self.end_time = end_time                      # store initial deadline
        self.status = AuctionStatus.ACTIVE              # starts active

# One bidder's submitted maximum for a specific auction.
class Bid:
    def __init__(self, bid_id, auction_id, bidder_id, max_amount):
        self.bid_id = bid_id            # unique id, e.g. B1
        self.auction_id = auction_id      # which auction this targets
        self.bidder_id = bidder_id          # who placed it
        self.max_amount = max_amount          # the true maximum, never revealed to other bidders

# Creates sequential, correctly-prefixed ids for auctions and bids.
class AuctionIdFactory:
    def __init__(self):
        self.auction_counter = 0  # running id counter for auctions
        self.bid_counter = 0        # running id counter for bids

    def next_auction_id(self):
        self.auction_counter += 1  # bump id counter
        return f"A{self.auction_counter}"  # e.g. A1

    def next_bid_id(self):
        self.bid_counter += 1  # bump id counter
        return f"B{self.bid_counter}"  # e.g. B1


def main():
    factory = AuctionIdFactory()
    item = Item("ITEM1", "Vintage Camera", 100.0)
    auction = Auction(factory.next_auction_id(), item.item_id, "Seller", item.starting_price, 20)
    print(f"Auction {auction.auction_id} status {auction.status.value}, price {auction.current_price}, ends at {auction.end_time}")
    bid = Bid(factory.next_bid_id(), auction.auction_id, "Alice", 150.0)
    auction.highest_bidder_id = bid.bidder_id
    auction.highest_max = bid.max_amount
    print(f"Bid {bid.bid_id} by {bid.bidder_id} with max {bid.max_amount}")
    print(f"Leader {auction.highest_bidder_id}, price still {auction.current_price}")
    auction.status = AuctionStatus.ENDED
    print(f"Auction {auction.auction_id} status {auction.status.value}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <cmath>
#include <string>
using namespace std;

string javaDouble(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

// Lifecycle status of a single auction.
enum class AuctionStatus { ACTIVE, ENDED };

// The item being sold, with its starting price.
class Item {
public:
    string itemId;         // unique id
    string title;             // display title
    double startingPrice;       // the floor, shown before any real competition exists

    Item() {}
    Item(string id, string t, double price) : itemId(id), title(t), startingPrice(price) {}
    // constructor stores id, title, and starting price
};

// Tracks the live bidding state of one auction.
class Auction {
public:
    string auctionId;       // unique id, e.g. A1
    string itemId;             // which item this sells
    string sellerId;             // who is selling it
    string highestBidderId;        // current leader, empty until the first bid
    double highestMax;               // the leader's true maximum, never shown to anyone
    double currentPrice;               // what a winner would actually pay right now
    int endTime;                         // the virtual time this auction is scheduled to close
    AuctionStatus status;                  // current lifecycle state

    Auction() : highestMax(0.0), currentPrice(0.0), endTime(0), status(AuctionStatus::ACTIVE) {}
    Auction(string id, string item, string seller, double startingPrice, int end)
        : auctionId(id), itemId(item), sellerId(seller), highestBidderId(""), highestMax(0.0),
          currentPrice(startingPrice), endTime(end), status(AuctionStatus::ACTIVE) {}
    // constructor stores identifiers and the starting price as the initial displayed price
};

// One bidder's submitted maximum for a specific auction.
class Bid {
public:
    string bidId;       // unique id, e.g. B1
    string auctionId;      // which auction this targets
    string bidderId;         // who placed it
    double maxAmount;          // the true maximum, never revealed to other bidders

    Bid() : maxAmount(0.0) {}
    Bid(string id, string auction, string bidder, double amount)
        : bidId(id), auctionId(auction), bidderId(bidder), maxAmount(amount) {}
    // constructor stores id, auction, bidder, and true maximum
};

// Creates sequential, correctly-prefixed ids for auctions and bids.
class AuctionIdFactory {
    int auctionCounter = 0; // running id counter for auctions
    int bidCounter = 0;       // running id counter for bids

public:
    string nextAuctionId() {
        auctionCounter++;                        // bump id counter
        return "A" + to_string(auctionCounter);    // e.g. A1
    }

    string nextBidId() {
        bidCounter++;                    // bump id counter
        return "B" + to_string(bidCounter); // e.g. B1
    }
};

string statusName(AuctionStatus status) {
    return status == AuctionStatus::ACTIVE ? "ACTIVE" : "ENDED";
}

int main() {
    AuctionIdFactory factory;
    Item item("ITEM1", "Vintage Camera", 100.0);
    Auction auction(factory.nextAuctionId(), item.itemId, "Seller", item.startingPrice, 20);
    cout << "Auction " << auction.auctionId << " status " << statusName(auction.status) << ", price " << javaDouble(auction.currentPrice) << ", ends at " << auction.endTime << endl;
    Bid bid(factory.nextBidId(), auction.auctionId, "Alice", 150.0);
    auction.highestBidderId = bid.bidderId;
    auction.highestMax = bid.maxAmount;
    cout << "Bid " << bid.bidId << " by " << bid.bidderId << " with max " << javaDouble(bid.maxAmount) << endl;
    cout << "Leader " << auction.highestBidderId << ", price still " << javaDouble(auction.currentPrice) << endl;
    auction.status = AuctionStatus::ENDED;
    cout << "Auction " << auction.auctionId << " status " << statusName(auction.status) << endl;
    return 0;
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
	factory := &AuctionIdFactory{}
	item := NewItem("ITEM1", "Vintage Camera", 100.0)
	auction := NewAuction(factory.NextAuctionID(), item.ItemID(), "Seller", item.StartingPrice(), 20)
	fmt.Println("Auction " + auction.AuctionID() + " status " + auction.Status().String() + ", price " + javaDouble(auction.CurrentPrice()) + ", ends at " + strconv.Itoa(auction.EndTime()))
	bid := NewBid(factory.NextBidID(), auction.AuctionID(), "Alice", 150.0)
	auction.SetHighestBidderID(bid.BidderID())
	auction.SetHighestMax(bid.MaxAmount())
	fmt.Println("Bid " + bid.BidID() + " by " + bid.BidderID() + " with max " + javaDouble(bid.MaxAmount()))
	fmt.Println("Leader " + auction.HighestBidderID() + ", price still " + javaDouble(auction.CurrentPrice()))
	auction.SetStatus(Ended)
	fmt.Println("Auction " + auction.AuctionID() + " status " + auction.Status().String())
}

type AuctionStatus int

const (
	Active AuctionStatus = iota
	Ended
)

func (s AuctionStatus) String() string {
	if s == Active {
		return "ACTIVE"
	}
	return "ENDED"
}

type Item struct {
	itemID        string
	title         string
	startingPrice float64
}

func NewItem(itemID string, title string, startingPrice float64) *Item {
	return &Item{itemID: itemID, title: title, startingPrice: startingPrice}
}

func (i *Item) ItemID() string { return i.itemID }

func (i *Item) StartingPrice() float64 { return i.startingPrice }

type Auction struct {
	auctionID       string
	itemID          string
	sellerID        string
	highestBidderID string
	highestMax      float64
	currentPrice    float64
	endTime         int
	status          AuctionStatus
}

func NewAuction(auctionID string, itemID string, sellerID string, startingPrice float64, endTime int) *Auction {
	return &Auction{
		auctionID:       auctionID,
		itemID:          itemID,
		sellerID:        sellerID,
		highestBidderID: "",
		highestMax:      0.0,
		currentPrice:    startingPrice,
		endTime:         endTime,
		status:          Active,
	}
}

func (a *Auction) AuctionID() string { return a.auctionID }

func (a *Auction) HighestBidderID() string { return a.highestBidderID }

func (a *Auction) SetHighestBidderID(id string) { a.highestBidderID = id }

func (a *Auction) HighestMax() float64 { return a.highestMax }

func (a *Auction) SetHighestMax(max float64) { a.highestMax = max }

func (a *Auction) CurrentPrice() float64 { return a.currentPrice }

func (a *Auction) SetCurrentPrice(price float64) { a.currentPrice = price }

func (a *Auction) EndTime() int { return a.endTime }

func (a *Auction) SetEndTime(endTime int) { a.endTime = endTime }

func (a *Auction) Status() AuctionStatus { return a.status }

func (a *Auction) SetStatus(status AuctionStatus) { a.status = status }

type Bid struct {
	bidID     string
	auctionID string
	bidderID  string
	maxAmount float64
}

func NewBid(bidID string, auctionID string, bidderID string, maxAmount float64) *Bid {
	return &Bid{bidID: bidID, auctionID: auctionID, bidderID: bidderID, maxAmount: maxAmount}
}

func (b *Bid) BidID() string { return b.bidID }

func (b *Bid) BidderID() string { return b.bidderID }

func (b *Bid) MaxAmount() float64 { return b.maxAmount }

type AuctionIdFactory struct {
	auctionCounter int
	bidCounter     int
}

func (f *AuctionIdFactory) NextAuctionID() string {
	f.auctionCounter++
	return "A" + strconv.Itoa(f.auctionCounter)
}

func (f *AuctionIdFactory) NextBidID() string {
	f.bidCounter++
	return "B" + strconv.Itoa(f.bidCounter)
}

func javaDouble(v float64) string {
	if v == math.Floor(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        AuctionIdFactory factory = new AuctionIdFactory();
        Item item = new Item("ITEM1", "Vintage Camera", 100.0);
        Auction auction = new Auction(factory.NextAuctionId(), item.ItemId, "Seller", item.StartingPrice, 20);
        Console.WriteLine("Auction " + auction.AuctionId + " status " + auction.Status + ", price " + Price.Text(auction.CurrentPrice) + ", ends at " + auction.EndTime);
        Bid bid = new Bid(factory.NextBidId(), auction.AuctionId, "Alice", 150.0);
        auction.HighestBidderId = bid.BidderId;
        auction.HighestMax = bid.MaxAmount;
        Console.WriteLine("Bid " + bid.BidId + " by " + bid.BidderId + " with max " + Price.Text(bid.MaxAmount));
        Console.WriteLine("Leader " + auction.HighestBidderId + ", price still " + Price.Text(auction.CurrentPrice));
        auction.Status = AuctionStatus.ENDED;
        Console.WriteLine("Auction " + auction.AuctionId + " status " + auction.Status);
    }
}

enum AuctionStatus
{
    ACTIVE,
    ENDED
}

class Item
{
    public string ItemId { get; private set; }
    public string Title { get; private set; }
    public double StartingPrice { get; private set; }

    public Item(string itemId, string title, double startingPrice)
    {
        ItemId = itemId;
        Title = title;
        StartingPrice = startingPrice;
    }
}

class Auction
{
    public string AuctionId { get; private set; }
    public string ItemId { get; private set; }
    public string SellerId { get; private set; }
    public string HighestBidderId { get; set; }
    public double HighestMax { get; set; }
    public double CurrentPrice { get; set; }
    public int EndTime { get; set; }
    public AuctionStatus Status { get; set; }

    public Auction(string auctionId, string itemId, string sellerId, double startingPrice, int endTime)
    {
        AuctionId = auctionId;
        ItemId = itemId;
        SellerId = sellerId;
        HighestBidderId = null;
        HighestMax = 0.0;
        CurrentPrice = startingPrice;
        EndTime = endTime;
        Status = AuctionStatus.ACTIVE;
    }
}

class Bid
{
    public string BidId { get; private set; }
    public string AuctionId { get; private set; }
    public string BidderId { get; private set; }
    public double MaxAmount { get; private set; }

    public Bid(string bidId, string auctionId, string bidderId, double maxAmount)
    {
        BidId = bidId;
        AuctionId = auctionId;
        BidderId = bidderId;
        MaxAmount = maxAmount;
    }
}

class AuctionIdFactory
{
    private int auctionCounter = 0;
    private int bidCounter = 0;

    public string NextAuctionId()
    {
        auctionCounter++;
        return "A" + auctionCounter;
    }

    public string NextBidId()
    {
        bidCounter++;
        return "B" + bidCounter;
    }
}

static class Price
{
    public static string Text(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString(CultureInfo.InvariantCulture);
    }
}

```

BidIncrementStrategy, FixedIncrementStrategy, AuctionObserver and ConsoleAuctionObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        BidIncrementStrategy strategy = new FixedIncrementStrategy();
        double currentPrice = 100.0;
        System.out.println("Minimum next bid at price " + currentPrice + " is " + (currentPrice + strategy.minIncrement(currentPrice)));
        AuctionObserver observer = new ConsoleAuctionObserver();
        Bid bid = new Bid("B1", "A1", "Alice", 150.0);
        observer.onBidPlaced(bid, 100.0);
        observer.onBidRejected("Bob", "A1", "Bid too low");
        observer.onAuctionExtended("A1", 28);
        observer.onAuctionEnded("A1", "Alice", 105.0);
    }
}

// Strategy interface: how large a minimum increment above the current price is required.
interface BidIncrementStrategy {
    double minIncrement(double currentPrice);
}

// A simple constant increment, regardless of how high the price has climbed.
class FixedIncrementStrategy implements BidIncrementStrategy {
    @Override
    public double minIncrement(double currentPrice) {
        return 5.0; // always require at least 5 above the current price
    }
}

// Observer interface: reacts to auction lifecycle events.
interface AuctionObserver {
    void onBidPlaced(Bid bid, double newPrice);                          // a valid bid changed the price or leader
    void onBidRejected(String bidderId, String auctionId, String reason);   // a bid was not accepted
    void onAuctionExtended(String auctionId, int newEndTime);                // anti sniping pushed the deadline later
    void onAuctionEnded(String auctionId, String winnerId, double finalPrice); // the auction closed
}

// Simple observer that prints events to the console.
class ConsoleAuctionObserver implements AuctionObserver {
    @Override
    public void onBidPlaced(Bid bid, double newPrice) {
        System.out.println("Bid " + bid.getBidId() + " placed by " + bid.getBidderId() + ", new price " + newPrice);
    }

    @Override
    public void onBidRejected(String bidderId, String auctionId, String reason) {
        System.out.println("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    @Override
    public void onAuctionExtended(String auctionId, int newEndTime) {
        System.out.println("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    @Override
    public void onAuctionEnded(String auctionId, String winnerId, double finalPrice) {
        System.out.println("Auction " + auctionId + " ended, winner " + winnerId + " at " + finalPrice);
    }
}

class Bid {
    private final String bidId;
    private final String auctionId;
    private final String bidderId;
    private final double maxAmount;

    public Bid(String bidId, String auctionId, String bidderId, double maxAmount) {
        this.bidId = bidId;
        this.auctionId = auctionId;
        this.bidderId = bidderId;
        this.maxAmount = maxAmount;
    }

    public String getBidId() { return bidId; }
    public String getBidderId() { return bidderId; }
    public double getMaxAmount() { return maxAmount; }
}
```

**python**

```python
# Strategy interface: how large a minimum increment above the current price is required.
class BidIncrementStrategy:
    def min_increment(self, current_price):
        raise NotImplementedError

# A simple constant increment, regardless of how high the price has climbed.
class FixedIncrementStrategy(BidIncrementStrategy):
    def min_increment(self, current_price):
        return 5.0  # always require at least 5 above the current price

# Observer interface: reacts to auction lifecycle events.
class AuctionObserver:
    def on_bid_placed(self, bid, new_price): raise NotImplementedError
    def on_bid_rejected(self, bidder_id, auction_id, reason): raise NotImplementedError
    def on_auction_extended(self, auction_id, new_end_time): raise NotImplementedError
    def on_auction_ended(self, auction_id, winner_id, final_price): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleAuctionObserver(AuctionObserver):
    def on_bid_placed(self, bid, new_price):
        print(f"Bid {bid.bid_id} placed by {bid.bidder_id}, new price {new_price}")

    def on_bid_rejected(self, bidder_id, auction_id, reason):
        print(f"Bid rejected for {bidder_id} on {auction_id}: {reason}")

    def on_auction_extended(self, auction_id, new_end_time):
        print(f"Auction {auction_id} extended to end time {new_end_time}")

    def on_auction_ended(self, auction_id, winner_id, final_price):
        print(f"Auction {auction_id} ended, winner {winner_id} at {final_price}")

class Bid:
    def __init__(self, bid_id, auction_id, bidder_id, max_amount):
        self.bid_id = bid_id
        self.auction_id = auction_id
        self.bidder_id = bidder_id
        self.max_amount = max_amount


def main():
    strategy = FixedIncrementStrategy()
    current_price = 100.0
    print(f"Minimum next bid at price {current_price} is {current_price + strategy.min_increment(current_price)}")
    observer = ConsoleAuctionObserver()
    bid = Bid("B1", "A1", "Alice", 150.0)
    observer.on_bid_placed(bid, 100.0)
    observer.on_bid_rejected("Bob", "A1", "Bid too low")
    observer.on_auction_extended("A1", 28)
    observer.on_auction_ended("A1", "Alice", 105.0)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <memory>
#include <sstream>
#include <iomanip>
#include <cmath>
#include <string>
#include <iostream>
using namespace std;

string javaDouble(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

class Bid {
public:
    string bidId;
    string auctionId;
    string bidderId;
    double maxAmount;

    Bid() : maxAmount(0.0) {}
    Bid(string id, string auction, string bidder, double amount)
        : bidId(id), auctionId(auction), bidderId(bidder), maxAmount(amount) {}
};

// Strategy interface: how large a minimum increment above the current price is required.
class BidIncrementStrategy {
public:
    virtual double minIncrement(double currentPrice) = 0;
    virtual ~BidIncrementStrategy() {}
};

// A simple constant increment, regardless of how high the price has climbed.
class FixedIncrementStrategy : public BidIncrementStrategy {
public:
    double minIncrement(double currentPrice) override {
        return 5.0; // always require at least 5 above the current price
    }
};

// Observer interface: reacts to auction lifecycle events.
class AuctionObserver {
public:
    virtual void onBidPlaced(const Bid& bid, double newPrice) = 0;
    virtual void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) = 0;
    virtual void onAuctionExtended(const string& auctionId, int newEndTime) = 0;
    virtual void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) = 0;
    virtual ~AuctionObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleAuctionObserver : public AuctionObserver {
public:
    void onBidPlaced(const Bid& bid, double newPrice) override {
        cout << "Bid " << bid.bidId << " placed by " << bid.bidderId << ", new price " << javaDouble(newPrice) << endl;
    }
    void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) override {
        cout << "Bid rejected for " << bidderId << " on " << auctionId << ": " << reason << endl;
    }
    void onAuctionExtended(const string& auctionId, int newEndTime) override {
        cout << "Auction " << auctionId << " extended to end time " << newEndTime << endl;
    }
    void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) override {
        cout << "Auction " << auctionId << " ended, winner " << winnerId << " at " << javaDouble(finalPrice) << endl;
    }
};

int main() {
    shared_ptr<BidIncrementStrategy> strategy = make_shared<FixedIncrementStrategy>();
    double currentPrice = 100.0;
    cout << "Minimum next bid at price " << javaDouble(currentPrice) << " is " << javaDouble(currentPrice + strategy->minIncrement(currentPrice)) << endl;
    shared_ptr<AuctionObserver> observer = make_shared<ConsoleAuctionObserver>();
    Bid bid("B1", "A1", "Alice", 150.0);
    observer->onBidPlaced(bid, 100.0);
    observer->onBidRejected("Bob", "A1", "Bid too low");
    observer->onAuctionExtended("A1", 28);
    observer->onAuctionEnded("A1", "Alice", 105.0);
    return 0;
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
	var strategy BidIncrementStrategy = FixedIncrementStrategy{}
	currentPrice := 100.0
	fmt.Println("Minimum next bid at price " + javaDouble(currentPrice) + " is " + javaDouble(currentPrice+strategy.MinIncrement(currentPrice)))
	var observer AuctionObserver = ConsoleAuctionObserver{}
	bid := NewBid("B1", "A1", "Alice", 150.0)
	observer.OnBidPlaced(bid, 100.0)
	observer.OnBidRejected("Bob", "A1", "Bid too low")
	observer.OnAuctionExtended("A1", 28)
	observer.OnAuctionEnded("A1", "Alice", 105.0)
}

type BidIncrementStrategy interface {
	MinIncrement(currentPrice float64) float64
}

type FixedIncrementStrategy struct{}

func (f FixedIncrementStrategy) MinIncrement(currentPrice float64) float64 {
	return 5.0
}

type AuctionObserver interface {
	OnBidPlaced(bid *Bid, newPrice float64)
	OnBidRejected(bidderID string, auctionID string, reason string)
	OnAuctionExtended(auctionID string, newEndTime int)
	OnAuctionEnded(auctionID string, winnerID string, finalPrice float64)
}

type ConsoleAuctionObserver struct{}

func (c ConsoleAuctionObserver) OnBidPlaced(bid *Bid, newPrice float64) {
	fmt.Println("Bid " + bid.BidID() + " placed by " + bid.BidderID() + ", new price " + javaDouble(newPrice))
}

func (c ConsoleAuctionObserver) OnBidRejected(bidderID string, auctionID string, reason string) {
	fmt.Println("Bid rejected for " + bidderID + " on " + auctionID + ": " + reason)
}

func (c ConsoleAuctionObserver) OnAuctionExtended(auctionID string, newEndTime int) {
	fmt.Println("Auction " + auctionID + " extended to end time " + strconv.Itoa(newEndTime))
}

func (c ConsoleAuctionObserver) OnAuctionEnded(auctionID string, winnerID string, finalPrice float64) {
	fmt.Println("Auction " + auctionID + " ended, winner " + winnerID + " at " + javaDouble(finalPrice))
}

type Bid struct {
	bidID     string
	auctionID string
	bidderID  string
	maxAmount float64
}

func NewBid(bidID string, auctionID string, bidderID string, maxAmount float64) *Bid {
	return &Bid{bidID: bidID, auctionID: auctionID, bidderID: bidderID, maxAmount: maxAmount}
}

func (b *Bid) BidID() string { return b.bidID }

func (b *Bid) BidderID() string { return b.bidderID }

func (b *Bid) MaxAmount() float64 { return b.maxAmount }

func javaDouble(v float64) string {
	if v == math.Floor(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        BidIncrementStrategy strategy = new FixedIncrementStrategy();
        double currentPrice = 100.0;
        Console.WriteLine("Minimum next bid at price " + Price.Text(currentPrice) + " is " + Price.Text(currentPrice + strategy.MinIncrement(currentPrice)));
        AuctionObserver observer = new ConsoleAuctionObserver();
        Bid bid = new Bid("B1", "A1", "Alice", 150.0);
        observer.OnBidPlaced(bid, 100.0);
        observer.OnBidRejected("Bob", "A1", "Bid too low");
        observer.OnAuctionExtended("A1", 28);
        observer.OnAuctionEnded("A1", "Alice", 105.0);
    }
}

interface BidIncrementStrategy
{
    double MinIncrement(double currentPrice);
}

class FixedIncrementStrategy : BidIncrementStrategy
{
    public double MinIncrement(double currentPrice)
    {
        return 5.0;
    }
}

interface AuctionObserver
{
    void OnBidPlaced(Bid bid, double newPrice);
    void OnBidRejected(string bidderId, string auctionId, string reason);
    void OnAuctionExtended(string auctionId, int newEndTime);
    void OnAuctionEnded(string auctionId, string winnerId, double finalPrice);
}

class ConsoleAuctionObserver : AuctionObserver
{
    public void OnBidPlaced(Bid bid, double newPrice)
    {
        Console.WriteLine("Bid " + bid.BidId + " placed by " + bid.BidderId + ", new price " + Price.Text(newPrice));
    }

    public void OnBidRejected(string bidderId, string auctionId, string reason)
    {
        Console.WriteLine("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    public void OnAuctionExtended(string auctionId, int newEndTime)
    {
        Console.WriteLine("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    public void OnAuctionEnded(string auctionId, string winnerId, double finalPrice)
    {
        Console.WriteLine("Auction " + auctionId + " ended, winner " + winnerId + " at " + Price.Text(finalPrice));
    }
}

class Bid
{
    public string BidId { get; private set; }
    public string AuctionId { get; private set; }
    public string BidderId { get; private set; }
    public double MaxAmount { get; private set; }

    public Bid(string bidId, string auctionId, string bidderId, double maxAmount)
    {
        BidId = bidId;
        AuctionId = auctionId;
        BidderId = bidderId;
        MaxAmount = maxAmount;
    }
}

static class Price
{
    public static string Text(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString(CultureInfo.InvariantCulture);
    }
}

```

AuctionService, including the proxy-bidding price algorithm and anti-sniping extension:

**java**

```java
public class Main {
    public static void main(String[] args) {
        AuctionService service = new AuctionService(new FixedIncrementStrategy());
        service.addObserver(new ConsoleAuctionObserver());
        AuctionIdFactory factory = new AuctionIdFactory();
        service.addAuction(new Auction("A1", "ITEM1", "Seller", 100.0, 20));

        service.placeBid("A1", "Alice", 150.0, 0, factory);
        service.placeBid("A1", "Bob", 120.0, 1, factory);
        service.placeBid("A1", "Carol", 200.0, 2, factory);
        service.placeBid("A1", "Dave", 250.0, 18, factory);

        try {
            service.placeBid("A9", "Eve", 300.0, 19, factory);
        } catch (InvalidAuctionException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// Custom exceptions for the realistic failure modes.
class BidNotAllowedException extends RuntimeException {
    public BidNotAllowedException(String msg) { super(msg); }
}
class AuctionEndedException extends RuntimeException {
    public AuctionEndedException(String msg) { super(msg); }
}
class InvalidAuctionException extends RuntimeException {
    public InvalidAuctionException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class AuctionService {
    private final java.util.Map<String, Auction> auctions = new java.util.HashMap<>(); // auctionId -> Auction
    private final BidIncrementStrategy incrementStrategy; // pluggable increment policy
    private final java.util.List<AuctionObserver> observers = new java.util.ArrayList<>(); // listeners
    private static final int ANTI_SNIPE_WINDOW = 5;   // bids within this many time units of the end trigger an extension
    private static final int ANTI_SNIPE_EXTENSION = 10; // how far the deadline pushes out when triggered

    public AuctionService(BidIncrementStrategy incrementStrategy) {
        this.incrementStrategy = incrementStrategy; // store chosen policy
    }

    public void addAuction(Auction auction) { auctions.put(auction.getAuctionId(), auction); } // register an auction
    public void addObserver(AuctionObserver observer) { observers.add(observer); }                // register a listener

    // Places a proxy bid, running the real auction-house price algorithm and the anti sniping check.
    public synchronized Bid placeBid(String auctionId, String bidderId, double maxAmount, int currentTime, AuctionIdFactory factory) {
        Auction auction = auctions.get(auctionId);                          // look up auction
        if (auction == null) throw new InvalidAuctionException("Unknown auction: " + auctionId);
        if (currentTime >= auction.getEndTime()) {                            // auction already over
            throw new AuctionEndedException("Auction " + auctionId + " has already ended");
        }
        double requiredMinimum = auction.getCurrentPrice() + incrementStrategy.minIncrement(auction.getCurrentPrice()); // must clear this
        if (maxAmount < requiredMinimum) {                                      // bid does not clear the minimum
            for (AuctionObserver obs : observers) obs.onBidRejected(bidderId, auctionId, "Bid too low"); // notify
            throw new BidNotAllowedException("Bid must be at least " + requiredMinimum);
        }
        if (bidderId.equals(auction.getHighestBidderId())) {                     // already the current leader
            for (AuctionObserver obs : observers) obs.onBidRejected(bidderId, auctionId, "Already the highest bidder"); // notify
            throw new BidNotAllowedException(bidderId + " is already the highest bidder");
        }
        String bidId = factory.nextBidId();                                       // build id
        Bid bid = new Bid(bidId, auctionId, bidderId, maxAmount);                    // build the bid record
        if (auction.getHighestBidderId() == null) {                                    // this is the very first bid
            auction.setHighestBidderId(bidderId);                                        // this bidder leads
            auction.setHighestMax(maxAmount);                                              // their true maximum
            // currentPrice stays at the starting price, since there is no competitor to beat yet
        } else if (maxAmount > auction.getHighestMax()) {                              // new challenger beats the old leader
            double oldHighestMax = auction.getHighestMax();                              // remember the old ceiling
            double newPrice = Math.min(maxAmount, oldHighestMax + incrementStrategy.minIncrement(auction.getCurrentPrice())); // just enough to beat it
            auction.setHighestBidderId(bidderId);                                           // new bidder takes the lead
            auction.setHighestMax(maxAmount);                                                 // their true maximum
            auction.setCurrentPrice(newPrice);                                                  // update displayed price
        } else {                                                                          // old leader stays ahead
            double newPrice = Math.min(auction.getHighestMax(), maxAmount + incrementStrategy.minIncrement(auction.getCurrentPrice())); // just enough to beat the challenger
            auction.setCurrentPrice(newPrice);                                                // leader keeps lead at a higher price
        }
        for (AuctionObserver obs : observers) obs.onBidPlaced(bid, auction.getCurrentPrice()); // notify
        if (auction.getEndTime()-currentTime <= ANTI_SNIPE_WINDOW) {                     // this bid arrived late
            int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;                            // push the deadline out
            auction.setEndTime(newEndTime);                                                   // apply the extension
            for (AuctionObserver obs : observers) obs.onAuctionExtended(auctionId, newEndTime); // notify
        }
        return bid; // hand back to caller
    }
}

enum AuctionStatus { ACTIVE, ENDED }

class Auction {
    private final String auctionId;
    private final String itemId;
    private final String sellerId;
    private String highestBidderId;
    private double highestMax;
    private double currentPrice;
    private int endTime;
    private AuctionStatus status;

    public Auction(String auctionId, String itemId, String sellerId, double startingPrice, int endTime) {
        this.auctionId = auctionId;
        this.itemId = itemId;
        this.sellerId = sellerId;
        this.highestBidderId = null;
        this.highestMax = 0.0;
        this.currentPrice = startingPrice;
        this.endTime = endTime;
        this.status = AuctionStatus.ACTIVE;
    }

    public String getAuctionId() { return auctionId; }
    public String getHighestBidderId() { return highestBidderId; }
    public void setHighestBidderId(String id) { this.highestBidderId = id; }
    public double getHighestMax() { return highestMax; }
    public void setHighestMax(double max) { this.highestMax = max; }
    public double getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(double price) { this.currentPrice = price; }
    public int getEndTime() { return endTime; }
    public void setEndTime(int endTime) { this.endTime = endTime; }
    public AuctionStatus getStatus() { return status; }
    public void setStatus(AuctionStatus status) { this.status = status; }
}

class Bid {
    private final String bidId;
    private final String auctionId;
    private final String bidderId;
    private final double maxAmount;

    public Bid(String bidId, String auctionId, String bidderId, double maxAmount) {
        this.bidId = bidId;
        this.auctionId = auctionId;
        this.bidderId = bidderId;
        this.maxAmount = maxAmount;
    }

    public String getBidId() { return bidId; }
    public String getBidderId() { return bidderId; }
    public double getMaxAmount() { return maxAmount; }
}

class AuctionIdFactory {
    private int auctionCounter = 0;
    private int bidCounter = 0;

    public String nextAuctionId() {
        auctionCounter++;
        return "A" + auctionCounter;
    }

    public String nextBidId() {
        bidCounter++;
        return "B" + bidCounter;
    }
}

interface BidIncrementStrategy {
    double minIncrement(double currentPrice);
}

class FixedIncrementStrategy implements BidIncrementStrategy {
    @Override
    public double minIncrement(double currentPrice) {
        return 5.0;
    }
}

interface AuctionObserver {
    void onBidPlaced(Bid bid, double newPrice);
    void onBidRejected(String bidderId, String auctionId, String reason);
    void onAuctionExtended(String auctionId, int newEndTime);
    void onAuctionEnded(String auctionId, String winnerId, double finalPrice);
}

class ConsoleAuctionObserver implements AuctionObserver {
    @Override
    public void onBidPlaced(Bid bid, double newPrice) {
        System.out.println("Bid " + bid.getBidId() + " placed by " + bid.getBidderId() + ", new price " + newPrice);
    }

    @Override
    public void onBidRejected(String bidderId, String auctionId, String reason) {
        System.out.println("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    @Override
    public void onAuctionExtended(String auctionId, int newEndTime) {
        System.out.println("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    @Override
    public void onAuctionEnded(String auctionId, String winnerId, double finalPrice) {
        System.out.println("Auction " + auctionId + " ended, winner " + winnerId + " at " + finalPrice);
    }
}
```

**python**

```python
# Custom exceptions for the realistic failure modes.
class BidNotAllowedException(Exception): pass
class AuctionEndedException(Exception): pass
class InvalidAuctionException(Exception): pass

# The core orchestrator tying every piece together.
class AuctionService:
    ANTI_SNIPE_WINDOW = 5     # bids within this many time units of the end trigger an extension
    ANTI_SNIPE_EXTENSION = 10  # how far the deadline pushes out when triggered

    def __init__(self, increment_strategy):
        self.auctions = {}                # auctionId -> Auction
        self.increment_strategy = increment_strategy  # pluggable increment policy
        self.observers = []                  # listeners

    def add_auction(self, auction):
        self.auctions[auction.auction_id] = auction  # register an auction

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def place_bid(self, auction_id, bidder_id, max_amount, current_time, factory):
        auction = self.auctions.get(auction_id)  # look up auction
        if auction is None:
            raise InvalidAuctionException(f"Unknown auction: {auction_id}")
        if current_time >= auction.end_time:  # auction already over
            raise AuctionEndedException(f"Auction {auction_id} has already ended")
        required_minimum = auction.current_price + self.increment_strategy.min_increment(auction.current_price)  # must clear this
        if max_amount < required_minimum:  # bid does not clear the minimum
            for obs in self.observers:
                obs.on_bid_rejected(bidder_id, auction_id, "Bid too low")  # notify
            raise BidNotAllowedException(f"Bid must be at least {required_minimum}")
        if bidder_id == auction.highest_bidder_id:  # already the current leader
            for obs in self.observers:
                obs.on_bid_rejected(bidder_id, auction_id, "Already the highest bidder")  # notify
            raise BidNotAllowedException(f"{bidder_id} is already the highest bidder")
        bid_id = factory.next_bid_id()  # build id
        bid = Bid(bid_id, auction_id, bidder_id, max_amount)  # build the bid record
        if auction.highest_bidder_id is None:  # this is the very first bid
            auction.highest_bidder_id = bidder_id  # this bidder leads
            auction.highest_max = max_amount          # their true maximum
            # current_price stays at the starting price, since there is no competitor to beat yet
        elif max_amount > auction.highest_max:  # new challenger beats the old leader
            old_highest_max = auction.highest_max  # remember the old ceiling
            new_price = min(max_amount, old_highest_max + self.increment_strategy.min_increment(auction.current_price))  # just enough to beat it
            auction.highest_bidder_id = bidder_id  # new bidder takes the lead
            auction.highest_max = max_amount          # their true maximum
            auction.current_price = new_price           # update displayed price
        else:  # old leader stays ahead
            new_price = min(auction.highest_max, max_amount + self.increment_strategy.min_increment(auction.current_price))  # just enough to beat the challenger
            auction.current_price = new_price  # leader keeps lead at a higher price
        for obs in self.observers:
            obs.on_bid_placed(bid, auction.current_price)  # notify
        if auction.end_time-current_time <= self.ANTI_SNIPE_WINDOW:  # this bid arrived late
            new_end_time = current_time + self.ANTI_SNIPE_EXTENSION  # push the deadline out
            auction.end_time = new_end_time  # apply the extension
            for obs in self.observers:
                obs.on_auction_extended(auction_id, new_end_time)  # notify
        return bid  # hand back to caller

class AuctionStatus:
    ACTIVE = "ACTIVE"
    ENDED = "ENDED"

class Auction:
    def __init__(self, auction_id, item_id, seller_id, starting_price, end_time):
        self.auction_id = auction_id
        self.item_id = item_id
        self.seller_id = seller_id
        self.highest_bidder_id = None
        self.highest_max = 0.0
        self.current_price = starting_price
        self.end_time = end_time
        self.status = AuctionStatus.ACTIVE

class Bid:
    def __init__(self, bid_id, auction_id, bidder_id, max_amount):
        self.bid_id = bid_id
        self.auction_id = auction_id
        self.bidder_id = bidder_id
        self.max_amount = max_amount

class AuctionIdFactory:
    def __init__(self):
        self.auction_counter = 0
        self.bid_counter = 0

    def next_auction_id(self):
        self.auction_counter += 1
        return f"A{self.auction_counter}"

    def next_bid_id(self):
        self.bid_counter += 1
        return f"B{self.bid_counter}"

class BidIncrementStrategy:
    def min_increment(self, current_price):
        raise NotImplementedError

class FixedIncrementStrategy(BidIncrementStrategy):
    def min_increment(self, current_price):
        return 5.0

class AuctionObserver:
    def on_bid_placed(self, bid, new_price): raise NotImplementedError
    def on_bid_rejected(self, bidder_id, auction_id, reason): raise NotImplementedError
    def on_auction_extended(self, auction_id, new_end_time): raise NotImplementedError
    def on_auction_ended(self, auction_id, winner_id, final_price): raise NotImplementedError

class ConsoleAuctionObserver(AuctionObserver):
    def on_bid_placed(self, bid, new_price):
        print(f"Bid {bid.bid_id} placed by {bid.bidder_id}, new price {new_price}")

    def on_bid_rejected(self, bidder_id, auction_id, reason):
        print(f"Bid rejected for {bidder_id} on {auction_id}: {reason}")

    def on_auction_extended(self, auction_id, new_end_time):
        print(f"Auction {auction_id} extended to end time {new_end_time}")

    def on_auction_ended(self, auction_id, winner_id, final_price):
        print(f"Auction {auction_id} ended, winner {winner_id} at {final_price}")


def main():
    service = AuctionService(FixedIncrementStrategy())
    service.add_observer(ConsoleAuctionObserver())
    factory = AuctionIdFactory()
    service.add_auction(Auction("A1", "ITEM1", "Seller", 100.0, 20))

    service.place_bid("A1", "Alice", 150.0, 0, factory)
    service.place_bid("A1", "Bob", 120.0, 1, factory)
    service.place_bid("A1", "Carol", 200.0, 2, factory)
    service.place_bid("A1", "Dave", 250.0, 18, factory)

    try:
        service.place_bid("A9", "Eve", 300.0, 19, factory)
    except InvalidAuctionException as e:
        print(f"Caught expected: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <cmath>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

string javaDouble(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

enum class AuctionStatus { ACTIVE, ENDED };

class Auction {
public:
    string auctionId;
    string itemId;
    string sellerId;
    string highestBidderId;
    double highestMax;
    double currentPrice;
    int endTime;
    AuctionStatus status;

    Auction() : highestMax(0.0), currentPrice(0.0), endTime(0), status(AuctionStatus::ACTIVE) {}
    Auction(string id, string item, string seller, double startingPrice, int end)
        : auctionId(id), itemId(item), sellerId(seller), highestBidderId(""), highestMax(0.0),
          currentPrice(startingPrice), endTime(end), status(AuctionStatus::ACTIVE) {}
};

class Bid {
public:
    string bidId;
    string auctionId;
    string bidderId;
    double maxAmount;

    Bid() : maxAmount(0.0) {}
    Bid(string id, string auction, string bidder, double amount)
        : bidId(id), auctionId(auction), bidderId(bidder), maxAmount(amount) {}
};

class AuctionIdFactory {
    int auctionCounter = 0;
    int bidCounter = 0;

public:
    string nextAuctionId() {
        auctionCounter++;
        return "A" + to_string(auctionCounter);
    }

    string nextBidId() {
        bidCounter++;
        return "B" + to_string(bidCounter);
    }
};

class BidIncrementStrategy {
public:
    virtual double minIncrement(double currentPrice) = 0;
    virtual ~BidIncrementStrategy() {}
};

class FixedIncrementStrategy : public BidIncrementStrategy {
public:
    double minIncrement(double currentPrice) override {
        return 5.0;
    }
};

class AuctionObserver {
public:
    virtual void onBidPlaced(const Bid& bid, double newPrice) = 0;
    virtual void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) = 0;
    virtual void onAuctionExtended(const string& auctionId, int newEndTime) = 0;
    virtual void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) = 0;
    virtual ~AuctionObserver() {}
};

class ConsoleAuctionObserver : public AuctionObserver {
public:
    void onBidPlaced(const Bid& bid, double newPrice) override {
        cout << "Bid " << bid.bidId << " placed by " << bid.bidderId << ", new price " << javaDouble(newPrice) << endl;
    }
    void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) override {
        cout << "Bid rejected for " << bidderId << " on " << auctionId << ": " << reason << endl;
    }
    void onAuctionExtended(const string& auctionId, int newEndTime) override {
        cout << "Auction " << auctionId << " extended to end time " << newEndTime << endl;
    }
    void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) override {
        cout << "Auction " << auctionId << " ended, winner " << winnerId << " at " << javaDouble(finalPrice) << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class BidNotAllowedException : public runtime_error {
public: BidNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class AuctionEndedException : public runtime_error {
public: AuctionEndedException(const string& msg) : runtime_error(msg) {}
};
class InvalidAuctionException : public runtime_error {
public: InvalidAuctionException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class AuctionService {
    map<string, Auction> auctions;                        // auctionId -> Auction
    shared_ptr<BidIncrementStrategy> incrementStrategy;  // pluggable increment policy
    vector<shared_ptr<AuctionObserver>> observers;      // listeners
    static const int ANTI_SNIPE_WINDOW = 5;                // bids within this many time units of the end trigger an extension
    static const int ANTI_SNIPE_EXTENSION = 10;              // how far the deadline pushes out when triggered

public:
    AuctionService(shared_ptr<BidIncrementStrategy> strategy) : incrementStrategy(strategy) {}

    void addAuction(Auction auction) { auctions.insert({auction.auctionId, auction}); } // register an auction
    void addObserver(shared_ptr<AuctionObserver> observer) { observers.push_back(observer); } // register a listener

    Bid placeBid(string auctionId, string bidderId, double maxAmount, int currentTime, AuctionIdFactory& factory) {
        auto it = auctions.find(auctionId);                            // look up auction
        if (it == auctions.end()) throw InvalidAuctionException("Unknown auction: " + auctionId);
        Auction& auction = it->second;
        if (currentTime >= auction.endTime) {                             // auction already over
            throw AuctionEndedException("Auction " + auctionId + " has already ended");
        }
        double requiredMinimum = auction.currentPrice + incrementStrategy->minIncrement(auction.currentPrice); // must clear this
        if (maxAmount < requiredMinimum) {                                   // bid does not clear the minimum
            for (auto& obs : observers) obs->onBidRejected(bidderId, auctionId, "Bid too low"); // notify
            throw BidNotAllowedException("Bid must be at least " + javaDouble(requiredMinimum));
        }
        if (bidderId == auction.highestBidderId) {                            // already the current leader
            for (auto& obs : observers) obs->onBidRejected(bidderId, auctionId, "Already the highest bidder"); // notify
            throw BidNotAllowedException(bidderId + " is already the highest bidder");
        }
        string bidId = factory.nextBidId();                                    // build id
        Bid bid(bidId, auctionId, bidderId, maxAmount);                          // build the bid record
        if (auction.highestBidderId.empty()) {                                    // this is the very first bid
            auction.highestBidderId = bidderId;                                      // this bidder leads
            auction.highestMax = maxAmount;                                             // their true maximum
            // currentPrice stays at the starting price, since there is no competitor to beat yet
        } else if (maxAmount > auction.highestMax) {                                // new challenger beats the old leader
            double oldHighestMax = auction.highestMax;                                // remember the old ceiling
            double newPrice = min(maxAmount, oldHighestMax + incrementStrategy->minIncrement(auction.currentPrice)); // just enough to beat it
            auction.highestBidderId = bidderId;                                          // new bidder takes the lead
            auction.highestMax = maxAmount;                                                // their true maximum
            auction.currentPrice = newPrice;                                                // update displayed price
        } else {                                                                       // old leader stays ahead
            double newPrice = min(auction.highestMax, maxAmount + incrementStrategy->minIncrement(auction.currentPrice)); // just enough to beat the challenger
            auction.currentPrice = newPrice;                                              // leader keeps lead at a higher price
        }
        for (auto& obs : observers) obs->onBidPlaced(bid, auction.currentPrice);       // notify
        if (auction.endTime-currentTime <= ANTI_SNIPE_WINDOW) {                          // this bid arrived late
            int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;                           // push the deadline out
            auction.endTime = newEndTime;                                                   // apply the extension
            for (auto& obs : observers) obs->onAuctionExtended(auctionId, newEndTime);         // notify
        }
        return bid; // hand back to caller
    }
};

int main() {
    AuctionService service(make_shared<FixedIncrementStrategy>());
    service.addObserver(make_shared<ConsoleAuctionObserver>());
    AuctionIdFactory factory;
    service.addAuction(Auction("A1", "ITEM1", "Seller", 100.0, 20));

    service.placeBid("A1", "Alice", 150.0, 0, factory);
    service.placeBid("A1", "Bob", 120.0, 1, factory);
    service.placeBid("A1", "Carol", 200.0, 2, factory);
    service.placeBid("A1", "Dave", 250.0, 18, factory);

    try {
        service.placeBid("A9", "Eve", 300.0, 19, factory);
    } catch (InvalidAuctionException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    return 0;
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
	service := NewAuctionService(FixedIncrementStrategy{})
	service.AddObserver(ConsoleAuctionObserver{})
	factory := &AuctionIdFactory{}
	service.AddAuction(NewAuction("A1", "ITEM1", "Seller", 100.0, 20))

	service.PlaceBid("A1", "Alice", 150.0, 0, factory)
	service.PlaceBid("A1", "Bob", 120.0, 1, factory)
	service.PlaceBid("A1", "Carol", 200.0, 2, factory)
	service.PlaceBid("A1", "Dave", 250.0, 18, factory)

	if _, err := service.PlaceBid("A9", "Eve", 300.0, 19, factory); err != nil {
		if e, ok := err.(*InvalidAuctionError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}

type BidNotAllowedError struct{ msg string }

func (e *BidNotAllowedError) Error() string { return e.msg }

type AuctionEndedError struct{ msg string }

func (e *AuctionEndedError) Error() string { return e.msg }

type InvalidAuctionError struct{ msg string }

func (e *InvalidAuctionError) Error() string { return e.msg }

const (
	antiSnipeWindow    = 5
	antiSnipeExtension = 10
)

type AuctionService struct {
	mu                sync.Mutex
	auctions          map[string]*Auction
	incrementStrategy BidIncrementStrategy
	observers         []AuctionObserver
}

func NewAuctionService(incrementStrategy BidIncrementStrategy) *AuctionService {
	return &AuctionService{auctions: make(map[string]*Auction), incrementStrategy: incrementStrategy}
}

func (s *AuctionService) AddAuction(auction *Auction) { s.auctions[auction.AuctionID()] = auction }

func (s *AuctionService) AddObserver(observer AuctionObserver) {
	s.observers = append(s.observers, observer)
}

func (s *AuctionService) PlaceBid(auctionID string, bidderID string, maxAmount float64, currentTime int, factory *AuctionIdFactory) (*Bid, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	auction, ok := s.auctions[auctionID]
	if !ok {
		return nil, &InvalidAuctionError{"Unknown auction: " + auctionID}
	}
	if currentTime >= auction.EndTime() {
		return nil, &AuctionEndedError{"Auction " + auctionID + " has already ended"}
	}
	requiredMinimum := auction.CurrentPrice() + s.incrementStrategy.MinIncrement(auction.CurrentPrice())
	if maxAmount < requiredMinimum {
		for _, obs := range s.observers {
			obs.OnBidRejected(bidderID, auctionID, "Bid too low")
		}
		return nil, &BidNotAllowedError{"Bid must be at least " + javaDouble(requiredMinimum)}
	}
	if bidderID == auction.HighestBidderID() {
		for _, obs := range s.observers {
			obs.OnBidRejected(bidderID, auctionID, "Already the highest bidder")
		}
		return nil, &BidNotAllowedError{bidderID + " is already the highest bidder"}
	}
	bidID := factory.NextBidID()
	bid := NewBid(bidID, auctionID, bidderID, maxAmount)
	if auction.HighestBidderID() == "" {
		auction.SetHighestBidderID(bidderID)
		auction.SetHighestMax(maxAmount)
	} else if maxAmount > auction.HighestMax() {
		oldHighestMax := auction.HighestMax()
		newPrice := minFloat(maxAmount, oldHighestMax+s.incrementStrategy.MinIncrement(auction.CurrentPrice()))
		auction.SetHighestBidderID(bidderID)
		auction.SetHighestMax(maxAmount)
		auction.SetCurrentPrice(newPrice)
	} else {
		newPrice := minFloat(auction.HighestMax(), maxAmount+s.incrementStrategy.MinIncrement(auction.CurrentPrice()))
		auction.SetCurrentPrice(newPrice)
	}
	for _, obs := range s.observers {
		obs.OnBidPlaced(bid, auction.CurrentPrice())
	}
	if auction.EndTime()-currentTime <= antiSnipeWindow {
		newEndTime := currentTime + antiSnipeExtension
		auction.SetEndTime(newEndTime)
		for _, obs := range s.observers {
			obs.OnAuctionExtended(auctionID, newEndTime)
		}
	}
	return bid, nil
}

func minFloat(a float64, b float64) float64 {
	if a < b {
		return a
	}
	return b
}

type AuctionStatus int

const (
	Active AuctionStatus = iota
	Ended
)

func (s AuctionStatus) String() string {
	if s == Active {
		return "ACTIVE"
	}
	return "ENDED"
}

type Auction struct {
	auctionID       string
	itemID          string
	sellerID        string
	highestBidderID string
	highestMax      float64
	currentPrice    float64
	endTime         int
	status          AuctionStatus
}

func NewAuction(auctionID string, itemID string, sellerID string, startingPrice float64, endTime int) *Auction {
	return &Auction{
		auctionID:       auctionID,
		itemID:          itemID,
		sellerID:        sellerID,
		highestBidderID: "",
		highestMax:      0.0,
		currentPrice:    startingPrice,
		endTime:         endTime,
		status:          Active,
	}
}

func (a *Auction) AuctionID() string { return a.auctionID }

func (a *Auction) HighestBidderID() string { return a.highestBidderID }

func (a *Auction) SetHighestBidderID(id string) { a.highestBidderID = id }

func (a *Auction) HighestMax() float64 { return a.highestMax }

func (a *Auction) SetHighestMax(max float64) { a.highestMax = max }

func (a *Auction) CurrentPrice() float64 { return a.currentPrice }

func (a *Auction) SetCurrentPrice(price float64) { a.currentPrice = price }

func (a *Auction) EndTime() int { return a.endTime }

func (a *Auction) SetEndTime(endTime int) { a.endTime = endTime }

func (a *Auction) Status() AuctionStatus { return a.status }

func (a *Auction) SetStatus(status AuctionStatus) { a.status = status }

type Bid struct {
	bidID     string
	auctionID string
	bidderID  string
	maxAmount float64
}

func NewBid(bidID string, auctionID string, bidderID string, maxAmount float64) *Bid {
	return &Bid{bidID: bidID, auctionID: auctionID, bidderID: bidderID, maxAmount: maxAmount}
}

func (b *Bid) BidID() string { return b.bidID }

func (b *Bid) BidderID() string { return b.bidderID }

func (b *Bid) MaxAmount() float64 { return b.maxAmount }

type AuctionIdFactory struct {
	auctionCounter int
	bidCounter     int
}

func (f *AuctionIdFactory) NextAuctionID() string {
	f.auctionCounter++
	return "A" + strconv.Itoa(f.auctionCounter)
}

func (f *AuctionIdFactory) NextBidID() string {
	f.bidCounter++
	return "B" + strconv.Itoa(f.bidCounter)
}

type BidIncrementStrategy interface {
	MinIncrement(currentPrice float64) float64
}

type FixedIncrementStrategy struct{}

func (f FixedIncrementStrategy) MinIncrement(currentPrice float64) float64 {
	return 5.0
}

type AuctionObserver interface {
	OnBidPlaced(bid *Bid, newPrice float64)
	OnBidRejected(bidderID string, auctionID string, reason string)
	OnAuctionExtended(auctionID string, newEndTime int)
	OnAuctionEnded(auctionID string, winnerID string, finalPrice float64)
}

type ConsoleAuctionObserver struct{}

func (c ConsoleAuctionObserver) OnBidPlaced(bid *Bid, newPrice float64) {
	fmt.Println("Bid " + bid.BidID() + " placed by " + bid.BidderID() + ", new price " + javaDouble(newPrice))
}

func (c ConsoleAuctionObserver) OnBidRejected(bidderID string, auctionID string, reason string) {
	fmt.Println("Bid rejected for " + bidderID + " on " + auctionID + ": " + reason)
}

func (c ConsoleAuctionObserver) OnAuctionExtended(auctionID string, newEndTime int) {
	fmt.Println("Auction " + auctionID + " extended to end time " + strconv.Itoa(newEndTime))
}

func (c ConsoleAuctionObserver) OnAuctionEnded(auctionID string, winnerID string, finalPrice float64) {
	fmt.Println("Auction " + auctionID + " ended, winner " + winnerID + " at " + javaDouble(finalPrice))
}

func javaDouble(v float64) string {
	if v == math.Floor(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        AuctionService service = new AuctionService(new FixedIncrementStrategy());
        service.AddObserver(new ConsoleAuctionObserver());
        AuctionIdFactory factory = new AuctionIdFactory();
        service.AddAuction(new Auction("A1", "ITEM1", "Seller", 100.0, 20));

        service.PlaceBid("A1", "Alice", 150.0, 0, factory);
        service.PlaceBid("A1", "Bob", 120.0, 1, factory);
        service.PlaceBid("A1", "Carol", 200.0, 2, factory);
        service.PlaceBid("A1", "Dave", 250.0, 18, factory);

        try
        {
            service.PlaceBid("A9", "Eve", 300.0, 19, factory);
        }
        catch (InvalidAuctionException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

class BidNotAllowedException : Exception
{
    public BidNotAllowedException(string msg) : base(msg) { }
}

class AuctionEndedException : Exception
{
    public AuctionEndedException(string msg) : base(msg) { }
}

class InvalidAuctionException : Exception
{
    public InvalidAuctionException(string msg) : base(msg) { }
}

class AuctionService
{
    private readonly Dictionary<string, Auction> auctions = new Dictionary<string, Auction>();
    private readonly BidIncrementStrategy incrementStrategy;
    private readonly List<AuctionObserver> observers = new List<AuctionObserver>();
    private readonly object sync = new object();
    private const int ANTI_SNIPE_WINDOW = 5;
    private const int ANTI_SNIPE_EXTENSION = 10;

    public AuctionService(BidIncrementStrategy incrementStrategy)
    {
        this.incrementStrategy = incrementStrategy;
    }

    public void AddAuction(Auction auction) { auctions[auction.AuctionId] = auction; }
    public void AddObserver(AuctionObserver observer) { observers.Add(observer); }

    public Bid PlaceBid(string auctionId, string bidderId, double maxAmount, int currentTime, AuctionIdFactory factory)
    {
        lock (sync)
        {
            Auction auction;
            if (!auctions.TryGetValue(auctionId, out auction))
            {
                throw new InvalidAuctionException("Unknown auction: " + auctionId);
            }
            if (currentTime >= auction.EndTime)
            {
                throw new AuctionEndedException("Auction " + auctionId + " has already ended");
            }
            double requiredMinimum = auction.CurrentPrice + incrementStrategy.MinIncrement(auction.CurrentPrice);
            if (maxAmount < requiredMinimum)
            {
                foreach (AuctionObserver obs in observers) obs.OnBidRejected(bidderId, auctionId, "Bid too low");
                throw new BidNotAllowedException("Bid must be at least " + Price.Text(requiredMinimum));
            }
            if (bidderId == auction.HighestBidderId)
            {
                foreach (AuctionObserver obs in observers) obs.OnBidRejected(bidderId, auctionId, "Already the highest bidder");
                throw new BidNotAllowedException(bidderId + " is already the highest bidder");
            }
            string bidId = factory.NextBidId();
            Bid bid = new Bid(bidId, auctionId, bidderId, maxAmount);
            if (auction.HighestBidderId == null)
            {
                auction.HighestBidderId = bidderId;
                auction.HighestMax = maxAmount;
            }
            else if (maxAmount > auction.HighestMax)
            {
                double oldHighestMax = auction.HighestMax;
                double newPrice = Math.Min(maxAmount, oldHighestMax + incrementStrategy.MinIncrement(auction.CurrentPrice));
                auction.HighestBidderId = bidderId;
                auction.HighestMax = maxAmount;
                auction.CurrentPrice = newPrice;
            }
            else
            {
                double newPrice = Math.Min(auction.HighestMax, maxAmount + incrementStrategy.MinIncrement(auction.CurrentPrice));
                auction.CurrentPrice = newPrice;
            }
            foreach (AuctionObserver obs in observers) obs.OnBidPlaced(bid, auction.CurrentPrice);
            if (auction.EndTime - currentTime <= ANTI_SNIPE_WINDOW)
            {
                int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;
                auction.EndTime = newEndTime;
                foreach (AuctionObserver obs in observers) obs.OnAuctionExtended(auctionId, newEndTime);
            }
            return bid;
        }
    }
}

enum AuctionStatus
{
    ACTIVE,
    ENDED
}

class Auction
{
    public string AuctionId { get; private set; }
    public string ItemId { get; private set; }
    public string SellerId { get; private set; }
    public string HighestBidderId { get; set; }
    public double HighestMax { get; set; }
    public double CurrentPrice { get; set; }
    public int EndTime { get; set; }
    public AuctionStatus Status { get; set; }

    public Auction(string auctionId, string itemId, string sellerId, double startingPrice, int endTime)
    {
        AuctionId = auctionId;
        ItemId = itemId;
        SellerId = sellerId;
        HighestBidderId = null;
        HighestMax = 0.0;
        CurrentPrice = startingPrice;
        EndTime = endTime;
        Status = AuctionStatus.ACTIVE;
    }
}

class Bid
{
    public string BidId { get; private set; }
    public string AuctionId { get; private set; }
    public string BidderId { get; private set; }
    public double MaxAmount { get; private set; }

    public Bid(string bidId, string auctionId, string bidderId, double maxAmount)
    {
        BidId = bidId;
        AuctionId = auctionId;
        BidderId = bidderId;
        MaxAmount = maxAmount;
    }
}

class AuctionIdFactory
{
    private int auctionCounter = 0;
    private int bidCounter = 0;

    public string NextAuctionId()
    {
        auctionCounter++;
        return "A" + auctionCounter;
    }

    public string NextBidId()
    {
        bidCounter++;
        return "B" + bidCounter;
    }
}

interface BidIncrementStrategy
{
    double MinIncrement(double currentPrice);
}

class FixedIncrementStrategy : BidIncrementStrategy
{
    public double MinIncrement(double currentPrice)
    {
        return 5.0;
    }
}

interface AuctionObserver
{
    void OnBidPlaced(Bid bid, double newPrice);
    void OnBidRejected(string bidderId, string auctionId, string reason);
    void OnAuctionExtended(string auctionId, int newEndTime);
    void OnAuctionEnded(string auctionId, string winnerId, double finalPrice);
}

class ConsoleAuctionObserver : AuctionObserver
{
    public void OnBidPlaced(Bid bid, double newPrice)
    {
        Console.WriteLine("Bid " + bid.BidId + " placed by " + bid.BidderId + ", new price " + Price.Text(newPrice));
    }

    public void OnBidRejected(string bidderId, string auctionId, string reason)
    {
        Console.WriteLine("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    public void OnAuctionExtended(string auctionId, int newEndTime)
    {
        Console.WriteLine("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    public void OnAuctionEnded(string auctionId, string winnerId, double finalPrice)
    {
        Console.WriteLine("Auction " + auctionId + " ended, winner " + winnerId + " at " + Price.Text(finalPrice));
    }
}

static class Price
{
    public static string Text(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString(CultureInfo.InvariantCulture);
    }
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a new leader taking over, a rejected too-low bid, an anti-sniping extension triggered twice, and a final auction-ended rejection:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        AuctionService service = new AuctionService(new FixedIncrementStrategy());
        service.addObserver(new ConsoleAuctionObserver());
        AuctionIdFactory factory = new AuctionIdFactory();

        Auction auction = new Auction("A1", "ITEM1", "Seller", 100.0, 20);
        service.addAuction(auction);

        service.placeBid("A1", "Alice", 150.0, 0, factory);
        service.placeBid("A1", "Bob", 120.0, 1, factory);
        service.placeBid("A1", "Carol", 200.0, 2, factory);

        try {
            service.placeBid("A1", "Bob", 140.0, 3, factory);
        } catch (BidNotAllowedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.placeBid("A1", "Dave", 250.0, 18, factory);
        service.placeBid("A1", "Carol", 210.0, 25, factory);

        try {
            service.placeBid("A1", "Bob", 500.0, 41, factory);
        } catch (AuctionEndedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

enum AuctionStatus { ACTIVE, ENDED }

class Item {
    private final String itemId;
    private final String title;
    private final double startingPrice;

    public Item(String itemId, String title, double startingPrice) {
        this.itemId = itemId;
        this.title = title;
        this.startingPrice = startingPrice;
    }

    public String getItemId() { return itemId; }
    public double getStartingPrice() { return startingPrice; }
}

class Auction {
    private final String auctionId;
    private final String itemId;
    private final String sellerId;
    private String highestBidderId;
    private double highestMax;
    private double currentPrice;
    private int endTime;
    private AuctionStatus status;

    public Auction(String auctionId, String itemId, String sellerId, double startingPrice, int endTime) {
        this.auctionId = auctionId;
        this.itemId = itemId;
        this.sellerId = sellerId;
        this.highestBidderId = null;
        this.highestMax = 0.0;
        this.currentPrice = startingPrice;
        this.endTime = endTime;
        this.status = AuctionStatus.ACTIVE;
    }

    public String getAuctionId() { return auctionId; }
    public String getHighestBidderId() { return highestBidderId; }
    public void setHighestBidderId(String id) { this.highestBidderId = id; }
    public double getHighestMax() { return highestMax; }
    public void setHighestMax(double max) { this.highestMax = max; }
    public double getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(double price) { this.currentPrice = price; }
    public int getEndTime() { return endTime; }
    public void setEndTime(int endTime) { this.endTime = endTime; }
    public AuctionStatus getStatus() { return status; }
    public void setStatus(AuctionStatus status) { this.status = status; }
}

class Bid {
    private final String bidId;
    private final String auctionId;
    private final String bidderId;
    private final double maxAmount;

    public Bid(String bidId, String auctionId, String bidderId, double maxAmount) {
        this.bidId = bidId;
        this.auctionId = auctionId;
        this.bidderId = bidderId;
        this.maxAmount = maxAmount;
    }

    public String getBidId() { return bidId; }
    public String getBidderId() { return bidderId; }
    public double getMaxAmount() { return maxAmount; }
}

class AuctionIdFactory {
    private int auctionCounter = 0;
    private int bidCounter = 0;

    public String nextAuctionId() {
        auctionCounter++;
        return "A" + auctionCounter;
    }

    public String nextBidId() {
        bidCounter++;
        return "B" + bidCounter;
    }
}

interface BidIncrementStrategy {
    double minIncrement(double currentPrice);
}

class FixedIncrementStrategy implements BidIncrementStrategy {
    @Override
    public double minIncrement(double currentPrice) {
        return 5.0;
    }
}

interface AuctionObserver {
    void onBidPlaced(Bid bid, double newPrice);
    void onBidRejected(String bidderId, String auctionId, String reason);
    void onAuctionExtended(String auctionId, int newEndTime);
    void onAuctionEnded(String auctionId, String winnerId, double finalPrice);
}

class ConsoleAuctionObserver implements AuctionObserver {
    @Override
    public void onBidPlaced(Bid bid, double newPrice) {
        System.out.println("Bid " + bid.getBidId() + " placed by " + bid.getBidderId() + ", new price " + newPrice);
    }

    @Override
    public void onBidRejected(String bidderId, String auctionId, String reason) {
        System.out.println("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    @Override
    public void onAuctionExtended(String auctionId, int newEndTime) {
        System.out.println("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    @Override
    public void onAuctionEnded(String auctionId, String winnerId, double finalPrice) {
        System.out.println("Auction " + auctionId + " ended, winner " + winnerId + " at " + finalPrice);
    }
}

class BidNotAllowedException extends RuntimeException {
    public BidNotAllowedException(String msg) { super(msg); }
}
class AuctionEndedException extends RuntimeException {
    public AuctionEndedException(String msg) { super(msg); }
}
class InvalidAuctionException extends RuntimeException {
    public InvalidAuctionException(String msg) { super(msg); }
}

class AuctionService {
    private final Map<String, Auction> auctions = new HashMap<>();
    private final BidIncrementStrategy incrementStrategy;
    private final List<AuctionObserver> observers = new ArrayList<>();
    private static final int ANTI_SNIPE_WINDOW = 5;
    private static final int ANTI_SNIPE_EXTENSION = 10;

    public AuctionService(BidIncrementStrategy incrementStrategy) {
        this.incrementStrategy = incrementStrategy;
    }

    public void addAuction(Auction auction) { auctions.put(auction.getAuctionId(), auction); }
    public void addObserver(AuctionObserver observer) { observers.add(observer); }

    public synchronized Bid placeBid(String auctionId, String bidderId, double maxAmount, int currentTime, AuctionIdFactory factory) {
        Auction auction = auctions.get(auctionId);
        if (auction == null) throw new InvalidAuctionException("Unknown auction: " + auctionId);
        if (currentTime >= auction.getEndTime()) {
            throw new AuctionEndedException("Auction " + auctionId + " has already ended");
        }
        double requiredMinimum = auction.getCurrentPrice() + incrementStrategy.minIncrement(auction.getCurrentPrice());
        if (maxAmount < requiredMinimum) {
            for (AuctionObserver obs : observers) obs.onBidRejected(bidderId, auctionId, "Bid too low");
            throw new BidNotAllowedException("Bid must be at least " + requiredMinimum);
        }
        if (bidderId.equals(auction.getHighestBidderId())) {
            for (AuctionObserver obs : observers) obs.onBidRejected(bidderId, auctionId, "Already the highest bidder");
            throw new BidNotAllowedException(bidderId + " is already the highest bidder");
        }
        String bidId = factory.nextBidId();
        Bid bid = new Bid(bidId, auctionId, bidderId, maxAmount);
        if (auction.getHighestBidderId() == null) {
            auction.setHighestBidderId(bidderId);
            auction.setHighestMax(maxAmount);
        } else if (maxAmount > auction.getHighestMax()) {
            double oldHighestMax = auction.getHighestMax();
            double newPrice = Math.min(maxAmount, oldHighestMax + incrementStrategy.minIncrement(auction.getCurrentPrice()));
            auction.setHighestBidderId(bidderId);
            auction.setHighestMax(maxAmount);
            auction.setCurrentPrice(newPrice);
        } else {
            double newPrice = Math.min(auction.getHighestMax(), maxAmount + incrementStrategy.minIncrement(auction.getCurrentPrice()));
            auction.setCurrentPrice(newPrice);
        }
        for (AuctionObserver obs : observers) obs.onBidPlaced(bid, auction.getCurrentPrice());
        if (auction.getEndTime()-currentTime <= ANTI_SNIPE_WINDOW) {
            int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;
            auction.setEndTime(newEndTime);
            for (AuctionObserver obs : observers) obs.onAuctionExtended(auctionId, newEndTime);
        }
        return bid;
    }
}
```

**python**

```python
class AuctionStatus:
    ACTIVE = "ACTIVE"
    ENDED = "ENDED"

class Item:
    def __init__(self, item_id, title, starting_price):
        self.item_id = item_id
        self.title = title
        self.starting_price = starting_price

class Auction:
    def __init__(self, auction_id, item_id, seller_id, starting_price, end_time):
        self.auction_id = auction_id
        self.item_id = item_id
        self.seller_id = seller_id
        self.highest_bidder_id = None
        self.highest_max = 0.0
        self.current_price = starting_price
        self.end_time = end_time
        self.status = AuctionStatus.ACTIVE

class Bid:
    def __init__(self, bid_id, auction_id, bidder_id, max_amount):
        self.bid_id = bid_id
        self.auction_id = auction_id
        self.bidder_id = bidder_id
        self.max_amount = max_amount

class AuctionIdFactory:
    def __init__(self):
        self.auction_counter = 0
        self.bid_counter = 0

    def next_auction_id(self):
        self.auction_counter += 1
        return f"A{self.auction_counter}"

    def next_bid_id(self):
        self.bid_counter += 1
        return f"B{self.bid_counter}"

class BidIncrementStrategy:
    def min_increment(self, current_price):
        raise NotImplementedError

class FixedIncrementStrategy(BidIncrementStrategy):
    def min_increment(self, current_price):
        return 5.0

class AuctionObserver:
    def on_bid_placed(self, bid, new_price): raise NotImplementedError
    def on_bid_rejected(self, bidder_id, auction_id, reason): raise NotImplementedError
    def on_auction_extended(self, auction_id, new_end_time): raise NotImplementedError
    def on_auction_ended(self, auction_id, winner_id, final_price): raise NotImplementedError

class ConsoleAuctionObserver(AuctionObserver):
    def on_bid_placed(self, bid, new_price):
        print(f"Bid {bid.bid_id} placed by {bid.bidder_id}, new price {new_price}")

    def on_bid_rejected(self, bidder_id, auction_id, reason):
        print(f"Bid rejected for {bidder_id} on {auction_id}: {reason}")

    def on_auction_extended(self, auction_id, new_end_time):
        print(f"Auction {auction_id} extended to end time {new_end_time}")

    def on_auction_ended(self, auction_id, winner_id, final_price):
        print(f"Auction {auction_id} ended, winner {winner_id} at {final_price}")

class BidNotAllowedException(Exception): pass
class AuctionEndedException(Exception): pass
class InvalidAuctionException(Exception): pass

class AuctionService:
    ANTI_SNIPE_WINDOW = 5
    ANTI_SNIPE_EXTENSION = 10

    def __init__(self, increment_strategy):
        self.auctions = {}
        self.increment_strategy = increment_strategy
        self.observers = []

    def add_auction(self, auction):
        self.auctions[auction.auction_id] = auction

    def add_observer(self, observer):
        self.observers.append(observer)

    def place_bid(self, auction_id, bidder_id, max_amount, current_time, factory):
        auction = self.auctions.get(auction_id)
        if auction is None:
            raise InvalidAuctionException(f"Unknown auction: {auction_id}")
        if current_time >= auction.end_time:
            raise AuctionEndedException(f"Auction {auction_id} has already ended")
        required_minimum = auction.current_price + self.increment_strategy.min_increment(auction.current_price)
        if max_amount < required_minimum:
            for obs in self.observers:
                obs.on_bid_rejected(bidder_id, auction_id, "Bid too low")
            raise BidNotAllowedException(f"Bid must be at least {required_minimum}")
        if bidder_id == auction.highest_bidder_id:
            for obs in self.observers:
                obs.on_bid_rejected(bidder_id, auction_id, "Already the highest bidder")
            raise BidNotAllowedException(f"{bidder_id} is already the highest bidder")
        bid_id = factory.next_bid_id()
        bid = Bid(bid_id, auction_id, bidder_id, max_amount)
        if auction.highest_bidder_id is None:
            auction.highest_bidder_id = bidder_id
            auction.highest_max = max_amount
        elif max_amount > auction.highest_max:
            old_highest_max = auction.highest_max
            new_price = min(max_amount, old_highest_max + self.increment_strategy.min_increment(auction.current_price))
            auction.highest_bidder_id = bidder_id
            auction.highest_max = max_amount
            auction.current_price = new_price
        else:
            new_price = min(auction.highest_max, max_amount + self.increment_strategy.min_increment(auction.current_price))
            auction.current_price = new_price
        for obs in self.observers:
            obs.on_bid_placed(bid, auction.current_price)
        if auction.end_time-current_time <= self.ANTI_SNIPE_WINDOW:
            new_end_time = current_time + self.ANTI_SNIPE_EXTENSION
            auction.end_time = new_end_time
            for obs in self.observers:
                obs.on_auction_extended(auction_id, new_end_time)
        return bid

def main():
    service = AuctionService(FixedIncrementStrategy())
    service.add_observer(ConsoleAuctionObserver())
    factory = AuctionIdFactory()

    auction = Auction("A1", "ITEM1", "Seller", 100.0, 20)
    service.add_auction(auction)

    service.place_bid("A1", "Alice", 150.0, 0, factory)
    service.place_bid("A1", "Bob", 120.0, 1, factory)
    service.place_bid("A1", "Carol", 200.0, 2, factory)

    try:
        service.place_bid("A1", "Bob", 140.0, 3, factory)
    except BidNotAllowedException as e:
        print(f"Caught expected: {e}")

    service.place_bid("A1", "Dave", 250.0, 18, factory)
    service.place_bid("A1", "Carol", 210.0, 25, factory)

    try:
        service.place_bid("A1", "Bob", 500.0, 41, factory)
    except AuctionEndedException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <sstream>
#include <iomanip>
#include <cmath>
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

string javaDouble(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

enum class AuctionStatus { ACTIVE, ENDED };

class Item {
public:
    string itemId;
    string title;
    double startingPrice;

    Item() {}
    Item(string id, string t, double price) : itemId(id), title(t), startingPrice(price) {}
};

class Auction {
public:
    string auctionId;
    string itemId;
    string sellerId;
    string highestBidderId;
    double highestMax;
    double currentPrice;
    int endTime;
    AuctionStatus status;

    Auction() : highestMax(0.0), currentPrice(0.0), endTime(0), status(AuctionStatus::ACTIVE) {}
    Auction(string id, string item, string seller, double startingPrice, int end)
        : auctionId(id), itemId(item), sellerId(seller), highestBidderId(""), highestMax(0.0),
          currentPrice(startingPrice), endTime(end), status(AuctionStatus::ACTIVE) {}
};

class Bid {
public:
    string bidId;
    string auctionId;
    string bidderId;
    double maxAmount;

    Bid() : maxAmount(0.0) {}
    Bid(string id, string auction, string bidder, double amount)
        : bidId(id), auctionId(auction), bidderId(bidder), maxAmount(amount) {}
};

class AuctionIdFactory {
    int auctionCounter = 0;
    int bidCounter = 0;

public:
    string nextAuctionId() {
        auctionCounter++;
        return "A" + to_string(auctionCounter);
    }

    string nextBidId() {
        bidCounter++;
        return "B" + to_string(bidCounter);
    }
};

class BidIncrementStrategy {
public:
    virtual double minIncrement(double currentPrice) = 0;
    virtual ~BidIncrementStrategy() {}
};

class FixedIncrementStrategy : public BidIncrementStrategy {
public:
    double minIncrement(double currentPrice) override {
        return 5.0;
    }
};

class AuctionObserver {
public:
    virtual void onBidPlaced(const Bid& bid, double newPrice) = 0;
    virtual void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) = 0;
    virtual void onAuctionExtended(const string& auctionId, int newEndTime) = 0;
    virtual void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) = 0;
    virtual ~AuctionObserver() {}
};

class ConsoleAuctionObserver : public AuctionObserver {
public:
    void onBidPlaced(const Bid& bid, double newPrice) override {
        cout << "Bid " << bid.bidId << " placed by " << bid.bidderId << ", new price " << javaDouble(newPrice) << endl;
    }
    void onBidRejected(const string& bidderId, const string& auctionId, const string& reason) override {
        cout << "Bid rejected for " << bidderId << " on " << auctionId << ": " << reason << endl;
    }
    void onAuctionExtended(const string& auctionId, int newEndTime) override {
        cout << "Auction " << auctionId << " extended to end time " << newEndTime << endl;
    }
    void onAuctionEnded(const string& auctionId, const string& winnerId, double finalPrice) override {
        cout << "Auction " << auctionId << " ended, winner " << winnerId << " at " << javaDouble(finalPrice) << endl;
    }
};

class BidNotAllowedException : public runtime_error {
public: BidNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class AuctionEndedException : public runtime_error {
public: AuctionEndedException(const string& msg) : runtime_error(msg) {}
};
class InvalidAuctionException : public runtime_error {
public: InvalidAuctionException(const string& msg) : runtime_error(msg) {}
};

class AuctionService {
    map<string, Auction> auctions;
    shared_ptr<BidIncrementStrategy> incrementStrategy;
    vector<shared_ptr<AuctionObserver>> observers;
    static const int ANTI_SNIPE_WINDOW = 5;
    static const int ANTI_SNIPE_EXTENSION = 10;

public:
    AuctionService(shared_ptr<BidIncrementStrategy> strategy) : incrementStrategy(strategy) {}

    void addAuction(Auction auction) { auctions.insert({auction.auctionId, auction}); }
    void addObserver(shared_ptr<AuctionObserver> observer) { observers.push_back(observer); }

    Bid placeBid(string auctionId, string bidderId, double maxAmount, int currentTime, AuctionIdFactory& factory) {
        auto it = auctions.find(auctionId);
        if (it == auctions.end()) throw InvalidAuctionException("Unknown auction: " + auctionId);
        Auction& auction = it->second;
        if (currentTime >= auction.endTime) {
            throw AuctionEndedException("Auction " + auctionId + " has already ended");
        }
        double requiredMinimum = auction.currentPrice + incrementStrategy->minIncrement(auction.currentPrice);
        if (maxAmount < requiredMinimum) {
            for (auto& obs : observers) obs->onBidRejected(bidderId, auctionId, "Bid too low");
            throw BidNotAllowedException("Bid must be at least " + javaDouble(requiredMinimum));
        }
        if (bidderId == auction.highestBidderId) {
            for (auto& obs : observers) obs->onBidRejected(bidderId, auctionId, "Already the highest bidder");
            throw BidNotAllowedException(bidderId + " is already the highest bidder");
        }
        string bidId = factory.nextBidId();
        Bid bid(bidId, auctionId, bidderId, maxAmount);
        if (auction.highestBidderId.empty()) {
            auction.highestBidderId = bidderId;
            auction.highestMax = maxAmount;
        } else if (maxAmount > auction.highestMax) {
            double oldHighestMax = auction.highestMax;
            double newPrice = min(maxAmount, oldHighestMax + incrementStrategy->minIncrement(auction.currentPrice));
            auction.highestBidderId = bidderId;
            auction.highestMax = maxAmount;
            auction.currentPrice = newPrice;
        } else {
            double newPrice = min(auction.highestMax, maxAmount + incrementStrategy->minIncrement(auction.currentPrice));
            auction.currentPrice = newPrice;
        }
        for (auto& obs : observers) obs->onBidPlaced(bid, auction.currentPrice);
        if (auction.endTime-currentTime <= ANTI_SNIPE_WINDOW) {
            int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;
            auction.endTime = newEndTime;
            for (auto& obs : observers) obs->onAuctionExtended(auctionId, newEndTime);
        }
        return bid;
    }
};

int main() {
    auto service = AuctionService(make_shared<FixedIncrementStrategy>());
    service.addObserver(make_shared<ConsoleAuctionObserver>());
    AuctionIdFactory factory;

    Auction auction("A1", "ITEM1", "Seller", 100.0, 20);
    service.addAuction(auction);

    service.placeBid("A1", "Alice", 150.0, 0, factory);
    service.placeBid("A1", "Bob", 120.0, 1, factory);
    service.placeBid("A1", "Carol", 200.0, 2, factory);

    try {
        service.placeBid("A1", "Bob", 140.0, 3, factory);
    } catch (BidNotAllowedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.placeBid("A1", "Dave", 250.0, 18, factory);
    service.placeBid("A1", "Carol", 210.0, 25, factory);

    try {
        service.placeBid("A1", "Bob", 500.0, 41, factory);
    } catch (AuctionEndedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    return 0;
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
	service := NewAuctionService(FixedIncrementStrategy{})
	service.AddObserver(ConsoleAuctionObserver{})
	factory := &AuctionIdFactory{}

	auction := NewAuction("A1", "ITEM1", "Seller", 100.0, 20)
	service.AddAuction(auction)

	service.PlaceBid("A1", "Alice", 150.0, 0, factory)
	service.PlaceBid("A1", "Bob", 120.0, 1, factory)
	service.PlaceBid("A1", "Carol", 200.0, 2, factory)

	if _, err := service.PlaceBid("A1", "Bob", 140.0, 3, factory); err != nil {
		if e, ok := err.(*BidNotAllowedError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.PlaceBid("A1", "Dave", 250.0, 18, factory)
	service.PlaceBid("A1", "Carol", 210.0, 25, factory)

	if _, err := service.PlaceBid("A1", "Bob", 500.0, 41, factory); err != nil {
		if e, ok := err.(*AuctionEndedError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}

type AuctionStatus int

const (
	Active AuctionStatus = iota
	Ended
)

func (s AuctionStatus) String() string {
	if s == Active {
		return "ACTIVE"
	}
	return "ENDED"
}

type Item struct {
	itemID        string
	title         string
	startingPrice float64
}

func NewItem(itemID string, title string, startingPrice float64) *Item {
	return &Item{itemID: itemID, title: title, startingPrice: startingPrice}
}

func (i *Item) ItemID() string { return i.itemID }

func (i *Item) StartingPrice() float64 { return i.startingPrice }

type Auction struct {
	auctionID       string
	itemID          string
	sellerID        string
	highestBidderID string
	highestMax      float64
	currentPrice    float64
	endTime         int
	status          AuctionStatus
}

func NewAuction(auctionID string, itemID string, sellerID string, startingPrice float64, endTime int) *Auction {
	return &Auction{
		auctionID:       auctionID,
		itemID:          itemID,
		sellerID:        sellerID,
		highestBidderID: "",
		highestMax:      0.0,
		currentPrice:    startingPrice,
		endTime:         endTime,
		status:          Active,
	}
}

func (a *Auction) AuctionID() string { return a.auctionID }

func (a *Auction) HighestBidderID() string { return a.highestBidderID }

func (a *Auction) SetHighestBidderID(id string) { a.highestBidderID = id }

func (a *Auction) HighestMax() float64 { return a.highestMax }

func (a *Auction) SetHighestMax(max float64) { a.highestMax = max }

func (a *Auction) CurrentPrice() float64 { return a.currentPrice }

func (a *Auction) SetCurrentPrice(price float64) { a.currentPrice = price }

func (a *Auction) EndTime() int { return a.endTime }

func (a *Auction) SetEndTime(endTime int) { a.endTime = endTime }

func (a *Auction) Status() AuctionStatus { return a.status }

func (a *Auction) SetStatus(status AuctionStatus) { a.status = status }

type Bid struct {
	bidID     string
	auctionID string
	bidderID  string
	maxAmount float64
}

func NewBid(bidID string, auctionID string, bidderID string, maxAmount float64) *Bid {
	return &Bid{bidID: bidID, auctionID: auctionID, bidderID: bidderID, maxAmount: maxAmount}
}

func (b *Bid) BidID() string { return b.bidID }

func (b *Bid) BidderID() string { return b.bidderID }

func (b *Bid) MaxAmount() float64 { return b.maxAmount }

type AuctionIdFactory struct {
	auctionCounter int
	bidCounter     int
}

func (f *AuctionIdFactory) NextAuctionID() string {
	f.auctionCounter++
	return "A" + strconv.Itoa(f.auctionCounter)
}

func (f *AuctionIdFactory) NextBidID() string {
	f.bidCounter++
	return "B" + strconv.Itoa(f.bidCounter)
}

type BidIncrementStrategy interface {
	MinIncrement(currentPrice float64) float64
}

type FixedIncrementStrategy struct{}

func (f FixedIncrementStrategy) MinIncrement(currentPrice float64) float64 {
	return 5.0
}

type AuctionObserver interface {
	OnBidPlaced(bid *Bid, newPrice float64)
	OnBidRejected(bidderID string, auctionID string, reason string)
	OnAuctionExtended(auctionID string, newEndTime int)
	OnAuctionEnded(auctionID string, winnerID string, finalPrice float64)
}

type ConsoleAuctionObserver struct{}

func (c ConsoleAuctionObserver) OnBidPlaced(bid *Bid, newPrice float64) {
	fmt.Println("Bid " + bid.BidID() + " placed by " + bid.BidderID() + ", new price " + javaDouble(newPrice))
}

func (c ConsoleAuctionObserver) OnBidRejected(bidderID string, auctionID string, reason string) {
	fmt.Println("Bid rejected for " + bidderID + " on " + auctionID + ": " + reason)
}

func (c ConsoleAuctionObserver) OnAuctionExtended(auctionID string, newEndTime int) {
	fmt.Println("Auction " + auctionID + " extended to end time " + strconv.Itoa(newEndTime))
}

func (c ConsoleAuctionObserver) OnAuctionEnded(auctionID string, winnerID string, finalPrice float64) {
	fmt.Println("Auction " + auctionID + " ended, winner " + winnerID + " at " + javaDouble(finalPrice))
}

type BidNotAllowedError struct{ msg string }

func (e *BidNotAllowedError) Error() string { return e.msg }

type AuctionEndedError struct{ msg string }

func (e *AuctionEndedError) Error() string { return e.msg }

type InvalidAuctionError struct{ msg string }

func (e *InvalidAuctionError) Error() string { return e.msg }

const (
	antiSnipeWindow    = 5
	antiSnipeExtension = 10
)

type AuctionService struct {
	mu                sync.Mutex
	auctions          map[string]*Auction
	incrementStrategy BidIncrementStrategy
	observers         []AuctionObserver
}

func NewAuctionService(incrementStrategy BidIncrementStrategy) *AuctionService {
	return &AuctionService{auctions: make(map[string]*Auction), incrementStrategy: incrementStrategy}
}

func (s *AuctionService) AddAuction(auction *Auction) { s.auctions[auction.AuctionID()] = auction }

func (s *AuctionService) AddObserver(observer AuctionObserver) {
	s.observers = append(s.observers, observer)
}

func (s *AuctionService) PlaceBid(auctionID string, bidderID string, maxAmount float64, currentTime int, factory *AuctionIdFactory) (*Bid, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	auction, ok := s.auctions[auctionID]
	if !ok {
		return nil, &InvalidAuctionError{"Unknown auction: " + auctionID}
	}
	if currentTime >= auction.EndTime() {
		return nil, &AuctionEndedError{"Auction " + auctionID + " has already ended"}
	}
	requiredMinimum := auction.CurrentPrice() + s.incrementStrategy.MinIncrement(auction.CurrentPrice())
	if maxAmount < requiredMinimum {
		for _, obs := range s.observers {
			obs.OnBidRejected(bidderID, auctionID, "Bid too low")
		}
		return nil, &BidNotAllowedError{"Bid must be at least " + javaDouble(requiredMinimum)}
	}
	if bidderID == auction.HighestBidderID() {
		for _, obs := range s.observers {
			obs.OnBidRejected(bidderID, auctionID, "Already the highest bidder")
		}
		return nil, &BidNotAllowedError{bidderID + " is already the highest bidder"}
	}
	bidID := factory.NextBidID()
	bid := NewBid(bidID, auctionID, bidderID, maxAmount)
	if auction.HighestBidderID() == "" {
		auction.SetHighestBidderID(bidderID)
		auction.SetHighestMax(maxAmount)
	} else if maxAmount > auction.HighestMax() {
		oldHighestMax := auction.HighestMax()
		newPrice := minFloat(maxAmount, oldHighestMax+s.incrementStrategy.MinIncrement(auction.CurrentPrice()))
		auction.SetHighestBidderID(bidderID)
		auction.SetHighestMax(maxAmount)
		auction.SetCurrentPrice(newPrice)
	} else {
		newPrice := minFloat(auction.HighestMax(), maxAmount+s.incrementStrategy.MinIncrement(auction.CurrentPrice()))
		auction.SetCurrentPrice(newPrice)
	}
	for _, obs := range s.observers {
		obs.OnBidPlaced(bid, auction.CurrentPrice())
	}
	if auction.EndTime()-currentTime <= antiSnipeWindow {
		newEndTime := currentTime + antiSnipeExtension
		auction.SetEndTime(newEndTime)
		for _, obs := range s.observers {
			obs.OnAuctionExtended(auctionID, newEndTime)
		}
	}
	return bid, nil
}

func minFloat(a float64, b float64) float64 {
	if a < b {
		return a
	}
	return b
}

func javaDouble(v float64) string {
	if v == math.Floor(v) {
		return strconv.FormatFloat(v, 'f', 1, 64)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        AuctionService service = new AuctionService(new FixedIncrementStrategy());
        service.AddObserver(new ConsoleAuctionObserver());
        AuctionIdFactory factory = new AuctionIdFactory();

        Auction auction = new Auction("A1", "ITEM1", "Seller", 100.0, 20);
        service.AddAuction(auction);

        service.PlaceBid("A1", "Alice", 150.0, 0, factory);
        service.PlaceBid("A1", "Bob", 120.0, 1, factory);
        service.PlaceBid("A1", "Carol", 200.0, 2, factory);

        try
        {
            service.PlaceBid("A1", "Bob", 140.0, 3, factory);
        }
        catch (BidNotAllowedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.PlaceBid("A1", "Dave", 250.0, 18, factory);
        service.PlaceBid("A1", "Carol", 210.0, 25, factory);

        try
        {
            service.PlaceBid("A1", "Bob", 500.0, 41, factory);
        }
        catch (AuctionEndedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

enum AuctionStatus
{
    ACTIVE,
    ENDED
}

class Item
{
    public string ItemId { get; private set; }
    public string Title { get; private set; }
    public double StartingPrice { get; private set; }

    public Item(string itemId, string title, double startingPrice)
    {
        ItemId = itemId;
        Title = title;
        StartingPrice = startingPrice;
    }
}

class Auction
{
    public string AuctionId { get; private set; }
    public string ItemId { get; private set; }
    public string SellerId { get; private set; }
    public string HighestBidderId { get; set; }
    public double HighestMax { get; set; }
    public double CurrentPrice { get; set; }
    public int EndTime { get; set; }
    public AuctionStatus Status { get; set; }

    public Auction(string auctionId, string itemId, string sellerId, double startingPrice, int endTime)
    {
        AuctionId = auctionId;
        ItemId = itemId;
        SellerId = sellerId;
        HighestBidderId = null;
        HighestMax = 0.0;
        CurrentPrice = startingPrice;
        EndTime = endTime;
        Status = AuctionStatus.ACTIVE;
    }
}

class Bid
{
    public string BidId { get; private set; }
    public string AuctionId { get; private set; }
    public string BidderId { get; private set; }
    public double MaxAmount { get; private set; }

    public Bid(string bidId, string auctionId, string bidderId, double maxAmount)
    {
        BidId = bidId;
        AuctionId = auctionId;
        BidderId = bidderId;
        MaxAmount = maxAmount;
    }
}

class AuctionIdFactory
{
    private int auctionCounter = 0;
    private int bidCounter = 0;

    public string NextAuctionId()
    {
        auctionCounter++;
        return "A" + auctionCounter;
    }

    public string NextBidId()
    {
        bidCounter++;
        return "B" + bidCounter;
    }
}

interface BidIncrementStrategy
{
    double MinIncrement(double currentPrice);
}

class FixedIncrementStrategy : BidIncrementStrategy
{
    public double MinIncrement(double currentPrice)
    {
        return 5.0;
    }
}

interface AuctionObserver
{
    void OnBidPlaced(Bid bid, double newPrice);
    void OnBidRejected(string bidderId, string auctionId, string reason);
    void OnAuctionExtended(string auctionId, int newEndTime);
    void OnAuctionEnded(string auctionId, string winnerId, double finalPrice);
}

class ConsoleAuctionObserver : AuctionObserver
{
    public void OnBidPlaced(Bid bid, double newPrice)
    {
        Console.WriteLine("Bid " + bid.BidId + " placed by " + bid.BidderId + ", new price " + Price.Text(newPrice));
    }

    public void OnBidRejected(string bidderId, string auctionId, string reason)
    {
        Console.WriteLine("Bid rejected for " + bidderId + " on " + auctionId + ": " + reason);
    }

    public void OnAuctionExtended(string auctionId, int newEndTime)
    {
        Console.WriteLine("Auction " + auctionId + " extended to end time " + newEndTime);
    }

    public void OnAuctionEnded(string auctionId, string winnerId, double finalPrice)
    {
        Console.WriteLine("Auction " + auctionId + " ended, winner " + winnerId + " at " + Price.Text(finalPrice));
    }
}

class BidNotAllowedException : Exception
{
    public BidNotAllowedException(string msg) : base(msg) { }
}

class AuctionEndedException : Exception
{
    public AuctionEndedException(string msg) : base(msg) { }
}

class InvalidAuctionException : Exception
{
    public InvalidAuctionException(string msg) : base(msg) { }
}

class AuctionService
{
    private readonly Dictionary<string, Auction> auctions = new Dictionary<string, Auction>();
    private readonly BidIncrementStrategy incrementStrategy;
    private readonly List<AuctionObserver> observers = new List<AuctionObserver>();
    private readonly object sync = new object();
    private const int ANTI_SNIPE_WINDOW = 5;
    private const int ANTI_SNIPE_EXTENSION = 10;

    public AuctionService(BidIncrementStrategy incrementStrategy)
    {
        this.incrementStrategy = incrementStrategy;
    }

    public void AddAuction(Auction auction) { auctions[auction.AuctionId] = auction; }
    public void AddObserver(AuctionObserver observer) { observers.Add(observer); }

    public Bid PlaceBid(string auctionId, string bidderId, double maxAmount, int currentTime, AuctionIdFactory factory)
    {
        lock (sync)
        {
            Auction auction;
            if (!auctions.TryGetValue(auctionId, out auction))
            {
                throw new InvalidAuctionException("Unknown auction: " + auctionId);
            }
            if (currentTime >= auction.EndTime)
            {
                throw new AuctionEndedException("Auction " + auctionId + " has already ended");
            }
            double requiredMinimum = auction.CurrentPrice + incrementStrategy.MinIncrement(auction.CurrentPrice);
            if (maxAmount < requiredMinimum)
            {
                foreach (AuctionObserver obs in observers) obs.OnBidRejected(bidderId, auctionId, "Bid too low");
                throw new BidNotAllowedException("Bid must be at least " + Price.Text(requiredMinimum));
            }
            if (bidderId == auction.HighestBidderId)
            {
                foreach (AuctionObserver obs in observers) obs.OnBidRejected(bidderId, auctionId, "Already the highest bidder");
                throw new BidNotAllowedException(bidderId + " is already the highest bidder");
            }
            string bidId = factory.NextBidId();
            Bid bid = new Bid(bidId, auctionId, bidderId, maxAmount);
            if (auction.HighestBidderId == null)
            {
                auction.HighestBidderId = bidderId;
                auction.HighestMax = maxAmount;
            }
            else if (maxAmount > auction.HighestMax)
            {
                double oldHighestMax = auction.HighestMax;
                double newPrice = Math.Min(maxAmount, oldHighestMax + incrementStrategy.MinIncrement(auction.CurrentPrice));
                auction.HighestBidderId = bidderId;
                auction.HighestMax = maxAmount;
                auction.CurrentPrice = newPrice;
            }
            else
            {
                double newPrice = Math.Min(auction.HighestMax, maxAmount + incrementStrategy.MinIncrement(auction.CurrentPrice));
                auction.CurrentPrice = newPrice;
            }
            foreach (AuctionObserver obs in observers) obs.OnBidPlaced(bid, auction.CurrentPrice);
            if (auction.EndTime - currentTime <= ANTI_SNIPE_WINDOW)
            {
                int newEndTime = currentTime + ANTI_SNIPE_EXTENSION;
                auction.EndTime = newEndTime;
                foreach (AuctionObserver obs in observers) obs.OnAuctionExtended(auctionId, newEndTime);
            }
            return bid;
        }
    }
}

static class Price
{
    public static string Text(double value)
    {
        if (value == Math.Floor(value))
        {
            return value.ToString("0.0", CultureInfo.InvariantCulture);
        }
        return value.ToString(CultureInfo.InvariantCulture);
    }
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/auction/
  Item.java
  AuctionStatus.java
  Auction.java
  Bid.java
  AuctionIdFactory.java
  BidIncrementStrategy.java
  FixedIncrementStrategy.java
  AuctionObserver.java
  ConsoleAuctionObserver.java
  AuctionService.java
  exceptions/
    BidNotAllowedException.java
    AuctionEndedException.java
    InvalidAuctionException.java
  Main.java
```

**python**

```python
auction/
  __init__.py
  item.py
  auction.py
  bid.py
  auction_id_factory.py
  increment_strategy.py
  auction_observer.py
  exceptions.py
  auction_service.py
  main.py
```

**cpp**

```cpp
auction/
  include/
    Item.h
    Auction.h
    Bid.h
    AuctionIdFactory.h
    BidIncrementStrategy.h
    AuctionObserver.h
    Exceptions.h
    AuctionService.h
  src/
    AuctionIdFactory.cpp
    FixedIncrementStrategy.cpp
    AuctionService.cpp
    main.cpp
```

**csharp**

```csharp
auction/
  Item.cs
  Auction.cs
  Bid.cs
  AuctionIdFactory.cs
  IncrementStrategy.cs
  AuctionObserver.cs
  Exceptions.cs
  AuctionService.cs
  Program.cs
```

**go**

```go
auction/
  item.go
  auction.go
  bid.go
  auction_id_factory.go
  increment_strategy.go
  auction_observer.go
  exceptions.go
  auction_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/auction/",
            "  Item.java",
            "  AuctionStatus.java",
            "  Auction.java",
            "  Bid.java",
            "  AuctionIdFactory.java",
            "  BidIncrementStrategy.java",
            "  FixedIncrementStrategy.java",
            "  AuctionObserver.java",
            "  ConsoleAuctionObserver.java",
            "  AuctionService.java",
            "  exceptions/",
            "    BidNotAllowedException.java",
            "    AuctionEndedException.java",
            "    InvalidAuctionException.java",
            "  Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}
```

---

## Interview Discussion Points

- Why never reveal a bidder's true maximum to anyone, including the losing bidders? Because doing so would let a competitor bid exactly one increment above it deliberately, defeating the entire purpose of proxy bidding, which is to let a bidder state their true ceiling once without needing to babysit the auction.
- Why extend the deadline rather than simply rejecting bids placed too close to the end? Because rejecting late bids would let a sniper deliberately time their bid to land just after that cutoff and never be challenged at all; extending the deadline instead gives every other bidder a genuine chance to respond.
- How would you support a bidder raising their own maximum bid? Detect that the incoming bidderId already equals the current leader and, instead of rejecting outright, update their stored maximum if it is higher, without changing who currently leads or the displayed price unless a competing bid now exceeds the new maximum.

---

## Trade-offs & Alternative Designs

- **Proxy bidding vs simple highest-bid-wins:** proxy bidding lets a bidder participate once and trust the system to bid minimally on their behalf, a much better experience than requiring them to manually respond to every competing bid, at the cost of a genuinely more complex pricing algorithm to implement correctly.
- **Anti-sniping extension vs a hard fixed deadline:** a hard deadline is simpler to reason about, but rewards bidders who snipe in the final second at the expense of everyone who bid earlier and in good faith; a self-extending deadline is fairer at the cost of an auction's actual end time being unpredictable in advance.
- **Fixed increment vs tiered increment:** a fixed increment is simple and predictable, at the cost of feeling either too small on an expensive item or too large on a cheap one; a tiered strategy fixes that at the cost of a slightly more complex rule to communicate to users.

---

## Production Considerations & Best Practices

- Persist items, auctions, and bids in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit bid/extension/ended events to a message queue so downstream systems (outbid notifications, closing-soon alerts, payment processing) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to placeBid so retried network requests cannot double-apply the same bid.
- Expose metrics on how often auctions get extended, which can reveal whether the anti-snipe window is calibrated appropriately for how bidders actually behave.
