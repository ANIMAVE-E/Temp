# First Request Actually Succeeded

*Level 3: Very Tricky* · Tags: Idempotency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/first-request-actually-succeeded

**The Payment That Happens Twice**

🕒 *Sunday, 3:35 AM*

*The client never got a response. The server was never told that.*

Digging further into the retry logic: when the response is lost, the recovery path doesn't ask the payment processor anything, it just assumes the first attempt failed and fires off a brand new attempt with a brand new key. The processor did its job correctly both times, it just was never asked to check.

### Contract

- handleRequest(processor, key, amount, responseWasLost) charges once, and if responseWasLost is true, attempts a recovery action.
- The recovery action, when it happens, must use the SAME idempotency key as the original attempt, so the processor's own duplicate check can catch an already-successful charge.
- If responseWasLost is false, no recovery action happens at all.
- Total amount charged must never exceed amount for a single logical request, regardless of whether the response was lost.

### Input

One line: "key amount lost", where lost is 1 if the response was lost (triggering a recovery attempt) or 0 otherwise.

### Output

Two lines: the total amount charged, then every attempt's result, in order, comma-separated.

### Sample

```json
{
  "stdin": "k1 50 1\n",
  "expected": "50\nCHARGED,DUPLICATE"
}
```

### Sample explanation

The response was lost, so a recovery attempt fires. It must use the same key as the original so the processor recognizes it as already charged.

### Starter code: javascript

```javascript
class PaymentProcessor {
  constructor() {
    this.chargedKeys = {};
    this.totalCharged = 0;
  }

  charge(key, amount) {
    if (this.chargedKeys[key]) return 'DUPLICATE';
    this.chargedKeys[key] = true;
    this.totalCharged += amount;
    return 'CHARGED';
  }
}

// Simulates a request whose response was lost (client sees a timeout) even
// though the server-side charge went through. The client's recovery path
// checks the LOCAL "did I get a response" flag instead of asking the
// processor whether the key was actually charged.
// BUG: on a lost response, it blindly re-attempts a NEW charge instead of
// first checking whether the original attempt actually already succeeded.
function handleRequest(processor, key, amount, responseWasLost) {
  const first = processor.charge(key, amount);
  if (!responseWasLost) return [first];

  // The client "never saw" the first response, so it retries.
  const retry = processor.charge(key + '-retry', amount);
  return [first, retry];
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [key, amountStr, lostStr] = lines[0].split(' ');
  const processor = new PaymentProcessor();
  const results = handleRequest(processor, key, Number(amountStr), lostStr === '1');
  console.log(processor.totalCharged);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


class PaymentProcessor:
    def __init__(self):
        self.charged_keys = {}
        self.total_charged = 0

    def charge(self, key, amount):
        if self.charged_keys.get(key):
            return 'DUPLICATE'
        self.charged_keys[key] = True
        self.total_charged += amount
        return 'CHARGED'


# BUG: on a lost response, it blindly re-attempts a NEW charge instead of
# first checking whether the original attempt actually already succeeded.
def handle_request(processor, key, amount, response_was_lost):
    first = processor.charge(key, amount)
    if not response_was_lost:
        return [first]
    retry = processor.charge(key + '-retry', amount)
    return [first, retry]


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    key, amount_str, lost_str = line.split(' ')
    processor = PaymentProcessor()
    results = handle_request(processor, key, int(amount_str), lost_str == '1')
    print(processor.total_charged)
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class PaymentProcessor {
    Map<String, Boolean> chargedKeys = new HashMap<>();
    int totalCharged = 0;

    String charge(String key, int amount) {
      if (chargedKeys.getOrDefault(key, false)) return "DUPLICATE";
      chargedKeys.put(key, true);
      totalCharged += amount;
      return "CHARGED";
    }
  }

  static List<String> handleRequest(PaymentProcessor processor, String key, int amount, boolean responseWasLost) {
    List<String> results = new ArrayList<>();
    results.add(processor.charge(key, amount));
    if (!responseWasLost) return results;
    results.add(processor.charge(key + "-retry", amount));
    return results;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    String key = parts[0];
    int amount = Integer.parseInt(parts[1]);
    boolean lost = parts[2].equals("1");
    PaymentProcessor processor = new PaymentProcessor();
    List<String> results = handleRequest(processor, key, amount, lost);
    System.out.println(processor.totalCharged);
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <set>

int main() {
    std::string key;
    int amount, lost;
    std::cin >> key >> amount >> lost;

    std::set<std::string> chargedKeys;
    int totalCharged = 0;
    std::vector<std::string> results;

    auto charge = [&](const std::string& k) {
        if (chargedKeys.count(k)) { results.push_back("DUPLICATE"); return; }
        chargedKeys.insert(k);
        totalCharged += amount;
        results.push_back("CHARGED");
    };

    charge(key);
    if (lost == 1) charge(key + "-retry");

    std::cout << totalCharged << std::endl;
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
orderABC 200 1

```

Expected:

```
200
CHARGED,DUPLICATE
```

**Test 2**

Input:

```
k2 75 0

```

Expected:

```
75
CHARGED
```
