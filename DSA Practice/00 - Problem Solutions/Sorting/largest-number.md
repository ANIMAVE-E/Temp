# Largest Number

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Greedy, String · Category: Sorting

> Arrange numbers to form the largest possible concatenation, using a custom a+b vs b+a comparator.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/largest-number  
Code editor: https://algorithmxlr8.io/solve-dsa/largest-number

## 1. Problem Statement

Given a list of non-negative integers nums, arrange them so their concatenation forms the largest possible number, and return that number as a string. Handle the special case where the largest arrangement would begin with a zero (meaning every number is zero), returning "0" in that case.

![](../images/largest-number/1785092936828-78340388.png)

*A pairwise concatenation comparator decides the correct relative order of any two numbers.*

| Field | Details |
|---|---|
| Input | nums[] (non-negative integers) |
| Output | A string representing the largest possible concatenation |
| Edge case | If every number is 0, the answer is "0", not "000...0" |

---

## 2. Pattern Detection

This is a custom-comparator sorting problem where the natural numeric or lexicographic order does NOT determine the correct arrangement. Instead, for any two numbers a and b, the correct relative order is decided by comparing the two possible concatenations, a+b versus b+a, and picking whichever forms the larger number.

> 💡 **Connection**
> 
> This concatenation-comparison trick is a classic technique whenever "arrangement order" matters more than the individual values themselves, and it can be proven this pairwise rule extends correctly to a full sort via transitivity.

---

## 3. Understand the Problem

Picture number tiles being arranged in a row. For any two tiles, try placing them both ways, side by side, and see which concatenation reads as the bigger number. That ordering rule, applied consistently across all pairs, produces the arrangement that maximizes the overall number.

![](../images/largest-number/1785092938734-433699558.png)

*Comparing both concatenation orders decides which tile should come first.*

- Convert every number to a string.
- Sort using a comparator: a should come before b if (a+b) as a string is greater than (b+a).
- Concatenate the sorted strings; if the result starts with '0', every number was 0, so return "0" instead.

---

## 4. Understand with Examples

nums = [3,30,34,5,9]. Converted to strings: ["3","30","34","5","9"].

| Pair compared | a+b vs b+a | Order decided |
|---|---|---|
| 9 vs 5 | "95" vs "59" | 9 before 5 |
| 5 vs 34 | "534" vs "345" | 5 before 34 |
| 34 vs 3 | "343" vs "334" | 34 before 3 |
| 3 vs 30 | "330" vs "303" | 3 before 30 |

> **Answer**
> 
> Sorting all pairs this way produces the order [9,5,34,3,30], concatenating to "9534330", matching the expected output exactly.

---

## 5. How Should We Think?

A brute-force approach tries every permutation of the numbers, concatenating each and tracking the numerically largest result. This is correct but factorial in time, completely infeasible beyond very small inputs.

The concatenation-comparison rule (a+b vs b+a) captures exactly the right pairwise ordering, and this pairwise comparator is transitive, meaning a standard efficient sort using it as the comparator produces the guaranteed-optimal overall arrangement in one pass.

---

## 6. Brute Force Solution

Try every permutation of the numbers, concatenating each and comparing numerically (or by length then lexicographically) to track the best result found.

**python**

```python
from itertools import permutations


def largest_number(nums):
    best = None
    for perm in permutations(nums):
        candidate = "".join(map(str, perm))
        if best is None or (candidate > best if len(candidate) == len(best) else len(candidate) > len(best)):
            if best is None or int(candidate) > int(best):
                best = candidate

    if best[0] == '0':
        return "0"
    return best


if __name__ == "__main__":
    print(largest_number([10, 2]))
    print(largest_number([3, 30, 34, 5, 9]))
```

**java**

```java
import java.util.*;

public class Main {
    static String bestSoFar;

    static void permute(List<Integer> nums, List<Integer> current, boolean[] used) {
        if (current.size() == nums.size()) {
            StringBuilder sb = new StringBuilder();
            for (int n : current) sb.append(n);
            String candidate = sb.toString();
            if (bestSoFar == null || new java.math.BigInteger(candidate).compareTo(new java.math.BigInteger(bestSoFar)) > 0) {
                bestSoFar = candidate;
            }
            return;
        }
        for (int i = 0; i < nums.size(); i++) {
            if (used[i]) continue;
            used[i] = true;
            current.add(nums.get(i));
            permute(nums, current, used);
            current.remove(current.size() - 1);
            used[i] = false;
        }
    }

    static String largestNumber(int[] nums) {
        List<Integer> list = new ArrayList<>();
        for (int n : nums) list.add(n);
        bestSoFar = null;
        permute(list, new ArrayList<>(), new boolean[list.size()]);
        if (bestSoFar.charAt(0) == '0') return "0";
        return bestSoFar;
    }

    public static void main(String[] args) {
        System.out.println(largestNumber(new int[]{10, 2}));
        System.out.println(largestNumber(new int[]{3, 30, 34, 5, 9}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string bestSoFar;

bool isBigger(const string& a, const string& b) {
    if (a.size() != b.size()) return a.size() > b.size();
    return a > b;
}

void permute(vector<int>& nums, vector<int>& current, vector<bool>& used) {
    if (current.size() == nums.size()) {
        string candidate;
        for (int n : current) candidate += to_string(n);
        while (candidate.size() > 1 && candidate[0] == '0') candidate.erase(0, 1);
        if (bestSoFar.empty() || isBigger(candidate, bestSoFar)) bestSoFar = candidate;
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        used[i] = true;
        current.push_back(nums[i]);
        permute(nums, current, used);
        current.pop_back();
        used[i] = false;
    }
}

string largestNumber(vector<int>& nums) {
    bestSoFar = "";
    vector<int> current;
    vector<bool> used(nums.size(), false);
    permute(nums, current, used);
    return bestSoFar;
}

int main() {
    vector<int> nums1 = {10, 2};
    cout << largestNumber(nums1) << endl;
    vector<int> nums2 = {3, 30, 34, 5, 9};
    cout << largestNumber(nums2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n! * n) | Every permutation is generated and concatenated |
| Space | O(n) | Current permutation and best-so-far string |

> **Bottleneck**
> 
> Factorial growth makes this infeasible for anything beyond a handful of numbers.

---

## 8. Optimize the Solution

Convert every number to a string, then sort using the comparator a+b vs b+a (as strings), placing the concatenation that reads as the bigger number first. Join the sorted strings; if the result begins with '0', return "0" instead (this only happens when every number is 0).

- Convert numbers to strings, O(n).
- Sort with the concatenation comparator, O(n log n) comparisons, each comparison O(maxLength).
- Concatenate and handle the all-zero edge case.

---

## 9. Optimized Solution

**python**

```python
from functools import cmp_to_key


def largest_number(nums):
    strs = [str(n) for n in nums]

    def compare(a, b):
        if a + b > b + a:
            return -1
        elif a + b < b + a:
            return 1
        return 0

    strs.sort(key=cmp_to_key(compare))

    if strs[0] == '0':
        return "0"
    return "".join(strs)


if __name__ == "__main__":
    print(largest_number([10, 2]))
    print(largest_number([3, 30, 34, 5, 9]))
```

**java**

```java
import java.util.*;

public class Main {
    static String largestNumber(int[] nums) {
        String[] strs = new String[nums.length];
        for (int i = 0; i < nums.length; i++) strs[i] = String.valueOf(nums[i]);

        Arrays.sort(strs, (a, b) -> (b + a).compareTo(a + b));

        if (strs[0].equals("0")) return "0";

        StringBuilder sb = new StringBuilder();
        for (String s : strs) sb.append(s);
        return sb.toString();
    }

    public static void main(String[] args) {
        System.out.println(largestNumber(new int[]{10, 2}));
        System.out.println(largestNumber(new int[]{3, 30, 34, 5, 9}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string largestNumber(vector<int>& nums) {
    vector<string> strs;
    for (int n : nums) strs.push_back(to_string(n));

    sort(strs.begin(), strs.end(), [](const string& a, const string& b) {
        return a + b > b + a;
    });

    if (strs[0] == "0") return "0";

    string result;
    for (const string& s : strs) result += s;
    return result;
}

int main() {
    vector<int> nums1 = {10, 2};
    cout << largestNumber(nums1) << endl;
    vector<int> nums2 = {3, 30, 34, 5, 9};
    cout << largestNumber(nums2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, all permutations | O(n! * n) | O(n) |
| Optimized, concatenation-comparator sort | O(n log n) | O(n) |

---

## 11. Key Takeaways

- When arrangement order (not value comparison) determines the answer, define a custom pairwise comparator capturing the actual decision rule.
- The a+b vs b+a concatenation comparator is a specific, provably-correct rule for "largest number from digits/numbers" style problems.
- Always check for degenerate edge cases (here, an all-zero input) that a general sort-based solution might not handle automatically.

---

## 12. Final Summary

Largest Number is solved by converting each number to a string and sorting with a custom comparator that compares a+b against b+a, placing whichever concatenation is larger first. This pairwise rule extends correctly to a full sort, giving the optimal arrangement in O(n log n) time, with a small final check for the all-zero edge case.

---

# Practice in the code editor

## Problem

Given a list of non-negative integers nums, arrange them such that they form the largest number and return it.

Every number must be used exactly once and cannot be split. You only choose the order in which the numbers are written one after another. For two numbers a and b written as strings, a should come before b when the string a + b is larger than b + a.

Since the result may be very large, you need to return a string instead of an integer. The result must not have extra leading zeros: if every number is 0, the answer is "0", not "00".

Input format: The first line contains n, the number of integers. Each of the next n lines contains one integer of nums.

Output format: Print the largest number that can be formed, as a string of digits without quotes.

## Examples

**Example 1**

```
Input:  nums = [10,2]
Output: "210"
```

The two orders give "102" and "210". The larger one is "210".
**Example 2**

```
Input:  nums = [3,30,34,5,9]
Output: "9534330"
```

Placing 9 first, then 5, then 34, then 3, then 30 gives "9534330". Note that 3 goes before 30 because "330" is larger than "303".
**Example 3**

```
Input:  nums = [0,0]
Output: "0"
```

Joining the numbers gives "00", which is written as "0" without the extra leading zero.

## Constraints

- `1 <= nums.length <= 100`
- `0 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Convert every number to a string.

</details>

<details><summary>Hint 2</summary>

Sort using a comparator that compares a+b against b+a (as strings), placing whichever concatenation is larger first.

</details>

<details><summary>Hint 3</summary>

After concatenating the sorted strings, check for the all-zero edge case: if the result starts with '0', the answer is just "0".

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> strs(n);
    for (int i = 0; i < n; i++) cin >> strs[i];

    // Write your solution here.
    // Sort the strings with a custom comparator: a should come before
    // b if (a+b) is greater than (b+a) as strings. Concatenate the
    // sorted result; if it starts with '0', print "0" instead.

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
        String[] strs = new String[n];
        for (int i = 0; i < n; i++) strs[i] = sc.next();

        // Write your solution here.
        // Sort the strings with a custom comparator: a should come before
        // b if (a+b) is greater than (b+a) as strings. Concatenate the
        // sorted result; if it starts with '0', print "0" instead.
    }
}

```

**python**

```python
def main():
    n = int(input())
    strs = [input().strip() for _ in range(n)]

    # Write your solution here.
    # Sort the strings with a custom comparator: a should come before
    # b if (a+b) is greater than (b+a) as strings. Concatenate the
    # sorted result; if it starts with '0', print "0" instead.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const strs = [];
for (let i = 0; i < n; i++) strs.push(data[1 + i]);

// Write your solution here.
// Sort the strings with a custom comparator: a should come before
// b if (a+b) is greater than (b+a) as strings. Concatenate the
// sorted result; if it starts with '0', print "0" instead.

```

## Sample test cases

**Test 1**

Input:

```
2
10
2
```

Expected output:

```
210
```
**Test 2**

Input:

```
5
3
30
34
5
9
```

Expected output:

```
9534330
```
**Test 3**

Input:

```
2
0
0
```

Expected output:

```
0
```

