# Index Exists But Isn't Being Used

*Level 2: Hidden Backend Bugs* · Tags: Performance, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/index-exists-but-isnt-being-used

**The Query That Works Until Production**

🕒 *Thursday, 11:20 AM*

*The lookups team added an index for exactly this. It's still slow.*

After last week's slow-pair-sum incident, someone on the team went and added a proper id index to the user lookup service so single-record fetches would be fast at scale. The index is right there, built once and kept up to date. But the endpoint is still crawling under production load, same shape of complaint as before: fine with a handful of test records, unusable once the table looks like production.

### Contract

- UserIndex is constructed once from a list of records and exposes findById(id).
- findById(id) must return the record whose id matches, or null/None if no such record exists.
- It must return the exact same result no matter how large the input is, correctness does not change with size.
- It must finish within the time limit even for a large, realistic-sized input, not just the small examples.

### Input

One line: "n q seed". n records are generated deterministically (id 0..n-1), and q lookup ids are generated deterministically from seed, you don't need to know how, the generator is already provided and correct.

### Output

One line: the sum of the values of every record found across all q lookups.

### Sample

```json
{
  "stdin": "10 5 7\n",
  "expected": "177"
}
```

### Sample explanation

With only 10 records, scanning the list on every lookup is fast enough that a slow solution and a fast solution look identical, the real problem only shows up at realistic scale.

### Starter code: javascript

```javascript
class UserIndex {
  constructor(records) {
    this.records = records;
    this.byId = new Map();
    for (const r of records) this.byId.set(r.id, r);
  }

  // BUG: byId is built but findById scans the raw array instead of using it.
  findById(id) {
    for (const r of this.records) {
      if (r.id === id) return r;
    }
    return null;
  }
}

function main() {
  const [n, q, seed] = require('fs').readFileSync(0, 'utf8').trim().split(' ').map(Number);
  const records = [];
  for (let i = 0; i < n; i++) records.push({ id: i, value: (i * 7 + 13) % 1000 });
  const index = new UserIndex(records);

  let state = seed >>> 0;
  let sum = 0;
  for (let i = 0; i < q; i++) {
    state = (Math.imul(state, 1103515245) + 12345) >>> 0;
    const qid = state % n;
    const rec = index.findById(qid);
    if (rec) sum += rec.value;
  }
  console.log(sum);
}
main();

```

### Starter code: python

```python
import sys


class UserIndex:
    def __init__(self, records):
        self.records = records
        self.by_id = {}
        for r in records:
            self.by_id[r[0]] = r

    # BUG: by_id is built but find_by_id scans the raw list instead of using it.
    def find_by_id(self, rid):
        for r in self.records:
            if r[0] == rid:
                return r
        return None


def main():
    n, q, seed = map(int, sys.stdin.read().strip().split(' '))
    records = [(i, (i * 7 + 13) % 1000) for i in range(n)]
    index = UserIndex(records)

    state = seed & 0xFFFFFFFF
    total = 0
    for _ in range(q):
        state = (state * 1103515245 + 12345) & 0xFFFFFFFF
        qid = state % n
        rec = index.find_by_id(qid)
        if rec:
            total += rec[1]
    print(total)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Record { int id; int value; Record(int i, int v) { id=i; value=v; } }

  static class UserIndex {
    List<Record> records;
    Map<Integer, Record> byId = new HashMap<>();

    UserIndex(List<Record> records) {
      this.records = records;
      for (Record r : records) byId.put(r.id, r);
    }

    // BUG: byId is built but findById scans the raw list instead of using it.
    Record findById(int id) {
      for (Record r : records) {
        if (r.id == id) return r;
      }
      return null;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int n = Integer.parseInt(parts[0]);
    int q = Integer.parseInt(parts[1]);
    long seed = Long.parseLong(parts[2]);

    List<Record> records = new ArrayList<>();
    for (int i = 0; i < n; i++) records.add(new Record(i, (i * 7 + 13) % 1000));
    UserIndex index = new UserIndex(records);

    long state = seed & 0xFFFFFFFFL;
    long total = 0;
    for (int i = 0; i < q; i++) {
      state = (state * 1103515245L + 12345L) & 0xFFFFFFFFL;
      int qid = (int) (state % n);
      Record rec = index.findById(qid);
      if (rec != null) total += rec.value;
    }
    System.out.println(total);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
#include <cstdint>

struct Record { int id; int value; };

class UserIndex {
public:
    std::vector<Record> records;
    std::unordered_map<int, int> byId;

    UserIndex(const std::vector<Record>& recs) : records(recs) {
        for (auto& r : records) byId[r.id] = r.value;
    }

    // BUG: byId is built but findById scans the raw vector instead of using it.
    bool findById(int id, int& valueOut) {
        for (auto& r : records) {
            if (r.id == id) { valueOut = r.value; return true; }
        }
        return false;
    }
};

int main() {
    int n, q;
    long long seed;
    std::cin >> n >> q >> seed;

    std::vector<Record> records;
    records.reserve(n);
    for (int i = 0; i < n; i++) records.push_back(Record{i, (i * 7 + 13) % 1000});
    UserIndex index(records);

    uint32_t state = (uint32_t)seed;
    long long total = 0;
    for (int i = 0; i < q; i++) {
        state = state * 1103515245u + 12345u;
        int qid = (int)(state % n);
        int val;
        if (index.findById(qid, val)) total += val;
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
18991
```

**Test 2**

Input:

```
150000 150000 42

```

Expected:

```
74910968
```
