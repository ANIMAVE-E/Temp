# Two Transactions Update The Same Resources

*Level 3: Very Tricky* · Tags: Concurrency, Deadlock · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/two-transactions-update-the-same-resources

**The Deadlock That Happens Once a Day**

🕒 *Monday, 9:05 AM*

*Transfers between the same two accounts, going opposite directions, at the same time.*

A batch of overnight transfers included two that touched the exact same pair of accounts, one moving money A to B, another moving money B to A, submitted close enough together to overlap. Each transfer locks its source account, then its destination, before doing any work.

### Contract

- getLockOrder(from, to) decides which order a transfer acquires its two account locks in.
- Two transfers that touch the same pair of accounts, regardless of transfer direction, must always acquire their locks in the same relative order.
- analyzeTransfers(transfers) reports DEADLOCK_RISK if any two transfers in the batch would acquire locks on the same pair of accounts in opposite orders, or SAFE otherwise.
- A correctly implemented getLockOrder must never allow analyzeTransfers to report DEADLOCK_RISK, for any set of transfers.

### Input

First line: the number of transfers, n. Next n lines: "from to" account pairs.

### Output

One line: DEADLOCK_RISK or SAFE.

### Sample

```json
{
  "stdin": "2\nA B\nB A\n",
  "expected": "SAFE"
}
```

### Sample explanation

A transfer from A to B and another from B to A touch the same pair of accounts in opposite directions, a correct lock ordering must still have them agree on which lock to acquire first.

### Starter code: javascript

```javascript
// A transfer needs to lock both the source and destination account before
// touching either one, to keep the transfer atomic.
// BUG: locks in the order the caller happened to specify (from, then to),
// instead of a fixed canonical order, so a transfer A->B and a concurrent
// transfer B->A acquire their two locks in opposite orders, if timing
// lines up just right, each one holds the lock the other is waiting for.
function getLockOrder(fromAccount, toAccount) {
  return [fromAccount, toAccount];
}

function wouldDeadlock(transferA, transferB) {
  const [a1, b1] = getLockOrder(transferA.from, transferA.to);
  const [a2, b2] = getLockOrder(transferB.from, transferB.to);
  return a1 === b2 && b1 === a2;
}

function analyzeTransfers(transfers) {
  for (let i = 0; i < transfers.length; i++) {
    for (let j = i + 1; j < transfers.length; j++) {
      if (wouldDeadlock(transfers[i], transfers[j])) return 'DEADLOCK_RISK';
    }
  }
  return 'SAFE';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const transfers = [];
  for (let i = 0; i < n; i++) {
    const [from, to] = lines[1 + i].split(' ');
    transfers.push({ from, to });
  }
  console.log(analyzeTransfers(transfers));
}
main();

```

### Starter code: python

```python
import sys


def get_lock_order(from_account, to_account):
    return (from_account, to_account)


def would_deadlock(transfer_a, transfer_b):
    a1, b1 = get_lock_order(transfer_a[0], transfer_a[1])
    a2, b2 = get_lock_order(transfer_b[0], transfer_b[1])
    return a1 == b2 and b1 == a2


def analyze_transfers(transfers):
    for i in range(len(transfers)):
        for j in range(i + 1, len(transfers)):
            if would_deadlock(transfers[i], transfers[j]):
                return 'DEADLOCK_RISK'
    return 'SAFE'


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    transfers = []
    for i in range(n):
        frm, to = lines[1 + i].split(' ')
        transfers.append((frm, to))
    print(analyze_transfers(transfers))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static String[] getLockOrder(String from, String to) {
    return new String[]{from, to};
  }

  static boolean wouldDeadlock(String[] a, String[] b) {
    String[] o1 = getLockOrder(a[0], a[1]);
    String[] o2 = getLockOrder(b[0], b[1]);
    return o1[0].equals(o2[1]) && o1[1].equals(o2[0]);
  }

  static String analyzeTransfers(List<String[]> transfers) {
    for (int i = 0; i < transfers.size(); i++) {
      for (int j = i + 1; j < transfers.size(); j++) {
        if (wouldDeadlock(transfers.get(i), transfers.get(j))) return "DEADLOCK_RISK";
      }
    }
    return "SAFE";
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<String[]> transfers = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      transfers.add(br.readLine().trim().split(" "));
    }
    System.out.println(analyzeTransfers(transfers));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>

std::pair<std::string, std::string> getLockOrder(const std::string& from, const std::string& to) {
    return {from, to};
}

bool wouldDeadlock(std::pair<std::string, std::string> a, std::pair<std::string, std::string> b) {
    auto o1 = getLockOrder(a.first, a.second);
    auto o2 = getLockOrder(b.first, b.second);
    return o1.first == o2.second && o1.second == o2.first;
}

int main() {
    int n;
    std::cin >> n;
    std::vector<std::pair<std::string, std::string>> transfers;
    for (int i = 0; i < n; i++) {
        std::string from, to;
        std::cin >> from >> to;
        transfers.push_back({from, to});
    }
    for (size_t i = 0; i < transfers.size(); i++) {
        for (size_t j = i + 1; j < transfers.size(); j++) {
            if (wouldDeadlock(transfers[i], transfers[j])) {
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
3
A B
C D
D C

```

Expected:

```
SAFE
```

**Test 2**

Input:

```
2
A B
A C

```

Expected:

```
SAFE
```
