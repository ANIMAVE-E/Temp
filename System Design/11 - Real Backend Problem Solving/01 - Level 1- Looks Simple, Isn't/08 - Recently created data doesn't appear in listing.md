# Recently Created Data Doesn't Appear in Listing

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/recently-created-data-doesnt-appear-in-listing

**The Data That Disappears**

> The list endpoint cached its first answer and never noticed anything got created after that.

🕒 *Thursday, 4:30 PM*

*A user creates three items in a row, the list still shows the first one.*

A user builds out a small project: creates an item, refreshes the list, sees it. Creates a second item, refreshes again, it isn't there. Creates a third, still isn't there either. They assume the second and third creates silently failed and start filing bug reports about data loss, but every item they created is actually sitting safely in the database. Somewhere in ItemService, whatever list() is serving stopped updating the moment the first request for it was ever made.

### Contract

- create(name) adds a new item and makes it permanently part of the collection.
- list() returns every item that has been created so far, in creation order.
- Calling list() must never omit an item that was created before that call, no matter how many times list() was called earlier or in what order relative to the creates.

### Input

Each line is one operation: "C name" creates an item named name, "L" calls list().

### Output

One line per L operation, in order: the current items comma-separated, or EMPTY if there are none yet.

### Sample

```json
{
  "stdin": "C a\nL\nC b\nL\nL\n",
  "expected": "a\na,b\na,b"
}
```

### Sample explanation

After creating a, list() correctly shows a. After creating b, the very next list() must show a,b, not just a again.

### Starter code: javascript

```javascript
class ItemService {
  constructor() {
    this.items = [];
    this.cache = null;
  }

  create(name) {
    this.items.push(name);
    return name;
  }

  list() {
    if (this.cache === null) this.cache = this.items.slice();
    return this.cache;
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
    }
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys


class ItemService:
    def __init__(self):
        self.items = []
        self.cache = None

    def create(self, name):
        self.items.append(name)
        return name

    def list(self):
        if self.cache is None:
            self.cache = list(self.items)
        return self.cache


def main():
    svc = ItemService()
    output = []
    for line in sys.stdin.read().strip().split('\n'):
        if line == 'L':
            items = svc.list()
            output.append(','.join(items) if items else 'EMPTY')
        elif line.startswith('C '):
            svc.create(line[2:])
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static List<String> items = new ArrayList<>();
  static List<String> cache = null;

  static void create(String name) {
    items.add(name);
  }

  static List<String> list() {
    if (cache == null) cache = new ArrayList<>(items);
    return cache;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String line;
    List<String> output = new ArrayList<>();
    while ((line = br.readLine()) != null) {
      if (line.equals("L")) {
        List<String> current = list();
        output.add(current.isEmpty() ? "EMPTY" : String.join(",", current));
      } else if (line.startsWith("C ")) {
        create(line.substring(2));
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
#include <sstream>
#include <optional>

std::vector<std::string> items;
std::optional<std::vector<std::string>> cache;

void create(const std::string& name) {
    items.push_back(name);
}

std::vector<std::string> listItems() {
    if (!cache.has_value()) cache = items;
    return cache.value();
}

int main() {
    std::string line;
    std::vector<std::string> output;
    while (std::getline(std::cin, line)) {
        if (line == "L") {
            auto current = listItems();
            if (current.empty()) {
                output.push_back("EMPTY");
            } else {
                std::string s;
                for (size_t i = 0; i < current.size(); i++) {
                    s += current[i];
                    if (i + 1 < current.size()) s += ",";
                }
                output.push_back(s);
            }
        } else if (line.rfind("C ", 0) == 0) {
            create(line.substr(2));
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
L
C x
C y
C z
L

```

Expected:

```
EMPTY
x,y,z
```

**Test 2**

Input:

```
C only
L

```

Expected:

```
only
```
