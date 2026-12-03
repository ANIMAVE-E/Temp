# Stock Price Fluctuation

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: design, hash-table, ordered-set, heap · Category: Bst Ordered Set

> Brute force to optimized: scanning every stored price for the maximum and minimum versus a hash map plus a sorted multiset of prices that answers in O(log n).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/stock-price-fluctuation  
Code editor: https://algorithmxlr8.io/solve-dsa/stock-price-fluctuation

## 1. Problem Statement

**Problem Summary:** Records (timestamp, price) arrive out of order, and a later record with the same timestamp corrects the earlier price. Support update, current (the price at the latest timestamp), maximum and minimum over the current, corrected records.

| Aspect | Detail |
|---|---|
| Input | A stream of update(timestamp, price) calls mixed with current, maximum and minimum queries |
| Output | The latest price, the highest price or the lowest price among the current records |
| Key Insight | A correction removes one old price and adds a new one, so keep the prices in a sorted multiset next to a hash map |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Another record with the same timestamp may appear later ... correcting the price" | Hash map from timestamp to price, overwritten on update |
| "The latest price is the price at the latest timestamp recorded" | Track the largest timestamp seen |
| Maximum and minimum of a changing collection | Sorted multiset or two heaps |
| Prices are replaced, not only added | Counts per price, or lazy deletion in heaps |

---

## 3. Understand the Problem

Think of the records as a table with one row per timestamp. update either adds a new row or overwrites the price in an existing row, so there is never more than one price per timestamp. current asks for the price in the row with the largest timestamp, which is not necessarily the row updated last, because records arrive out of order. maximum and minimum ask for the largest and smallest price over all rows as they are right now, so a price that was corrected away must no longer count. Two different timestamps can share the same price, so removing one copy of a price must not remove the other.

> **Analogy: A Scoreboard with Corrections**
> 
> A referee writes one score per round. Some rounds are reported late and some scores are corrected afterwards. The latest round is the one with the highest round number, not the one written most recently. To know the best and worst scores, the referee crosses out each corrected value, while an equal score from another round stays on the board.

---

## 4. Understand with Examples

### Example: The LeetCode sequence

After update(1,10) and update(2,5) the table is {1:10, 2:5}. current returns 5 because timestamp 2 is the latest, and maximum returns 10. update(1,3) corrects timestamp 1, so the table becomes {1:3, 2:5} and maximum now returns 5. After update(4,2) the table is {1:3, 2:5, 4:2} and minimum returns 2.

### Example: Duplicate prices

With {1:5, 2:5, 3:1}, correcting timestamp 2 to 7 gives {1:5, 2:7, 3:1}. One copy of 5 leaves the prices, but the copy from timestamp 1 stays, so after correcting timestamp 3 to 9 the minimum is 5, not 7.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A hash map from timestamp to price makes corrections trivial: the newest update for a timestamp wins.  
>   
> Observation 2: current only needs the largest timestamp ever seen, because timestamps are never deleted.  
>   
> Observation 3: maximum and minimum depend on all prices, and one correction removes one price and adds another.  
>   
> Observation 4: Prices can repeat, so the structure for the extremes must keep counts, not just distinct values.

So we need a hash map for the rows and a sorted structure over the prices that can insert, remove one copy, and read the smallest and largest value.

---

## 6. Brute Force Solution

Keep only the hash map and the latest timestamp. update writes the price and raises the latest timestamp if needed. current reads the map at the latest timestamp. maximum and minimum scan every value in the map.

**python**

```python
class StockPrice:
    def __init__(self):
        self.prices = {}
        self.latest = 0

    def update(self, timestamp, price):
        self.prices[timestamp] = price
        self.latest = max(self.latest, timestamp)

    def current(self):
        return self.prices[self.latest]

    def maximum(self):
        return max(self.prices.values())

    def minimum(self):
        return min(self.prices.values())
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

class StockPrice {
    private Map<Integer, Integer> prices = new HashMap<>();
    private int latest = 0;

    public StockPrice() {}

    public void update(int timestamp, int price) {
        prices.put(timestamp, price);
        latest = Math.max(latest, timestamp);
    }

    public int current() {
        return prices.get(latest);
    }

    public int maximum() {
        int best = Integer.MIN_VALUE;
        for (int p : prices.values()) best = Math.max(best, p);
        return best;
    }

    public int minimum() {
        int best = Integer.MAX_VALUE;
        for (int p : prices.values()) best = Math.min(best, p);
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class StockPrice {
    unordered_map<int, int> prices;
    int latest = 0;
public:
    StockPrice() {}

    void update(int timestamp, int price) {
        prices[timestamp] = price;
        latest = max(latest, timestamp);
    }

    int current() {
        return prices[latest];
    }

    int maximum() {
        int best = INT_MIN;
        for (auto& [t, p] : prices) best = max(best, p);
        return best;
    }

    int minimum() {
        int best = INT_MAX;
        for (auto& [t, p] : prices) best = min(best, p);
        return best;
    }
};
```

### Why the code is written this way

- The hash map holds exactly one price per timestamp, so a correction just overwrites the old value.
- latest only grows because timestamps are never removed, so current is a single lookup.
- Scanning all values is clearly correct because it looks at the current price of every timestamp.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) for update and current, O(n) for maximum and minimum, where n is the number of distinct timestamps.  
> **Space:** O(n).

**Limitation:** with up to 10^5 calls, about 5 * 10^4 updates followed by 5 * 10^4 maximum or minimum calls costs around 2.5 * 10^9 steps, which is far too slow.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> We need the largest and smallest values of a multiset of prices that changes by one removal and one insertion per correction. A sorted multiset does exactly that: a TreeMap from price to the number of timestamps that currently have that price in Java, a multiset in C++, or a SortedList in Python. On update, if the timestamp already had a price, remove one copy of that old price; then add the new price. maximum and minimum read the two ends. Another accepted approach uses a max heap and a min heap of (price, timestamp) pairs: push on every update, and when reading a top, pop it while its price differs from the hash map value for its timestamp. Every pushed pair is popped at most once, so that version is O(log n) amortised.

A hash map holds the true price of each timestamp, a sorted multiset holds the current prices for the extremes, and one integer holds the latest timestamp.

---

## 9. Optimized Solution

### Dry run for the LeetCode sequence

| Operation | prices map | Price multiset | latest | Returns |
|---|---|---|---|---|
| StockPrice() | {} | {} | 0 | null |
| update(1, 10) | {1:10} | {10} | 1 | null |
| update(2, 5) | {1:10, 2:5} | {5, 10} | 2 | null |
| current() | {1:10, 2:5} | {5, 10} | 2 | prices[2] = 5 |
| maximum() | {1:10, 2:5} | {5, 10} | 2 | 10 |
| update(1, 3) | {1:3, 2:5} | remove 10, add 3: {3, 5} | 2 | null |
| maximum() | {1:3, 2:5} | {3, 5} | 2 | 5 |
| update(4, 2) | {1:3, 2:5, 4:2} | {2, 3, 5} | 4 | null |
| minimum() | {1:3, 2:5, 4:2} | {2, 3, 5} | 4 | 2 |

**python**

```python
from sortedcontainers import SortedList


class StockPrice:
    def __init__(self):
        self.prices = {}
        self.sorted_prices = SortedList()
        self.latest = 0

    def update(self, timestamp, price):
        if timestamp in self.prices:
            self.sorted_prices.remove(self.prices[timestamp])
        self.prices[timestamp] = price
        self.sorted_prices.add(price)
        self.latest = max(self.latest, timestamp)

    def current(self):
        return self.prices[self.latest]

    def maximum(self):
        return self.sorted_prices[-1]

    def minimum(self):
        return self.sorted_prices[0]
```

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.TreeMap;

class StockPrice {
    private Map<Integer, Integer> prices = new HashMap<>();
    private TreeMap<Integer, Integer> count = new TreeMap<>();
    private int latest = 0;

    public StockPrice() {}

    public void update(int timestamp, int price) {
        Integer old = prices.put(timestamp, price);
        if (old != null) {
            int c = count.get(old);
            if (c == 1) count.remove(old);
            else count.put(old, c - 1);
        }
        count.put(price, count.getOrDefault(price, 0) + 1);
        latest = Math.max(latest, timestamp);
    }

    public int current() {
        return prices.get(latest);
    }

    public int maximum() {
        return count.lastKey();
    }

    public int minimum() {
        return count.firstKey();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class StockPrice {
    unordered_map<int, int> prices;
    multiset<int> sortedPrices;
    int latest = 0;
public:
    StockPrice() {}

    void update(int timestamp, int price) {
        auto it = prices.find(timestamp);
        if (it != prices.end()) {
            sortedPrices.erase(sortedPrices.find(it->second));
        }
        prices[timestamp] = price;
        sortedPrices.insert(price);
        latest = max(latest, timestamp);
    }

    int current() {
        return prices[latest];
    }

    int maximum() {
        return *sortedPrices.rbegin();
    }

    int minimum() {
        return *sortedPrices.begin();
    }
};
```

### Why This Works

The hash map always holds the corrected price of every timestamp, and the sorted multiset always holds exactly one copy of each of those prices: an update removes one copy of the old price (when the timestamp already existed) and inserts one copy of the new price. So the smallest and largest elements of the multiset are exactly the minimum and maximum of the current records. latest is the largest timestamp ever updated, and since timestamps never disappear, the price stored at latest is the latest price.

> **Time and Space Complexity**
> 
> **Time:** O(log n) for update, O(1) for current, and at most O(log n) for maximum and minimum, where n is the number of distinct timestamps.  
> **Space:** O(n).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Hash map with a full scan for maximum and minimum | O(1) update, O(n) maximum and minimum | O(n) | Good starting point, too slow for 10^5 calls. |
| Hash map with two heaps and lazy deletion | O(log u) amortised per call, u = number of updates | O(u) | Also accepted; explain why stale entries are skipped. |
| Hash map with a sorted multiset of prices | O(log n) per call | O(n) | Recommended: direct and easy to reason about. |

---

## 11. Key Takeaways

When you need the extremes of a collection whose elements get replaced, pair a hash map (the current value of each key) with an ordered multiset (all current values with their counts). Replacing a value becomes: remove one copy of the old value, add one copy of the new value.

### Common Mistakes

- Calling multiset.erase(value) in C++, which deletes every copy of that price instead of one.
- Treating the timestamp of the most recent update call as the latest, instead of the largest timestamp seen.
- Keeping a single running maximum, which cannot recover when the maximum price is corrected downward.
- Forgetting to remove the old price when a timestamp is corrected, so stale prices still count.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The same timestamp is updated several times | Only the last price counts for current, maximum and minimum. |
| Two timestamps share a price and one is corrected | The other copy of the price stays. |
| A late record with an older timestamp | current does not change. |
| Only one record | current, maximum and minimum all return its price. |

### Interview Tips

Say the two requirements out loud: one value per key that gets overwritten, and the minimum and maximum over all current values. Then name a structure for each, and point out the duplicate price trap before the interviewer does.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"your language has no sorted multiset"**, think: two heaps of (price, timestamp) with lazy deletion, popping any top whose price no longer matches the hash map.

### Interview Follow-up Questions

- How would you also return the average price over the current records?
- How would you return the maximum price within a timestamp range [l, r]?
- Why is lazy deletion in the heap version amortised O(log n)?
- What changes if records can also be deleted entirely?

### Pattern Connections

- Sliding Window Maximum (the maximum of a collection that changes).
- Find Median from Data Stream (heaps over a stream).
- Time Based Key-Value Store (hash map plus ordered timestamps).
- Design a Number Container System (hash map plus ordered sets with replacements).

> **Complexity Summary**
> 
> Scanning makes maximum and minimum O(n); a hash map with an ordered multiset (or heaps with lazy deletion) gives O(log n) per call with O(n) space.

---

## 12. Final Summary

- **Pattern:** hash map plus ordered multiset.
- **Map:** timestamp to its corrected price.
- **Multiset:** one copy of the current price of each timestamp.
- **Latest:** the largest timestamp seen.
- **Time:** O(log n) per call; **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given a stream of records about a particular stock. Each record contains a timestamp and the corresponding price of the stock at that timestamp.

Unfortunately due to the volatile nature of the stock market, the records do not come in order. Even worse, some records may be incorrect. Another record with the same timestamp may appear later in the stream correcting the price of the previous wrong record.

Design an algorithm that:

- Updates the price of the stock at a particular timestamp, correcting the price from any previous records at the timestamp.
- Finds the latest price of the stock based on the current records. The latest price is the price at the latest timestamp recorded.
- Finds the maximum price the stock has been based on the current records.
- Finds the minimum price the stock has been based on the current records.

Implement the StockPrice class:

- StockPrice() Initializes the object with no price records.
- void update(int timestamp, int price) Updates the price of the stock at the given timestamp.
- int current() Returns the latest price of the stock.
- int maximum() Returns the maximum price of the stock.
- int minimum() Returns the minimum price of the stock.

On this website the calls are given as a list of operations, one per line. The first operation always constructs the object. For every operation print one line: null for the constructor and for update (they return nothing, like the null entries in the LeetCode output array), and the returned integer for current, maximum and minimum.

Input format: the first line is q, the number of operations. Each of the next q lines is one operation: "StockPrice" (always the first operation), "update timestamp price", "current", "maximum" or "minimum".

Output format: q lines, one per operation: null for StockPrice and update, and the returned integer for each current, maximum and minimum call.

## Examples

**Example 1**

```
Input:  ["StockPrice", "update", "update", "current", "maximum", "update", "maximum", "update", "minimum"]
[[], [1, 10], [2, 5], [], [], [1, 3], [], [4, 2], []]
Output: [null, null, null, 5, 10, null, 5, null, 2]
```

StockPrice() starts with no records. update(1, 10): timestamps are [1] with corresponding prices [10]. update(2, 5): timestamps are [1,2] with corresponding prices [10,5]. current() returns 5, the latest timestamp is 2 with the price being 5. maximum() returns 10, the maximum price is 10 at timestamp 1. update(1, 3): the previous timestamp 1 had the wrong price, so it is updated to 3; timestamps are [1,2] with corresponding prices [3,5]. maximum() returns 5, the maximum price is 5 after the correction. update(4, 2): timestamps are [1,2,4] with corresponding prices [3,5,2]. minimum() returns 2, the minimum price is 2 at timestamp 4.
**Example 2**

```
Input:  ["StockPrice", "update", "update", "update", "maximum", "update", "current", "minimum"]
[[], [5, 20], [3, 8], [5, 4], [], [1, 30], [], []]
Output: [null, null, null, null, 8, null, 4, 4]
```

The record at timestamp 5 is corrected from 20 to 4, so 20 no longer counts and maximum() returns 8 (timestamp 3). The record for timestamp 1 arrives late; timestamp 5 is still the latest, so current() returns 4. The prices are now [30,8,4] and minimum() returns 4.

## Constraints

- `1 <= timestamp, price <= 10^9`
- `At most 10^5 calls will be made in total to update, current, maximum, and minimum.`
- `current, maximum, and minimum will be called only after update has been called at least once.`

## Hints

<details><summary>Hint 1</summary>

Store the price of each timestamp in a hash map so that a correction simply overwrites it, and keep the largest timestamp seen for current().

</details>

<details><summary>Hint 2</summary>

maximum and minimum need the extremes of a collection of prices in which a correction removes one price and adds another. A sorted multiset, or a map from price to count ordered by price, supports both changes.

</details>

<details><summary>Hint 3</summary>

Another option is a max heap and a min heap of (price, timestamp) pairs. When you read a top whose price no longer matches the hash map for its timestamp, pop it and look again (lazy deletion).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
9
StockPrice
update 1 10
update 2 5
current
maximum
update 1 3
maximum
update 4 2
minimum
```

Expected output:

```
null
null
null
5
10
null
5
null
2
```
**Test 2**

Input:

```
8
StockPrice
update 5 20
update 3 8
update 5 4
maximum
update 1 30
current
minimum
```

Expected output:

```
null
null
null
null
8
null
4
4
```

