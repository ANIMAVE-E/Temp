# Boats to Save People

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers, greedy, sorting · Category: Two Pointers

> Brute force to optimized: scanning for a partner versus two pointers pairing lightest with heaviest.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/boats-to-save-people  
Code editor: https://algorithmxlr8.io/solve-dsa/boats-to-save-people

## 1. Problem Statement

Given an array **people** representing each person's weight, and a weight **limit**, find the minimum number of boats needed to carry everyone across, where each boat can carry at most 2 people at a time and their combined weight cannot exceed limit.

![](../images/boats-to-save-people/1784887650853-305526255.png)

*Sort the weights, then pair the lightest and heaviest remaining people whenever they fit together*

| Aspect | Detail |
|---|---|
| Input | people, an array of weights, and limit, the maximum combined weight per boat (at most 2 people) |
| Output | The minimum number of boats needed to carry everyone |
| Goal | Minimize the boat count efficiently, exploiting sortedness |
| Constraints | 1 <= people.length <= 50000, 1 <= people[i] <= limit <= 30000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A greedy pairing decision: who should share a boat with whom | Sort first, then pair the lightest with the heaviest whenever possible |
| Each boat holds at most 2 people | Two pointers converging from both ends, one boat decided per step |
| The heaviest remaining person is the hardest to place | If the heaviest cannot pair with the lightest remaining person, it can pair with no one at all |

---

## 3. Understand the Problem

Given an array **people** representing each person's weight, and a weight **limit**, find the minimum number of boats needed to carry everyone across, where each boat can carry at most 2 people at a time and their combined weight cannot exceed limit.

> **Analogy: Pairing Passengers for a Weight Limited Ferry**
> 
> Like a small ferry that can carry at most 2 passengers per trip within a strict combined weight limit, trying to pair up the heaviest passenger with the lightest one whenever the two can travel together, to use as few trips as possible.

![](../images/boats-to-save-people/1784747137469-444283574.png)

*Pair the heaviest remaining person with the lightest, when their combined weight fits the limit*

---

## 4. Understand with Examples

### Example: people = [1, 2], limit = 3

| Step | Result | Why |
|---|---|---|
| 1 plus 2 equals 3, exactly fits the limit | one boat carries both | Their combined weight exactly equals the limit, which is allowed since the constraint is at most limit, not strictly less |
| Answer | 1 | Both people fit together in a single boat, the minimum possible |

### Example: people = [3, 2, 2, 1], limit = 3

| Step | Result | Why |
|---|---|---|
| Sorted: 1, 2, 2, 3. Pair 1 with 3 (sum 4, too much), so 3 goes alone | boat 1: just 3 | 3 is the heaviest person, and even the lightest remaining person cannot bring the pair under the limit, so 3 must ride alone |
| Pair 1 with 2 (sum 3, fits) | boat 2: 1 and 2 | With 3 already placed, 2 is now the heaviest remaining person, and pairing it with the lightest remaining, 1, exactly fits the limit |
| Remaining 2 goes alone | boat 3: just 2 | Only one person remains, so it trivially takes its own boat |
| Answer | 3 | 3 boats are needed in total |

### Edge case: every person's weight exactly equals the limit

When even the two lightest people together would exceed the limit, every single person must ride **alone**, needing as many boats as there are people.

---

## 5. How Should We Think?

Before scanning for arbitrary partners, notice this problem is really about the hardest person to place, the heaviest one remaining, and asking: who is their best, and only meaningful, chance at sharing a boat?

> 💡 **Building the Intuition**
> 
> Observation 1: Once the weights are sorted, the heaviest remaining person's best possible partner is always the lightest remaining person, since every other remaining person is at least as heavy and would only make the combined weight larger, never smaller.  
>   
> Observation 2: This means there is no need to search for a partner at all: either the heaviest person fits with the lightest remaining person, or they fit with no one remaining, since failing with the lightest is failing with everyone.  
>   
> Observation 3: A two-pointer scan captures this directly: check the current lightest and heaviest together; if they fit, both are placed on this boat and both pointers move inward; if they do not fit, the heaviest goes alone and only that pointer moves inward, since the lightest person still has a chance to pair with someone else later.  
>   
> Observation 4: Either way, exactly one boat is used per step, since the heaviest remaining person is always resolved, either paired or sent alone, guaranteeing the pointers converge in at most n steps total.  
>   
> Whenever a pairing decision involves "who is the hardest item to place, and is their best possible partner good enough", sort first, then use two pointers to test the extreme pairing directly, since it is always the only pairing worth checking for that hardest item.

This is a slightly different flavor of the two-pointer convergence pattern than a straightforward sum-matching or area-maximizing problem: here, the greedy decision itself, always test the extremes, is the entire algorithm, with the pointer movement encoding the outcome of that one test.

---

## 6. Brute Force Solution

For every unpaired person starting from the lightest, search through every other unpaired person to find someone heavy enough to pair with, whose combined weight still fits the limit.

### Step by step algorithm

- Sort people by weight.
- For each unpaired person, scan every other unpaired person looking for the heaviest one that still fits the limit when paired together.
- Mark both as paired if found, or just the one person if no pairing fits, and count a boat.

**python**

```python
def num_rescue_boats(people, limit):
    people.sort()
    n = len(people)
    used = [False] * n
    boats = 0
    for i in range(n):
        if used[i]:
            continue
        used[i] = True
        boats += 1
        for j in range(n - 1, i, -1):                            # scans every other unpaired person
            if not used[j] and people[i] + people[j] <= limit:
                used[j] = True
                break
    return boats


if __name__ == "__main__":
    print(num_rescue_boats([3, 2, 2, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int numRescueBoats(int[] people, int limit) {
        Arrays.sort(people);
        int n = people.length;
        boolean[] used = new boolean[n];
        int boats = 0;
        for (int i = 0; i < n; i++) {
            if (used[i]) continue;
            used[i] = true;
            boats++;
            for (int j = n - 1; j > i; j--) {                            // scans every other unpaired person
                if (!used[j] && people[i] + people[j] <= limit) {
                    used[j] = true;
                    break;
                }
            }
        }
        return boats;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numRescueBoats(new int[]{3, 2, 2, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numRescueBoats(vector<int>& people, int limit) {
    sort(people.begin(), people.end());
    int n = (int)people.size();
    vector<bool> used(n, false);
    int boats = 0;
    for (int i = 0; i < n; i++) {
        if (used[i]) continue;
        used[i] = true;
        boats++;
        for (int j = n - 1; j > i; j--) {                              // scans every other unpaired person
            if (!used[j] && people[i] + people[j] <= limit) {
                used[j] = true;
                break;
            }
        }
    }
    return boats;
}

int main() {
    vector<int> people = {3, 2, 2, 1};
    cout << numRescueBoats(people, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- Sorting happens once up front, since the entire search for a partner relies on being able to scan from the heaviest end down toward a lighter match.
- The inner loop scans from the last index down toward i, specifically searching from the heaviest unpaired candidate downward, since that gives the best chance of finding someone whose combined weight still fits.
- Breaking out of the inner loop the moment a valid partner is found avoids wasted work, since only one partner is ever needed per boat.

---

## 7. Analyze the Brute Force

Every unpaired person is correctly matched with the best available partner, or left alone if none fits, so the count of boats is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), scanning for a partner for every unpaired person.  
> **Space:** O(n), for the used tracking array (plus whatever the sort needs).

**Limitation:** since the array is sorted, the best possible partner for the lightest remaining person is always the heaviest remaining person, so scanning through every other person to find it is unnecessary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's inner scan searches for a valid partner among every remaining candidate, but on a sorted array, the search itself is unnecessary: the best possible partner for the lightest remaining person is always, unconditionally, the heaviest remaining person, since pairing with anyone lighter than that would only make an already-successful pairing succeed by a wider margin, never fail where the heaviest pairing would have succeeded. This means the entire question collapses to a single comparison per step, does the current lightest person fit with the current heaviest person, rather than a search through every candidate, replacing an O(n) inner scan per person with a single O(1) check.

Sort the weights, then use two pointers: one at the lightest remaining person, one at the heaviest. If the lightest and heaviest together fit the limit, pair them and move both pointers inward. If they do not fit, the heaviest person must go alone, since they cannot fit with anyone lighter either, so only move the heavy pointer inward. Either way, count one boat per step.

---

## 9. Optimized Solution

Two pointers on the sorted weights, pairing the lightest and heaviest whenever they fit together.

### Dry run for people = [3, 2, 2, 1], limit = 3, sorted to [1, 2, 2, 3]

| Lightest | Heaviest | Sum | Action | Why |
|---|---|---|---|---|
| 1 | 3 | 4 | too heavy together, 3 goes alone, boat count 1 | Even the lightest remaining person cannot bring 3's boat under the limit, so 3 has no possible partner and must ride alone |
| 1 | 2 | 3 | fits, both go together, boat count 2 | With 3 already placed, 2 is now the heaviest remaining, and it fits exactly with the lightest remaining person, 1 |
| 2 (only one left) | 2 | 2 | fits trivially alone, boat count 3 | Only one person remains, so the pointers meet and that person rides in their own final boat |

![](../images/boats-to-save-people/1784747139225-254515383.png)

*Optimized: sort first, then pair the lightest with the heaviest whenever they fit*

**python**

```python
def num_rescue_boats(people, limit):
    people.sort()
    left, right = 0, len(people) - 1
    boats = 0
    while left <= right:
        if people[left] + people[right] <= limit:
            left += 1                                             # the lightest person is paired with the heaviest
        right -= 1                                                    # the heaviest person always leaves on this boat
        boats += 1
    return boats


if __name__ == "__main__":
    print(num_rescue_boats([3, 2, 2, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int numRescueBoats(int[] people, int limit) {
        Arrays.sort(people);
        int left = 0, right = people.length - 1;
        int boats = 0;
        while (left <= right) {
            if (people[left] + people[right] <= limit) {
                left++;                                                     // the lightest person is paired with the heaviest
            }
            right--;                                                           // the heaviest person always leaves on this boat
            boats++;
        }
        return boats;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numRescueBoats(new int[]{3, 2, 2, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numRescueBoats(vector<int>& people, int limit) {
    sort(people.begin(), people.end());
    int left = 0, right = (int)people.size() - 1;
    int boats = 0;
    while (left <= right) {
        if (people[left] + people[right] <= limit) {
            left++;                                                       // the lightest person is paired with the heaviest
        }
        right--;                                                             // the heaviest person always leaves on this boat
        boats++;
    }
    return boats;
}

int main() {
    vector<int> people = {3, 2, 2, 1};
    cout << numRescueBoats(people, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra beyond the sort itself.

### Why This Works

On a sorted array, the current right pointer always represents the heaviest person not yet placed, and the current left pointer always represents the lightest person not yet placed. If even the lightest available person cannot bring the heaviest person's boat under the limit, then by sortedness every other remaining person, all at least as heavy as the current left pointer, would make the sum even larger, so no partner exists for the heaviest person at all, and they must ride alone. If the lightest does fit, no other pairing could possibly free up more capacity for the heaviest person, since the lightest person is by definition the smallest possible addition to the boat's weight, making it the best, not just a valid, choice.

| Comparison result | Action |
|---|---|
| Lightest plus heaviest fits within limit | Pair them together; advance both pointers, one boat used |
| Lightest plus heaviest exceeds limit | The heaviest rides alone; only advance the right pointer, one boat used |

### Code walkthrough

- The heaviest pointer decrements unconditionally on every iteration, since the heaviest remaining person is always resolved, either paired or sent alone, exactly once per loop pass.
- The lightest pointer only advances when a successful pairing actually happens, since an unpaired lightest person remains eligible to be tried against the next heaviest candidate in a future iteration.
- boats increments exactly once per iteration, regardless of whether one or two people were placed, since each iteration always resolves exactly one boat's worth of capacity.
- The loop condition allows the two pointers to be equal, correctly handling the case where exactly one person remains, letting them take one final boat alone.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (scan for a partner) | O(n squared) | O(n) | Every unpaired person triggers a fresh scan through all other unpaired candidates |
| Optimized (two pointers on sorted weights) | O(n log n) | O(1) extra beyond the sort | Dominated entirely by the initial sort; the pointer scan itself is a single O(n) pass |

---

## 11. Key Takeaways

The greedy rule works because the heaviest remaining person can only ever be paired with the lightest remaining person, if anyone at all, since every other remaining person is even heavier and would only make the pair heavier still.

### Common mistakes

- Forgetting to always advance the right pointer regardless of whether a pair was formed, since the heaviest person always leaves on the current boat one way or another.
- Trying to pair the heaviest person with someone other than the lightest remaining person, which can never help since the lightest remaining person is the heaviest person's best, and effectively only meaningful, chance at fitting under the limit.
- Using a strict less-than loop condition instead of allowing equality, which would incorrectly skip the final single remaining person when the pointers meet at the same index.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single person | Trivially needs exactly one boat, since left and right start at the same index and the loop runs exactly once |
| Every person's weight exactly at the limit | Every boat can only ever carry one person, since any two people together would always exceed the limit |

### Interview tips

- Explain why the heaviest and lightest pairing is greedy-optimal: if the heaviest person cannot fit with the lightest remaining person, they cannot fit with anyone remaining, since everyone else is at least as heavy.

> **If The Interviewer Says This, Think This**
> 
> "Pair items under a combined constraint, minimizing the number of groups" points toward sorting first, then two pointers testing the extreme, lightest versus heaviest, pairing directly, since it is always the only pairing worth checking for the hardest-to-place item.

### Interview Follow-up Questions

- How would this change if a boat could carry up to 3 people instead of 2? The simple two-pointer approach no longer directly generalizes, since a 3-person grouping decision is more complex; a greedy approach still often works but requires more careful casework, or a different technique such as a two-pointer scan combined with a middle pointer.
- What if boats had different individual weight limits instead of one shared limit? Sorting alone would no longer suffice, since the assignment of people to boats interacts with which specific boat's limit is being tested; this becomes closer to a bipartite matching or more general assignment problem.
- How would you prove this greedy approach is optimal, not just plausible? An exchange argument: in any optimal solution, if the heaviest person is paired with someone other than the lightest remaining person, swapping that pairing to use the lightest person instead never uses more boats and never breaks any other pairing, since the lightest person fits at least as easily as whoever they replace.

### Pattern Connections

- Same "sort, then pair extremes" greedy structure as Container With Most Water and Two Sum II, though here the greedy choice, always test the extreme pairing, is the whole algorithm, not just an efficiency trick.
- Same exchange-argument justification style as Split Array into Consecutive Subsequences' "always prefer extending" rule, just applied to a pairing decision instead of a sequence-building one.
- Same "the hardest item to place determines the pairing, and its only hope is the easiest available partner" reasoning appears in many greedy bin-packing and scheduling problems.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space.  
> Optimized: O(n log n) time (dominated by sorting), O(1) extra space.

---

## 12. Final Summary

- **Pattern:** Sort, then two pointers greedily pairing the lightest and heaviest remaining people whenever they fit
- **Core Idea:** The heaviest remaining person's only possible partner is the lightest remaining person, since everyone else is at least as heavy, so a single direct comparison per step replaces any search
- **Time:** O(n log n), dominated by the sort
- **Space:** O(1) extra beyond the sort
- **Most Important Observation:** When the hardest item to place has exactly one meaningful candidate partner, the easiest remaining one, sorting plus two pointers replaces a search entirely
- **Interview Difficulty:** Medium
- **One-line memory trick:** Heaviest pairs with lightest, or rides alone; either way, one boat per step

---

# Practice in the code editor

## Problem

You are given an array people where people[i] is the weight of the ith person, and an infinite number of boats where each boat can carry a maximum weight of limit. Each boat carries at most two people at the same time, provided the sum of the weight of those people is at most limit.

Return the minimum number of boats to carry every given person.

Every person weighs at most limit, so anyone can always go alone. A boat may carry one person or two people, never three, even if three would fit under the weight limit.

Input format: the first line contains two integers n and limit, where n is the number of people. The second line contains the n weights separated by spaces.

Output format: print a single integer, the minimum number of boats.

## Examples

**Example 1**

```
Input:  people = [1,2], limit = 3
Output: 1
```

1 boat (1, 2).
**Example 2**

```
Input:  people = [3,2,2,1], limit = 3
Output: 3
```

3 boats (1, 2), (2) and (3).
**Example 3**

```
Input:  people = [3,5,3,4], limit = 5
Output: 4
```

4 boats (3), (3), (4), (5). No two people fit together under the limit.

## Constraints

- `1 <= people.length <= 5 * 10^4`
- `1 <= people[i] <= limit <= 3 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort everyone by weight first; pairing the heaviest remaining person with the lightest remaining person is the greedy strategy that gives the heaviest person the best possible chance of fitting with someone.

</details>

<details><summary>Hint 2</summary>

Use two pointers, one at the lightest end and one at the heaviest end of the sorted array.

</details>

<details><summary>Hint 3</summary>

The heaviest remaining person always takes a boat; if the lightest remaining person can share that same boat without exceeding the limit, pair them together and advance both pointers, otherwise the heaviest person rides alone and only that pointer advances. Either way, exactly one boat is used per step.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, limit;
    cin >> n >> limit;
    vector<long long> people(n);
    for (int i = 0; i < n; i++) cin >> people[i];

    // Write your solution here.
    // Print the minimum number of boats needed to carry everyone, where each
    // boat holds at most 2 people and their combined weight must not exceed
    // limit.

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
        int limit = sc.nextInt();
        long[] people = new long[n];
        for (int i = 0; i < n; i++) people[i] = sc.nextLong();

        // Write your solution here.
        // Print the minimum number of boats needed to carry everyone, where each
        // boat holds at most 2 people and their combined weight must not exceed
        // limit.
    }
}

```

**python**

```python
def main():
    n, limit = map(int, input().split())
    people = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of boats needed to carry everyone, where each
    # boat holds at most 2 people and their combined weight must not exceed
    # limit.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, limit] = data[0].split(/\s+/).map(Number);
const people = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum number of boats needed to carry everyone, where each
// boat holds at most 2 people and their combined weight must not exceed
// limit.

```

## Sample test cases

**Test 1**

Input:

```
2 3
1 2
```

Expected output:

```
1
```
**Test 2**

Input:

```
4 3
3 2 2 1
```

Expected output:

```
3
```
**Test 3**

Input:

```
4 5
3 5 3 4
```

Expected output:

```
4
```

