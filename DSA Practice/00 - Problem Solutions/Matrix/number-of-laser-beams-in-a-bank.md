# Number of Laser Beams in a Bank

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: checking every device pair directly versus a single-pass running product over consecutive non-empty rows.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-laser-beams-in-a-bank  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-laser-beams-in-a-bank

## 1. Problem Statement

Given a 2D grid **bank** of '0's and '1's representing a bank's security devices, a laser beam connects two devices if they are on two DIFFERENT rows and there are NO devices in any row strictly between them. Return the total number of laser beams in the bank.

![](../images/number-of-laser-beams-in-a-bank/1785016679616-575266110.png)

*Multiply the device counts of consecutive non-empty rows to count every beam between them*

| Aspect | Detail |
|---|---|
| Input | A grid of strings bank, each character '0' (no device) or '1' (a security device) |
| Output | The total number of laser beams, where a beam connects every device pair between two consecutive rows that have at least one device |
| Goal | Compute this count in a single linear pass over the rows |
| Constraints | 1 <= bank.length <= 500; 1 <= bank[i].length <= 500; bank[i][j] is '0' or '1' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A beam only connects devices between rows with NOTHING in between | Only consecutive NON-EMPTY rows (ignoring any all-zero rows entirely) ever matter |
| EVERY device in one qualifying row connects to EVERY device in the next qualifying row | The number of beams between two such rows is simply the PRODUCT of their device counts |
| Only the device count per row matters, not individual device positions | A single running "previous non-empty row's count" value is all that's needed, avoiding the need to track exact positions at all |

---

## 3. Understand the Problem

Given a grid representing security devices, count every laser beam, where a beam connects two devices on different rows only if no row strictly between them contains any device at all.

> **Analogy: Wiring Every Light on One Floor to Every Light on the Next Occupied Floor**
> 
> Like wiring a laser tripwire security system across floors of a building, where lights on one floor are wired to every light on the NEXT floor that actually has any lights installed (completely skipping over floors with no lights at all, as if they don't exist for wiring purposes). The number of wires between any two such consecutive "lit" floors is simply the number of lights on the first floor multiplied by the number of lights on the second.

![](../images/number-of-laser-beams-in-a-bank/1785016681590-62036424.png)

*Every device on one non-empty row connects to every device on the next non-empty row*

---

## 4. Understand with Examples

### Example: bank = ["011001","000000","010100","001000"]

| Step | Result | Why |
|---|---|---|
| Row 0 has 3 devices. Row 1 is empty (skipped entirely). Row 2 has 2 devices: 3 * 2 = 6 beams | Beams so far: 6 | Row 1 being empty means row 0 and row 2 are treated as consecutive for beam purposes |
| Row 3 has 1 device: 2 * 1 = 2 more beams | Beams so far: 6 + 2 = 8 | Row 2 and row 3 are consecutive non-empty rows |
| Answer | 8 | Total beams: 6 (rows 0-2) + 2 (rows 2-3) = 8 |

### Example: bank = ["000","111","000"]

| Step | Result | Why |
|---|---|---|
| Only 1 non-empty row exists (row 1, with 3 devices) | No pair of non-empty rows exists | A beam requires TWO different non-empty rows; only one exists here |
| Answer | 0 | No beams can form with only a single non-empty row |

---

## 5. How Should We Think?

Before checking every possible pair of devices directly and verifying nothing lies between their rows, notice that only consecutive NON-EMPTY rows ever matter, and the beam count between them is a simple multiplication.

> 💡 **Building the Intuition**
> 
> Observation 1: A completely empty row (all zeros) contributes no devices, so it can never be an endpoint of a beam; more importantly, it doesn't BLOCK a beam either, since the "no devices in between" condition is trivially satisfied by an empty row.  
>   
> Observation 2: This means the meaningful structure of the problem is really just the SEQUENCE of non-empty rows, with all-empty rows removed entirely from consideration.  
>   
> Observation 3: Between any two CONSECUTIVE non-empty rows (in this reduced sequence), every device in the first connects to every device in the second, since nothing blocks any such pairing; the number of such beams is exactly (count of devices in the first row) times (count of devices in the second row).  
>   
> Observation 4: Summing this product across every consecutive pair of non-empty rows, in a single pass tracking only the PREVIOUS non-empty row's device count, gives the total beam count directly.  
>   
> Recognizing that empty rows can simply be skipped (rather than explicitly checked for "no devices in between") is what collapses an apparently pairwise device-counting problem into a simple running-product accumulation.

This is a running-value accumulation pattern: track only the previous non-empty row's device count, multiplying it against each new non-empty row's count and skipping empty rows entirely.

---

## 6. Brute Force Solution

Find every individual device's position, then check every pair of devices on different rows to see if any row between them contains another device.

### Step by step algorithm

- Record the (row, column) position of every device in the grid.
- For every pair of devices on different rows (checked in a fixed row order to avoid double-counting), verify that no row strictly between them contains any device; if so, count this pair as a beam.

**python**

```python
def number_of_beams(bank):
    positions = []                                                          # (row, col) of every device, in row-major order
    for i, row in enumerate(bank):
        for j, c in enumerate(row):
            if c == '1':
                positions.append((i, j))
    total = 0
    for a in range(len(positions)):
        for b in range(a + 1, len(positions)):
            r1, _ = positions[a]
            r2, _ = positions[b]
            if r1 == r2:
                continue                                                    # devices must be on different rows to form a beam
            if any(bank[k].count('1') > 0 for k in range(r1 + 1, r2)):      # check every row strictly between them for any device
                continue
            total += 1
    return total


if __name__ == "__main__":
    bank = ["011001", "000000", "010100", "001000"]
    print(number_of_beams(bank))
```

**java**

```java
import java.util.*;

public class Main {
    int numberOfBeams(String[] bank) {
        List<int[]> positions = new ArrayList<>();
        for (int i = 0; i < bank.length; i++) {
            for (int j = 0; j < bank[i].length(); j++) {
                if (bank[i].charAt(j) == '1') positions.add(new int[]{i, j});
            }
        }
        int total = 0;
        for (int a = 0; a < positions.size(); a++) {
            for (int b = a + 1; b < positions.size(); b++) {
                int r1 = positions.get(a)[0], r2 = positions.get(b)[0];
                if (r1 >= r2) continue;                                            // only count pairs with r1 < r2 once, in this fixed order
                boolean blocked = false;
                for (int k = r1 + 1; k < r2 && !blocked; k++) {
                    if (bank[k].contains("1")) blocked = true;                       // check every row strictly between them for any device
                }
                if (!blocked) total++;
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] bank = {"011001", "000000", "010100", "001000"};
        System.out.println(solution.numberOfBeams(bank));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfBeams(vector<string>& bank) {
    vector<pair<int,int>> positions;
    for (int i = 0; i < (int)bank.size(); i++) {
        for (int j = 0; j < (int)bank[i].size(); j++) {
            if (bank[i][j] == '1') positions.push_back({i, j});
        }
    }
    int total = 0;
    for (int a = 0; a < (int)positions.size(); a++) {
        for (int b = a + 1; b < (int)positions.size(); b++) {
            int r1 = positions[a].first, r2 = positions[b].first;
            if (r1 >= r2) continue;                                              // only count pairs with r1 < r2 once, in this fixed order
            bool blocked = false;
            for (int k = r1 + 1; k < r2 && !blocked; k++) {
                if (bank[k].find('1') != string::npos) blocked = true;             // check every row strictly between them for any device
            }
            if (!blocked) total++;
        }
    }
    return total;
}

int main() {
    vector<string> bank = {"011001", "000000", "010100", "001000"};
    cout << numberOfBeams(bank) << endl;
    return 0;
}
```

### Why the code is written this way

- Every individual device position is recorded first, since the brute force needs to check pairs of specific devices, not just row-level counts.
- The r1 < r2 check ensures each pair is only ever counted once, in a single fixed order.
- The "no device in between" check scans every row strictly between the two devices' rows directly.

---

## 7. Analyze the Brute Force

Every pair of devices is checked directly against the beam-forming condition, so the correct total is always found.

> **Time and Space Complexity**
> 
> **Time:** O(d squared * rows) in the worst case, where d is the total device count, since every pair of devices might require scanning up to "rows" rows in between.  
> **Space:** O(d) for storing every device's position.

**Limitation:** checking every individual pair of devices, and re-scanning rows in between for each pair, ignores that only the device COUNT per non-empty row matters, and that the beam count between two consecutive non-empty rows is always simply their counts multiplied together.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every pair of devices individually. Instead, make a single pass over the rows, counting the number of devices in each row. Whenever a NON-EMPTY row is found, multiply its device count by the device count of the most recently seen non-empty row (tracked in a single running variable), adding this product to the running total, then update that running variable to the current row's count. Completely empty rows are simply skipped, neither contributing to nor resetting the running "previous non-empty count".

Maintain prevCount, initialized to 0. For each row, count its devices. If the count is greater than 0, add prevCount * count to the running total, then update prevCount to this row's count. If the count is 0, skip the row entirely, leaving prevCount unchanged.

---

## 9. Optimized Solution

Make a single pass, multiplying each non-empty row's device count against the previous non-empty row's count.

### Dry run for bank = ["011001","000000","010100","001000"]

| Row | Devices in this row | prevCount (before) | Contribution added | Running total | prevCount (after) |
|---|---|---|---|---|---|
| 0 ("011001") | 3 | 0 | 0 * 3 = 0 | 0 | 3 |
| 1 ("000000") | 0 | 3 | Row is empty, skipped entirely | 0 | 3 (unchanged) |
| 2 ("010100") | 2 | 3 | 3 * 2 = 6 | 6 | 2 |
| 3 ("001000") | 1 | 2 | 2 * 1 = 2 | 8 | 1 |

> **Final answer**
> 
> The running total after processing every row is 8, matching the expected answer.

**python**

```python
def number_of_beams(bank):
    total = 0
    prev_count = 0                                                          # device count of the most recent NON-EMPTY row seen so far
    for row in bank:
        count = row.count('1')
        if count > 0:
            total += prev_count * count                                    # every pair (one from each of these two consecutive non-empty rows) forms a beam
            prev_count = count
    return total


if __name__ == "__main__":
    bank = ["011001", "000000", "010100", "001000"]
    print(number_of_beams(bank))
```

**java**

```java
import java.util.*;

public class Main {
    int numberOfBeams(String[] bank) {
        int total = 0;
        int prevCount = 0;                                                        // device count of the most recent NON-EMPTY row seen so far
        for (String row : bank) {
            int count = 0;
            for (char c : row.toCharArray()) if (c == '1') count++;
            if (count > 0) {
                total += prevCount * count;                                         // every pair (one from each of these two consecutive non-empty rows) forms a beam
                prevCount = count;
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] bank = {"011001", "000000", "010100", "001000"};
        System.out.println(solution.numberOfBeams(bank));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfBeams(vector<string>& bank) {
    int total = 0;
    int prevCount = 0;                                                          // device count of the most recent NON-EMPTY row seen so far
    for (auto& row : bank) {
        int count = 0;
        for (char c : row) if (c == '1') count++;
        if (count > 0) {
            total += prevCount * count;                                           // every pair (one from each of these two consecutive non-empty rows) forms a beam
            prevCount = count;
        }
    }
    return total;
}

int main() {
    vector<string> bank = {"011001", "000000", "010100", "001000"};
    cout << numberOfBeams(bank) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), a single pass counting devices in every row.  
> **Space:** O(1) extra, using only a single running variable.

### Why This Works

An empty row can never block a beam (since "no devices in between" is trivially true when the rows in between are themselves empty), so treating the sequence of non-empty rows as if they were directly consecutive is exactly correct. Between any two such consecutive non-empty rows, every device in the earlier row genuinely connects to every device in the later row (nothing in between blocks any of these specific pairings), so the beam count is exactly the product of their device counts, and summing this across every consecutive non-empty pair gives the true total.

| Case | What happens |
|---|---|
| Current row has at least 1 device | Add prevCount * (this row's count) to the total, then update prevCount |
| Current row has 0 devices (completely empty) | Skip entirely; prevCount remains unchanged, effectively treating this row as if it didn't exist |

### Code walkthrough

- prevCount starts at 0, correctly contributing nothing until the FIRST non-empty row is encountered (0 * anything = 0).
- Only non-empty rows ever update prevCount, ensuring the running value always reflects the most recent NON-EMPTY row's device count.
- The single running total accumulates every consecutive pair's beam count directly, with no need for nested loops over device positions.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every device pair directly) | O(d squared * rows) | O(d) | Every pair of devices is checked individually, re-scanning rows in between for each pair |
| Optimized (running product over non-empty rows) | O(rows * cols) | O(1) extra | A single pass tracks only the previous non-empty row's device count |

---

## 11. Key Takeaways

Recognizing that empty rows can simply be skipped (rather than explicitly verified as "nothing in between"), and that the beam count between two non-empty rows reduces to a simple product of their device counts, turns an apparently pairwise counting problem into a single running-value accumulation.

### Common mistakes

- Explicitly checking every row in between for emptiness, instead of recognizing that simply skipping empty rows achieves the same effect automatically.
- Forgetting to reset (update) the running previous-count value after processing a non-empty row, causing incorrect multiplications for subsequent rows.
- Confusing "count of devices in a row" with "count of non-empty rows"; the running value must be the DEVICE count, not just 1 per non-empty row.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| bank has only 1 non-empty row | The answer is 0, since a beam requires two different non-empty rows |
| bank has no devices at all | The answer is 0, since prevCount and every row's count both stay 0 |
| Every row has exactly 1 device | The answer is simply (number of rows - 1), since each consecutive pair contributes exactly 1 * 1 = 1 beam |

### Interview tips

- Explicitly state why empty rows can just be skipped (rather than checked), since this exact realization is the key simplification that turns the problem from pairwise counting into simple running multiplication.

> **If The Interviewer Says This, Think This**
> 
> "Count connections between elements across rows, but only between the nearest non-empty rows" points toward skipping empty rows entirely and tracking a single running "previous non-empty count", multiplying consecutive counts together.

### Interview Follow-up Questions

- How would you also report the actual device pairs forming each beam? Track the exact positions of devices in the previous and current non-empty rows, and generate the full cross-product of pairs explicitly (though this reintroduces O(d) space and output size).
- What if beams needed at least 2 empty rows in between, not just "no devices"? This would require actually checking the empty-row-count between qualifying rows, reintroducing a more explicit row-by-row scan rather than a simple skip.
- How would this generalize to a 3D grid (multiple floors of security devices)? The same running-product idea could extend along one additional axis, though the exact "consecutive non-empty layer" semantics would need careful redefinition.

### Pattern Connections

- A running-value accumulation pattern, conceptually similar to Kadane's Algorithm's single running value, but here tracking "device count of the previous non-empty row" and accumulating a PRODUCT rather than a sum or maximum.

> **Complexity Summary**
> 
> Brute force: O(d squared * rows) time, O(d) space.  
> Optimized (running product over non-empty rows): O(rows * cols) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Single-pass running value accumulation, skipping empty rows and multiplying consecutive non-empty rows' device counts
- **Core Idea:** Empty rows can simply be skipped (never blocking or counting); the beam count between two consecutive non-empty rows is exactly their device counts multiplied
- **Time:** O(rows * cols)
- **Space:** O(1)
- **Most Important Observation:** An empty row trivially satisfies "no devices in between", so it can simply be skipped rather than explicitly checked
- **Interview Difficulty:** Medium
- **One-line memory trick:** Sum prevCount * currentCount across every non-empty row, skipping empty ones

---

# Practice in the code editor

## Problem

Anti-theft security devices are activated inside a bank. You are given a 0-indexed binary string array bank representing the floor plan of the bank, which is an m x n 2D matrix. bank[i] represents the ith row, consisting of '0's and '1's. '0' means the cell is empty, while '1' means the cell has a security device.

There is one laser beam between any two security devices if both conditions are met:
- The two devices are located on two different rows: r1 and r2, where r1 < r2.
- For each row i where r1 < i < r2, there are no security devices in the ith row.

Laser beams are independent, i.e., one beam does not interfere nor join with another.

Return the total number of laser beams in the bank.

Devices in the same row are never connected to each other. Rows without devices are simply skipped, so if two consecutive non-empty rows contain a and b devices, they contribute a * b beams. If fewer than two rows contain devices, the answer is 0.

Input format: The first line contains an integer m, the number of rows. Each of the next m lines contains one row of bank as a string of n characters, each '0' or '1'.

Output format: Print a single integer: the total number of laser beams.

## Examples

**Example 1**

```
Input:  bank = ["011001","000000","010100","001000"]
Output: 8
```

Row 0 has 3 devices, row 1 is empty, row 2 has 2 devices and row 3 has 1 device. Row 0 connects to row 2 because the row between them is empty: 3 * 2 = 6 beams. Row 2 connects to row 3: 2 * 1 = 2 beams. Row 0 does not connect to row 3 because row 2 lies between them and has devices. In total there are 6 + 2 = 8 beams.
**Example 2**

```
Input:  bank = ["000","111","000"]
Output: 0
```

All the devices are in row 1, and devices in the same row are never connected, so there are no beams.

## Constraints

- `m == bank.length`
- `n == bank[i].length`
- `1 <= m, n <= 500`
- `bank[i][j] is either '0' or '1'`

## Hints

<details><summary>Hint 1</summary>

A completely empty row can never block a beam, since 'no devices in between' is trivially satisfied; it can simply be skipped.

</details>

<details><summary>Hint 2</summary>

Between two consecutive non-empty rows, every device in the first connects to every device in the second, so the beam count is exactly their device counts multiplied.

</details>

<details><summary>Hint 3</summary>

Track only the previous non-empty row's device count in a single running variable, skipping empty rows entirely.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> bank(n);
    for (int i = 0; i < n; i++) cin >> bank[i];

    // Write your solution here.
    // Print the total number of laser beams in the bank.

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
        String[] bank = new String[n];
        for (int i = 0; i < n; i++) bank[i] = sc.next();

        // Write your solution here.
        // Print the total number of laser beams in the bank.
    }
}

```

**python**

```python
def main():
    n = int(input())
    bank = [input().strip() for _ in range(n)]

    # Write your solution here.
    # Print the total number of laser beams in the bank.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const bank = data.slice(1, 1 + n);

// Write your solution here.
// Print the total number of laser beams in the bank.

```

## Sample test cases

**Test 1**

Input:

```
4
011001
000000
010100
001000
```

Expected output:

```
8
```
**Test 2**

Input:

```
3
000
111
000
```

Expected output:

```
0
```

