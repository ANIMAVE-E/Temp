# Design Browser History

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: design, arrays, stack, simulation · Category: Data Structure Design

> Brute force to optimized: two stacks that move one page per step versus one array with a current index and a last index that makes every call O(1).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-browser-history  
Code editor: https://algorithmxlr8.io/solve-dsa/design-browser-history

## 1. Problem Statement

**Problem Summary:** Design the history of a single browser tab. It starts on a homepage, visit(url) opens a new page and wipes the forward history, and back(steps) and forward(steps) move through the history as far as they can (never past either end) and return the url you land on.

| Aspect | Detail |
|---|---|
| Input | A homepage, then a sequence of visit, back and forward calls |
| Output | Nothing for the constructor and visit, the current url for back and forward |
| Key Insight | History is a row of pages with a cursor; visit cuts off everything after the cursor |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Move steps back, but if you can only return x steps you return only x" | A cursor index clamped with max and min |
| "visit clears up all the forward history" | Cut the row after the cursor, or just move an end marker |
| back and forward undo each other | Two stacks, or one array with an index |
| At most 5000 calls and steps up to 100 | O(steps) per call passes, O(1) per call is the clean answer |

---

## 3. Understand the Problem

Picture the history as a row of pages from the oldest (the homepage) to the newest, with a cursor on the page you are looking at. back(steps) moves the cursor left by steps, but it cannot go before the homepage. forward(steps) moves it right, but it cannot go past the newest page that is still valid. visit(url) is the only call that changes the row: everything to the right of the cursor is thrown away, the new url is placed right after the cursor, and the cursor moves onto it. back and forward return the url under the cursor after moving; the constructor and visit return nothing.

> **Analogy: Undo and Redo in an Editor**
> 
> In a text editor you can undo several steps and then redo them. But as soon as you type something new after undoing, the redo list is gone. back is undo, forward is redo, and visit is typing something new: it becomes the latest state and the old redo steps can never come back.

---

## 4. Understand with Examples

### Example: The LeetCode sequence

After visiting google.com, facebook.com and youtube.com the row is [leetcode.com, google.com, facebook.com, youtube.com] with the cursor on youtube.com. back(1) gives facebook.com, back(1) gives google.com and forward(1) gives facebook.com. visit(linkedin.com) cuts off youtube.com, so the row becomes [leetcode.com, google.com, facebook.com, linkedin.com]. forward(2) cannot move and returns linkedin.com, back(2) returns google.com, and back(7) can only move one step and returns leetcode.com.

### Example: Moving past the ends

With the row [a.com] and the cursor on a.com, back(5) stays on a.com because nothing is older, and forward(5) also stays because nothing is newer.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Pages before the cursor are never removed. Only the pages after the cursor can be thrown away, and only by visit.  
>   
> Observation 2: back and forward never change the row of pages; they only move the cursor.  
>   
> Observation 3: Moving steps positions at once is index arithmetic clamped to the valid range, so there is no need to walk one page at a time.  
>   
> Observation 4: Pages after the cursor do not have to be erased right away. It is enough to remember where the valid history ends.

So the whole design reduces to one array and two integers: where we are, and where the valid history ends.

---

## 6. Brute Force Solution

Model the browser with two stacks and a variable for the current page. The back stack holds the pages older than the current one, and the forward stack holds the pages we came back from. visit pushes the current page onto the back stack, makes url current and empties the forward stack. back(steps) repeats one step at a time: push the current page onto the forward stack and pop the back stack into current, until the steps run out or the back stack is empty. forward is the mirror image.

**python**

```python
class BrowserHistory:
    def __init__(self, homepage):
        self.back_stack = []
        self.forward_stack = []
        self.current = homepage

    def visit(self, url):
        self.back_stack.append(self.current)
        self.current = url
        self.forward_stack = []

    def back(self, steps):
        while steps > 0 and self.back_stack:
            self.forward_stack.append(self.current)
            self.current = self.back_stack.pop()
            steps -= 1
        return self.current

    def forward(self, steps):
        while steps > 0 and self.forward_stack:
            self.back_stack.append(self.current)
            self.current = self.forward_stack.pop()
            steps -= 1
        return self.current
```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

class BrowserHistory {
    private Deque<String> backStack = new ArrayDeque<>();
    private Deque<String> forwardStack = new ArrayDeque<>();
    private String current;

    public BrowserHistory(String homepage) {
        current = homepage;
    }

    public void visit(String url) {
        backStack.push(current);
        current = url;
        forwardStack.clear();
    }

    public String back(int steps) {
        while (steps > 0 && !backStack.isEmpty()) {
            forwardStack.push(current);
            current = backStack.pop();
            steps--;
        }
        return current;
    }

    public String forward(int steps) {
        while (steps > 0 && !forwardStack.isEmpty()) {
            backStack.push(current);
            current = forwardStack.pop();
            steps--;
        }
        return current;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BrowserHistory {
    stack<string> backStack, forwardStack;
    string current;
public:
    BrowserHistory(string homepage) {
        current = homepage;
    }

    void visit(string url) {
        backStack.push(current);
        current = url;
        forwardStack = stack<string>();
    }

    string back(int steps) {
        while (steps > 0 && !backStack.empty()) {
            forwardStack.push(current);
            current = backStack.top();
            backStack.pop();
            steps--;
        }
        return current;
    }

    string forward(int steps) {
        while (steps > 0 && !forwardStack.empty()) {
            backStack.push(current);
            current = forwardStack.top();
            forwardStack.pop();
            steps--;
        }
        return current;
    }
};
```

### Why the code is written this way

- The top of the back stack is always the page just before the current one, so one step back is one pop.
- Every page we leave by going back is pushed onto the forward stack, so forward replays the pages in the right order.
- visit empties the forward stack because a new page makes the old forward pages unreachable.
- Each loop stops early when its stack runs out, which is exactly the rule "move at most steps".

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) for the constructor, O(1) amortised for visit (each page cleared from the forward stack was pushed there by an earlier back step), and O(min(steps, n)) for back and forward because they move one page per step.  
> **Space:** O(n), where n is the number of visit calls, since every page sits in one of the two stacks or in current.

**Limitation:** back and forward walk one page per step, so back(100) does 100 pushes and pops even though only the landing page matters. With 5000 calls this still passes, but the work grows with the distance moved instead of being constant.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Notice that the two stacks together always describe one row of pages in order: the back stack from bottom to top, then current, then the forward stack from top to bottom. Store that row in a single array and keep an index cur for the current page and an index last for the newest valid page. Now back(steps) is cur = max(0, cur - steps) and forward(steps) is cur = min(last, cur + steps). For visit, instead of deleting the forward pages, write url at position cur + 1 (overwrite the slot if it exists, append otherwise) and set last = cur + 1. Old entries beyond last are still in the array, but they can never be returned because forward is clamped by last, and later visits overwrite them.

One array, a cursor and an end marker turn every operation into constant time index arithmetic.

---

## 9. Optimized Solution

### Dry run for the LeetCode sequence starting from "leetcode.com"

| Operation | Valid history (index 0 to last) | cur | last | Returns |
|---|---|---|---|---|
| BrowserHistory("leetcode.com") | [leetcode.com] | 0 | 0 | null |
| visit("google.com") | [leetcode.com, google.com] | 1 | 1 | null |
| visit("facebook.com") | [leetcode.com, google.com, facebook.com] | 2 | 2 | null |
| visit("youtube.com") | [leetcode.com, google.com, facebook.com, youtube.com] | 3 | 3 | null |
| back(1) | unchanged | max(0, 2) = 2 | 3 | facebook.com |
| back(1) | unchanged | max(0, 1) = 1 | 3 | google.com |
| forward(1) | unchanged | min(3, 2) = 2 | 3 | facebook.com |
| visit("linkedin.com") | [leetcode.com, google.com, facebook.com, linkedin.com] (youtube.com overwritten) | 3 | 3 | null |
| forward(2) | unchanged | min(3, 5) = 3 | 3 | linkedin.com |
| back(2) | unchanged | max(0, 1) = 1 | 3 | google.com |
| back(7) | unchanged | max(0, -6) = 0 | 3 | leetcode.com |

**python**

```python
class BrowserHistory:
    def __init__(self, homepage):
        self.history = [homepage]
        self.cur = 0
        self.last = 0

    def visit(self, url):
        self.cur += 1
        if self.cur < len(self.history):
            self.history[self.cur] = url
        else:
            self.history.append(url)
        self.last = self.cur

    def back(self, steps):
        self.cur = max(0, self.cur - steps)
        return self.history[self.cur]

    def forward(self, steps):
        self.cur = min(self.last, self.cur + steps)
        return self.history[self.cur]
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

class BrowserHistory {
    private List<String> history = new ArrayList<>();
    private int cur = 0;
    private int last = 0;

    public BrowserHistory(String homepage) {
        history.add(homepage);
    }

    public void visit(String url) {
        cur++;
        if (cur < history.size()) history.set(cur, url);
        else history.add(url);
        last = cur;
    }

    public String back(int steps) {
        cur = Math.max(0, cur - steps);
        return history.get(cur);
    }

    public String forward(int steps) {
        cur = Math.min(last, cur + steps);
        return history.get(cur);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BrowserHistory {
    vector<string> history;
    int cur = 0;
    int last = 0;
public:
    BrowserHistory(string homepage) {
        history.push_back(homepage);
    }

    void visit(string url) {
        cur++;
        if (cur < (int)history.size()) history[cur] = url;
        else history.push_back(url);
        last = cur;
    }

    string back(int steps) {
        cur = max(0, cur - steps);
        return history[cur];
    }

    string forward(int steps) {
        cur = min(last, cur + steps);
        return history[cur];
    }
};
```

### Why This Works

The array always holds the valid history in positions 0 to last, oldest first, and cur points at the page on screen. From cur we can move back at most cur positions and forward at most last - cur positions, which is exactly what the clamps max(0, ...) and min(last, ...) enforce. visit makes position cur + 1 the newest page and sets last there, so any older entries beyond it fall outside the valid range and can never be returned; the next visits simply overwrite them.

> **Time and Space Complexity**
> 
> **Time:** O(1) for every call (appending to the array is amortised O(1)).  
> **Space:** O(n), where n is the number of visit calls.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Two stacks, one page per step | O(steps) for back and forward, O(1) amortised for visit | O(n) | Good first answer that is easy to explain. |
| Doubly linked list with a current node | O(steps) for back and forward, O(1) for visit | O(n) | Same speed as two stacks with more code. |
| Array with cur and last indices | O(1) for every call | O(n) | Recommended: the simplest code and constant time. |

---

## 11. Key Takeaways

When a history can be undone and redone, think of it as a row with a cursor. Moving through it is index arithmetic with clamping, and clearing the future can be done lazily by moving an end marker instead of deleting anything.

### Common Mistakes

- Forgetting that visit clears the forward history, so forward can still reach pages from an abandoned branch.
- Using len(history) - 1 as the limit for forward after an overwrite instead of last, which lets forward reach stale pages.
- Truncating the array with a slice or erase on every visit, which costs O(n) per visit.
- Forgetting the clamp in back, so the index goes below 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| back with more steps than the history has | Stops at the homepage. |
| forward right after a visit | Stays on the current page because there is no forward history. |
| Visiting the same url as the current page | It is still a new entry, so back(1) returns the same url. |
| visit after going back | The forward pages are cut off and the new page becomes the newest. |

### Interview Tips

Start by drawing the row of pages with an arrow for the current page. Once the interviewer agrees that back and forward only move the arrow, the array solution with clamps follows naturally, and you can mention the two stack version as the first idea.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"make back and forward O(1)"**, think: replace the stacks or the linked list with one array and two indices, cur and last, and clamp every move.

### Interview Follow-up Questions

- How would you add a call that returns every page in the valid history?
- How would you cap the history at the last k pages to bound memory?
- How would you support several tabs, each with its own history?
- What changes if visiting the url that is already on screen should not create a new entry?

### Pattern Connections

- Design a Text Editor (a cursor that moves left and right with clamping).
- Min Stack (a stack based design with constant time queries).
- LRU Cache (another design problem where every operation must be O(1)).

> **Complexity Summary**
> 
> Two stacks cost O(steps) per back or forward call; one array with cur and last indices makes every call O(1) with O(n) space.

---

## 12. Final Summary

- **Pattern:** an array with a cursor.
- **State:** history array, cur and last.
- **Moves:** cur = max(0, cur - steps) and cur = min(last, cur + steps).
- **Visit:** write at cur + 1 and set last = cur + 1.
- **Time:** O(1) per call; **Space:** O(n).

---

# Practice in the code editor

## Problem

You have a browser of one tab where you start on the homepage and you can visit another url, get back in the history number of steps or move forward in the history number of steps.

Implement the BrowserHistory class:

- BrowserHistory(string homepage) Initializes the object with the homepage of the browser.
- void visit(string url) Visits url from the current page. It clears up all the forward history.
- string back(int steps) Move steps back in history. If you can only return x steps in the history and steps > x, you will return only x steps. Return the current url after moving back in history at most steps.
- string forward(int steps) Move steps forward in history. If you can only forward x steps in the history and steps > x, you will forward only x steps. Return the current url after forwarding in history at most steps.

On this website the calls are given as a list of operations, one per line. The first operation always constructs the object with the homepage. For every operation print one line: null for the constructor and for visit (they return nothing, like the null entries in the LeetCode output array), and the returned url for back and forward.

Input format: the first line is q, the number of operations. Each of the next q lines is one operation: "BrowserHistory homepage" (always the first operation), "visit url", "back steps" or "forward steps".

Output format: q lines, one per operation: null for BrowserHistory and visit, and the current url returned by each back and forward call.

## Examples

**Example 1**

```
Input:  ["BrowserHistory","visit","visit","visit","back","back","forward","visit","forward","back","back"]
[["leetcode.com"],["google.com"],["facebook.com"],["youtube.com"],[1],[1],[1],["linkedin.com"],[2],[2],[7]]
Output: [null,null,null,null,"facebook.com","google.com","facebook.com",null,"linkedin.com","google.com","leetcode.com"]
```

BrowserHistory("leetcode.com") starts on "leetcode.com". visit("google.com"), visit("facebook.com") and visit("youtube.com") open one page after another. back(1): you are in "youtube.com", move back to "facebook.com" and return it. back(1): you are in "facebook.com", move back to "google.com" and return it. forward(1): you are in "google.com", move forward to "facebook.com" and return it. visit("linkedin.com"): you are in "facebook.com", visit "linkedin.com", which clears the forward history. forward(2): you are in "linkedin.com" and cannot move forward any steps. back(2): you are in "linkedin.com", move back two steps to "facebook.com" then to "google.com" and return "google.com". back(7): you are in "google.com" and can move back only one step to "leetcode.com", so return "leetcode.com".
**Example 2**

```
Input:  ["BrowserHistory","visit","back","visit","forward","back"]
[["home.com"],["a.com"],[1],["b.com"],[1],[1]]
Output: [null,null,"home.com",null,"b.com","home.com"]
```

After visiting "a.com", back(1) returns "home.com". Visiting "b.com" from "home.com" clears "a.com" from the forward history, so forward(1) has nowhere to go and returns "b.com". back(1) returns "home.com".

## Constraints

- `1 <= homepage.length <= 20`
- `1 <= url.length <= 20`
- `1 <= steps <= 100`
- `homepage and url consist of '.' or lower case English letters.`
- `At most 5000 calls will be made to visit, back, and forward.`

## Hints

<details><summary>Hint 1</summary>

Keep every visited page in one list, oldest first, and remember the index of the page you are on.

</details>

<details><summary>Hint 2</summary>

back and forward only move that index. Clamp it so it never goes below the homepage or past the newest page that is still valid.

</details>

<details><summary>Hint 3</summary>

visit writes the url right after the current index and marks that position as the new end of history, which cuts off the forward pages in O(1) without deleting anything.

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
11
BrowserHistory leetcode.com
visit google.com
visit facebook.com
visit youtube.com
back 1
back 1
forward 1
visit linkedin.com
forward 2
back 2
back 7
```

Expected output:

```
null
null
null
null
facebook.com
google.com
facebook.com
null
linkedin.com
google.com
leetcode.com
```
**Test 2**

Input:

```
6
BrowserHistory home.com
visit a.com
back 1
visit b.com
forward 1
back 1
```

Expected output:

```
null
null
home.com
null
b.com
home.com
```

