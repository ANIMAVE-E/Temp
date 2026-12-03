# Payment Succeeds While Order Creation Fails

*Level 2: Hidden Backend Bugs* · Tags: Correctness, Production Incident · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/payment-succeeds-while-order-creation-fails

**The Transaction That Isn't Atomic**

> One bad cart in the batch takes down the whole checkout run, and every payment before it is already charged.

🕒 *Monday, 11:15 AM*

*A batch checkout job dies partway through, and the crash log shows a charge went through first.*

A nightly batch job replays a queue of pending checkouts. It dies on the third one with a stack trace, an empty cart nobody caught upstream. Support pulls the payment gateway logs, that third customer's card was already charged before the crash, and now the job never got to the remaining checkouts in the batch at all. OrderService.checkout() correctly rejects an empty cart, it just does it in a way that takes the whole process down with it.

### Contract

- checkout(cart) charges the cart's amount, then creates an order and returns its id.
- A cart with itemCount 0 is invalid, checkout() must reject it rather than create an order for it.
- Rejecting an invalid cart must refund the amount that was already charged for it, and must not stop the rest of the batch from being processed.
- The gateway's final total charged must equal the sum of only the carts that successfully became orders.

### Input

Line 1: n, the number of carts in the batch.
Next n lines: "amount itemCount".

### Output

Line 1: for each cart in order, the resulting order id, or FAILED if that cart was rejected, space-separated.
Line 2: the gateway's final total charged.

### Sample

```json
{
  "stdin": "3\n50 2\n30 0\n20 1\n",
  "expected": "1 FAILED 2\n70"
}
```

### Sample explanation

The second cart has itemCount 0 and must be rejected and refunded without stopping the batch, so the third cart still gets processed as order id 2. Final total charged is 50 + 20 = 70, the 30 for the rejected cart is refunded.

### Starter code: javascript

```javascript
class PaymentGateway {
  constructor() {
    this.totalCharged = 0;
  }

  charge(amount) {
    this.totalCharged += amount;
  }

  refund(amount) {
    this.totalCharged -= amount;
  }
}

class OrderService {
  constructor(gateway) {
    this.gateway = gateway;
    this.orders = [];
  }

  checkout(cart) {
    this.gateway.charge(cart.amount);
    if (cart.itemCount === 0) {
      throw new Error('Cart has no items');
    }
    const id = this.orders.length + 1;
    this.orders.push({ id, itemCount: cart.itemCount });
    return id;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(input[0], 10);
  const gateway = new PaymentGateway();
  const svc = new OrderService(gateway);
  const results = [];
  for (let i = 1; i <= n; i++) {
    const [amount, itemCount] = input[i].split(' ').map(Number);
    const id = svc.checkout({ amount, itemCount });
    results.push(id);
  }
  console.log(results.join(' '));
  console.log(gateway.totalCharged);
}

main();

```

### Starter code: python

```python
import sys


class PaymentGateway:
    def __init__(self):
        self.total_charged = 0

    def charge(self, amount):
        self.total_charged += amount

    def refund(self, amount):
        self.total_charged -= amount


class OrderService:
    def __init__(self, gateway):
        self.gateway = gateway
        self.orders = []

    def checkout(self, amount, item_count):
        self.gateway.charge(amount)
        if item_count == 0:
            raise Exception('Cart has no items')
        order_id = len(self.orders) + 1
        self.orders.append({'id': order_id, 'itemCount': item_count})
        return order_id


def main():
    data = sys.stdin.read().strip().split('\n')
    n = int(data[0])
    gateway = PaymentGateway()
    svc = OrderService(gateway)
    results = []
    for i in range(1, n + 1):
        amount, item_count = data[i].split(' ')
        order_id = svc.checkout(int(amount), int(item_count))
        results.append(order_id)
    print(' '.join(str(x) for x in results))
    print(gateway.total_charged)

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static int totalCharged = 0;
  static List<Integer> orders = new ArrayList<>();

  static void charge(int amount) {
    totalCharged += amount;
  }

  static void refund(int amount) {
    totalCharged -= amount;
  }

  static int checkout(int amount, int itemCount) {
    charge(amount);
    if (itemCount == 0) throw new RuntimeException("Cart has no items");
    int id = orders.size() + 1;
    orders.add(id);
    return id;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      int id = checkout(Integer.parseInt(parts[0]), Integer.parseInt(parts[1]));
      results.add(String.valueOf(id));
    }
    System.out.println(String.join(" ", results));
    System.out.println(totalCharged);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <stdexcept>

int totalCharged = 0;
std::vector<int> orders;

void charge(int amount) {
    totalCharged += amount;
}

void refundAmount(int amount) {
    totalCharged -= amount;
}

int checkout(int amount, int itemCount) {
    charge(amount);
    if (itemCount == 0) throw std::runtime_error("Cart has no items");
    int id = (int)orders.size() + 1;
    orders.push_back(id);
    return id;
}

int main() {
    int n;
    std::cin >> n;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        int amount, itemCount;
        std::cin >> amount >> itemCount;
        int id = checkout(amount, itemCount);
        results.push_back(std::to_string(id));
    }
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << " ";
    }
    std::cout << std::endl;
    std::cout << totalCharged << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
10 1
15 0
25 0
40 1

```

Expected:

```
1 FAILED FAILED 2
50
```

**Test 2**

Input:

```
3
10 1
20 2
30 3

```

Expected:

```
1 2 3
60
```
