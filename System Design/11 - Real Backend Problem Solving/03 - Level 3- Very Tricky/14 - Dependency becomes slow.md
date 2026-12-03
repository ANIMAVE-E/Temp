# Dependency Becomes Slow

*Level 3: Very Tricky* · Tags: Retries, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/dependency-becomes-slow

**The Retry That Makes Everything Worse**

🕒 *Monday, 2:00 PM*

*A downstream dependency degraded a little. The number of requests hitting it exploded.*

A third-party API started failing intermittently, nothing catastrophic, the kind of thing retries exist for. But traffic to that dependency spiked far more than the failure rate would explain. Someone found it: the shared HTTP client already retries failed calls a few times internally, and the service code wraps every call in its own retry loop on top of that.

### Contract

- HttpClient.request(clientRetries) makes up to clientRetries+1 attempts internally before giving up.
- fetchWithServiceRetry(client, serviceRetries, clientRetries) retries at the service level up to serviceRetries+1 times.
- The total number of underlying network calls for one logical request must never exceed serviceRetries+1, the two retry layers must not both apply on the same call.
- If the dependency eventually succeeds, no further retries should happen at either layer.

### Input

One line: "alwaysFails serviceRetries clientRetries", where alwaysFails is 1 if every underlying call fails or 0 if it always succeeds immediately.

### Output

Two lines: the final result (SUCCESS or FAILED), then the total number of underlying network calls made.

### Sample

```json
{
  "stdin": "1 2 2\n",
  "expected": "FAILED\n3"
}
```

### Sample explanation

With serviceRetries=2, the service layer should make at most 3 total attempts. The client's own internal retry count must not additionally multiply that.

### Starter code: javascript

```javascript
class HttpClient {
  constructor(alwaysFails) {
    this.alwaysFails = alwaysFails;
    this.callCount = 0;
  }

  // Makes up to clientRetries+1 attempts internally before giving up.
  request(clientRetries) {
    for (let i = 0; i <= clientRetries; i++) {
      this.callCount++;
      if (!this.alwaysFails) return 'SUCCESS';
    }
    return 'FAILED';
  }
}

// BUG: this service-level retry wraps a client that ALREADY retries
// internally on every call, so each service-level attempt triggers
// clientRetries+1 real network calls, multiplying the total instead of
// just adding a few extra top-level attempts.
function fetchWithServiceRetry(client, serviceRetries, clientRetries) {
  for (let i = 0; i <= serviceRetries; i++) {
    const result = client.request(clientRetries);
    if (result === 'SUCCESS') return result;
  }
  return 'FAILED';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [alwaysFailsStr, serviceRetriesStr, clientRetriesStr] = lines[0].split(' ');
  const client = new HttpClient(alwaysFailsStr === '1');
  const result = fetchWithServiceRetry(client, Number(serviceRetriesStr), Number(clientRetriesStr));
  console.log(result);
  console.log(client.callCount);
}
main();

```

### Starter code: python

```python
import sys


class HttpClient:
    def __init__(self, always_fails):
        self.always_fails = always_fails
        self.call_count = 0

    def request(self, client_retries):
        for i in range(client_retries + 1):
            self.call_count += 1
            if not self.always_fails:
                return 'SUCCESS'
        return 'FAILED'


# BUG: this service-level retry wraps a client that ALREADY retries
# internally on every call, so each service-level attempt triggers
# client_retries+1 real network calls, multiplying the total.
def fetch_with_service_retry(client, service_retries, client_retries):
    for i in range(service_retries + 1):
        result = client.request(client_retries)
        if result == 'SUCCESS':
            return result
    return 'FAILED'


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    always_fails, service_retries, client_retries = line.split(' ')
    client = HttpClient(always_fails == '1')
    result = fetch_with_service_retry(client, int(service_retries), int(client_retries))
    print(result)
    print(client.call_count)


main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  static class HttpClient {
    boolean alwaysFails;
    int callCount = 0;
    HttpClient(boolean alwaysFails) { this.alwaysFails = alwaysFails; }

    String request(int clientRetries) {
      for (int i = 0; i <= clientRetries; i++) {
        callCount++;
        if (!alwaysFails) return "SUCCESS";
      }
      return "FAILED";
    }
  }

  static String fetchWithServiceRetry(HttpClient client, int serviceRetries, int clientRetries) {
    for (int i = 0; i <= serviceRetries; i++) {
      String result = client.request(clientRetries);
      if (result.equals("SUCCESS")) return result;
    }
    return "FAILED";
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    boolean alwaysFails = parts[0].equals("1");
    int serviceRetries = Integer.parseInt(parts[1]);
    int clientRetries = Integer.parseInt(parts[2]);
    HttpClient client = new HttpClient(alwaysFails);
    String result = fetchWithServiceRetry(client, serviceRetries, clientRetries);
    System.out.println(result);
    System.out.println(client.callCount);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>

class HttpClient {
public:
    bool alwaysFails;
    int callCount = 0;
    HttpClient(bool alwaysFails) : alwaysFails(alwaysFails) {}

    std::string request(int clientRetries) {
        for (int i = 0; i <= clientRetries; i++) {
            callCount++;
            if (!alwaysFails) return "SUCCESS";
        }
        return "FAILED";
    }
};

std::string fetchWithServiceRetry(HttpClient& client, int serviceRetries, int clientRetries) {
    for (int i = 0; i <= serviceRetries; i++) {
        std::string result = client.request(clientRetries);
        if (result == "SUCCESS") return result;
    }
    return "FAILED";
}

int main() {
    int alwaysFails, serviceRetries, clientRetries;
    std::cin >> alwaysFails >> serviceRetries >> clientRetries;
    HttpClient client(alwaysFails == 1);
    std::string result = fetchWithServiceRetry(client, serviceRetries, clientRetries);
    std::cout << result << std::endl;
    std::cout << client.callCount << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1 3 1

```

Expected:

```
FAILED
4
```

**Test 2**

Input:

```
0 2 2

```

Expected:

```
SUCCESS
1
```
