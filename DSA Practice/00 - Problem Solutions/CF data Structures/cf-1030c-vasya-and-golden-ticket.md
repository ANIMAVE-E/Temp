# Vasya and Golden Ticket

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: brute-force, implementation, math, sortings · Category: CF data Structures

> Determining whether a digit sequence can be split into 2 or more consecutive segments with equal digit sums, by trying every candidate target sum and checking it with a greedy scan.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1030c-vasya-and-golden-ticket  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1030c-vasya-and-golden-ticket

## 1. Problem Statement

Vasya has a ticket consisting of n digits written in a row. He considers a ticket lucky if it can be split into two or more segments, each covering some consecutive digits, so that every segment has exactly the same digit sum, and every digit belongs to exactly one segment. We need to determine whether the given ticket is lucky.

![The ticket must split into two or more consecutive segments that all share the exact same digit sum.](../images/cf-1030c-vasya-and-golden-ticket/1786228998408-757345320.png)

*The ticket must split into two or more consecutive segments that all share the exact same digit sum.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a sequence of n digits can be split into 2 or more consecutive segments with equal digit sums. |
| Input | First line has n. Second line has the n digits written together with no spaces. |
| Output | YES if the ticket is lucky, otherwise NO. |
| Constraints | 2 <= n <= 100, and each digit is between 0 and 9. |
| Requirements | There must be at least 2 segments, and every digit must belong to exactly one segment, in order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Try every candidate target value and greedily verify it with a single scan. |
| Difficulty | Beginner to Intermediate |
| Tags | Brute Force, Implementation, Math, Sortings |
| Interview Focus | Recognizing that the number of genuinely different candidate segment sums is small enough to try every one directly, since it must be a divisor friendly value bounded by the total digit sum. |

---

## 3. Understand the Problem

If a valid split exists, every one of its segments shares the exact same sum, call it the target value. This target value must divide the total sum of all the digits evenly, since the total is just the target added together once per segment. Because the total digit sum is fairly small, at most 9 times the number of digits, there are only a limited number of possible target values worth trying. For any specific target value, checking whether it actually works is simple, scan the digits from left to right, accumulating a running sum, and whenever that running sum exactly reaches the target, close off a segment and start a new one from zero.

> **A Simple Way to Picture This**
> 
> Picture cutting a long strip of numbered beads into equal weight groups. If you already knew the target weight for each group, you could just walk along the strip, adding beads to your current group, and snipping the strip whenever your group reaches exactly that target weight. The only real question is which target weight to try, and since the total weight is small, there are only a handful of realistic candidates worth checking one by one.

---

## 4. Understand with Examples

### Example: a lucky ticket

With digits 7, 3, 4, 5, 2, trying a target sum of 7 works perfectly, the first digit alone sums to 7, then 3 plus 4 sums to 7, then 5 plus 2 sums to 7, giving three equal segments and confirming the ticket is lucky.

![Scanning left to right and cutting whenever the running sum hits the target value checks a candidate target directly.](../images/cf-1030c-vasya-and-golden-ticket/1786229002602-324272921.png)

*Scanning left to right and cutting whenever the running sum hits the target value checks a candidate target directly.*

### Example: an unlucky ticket

With digits 1, 2, 4, 8, the total sum is 15, whose only useful divisors as segment counts are limited, and checking every reasonable target sum shows none of them cleanly split the sequence into two or more equal segments, correctly confirming the ticket is not lucky.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every valid split shares one single target segment sum, so checking a specific target value directly is simple and fast.  
>   
> Observation 2: the target value must be one of the prefix sums encountered while scanning through the digits, or zero, since a segment always starts accumulating from some point in the sequence.  
>   
> Observation 3: since the total digit sum is small, at most 9 times the number of digits, there are only a small, manageable number of distinct target values ever worth trying.  
>   
> Observation 4: for a fixed target value, a single left to right scan is enough to determine whether the whole sequence splits cleanly into 2 or more segments of exactly that sum.

![Trying every reasonable candidate target sum, and checking each one with a quick single scan, covers every possible valid split.](../images/cf-1030c-vasya-and-golden-ticket/1786229005325-165624936.png)

*Trying every reasonable candidate target sum, and checking each one with a quick single scan, covers every possible valid split.*

This turns a problem that looks like it needs considering every possible way to cut the sequence into trying a small number of candidate target sums, each checked with one quick pass.

---

## 6. Brute Force Solution

A more direct but very slow way to think about this is to try every possible way to place cut points between the digits, and check whether the resulting segments all end up with equal sums.

### Step by step algorithm

- Consider every possible subset of the gaps between digits as potential cut points.
- For each subset, split the digits into segments using those specific cut points.
- Compute the sum of each resulting segment.
- Check if all segment sums are equal and there are at least 2 segments, and stop at the first such split found.

![Trying every possible way to place cut points eventually finds a valid split if one exists, but the number of ways grows far too quickly.](../images/cf-1030c-vasya-and-golden-ticket/1786229007517-344873578.png)

*Trying every possible way to place cut points eventually finds a valid split if one exists, but the number of ways grows far too quickly.*

**python**

```python
def main():
    n = int(input())
    digits = [int(ch) for ch in input().strip()]

    # trying every possible way to place cut points between digits
    # is correct but explodes far too quickly to ever finish
    for mask in range(1 << (n - 1)):
        cuts = [i + 1 for i in range(n - 1) if mask & (1 << i)]
        bounds = [0] + cuts + [n]
        if len(bounds) - 1 < 2:
            continue
        sums = [sum(digits[bounds[i]:bounds[i + 1]]) for i in range(len(bounds) - 1)]
        if len(set(sums)) == 1:
            print("YES")
            return

    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible way to place cut points between digits, out of
// 2^(n-1) possibilities, is only shown conceptually here, since it
// explodes far too quickly even for a modest number of digits.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every subset of cut positions,
        // compute the resulting segment sums, and check if they match.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible way to place cut points between digits, out of
// 2^(n-1) possibilities, is only shown conceptually here, since it
// explodes far too quickly even for a modest number of digits.
int main() {
    // A real brute force would try every subset of cut positions,
    // compute the resulting segment sums, and check if they match.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible cut point placement directly matches the problem's requirements, making correctness obvious.
- There are 2 to the power n minus 1 possible ways to place cut points, a number that grows very quickly.
- Even for the given constraints, this exponential search does much more work than necessary.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tries every possible way to divide the sequence and checks the equal sum condition directly.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), since every one of the 2 raised to n minus 1 cut placements needs its segment sums computed.  
> Space: O(n), to store the current segment boundaries.

While this happens to still run within the time limit for the given small constraints, it performs unnecessary repeated work that a smarter approach avoids entirely.

---

## 8. Optimize the Solution

Instead of trying every possible way to cut the sequence, we try every reasonable candidate target segment sum directly, and check each one with a single left to right scan.

- Compute the total sum of all the digits.
- Try every possible target value from 0 up to the total sum, skipping any target that does not evenly divide the total, except for a target of 0 which needs special handling.
- For each valid target, scan the digits left to right, accumulating a running sum and cutting a new segment whenever it exactly reaches the target.
- Accept the ticket as lucky if some target value cleanly produces 2 or more equal segments with nothing left over.

---

## 9. Optimized Solution

### Dry run on the first sample

With digits 7, 3, 4, 5, 2, the total sum is 21. Trying a target value of 7, which divides 21 evenly, the scan accumulates 7 immediately at the first digit, closing a segment, then accumulates 3 plus 4 to reach 7 again, closing a second segment, then accumulates 5 plus 2 to reach 7 once more, closing a third segment with nothing left over, confirming this target value works.

### Why This Works

Since any valid split must share a single target segment sum that evenly divides the total digit sum, checking every value that satisfies this divisibility requirement is guaranteed to include the true target value if a valid split exists at all. For each such candidate, the greedy left to right scan correctly determines whether the sequence can be cleanly divided into segments of exactly that sum, since a segment can only be closed once its running sum exactly matches the target, and exceeding the target immediately rules out that candidate.

![Trying every candidate target sum that evenly divides the total, and checking each with a quick scan, covers every possible valid split efficiently.](../images/cf-1030c-vasya-and-golden-ticket/1786229010044-593797859.png)

*Trying every candidate target sum that evenly divides the total, and checking each with a quick scan, covers every possible valid split efficiently.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    digits = [int(ch) for ch in input().strip()]
    total = sum(digits)

    for target in range(0, total + 1):
        if target == 0:
            if all(d == 0 for d in digits):
                print("YES")
                return
            continue
        if total % target != 0:
            continue

        current = 0
        segments = 0
        valid = True
        for d in digits:
            current += d
            if current == target:
                segments += 1
                current = 0
            elif current > target:
                valid = False
                break

        if valid and current == 0 and segments >= 2:
            print("YES")
            return

    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        int n = sc.nextInt();
        String s = sc.next();
        int[] digits = new int[n];
        int total = 0;
        for (int i = 0; i < n; i++) { digits[i] = s.charAt(i) - '0'; total += digits[i]; }

        for (int target = 0; target <= total; target++) {
            if (target == 0) {
                boolean allZero = true;
                for (int d : digits) if (d != 0) { allZero = false; break; }
                if (allZero) { System.out.println("YES"); return; }
                continue;
            }
            if (total % target != 0) continue;

            int current = 0, segments = 0;
            boolean valid = true;
            for (int d : digits) {
                current += d;
                if (current == target) { segments++; current = 0; }
                else if (current > target) { valid = false; break; }
            }

            if (valid && current == 0 && segments >= 2) {
                System.out.println("YES");
                return;
            }
        }

        System.out.println("NO");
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
    vector<int> digits(n);
    int total = 0;
    for (int i = 0; i < n; i++) { digits[i] = s[i] - '0'; total += digits[i]; }

    for (int target = 0; target <= total; target++) {
        if (target == 0) {
            bool allZero = all_of(digits.begin(), digits.end(), [](int d) { return d == 0; });
            if (allZero) { cout << "YES\n"; return 0; }
            continue;
        }
        if (total % target != 0) continue;

        int current = 0, segments = 0;
        bool valid = true;
        for (int d : digits) {
            current += d;
            if (current == target) { segments++; current = 0; }
            else if (current > target) { valid = false; break; }
        }

        if (valid && current == 0 && segments >= 2) {
            cout << "YES\n";
            return 0;
        }
    }

    cout << "NO\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the total digit sum is already small, bounded by 9 times the number of digits, and each candidate target only costs a single linear scan to check, this approach already comfortably fits within the given constraints with no meaningful further speedup available.

> **Why There Is Nothing Left to Improve**
> 
> With the total digit sum bounded by a small constant multiple of n, and each candidate target checked in linear time, the total work stays comfortably small relative to the given constraints.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every cut point placement) | O(2^n times n) | O(n) | Correct but does unnecessary repeated work compared to a targeted approach. |
| Optimized (try every candidate target sum) | O(n times total digit sum) | O(n) | The expected answer, checking each candidate with a single scan. |

---

## 12. Key Takeaways

The core idea is that any valid split is fully determined by a single shared target sum, which narrows down the search from every possible way to cut the sequence to a small set of candidate values worth testing directly.

### Common Mistakes

- Forgetting to require at least 2 segments, and accidentally accepting a single segment covering the whole sequence as a valid split.
- Mishandling the target value of 0, which only works when every single digit in the sequence is itself 0.
- Not stopping the scan early when the running sum exceeds the target, wasting time checking an already invalid candidate.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All digits are 0 | The ticket is lucky, since it can be split into multiple segments that all sum to 0. |
| A single very large digit sum with few useful divisors | Only a handful of candidate target values ever need to be tried. |
| A ticket where only splitting into exactly 2 segments works | The scan based check still correctly finds this specific valid split. |
| A ticket with no valid split at all | Every candidate target value fails the scan, correctly resulting in NO. |

### Interview Tips

This problem is a good test of recognizing when a search over an exponential number of configurations can be replaced by a search over a small number of meaningful candidate values instead. Explaining why the target segment sum must divide the total, and why a greedy scan is enough to check any candidate, shows clear structural thinking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to try every possible way to cut the sequence, think about what single value every valid split actually has in common.  
> If they say why must the target sum divide the total, think about what happens when you add up every segment's sum together.  
> If they say what if segments could be non consecutive, think about how the greedy left to right scan would need to change entirely.

### Interview Follow up Questions

- How would you count the total number of valid splits instead of just checking if one exists?
- How would the approach change if segments were allowed to be empty?
- What would change if the digits were replaced with arbitrary positive integers instead of single digits 0 through 9?

### Pattern Connections

- Any problem where a valid solution is fully determined by one shared quantity, narrowing a large search space down to a small set of candidates.
- Greedy scanning problems where a running total determines exactly when to make a cut or a decision.
- Problems where bounding the size of a key quantity, like a total sum, limits how many candidates ever need to be checked.

> **Complexity Summary**
> 
> The optimized method runs in O(n times total digit sum) time, trying every candidate target value with a linear scan each, using O(n) space for the digit sequence.

---

## 13. Final Summary

- Pattern: try every candidate target value and greedily verify it with a single scan.
- Core Idea: any valid split shares one common target segment sum that divides the total digit sum, so trying every such candidate and checking it with a quick scan covers every possibility.
- Time: O(n times total digit sum) for the optimized method, O(2^n times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: the number of genuinely different candidate segment sums is small and bounded, turning an exponential search into a manageable one.
- Interview Difficulty: beginner to intermediate, a clean example of narrowing a search space using a shared property of any valid solution.
- One line memory trick: try every possible equal sum, and greedily cut whenever the running total reaches it.

---

# Practice in the code editor

## Problem

Vasya found a golden ticket: a sequence of n digits a_1 a_2 ... a_n. He considers a ticket lucky if it can be divided into two or more non-intersecting segments with equal sums of digits.

Each segment is a block of consecutive digits, and every digit must belong to exactly one segment. For example, the ticket 350178 is lucky, since it can be divided into the three segments 350, 17 and 8, and 3 + 5 + 0 = 1 + 7 = 8.

Tell Vasya whether the ticket he found is lucky.

Input format: The first line contains n, the number of digits. The second line contains the n digits a_1 a_2 ... a_n written without spaces.

Output format: Print YES if the ticket is lucky, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 5, ticket = "73452"
Output: YES
```

Divide it into 7, 34 and 52. Each segment has digit sum 7.
**Example 2**

```
Input:  n = 4, ticket = "1248"
Output: NO
```

No division into two or more segments gives equal sums.
**Example 3**

```
Input:  n = 2, ticket = "00"
Output: YES
```

The segments 0 and 0 both have sum 0, so the ticket is lucky.

## Constraints

- `2 <= n <= 100`
- `0 <= a_i <= 9`

## Hints

<details><summary>Hint 1</summary>

Any valid split shares one target segment sum, which must divide the total digit sum.

</details>

<details><summary>Hint 2</summary>

Try every target from 0 up to the total sum; target 0 only works if every digit is 0.

</details>

<details><summary>Hint 3</summary>

For a candidate target, scan left to right, closing a segment whenever the running sum hits it exactly; accept if this yields 2+ segments with nothing left over.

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
    // Try every candidate target sum (must divide total); greedily scan and cut segments.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        int n = sc.nextInt();
        String s = sc.next();

        // Write your solution here.
        // Try every candidate target sum (must divide total); greedily scan and cut segments.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input().strip()

    # Write your solution here.
    # Try every candidate target sum (must divide total); greedily scan and cut segments.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1];

// Write your solution here.
// Try every candidate target sum (must divide total); greedily scan and cut segments.

```

## Sample test cases

**Test 1**

Input:

```
5
73452
```

Expected output:

```
YES
```
**Test 2**

Input:

```
4
1248
```

Expected output:

```
NO
```

