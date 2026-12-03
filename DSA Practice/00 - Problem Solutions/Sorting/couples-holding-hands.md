# Couples Holding Hands

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: Sorting, Greedy, Array · Category: Sorting

> Find the minimum swaps to seat every couple adjacently, using a greedy pair-by-pair fix-up with an O(1) position map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/couples-holding-hands  
Code editor: https://algorithmxlr8.io/solve-dsa/couples-holding-hands

## 1. Problem Statement

n couples sit in 2n seats in a row, numbered 0 to 2n-1. Person 2i and person 2i+1 form couple i. A swap exchanges the positions of any two people. Return the minimum number of swaps so that every couple sits in adjacent seats.

![](../images/couples-holding-hands/1785095903168-510395620.png)

*A position map lets each required swap locate the true partner in O(1), avoiding a rescan.*

| Field | Details |
|---|---|
| Input | row[] (a permutation of 0 to 2n-1, person IDs) |
| Couple rule | Person 2i and person 2i+1 are couple i |
| Goal | Minimum swaps so every adjacent pair (seats 2k, 2k+1) is a couple |

---

## 2. Pattern Detection

Processing seat pairs left to right and greedily fixing each pair (swapping in the correct partner if missing) is a classic greedy simulation. A position-tracking array (mapping each person to their current seat) turns "find where the partner currently sits" from an O(n) scan into an O(1) lookup, making each fix-up swap fast.

> 💡 **Connection**
> 
> This is conceptually similar to cycle-detection swap-sorting problems: fixing one pair at a time, in order, and never needing to revisit an already-fixed pair, since each swap only ever affects positions at or after the current pair.

---

## 3. Understand the Problem

Picture a row of paired benches. Walking bench by bench, check if the two people currently seated there are already a couple. If not, fetch the true partner of the first person (wherever they currently sit) and swap them into the second seat of this bench, counting one swap. Since the first seat of each bench is never touched again, this greedy fix-up never needs to be revisited.

![](../images/couples-holding-hands/1785095905299-996021081.png)

*Fixing one bench at a time, fetching the true partner when needed, never needs to revisit a completed bench.*

- Maintain posOf[person] = current seat index, for O(1) partner lookup.
- For each seat pair (i, i+1), compute the true partner of the person at seat i.
- If the person at seat i+1 is not that partner, swap the partner (from wherever they sit) into seat i+1, updating posOf for both swapped people, and count one swap.

---

## 4. Understand with Examples

row = [0,2,1,3].

| Seat pair | People seated | Partner needed | Action |
|---|---|---|---|
| (0,1) | 0, 2 | partner of 0 is 1 | 1 is at seat 2, swap seat 1 and seat 2: row becomes [0,1,2,3], swaps=1 |
| (2,3) | 2, 3 | partner of 2 is 3 | already correct, no swap |

> **Answer**
> 
> Only 1 swap is needed, matching the expected output. After the single swap, every adjacent pair (0,1) and (2,3) is a valid couple.

---

## 5. How Should We Think?

A direct approach uses the same greedy fix-up-pair-by-pair strategy, but locates the true partner by scanning the array each time, which is correct but can cost O(n) per swap.

Maintaining a position map (updated as swaps happen) turns each partner lookup into O(1), since the map always reflects the array's current state. This keeps the overall algorithm at O(n) instead of O(n^2).

---

## 6. Brute Force Solution

For each seat pair, if the partner is missing, scan forward to find them, swap them into place, and count the swap.

**python**

```python
def min_swaps_couples(row):
    n = len(row)
    arr = row[:]
    swaps = 0

    for i in range(0, n, 2):
        partner = arr[i] + 1 if arr[i] % 2 == 0 else arr[i] - 1
        if arr[i + 1] != partner:
            j = arr.index(partner, i + 1)
            arr[i + 1], arr[j] = arr[j], arr[i + 1]
            swaps += 1

    return swaps


if __name__ == "__main__":
    print(min_swaps_couples([0, 2, 1, 3]))
    print(min_swaps_couples([3, 2, 0, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minSwapsCouples(int[] row) {
        int n = row.length;
        int[] arr = row.clone();
        int swaps = 0;

        for (int i = 0; i < n; i += 2) {
            int partner = arr[i] % 2 == 0 ? arr[i] + 1 : arr[i] - 1;
            if (arr[i + 1] != partner) {
                int j = i + 1;
                while (arr[j] != partner) j++;
                int tmp = arr[i + 1];
                arr[i + 1] = arr[j];
                arr[j] = tmp;
                swaps++;
            }
        }
        return swaps;
    }

    public static void main(String[] args) {
        System.out.println(minSwapsCouples(new int[]{0, 2, 1, 3}));
        System.out.println(minSwapsCouples(new int[]{3, 2, 0, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwapsCouples(vector<int>& row) {
    int n = row.size();
    vector<int> arr = row;
    int swaps = 0;

    for (int i = 0; i < n; i += 2) {
        int partner = arr[i] % 2 == 0 ? arr[i] + 1 : arr[i] - 1;
        if (arr[i + 1] != partner) {
            int j = i + 1;
            while (arr[j] != partner) j++;
            swap(arr[i + 1], arr[j]);
            swaps++;
        }
    }
    return swaps;
}

int main() {
    vector<int> row1 = {0, 2, 1, 3};
    cout << minSwapsCouples(row1) << endl;
    vector<int> row2 = {3, 2, 0, 1};
    cout << minSwapsCouples(row2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Each missing partner may require an O(n) forward scan |
| Space | O(n) | The working array copy |

> **Bottleneck**
> 
> Scanning forward to find the partner every time is unnecessary once their exact position is tracked directly.

---

## 8. Optimize the Solution

Maintain a position array mapping each person to their current seat index. For each seat pair, compute the true partner needed; if missing, look up the partner's seat in O(1), swap them into place, and update the position map for both people involved in the swap.

- Build the position map once, O(n).
- For each seat pair, an O(1) partner lookup and, if needed, an O(1) swap plus position map update.
- Total time is O(n) across all seat pairs.

---

## 9. Optimized Solution

**python**

```python
def min_swaps_couples(row):
    n = len(row)
    arr = row[:]
    pos_of = [0] * n
    for i, v in enumerate(arr):
        pos_of[v] = i

    swaps = 0
    for i in range(0, n, 2):
        partner = arr[i] + 1 if arr[i] % 2 == 0 else arr[i] - 1
        if arr[i + 1] != partner:
            j = pos_of[partner]
            pos_of[arr[i + 1]] = j
            pos_of[arr[j]] = i + 1
            arr[i + 1], arr[j] = arr[j], arr[i + 1]
            swaps += 1

    return swaps


if __name__ == "__main__":
    print(min_swaps_couples([0, 2, 1, 3]))
    print(min_swaps_couples([3, 2, 0, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minSwapsCouples(int[] row) {
        int n = row.length;
        int[] arr = row.clone();
        int[] posOf = new int[n];
        for (int i = 0; i < n; i++) posOf[arr[i]] = i;

        int swaps = 0;
        for (int i = 0; i < n; i += 2) {
            int partner = arr[i] % 2 == 0 ? arr[i] + 1 : arr[i] - 1;
            if (arr[i + 1] != partner) {
                int j = posOf[partner];
                posOf[arr[i + 1]] = j;
                posOf[arr[j]] = i + 1;
                int tmp = arr[i + 1];
                arr[i + 1] = arr[j];
                arr[j] = tmp;
                swaps++;
            }
        }
        return swaps;
    }

    public static void main(String[] args) {
        System.out.println(minSwapsCouples(new int[]{0, 2, 1, 3}));
        System.out.println(minSwapsCouples(new int[]{3, 2, 0, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwapsCouples(vector<int>& row) {
    int n = row.size();
    vector<int> arr = row;
    vector<int> posOf(n);
    for (int i = 0; i < n; i++) posOf[arr[i]] = i;

    int swaps = 0;
    for (int i = 0; i < n; i += 2) {
        int partner = arr[i] % 2 == 0 ? arr[i] + 1 : arr[i] - 1;
        if (arr[i + 1] != partner) {
            int j = posOf[partner];
            posOf[arr[i + 1]] = j;
            posOf[arr[j]] = i + 1;
            swap(arr[i + 1], arr[j]);
            swaps++;
        }
    }
    return swaps;
}

int main() {
    vector<int> row1 = {0, 2, 1, 3};
    cout << minSwapsCouples(row1) << endl;
    vector<int> row2 = {3, 2, 0, 1};
    cout << minSwapsCouples(row2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, forward scan for partner | O(n^2) | O(n) |
| Optimized, position map lookup | O(n) | O(n) |

---

## 11. Key Takeaways

- A greedy "fix one pair, never revisit it" strategy works whenever fixing the current position never disturbs already-fixed earlier positions.
- A position map turns "find where this specific value currently is" from an O(n) scan into an O(1) lookup, a broadly reusable trick whenever elements are repeatedly swapped.
- Keeping the position map updated after every swap (not just built once) is essential, since the array keeps changing.

---

## 12. Final Summary

Couples Holding Hands is solved with a greedy pair-by-pair fix-up: for each seat pair, if the true partner is missing, swap them in from their current position, tracked via a position map for O(1) lookup. Since each swap only affects positions at or after the current pair, no fixed pair is ever revisited, giving an O(n) solution.

---

# Practice in the code editor

## Problem

There are n couples sitting in 2n seats arranged in a row and want to hold hands.

The people and seats are represented by an integer array row where row[i] is the ID of the person sitting in the ith seat. The couples are numbered in order, the first couple being (0, 1), the second couple being (2, 3), and so on with the last couple being (2n - 2, 2n - 1). In other words, person x and person x XOR 1 are partners.

Return the minimum number of swaps so that every couple is sitting side by side. A swap consists of choosing any two people, then they stand up and switch seats.

Because all 2n seats are occupied and every couple needs two adjacent seats, the final arrangement always places each couple in a seat pair (2k, 2k + 1) for some k. The two partners may sit in either order inside their pair. If every couple is already side by side, the answer is 0.

Input format: the first line contains an integer, the number of seats 2n (the length of row). The second line contains the 2n IDs row[0], row[1], ..., row[2n - 1] separated by spaces.

Output format: print a single integer, the minimum number of swaps.

## Examples

**Example 1**

```
Input:  row = [0,2,1,3]
Output: 1
```

Seats 0 and 1 hold persons 0 and 2, who are not partners. We only need to swap the second (row[1]) and third (row[2]) person, which gives [0,1,2,3] where both couples (0, 1) and (2, 3) sit side by side.
**Example 2**

```
Input:  row = [3,2,0,1]
Output: 0
```

All couples are already seated side by side: seats 0 and 1 hold couple (2, 3) and seats 2 and 3 hold couple (0, 1).

## Constraints

- `2n == row.length`
- `2 <= n <= 30`
- `n is even`
- `0 <= row[i] < 2n`
- `All the elements of row are unique.`

## Hints

<details><summary>Hint 1</summary>

Maintain a position map from each person to their current seat index for O(1) lookups.

</details>

<details><summary>Hint 2</summary>

Process seat pairs left to right; for each pair, compute the true partner needed by the first person.

</details>

<details><summary>Hint 3</summary>

If the partner is missing, swap them in from their tracked position and update the position map for both people involved, counting one swap.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> row(n);
    for (int i = 0; i < n; i++) cin >> row[i];

    // Write your solution here.
    // Maintain posOf[person] = current seat index. For each seat pair,
    // compute the true partner needed; if missing, swap them in from
    // their tracked position, updating posOf for both swapped people.
    // Print the total swap count.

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
        int[] row = new int[n];
        for (int i = 0; i < n; i++) row[i] = sc.nextInt();

        // Write your solution here.
        // Maintain posOf[person] = current seat index. For each seat pair,
        // compute the true partner needed; if missing, swap them in from
        // their tracked position, updating posOf for both swapped people.
        // Print the total swap count.
    }
}

```

**python**

```python
def main():
    n = int(input())
    row = list(map(int, input().split()))

    # Write your solution here.
    # Maintain pos_of[person] = current seat index. For each seat pair,
    # compute the true partner needed; if missing, swap them in from
    # their tracked position, updating pos_of for both swapped people.
    # Print the total swap count.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const row = data[1].split(' ').map(Number);

// Write your solution here.
// Maintain posOf[person] = current seat index. For each seat pair,
// compute the true partner needed; if missing, swap them in from
// their tracked position, updating posOf for both swapped people.
// Print the total swap count.

```

## Sample test cases

**Test 1**

Input:

```
4
0 2 1 3
```

Expected output:

```
1
```
**Test 2**

Input:

```
4
3 2 0 1
```

Expected output:

```
0
```

