# Pagination Returns Different Records Between Requests

*Level 1: Looks Simple, Isn't* · Tags: Correctness, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/pagination-returns-different-records-between-requests

**The Response That Changes Every Time**

> New posts pushed onto the feed shift page offsets, so infinite scroll starts repeating and skipping items.

🕒 *Tuesday, 11:40 AM*

*Support says the same post keeps showing up twice.*

A user reports that scrolling through the activity feed shows the same post on two different scrolls, and another user reports a post they know exists never showed up at all. Both are scrolling the exact same feed, live, while new posts keep landing at the top. Somewhere in FeedService.nextPage(), whatever is tracking where the next page starts is not keeping up with the feed changing underneath it.

### Contract

- nextPage(pageSize) returns the next pageSize item ids the caller has not yet seen in this session, most-recent-first.
- Once an item has been returned by nextPage(), it must never be returned again by a later nextPage() call in that same session, even if insert() added new items to the feed in between.
- insert(id) adds a new item at the very front of the feed, it becomes the most recent item.
- If no insert() happens between two nextPage() calls, pagination must behave exactly as if nothing else had ever been inserted at all.

### Input

Line 1: space-separated item ids, most-recent-first.
Line 2: the page size.
Line 3: space-separated operations, P means call nextPage(), I means call insert(id).

### Output

One line per P operation, in order: the ids that call returned, space-separated (empty line if none remained).

### Sample

```json
{
  "stdin": "10 9 8 7 6 5 4 3 2 1\n3\nP I11 P P\n",
  "expected": "10 9 8\n7 6 5\n4 3 2"
}
```

### Sample explanation

10 items, page size 3. First nextPage() returns 10 9 8. Then 11 is inserted at the front. The next nextPage() must continue from where the caller left off (7 6 5), not repeat 8.

### Starter code: javascript

```javascript
class FeedService {
  constructor(items) {
    this.items = items;
    this.offset = 0;
  }

  insert(id) {
    this.items.unshift(id);
  }

  nextPage(pageSize) {
    const page = this.items.slice(this.offset, this.offset + pageSize);
    this.offset += pageSize;
    return page;
  }
}

function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const items = input[0].split(' ').map(Number);
  const pageSize = parseInt(input[1], 10);
  const ops = input[2].split(' ');
  const feed = new FeedService(items);
  const output = [];
  for (const op of ops) {
    if (op === 'P') output.push(feed.nextPage(pageSize).join(' '));
    else if (op[0] === 'I') feed.insert(parseInt(op.slice(1), 10));
  }
  console.log(output.join('\n'));
}

main();

```

### Starter code: python

```python
import sys


class FeedService:
    def __init__(self, items):
        self.items = items
        self.offset = 0

    def insert(self, item_id):
        self.items.insert(0, item_id)

    def next_page(self, page_size):
        page = self.items[self.offset:self.offset + page_size]
        self.offset += page_size
        return page


def main():
    data = sys.stdin.read().strip().split('\n')
    items = [int(x) for x in data[0].split(' ')]
    page_size = int(data[1])
    ops = data[2].split(' ')
    feed = FeedService(items)
    output = []
    for op in ops:
        if op == 'P':
            output.append(' '.join(str(x) for x in feed.next_page(page_size)))
        elif op[0] == 'I':
            feed.insert(int(op[1:]))
    print('\n'.join(output))

main()

```

### Starter code: java

```java
import java.util.*;
import java.io.*;

public class Main {
  static List<Integer> items = new ArrayList<>();
  static int offset = 0;

  static void insert(int id) {
    items.add(0, id);
  }

  static List<Integer> nextPage(int pageSize) {
    List<Integer> page = new ArrayList<>();
    for (int i = offset; i < Math.min(offset + pageSize, items.size()); i++) page.add(items.get(i));
    offset += pageSize;
    return page;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    for (String s : br.readLine().trim().split(" ")) items.add(Integer.parseInt(s));
    int pageSize = Integer.parseInt(br.readLine().trim());
    String[] ops = br.readLine().trim().split(" ");
    List<String> output = new ArrayList<>();
    for (String op : ops) {
      if (op.equals("P")) {
        List<String> strs = new ArrayList<>();
        for (int v : nextPage(pageSize)) strs.add(String.valueOf(v));
        output.add(String.join(" ", strs));
      } else if (op.startsWith("I")) {
        insert(Integer.parseInt(op.substring(1)));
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
#include <sstream>
#include <vector>
#include <deque>
#include <algorithm>

std::deque<int> items;
int offset = 0;

void insertItem(int id) {
    items.push_front(id);
}

std::vector<int> nextPage(int pageSize) {
    std::vector<int> page;
    for (int i = offset; i < std::min((int)(offset + pageSize), (int)items.size()); i++) page.push_back(items[i]);
    offset += pageSize;
    return page;
}

int main() {
    std::string line;
    std::getline(std::cin, line);
    std::istringstream iss(line);
    int v;
    while (iss >> v) items.push_back(v);
    int pageSize;
    std::cin >> pageSize;
    std::cin.ignore();
    std::getline(std::cin, line);
    std::istringstream opsStream(line);
    std::string op;
    std::vector<std::string> output;
    while (opsStream >> op) {
        if (op == "P") {
            std::vector<int> page = nextPage(pageSize);
            std::string s;
            for (size_t i = 0; i < page.size(); i++) {
                s += std::to_string(page[i]);
                if (i + 1 < page.size()) s += " ";
            }
            output.push_back(s);
        } else if (op[0] == 'I') {
            insertItem(std::stoi(op.substr(1)));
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
20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1
4
P I21 I22 P P

```

Expected:

```
20 19 18 17
16 15 14 13
12 11 10 9
```

**Test 2**

Input:

```
5 4 3 2 1
2
P P P

```

Expected:

```
5 4
3 2
1
```
