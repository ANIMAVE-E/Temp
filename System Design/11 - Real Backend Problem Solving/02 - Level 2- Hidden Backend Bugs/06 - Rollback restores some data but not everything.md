# Rollback Restores Some Data But Not Everything

*Level 2: Hidden Backend Bugs* · Tags: Data Integrity, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/rollback-restores-some-data-but-not-everything

**The Transaction That Isn't Atomic**

🕒 *Monday, 2:15 PM*

*The failed transfer batch was supposed to leave everything untouched. It didn't.*

A batch of account transfers failed partway through, one leg would have overdrawn an account, so the whole batch should have been rejected with balances back to where they started. Instead, finance is seeing balances that don't match either the before or after state, some accounts got their money moved, others didn't, and nothing about it is consistent.

### Contract

- Ledger is constructed once from a map of accountId to starting balance.
- applyBatch(transfers) applies each transfer (from, to, amount) in order, moving amount from from's balance to to's balance.
- If any transfer in the batch would overdraw its from account, the entire batch must be rejected and every balance must be left exactly as it was before applyBatch was called.
- A rejected batch must not leave any partial effect, not a debit, not a credit, from any transfer in that batch.

### Input

First line: "n m", n accounts then m transfers. Next n lines: "accountId startingBalance". Next m lines: "from to amount", processed in order.

### Output

Two lines: "OK" or "REJECTED", then every account's final balance as "id:balance" comma-separated, sorted by id.

### Sample

```json
{
  "stdin": "3 2\nA 100\nB 5\nC 0\nA B 30\nB C 100\n",
  "expected": "REJECTED\nA:100,B:5,C:0"
}
```

### Sample explanation

A to B for 30 succeeds first (A would be 70, B would be 35), but B to C for 100 fails since B only has 35, so the whole batch is rejected and every balance, including B's, must end up back at its starting value.

### Starter code: javascript

```javascript
class Ledger {
  constructor(balances) {
    this.balances = balances; // accountId -> balance
  }

  // Transfers funds between multiple accounts as one all-or-nothing batch.
  // If any leg would overdraw an account, the whole batch must be rejected
  // and no balances should change at all.
  // BUG: on failure, only undoes the debits applied so far, the credits
  // already applied are left in place, a partial rollback.
  applyBatch(transfers) {
    const applied = [];
    for (const t of transfers) {
      if (this.balances[t.from] < t.amount) {
        for (const a of applied) {
          this.balances[a.from] += a.amount;
        }
        return false;
      }
      this.balances[t.from] -= t.amount;
      this.balances[t.to] += t.amount;
      applied.push(t);
    }
    return true;
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [n, m] = lines[0].split(' ').map(Number);
  const balances = {};
  for (let i = 0; i < n; i++) {
    const [acc, bal] = lines[1 + i].split(' ');
    balances[acc] = Number(bal);
  }
  const ledger = new Ledger(balances);
  const transfers = [];
  for (let i = 0; i < m; i++) {
    const [from, to, amt] = lines[1 + n + i].split(' ');
    transfers.push({ from, to, amount: Number(amt) });
  }
  const ok = ledger.applyBatch(transfers);
  const out = Object.keys(ledger.balances).sort().map(k => `${k}:${ledger.balances[k]}`).join(',');
  console.log(ok ? 'OK' : 'REJECTED');
  console.log(out);
}
main();

```

### Starter code: python

```python
import sys


class Ledger:
    def __init__(self, balances):
        self.balances = balances

    # BUG: on failure, only undoes the debits applied so far, the credits
    # already applied are left in place, a partial rollback.
    def apply_batch(self, transfers):
        applied = []
        for t in transfers:
            if self.balances[t[0]] < t[2]:
                for a in applied:
                    self.balances[a[0]] += a[2]
                return False
            self.balances[t[0]] -= t[2]
            self.balances[t[1]] += t[2]
            applied.append(t)
        return True


def main():
    lines = sys.stdin.read().strip().split('\n')
    n, m = map(int, lines[0].split(' '))
    balances = {}
    for i in range(n):
        acc, bal = lines[1 + i].split(' ')
        balances[acc] = int(bal)
    ledger = Ledger(balances)
    transfers = []
    for i in range(m):
        frm, to, amt = lines[1 + n + i].split(' ')
        transfers.append((frm, to, int(amt)))
    ok = ledger.apply_batch(transfers)
    out = ','.join(f'{k}:{ledger.balances[k]}' for k in sorted(ledger.balances.keys()))
    print('OK' if ok else 'REJECTED')
    print(out)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Transfer { String from, to; int amount; Transfer(String f, String t, int a) { from=f; to=t; amount=a; } }

  static class Ledger {
    Map<String, Integer> balances;
    Ledger(Map<String, Integer> b) { balances = b; }

    // BUG: on failure, only undoes the debits applied so far, the credits
    // already applied are left in place, a partial rollback.
    boolean applyBatch(List<Transfer> transfers) {
      List<Transfer> applied = new ArrayList<>();
      for (Transfer t : transfers) {
        if (balances.get(t.from) < t.amount) {
          for (Transfer a : applied) {
            balances.put(a.from, balances.get(a.from) + a.amount);
          }
          return false;
        }
        balances.put(t.from, balances.get(t.from) - t.amount);
        balances.put(t.to, balances.get(t.to) + t.amount);
        applied.add(t);
      }
      return true;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int n = Integer.parseInt(firstLine[0]);
    int m = Integer.parseInt(firstLine[1]);

    Map<String, Integer> balances = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      balances.put(parts[0], Integer.parseInt(parts[1]));
    }
    Ledger ledger = new Ledger(balances);
    List<Transfer> transfers = new ArrayList<>();
    for (int i = 0; i < m; i++) {
      String[] parts = br.readLine().trim().split(" ");
      transfers.add(new Transfer(parts[0], parts[1], Integer.parseInt(parts[2])));
    }
    boolean ok = ledger.applyBatch(transfers);
    List<String> keys = new ArrayList<>(ledger.balances.keySet());
    Collections.sort(keys);
    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < keys.size(); i++) {
      if (i > 0) sb.append(",");
      sb.append(keys.get(i)).append(":").append(ledger.balances.get(keys.get(i)));
    }
    System.out.println(ok ? "OK" : "REJECTED");
    System.out.println(sb.toString());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

struct Transfer { std::string from, to; int amount; };

class Ledger {
public:
    std::map<std::string, int> balances;
    Ledger(std::map<std::string, int> b) : balances(std::move(b)) {}

    // BUG: on failure, only undoes the debits applied so far, the credits
    // already applied are left in place, a partial rollback.
    bool applyBatch(const std::vector<Transfer>& transfers) {
        std::vector<Transfer> applied;
        for (auto& t : transfers) {
            if (balances[t.from] < t.amount) {
                for (auto& a : applied) {
                    balances[a.from] += a.amount;
                }
                return false;
            }
            balances[t.from] -= t.amount;
            balances[t.to] += t.amount;
            applied.push_back(t);
        }
        return true;
    }
};

int main() {
    int n, m;
    std::cin >> n >> m;
    std::map<std::string, int> balances;
    for (int i = 0; i < n; i++) {
        std::string acc; int bal;
        std::cin >> acc >> bal;
        balances[acc] = bal;
    }
    Ledger ledger(balances);
    std::vector<Transfer> transfers;
    for (int i = 0; i < m; i++) {
        std::string from, to; int amt;
        std::cin >> from >> to >> amt;
        transfers.push_back(Transfer{from, to, amt});
    }
    bool ok = ledger.applyBatch(transfers);
    std::cout << (ok ? "OK" : "REJECTED") << std::endl;
    bool first = true;
    for (auto& kv : ledger.balances) {
        if (!first) std::cout << ",";
        std::cout << kv.first << ":" << kv.second;
        first = false;
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4 4
A 50
B 50
C 50
D 0
A B 20
B C 30
C D 90
D A 5

```

Expected:

```
REJECTED
A:50,B:50,C:50,D:0
```

**Test 2**

Input:

```
2 2
A 40
B 0
A B 40
B A 100

```

Expected:

```
REJECTED
A:40,B:0
```
