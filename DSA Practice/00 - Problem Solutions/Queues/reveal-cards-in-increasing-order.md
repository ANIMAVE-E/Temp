# Reveal Cards In Increasing Order

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: an O(n^2) list simulation versus an O(n log n) true queue that simulates the reveal process on positions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reveal-cards-in-increasing-order  
Code editor: https://algorithmxlr8.io/solve-dsa/reveal-cards-in-increasing-order

## 1. Problem Statement

You have a deck of cards, each with a unique integer. Starting face down, you repeatedly: reveal the top card and remove it; if cards remain, move the new top card to the BOTTOM of the deck; repeat until all cards are revealed. Return an ordering of the deck (the arrangement to START with, top of deck first) such that revealing cards this way produces them in strictly INCREASING order.

![](../images/reveal-cards-in-increasing-order/1785055260086-507941582.png)

*Simulating the exact reveal-and-skip process on POSITIONS (not values) directly determines which original position should hold each ascending value*

| Aspect | Detail |
|---|---|
| Input | An array deck of unique integers |
| Output | An ordering of the SAME values such that the reveal process produces them in increasing order |
| Goal | Determine the correct starting arrangement directly, without trial and error |
| Constraints | 1 <= deck.length <= 1000; 1 <= deck[i] <= 10^6; all values in deck are unique |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A "reveal, then move next to the bottom" process is described directly | This is exactly a queue simulation (FIFO, with an explicit dequeue-then-requeue pattern) |
| The desired OUTPUT order (increasing) is known; the INPUT order is what needs to be found | Running the simulation "in reverse": assign SORTED values to POSITIONS in the exact order those positions would be revealed |

---

## 3. Understand the Problem

Rather than trying to guess an arrangement and check whether it reveals in increasing order (inefficient trial and error), the exact reveal-and-skip process can be simulated directly on POSITIONS (0 through n-1): whichever position would be revealed FIRST should receive the SMALLEST value, whichever position is revealed SECOND should receive the SECOND smallest, and so on.

> **Analogy: Assigning Seat Numbers So That Calling Them in a Specific Pattern Reads Off Increasing Numbers**
> 
> Imagine needing to assign numbered stickers to seats so that calling out seats in a specific repeating pattern (call one, skip one, call one, skip one...) reads the stickers off in increasing order. Rather than guessing which sticker goes where, simulating the EXACT calling pattern directly on the SEATS (not the stickers) reveals precisely which seat gets called first, second, third, and so on; assigning the smallest sticker to whichever seat is called first, the next-smallest to whichever is called second, and so on, solves it directly.

![](../images/reveal-cards-in-increasing-order/1785055266104-606324938.png)

*A queue of positions directly simulates the reveal-then-skip pattern; each dequeued position receives the next value from the sorted list, in order*

---

## 4. Understand with Examples

### Example: deck = [17,13,11,2,3,5,7] (7 cards, positions 0-6)

| Step | Result | Why |
|---|---|---|
| Sort the values: [2,3,5,7,11,13,17] | The values that need to be assigned, in the order they will be revealed | The reveal order must produce increasing values |
| Simulate reveal-then-skip on positions 0-6: reveal order is 0,2,4,6,3,1,5 | Position 0 gets value 2, position 2 gets 3, position 4 gets 5, position 6 gets 7, position 3 gets 11, position 1 gets 13, position 5 gets 17 | Each position receives the value corresponding to its place in the reveal order |
| Answer | [2,13,3,11,5,17,7] | Reading off result[0] through result[6] gives the starting arrangement |

---

## 5. How Should We Think?

Before attempting to construct the answer by trial and error (testing candidate arrangements against the reveal process), notice that the reveal process can be simulated directly and DETERMINISTICALLY on POSITIONS, since the actual VALUES don't affect which positions get revealed when.

> 💡 **Building the Intuition**
> 
> Observation 1: The desired output (increasing values) is already known: it is simply the SORTED version of the input values.  
>   
> Observation 2: The reveal-then-skip PROCESS itself depends only on positions/order, not on the actual values held at each position, so it can be simulated purely on position indices (0 through n-1) independently of what values will eventually be assigned.  
>   
> Observation 3: Simulating this process on a QUEUE of positions directly reveals the exact ORDER in which positions get revealed: dequeue a position (it gets revealed next), then if positions remain, dequeue-and-requeue the next one (simulating the "move to the bottom" skip).  
>   
> Observation 4: Assigning the SORTED values to positions in EXACTLY this revealed order (smallest value to the first-revealed position, and so on) directly produces the correct starting arrangement.

This is a queue simulation of the reveal process, run on POSITIONS rather than values, with sorted values assigned in the exact order positions get revealed.

---

## 6. Brute Force Solution

Simulate the exact reveal-then-skip process using a plain list of remaining positions, removing from the front (an O(n) operation on a plain list) and appending to the back as needed.

### Step by step algorithm

- Sort the deck's values, since this is exactly the order values need to be revealed in.
- Maintain a list of remaining positions (0 through n-1). Repeatedly alternate between "reveal" (assign the next sorted value to the front position, then remove it) and "skip" (move the front position to the back), continuing until every position has been assigned.

**python**

```python
def deck_revealed_increasing(deck):
    n = len(deck)
    sorted_deck = sorted(deck)
    positions = list(range(n))                                             # remaining positions still needing a value assigned
    result = [0] * n
    reveal_next = True                                                     # True = reveal (assign) now; False = skip (move to back) now
    i = 0
    while positions:
        pos = positions.pop(0)                                             # O(n) shift to remove from the FRONT of a plain list
        if reveal_next:
            result[pos] = sorted_deck[i]
            i += 1
        else:
            positions.append(pos)                                         # put it back at the END, simulating the "skip" step
        if positions:
            reveal_next = not reveal_next
    return result


if __name__ == "__main__":
    print(deck_revealed_increasing([17, 13, 11, 2, 3, 5, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] deckRevealedIncreasing(int[] deck) {
        int n = deck.length;
        int[] sortedDeck = deck.clone();
        Arrays.sort(sortedDeck);
        List<Integer> positions = new ArrayList<>();
        for (int i = 0; i < n; i++) positions.add(i);                               // remaining positions still needing a value assigned
        int[] result = new int[n];
        boolean revealNext = true;                                                    // true = reveal (assign) now; false = skip (move to back) now
        int idx = 0;
        while (!positions.isEmpty()) {
            int pos = positions.remove(0);                                              // O(n) shift to remove from the FRONT of a plain list
            if (revealNext) {
                result[pos] = sortedDeck[idx++];
            } else {
                positions.add(pos);                                                       // put it back at the END, simulating the "skip" step
            }
            if (!positions.isEmpty()) revealNext = !revealNext;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] deck = {17, 13, 11, 2, 3, 5, 7};
        System.out.println(Arrays.toString(solution.deckRevealedIncreasing(deck)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> deckRevealedIncreasing(vector<int>& deck) {
    int n = deck.size();
    vector<int> sortedDeck = deck;
    sort(sortedDeck.begin(), sortedDeck.end());
    vector<int> positions;
    for (int i = 0; i < n; i++) positions.push_back(i);                              // remaining positions still needing a value assigned
    vector<int> result(n);
    bool revealNext = true;                                                             // true = reveal (assign) now; false = skip (move to back) now
    int idx = 0;
    while (!positions.empty()) {
        int pos = positions.front();
        positions.erase(positions.begin());                                                // O(n) shift to remove from the FRONT of a plain vector
        if (revealNext) {
            result[pos] = sortedDeck[idx++];
        } else {
            positions.push_back(pos);                                                        // put it back at the END, simulating the "skip" step
        }
        if (!positions.empty()) revealNext = !revealNext;
    }
    return result;
}

int main() {
    vector<int> deck = {17, 13, 11, 2, 3, 5, 7};
    vector<int> result = deckRevealedIncreasing(deck);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Explicitly alternating "reveal" and "skip" phases directly mirrors the problem's exact described process, applied to positions instead of values.
- Using a plain list means removing from the front costs O(n) each time, making the overall simulation less efficient than necessary.

---

## 7. Analyze the Brute Force

Correctly determines the arrangement, since it directly and faithfully simulates the exact process described in the problem, applied to positions.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, due to repeated O(n) front-removal operations on a plain list.  
> **Space:** O(n), for the positions list and result array.

**Limitation:** using a plain list for front removal is unnecessarily slow; a true queue (deque) supports the identical simulation in O(1) per operation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses a plain list, incurring O(n) cost per front removal. Instead, use an actual queue (deque) of positions, supporting O(1) removal from the front and O(1) addition to the back. The simulation logic is otherwise identical: dequeue a position (assign the next sorted value to it), then if positions remain, dequeue-and-immediately-requeue the next one (the skip step).

Sort the deck's values. Initialize a deque with positions 0 through n-1. For each sorted value (in ascending order): dequeue the front position and assign it this value in the result array; if the deque is non-empty, dequeue its new front and immediately requeue it at the back (simulating the skip).

---

## 9. Optimized Solution

Use an actual queue of positions to efficiently simulate the reveal-then-skip process, assigning sorted values in the exact order positions get revealed.

### Dry run for deck = [1,1000] (2 cards, positions 0-1)

| Step | Action | Positions queue after | Result so far |
|---|---|---|---|
| Sort values | [1,1000] | - | - |
| Reveal | Dequeue position 0, assign value 1 | [1] | result[0]=1 |
| Skip | Queue non-empty: dequeue position 1, requeue it | [1] | - |
| Reveal | Dequeue position 1, assign value 1000 | [] | result[1]=1000 |

> **Final answer**
> 
> result = [1,1000], matching the expected output.

**python**

```python
from collections import deque

def deck_revealed_increasing(deck):
    n = len(deck)
    sorted_deck = sorted(deck)
    positions = deque(range(n))                                            # positions still needing a value, in original order
    result = [0] * n
    for val in sorted_deck:                                                # assign values in ASCENDING order, since they reveal in that order
        pos = positions.popleft()                                          # this position gets the next (smallest remaining) value
        result[pos] = val
        if positions:
            positions.append(positions.popleft())                         # simulate the "move next card to the bottom" skip step
    return result


if __name__ == "__main__":
    print(deck_revealed_increasing([17, 13, 11, 2, 3, 5, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] deckRevealedIncreasing(int[] deck) {
        int n = deck.length;
        int[] sortedDeck = deck.clone();
        Arrays.sort(sortedDeck);
        Deque<Integer> positions = new ArrayDeque<>();
        for (int i = 0; i < n; i++) positions.addLast(i);                            // positions still needing a value, in original order
        int[] result = new int[n];
        for (int val : sortedDeck) {                                                   // assign values in ASCENDING order, since they reveal in that order
            int pos = positions.pollFirst();                                             // this position gets the next (smallest remaining) value
            result[pos] = val;
            if (!positions.isEmpty()) {
                positions.addLast(positions.pollFirst());                                    // simulate the "move next card to the bottom" skip step
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] deck = {17, 13, 11, 2, 3, 5, 7};
        System.out.println(Arrays.toString(solution.deckRevealedIncreasing(deck)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> deckRevealedIncreasing(vector<int>& deck) {
    int n = deck.size();
    vector<int> sortedDeck = deck;
    sort(sortedDeck.begin(), sortedDeck.end());
    deque<int> positions;
    for (int i = 0; i < n; i++) positions.push_back(i);                                 // positions still needing a value, in original order
    vector<int> result(n);
    for (int val : sortedDeck) {                                                          // assign values in ASCENDING order, since they reveal in that order
        int pos = positions.front();
        positions.pop_front();                                                              // this position gets the next (smallest remaining) value
        result[pos] = val;
        if (!positions.empty()) {
            positions.push_back(positions.front());
            positions.pop_front();                                                            // simulate the "move next card to the bottom" skip step
        }
    }
    return result;
}

int main() {
    vector<int> deck = {17, 13, 11, 2, 3, 5, 7};
    vector<int> result = deckRevealedIncreasing(deck);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by sorting; the queue simulation itself is O(n).  
> **Space:** O(n), for the queue and result array.

### Why This Works

Since the reveal-then-skip PROCESS is entirely determined by position order (not by the values themselves), simulating it purely on positions reveals the EXACT sequence in which the final arrangement's positions will be uncovered. Assigning the smallest sorted value to whichever position is revealed FIRST, the next-smallest to whichever is revealed SECOND, and so on, guarantees that when the real process later runs on the actual VALUES placed at these positions, it will reveal them in exactly ascending order, by construction.

| Case | What happens |
|---|---|
| A position is dequeued (its turn to be "revealed") | It receives the next value from the sorted list, in order |
| After a reveal, positions remain | The new front position is immediately dequeued and requeued at the back (the skip step) |
| The queue eventually empties | Every position has been assigned exactly one value, completing the arrangement |

### Code walkthrough

- Sorting the deck's values first establishes the exact order values need to be assigned in, matching the required increasing reveal order.
- The queue of positions (not values) is the key insight: it lets the abstract "which position comes next" question be answered independently of what values will eventually go there.
- The skip step's conditional check (only if positions remain) correctly avoids an unnecessary operation on the very last remaining position.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (plain list, O(n) front removal) | O(n^2) | O(n) | Correct, but slow due to repeated list-shifting operations |
| Optimized (true queue/deque of positions) | O(n log n) | O(n) | Efficient O(1) queue operations, dominated by the initial sort |

---

## 11. Key Takeaways

When a problem describes a specific PROCESS and asks for the starting arrangement that would produce a desired OUTPUT order, simulating that exact process on POSITIONS (independent of values) directly reveals the correct assignment, without any need for trial and error.

### Common mistakes

- Simulating the process on the actual VALUES instead of positions, which conflates "what order things are revealed in" with "what the final arrangement looks like," making the problem much harder to reason about directly.
- Using a plain list/array instead of an actual queue, incurring unnecessary O(n) cost per front-removal operation.
- Forgetting to check whether positions remain before performing the "skip" step, which could cause an error attempting to operate on an empty queue.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single card | Trivially revealed immediately; the arrangement is just that one value |
| Exactly two cards | The first position gets the smaller value; the skip step (with only one position left) simply requeues it before it gets revealed |
| All cards distinct but in already-sorted input order | Still correctly rearranged as needed, since the algorithm never assumes anything about the input's original order |

### Interview tips

- Explicitly stating "simulate the process on POSITIONS, not values, since the process itself doesn't depend on the values" is the key reframing that makes this problem's solution clear and direct.

> **If The Interviewer Says This, Think This**
> 
> "Find the STARTING arrangement that produces a desired OUTPUT order via a specific process" points toward simulating that process on POSITIONS (or indices) rather than the actual values.

### Interview Follow-up Questions

- How would this change if the desired output order were DECREASING instead of increasing? Simply sort the values in descending order before assigning them to positions in the same simulated reveal order.
- How would you verify your answer is correct without a separate checking function? Run the EXACT SAME reveal-then-skip process, but on the final constructed array's VALUES this time, confirming it produces the sorted sequence.
- What if the "skip" step skipped TWO cards instead of one? The exact same position-simulation technique applies directly, just adjusting the simulation's skip logic to match the new rule.

### Pattern Connections

- A "simulate the process on positions/indices, then map sorted values onto the resulting order" technique, distinct from more typical direct-simulation queue problems elsewhere in this category, since here the process determines an ASSIGNMENT rather than a direct answer.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (true queue of positions): O(n log n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Queue simulation on POSITIONS, mapping sorted values onto the resulting reveal order
- **Core Idea:** The reveal-then-skip process depends only on position order, not values; simulating it on a queue of positions directly reveals which position should get the smallest, second-smallest, third-smallest, etc. value
- **Time:** O(n log n)
- **Space:** O(n)
- **Most Important Observation:** Simulating the process on POSITIONS (not values) decouples "what order things are revealed in" from "what values end up where," making the assignment direct rather than requiring trial and error
- **Interview Difficulty:** Easy
- **One-line memory trick:** Sort values; queue of positions; for each sorted value: dequeue a position and assign it, then dequeue-requeue the next (the skip)

---

# Practice in the code editor

## Problem

You are given an integer array deck. There is a deck of cards where every card has a unique integer. The integer on the ith card is deck[i].

You can order the deck in any order you want. Initially, all the cards start face down (unrevealed) in one deck.

You will do the following steps repeatedly until all cards are revealed:
1. Take the top card of the deck, reveal it, and take it out of the deck.
2. If there are still cards in the deck then put the next top card of the deck at the bottom of the deck.
3. If there are still unrevealed cards, go back to step 1. Otherwise, stop.

Return an ordering of the deck that would reveal the cards in increasing order.

Note that the first entry in the answer is considered to be the top of the deck. Because all values are distinct and the process is fixed, exactly one ordering works. One way to build it is to simulate the process on positions 0 to n - 1 with a queue and place the sorted values into the positions in the order they are revealed.

Input format: the first line contains an integer n, the number of cards. The second line contains the n values of deck, separated by spaces, in any order.

Output format: print the starting order of the deck from top to bottom, separated by single spaces.

## Examples

**Example 1**

```
Input:  deck = [17,13,11,2,3,5,7]
Output: [2,13,3,11,5,17,7]
```

Start with the deck [2,13,3,11,5,17,7], where 2 is the top. Reveal 2 and move 13 to the bottom: [3,11,5,17,7,13]. Reveal 3, move 11: [5,17,7,13,11]. Reveal 5, move 17: [7,13,11,17]. Reveal 7, move 13: [11,17,13]. Reveal 11, move 17: [13,17]. Reveal 13, move 17: [17]. Reveal 17. The revealed order 2, 3, 5, 7, 11, 13, 17 is increasing.
**Example 2**

```
Input:  deck = [1,1000]
Output: [1,1000]
```

Reveal 1 and move 1000 to the bottom, then reveal 1000. The cards come out in increasing order.

## Constraints

- `1 <= deck.length <= 1000`
- `1 <= deck[i] <= 10^6`
- `All the values of deck are unique`

## Hints

<details><summary>Hint 1</summary>

The reveal-then-skip process depends only on POSITION order, not on values; simulate it on a queue of positions (0..n-1).

</details>

<details><summary>Hint 2</summary>

Sort deck's values first, since that's the exact order they must be revealed in.

</details>

<details><summary>Hint 3</summary>

For each sorted value: dequeue a position and assign it that value; if positions remain, dequeue-and-immediately-requeue the next one (the skip step).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> deck(n);
    for (int i = 0; i < n; i++) cin >> deck[i];

    // Write your solution here.
    // Find an ordering of deck such that repeatedly revealing the top
    // card and moving the next top card to the bottom produces the
    // values in increasing order. Simulate the process on a queue of
    // POSITIONS (0..n-1), assigning the sorted values in the exact
    // order positions get revealed. Print the resulting arrangement
    // space-separated.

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
        int[] deck = new int[n];
        for (int i = 0; i < n; i++) deck[i] = sc.nextInt();

        // Write your solution here.
        // Find an ordering of deck such that repeatedly revealing the top
        // card and moving the next top card to the bottom produces the
        // values in increasing order. Simulate the process on a queue of
        // POSITIONS (0..n-1), assigning the sorted values in the exact
        // order positions get revealed. Print the resulting arrangement
        // space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    deck = list(map(int, input().split()))

    # Write your solution here.
    # Find an ordering of deck such that repeatedly revealing the top
    # card and moving the next top card to the bottom produces the
    # values in increasing order. Simulate the process on a queue of
    # POSITIONS (0..n-1), assigning the sorted values in the exact
    # order positions get revealed. Print the resulting arrangement
    # space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const deck = data[1].split(' ').map(Number);

// Write your solution here.
// Find an ordering of deck such that repeatedly revealing the top
// card and moving the next top card to the bottom produces the
// values in increasing order. Simulate the process on a queue of
// POSITIONS (0..n-1), assigning the sorted values in the exact
// order positions get revealed. Print the resulting arrangement
// space-separated.

```

## Sample test cases

**Test 1**

Input:

```
7
17 13 11 2 3 5 7
```

Expected output:

```
2 13 3 11 5 17 7
```
**Test 2**

Input:

```
2
1 1000
```

Expected output:

```
1 1000
```

