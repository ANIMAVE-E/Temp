# Orders Appear in the Wrong Order Around Midnight

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/orders-appear-in-the-wrong-order-around-midnight

**The Timestamp Trap**

> Orders on the same calendar day sort by the order they happened to arrive in, not by when they actually occurred.

🕒 *Monday, 8:15 AM*

*The overnight order log is out of order, but only right around midnight.*

Support pulls up the order history for a customer dispute and notices something odd: an order timestamped 11:58 PM shows up AFTER one timestamped 12:01 AM the same displayed group, even though the first one clearly happened earlier. It only ever happens for orders close together in time, orders hours apart are always fine. The system that builds this view groups orders by day before sorting them, and whatever happens to same-day orders after that grouping step is not actually putting them back in time order.

### Contract

- sortOrders(orders) returns the order ids sorted so that every order that happened earlier appears before every order that happened later, using each order's timestamp.
- This must hold for orders on the same calendar day just as strictly as for orders on different days, being close together in time is never a reason to display them out of order.
- The relative order of two orders with the exact same timestamp is not tested and may be either way.

### Input

Line 1: n, the number of orders. Next n lines: "id timestamp", timestamp is a millisecond epoch value.

### Output

One line: the order ids, space-separated, from earliest to latest.

### Sample

```json
{
  "stdin": "3\nA 1641600001000\nB 1641600000500\nC 1641600001500\n",
  "expected": "B A C"
}
```

### Sample explanation

All three orders fall on the same calendar day but were given out of chronological order (A before B, even though B happened first). Correct output sorts strictly by timestamp: B A C.

### Starter code: javascript

```javascript
const MS_PER_DAY = 86400000;

function sortOrders(orders) {
  return orders
    .map((o, i) => ({ ...o, day: Math.floor(o.timestamp / MS_PER_DAY), i }))
    .sort((a, b) => a.day - b.day || a.i - b.i)
    .map(o => o.id);
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(input[0], 10);
  const orders = [];
  for (let i = 0; i < n; i++) {
    const [id, ts] = input[1 + i].split(' ');
    orders.push({ id, timestamp: parseInt(ts, 10) });
  }
  console.log(sortOrders(orders).join(' '));
}

main();

```

### Starter code: python

```python
import sys

MS_PER_DAY = 86400000


def sort_orders(orders):
    indexed = [(oid, ts, i, ts // MS_PER_DAY) for i, (oid, ts) in enumerate(orders)]
    indexed.sort(key=lambda x: (x[3], x[2]))
    return [x[0] for x in indexed]


def main():
    data = sys.stdin.read().strip().split('\n')
    n = int(data[0])
    orders = []
    for i in range(n):
        oid, ts = data[1 + i].split(' ')
        orders.append((oid, int(ts)))
    print(' '.join(sort_orders(orders)))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static final long MS_PER_DAY = 86400000L;

  static List<String> sortOrders(List<Object[]> orders) {
    List<Object[]> indexed = new ArrayList<>();
    for (int i = 0; i < orders.size(); i++) {
      String id = (String) orders.get(i)[0];
      long ts = (long) orders.get(i)[1];
      indexed.add(new Object[]{id, ts, i, ts / MS_PER_DAY});
    }
    indexed.sort((a, b) -> {
      long dayA = (long) a[3], dayB = (long) b[3];
      if (dayA != dayB) return Long.compare(dayA, dayB);
      return Integer.compare((int) a[2], (int) b[2]);
    });
    List<String> result = new ArrayList<>();
    for (Object[] o : indexed) result.add((String) o[0]);
    return result;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<Object[]> orders = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      orders.add(new Object[]{parts[0], Long.parseLong(parts[1])});
    }
    System.out.println(String.join(" ", sortOrders(orders)));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

const long long MS_PER_DAY = 86400000LL;

std::vector<std::string> sortOrders(std::vector<std::pair<std::string, long long>> orders) {
    std::stable_sort(orders.begin(), orders.end(), [](const auto& a, const auto& b) {
        return a.second / MS_PER_DAY < b.second / MS_PER_DAY;
    });
    std::vector<std::string> result;
    for (auto& o : orders) result.push_back(o.first);
    return result;
}

int main() {
    int n;
    std::cin >> n;
    std::vector<std::pair<std::string, long long>> orders;
    for (int i = 0; i < n; i++) {
        std::string id;
        long long ts;
        std::cin >> id >> ts;
        orders.push_back({id, ts});
    }
    auto sorted = sortOrders(orders);
    for (size_t i = 0; i < sorted.size(); i++) {
        std::cout << sorted[i];
        if (i + 1 < sorted.size()) std::cout << " ";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
D 1641686402000
A 1641600001000
E 1641686398000
B 1641600000500

```

Expected:

```
B A E D
```

**Test 2**

Input:

```
3
X 1000
Y 2000
Z 3000

```

Expected:

```
X Y Z
```
