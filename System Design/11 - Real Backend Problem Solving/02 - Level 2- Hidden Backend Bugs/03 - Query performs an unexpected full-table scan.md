# Query Performs An Unexpected Full-Table Scan

*Level 2: Hidden Backend Bugs* · Tags: Performance, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/query-performs-an-unexpected-full-table-scan

**The Query That Works Until Production**

🕒 *Thursday, 4:05 PM*

*Fixing the id lookup didn't fix the dashboard. The range query is still crawling.*

The id lookups are fast now, but the order-history dashboard is still timing out. That endpoint doesn't look up a single id, it counts orders created within a time window. The records are stored in a sorted order specifically so this kind of range query can jump straight to the boundaries. Under production load it's scanning every row anyway.

### Contract

- OrderIndex is constructed once from a list of records that are already sorted by createdAt ascending.
- countInRange(startTs, endTs) must return how many records have createdAt in [startTs, endTs).
- It must return the exact same count no matter how large the input is, correctness does not change with size.
- It must finish within the time limit even for a large, realistic-sized input, not just the small examples.

### Input

One line: "n q seed". n records are generated deterministically (already sorted by createdAt), and q range-query start points are generated deterministically from seed with a fixed window width, you don't need to know how, the generator is already provided and correct.

### Output

One line: the sum of countInRange() across all q queries.

### Sample

```json
{
  "stdin": "10 5 7\n",
  "expected": "50"
}
```

### Sample explanation

With only 10 records, scanning every record on each range query is fast enough that a slow solution and a fast solution look identical, the real problem only shows up at realistic scale.

### Starter code: javascript

```javascript
class OrderIndex {
  constructor(records) {
    // records are already sorted by createdAt ascending, this ordering is
    // the index, it lets range queries binary-search instead of scanning.
    this.records = records;
  }

  // BUG: scans every record instead of binary-searching the sorted order,
  // a full-table scan on every range query.
  countInRange(startTs, endTs) {
    let count = 0;
    for (const r of this.records) {
      if (r.createdAt >= startTs && r.createdAt < endTs) count++;
    }
    return count;
  }
}

function main() {
  const [n, q, seed] = require('fs').readFileSync(0, 'utf8').trim().split(' ').map(Number);
  const records = [];
  for (let i = 0; i < n; i++) records.push({ id: i, createdAt: i });
  const index = new OrderIndex(records);

  const width = 10;
  let state = seed >>> 0;
  let total = 0;
  for (let i = 0; i < q; i++) {
    state = (Math.imul(state, 1103515245) + 12345) >>> 0;
    const start = state % Math.max(1, n - width);
    total += index.countInRange(start, start + width);
  }
  console.log(total);
}
main();

```

### Starter code: python

```python
import sys


class OrderIndex:
    def __init__(self, records):
        # records are already sorted by created_at ascending, this ordering
        # is the index, it lets range queries binary-search instead of scanning.
        self.records = records

    # BUG: scans every record instead of binary-searching the sorted order,
    # a full-table scan on every range query.
    def count_in_range(self, start_ts, end_ts):
        count = 0
        for r in self.records:
            if start_ts <= r[1] < end_ts:
                count += 1
        return count


def main():
    n, q, seed = map(int, sys.stdin.read().strip().split(' '))
    records = [(i, i) for i in range(n)]
    index = OrderIndex(records)

    width = 10
    state = seed & 0xFFFFFFFF
    total = 0
    for _ in range(q):
        state = (state * 1103515245 + 12345) & 0xFFFFFFFF
        start = state % max(1, n - width)
        total += index.count_in_range(start, start + width)
    print(total)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Record { int id; int createdAt; Record(int i, int c) { id=i; createdAt=c; } }

  static class OrderIndex {
    List<Record> records;
    OrderIndex(List<Record> records) { this.records = records; }

    // BUG: scans every record instead of binary-searching the sorted order.
    int countInRange(int startTs, int endTs) {
      int count = 0;
      for (Record r : records) {
        if (r.createdAt >= startTs && r.createdAt < endTs) count++;
      }
      return count;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int n = Integer.parseInt(parts[0]);
    int q = Integer.parseInt(parts[1]);
    long seed = Long.parseLong(parts[2]);

    List<Record> records = new ArrayList<>();
    for (int i = 0; i < n; i++) records.add(new Record(i, i));
    OrderIndex index = new OrderIndex(records);

    int width = 10;
    long state = seed & 0xFFFFFFFFL;
    long total = 0;
    for (int i = 0; i < q; i++) {
      state = (state * 1103515245L + 12345L) & 0xFFFFFFFFL;
      int start = (int) (state % Math.max(1, n - width));
      total += index.countInRange(start, start + width);
    }
    System.out.println(total);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <cstdint>

struct Record { int id; int createdAt; };

class OrderIndex {
public:
    std::vector<Record> records;
    OrderIndex(const std::vector<Record>& recs) : records(recs) {}

    // BUG: scans every record instead of binary-searching the sorted order.
    int countInRange(int startTs, int endTs) {
        int count = 0;
        for (auto& r : records) {
            if (r.createdAt >= startTs && r.createdAt < endTs) count++;
        }
        return count;
    }
};

int main() {
    int n, q;
    long long seed;
    std::cin >> n >> q >> seed;

    std::vector<Record> records;
    records.reserve(n);
    for (int i = 0; i < n; i++) records.push_back(Record{i, i});
    OrderIndex index(records);

    int width = 10;
    uint32_t state = (uint32_t)seed;
    long long total = 0;
    for (int i = 0; i < q; i++) {
        state = state * 1103515245u + 12345u;
        int start = (int)(state % std::max(1, n - width));
        total += index.countInRange(start, start + width);
    }
    std::cout << total << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
200 50 42

```

Expected:

```
500
```

**Test 2**

Input:

```
150000 150000 42

```

Expected:

```
1500000
```
