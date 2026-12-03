# World Cup

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: math, binary-search, simulation · Category: CF data Structures

> Finding which of n cyclically arranged entrances finally admits a person, using a direct ceiling division formula instead of simulation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-996b-world-cup  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-996b-world-cup

## 1. Problem Statement

Allen wants to enter a fan zone with n entrances arranged in a circle. Each entrance starts with its own queue of people, and every entrance lets exactly one person from its queue in every minute, regardless of where Allen is standing. Allen starts at the first entrance, and every minute he is not the very next person let in, he moves to the back of the next entrance's queue, cycling back to the first entrance after the last one. We need to determine which entrance finally lets Allen in.

![Every entrance processes its queue every minute, and Allen cycles through entrances until one finally admits him.](../images/cf-996b-world-cup/1786228963553-417632569.png)

*Every entrance processes its queue every minute, and Allen cycles through entrances until one finally admits him.*

| Field | Detail |
|---|---|
| Problem Summary | Determine which entrance finally admits Allen, given that every entrance processes one person per minute regardless of where Allen currently stands. |
| Input | An integer n, then a line with n integers, the initial queue sizes, not including Allen. |
| Output | The number of the entrance Allen finally enters through, 1-indexed. |
| Constraints | n is between 2 and 100000, and each queue size is between 0 and one billion. |
| Requirements | Every entrance processes exactly one person every single minute, whether or not Allen happens to be standing there. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct formula using ceiling division instead of simulation. |
| Difficulty | Beginner to Intermediate |
| Tags | Math, Binary Search, Simulation |
| Interview Focus | Recognizing that Allen's visit times to each entrance follow a fixed, predictable pattern, letting each entrance's outcome be computed directly instead of simulated minute by minute. |

---

## 3. Understand the Problem

Since every entrance processes one person every minute regardless of Allen's location, by the time t minutes have passed, every entrance's queue has shrunk by exactly t people, down to a minimum of zero. Allen visits entrance i, using zero indexed positions, at the absolute minutes i, i plus n, i plus two times n, and so on, once per full cycle around all the entrances. Allen is admitted at entrance i during his visit at time t exactly when that entrance's original queue size is already at most t, meaning it has already fully caught up. Finding the smallest number of full cycles needed for this to happen, for every entrance, and picking whichever entrance needs the fewest cycles, tells us directly which entrance Allen uses, with ties broken by whichever entrance comes first in the cycle.

> **A Simple Way to Picture This**
> 
> Picture every entrance as its own countdown clock, ticking down once every minute no matter what. Allen only checks in on a given entrance's clock once per lap around the circle. Whichever entrance's clock reaches zero soonest, counted only at the specific moments Allen actually checks in on it, is the one that lets him through.

---

## 4. Understand with Examples

### Example: queues 2, 3, 2, 0

Entrance 3, zero indexed as position 2, starts with a queue of 2, and Allen's first visit there happens at minute 2, by which point the queue has already shrunk by 2, exactly emptying it, so Allen is admitted on his very first visit, needing zero extra full cycles. Entrance 4, zero indexed as position 3, starts already empty, and Allen's first visit there is at minute 3, also needing zero extra cycles. Since entrance 3 comes first in Allen's path, he enters there, matching the expected output.

![Both entrance 3 and entrance 4 could admit Allen on the first pass, but entrance 3 comes first in his path.](../images/cf-996b-world-cup/1786228968740-744790067.png)

*Both entrance 3 and entrance 4 could admit Allen on the first pass, but entrance 3 comes first in his path.*

### Example: queues 10, 10

Both entrances start with equally large queues, and by symmetry, Allen needs exactly the same number of full cycles at either one. Since ties are broken by whichever comes first, Allen ends up entering through the first entrance, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every entrance's queue shrinks by exactly one person every minute, entirely independent of where Allen currently stands.  
>   
> Observation 2: Allen visits a specific entrance only once per full cycle around all the entrances, at a predictable, evenly spaced set of minutes.  
>   
> Observation 3: For a given entrance, the number of full cycles needed before its queue has fully caught up to one of Allen's visits can be computed directly using a ceiling division, without simulating minute by minute.  
>   
> Observation 4: Comparing the number of cycles needed across every entrance, and breaking ties by whichever entrance comes first, directly identifies the entrance Allen finally uses.

![Each entrance's required number of cycles can be computed directly using ceiling division, avoiding any minute by minute simulation.](../images/cf-996b-world-cup/1786228974130-939814354.png)

*Each entrance's required number of cycles can be computed directly using ceiling division, avoiding any minute by minute simulation.*

This means the whole problem reduces to a single pass over the entrances, computing a small formula for each one.

---

## 6. Brute Force Solution

A much slower way to think about this is to simulate the process minute by minute directly, decreasing every queue and moving Allen forward until his current entrance is finally ready to admit him.

### Step by step algorithm

- Track Allen's current entrance position, starting at the first one.
- Each minute, check whether Allen's current entrance has an empty queue, meaning he gets admitted.
- If not, decrease every entrance's queue by one, and move Allen to the next entrance in the cycle.
- Repeat until Allen is finally admitted somewhere.

![Simulating minute by minute is far too slow once queue sizes can reach close to one billion.](../images/cf-996b-world-cup/1786228979738-687241847.png)

*Simulating minute by minute is far too slow once queue sizes can reach close to one billion.*

**python**

```python
def solve_small(n, a):
    queues = a[:]
    minute = 0
    position = 0
    while True:
        if queues[position] == 0:
            return position + 1
        queues = [max(0, q - 1) for q in queues]
        position = (position + 1) % n
        minute += 1


def main():
    n = int(input())
    a = list(map(int, input().split()))
    print(solve_small(n, a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Simulating minute by minute is only shown conceptually here, since
// queues can start close to one billion, making direct simulation
// far too slow.
public class Main {
    public static void main(String[] args) {
        // A real brute force would simulate every minute, decreasing
        // every queue by one and moving Allen forward until his current
        // queue is empty. See the optimized solution for the actual
        // working approach.
    }
}
```

**cpp**

```cpp
// Simulating minute by minute is only shown conceptually here, since
// queues can start close to one billion, making direct simulation
// far too slow.
int main() {
    // A real brute force would simulate every minute, decreasing
    // every queue by one and moving Allen forward until his current
    // queue is empty. See the optimized solution for the actual
    // working approach.
    return 0;
}
```

### Why the code is written this way

- Simulating minute by minute directly matches the problem's description, making correctness easy to verify on small inputs.
- This requires tracking every queue and updating them every single minute, which becomes extremely slow as queue sizes grow.
- With queue sizes up to one billion, this approach could require an enormous number of simulated minutes, making it impractical.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely simulates the exact process described and stops the moment Allen is actually admitted.

> **Time and Space Complexity**
> 
> Time: O(the total number of minutes needed times n), since every minute requires updating every entrance's queue.  
> Space: O(n), for storing every entrance's current queue size.

With queue sizes up to one billion, the number of minutes needed before Allen is admitted can itself be enormous, making this direct simulation far too slow.

---

## 8. Optimize the Solution

Instead of simulating minute by minute, we directly compute, for every entrance, how many full cycles are needed before that entrance's queue has caught up to one of Allen's visits, using a ceiling division formula, and then pick the entrance requiring the fewest cycles.

- For each entrance, compute how far its original queue size exceeds its own zero indexed position in the cycle.
- If this excess is zero or negative, the entrance is ready on Allen's very first visit, requiring zero extra cycles.
- Otherwise, compute the number of extra full cycles needed using a ceiling division of this excess by the number of entrances.
- Track the entrance requiring the fewest cycles, breaking ties by whichever entrance comes first, and report it as the final answer.

---

## 9. Optimized Solution

### Dry run for queues 5, 2, 6, 5, 7, 4

Computing the required cycles for each entrance directly, positions 0 through 4 each need exactly 1 extra cycle, while position 5, with a queue of 4 and its own zero indexed position also being 5, has an excess of negative one, meaning zero extra cycles are needed, since it is already ready on the very first visit. Since this is the smallest requirement found, Allen enters through this entrance, matching the expected output of entrance 6.

### Why This Works

Since every entrance's queue shrinks by exactly one person every minute regardless of Allen's position, and Allen only checks a given entrance once per full cycle, directly computing how many cycles are needed for each entrance to catch up gives the exact same result as simulating minute by minute, without ever needing to actually step through each minute individually.

![Computing the required number of cycles directly for every entrance replaces a potentially enormous minute by minute simulation.](../images/cf-996b-world-cup/1786228988120-708000841.png)

*Computing the required number of cycles directly for every entrance replaces a potentially enormous minute by minute simulation.*

### Code walkthrough

**python**

```python
import math


def main():
    n = int(input())
    a = list(map(int, input().split()))

    best_rounds = None
    best_entrance = -1

    for i in range(n):
        # Allen visits entrance i at absolute minutes i, i+n, i+2n, ...
        # by minute t, that queue has already let t people through
        diff = a[i] - i
        rounds_needed = max(0, math.ceil(diff / n))
        if best_rounds is None or rounds_needed < best_rounds:
            best_rounds = rounds_needed
            best_entrance = i

    print(best_entrance + 1)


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
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        long bestRounds = Long.MAX_VALUE;
        int bestEntrance = -1;

        for (int i = 0; i < n; i++) {
            long diff = a[i] - i;
            long roundsNeeded = diff <= 0 ? 0 : (diff + n - 1) / n; // ceiling division
            if (roundsNeeded < bestRounds) {
                bestRounds = roundsNeeded;
                bestEntrance = i;
            }
        }

        System.out.println(bestEntrance + 1);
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
    vector<long long> a(n);
    for (auto& v : a) cin >> v;

    long long bestRounds = LLONG_MAX;
    int bestEntrance = -1;

    for (int i = 0; i < n; i++) {
        long long diff = a[i] - i;
        long long roundsNeeded = diff <= 0 ? 0 : (diff + n - 1) / n;
        if (roundsNeeded < bestRounds) {
            bestRounds = roundsNeeded;
            bestEntrance = i;
        }
    }

    cout << bestEntrance + 1 << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already computes the answer using a single pass through the entrances, with only a constant amount of arithmetic per entrance, which is already the minimum possible work, since every entrance's queue size must be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every entrance's queue size must be looked at at least once to determine how many cycles it needs, and the optimized method already achieves this with a single linear pass and constant time arithmetic per entrance.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate minute by minute) | O(minutes needed times n) | O(n) | Far too slow once queue sizes approach one billion. |
| Optimized (direct ceiling division formula) | O(n) | O(1) extra | The expected answer, computing each entrance's requirement directly. |

---

## 12. Key Takeaways

The core idea is recognizing that Allen's visit pattern to each entrance is completely predictable, letting the number of required cycles be computed directly with a formula instead of simulated step by step.

### Common Mistakes

- Simulating minute by minute directly, which becomes far too slow once queue sizes grow large.
- Forgetting to clamp the excess to zero when an entrance is already ready on the very first visit, leading to an incorrect negative cycle count.
- Breaking ties incorrectly, forgetting that the entrance appearing earliest in the cycle should win when multiple entrances need the same number of cycles.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An entrance already has an empty queue | Allen is admitted there immediately on his very first visit, needing zero extra cycles. |
| Every entrance has the exact same queue size | The tie is broken by the earliest entrance in the cycle, which is always the first one. |
| Queue sizes vary widely across entrances | The entrance requiring the fewest cycles, computed directly, wins regardless of the specific queue values. |
| n equals 2, the smallest allowed size | Only two entrances exist, and the direct formula still correctly identifies the faster one. |

### Interview Tips

This problem rewards recognizing that a seemingly step by step simulation actually follows a fully predictable pattern, letting a direct formula replace it entirely. Explaining the ceiling division clearly, and why it correctly counts full cycles needed, shows solid mathematical translation of a simulation into a formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says the queue sizes can be very large, think about whether the process actually needs to be simulated step by step, or whether a direct formula could replace it.  
> If they say why does ceiling division apply here, think about how partial progress toward completing a cycle still requires waiting for the next full visit.  
> If they say how do you handle ties correctly, think about which entrance Allen would naturally reach first if multiple entrances seem equally good.

### Interview Follow up Questions

- How would the solution change if entrances could let in more than one person per minute?
- How would you find not just the entrance, but the exact minute Allen is admitted?
- Can you adapt this approach if Allen's starting entrance were not always the first one?

### Pattern Connections

- Any problem where a process appears to require step by step simulation but actually follows a fully predictable, formula computable pattern.
- Cyclic scheduling problems in general, where an item is only checked periodically, and ceiling division determines how many full periods are needed.
- Direct formula replacement problems, where recognizing an underlying mathematical structure avoids a potentially very slow simulation.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using a single pass with a direct formula for every entrance.

---

## 13. Final Summary

- Pattern: direct formula using ceiling division instead of simulation.
- Core Idea: since every entrance's queue shrinks predictably every minute, the number of full cycles needed before Allen is admitted can be computed directly for every entrance.
- Time: O(n) for the optimized method. O(minutes needed times n) for the brute force method.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: Allen's visits to any single entrance are evenly spaced, making the number of required cycles computable with a single ceiling division.
- Interview Difficulty: intermediate, a strong example of replacing a simulation with a direct mathematical formula.
- One line memory trick: for each entrance, compute cycles needed with ceiling division, and pick the smallest, earliest winner.

---

# Practice in the code editor

## Problem

Allen wants to enter a fan zone that occupies a round square and has n entrances.

There already is a queue of a_i people in front of the i-th entrance. Each entrance allows one person from its queue to enter the fan zone in one minute.

Allen uses the following strategy to enter the fan zone:
- Initially he stands at the end of the queue in front of the first entrance.
- Each minute, if he is not allowed into the fan zone during that minute (meaning he is not the first in the queue), he leaves the current queue and stands at the end of the queue of the next entrance (or the first entrance if he leaves the last entrance).

Determine the entrance through which Allen will finally enter the fan zone.

Notes:
- The numbers a_i do not include Allen.
- Every queue lets one person in each minute, whether or not Allen is standing in it, until it becomes empty.

Input format:
The first line contains a single integer n, the number of entrances. The second line contains n integers a_1, a_2, ..., a_n, the number of people in each queue at the start, not counting Allen.

Output format:
Print a single integer, the number of the entrance through which Allen will enter the fan zone.

## Examples

**Example 1**

```
Input:  n = 4, a = [2,3,2,0]
Output: 3
```

In the first minute Allen is behind 2 people at entrance 1; one of them enters, the queues become [1,2,1,0], and Allen moves to entrance 2. In the second minute he is behind 2 people there; the queues become [0,1,0,0] and he moves to entrance 3. In the third minute the queue at entrance 3 is empty, so Allen is first and enters through entrance 3.
**Example 2**

```
Input:  n = 2, a = [10,10]
Output: 1
```

Allen walks back and forth between the two entrances. After 10 minutes both queues are empty and Allen is back at entrance 1, where he is first, so he enters through entrance 1.
**Example 3**

```
Input:  n = 6, a = [5,2,6,5,7,4]
Output: 6
```

Allen spends one minute at each of entrances 1 to 5 and is never first there: after k minutes the queue at entrance k + 1 still has 5, 1, 4, 2 and 3 people in front of him. He arrives at entrance 6 after 5 minutes, and by then its queue of 4 people has emptied, so he is first and enters through entrance 6.

## Constraints

- `2 <= n <= 10^5`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Allen visits entrance i (0-indexed) at absolute minutes i, i+n, i+2n, and so on.

</details>

<details><summary>Hint 2</summary>

By minute t, every entrance's queue has shrunk by exactly t (down to 0).

</details>

<details><summary>Hint 3</summary>

For each entrance, compute the minimum number of full cycles needed using ceiling division of (a[i] - i) by n, clamped to 0; pick the entrance needing the fewest cycles, earliest wins ties.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // For each i, rounds = max(0, ceil((a[i]-i)/n)); pick smallest rounds, earliest i wins ties.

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

        // Write your solution here.
        // For each i, rounds = max(0, ceil((a[i]-i)/n)); pick smallest rounds, earliest i wins ties.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # For each i, rounds = max(0, ceil((a[i]-i)/n)); pick smallest rounds, earliest i wins ties.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const n = parseInt(lines[0], 10);
const a = lines[1].trim().split(' ').map(Number);

// Write your solution here.
// For each i, rounds = max(0, ceil((a[i]-i)/n)); pick smallest rounds, earliest i wins ties.

```

## Sample test cases

**Test 1**

Input:

```
4
2 3 2 0
```

Expected output:

```
3
```
**Test 2**

Input:

```
2
10 10
```

Expected output:

```
1
```
**Test 3**

Input:

```
6
5 2 6 5 7 4
```

Expected output:

```
6
```

