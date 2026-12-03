# Even Array

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: binary-search, greedy, math · Category: Binary Search

> Find the minimum swaps to match every index's parity with its value's parity, using a single-pass mismatch count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1367b-even-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1367b-even-array

## Problem Statement

You are given an array a of length n, indexed starting from 0. The array is called good if, for every index i, the parity of i matches the parity of a[i], meaning both are even or both are odd. In one move, you may swap any two elements of the array, not necessarily adjacent. Find the minimum number of moves needed to make the array good, or report that it is impossible.

![A good array always has matching parity between every index and the value sitting at that index.](../images/cf-1367b-even-array/1786228974123-627128066.png)

*A good array always has matching parity between every index and the value sitting at that index.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of swaps to make every index and its value share the same parity, or report impossibility. |
| Input | Several test cases, each an integer n followed by n non-negative integers. |
| Output | For each test case, the minimum number of swaps, or -1 if impossible. |
| Constraints | n is between 1 and 40, and array values are between 0 and 1000. |
| Requirements | Any two elements may be swapped in one move, regardless of their positions. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Mismatch counting with a feasibility check. |
| Difficulty | Beginner |
| Tags | Binary Search, Greedy, Math |
| Interview Focus | Recognizing that only two kinds of mismatches exist, and that a single swap between one of each kind fixes both at once. |

---

## Understand the Problem

Every position in the array is either already correct, or it is a mismatch of exactly one of two kinds, an even index holding an odd value, or an odd index holding an even value. Since a swap only exchanges two values without changing what those values are, the only way to fix a mismatch is to pair it with the opposite kind of mismatch somewhere else in the array.

> **A Simple Way to Picture This**
> 
> Picture every even-index mismatch as someone standing in the wrong room holding an odd-numbered ticket, and every odd-index mismatch as someone in the wrong room holding an even-numbered ticket. Swapping one person from each group instantly fixes both of them at once, since each ends up holding exactly the kind of ticket their new room expects.

---

## Understand with Examples

### Example: 0 1 2 3

Checking each position, index 0 holds 0, both even, correct. Index 1 holds 1, both odd, correct. Index 2 holds 2, both even, correct. Index 3 holds 3, both odd, correct. The array is already good, so the answer is 0 swaps.

![Every position already matches, so this array needs no changes at all.](../images/cf-1367b-even-array/1786228988315-892898085.png)

*Every position already matches, so this array needs no changes at all.*

### Example: 3 2 1 0

Index 0 holds 3, an odd value at an even index, a mismatch. Index 1 holds 2, an even value at an odd index, a mismatch. Index 2 holds 1, an odd value at an even index, another mismatch. Index 3 holds 0, an even value at an odd index, another mismatch. There are 2 mismatches of each kind, so 2 swaps are needed, pairing each even-index mismatch with an odd-index mismatch.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Count how many even indices hold an odd value, call this count badEven, and how many odd indices hold an even value, call this count badOdd.  
>   
> Observation 2: A single swap can only ever fix one badEven mismatch and one badOdd mismatch together, since swapping two badEven positions with each other just trades one wrong value for another wrong value, fixing nothing.  
>   
> Observation 3: If badEven and badOdd are not equal, no sequence of swaps can ever fix every mismatch, since each swap only ever reduces both counts by exactly 1 together, never independently.  
>   
> Observation 4: If badEven equals badOdd, exactly that many swaps, pairing each badEven position with a badOdd position, fixes the entire array.

![Only a swap between a badEven position and a badOdd position ever fixes both mismatches at once.](../images/cf-1367b-even-array/1786228993457-251516544.png)

*Only a swap between a badEven position and a badOdd position ever fixes both mismatches at once.*

This means the whole problem reduces to counting the two kinds of mismatches once, checking they are equal, and reporting that shared count as the answer.

---

## Brute Force Solution

A more roundabout way to solve this is to repeatedly search the array for any pair of mismatched positions that a swap could fix, perform that swap, and repeat until no mismatches remain or none can be fixed.

### Step by step algorithm

- Scan the array for any even index holding an odd value and any odd index holding an even value.
- If both kinds of mismatch exist, swap those two positions, fixing both at once, and count this as one move.
- Repeat the search and swap process until no more such pairs can be found.
- If mismatches still remain when no valid pair exists, report -1, otherwise report the total number of swaps performed.

![Repeatedly finding and swapping one mismatch of each kind gradually fixes the whole array.](../images/cf-1367b-even-array/1786228998865-897811524.png)

*Repeatedly finding and swapping one mismatch of each kind gradually fixes the whole array.*

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        moves = 0
        while True:
            even_bad = next((i for i in range(n) if i % 2 == 0 and a[i] % 2 == 1), None)
            odd_bad = next((i for i in range(n) if i % 2 == 1 and a[i] % 2 == 0), None)
            if even_bad is None and odd_bad is None:
                print(moves)
                break
            if even_bad is None or odd_bad is None:
                print(-1)
                break
            a[even_bad], a[odd_bad] = a[odd_bad], a[even_bad]
            moves += 1


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = Integer.parseInt(st.nextToken());
            int moves = 0;
            while (true) {
                int evenBad = -1, oddBad = -1;
                for (int i = 0; i < n; i++) {
                    if (i % 2 == 0 && a[i] % 2 == 1 && evenBad == -1) evenBad = i;
                    if (i % 2 == 1 && a[i] % 2 == 0 && oddBad == -1) oddBad = i;
                }
                if (evenBad == -1 && oddBad == -1) { sb.append(moves).append("\n"); break; }
                if (evenBad == -1 || oddBad == -1) { sb.append(-1).append("\n"); break; }
                int tmp = a[evenBad]; a[evenBad] = a[oddBad]; a[oddBad] = tmp;
                moves++;
            }
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;
        int moves = 0;
        while (true) {
            int evenBad = -1, oddBad = -1;
            for (int i = 0; i < n; i++) {
                if (i % 2 == 0 && a[i] % 2 == 1 && evenBad == -1) evenBad = i;
                if (i % 2 == 1 && a[i] % 2 == 0 && oddBad == -1) oddBad = i;
            }
            if (evenBad == -1 && oddBad == -1) { cout << moves << "\n"; break; }
            if (evenBad == -1 || oddBad == -1) { cout << -1 << "\n"; break; }
            swap(a[evenBad], a[oddBad]);
            moves++;
        }
    }
    return 0;
}
```

### Why the code is written this way

- Every round rescans the array to find one mismatch of each kind, mirroring exactly what the problem allows one move to do.
- The loop only stops once no mismatches remain, or once one kind of mismatch still exists without a matching partner.
- The move counter increases exactly once per performed swap, matching the problem's own definition of a move.

---

## Analyze the Brute Force

This method is correct, since it directly simulates the only kind of swap that ever makes progress, and stops exactly when no more progress is possible.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, since each of up to n over 2 rounds rescans the whole array.  
> Space: O(1) extra beyond the array itself.

With n capped at 40, this quadratic approach is already fast enough here. But it does repeated rescanning that a single counting pass can avoid entirely.

---

## Optimize the Solution

Instead of simulating swaps one at a time, count both kinds of mismatches in a single pass through the array, then compare the two counts directly.

- Walk through the array once, counting how many even indices hold an odd value.
- In the same pass, count how many odd indices hold an even value.
- If the two counts differ, report -1, since no sequence of swaps can ever balance them.
- Otherwise, report either count directly as the minimum number of swaps needed.

---

## Optimized Solution

### Dry run for 3 2 1 0

Scanning once: index 0 is even and holds 3, odd, so badEven becomes 1. Index 1 is odd and holds 2, even, so badOdd becomes 1. Index 2 is even and holds 1, odd, so badEven becomes 2. Index 3 is odd and holds 0, even, so badOdd becomes 2. Both counts equal 2, so the answer is 2, matching what we found by hand.

### Why This Works

Since a swap only ever fixes one badEven mismatch together with one badOdd mismatch, the two counts must always decrease together, one for one, with every productive move. This means the counts can only ever reach zero together if they started out equal, and if they do start out equal, pairing them up one at a time always finishes in exactly that many moves, since there is never a shortage of the other kind to pair with.

![Counting both kinds of mismatch in a single pass replaces repeatedly searching and swapping.](../images/cf-1367b-even-array/1786229003249-377902544.png)

*Counting both kinds of mismatch in a single pass replaces repeatedly searching and swapping.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        bad_even = sum(1 for i in range(n) if i % 2 == 0 and a[i] % 2 == 1)
        bad_odd = sum(1 for i in range(n) if i % 2 == 1 and a[i] % 2 == 0)
        print(bad_even if bad_even == bad_odd else -1)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int badEven = 0, badOdd = 0;
            for (int i = 0; i < n; i++) {
                int v = Integer.parseInt(st.nextToken());
                if (i % 2 == 0 && v % 2 == 1) badEven++;
                if (i % 2 == 1 && v % 2 == 0) badOdd++;
            }
            sb.append(badEven == badOdd ? badEven : -1).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        int badEven = 0, badOdd = 0;
        for (int i = 0; i < n; i++) {
            int v;
            cin >> v;
            if (i % 2 == 0 && v % 2 == 1) badEven++;
            if (i % 2 == 1 && v % 2 == 0) badOdd++;
        }
        cout << (badEven == badOdd ? badEven : -1) << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized method already looks at each element exactly once, so there is no algorithmic work left to remove. This is already the fastest possible way to solve this problem, since every element must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem reduces to one comparison between two counted totals. There is nothing left to simplify, the single pass count is already the simplest correct method.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeated search and swap) | O(n squared) | O(1) extra | Correct, and fast enough here given n at most 40, but not the intended approach. |
| Optimized (single pass mismatch count) | O(n) | O(1) extra | The expected answer, one clean pass through the array. |

---

## Key Takeaways

The core idea is that there are only two kinds of mismatch, and a single swap can only ever fix one of each kind together, which turns a search for the right sequence of swaps into a simple equality check between two counts.

### Common Mistakes

- Trying to simulate swaps directly instead of realizing the answer only depends on two simple counts.
- Forgetting to check that the two counts are equal, and instead just reporting one of them regardless.
- Confusing which parity mismatch belongs to which count, swapping the roles of badEven and badOdd by mistake.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Array is already good | Both counts are 0, and the answer is 0 swaps. |
| n is 1 | There are no odd indices at all, so any mismatch at index 0 can never be fixed, giving -1. |
| Every element is a mismatch of the same kind | The counts can never be equal in this case, giving -1. |
| Counts are equal but large | The answer is simply that shared count, no matter how large it is relative to n. |

### Interview Tips

This problem rewards recognizing that only two kinds of mismatch exist, and that a swap is only ever useful when it pairs one of each kind. Stating the invariant clearly, that the two counts must always stay equal for a solution to exist, shows a strong grasp of why the greedy pairing approach is not just fast but provably optimal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were three or more parity classes instead of two, think about how the pairing argument would need to generalize, since a single swap could no longer always fix two mismatches at once.  
>   
> If they say can you also list the actual swaps performed, think about simply pairing up the recorded badEven and badOdd positions directly.  
>   
> If they say what if swaps had different costs depending on the positions involved, think about whether the simple counting argument would still give the minimum total cost.

### Interview Follow up Questions

- How would you list the actual sequence of index pairs to swap, not just the count?
- What changes if there were three parity classes instead of two, say values and indices considered modulo 3?
- How would the answer change if swaps were only allowed between adjacent positions?
- Can you solve this if the array were extremely large and given as a stream, without storing it all at once?

### Pattern Connections

- Mismatch counting problems, where the answer reduces to comparing the sizes of two complementary groups.
- Any problem where a single operation can only make progress by pairing two specific kinds of imbalance together.
- Feasibility checks based on invariants, recognizing a quantity that must stay balanced for a solution to exist at all.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass counting both kinds of mismatch.

---

## Final Summary

- Pattern: mismatch counting with a feasibility check.
- Core Idea: only two kinds of mismatch exist, and a swap can only ever fix one of each kind together, so the answer is the shared count when the two counts are equal.
- Time: O(n) for the optimized method. O(n squared) for the brute force repeated search and swap.
- Space: O(1) extra for both methods.
- Most Important Observation: the two mismatch counts must be exactly equal for any solution to exist at all.
- Interview Difficulty: easy, a clean example of turning a sequence of operations into a single counting comparison.
- One line memory trick: count both kinds of mismatch, they must match, and that shared count is the answer.

---

# Practice in the code editor

## Problem

You are given an array a[0 ... n-1] of length n consisting of non negative integers. Note that array indices start from zero.

An array is called good if the parity of each index matches the parity of the element at that index. More formally, an array is good if for every i (0 <= i <= n - 1) the equality i mod 2 = a[i] mod 2 holds, where x mod 2 is the remainder of dividing x by 2.

In one move you can take any two elements of the array and swap them. The elements do not have to be adjacent.

Find the minimum number of moves needed to make the array good, or report that it is impossible.

Notes:
- A swap fixes two positions at once only if it exchanges an odd value sitting at an even index with an even value sitting at an odd index.
- If the number of even values differs from the number of even indices, no sequence of swaps can make the array good, and the answer is -1.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_0, a_1, ..., a_(n-1).

Output format:
For each test case print a single line with the minimum number of moves, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  t = 2, cases: [0,1,2,3], [3,2,1,0]
Output: 0
2
```

Case 1: every element already has the parity of its index, so 0 moves. Case 2: swap positions 0 and 1 to get [2,3,1,0], then swap positions 2 and 3 to get [2,3,0,1]. That takes 2 moves.
**Example 2**

```
Input:  t = 1, cases: [1,3]
Output: -1
```

Index 0 needs an even value but the array has no even values, so it is impossible and the answer is -1.
**Example 3**

```
Input:  t = 1, cases: [1,2,3,4,5,6]
Output: 3
```

All three even indices hold odd values and all three odd indices hold even values. Each swap fixes one even index and one odd index, so 3 moves are needed.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 40`
- `0 <= a_i <= 1000`

## Hints

<details><summary>Hint 1</summary>

There are only two kinds of mismatch: an odd value at an even index, or an even value at an odd index.

</details>

<details><summary>Hint 2</summary>

A single swap can only ever fix one mismatch of each kind together.

</details>

<details><summary>Hint 3</summary>

Count both kinds of mismatch. If the counts differ, the answer is -1, otherwise it is the shared count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Count badEven and badOdd mismatches, compare them.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Count badEven and badOdd mismatches, compare them.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Count badEven and badOdd mismatches, compare them.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Count badEven and badOdd mismatches, compare them.
}

```

## Sample test cases

**Test 1**

Input:

```
2
4
0 1 2 3
4
3 2 1 0
```

Expected output:

```
0
2
```

