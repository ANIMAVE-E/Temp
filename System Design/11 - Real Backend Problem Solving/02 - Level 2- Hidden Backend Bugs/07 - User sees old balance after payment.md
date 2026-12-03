# User Sees Old Balance After Payment

*Level 2: Hidden Backend Bugs* · Tags: Caching, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/user-sees-old-balance-after-payment

**The Cache That Lies**

🕒 *Wednesday, 10:05 AM*

*The payment went through. The balance on screen says otherwise.*

Customers are messaging support with screenshots: a payment confirmation, right next to an account balance that still shows the pre-payment amount. The payment itself is fine, the ledger has the right number. It's the read path that's handing back something stale, and only for accounts that were looked up right before the payment landed.

### Contract

- AccountService is constructed once from a map of accountId to starting balance.
- getBalance(accountId) may cache its result so repeated reads are cheap.
- applyPayment(accountId, amount) adds amount to that account's balance.
- A getBalance(accountId) call made after an applyPayment(accountId, ...) call must reflect that payment, a cached value from before the payment is not acceptable.

### Input

First line: "n ops", n accounts then ops operations. Next n lines: "accountId startingBalance". Next ops lines: either "GET accountId" or "PAY accountId amount", processed in order.

### Output

One line: the results of every GET, in order, comma-separated.

### Sample

```json
{
  "stdin": "1 3\nA 100\nGET A\nPAY A 50\nGET A\n",
  "expected": "100,150"
}
```

### Sample explanation

The first GET reads and caches A's balance at 100. After PAY adds 50, the second GET must return 150, not the cached 100.

### Starter code: javascript

```javascript
class AccountService {
  constructor(balances) {
    this.balances = balances; // accountId -> balance (the "database")
    this.cache = {};
  }

  getBalance(accountId) {
    if (accountId in this.cache) return this.cache[accountId];
    const value = this.balances[accountId] || 0;
    this.cache[accountId] = value;
    return value;
  }

  // BUG: updates the underlying balance but never invalidates the cache,
  // so a later getBalance() for this account still returns the old value.
  applyPayment(accountId, amount) {
    this.balances[accountId] = (this.balances[accountId] || 0) + amount;
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [n, ops] = lines[0].split(' ').map(Number);
  const balances = {};
  for (let i = 0; i < n; i++) {
    const [acc, bal] = lines[1 + i].split(' ');
    balances[acc] = Number(bal);
  }
  const svc = new AccountService(balances);
  const out = [];
  for (let i = 0; i < ops; i++) {
    const parts = lines[1 + n + i].split(' ');
    if (parts[0] === 'GET') {
      out.push(String(svc.getBalance(parts[1])));
    } else {
      svc.applyPayment(parts[1], Number(parts[2]));
    }
  }
  console.log(out.join(','));
}
main();

```

### Starter code: python

```python
import sys


class AccountService:
    def __init__(self, balances):
        self.balances = balances
        self.cache = {}

    def get_balance(self, account_id):
        if account_id in self.cache:
            return self.cache[account_id]
        value = self.balances.get(account_id, 0)
        self.cache[account_id] = value
        return value

    # BUG: updates the underlying balance but never invalidates the cache,
    # so a later get_balance() for this account still returns the old value.
    def apply_payment(self, account_id, amount):
        self.balances[account_id] = self.balances.get(account_id, 0) + amount


def main():
    lines = sys.stdin.read().strip().split('\n')
    n, ops = map(int, lines[0].split(' '))
    balances = {}
    for i in range(n):
        acc, bal = lines[1 + i].split(' ')
        balances[acc] = int(bal)
    svc = AccountService(balances)
    out = []
    for i in range(ops):
        parts = lines[1 + n + i].split(' ')
        if parts[0] == 'GET':
            out.append(str(svc.get_balance(parts[1])))
        else:
            svc.apply_payment(parts[1], int(parts[2]))
    print(','.join(out))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class AccountService {
    Map<String, Integer> balances;
    Map<String, Integer> cache = new HashMap<>();
    AccountService(Map<String, Integer> b) { balances = b; }

    int getBalance(String accountId) {
      if (cache.containsKey(accountId)) return cache.get(accountId);
      int value = balances.getOrDefault(accountId, 0);
      cache.put(accountId, value);
      return value;
    }

    // BUG: updates the underlying balance but never invalidates the cache,
    // so a later getBalance() for this account still returns the old value.
    void applyPayment(String accountId, int amount) {
      balances.put(accountId, balances.getOrDefault(accountId, 0) + amount);
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int n = Integer.parseInt(firstLine[0]);
    int ops = Integer.parseInt(firstLine[1]);

    Map<String, Integer> balances = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      balances.put(parts[0], Integer.parseInt(parts[1]));
    }
    AccountService svc = new AccountService(balances);
    List<String> out = new ArrayList<>();
    for (int i = 0; i < ops; i++) {
      String[] parts = br.readLine().trim().split(" ");
      if (parts[0].equals("GET")) {
        out.add(String.valueOf(svc.getBalance(parts[1])));
      } else {
        svc.applyPayment(parts[1], Integer.parseInt(parts[2]));
      }
    }
    System.out.println(String.join(",", out));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>
#include <sstream>

class AccountService {
public:
    std::map<std::string, int> balances;
    std::map<std::string, int> cache;
    AccountService(std::map<std::string, int> b) : balances(std::move(b)) {}

    int getBalance(const std::string& accountId) {
        auto it = cache.find(accountId);
        if (it != cache.end()) return it->second;
        int value = balances.count(accountId) ? balances[accountId] : 0;
        cache[accountId] = value;
        return value;
    }

    // BUG: updates the underlying balance but never invalidates the cache,
    // so a later getBalance() for this account still returns the old value.
    void applyPayment(const std::string& accountId, int amount) {
        balances[accountId] = (balances.count(accountId) ? balances[accountId] : 0) + amount;
    }
};

int main() {
    int n, ops;
    std::cin >> n >> ops;
    std::map<std::string, int> balances;
    for (int i = 0; i < n; i++) {
        std::string acc; int bal;
        std::cin >> acc >> bal;
        balances[acc] = bal;
    }
    AccountService svc(balances);
    std::vector<std::string> out;
    for (int i = 0; i < ops; i++) {
        std::string op;
        std::cin >> op;
        if (op == "GET") {
            std::string acc;
            std::cin >> acc;
            out.push_back(std::to_string(svc.getBalance(acc)));
        } else {
            std::string acc; int amt;
            std::cin >> acc >> amt;
            svc.applyPayment(acc, amt);
        }
    }
    for (size_t i = 0; i < out.size(); i++) {
        if (i > 0) std::cout << ",";
        std::cout << out[i];
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
2 6
A 100
B 50
GET A
PAY A 20
GET B
PAY B 10
GET A
GET B

```

Expected:

```
100,50,120,60
```

**Test 2**

Input:

```
1 5
A 0
PAY A 10
GET A
PAY A 5
GET A
GET A

```

Expected:

```
10,15,15
```
