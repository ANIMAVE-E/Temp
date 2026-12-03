# Design Online Auction System

*High Level Design Interview Practice › E-commerce & Marketplace*

Difficulty: **Medium** · Asked: **Medium** · Companies: eBay, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-online-auction-system

## 1. Problem Statement

Design an online auction system, the mechanism behind an English-style auction where a single item is listed for a fixed window of time, competing bidders place bids trying to become the current highest bidder, and whoever holds the highest bid when the auction closes wins and pays. This category has already covered fixed-price commerce at moderate scale and at an extreme, instantaneous scale. This is a fundamentally different shape of problem: price is discovered gradually over an extended time window through genuine competition between bidders, rather than being fixed in advance, and the system has to protect that competition from being unfairly short-circuited in the final seconds.

![Competing bidders submit bids to a proxy bidding engine, which automatically raises the current price to just outbid the loser, and a bid arriving near the closing time extends the auction rather than letting it end unfairly early](../images/design-online-auction-system/1785396018264-311949533.png)

The two techniques that define this design are proxy bidding, where a bidder submits a single private maximum and the system automatically bids on their behalf only as much as needed to stay ahead, and anti-sniping time extension, where a bid arriving in the final moments pushes the closing time further out so a determined last-second bidder cannot unfairly end the competition before others can respond.

---

## 2. Functional Requirements

A seller should be able to list an item with a starting price, a minimum bid increment, and a closing time. A bidder should be able to submit a private maximum bid, with the system automatically bidding on their behalf up to that maximum. Every watcher of an auction should be able to see the current price and who currently holds the highest bid, without ever seeing any bidder's private maximum. A bid arriving close enough to the scheduled closing time should extend that closing time. When an auction closes, the highest bidder should be charged and the seller notified.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second is what most distinguishes this problem from ordinary fixed-price commerce.

![Fair tamper-proof bidding, resistance to last-second sniping, a single consistent current price per item, bids reflected immediately to watchers, and trustworthy payment only on genuine close](../images/design-online-auction-system/1785230427466-660181582.png)

Fair, tamper-proof bidding means no bidder should ever be able to see another bidder's private maximum, since knowing it would let them bid exactly one increment above it and win unfairly. Resistance to last-second sniping means a bid placed in the final seconds should not unfairly end the auction before other genuine bidders can respond to it. A single consistent current price means two bidders must never both simultaneously believe they are the current highest bidder for the same item. Bids reflected immediately means everyone watching an auction should see the current price update within a second or two of a new bid landing. And trustworthy payment means only the genuine winning bidder is charged, and only once the auction has actually, definitively closed.

---

## 4. Clarifying Questions

- Is the anti-sniping extension window and extension length fixed platform-wide, or configurable per listing category?
- Should a seller be able to set a reserve price below which the item does not sell even to the highest bidder?
- Is shill bidding detection, a seller or their associate bidding on their own item to inflate the price, in scope in depth, or assumed handled by an upstream trust and safety system?
- Should bidders be notified in real time when they are outbid, or is polling the current price acceptable?
- Is payment processing itself in scope, or can this design assume the payment system this project already covers handles it once an auction closes?

---

## 5. Assumptions & Constraints

This design assumes a fixed, platform-wide anti-sniping window and extension length for simplicity, though the same underlying mechanism supports per-category configuration equally well. Payment processing is assumed to reuse the payment system this project already covers, triggered only once an auction definitively closes with a genuine winning bid. Shill bidding and collusion detection is assumed to run as a pattern-matching layer over bid history, flagged for review rather than automatically blocking bids outright, since falsely blocking a genuine bidder is a worse outcome than a brief investigative delay.

---

## 6. Capacity Estimation

A single popular item can realistically attract thousands of competing bidders across its entire listing window, with bidding activity concentrating heavily in the final minutes before the scheduled close, exactly the load pattern the anti-sniping mechanism exists to handle gracefully. Each individual proxy bid decision needs to complete in well under a second for the experience to feel genuinely live to bidders actively watching a closing auction.

![A single popular item can attract thousands of competing bidders, with activity concentrating heavily in the final minutes before closing, and each proxy bid decision needing to complete in well under a second](../images/design-online-auction-system/1785230429092-389677194.png)

---

## 7. High-Level Architecture

A bidder's submitted maximum bid reaches the bidding service, which hands it to the proxy bidding engine to evaluate against the item's single authoritative auction state. The engine raises the current price only as much as needed to outbid the loser, and the close scheduler independently tracks whether this bid falls within the anti-sniping window, extending the closing time if so. Once the scheduler determines an auction has genuinely closed, the winning bid is handed to the payment service.

![A bid flows through the bidding service to the proxy engine, which updates the single authoritative auction state, watched by a close scheduler that hands a genuinely closed auction to the payment service](../images/design-online-auction-system/1785396018494-648883218.png)

### 7.1 Proxy Bidding

A bidder submits a single private maximum bid rather than manually re-bidding every time they are outbid. If this maximum does not exceed the current highest bidder's own private maximum, the current highest bidder stays winning and the price only rises enough to just outbid the new, losing bidder. If it does exceed the current highest bidder's maximum, the new bidder becomes the highest bidder, with the price rising only enough to just outbid the previous highest bidder's maximum, never jumping all the way to the new bidder's own true maximum.

![A new private maximum bid that does not exceed the current highest bidder's own maximum leaves that bidder winning; one that does exceed it makes the new bidder the highest bidder, in both cases the price rising only enough to just outbid the loser](../images/design-online-auction-system/1785230432314-778783832.png)

### 7.2 Anti-Sniping Extension

Every bid is checked against the auction's current scheduled closing time. If it arrives within the anti-sniping window of that closing time, the closing time is pushed further out, giving other genuine bidders a real chance to respond. A bid arriving well before the window is left entirely unaffected.

![A bid arriving within the anti sniping window of the current closing time pushes that closing time further out; a bid arriving earlier leaves the closing time unchanged](../images/design-online-auction-system/1785230433985-322827275.png)

### 7.3 The Hidden Maximum

A bidder's own private maximum is never revealed to any other bidder, or even shown back to competing bidders indirectly, only the current price and the identity of the current highest bidder are ever visible. This is what makes proxy bidding fair, revealing a maximum would let a competitor bid exactly one increment above it and win with certainty.

![A bidder's own private maximum is never revealed to any other bidder, only the current price and current highest bidder identity are ever visible](../images/design-online-auction-system/1785230435602-202131349.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Bidding Service | Accepts a bidder's private maximum bid and coordinates its evaluation | The entry point every bid passes through | Scales horizontally across many different auction items |
| Proxy Bidding Engine | Automatically raises the current price only as much as needed to outbid the loser | This is where the fairness guarantee of hidden maximums is actually enforced | Owns exactly one item at a time, never parallelized per item |
| Single Authoritative Auction State | The one, fast source of truth for an item's current price and current winner | Prevents two bidders from ever simultaneously believing they are winning | Deliberately single-writer per item, made highly available instead |
| Auction Close Scheduler | Tracks each item's closing time and applies anti-sniping extensions | What decides exactly when an auction genuinely, finally closes | Scales with number of concurrently active auction items |
| Payment Service | Charges the genuine winning bidder once an auction definitively closes | What actually converts a won auction into a completed sale | Reuses the existing payment system this project already covers |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /auctions/:itemId | GET | View an item's current price and current highest bidder, never any private maximum |
| /auctions/:itemId/bids | POST | Submit a private maximum bid on this item |
| /auctions/:itemId/close | POST | Internal, invoked by the close scheduler once an item's closing time genuinely passes |

The bid submission endpoint deliberately only ever returns whether the submitting bidder is now winning or was outbid, never any other bidder's private maximum, enforcing the hidden-maximum guarantee directly at the API boundary.

---

## 10. Database Design

![AuctionItem, AuctionState holding the single authoritative current price and current winner, and Bid recording every submitted private maximum](../images/design-online-auction-system/1785230437320-8447455.png)

AuctionState is deliberately a single row per auction item, never sharded, since exactly one authoritative decision point must exist for a single item's current price and current winner.

---

## 11. Data Modeling Decisions

An item's current price and current winner are modeled as a single, fast, in-memory-backed value rather than being recomputed from the full bid history on every read, since watchers need to see it update within a second or two. Every submitted bid, including every bidder's private maximum, is still durably recorded, both to reconstruct exactly how the current price was reached and to support later shill-bidding or collusion analysis.

---

## 12. High-Level Data Flow

### 12.1 Proxy Bid Flow

![A bidder's private maximum is evaluated against the current highest bidder's own maximum, and the price rises only enough to just outbid whichever bidder loses](../images/design-online-auction-system/1785230438991-465854678.png)

### 12.2 Anti-Sniping Flow

![A bid arriving with very little time left before closing is checked against the anti sniping window and, if within it, pushes the closing time further out](../images/design-online-auction-system/1785230440582-393561371.png)

---

## 13. Detailed Workflows

The happy path is the proxy bid flow above, a bidder's maximum cleanly evaluated and the price adjusted to just outbid the loser. The workflow worth walking through separately is a bid landing right at the edge of an auction's closing time, rather than simply letting the auction end and potentially reward whichever bidder happened to act last, the anti-sniping extension gives every genuinely interested bidder a fair chance to respond, repeating as many times as bids keep arriving within the window, until a bid finally arrives outside it and the auction is allowed to actually close.

---

## 14. Caching Strategy

![An item's mostly static listing and description content is served from cache, while the live current price is cached with only a short refresh interval](../images/design-online-auction-system/1785230442358-962976086.png)

Item listing and description pages are viewed far more often than bids are actually placed, caching that mostly static content aggressively keeps that browsing traffic from ever adding load to the far more sensitive bidding path.

---

## 15. Message Queues & Async Processing

![Every incoming bid for a given auction item is placed into a strictly ordered, per-item queue, applied one at a time by that item's proxy bidding engine](../images/design-online-auction-system/1785230443939-558293833.png)

Processing every item's bids through its own strictly ordered queue is what guarantees the proxy bidding engine always evaluates bids in the exact order they genuinely arrived, which is essential to the fairness guarantee, an out-of-order evaluation could let a later bid unfairly win against an earlier, larger one.

---

## 16. Load Balancing Strategy

![Every bid for one specific auction item is routed to that item's own single authoritative writer, while a different item's bids are routed independently to its own separate single writer](../images/design-online-auction-system/1785230445873-699353670.png)

This mirrors the structural, deliberate single-writer pattern this project has already used for a genuinely scarce, single resource, one item's bidding cannot be split across multiple writers without risking two bidders simultaneously believing they hold the highest bid, but because each of many different items owns its own independent writer, the system as a whole still scales horizontally across items.

---

## 17. Scaling Strategy

![A growing number of concurrently active auction items triggers adding more independent per-item writers, while any single item still always keeps exactly one](../images/design-online-auction-system/1785396018260-250486216.png)

Scaling here means adding capacity for more simultaneously active items, each still owned by exactly one authoritative writer, never attempting to parallelize the bidding for any single item itself.

---

## 18. Database Scaling

Auction state scales the same way the writer layer does, horizontally across many independent items, never by splitting a single item's state across multiple partitions. Bid history, by contrast, scales as an ordinary, append-heavy log, read far more often for analysis and dispute resolution than for any single live bidding decision.

---

## 19. Consistency & Availability

![A single item's current price and current highest bidder are strongly consistent, zero tolerance for two simultaneous winners; what a watching visitor currently sees on screen is only eventually consistent](../images/design-online-auction-system/1785230449125-819943057.png)

The one piece of state this design cannot compromise on is a single item's own current price and current winner, while a watcher's screen lagging the true state by a second or two is a completely ordinary, acceptable trade-off.

---

## 20. Reliability & Fault Tolerance

![The authoritative state host for an item failing over immediately to a replica holding the exact same synchronized state, continuing bidding without ever risking two conflicting winners](../images/design-online-auction-system/1785230450896-554029687.png)

Because a single item's writer is deliberately never parallelized, its own availability is uniquely important, and it needs fast, hot-standby failover with already-synchronized state, not merely ordinary replication, since even a brief gap here directly risks bidders disagreeing about who is currently winning.

---

## 21. Security Considerations

![A bid matching known shill bidding or collusion patterns is flagged for review; an ordinary bid is treated normally](../images/design-online-auction-system/1785230452514-42557518.png)

Shill bidding, a seller or their associate bidding on their own item purely to inflate the price against genuine bidders, is this design's defining security concern, distinct from every other category's angle in this project, since an auction's entire fairness rests on every bid being genuine.

---

## 22. Monitoring & Observability

An item's single authoritative writer latency is the most important thing to watch, since every bid on that item depends on it directly with no parallel fallback by design. The rate of anti-sniping extensions per item is also worth tracking, an item extending unusually many times signals either genuinely intense competition or a pattern worth investigating for abuse.

---

## 23. Bottlenecks & Single Points of Failure

![The single authoritative writer for one item, since bid ordering fundamentally cannot be parallelized, a very popular item concentrating extreme bid volume in its final seconds, and repeated anti sniping extensions letting a determined bidder prolong an auction indefinitely](../images/design-online-auction-system/1785230454209-418310275.png)

The first of these is not a flaw to be engineered away, exactly like the flash sale's single stock counter and the stock exchange's single-writer-per-symbol elsewhere in this project, a single item's bid ordering genuinely requires exactly one authoritative decision point, not more parallelism.

---

## 24. Trade-Offs

| Approach | Fairness against sniping | Bidder experience | Where it breaks down |
|---|---|---|---|
| Proxy bidding with anti-sniping extension | Strong, a last-second bid genuinely extends the window for others to respond | Set-and-forget, a bidder does not need to keep manually re-bidding | A very determined bidder can prolong a popular auction significantly |
| Fixed hard closing time, no extension | Poor, whoever bids in the very last instant wins regardless of others' intent to respond | Simple to reason about, but rewards sniping tools over genuine interest | Actively incentivizes automated last-millisecond bidding tools |
| Manual bidding only, no proxy maximum | Same anti-sniping protection, independent concern | Tedious, a bidder must keep returning to manually raise their own bid | Disadvantages bidders who cannot watch an auction continuously |

> Proxy bidding paired with anti-sniping extension is the right default because it is the only combination that is both fair to bidders who cannot watch every second of a closing auction and resistant to a determined bidder trying to win purely through timing rather than genuine willingness to pay more.

---

## 25. Cost Optimization

Caching an item's mostly static listing content aggressively is the largest cost optimization here, since browsing traffic vastly outweighs actual bidding traffic for almost any item. Processing bids through a per-item queue rather than provisioning for worst-case simultaneous writes across every item also keeps the authoritative writer layer's resource footprint proportional to genuinely active auctions rather than the platform's total catalog size.

---

## 26. Edge Cases

- Two bids for the same item arrive at nearly the same instant, correctly resolved one at a time in strict arrival order through the item's own serial queue, never evaluated concurrently against each other.
- A bidder's new maximum exactly equals the current highest bidder's own maximum, correctly resolved in favor of whichever bidder's maximum was reached first, since a later, merely equal maximum does not genuinely exceed it.
- An auction keeps extending repeatedly due to a flurry of late bids, correctly continuing to extend each time, until a bid finally arrives outside the anti-sniping window and the auction is allowed to close.
- A bid attempts to land after an auction has already genuinely closed, correctly rejected outright, since the close scheduler has already handed the item off to the payment service.

---

## 27. Production Considerations

A change to the proxy bidding engine's own comparison logic needs the most rigorous possible testing in this system, since any bug there risks either an unfair winner or a bidder being wrongly told they lost an auction they should have won, both real, high-visibility failures for a marketplace built on trust. Anti-sniping window and extension length deserve careful tuning against real bidding data, a window too short fails to meaningfully deter sniping, while one set too long can let a single popular auction drag on far longer than intended.

---

## 28. Future Improvements

Reserve prices, letting a seller set a hidden minimum below which the item does not sell even to the highest bidder, could be layered on top of this same proxy bidding architecture with only a small addition to the close-evaluation logic. Real-time push notifications the instant a bidder is outbid, rather than requiring them to poll or revisit an auction page, would meaningfully improve the experience for bidders who cannot watch a closing auction continuously.

---

## 29. Follow-Up Questions

- How would you extend this design to support a seller-configured hidden reserve price?
- How would you detect a sophisticated shill bidding ring using multiple accounts that appear otherwise unrelated?
- How would you design real-time outbid notifications without requiring a bidder to poll the current price?

---

## 30. Final Architecture Diagram

![The complete system: a bid flows through the bidding service and proxy engine into a single authoritative auction state, watched by a close scheduler that hands off to payment, with shill bid detection and monitoring watching the critical path closely](../images/design-online-auction-system/1785230455887-723097902.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of proxy bidding and anti-sniping time extension, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating the price rising only enough to outbid each loser, a returning bidder retaking the lead, an anti-sniping extension triggering twice, and a late bid correctly rejected after the final close.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Auction auction = new Auction(100, 5, 1000); // starting price 100, increment 5, closes at t=1000

        System.out.println(auction.placeProxyBid("A", 150, 500));  // A: first bidder, winning at starting price
        System.out.println(auction.placeProxyBid("B", 130, 600));  // B's max (130) <= A's max (150), A stays winning
        System.out.println(auction.placeProxyBid("C", 200, 980));  // C's max (200) > A's max (150), C takes lead, extends close
        System.out.println(auction.placeProxyBid("A", 250, 1030)); // A returns with a higher max, retakes lead, extends close again
        System.out.println(auction.placeProxyBid("D", 300, 1100)); // arrives after the final extended close, correctly rejected

        System.out.println("Final price (should be 205): " + auction.getCurrentPrice());
        System.out.println("Final winner (should be A): " + auction.getCurrentWinner());
        System.out.println("Final close time (should be 1090): " + auction.getEndTime());
    }
}

// An English auction: proxy bidding automatically raises the price only enough
// to outbid the losing bidder's private maximum, and any bid arriving within
// the anti-sniping window pushes the closing time further out.
class Auction {
    private static final int ANTI_SNIPE_WINDOW = 30;
    private static final int EXTENSION_SECONDS = 60;

    private final int startingPrice;
    private final int incrementAmount;
    private long endTime;
    private int currentPrice;
    private String currentWinner = null;
    private int currentWinnerMaxBid = 0;

    Auction(int startingPrice, int incrementAmount, long endTime) {
        this.startingPrice = startingPrice;
        this.incrementAmount = incrementAmount;
        this.endTime = endTime;
        this.currentPrice = startingPrice;
    }

    String placeProxyBid(String bidderId, int maxBid, long currentTime) {
        if (currentTime >= endTime) {
            return bidderId + ": AUCTION_CLOSED";
        }

        String result;
        if (currentWinner == null) {
            currentWinner = bidderId;
            currentWinnerMaxBid = maxBid;
            currentPrice = startingPrice;
            result = bidderId + ": WINNING at " + currentPrice;
        } else if (maxBid <= currentWinnerMaxBid) {
            currentPrice = Math.min(maxBid + incrementAmount, currentWinnerMaxBid);
            result = bidderId + ": OUTBID, current price now " + currentPrice + " held by " + currentWinner;
        } else {
            currentPrice = Math.min(currentWinnerMaxBid + incrementAmount, maxBid);
            currentWinner = bidderId;
            currentWinnerMaxBid = maxBid;
            result = bidderId + ": WINNING at " + currentPrice;
        }

        if (endTime - currentTime <= ANTI_SNIPE_WINDOW) {
            endTime = currentTime + EXTENSION_SECONDS; // anti-sniping: push the close further out
            result += " (auction extended to " + endTime + ")";
        }
        return result;
    }

    int getCurrentPrice() { return currentPrice; }
    String getCurrentWinner() { return currentWinner; }
    long getEndTime() { return endTime; }
}
```

**python**

```python
class Auction:
    # An English auction: proxy bidding automatically raises the price only enough
    # to outbid the losing bidder's private maximum, and any bid arriving within
    # the anti-sniping window pushes the closing time further out.
    ANTI_SNIPE_WINDOW = 30
    EXTENSION_SECONDS = 60

    def __init__(self, starting_price, increment_amount, end_time):
        self.starting_price = starting_price
        self.increment_amount = increment_amount
        self.end_time = end_time
        self.current_price = starting_price
        self.current_winner = None
        self.current_winner_max_bid = 0

    def place_proxy_bid(self, bidder_id, max_bid, current_time):
        if current_time >= self.end_time:
            return f"{bidder_id}: AUCTION_CLOSED"

        if self.current_winner is None:
            self.current_winner = bidder_id
            self.current_winner_max_bid = max_bid
            self.current_price = self.starting_price
            result = f"{bidder_id}: WINNING at {self.current_price}"
        elif max_bid <= self.current_winner_max_bid:
            self.current_price = min(max_bid + self.increment_amount, self.current_winner_max_bid)
            result = f"{bidder_id}: OUTBID, current price now {self.current_price} held by {self.current_winner}"
        else:
            self.current_price = min(self.current_winner_max_bid + self.increment_amount, max_bid)
            self.current_winner = bidder_id
            self.current_winner_max_bid = max_bid
            result = f"{bidder_id}: WINNING at {self.current_price}"

        if self.end_time - current_time <= self.ANTI_SNIPE_WINDOW:
            self.end_time = current_time + self.EXTENSION_SECONDS  # anti-sniping: push the close further out
            result += f" (auction extended to {self.end_time})"
        return result

    def get_current_price(self):
        return self.current_price

    def get_current_winner(self):
        return self.current_winner

    def get_end_time(self):
        return self.end_time


def main():
    auction = Auction(100, 5, 1000)  # starting price 100, increment 5, closes at t=1000

    print(auction.place_proxy_bid("A", 150, 500))   # A: first bidder, winning at starting price
    print(auction.place_proxy_bid("B", 130, 600))   # B's max (130) <= A's max (150), A stays winning
    print(auction.place_proxy_bid("C", 200, 980))   # C's max (200) > A's max (150), C takes lead, extends close
    print(auction.place_proxy_bid("A", 250, 1030))  # A returns with a higher max, retakes lead, extends close again
    print(auction.place_proxy_bid("D", 300, 1100))  # arrives after the final extended close, correctly rejected

    print("Final price (should be 205):", auction.get_current_price())
    print("Final winner (should be A):", auction.get_current_winner())
    print("Final close time (should be 1090):", auction.get_end_time())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <algorithm>
using namespace std;

// An English auction: proxy bidding automatically raises the price only enough
// to outbid the losing bidder's private maximum, and any bid arriving within
// the anti-sniping window pushes the closing time further out.
class Auction {
public:
    Auction(int startingPrice, int incrementAmount, long long endTime)
        : startingPrice(startingPrice), incrementAmount(incrementAmount), endTime(endTime),
          currentPrice(startingPrice), currentWinner(""), currentWinnerMaxBid(0) {}

    string placeProxyBid(const string& bidderId, int maxBid, long long currentTime) {
        if (currentTime >= endTime) {
            return bidderId + ": AUCTION_CLOSED";
        }

        string result;
        if (currentWinner.empty()) {
            currentWinner = bidderId;
            currentWinnerMaxBid = maxBid;
            currentPrice = startingPrice;
            result = bidderId + ": WINNING at " + to_string(currentPrice);
        } else if (maxBid <= currentWinnerMaxBid) {
            currentPrice = min(maxBid + incrementAmount, currentWinnerMaxBid);
            result = bidderId + ": OUTBID, current price now " + to_string(currentPrice) + " held by " + currentWinner;
        } else {
            currentPrice = min(currentWinnerMaxBid + incrementAmount, maxBid);
            currentWinner = bidderId;
            currentWinnerMaxBid = maxBid;
            result = bidderId + ": WINNING at " + to_string(currentPrice);
        }

        if (endTime - currentTime <= ANTI_SNIPE_WINDOW) {
            endTime = currentTime + EXTENSION_SECONDS; // anti-sniping: push the close further out
            result += " (auction extended to " + to_string(endTime) + ")";
        }
        return result;
    }

    int getCurrentPrice() { return currentPrice; }
    string getCurrentWinner() { return currentWinner; }
    long long getEndTime() { return endTime; }

private:
    static const int ANTI_SNIPE_WINDOW = 30;
    static const int EXTENSION_SECONDS = 60;

    int startingPrice;
    int incrementAmount;
    long long endTime;
    int currentPrice;
    string currentWinner;
    int currentWinnerMaxBid;
};

int main() {
    Auction auction(100, 5, 1000); // starting price 100, increment 5, closes at t=1000

    cout << auction.placeProxyBid("A", 150, 500) << endl;   // A: first bidder, winning at starting price
    cout << auction.placeProxyBid("B", 130, 600) << endl;   // B's max (130) <= A's max (150), A stays winning
    cout << auction.placeProxyBid("C", 200, 980) << endl;   // C's max (200) > A's max (150), C takes lead, extends close
    cout << auction.placeProxyBid("A", 250, 1030) << endl;  // A returns with a higher max, retakes lead, extends close again
    cout << auction.placeProxyBid("D", 300, 1100) << endl;  // arrives after the final extended close, correctly rejected

    cout << "Final price (should be 205): " << auction.getCurrentPrice() << endl;
    cout << "Final winner (should be A): " << auction.getCurrentWinner() << endl;
    cout << "Final close time (should be 1090): " << auction.getEndTime() << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: proxy bidding that automatically raises the current price only enough to outbid a losing bidder's hidden maximum, paired with anti-sniping extension that pushes the closing time out for any bid arriving near it.
- Capacity: a single popular item attracting thousands of competing bidders, with activity concentrating heavily in the final minutes before closing.
- The core techniques: proxy bidding and anti-sniping extension, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a single, unparallelized authoritative auction state per item made highly available through fast failover, alongside a durable, append-heavy bid history log.
- End-to-end workflows: a normal proxy-bid flow and an anti-sniping extension flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, zero-tolerance-for-dual-winners auction state, paired with an eventually consistent watcher-facing display.
- Trade-offs: proxy bidding with anti-sniping extension versus a fixed hard close versus manual-only bidding, compared directly on fairness against sniping and bidder experience.
