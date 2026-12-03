# Count Subrectangles

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, math, combinatorics · Category: Sorting And Searching

> Count the all ones rectangles of a given area in a grid formed by multiplying a row array and a column array, by tallying width and height windows independently.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1323b-count-subrectangles  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1323b-count-subrectangles

## Problem Statement

Given a row array and a column array, each made only of 0s and 1s, form a grid where a cell's value is the product of its corresponding row and column entries. Count how many rectangular regions, formed from a consecutive stretch of rows and a consecutive stretch of columns, consist entirely of 1s and have exactly a given target area.

![A grid cell is 1 only when both its row entry and column entry are 1, and every all ones rectangle in this grid must have a width from the row array and a height from the column array.](../images/cf-1323b-count-subrectangles/1786392524483-237346698.png)

*A grid cell is 1 only when both its row entry and column entry are 1, and every all ones rectangle in this grid must have a width from the row array and a height from the column array.*

| Field | Detail |
|---|---|
| Problem Summary | Count the all ones rectangles of a given area in a grid built from the product of a row array and a column array. |
| Input | The row array's length, the column array's length, and the target area, followed by the row array and the column array themselves. |
| Output | The count of all ones rectangles with exactly the target area. |
| Constraints | Both arrays and the target area stay large enough that building and scanning the full grid directly is far too slow. |
| Requirements | Every cell of a counted rectangle must equal 1, and its area must exactly equal the given target. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Run length tallying combined with divisor pairing, recognizing that a rectangle's width and height can be counted entirely separately, using windows within runs of 1s, then combined only for width and height pairs that multiply to the target area. |
| Difficulty | Intermediate |
| Tags | Arrays, Math, Combinatorics |
| Interview Focus | Recognizing when a 2 dimensional counting problem cleanly separates into 2 independent 1 dimensional counting problems, combined only through a small set of divisor pairs at the very end. |

---

## Understand the Problem

Since a grid cell is 1 only when both its row entry and its column entry are 1, an all ones rectangle can only ever span a consecutive stretch of rows that are entirely 1 in the row array, and a consecutive stretch of columns that are entirely 1 in the column array. This means the rectangle's width depends only on the row array, and its height depends only on the column array, letting the 2 dimensions be counted completely independently before being combined.

> **A Simple Way to Picture This**
> 
> Picture the row array as marking which rows are lit, and the column array as marking which columns are lit, with the grid only showing a cell as filled where a lit row crosses a lit column.

---

## Understand with Examples

### Example: rows 1, 0, 1, columns 1, 1, 1, target area 2

The row array has 2 separate runs of a single 1 each, so every width sized window of 1 in the rows is just 1 of these 2 single row positions, giving 2 width 1 windows. The column array is entirely 1 across 3 positions, giving 2 windows of height 2. Multiplying width 1 windows by height 2 windows, and width 2 windows by height 1 windows, and summing these, gives a total of 4 all ones rectangles of area 2.

![Counting width windows from the row array and height windows from the column array separately, then combining only matching area pairs, gives the total rectangle count.](../images/cf-1323b-count-subrectangles/1786392527171-479814694.png)

*Counting width windows from the row array and height windows from the column array separately, then combining only matching area pairs, gives the total rectangle count.*

### Example: rows 1, 1, 1, columns 1, 1, 1, 1, 1, target area 4

Here the row array is entirely 1 across 3 positions, and the column array is entirely 1 across 5 positions. Combining every width and height pair whose product is 4, such as width 1 with height 4, and width 2 with height 2, and width 4 with height 1, and summing their window counts together, gives a total of 14 all ones rectangles of area 4.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an all ones rectangle's width must come from a consecutive run of 1s in the row array, and its height must come from a consecutive run of 1s in the column array, entirely independent of each other.  
>   
> Observation 2: for any given width, the number of valid rectangles of that width is exactly the number of windows of that length lying entirely within some run of 1s in the row array.  
>   
> Observation 3: the very same reasoning applies to the column array for any given height.  
>   
> Observation 4: a rectangle's area is simply its width times its height, so only width and height pairs whose product equals the target area ever need to be considered.  
>   
> Observation 5: for each such pair, multiplying the row array's window count for that width by the column array's window count for that height, and summing over every valid pair, gives the final answer.

![Multiplying the row array's window count for a given width by the column array's window count for the matching height, summed over every valid width and height pair, gives the final answer.](../images/cf-1323b-count-subrectangles/1786392530104-999913308.png)

*Multiplying the row array's window count for a given width by the column array's window count for the matching height, summed over every valid width and height pair, gives the final answer.*

This turns the problem into 2 separate 1 dimensional tallies, followed by a small combination step over the target area's divisor pairs.

---

## Brute Force Solution

A brute force approach might build the full grid directly, then check every possible rectangle within it, counting how many consist entirely of 1s and have exactly the target area.

### Step by step algorithm

- Build the full grid by multiplying every row entry against every column entry.
- Consider every possible pair of a starting and ending row, and a starting and ending column.
- For each such rectangle, check whether its area matches the target, and if so, verify every one of its cells equals 1.
- Count this rectangle if both conditions hold.
- Report the total count once every possible rectangle has been checked.

![Building the full grid and checking every possible rectangle inside it repeats work that counting windows within each array separately would avoid entirely.](../images/cf-1323b-count-subrectangles/1786392531967-995101547.png)

*Building the full grid and checking every possible rectangle inside it repeats work that counting windows within each array separately would avoid entirely.*

**python**

```python
def brute_force(a, b, k):
    n, m = len(a), len(b)
    grid = [[a[i] * b[j] for j in range(m)] for i in range(n)]
    count = 0

    for x1 in range(n):
        for x2 in range(x1, n):
            for y1 in range(m):
                for y2 in range(y1, m):
                    area = (x2 - x1 + 1) * (y2 - y1 + 1)
                    if area != k:
                        continue
                    if all(grid[i][j] == 1 for i in range(x1, x2 + 1) for j in range(y1, y2 + 1)):
                        count += 1

    return count
```

**java**

```java
static long bruteForce(int[] a, int[] b, long k) {
    // Build the full grid and check every possible rectangle
    // directly, far too slow once the arrays grow large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0L;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a, vector<int>& b, long long k) {
    // Build the full grid and check every possible rectangle
    // directly, far too slow once the arrays grow large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible rectangle is checked directly, guaranteeing correctness by exhaustive search.
- Verifying every cell of a candidate rectangle matches the problem's own requirement exactly.
- This approach works correctly on tiny inputs, but both building the full grid and checking every rectangle become utterly impossible once the arrays grow large.

---

## Analyze the Brute Force

Building the full grid alone already takes work proportional to the product of the 2 array lengths, and checking every possible rectangle within it multiplies that cost even further, which becomes utterly impractical once either array grows large, especially since the rectangle's width and height can be counted completely independently without ever needing the full grid at all.

> **Time and Space Complexity**
> 
> Time: O((row length times column length) times additional rectangle enumeration cost).  
> Space: O(row length times column length), for the full grid.

This motivates counting width windows from the row array and height windows from the column array completely separately.

---

## Optimize the Solution

Tally, for every possible width, how many windows of that width lie entirely within some run of 1s in the row array, and do the same for every possible height in the column array. Then, for every pair of a width and a height whose product equals the target area, multiply their respective window counts together and sum these products for the final answer.

![Tallying window counts per width and per height, then combining only matching area pairs, replaces building and scanning the full grid entirely.](../images/cf-1323b-count-subrectangles/1786392533658-99316255.png)

*Tallying window counts per width and per height, then combining only matching area pairs, replaces building and scanning the full grid entirely.*

- Scan the row array once, finding every maximal run of consecutive 1s and its length.
- For each such run, efficiently tally how many windows of every possible width it contributes, without rechecking each width individually.
- Repeat the same tallying process for the column array.
- For every divisor pair of the target area, look up the row array's tally for that width and the column array's tally for the matching height.
- Multiply these 2 tallies together and add the result to a running total, then report that total as the final answer.

---

## Optimized Solution

### Dry run for rows 1, 0, 1 and columns 1, 1, 1, target area 2

The row array has runs of length 1 and 1, giving 2 windows of width 1 and 0 windows of width 2. The column array has a single run of length 3, giving 2 windows of width 1 and 2 windows of width 2 and 1 window of width 3. Combining width 1 with height 2 gives 2 times 2 equals 4, and width 2 with height 1 gives 0 times 2 equals 0, for a total of 4, matching the earlier walkthrough exactly.

### Why This Works

Since a grid cell is 1 only when both its row and column entries are 1, an all ones rectangle's rows must all come from 1 single run of 1s in the row array, and its columns must all come from 1 single run of 1s in the column array, meaning the width and height can genuinely be counted in complete isolation from each other, and combining only the width and height pairs whose product equals the target area correctly accounts for every valid rectangle without ever needing to inspect the full 2 dimensional grid.

![Only the divisor pairs of the target area matter, so checking each one against the tallied window counts and summing their products gives the exact final answer.](../images/cf-1323b-count-subrectangles/1786392535363-376745769.png)

*Only the divisor pairs of the target area matter, so checking each one against the tallied window counts and summing their products gives the exact final answer.*

### Code walkthrough

**python**

```python
def window_counts(arr):
    n = len(arr)
    freq = [0] * (n + 2)

    i = 0
    while i < n:
        if arr[i] == 1:
            j = i
            while j < n and arr[j] == 1:
                j += 1
            freq[j - i] += 1
            i = j
        else:
            i += 1

    suffix_count = [0] * (n + 2)
    suffix_sum = [0] * (n + 2)
    for length in range(n, 0, -1):
        suffix_count[length] = suffix_count[length + 1] + freq[length]
        suffix_sum[length] = suffix_sum[length + 1] + freq[length] * length

    windows = [0] * (n + 1)
    for width in range(1, n + 1):
        windows[width] = suffix_sum[width] - (width - 1) * suffix_count[width]
    return windows

def solve(a, b, k):
    n, m = len(a), len(b)
    windows_a = window_counts(a)
    windows_b = window_counts(b)

    total = 0
    d = 1
    while d * d <= k:
        if k % d == 0:
            w, h = d, k // d
            if w <= n and h <= m:
                total += windows_a[w] * windows_b[h]
            if w != h and h <= n and w <= m:
                total += windows_a[h] * windows_b[w]
        d += 1

    return total
```

**java**

```java
static long[] windowCounts(int[] arr) {
    int n = arr.length;
    long[] freq = new long[n + 2];

    int i = 0;
    while (i < n) {
        if (arr[i] == 1) {
            int j = i;
            while (j < n && arr[j] == 1) j++;
            freq[j - i]++;
            i = j;
        } else {
            i++;
        }
    }

    long[] suffixCount = new long[n + 2];
    long[] suffixSum = new long[n + 2];
    for (int length = n; length >= 1; length--) {
        suffixCount[length] = suffixCount[length + 1] + freq[length];
        suffixSum[length] = suffixSum[length + 1] + freq[length] * length;
    }

    long[] windows = new long[n + 1];
    for (int width = 1; width <= n; width++) {
        windows[width] = suffixSum[width] - (long) (width - 1) * suffixCount[width];
    }
    return windows;
}

static long solve(int[] a, int[] b, long k) {
    int n = a.length, m = b.length;
    long[] windowsA = windowCounts(a);
    long[] windowsB = windowCounts(b);

    long total = 0;
    for (long d = 1; d * d <= k; d++) {
        if (k % d == 0) {
            long w = d, h = k / d;
            if (w <= n && h <= m) total += windowsA[(int) w] * windowsB[(int) h];
            if (w != h && h <= n && w <= m) total += windowsA[(int) h] * windowsB[(int) w];
        }
    }
    return total;
}
```

**cpp**

```cpp
vector<long long> windowCounts(vector<int>& arr) {
    int n = arr.size();
    vector<long long> freq(n + 2, 0);

    int i = 0;
    while (i < n) {
        if (arr[i] == 1) {
            int j = i;
            while (j < n && arr[j] == 1) j++;
            freq[j - i]++;
            i = j;
        } else {
            i++;
        }
    }

    vector<long long> suffixCount(n + 2, 0), suffixSum(n + 2, 0);
    for (int length = n; length >= 1; length--) {
        suffixCount[length] = suffixCount[length + 1] + freq[length];
        suffixSum[length] = suffixSum[length + 1] + freq[length] * length;
    }

    vector<long long> windows(n + 1, 0);
    for (int width = 1; width <= n; width++) {
        windows[width] = suffixSum[width] - (long long)(width - 1) * suffixCount[width];
    }
    return windows;
}

long long solve(vector<int>& a, vector<int>& b, long long k) {
    int n = a.size(), m = b.size();
    auto windowsA = windowCounts(a);
    auto windowsB = windowCounts(b);

    long long total = 0;
    for (long long d = 1; d * d <= k; d++) {
        if (k % d == 0) {
            long long w = d, h = k / d;
            if (w <= n && h <= m) total += windowsA[w] * windowsB[h];
            if (w != h && h <= n && w <= m) total += windowsA[h] * windowsB[w];
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since tallying window counts for both arrays already takes only linear time each, and combining results only ever needs to check divisor pairs of the target area, whose count grows proportionally to the square root of the area, this approach already runs close to optimal, dominated only by the unavoidable cost of scanning both arrays once.

> **Why There Is Only One Real Rule Here**
> 
> Every entry in both arrays must be examined at least once to identify runs of 1s, so no approach can skip this initial scanning step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build grid, check every rectangle) | O(row length times column length, times rectangle enumeration cost) | O(row length times column length) | Correct only on tiny inputs, hopelessly slow and memory heavy otherwise. |
| Separate window tallies, combined by divisor pairs | O(row length plus column length plus square root of the target area) | O(row length plus column length) | The expected and correct approach, exploiting the independence of width and height. |

---

## Key Takeaways

The core idea is that a rectangle's width and height in this product structured grid can always be counted completely independently, using runs of 1s in each source array separately, and combined only through the small set of divisor pairs of the target area.

### Common Mistakes

- Building the full 2 dimensional grid directly instead of recognizing the width and height can be tallied separately.
- Recomputing each width's window count from scratch instead of using a suffix sum technique over run lengths.
- Forgetting to also check the swapped divisor pair, since a width and height are not interchangeable between the 2 different arrays.
- Not handling the case where a divisor exceeds the corresponding array's length, which should simply contribute 0 rather than cause an error.

### Edge Cases

| Case | Detail |
|---|---|
| Either array entirely 0s | Correctly results in a count of 0, since no all ones rectangle can ever exist. |
| The target area larger than the product of both array lengths | Correctly results in a count of 0, since no rectangle that large can fit. |
| The target area exactly 1 | Correctly reduces to simply counting individual 1 entries in each array and multiplying their totals. |
| Both arrays entirely 1s | Correctly handled, since the window tally formulas still apply directly to 1 single large run. |

### Interview Tips

This problem rewards recognizing when a 2 dimensional counting problem decomposes cleanly into 2 independent 1 dimensional problems, joined only at the very end through a small combination step. Clearly explaining why a rectangle's rows and columns can be reasoned about completely separately in this product structured grid demonstrates a strong grasp of decomposing combined structure into independent parts.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the grid were not formed as a simple product of 2 arrays, think about why that would break the independence between rows and columns that this solution relies on.  
>   
> If they say what if you needed rectangles with area at most the target, rather than exactly equal, think about how summing the tallies across a range of divisor pairs would extend this same approach.  
>   
> If they say can you answer this for many different target areas efficiently, think about which parts of the computation, such as the window tallies themselves, could be reused across queries.

### Interview Follow up Questions

- How would this approach change if the grid were not formed as a simple product of a row array and a column array?
- How would you extend this approach to count rectangles with area at most a given target, rather than exactly equal?
- What would change if you needed to answer this question for many different target areas using the same 2 arrays?
- How would you adapt the window tally computation if runs could also include a small number of allowed zero entries?

### Pattern Connections

- Run length tallying with suffix sums, a recurring technique whenever windows within maximal runs need to be counted efficiently.
- Decomposing a 2 dimensional problem into independent 1 dimensional problems, a widely applicable strategy whenever a grid's structure factors cleanly along its 2 axes.
- Divisor pair enumeration, a common building block whenever a target product constrains which combinations of 2 quantities are relevant.

> **Complexity Summary**
> 
> The separate window tallies, combined by divisor pairs approach runs in O(row length plus column length plus square root of the target area) time, using O(row length plus column length) space.

---

## Final Summary

- Pattern: decomposing a 2 dimensional counting problem into 2 independent 1 dimensional tallies.
- Core Idea: a rectangle's width depends only on the row array's runs of 1s, and its height only on the column array's runs, combined only through divisor pairs of the target area.
- Time: O(row length plus column length plus square root of the target area), from 2 linear tallies and a small divisor search.
- Space: O(row length plus column length), for the tallied window counts.
- Most Important Observation: width and height in this product structured grid can be counted in complete isolation from each other.
- Interview Difficulty: intermediate, a clean introduction to decomposing combined structure into independent parts.
- One line memory trick: tally width windows and height windows separately, then combine only matching area pairs.

---

# Practice in the code editor

## Problem

You are given an array a of length n and an array b of length m, both consisting only of the integers 0 and 1.

Consider a matrix c of size n x m formed by the rule c_{i,j} = a_i * b_j, that is, a_i multiplied by b_j. Clearly c also consists only of zeroes and ones.

How many subrectangles of size (area) k consisting only of ones are there in c?

A subrectangle is the intersection of a consecutive segment of rows and a consecutive segment of columns. That is, for four integers x_1, x_2, y_1, y_2 with 1 <= x_1 <= x_2 <= n and 1 <= y_1 <= y_2 <= m, the subrectangle c[x_1 .. x_2][y_1 .. y_2] is the intersection of rows x_1, x_1 + 1, ..., x_2 and columns y_1, y_1 + 1, ..., y_2. Its size (area) is the number of cells in it, (x_2 - x_1 + 1) * (y_2 - y_1 + 1). Subrectangles at different positions are counted separately. The answer can exceed 32 bit integers.

Input format: the first line contains three integers n, m and k. The second line contains n integers a_1, a_2, ..., a_n. The third line contains m integers b_1, b_2, ..., b_m.

Output format: print a single integer, the number of subrectangles of area k consisting only of ones.

## Examples

**Example 1**

```
Input:  n = 3, m = 3, k = 2, a = [1,0,1], b = [1,1,1]
Output: 4
```

Rows 1 and 3 of c are all ones and row 2 is all zeros. A rectangle of area 2 must be 1 x 2 (two cells of one row; there are 2 per good row, 4 in total) or 2 x 1 (two consecutive rows, but rows 1 and 3 are not consecutive). So the answer is 4.
**Example 2**

```
Input:  n = 3, m = 5, k = 4, a = [1,1,1], b = [1,1,1,1,1]
Output: 14
```

The whole 3 x 5 matrix is ones. Rectangles of area 4 are 1 x 4 (3 * 2 = 6 of them), 2 x 2 (2 * 4 = 8 of them) and 4 x 1 (none, there are only 3 rows), so 6 + 8 = 14.
**Example 3**

```
Input:  n = 2, m = 2, k = 1, a = [1,1], b = [1,1]
Output: 4
```

Every one of the 4 cells is a rectangle of area 1 made of a one.

## Constraints

- `1 <= n, m <= 40000`
- `1 <= k <= n * m`
- `a_i is 0 or 1`
- `b_j is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

An all ones rectangle's width must come from a run of 1s in a, and its height from a run of 1s in b.

</details>

<details><summary>Hint 2</summary>

Tally, for every possible width, how many windows of that width fit within runs of 1s in a, and do the same for b.

</details>

<details><summary>Hint 3</summary>

Combine these tallies only for width and height pairs whose product equals k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    long long k;
    cin >> n >> m >> k;
    vector<int> a(n), b(m);
    for (auto &v : a) cin >> v;
    for (auto &v : b) cin >> v;

    // Write your solution here.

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
        long k = sc.nextLong();
        int[] a = new int[n], b = new int[m];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        for (int i = 0; i < m; i++) b[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);
const b = lines[2].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3 2
1 0 1
1 1 1
```

Expected output:

```
4
```

