# Open Communication

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: brute-force, bitmasks, logical-reasoning · Category: CF data Structures

> Deducing a shared secret number, or whether both participants must know it, from two small sets of candidate pairs.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-993b-open-communication  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-993b-open-communication

## 1. Problem Statement

Two participants each secretly hold a pair of distinct numbers between 1 and 9, and their two true pairs share exactly one number in common. Each participant communicates a set of candidate pairs to the other, one of which is their real pair, without revealing which one. As an outside observer, we see both full communicated sets, but not which specific pair from each set is the real one. We need to determine whether we can deduce the shared number with certainty, or whether we can at least determine that both participants must know the shared number with certainty even though we cannot, or whether neither is possible.

![We see two sets of candidate pairs and must reason about what can be deduced from every possible valid combination.](../images/cf-993b-open-communication/1786228878111-969888188.png)

*We see two sets of candidate pairs and must reason about what can be deduced from every possible valid combination.*

| Field | Detail |
|---|---|
| Problem Summary | Given two sets of candidate pairs, determine if the shared number between the true pairs can be deduced, or if it can be deduced that both participants know it, or neither. |
| Input | Two integers n and m, then a line with n pairs of numbers, then a line with m pairs of numbers. |
| Output | The shared number if it can be deduced, 0 if only that both participants know it can be deduced, or -1 otherwise. |
| Constraints | n and m are each between 1 and 12, and every number in a pair is between 1 and 9. |
| Requirements | It is guaranteed that at least one valid combination, sharing exactly one number, exists between the two sets. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Exhaustive small case enumeration with layered certainty checks. |
| Difficulty | Intermediate |
| Tags | Brute Force, Bitmasks, Logical Reasoning |
| Interview Focus | Recognizing that with such small set sizes, systematically enumerating every valid combination and checking certainty from each participant's own point of view answers the whole question directly. |

---

## 3. Understand the Problem

Since each set has at most 12 pairs, there are at most 144 combinations of one candidate pair from each set to consider. A combination is valid only if the two pairs share exactly one number, since that matches what we are told about the true pairs. If every valid combination happens to share the same specific number, we can deduce that number with certainty ourselves. Otherwise, we check a more subtle question for each valid combination separately, whether the first participant, knowing only their own true pair and the second participant's entire candidate set, would always be able to pin down a single specific shared number, and likewise for the second participant. If this certainty holds for both participants in every single valid combination, we can be sure they both know the number, even without knowing which specific number that is ourselves.

> **A Simple Way to Picture This**
> 
> Picture listing out every possible story that fits the clues, meaning every combination of one candidate pair from each side that shares exactly one number. If every story agrees on the shared number, you know it too. If the stories disagree, check whether, within each individual story, both participants would still have enough information from their own perspective to know the number for certain, even though you cannot tell which story is the true one.

---

## 4. Understand with Examples

### Example: sets (1,2), (3,4) and (1,5), (3,4)

Checking every combination, only pairing (1,2) with (1,5) shares exactly one number, which is 1. Every other combination either shares zero numbers or, in the case of the identical pair (3,4) with (3,4), shares both numbers, which is not allowed. Since there is only one valid combination, the shared number is definitely 1.

![Only one combination survives the exactly-one-shared-number filter, so the answer is immediately certain.](../images/cf-993b-open-communication/1786228883745-813237511.png)

*Only one combination survives the exactly-one-shared-number filter, so the answer is immediately certain.*

### Example: sets (1,2), (4,5) and (1,2), (1,3), (2,3)

Checking every combination, pairing (1,2) with (1,3) shares just the number 1, and pairing (1,2) with (2,3) shares just the number 2, both valid but disagreeing. Looking closer at the first of these, the participant holding (1,2) would compare it against the entire second set and find two different pairs that each share exactly one number with it, one suggesting 1 and another suggesting 2, meaning even that participant cannot be certain. Since certainty fails for at least one valid combination, the final answer is that nobody, not even the participants, can always be certain, giving negative one.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: With set sizes bounded by 12, there are at most 144 total combinations to check, small enough to examine every one directly.  
>   
> Observation 2: A combination only counts as valid if the two pairs share exactly one number, matching what we know must be true about the real pairs.  
>   
> Observation 3: If every valid combination shares the same specific number, we can announce that number ourselves with full confidence.  
>   
> Observation 4: Otherwise, for every valid combination, we must check whether each participant, using only their own true pair and the other's full candidate set, would see exactly one possible shared number, confirming they always have certainty even when we do not.

![Filtering to valid combinations, then checking agreement and per-participant certainty, answers the full question in structured layers.](../images/cf-993b-open-communication/1786228889544-177833059.png)

*Filtering to valid combinations, then checking agreement and per-participant certainty, answers the full question in structured layers.*

This means the whole problem reduces to enumerating a small number of combinations and applying a few straightforward certainty checks to each one.

---

## 6. Brute Force Solution

A more manual, unstructured way to think about this is to work through the combinations and certainty checks in an ad hoc fashion, recomputing the same comparisons repeatedly rather than organizing the checks into clean reusable steps.

### Step by step algorithm

- Manually build the full list of combinations from both sets that share exactly one number, tracking their shared values.
- Manually check whether every listed shared value is identical.
- If not, manually re-derive, for every valid combination, what values each participant could possibly deduce given the other set.
- Manually decide the final answer based on whether these participant level checks always yield certainty.

![Working through the logic manually and repeatedly without a clear structure risks missing or double counting cases.](../images/cf-993b-open-communication/1786228897060-110651770.png)

*Working through the logic manually and repeatedly without a clear structure risks missing or double counting cases.*

**python**

```python
def shares_exactly_one(a, b):
    common = set(a) & set(b)
    return len(common) == 1, (next(iter(common)) if len(common) == 1 else None)


def solve_manual(set1, set2):
    # collect every valid combination the slow, unstructured way,
    # re-scanning from scratch for every single check needed
    valid = []
    for a in set1:
        for b in set2:
            ok, v = shares_exactly_one(a, b)
            if ok:
                valid.append((a, b, v))

    shared_values = set(v for (_, _, v) in valid)
    if len(shared_values) == 1:
        return str(shared_values.pop())

    for (a, b, v) in valid:
        seen1 = set()
        for b2 in set2:
            ok, vv = shares_exactly_one(a, b2)
            if ok:
                seen1.add(vv)
        seen2 = set()
        for a2 in set1:
            ok, vv = shares_exactly_one(a2, b)
            if ok:
                seen2.add(vv)
        if len(seen1) != 1 or len(seen2) != 1:
            return "-1"

    return "0"


def main():
    n, m = map(int, input().split())
    row1 = list(map(int, input().split()))
    row2 = list(map(int, input().split()))
    set1 = [(row1[2 * i], row1[2 * i + 1]) for i in range(n)]
    set2 = [(row2[2 * i], row2[2 * i + 1]) for i in range(m)]
    print(solve_manual(set1, set2))


if __name__ == "__main__":
    main()
```

**java**

```java
// A manual, re-scanning approach is only shown conceptually here,
// since with n and m at most 12, it is small but still worth
// structuring cleanly rather than recomputing repeatedly.
public class Main {
    public static void main(String[] args) {
        // A less structured approach would rebuild candidate lists
        // repeatedly instead of reusing precomputed valid combinations.
        // See the optimized solution for the actual clean approach.
    }
}
```

**cpp**

```cpp
// A manual, re-scanning approach is only shown conceptually here,
// since with n and m at most 12, it is small but still worth
// structuring cleanly rather than recomputing repeatedly.
int main() {
    // A less structured approach would rebuild candidate lists
    // repeatedly instead of reusing precomputed valid combinations.
    // See the optimized solution for the actual clean approach.
    return 0;
}
```

### Why the code is written this way

- This still checks every combination directly, matching the problem's definition, but repeats work by rebuilding candidate lists from scratch for every single certainty check.
- With n and m capped at 12, this remains fast enough here, but the lack of clean reuse makes it harder to verify correctness by eye.
- It represents a valid but less elegant approach compared to precomputing the valid combinations once and reusing them.

---

## 7. Analyze the Brute Force

This method is correct, since it still checks the full set of combinations and every certainty condition directly, just with more redundant recomputation.

> **Time and Space Complexity**
> 
> Time: O(n times m times the maximum of n and m), since certainty checks are recomputed for every valid combination.  
> Space: O(n times m), for tracking valid combinations and their shared values.

Given the tiny bounds on n and m, this approach comfortably finishes in time, but it is worth tightening into a cleaner, more directly reasoned structure.

---

## 8. Optimize the Solution

Instead of recomputing comparisons repeatedly, we build the list of valid combinations once, check for full agreement on the shared number first, and only then perform the per participant certainty checks, reusing the already built candidate sets directly.

- Build every combination of one pair from each set, keeping only those sharing exactly one number, along with that shared value.
- Check whether every kept combination shares the exact same value, and if so, output that value immediately.
- Otherwise, for every kept combination, determine which shared values the first participant could see by comparing their pair against the entire second set, and likewise for the second participant against the entire first set.
- If every kept combination shows exactly one possible value for both participants, output 0, otherwise output negative one.

---

## 9. Optimized Solution

### Dry run for sets (1,2), (3,4) and (1,5), (6,4)

The valid combinations are (1,2) with (1,5), sharing 1, and (3,4) with (6,4), sharing 4. Since these disagree, we check per participant certainty. For the first combination, the participant holding (1,2) compares against the whole second set and finds only (1,5) sharing exactly one number, giving certainty on 1, and the participant holding (1,5) similarly finds only (1,2) in the first set, giving certainty on 1. The second combination works out the same way for the value 4. Since both participants always have certainty in every valid combination, the final answer is 0, matching the expected output.

### Why This Works

Since every valid combination represents a genuinely possible real world scenario consistent with everything we know, checking that every one of them agrees on the shared number is exactly what it means for us to be certain, and checking that both participants would see only one possible value in every scenario is exactly what it means for them to always be certain, even in scenarios we cannot distinguish between ourselves.

![Building valid combinations once and checking agreement, then per participant certainty, cleanly answers every layer of the question.](../images/cf-993b-open-communication/1786228909308-343987481.png)

*Building valid combinations once and checking agreement, then per participant certainty, cleanly answers every layer of the question.*

### Code walkthrough

**python**

```python
def shares_exactly_one(a, b):
    common = set(a) & set(b)
    return len(common) == 1, (next(iter(common)) if len(common) == 1 else None)


def main():
    n, m = map(int, input().split())
    row1 = list(map(int, input().split()))
    row2 = list(map(int, input().split()))
    set1 = [(row1[2 * i], row1[2 * i + 1]) for i in range(n)]
    set2 = [(row2[2 * i], row2[2 * i + 1]) for i in range(m)]

    valid_combos = []
    for a in set1:
        for b in set2:
            ok, v = shares_exactly_one(a, b)
            if ok:
                valid_combos.append((a, b, v))

    shared_values = set(v for (_, _, v) in valid_combos)
    if len(shared_values) == 1:
        print(shared_values.pop())
        return

    for (a, b, v) in valid_combos:
        participant1_options = set(
            vv for b2 in set2 for ok, vv in [shares_exactly_one(a, b2)] if ok
        )
        participant2_options = set(
            vv for a2 in set1 for ok, vv in [shares_exactly_one(a2, b)] if ok
        )
        if len(participant1_options) != 1 or len(participant2_options) != 1:
            print(-1)
            return

    print(0)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int[] sharesExactlyOne(int[] a, int[] b) {
        // returns {1, value} if they share exactly one number, else {0, -1}
        int shared = -1, count = 0;
        for (int x : a) {
            for (int y : b) {
                if (x == y) { shared = x; count++; }
            }
        }
        return count == 1 ? new int[]{1, shared} : new int[]{0, -1};
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] set1 = new int[n][2];
        for (int i = 0; i < n; i++) { set1[i][0] = sc.nextInt(); set1[i][1] = sc.nextInt(); }
        int[][] set2 = new int[m][2];
        for (int i = 0; i < m; i++) { set2[i][0] = sc.nextInt(); set2[i][1] = sc.nextInt(); }

        List<int[]> validCombos = new ArrayList<>(); // {aIndex, bIndex, value}
        Set<Integer> sharedValues = new HashSet<>();
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                int[] res = sharesExactlyOne(set1[i], set2[j]);
                if (res[0] == 1) {
                    validCombos.add(new int[]{i, j, res[1]});
                    sharedValues.add(res[1]);
                }
            }
        }

        if (sharedValues.size() == 1) {
            System.out.println(sharedValues.iterator().next());
            return;
        }

        for (int[] combo : validCombos) {
            int[] a = set1[combo[0]], b = set2[combo[1]];
            Set<Integer> opts1 = new HashSet<>();
            for (int[] b2 : set2) {
                int[] res = sharesExactlyOne(a, b2);
                if (res[0] == 1) opts1.add(res[1]);
            }
            Set<Integer> opts2 = new HashSet<>();
            for (int[] a2 : set1) {
                int[] res = sharesExactlyOne(a2, b);
                if (res[0] == 1) opts2.add(res[1]);
            }
            if (opts1.size() != 1 || opts2.size() != 1) {
                System.out.println(-1);
                return;
            }
        }

        System.out.println(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

pair<bool, int> sharesExactlyOne(pair<int,int> a, pair<int,int> b) {
    set<int> sa = {a.first, a.second};
    set<int> common;
    for (int x : {b.first, b.second}) {
        if (sa.count(x)) common.insert(x);
    }
    if (common.size() == 1) return {true, *common.begin()};
    return {false, -1};
}

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> set1(n), set2(m);
    for (auto& pr : set1) cin >> pr.first >> pr.second;
    for (auto& pr : set2) cin >> pr.first >> pr.second;

    vector<tuple<int,int,int>> validCombos;
    set<int> sharedValues;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            auto [ok, v] = sharesExactlyOne(set1[i], set2[j]);
            if (ok) {
                validCombos.push_back({i, j, v});
                sharedValues.insert(v);
            }
        }
    }

    if (sharedValues.size() == 1) {
        cout << *sharedValues.begin() << "\n";
        return 0;
    }

    for (auto& [i, j, v] : validCombos) {
        set<int> opts1, opts2;
        for (auto& b2 : set2) {
            auto [ok, vv] = sharesExactlyOne(set1[i], b2);
            if (ok) opts1.insert(vv);
        }
        for (auto& a2 : set1) {
            auto [ok, vv] = sharesExactlyOne(a2, set2[j]);
            if (ok) opts2.insert(vv);
        }
        if (opts1.size() != 1 || opts2.size() != 1) {
            cout << -1 << "\n";
            return 0;
        }
    }

    cout << 0 << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Given that n and m are both capped at 12, the total work involved is already tiny, at most a few hundred comparisons in the worst case, so there is no meaningful performance concern left to address. The optimized method already avoids redundant recomputation by building the valid combination list once and reusing it for every subsequent check.

> **Why There Is Nothing Left to Improve**
> 
> With such small bounds on n and m, the total number of comparisons needed is already minimal, and the optimized method performs each necessary comparison only once.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (manual, repeated recomputation) | O(n times m times the maximum of n and m) | O(n times m) | Correct but redundant, recomputing comparisons that could be reused directly. |
| Optimized (build once, reuse for every check) | O(n times m times the maximum of n and m) | O(n times m) | The same asymptotic bound, but cleanly structured and easy to verify correct. |

---

## 12. Key Takeaways

The core idea is that with such small set sizes, systematically enumerating every valid combination and layering certainty checks on top answers the entire question directly, without needing any clever shortcuts.

### Common Mistakes

- Forgetting to exclude combinations that share two numbers, meaning an identical pair, since only exactly one shared number is ever valid.
- Checking only whether the observer can deduce the number, and forgetting the separate, more subtle check for whether both participants always have certainty.
- Mixing up whose perspective is being checked, comparing a participant's own pair against the wrong set when checking their certainty.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one valid combination exists overall | The observer can immediately deduce the shared number with certainty. |
| Multiple valid combinations agree on the same shared number | The observer can still deduce that shared number, even though multiple underlying pair combinations are possible. |
| Valid combinations disagree, but every participant is always certain | The observer outputs 0, confirming both participants know without knowing the number themselves. |
| At least one valid combination leaves a participant uncertain | The final answer is negative one, since certainty cannot be guaranteed for everyone. |

### Interview Tips

This problem is a great test of careful, layered logical reasoning under small enough constraints that direct enumeration is entirely reasonable. Explaining the two distinct certainty questions clearly, what the observer can know versus what the participants can know, shows careful reading and structured thinking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says the constraints are very small, think about whether direct enumeration of every combination is already fast enough, without needing a cleverer algorithm.  
> If they say what if the observer's certainty check fails, think about the next layer of reasoning, what individual participants can conclude that the observer cannot.  
> If they say how would you verify your logic is correct, think about tracing through each provided example by hand, confirming every combination and certainty check matches your expectations.

### Interview Follow up Questions

- How would the solution change if the numbers involved could range much wider than 1 to 9?
- How would you extend this reasoning to three participants, each holding a pair, with some pairwise sharing condition?
- Can you formalize the two certainty questions as statements in formal logic, and does that change how you would implement the checks?

### Pattern Connections

- Any problem involving reasoning about what different parties can deduce from partial, shared information, a classic epistemic logic puzzle structure.
- Small case brute force problems in general, where tightly bounded input sizes make direct enumeration both correct and efficient.
- Set intersection based filtering problems, where a simple shared element count determines which combinations are even worth considering.

> **Complexity Summary**
> 
> The optimized method runs in time proportional to the number of valid combinations times the size of the larger set, which stays small given the tight bounds on n and m.

---

## 13. Final Summary

- Pattern: exhaustive small case enumeration with layered certainty checks.
- Core Idea: build every valid combination sharing exactly one number, check for full agreement first, then check per participant certainty within every valid combination.
- Time: O(n times m times the maximum of n and m) for both the brute force and optimized methods, given the tiny bounds.
- Space: O(n times m) for both methods, to track valid combinations and shared values.
- Most Important Observation: there are two distinct certainty questions, what the observer can deduce, and separately, what the participants can always deduce from their own perspective.
- Interview Difficulty: intermediate, a strong example of layered logical reasoning made tractable by small input bounds.
- One line memory trick: filter to exactly-one-shared combinations, check full agreement, then check each participant's own certainty in every case.

---

# Practice in the code editor

## Problem

Two participants are each given a pair of distinct numbers from 1 to 9 such that there is exactly one number that is present in both pairs. They want to figure out the number that matches by using a communication channel you have access to, without revealing it to you.

Both participants communicated to each other a set of pairs of numbers that includes the pair given to them. Each pair in the communicated sets consists of two different numbers.

Determine if you can with certainty deduce the common number, or if you can determine with certainty that both participants know the number but you do not.

Notes:
- A situation is possible when the first participant's real pair p comes from the first set, the second participant's real pair q comes from the second set, and p and q share exactly one number.
- You can deduce the common number if it is the same in every possible situation.
- The first participant, holding p, knows the number if every pair in the second set that shares exactly one number with p shares the same number. The second participant knows it in the same way using the first set.
- Print 0 when you cannot deduce the number yourself, but in every possible situation both participants know it.

Input format:
The first line contains two integers n and m, the number of pairs the first participant communicated to the second and the number of pairs the second communicated to the first. The second line contains 2n integers: the n pairs of the first set, written one after another. The third line contains 2m integers: the m pairs of the second set. All pairs within one set are distinct, and a set never contains both (a, b) and (b, a). It is guaranteed that at least one situation is possible.

Output format:
If you can deduce the shared number with certainty, print that number. If you can with certainty deduce that both participants know the shared number but you do not know it, print 0. Otherwise print -1.

## Examples

**Example 1**

```
Input:  first = [[1,2],[3,4]], second = [[1,5],[3,4]]
Output: 1
```

(1,2) with (1,5) shares exactly the number 1. (1,2) with (3,4) shares nothing, (3,4) with (1,5) shares nothing, and (3,4) with (3,4) shares two numbers. So the only possible situation shares 1, and you know the number is 1.
**Example 2**

```
Input:  first = [[1,2],[3,4]], second = [[1,5],[6,4]]
Output: 0
```

Two situations are possible: (1,2) with (1,5) sharing 1, and (3,4) with (6,4) sharing 4, so you cannot tell. But a participant holding (1,2) sees only (1,5) as compatible, one holding (3,4) sees only (6,4), and the same holds for the second participant. In every situation both participants know the number, so the answer is 0.
**Example 3**

```
Input:  first = [[1,2],[4,5]], second = [[1,2],[1,3],[2,3]]
Output: -1
```

If the first participant holds (1,2), the second could hold (1,3) sharing 1 or (2,3) sharing 2. In that situation the first participant cannot know the number, so the answer is -1.

## Constraints

- `1 <= n, m <= 12`
- `All numbers are between 1 and 9`
- `The two numbers in each pair are different`
- `Pairs within one set are distinct and a set never has both (a, b) and (b, a)`
- `At least one pair from the first set and one from the second share exactly one number`

## Hints

<details><summary>Hint 1</summary>

Enumerate all combinations of one pair from each set; keep only those sharing exactly one number.

</details>

<details><summary>Hint 2</summary>

If every valid combination shares the same number, output it.

</details>

<details><summary>Hint 3</summary>

Otherwise, for every valid combination, check if each participant (comparing their own pair against the other's full set) always sees exactly one possible shared value; if so for all combinations, output 0, else -1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;

    // Write your solution here.
    // Build valid combos sharing exactly one number, check agreement, then per-participant certainty.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();

        // Write your solution here.
        // Build valid combos sharing exactly one number, check agreement, then per-participant certainty.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.
    # Build valid combos sharing exactly one number, check agreement, then per-participant certainty.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const [n, m] = lines[0].trim().split(' ').map(Number);

// Write your solution here.
// Build valid combos sharing exactly one number, check agreement, then per-participant certainty.

```

## Sample test cases

**Test 1**

Input:

```
2 2
1 2 3 4
1 5 3 4
```

Expected output:

```
1
```
**Test 2**

Input:

```
2 2
1 2 3 4
1 5 6 4
```

Expected output:

```
0
```
**Test 3**

Input:

```
2 3
1 2 4 5
1 2 1 3 2 3
```

Expected output:

```
-1
```

