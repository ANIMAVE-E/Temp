# Maximum Length of Repeated Subarray

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: re-extending from every pair of starting positions versus a single-pass 2D DP table with an extend-or-reset recurrence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-length-of-repeated-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-length-of-repeated-subarray

## 1. Problem Statement

Given two integer arrays **nums1** and **nums2**, return the maximum length of a subarray that appears (as a contiguous, matching stretch) in both arrays.

![](../images/maximum-length-of-repeated-subarray/1785010671702-820254189.png)

*Build a 2D table where each cell extends a diagonal matching streak*

| Aspect | Detail |
|---|---|
| Input | Two integer arrays nums1 and nums2 |
| Output | The length of the longest contiguous subarray that appears identically in both nums1 and nums2 |
| Goal | Find this without re-checking every possible pair of starting positions and re-extending from scratch |
| Constraints | 1 <= nums1.length, nums2.length <= 1000; 0 <= nums1[i], nums2[i] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST matching contiguous stretch across TWO arrays | A 2D table where each cell represents "matching streak ending at this pair of positions" |
| A streak either extends from the previous pair of positions, or resets completely on a mismatch | The exact same "extend or reset" recurrence as Kadane's Algorithm and Longest Continuous Increasing Subsequence, just applied diagonally across two arrays |
| Every cell only depends on the single diagonal cell before it | A straightforward O(n*m) fill of the table, one cell at a time |

---

## 3. Understand the Problem

Given two integer arrays nums1 and nums2, find the length of the longest contiguous subarray that appears identically (same values, in the same order) in both arrays.

> **Analogy: Finding the Longest Shared Stretch Between Two Playlists**
> 
> Like comparing two music playlists, song by song, and looking for the longest run of consecutive songs that appears identically in both, no matter where in each playlist that run starts. Every time a song from one playlist matches the corresponding song from the other, the current shared streak grows by one; the moment they don't match, that particular streak ends completely and a new one must start elsewhere.

![](../images/maximum-length-of-repeated-subarray/1785010673589-509803516.png)

*A match extends the diagonal streak by one; a mismatch resets that cell to 0*

---

## 4. Understand with Examples

### Example: nums1 = [1,2,3,2,1], nums2 = [3,2,1,4,7]

| Step | Result | Why |
|---|---|---|
| The subarray [3,2,1] appears in nums1 (indices 2-4, reading "3,2,1") and in nums2 (indices 0-2) | Matching length: 3 | Both arrays share this exact 3-element contiguous stretch |
| Answer | 3 | No longer matching contiguous stretch exists between the two arrays |

### Example: nums1 = [0,0,0,0,0], nums2 = [0,0,0,0,0]

| Step | Result | Why |
|---|---|---|
| Both arrays are identical, so the entire array matches | Matching length: 5 | Every position in both arrays holds the same value, 0 |
| Answer | 5 | The full arrays match end to end |

---

## 5. How Should We Think?

Before checking every pair of starting positions and extending forward from scratch, notice this is structurally the same "extend or reset" recurrence seen in Kadane's Algorithm, just applied to a 2D grid of position PAIRS instead of a single array.

> 💡 **Building the Intuition**
> 
> Observation 1: Define dp[i][j] as the length of the matching streak ending exactly at nums1[i-1] and nums2[j-1] (using 1-indexed table positions to cleanly represent an empty prefix as 0).  
>   
> Observation 2: If nums1[i-1] equals nums2[j-1], this position extends whatever streak existed ending at the previous pair of positions, nums1[i-2] and nums2[j-2]: dp[i][j] = dp[i-1][j-1] + 1.  
>   
> Observation 3: If they don't match, no streak can possibly end here; dp[i][j] = 0, exactly like Kadane's "reset to a fresh streak" when the extending condition fails.  
>   
> Observation 4: The overall answer is simply the maximum value found anywhere in the entire dp table, since the longest matching subarray could end at any pair of positions.  
>   
> Recognizing that this recurrence only ever depends on the single diagonal cell before it (never on rows or columns as a whole) is what makes a straightforward, single-pass table fill sufficient.

This is a direct 2D generalization of the Kadane's Algorithm "extend or reset" recurrence, applied along the diagonal of a 2D table indexed by positions in both arrays simultaneously.

---

## 6. Brute Force Solution

For every possible pair of starting positions (one in each array), extend forward while both arrays keep matching, directly.

### Step by step algorithm

- For every possible starting position in nums1, paired with every possible starting position in nums2, extend forward as long as both arrays' elements keep matching.
- Track the length of the longest such matching extension found across every pair of starting positions.

**python**

```python
def find_length(nums1, nums2):
    n, m = len(nums1), len(nums2)
    best = 0
    for i in range(n):
        for j in range(m):
            length = 0
            while i + length < n and j + length < m and nums1[i + length] == nums2[j + length]:
                length += 1                                                 # extend while both arrays keep matching from this pair of starts
            best = max(best, length)
    return best


if __name__ == "__main__":
    print(find_length([1, 2, 3, 2, 1], [3, 2, 1, 4, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int findLength(int[] nums1, int[] nums2) {
        int n = nums1.length, m = nums2.length;
        int best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                int length = 0;
                while (i + length < n && j + length < m && nums1[i + length] == nums2[j + length]) {
                    length++;                                                     // extend while both arrays keep matching from this pair of starts
                }
                best = Math.max(best, length);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findLength(new int[]{1, 2, 3, 2, 1}, new int[]{3, 2, 1, 4, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLength(vector<int>& nums1, vector<int>& nums2) {
    int n = (int)nums1.size(), m = (int)nums2.size();
    int best = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            int length = 0;
            while (i + length < n && j + length < m && nums1[i + length] == nums2[j + length]) {
                length++;                                                       // extend while both arrays keep matching from this pair of starts
            }
            best = max(best, length);
        }
    }
    return best;
}

int main() {
    vector<int> nums1 = {1, 2, 3, 2, 1};
    vector<int> nums2 = {3, 2, 1, 4, 7};
    cout << findLength(nums1, nums2) << endl;
    return 0;
}
```

### Why the code is written this way

- Every pair of starting positions is tried explicitly, since this brute force does not yet share work between overlapping matches.
- The inner while loop extends as long as BOTH array bounds are respected AND the elements match, stopping the moment either condition fails.
- best only ever increases, tracking the single longest matching stretch found across every starting pair.

---

## 7. Analyze the Brute Force

Every possible pair of starting positions is checked directly, extending forward while matching, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * m * min(n, m)) in the worst case, since each of the n*m starting pairs can extend up to min(n, m) positions.  
> **Space:** O(1) extra.

**Limitation:** re-extending from scratch for every pair of starting positions ignores that the matching streak ending at any pair of positions depends only on the streak ending at the single diagonal pair right before it, exactly like Kadane's Algorithm.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force re-extends from scratch for every pair of starting positions. Instead, build a 2D table where dp[i][j] represents the matching streak length ending exactly at nums1[i-1] and nums2[j-1]. Fill it in a single pass: on a match, extend from the diagonal predecessor (dp[i-1][j-1] + 1); on a mismatch, the streak resets to 0. Track the maximum value seen anywhere in the table as the final answer.

Build an (n+1) by (m+1) table, initialized to 0. For each cell (i, j) from 1 to n and 1 to m, if nums1[i-1] equals nums2[j-1], set dp[i][j] = dp[i-1][j-1] + 1 and update the running maximum; otherwise leave dp[i][j] at 0.

---

## 9. Optimized Solution

Fill a 2D table where each cell extends the diagonal predecessor on a match, or resets to 0 on a mismatch.

### Dry run for nums1 = [1,2,3,2,1], nums2 = [3,2,1,4,7]

| dp[i][j] | j=0 | j=1 (3) | j=2 (2) | j=3 (1) | j=4 (4) | j=5 (7) |
|---|---|---|---|---|---|---|
| i=0 | 0 | 0 | 0 | 0 | 0 | 0 |
| i=1 (1) | 0 | 0 | 0 | 1 | 0 | 0 |
| i=2 (2) | 0 | 0 | 1 | 0 | 0 | 0 |
| i=3 (3) | 0 | 1 | 0 | 0 | 0 | 0 |
| i=4 (2) | 0 | 0 | 2 | 0 | 0 | 0 |
| i=5 (1) | 0 | 0 | 0 | 3 | 0 | 0 |

> **Reading the table**
> 
> Row i, column j hold the matching streak ending at nums1[i-1] and nums2[j-1] (labels show which array value that index corresponds to). The highest value, 3, appears at row i=5, column j=3, built up along the diagonal through (i=3,j=1) -> (i=4,j=2) -> (i=5,j=3), confirming the matching subarray [3,2,1] of length 3.

**python**

```python
def find_length(nums1, nums2):
    n, m = len(nums1), len(nums2)
    dp = [[0] * (m + 1) for _ in range(n + 1)]                             # dp[i][j] = length of the matching streak ending at nums1[i-1], nums2[j-1]
    best = 0
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            if nums1[i - 1] == nums2[j - 1]:
                dp[i][j] = dp[i - 1][j - 1] + 1                            # extend the diagonal streak from the previous pair of positions
                best = max(best, dp[i][j])
            # else dp[i][j] stays 0: a mismatch breaks the streak completely
    return best


if __name__ == "__main__":
    print(find_length([1, 2, 3, 2, 1], [3, 2, 1, 4, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int findLength(int[] nums1, int[] nums2) {
        int n = nums1.length, m = nums2.length;
        int[][] dp = new int[n + 1][m + 1];                                       // dp[i][j] = length of the matching streak ending at nums1[i-1], nums2[j-1]
        int best = 0;
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= m; j++) {
                if (nums1[i - 1] == nums2[j - 1]) {
                    dp[i][j] = dp[i - 1][j - 1] + 1;                                // extend the diagonal streak from the previous pair of positions
                    best = Math.max(best, dp[i][j]);
                }
                // else dp[i][j] stays 0 (default): a mismatch breaks the streak completely
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findLength(new int[]{1, 2, 3, 2, 1}, new int[]{3, 2, 1, 4, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLength(vector<int>& nums1, vector<int>& nums2) {
    int n = (int)nums1.size(), m = (int)nums2.size();
    vector<vector<int>> dp(n + 1, vector<int>(m + 1, 0));                        // dp[i][j] = length of the matching streak ending at nums1[i-1], nums2[j-1]
    int best = 0;
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= m; j++) {
            if (nums1[i - 1] == nums2[j - 1]) {
                dp[i][j] = dp[i - 1][j - 1] + 1;                                  // extend the diagonal streak from the previous pair of positions
                best = max(best, dp[i][j]);
            }
            // else dp[i][j] stays 0 (default): a mismatch breaks the streak completely
        }
    }
    return best;
}

int main() {
    vector<int> nums1 = {1, 2, 3, 2, 1};
    vector<int> nums2 = {3, 2, 1, 4, 7};
    cout << findLength(nums1, nums2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * m), a single pass filling every cell of the table exactly once.  
> **Space:** O(n * m) for the table (reducible to O(min(n, m)) using a rolling 1D array, since each row only depends on the row directly above it).

### Why This Works

dp[i][j] correctly represents the length of the matching streak ending exactly at that pair of positions, because a match there can only ever extend whatever streak existed at the single preceding diagonal pair of positions (one step back in both arrays simultaneously); any mismatch immediately and completely breaks the streak, since a subarray match must be perfectly contiguous in both arrays. Scanning the entire table for its maximum value covers every possible ending position for the true answer.

| Case | What happens |
|---|---|
| nums1[i-1] == nums2[j-1] | Extend the diagonal streak: dp[i][j] = dp[i-1][j-1] + 1 |
| nums1[i-1] != nums2[j-1] | The streak resets completely: dp[i][j] = 0 |

### Code walkthrough

- The table is sized (n+1) by (m+1) so that row 0 and column 0 naturally represent an empty prefix, always holding 0.
- best is updated inline whenever a match extends a streak, avoiding a separate final scan over the whole table.
- The rolling-array space optimization (not shown here for clarity) is possible because dp[i][j] only ever reads from row i-1, never from any earlier row.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extend from every pair of starts) | O(n * m * min(n, m)) | O(1) extra | Each starting pair independently re-extends, discarding shared work |
| Optimized (2D DP table, extend-or-reset) | O(n * m) | O(n * m) | Each cell is filled exactly once, using only its diagonal predecessor |

---

## 11. Key Takeaways

This problem is the direct 2D generalization of Kadane's "extend or reset" recurrence: instead of tracking one running streak over a single array, a 2D table tracks a streak over every possible pair of positions across two arrays.

### Common mistakes

- Re-extending from scratch for every pair of starting positions instead of recognizing the diagonal dependency that allows a single-pass table fill.
- Forgetting to track the maximum found across the WHOLE table, rather than assuming the answer must end at the bottom-right corner (it can end at any cell).
- Confusing this with the Longest Common SUBSEQUENCE problem, which allows non-contiguous matches and uses a different recurrence (max of dropping either sequence's current element, not just resetting to 0 on a mismatch).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums1 and nums2 share no common elements at all | The answer is 0, since every dp cell stays 0 |
| nums1 and nums2 are identical arrays | The answer equals the full length of either array |
| One array is much shorter than the other | The answer is naturally capped at the shorter array's length |

### Interview tips

- Explicitly connect this problem to Kadane's Algorithm's extend-or-reset recurrence, framing the 2D table as simply applying that same idea across position PAIRS instead of single positions, since this connection demonstrates strong pattern transfer.

> **If The Interviewer Says This, Think This**
> 
> "Longest matching CONTIGUOUS subarray between two arrays" points toward a 2D DP table with an extend-or-reset-to-zero recurrence along the diagonal, distinct from Longest Common Subsequence's non-contiguous matching.

### Interview Follow-up Questions

- How would you reduce the space usage? Since each row of the table only depends on the row directly above it, a rolling 1D array of size (m+1) suffices, reducing space to O(min(n, m)).
- How does this differ from Longest Common Subsequence? That problem allows matched elements to be non-contiguous (skipping over unmatched elements in either sequence), using max(dp[i-1][j], dp[i][j-1]) as an additional option; this problem requires perfect contiguity, so a mismatch always resets to exactly 0.
- Could this be solved with a rolling hash or binary search instead? Yes, binary searching on the answer length combined with rolling-hash-based substring comparison can achieve O((n+m) log(min(n,m))), though the DP approach is simpler to reason about and implement correctly.

### Pattern Connections

- A direct 2D generalization of the Kadane's Algorithm / Longest Continuous Increasing Subsequence "extend or reset" recurrence, applied diagonally across a table indexed by two arrays' positions simultaneously.

> **Complexity Summary**
> 
> Brute force: O(n * m * min(n, m)) time, O(1) space.  
> Optimized (2D DP table): O(n * m) time, O(n * m) space (reducible to O(min(n, m))).

---

## 12. Final Summary

- **Pattern:** 2D DP table with an extend-or-reset-to-zero recurrence along the diagonal
- **Core Idea:** dp[i][j] extends the diagonal predecessor by 1 on a match, or resets to 0 on a mismatch, exactly like Kadane's Algorithm applied to position pairs
- **Time:** O(n * m)
- **Space:** O(n * m), reducible to O(min(n, m))
- **Most Important Observation:** This is the 2D generalization of Kadane's "extend or reset" recurrence, just applied to matching pairs of positions across two arrays instead of a single running value
- **Interview Difficulty:** Medium
- **One-line memory trick:** dp[i][j] = dp[i-1][j-1] + 1 on a match, else 0; answer is the max over the whole table

---

# Practice in the code editor

## Problem

Given two integer arrays nums1 and nums2, return the maximum length of a subarray that appears in both arrays.

A subarray is a contiguous, non-empty part of an array. The common subarray may start at different positions in the two arrays, but its elements must match one by one in the same order. If the two arrays share no value at all, no common subarray exists and the answer is 0.

Input format: The first line contains two integers n and m, the lengths of nums1 and nums2. The second line contains the n integers of nums1. The third line contains the m integers of nums2.

Output format: Print a single integer, the maximum length of a common subarray.

## Examples

**Example 1**

```
Input:  nums1 = [1,2,3,2,1], nums2 = [3,2,1,4,7]
Output: 3
```

The repeated subarray with maximum length is [3,2,1]. It starts at index 2 in nums1 and at index 0 in nums2.
**Example 2**

```
Input:  nums1 = [0,0,0,0,0], nums2 = [0,0,0,0,0]
Output: 5
```

The two arrays are identical, so the repeated subarray with maximum length is [0,0,0,0,0].

## Constraints

- `1 <= nums1.length, nums2.length <= 1000`
- `0 <= nums1[i], nums2[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Define dp[i][j] as the length of the matching streak ending exactly at nums1[i-1] and nums2[j-1].

</details>

<details><summary>Hint 2</summary>

On a match, dp[i][j] extends the diagonal predecessor: dp[i-1][j-1] + 1. On a mismatch, dp[i][j] resets to 0, exactly like Kadane's Algorithm's extend-or-reset recurrence.

</details>

<details><summary>Hint 3</summary>

The answer is the maximum value found anywhere in the entire dp table, since the longest match could end at any pair of positions.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> nums1(n), nums2(m);
    for (int i = 0; i < n; i++) cin >> nums1[i];
    for (int i = 0; i < m; i++) cin >> nums2[i];

    // Write your solution here.
    // Print the maximum length of a contiguous subarray that appears in
    // both nums1 and nums2.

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
        int m = sc.nextInt();
        int[] nums1 = new int[n];
        int[] nums2 = new int[m];
        for (int i = 0; i < n; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < m; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum length of a contiguous subarray that appears in
        // both nums1 and nums2.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    nums1 = list(map(int, input().split()))
    nums2 = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum length of a contiguous subarray that appears in
    # both nums1 and nums2.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const nums1 = data[1].split(' ').map(Number);
const nums2 = data[2].split(' ').map(Number);

// Write your solution here.
// Print the maximum length of a contiguous subarray that appears in
// both nums1 and nums2.

```

## Sample test cases

**Test 1**

Input:

```
5 5
1 2 3 2 1
3 2 1 4 7
```

Expected output:

```
3
```
**Test 2**

Input:

```
5 5
0 0 0 0 0
0 0 0 0 0
```

Expected output:

```
5
```

