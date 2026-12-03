# Unimodal Array

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: implementation, simulation · Category: CF strings

> Validating that an array rises, then stays flat, then falls, using a single forward moving phase pointer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-831a-unimodal-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-831a-unimodal-array

## Problem Statement

You are given an array of n integers. The array is called unimodal if it can be split into three parts in order. First a part that strictly increases, then a part that stays constant, then a part that strictly decreases. Either the increasing part or the decreasing part, or both, can be missing entirely. You need to decide if the given array fits this shape.

![An array is unimodal when it rises, then stays flat, then falls, with any of the parts optionally missing.](../images/cf-831a-unimodal-array/1786229031607-751016481.png)

*An array is unimodal when it rises, then stays flat, then falls, with any of the parts optionally missing.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether an array first strictly increases, then stays constant, then strictly decreases. |
| Input | An integer n, then n integers on the next line. |
| Output | Print YES if the array is unimodal, otherwise print NO. |
| Constraints | n is between 1 and 100. Each value is between 1 and 1000. |
| Requirements | The rising part and the falling part are both optional, but the order of the three parts can never be broken. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Single pass shape validation using a three phase state machine. |
| Difficulty | Beginner |
| Tags | Implementation, Simulation |
| Interview Focus | Modeling a shape as ordered phases and making sure the phase only ever moves forward, never backward. |

---

## Understand the Problem

Think of the array as a path that only moves in one of three directions at a time: up, flat, or down, and once it changes direction it can never go back to an earlier direction. The moment the array goes up after having gone flat or down, or goes flat again after having already gone down, the shape is broken and the array is not unimodal.

> **A Simple Way to Picture This**
> 
> Picture a mountain profile drawn from left to right. It climbs up a slope, walks along a flat ridge, then comes back down the other side. Any part of that walk is allowed to be skipped, but once you start walking downhill you can never climb back up or return to flat ground.

---

## Understand with Examples

### Example: 1 5 5 5 4 2

The array rises from 1 to 5, then stays flat at 5 for two more steps, then falls from 5 to 4 to 2. All three phases appear in the correct order, so the answer is YES.

![The array rises, then stays flat, then falls, matching the unimodal shape.](../images/cf-831a-unimodal-array/1786229034085-48338382.png)

*The array rises, then stays flat, then falls, matching the unimodal shape.*

### Example: 1 2 1 2

The array rises from 1 to 2, then falls to 1, which is fine so far, but then it rises again from 1 to 2. Rising a second time after already falling breaks the rule, so the answer is NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The array only ever needs to be scanned once from left to right, comparing each value to the one before it.  
>   
> Observation 2: At any point we are in exactly one of three phases: rising, flat, or falling.  
>   
> Observation 3: The phase is only allowed to move forward, rising can move to flat or falling, flat can move to falling, but falling can never move back to flat or rising.  
>   
> Observation 4: If we ever try to move backward in phase, the array is immediately not unimodal, and we can stop checking right there.

![The phase can only move forward: rising, then flat, then falling, never backward.](../images/cf-831a-unimodal-array/1786229036375-894115616.png)

*The phase can only move forward: rising, then flat, then falling, never backward.*

This turns the whole problem into tracking one phase variable while walking through the array a single time.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of split points. One split point marks where the rising part ends, and a second split point marks where the flat part ends, and everything after that must be the falling part.

### Step by step algorithm

- Try every possible pair of indices i and j, with i at or before j, as the two boundaries between the three parts.
- Check that everything from the start up to i is strictly increasing.
- Check that everything from i to j is constant.
- Check that everything from j to the end is strictly decreasing.
- If any pair of boundaries makes all three checks pass, the array is unimodal.

![Every possible pair of boundary points is tried, checking three separate segments each time.](../images/cf-831a-unimodal-array/1786229038742-157567420.png)

*Every possible pair of boundary points is tried, checking three separate segments each time.*

**python**

```python
def is_unimodal_brute(a):
    n = len(a)
    for i in range(n):
        for j in range(i, n):
            rising_ok = all(a[k] < a[k + 1] for k in range(0, i))
            flat_ok = all(a[k] == a[k + 1] for k in range(i, j))
            falling_ok = all(a[k] > a[k + 1] for k in range(j, n - 1))
            if rising_ok and flat_ok and falling_ok:
                return True
    return False


def main():
    n = int(input())
    a = list(map(int, input().split()))
    print("YES" if is_unimodal_brute(a) else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isUnimodal(int[] a) {
        int n = a.length;
        for (int i = 0; i < n; i++) {
            for (int j = i; j < n; j++) {
                boolean risingOk = true;
                for (int k = 0; k < i; k++) if (a[k] >= a[k + 1]) risingOk = false;
                boolean flatOk = true;
                for (int k = i; k < j; k++) if (a[k] != a[k + 1]) flatOk = false;
                boolean fallingOk = true;
                for (int k = j; k < n - 1; k++) if (a[k] <= a[k + 1]) fallingOk = false;
                if (risingOk && flatOk && fallingOk) return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        System.out.println(isUnimodal(a) ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isUnimodal(vector<int>& a) {
    int n = a.size();
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            bool risingOk = true;
            for (int k = 0; k < i; k++) if (a[k] >= a[k + 1]) risingOk = false;
            bool flatOk = true;
            for (int k = i; k < j; k++) if (a[k] != a[k + 1]) flatOk = false;
            bool fallingOk = true;
            for (int k = j; k < n - 1; k++) if (a[k] <= a[k + 1]) fallingOk = false;
            if (risingOk && flatOk && fallingOk) return true;
        }
    }
    return false;
}

int main() {
    int n; cin >> n;
    vector<int> a(n);
    for (int i = 0; i < n; i++) cin >> a[i];
    cout << (isUnimodal(a) ? "YES" : "NO") << "\n";
    return 0;
}
```

### Why the code is written this way

- Trying every pair of boundaries is the most direct translation of the problem statement into code.
- Each pair of boundaries re-checks all three segments from scratch, which repeats a lot of work that a single pass would avoid.
- This approach is small enough constraints here that it still finishes quickly, but it does far more comparisons than are actually needed.

---

## Analyze the Brute Force

This approach is correct because it exhaustively tries every possible way to place the two boundaries, so it can never miss a valid split.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, since there are O(n squared) boundary pairs and each pair does an O(n) check across the three segments.  
> Space: O(1) extra, beyond the input array.

With n up to 100 this brute force is still fast enough to pass, but it recomputes the same segment checks over and over for boundaries that share most of the array.

---

## Optimize the Solution

Instead of guessing boundaries and re-checking segments, we can walk through the array once and track which phase we are currently in. The moment a comparison would require moving backward in phase, the answer is already NO.

- Start in the rising phase and walk forward while each next value is strictly greater.
- Once a value stops increasing, move to the flat phase and walk forward while values stay equal.
- Once a value drops below the previous one, move to the falling phase and walk forward while values keep strictly decreasing.
- If after this single walk we have reached the last element, the array is unimodal, otherwise it is not.

---

## Optimized Solution

### Dry run for 1 5 5 5 4 2

Starting at index 0, we rise from 1 to 5, moving the pointer to index 1. Since 5 equals 5 twice more, we stay flat and move the pointer to index 3. Then 5 falls to 4 and 4 falls to 2, moving the pointer to index 5, the last index. Since the pointer reached the end, the answer is YES.

### Why This Works

Each of the three phases can only be entered once and only in this fixed order, so a single left to right walk that advances the phase whenever the current rule stops applying is enough to check the entire shape. If the walk ever gets stuck before reaching the last index, some later value broke the current phase's rule without being explained by a later phase, so the array cannot be unimodal.

![A single pointer walks forward through the rising, flat, and falling phases in one pass.](../images/cf-831a-unimodal-array/1786229041711-410587853.png)

*A single pointer walks forward through the rising, flat, and falling phases in one pass.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    i = 0
    while i + 1 < n and a[i + 1] > a[i]:
        i += 1
    while i + 1 < n and a[i + 1] == a[i]:
        i += 1
    while i + 1 < n and a[i + 1] < a[i]:
        i += 1

    print("YES" if i == n - 1 else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        int i = 0;
        while (i + 1 < n && a[i + 1] > a[i]) i++;
        while (i + 1 < n && a[i + 1] == a[i]) i++;
        while (i + 1 < n && a[i + 1] < a[i]) i++;

        System.out.println(i == n - 1 ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n; cin >> n;
    vector<int> a(n);
    for (int i = 0; i < n; i++) cin >> a[i];

    int i = 0;
    while (i + 1 < n && a[i + 1] > a[i]) i++;
    while (i + 1 < n && a[i + 1] == a[i]) i++;
    while (i + 1 < n && a[i + 1] < a[i]) i++;

    cout << (i == n - 1 ? "YES" : "NO") << "\n";
    return 0;
}
```

---

## Further Optimization (If Possible)

The single pass solution already looks at each element a constant number of times, so there is no algorithmic work left to remove. With n capped at 100 the difference between this and the brute force would not matter for speed here, but the single pass version is the version that actually reflects how the shape should be checked.

> **Why There Is Nothing Left to Squeeze**
> 
> Every element is visited by exactly one of the three while loops before the pointer moves past it, so the total work across the whole walk is already proportional to n, which is the best possible since every element must be looked at at least once.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every boundary pair) | O(n cubed) | O(1) | Correct, but repeats segment checks that a single pass avoids entirely. |
| Optimized (single pass phase tracking) | O(n) | O(1) | The expected answer, matches how a person would actually check the shape by eye. |

---

## Key Takeaways

The core idea is representing the allowed shape as an ordered set of phases and only ever letting the phase move forward while scanning the array once.

### Common Mistakes

- Allowing the phase to move backward, for example accepting a rise after a fall has already started.
- Forgetting that the rising and falling parts are both optional, so an all constant array is still unimodal.
- Comparing values with a non strict inequality where the problem requires a strict one, or the reverse.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | A single element is always unimodal, since none of the three phases are needed. |
| All values equal | The array is unimodal, using only the flat phase. |
| Strictly increasing only | Unimodal, the falling phase is simply never entered. |
| A rise after a fall | Not unimodal, the phase would have to move backward. |

### Interview Tips

Framing the array as phases that can only move forward is the cleanest way to explain this solution out loud. It also naturally leads into the single pass implementation without needing to think about boundaries at all.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can we avoid checking every boundary pair, think about tracking one phase variable during a single pass.  
> If they say what if the flat part were not allowed, think about merging the flat phase check directly into the falling phase check.  
> If they say what if strictness of the inequalities changed, think about how each while loop condition would flip.

### Interview Follow up Questions

- How would the solution change if the flat middle part were not allowed at all?
- Can you identify the actual boundary indices instead of just answering yes or no?
- What would change if the array needed to be unimodal in reverse, valley shaped instead of mountain shaped?

### Pattern Connections

- Any problem that validates a sequence against an ordered set of phases, such as validating a mountain array.
- State machine style validation where only forward transitions between states are legal.
- Single pass simulation problems where a pointer only ever advances, never resets.

> **Complexity Summary**
> 
> The optimized solution runs in O(n) time and O(1) extra space, visiting each element once across the three phases.

---

## Final Summary

- Pattern: single pass phase tracking to validate an ordered shape.
- Core Idea: walk forward through rising, then flat, then falling phases, and the phase can never move backward.
- Time: O(n) for the optimized method. O(n cubed) for the brute force boundary search.
- Space: O(1) extra for both methods.
- Most Important Observation: both the rising and falling parts are optional, only the order of phases is fixed.
- Interview Difficulty: easy, a clean introduction to phase based single pass validation.
- One line memory trick: let one pointer climb, flatten, then fall, and check it reaches the end.

---

# Practice in the code editor

## Problem

An array of integers is unimodal if:
- it is strictly increasing in the beginning;
- after that it is constant;
- after that it is strictly decreasing.

The first block (increasing) and the last block (decreasing) may be absent. It is allowed that both of these blocks are absent.

For example, the following three arrays are unimodal: [5, 7, 11, 11, 2, 1], [4, 4, 2], [7], but the following three are not unimodal: [5, 5, 6, 6, 1], [1, 2, 1, 2], [4, 5, 5, 6].

Write a program that checks if an array is unimodal.

Notes:
- The parts must appear in this exact order: first increasing, then constant, then decreasing. Once the array stops increasing it can never increase again, and once it starts decreasing it can never stay equal or increase again.
- An array with a single element is unimodal.

Input format:
The first line contains a single integer n, the number of elements. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format:
Print YES if the given array is unimodal, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 6, a = [1,5,5,5,4,2]
Output: YES
```

The array strictly increases from 1 to 5, stays constant at 5, 5, 5, and then strictly decreases to 4 and 2.
**Example 2**

```
Input:  n = 4, a = [1,2,1,2]
Output: NO
```

The array increases from 1 to 2, decreases to 1, and then increases again to 2. Increasing after the decreasing part is not allowed.
**Example 3**

```
Input:  n = 7, a = [3,3,3,3,3,3,3]
Output: YES
```

The whole array is the constant block, and both the increasing and the decreasing blocks are absent.

## Constraints

- `1 <= n <= 100`
- `1 <= a_i <= 1000`

## Hints

<details><summary>Hint 1</summary>

Track which of the three phases, rising, flat, or falling, you are currently in.

</details>

<details><summary>Hint 2</summary>

The phase is only allowed to move forward: rising to flat to falling, never backward.

</details>

<details><summary>Hint 3</summary>

If the walk finishes at the last index without getting stuck, the array is unimodal.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n; cin >> n;
    vector<int> a(n);
    for (int i = 0; i < n; i++) cin >> a[i];

    // Write your solution here.
    // Walk forward through rising, flat, then falling phases.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
        // Walk forward through rising, flat, then falling phases.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Walk forward through rising, flat, then falling phases.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.
// Walk forward through rising, flat, then falling phases.

```

## Sample test cases

**Test 1**

Input:

```
6
1 5 5 5 4 2
```

Expected output:

```
YES
```
**Test 2**

Input:

```
5
10 20 30 20 10
```

Expected output:

```
YES
```
**Test 3**

Input:

```
4
1 2 1 2
```

Expected output:

```
NO
```
**Test 4**

Input:

```
7
3 3 3 3 3 3 3
```

Expected output:

```
YES
```

