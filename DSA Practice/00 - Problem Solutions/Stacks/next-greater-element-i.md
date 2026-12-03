# Next Greater Element I

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: rescanning per query versus a single monotonic decreasing stack pass that resolves every value at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/next-greater-element-i  
Code editor: https://algorithmxlr8.io/solve-dsa/next-greater-element-i

## 1. Problem Statement

You are given two DISTINCT-valued arrays, nums1 and nums2, where nums1 is a subset of nums2. For each value in nums1, find its NEXT GREATER element in nums2: the first value to its right in nums2 that is strictly larger, or -1 if none exists.

![](../images/next-greater-element-i/1785022560599-450888402.png)

*A single monotonic decreasing stack pass over nums2 resolves every value's next greater element in one linear scan*

| Aspect | Detail |
|---|---|
| Input | Two arrays of distinct integers, nums1 (a subset of nums2) and nums2 |
| Output | An array the same length as nums1, giving each value's next greater element in nums2, or -1 if none |
| Goal | Resolve every value's next greater element in nums2 in a single linear pass over nums2 |
| Constraints | 1 <= nums1.length <= nums2.length <= 1000; 0 <= nums1[i], nums2[i] <= 10^4; all values in each array are distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Next GREATER element to the right" for many values at once | The classic monotonic stack technique: a decreasing stack resolves every element's next greater value in a single linear pass |
| nums1 is just a SUBSET (a filter) of nums2 | Solve for ALL of nums2 first (a hash map), then simply look up whichever values nums1 asks about |

---

## 3. Understand the Problem

For every value queried (from nums1), its "next greater element" is defined entirely by its position and surroundings WITHIN nums2, not nums1; nums1 is really just a list of which answers to report.

> **Analogy: Finding the Next Taller Person in a Line, for a Selected Few**
> 
> Imagine a long line of people of different heights (nums2), and being asked: for a SPECIFIC selected few of them (nums1), who is the next taller person standing somewhere further down the line? A clever way to answer this for everyone at once (not just the selected few) is to walk down the line, keeping a stack of people who are still "waiting" to find someone taller ahead of them; the moment a taller person appears, they resolve the answer for everyone shorter currently waiting.

![](../images/next-greater-element-i/1785022562482-115953820.png)

*The stack holds values still waiting for a bigger value to appear; a new bigger arrival resolves the answer for everyone smaller on top*

---

## 4. Understand with Examples

### Example: nums1 = [4,1,2], nums2 = [1,3,4,2]

| Value (from nums1) | Position in nums2 | Next greater in nums2 | Why |
|---|---|---|---|
| 4 | index 2 | -1 | Nothing to its right (just 2) is greater than 4 |
| 1 | index 0 | 3 | The first value to its right that is greater is 3 |
| 2 | index 3 (the very last element) | -1 | Nothing exists to its right at all |

### Example: nums1 = [2,4], nums2 = [1,2,3,4]

| Value (from nums1) | Next greater in nums2 | Why |
|---|---|---|
| 2 | 3 | The first value to its right that is greater is 3 |
| 4 | -1 | It is the last (and largest) element, nothing is greater |

---

## 5. How Should We Think?

Before scanning rightward from scratch for EACH queried value (redundant work, since nums2 does not change), notice that a SINGLE pass over nums2 using a monotonic stack resolves the next greater element for EVERY value in nums2 simultaneously.

> 💡 **Building the Intuition**
> 
> Observation 1: The "next greater element" question, asked repeatedly for different starting positions in the SAME array, is a classic sign of the monotonic stack technique.  
>   
> Observation 2: Walking through nums2 left to right, maintaining a stack of values still WAITING to find something greater than themselves further along: whenever a new value arrives that is bigger than the stack's current top, that new value IS the answer for the top (and possibly several more values below it, if they are also smaller).  
>   
> Observation 3: Repeatedly popping and resolving while the stack's top is smaller than the new value correctly handles resolving MULTIPLE waiting values with a single new arrival.  
>   
> Observation 4: Anything still left on the stack once the entire array has been scanned has no next greater element at all, so those get the default answer of -1.  
>   
> Observation 5: Since nums1 is just a subset of nums2, solving for ALL of nums2 first (storing results in a hash map) and then looking up nums1's specific values afterward avoids ever needing to treat nums1 specially during the main algorithm.

This is the classic monotonic decreasing stack technique: solve "next greater element" for every value in nums2 in one linear pass, then simply look up the answers nums1 asks for.

---

## 6. Brute Force Solution

For each value in nums1, find its exact position in nums2, then scan rightward from there for the first strictly larger value.

### Step by step algorithm

- For each value x in nums1, locate its index in nums2.
- Scan every position after that index, returning the first value strictly greater than x, or -1 if none is found.

**python**

```python
def next_greater_element(nums1, nums2):
    result = []
    for x in nums1:
        idx = nums2.index(x)                                                # find x's position in nums2
        answer = -1
        for j in range(idx + 1, len(nums2)):                                # scan everything AFTER it for the first larger value
            if nums2[j] > x:
                answer = nums2[j]
                break
        result.append(answer)
    return result


if __name__ == "__main__":
    print(next_greater_element([4, 1, 2], [1, 3, 4, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextGreaterElement(int[] nums1, int[] nums2) {
        int[] result = new int[nums1.length];
        for (int i = 0; i < nums1.length; i++) {
            int x = nums1[i];
            int idx = -1;
            for (int j = 0; j < nums2.length; j++) if (nums2[j] == x) { idx = j; break; }        // find x's position in nums2
            int answer = -1;
            for (int j = idx + 1; j < nums2.length; j++) {                                        // scan everything AFTER it for the first larger value
                if (nums2[j] > x) { answer = nums2[j]; break; }
            }
            result[i] = answer;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums1 = {4, 1, 2};
        int[] nums2 = {1, 3, 4, 2};
        System.out.println(Arrays.toString(solution.nextGreaterElement(nums1, nums2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextGreaterElement(vector<int>& nums1, vector<int>& nums2) {
    vector<int> result;
    for (int x : nums1) {
        int idx = find(nums2.begin(), nums2.end(), x) - nums2.begin();                          // find x's position in nums2
        int answer = -1;
        for (int j = idx + 1; j < (int)nums2.size(); j++) {                                       // scan everything AFTER it for the first larger value
            if (nums2[j] > x) { answer = nums2[j]; break; }
        }
        result.push_back(answer);
    }
    return result;
}

int main() {
    vector<int> nums1 = {4, 1, 2};
    vector<int> nums2 = {1, 3, 4, 2};
    vector<int> result = nextGreaterElement(nums1, nums2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Locating each value's exact index first is necessary, since the "next greater" search must start strictly AFTER that specific position.
- The inner scan directly implements the definition of "next greater element" for one specific starting position.

---

## 7. Analyze the Brute Force

Correctly finds each value's next greater element, since it directly scans exactly as the definition requires.

> **Time and Space Complexity**
> 
> **Time:** O(m*n), where m = nums1.length and n = nums2.length: for each of the m queries, an O(n) search (find index) plus an O(n) scan.  
> **Space:** O(1) extra (excluding the output).

**Limitation:** repeating a full rightward scan for every queried value is wasteful, since nums2 itself never changes; a single monotonic stack pass over nums2 resolves ALL next-greater answers simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force redundantly rescans nums2 for every query. Instead, walk through nums2 ONCE, maintaining a monotonic decreasing stack of values still waiting for their next greater element. Whenever a new value is bigger than the stack's top, pop and record that new value as the answer for everything smaller on top, repeating until the stack's top is no longer smaller (or the stack is empty). After processing all of nums2, simply look up each value nums1 asks about in the resulting map (defaulting to -1 if never resolved).

Walk through nums2 with a stack. For each new value: while the stack is non-empty and its top is smaller than the new value, pop it and record the new value as its next-greater answer in a hash map. Push the new value. After the full walk, map each value in nums1 through the resulting hash map, defaulting to -1 for any value left unresolved.

---

## 9. Optimized Solution

Use a monotonic decreasing stack over nums2 to resolve every value's next greater element in one linear pass, then look up nums1's queries.

### Dry run for nums2 = [1,3,4,2]

| Value | Action | Stack after | Resolved this step |
|---|---|---|---|
| 1 | Push (stack empty) | [1] | - |
| 3 | 1 < 3: pop 1, resolve nextGreater[1]=3. Push 3 | [3] | 1 -> 3 |
| 4 | 3 < 4: pop 3, resolve nextGreater[3]=4. Push 4 | [4] | 3 -> 4 |
| 2 | 4 is not < 2: just push 2 | [4,2] | - |
| End of array | Stack has [4,2] left: both get -1 | - | 4 -> -1, 2 -> -1 |

> **Final answer**
> 
> Looking up nums1 = [4,1,2] in the resolved map gives [-1,3,-1], matching the expected result.

**python**

```python
def next_greater_element(nums1, nums2):
    next_greater = {}
    stack = []                                                              # a monotonic DECREASING stack of values still awaiting their answer
    for num in nums2:
        while stack and stack[-1] < num:                                    # num is the first bigger value for everything smaller on top
            next_greater[stack.pop()] = num
        stack.append(num)
    return [next_greater.get(x, -1) for x in nums1]                        # anything left on the stack at the end has no next greater (-1)


if __name__ == "__main__":
    print(next_greater_element([4, 1, 2], [1, 3, 4, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextGreaterElement(int[] nums1, int[] nums2) {
        Map<Integer, Integer> nextGreater = new HashMap<>();
        Deque<Integer> stack = new ArrayDeque<>();                                   // a monotonic DECREASING stack of values still awaiting their answer
        for (int num : nums2) {
            while (!stack.isEmpty() && stack.peek() < num) {                            // num is the first bigger value for everything smaller on top
                nextGreater.put(stack.pop(), num);
            }
            stack.push(num);
        }
        int[] result = new int[nums1.length];
        for (int i = 0; i < nums1.length; i++) {
            result[i] = nextGreater.getOrDefault(nums1[i], -1);                             // anything left on the stack at the end has no next greater (-1)
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums1 = {4, 1, 2};
        int[] nums2 = {1, 3, 4, 2};
        System.out.println(Arrays.toString(solution.nextGreaterElement(nums1, nums2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextGreaterElement(vector<int>& nums1, vector<int>& nums2) {
    unordered_map<int, int> nextGreater;
    vector<int> stack;                                                                    // a monotonic DECREASING stack of values still awaiting their answer
    for (int num : nums2) {
        while (!stack.empty() && stack.back() < num) {                                        // num is the first bigger value for everything smaller on top
            nextGreater[stack.back()] = num;
            stack.pop_back();
        }
        stack.push_back(num);
    }
    vector<int> result;
    for (int x : nums1) {
        result.push_back(nextGreater.count(x) ? nextGreater[x] : -1);                            // anything left on the stack at the end has no next greater (-1)
    }
    return result;
}

int main() {
    vector<int> nums1 = {4, 1, 2};
    vector<int> nums2 = {1, 3, 4, 2};
    vector<int> result = nextGreaterElement(nums1, nums2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m + n): each element of nums2 is pushed and popped at most once (O(n) total), plus O(m) for the final nums1 lookups.  
> **Space:** O(n), for the stack and the hash map in the worst case.

### Why This Works

Each value pushed onto the stack represents "a value still waiting to find something bigger further to its right." The moment a bigger value arrives, it is guaranteed to be the FIRST (nearest) bigger value for every smaller value currently sitting on top of the stack (since anything even bigger would have already resolved them earlier). Popping and resolving repeatedly correctly handles a new arrival resolving multiple waiting values at once.

| Case | What happens |
|---|---|
| A new value is bigger than the stack's top | Pop and resolve, possibly repeating for multiple smaller values below it |
| A new value is smaller than (or equal to) the stack's top | Simply pushed, joining the "waiting" values |
| Values remain on the stack after the full scan | They never found a next greater element, so they resolve to -1 |

### Code walkthrough

- The stack only ever holds values in DECREASING order from bottom to top, which is what makes the "pop while smaller" logic correct and efficient.
- A hash map (rather than directly modifying nums1) decouples solving for all of nums2 from the specific subset nums1 happens to ask about.
- The final list comprehension/loop simply looks up each nums1 value, defaulting to -1 for anything never resolved (left on the stack).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan nums2 per query) | O(m*n) | O(1) extra | Repeats work unnecessarily across queries |
| Optimized (monotonic stack, single pass over nums2) | O(m + n) | O(n) | Resolves every value in nums2 simultaneously, then a simple lookup for nums1 |

---

## 11. Key Takeaways

"Next greater element to the right," asked for many positions in the SAME array, is the defining signal for a monotonic decreasing stack: a single linear pass resolves every position's answer simultaneously, rather than repeating a scan per query.

### Common mistakes

- Rescanning nums2 separately for each value in nums1, missing the opportunity to solve for ALL of nums2 in a single combined pass.
- Popping only once per new value instead of repeatedly (in a while loop), which would fail to resolve multiple waiting smaller values at once.
- Forgetting the default -1 for values left on the stack at the very end.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums2 is in strictly decreasing order | Every value ends up with -1, since nothing bigger ever appears further right |
| nums2 is in strictly increasing order | Every value (except the last) resolves immediately, since each new value is bigger than everything currently waiting |
| nums1 equals nums2 exactly | Every value in nums1 gets a genuinely resolved (or -1) answer, no different from the general case |

### Interview tips

- Explicitly stating "solve for ALL of nums2 first, since nums1 is just a filter" up front avoids the common trap of treating nums1 as something requiring special handling during the main algorithm.

> **If The Interviewer Says This, Think This**
> 
> "Next greater/smaller element to the right" (for one or many queried positions) points directly to the monotonic stack technique.

### Interview Follow-up Questions

- How would you find the next SMALLER element instead? Use a monotonic INCREASING stack instead, popping while the top is LARGER than the new value.
- How would you handle a CIRCULAR array (as in Next Greater Element II elsewhere in this category)? Conceptually iterate over the array twice (or use modular indexing), letting values wrap around to search the beginning again.
- What is the amortized cost per element, and why? O(1) amortized, since each element is pushed exactly once and popped at most once across the entire algorithm, despite the appearance of a nested while loop.

### Pattern Connections

- The foundational monotonic stack pattern, directly extended (with circular wraparound) in Next Greater Element II and Next Greater Node in Linked List elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(m*n) time, O(1) extra space.  
> Optimized (monotonic stack, single pass): O(m + n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic decreasing stack for "next greater element"
- **Core Idea:** Solve for every value in nums2 simultaneously using a single stack pass; a new bigger arrival resolves the answer for every smaller value currently waiting on the stack
- **Time:** O(m + n)
- **Space:** O(n)
- **Most Important Observation:** nums1 is just a subset/filter; solving fully for nums2 first and looking up afterward avoids any redundant per-query work
- **Interview Difficulty:** Easy
- **One-line memory trick:** Monotonic decreasing stack; a bigger arrival resolves every smaller value waiting on top

---

# Practice in the code editor

## Problem

The next greater element of some element x in an array is the first greater element that is to the right of x in the same array.

You are given two distinct 0-indexed integer arrays nums1 and nums2, where nums1 is a subset of nums2.

For each 0 <= i < nums1.length, find the index j such that nums1[i] == nums2[j] and determine the next greater element of nums2[j] in nums2. If there is no next greater element, then the answer for this query is -1.

Return an array ans of length nums1.length such that ans[i] is the next greater element as described above.

Greater means strictly greater. The search for each value always happens in nums2, starting just after the position of that value in nums2; the order of values in nums1 only decides the order of the answers.

Follow up: Could you find an O(nums1.length + nums2.length) solution?

Input format: The first line contains an integer m, the length of nums1. The second line contains m space-separated integers, the elements of nums1. The third line contains an integer n, the length of nums2. The fourth line contains n space-separated integers, the elements of nums2.

Output format: Print the m values of ans, space-separated on a single line.

## Examples

**Example 1**

```
Input:  nums1 = [4,1,2], nums2 = [1,3,4,2]
Output: [-1,3,-1]
```

For 4: it is at index 2 of nums2 and the only value to its right is 2, so there is no next greater element and the answer is -1. For 1: it is at index 0 of nums2 and the next greater element is 3. For 2: it is the last element of nums2, so the answer is -1.
**Example 2**

```
Input:  nums1 = [2,4], nums2 = [1,2,3,4]
Output: [3,-1]
```

For 2: it is at index 1 of nums2 and the next greater element is 3. For 4: it is the last element of nums2, so the answer is -1.

## Constraints

- `1 <= nums1.length <= nums2.length <= 1000`
- `0 <= nums1[i], nums2[i] <= 10^4`
- `All integers in nums1 and nums2 are unique`
- `All the integers of nums1 also appear in nums2`

## Hints

<details><summary>Hint 1</summary>

Walk through nums2 once, maintaining a monotonic decreasing stack of values still waiting for their next greater element.

</details>

<details><summary>Hint 2</summary>

Whenever a new value is bigger than the stack's top, pop and record that new value as the top's answer, repeating while the top keeps being smaller.

</details>

<details><summary>Hint 3</summary>

After the full pass, values left on the stack have no next greater element (-1); look up nums1's queries in the resulting map.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m;
    vector<int> nums1(m);
    for (int i = 0; i < m; i++) cin >> nums1[i];
    cin >> n;
    vector<int> nums2(n);
    for (int i = 0; i < n; i++) cin >> nums2[i];

    // Write your solution here.
    // For each value in nums1, find its next greater element in nums2
    // (the first strictly larger value to its right, or -1 if none). A
    // monotonic decreasing stack over nums2 resolves all of them in one
    // pass. Print the results space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt();
        int[] nums1 = new int[m];
        for (int i = 0; i < m; i++) nums1[i] = sc.nextInt();
        int n = sc.nextInt();
        int[] nums2 = new int[n];
        for (int i = 0; i < n; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // For each value in nums1, find its next greater element in nums2
        // (the first strictly larger value to its right, or -1 if none). A
        // monotonic decreasing stack over nums2 resolves all of them in one
        // pass. Print the results space-separated.
    }
}

```

**python**

```python
def main():
    m = int(input())
    nums1 = list(map(int, input().split()))
    n = int(input())
    nums2 = list(map(int, input().split()))

    # Write your solution here.
    # For each value in nums1, find its next greater element in nums2
    # (the first strictly larger value to its right, or -1 if none). A
    # monotonic decreasing stack over nums2 resolves all of them in one
    # pass. Print the results space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const m = parseInt(data[0]);
const nums1 = data[1].split(' ').map(Number);
const n = parseInt(data[2]);
const nums2 = data[3].split(' ').map(Number);

// Write your solution here.
// For each value in nums1, find its next greater element in nums2
// (the first strictly larger value to its right, or -1 if none). A
// monotonic decreasing stack over nums2 resolves all of them in one
// pass. Print the results space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
4 1 2
4
1 3 4 2
```

Expected output:

```
-1 3 -1
```
**Test 2**

Input:

```
2
2 4
4
1 2 3 4
```

Expected output:

```
3 -1
```

