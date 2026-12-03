# Number of Visible People in a Queue

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, stack, monotonic stack · Category: Stacks

> Brute force to optimized: scanning to the right of every person versus a monotonic stack built from right to left.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-visible-people-in-a-queue  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-visible-people-in-a-queue

## 1. Problem Statement

**Problem Summary:** People with distinct heights stand in a row. Person i can see person j to the right when everyone between them is shorter than both. For every person, count how many people they can see to their right.

| Aspect | Detail |
|---|---|
| Input | An array heights of distinct integers |
| Output | An array where answer[i] is how many people person i sees to the right |
| Key Insight | Looking right, person i sees a chain of ever taller people, and the chain ends at the first person taller than i |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Everybody in between is shorter" | Next greater element and monotonic stack |
| An answer for every index based on elements to its right | Process from right to left with a stack |
| n up to 10^5 | O(n^2) pair checks are too slow |

---

## 3. Understand the Problem

Stand at person i and look right. Person i + 1 is always visible because nobody is in between. After that, a person j is visible only if they are taller than everyone between i and j, so the visible people form a chain of increasing heights. The chain stops as soon as we see someone taller than person i: that person is still visible, but they block everyone behind them, because anyone further right would need to be taller than them and min(heights[i], heights[j]) would still be at most heights[i].

> **Analogy: Looking Down a Row of Buildings**
> 
> From the roof of one building you look along a street of buildings. You see the next building, then only buildings that rise above everything in front of them. Once a building is taller than yours, it hides the rest of the street. The stack keeps exactly the skyline you would see from just behind each building.

---

## 4. Understand with Examples

### Example: heights = [10,6,8,5,11,9]

Person 0 (height 10) sees 6, then 8 because 8 is taller than 6, then 11 because 11 is taller than 8. 11 is taller than 10, so the view stops. The answer for person 0 is 3.

### Example: heights = [5,1,2,3,10]

Person 0 (height 5) sees 1, 2, 3 and 10, a chain of increasing heights, so the answer is 4. Person 1 (height 1) sees 2, which is already taller than them, so the answer is 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The people person i sees, from left to right, have strictly increasing heights.  
>   
> Observation 2: The first visible person taller than heights[i] is the last one person i sees.  
>   
> Observation 3: A person shorter than heights[i] standing right of i can never be seen by anyone left of i, because person i blocks them.

This means that when we move from right to left, every person shorter than the newcomer can be thrown away for good, which is exactly how a monotonic stack works.

---

## 6. Brute Force Solution

For every person i, walk to the right while tracking the tallest person between i and the current person j. Person j is visible if both heights[i] and heights[j] are larger than that tallest height. As soon as someone taller than person i appears, stop, because they hide everyone after them.

**python**

```python
def can_see_persons_count(heights):
    n = len(heights)
    answer = [0] * n
    for i in range(n):
        tallest_between = 0
        for j in range(i + 1, n):
            if min(heights[i], heights[j]) > tallest_between:
                answer[i] += 1
            tallest_between = max(tallest_between, heights[j])
            if heights[j] > heights[i]:
                break
    return answer
```

**java**

```java
class Solution {
    public int[] canSeePersonsCount(int[] heights) {
        int n = heights.length;
        int[] answer = new int[n];
        for (int i = 0; i < n; i++) {
            int tallestBetween = 0;
            for (int j = i + 1; j < n; j++) {
                if (Math.min(heights[i], heights[j]) > tallestBetween) answer[i]++;
                tallestBetween = Math.max(tallestBetween, heights[j]);
                if (heights[j] > heights[i]) break;
            }
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> canSeePersonsCount(vector<int>& heights) {
        int n = heights.size();
        vector<int> answer(n, 0);
        for (int i = 0; i < n; i++) {
            int tallestBetween = 0;
            for (int j = i + 1; j < n; j++) {
                if (min(heights[i], heights[j]) > tallestBetween) answer[i]++;
                tallestBetween = max(tallestBetween, heights[j]);
                if (heights[j] > heights[i]) break;
            }
        }
        return answer;
    }
};
```

### Why the code is written this way

- tallest_between is the maximum of heights[i + 1..j - 1], so the check is the formal definition from the statement.
- Heights are at least 1, so starting tallest_between at 0 makes person i + 1 always visible.
- Breaking at the first person taller than heights[i] is safe, because nobody after them can pass the min check.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, for example when heights are decreasing and every scan runs to the end.  
> **Space:** O(1) extra besides the answer array.

**Limitation:** for 10^5 people in decreasing order the inner loop runs about 5 * 10^9 times in total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans the same people again and again. Notice that the people person i can see are a chain of increasing heights starting at i + 1, which is the same chain person i + 1 would build, after removing the people shorter than heights[i]. So walk from right to left and keep a stack whose heights increase from top to bottom: it is the chain visible from just left of the current position. For person i, pop every stack entry shorter than heights[i]; each popped person is seen by i, and they are now hidden from everyone further left. If the stack is not empty after that, its top is the first person taller than i, who is also seen. Then push heights[i], since i is the first person anyone further left will see.

A monotonic stack processed from right to left counts, for each person, the shorter people they pop plus the one taller person who stops their view.

---

## 9. Optimized Solution

### Dry run for heights = [10,6,8,5,11,9]

| i | heights[i] | Popped (seen) | Taller top seen? | answer[i] | Stack after push (bottom to top) |
|---|---|---|---|---|---|
| 5 | 9 | none | no, stack empty | 0 | [9] |
| 4 | 11 | 9 | no, stack empty | 1 | [11] |
| 3 | 5 | none | yes, 11 | 1 | [11, 5] |
| 2 | 8 | 5 | yes, 11 | 2 | [11, 8] |
| 1 | 6 | none | yes, 8 | 1 | [11, 8, 6] |
| 0 | 10 | 6, 8 | yes, 11 | 3 | [11, 10] |

**python**

```python
def can_see_persons_count(heights):
    n = len(heights)
    answer = [0] * n
    stack = []
    for i in range(n - 1, -1, -1):
        count = 0
        while stack and stack[-1] < heights[i]:
            stack.pop()
            count += 1
        if stack:
            count += 1
        answer[i] = count
        stack.append(heights[i])
    return answer
```

**java**

```java
class Solution {
    public int[] canSeePersonsCount(int[] heights) {
        int n = heights.length;
        int[] answer = new int[n];
        int[] stack = new int[n];
        int top = 0;
        for (int i = n - 1; i >= 0; i--) {
            int count = 0;
            while (top > 0 && stack[top - 1] < heights[i]) {
                top--;
                count++;
            }
            if (top > 0) count++;
            answer[i] = count;
            stack[top++] = heights[i];
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> canSeePersonsCount(vector<int>& heights) {
        int n = heights.size();
        vector<int> answer(n, 0);
        vector<int> st;
        for (int i = n - 1; i >= 0; i--) {
            int count = 0;
            while (!st.empty() && st.back() < heights[i]) {
                st.pop_back();
                count++;
            }
            if (!st.empty()) count++;
            answer[i] = count;
            st.push_back(heights[i]);
        }
        return answer;
    }
};
```

### Why This Works

Before person i is processed, the stack from top to bottom is the chain of people visible from position i: person i + 1, then the next person taller than them, and so on, with strictly increasing heights. Person i sees chain members one by one until the first one taller than heights[i], and sees that one too, but nobody after it. The pops count exactly the shorter chain members, and the extra one counts the taller top if it exists. The popped people are shorter than person i and stand behind them, so nobody further left can ever see them, which makes removing them safe. Pushing heights[i] makes the stack the correct chain for position i - 1.

> **Time and Space Complexity**
> 
> **Time:** O(n), each person is pushed once and popped at most once.  
> **Space:** O(n) for the stack.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan right from every person | O(n^2) | O(1) extra | Shows the rule, too slow for 10^5. |
| Monotonic stack from right to left | O(n) | O(n) | Recommended: the expected interview answer. |

---

## 11. Key Takeaways

Next greater element problems hide inside many visibility questions. When an element blocks everything shorter behind it, a monotonic stack lets each element be removed once, and the number of pops is often the answer itself.

### Common Mistakes

- Counting only the pops and forgetting the taller person who stops the view.
- Counting the taller person even when the stack is empty, which gives the last person 1 instead of 0.
- Building the stack from left to right, which answers "who can see me from the left" instead.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single person | [0]. |
| Increasing heights, [1,2,3,4,5] | Everyone sees only the next person: [1,1,1,1,0]. |
| Decreasing heights, [5,4,3,2,1] | Each next person blocks the rest: [1,1,1,1,0]. |

### Interview Tips

Before coding, explain the two parts of the count: every shorter person you pop, plus one if someone taller is left on the stack. Walking through the dry run table for person 0 in the first example makes the logic very clear.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"heights may repeat"**, think: an equal height person is seen and also blocks the view, so pop entries with height less than or equal to heights[i], count them, and add one only if a strictly taller person remains.

### Interview Follow-up Questions

- How would you change the solution if equal heights were allowed?
- How would you count the people each person can see to their left?
- How would you return the total number of visible pairs in the whole queue?

### Pattern Connections

- Next Greater Element I and II (monotonic stack).
- Daily Temperatures (distance to the next greater element).
- Buildings With an Ocean View (visibility to one side).

> **Complexity Summary**
> 
> Scanning right from every person is O(n^2); a right to left monotonic stack is O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** monotonic stack, processed from right to left.
- **Count:** every shorter person popped, plus one taller person if the stack is not empty.
- **Push:** the current person after counting.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

There are n people standing in a queue, and they numbered from 0 to n - 1 in left to right order. You are given an array heights of distinct integers where heights[i] represents the height of the ith person.

A person can see another person to their right in the queue if everybody in between is shorter than both of them. More formally, the ith person can see the jth person if i  max(heights[i+1], heights[i+2], ..., heights[j-1]).

Return an array answer of length n where answer[i] is the number of people the ith person can see to their right in the queue.

Input format: the first line is n. The second line has the n values of heights.

Output format: print the n values of answer separated by spaces.

## Examples

**Example 1**

```
Input:  heights = [10,6,8,5,11,9]
Output: [3,1,2,1,1,0]
```

Person 0 can see person 1, 2, and 4. Person 1 can see person 2. Person 2 can see person 3 and 4. Person 3 can see person 4. Person 4 can see person 5. Person 5 can see no one since nobody is to the right of them.
**Example 2**

```
Input:  heights = [5,1,2,3,10]
Output: [4,1,1,1,0]
```

Person 0 can see everyone to the right, because each person in between is shorter than both ends. Persons 1, 2 and 3 can only see the next person, who blocks everyone after them. Person 4 is last and sees no one.

## Constraints

- `n == heights.length`
- `1 <= n <= 10^5`
- `1 <= heights[i] <= 10^5`
- `All the values of heights are unique.`

## Hints

<details><summary>Hint 1</summary>

Person i always sees person i + 1. After that, they see the next person taller than everyone seen so far, until someone taller than person i appears.

</details>

<details><summary>Hint 2</summary>

Process the queue from right to left and keep a stack of people who could still be seen from further left.

</details>

<details><summary>Hint 3</summary>

Pop every stack person shorter than heights[i] (each one is seen), then add one more if the stack is still not empty.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6
10 6 8 5 11 9
```

Expected output:

```
3 1 2 1 1 0
```
**Test 2**

Input:

```
5
5 1 2 3 10
```

Expected output:

```
4 1 1 1 0
```

