# Order Is Created But Inventory Isn't Updated

*Level 2: Hidden Backend Bugs* · Tags: Data Integrity, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/order-is-created-but-inventory-isnt-updated

**The Transaction That Isn't Atomic**

🕒 *Monday, 9:40 AM*

*Every checkout says success. The warehouse says nothing ever sold.*

Support says customers are checking out fine, orders are confirmed, payment goes through. But the warehouse team is staring at stock counts that never move. A product that should be sold out is still showing full inventory. Somewhere between "order created" and "stock updated" the second half just isn't happening.

### Contract

- Store is constructed once from a map of productId to starting quantity.
- checkout(productId, qty) must reject the order (no state changes) if qty exceeds current stock.
- On success, checkout(productId, qty) must both count as a successful order AND reduce that product's stock by qty.
- A later checkout must see the stock level left behind by every earlier successful checkout, not the original stock.

### Input

First line: "n m", n products then m checkout requests. Next n lines: "productId startingQty". Next m lines: "productId qty" (a checkout request), processed in order.

### Output

Two lines: the count of successful checkouts, then the final stock for every product as "id:qty" comma-separated, sorted by id.

### Sample

```json
{
  "stdin": "2 3\nA 10\nB 5\nA 3\nB 6\nA 4\n",
  "expected": "2\nA:3,B:5"
}
```

### Sample explanation

A starts at 10: an order for 3 succeeds (leaving 7), B's order for 6 fails (only 5 in stock), then A's order for 4 succeeds against the remaining 7 (leaving 3).

### Starter code: javascript

```javascript
class Store {
  constructor(stock) {
    this.stock = stock; // Map-like object: productId -> quantity
    this.orderCount = 0;
  }

  // BUG: creates the order but never decrements inventory, checkout looks
  // like it succeeded but stock is left untouched.
  checkout(productId, qty) {
    if ((this.stock[productId] || 0) < qty) {
      return { success: false };
    }
    this.orderCount++;
    return { success: true, orderId: this.orderCount };
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [n, m] = lines[0].split(' ').map(Number);
  const stock = {};
  for (let i = 0; i < n; i++) {
    const [pid, qty] = lines[1 + i].split(' ');
    stock[pid] = Number(qty);
  }
  const store = new Store(stock);
  let successes = 0;
  for (let i = 0; i < m; i++) {
    const [pid, qty] = lines[1 + n + i].split(' ');
    const res = store.checkout(pid, Number(qty));
    if (res.success) successes++;
  }
  const remaining = Object.keys(store.stock).sort().map(k => `${k}:${store.stock[k]}`).join(',');
  console.log(successes);
  console.log(remaining);
}
main();

```

### Starter code: python

```python
import sys


class Store:
    def __init__(self, stock):
        self.stock = stock
        self.order_count = 0

    # BUG: creates the order but never decrements inventory, checkout looks
    # like it succeeded but stock is left untouched.
    def checkout(self, product_id, qty):
        if self.stock.get(product_id, 0) < qty:
            return {'success': False}
        self.order_count += 1
        return {'success': True, 'orderId': self.order_count}


def main():
    lines = sys.stdin.read().strip().split('\n')
    n, m = map(int, lines[0].split(' '))
    stock = {}
    for i in range(n):
        pid, qty = lines[1 + i].split(' ')
        stock[pid] = int(qty)
    store = Store(stock)
    successes = 0
    for i in range(m):
        pid, qty = lines[1 + n + i].split(' ')
        res = store.checkout(pid, int(qty))
        if res['success']:
            successes += 1
    remaining = ','.join(f'{k}:{store.stock[k]}' for k in sorted(store.stock.keys()))
    print(successes)
    print(remaining)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Store {
    Map<String, Integer> stock;
    int orderCount = 0;
    Store(Map<String, Integer> stock) { this.stock = stock; }

    // BUG: creates the order but never decrements inventory, checkout looks
    // like it succeeded but stock is left untouched.
    boolean checkout(String productId, int qty) {
      if (stock.getOrDefault(productId, 0) < qty) return false;
      orderCount++;
      return true;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int n = Integer.parseInt(firstLine[0]);
    int m = Integer.parseInt(firstLine[1]);

    Map<String, Integer> stock = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      stock.put(parts[0], Integer.parseInt(parts[1]));
    }
    Store store = new Store(stock);
    int successes = 0;
    for (int i = 0; i < m; i++) {
      String[] parts = br.readLine().trim().split(" ");
      if (store.checkout(parts[0], Integer.parseInt(parts[1]))) successes++;
    }
    List<String> keys = new ArrayList<>(store.stock.keySet());
    Collections.sort(keys);
    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < keys.size(); i++) {
      if (i > 0) sb.append(",");
      sb.append(keys.get(i)).append(":").append(store.stock.get(keys.get(i)));
    }
    System.out.println(successes);
    System.out.println(sb.toString());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <map>
#include <string>
#include <sstream>
#include <vector>

class Store {
public:
    std::map<std::string, int> stock;
    int orderCount = 0;
    Store(std::map<std::string, int> s) : stock(std::move(s)) {}

    // BUG: creates the order but never decrements inventory, checkout looks
    // like it succeeded but stock is left untouched.
    bool checkout(const std::string& productId, int qty) {
        auto it = stock.find(productId);
        int have = (it != stock.end()) ? it->second : 0;
        if (have < qty) return false;
        orderCount++;
        return true;
    }
};

int main() {
    int n, m;
    std::cin >> n >> m;
    std::map<std::string, int> stock;
    for (int i = 0; i < n; i++) {
        std::string pid; int qty;
        std::cin >> pid >> qty;
        stock[pid] = qty;
    }
    Store store(stock);
    int successes = 0;
    for (int i = 0; i < m; i++) {
        std::string pid; int qty;
        std::cin >> pid >> qty;
        if (store.checkout(pid, qty)) successes++;
    }
    std::cout << successes << std::endl;
    bool first = true;
    for (auto& kv : store.stock) {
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
1 3
X 10
X 4
X 4
X 4

```

Expected:

```
2
X:2
```

**Test 2**

Input:

```
3 4
A 20
B 15
C 5
A 5
B 20
C 5
A 3

```

Expected:

```
3
A:12,B:15,C:0
```
