# Minimum Number of Days to Make m Bouquets

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: binary search, arrays, greedy · Category: Binary Search

> Brute force to optimized: checking every bloom day in order versus binary searching the answer with a greedy feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-number-of-days-to-make-m-bouquets  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-number-of-days-to-make-m-bouquets

## 1. Problem Statement

**Problem Summary:** Each flower blooms on bloomDay[i] and a bouquet needs k adjacent bloomed flowers. Find the earliest day on which m bouquets can be made, or -1 if the garden is too small.

| Aspect | Detail |
|---|---|
| Input | bloomDay of length n (up to 10^5), m bouquets, k flowers per bouquet |
| Output | The minimum day, or -1 |
| Key Insight | Feasibility only grows with time, so binary search on the day |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum number of days" with a yes/no condition | Binary search on the answer |
| Waiting longer never hurts | The check is monotonic: false, false, ..., true, true |
| "k adjacent flowers" | A greedy left to right scan counting runs |

---

## 3. Understand the Problem

On day d, flower i is usable when bloomDay[i]  n, even with every flower bloomed there are not enough flowers, so the answer is -1. Otherwise the last bloom day always works, and the answer is somewhere between the smallest and the largest bloom day.

> **Analogy: Waiting for a Bus Line Up**
> 
> Imagine friends arriving at a bus stop one by one, and seats in a row must be filled by groups of k friends standing next to each other in the queue. The later you look, the more friends have arrived, so if enough groups exist at 9 AM they still exist at 10 AM. To find the earliest good time you do not check every minute; you jump to the middle of the morning and halve the window each time.

---

## 4. Understand with Examples

### Example: bloomDay = [1,10,3,10,2], m = 3, k = 1

Day 2 gives only two bloomed flowers, day 3 gives three, so the answer is 3.

### Example: bloomDay = [7,7,7,7,12,7,7], m = 2, k = 3

On day 7 the runs are of length 4 and 2, giving 1 + 0 = 1 bouquet. Only on day 12 does one run of length 7 give 2 bouquets.

### Example: bloomDay = [1,10,3,10,2], m = 3, k = 2

6 flowers are needed but only 5 exist, so the answer is -1 without any search.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If m * k > n the answer is -1; otherwise the answer exists and is at most max(bloomDay).  
>   
> Observation 2: can(d), meaning m bouquets are possible by day d, is monotonic: once true it stays true for every later day.  
>   
> Observation 3: The answer is always one of the bloom days, since the set of bloomed flowers only changes on those days.  
>   
> Observation 4: can(d) is a greedy scan: count consecutive bloomed flowers, and every time the count reaches k, make a bouquet and reset the count to 0.

A monotonic yes/no check over a range of days is the classic setting for binary search on the answer.

---

## 6. Brute Force Solution

Sort the bloom days and try them from the earliest. For each candidate day run the greedy check, and return the first day that allows m bouquets.

**python**

```python
def min_days(bloom_day, m, k):
    if m * k > len(bloom_day):
        return -1

    def can_make(day):
        bouquets = run = 0
        for b in bloom_day:
            if b <= day:
                run += 1
                if run == k:
                    bouquets += 1
                    run = 0
            else:
                run = 0
        return bouquets >= m

    for day in sorted(set(bloom_day)):
        if can_make(day):
            return day
    return -1
```

**java**

```java
import java.util.*;

class Solution {
    public int minDays(int[] bloomDay, int m, int k) {
        if ((long) m * k > bloomDay.length) return -1;
        int[] days = bloomDay.clone();
        Arrays.sort(days);
        for (int day : days) {
            if (canMake(bloomDay, day, m, k)) return day;
        }
        return -1;
    }

    private boolean canMake(int[] bloomDay, int day, int m, int k) {
        int bouquets = 0, run = 0;
        for (int b : bloomDay) {
            if (b <= day) {
                run++;
                if (run == k) {
                    bouquets++;
                    run = 0;
                }
            } else {
                run = 0;
            }
        }
        return bouquets >= m;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minDays(vector<int>& bloomDay, int m, int k) {
        if ((long long)m * k > (long long)bloomDay.size()) return -1;
        vector<int> days = bloomDay;
        sort(days.begin(), days.end());
        for (int day : days) {
            if (canMake(bloomDay, day, m, k)) return day;
        }
        return -1;
    }

private:
    bool canMake(vector<int>& bloomDay, int day, int m, int k) {
        int bouquets = 0, run = 0;
        for (int b : bloomDay) {
            if (b <= day) {
                run++;
                if (run == k) {
                    bouquets++;
                    run = 0;
                }
            } else {
                run = 0;
            }
        }
        return bouquets >= m;
    }
};
```

### Why the code is written this way

- The answer must be a bloom day, so only those days are candidates.
- Trying them in increasing order means the first success is the minimum.
- The greedy check is safe: taking the first k adjacent bloomed flowers of a run never blocks a better split of that run.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case: up to n candidate days, each checked in O(n), plus O(n log n) for sorting.  
> **Space:** O(n) for the sorted copy of the days.

**Limitation:** it checks candidate days one by one even though the answers to the checks are sorted (all false, then all true). With n = 10^5 that is up to 10^10 steps.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Because can(d) switches from false to true exactly once, we can binary search for the switch point. Set lo = min(bloomDay) and hi = max(bloomDay); hi is known to work after the m * k check. While lo < hi, test mid = lo + (hi - lo) / 2. If can(mid) is true, the answer is mid or earlier, so hi = mid. Otherwise it is later, so lo = mid + 1. When lo == hi that day is the answer. Each step halves a range of at most 10^9 days, so about 30 checks of O(n) each are enough.

Binary search on the day plus a greedy O(n) check gives O(n log(max day)).

---

## 9. Optimized Solution

### Dry run for bloomDay = [1,10,3,10,2], m = 3, k = 1

| lo | hi | mid | Bloomed by day mid | Bouquets | Move |
|---|---|---|---|---|---|
| 1 | 10 | 5 | [x, _, x, _, x] | 3 | enough, hi = 5 |
| 1 | 5 | 3 | [x, _, x, _, x] | 3 | enough, hi = 3 |
| 1 | 3 | 2 | [x, _, _, _, x] | 2 | too few, lo = 3 |
| 3 | 3 | - | - | - | lo == hi, return 3 |

**python**

```python
def min_days(bloom_day, m, k):
    if m * k > len(bloom_day):
        return -1

    def can_make(day):
        bouquets = run = 0
        for b in bloom_day:
            if b <= day:
                run += 1
                if run == k:
                    bouquets += 1
                    run = 0
            else:
                run = 0
        return bouquets >= m

    lo, hi = min(bloom_day), max(bloom_day)
    while lo < hi:
        mid = (lo + hi) // 2
        if can_make(mid):
            hi = mid
        else:
            lo = mid + 1
    return lo
```

**java**

```java
class Solution {
    public int minDays(int[] bloomDay, int m, int k) {
        if ((long) m * k > bloomDay.length) return -1;
        int lo = Integer.MAX_VALUE, hi = Integer.MIN_VALUE;
        for (int b : bloomDay) {
            lo = Math.min(lo, b);
            hi = Math.max(hi, b);
        }
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (canMake(bloomDay, mid, m, k)) hi = mid;
            else lo = mid + 1;
        }
        return lo;
    }

    private boolean canMake(int[] bloomDay, int day, int m, int k) {
        int bouquets = 0, run = 0;
        for (int b : bloomDay) {
            if (b <= day) {
                run++;
                if (run == k) {
                    bouquets++;
                    run = 0;
                }
            } else {
                run = 0;
            }
        }
        return bouquets >= m;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minDays(vector<int>& bloomDay, int m, int k) {
        if ((long long)m * k > (long long)bloomDay.size()) return -1;
        int lo = *min_element(bloomDay.begin(), bloomDay.end());
        int hi = *max_element(bloomDay.begin(), bloomDay.end());
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (canMake(bloomDay, mid, m, k)) hi = mid;
            else lo = mid + 1;
        }
        return lo;
    }

private:
    bool canMake(vector<int>& bloomDay, int day, int m, int k) {
        int bouquets = 0, run = 0;
        for (int b : bloomDay) {
            if (b <= day) {
                run++;
                if (run == k) {
                    bouquets++;
                    run = 0;
                }
            } else {
                run = 0;
            }
        }
        return bouquets >= m;
    }
};
```

### Why This Works

After the m * k check, hi = max(bloomDay) always works, so the range [lo, hi] always contains the answer. can_make is monotonic, so when it holds at mid the first good day is at most mid, and when it fails the first good day is after mid. Each step keeps the answer inside the range while shrinking it, and the loop stops at the single remaining day, which is the minimum. The greedy check is optimal because inside a run of L bloomed flowers you can never form more than L / k bouquets, and cutting from the left achieves exactly that.

> **Time and Space Complexity**
> 
> **Time:** O(n log(max(bloomDay) - min(bloomDay))), about 30 passes over the array.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every bloom day in order | O(n^2) | O(n) | Correct, too slow for n = 10^5. |
| Try sorted distinct days with binary search over them | O(n log n) | O(n) | Also good, needs a sorted copy. |
| Binary search on the day value | O(n log(max day)) | O(1) | Recommended. |

---

## 11. Key Takeaways

When a problem asks for the minimum value that makes a condition possible, and the condition stays true once it becomes true, binary search on the answer and write a simple greedy check. The same template solves Koko Eating Bananas and Capacity To Ship Packages Within D Days.

### Common Mistakes

- Computing m * k in 32 bit integers; 10^6 * 10^5 overflows.
- Forgetting to reset the run to 0 when an unbloomed flower breaks the adjacency.
- Forgetting to reset the run to 0 after making a bouquet, so one flower is counted in two bouquets.
- Using (lo + hi) / 2 in Java or C++, which can overflow when both are near 10^9.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| m * k > n | Return -1 immediately. |
| m * k == n | Every flower is needed, so the answer is max(bloomDay). |
| k == 1 | The answer is the mth smallest bloom day. |
| All bloom days equal | That day is the answer when m * k <= n. |
| m = 10^6 with a small garden | The overflow safe check returns -1. |

### Interview Tips

Say out loud that the check is monotonic before you write the binary search. Then write can_make as a separate function; interviewers like seeing the search and the check kept apart.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the flowers no longer need to be adjacent"**, think: then you only need m * k bloomed flowers, so the answer is simply the (m * k)th smallest bloom day.

### Interview Follow-up Questions

- How would you solve it if each bouquet could use any k flowers, not necessarily adjacent?
- How would you return which flowers go into each bouquet?
- Can you binary search only over the sorted distinct bloom days instead of the whole value range?

### Pattern Connections

- Koko Eating Bananas (binary search on the eating speed).
- Capacity To Ship Packages Within D Days (binary search on the capacity).
- Split Array Largest Sum (binary search on the largest sum with a greedy check).

> **Complexity Summary**
> 
> Checking bloom days one by one is O(n^2); binary search on the day with a greedy check is O(n log(max day)) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer.
- **Check:** greedy count of k adjacent bloomed flowers.
- **Shortcut:** m * k > n means -1.
- **Time:** O(n log(max day)); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given an integer array bloomDay, an integer m and an integer k.

You want to make m bouquets. To make a bouquet, you need to use k adjacent flowers from the garden.

The garden consists of n flowers, the ith flower will bloom in the bloomDay[i] and then can be used in exactly one bouquet.

Return the minimum number of days you need to wait to be able to make m bouquets from the garden. If it is impossible to make m bouquets return -1.

Input format: the first line is n. The second line has the n values of bloomDay. The third line has m and k.

Output format: a single integer, the minimum number of days, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  bloomDay = [1,10,3,10,2], m = 3, k = 1
Output: 3
```

Let us see what happened in the first three days. x means flower bloomed and _ means flower did not bloom in the garden. We need 3 bouquets each should contain 1 flower. After day 1: [x, _, _, _, _], we can only make one bouquet. After day 2: [x, _, _, _, x], we can only make two bouquets. After day 3: [x, _, x, _, x], we can make 3 bouquets. The answer is 3.
**Example 2**

```
Input:  bloomDay = [1,10,3,10,2], m = 3, k = 2
Output: -1
```

We need 3 bouquets each has 2 flowers, that means we need 6 flowers. We only have 5 flowers so it is impossible to get the needed bouquets and we return -1.
**Example 3**

```
Input:  bloomDay = [7,7,7,7,12,7,7], m = 2, k = 3
Output: 12
```

We need 2 bouquets each should have 3 flowers. Here is the garden after the 7 and 12 days. After day 7: [x, x, x, x, _, x, x]. We can make one bouquet of the first three flowers that bloomed. We cannot make another bouquet from the last three flowers that bloomed because they are not adjacent. After day 12: [x, x, x, x, x, x, x]. It is obvious that we can make two bouquets in different ways.

## Constraints

- `bloomDay.length == n`
- `1 <= n <= 10^5`
- `1 <= bloomDay[i] <= 10^9`
- `1 <= m <= 10^6`
- `1 <= k <= n`

## Hints

<details><summary>Hint 1</summary>

If m * k is larger than n there are not enough flowers, so the answer is -1. Use 64 bit arithmetic for the product.

</details>

<details><summary>Hint 2</summary>

If m bouquets can be made by day d, they can also be made on any later day. So the answer is the first day where a yes/no check turns true.

</details>

<details><summary>Hint 3</summary>

Binary search the day between min(bloomDay) and max(bloomDay). To check a day, scan left to right counting adjacent bloomed flowers and make a bouquet every time the run reaches k.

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
5
1 10 3 10 2
3 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
1 10 3 10 2
3 2
```

Expected output:

```
-1
```
**Test 3**

Input:

```
7
7 7 7 7 12 7 7
2 3
```

Expected output:

```
12
```

