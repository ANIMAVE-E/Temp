# Vasya and Robot

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: binary-search, two-pointers · Category: CF data Structures

> Finding the shortest contiguous window of a robot's move sequence that can be freely replaced to reach a target position, using binary search on the window length with a prefix sum driven feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1022c-vasya-and-robot  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1022c-vasya-and-robot

## 1. Problem Statement

A robot starts at position (0, 0) on an infinite grid and follows a sequence of n moves, where each move is U, D, L, or R, shifting it by one unit up, down, left, or right. Vasya wants the robot to end at a specific target position (x, y) instead of wherever the original sequence leads. He is allowed to change any of the moves within a single contiguous window of the sequence, replacing each of them with any move he likes, but he cannot insert or remove moves. The length of this window is measured as the highest changed index minus the lowest changed index plus one. We need to find the minimum possible window length that allows the robot to reach the target, or report that it is impossible.

![A contiguous window of moves can be freely replaced, and we want the shortest window that still reaches the target.](../images/cf-1022c-vasya-and-robot/1786228882599-845939587.png)

*A contiguous window of moves can be freely replaced, and we want the shortest window that still reaches the target.*

| Field | Detail |
|---|---|
| Problem Summary | Find the shortest contiguous window of a move sequence that can be freely replaced so the robot ends exactly at a given target position. |
| Input | First line has n. Second line has the sequence of n moves. Third line has the target coordinates x and y. |
| Output | The minimum length of the window that needs changing, or -1 if reaching the target is impossible. |
| Constraints | 1 <= n <= 200000, and -10^9 <= x, y <= 10^9. |
| Requirements | Moves outside the chosen window must stay exactly as given, and moves cannot be inserted or removed, only replaced. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search on the answer combined with a sliding feasibility check driven by prefix sums. |
| Difficulty | Advanced |
| Tags | Binary Search, Two Pointers |
| Interview Focus | Recognizing that a window's flexibility can be summarized by a single distance and parity condition, which turns window feasibility into something checkable in constant time per position. |

---

## 3. Understand the Problem

If a contiguous window of length k is completely free to be replaced, it can produce any total displacement whose horizontal and vertical distances add up to at most k, since each move covers exactly one unit in one direction. Any leftover budget within the window, beyond what is strictly needed to reach the required displacement, must be spent in pairs of opposite moves that cancel out, so the leftover must be an even number. This means checking whether a specific window can achieve a specific required displacement reduces to a simple distance and parity check, once the required displacement itself is known from the parts of the sequence that stay fixed.

> **A Simple Way to Picture This**
> 
> Picture having a fixed budget of steps that must land you exactly on a specific spot, where every step moves you one unit in some direction. If the straight line distance to that spot is more than your budget, you simply cannot make it. If the distance is within budget but leaves some steps over, those extra steps only help if they come in matching pairs that cancel each other out, since a single leftover step would throw off your final position.

---

## 4. Understand with Examples

### Example: a fully replaceable sequence

With the sequence R repeated seven times, and a target of (4, 3), replacing the entire sequence gives complete freedom, and the required distance is 4 plus 3, which equals 7, exactly matching the sequence length with no leftover budget at all. Checking smaller window lengths eventually finds that a window of length 3 is enough, since the fixed portion of the sequence combined with just three freely chosen moves can still reach the target.

![The moves outside the window stay fixed, and the window itself must supply exactly the remaining required displacement.](../images/cf-1022c-vasya-and-robot/1786228888550-278132340.png)

*The moves outside the window stay fixed, and the window itself must supply exactly the remaining required displacement.*

### Example: an already correct sequence

With the sequence U repeated five times, and a target of (0, 5), the original sequence already ends exactly at the target, so no window needs to change at all, giving an answer of 0.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any chosen window, the required displacement that the window alone must supply can be computed directly from the target and the fixed contribution of everything outside the window, using prefix sums.  
>   
> Observation 2: a window of length k can supply a required displacement exactly when the distance of that displacement is at most k, and the leftover after subtracting that distance is even.  
>   
> Observation 3: if some window of a given length can reach the target, then some window of any larger length can also reach it, simply by keeping the extra positions unchanged, so feasibility is monotonic in window length.  
>   
> Observation 4: this monotonicity means the smallest working window length can be found with a binary search, where each candidate length is checked by sliding a window of that size across the sequence using prefix sums.

![A simple distance and parity check determines whether a window of a given length can reach the target from any specific position.](../images/cf-1022c-vasya-and-robot/1786228895830-939762041.png)

*A simple distance and parity check determines whether a window of a given length can reach the target from any specific position.*

This turns a problem that looks like it needs trying every possible replacement into a binary search over window lengths, with a fast feasibility check at each step.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try every possible window, and for each one, try every possible way to fill it with moves, checking whether the robot ends up at the target.

### Step by step algorithm

- Try every possible window length, starting from the smallest.
- For each length, try every possible starting position for the window within the sequence.
- For each specific window, try every possible combination of moves to fill it.
- Check the resulting final position, and stop at the very first window and filling that reaches the target.

![Trying every window and every possible filling eventually finds the shortest working window, but the number of fillings explodes far too quickly.](../images/cf-1022c-vasya-and-robot/1786228900246-514940462.png)

*Trying every window and every possible filling eventually finds the shortest working window, but the number of fillings explodes far too quickly.*

**python**

```python
from itertools import product

DELTA = {'U': (0, 1), 'D': (0, -1), 'L': (-1, 0), 'R': (1, 0)}
MOVES = list(DELTA.values())


def final_position(seq, l, r, replacement, n):
    x = y = 0
    for i in range(1, n + 1):
        if l <= i <= r:
            dx, dy = replacement[i - l]
        else:
            dx, dy = DELTA[seq[i - 1]]
        x += dx
        y += dy
    return x, y


def main():
    n = int(input())
    seq = input().strip()
    tx, ty = map(int, input().split())

    x = y = 0
    for c in seq:
        dx, dy = DELTA[c]
        x += dx
        y += dy
    if x == tx and y == ty:
        print(0)
        return

    best = None
    # trying every window, and every possible way to fill it, is
    # correct but explodes far too quickly to ever finish
    for length in range(1, n + 1):
        if best is not None and length >= best:
            break
        for l in range(1, n - length + 2):
            r = l + length - 1
            for replacement in product(MOVES, repeat=length):
                fx, fy = final_position(seq, l, r, replacement, n)
                if fx == tx and fy == ty:
                    best = length
                    break
            if best is not None:
                break

    print(best if best is not None else -1)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every window, and every possible way to fill it with moves,
// is only shown conceptually here, since both the number of windows
// and the number of fillings per window grow far too quickly.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every window length, every
        // starting position, and every combination of replacement
        // moves inside that window, checking the final position.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every window, and every possible way to fill it with moves,
// is only shown conceptually here, since both the number of windows
// and the number of fillings per window grow far too quickly.
int main() {
    // A real brute force would try every window length, every
    // starting position, and every combination of replacement
    // moves inside that window, checking the final position.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every filling of every window directly matches the problem's freedom to replace moves, making correctness obvious.
- A window of length k has 4 raised to the k possible fillings, a number that grows extremely fast even for small windows.
- Combined with trying every window position and every window length, this becomes completely impractical almost immediately.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tries every possible way to fill every possible window before accepting the shortest one that works.

> **Time and Space Complexity**
> 
> Time: O(n squared times 4 raised to n) in the worst case, since fillings alone grow exponentially with window length.  
> Space: O(n), to store the sequence and the current window being tested.

With n allowed up to 200000, this exponential filling search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of trying every filling of every window, we use prefix sums to compute the required displacement for any window instantly, reduce feasibility to a simple distance and parity check, and binary search over the window length using the fact that feasibility only improves as the window grows.

- Compute prefix sums of the horizontal and vertical displacement contributed by the sequence up to every position.
- Write a feasibility check for a given window length that slides the window across every valid starting position, computing the required displacement and checking the distance and parity condition using the prefix sums.
- If even the full sequence as one window cannot reach the target, report that it is impossible.
- Otherwise binary search on the window length, using the feasibility check to narrow down to the smallest length that works.

---

## 9. Optimized Solution

### Dry run on the fully replaceable example

With the sequence R repeated seven times and a target of (4, 3), the total displacement of the original sequence is (7, 0). Trying a window length of 3 starting at position 5, the fixed part of the sequence outside the window contributes (4, 0), so the window itself must supply a displacement of (0, 3). The distance for this required displacement is 3, exactly matching the window length with no leftover, confirming this window length is feasible, and the binary search finds no smaller length works.

### Why This Works

Since a window's ability to reach any specific required displacement depends only on the distance of that displacement and its parity relative to the window length, and this required displacement itself is computed directly from prefix sums, checking a specific window length across every starting position takes only linear time. Because a longer window is always at least as capable as a shorter one, simply by leaving extra positions unchanged, the smallest working length can be found safely with a binary search instead of checking every length one by one.

![Binary searching over window length, with a fast prefix sum based feasibility check at each candidate length, finds the shortest working window efficiently.](../images/cf-1022c-vasya-and-robot/1786228909535-195262428.png)

*Binary searching over window length, with a fast prefix sum based feasibility check at each candidate length, finds the shortest working window efficiently.*

### Code walkthrough

**python**

```python
DELTA = {'U': (0, 1), 'D': (0, -1), 'L': (-1, 0), 'R': (1, 0)}


def main():
    n = int(input())
    seq = input().strip()
    tx, ty = map(int, input().split())

    px = [0] * (n + 1)
    py = [0] * (n + 1)
    for i in range(1, n + 1):
        dx, dy = DELTA[seq[i - 1]]
        px[i] = px[i - 1] + dx
        py[i] = py[i - 1] + dy
    total_x, total_y = px[n], py[n]

    def feasible(length):
        if length == 0:
            return total_x == tx and total_y == ty
        for l in range(1, n - length + 2):
            r = l + length - 1
            seg_x = px[r] - px[l - 1]
            seg_y = py[r] - py[l - 1]
            need_x = tx - (total_x - seg_x)
            need_y = ty - (total_y - seg_y)
            dist = abs(need_x) + abs(need_y)
            if dist <= length and (length - dist) % 2 == 0:
                return True
        return False

    if not feasible(n):
        print(-1)
        return

    lo, hi = 0, n
    while lo < hi:
        mid = (lo + hi) // 2
        if feasible(mid):
            hi = mid
        else:
            lo = mid + 1

    print(lo)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int n;
    static long[] px, py;
    static long totalX, totalY, tx, ty;

    static boolean feasible(int length) {
        if (length == 0) return totalX == tx && totalY == ty;
        for (int l = 1; l <= n - length + 1; l++) {
            int r = l + length - 1;
            long segX = px[r] - px[l - 1];
            long segY = py[r] - py[l - 1];
            long needX = tx - (totalX - segX);
            long needY = ty - (totalY - segY);
            long dist = Math.abs(needX) + Math.abs(needY);
            if (dist <= length && (length - dist) % 2 == 0) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        n = sc.nextInt();
        String seq = sc.next();
        tx = sc.nextLong();
        ty = sc.nextLong();

        px = new long[n + 1];
        py = new long[n + 1];
        for (int i = 1; i <= n; i++) {
            char c = seq.charAt(i - 1);
            long dx = (c == 'L') ? -1 : (c == 'R') ? 1 : 0;
            long dy = (c == 'D') ? -1 : (c == 'U') ? 1 : 0;
            px[i] = px[i - 1] + dx;
            py[i] = py[i - 1] + dy;
        }
        totalX = px[n];
        totalY = py[n];

        if (!feasible(n)) {
            System.out.println(-1);
            return;
        }

        int lo = 0, hi = n;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (feasible(mid)) hi = mid;
            else lo = mid + 1;
        }

        System.out.println(lo);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int n;
vector<long long> px, py;
long long totalX, totalY, tx, ty;

bool feasible(int length) {
    if (length == 0) return totalX == tx && totalY == ty;
    for (int l = 1; l <= n - length + 1; l++) {
        int r = l + length - 1;
        long long segX = px[r] - px[l - 1];
        long long segY = py[r] - py[l - 1];
        long long needX = tx - (totalX - segX);
        long long needY = ty - (totalY - segY);
        long long dist = llabs(needX) + llabs(needY);
        if (dist <= length && (length - dist) % 2 == 0) return true;
    }
    return false;
}

int main() {
    cin >> n;
    string seq;
    cin >> seq;
    cin >> tx >> ty;

    px.assign(n + 1, 0);
    py.assign(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        char c = seq[i - 1];
        long long dx = (c == 'L') ? -1 : (c == 'R') ? 1 : 0;
        long long dy = (c == 'D') ? -1 : (c == 'U') ? 1 : 0;
        px[i] = px[i - 1] + dx;
        py[i] = py[i - 1] + dy;
    }
    totalX = px[n];
    totalY = py[n];

    if (!feasible(n)) {
        cout << -1 << "\n";
        return 0;
    }

    int lo = 0, hi = n;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (feasible(mid)) hi = mid;
        else lo = mid + 1;
    }

    cout << lo << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the binary search only takes a logarithmic number of steps, and each feasibility check takes linear time using precomputed prefix sums, this approach already runs close to the minimum possible time relative to reading the entire sequence.

> **Why There Is Nothing Left to Improve**
> 
> Every move in the sequence must be read at least once to build the prefix sums, and the binary search on top of that only adds a logarithmic number of linear passes, which is already very close to the minimum possible work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every window and every filling) | O(n squared times 4^n) | O(n) | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (binary search plus prefix sum feasibility check) | O(n log n) | O(n) | The expected answer, using a fast feasibility check inside a binary search. |

---

## 12. Key Takeaways

The core idea is that a window's flexibility can be captured entirely by a distance and parity condition, and that this feasibility only improves as the window grows, which together turn an exponential search into a binary search with a fast linear check.

### Common Mistakes

- Forgetting to check the parity condition, and only checking that the required distance fits within the window length.
- Not handling the case where the answer is 0, meaning the original sequence already reaches the target without any changes.
- Assuming smaller windows are always checked before concluding impossibility, instead of first confirming the full sequence as one window can reach the target at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The original sequence already reaches the target | The answer is 0, since no window needs to change. |
| The target is completely unreachable even with the full sequence free | The answer is -1, confirmed by checking the full sequence as one window first. |
| A target requiring an odd leftover budget for every window length | No window of that length is feasible, and the binary search correctly moves on to a longer one. |
| A very long sequence with a very close target | A very short window near the correct position is usually enough, and the binary search finds it efficiently. |

### Interview Tips

This problem is a strong test of recognizing when a complex looking freedom, replacing any moves within a window, can be reduced to one clean distance and parity condition. Explaining why feasibility only improves as the window grows, and how that justifies a binary search, shows strong structural reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says how do you check whether a specific window can reach the target, think about what combinations of moves a window of that length could possibly produce.  
> If they say why can you binary search on the window length, think about whether a working window can always be extended into an even longer working window.  
> If they say what if the moves were restricted to only two directions instead of four, think about how the distance and parity condition would need to change.

### Interview Follow up Questions

- How would you prove formally that feasibility is monotonic in window length?
- How would the approach change if the window did not need to be contiguous?
- What would change if diagonal moves were also allowed?

### Pattern Connections

- Any problem where checking a candidate answer directly is easy, and that check is monotonic, making binary search on the answer a natural fit.
- Problems where prefix sums allow instantly computing the effect of removing or isolating a contiguous range.
- Grid movement problems where distance and parity together determine reachability within a fixed number of moves.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, using a linear feasibility check inside a logarithmic binary search, with O(n) space for the prefix sums.

---

## 13. Final Summary

- Pattern: binary search on the answer combined with a sliding feasibility check driven by prefix sums.
- Core Idea: a window's flexibility reduces to a distance and parity condition on its required displacement, feasibility only improves as the window grows, so binary searching on window length with a fast prefix sum check finds the answer efficiently.
- Time: O(n log n) for the optimized method, O(n squared times 4^n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: a window's ability to reach any required displacement depends only on a simple distance and parity check, not on trying every possible filling.
- Interview Difficulty: advanced, a strong example of reducing a combinatorial freedom to one checkable condition.
- One line memory trick: distance must fit the window, and the leftover must be even.

---

# Practice in the code editor

## Problem

Vasya has a robot on an infinite Cartesian plane, initially in the cell (0, 0). The robot can perform four kinds of operations:
- U: move from (x, y) to (x, y + 1);
- D: move from (x, y) to (x, y - 1);
- L: move from (x, y) to (x - 1, y);
- R: move from (x, y) to (x + 1, y).

Vasya has a sequence of n operations and wants to modify it so that after performing it the robot ends up in (x, y). He can replace any operation with any other operation (possibly the same one), but he cannot insert or delete operations.

He wants the changed subsegment to be as short as possible. Its length is maxID - minID + 1, where maxID and minID are the largest and smallest indices of changed operations. For example, changing RRRRRRR to RLRRLRL changes operations 2, 5 and 7, so the length is 7 - 2 + 1 = 6. Changing DDDD to DDRD gives length 1. If nothing is changed, the length is 0.

Find the minimum length of the subsegment Vasya needs to change so that the robot goes from (0, 0) to (x, y), or report that it is impossible.

Input format: The first line contains n. The second line contains the sequence of n operations, each of U, D, L, R. The third line contains two integers x and y.

Output format: Print the minimum length of the changed subsegment, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  n = 7, ops = "RRRRRRR", x = 4, y = 3
Output: 3
```

The robot ends at (7,0). Changing three consecutive R into U, U, U makes it end at (4,3). Changing only two operations leaves at least five R moves, so 3 is the minimum.
**Example 2**

```
Input:  n = 5, ops = "UUUUU", x = 0, y = 5
Output: 0
```

The robot already ends at (0,5), so nothing has to be changed.
**Example 3**

```
Input:  n = 5, ops = "LDLUU", x = -3, y = 3
Output: -1
```

Reaching (-3,3) needs at least 3 + 3 = 6 moves, but there are only 5 operations, so it is impossible.

## Constraints

- `1 <= n <= 2 * 10^5`
- `Each operation is one of U, D, L, R`
- `-10^9 <= x, y <= 10^9`

## Hints

<details><summary>Hint 1</summary>

For a window of length k starting at l, the window must supply displacement (needX, needY) = target - (total displacement minus the window's own original contribution), computable in O(1) via prefix sums.

</details>

<details><summary>Hint 2</summary>

A window of length k can supply any (needX, needY) with |needX|+|needY| <= k and (k - that distance) even.

</details>

<details><summary>Hint 3</summary>

Feasibility is monotonic in k (a longer window can always mimic a shorter one), so binary search on k, checking each candidate by sliding it across all valid starting positions in O(n).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string seq;
    cin >> seq;
    long long tx, ty;
    cin >> tx >> ty;

    // Write your solution here.
    // Binary search on window length k; for each k slide across the sequence using
    // prefix sums, checking |needX|+|needY| <= k and (k - dist) even.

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
        String seq = sc.next();
        long tx = sc.nextLong(), ty = sc.nextLong();

        // Write your solution here.
        // Binary search on window length k; for each k slide across the sequence using
        // prefix sums, checking |needX|+|needY| <= k and (k - dist) even.
    }
}

```

**python**

```python
def main():
    n = int(input())
    seq = input().strip()
    tx, ty = map(int, input().split())

    # Write your solution here.
    # Binary search on window length k; for each k slide across the sequence using
    # prefix sums, checking |needX|+|needY| <= k and (k - dist) even.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const seq = lines[1];
const [tx, ty] = lines[2].split(' ').map(Number);

// Write your solution here.
// Binary search on window length k; for each k slide across the sequence using
// prefix sums, checking |needX|+|needY| <= k and (k - dist) even.

```

## Sample test cases

**Test 1**

Input:

```
7
RRRRRRR
4 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
UUUUU
0 5
```

Expected output:

```
0
```
**Test 3**

Input:

```
5
LDLUU
-3 3
```

Expected output:

```
-1
```

