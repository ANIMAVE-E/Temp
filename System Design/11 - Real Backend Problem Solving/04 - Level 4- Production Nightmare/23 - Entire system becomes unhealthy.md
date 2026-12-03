# Entire System Becomes Unhealthy

*Level 4: Production Nightmare* · Tags: Observability, Distributed Systems · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/entire-system-becomes-unhealthy

**The Failure That Spreads**

🕒 *Friday, 10:00 AM*

*B goes down. The system dashboard turns every single service red, including ones that have never once talked to B.*

The whole incident traces back to B having a bad morning. By the time it reaches the top-level dashboard, every service in the entire system, dozens of them, completely unrelated teams, zero shared dependencies, is showing red. The on-call engineer for a totally separate, perfectly healthy service just got paged for an outage that has nothing to do with them.

### Contract

- computeSystemHealth(services, dependencies) must mark a service unhealthy if IT ITSELF is unhealthy, or if any service it depends on (directly or transitively) is unhealthy.
- A service with no dependency path, direct or transitive, to any unhealthy service must be reported healthy.
- Unhealthiness must propagate strictly along the actual dependency graph, never to services with no relationship to the failure at all.

### Input

First line: number of services, n. Next n lines: "name status" (healthy or unhealthy). Next line: number of dependency entries, m. Next m lines: "name dep1 dep2 ...", the services that `name` directly depends on.

### Output

One line: every service's computed health, in input order, as "name:status", comma-separated.

### Sample

```json
{
  "stdin": "3\nA healthy\nB unhealthy\nC healthy\n1\nA B\n",
  "expected": "A:unhealthy,B:unhealthy,C:healthy"
}
```

### Sample explanation

A depends on B, and B is unhealthy, so A must be reported unhealthy too. C has no dependency relationship to B at all and must stay healthy.

### Starter code: javascript

```javascript
// BUG: if ANY single service anywhere in the system is unhealthy, marks
// EVERY service as unhealthy, even ones with no dependency relationship
// to the failing one at all, instead of respecting the actual
// dependency graph and only propagating unhealthiness along real edges.
function computeSystemHealth(services, dependencies) {
  const anyUnhealthy = Object.values(services).some((s) => s === 'unhealthy');
  const result = {};
  for (const name of Object.keys(services)) {
    result[name] = anyUnhealthy ? 'unhealthy' : 'healthy';
  }
  return result;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const services = {};
  const order = [];
  for (let i = 0; i < n; i++) {
    const [name, status] = lines[1 + i].split(' ');
    services[name] = status;
    order.push(name);
  }
  const m = parseInt(lines[1 + n], 10);
  const dependencies = {};
  for (let i = 0; i < m; i++) {
    const parts = lines[2 + n + i].split(' ');
    dependencies[parts[0]] = parts.slice(1);
  }
  const result = computeSystemHealth(services, dependencies);
  console.log(order.map((name) => `${name}:${result[name]}`).join(','));
}
main();

```

### Starter code: python

```python
import sys


def compute_system_health(services, dependencies):
    any_unhealthy = any(s == 'unhealthy' for s in services.values())
    return {name: ('unhealthy' if any_unhealthy else 'healthy') for name in services}


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    services = {}
    order = []
    for i in range(n):
        name, status = lines[1 + i].split(' ')
        services[name] = status
        order.append(name)
    m = int(lines[1 + n])
    dependencies = {}
    for i in range(m):
        parts = lines[2 + n + i].split(' ')
        dependencies[parts[0]] = parts[1:]
    result = compute_system_health(services, dependencies)
    print(','.join(f'{name}:{result[name]}' for name in order))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    Map<String, String> services = new LinkedHashMap<>();
    List<String> order = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      services.put(parts[0], parts[1]);
      order.add(parts[0]);
    }
    int m = Integer.parseInt(br.readLine().trim());
    for (int i = 0; i < m; i++) br.readLine(); // dependencies unused

    boolean anyUnhealthy = services.values().stream().anyMatch(s -> s.equals("unhealthy"));
    List<String> out = new ArrayList<>();
    for (String name : order) {
      out.add(name + ":" + (anyUnhealthy ? "unhealthy" : "healthy"));
    }
    System.out.println(String.join(",", out));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>

int main() {
    int n;
    std::cin >> n;
    std::map<std::string, std::string> services;
    std::vector<std::string> order;
    for (int i = 0; i < n; i++) {
        std::string name, status;
        std::cin >> name >> status;
        services[name] = status;
        order.push_back(name);
    }
    int m;
    std::cin >> m;
    for (int i = 0; i < m; i++) {
        int depCount = 0;
        std::string depName;
        std::cin >> depName;
        // Read the rest of this dependency line's tokens until newline,
        // count is unknown so just peek characters until '\n'.
        std::string rest;
        std::getline(std::cin, rest);
        (void)depCount; (void)depName; (void)rest;
    }

    bool anyUnhealthy = false;
    for (auto& kv : services) if (kv.second == "unhealthy") anyUnhealthy = true;

    std::vector<std::string> out;
    for (auto& name : order) out.push_back(name + ":" + (anyUnhealthy ? "unhealthy" : "healthy"));
    for (size_t i = 0; i < out.size(); i++) {
        std::cout << out[i];
        if (i + 1 < out.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
A healthy
B healthy
C healthy
D unhealthy
2
A B
B D

```

Expected:

```
A:unhealthy,B:unhealthy,C:healthy,D:unhealthy
```

**Test 2**

Input:

```
2
X healthy
Y healthy
0

```

Expected:

```
X:healthy,Y:healthy
```
