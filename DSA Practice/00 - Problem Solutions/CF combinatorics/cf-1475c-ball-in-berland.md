# Ball in Berland

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, hash-map, math · Category: CF combinatorics

> Counting ways to choose 2 boy-girl pairs sharing no person, using complement counting with frequency maps.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1475c-ball-in-berland  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1475c-ball-in-berland

## 1. Problem Statement

There are a boys and b girls, and k known pairs willing to dance together, each pair listing one boy and one girl. We need to choose 2 of these k pairs so that no single person appears in both chosen pairs, meaning the two pairs share neither the same boy nor the same girl. We need to count how many such valid selections exist.

![We want to choose 2 known pairs that share no boy and no girl between them.](../images/cf-1475c-ball-in-berland/1786228657980-717387566.png)

*We want to choose 2 known pairs that share no boy and no girl between them.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many ways to choose 2 of the k given boy-girl pairs so that no person appears in both chosen pairs. |
| Input | An integer t for the number of test cases, then for each test case three integers a, b, and k, followed by a line of k boy numbers and a line of k girl numbers. |
| Output | For each test case, print the number of valid ways to choose 2 pairs. |
| Constraints | a, b, and k are each up to 200000, and the sums of a, b, and k across test cases are each at most 200000. |
| Requirements | Each given pair is listed at most once, so no two given pairs are identical. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complement counting using inclusion of conflicting combinations. |
| Difficulty | Beginner to Intermediate |
| Tags | Combinatorics, Hash Map, Math |
| Interview Focus | Recognizing that counting the invalid combinations, those sharing a boy or a girl, is far easier than directly counting the valid ones. |

---

## 3. Understand the Problem

Instead of directly counting valid combinations of 2 pairs, it is much easier to start with every possible combination of 2 pairs, ignoring any conflict, and then subtract the combinations that are actually invalid. A combination is invalid exactly when the two chosen pairs share the same boy, or share the same girl. Since every given pair is listed only once, two different pairs can never share both the same boy and the same girl at once, which means these two types of conflicts never overlap, so we can subtract them independently without any double counting.

> **A Simple Way to Picture This**
> 
> Picture starting with every possible way to pick 2 dance cards from the pile, then throwing out any pair of cards that both mention the same boy's name, and separately throwing out any pair of cards that both mention the same girl's name. Since no two distinct cards can share both names at once, these two piles of rejects never overlap, so subtracting both counts directly gives the number of valid combinations left over.

---

## 4. Understand with Examples

### Example: a = 3, b = 4, k = 4, boys = 1 1 2 3, girls = 2 3 2 4

The total number of ways to choose any 2 of the 4 pairs, ignoring conflicts, is 6. Boy 1 appears in 2 pairs, contributing 1 conflicting combination. Girl 2 appears in 2 pairs, contributing another 1 conflicting combination. Subtracting both conflicts from the total gives 6 minus 1 minus 1, which is 4, matching the expected output.

![Starting from every possible combination and removing those sharing a boy or a girl gives the correct valid count.](../images/cf-1475c-ball-in-berland/1786228660589-194949182.png)

*Starting from every possible combination and removing those sharing a boy or a girl gives the correct valid count.*

### Example: only one pair exists

If there is only 1 known pair, there is no way to choose 2 different pairs at all, so the total starts at 0, and the answer is simply 0, regardless of any conflict counting.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The total number of ways to choose any 2 pairs out of k, ignoring conflicts entirely, is a simple combination count.  
>   
> Observation 2: A combination is invalid only if the two pairs share the same boy or the same girl, and these two situations can be counted independently using how many pairs each individual boy or girl appears in.  
>   
> Observation 3: Since no two distinct given pairs can share both the same boy and the same girl at once, subtracting both types of conflicts never double subtracts the same invalid combination.  
>   
> Observation 4: Counting how many pairs each boy and each girl appears in only requires a simple pass through the input, using a hash map or a counting array.

![The total minus conflicts sharing a boy minus conflicts sharing a girl gives the exact valid count, with no overlap between the two subtractions.](../images/cf-1475c-ball-in-berland/1786228662639-256759658.png)

*The total minus conflicts sharing a boy minus conflicts sharing a girl gives the exact valid count, with no overlap between the two subtractions.*

This means the whole problem reduces to one combination count, followed by two independent conflict subtractions.

---

## 6. Brute Force Solution

A much slower way to think about this is to directly compare every possible pair of given pairs, checking whether they share a boy or a girl for each one.

### Step by step algorithm

- Compare every pair of given pairs using a nested loop.
- For each comparison, check whether the two pairs share the same boy.
- Check whether the two pairs share the same girl.
- Count the combination only if neither conflict occurs.

![Comparing every pair of given pairs directly with a nested loop is far too slow for large k.](../images/cf-1475c-ball-in-berland/1786228666052-379809878.png)

*Comparing every pair of given pairs directly with a nested loop is far too slow for large k.*

**python**

```python
def solve_small(k, boys, girls):
    count = 0
    for i in range(k):
        for j in range(i + 1, k):
            if boys[i] != boys[j] and girls[i] != girls[j]:
                count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        a, b, k = map(int, input().split())
        boys = list(map(int, input().split()))
        girls = list(map(int, input().split()))
        out.append(str(solve_small(k, boys, girls)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking every pair of pairs directly is only shown conceptually
// here, since it does not scale to k up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would compare every pair of couples
        // directly, checking that they share no boy and no girl.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Checking every pair of pairs directly is only shown conceptually
// here, since it does not scale to k up to 200000.
int main() {
    // A real brute force would compare every pair of couples
    // directly, checking that they share no boy and no girl.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Comparing every pair of given pairs directly matches the problem's definition exactly, making correctness easy to verify.
- This approach recomputes conflict information that a single counting pass could gather far more efficiently.
- With k up to 200000, the number of pairs to compare grows quadratically, making this approach far too slow.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible combination of 2 given pairs directly against both conflict conditions.

> **Time and Space Complexity**
> 
> Time: O(k squared), since every pair of given pairs is compared directly.  
> Space: O(1) extra, beyond a running count.

With k up to 200000, this quadratic approach is far too slow, since the number of combinations can reach into the tens of billions.

---

## 8. Optimize the Solution

Instead of comparing every pair directly, we compute the total number of combinations ignoring conflicts, then subtract the number of conflicting combinations sharing a boy and the number sharing a girl, each computed using a simple frequency count.

- Compute the total number of ways to choose any 2 pairs out of k, using the standard combination formula.
- Count how many pairs each individual boy appears in, and subtract the combination count for each boy's group.
- Count how many pairs each individual girl appears in, and subtract the combination count for each girl's group.
- The remaining total after both subtractions is the number of valid combinations.

---

## 9. Optimized Solution

### Dry run for boys = 1 1 2 3, girls = 2 3 2 4

The total number of combinations from 4 pairs is 6. Boy 1 appears twice, contributing 1 conflicting combination. Boy 2 and boy 3 each appear once, contributing nothing. Girl 2 appears twice, contributing another 1 conflicting combination. Girls 3 and 4 each appear once, contributing nothing. Subtracting both conflicts from the total gives 6 minus 1 minus 1, which is 4, matching the expected output.

### Why This Works

Since a combination of 2 pairs can only be invalid by sharing a boy or by sharing a girl, and these two situations never overlap for distinct given pairs, counting and subtracting each type of conflict independently correctly leaves behind exactly the valid combinations, without any risk of double subtracting the same invalid combination twice.

![Counting conflicts per boy and per girl separately, then subtracting both from the total, gives the correct answer directly.](../images/cf-1475c-ball-in-berland/1786228668557-224400373.png)

*Counting conflicts per boy and per girl separately, then subtracting both from the total, gives the correct answer directly.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        a = int(data[idx]); b = int(data[idx + 1]); k = int(data[idx + 2]); idx += 3
        boys = list(map(int, data[idx:idx + k])); idx += k
        girls = list(map(int, data[idx:idx + k])); idx += k

        total = k * (k - 1) // 2

        boy_count = {}
        for bnum in boys:
            boy_count[bnum] = boy_count.get(bnum, 0) + 1
        for c in boy_count.values():
            total -= c * (c - 1) // 2

        girl_count = {}
        for gnum in girls:
            girl_count[gnum] = girl_count.get(gnum, 0) + 1
        for c in girl_count.values():
            total -= c * (c - 1) // 2

        out.append(str(total))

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
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int a = sc.nextInt(), b = sc.nextInt(), k = sc.nextInt();
            int[] boys = new int[k];
            for (int i = 0; i < k; i++) boys[i] = sc.nextInt();
            int[] girls = new int[k];
            for (int i = 0; i < k; i++) girls[i] = sc.nextInt();

            long total = (long) k * (k - 1) / 2;

            Map<Integer, Integer> boyCount = new HashMap<>();
            for (int bn : boys) boyCount.merge(bn, 1, Integer::sum);
            for (int c : boyCount.values()) total -= (long) c * (c - 1) / 2;

            Map<Integer, Integer> girlCount = new HashMap<>();
            for (int gn : girls) girlCount.merge(gn, 1, Integer::sum);
            for (int c : girlCount.values()) total -= (long) c * (c - 1) / 2;

            sb.append(total).append('\n');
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
    string out;

    while (t--) {
        int a, b, k;
        cin >> a >> b >> k;
        vector<int> boys(k), girls(k);
        for (auto &v : boys) cin >> v;
        for (auto &v : girls) cin >> v;

        long long total = (long long)k * (k - 1) / 2;

        unordered_map<int, int> boyCount;
        for (int bn : boys) boyCount[bn]++;
        for (auto& [key, c] : boyCount) total -= (long long)c * (c - 1) / 2;

        unordered_map<int, int> girlCount;
        for (int gn : girls) girlCount[gn]++;
        for (auto& [key, c] : girlCount) total -= (long long)c * (c - 1) / 2;

        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already computes the answer using a single pass to count boy frequencies, a single pass to count girl frequencies, and a small amount of arithmetic, which is already close to the minimum work needed, since every given pair must be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every given pair needs to be counted at least once toward both its boy's total and its girl's total, and the optimized method already achieves this with two simple linear passes.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare every pair of given pairs) | O(k squared) | O(1) extra | Too slow for k up to 200000, checks far more combinations than necessary. |
| Optimized (complement counting with frequency maps) | O(k) | O(a plus b) | The expected answer, subtracting conflicting combinations counted independently. |

---

## 12. Key Takeaways

The core idea is recognizing that counting the invalid combinations, those sharing a boy or a girl, is far simpler than directly checking every valid combination, and that these two conflict types never overlap.

### Common Mistakes

- Forgetting that a boy sharing conflict and a girl sharing conflict never overlap for distinct given pairs, leading to unnecessary or incorrect double counting adjustments.
- Using a 32 bit integer type in languages with fixed size integers, when the total combination count can exceed that range for large k.
- Comparing every pair of given pairs directly instead of realizing that only the frequency of each individual boy and girl actually matters.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 1 | No combination of 2 pairs is possible at all, so the answer is always 0. |
| Every given pair shares a completely distinct boy and girl | No conflicts exist, so the answer equals the full combination count of k choose 2. |
| One boy appears in many given pairs | The conflicts contributed by that boy alone can be a significant portion of the total combination count. |
| a and b are much larger than k | The frequency counts still only need to track the boys and girls that actually appear in the given pairs. |

### Interview Tips

This problem rewards recognizing when counting a complement, the invalid combinations, is far simpler than counting the target directly. Explaining clearly why the two types of conflicts never overlap, given that pairs are unique, shows careful combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid comparing every pair of given pairs, think about which specific property, sharing a boy or a girl, actually causes a combination to become invalid.  
> If they say why can you subtract both conflict counts independently, think about whether the same invalid combination could ever be counted in both conflict types at once.  
> If they say what if some given pairs could be duplicated, think about how that would change the guarantee that conflicts never overlap.

### Interview Follow up Questions

- How would the solution change if the given pairs could contain duplicates?
- How would you count combinations of 3 pairs, all mutually sharing no person, instead of just 2?
- Can you list the actual valid combinations efficiently, not just count them?

### Pattern Connections

- Any counting problem where the complement, the invalid combinations, is far easier to count than the target combinations directly.
- Frequency counting problems in general, where a hash map or array tracks how often each individual item appears.
- Inclusion based subtraction problems, where multiple types of conflicts are counted and removed independently, as long as they never overlap.

> **Complexity Summary**
> 
> The optimized method runs in O(k) time and O(a plus b) space, using two simple frequency counting passes.

---

## 13. Final Summary

- Pattern: complement counting using independent conflict subtraction.
- Core Idea: count every combination of 2 pairs, then subtract combinations sharing a boy and combinations sharing a girl, which never overlap.
- Time: O(k) for the optimized method. O(k squared) for the brute force method.
- Space: O(a plus b) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: since given pairs are unique, no two of them can ever share both the same boy and the same girl, keeping the two conflict subtractions independent.
- Interview Difficulty: beginner to intermediate, a clean example of complement counting with frequency maps.
- One line memory trick: total pairs minus shared-boy conflicts minus shared-girl conflicts.

---

# Practice in the code editor

## Problem

At the school where Vasya studies, preparations are underway for the graduation ceremony. One of the planned performances is a ball attended by pairs of boys and girls.

Each class must present two couples to the ball. In Vasya's class, a boys and b girls wish to participate, but not every boy and girl are ready to dance together. Formally, you know k possible one boy one girl pairs. You need to choose two of these pairs so that no person is in more than one pair.

For example, if a = 3, b = 4, k = 4 and the couples (1, 2), (1, 3), (2, 2), (3, 4) are ready to dance together (the boy's number comes first, then the girl's number), then these combinations of two pairs are possible (not all options are listed):
- (1, 3) and (2, 2);
- (3, 4) and (1, 3).

But these combinations are not possible:
- (1, 3) and (1, 2), because the first boy enters two pairs;
- (1, 2) and (2, 2), because the second girl enters two pairs.

Find the number of ways to select two pairs that satisfy the condition. Two ways are different if they consist of different pairs; the order of the two pairs does not matter. Each pair appears at most once in a test case. The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines: the first contains a, b and k; the second contains k integers a_1, ..., a_k, the boy number of each pair; the third contains k integers b_1, ..., b_k, the girl number of each pair.

Output format: For each test case print one integer on its own line, the number of ways to choose two pairs with no common boy and no common girl.

## Examples

**Example 1**

```
Input:  t = 3, cases: (a = 3, b = 4, pairs (1,2), (1,3), (2,2), (3,4)), (a = 1, b = 1, pairs (1,1)), (a = 2, b = 2, pairs (1,1), (1,2), (2,1), (2,2))
Output: 4
0
2
```

Case 1: the valid choices are {(1,2),(3,4)}, {(1,3),(2,2)}, {(1,3),(3,4)} and {(2,2),(3,4)}, so 4. Case 2: there is only one pair, so 0. Case 3: the valid choices are {(1,1),(2,2)} and {(1,2),(2,1)}, so 2.
**Example 2**

```
Input:  t = 1, a = 5, b = 5, pairs (1,1), (2,2), (3,3)
Output: 3
```

The three pairs share no boy and no girl, so any two of them can be chosen: 3 ways.

## Constraints

- `1 <= t <= 10^4`
- `1 <= a, b, k <= 2 * 10^5`
- `1 <= a_i <= a, 1 <= b_i <= b`
- `Each pair is given at most once in a test case`
- `The sums of a, of b and of k over all test cases each do not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Compute the total number of ways to choose 2 pairs out of k, ignoring conflicts.

</details>

<details><summary>Hint 2</summary>

Count how many pairs each boy appears in, and subtract the combination count for each boy's group.

</details>

<details><summary>Hint 3</summary>

Do the same for girls. These two conflict types never overlap, since given pairs are unique.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // total = C(k,2), subtract C(count,2) for each boy and each girl frequency.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // total = C(k,2), subtract C(count,2) for each boy and each girl frequency.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # total = C(k,2), subtract C(count,2) for each boy and each girl frequency.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// total = C(k,2), subtract C(count,2) for each boy and each girl frequency.

```

## Sample test cases

**Test 1**

Input:

```
3
3 4 4
1 1 2 3
2 3 2 4
1 1 1
1
1
2 2 4
1 1 2 2
1 2 1 2
```

Expected output:

```
4
0
2
```

