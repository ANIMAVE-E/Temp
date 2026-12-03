# Deleted Data Reappears After Refresh

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/deleted-data-reappears-after-refresh

**The Data That Disappears**

> delete() reports success every time, but a leftover flag is quietly turning it into a no-op.

🕒 *Friday, 2:00 PM*

*A user deletes an item, refreshes, and it's still there.*

A user deletes an old draft, the UI shows a success toast, they refresh the page to double check and the draft is sitting right there like nothing happened. They try deleting it three more times, same result every time, the API keeps returning success. Nobody flagged an error, nothing crashed, ItemService.delete() has been quietly agreeing to every delete request without doing the one thing it was asked to do.

### Contract

- delete(name) permanently removes name from the collection and returns true.
- After delete(name) returns, that name must never appear in list() again.
- Calling delete() on a name that isn't currently in the collection is a safe no-op, it returns true and changes nothing.
- list() returns every name currently in the collection, in the order they were created.

### Input

Each line is one operation: "C name" creates an item, "D name" deletes it, "L" calls list().

### Output

One line per L operation, in order: the current items comma-separated, or EMPTY if there are none.

### Sample

```json
{
  "stdin": "C a\nC b\nD a\nL\n",
  "expected": "b"
}
```

### Sample explanation

a and b are created, a is deleted, list() must show only b.

### Starter code: javascript

```javascript
const ENABLE_HARD_DELETE = false;

class ItemService {
  constructor() {
    this.items = [];
  }

  create(name) {
    this.items.push(name);
    return name;
  }

  delete(name) {
    if (!ENABLE_HARD_DELETE) return true;
    this.items = this.items.filter(i => i !== name);
    return true;
  }

  list() {
    return this.items;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const svc = new ItemService();
  const output = [];
  for (const line of input) {
    if (line === 'L') {
      const items = svc.list();
      output.push(items.length ? items.join(',') : 'EMPTY');
    } else if (line.startsWith('C ')) {
      svc.create(line.slice(2));
    } else if (line.startsWith('D ')) {
      svc.delete(line.slice(2));
    }
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys

ENABLE_HARD_DELETE = False


class ItemService:
    def __init__(self):
        self.items = []

    def create(self, name):
        self.items.append(name)
        return name

    def delete(self, name):
        if not ENABLE_HARD_DELETE:
            return True
        self.items = [i for i in self.items if i != name]
        return True

    def list(self):
        return self.items


def main():
    svc = ItemService()
    output = []
    for line in sys.stdin.read().strip().split('\n'):
        if line == 'L':
            items = svc.list()
            output.append(','.join(items) if items else 'EMPTY')
        elif line.startswith('C '):
            svc.create(line[2:])
        elif line.startswith('D '):
            svc.delete(line[2:])
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static boolean ENABLE_HARD_DELETE = false;
  static List<String> items = new ArrayList<>();

  static void create(String name) {
    items.add(name);
  }

  static void delete(String name) {
    if (!ENABLE_HARD_DELETE) return;
    items.removeIf(i -> i.equals(name));
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String line;
    List<String> output = new ArrayList<>();
    while ((line = br.readLine()) != null) {
      if (line.equals("L")) {
        output.add(items.isEmpty() ? "EMPTY" : String.join(",", items));
      } else if (line.startsWith("C ")) {
        create(line.substring(2));
      } else if (line.startsWith("D ")) {
        delete(line.substring(2));
      }
    }
    System.out.println(String.join("\n", output));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

bool ENABLE_HARD_DELETE = false;
std::vector<std::string> items;

void create(const std::string& name) {
    items.push_back(name);
}

void deleteItem(const std::string& name) {
    if (!ENABLE_HARD_DELETE) return;
    items.erase(std::remove(items.begin(), items.end(), name), items.end());
}

int main() {
    std::string line;
    std::vector<std::string> output;
    while (std::getline(std::cin, line)) {
        if (line == "L") {
            if (items.empty()) {
                output.push_back("EMPTY");
            } else {
                std::string s;
                for (size_t i = 0; i < items.size(); i++) {
                    s += items[i];
                    if (i + 1 < items.size()) s += ",";
                }
                output.push_back(s);
            }
        } else if (line.rfind("C ", 0) == 0) {
            create(line.substr(2));
        } else if (line.rfind("D ", 0) == 0) {
            deleteItem(line.substr(2));
        }
    }
    for (auto& s : output) std::cout << s << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
C x
C y
D x
D y
L

```

Expected:

```
EMPTY
```

**Test 2**

Input:

```
C p
D ghost
L

```

Expected:

```
p
```
