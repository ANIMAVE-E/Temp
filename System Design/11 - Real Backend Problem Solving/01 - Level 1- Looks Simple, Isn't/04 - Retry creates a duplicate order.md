# Retry Creates a Duplicate Order

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/retry-creates-a-duplicate-order

**The Request That Should Be Safe**

> A checkout retry with the same idempotency key creates a second order instead of returning the first one.

🕒 *Friday, 6:50 PM*

*Finance flags an order table with more rows than checkouts.*

A flaky mobile network means the checkout button sometimes fires the same request twice, the client already generates an idempotency key for exactly this reason and sends it every time. Finance notices customers with two identical orders, same cart, seconds apart, for a single purchase. Somewhere in OrderService.createOrder(), that idempotency key is being accepted and stored, but nothing is actually checking it before creating a new order.

### Contract

- createOrder(customerId, items, idempotencyKey) creates a new order and returns its order id.
- A call whose idempotencyKey was already used by a prior successful call must return that same order id, without creating a new order, regardless of the customerId or items passed this time.
- Two calls with different idempotencyKeys always create two separate orders, even if the customerId and items are identical.
- The total number of orders actually created must equal the number of distinct idempotencyKeys used.

### Input

Line 1: n, the number of calls. Next n lines: "customerId items idempotencyKey", where items is a comma-separated list with no spaces.

### Output

Line 1: the order id returned by each of the n calls, space-separated, in order.
Line 2: the total number of orders actually created.

### Sample

```json
{
  "stdin": "5\nc1 A,B k1\nc1 A,B k1\nc1 C k2\nc2 D k3\nc1 A,B k1\n",
  "expected": "1 1 2 3 1\n3"
}
```

### Sample explanation

k1 is used three times (calls 1, 2 and 5) and must resolve to the same order id every time. k2 and k3 are each used once. Correct: 3 orders total, ids 1 1 2 3 1.

### Starter code: javascript

```javascript
class OrderService {
  constructor() {
    this.nextId = 1;
    this.orders = [];
  }

  createOrder(customerId, items, idempotencyKey) {
    const id = this.nextId++;
    this.orders.push({ id, customerId, items, idempotencyKey });
    return id;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(input[0], 10);
  const svc = new OrderService();
  const output = [];
  for (let i = 1; i <= n; i++) {
    const [customerId, itemsCsv, key] = input[i].split(' ');
    output.push(svc.createOrder(customerId, itemsCsv.split(','), key));
  }
  console.log(output.join(' '));
  console.log(svc.orders.length);
}

main();

```

### Starter code: python

```python
import sys

class OrderService:
    def __init__(self):
        self.next_id = 1
        self.orders = []

    def create_order(self, customer_id, items, idempotency_key):
        order_id = self.next_id
        self.next_id += 1
        self.orders.append({'id': order_id, 'customerId': customer_id, 'items': items, 'idempotencyKey': idempotency_key})
        return order_id

def main():
    data = sys.stdin.read().strip().split('\n')
    n = int(data[0])
    svc = OrderService()
    output = []
    for i in range(1, n + 1):
        customer_id, items_csv, key = data[i].split(' ')
        output.append(svc.create_order(customer_id, items_csv.split(','), key))
    print(' '.join(str(x) for x in output))
    print(len(svc.orders))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static int nextId = 1;
  static List<int[]> ordersMeta = new ArrayList<>();

  static int createOrder(String customerId, String itemsCsv, String idempotencyKey) {
    int id = nextId++;
    ordersMeta.add(new int[]{id});
    return id;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      int id = createOrder(parts[0], parts[1], parts[2]);
      results.add(String.valueOf(id));
    }
    System.out.println(String.join(" ", results));
    System.out.println(ordersMeta.size());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <sstream>

int nextId = 1;
std::vector<int> orders;

int createOrder(const std::string& customerId, const std::string& itemsCsv, const std::string& idempotencyKey) {
    int id = nextId++;
    orders.push_back(id);
    return id;
}

int main() {
    int n;
    std::cin >> n;
    std::cin.ignore();
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        std::istringstream iss(line);
        std::string customerId, itemsCsv, key;
        iss >> customerId >> itemsCsv >> key;
        int id = createOrder(customerId, itemsCsv, key);
        results.push_back(std::to_string(id));
    }
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << " ";
    }
    std::cout << std::endl;
    std::cout << orders.size() << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
c1 A k1
c2 B k1
c3 C k2
c1 A k1

```

Expected:

```
1 1 2 1
2
```

**Test 2**

Input:

```
3
c1 A k1
c2 B k2
c3 C k3

```

Expected:

```
1 2 3
3
```
