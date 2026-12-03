# Each Acquires Locks In A Different Order

*Level 3: Very Tricky* · Tags: Concurrency, Deadlock · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/each-acquires-locks-in-a-different-order

**The Deadlock That Happens Once a Day**

🕒 *Monday, 9:20 AM*

*It's not just two accounts anymore. This job touches five resources at once, in whatever order the caller happened to list them.*

The two-account transfer case is fixed, but a bigger nightly reconciliation job locks several resources per operation, and the order it locks them in comes straight from however the caller's list was built. Two operations that share several resources but list them in different orders create the exact same kind of circular wait, just harder to spot since each operation touches more than two things.

### Contract

- getLockOrder(resources) decides the order an operation acquires its locks in.
- For any two operations that share two or more resources, the RELATIVE order those shared resources are locked in must be identical between the two operations.
- analyzeOperations(operations) reports DEADLOCK_RISK if any two operations disagree on the relative lock order of a shared pair of resources, or SAFE otherwise.
- A correctly implemented getLockOrder must never allow analyzeOperations to report DEADLOCK_RISK, regardless of how many resources each operation touches or what order the caller listed them in.

### Input

First line: the number of operations, n. Next n lines: a space-separated list of resource names touched by that operation, in the order the caller specified.

### Output

One line: DEADLOCK_RISK or SAFE.

### Sample

```json
{
  "stdin": "2\nX Y\nY X\n",
  "expected": "SAFE"
}
```

### Sample explanation

One operation lists [X, Y], another lists [Y, X], same two resources in opposite order, a correct lock ordering must still have them agree.

### Starter code: javascript

```javascript
// A batch job processes multiple multi-resource operations. Each operation
// locks every resource it touches before doing any work.
// BUG: locks resources in the order they appear in the operation's own
// list, instead of a fixed global order, so two operations sharing several
// resources but listing them differently can each grab a different
// resource first, then wait forever for the one the other is holding.
function getLockOrder(resources) {
  return resources.slice();
}

function wouldDeadlock(opA, opB) {
  const orderA = getLockOrder(opA);
  const orderB = getLockOrder(opB);
  const shared = orderA.filter((r) => orderB.includes(r));
  if (shared.length < 2) return false;
  // If the relative order of any two shared resources differs between the
  // two operations, that's a potential circular wait.
  for (let i = 0; i < shared.length; i++) {
    for (let j = i + 1; j < shared.length; j++) {
      const [r1, r2] = [shared[i], shared[j]];
      const aFirst = orderA.indexOf(r1) < orderA.indexOf(r2);
      const bFirst = orderB.indexOf(r1) < orderB.indexOf(r2);
      if (aFirst !== bFirst) return true;
    }
  }
  return false;
}

function analyzeOperations(operations) {
  for (let i = 0; i < operations.length; i++) {
    for (let j = i + 1; j < operations.length; j++) {
      if (wouldDeadlock(operations[i], operations[j])) return 'DEADLOCK_RISK';
    }
  }
  return 'SAFE';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const operations = [];
  for (let i = 0; i < n; i++) {
    operations.push(lines[1 + i].split(' '));
  }
  console.log(analyzeOperations(operations));
}
main();

```

### Starter code: python

```python
import sys


def get_lock_order(resources):
    return list(resources)


def would_deadlock(op_a, op_b):
    order_a = get_lock_order(op_a)
    order_b = get_lock_order(op_b)
    shared = [r for r in order_a if r in order_b]
    if len(shared) < 2:
        return False
    for i in range(len(shared)):
        for j in range(i + 1, len(shared)):
            r1, r2 = shared[i], shared[j]
            a_first = order_a.index(r1) < order_a.index(r2)
            b_first = order_b.index(r1) < order_b.index(r2)
            if a_first != b_first:
                return True
    return False


def analyze_operations(operations):
    for i in range(len(operations)):
        for j in range(i + 1, len(operations)):
            if would_deadlock(operations[i], operations[j]):
                return 'DEADLOCK_RISK'
    return 'SAFE'


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    operations = [lines[1 + i].split(' ') for i in range(n)]
    print(analyze_operations(operations))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static List<String> getLockOrder(List<String> resources) {
    return new ArrayList<>(resources);
  }

  static boolean wouldDeadlock(List<String> opA, List<String> opB) {
    List<String> orderA = getLockOrder(opA);
    List<String> orderB = getLockOrder(opB);
    List<String> shared = new ArrayList<>();
    for (String r : orderA) if (orderB.contains(r)) shared.add(r);
    if (shared.size() < 2) return false;
    for (int i = 0; i < shared.size(); i++) {
      for (int j = i + 1; j < shared.size(); j++) {
        String r1 = shared.get(i), r2 = shared.get(j);
        boolean aFirst = orderA.indexOf(r1) < orderA.indexOf(r2);
        boolean bFirst = orderB.indexOf(r1) < orderB.indexOf(r2);
        if (aFirst != bFirst) return true;
      }
    }
    return false;
  }

  static String analyzeOperations(List<List<String>> operations) {
    for (int i = 0; i < operations.size(); i++) {
      for (int j = i + 1; j < operations.size(); j++) {
        if (wouldDeadlock(operations.get(i), operations.get(j))) return "DEADLOCK_RISK";
      }
    }
    return "SAFE";
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<List<String>> operations = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      operations.add(Arrays.asList(br.readLine().trim().split(" ")));
    }
    System.out.println(analyzeOperations(operations));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

std::vector<std::string> getLockOrder(const std::vector<std::string>& resources) {
    return resources;
}

bool wouldDeadlock(const std::vector<std::string>& opA, const std::vector<std::string>& opB) {
    auto orderA = getLockOrder(opA);
    auto orderB = getLockOrder(opB);
    std::vector<std::string> shared;
    for (auto& r : orderA) {
        if (std::find(orderB.begin(), orderB.end(), r) != orderB.end()) shared.push_back(r);
    }
    if (shared.size() < 2) return false;
    for (size_t i = 0; i < shared.size(); i++) {
        for (size_t j = i + 1; j < shared.size(); j++) {
            std::string r1 = shared[i], r2 = shared[j];
            int idxA1 = std::find(orderA.begin(), orderA.end(), r1) - orderA.begin();
            int idxA2 = std::find(orderA.begin(), orderA.end(), r2) - orderA.begin();
            int idxB1 = std::find(orderB.begin(), orderB.end(), r1) - orderB.begin();
            int idxB2 = std::find(orderB.begin(), orderB.end(), r2) - orderB.begin();
            bool aFirst = idxA1 < idxA2;
            bool bFirst = idxB1 < idxB2;
            if (aFirst != bFirst) return true;
        }
    }
    return false;
}

int main() {
    int n;
    std::cin >> n;
    std::cin.ignore();
    std::vector<std::vector<std::string>> operations;
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        std::vector<std::string> op;
        size_t pos = 0, next;
        while ((next = line.find(' ', pos)) != std::string::npos) {
            op.push_back(line.substr(pos, next - pos));
            pos = next + 1;
        }
        op.push_back(line.substr(pos));
        operations.push_back(op);
    }
    for (size_t i = 0; i < operations.size(); i++) {
        for (size_t j = i + 1; j < operations.size(); j++) {
            if (wouldDeadlock(operations[i], operations[j])) {
                std::cout << "DEADLOCK_RISK" << std::endl;
                return 0;
            }
        }
    }
    std::cout << "SAFE" << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
2
A B C
C B A

```

Expected:

```
SAFE
```

**Test 2**

Input:

```
2
P Q
Q R

```

Expected:

```
SAFE
```
