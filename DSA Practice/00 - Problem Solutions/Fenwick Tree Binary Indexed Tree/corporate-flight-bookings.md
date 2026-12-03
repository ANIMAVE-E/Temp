# Corporate Flight Bookings

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: prefix-sum, array · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: touching every flight in a range for every booking versus a difference array that marks only the two endpoints, reconstructed with one prefix-sum sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/corporate-flight-bookings  
Code editor: https://algorithmxlr8.io/solve-dsa/corporate-flight-bookings

## 1. Problem Statement

**Problem Summary:** There are n flights, numbered 1 to n. Given a list of bookings, each [first, last, seats], meaning seats seats were reserved for every flight from first to last, inclusive, return an array of length n where the ith value is the total number of seats reserved on flight i plus 1 (using 0-based output indices).

![](../images/corporate-flight-bookings/1785401656652-172477978.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n (number of flights), bookings (a list of [first, last, seats] triples, 1-indexed flights) |
| Output | The total seats reserved on each flight |
| Goal | Apply every booking without touching every flight in its range individually |
| Constraints | 1 <= n <= 20000; 1 <= bookings.length <= 20000; 1 <= first <= last <= n |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every booking adds the same seat count across an entire RANGE of flights | A difference array, exactly the same technique as Range Addition |
| The final seat counts are only needed once, after all bookings are applied | One final prefix-sum pass reconstructs every flight's total from the difference marks |

---

## 3. Understand the Problem

This is the Range Addition problem in a flight-booking setting: start with n flights at 0 reserved seats, and for every booking, add its seat count to every flight from first to last, then report the final seat count on every flight.

> **Analogy: Tallying Seats Booked Across a Range of Flights**
> 
> Picture a booking system where a travel agency reserves the same number of seats across a consecutive range of flights in one transaction. Instead of updating every flight in that range individually, marking just where the reservation starts and ends, then tallying once at the end, is far faster.

![](../images/corporate-flight-bookings/1785401658404-926004226.png)

*Mark the start and just-past-the-end of each booking; a running sum tallies every flight*

---

## 4. Understand with Examples

### Example: n = 5, bookings = [[1,2,10],[2,3,20],[2,5,25]]

Flight 1 only gets the first booking's 10 seats; flight 2 gets all three bookings, 10 + 20 + 25 = 55; and so on, giving [10, 55, 45, 25, 25].

### Example: n = 2, bookings = [[1,2,10],[2,2,15]]

Flight 1 gets 10 seats; flight 2 gets the first booking's 10 plus the second booking's 15, giving [10, 25].

---

## 5. How Should We Think?

This problem is structurally identical to Range Addition: a range update (a booking) needs to be applied efficiently, and only the final result, after every booking, is ever needed.

> 💡 **Building the Intuition**
> 
> Observation 1: Reserving seats seats on every flight from first to last is the same as saying "the running reservation total increases by seats starting at first, and decreases back by seats right after last."  
>   
> Observation 2: Recording just those two marks per booking, in a difference array, takes O(1) per booking instead of O(range length).  
>   
> Observation 3: A single left-to-right running sum over the difference array, after every booking has been marked, reconstructs the exact total on every flight.  
>   
> Observation 4: This is exactly the difference array technique used for Range Addition, applied here to flights and seat counts instead of an abstract array and increments.

This leads directly to marking only the two endpoints of each booking in a difference array, then reconstructing every flight's total with a single prefix-sum sweep.

---

## 6. Brute Force Solution

For every booking, walk through its entire flight range directly, adding its seat count to each flight.

### Step by step algorithm

- Initialize an array of n flights, all starting at 0 reserved seats.
- For every booking [first, last, seats], add seats to every flight from first to last (converting to 0-based indices).
- Return the array after every booking has been applied.

![](../images/corporate-flight-bookings/1785401659826-183025829.png)

*Brute force flow: touch every flight in a range, for every booking*

**python**

```python
def corp_flight_bookings(bookings, n):
    result = [0] * n
    for first, last, seats in bookings:
        for i in range(first - 1, last):        # touch every flight in the range
            result[i] += seats
    return result
```

**java**

```java
public class Main {
    static int[] corpFlightBookings(int[][] bookings, int n) {
        int[] result = new int[n];
        for (int[] b : bookings) {
            for (int i = b[0] - 1; i < b[1]; i++) {   // touch every flight in the range
                result[i] += b[2];
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> corpFlightBookings(vector<vector<int>>& bookings, int n) {
    vector<int> result(n, 0);
    for (auto& b : bookings) {
        for (int i = b[0] - 1; i < b[1]; i++) {       // touch every flight in the range
            result[i] += b[2];
        }
    }
    return result;
}
```

### Why the code is written this way

- Every booking is applied fully and immediately across its entire range.
- The array reflects a completely up-to-date state after each booking, at the cost of touching potentially all n flights per booking.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times bookings.length) in the worst case.  
> **Space:** O(n) for the result array.

**Limitation:** exactly like Range Addition, touching every flight in a booking's range is unnecessary; only the range's two boundaries actually change the "rate" of accumulation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why touching every flight is wasteful: a booking only changes behavior at exactly two points, where it starts, and right after where it ends.  
>   
> What can represent that instead: a difference array, where diff[first minus 1] += seats records the reservation beginning, and diff[last] -= seats records it ending, right after the last flight in range.  
>   
> How is the true totals array recovered: one left-to-right running sum over the difference array, exactly as in Range Addition.  
>   
> The core idea: mark each booking's two boundaries in O(1), then recover every flight's total with a single final prefix-sum sweep.

For every booking [first, last, seats], add seats to diff[first minus 1] and subtract seats from diff[last] in a difference array. Then sweep left to right, maintaining a running sum, assigning it as each flight's total seat count.

---

## 9. Optimized Solution

![](../images/corporate-flight-bookings/1785401661206-397138673.png)

*Optimized flow: mark booking endpoints in O(1), reconstruct with one prefix-sum pass*

**python**

```python
def corp_flight_bookings(bookings, n):
    diff = [0] * (n + 1)
    for first, last, seats in bookings:
        diff[first - 1] += seats            # booking begins here (0-indexed)
        diff[last] -= seats                  # and ends right after 'last'

    result = [0] * n
    running = 0
    for i in range(n):
        running += diff[i]                    # one sweep reconstructs every flight's total
        result[i] = running
    return result
```

**java**

```java
public class Main {
    static int[] corpFlightBookings(int[][] bookings, int n) {
        int[] diff = new int[n + 1];
        for (int[] b : bookings) {
            diff[b[0] - 1] += b[2];              // booking begins here (0-indexed)
            diff[b[1]] -= b[2];                   // and ends right after 'last'
        }
        int[] result = new int[n];
        int running = 0;
        for (int i = 0; i < n; i++) {
            running += diff[i];                    // one sweep reconstructs every flight's total
            result[i] = running;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> corpFlightBookings(vector<vector<int>>& bookings, int n) {
    vector<int> diff(n + 1, 0);
    for (auto& b : bookings) {
        diff[b[0] - 1] += b[2];                    // booking begins here (0-indexed)
        diff[b[1]] -= b[2];                          // and ends right after 'last'
    }
    vector<int> result(n, 0);
    int running = 0;
    for (int i = 0; i < n; i++) {
        running += diff[i];                           // one sweep reconstructs every flight's total
        result[i] = running;
    }
    return result;
}
```

### Why This Works

Marking +seats at first minus 1 and -seats at last means a running sum swept left to right includes seats at every flight from first to last (0-indexed), and stops including it right after. Since every booking's marks add together independently, one running sum over the combined difference array reconstructs every flight's true total in a single pass.

> **Time and Space Complexity**
> 
> **Time:** O(n plus bookings.length), O(1) per booking to mark, plus one linear sweep.  
> **Space:** O(n) for the difference array and result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (touch every flight per booking) | O(n times bookings.length) | O(n) | Correct, but slow with many or wide-ranging bookings. |
| Optimized (difference array plus one prefix-sum sweep) | O(n plus bookings.length) | O(n) | The expected answer, identical technique to Range Addition. |

---

## 11. Key Takeaways

Corporate Flight Bookings is Range Addition wearing a different name: a range update per booking, applied efficiently with a difference array, then reconstructed once at the end with a prefix-sum sweep.

### Common Mistakes

- Mixing up the 1-indexed booking flight numbers with the 0-indexed output array, an off-by-one that shifts every seat count.
- Placing the cancelling mark at last plus 1 in 1-indexed terms, which becomes just index "last" once converted to 0-indexed, easy to get backwards.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A booking covering only a single flight (first equals last) | Only that one flight's total increases. |
| No bookings at all | Every flight has 0 reserved seats. |

### Interview Tips

Immediately noting the equivalence to Range Addition, and just being careful about the 1-indexed to 0-indexed conversion, is the fastest path to a correct solution here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"does this remind you of another problem"**, think: this is Range Addition, just with flights and seat counts instead of a generic array and increments.

### Interview Follow-up Questions

- How would you support cancelling a previously made booking?
- How would this change if you needed the running total after each individual booking, not just the final result?

### Pattern Connections

- Range Addition, the direct parent pattern this problem is built on.
- My Calendar III, a related range-overlap counting problem, though it needs the running maximum after every individual booking, not just a final total.

> **Complexity Summary**
> 
> The brute force runs in O(n times bookings.length) time; the optimized difference array approach runs in O(n plus bookings.length) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** the difference array technique, identical to Range Addition, applied to flight seat bookings.
- **Core Idea:** mark each booking's two boundaries in O(1), then reconstruct every flight's total seat count with one prefix-sum sweep.
- **Time:** O(n times bookings.length) for the brute force, O(n plus bookings.length) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** this is exactly Range Addition, just carefully converting between 1-indexed flights and a 0-indexed output array.
- **Interview Difficulty:** straightforward once recognized as Range Addition in disguise.
- **One line memory trick:** mark the booking's start and just-past-its-end, then one prefix sum tallies every flight.

---

# Practice in the code editor

## Problem

There are n flights that are labeled from 1 to n.

You are given an array of flight bookings bookings, where bookings[i] = [first_i, last_i, seats_i] represents a booking for flights first_i through last_i (inclusive) with seats_i seats reserved for each flight in the range.

Return an array answer of length n, where answer[i] is the total number of seats reserved for flight i + 1 (the flights are listed in order from flight 1 to flight n).

Notes:
- Bookings can overlap, and every booking adds its seats to each flight in its range.
- A flight that no booking covers has 0 reserved seats.

Input format: the first line contains two integers n and m, where m is the number of bookings. Each of the next m lines contains three integers "first last seats" describing one booking.

Output format: print n integers separated by spaces on one line, the total seats reserved for flights 1 through n.

## Examples

**Example 1**

```
Input:  bookings = [[1,2,10],[2,3,20],[2,5,25]], n = 5
Output: [10,55,45,25,25]
```

Flight labels: 1 2 3 4 5. Booking 1 reserved: 10 10. Booking 2 reserved: 20 20 on flights 2 and 3. Booking 3 reserved: 25 25 25 25 on flights 2 to 5. Total seats: 10 55 45 25 25. Hence, answer = [10,55,45,25,25].
**Example 2**

```
Input:  bookings = [[1,2,10],[2,2,15]], n = 2
Output: [10,25]
```

Flight labels: 1 2. Booking 1 reserved: 10 10. Booking 2 reserved: 15 on flight 2. Total seats: 10 25. Hence, answer = [10,25].

## Constraints

- `1 <= n <= 2 * 10^4`
- `1 <= bookings.length <= 2 * 10^4`
- `bookings[i].length == 3`
- `1 <= first_i <= last_i <= n`
- `1 <= seats_i <= 10^4`

## Hints

<details><summary>Hint 1</summary>

This is Range Addition: represent each booking as two marks in a difference array.

</details>

<details><summary>Hint 2</summary>

diff[first - 1] += seats and diff[last] -= seats (careful with the 1-indexed to 0-indexed conversion).

</details>

<details><summary>Hint 3</summary>

A single prefix-sum sweep over the difference array gives every flight's total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<array<int,3>> bookings(q);
    for (auto& b : bookings) cin >> b[0] >> b[1] >> b[2];

    // Write your solution here.
    // Print the final seat count for every flight, space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), q = sc.nextInt();
        int[][] bookings = new int[q][3];
        for (int i = 0; i < q; i++) {
            bookings[i][0] = sc.nextInt();
            bookings[i][1] = sc.nextInt();
            bookings[i][2] = sc.nextInt();
        }

        // Write your solution here.
        // Print the final seat count for every flight, space-separated.
    }
}

```

**python**

```python
def main():
    n, q = map(int, input().split())
    bookings = [list(map(int, input().split())) for _ in range(q)]

    # Write your solution here.
    # Print the final seat count for every flight, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, q] = data[0].split(/\s+/).map(Number);
const bookings = [];
for (let i = 1; i <= q; i++) bookings.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the final seat count for every flight, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 2 10
2 3 20
2 5 25
```

Expected output:

```
10 55 45 25 25
```
**Test 2**

Input:

```
2 2
1 2 10
2 2 15
```

Expected output:

```
10 25
```

