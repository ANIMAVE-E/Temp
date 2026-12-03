# Same Request Updates Data Twice

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/same-request-updates-data-twice

**The Request That Should Be Safe**

> A retried discount request applies the same discount again instead of leaving the already-discounted price alone.

🕒 *Saturday, 1:05 PM*

*A customer's order gets cheaper every time the page reloads.*

A customer complains their order total kept dropping every time their spotty hotel wifi caused the checkout page to resubmit. Support pulls the logs, the client is doing everything right, retrying the exact same discount request with the exact same request id after a timeout. The request id makes it all the way to OrderService.applyDiscount(), but nothing there is stopping the same discount from being taken off the price a second time.

### Contract

- applyDiscount(percent, requestId) reduces the current price by percent percent and returns the new price.
- A call whose requestId was already applied successfully must be a no-op, the price must not change and must not be discounted again.
- A call with a requestId that has not been seen before always applies normally, on top of whatever the current price is.
- Prices are always rounded to 2 decimal places after each successful discount.

### Input

Line 1: the starting price.
Line 2: n, the number of calls. Next n lines: "percent requestId".

### Output

One line: the final price, formatted to exactly 2 decimal places.

### Sample

```json
{
  "stdin": "100\n4\n10 r1\n10 r1\n20 r2\n20 r2\n",
  "expected": "72.00"
}
```

### Sample explanation

Starting at 100, a 10% discount under r1 brings it to 90.00, the retry of r1 must be a no-op, a 20% discount under r2 brings it to 72.00, and the retry of r2 must also be a no-op. Final price: 72.00.

### Starter code: javascript

```javascript
class OrderService {
  constructor(price) {
    this.price = price;
  }

  applyDiscount(percent, requestId) {
    this.price = Math.round(this.price * (1 - percent / 100) * 100) / 100;
    return this.price;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const price = parseFloat(input[0]);
  const n = parseInt(input[1], 10);
  const svc = new OrderService(price);
  for (let i = 0; i < n; i++) {
    const [percent, requestId] = input[2 + i].split(' ');
    svc.applyDiscount(parseFloat(percent), requestId);
  }
  console.log(svc.price.toFixed(2));
}

main();

```

### Starter code: python

```python
import sys
import math


def round2(n):
    return math.floor(n * 100 + 0.5) / 100


class OrderService:
    def __init__(self, price):
        self.price = price

    def apply_discount(self, percent, request_id):
        self.price = round2(self.price * (1 - percent / 100))
        return self.price


def main():
    data = sys.stdin.read().strip().split('\n')
    price = float(data[0])
    n = int(data[1])
    svc = OrderService(price)
    for i in range(n):
        percent, request_id = data[2 + i].split(' ')
        svc.apply_discount(float(percent), request_id)
    print(f"{svc.price:.2f}")

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static double price;

  static double round2(double n) {
    return Math.floor(n * 100 + 0.5) / 100.0;
  }

  static double applyDiscount(double percent, String requestId) {
    price = round2(price * (1 - percent / 100));
    return price;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    price = Double.parseDouble(br.readLine().trim());
    int n = Integer.parseInt(br.readLine().trim());
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      applyDiscount(Double.parseDouble(parts[0]), parts[1]);
    }
    System.out.printf("%.2f%n", price);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <sstream>
#include <cmath>
#include <cstdio>

double round2(double n) {
    return std::floor(n * 100 + 0.5) / 100.0;
}

int main() {
    double price;
    std::cin >> price;
    std::cin.ignore();
    int n;
    std::cin >> n;
    std::cin.ignore();
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        std::istringstream iss(line);
        double percent;
        std::string requestId;
        iss >> percent >> requestId;
        price = round2(price * (1 - percent / 100));
    }
    printf("%.2f\n", price);
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
200
5
5 r1
15 r2
5 r1
15 r2
5 r1

```

Expected:

```
161.50
```

**Test 2**

Input:

```
50
3
10 r1
10 r2
10 r3

```

Expected:

```
36.45
```
