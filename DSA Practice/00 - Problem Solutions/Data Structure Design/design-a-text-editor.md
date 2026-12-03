# Design a Text Editor

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: design, stack, string, linked-list · Category: Data Structure Design

> Brute force to optimized: a single string with cursor-index slicing versus two stacks split at the cursor, both edited only at their tops.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-a-text-editor  
Code editor: https://algorithmxlr8.io/solve-dsa/design-a-text-editor

## 1. Problem Statement

**Problem Summary:** Design a text editor with a cursor. Implement addText(text) (append text at the cursor), deletePrevChars(k) (delete up to k characters just before the cursor, returning the actual number deleted), cursorLeft(k) (move the cursor left up to k positions) and cursorRight(k) (move the cursor right up to k positions), both returning the last min(10, current text length before the cursor) characters immediately before the cursor after moving.

![](../images/design-a-text-editor/1785418662521-604769336.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of addText, deletePrevChars, cursorLeft, cursorRight calls |
| Output | deletePrevChars returns the count deleted; cursorLeft/Right return up to 10 characters before the new cursor position |
| Goal | Efficient amortized operations, avoiding O(n) string manipulation per call |
| Constraints | Total text length up to 4*10^5, up to 2*10^4 calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Cursor splits text into a before-part and after-part, with movement and edits both near the cursor" | The classic two-stack (or gap buffer) text editor technique |
| Edits (add/delete) only ever happen right at the cursor | Both stacks only need push/pop at their tops, never arbitrary-position insertion |

---

## 3. Understand the Problem

The cursor divides the current text into everything before it and everything after it. addText inserts right at the cursor (extending the before-part), deletePrevChars removes from just before the cursor, and cursorLeft/cursorRight shift characters across the cursor boundary in one direction or the other.

> **Analogy: Two Piles of Cards Representing Text Before and After a Cursor**
> 
> Picture the text as two piles of cards placed face up: one pile holding everything BEFORE the cursor (read bottom to top, left to right), and one holding everything AFTER (read top to bottom for correct left-to-right order). Typing adds a card to the top of the "before" pile; moving the cursor moves cards, one at a time, from the top of one pile to the top of the other.

![](../images/design-a-text-editor/1785418664458-432562203.png)

*A left stack (before cursor) and a right stack (after cursor), both edited only at their tops*

---

## 4. Understand with Examples

### Example: addText("leetcode"), deletePrevChars(4), addText("practice"), cursorRight(3), cursorLeft(8), deletePrevChars(10), cursorLeft(2), cursorRight(6)

| Call | Result |
|---|---|
| deletePrevChars(4) (after addText("leetcode")) | 4 |
| cursorRight(3) (after addText("practice")) | "etpractice" |
| cursorLeft(8) | "leet" |
| deletePrevChars(10) | 4 |
| cursorLeft(2) | "" |
| cursorRight(6) | "practi" |

---

## 5. How Should We Think?

Before representing the text as one long string with cursor-index-based slicing (which requires O(n) shifting for every edit), notice that maintaining TWO separate stacks, one for everything before the cursor and one for everything after, lets every operation touch only the very TOP of one stack at a time, since the cursor only ever interacts with characters immediately adjacent to it.

> 💡 **Building the Intuition**
> 
> Observation 1: addText always inserts right where the cursor is, which is exactly the top of the "before cursor" stack, an O(1) push per character.  
>   
> Observation 2: deletePrevChars removes characters immediately before the cursor, exactly the top of the "before cursor" stack, an O(1) pop per character removed.  
>   
> Observation 3: cursorLeft(k) moves the cursor left, which means characters that were just before the cursor are now just after it, so popping from the left stack and pushing onto the right stack, one at a time, correctly simulates this movement.  
>   
> Observation 4: cursorRight(k) is symmetric, popping from the right stack and pushing onto the left stack. After any cursor movement, the required "up to 10 characters before the cursor" is simply the top (up to) 10 elements of the left stack, read in the correct order.

This leads to two stacks, left (characters before the cursor) and right (characters after), with addText/deletePrevChars only touching the left stack's top, and cursorLeft/cursorRight moving characters one at a time between the two stacks' tops.

---

## 6. Brute Force Solution

Maintain the text as a single string, with a separate cursor index. Every operation directly manipulates the string via slicing/concatenation.

### Step by step algorithm

- addText(text): insert text into the string at the cursor index, and advance the cursor by text's length.
- deletePrevChars(k): remove up to k characters from the string just before the cursor index, adjusting the cursor accordingly.
- cursorLeft(k)/cursorRight(k): adjust the cursor index directly (clamped to valid bounds), then slice out the last 10 characters before the new cursor position.

**python**

```python
class TextEditorBrute:
    def __init__(self):
        self.text = ''
        self.cursor = 0

    def add_text(self, text):
        self.text = self.text[:self.cursor] + text + self.text[self.cursor:]   # O(n) string rebuild
        self.cursor += len(text)

    def delete_prev_chars(self, k):
        actual = min(k, self.cursor)
        self.text = self.text[:self.cursor - actual] + self.text[self.cursor:]  # O(n) string rebuild
        self.cursor -= actual
        return actual

    def cursor_left(self, k):
        self.cursor = max(0, self.cursor - k)
        return self.text[max(0, self.cursor - 10):self.cursor]

    def cursor_right(self, k):
        self.cursor = min(len(self.text), self.cursor + k)
        return self.text[max(0, self.cursor - 10):self.cursor]
```

**java**

```java
public class Main {
    StringBuilder text = new StringBuilder();
    int cursor = 0;

    void addText(String t) {
        text.insert(cursor, t);                          // O(n) shift
        cursor += t.length();
    }

    int deletePrevChars(int k) {
        int actual = Math.min(k, cursor);
        text.delete(cursor - actual, cursor);              // O(n) shift
        cursor -= actual;
        return actual;
    }

    String cursorLeft(int k) {
        cursor = Math.max(0, cursor - k);
        return text.substring(Math.max(0, cursor - 10), cursor);
    }

    String cursorRight(int k) {
        cursor = Math.min(text.length(), cursor + k);
        return text.substring(Math.max(0, cursor - 10), cursor);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class TextEditorBrute {
public:
    string text;
    int cursor = 0;

    void addText(string t) {
        text.insert(cursor, t);                            // O(n) shift
        cursor += t.size();
    }

    int deletePrevChars(int k) {
        int actual = min(k, cursor);
        text.erase(cursor - actual, actual);                 // O(n) shift
        cursor -= actual;
        return actual;
    }

    string cursorLeft(int k) {
        cursor = max(0, cursor - k);
        return text.substr(max(0, cursor - 10), min(10, cursor));
    }

    string cursorRight(int k) {
        cursor = min((int)text.size(), cursor + k);
        return text.substr(max(0, cursor - 10), min(10, cursor));
    }
};
```

### Why the code is written this way

- A single string with a cursor index directly models the editor's state, easy to reason about.
- Every insert or delete requires shifting all characters after the cursor, an O(n) cost per call, too slow for up to 4*10^5 total characters across 2*10^4 calls.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per addText/deletePrevChars call (shifting), O(1) plus O(10) per cursor move (aside from the O(n) shift needed if using a plain string's cursor tracking naively; some implementations avoid the shift for pure moves but string-based inserts/deletes remain O(n)).  
> **Space:** O(n) for the string.

**Limitation:** since edits only ever happen right at the cursor, representing the text as two separate stacks (one per side of the cursor) turns every edit and cursor move into an O(1)-per-character operation, with no shifting required.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why string shifting is unnecessary: addText and deletePrevChars ALWAYS operate right at the cursor position, never anywhere else, so there is no need for a data structure supporting arbitrary-position insertion/deletion.  
>   
> The two-stack design: represent everything before the cursor as a stack (top = character immediately before the cursor) and everything after as another stack (top = character immediately after the cursor).  
>   
> Why cursor movement becomes O(1) per character: moving the cursor left by one position means the character just before it becomes the character just after it, exactly a pop from the left stack followed by a push onto the right stack (and the symmetric operation for moving right).  
>   
> The core idea: two stacks, edited only at their tops, directly modeling "everything before" and "everything after" the cursor, giving O(1) amortized cost per character for every operation.

Maintain a left stack (before cursor) and a right stack (after cursor). addText pushes each character onto the left stack. deletePrevChars pops from the left stack. cursorLeft/cursorRight move characters between the two stacks' tops, one at a time. Both cursor moves return the top (up to) 10 characters of the left stack, in order.

---

## 9. Optimized Solution

### Dry run for addText("leetcode"), deletePrevChars(4), addText("practice")

| Step | Left stack (bottom to top) | Right stack |
|---|---|---|
| addText("leetcode") | l,e,e,t,c,o,d,e | empty |
| deletePrevChars(4) | l,e,e,t (4 popped) | empty |
| addText("practice") | l,e,e,t,p,r,a,c,t,i,c,e | empty |

![](../images/design-a-text-editor/1785418667606-839047705.png)

*Two stacks, edited only at their tops, give O(1) amortized cost per operation*

**python**

```python
class TextEditor:
    def __init__(self):
        self.left = []          # characters before the cursor, top = closest to cursor
        self.right = []         # characters after the cursor, top = closest to cursor

    def add_text(self, text):
        for c in text:
            self.left.append(c)                    # push onto left, O(1) per char

    def delete_prev_chars(self, k):
        count = 0
        while k > 0 and self.left:
            self.left.pop()                          # pop from left, O(1) per char
            k -= 1
            count += 1
        return count

    def cursor_left(self, k):
        while k > 0 and self.left:
            self.right.append(self.left.pop())        # move left -> right
            k -= 1
        return ''.join(self.left[-10:])

    def cursor_right(self, k):
        while k > 0 and self.right:
            self.left.append(self.right.pop())         # move right -> left
            k -= 1
        return ''.join(self.left[-10:])
```

**java**

```java
import java.util.*;

class TextEditor {
    Deque<Character> left = new ArrayDeque<>();     // characters before the cursor
    Deque<Character> right = new ArrayDeque<>();    // characters after the cursor

    void addText(String text) {
        for (char c : text.toCharArray()) left.push(c);      // push onto left, O(1) per char
    }

    int deletePrevChars(int k) {
        int count = 0;
        while (k-- > 0 && !left.isEmpty()) { left.pop(); count++; }  // pop from left
        return count;
    }

    String cursorLeft(int k) {
        while (k-- > 0 && !left.isEmpty()) right.push(left.pop());    // move left -> right
        StringBuilder sb = new StringBuilder();
        Iterator<Character> it = left.iterator();
        List<Character> buf = new ArrayList<>();
        while (it.hasNext() && buf.size() < 10) buf.add(it.next());
        for (int i = buf.size() - 1; i >= 0; i--) sb.append(buf.get(i));
        return sb.toString();
    }

    String cursorRight(int k) {
        while (k-- > 0 && !right.isEmpty()) left.push(right.pop());     // move right -> left
        StringBuilder sb = new StringBuilder();
        Iterator<Character> it = left.iterator();
        List<Character> buf = new ArrayList<>();
        while (it.hasNext() && buf.size() < 10) buf.add(it.next());
        for (int i = buf.size() - 1; i >= 0; i--) sb.append(buf.get(i));
        return sb.toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class TextEditor {
public:
    vector<char> left, right;             // left: before cursor, right: after cursor

    void addText(string text) {
        for (char c : text) left.push_back(c);              // push onto left, O(1) per char
    }

    int deletePrevChars(int k) {
        int count = 0;
        while (k-- > 0 && !left.empty()) { left.pop_back(); count++; }  // pop from left
        return count;
    }

    string cursorLeft(int k) {
        while (k-- > 0 && !left.empty()) { right.push_back(left.back()); left.pop_back(); }  // move left -> right
        int start = max(0, (int)left.size() - 10);
        return string(left.begin() + start, left.end());
    }

    string cursorRight(int k) {
        while (k-- > 0 && !right.empty()) { left.push_back(right.back()); right.pop_back(); }  // move right -> left
        int start = max(0, (int)left.size() - 10);
        return string(left.begin() + start, left.end());
    }
};
```

### Why This Works

Since every operation (typing, deleting, or moving the cursor) only ever interacts with characters immediately adjacent to the cursor, representing the text as two stacks split at the cursor means every such interaction only ever touches the TOP of one stack, an O(1) operation. Moving the cursor by k positions correctly transfers exactly k characters (one at a time) between the two stacks' tops, preserving their correct relative order on each side, since a stack pop-then-push exactly reverses, then re-reverses, the traversal direction appropriately for the two representations.

> **Time and Space Complexity**
> 
> **Time:** O(1) amortized per character for addText, deletePrevChars, and cursor moves (each character moves between structures a bounded number of times); O(10) to extract the trailing substring for cursor moves.  
> **Space:** O(total text length) for the two stacks combined.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Single string with cursor index | O(n) per addText/deletePrevChars | O(n) | Correct, but too slow for large total text length. |
| Two stacks split at the cursor | O(1) amortized per character | O(n) | The expected, efficient, classic text-editor design. |

---

## 11. Key Takeaways

Design a Text Editor is the canonical "two stacks split at a cursor" design problem, exploiting that all edits and moves only ever touch the boundary between the two halves.

### Common Mistakes

- Forgetting to clamp k to the available characters on the relevant side (fewer characters may remain than requested to delete or move over).
- Reading the left stack's trailing 10 characters in the wrong order (must read them in original left-to-right text order, not stack-pop order).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| cursorLeft/cursorRight called with the cursor already at an extreme end | Simply moves as far as possible and stops, returning the trailing characters correctly. |
| deletePrevChars(k) with fewer than k characters before the cursor | Deletes only what is available, returning the actual (smaller) count. |

### Interview Tips

Explicitly stating "since all edits happen at the cursor, two stacks split there turn every operation into a top-of-stack push/pop" is the key insight that should be stated before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"a cursor divides data into a before-part and after-part, with edits near the cursor"**, think: two stacks split at the cursor, edited only at their tops.

### Interview Follow-up Questions

- How would you support undo/redo on top of this design?
- How would you support inserting or deleting NOT at the cursor, but at an arbitrary position?

### Pattern Connections

- The "gap buffer" data structure used in real text editors, a close relative of this two-stack technique.
- Any "cursor/pointer splits a sequence into two actively-edited halves" design problem.

> **Complexity Summary**
> 
> The single-string approach costs O(n) per edit due to shifting; the two-stack approach costs O(1) amortized per character for every operation, both using O(n) total space.

---

## 12. Final Summary

- **Pattern:** two stacks split at the cursor, one for "before" and one for "after," edited only at their tops.
- **Core Idea:** addText/deletePrevChars only touch the left stack's top; cursor moves transfer characters one at a time between the two stacks' tops.
- **Time:** O(n) per edit for the single-string approach, O(1) amortized per character for the two-stack approach.
- **Space:** O(n) for both.
- **Most Important Observation:** since all edits and moves happen exactly at the cursor, splitting the text into two stacks there turns every operation into an O(1) top-of-stack access.
- **Interview Difficulty:** a well-known, practical design problem modeling real text-editor internals.
- **One line memory trick:** two stacks split at the cursor; moving the cursor pops from one, pushes onto the other.

---

# Practice in the code editor

## Problem

Design a text editor with a cursor that can do the following:
- Add text to where the cursor is.
- Delete text from where the cursor is (simulating the backspace key).
- Move the cursor either left or right.

When deleting text, only characters to the left of the cursor will be deleted. The cursor will also remain within the actual text and cannot be moved beyond it. More formally, we have that 0 <= cursor.position <= currentText.length always holds.

Implement the TextEditor class:
- TextEditor() Initializes the object with empty text.
- void addText(string text) Appends text to where the cursor is. The cursor ends to the right of text.
- int deletePrevChars(int k) Deletes k characters to the left of the cursor. Returns the number of characters actually deleted.
- string cursorLeft(int k) Moves the cursor to the left k times. Returns the last min(10, len) characters to the left of the cursor, where len is the number of characters to the left of the cursor.
- string cursorRight(int k) Moves the cursor to the right k times. Returns the last min(10, len) characters to the left of the cursor, where len is the number of characters to the left of the cursor.

addText inserts at the cursor, so text to the right of the cursor stays after the inserted part. If fewer than k characters are available, deletePrevChars deletes as many as possible and the cursor moves stop at the ends of the text. The string returned by cursorLeft or cursorRight is empty when the cursor is at position 0.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: addText s (s is a word of lowercase letters), deletePrevChars k, cursorLeft k, or cursorRight k.

Output format: print one line per operation, in order: null for addText, the returned integer for deletePrevChars, and the returned string for cursorLeft and cursorRight (an empty line when the returned string is empty).

## Examples

**Example 1**

```
Input:  operations = [addText("leetcode"), deletePrevChars(4), addText("practice"), cursorRight(3), cursorLeft(8), deletePrevChars(10), cursorLeft(2), cursorRight(6)]
Output: [null,4,null,"etpractice","leet",4,"","practi"]
```

addText("leetcode") gives "leetcode|" (| is the cursor). deletePrevChars(4) removes "code" and returns 4: "leet|". addText("practice") gives "leetpractice|". cursorRight(3) cannot move past the end, and the last 10 characters left of the cursor are "etpractice". cursorLeft(8) gives "leet|practice" and returns "leet". deletePrevChars(10) can only delete 4 characters, returns 4: "|practice". cursorLeft(2) cannot move and returns "" (an empty line). cursorRight(6) gives "practi|ce" and returns "practi".

## Constraints

- `1 <= text.length, k <= 40`
- `text consists of lowercase English letters.`
- `At most 2 * 10^4 calls in total will be made to addText, deletePrevChars, cursorLeft and cursorRight.`

## Hints

<details><summary>Hint 1</summary>

Maintain a left stack (before cursor) and a right stack (after cursor).

</details>

<details><summary>Hint 2</summary>

addText pushes onto the left stack; deletePrevChars pops from it.

</details>

<details><summary>Hint 3</summary>

cursorLeft/cursorRight move characters one at a time between the two stacks' tops.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // Print each call's result on its own line ("null" for addText).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // Print each call's result on its own line ("null" for addText).
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Print each call's result on its own line ("null" for addText).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Print each call's result on its own line ("null" for addText).

```

## Sample test cases

**Test 1**

Input:

```
8
addText leetcode
deletePrevChars 4
addText practice
cursorRight 3
cursorLeft 8
deletePrevChars 10
cursorLeft 2
cursorRight 6
```

Expected output:

```
null
4
null
etpractice
leet
4

practi
```

