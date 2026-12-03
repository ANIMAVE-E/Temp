# Ski Resort

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Combinatorics, Arrays, Two Pointers · Category: CF combinatorics

> Count contiguous blocks of at least k days where every day's temperature stays at or below a limit q.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1840c-ski-resort  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1840c-ski-resort

## 1. Problem Statement

Dima has n vacation days. Each day has a temperature. He wants to pick a block of consecutive days to go skiing. The block must have at least k days, and every day inside it must have a temperature of at most q. Count how many such blocks exist.

![Choosing a consecutive block of good days](../images/cf-1840c-ski-resort/1786228742731-912619335.png)

*Choosing a consecutive block of good days*

| Field | Detail |
|---|---|
| Problem Summary | Count contiguous blocks of days of length at least k where every day has temperature at most q. |
| Input | n days, a minimum length k, a temperature limit q, and the array a of n temperatures. Multiple test cases in one run. |
| Output | One integer per test case, the count of valid blocks. |
| Constraints | 1 <= n <= 2*10^5, 1 <= k <= n, temperatures and q can be as low as -10^9 and as high as 10^9. Sum of n over all test cases stays within 2*10^5. |
| Requirements | A block is a contiguous range of the array. Two blocks with different start or end indices count as different, even if they cover the same length. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Split the array into maximal runs of valid days, then count sub-blocks inside each run using a closed form. |
| Difficulty | Easy |
| Tags | Combinatorics, Arrays, Two Pointers |
| Interview Focus | Recognizing that a hard constraint like temp <= q breaks the array into independent segments, and counting inside a segment with a formula instead of a loop. |

---

## 3. Understand the Problem

Think of the array as a line of days. A day is good if its temperature is at most q, and bad otherwise. A bad day can never be part of any valid block, since the whole block must stay under q. So the array naturally splits into stretches of good days separated by bad days. Inside one stretch of length L, every contiguous sub-block automatically satisfies the temperature rule, so the only extra condition to check is the length being at least k.

> **A Simple Way to Picture This**
> 
> Picture the days as a row of colored tiles, green for good and red for bad. The red tiles cut the row into green segments. Within one green segment, any contiguous slice you cut out is automatically safe on temperature, so counting valid blocks becomes a small counting exercise inside each green segment on its own.

---

## 4. Understand with Examples

### Example: n = 3, k = 1, q = 15, a = [-5, 0, -10]

Every day here has temperature at most 15, so all 3 days are good and form one single run of length 3. Since k is 1, every contiguous sub-block of this run counts. A run of length 3 has 3 blocks of length 1, 2 blocks of length 2, and 1 block of length 3, giving 6 total.

![One run of 3 good days, all sub-blocks valid](../images/cf-1840c-ski-resort/1786228752353-763634455.png)

*One run of 3 good days, all sub-blocks valid*

### Example: n = 6, k = 1, q = 3, a = [0, 3, -2, 5, -4, -4]

Day 4 has value 5, which is above q = 3, so it splits the array. The first run is [0, 3, -2], length 3, giving 6 blocks. The second run is [-4, -4], length 2, giving 3 blocks. The total is 6 plus 3, which is 9.

![Two separate runs split by one bad day](../images/cf-1840c-ski-resort/1786228760147-548568040.png)

*Two separate runs split by one bad day*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A day with temperature above q can never appear inside any valid block, so it acts as a hard wall.  
>   
> Observation 2: These walls cut the array into maximal runs of good days that never overlap and never share a block.  
>   
> Observation 3: Inside one run of length L, the number of sub-blocks of length at least k has a direct formula, so there is no need to check each block one by one.  
>   
> Observation 4: The final answer is just the sum of that formula applied to every run, so one linear scan is enough.

![Bad days act as walls that split the array into runs](../images/cf-1840c-ski-resort/1786228767255-731464877.png)

*Bad days act as walls that split the array into runs*

This reasoning already points toward scanning the array once, tracking how long the current good run is, and closing it with a formula whenever a bad day or the end of the array is reached.

---

## 6. Brute Force Solution

The most direct way to solve this is to try every possible start of a block, and for each start, keep extending the end while the days stay good, checking the length condition along the way.

### Step by step algorithm

- For each start index l from 0 to n-1, look at how far the block can extend.
- Extend the end index r from l onward, one day at a time.
- Stop extending as soon as a[r] is above q, since that day cannot be included.
- While extending, whenever the current length r-l+1 is at least k, count this block.
- Move to the next start index l and repeat.

![Brute force: extend every start until a bad day appears](../images/cf-1840c-ski-resort/1786228775478-346130672.png)

*Brute force: extend every start until a bad day appears*

**python**

```python
def count_ways(n, k, q, a):
    # brute force: for every start l, extend r while a[r] <= q
    total = 0
    for l in range(n):
        for r in range(l, n):
            if a[r] > q:
                break                     # this day breaks the block
            length = r - l + 1
            if length >= k:
                total += 1                # this window is valid
    return total


t = int(input())
for _ in range(t):
    n, k, q = map(int, input().split())
    a = list(map(int, input().split()))
    print(count_ways(n, k, q, a))
```

**java**

```java
import java.util.*;

public class Main {
    static long countWays(int n, int k, int q, int[] a) {
        // brute force: for every start l, extend r while a[r] <= q
        long total = 0;
        for (int l = 0; l < n; l++) {
            for (int r = l; r < n; r++) {
                if (a[r] > q) break;          // this day breaks the block
                int length = r - l + 1;
                if (length >= k) total++;     // this window is valid
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt(), k = sc.nextInt(), q = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(countWays(n, k, q, a)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countWays(int n, int k, int q, vector<int>& a) {
    // brute force: for every start l, extend r while a[r] <= q
    long long total = 0;
    for (int l = 0; l < n; l++) {
        for (int r = l; r < n; r++) {
            if (a[r] > q) break;          // this day breaks the block
            int length = r - l + 1;
            if (length >= k) total++;     // this window is valid
        }
    }
    return total;
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n, k, q; cin >> n >> k >> q;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        cout << countWays(n, k, q, a) << "\n";
    }
}
```

### Why the code is written this way

- The inner loop breaks the moment a[r] exceeds q, since no block starting at l can ever include day r or go beyond it.
- The length check happens inside the inner loop so every valid block is counted exactly once, right when it becomes long enough.
- No block is ever recomputed from scratch, but the same day can still be visited by many different start indices, which is what makes this approach slow.

---

## 7. Analyze the Brute Force

This solution works because it directly checks the two required conditions, contiguous days and a temperature ceiling, for every possible block. It never misses a valid block and never counts an invalid one.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, since a long run of all-good days makes every start index scan almost the entire rest of the array.  
> Space: O(1) extra space beyond the input array.

Limitation: when the whole array is one long good run, this approach repeats the same scanning work for every single start index, even though the structure of the run never changes.

---

## 8. Optimize the Solution

The key insight is that the brute force never needs to re-scan a run it has already discovered. Once the boundaries of a maximal good run are known, the number of valid sub-blocks inside it can be computed directly with a formula, without looking at every possible start and end pair.

- Scan the array once from left to right, tracking the length of the current good run.
- Whenever a bad day appears, or the array ends, the current run is complete.
- For a completed run of length L, the count of sub-blocks with length at least k is (L-k+1)*(L-k+2)/2 when L is at least k, and 0 otherwise.
- Add that count to the running total and reset the run length to 0 before continuing.

---

## 9. Optimized Solution

### Dry run for a = [0, 3, -2, 5, -4, -4], k = 1, q = 3

The scan sees 0, 3, -2 as good, building a run of length 3. Day 5 is bad, so the run closes: length 3 with k=1 gives (3)(4)/2 = 6, added to the total. The run resets to 0. Then -4, -4 are good, building a run of length 2. The array ends, so this run closes too: length 2 with k=1 gives (2)(3)/2 = 3. The total is 6 + 3 = 9, matching the expected answer.

### Why This Works

Every valid block lives entirely inside exactly one maximal good run, since a bad day would break it otherwise. So summing the formula over every run counts each valid block exactly once, with no overlap and nothing missed.

![One pass, closing each run with a direct formula](../images/cf-1840c-ski-resort/1786228781703-999305797.png)

*One pass, closing each run with a direct formula*

### Code walkthrough

**python**

```python
def count_ways(n, k, q, a):
    total = 0
    run = 0
    for x in a:
        if x <= q:
            run += 1                       # extend the current good run
        else:
            if run >= k:
                L = run
                total += (L - k + 1) * (L - k + 2) // 2
            run = 0                        # this day breaks the run
    if run >= k:                           # close the run at the end of the array
        L = run
        total += (L - k + 1) * (L - k + 2) // 2
    return total


t = int(input())
for _ in range(t):
    n, k, q = map(int, input().split())
    a = list(map(int, input().split()))
    print(count_ways(n, k, q, a))
```

**java**

```java
import java.util.*;

public class Main {
    static long countWays(int n, int k, int q, int[] a) {
        long total = 0;
        int run = 0;
        for (int x : a) {
            if (x <= q) {
                run++;                          // extend the current good run
            } else {
                if (run >= k) {
                    long L = run;
                    total += (L - k + 1) * (L - k + 2) / 2;
                }
                run = 0;                        // this day breaks the run
            }
        }
        if (run >= k) {                         // close the run at the end
            long L = run;
            total += (L - k + 1) * (L - k + 2) / 2;
        }
        return total;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt(), k = sc.nextInt(), q = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(countWays(n, k, q, a)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countWays(int n, int k, int q, vector<int>& a) {
    long long total = 0;
    int run = 0;
    for (int x : a) {
        if (x <= q) {
            run++;                              // extend the current good run
        } else {
            if (run >= k) {
                long long L = run;
                total += (L - k + 1) * (L - k + 2) / 2;
            }
            run = 0;                            // this day breaks the run
        }
    }
    if (run >= k) {                             // close the run at the end
        long long L = run;
        total += (L - k + 1) * (L - k + 2) / 2;
    }
    return total;
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n, k, q; cin >> n >> k >> q;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        cout << countWays(n, k, q, a) << "\n";
    }
}
```

---

## 10. Further Optimization (If Possible)

This solution already does a single pass over the array with constant work per day, so there is nothing left to squeeze out. The only remaining tweak is reading input fast, since n can be as large as 2*10^5 across many test cases, and slow input reading can dominate runtime in some languages.

> **Further Optimization**
> 
> Using buffered or bulk input reading instead of one value at a time keeps the solution comfortably within time limits even at the largest input sizes.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n^2) | O(1) | Only mention to show you understand the naive approach, then move to the optimized one. |
| Optimized | O(n) | O(1) | This is the version to code in an interview. |

---

## 12. Key Takeaways

This problem is really about recognizing structure. A single hard constraint splits the array into independent segments, and each segment can be handled with simple counting instead of brute checking.

### Common Mistakes

- Forgetting to close the last run when the array ends on a good day.
- Using the wrong formula and off by one errors when L is exactly k.
- Not resetting the run length after a bad day.

### Edge Cases

| Case | Behavior |
|---|---|
| All days bad | Answer is 0, since no run ever reaches length k. |
| All days good, k = n | Only one block qualifies, the whole array. |
| n = 1 | Either 1 block if the single day is good and k = 1, or 0 otherwise. |

### Interview Tips

Say out loud that a bad day acts like a wall, and that the problem reduces to counting sub-blocks inside each independent good run. That framing makes the formula step feel obvious rather than memorized.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says count sub-arrays with a length condition inside a constrained region, think maximal runs plus a closed form counting formula.

### Interview Follow up Questions

- How would the answer change if the condition were a range, both a lower and upper temperature bound?
- Can you compute the answer without ever storing the array, using only a running run length?
- How would you handle updates to individual days if this had to answer many queries?

### Pattern Connections

- Same idea as counting sub-arrays with no forbidden element, split by the forbidden elements.
- Related to run length encoding, where the array is described as a sequence of runs.

> **Complexity Summary**
> 
> Brute force O(n^2) time, optimized O(n) time, both O(1) extra space.

---

## 13. Final Summary

- Pattern: split by a forbidden condition into maximal runs, then count inside each run.
- Core Idea: a bad day is a wall, count sub-blocks of length at least k inside every good run with a formula.
- Time: O(n) for the optimized scan.
- Space: O(1) extra space.
- Most Important Observation: valid blocks never cross a bad day, so runs are fully independent.
- Interview Difficulty: Easy.
- Memory Trick: bad day breaks the run, formula closes the run.

---

# Practice in the code editor

## Problem

Dima Vatrushin is a math teacher at school. He was sent on vacation for n days for his good work. Dima has long dreamed of going to a ski resort, so he wants to choose several consecutive days and go skiing. Since the trip requires careful preparation, he will only go for at least k days.

You are given an array a containing the weather forecast at the resort: on the i-th day, the temperature will be a_i degrees.

Dima was born in Siberia, so he can go on the trip only if the temperature does not rise above q degrees on any day of the trip.

Count the number of ways to choose the trip dates: the number of pairs (l, r) with 1 = k such that a_l, a_{l+1}, ..., a_r are all at most q. Two choices are different if they differ in the first day or in the last day. The answer can be larger than 2^31, so use 64 bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains three integers n, k and q. The second line contains n integers a_1, a_2, ..., a_n, the temperatures.

Output format: For each test case print one line with a single integer: the number of ways to choose the trip dates.

## Examples

**Example 1**

```
Input:  n = 5, k = 2, q = 5, a = [5, 5, 5, 5, 5]
Output: 10
```

Every day is at most 5 degrees, so any block of at least 2 consecutive days works. There are 4 blocks of length 2, 3 of length 3, 2 of length 4 and 1 of length 5, for a total of 10.
**Example 2**

```
Input:  n = 1, k = 1, q = -100, a = [5]
Output: 0
```

The only day has temperature 5, which is above -100, so there is no valid trip and the answer is 0.
**Example 3**

```
Input:  t = 7
n = 3, k = 1, q = 15, a = [-5, 0, -10]
n = 5, k = 3, q = -33, a = [8, 12, 9, 0, 5]
n = 4, k = 3, q = 12, a = [12, 12, 10, 15]
n = 4, k = 1, q = -5, a = [0, -1, 2, 5]
n = 5, k = 5, q = 0, a = [3, -1, 4, -5, -3]
n = 1, k = 1, q = 5, a = [5]
n = 6, k = 1, q = 3, a = [0, 3, -2, 5, -4, -4]
Output: 6
0
1
0
0
1
9
```

Test 1: all 3 days are cold enough, so all 6 blocks work. Test 2: no day is at most -33. Test 3: only days 1 to 3 form a block of length at least 3. Test 4: no day is at most -5. Test 5: the trip must take all 5 days, but day 1 is too warm. Test 6: the single day works. Test 7: days 1 to 3 give 6 blocks and days 5 to 6 give 3 blocks, for 9.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= k <= n`
- `-10^9 <= q <= 10^9`
- `-10^9 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A day with temperature above q can never be part of a valid block.

</details>

<details><summary>Hint 2</summary>

Such days split the array into independent maximal runs of good days.

</details>

<details><summary>Hint 3</summary>

Inside a run of length L, count sub-blocks of length at least k with a direct formula instead of a loop.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Read t test cases. For each, read n, k, q and the array a.
    // Count contiguous blocks of length >= k where every element is <= q.
    // TODO: implement
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Read t test cases. For each, read n, k, q and the array a.
        // Count contiguous blocks of length >= k where every element is <= q.
        // TODO: implement
    }
}
```

**python**

```python
def solve():
    # Read t test cases. For each, read n, k, q and the array a.
    # Count contiguous blocks of length >= k where every element is <= q.
    # TODO: implement
    pass


solve()
```

**javascript**

```javascript
// Read t test cases. For each, read n, k, q and the array a.
// Count contiguous blocks of length >= k where every element is <= q.
// TODO: implement
```

## Sample test cases

**Test 1**

Input:

```
7
3 1 15
-5 0 -10
5 3 -33
8 12 9 0 5
4 3 12
12 12 10 15
4 1 -5
0 -1 2 5
5 5 0
3 -1 4 -5 -3
1 1 5
5
6 1 3
0 3 -2 5 -4 -4
```

Expected output:

```
6
0
1
0
0
1
9
```

