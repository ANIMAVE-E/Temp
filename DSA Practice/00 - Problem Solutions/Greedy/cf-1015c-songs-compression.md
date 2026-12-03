# Songs Compression

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, sorting, arrays · Category: Greedy

> Find the minimum number of songs to compress so all songs fit within a fixed drive capacity, using a greedy exchange argument that prioritizes the largest individual savings first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1015c-songs-compression  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1015c-songs-compression

## Problem Statement

A number of songs, each with a known original size, need to be copied entirely onto a flash drive with a fixed total capacity. Any subset of songs can be compressed beforehand, each compression reducing that specific song's size to a known, smaller compressed size. Determine the minimum number of songs that need to be compressed so that the combined size of all songs fits within the drive's capacity, or report that this is impossible even if every song is compressed.

![Compressing as few songs as possible, choosing the ones with the biggest possible size reduction first, to fit every song within the flash drive's limited capacity.](../images/cf-1015c-songs-compression/1786358377751-56850129.png)

*Compressing as few songs as possible, choosing the ones with the biggest possible size reduction first, to fit every song within the flash drive's limited capacity.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of songs to compress so that the total size of all songs fits within a fixed capacity, or report impossibility. |
| Input | The number of songs, the drive capacity, and each song's original size and compressed size. |
| Output | The minimum number of songs that need to be compressed, or negative 1 if even compressing every song is not enough. |
| Constraints | Up to 100000 songs, with sizes and capacity bounded within a large range, requiring an efficient sorting based approach. |
| Requirements | Every song must ultimately be copied, either at its original size or its compressed size, and the combined total must not exceed the drive's capacity. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy exchange argument, always compressing the songs offering the largest individual size reduction first, since achieving the required total reduction using the fewest possible compressions directly means prioritizing the biggest individual savings. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Arrays |
| Interview Focus | Recognizing that minimizing the number of compressions needed to reach a required total size reduction is achieved by always selecting the songs with the largest individual savings first, provable through a straightforward exchange argument. |

---

## Understand the Problem

Every song, once compressed, saves a specific, individually fixed amount of space, equal to its original size minus its compressed size. The total amount of space that must be saved overall equals the combined original size of every song minus the drive's capacity, whenever that combined original size exceeds the capacity in the first place. Since only the count of compressed songs matters, not which specific songs, achieving the required total savings using as few compressions as possible means always choosing the songs whose individual savings are largest first.

> **A Simple Way to Picture This**
> 
> Picture every song's compression as offering a specific size reduction. To close the gap between the total original size and the drive's capacity using the fewest number of compressions, always grab the biggest available size reductions first.

---

## Understand with Examples

### Example: 4 songs with sizes 10 to 8, 7 to 4, 3 to 1, and 5 to 4, and a drive capacity of 21

The combined original size is 10 plus 7 plus 3 plus 5, equal to 25, exceeding the capacity of 21 by exactly 4. The individual savings from compressing each song are 2, 3, 2, and 1 respectively. Sorting these savings from largest to smallest gives 3, 2, 2, and 1. Compressing just the single largest saving of 3 is not enough, since 3 is less than the required 4. Adding the next largest saving of 2 brings the total achieved savings to 5, which is enough to cover the required 4, meaning exactly 2 compressions are needed.

![Sorting the individual savings from largest to smallest and greedily accumulating them until the required total savings is reached finds the minimum number of compressions needed.](../images/cf-1015c-songs-compression/1786358380859-2701591.png)

*Sorting the individual savings from largest to smallest and greedily accumulating them until the required total savings is reached finds the minimum number of compressions needed.*

### Example: the same 4 songs, but with a drive capacity of only 16

The combined original size remains 25, exceeding the capacity of 16 by 9. The total possible savings from compressing every single song is 2 plus 3 plus 2 plus 1, equal to only 8, which falls short of the required 9 even when every song is compressed. This means it is impossible to fit all the songs on the drive, regardless of how many songs are compressed.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total required savings is exactly the combined original size of every song minus the drive's capacity, whenever this difference is positive.  
>   
> Observation 2: each individual song offers a specific, fixed amount of savings if compressed, equal to its original size minus its compressed size.  
>   
> Observation 3: since only the count of compressions matters, achieving the required total savings using the fewest compressions means always selecting the largest individual savings first.  
>   
> Observation 4: sorting every song's individual savings from largest to smallest, then accumulating them in that order, directly reveals how many compressions are needed to reach or exceed the required total.  
>   
> Observation 5: if the total possible savings from compressing every single song still falls short of the required amount, the task is impossible regardless of how the songs are chosen.

![Sorting individual savings from largest to smallest and greedily accumulating them correctly finds the minimum number of compressions needed, or confirms impossibility.](../images/cf-1015c-songs-compression/1786358382821-921164692.png)

*Sorting individual savings from largest to smallest and greedily accumulating them correctly finds the minimum number of compressions needed, or confirms impossibility.*

This turns the problem into sorting a list of individual savings values and greedily accumulating the largest ones first until the required total is reached.

---

## Brute Force Solution

A brute force approach might try every possible subset of songs to compress, checking for each subset whether the resulting total size fits within the drive's capacity, and keeping track of the smallest subset size found among every valid subset.

### Step by step algorithm

- Generate every possible subset of songs that could be chosen for compression.
- For each generated subset, compute the resulting total size, using the compressed size for songs in the subset and the original size for every other song.
- Check whether this resulting total size fits within the drive's capacity.
- Among every subset that fits, keep track of the smallest subset size found.

![Trying every possible subset of songs to compress becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1015c-songs-compression/1786358385349-356920694.png)

*Trying every possible subset of songs to compress becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
from itertools import combinations

def brute_force(songs, m):
    n = len(songs)

    for k in range(n + 1):
        for subset in combinations(range(n), k):
            total = sum(songs[i][1] if i in subset else songs[i][0] for i in range(n))
            if total <= m:
                return k

    return -1
```

**java**

```java
static int bruteForce(int[][] songs, int m) {
    // Try every possible subset size, checking every combination
    // of songs to compress for that size.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(vector<pair<int,int>>& songs, int m) {
    // Try every possible subset size, checking every combination
    // of songs to compress for that size.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

### Why the code is written this way

- Every possible subset of songs is tried directly, guaranteeing the correct answer is eventually checked.
- The smallest subset size that produces a valid total size is returned as soon as it is found.
- This approach only works correctly on very small numbers of songs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible subsets of songs grows exponentially with the total number of songs, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 100000 songs.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of song count), from trying every possible subset.  
> Space: proportional to the subset being currently evaluated.

This motivates the greedy sorting based approach, which directly identifies the optimal subset without needing to explore every possible combination.

---

## Optimize the Solution

Compute the total original size and compare it against the drive's capacity. If it already fits, no compressions are needed. Otherwise, compute each song's individual savings, sort these savings from largest to smallest, and greedily accumulate them until the required total savings is reached, counting how many compressions were used.

- Compute the combined original size of every song, and compare it directly against the drive's capacity.
- If the combined original size already fits, report 0 compressions needed.
- Otherwise, compute the required total savings as the combined original size minus the capacity.
- Compute each song's individual savings, equal to its original size minus its compressed size, and sort these values from largest to smallest.
- Accumulate these sorted savings in order, counting how many are needed until the accumulated total reaches or exceeds the required savings.
- If the accumulated total from every song still falls short of the required savings, report that the task is impossible.

---

## Optimized Solution

### Dry run for the same 4 songs with a drive capacity of 21

The combined original size of 25 exceeds the capacity of 21, requiring a total savings of 4. The individual savings, sorted from largest to smallest, are 3, 2, 2, and 1. Accumulating the largest saving of 3 alone falls short of the required 4. Adding the next largest saving of 2 brings the accumulated total to 5, which meets the required 4, so exactly 2 compressions are reported as the answer, matching the expected result.

### Why This Works

Since only the count of compressed songs matters for the final answer, and each song offers a fixed, independent amount of savings if compressed, reaching the required total savings using the fewest possible compressions is achieved precisely by always selecting the largest available savings first. Any alternative selection using the same number of compressions but smaller individual savings could never exceed the total achieved by the greedy selection, and any selection using fewer compressions could not possibly reach the required total, since the greedy selection already uses the largest possible savings values available.

![Greedily accumulating the largest individual savings first, until the required total is reached, correctly finds the minimum number of compressions needed.](../images/cf-1015c-songs-compression/1786358389086-789263923.png)

*Greedily accumulating the largest individual savings first, until the required total is reached, correctly finds the minimum number of compressions needed.*

### Code walkthrough

**python**

```python
def solve(n, m, songs):
    total = sum(a for a, b in songs)
    if total <= m:
        return 0

    savings = sorted([a - b for a, b in songs], reverse=True)
    need = total - m
    accumulated = 0

    for i, s in enumerate(savings):
        accumulated += s
        if accumulated >= need:
            return i + 1

    return -1
```

**java**

```java
static int solve(int n, long m, long[][] songs) {
    long total = 0;
    for (long[] song : songs) total += song[0];
    if (total <= m) return 0;

    long[] savings = new long[n];
    for (int i = 0; i < n; i++) savings[i] = songs[i][0] - songs[i][1];
    Arrays.sort(savings);
    // reverse to descending order
    for (int i = 0, j = n - 1; i < j; i++, j--) {
        long tmp = savings[i]; savings[i] = savings[j]; savings[j] = tmp;
    }

    long need = total - m;
    long accumulated = 0;
    for (int i = 0; i < n; i++) {
        accumulated += savings[i];
        if (accumulated >= need) return i + 1;
    }

    return -1;
}
```

**cpp**

```cpp
int solve(int n, long long m, vector<pair<long long,long long>>& songs) {
    long long total = 0;
    for (auto& [a, b] : songs) total += a;
    if (total <= m) return 0;

    vector<long long> savings;
    for (auto& [a, b] : songs) savings.push_back(a - b);
    sort(savings.rbegin(), savings.rend());

    long long need = total - m;
    long long accumulated = 0;
    for (int i = 0; i < n; i++) {
        accumulated += savings[i];
        if (accumulated >= need) return i + 1;
    }

    return -1;
}
```

---

## Further Optimization (If Possible)

Since sorting the savings values dominates the overall running time, and the subsequent accumulation pass visits each song at most once, this approach is already close to the best possible given the need to consider savings values in a specific priority order.

> **Why There Is Only One Real Rule Here**
> 
> Since sorting is already required to correctly prioritize the largest savings first, and no additional passes are needed afterward, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of songs) | O(2 to the power of song count) | Proportional to subset size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy sort and accumulate largest savings | O(song count log of song count) | O(song count) for storing the savings values | The expected and correct approach, directly exploiting the exchange argument that larger savings should always be prioritized. |

---

## Key Takeaways

The core idea is that minimizing the number of compressions needed to reach a required total size reduction is achieved by always selecting the songs offering the largest individual savings first, provable through a straightforward exchange argument comparing any alternative selection against the greedy one.

### Common Mistakes

- Forgetting to first check whether the combined original size already fits within the capacity, unnecessarily performing compressions when none are needed.
- Sorting the individual savings in ascending order instead of descending order, leading to an incorrect, non minimal count.
- Forgetting to report impossibility when even the total savings from every song still falls short of the required amount.
- Using the wrong difference when computing an individual song's savings, confusing original size minus compressed size with the reverse.

### Edge Cases

| Case | Detail |
|---|---|
| The combined original size already fits within the capacity | Correctly results in 0 compressions needed. |
| The total savings from every song combined still falls short of the required amount | Correctly results in a report of impossibility. |
| A single song whose compression alone exactly meets the required savings | Correctly results in exactly 1 compression needed. |
| Every song offering an identical amount of savings | Correctly handled, since the sorted order does not affect the final count in this case. |

### Interview Tips

This problem rewards recognizing that only the count of compressions matters, not which specific songs are chosen, letting a simple exchange argument justify prioritizing the largest individual savings first. Clearly explaining why any alternative selection using the same number of compressions can never outperform the greedy selection demonstrates strong greedy proof skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if each song could be compressed to multiple different possible sizes instead of just 1, think about how the same greedy accumulation approach would need to consider the best available option per song rather than a single fixed savings value.  
>   
> If they say what if you also needed to output which specific songs to compress, not just the count, think about how the same sorted accumulation process already identifies the exact songs chosen along the way.  
>   
> If they say can you prove that the greedy exchange argument is valid here, think through comparing any alternative selection against the greedy one, showing that swapping a smaller chosen saving for a larger unchosen one never decreases the total achieved savings.

### Interview Follow up Questions

- How would this approach need to change if each song had multiple possible compression levels instead of just one?
- How would you adapt this approach to also output which specific songs should be compressed?
- Can you prove why always selecting the largest individual savings first is guaranteed to minimize the number of compressions needed?
- How would the approach change if compressing a song had an additional cost beyond just being counted?

### Pattern Connections

- Greedy exchange argument, a foundational technique for proving that prioritizing the largest individual gains first is optimal whenever only a count or total matters.
- Sort and greedily accumulate, a widely applicable pattern whenever a required total must be reached using the fewest possible contributing elements.
- Feasibility checking before optimization, a useful habit of first confirming a solution exists at all before searching for the minimal one.

> **Complexity Summary**
> 
> The greedy sort and accumulate approach runs in O(song count log of song count) time, dominated by sorting the individual savings values, using O(song count) additional space.

---

## Final Summary

- Pattern: greedy exchange argument, sorting and accumulating the largest individual savings first.
- Core Idea: minimizing the number of compressions needed to reach a required total savings is achieved by always choosing the largest individual savings first.
- Time: O(song count log of song count), dominated by sorting the savings values.
- Space: O(song count) for storing the individual savings values.
- Most Important Observation: only the count of compressions matters, never which specific songs are chosen, justifying the greedy priority on largest savings.
- Interview Difficulty: beginner, a clean introduction to the greedy exchange argument technique.
- One line memory trick: sort savings largest first, then keep adding until you have covered the required reduction.

---

# Practice in the code editor

## Problem

Ivan has n songs on his phone. The size of the i-th song is a_i bytes. Ivan also has a flash drive that can hold at most m bytes in total. Initially the flash drive is empty.

Ivan wants to copy all n songs to the flash drive. He can compress songs: if he compresses the i-th song, its size reduces from a_i to b_i bytes (b_i < a_i).

He can compress any subset of the songs (possibly empty, not necessarily contiguous) and copy all songs to the drive if the sum of their sizes is at most m.

Find the minimum number of songs Ivan needs to compress so that all songs fit on the drive, that is, the sum of their sizes is less than or equal to m. If it is impossible even when every song is compressed, report it.

Input format: The first line contains two integers n and m. Each of the next n lines contains two integers a_i and b_i, the size of the i-th song before and after compression.

Output format: Print -1 if it is impossible to fit all songs even after compressing all of them. Otherwise print the minimum number of songs to compress.

## Examples

**Example 1**

```
Input:  n = 4, m = 21, songs = [[10,8],[7,4],[3,1],[5,4]]
Output: 2
```

The total size is 25, so 4 bytes must be saved. Compressing the second song saves 3 bytes, which is not enough alone. Compressing the first and second songs gives 8 + 4 + 3 + 5 = 20 <= 21, so 2 songs suffice.
**Example 2**

```
Input:  n = 4, m = 16, songs = [[10,8],[7,4],[3,1],[5,4]]
Output: -1
```

Even with every song compressed the total is 8 + 4 + 1 + 4 = 17 > 16, so the answer is -1.

## Constraints

- `1 <= n <= 10^5`
- `1 <= m <= 10^9`
- `1 <= b_i < a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

First check if the total original size already fits.

</details>

<details><summary>Hint 2</summary>

Compute each song's savings (a_i - b_i) and sort descending.

</details>

<details><summary>Hint 3</summary>

Greedily accumulate the largest savings until the required reduction is covered.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long m;
    cin >> n >> m;
    vector<long long> a(n), b(n);
    for (int i = 0; i < n; i++) cin >> a[i] >> b[i];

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
        int n = sc.nextInt();
        long m = sc.nextLong();
        long[] a = new long[n];
        long[] b = new long[n];
        for (int i = 0; i < n; i++) {
            a[i] = sc.nextLong();
            b[i] = sc.nextLong();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    songs = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const songs = [];
for (let i = 1; i <= n; i++) {
  songs.push(lines[i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 21
10 8
7 4
3 1
5 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
4 16
10 8
7 4
3 1
5 4
```

Expected output:

```
-1
```

