# Letters

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Prefix Sum, Binary Search, Two Pointers · Category: CF data Structures

> Map global room numbers to a dormitory and local room number using prefix sums and binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-978c-letters  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-978c-letters

## 1. Problem Statement

There are n dormitories, numbered 1 to n. Dormitory i has a_i rooms. If we number every room across all dormitories in one long sequence, dormitory 1 gets the first block, dormitory 2 the next block, and so on. Given m room numbers in this global numbering, we need to report which dormitory each room belongs to and its local room number inside that dormitory.

![Dormitories laid out as blocks in one global room line](../images/cf-978c-letters/1786228878381-159144713.png)

*Dormitories laid out as blocks in one global room line*

| Field | Detail |
|---|---|
| Problem Summary | Given dormitory sizes a_1..a_n, convert each global room number b_j into a dormitory index and a local room number. |
| Input | n and m, then the array a of dormitory sizes, then the array b of global room numbers in increasing order. |
| Output | For each b_j, print the dormitory number f and the local room number k. |
| Constraints | 1 <= n, m <= 2 * 10^5 and 1 <= a_i <= 10^10, so sums can be large and need 64 bit integers. |
| Requirements | The b array is already sorted, which is a hint that a two pointer sweep is possible in addition to binary search. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sums plus binary search over a monotonic array. |
| Difficulty | Easy to Medium |
| Tags | Prefix Sum, Binary Search, Two Pointers |
| Interview Focus | Recognizing that repeated linear scans per query are wasteful once the array is sorted and a prefix sum is monotonic. |

---

## 3. Understand the Problem

Think of every room in every dormitory as being placed on one long number line, dormitory after dormitory. The size of dormitory i tells us how much space it takes on that line. Once we know the running total of sizes up to each dormitory, called a prefix sum, we can tell instantly which dormitory a given global room number falls into just by comparing it against these running totals.

> **A Simple Way to Picture This**
> 
> Picture a row of apartment buildings placed next to each other on a street. Building 1 covers meters 1 to 10, building 2 covers meters 11 to 25, and so on. If someone tells you a meter mark on the street, you can figure out which building it falls in front of just by checking the running distance covered by each building so far.

![Global room numbers mapped onto dormitory blocks](../images/cf-978c-letters/1786228883684-78025323.png)

*Global room numbers mapped onto dormitory blocks*

---

## 4. Understand with Examples

### Example: a = [10, 15, 12], b = 9

The prefix sums are 10, 25, 37. Since 9 is less than or equal to 10, room 9 falls inside dormitory 1, and the local room number is simply 9, since dormitory 1 starts at global room 1.

![Room 9 falls inside the first block](../images/cf-978c-letters/1786228889206-293750514.png)

*Room 9 falls inside the first block*

### Example: a = [10, 15, 12], b = 23

23 is greater than 10 but less than or equal to 25, so it falls inside dormitory 2. The local room number is 23 minus the previous prefix sum of 10, which gives room 13 in dormitory 2.

![Room 23 falls inside the second block](../images/cf-978c-letters/1786228896590-197813151.png)

*Room 23 falls inside the second block*

---

## 5. How Should We Think?

Before jumping into code, it helps to notice what structure the input already gives us for free.

> 💡 **How Should We Think?**
> 
> Observation 1: Every dormitory occupies a contiguous, non overlapping range of global room numbers, so the ranges never cross.  
>   
> Observation 2: The prefix sums of dormitory sizes form a strictly increasing sequence, which is exactly the condition needed to binary search on it.  
>   
> Observation 3: Once we find the first prefix sum that is greater than or equal to a query, that prefix sum's dormitory is the answer.  
>   
> Observation 4: The b array itself is already sorted, so a running pointer that only moves forward also works and avoids repeated binary searches.

![Binary search narrows down the dormitory in log n steps](../images/cf-978c-letters/1786228908755-405063041.png)

*Binary search narrows down the dormitory in log n steps*

This tells us the brute force idea of walking dormitories one at a time for every query can be replaced by a direct lookup using prefix sums and binary search.

---

## 6. Brute Force Solution

The most direct approach mirrors what a postman would actually do: for each letter, start from dormitory 1 and keep subtracting its room count from the target room number until the remaining number fits inside the current dormitory.

### Step by step algorithm

- For each query b, set a running counter to b.
- Walk through dormitories from the first to the last.
- If the counter is less than or equal to the current dormitory size, that dormitory is the answer and the counter is the local room.
- Otherwise subtract the current dormitory size from the counter and move to the next dormitory.

![Linear walk through dormitories for a single query](../images/cf-978c-letters/1786228917840-506869047.png)

*Linear walk through dormitories for a single query*

**python**

```python
def solve_brute(a, b):
    n = len(a)
    res = []
    for room in b:
        rem = room
        for i in range(n):
            if rem <= a[i]:
                res.append((i + 1, rem))
                break
            rem -= a[i]
    return res
```

**java**

```java
static int[][] solveBrute(long[] a, long[] b) {
    int n = a.length, m = b.length;
    int[][] res = new int[m][2];
    for (int j = 0; j < m; j++) {
        long rem = b[j];
        for (int i = 0; i < n; i++) {
            if (rem <= a[i]) {
                res[j][0] = i + 1;
                res[j][1] = (int) rem;
                break;
            }
            rem -= a[i];
        }
    }
    return res;
}
```

**cpp**

```cpp
vector<pair<long long,long long>> solveBrute(vector<long long>& a, vector<long long>& b) {
    vector<pair<long long,long long>> res;
    for (long long room : b) {
        long long rem = room;
        for (int i = 0; i < (int)a.size(); i++) {
            if (rem <= a[i]) {
                res.push_back({i + 1, rem});
                break;
            }
            rem -= a[i];
        }
    }
    return res;
}
```

### Why the code is written this way

- The inner loop directly simulates the definition of the global numbering, which makes correctness easy to see.
- No extra data structure is built, so the code is short, but each query can touch every dormitory in the worst case.

---

## 7. Analyze the Brute Force

For a single query, the walk can visit every one of the n dormitories before it finds the right one, for example when the query lands in the very last dormitory.

> **Time and Space Complexity**
> 
> Time complexity is O(n times m) in the worst case, since each of the m queries can scan up to n dormitories. Space complexity is O(1) beyond the output, since no extra arrays are needed.

With n and m both up to 2 times 10^5, O(n times m) is around 4 times 10^10 operations, far too slow to finish in the time limit.

---

## 8. Optimize the Solution

The key insight is that we do not need to walk dormitories one by one for every query. If we precompute the prefix sums of dormitory sizes once, the array of prefix sums is strictly increasing, so we can binary search for the first prefix sum that is at least as large as the query.

- Build a prefix sum array of dormitory sizes once, in O(n).
- For each query b, binary search the prefix sum array for the smallest index whose prefix sum is greater than or equal to b.
- That index plus one is the dormitory number.
- The local room number is b minus the prefix sum just before that index, or b itself if the index is 0.

---

## 9. Optimized Solution

### Dry run for a = [10, 15, 12], b = [1, 9, 12, 23, 26, 37]

Prefix sums are [10, 25, 37]. For b = 12, the smallest prefix sum that is at least 12 is 25 at index 1, so the dormitory is 2 and the room is 12 minus 10, which is 2. For b = 37, the smallest prefix sum at least 37 is 37 at index 2, so the dormitory is 3 and the room is 37 minus 25, which is 12.

### Why This Works

Because the prefix sums are strictly increasing, binary search correctly finds the unique dormitory whose range contains the query in O(log n) time instead of scanning every dormitory.

![Binary search directly locates the right dormitory](../images/cf-978c-letters/1786228925317-556137171.png)

*Binary search directly locates the right dormitory*

### Code walkthrough

**python**

```python
import bisect

def solve(a, b):
    pre = []
    s = 0
    for x in a:
        s += x
        pre.append(s)
    res = []
    for room in b:
        idx = bisect.bisect_left(pre, room)
        prev = pre[idx - 1] if idx > 0 else 0
        res.append((idx + 1, room - prev))
    return res
```

**java**

```java
static int[][] solve(long[] a, long[] b) {
    int n = a.length, m = b.length;
    long[] pre = new long[n];
    long s = 0;
    for (int i = 0; i < n; i++) { s += a[i]; pre[i] = s; }
    int[][] res = new int[m][2];
    for (int j = 0; j < m; j++) {
        int idx = lowerBound(pre, b[j]);
        long prev = idx > 0 ? pre[idx - 1] : 0;
        res[j][0] = idx + 1;
        res[j][1] = (int)(b[j] - prev);
    }
    return res;
}
static int lowerBound(long[] arr, long key) {
    int lo = 0, hi = arr.length;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (arr[mid] < key) lo = mid + 1; else hi = mid;
    }
    return lo;
}
```

**cpp**

```cpp
vector<pair<long long,long long>> solve(vector<long long>& a, vector<long long>& b) {
    vector<long long> pre(a.size());
    long long s = 0;
    for (size_t i = 0; i < a.size(); i++) { s += a[i]; pre[i] = s; }
    vector<pair<long long,long long>> res;
    for (long long room : b) {
        int idx = lower_bound(pre.begin(), pre.end(), room) - pre.begin();
        long long prev = idx > 0 ? pre[idx - 1] : 0;
        res.push_back({idx + 1, room - prev});
    }
    return res;
}
```

---

## 10. Further Optimization (If Possible)

Since the queries in b are already given in increasing order, an alternative to binary search per query is a single forward moving pointer over the dormitories that never goes backward, giving O(n + m) overall instead of O(m log n). Both are fast enough here, so this is a minor constant factor improvement rather than a change in complexity class.

> **Two Pointer Alternative**
> 
> Keep one pointer over dormitories and one over queries. Since both the prefix sums and the queries are sorted, the dormitory pointer only ever moves forward across all queries combined, giving a total of O(n + m) instead of O(m log n).

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n * m) | O(1) | Avoid, too slow for the given constraints |
| Optimized (prefix sum + binary search) | O((n + m) log n) | O(n) | Good default answer, clean and easy to explain |

---

## 12. Key Takeaways

This problem is a direct application of prefix sums combined with binary search, a pattern that shows up whenever we need to map a position in a flattened sequence back to its original group.

### Common Mistakes

- Using 32 bit integers for the prefix sums when a_i can be as large as 10^10, causing overflow.
- Using bisect_right instead of bisect_left, which gives an off by one dormitory when the query lands exactly on a boundary.
- Forgetting that the local room number needs the previous prefix sum, not the current one.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| n = 1 | Every query belongs to the single dormitory, and the local room equals the query itself. |
| Query lands exactly on a dormitory boundary | It belongs to the dormitory that boundary closes, not the next one. |
| Very large a_i values | Must use 64 bit integers throughout to avoid overflow. |

### Interview Tips

State clearly that the array of prefix sums is monotonic before proposing binary search, since that monotonicity is exactly what makes binary search valid here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says the queries are already sorted, think about whether a two pointer sweep can replace repeated binary searches for a better constant factor.

### Interview Follow up Questions

- How would you handle queries that arrive online, one at a time, without knowing them all in advance?
- What changes if dormitory sizes can be updated between queries?

### Pattern Connections

- Same idea as finding which bucket a value falls into in a histogram.
- Same idea as flattening a 2D array into 1D and mapping an index back to row and column.

> **Complexity Summary**
> 
> Brute force costs O(n * m) time and O(1) space. The optimized prefix sum plus binary search solution costs O((n + m) log n) time and O(n) space.

---

## 13. Final Summary

- Pattern: Prefix sum plus binary search over a monotonic array
- Core Idea: Precompute running totals of dormitory sizes, then binary search each query against them
- Time: O((n + m) log n)
- Space: O(n)
- Most Important Observation: Prefix sums of positive values are strictly increasing, which makes binary search valid
- Interview Difficulty: Easy to Medium
- Memory trick: think of dormitories as blocks laid end to end on a number line

---

# Practice in the code editor

## Problem

There are n dormitories in Berland State University, numbered with integers from 1 to n. Each dormitory consists of rooms: there are a_i rooms in the i-th dormitory. The rooms in the i-th dormitory are numbered from 1 to a_i.

A postman delivers letters. Sometimes there is no specific dormitory and room number on an envelope. Instead, only a room number among all rooms of all n dormitories is written on it. In this case, assume that all the rooms are numbered from 1 to a_1 + a_2 + ... + a_n, the rooms of the first dormitory go first, the rooms of the second dormitory go after them, and so on.

For example, when n = 2, a_1 = 3 and a_2 = 5, an envelope can have any integer from 1 to 8 written on it. If the number 7 is written on an envelope, it means that the letter should be delivered to room number 4 of the second dormitory.

For each of the m letters, given by the room number among all n dormitories, determine the particular dormitory and the room number in that dormitory where the letter should be delivered.

Notes:
- Room counts and room numbers can be as large as 10^10 and their sums as large as 2 * 10^15, so use 64 bit integers.

Input format:
The first line contains two integers n and m separated by a space, the number of dormitories and the number of letters. The second line contains n integers a_1, a_2, ..., a_n, the number of rooms in each dormitory. The third line contains m integers b_1, b_2, ..., b_m, where b_j is the room number among all rooms for the j-th letter. All b_j are given in increasing order.

Output format:
Print m lines. The j-th line contains two integers f and k separated by a space: the dormitory number f and the room number k in that dormitory where the j-th letter should be delivered.

## Examples

**Example 1**

```
Input:  n = 3, m = 6, a = [10,15,12], b = [1,9,12,23,26,37]
Output: 1 1
1 9
2 2
2 13
3 1
3 12
```

Dormitory 1 holds rooms 1 to 10, dormitory 2 holds rooms 11 to 25 and dormitory 3 holds rooms 26 to 37. So room 1 is room 1 of dormitory 1, room 9 is room 9 of dormitory 1, room 12 is room 2 of dormitory 2, room 23 is room 13 of dormitory 2, room 26 is room 1 of dormitory 3, and room 37 is room 12 of dormitory 3.
**Example 2**

```
Input:  n = 2, m = 3, a = [5,10000000000], b = [5,6,9999999999]
Output: 1 5
2 1
2 9999999994
```

Dormitory 1 holds rooms 1 to 5, so room 5 is its last room. Room 6 is the first room of dormitory 2, and room 9999999999 is room 9999999999 - 5 = 9999999994 of dormitory 2.

## Constraints

- `1 <= n, m <= 2 * 10^5`
- `1 <= a_i <= 10^10`
- `1 <= b_j <= a_1 + a_2 + ... + a_n`
- `All b_j are given in increasing order`

## Hints

<details><summary>Hint 1</summary>

Try computing the running total of dormitory sizes first.

</details>

<details><summary>Hint 2</summary>

The running totals are strictly increasing, which type of search works well on that?

</details>

<details><summary>Hint 3</summary>

The local room number is the query minus the running total just before the chosen dormitory.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;
    vector<long long> pre(n);
    long long s = 0;
    for (int i = 0; i < n; i++) { s += a[i]; pre[i] = s; }
    for (int j = 0; j < m; j++) {
        long long b; cin >> b;
        // TODO: binary search pre for the first value >= b, print dormitory index (1-based) and local room
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        long[] pre = new long[n];
        long s = 0;
        for (int i = 0; i < n; i++) { s += a[i]; pre[i] = s; }
        StringBuilder sb = new StringBuilder();
        for (int j = 0; j < m; j++) {
            long b = sc.nextLong();
            // TODO: binary search pre for the first value >= b, append dormitory index (1-based) and local room
        }
        System.out.print(sb);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    n = int(data[idx]); idx += 1
    m = int(data[idx]); idx += 1
    a = [int(data[idx + i]) for i in range(n)]
    idx += n
    b = [int(data[idx + i]) for i in range(m)]
    pre = []
    s = 0
    for x in a:
        s += x
        pre.append(s)
    out = []
    for room in b:
        # TODO: binary search pre for the first value >= room, output dormitory index (1-based) and local room
        pass
    print("\n".join(out))

main()
```

**javascript**

```javascript
const data = require("fs").readFileSync(0, "utf8").split(/\s+/).map(Number);
let idx = 0;
const n = data[idx++], m = data[idx++];
const a = [];
for (let i = 0; i < n; i++) a.push(data[idx++]);
const b = [];
for (let i = 0; i < m; i++) b.push(data[idx++]);
const pre = [];
let s = 0;
for (const x of a) { s += x; pre.push(s); }
const out = [];
for (const room of b) {
  // TODO: binary search pre for the first value >= room, push dormitory index (1-based) and local room
}
console.log(out.join("\n"));
```

## Sample test cases

**Test 1**

Input:

```
3 6
10 15 12
1 9 12 23 26 37
```

Expected output:

```
1 1
1 9
2 2
2 13
3 1
3 12
```
**Test 2**

Input:

```
2 3
5 10000000000
5 6 9999999999
```

Expected output:

```
1 5
2 1
2 9999999994
```

