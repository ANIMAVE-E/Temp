# Sushi for Two

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: binary-search, greedy, implementation · Category: Binary Search

> Find the longest segment that splits into two equal halves of different single-type sushi, using run-length grouping and an adjacent-pair comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1520b-sushi-for-two  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1520b-sushi-for-two

## Problem Statement

There are n pieces of sushi in a row, each either type 1, tuna, or type 2, eel. Arkady wants to buy a continuous segment of sushi where exactly half of the segment is one type and the other half is the other type, with no mixing inside either half, meaning the first half must be entirely one type and the second half entirely the other type. Find the length of the longest such segment.

![A valid segment splits cleanly into two equal halves, each made of only one type of sushi.](../images/cf-1520b-sushi-for-two/1786229987595-549695970.png)

*A valid segment splits cleanly into two equal halves, each made of only one type of sushi.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest continuous segment that splits into two equal halves, each made entirely of one sushi type, with the two halves being different types. |
| Input | An integer n, then n integers, each 1 or 2, describing the sushi types from left to right. |
| Output | One integer, the length of the longest valid segment. |
| Constraints | n is between 2 and 100000. At least one sushi of each type is guaranteed to exist. |
| Requirements | The segment must be continuous. Both halves must be equal in length, and each half must contain only one type, with the two halves being different types from each other. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Run-length grouping with an adjacent-pair comparison. |
| Difficulty | Beginner |
| Tags | Binary Search, Greedy, Implementation |
| Interview Focus | Recognizing that a valid segment is always built from exactly two neighboring runs of same-type sushi, which turns the search into a single pass comparing consecutive run lengths. |

---

## Understand the Problem

Since each half of a valid segment must be entirely one type, and the two halves must differ, a valid segment always sits exactly at the boundary between two neighboring stretches of same-type sushi. The segment can never reach further than the current stretch on either side, since going further would pull in sushi of the wrong type for that half.

> **A Simple Way to Picture This**
> 
> Picture the row of sushi already grouped into consecutive blocks of the same type, like a striped pattern. A valid purchase always straddles exactly one boundary between two neighboring blocks, taking some sushi from the block on the left and an equal amount from the block on the right, using as much as the smaller of the two blocks allows.

---

## Understand with Examples

### Example: 2 2 2 1 1 2 2

Grouping into blocks gives a block of three 2s, then a block of two 1s, then a block of two 2s. At the boundary between the first two blocks, the smaller block has size 2, allowing a segment of length 4. At the boundary between the last two blocks, the smaller block also has size 2, again allowing length 4. The best is 4.

![Grouping the sushi into blocks of the same type reveals exactly where a valid segment can sit.](../images/cf-1520b-sushi-for-two/1786229989842-347175853.png)

*Grouping the sushi into blocks of the same type reveals exactly where a valid segment can sit.*

### Example: 1 2 1 2 1 2

Every block here has size 1, since the types alternate constantly. Every boundary between neighboring blocks allows a segment of length 2, and no boundary can do better, since neither neighboring block ever exceeds size 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A valid segment is fully determined by choosing one boundary between two neighboring same-type blocks, since crossing more than one boundary would mix in a third type or reintroduce the first type.  
>   
> Observation 2: At a chosen boundary, the segment can use at most as many sushi from each side as that side's block actually has.  
>   
> Observation 3: To keep both halves equal in length, the segment length at a boundary is twice the smaller of the two neighboring block sizes.  
>   
> Observation 4: Checking every neighboring pair of blocks once, and keeping the largest resulting length, covers every possible valid segment.

![Every boundary between two neighboring blocks contributes twice the smaller block size as a candidate length.](../images/cf-1520b-sushi-for-two/1786229991639-978078722.png)

*Every boundary between two neighboring blocks contributes twice the smaller block size as a candidate length.*

This means the whole problem reduces to grouping the sushi into blocks once, then comparing every pair of neighboring block sizes in a single pass.

---

## Brute Force Solution

A more direct but slower way to solve this is to check every possible segment directly, splitting it into two halves and verifying that each half is made of only one type and that the two halves differ.

### Step by step algorithm

- Try every possible starting position and every possible even length for a segment.
- Split the candidate segment into its first half and second half.
- Check that the first half is entirely one type, the second half is entirely the other type, and the two types differ.
- Track the longest length among every segment that passes this check.

![Every possible segment is checked directly by splitting it into two halves and verifying each one is a single type.](../images/cf-1520b-sushi-for-two/1786229993258-553999301.png)

*Every possible segment is checked directly by splitting it into two halves and verifying each one is a single type.*

**python**

```python
def main():
    n = int(input())
    t = list(map(int, input().split()))
    best = 0
    for i in range(n):
        for length in range(2, n - i + 1, 2):
            half = length // 2
            left = t[i:i + half]
            right = t[i + half:i + length]
            if len(set(left)) == 1 and len(set(right)) == 1 and left[0] != right[0]:
                best = max(best, length)
    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        StringTokenizer st = new StringTokenizer(sc.nextLine());
        int[] t = new int[n];
        for (int i = 0; i < n; i++) t[i] = Integer.parseInt(st.nextToken());
        int best = 0;
        for (int i = 0; i < n; i++) {
            for (int length = 2; i + length <= n; length += 2) {
                int half = length / 2;
                boolean ok = true;
                for (int k = 1; k < half && ok; k++) if (t[i + k] != t[i]) ok = false;
                for (int k = 1; k < half && ok; k++) if (t[i + half + k] != t[i + half]) ok = false;
                if (ok && t[i] != t[i + half]) best = Math.max(best, length);
            }
        }
        System.out.println(best);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> t(n);
    for (auto &x : t) cin >> x;
    int best = 0;
    for (int i = 0; i < n; i++) {
        for (int length = 2; i + length <= n; length += 2) {
            int half = length / 2;
            bool ok = true;
            for (int k = 1; k < half && ok; k++) if (t[i + k] != t[i]) ok = false;
            for (int k = 1; k < half && ok; k++) if (t[i + half + k] != t[i + half]) ok = false;
            if (ok && t[i] != t[i + half]) best = max(best, length);
        }
    }
    cout << best << "\n";
    return 0;
}
```

### Why the code is written this way

- Every starting position and every even length is tried directly, so no valid segment can be missed.
- Each half is checked explicitly against the exact rule, entirely one type, with the two halves differing.
- The longest length among every valid segment found is tracked and reported at the end.

---

## Analyze the Brute Force

This method is correct, since it checks the exact validity condition against every possible segment directly.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, since there are O(n squared) segments and checking each one costs O(n).  
> Space: O(1) extra beyond the input array.

With n up to 100000, this cubic approach is far too slow. It also repeats a huge amount of work re-checking sushi that clearly belong to the same block over and over.

---

## Optimize the Solution

Instead of checking arbitrary segments, group the sushi into blocks of consecutive same-type sushi first. Every valid segment sits at exactly one boundary between two neighboring blocks, so only those boundaries ever need to be checked.

- Scan the array once, splitting it into blocks of consecutive equal values, and record each block's length.
- Walk through the list of block lengths, and for every pair of neighboring blocks, compute twice the smaller of the two lengths.
- Track the largest value found across every neighboring pair.
- Report that largest value as the answer.

---

## Optimized Solution

### Dry run for 2 2 1 1 1 2 2 2 2

Grouping gives blocks of sizes 2, 3, and 4, for types 2, 1, and 2 respectively. The first neighboring pair, sizes 2 and 3, gives twice the smaller, which is 4. The second neighboring pair, sizes 3 and 4, gives twice the smaller, which is 6. The larger of these is 6, matching the known best answer.

### Why This Works

Since a valid segment can never include sushi of a third type, and it must be perfectly balanced between exactly two types, it can only ever occupy part of one block plus part of the very next block. Using as much of each neighboring block as the smaller one allows always gives the longest possible balanced segment at that particular boundary, and checking every boundary once is guaranteed to find the true overall best.

![Comparing every pair of neighboring block sizes directly replaces checking every possible segment.](../images/cf-1520b-sushi-for-two/1786229994812-944404370.png)

*Comparing every pair of neighboring block sizes directly replaces checking every possible segment.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    t = list(map(int, input().split()))
    runs = []
    i = 0
    while i < n:
        j = i
        while j < n and t[j] == t[i]:
            j += 1
        runs.append(j - i)
        i = j
    best = 0
    for k in range(len(runs) - 1):
        best = max(best, 2 * min(runs[k], runs[k + 1]))
    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        StringTokenizer st = new StringTokenizer(sc.nextLine());
        int[] t = new int[n];
        for (int i = 0; i < n; i++) t[i] = Integer.parseInt(st.nextToken());
        List<Integer> runs = new ArrayList<>();
        int i = 0;
        while (i < n) {
            int j = i;
            while (j < n && t[j] == t[i]) j++;
            runs.add(j - i);
            i = j;
        }
        int best = 0;
        for (int k = 0; k + 1 < runs.size(); k++) {
            best = Math.max(best, 2 * Math.min(runs.get(k), runs.get(k + 1)));
        }
        System.out.println(best);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> t(n);
    for (auto &x : t) cin >> x;
    vector<int> runs;
    int i = 0;
    while (i < n) {
        int j = i;
        while (j < n && t[j] == t[i]) j++;
        runs.push_back(j - i);
        i = j;
    }
    int best = 0;
    for (int k = 0; k + 1 < (int)runs.size(); k++) {
        best = max(best, 2 * min(runs[k], runs[k + 1]));
    }
    cout << best << "\n";
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized method already scans the array exactly once to build the blocks, and then scans the block list once more, so it already runs in linear time. There is no algorithm work left to remove, since every sushi must be looked at at least once.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem reduces to one comparison per boundary between neighboring blocks. There is nothing to combine or simplify further, the single pass over blocks is already the simplest correct method.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every segment) | O(n cubed) | O(1) extra | Correct, but far too slow for n up to 100000. |
| Optimized (adjacent block comparison) | O(n) | O(n) for the block list | The expected answer, one pass to build blocks, one pass to compare them. |

---

## Key Takeaways

The core idea is that a segment balanced between exactly two types can only ever straddle one boundary between two neighboring same-type blocks, which turns a search over all segments into a single pass comparing consecutive block sizes.

### Common Mistakes

- Trying to check segments directly instead of first grouping the array into blocks, leading to a much slower and more complicated solution.
- Forgetting to take twice the smaller block size, and instead using the smaller block size alone or the larger one.
- Only checking a single boundary instead of every neighboring pair of blocks across the whole array.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only two blocks total | Only one boundary exists, and the answer is twice the smaller of the two block sizes. |
| Strictly alternating types, like 1 2 1 2 | Every block has size 1, giving an answer of exactly 2. |
| One very large block next to many small blocks | The large block never limits the answer, since the smaller neighboring block always determines the boundary's contribution. |
| Types appear in wildly uneven amounts overall | The answer still only depends on the best neighboring pair of blocks, not on the overall counts. |

### Interview Tips

This problem rewards noticing that the two-half constraint pins any valid answer to a single boundary between neighboring blocks. Explaining why a segment can never span more than two blocks, since a third block would introduce mixing or reintroduce an earlier type, shows a clear understanding of the structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were three sushi types instead of two, think about whether the same block boundary idea could still apply, or whether the problem becomes fundamentally different.  
>   
> If they say what if the two halves did not need to be equal in length, think about how the optimization would need to change, since taking the smaller block size would no longer be forced.  
>   
> If they say can you answer many queries about different subarrays efficiently, think about precomputing block boundaries once and answering each query with a quick lookup.

### Interview Follow up Questions

- How would the approach change if there were three or more sushi types instead of two?
- What if the two halves of the segment were not required to be equal in length?
- How would you answer many queries asking for the best segment within different subarrays of the original array?
- Can you report the actual starting and ending positions of the best segment, not just its length?

### Pattern Connections

- Run-length encoding, the same grouping technique used whenever consecutive identical elements need to be treated as a single unit.
- Sliding boundary problems, where the answer is always anchored at a transition point rather than spread across the whole array.
- Any problem where checking only adjacent groups, rather than all possible groupings, is enough to find the true optimum.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space for the block list, a single pass to build blocks and a single pass to compare neighboring ones.

---

## Final Summary

- Pattern: run-length grouping with an adjacent-pair comparison.
- Core Idea: a valid segment always straddles exactly one boundary between two neighboring same-type blocks, using twice the smaller block's size.
- Time: O(n) for the optimized method. O(n cubed) for the brute force segment check.
- Space: O(n) for the block list in the optimized method, O(1) extra for the brute force method.
- Most Important Observation: only neighboring block pairs ever matter, never blocks separated by another block in between.
- Interview Difficulty: easy, a clean example of recognizing that a constraint pins the answer to a small, easily enumerable set of candidates.
- One line memory trick: group into blocks, then take twice the smaller of every neighboring pair.

---

# Practice in the code editor

## Problem

Arkady invited Anna for a dinner to a sushi restaurant. The restaurant is a bit unusual: it offers n pieces of sushi aligned in a row, and a customer has to choose a continuous subsegment of these sushi to buy.

The pieces of sushi are of two types: either with tuna or with eel. Let the type of the i-th sushi from the left be t_i, where t_i = 1 means it is with tuna and t_i = 2 means it is with eel.

Arkady does not like tuna, Anna does not like eel. Arkady wants to choose a continuous subsegment of sushi that has an equal number of sushi of each type, and in which each half has sushi of only one type. For example, the subsegment [2, 2, 2, 1, 1, 1] is valid, but the subsegment [1, 2, 1, 2, 1, 2] is not, because both halves contain both types of sushi.

Find the length of the longest continuous subsegment of sushi Arkady can buy. It is guaranteed that at least one piece of each type exists, so a valid subsegment always exists.

Input format: The first line contains an integer n, the number of pieces of sushi. The second line contains n integers t_1, t_2, ..., t_n, each 1 or 2.

Output format: Print one integer, the maximum length of a valid continuous subsegment.

## Examples

**Example 1**

```
Input:  n = 7, t = [2,2,2,1,1,2,2]
Output: 4
```

The segments [2,2,1,1] and [1,1,2,2] are valid and have length 4. No valid segment is longer, because the block of 1s has only 2 pieces.
**Example 2**

```
Input:  n = 6, t = [1,2,1,2,1,2]
Output: 2
```

The types alternate, so every block has length 1 and the best segments are pairs like [1,2]. The answer is 2.
**Example 3**

```
Input:  n = 9, t = [2,2,1,1,1,2,2,2,2]
Output: 6
```

The segment [1,1,1,2,2,2] has three tuna pieces followed by three eel pieces, so its length 6 is the answer.

## Constraints

- `2 <= n <= 10^5`
- `t_i is 1 or 2`
- `There is at least one piece of each type`

## Hints

<details><summary>Hint 1</summary>

Group the array into blocks of consecutive equal values first.

</details>

<details><summary>Hint 2</summary>

A valid segment can only straddle one boundary between two neighboring blocks.

</details>

<details><summary>Hint 3</summary>

At each boundary, the best possible segment length is twice the smaller of the two neighboring block sizes.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> t(n);
    for (auto &x : t) cin >> x;

    // Write your solution here.
    // Group into blocks, then compare every neighboring pair of block sizes.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        StringTokenizer st = new StringTokenizer(sc.nextLine());
        int[] t = new int[n];
        for (int i = 0; i < n; i++) t[i] = Integer.parseInt(st.nextToken());

        // Write your solution here.
        // Group into blocks, then compare every neighboring pair of block sizes.
    }
}

```

**python**

```python
def main():
    n = int(input())
    t = list(map(int, input().split()))

    # Write your solution here.
    # Group into blocks, then compare every neighboring pair of block sizes.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const t = lines[1].split(' ').map(Number);

// Write your solution here.
// Group into blocks, then compare every neighboring pair of block sizes.

```

## Sample test cases

**Test 1**

Input:

```
7
2 2 2 1 1 2 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
6
1 2 1 2 1 2
```

Expected output:

```
2
```
**Test 3**

Input:

```
9
2 2 1 1 1 2 2 2 2
```

Expected output:

```
6
```

