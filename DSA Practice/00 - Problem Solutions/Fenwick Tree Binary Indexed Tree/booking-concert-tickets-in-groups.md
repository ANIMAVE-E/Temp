# Booking Concert Tickets in Groups

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: fenwick-tree, segment-tree, design · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: a segment tree over rows tracking both a minimum aggregate (for gather) and a sum aggregate (for scatter).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/booking-concert-tickets-in-groups  
Code editor: https://algorithmxlr8.io/solve-dsa/booking-concert-tickets-in-groups

## 1. Problem Statement

**Problem Summary:** Design a ticket booking system for a concert hall with n rows, each having m seats (numbered 0 to m-1). Support two operations: gather(k, maxRow) books k CONSECUTIVE seats in a single row, choosing the row with the smallest row number among rows 0 to maxRow that has enough free consecutive seats starting from the leftmost available position, and returns [row, firstSeat], or an empty array if impossible. scatter(k, maxRow) books exactly k seats (not necessarily consecutive or in the same row) somewhere among rows 0 to maxRow, filling seats row by row from left to right starting at the earliest available seat, returning true if successful (and performing the booking), or false (and changing nothing) if there is not enough total space.

![](../images/booking-concert-tickets-in-groups/1785415374292-490105403.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | Constructor: n rows, m seats per row. Then a sequence of gather(k, maxRow) / scatter(k, maxRow) calls |
| Output | gather returns [row, firstSeat] or []; scatter returns true or false |
| Goal | Support both operations efficiently across up to 5*10^4 rows and 10^9 total operations |
| Constraints | 1 <= n, m <= 5*10^4, up to 5*10^4 total calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find the leftmost row with enough free space" repeatedly, over a prefix of rows | A segment tree over rows tracking the minimum occupied-seat-count, supporting a leftmost-match walk |
| "Total free seats in a prefix of rows" | A segment tree (or Fenwick tree) tracking the sum of occupied seats, supporting fast range-sum queries |

---

## 3. Understand the Problem

Each row starts empty (0 seats occupied). gather needs one row (among the allowed prefix) with enough trailing free space to hold k consecutive seats, picking the smallest such row number. scatter is more flexible: it can spread k seats across many rows in the allowed prefix, always filling the earliest available seats first, succeeding only if the total free space across those rows is at least k.

> **Analogy: A Theater Usher Filling Rows**
> 
> Picture a movie theater where a group MUST sit together in one row (gather), versus a scattered set of solo moviegoers who will each take any open seat, filled row by row from the front (scatter). The usher needs to quickly answer "which row can fit this group" or "is there enough space total," without walking every row each time.

![](../images/booking-concert-tickets-in-groups/1785415376334-418764653.png)

*gather picks the leftmost row (within the allowed prefix) with enough consecutive free seats*

---

## 4. Understand with Examples

### Example: n=2 rows, m=5 seats each

| Call | Result | Explanation |
|---|---|---|
| gather(4, 0) | "[0,0]" | Row 0 has 5 free seats, books the first 4: seats 0-3. |
| gather(2, 0) | "[]" | Row 0 now has only 1 free seat, not enough for 2 consecutive, and maxRow=0 forbids other rows. |
| scatter(5, 1) | true | Row 0 has 1 free seat, row 1 has 5 free; fills row 0's last seat, then 4 seats of row 1, total 5. |
| gather(2, 0) | "[]" | Row 0 is now completely full, so gather within maxRow=0 fails. |

---

## 5. How Should We Think?

Before scanning rows one by one for every call, notice both operations reduce to range queries over a "seats occupied per row" array: gather needs "leftmost row in a prefix with occupied count <= m-k" (a minimum query plus a walk), and scatter needs "total occupied count in a prefix" (a sum query), both of which a segment tree answers in O(log n).

> 💡 **Building the Intuition**
> 
> Observation 1: gather always books from the FRONT of a row (since it always starts from the leftmost free seat), so knowing only the current occupied-count per row is enough to know where a new consecutive booking would start and whether it fits.  
>   
> Observation 2: For gather, finding "the first row (in a prefix) with occupied-count <= m-k" is exactly a segment-tree walk guided by the minimum occupied-count in each half, descending into the left child first whenever its minimum already satisfies the requirement.  
>   
> Observation 3: For scatter, the total free space across a prefix of rows is (number of rows times m) minus (sum of occupied counts in that prefix), which a segment tree computes as a standard range-sum query.  
>   
> Observation 4: Both operations then perform a point update (increasing one row's occupied count for gather, or several rows' counts for scatter) which the same segment tree supports in O(log n) per updated row.

This leads to a segment tree over the n rows, each leaf storing that row's occupied-seat count, supporting a leftmost-match walk (for gather) and range-sum queries plus updates (for scatter).

---

## 6. Brute Force Solution

Track each row's occupied-seat count directly in an array. For gather, scan rows 0 to maxRow linearly for enough space. For scatter, sum free seats across rows 0 to maxRow linearly, then fill row by row if enough space exists.

### Step by step algorithm

- Maintain seats[r] = number of occupied seats in row r (booking always fills from the left).
- gather(k, maxRow): scan r from 0 to maxRow, return the first row with m - seats[r] >= k, booking [r, seats[r]] and incrementing seats[r] by k.
- scatter(k, maxRow): sum (m - seats[r]) for r in 0..maxRow; if less than k, return false. Otherwise, fill rows in order, taking min(available, remaining) from each, until k seats are placed.

**python**

```python
class BookMyShow:
    def __init__(self, n, m):
        self.m = m
        self.seats = [0] * n

    def gather(self, k, maxRow):
        for r in range(maxRow + 1):                    # linear scan for a fitting row
            if self.m - self.seats[r] >= k:
                col = self.seats[r]
                self.seats[r] += k
                return [r, col]
        return []

    def scatter(self, k, maxRow):
        total = sum(self.m - self.seats[r] for r in range(maxRow + 1))
        if total < k:
            return False
        rem = k
        for r in range(maxRow + 1):
            if rem == 0:
                break
            avail = self.m - self.seats[r]
            take = min(avail, rem)
            self.seats[r] += take
            rem -= take
        return True
```

**java**

```java
import java.util.*;

class BookMyShow {
    int m;
    int[] seats;
    BookMyShow(int n, int m) { this.m = m; seats = new int[n]; }

    int[] gather(int k, int maxRow) {
        for (int r = 0; r <= maxRow; r++) {              // linear scan for a fitting row
            if (m - seats[r] >= k) {
                int col = seats[r];
                seats[r] += k;
                return new int[]{r, col};
            }
        }
        return new int[]{};
    }

    boolean scatter(int k, int maxRow) {
        long total = 0;
        for (int r = 0; r <= maxRow; r++) total += m - seats[r];
        if (total < k) return false;
        int rem = k;
        for (int r = 0; r <= maxRow && rem > 0; r++) {
            int avail = m - seats[r];
            int take = Math.min(avail, rem);
            seats[r] += take;
            rem -= take;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BookMyShow {
public:
    int m;
    vector<int> seats;
    BookMyShow(int n, int m) : m(m), seats(n, 0) {}

    vector<int> gather(int k, int maxRow) {
        for (int r = 0; r <= maxRow; r++) {                 // linear scan for a fitting row
            if (m - seats[r] >= k) {
                int col = seats[r];
                seats[r] += k;
                return {r, col};
            }
        }
        return {};
    }

    bool scatter(int k, int maxRow) {
        long long total = 0;
        for (int r = 0; r <= maxRow; r++) total += m - seats[r];
        if (total < k) return false;
        int rem = k;
        for (int r = 0; r <= maxRow && rem > 0; r++) {
            int avail = m - seats[r];
            int take = min(avail, rem);
            seats[r] += take;
            rem -= take;
        }
        return true;
    }
};
```

### Why the code is written this way

- Both operations directly scan rows 0..maxRow, which is simple and correct but does not scale when n and the number of calls are both large.
- The occupied-count-per-row representation is already correct for the final segment-tree version; only the scanning strategy needs to change.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per gather or scatter call in the worst case.  
> **Space:** O(n) for the seats array.

**Limitation:** with up to 5*10^4 rows and 5*10^4 calls, repeated O(n) scans can total O(n squared), which is too slow; a segment tree over rows answers both the "leftmost fitting row" and "total free space" queries in O(log n) per call.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> For gather: build a segment tree where each leaf stores a row's occupied-seat count, and each internal node stores the MINIMUM occupied count in its range. To find the leftmost row (within 0..maxRow) with occupied count <= m-k, walk the tree: at each node, check whether the left child's minimum already satisfies m-k; if so, recurse left (since we want the leftmost); otherwise recurse right.  
>   
> For scatter: the same segment tree (or a second one) can answer range-SUM queries of occupied counts over 0..maxRow; subtracting from (maxRow+1)*m gives total free space, answering the feasibility check in O(log n) instead of a linear scan.  
>   
> Updating: after a booking, a single point update (increase one row's occupied count, or several rows' counts one at a time) keeps both the minimum and sum aggregates correct in O(log n) per updated row.  
>   
> The core idea: track the same per-row occupied counts as the brute force, but maintain them in a segment tree supporting O(log n) minimum-queries (with a leftmost-match walk) and sum-queries instead of linear scans.

Maintain a segment tree over the n rows where each node stores both the minimum and the sum of occupied counts in its range. gather uses a leftmost-match walk guided by the minimum; scatter uses a range-sum query for feasibility, then fills rows one at a time (bounded by how many distinct rows scatter can touch across all calls, which is capped by n overall).

---

## 9. Optimized Solution

![](../images/booking-concert-tickets-in-groups/1785415379897-593781222.png)

*A segment tree over rows tracks min-occupied (for gather) and sum-occupied (for scatter)*

**python**

```python
class BookMyShow:
    def __init__(self, n, m):
        self.n = n
        self.m = m
        self.min_tree = [0] * (4 * n)     # min occupied count in range
        self.sum_tree = [0] * (4 * n)     # sum of occupied counts in range

    def _update(self, node, start, end, idx, val):
        if start == end:
            self.min_tree[node] = val
            self.sum_tree[node] = val
            return
        mid = (start + end) // 2
        if idx <= mid:
            self._update(2 * node, start, mid, idx, val)
        else:
            self._update(2 * node + 1, mid + 1, end, idx, val)
        self.min_tree[node] = min(self.min_tree[2 * node], self.min_tree[2 * node + 1])
        self.sum_tree[node] = self.sum_tree[2 * node] + self.sum_tree[2 * node + 1]

    def _query_sum(self, node, start, end, l, r):
        if r < start or end < l:
            return 0
        if l <= start and end <= r:
            return self.sum_tree[node]
        mid = (start + end) // 2
        return self._query_sum(2 * node, start, mid, l, r) + self._query_sum(2 * node + 1, mid + 1, end, l, r)

    def _find_row(self, node, start, end, maxRow, need):
        if start > maxRow or self.min_tree[node] > need:
            return -1
        if start == end:
            return start
        mid = (start + end) // 2
        left = self._find_row(2 * node, start, mid, maxRow, need)
        if left != -1:
            return left
        return self._find_row(2 * node + 1, mid + 1, end, maxRow, need)

    def gather(self, k, maxRow):
        row = self._find_row(1, 0, self.n - 1, maxRow, self.m - k)
        if row == -1:
            return []
        occ = self._query_sum(1, 0, self.n - 1, row, row)
        self._update(1, 0, self.n - 1, row, occ + k)
        return [row, occ]

    def scatter(self, k, maxRow):
        total_free = (maxRow + 1) * self.m - self._query_sum(1, 0, self.n - 1, 0, maxRow)
        if total_free < k:
            return False
        rem = k
        r = 0
        while rem > 0:
            occ = self._query_sum(1, 0, self.n - 1, r, r)
            avail = self.m - occ
            if avail > 0:
                take = min(avail, rem)
                self._update(1, 0, self.n - 1, r, occ + take)
                rem -= take
            r += 1
        return True
```

**java**

```java
class BookMyShow {
    int n, m;
    int[] minTree, sumTree;

    BookMyShow(int n, int m) {
        this.n = n; this.m = m;
        minTree = new int[4 * n];
        sumTree = new int[4 * n];
    }

    void update(int node, int start, int end, int idx, int val) {
        if (start == end) { minTree[node] = val; sumTree[node] = val; return; }
        int mid = (start + end) / 2;
        if (idx <= mid) update(2 * node, start, mid, idx, val);
        else update(2 * node + 1, mid + 1, end, idx, val);
        minTree[node] = Math.min(minTree[2 * node], minTree[2 * node + 1]);
        sumTree[node] = sumTree[2 * node] + sumTree[2 * node + 1];
    }

    long querySum(int node, int start, int end, int l, int r) {
        if (r < start || end < l) return 0;
        if (l <= start && end <= r) return sumTree[node];
        int mid = (start + end) / 2;
        return querySum(2 * node, start, mid, l, r) + querySum(2 * node + 1, mid + 1, end, l, r);
    }

    int findRow(int node, int start, int end, int maxRow, int need) {
        if (start > maxRow || minTree[node] > need) return -1;
        if (start == end) return start;
        int mid = (start + end) / 2;
        int left = findRow(2 * node, start, mid, maxRow, need);
        if (left != -1) return left;
        return findRow(2 * node + 1, mid + 1, end, maxRow, need);
    }

    int[] gather(int k, int maxRow) {
        int row = findRow(1, 0, n - 1, maxRow, m - k);
        if (row == -1) return new int[]{};
        int occ = (int) querySum(1, 0, n - 1, row, row);
        update(1, 0, n - 1, row, occ + k);
        return new int[]{row, occ};
    }

    boolean scatter(int k, int maxRow) {
        long totalFree = (long) (maxRow + 1) * m - querySum(1, 0, n - 1, 0, maxRow);
        if (totalFree < k) return false;
        int rem = k, r = 0;
        while (rem > 0) {
            int occ = (int) querySum(1, 0, n - 1, r, r);
            int avail = m - occ;
            if (avail > 0) {
                int take = Math.min(avail, rem);
                update(1, 0, n - 1, r, occ + take);
                rem -= take;
            }
            r++;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BookMyShow {
public:
    int n, m;
    vector<int> minTree, sumTree;

    BookMyShow(int n, int m) : n(n), m(m), minTree(4 * n, 0), sumTree(4 * n, 0) {}

    void update(int node, int start, int end, int idx, int val) {
        if (start == end) { minTree[node] = val; sumTree[node] = val; return; }
        int mid = (start + end) / 2;
        if (idx <= mid) update(2 * node, start, mid, idx, val);
        else update(2 * node + 1, mid + 1, end, idx, val);
        minTree[node] = min(minTree[2 * node], minTree[2 * node + 1]);
        sumTree[node] = sumTree[2 * node] + sumTree[2 * node + 1];
    }

    long long querySum(int node, int start, int end, int l, int r) {
        if (r < start || end < l) return 0;
        if (l <= start && end <= r) return sumTree[node];
        int mid = (start + end) / 2;
        return querySum(2 * node, start, mid, l, r) + querySum(2 * node + 1, mid + 1, end, l, r);
    }

    int findRow(int node, int start, int end, int maxRow, int need) {
        if (start > maxRow || minTree[node] > need) return -1;
        if (start == end) return start;
        int mid = (start + end) / 2;
        int left = findRow(2 * node, start, mid, maxRow, need);
        if (left != -1) return left;
        return findRow(2 * node + 1, mid + 1, end, maxRow, need);
    }

    vector<int> gather(int k, int maxRow) {
        int row = findRow(1, 0, n - 1, maxRow, m - k);
        if (row == -1) return {};
        int occ = (int) querySum(1, 0, n - 1, row, row);
        update(1, 0, n - 1, row, occ + k);
        return {row, occ};
    }

    bool scatter(int k, int maxRow) {
        long long totalFree = (long long)(maxRow + 1) * m - querySum(1, 0, n - 1, 0, maxRow);
        if (totalFree < k) return false;
        int rem = k, r = 0;
        while (rem > 0) {
            int occ = (int) querySum(1, 0, n - 1, r, r);
            int avail = m - occ;
            if (avail > 0) {
                int take = min(avail, rem);
                update(1, 0, n - 1, r, occ + take);
                rem -= take;
            }
            r++;
        }
        return true;
    }
};
```

### Why This Works

The min-aggregate segment tree lets gather find the leftmost row satisfying "occupied <= m-k" without scanning every row: the walk always tries the left half first, only descending right if the left half's minimum proves no row there can fit. The sum-aggregate segment tree lets scatter answer "total free space in a prefix" in O(log n) rather than summing row by row, and the fill-row-by-row loop for the actual booking only ever touches rows that scatter fills to completion (each row can only be "completed" once across all scatter calls, bounding total work).

> **Time and Space Complexity**
> 
> **Time:** O(log n) per gather call; O(log n + rows touched) per scatter call, with total rows touched across all scatter calls bounded by O(n) overall.  
> **Space:** O(n) for the segment tree arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan per call | O(n) per call, O(n times calls) total | O(n) | Simple, but times out under the given constraints. |
| Segment tree (min + sum aggregates) | O(log n) per gather; O(log n) amortized per scatter | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Booking Concert Tickets in Groups shows how a single underlying array (occupied-count per row) can be wrapped in a segment tree tracking TWO different aggregates (minimum and sum) simultaneously, each serving a different query need.

### Common Mistakes

- Implementing gather to find ANY fitting row instead of the leftmost one, violating the required tie-breaking rule.
- Forgetting that scatter must change nothing at all if the total free space is insufficient (a full rollback, not partial booking).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| gather requesting exactly the number of free seats left in a row | Should succeed, since the requirement is at least k, not strictly more. |
| scatter requesting exactly the total remaining free seats across the prefix | Should succeed, filling every remaining seat. |

### Interview Tips

Explicitly separating the two aggregates the segment tree must maintain (minimum for gather's leftmost-match walk, sum for scatter's feasibility check) shows a clear understanding of why a plain single-purpose segment tree is not enough here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the leftmost position satisfying a threshold"**, think: a segment tree tracking the minimum, walked left-first, descending right only when the left half cannot satisfy it.

### Interview Follow-up Questions

- How would you support cancelling a booking (freeing seats back up)?
- How would you adapt this if rows had different capacities instead of a uniform m?

### Pattern Connections

- Any "find the leftmost/rightmost index in a range satisfying a threshold" problem, solved via a segment-tree walk guided by a min or max aggregate.
- Range Sum Query - Mutable, using the same sum-aggregate segment tree technique as scatter's feasibility check.

> **Complexity Summary**
> 
> The linear scan approach costs O(n) per call; the segment-tree approach costs O(log n) per gather call and O(log n) amortized per scatter call, using O(n) space.

---

## 12. Final Summary

- **Pattern:** a segment tree over rows, maintaining both a minimum aggregate (for leftmost-match queries) and a sum aggregate (for range-total queries) simultaneously.
- **Core Idea:** gather walks the min-tree leftmost-first; scatter checks total free space via the sum-tree, then fills rows directly.
- **Time:** O(n) per call for the linear scan, O(log n) per gather and amortized O(log n) per scatter for the segment-tree approach.
- **Space:** O(n) for the segment tree arrays.
- **Most Important Observation:** the same per-row occupied-count array can support two different fast aggregate queries (min and sum) when wrapped in a segment tree.
- **Interview Difficulty:** a genuinely hard design problem, combining two segment-tree query types under one data model.
- **One line memory trick:** min-tree for "find the leftmost fitting row," sum-tree for "is there enough space total."

---

# Practice in the code editor

## Problem

A concert hall has n rows numbered from 0 to n - 1, each with m seats, numbered from 0 to m - 1. You need to design a ticketing system that can allocate seats in the following cases:

- If a group of k spectators can sit together in a row.
- If every member of a group of k spectators can get a seat. They may or may not sit together.

Note that the spectators are very picky. Hence:

- They will book seats only if each member of their group can get a seat with row number less than or equal to maxRow. maxRow can vary from group to group.
- In case there are multiple rows to choose from, the row with the smallest number is chosen. If there are multiple seats to choose in the same row, the seat with the smallest number is chosen.

Implement the BookMyShow class:

- BookMyShow(int n, int m) Initializes the object with n as number of rows and m as number of seats per row.
- int[] gather(int k, int maxRow) Returns an array of length 2 denoting the row and seat number (respectively) of the first seat being allocated to the k members of the group, who must sit together. In other words, it returns the smallest possible r and c such that all [c, c + k - 1] seats are valid and empty in row r, and r <= maxRow. Returns [] in case it is not possible to allocate seats to the group.
- boolean scatter(int k, int maxRow) Returns true if all k members of the group can be allocated seats in rows 0 to maxRow, who may or may not sit together. If the seats can be allocated, it allocates k seats to the group with the smallest row numbers, and the smallest possible seat numbers in each row. Otherwise, returns false.

Because seats are always handed out from the left, the free seats of every row always form one block at the right end of that row. A gather or scatter that fails books nothing.

Input format: the first line contains n and m. The second line contains q, the number of operations. Each of the next q lines is either gather k maxRow or scatter k maxRow.

Output format: print one line per operation, in order. For gather print [r,c] with no spaces (for example [0,0]), or [] if the group cannot be seated. For scatter print true or false.

## Examples

**Example 1**

```
Input:  n = 2, m = 5, operations = [["gather",4,0],["gather",2,0],["scatter",5,1],["gather",2,0]]
Output: [0,0]
[]
true
[]
```

There are 2 rows with 5 seats each. gather(4, 0): row 0 is empty, so seats 0 to 3 of row 0 are booked and [0,0] is printed. gather(2, 0): only row 0 may be used and it has just 1 free seat, so the group cannot sit together and [] is printed. scatter(5, 1): rows 0 and 1 have 1 + 5 = 6 free seats, so the group takes seat 4 of row 0 and seats 0 to 3 of row 1, and true is printed. gather(2, 0): row 0 is now full, so [] is printed.

## Constraints

- `1 <= n <= 5 * 10^4`
- `1 <= m, k <= 10^9`
- `0 <= maxRow <= n - 1`
- `At most 5 * 10^4 calls in total will be made to gather and scatter`

## Hints

<details><summary>Hint 1</summary>

Maintain occupied-seat counts per row in a segment tree.

</details>

<details><summary>Hint 2</summary>

gather needs the leftmost row (in the allowed prefix) whose occupied count allows k more seats: walk the tree using a MIN aggregate.

</details>

<details><summary>Hint 3</summary>

scatter needs the total free space in a prefix: use a SUM aggregate, then fill rows directly if feasible.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, q;
    cin >> n >> m >> q;

    // Write your solution here.
    // For each of q operations ("gather k maxRow" or "scatter k maxRow"),
    // print the result on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt(), q = sc.nextInt();

        // Write your solution here.
        // For each of q operations ("gather k maxRow" or "scatter k maxRow"),
        // print the result on its own line.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split('\n')
    n, m, q = map(int, data[0].split())

    # Write your solution here.
    # For each of q operations ("gather k maxRow" or "scatter k maxRow"),
    # print the result on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, q] = data[0].split(' ').map(Number);

// Write your solution here.
// For each of q operations ("gather k maxRow" or "scatter k maxRow"),
// print the result on its own line.

```

## Sample test cases

**Test 1**

Input:

```
2 5
4
gather 4 0
gather 2 0
scatter 5 1
gather 2 0
```

Expected output:

```
[0,0]
[]
true
[]
```

