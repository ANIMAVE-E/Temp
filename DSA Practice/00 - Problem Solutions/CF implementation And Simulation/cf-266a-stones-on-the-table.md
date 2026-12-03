# Stones on the Table

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, implementation, simulation · Category: CF implementation And Simulation

> Counting matching neighbor pairs in one pass, instead of simulating stone removal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-266a-stones-on-the-table  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-266a-stones-on-the-table

## 1. Problem Statement

There are n stones in a row on a table. Each stone has a color, either R, G, or B. We want to remove the smallest number of stones so that no two neighboring stones share the same color. We need to find that smallest number.

![We only care about neighbors, any two stones that touch and share the same color must not both remain.](../images/cf-266a-stones-on-the-table/1786228896903-993892440.png)

*We only care about neighbors, any two stones that touch and share the same color must not both remain.*

| Field | Detail |
|---|---|
| Problem Summary | Given a row of n colored stones, find the minimum number of stones to remove so no two neighboring stones have the same color. |
| Input | An integer n, then a string of n characters, each one of R, G, or B. |
| Output | One integer, the minimum number of stones to remove. |
| Constraints | n is between 1 and 50. |
| Requirements | Only neighboring stones matter. Two stones of the same color that are not next to each other are never a problem. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Single pass neighbor comparison. |
| Difficulty | Beginner |
| Tags | Strings, Implementation, Simulation |
| Interview Focus | Recognizing that removing a stone from a matching pair never creates a new problem elsewhere, so a single left to right pass is enough. |

---

## 3. Understand the Problem

Walk along the row of stones from left to right. Each time a stone has the same color as the stone right before it, that pair is a problem. Removing one of the two stones fixes that particular pair. We want the total number of such removals to be as small as possible.

> **A Simple Way to Picture This**
> 
> Think of people standing in a line, each wearing a red, green, or blue shirt. Whenever two people standing next to each other wear the same color, one of them has to step out of the line. We want the fewest people to step out so that no two neighbors match anymore.

---

## 4. Understand with Examples

### Example: RRG

The first two stones are both R, a matching neighbor pair. The second and third stones are R and G, which is fine. Removing one of the first two R stones fixes the only problem. The answer is 1.

![RRG has one matching neighbor pair, so one stone must be removed.](../images/cf-266a-stones-on-the-table/1786228909300-778977760.png)

*RRG has one matching neighbor pair, so one stone must be removed.*

### Example: RRRRR

Every neighboring pair in this row is R and R. There are 4 neighboring pairs in a row of 5 stones, and all 4 are matching. The answer is 4.

![A run of 5 identical stones has 4 matching neighbor pairs.](../images/cf-266a-stones-on-the-table/1786228926684-114723269.png)

*A run of 5 identical stones has 4 matching neighbor pairs.*

### Example: BRBG

B and R differ, R and B differ, B and G differ. No neighboring pair matches at all, so no stones need to be removed. The answer is 0.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Only neighboring stones matter. A repeated color far away in the row is never a problem by itself.  
>   
> Observation 2: If we look at the row from left to right and remove a stone whenever it matches the stone right before it, the stone we keep is compared against whatever stone is still standing just before it.  
>   
> Observation 3: Removing a stone never causes a new match to appear elsewhere, it only ever resolves the pair we found.  
>   
> Observation 4: So the answer is simply the count of positions where a stone shares its color with the stone directly before it, checked once, from left to right.

![Each stone is compared only to the one before it, and every match adds one to the removal count.](../images/cf-266a-stones-on-the-table/1786228931888-499528394.png)

*Each stone is compared only to the one before it, and every match adds one to the removal count.*

This means the whole problem is a single walk through the row, comparing each stone to its immediate predecessor.

---

## 6. Brute Force Solution

A very direct way to solve this is to repeatedly search the row for any matching neighbor pair, remove one of the two stones, and search again, until no matching pair is left.

### Step by step algorithm

- Look through the row for the first place where a stone matches the stone right before it.
- Remove that stone, add 1 to the removal count, and shift the rest of the row down by one position.
- Search again from where we left off, since the stone that just moved into this position might now match the one before it too.
- Repeat until the whole row has been checked with no matches left.

![The brute force method repeatedly finds and removes one matching stone, rescanning after each removal.](../images/cf-266a-stones-on-the-table/1786228936456-853390592.png)

*The brute force method repeatedly finds and removes one matching stone, rescanning after each removal.*

**python**

```python
def main():
    n = int(input())
    s = list(input())
    removed = 0
    # repeatedly scan for a matching neighbor pair and remove one stone
    i = 1
    while i < len(s):
        if s[i] == s[i - 1]:
            del s[i]
            removed += 1
            # stay at the same position, the next stone shifted into it
        else:
            i += 1
    print(removed)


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
        List<Character> s = new ArrayList<>();
        for (char c : sc.nextLine().toCharArray()) s.add(c);
        int removed = 0;
        int i = 1;
        while (i < s.size()) {
            if (s.get(i).equals(s.get(i - 1))) {
                s.remove(i);
                removed++;
            } else {
                i++;
            }
        }
        System.out.println(removed);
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
    string s;
    cin >> s;
    int removed = 0;
    int i = 1;
    while (i < (int)s.size()) {
        if (s[i] == s[i - 1]) {
            s.erase(s.begin() + i);
            removed++;
        } else {
            i++;
        }
    }
    cout << removed << "\n";
    return 0;
}
```

### Why the code is written this way

- The index is only advanced when no removal happens, since removing a stone shifts a new one into the current position that still needs to be checked.
- Each removal is counted exactly once, at the moment it happens.
- The loop naturally stops once every remaining neighboring pair is different.

---

## 7. Analyze the Brute Force

This method is correct, since it keeps rechecking the row until every matching neighbor pair has been resolved by a removal.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, since each removal can require shifting the rest of the row.  
> Space: O(n), for the row itself.

Since n is at most 50 here, this would still run quickly. But it is doing far more work than necessary, shifting elements around and rescanning, when a single pass already gives the same count.

---

## 8. Optimize the Solution

Instead of actually removing stones and rescanning, we can just count how many times a stone matches the one before it, in a single left to right pass. No shifting or rescanning is needed at all.

- Walk through the row starting from the second stone.
- Compare each stone to the stone directly before it.
- Every time they match, add 1 to the count.
- The final count is the answer.

---

## 9. Optimized Solution

### Dry run for RRG

Compare position 2 (R) to position 1 (R), they match, count becomes 1. Compare position 3 (G) to position 2 (R), they differ. Final count is 1, matching what we found by hand.

### Why This Works

Removing a stone from a matching pair never affects any pair further along the row, since we always compare against the stone immediately before, not against stones we already removed. So counting matches in one pass gives exactly the same answer as actually removing stones one at a time.

![A single left to right pass, comparing neighbors, gives the same count as physically removing stones.](../images/cf-266a-stones-on-the-table/1786228941556-134378955.png)

*A single left to right pass, comparing neighbors, gives the same count as physically removing stones.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    s = input()
    count = 0
    for i in range(1, n):
        if s[i] == s[i - 1]:
            count += 1
    print(count)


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
        String s = sc.nextLine();
        int count = 0;
        for (int i = 1; i < n; i++) {
            if (s.charAt(i) == s.charAt(i - 1)) {
                count++;
            }
        }
        System.out.println(count);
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
    string s;
    cin >> s;
    int count = 0;
    for (int i = 1; i < n; i++) {
        if (s[i] == s[i - 1]) {
            count++;
        }
    }
    cout << count << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already looks at each stone exactly once, so there is no work left to remove. With n at most 50, this problem is already about as fast as it can be, in both the brute force and optimized forms.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one condition to check, whether a stone matches the one before it. There is nothing to combine or simplify further, the single pass count is already the simplest correct method.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (remove and rescan) | O(n squared) | O(n) | Correct, but does unnecessary shifting and rescanning work. |
| Optimized (single pass count) | O(n) | O(1) extra | The expected answer, one clean pass through the row. |

---

## 12. Key Takeaways

The core idea is that this is a local comparison problem, each stone only needs to be checked against its immediate neighbor, never against the whole row.

### Common Mistakes

- Comparing every stone to every other stone in the row, instead of only to the one directly before it. That checks far more pairs than the problem actually asks about.
- Forgetting to start the comparison from the second stone, since the very first stone has no stone before it to compare against.
- Actually removing stones from a list or string during the pass, which is unnecessary extra work compared to just counting.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | Only one stone, no neighbor to compare against, answer is 0. |
| All stones the same color | Every neighboring pair matches, answer is n minus 1. |
| No two neighbors ever match | Answer is 0. |
| Alternating colors, like RGRGRG | No neighboring pair matches, answer is 0. |

### Interview Tips

This problem rewards noticing that the removals never interact with each other. Once you see that each match can be resolved independently by removing one stone, a single counting pass is the natural next step, no simulation needed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid actually modifying the row, think about counting matches in place instead of removing anything.  
> If they say what if there were more than three colors, think about whether the answer changes at all, since the logic only ever compares two neighboring stones regardless of how many colors exist.  
> If they say what if removals had a different cost depending on the stone, think about whether a greedy left to right pass is still optimal.

### Interview Follow up Questions

- How would the answer change if you were only allowed to remove stones from one end of the row?
- Can you list which specific stones to remove, not just how many?
- What if the row were circular, so the first and last stones are also neighbors?
- How would you solve this if there were more than three possible colors?

### Pattern Connections

- Run length style problems, where consecutive equal elements are grouped or counted together.
- Any problem where a local decision, comparing only to the immediate neighbor, is enough to reach a globally correct answer.
- String compression problems, which also rely on comparing each character only to the one right before it.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass that looks at each stone exactly once.

---

## 13. Final Summary

- Pattern: single pass neighbor comparison, no simulation needed.
- Core Idea: count how many stones match the stone directly before them, that count is the minimum number of removals.
- Time: O(n) for the optimized method. O(n squared) for the brute force remove and rescan approach.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: only neighboring stones matter, and removing one stone from a matching pair never creates a new problem elsewhere.
- Interview Difficulty: easy, a clean example of recognizing when simulation is unnecessary.
- One line memory trick: count the neighbors that match, that count is the answer.

---

# Practice in the code editor

## Problem

There are n stones on the table in a row. Each stone is red, green or blue. Find the minimum number of stones you need to take from the table so that any two neighbouring stones have different colors.

Two stones in the row are neighbouring if there are no other stones between them. When a stone is taken away, the stones on its two sides become neighbours.

The colors are given as a string s of length n: the i-th character is "R" if the i-th stone is red, "G" if it is green and "B" if it is blue.

A simple way to see the answer: in every maximal block of equal adjacent stones only one stone can stay, so the answer is the number of positions i (from the second stone on) where s[i] equals s[i - 1].

Input format: the first line contains an integer n, the number of stones. The second line contains the string s of n characters, each one R, G or B.

Output format: print one integer, the minimum number of stones to take away.

## Examples

**Example 1**

```
Input:  n = 3, s = "RRG"
Output: 1
```

The first two stones are both red. Removing one of them leaves RG, where neighbours differ. So 1 stone is removed.
**Example 2**

```
Input:  n = 5, s = "RRRRR"
Output: 4
```

All five stones are red, so only one of them can stay. 4 stones must be removed.
**Example 3**

```
Input:  n = 4, s = "BRBG"
Output: 0
```

No two neighbouring stones already share a color, so nothing has to be removed.

## Constraints

- `1 <= n <= 50`
- `s has exactly n characters, each one R, G or B`

## Hints

<details><summary>Hint 1</summary>

Only neighboring stones matter. A repeated color far away in the row is not a problem.

</details>

<details><summary>Hint 2</summary>

Compare each stone only to the stone directly before it, starting from the second stone.

</details>

<details><summary>Hint 3</summary>

Count every position where a stone matches the one before it. That count is the answer, no need to actually remove anything.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;

    // Write your solution here.
    // Count how many stones match the color of the stone right before them.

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
        String s = sc.nextLine();

        // Write your solution here.
        // Count how many stones match the color of the stone right before them.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input()

    # Write your solution here.
    # Count how many stones match the color of the stone right before them.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1];

// Write your solution here.
// Count how many stones match the color of the stone right before them.

```

## Sample test cases

**Test 1**

Input:

```
3
RRG
```

Expected output:

```
1
```
**Test 2**

Input:

```
4
BRBG
```

Expected output:

```
0
```

