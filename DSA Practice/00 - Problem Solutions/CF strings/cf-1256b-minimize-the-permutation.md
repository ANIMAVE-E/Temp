# Minimize the Permutation

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, permutations · Category: CF strings

> Using each adjacent gap at most once, sliding values by increasing size to build the lexicographically smallest permutation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1256b-minimize-the-permutation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1256b-minimize-the-permutation

## Problem Statement

You are given a permutation of n distinct numbers from 1 to n. Between every pair of neighboring positions there is a gap, and each gap can be used at most once to swap the two values sitting in it. You may use the gaps in any order you like, and you do not have to use every gap. Your task is to find the lexicographically smallest permutation you can produce this way.

![Each gap between neighbors can be used once, in any order, to slide values around.](../images/cf-1256b-minimize-the-permutation/1786229059169-718352822.png)

*Each gap between neighbors can be used once, in any order, to slide values around.*

| Field | Detail |
|---|---|
| Problem Summary | Using each adjacent gap at most once, in any order, produce the lexicographically smallest permutation. |
| Input | An integer q, then for each test case an integer n followed by n distinct values from 1 to n. |
| Output | For each test case, print the smallest permutation reachable. |
| Constraints | q is up to 100, n is up to 100, values form a permutation of 1 to n. |
| Requirements | Each gap between positions i and i+1 can be used at most once, but gaps can be used in any order. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy value by value placement with a one time use resource per gap. |
| Difficulty | Intermediate |
| Tags | Greedy, Permutations |
| Interview Focus | Realizing the order you process elements in changes which gaps get claimed first, and that smallest values should go first. |

---

## Understand the Problem

Since each gap can be used only once, moving a value several positions to the left uses up several gaps in a row. If a bigger value grabs those gaps first, a smaller value stuck further right may never be able to reach the front. To make the whole array as small as possible in dictionary order, the smallest values need first pick of the gaps, since getting a 1 as far left as possible always matters more than getting any bigger value slightly further left.

> **A Simple Way to Picture This**
> 
> Picture a row of doors between neighbors, and each door can only swing open once. If you let the very smallest number walk through every open door it can before anyone else moves, then let the next smallest number do the same with whatever doors are still open, you always end up with the smallest possible lineup.

---

## Understand with Examples

### Example: 5 4 1 3 2

Value 1 starts at position 3. It walks left through the gap between positions 2 and 3, then through the gap between positions 1 and 2, landing at position 1 and using up both of those gaps. Value 2 starts at position 5. It walks left through the gap between positions 4 and 5, then between positions 3 and 4, landing at position 3, since the gap between positions 2 and 3 is already used up by value 1. The result is 1 5 2 4 3.

![Value 1 claims its gaps first, then value 2 claims whichever gaps are left over.](../images/cf-1256b-minimize-the-permutation/1786229061216-486744632.png)

*Value 1 claims its gaps first, then value 2 claims whichever gaps are left over.*

### Example: 1 2 4 3

Value 1 is already at position 1 and does not need to move. Value 2 is already at position 2, and its left neighbor is 1 which is smaller, so it also does not move. Value 3 starts at position 4, walks left through the gap between positions 3 and 4 since its neighbor 4 is bigger, landing at position 3. The result is 1 2 3 4.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Getting a smaller value further to the left always beats getting a larger value further to the left, so smaller values must be handled first.  
>   
> Observation 2: A value can keep sliding left as long as the gap right in front of it has not been used yet and the neighbor sitting there is bigger than it.  
>   
> Observation 3: Once a gap is used by an earlier, smaller value, no later value can ever cross through that same gap again.  
>   
> Observation 4: Processing values from smallest to largest and greedily sliding each one left as far as the rules allow builds the answer directly, with no need to reconsider earlier decisions.

![Process values from smallest to largest, sliding each one left through unused gaps.](../images/cf-1256b-minimize-the-permutation/1786229064342-392497536.png)

*Process values from smallest to largest, sliding each one left through unused gaps.*

This turns the problem into one clean pass over the values 1 through n, each doing a small greedy walk to the left.

---

## Brute Force Solution

A more roundabout way to build the answer is to fix positions from left to right instead of values. At each position, look at how far the chain of still unused gaps reaches to the right, scan that whole stretch for the smallest value sitting in it, and drag that value all the way back to the current position.

### Step by step algorithm

- Start at position 1 and repeat for every position moving rightward.
- Extend a window to the right as far as the gaps stay unused.
- Scan the entire window to find the smallest value inside it.
- Drag that smallest value back to the current position, marking every gap it crosses as used.
- Move to the next position and repeat with whatever window is still open there.

![For every position, the whole reachable window is rescanned to find its minimum value.](../images/cf-1256b-minimize-the-permutation/1786229065990-999906628.png)

*For every position, the whole reachable window is rescanned to find its minimum value.*

**python**

```python
def solve_brute(a):
    n = len(a)
    used = [False] * n  # used[i] = gap between position i and i+1 (0-indexed)
    i = 0
    while i < n:
        j = i
        while j < n - 1 and not used[j]:
            j += 1
        # window is a[i..j], find the minimum in it
        min_pos = i
        for k in range(i, j + 1):
            if a[k] < a[min_pos]:
                min_pos = k
        while min_pos > i:
            a[min_pos - 1], a[min_pos] = a[min_pos], a[min_pos - 1]
            used[min_pos - 1] = True
            min_pos -= 1
        i += 1
    return a


def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        a = list(map(int, input().split()))
        print(*solve_brute(a))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int[] solve(int[] a) {
        int n = a.length;
        boolean[] used = new boolean[n];
        int i = 0;
        while (i < n) {
            int j = i;
            while (j < n - 1 && !used[j]) j++;
            int minPos = i;
            for (int k = i; k <= j; k++) if (a[k] < a[minPos]) minPos = k;
            while (minPos > i) {
                int tmp = a[minPos - 1];
                a[minPos - 1] = a[minPos];
                a[minPos] = tmp;
                used[minPos - 1] = true;
                minPos--;
            }
            i++;
        }
        return a;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (q-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            a = solve(a);
            for (int i = 0; i < n; i++) sb.append(a[i]).append(i + 1 < n ? " " : "\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> solve(vector<int> a) {
    int n = a.size();
    vector<bool> used(n, false);
    int i = 0;
    while (i < n) {
        int j = i;
        while (j < n - 1 && !used[j]) j++;
        int minPos = i;
        for (int k = i; k <= j; k++) if (a[k] < a[minPos]) minPos = k;
        while (minPos > i) {
            swap(a[minPos - 1], a[minPos]);
            used[minPos - 1] = true;
            minPos--;
        }
        i++;
    }
    return a;
}

int main() {
    int q; cin >> q;
    while (q--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        a = solve(a);
        for (int i = 0; i < n; i++) cout << a[i] << " \n"[i == n - 1];
    }
    return 0;
}
```

### Why the code is written this way

- Rebuilding the window and rescanning it for the minimum at every position mirrors picking the best available value one slot at a time.
- Marking every crossed gap as used keeps later windows honest about what is still available.
- Rescanning the whole window from scratch at every position repeats comparisons that a smarter ordering would avoid entirely.

---

## Analyze the Brute Force

This approach is correct because at every position it genuinely finds the smallest value that current unused gaps can possibly deliver there, which is exactly what a lexicographically smallest arrangement requires one position at a time.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, since a window can span nearly the whole array and get rescanned at many starting positions.  
> Space: O(n) for the used gap markers.

This is fast enough for n up to 100, but it repeats a lot of scanning that becomes unnecessary once you realize the same answer falls out of simply processing values by size instead of positions by location.

---

## Optimize the Solution

Instead of rescanning windows position by position, process the values themselves from smallest to largest. Each value greedily walks left through any gap that is still unused and whose neighbor is bigger than it, claiming those gaps for itself before any larger value gets a turn.

- Keep track of the current position of every value using an index array.
- For value 1 up through value n, in that order, repeatedly slide the value one step left while the gap ahead is unused and the neighbor is bigger.
- Mark each gap as used the moment a value slides across it.
- After every value from 1 to n has taken its turn, the array holds the final answer.

---

## Optimized Solution

### Dry run for 5 4 1 3 2

Value 1 starts at position 3, slides left across the unused gap into position 2, then across the next unused gap into position 1, using both of those gaps. Value 2 starts at position 5, slides left across two unused gaps into position 3, stopping there because the next gap toward position 2 was already used by value 1. Values 3, 4, and 5 find their neighboring gaps already used and stay put. The final array is 1 5 2 4 3.

### Why This Works

Handling values from smallest to largest guarantees that whenever a value tries to slide left, no smaller value will ever need that same gap later, since all smaller values already had their turn. This means every gap a value manages to claim is claimed in a way that can never hurt a smaller value down the line, which is exactly what produces the lexicographically smallest result.

![Each value from 1 to n slides left through whatever gaps remain, claiming them permanently.](../images/cf-1256b-minimize-the-permutation/1786229067793-777354452.png)

*Each value from 1 to n slides left through whatever gaps remain, claiming them permanently.*

### Code walkthrough

**python**

```python
def main():
    q = int(input())
    out = []
    for _ in range(q):
        n = int(input())
        a = [0] + list(map(int, input().split()))
        pos = [0] * (n + 1)
        for i in range(1, n + 1):
            pos[a[i]] = i
        used = [False] * (n + 1)
        for v in range(1, n + 1):
            i = pos[v]
            while i > 1 and not used[i - 1] and a[i - 1] > v:
                other = a[i - 1]
                a[i - 1], a[i] = a[i], a[i - 1]
                pos[v] = i - 1
                pos[other] = i
                used[i - 1] = True
                i -= 1
        out.append(" ".join(map(str, a[1:])))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (q-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n + 1];
            int[] pos = new int[n + 1];
            for (int i = 1; i <= n; i++) { a[i] = sc.nextInt(); pos[a[i]] = i; }
            boolean[] used = new boolean[n + 1];
            for (int v = 1; v <= n; v++) {
                int i = pos[v];
                while (i > 1 && !used[i - 1] && a[i - 1] > v) {
                    int other = a[i - 1];
                    a[i - 1] = a[i]; a[i] = other;
                    pos[v] = i - 1; pos[other] = i;
                    used[i - 1] = true;
                    i--;
                }
            }
            for (int i = 1; i <= n; i++) sb.append(a[i]).append(i < n ? " " : "\n");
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
    int q; cin >> q;
    while (q--) {
        int n; cin >> n;
        vector<int> a(n + 1), pos(n + 1);
        for (int i = 1; i <= n; i++) { cin >> a[i]; pos[a[i]] = i; }
        vector<bool> used(n + 1, false);
        for (int v = 1; v <= n; v++) {
            int i = pos[v];
            while (i > 1 && !used[i - 1] && a[i - 1] > v) {
                int other = a[i - 1];
                swap(a[i - 1], a[i]);
                pos[v] = i - 1; pos[other] = i;
                used[i - 1] = true;
                i--;
            }
        }
        for (int i = 1; i <= n; i++) cout << a[i] << " \n"[i == n];
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Each gap can only ever be crossed once across the entire run, since crossing it marks it used forever. So the total number of slide steps across all values combined can never exceed n minus 1, the total number of gaps. Combined with the outer loop over n values, the whole algorithm already runs in time proportional to n, which cannot be improved further since the output itself has n numbers that must all be produced.

> **Why There Is Nothing Left to Squeeze**
> 
> The while loop that slides a value left only ever runs as many total times, summed across every value, as there are gaps, so the entire process is already linear in n.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan window at every position) | O(n squared) | O(n) | Correct, but rescans overlapping windows that a value first ordering avoids. |
| Optimized (process values smallest to largest) | O(n) | O(n) | The expected answer, each gap is examined and used at most once overall. |

---

## Key Takeaways

The core idea is that the order in which you process elements changes the outcome when a shared, limited resource like a one time use gap is involved, and processing smallest values first is what protects them from being blocked by larger values.

### Common Mistakes

- Processing positions left to right instead of values smallest to largest, which can let a bigger value claim a gap a smaller value needed later.
- Forgetting to stop a value's leftward slide once it hits a used gap, even if the neighbor there is still bigger.
- Not keeping the position index array updated after each swap, causing later lookups to use stale positions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The single element is already the answer, no gaps exist to use. |
| Already sorted array | No swaps happen at all, the array is already the smallest possible. |
| Strictly decreasing array | Every gap gets used, since every neighbor blocks every value at first. |
| Value 1 already at the front | It uses no gaps, leaving more gaps available for value 2 and beyond. |

### Interview Tips

Explaining why processing by value instead of by position matters is the heart of this problem. Walking through why a naive left to right single pass fails, using a small example, shows a deeper understanding than jumping straight to the correct greedy order.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says a naive left to right pass gives a wrong answer, think about which value should get priority over a limited shared resource.  
> If they say what if a gap could be used more than once, think about how the problem reduces to plain sorting.  
> If they say how would you prove this greedy order is optimal, think about how a smaller value overtaking a larger one always improves the lexicographic order.

### Interview Follow up Questions

- How would you prove that processing values from smallest to largest is always optimal?
- What changes if each gap could be used twice instead of once?
- Could you solve this using a different data structure to track positions more efficiently for very large n?

### Pattern Connections

- Any greedy problem where a shared, limited resource must be allocated to the most valuable claimant first.
- Lexicographically smallest or largest construction problems, which usually process the most significant choices first.
- Union find or pointer chasing problems where processing order changes which elements can still interact.

> **Complexity Summary**
> 
> The optimized solution runs in O(n) time and O(n) space, since every gap is crossed by at most one value across the entire run.

---

## Final Summary

- Pattern: greedy allocation of a one time use resource, processed smallest value first.
- Core Idea: values 1 through n each slide left through unused gaps in order, so smaller values always get first pick.
- Time: O(n) for the optimized method. O(n squared) for the brute force window rescanning.
- Space: O(n) for both methods, tracking positions and used gaps.
- Most Important Observation: a gap used by a smaller value can never be reused by a bigger one, so order of processing decides the outcome.
- Interview Difficulty: medium, the key insight is choosing the right processing order, not the mechanics of swapping.
- One line memory trick: let the smallest numbers walk through the doors first.

---

# Practice in the code editor

## Problem

You are given a permutation of length n, that is, an array of n distinct integers from 1 to n in some order.

You can perform at most n - 1 operations on it (it is allowed to perform none at all). The i-th operation swaps the elements at positions i and i + 1. Each operation can be performed at most once, and the operations can be performed in any order you like.

Find the lexicographically smallest permutation that can be obtained by performing some of these operations in some order.

A permutation x is lexicographically smaller than a permutation y if at the first index where they differ, x has the smaller value.

For example, for [5, 4, 1, 3, 2] the answer is [1, 5, 2, 4, 3]: perform operation 2 to get [5, 1, 4, 3, 2], then operation 4 to get [5, 1, 4, 2, 3], then operation 3 to get [5, 1, 2, 4, 3], and finally operation 1 to get [1, 5, 2, 4, 3].

You have to answer q independent test cases.

Input format: the first line contains an integer q, the number of test cases. Each test case takes two lines: the first contains an integer n, and the second contains n distinct integers from 1 to n, the permutation.

Output format: for each test case print one line with n integers separated by spaces, the lexicographically smallest permutation that can be obtained.

## Examples

**Example 1**

```
Input:  q = 2, permutations = [[5,4,1,3,2],[1,2,4,3]]
Output: [[1,5,2,4,3],[1,2,3,4]]
```

First case: use operations 2, 4, 3 and 1 in this order as described above to reach [1,5,2,4,3]. Second case: using operation 3 once swaps 4 and 3 and gives [1,2,3,4], which is the smallest possible permutation.
**Example 2**

```
Input:  q = 1, permutation = [3,2,1]
Output: [1,3,2]
```

Apply operation 2 to get [3,1,2], then operation 1 to get [1,3,2]. Both operations are now used, so 3 and 2 cannot be swapped back.
**Example 3**

```
Input:  q = 1, permutation = [2,1]
Output: [1,2]
```

The single operation swaps the two elements.

## Constraints

- `1 <= q <= 100`
- `1 <= n <= 100`
- `The array is a permutation of the integers 1 to n`

## Hints

<details><summary>Hint 1</summary>

Process values from smallest to largest, not positions from left to right.

</details>

<details><summary>Hint 2</summary>

Each value should slide left as long as the gap ahead is unused and the neighbor is bigger.

</details>

<details><summary>Hint 3</summary>

Keep a position index array so you always know where each value currently sits.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q; cin >> q;
    while (q--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        // Write your solution here.
        // Slide values 1..n left through unused gaps, smallest first.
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
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            // Write your solution here.
            // Slide values 1..n left through unused gaps, smallest first.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        a = list(map(int, input().split()))
        # Write your solution here.
        # Slide values 1..n left through unused gaps, smallest first.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);
  // Write your solution here.
  // Slide values 1..n left through unused gaps, smallest first.
}

```

## Sample test cases

**Test 1**

Input:

```
2
5
5 4 1 3 2
4
1 2 4 3
```

Expected output:

```
1 5 2 4 3
1 2 3 4
```

