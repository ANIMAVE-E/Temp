# Fruit Into Baskets

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: re-walking from every start versus a single coordinated variable-size sliding window tracking at most 2 distinct types.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/fruit-into-baskets  
Code editor: https://algorithmxlr8.io/solve-dsa/fruit-into-baskets

## 1. Problem Statement

You are visiting a row of fruit trees, represented by the array **fruits**, where fruits[i] is the type of fruit the i-th tree produces. You have exactly two baskets, and each basket can hold only a single type of fruit (but unlimited quantity of that type). Starting from any tree, walk to the right, picking exactly one fruit from every tree along the way, stopping the moment you'd need a third basket. Return the maximum total number of fruits you can pick this way.

![](../images/fruit-into-baskets/1785007523071-601507855.png)

*Grow the window; shrink it once a third fruit type appears*

| Aspect | Detail |
|---|---|
| Input | An integer array fruits, representing the fruit type at each tree in a row |
| Output | The maximum number of fruits collectible using at most 2 distinct types, from any contiguous stretch of trees |
| Goal | Find this efficiently, without checking every possible starting point and re-walking from scratch |
| Constraints | 1 <= fruits.length <= 10^5; 0 <= fruits[i] < fruits.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST contiguous stretch meeting a condition | A variable-size sliding window, growing and shrinking as needed |
| The condition is "at most 2 distinct types" within the window | Track a frequency map of types currently in the window, shrinking whenever it holds more than 2 distinct keys |
| This is really "longest window with at most k distinct values", with k = 2 | The exact same technique as Subarrays with K Different Integers's atMost(k) helper, just returning the length directly |

---

## 3. Understand the Problem

Given an array fruits representing the fruit type at each tree in a row, and exactly two baskets (each holding only one fruit type), find the maximum number of fruits collectible from any contiguous stretch of trees using at most 2 distinct fruit types.

> **Analogy: Picking Fruit With Only Two Baskets**
> 
> Like walking down a row of fruit trees carrying exactly two baskets, one fruit type per basket, picking one fruit from every tree you pass, and having to stop the moment a third fruit type shows up because there's nowhere left to put it.

![](../images/fruit-into-baskets/1785007524896-166090173.png)

*Walk down the row picking fruit for two baskets, stopping the moment a third type appears*

---

## 4. Understand with Examples

### Example: fruits = [1, 2, 1]

| Step | Result | Why |
|---|---|---|
| The entire row [1,2,1] | only 2 distinct types (1 and 2) | Both baskets can hold everything here |
| Answer | 3 | All 3 trees can be picked using only 2 baskets |

### Example: fruits = [1, 2, 3, 2, 2]

| Step | Result | Why |
|---|---|---|
| The stretch [2,3,2,2] (indices 1-4) | 2 distinct types (2 and 3) | This is the longest stretch using only 2 fruit types |
| Answer | 4 | Starting from index 0 would require a third basket for the type at index 2 |

### Edge case: every tree has the same fruit type

When the entire row is a single fruit type, only one basket is ever needed, and the whole row can be picked, giving an answer equal to the full length of fruits.

---

## 5. How Should We Think?

Before checking every possible starting tree and walking forward from scratch, notice this is really asking for the longest window containing at most 2 distinct values, a well-known shape.

> 💡 **Building the Intuition**
> 
> Observation 1: "At most 2 baskets, one fruit type each" is exactly the same as "at most 2 distinct values allowed in the window".  
>   
> Observation 2: This is the exact same shape as Subarrays with K Different Integers's "at most k distinct" building block, just with k fixed at 2 and asking for the longest such window instead of counting them.  
>   
> Observation 3: Grow a window from the right, tracking a frequency count of fruit types currently inside it. Whenever the window holds more than 2 distinct types, shrink from the left until it holds at most 2 again.  
>   
> Observation 4: Track the maximum window length seen throughout this single coordinated pass.  
>   
> Recognizing "at most k distinct values in a window" as a named, reusable pattern immediately suggests the variable-size sliding window with a frequency map, rather than needing to rediscover the technique from scratch.

This is a direct, k=2 special case of the more general "longest/count of windows with at most k distinct values" sliding window pattern.

---

## 6. Brute Force Solution

For every possible starting tree, walk forward, adding fruit types to a set, stopping the moment a third distinct type would be needed.

### Step by step algorithm

- For every possible starting tree, walk forward one tree at a time, tracking the set of distinct fruit types seen so far.
- Stop extending the moment a third distinct type appears, and record the length of the stretch collected so far.

**python**

```python
def total_fruit(fruits):
    n = len(fruits)
    best = 0
    for start in range(n):
        types = set()
        end = start
        while end < n:
            types.add(fruits[end])                                       # try extending the window by one more tree
            if len(types) > 2:
                break                                                        # a third type appeared, this start can't extend further
            end += 1
        best = max(best, end - start)
    return best


if __name__ == "__main__":
    print(total_fruit([1, 2, 3, 2, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int totalFruit(int[] fruits) {
        int n = fruits.length;
        int best = 0;
        for (int start = 0; start < n; start++) {
            Set<Integer> types = new HashSet<>();
            int end = start;
            while (end < n) {
                types.add(fruits[end]);                                          // try extending the window by one more tree
                if (types.size() > 2) break;                                       // a third type appeared, this start can't extend further
                end++;
            }
            best = Math.max(best, end - start);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.totalFruit(new int[]{1, 2, 3, 2, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int totalFruit(vector<int>& fruits) {
    int n = (int)fruits.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        unordered_set<int> types;
        int end = start;
        while (end < n) {
            types.insert(fruits[end]);                                         // try extending the window by one more tree
            if (types.size() > 2) break;                                         // a third type appeared, this start can't extend further
            end++;
        }
        best = max(best, end - start);
    }
    return best;
}

int main() {
    vector<int> fruits = {1, 2, 3, 2, 2};
    cout << totalFruit(fruits) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh set is built for every starting position, since each independent walk needs to track its own distinct types.
- The inner walk breaks immediately once a third type would be needed, since continuing further from this same start could never produce a shorter, more useful result.
- best only ever increases, tracking the single longest qualifying stretch found across every starting position.

---

## 7. Analyze the Brute Force

Every possible starting position is checked directly, walking forward until a third type appears, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can walk forward up to n trees.  
> **Space:** O(1) extra, since at most 3 types are ever tracked in the set before stopping.

**Limitation:** restarting the walk and the type-tracking set from scratch at every new starting position ignores that a single coordinated sliding window can answer the same question in one linear pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats every starting tree independently, discarding useful information between them. Instead, grow a single window from the right, tracking a frequency map of fruit types currently inside it. Whenever the window holds more than 2 distinct types, shrink from the left until it holds at most 2 again. Since the left pointer only ever moves forward and never resets, the entire process runs in a single linear pass.

Maintain a window with a left and right boundary, along with a frequency map of fruit types in the window. Grow the window by advancing right. Whenever the frequency map holds more than 2 distinct keys, shrink from the left by removing trees until it holds at most 2 again. Track the maximum window length seen throughout.

---

## 9. Optimized Solution

Grow the window from the right, shrinking from the left only when a third distinct fruit type appears.

### Dry run for fruits = [1, 2, 3, 2, 2]

| right | Fruit added | Distinct types in window | Action | Best length so far |
|---|---|---|---|---|
| 0 | 1 | {1} | Fits (1 type), window grows | 1 |
| 1 | 2 | {1, 2} | Fits (2 types), window grows | 2 |
| 2 | 3 | {1, 2, 3} | 3 types, exceeds the limit of 2; shrink from the left (removing the tree at index 0) until only 2 types remain: window becomes [2,3] (indices 1-2) | 2 |
| 3 | 2 | {2, 3} | Fits (2 types), window grows to [2,3,2] (indices 1-3) | 3 |
| 4 | 2 | {2, 3} | Fits (2 types), window grows to [2,3,2,2] (indices 1-4) | 4 |

**python**

```python
def total_fruit(fruits):
    count = {}
    left = 0
    best = 0
    for right, fruit in enumerate(fruits):
        count[fruit] = count.get(fruit, 0) + 1                            # add this tree's fruit type to the window
        while len(count) > 2:                                              # more than 2 distinct types, shrink from the left
            count[fruits[left]] -= 1
            if count[fruits[left]] == 0:
                del count[fruits[left]]
            left += 1
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(total_fruit([1, 2, 3, 2, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int totalFruit(int[] fruits) {
        Map<Integer, Integer> count = new HashMap<>();
        int left = 0;
        int best = 0;
        for (int right = 0; right < fruits.length; right++) {
            count.merge(fruits[right], 1, Integer::sum);                          // add this tree's fruit type to the window
            while (count.size() > 2) {                                              // more than 2 distinct types, shrink from the left
                int leaving = fruits[left];
                count.merge(leaving, -1, Integer::sum);
                if (count.get(leaving) == 0) count.remove(leaving);
                left++;
            }
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.totalFruit(new int[]{1, 2, 3, 2, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int totalFruit(vector<int>& fruits) {
    unordered_map<int,int> count;
    int left = 0;
    int best = 0;
    for (int right = 0; right < (int)fruits.size(); right++) {
        count[fruits[right]]++;                                                  // add this tree's fruit type to the window
        while ((int)count.size() > 2) {                                            // more than 2 distinct types, shrink from the left
            int leaving = fruits[left];
            count[leaving]--;
            if (count[leaving] == 0) count.erase(leaving);
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    vector<int> fruits = {1, 2, 3, 2, 2};
    cout << totalFruit(fruits) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since left and right each advance forward at most n times total across the whole pass.  
> **Space:** O(1) extra, since the frequency map holds at most 3 entries at any moment (2 valid, plus the 1 that triggers a shrink).

### Why This Works

The frequency map tracks exactly how many trees of each fruit type currently fall within the window. Its size (the count of distinct keys) exceeding 2 means a third type has appeared, and shrinking from the left removes trees (decrementing their counts, and removing a type entirely once its count reaches 0) until only 2 distinct types remain, at which point the window is valid again and can resume growing.

| Case | What happens |
|---|---|
| Window has at most 2 distinct fruit types | Keep growing the window by advancing right |
| Window has more than 2 distinct fruit types | Shrink from the left until only 2 distinct types remain |

### Code walkthrough

- The frequency map is updated every time a tree enters the window (on growth) or leaves it (on shrink), always reflecting the window's current contents.
- The shrink is a while loop, since more than one tree might need to be removed from the left before the window drops back down to at most 2 distinct types.
- best is updated after any needed shrinking, always reflecting a currently-valid window's true length.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk from every start) | O(n squared) | O(1) extra | Each starting position independently re-walks, discarding shared work |
| Optimized (variable-size sliding window) | O(n) | O(1) extra | A single coordinated pass; left and right pointers each move forward at most n times total |

---

## 11. Key Takeaways

This problem is a direct, k=2 instance of the general "longest window with at most k distinct values" sliding window pattern, recognizable once the "2 baskets, 2 types" framing is translated into that language.

### Common mistakes

- Not recognizing this as an "at most k distinct" problem, and instead trying to special-case exactly 2 types with ad-hoc tracking variables.
- Shrinking the window by only one position instead of using a while loop, which can leave more than 2 distinct types in the window if multiple trees of the same leaving type needed removing.
- Forgetting to remove a fruit type from the frequency map entirely once its count reaches 0, which would incorrectly inflate the distinct-type count.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Every tree has the same fruit type | The entire row qualifies, since only 1 distinct type ever appears |
| fruits has only 1 or 2 trees total | The entire array always qualifies, since there can never be more than 2 distinct types |

### Interview tips

- Explicitly translate the "2 baskets" framing into "at most 2 distinct values", since recognizing the underlying pattern is the key step an interviewer is listening for.

> **If The Interviewer Says This, Think This**
> 
> "Find the longest contiguous stretch using at most k distinct types/baskets/colors" points toward a variable-size sliding window with a frequency map, shrinking whenever the distinct count exceeds k.

### Interview Follow-up Questions

- How would this change if you had 3 baskets instead of 2? The exact same technique applies directly, just replacing the distinct-count limit of 2 with 3.
- How would you count the total number of qualifying stretches, rather than find the longest one? This becomes the exact "at most k distinct" counting technique used in Subarrays with K Different Integers.
- What if baskets had a maximum CAPACITY as well as a type restriction? An additional running count per type, compared against the capacity, would need to be tracked alongside the distinct-type count.

### Pattern Connections

- A direct, k=2 special case of the "at most k distinct values" technique used in Subarrays with K Different Integers.
- Shares its variable-size sliding window shape with Longest Repeating Character Replacement and Minimum Size Subarray Sum, just with a different growth/shrink condition.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (variable-size sliding window): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window with a frequency map, the "at most k distinct values" pattern with k fixed at 2
- **Core Idea:** Grow the window until a third distinct fruit type appears, then shrink from the left until only 2 remain
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** "2 baskets, one type each" translates directly into "at most 2 distinct values in the window", a well-known reusable pattern
- **Interview Difficulty:** Medium
- **One-line memory trick:** Grow until a 3rd type appears, then shrink from the left until only 2 remain

---

# Practice in the code editor

## Problem

You are visiting a farm that has a single row of fruit trees arranged from left to right. The trees are represented by an integer array fruits where fruits[i] is the type of fruit the ith tree produces.

You want to collect as much fruit as possible. However, the owner has some strict rules that you must follow:

- You only have two baskets, and each basket can only hold a single type of fruit. There is no limit on the amount of fruit each basket can hold.
- Starting from any tree of your choice, you must pick exactly one fruit from every tree (including the start tree) while moving to the right. The picked fruits must fit in one of your baskets.
- Once you reach a tree with fruit that cannot fit in your baskets, you must stop.

Given the integer array fruits, return the maximum number of fruits you can pick. Equivalently, return the length of the longest contiguous subarray that contains at most two distinct values.

Input format: the first line contains n, the number of trees. The second line contains the n fruit types separated by spaces.

Output format: print a single integer, the maximum number of fruits you can pick.

## Examples

**Example 1**

```
Input:  fruits = [1,2,1]
Output: 3
```

We can pick from all 3 trees, because there are only two fruit types.
**Example 2**

```
Input:  fruits = [0,1,2,2]
Output: 3
```

We can pick from trees [1,2,2]. If we had started at the first tree, we would only pick from trees [0,1].
**Example 3**

```
Input:  fruits = [1,2,3,2,2]
Output: 4
```

We can pick from trees [2,3,2,2]. If we had started at the first tree, we would only pick from trees [1,2].

## Constraints

- `1 <= fruits.length <= 10^5`
- `0 <= fruits[i] < fruits.length`

## Hints

<details><summary>Hint 1</summary>

Having exactly 2 baskets, one fruit type each, is the same as allowing at most 2 distinct values in the window.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right, tracking a frequency map of fruit types currently inside it.

</details>

<details><summary>Hint 3</summary>

Whenever the window holds more than 2 distinct types, shrink from the left until only 2 remain.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> fruits(n);
    for (int i = 0; i < n; i++) cin >> fruits[i];

    // Write your solution here.
    // Print the maximum number of fruits collectible using at most 2
    // distinct fruit types from any contiguous stretch of trees.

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
        int[] fruits = new int[n];
        for (int i = 0; i < n; i++) fruits[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum number of fruits collectible using at most 2
        // distinct fruit types from any contiguous stretch of trees.
    }
}

```

**python**

```python
def main():
    n = int(input())
    fruits = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum number of fruits collectible using at most 2
    # distinct fruit types from any contiguous stretch of trees.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const fruits = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum number of fruits collectible using at most 2
// distinct fruit types from any contiguous stretch of trees.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
0 1 2 2
```

Expected output:

```
3
```
**Test 3**

Input:

```
5
1 2 3 2 2
```

Expected output:

```
4
```

