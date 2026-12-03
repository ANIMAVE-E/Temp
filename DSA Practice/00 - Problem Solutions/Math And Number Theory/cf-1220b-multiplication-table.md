# Multiplication Table

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, math, number-theory · Category: Math And Number Theory

> Reconstruct the original sequence from a multiplication table with its diagonal erased, using greedy direct reconstruction that isolates one sequence value through algebraic cancellation of three reference cells.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1220b-multiplication-table  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1220b-multiplication-table

## Problem Statement

A square table was built from a sequence of positive integers, where every off diagonal cell holds the product of the 2 corresponding sequence values, and every cell on the main diagonal holds 0. Given this table with its diagonal erased, reconstruct any valid original sequence of positive integers that could have produced it.

![Reconstructing the original sequence of positive integers from a multiplication table whose diagonal entries have been erased.](../images/cf-1220b-multiplication-table/1786369795268-738273468.png)

*Reconstructing the original sequence of positive integers from a multiplication table whose diagonal entries have been erased.*

| Field | Detail |
|---|---|
| Problem Summary | Reconstruct the original sequence of positive integers from a multiplication table where every off diagonal cell holds the product of 2 sequence values. |
| Input | The table size and the full multiplication table itself, with 0s on the main diagonal. |
| Output | Any valid original sequence of positive integers that could have produced the given table. |
| Constraints | The table size stays large enough to require an efficient direct reconstruction rather than search. |
| Requirements | Every off diagonal cell of the table must equal the product of the corresponding pair of sequence values, and a valid original sequence is guaranteed to exist. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy direct reconstruction using 3 reference cells, computing the 1st sequence value directly from a simple ratio involving 3 known table entries, then deriving every remaining value through a single division each. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that combining the products stored at 3 specific table positions, involving any 3 distinct indices, isolates the square of 1 particular sequence value through simple algebraic cancellation, after which every other sequence value follows directly from a single division. |

---

## Understand the Problem

Since every off diagonal table cell equals the product of 2 specific sequence values, looking at 3 such cells corresponding to any 3 distinct indices reveals a useful relationship, since multiplying 2 of these cells together and dividing by the 3rd cancels out 2 of the 3 involved sequence values, leaving exactly the square of the 3rd one. Taking the square root of this result directly recovers 1 specific sequence value, and every other value can then be recovered by simply dividing the corresponding table entry involving this now known value.

> **A Simple Way to Picture This**
> 
> Picture picking any 3 positions in the sequence. Multiplying 2 of their pairwise products together and dividing by the 3rd isolates the square of exactly 1 of them, and taking its square root reveals that value directly, unlocking every other value through simple division.

---

## Understand with Examples

### Example: a 5 element table with known relationships among the first 3 indices

Combining the cell at row 1 column 2, the cell at row 1 column 3, and the cell at row 2 column 3, multiplying the first 2 together and dividing by the 3rd, isolates the square of the value at index 1. Taking the square root of this result directly recovers that specific sequence value, and every other value in the sequence can then be found by dividing the corresponding cell in that same row by this now known value.

![Combining 3 specific table cells isolates the square of 1 sequence value, unlocking every other value through direct division.](../images/cf-1220b-multiplication-table/1786369797561-746304133.png)

*Combining 3 specific table cells isolates the square of 1 sequence value, unlocking every other value through direct division.*

### Example: a 3 element table with large product values

Even when the table entries involve much larger numbers, the same relationship holds precisely, since multiplying and dividing the 3 relevant cells together still isolates the square of exactly 1 sequence value, regardless of the actual magnitude of the numbers involved.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every off diagonal table cell is exactly the product of the 2 corresponding sequence values, expressed algebraically.  
>   
> Observation 2: combining any 3 distinct indices through their 3 pairwise product cells lets 2 of the 3 involved sequence values cancel out algebraically.  
>   
> Observation 3: this cancellation always isolates the square of exactly 1 of the 3 chosen sequence values.  
>   
> Observation 4: taking the square root of this isolated value directly recovers that 1 specific sequence value.  
>   
> Observation 5: once any single sequence value is known, every other value follows immediately from a single division using the corresponding table cell.

![Isolating 1 sequence value through 3 reference cells, then dividing to recover every other value, correctly reconstructs the entire original sequence.](../images/cf-1220b-multiplication-table/1786369799354-888586976.png)

*Isolating 1 sequence value through 3 reference cells, then dividing to recover every other value, correctly reconstructs the entire original sequence.*

This turns the problem into computing 1 initial value through a simple algebraic combination of 3 table cells, then deriving every remaining value through direct division.

---

## Brute Force Solution

A brute force approach might try every possible value for the 1st sequence element within some reasonable range, deriving every other value from it through division, and checking whether the resulting complete sequence correctly reproduces the entire given table.

### Step by step algorithm

- Try every possible candidate value for the 1st sequence element within some reasonable range.
- For each candidate, derive every other sequence value by dividing the corresponding table cell by this candidate.
- Reconstruct the full table from this candidate sequence and compare it against the given table.
- Report the first candidate value for which the reconstructed table exactly matches the given table.

![Trying every possible candidate value for the 1st sequence element involves far more work than necessary given the direct algebraic relationship available.](../images/cf-1220b-multiplication-table/1786369801106-285244539.png)

*Trying every possible candidate value for the 1st sequence element involves far more work than necessary given the direct algebraic relationship available.*

**python**

```python
def brute_force(n, M, max_candidate=100000):
    for candidate in range(1, max_candidate + 1):
        if M[0][1] % candidate != 0:
            continue
        a = [candidate] + [0] * (n - 1)
        valid = True
        for i in range(1, n):
            if M[0][i] % candidate != 0:
                valid = False
                break
            a[i] = M[0][i] // candidate
        if not valid:
            continue
        matches = all(
            M[i][j] == a[i] * a[j]
            for i in range(n) for j in range(n) if i != j
        )
        if matches:
            return a
    return None
```

**java**

```java
static int[] bruteForce(int n, int[][] M) {
    // Try every possible candidate value for the first element,
    // deriving and checking the full sequence each time.
    // Omitted here for brevity, tries far more candidates than necessary.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<vector<int>>& M) {
    // Try every possible candidate value for the first element,
    // deriving and checking the full sequence each time.
    // Omitted here for brevity, tries far more candidates than necessary.
    return {};
}
```

### Why the code is written this way

- Every possible candidate value for the 1st sequence element is tried directly, guaranteeing the correct answer is eventually found within the searched range.
- Deriving the rest of the sequence and checking the full reconstructed table confirms whether a given candidate is correct.
- This approach works correctly but searches through far more candidates than necessary given the available direct algebraic relationship.

---

## Analyze the Brute Force

Searching through every possible candidate value for the 1st sequence element, then fully reconstructing and verifying the entire table for each candidate, requires far more work than necessary, especially since the correct value can be computed directly through simple algebra instead.

> **Time and Space Complexity**
> 
> Time: O(candidate range times table size squared), from checking every candidate against the full table.  
> Space: O(table size squared) for storing the table itself.

This motivates the greedy direct reconstruction approach, which computes the 1st sequence value directly through algebraic cancellation rather than searching through candidates.

---

## Optimize the Solution

Combine 3 specific table cells, corresponding to any 3 distinct indices, to isolate and compute the square of the sequence value at 1 of those indices. Take the square root to recover that value directly, then derive every remaining sequence value through a single division each.

- Select any 3 distinct indices from the sequence, commonly the first 3.
- Multiply the table cells corresponding to 2 of the 3 pairwise combinations among these indices, and divide by the 3rd pairwise combination.
- Take the square root of this result to directly recover the sequence value at 1 of the 3 chosen indices.
- Divide the corresponding table cell for every other index by this now known value to recover every remaining sequence value.

---

## Optimized Solution

### Dry run for the given 5 element table

Combining the cell at row 1 column 2, holding the product of the 1st and 2nd values, the cell at row 1 column 3, holding the product of the 1st and 3rd values, and the cell at row 2 column 3, holding the product of the 2nd and 3rd values, multiplying the first 2 and dividing by the 3rd cancels out the 2nd and 3rd values entirely, leaving exactly the square of the 1st value. Taking the square root of this result directly recovers the 1st sequence value, and dividing every other cell in that same row by this value recovers every remaining sequence value, exactly reproducing the expected output.

### Why This Works

Since every off diagonal table cell is precisely the product of its corresponding 2 sequence values, algebraically combining 3 such cells involving 3 distinct indices always cancels out exactly 2 of the 3 involved values, leaving the square of the remaining 1 isolated perfectly. Taking the square root of this isolated square correctly recovers that specific sequence value, and since every other table cell in the same row directly encodes the product of this now known value with every other sequence value, a single division for each remaining index correctly and completely reconstructs the entire original sequence.

![Algebraically isolating 1 sequence value through 3 reference cells, then dividing to recover every other value, correctly reconstructs the complete original sequence.](../images/cf-1220b-multiplication-table/1786369802909-764504768.png)

*Algebraically isolating 1 sequence value through 3 reference cells, then dividing to recover every other value, correctly reconstructs the complete original sequence.*

### Code walkthrough

**python**

```python
import math

def solve(n, M):
    a0_squared = M[0][1] * M[0][2] // M[1][2]
    a0 = math.isqrt(a0_squared)

    a = [0] * n
    a[0] = a0
    for i in range(1, n):
        a[i] = M[0][i] // a0

    return a
```

**java**

```java
static long[] solve(int n, long[][] M) {
    long a0Squared = M[0][1] * M[0][2] / M[1][2];
    long a0 = (long) Math.round(Math.sqrt((double) a0Squared));

    long[] a = new long[n];
    a[0] = a0;
    for (int i = 1; i < n; i++) {
        a[i] = M[0][i] / a0;
    }

    return a;
}
```

**cpp**

```cpp
vector<long long> solve(int n, vector<vector<long long>>& M) {
    long long a0Squared = M[0][1] * M[0][2] / M[1][2];
    long long a0 = (long long) round(sqrt((double) a0Squared));

    vector<long long> a(n);
    a[0] = a0;
    for (int i = 1; i < n; i++) {
        a[i] = M[0][i] / a0;
    }

    return a;
}
```

---

## Further Optimization (If Possible)

Since computing the 1st sequence value requires only a single algebraic combination and a square root, and every remaining value requires only a single division each, this approach already runs in time directly proportional to the sequence length, with no further meaningful optimization possible.

> **Why There Is Only One Real Rule Here**
> 
> Since every sequence value must be examined or computed at least once, and this approach already achieves that with only 1 division per remaining value, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search candidate values for the first element) | O(candidate range times table size squared) | O(table size squared) | Correct but far slower than necessary given the available direct algebraic relationship. |
| Greedy direct reconstruction using 3 reference cells | O(table size) | O(table size) for the output sequence | The expected and correct approach, directly exploiting algebraic cancellation among 3 known table cells. |

---

## Key Takeaways

The core idea is that combining 3 pairwise product cells corresponding to 3 distinct indices always isolates the square of exactly 1 sequence value through algebraic cancellation, after which every remaining value follows directly from a single division.

### Common Mistakes

- Forgetting to use integer safe square root computation, potentially introducing small floating point errors on large values.
- Selecting 3 indices that are not distinct, which would break the algebraic cancellation this technique depends on.
- Forgetting to derive every remaining sequence value using the recovered 1st value, instead trying to recompute each one independently.
- Confusing which of the 3 combined values gets isolated, potentially recovering the wrong sequence value.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest allowed table size | Correctly handled, since exactly 3 distinct indices are always available even at the minimum size. |
| Sequence values that are identical to each other | Correctly handled, since the algebraic cancellation and division steps work regardless of repeated values. |
| Very large product values in the table | Correctly handled, as long as integer safe arithmetic and square root computation are used throughout. |
| Sequence values that are relatively small compared to the table entries | Correctly handled, since the reconstruction process does not depend on the specific magnitude of individual values. |

### Interview Tips

This problem rewards recognizing that combining just a few known relationships can algebraically isolate an unknown quantity, avoiding any need for search entirely. Clearly explaining why multiplying and dividing 3 specific product cells cancels out exactly 2 of the 3 involved values demonstrates precise algebraic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the table used sums instead of products, think about how the same 3 cell combination technique would need to change into an addition and subtraction based cancellation instead.  
>   
> If they say what if some table entries were missing beyond just the diagonal, think about how you would need to search for 3 indices whose relevant cells are all actually available before applying this technique.  
>   
> If they say can you verify the reconstructed sequence is correct, think about how recomputing the full table from the recovered sequence and comparing it against the original would confirm correctness.

### Interview Follow up Questions

- How would this approach need to change if the table used sums instead of products?
- What would you do if additional table entries were missing beyond just the main diagonal?
- How would you verify that a reconstructed sequence is indeed correct?
- Why does combining exactly 3 distinct indices, rather than 2, allow the algebraic cancellation needed here?

### Pattern Connections

- Greedy direct reconstruction through algebraic cancellation, a useful technique whenever a small number of known relationships can isolate 1 unknown quantity directly.
- Recovering a sequence from pairwise combined information, a broadly applicable pattern across many reconstruction problems.
- Using square roots to reverse a squaring relationship, a foundational technique across many number theory problems.

> **Complexity Summary**
> 
> The greedy direct reconstruction approach runs in O(table size) time, computing the 1st value directly and deriving every remaining value through a single division each, using O(table size) additional space for the output sequence.

---

## Final Summary

- Pattern: greedy direct reconstruction using algebraic cancellation among 3 reference cells.
- Core Idea: combining 3 pairwise product cells for 3 distinct indices isolates the square of 1 sequence value, unlocking every other value through direct division.
- Time: O(table size), computing 1 initial value directly and deriving the rest through single divisions.
- Space: O(table size) for storing the reconstructed sequence.
- Most Important Observation: multiplying 2 relevant product cells and dividing by the 3rd always cancels out exactly 2 of the 3 involved sequence values.
- Interview Difficulty: beginner, a clean introduction to algebraic cancellation for direct reconstruction.
- One line memory trick: combine 3 cells to isolate 1 value's square, then divide every other cell in that row by it.

---

# Practice in the code editor

## Problem

Sasha has a multiplication table M with n rows and n columns such that M_{i,j} = a_i * a_j, where a_1, a_2, ..., a_n is some sequence of positive integers.

A hooligan erased the numbers on the main diagonal (so now M_{i,i} = 0) and threw away the sequence a. Help Sasha restore the sequence a_1, ..., a_n from the remaining table.

It is guaranteed that an answer exists. Because all a_i are positive, the answer is unique: for example a_1 * a_1 = (M_{1,2} * M_{1,3}) / M_{2,3}, and then every other a_j equals M_{1,j} / a_1.

Input format: The first line contains an integer n. Each of the next n lines contains n integers; the j-th number in the i-th line is M_{i,j}. The main diagonal contains zeroes.

Output format: Print n integers a_1, a_2, ..., a_n separated by spaces.

## Examples

**Example 1**

```
Input:  n = 5, M = [[0,4,6,2,4],[4,0,6,2,4],[6,6,0,3,6],[2,2,3,0,2],[4,4,6,2,0]]
Output: 2 2 3 1 2
```

a_1 * a_1 = M_{1,2} * M_{1,3} / M_{2,3} = 4 * 6 / 6 = 4, so a_1 = 2. Then a_2 = 4/2 = 2, a_3 = 6/2 = 3, a_4 = 2/2 = 1 and a_5 = 4/2 = 2. Every off-diagonal entry matches, e.g. M_{3,4} = 3 * 1 = 3.
**Example 2**

```
Input:  n = 3, M = [[0,99990000,99970002],[99990000,0,99980000],[99970002,99980000,0]]
Output: 9999 10000 9998
```

a_1 * a_1 = 99990000 * 99970002 / 99980000 = 9999^2, so a_1 = 9999, a_2 = 99990000 / 9999 = 10000 and a_3 = 99970002 / 9999 = 9998.

## Constraints

- `3 <= n <= 10^3`
- `1 <= M_{i,j} <= 10^9 for i != j`
- `M_{i,i} = 0`
- `1 <= a_i <= 10^9`
- `An answer is guaranteed to exist`

## Hints

<details><summary>Hint 1</summary>

Combine M[0][1], M[0][2], and M[1][2] to isolate a_0 squared.

</details>

<details><summary>Hint 2</summary>

a_0^2 = M[0][1] * M[0][2] / M[1][2].

</details>

<details><summary>Hint 3</summary>

Take the square root to get a_0, then a_i = M[0][i] / a_0 for every other i.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<long long>> M(n, vector<long long>(n));
    for (auto &row : M) for (auto &v : row) cin >> v;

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
        long[][] M = new long[n][n];
        for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) M[i][j] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    M = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const M = [];
for (let i = 1; i <= n; i++) M.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
0 4 6 2 4
4 0 6 2 4
6 6 0 3 6
2 2 3 0 2
4 4 6 2 0
```

Expected output:

```
2 2 3 1 2
```
**Test 2**

Input:

```
3
0 99990000 99970002
99990000 0 99980000
99970002 99980000 0
```

Expected output:

```
9999 10000 9998
```

