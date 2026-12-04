# Build Your Own Repository Understanding Engine

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-repository-understanding-engine

Ask a new teammate where login happens in a codebase they just joined and they will grep around for a while before answering. An AI agent has the exact same problem the first time it opens a repository it has never seen.

Reading every file for every question does not scale past a handful of files and it burns tokens fast. Tools like Cursor and Sourcegraph use the same fix humans use: build an index once then search it instead of rereading everything.

A repository understanding engine turns a pile of files into two small indexes: one for exact symbol names one for plain keywords. A question then becomes a lookup not a fresh read of the whole codebase.

This project builds a small real version of that engine. It indexes a tiny codebase by hand in plain Python and answers real questions like where something lives or how it works.

![Codebase files are scanned once to extract symbols and keywords into an index. A question is then answered by searching that index instead of rereading every file](images/build-your-own-repository-understanding-engine/1786050479881-832694488.png)

*What this project builds: index once search many times.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A developer asks an AI assistant where the app validates the signup form on a repository with three hundred files. Without an index the assistant either guesses from file names or reads through files one at a time hoping to get lucky.
> 
> Both approaches are slow and reading every file to answer one question stops scaling once the codebase grows past a handful of files.
> 
> A repository understanding engine flips this around. It scans the codebase once builds a small index of what lives where and answers the question with a single lookup instead of a fresh search every time.

This is not a hypothetical problem. Every coding agent that claims to understand your codebase is really running some version of index once then search under the hood.

Without an index an agent either reads too much context and burns through its budget or reads too little and gives a wrong answer with confidence. Neither failure mode is acceptable in a tool people rely on.

The fix does not require a vector database or a language model call. A plain symbol table and a keyword map built once per repository answer most where-is-it and how-does-it-work questions correctly.

---

## 2. Core Concepts

A repository understanding engine rests on a small number of ideas each of which is easy to build by hand.

The first is the symbol: a named function or class together with the exact file and line where it is defined. Symbols answer exact questions with certainty.

The second is the keyword index: a mapping from a plain word to every file that mentions it built from code comments and docstrings. Keywords answer vaguer questions that do not name a symbol directly.

The third is the chunk: a piece of a file smaller than the whole thing usually one function. Chunking keeps an answer pointed at the specific code that matters instead of a whole file the reader still has to search.

Together these three ideas turn an unstructured pile of source files into something a question can be matched against directly.

- Symbol index: maps a function or class name to the exact file and line where it is defined.
- Keyword index: maps a plain word to every file that mentions it built from code comments and docstrings.
- Chunking: splits a file into function-level pieces so an answer points at the specific code not the whole file.
- Keyword search vs semantic search: keyword search counts shared words semantic search compares meaning with embeddings and a real engine often uses both.
- Cross-referencing: linking a symbol to every place it is called so an agent can also answer who uses this.
- Freshness: an index goes stale the moment a file changes so a real engine has to re-index on every edit not just once at startup.

### 2.1 Symbol index vs keyword index

![A file feeds two separate pipelines: parsing definitions into a symbol index and extracting every word into a keyword index](images/build-your-own-repository-understanding-engine/1786050482134-415403197.png)

*The same file builds two different indexes one exact and one fuzzy.*

### 2.2 Function-level chunking

![A whole file is split at each def and class line into separate chunks so a question about one function matches only that chunk](images/build-your-own-repository-understanding-engine/1786050483809-773477849.png)

*Chunking keeps an answer pointed at one function not a whole file.*

```python
def build_keyword_index(files):
    """Maps each lowercase word to the set of files that mention it."""
    index = {}
    for filename, content in files.items():
        words = content.lower().split()
        for word in words:
            word = word.strip(".,():\"'")
            if word:
                index.setdefault(word, set()).add(filename)
    return index


def search(index, query, top_k=2):
    """Scores each file by how many query words it shares, highest first."""
    scores = {}
    for word in query.lower().split():
        for filename in index.get(word, ()):
            scores[filename] = scores.get(filename, 0) + 1
    ranked = sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
    return ranked[:top_k]


if __name__ == "__main__":
    files = {
        "auth.py": "def login(username, password): verify the password hash",
        "orders.py": "def create_order(user_id, items): charge the user and save the order",
        "email.py": "def send_receipt(order): email a receipt after checkout",
    }

    index = build_keyword_index(files)
    print("files mentioning 'order':", sorted(index["order"]))
    print("search('charge a user'):", search(index, "charge a user"))

# Output:
# files mentioning 'order': ['orders.py']
# search('charge a user'): [('orders.py', 2), ('email.py', 1)]

```

---

## 3. How It Works

### 3.1 Indexing a repo step by step

> 💡 **Step-by-step workflow**
> 
> - Scan every file in the codebase once.
> - Extract every function and class name recording its file and line number into the symbol index.
> - Extract every plain word from code comments and docstrings into the keyword index.
> - Save both indexes so the next question does not need a rescan.
> - When a question arrives split it into words and check the symbol index first.

![Files are scanned once to build a symbol index. A question is tokenized into keywords matched against that index and the best matching file is returned](images/build-your-own-repository-understanding-engine/1786050485461-739639052.png)

*The indexing happens once up front so every question after that is a fast lookup.*

### 3.2 Answering a where-is-X question

Answering a question starts with the same words a symbol was defined with. If a question names a function directly the symbol index answers it in one dictionary lookup with no ranking needed.

Most questions are not that precise. A question like how does the app charge a user does not name a function so it has to be scored against the keyword index instead one shared word at a time.

The two paths combine into one rule: try the exact symbol match first and only fall back to keyword scoring when nothing matches directly. That single rule is most of what a repository understanding engine actually does.

```python
import re


def build_symbol_index(files):
    """Records the file and line number where each function or class is defined."""
    symbols = {}
    for filename, content in files.items():
        for i, line in enumerate(content.splitlines(), start=1):
            match = re.match(r"\s*(?:def|class)\s+(\w+)", line)
            if match:
                symbols[match.group(1)] = (filename, i)
    return symbols


def build_keyword_index(files):
    index = {}
    for filename, content in files.items():
        for word in re.findall(r"[a-zA-Z_]+", content.lower()):
            index.setdefault(word, set()).add(filename)
    return index


def answer_where_is(question, symbols, keywords):
    """Tries an exact symbol match first, then falls back to keyword scoring."""
    words = re.findall(r"[a-zA-Z_]+", question.lower())
    for word in words:
        if word in symbols:
            return f"exact symbol match: {word} -> {symbols[word]}"
    scores = {}
    for word in words:
        for filename in keywords.get(word, ()):
            scores[filename] = scores.get(filename, 0) + 1
    if not scores:
        return "no match found"
    best = max(scores.items(), key=lambda kv: kv[1])
    return f"best keyword match: {best[0]} (score {best[1]})"


if __name__ == "__main__":
    files = {
        "auth.py": "def login(username, password):\n    # checks the password hash against the stored user record\n    return verify_password(username, password)\n",
        "orders.py": "def create_order(user_id, items):\n    # charge the user and save the new order\n    return charge_and_save(user_id, items)\n",
    }
    symbols = build_symbol_index(files)
    keywords = build_keyword_index(files)

    print(answer_where_is("where is login defined", symbols, keywords))
    print(answer_where_is("how does the app charge a user", symbols, keywords))

# Output:
# exact symbol match: login -> ('auth.py', 1)
# best keyword match: orders.py (score 3)

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A repository is watched for changes indexed into an index store and an AI agent queries that store through a query API to get an answer with a file and line](images/build-your-own-repository-understanding-engine/1786050486965-164805212.png)

*The indexer and the query path are separate so queries stay fast while the index updates in the background.*

### 4.2 Keeping the index in sync as files change

An index that is built once and never updated goes stale the moment someone edits a file. A real system has to decide when to rebuild and rebuilding everything on every save does not scale.

The common fix is a content hash per file. Before reindexing the engine hashes the current file and compares it against the hash it stored last time and only reindexes files whose hash changed.

This turns a full rescan into an incremental one. A repository with ten thousand files and one changed file does one file of work not ten thousand.

```python
import hashlib


class IncrementalIndex:
    """Only re-scans files whose content hash changed since the last build."""

    def __init__(self):
        self.hashes = {}   # filename -> content hash
        self.symbols = {}  # filename -> list of symbol names

    def _hash(self, content):
        return hashlib.sha256(content.encode()).hexdigest()

    def update(self, files):
        changed = []
        for filename, content in files.items():
            h = self._hash(content)
            if self.hashes.get(filename) != h:
                self.hashes[filename] = h
                self.symbols[filename] = self._extract_symbols(content)
                changed.append(filename)
        return changed

    def _extract_symbols(self, content):
        return [line.split()[1].split("(")[0] for line in content.splitlines() if line.startswith("def ")]


if __name__ == "__main__":
    index = IncrementalIndex()
    files = {
        "auth.py": "def login(username, password):\n    pass\n",
        "orders.py": "def create_order(user_id):\n    pass\n",
    }

    print("first build, changed:", index.update(files))
    print("second build, no edits, changed:", index.update(files))

    files["auth.py"] = "def login(username, password):\n    pass\n\ndef logout(username):\n    pass\n"
    print("after editing auth.py, changed:", index.update(files))
    print("auth.py symbols now:", index.symbols["auth.py"])

# Output:
# first build, changed: ['auth.py', 'orders.py']
# second build, no edits, changed: []
# after editing auth.py, changed: ['auth.py']
# auth.py symbols now: ['login', 'logout']

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> GitHub code search indexes billions of files across public repositories and answers a query in under a second by searching a prebuilt index instead of scanning repositories live.
> 
> Sourcegraph builds the same kind of index for private company codebases combining a symbol index with full-text search so an engineer can ask where a function is defined or where it is called from.
> 
> Both systems separate indexing from querying. Indexing happens once in the background and every query after that is a fast lookup against the result.

The pattern shows up any time a system has to answer many questions about a large mostly unchanging body of text. Search engines do it for the web and code search tools do it for repositories.

The scale changes the tooling not the idea. A hundred files fit in an in-memory Python dictionary while a hundred million files need a distributed index and a real database behind it.

What stays constant is the two-phase shape: build the index once ahead of time and keep every query cheap by never touching the raw files again.

---

## 6. Code Implementation

The class below builds two indexes in one pass over a small codebase: a symbol index for exact definitions and a keyword index for fuzzy questions.

```python
import re


class RepoIndex:
    """Indexes a small codebase: which file defines each symbol, and which files mention each keyword."""

    def __init__(self, files):
        self.files = files  # filename -> source code
        self.symbols = {}   # name -> (filename, line_number)
        self.keywords = {}  # word -> set of filenames
        self._build()

    def _build(self):
        for filename, content in self.files.items():
            for i, line in enumerate(content.splitlines(), start=1):
                match = re.match(r"\s*(?:def|class)\s+(\w+)", line)
                if match:
                    self.symbols[match.group(1)] = (filename, i)
                for word in re.findall(r"[a-zA-Z_]+", line):
                    self.keywords.setdefault(word.lower(), set()).add(filename)

    def where_is(self, name):
        return self.symbols.get(name)

    def search(self, query, top_k=2):
        words = re.findall(r"[a-zA-Z_]+", query.lower())
        scores = {}
        for word in words:
            for filename in self.keywords.get(word, ()):
                scores[filename] = scores.get(filename, 0) + 1
        ranked = sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
        return ranked[:top_k]


if __name__ == "__main__":
    files = {
        "auth.py": (
            "def login(username, password):\n"
            "    # checks the password hash against the stored user record\n"
            "    return verify_password(username, password)\n"
        ),
        "orders.py": (
            "def create_order(user_id, items):\n"
            "    # saves a new order and charges the user's saved payment method\n"
            "    return charge_and_save(user_id, items)\n"
        ),
    }

    index = RepoIndex(files)

    print("where_is('login'):", index.where_is("login"))
    print("where_is('create_order'):", index.where_is("create_order"))
    print("search('charge payment'):", index.search("charge payment"))

# Output:
# where_is('login'): ('auth.py', 1)
# where_is('create_order'): ('orders.py', 1)
# search('charge payment'): [('orders.py', 1)]

```

The where_is lookup answers where is X defined in one dictionary access. The search method answers vaguer questions by scoring every file on shared keywords.

A whole file is often too coarse an answer. The version below indexes at the function level so how does X work returns the exact function not just the file it lives in.

```python
import re


def split_into_chunks(filename, content):
    """Splits a file into one chunk per top-level function, since that is usually the unit a question is really about."""
    chunks = []
    lines = content.splitlines()
    current_name = None
    current_lines = []

    def flush():
        if current_name is not None:
            chunks.append({"file": filename, "name": current_name, "text": "\n".join(current_lines)})

    for line in lines:
        match = re.match(r"(?:def|class)\s+(\w+)", line)
        if match:
            flush()
            current_name = match.group(1)
            current_lines = [line]
        elif current_name is not None:
            current_lines.append(line)
    flush()
    return chunks


class ChunkIndex:
    """Indexes a codebase at the function level, so a question matches one specific function, not a whole file."""

    def __init__(self, files):
        self.chunks = []
        for filename, content in files.items():
            self.chunks.extend(split_into_chunks(filename, content))

    def ask(self, question):
        words = set(re.findall(r"[a-zA-Z_]+", question.lower()))
        best, best_score = None, 0
        for chunk in self.chunks:
            chunk_words = set(re.findall(r"[a-zA-Z_]+", chunk["text"].lower()))
            score = len(words & chunk_words)
            if score > best_score:
                best, best_score = chunk, score
        return best


if __name__ == "__main__":
    files = {
        "auth.py": (
            "def login(username, password):\n"
            "    # checks the password hash against the stored user record\n"
            "    return verify_password(username, password)\n"
        ),
        "orders.py": (
            "def create_order(user_id, items):\n"
            "    # saves a new order and charges the user's saved payment method\n"
            "    return charge_and_save(user_id, items)\n"
        ),
    }

    index = ChunkIndex(files)
    answer = index.ask("how does the app charge a user for an order")
    print(f"best match: {answer['name']} in {answer['file']}")
    print(answer["text"])

# Output:
# best match: create_order in orders.py
# def create_order(user_id, items):
#     # saves a new order and charges the user's saved payment method
#     return charge_and_save(user_id, items)

```

The question shares words like charge user and order with the create_order chunk and nothing with login so it wins the ranking cleanly.

![A question is routed to either the RepoIndex symbol lookup for an exact answer or the ChunkIndex for a fuzzy function-level answer](images/build-your-own-repository-understanding-engine/1786050488476-9759615.png)

*One entry point two indexes underneath and a clear order of preference.*

### 6.1 Going further: weighting symbol matches over keyword matches

Treating every shared word equally undersells a question that names a real symbol. The version below gives a symbol match five times the weight of a plain keyword match.

```python
import re


class WeightedIndex:
    """Symbol name matches count more than plain keyword matches, so a
    question that names a function wins over one that just shares words."""

    SYMBOL_WEIGHT = 5
    KEYWORD_WEIGHT = 1

    def __init__(self, files):
        self.symbols = {}
        self.keywords = {}
        for filename, content in files.items():
            for line in content.splitlines():
                match = re.match(r"\s*(?:def|class)\s+(\w+)", line)
                if match:
                    self.symbols.setdefault(match.group(1).lower(), set()).add(filename)
            for word in re.findall(r"[a-zA-Z_]+", content.lower()):
                self.keywords.setdefault(word, set()).add(filename)

    def ask(self, question, top_k=1):
        words = re.findall(r"[a-zA-Z_]+", question.lower())
        scores = {}
        for word in words:
            for filename in self.symbols.get(word, ()):
                scores[filename] = scores.get(filename, 0) + self.SYMBOL_WEIGHT
            for filename in self.keywords.get(word, ()):
                scores[filename] = scores.get(filename, 0) + self.KEYWORD_WEIGHT
        ranked = sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
        return ranked[:top_k]


if __name__ == "__main__":
    files = {
        "auth.py": "def login(username, password):\n    return verify_password(username, password)\n",
        "notes.py": "# login attempts are logged here for the security team\nlog = []\n",
    }
    index = WeightedIndex(files)
    print(index.ask("login"))

# Output:
# [('auth.py', 6)]

```

The login function wins even though a comment elsewhere also mentions the word login because the symbol match carries far more weight than the keyword one.

### 6.2 Combining symbol and chunk lookup into one ask method

A real agent should not have to choose between the symbol index and the chunk index up front. The class below tries an exact symbol match first and only falls back to chunk search when that misses.

```python
import re


def split_into_chunks(filename, content):
    chunks = []
    lines = content.splitlines()
    name, buf = None, []

    def flush():
        if name is not None:
            chunks.append({"file": filename, "name": name, "text": "\n".join(buf)})

    for line in lines:
        match = re.match(r"(?:def|class)\s+(\w+)", line)
        if match:
            flush()
            name = match.group(1)
            buf = [line]
        elif name is not None:
            buf.append(line)
    flush()
    return chunks


class CodebaseAgent:
    """Combines an exact symbol index with function-level chunks: try the
    exact lookup first, and only fall back to fuzzy search if that misses."""

    def __init__(self, files):
        self.symbols = {}
        self.chunks = []
        for filename, content in files.items():
            for line in content.splitlines():
                match = re.match(r"\s*(?:def|class)\s+(\w+)", line)
                if match:
                    self.symbols[match.group(1)] = filename
            self.chunks.extend(split_into_chunks(filename, content))

    def ask(self, question):
        words = re.findall(r"[a-zA-Z_]+", question)
        for word in words:
            if word in self.symbols:
                return f"exact: {word} is defined in {self.symbols[word]}"
        query_words = set(w.lower() for w in words)
        best, best_score = None, 0
        for chunk in self.chunks:
            chunk_words = set(re.findall(r"[a-zA-Z_]+", chunk["text"].lower()))
            score = len(query_words & chunk_words)
            if score > best_score:
                best, best_score = chunk, score
        if best is None:
            return "no match found"
        return f"fuzzy: {best['name']} in {best['file']}"


if __name__ == "__main__":
    files = {
        "auth.py": "def login(username, password):\n    # checks the password hash against the stored user record\n    return verify_password(username, password)\n",
        "orders.py": "def create_order(user_id, items):\n    # charge the user and save the new order\n    return charge_and_save(user_id, items)\n",
    }
    agent = CodebaseAgent(files)
    print(agent.ask("login"))
    print(agent.ask("how does the app charge a user for an order"))

# Output:
# exact: login is defined in auth.py
# fuzzy: create_order in orders.py

```

This single ask method is close to what a small production tool looks like: one entry point two indexes underneath and a clear order of preference between them.

---

## 7. Testing Your Code

An index that returns a wrong answer silently is worse than one that visibly fails because a wrong file sends the reader in the wrong direction with full confidence.

Testing a repository understanding engine means checking both index types: exact symbol lookups against known definitions and ranked search results against a codebase where one file is clearly the right answer.

The tests below build a small RepoIndex and assert on both where_is and search using plain assert statements instead of a test framework so the checks run anywhere.

```python
import re


class RepoIndex:
    def __init__(self, files):
        self.symbols = {}
        self.keywords = {}
        for filename, content in files.items():
            for i, line in enumerate(content.splitlines(), start=1):
                match = re.match(r"\s*(?:def|class)\s+(\w+)", line)
                if match:
                    self.symbols[match.group(1)] = (filename, i)
                for word in re.findall(r"[a-zA-Z_]+", line):
                    self.keywords.setdefault(word.lower(), set()).add(filename)

    def where_is(self, name):
        return self.symbols.get(name)

    def search(self, query, top_k=2):
        words = re.findall(r"[a-zA-Z_]+", query.lower())
        scores = {}
        for word in words:
            for filename in self.keywords.get(word, ()):
                scores[filename] = scores.get(filename, 0) + 1
        return sorted(scores.items(), key=lambda kv: kv[1], reverse=True)[:top_k]


def test_where_is_finds_exact_symbol():
    files = {"auth.py": "def login(username, password):\n    pass\n"}
    index = RepoIndex(files)
    assert index.where_is("login") == ("auth.py", 1)


def test_where_is_returns_none_for_unknown_symbol():
    files = {"auth.py": "def login(username, password):\n    pass\n"}
    index = RepoIndex(files)
    assert index.where_is("logout") is None


def test_search_ranks_the_most_relevant_file_first():
    files = {
        "auth.py": "def login(username, password):\n    pass\n",
        "orders.py": "def create_order(user_id, items):\n    charge the user for the order\n",
    }
    index = RepoIndex(files)
    results = index.search("charge a user for an order")
    assert results[0][0] == "orders.py"


if __name__ == "__main__":
    test_where_is_finds_exact_symbol()
    test_where_is_returns_none_for_unknown_symbol()
    test_search_ranks_the_most_relevant_file_first()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| ctags / universal-ctags | A battle-tested symbol indexer that works across dozens of languages without writing a parser | Building a where-is-this-defined lookup quickly on day one |
| ripgrep | Extremely fast text search across a whole repository | Keyword search over large codebases where a full prebuilt index is overkill |
| tree-sitter | Fast incremental parsing for many languages used by real code intelligence tools | A symbol index that has to work correctly across more than one language |
| Sourcegraph | A hosted code search and navigation platform with cross-repository symbol lookup | Studying how index-then-search looks at real company scale |
| LlamaIndex code loaders | Ready-made file and directory loaders that chunk source code for embedding | Adding semantic search on top of a keyword index instead of building chunking from scratch |

---

## 9. Advantages and Limitations

| Approach | Strength | Limitation |
|---|---|---|
| Symbol index | Exact deterministic answers to where is X defined with no ranking needed | Only works when the question names a real symbol |
| Keyword index | Handles vague plain-English questions that do not name a symbol | Can rank an unrelated file highly if it happens to share common words |
| Function-level chunking | Points an answer at the exact code not a whole file | Needs a real parser to handle nested functions and classes correctly |
| The engine overall | No model calls needed cheap to build fast to query | Cannot answer conceptual questions that are not tied to specific code |

---

## 10. Best Practices

- Build the index once and reuse it instead of rescanning the whole codebase on every question.
- Index at the function level not just the file level so answers point at the exact piece of code that matters.
- Keep comments and docstrings in the keyword index since they often use the plain English words a question is actually phrased in.
- Re-index incrementally when files change using a content hash instead of rebuilding the whole index from scratch every time.
- Try an exact symbol match before falling back to keyword scoring since an exact match is always more trustworthy than a ranked guess.
- Store the index on disk between runs so restarting the agent does not mean rebuilding the whole codebase index again.

---

## 11. Common Mistakes and How to Avoid Them

Most mistakes in a repository understanding engine come from treating indexing as an afterthought instead of the core mechanism the whole system depends on.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Answering questions by re-reading every file each time | Slow and expensive and gets worse as the codebase grows | Build the index once then search it for every question |
| Indexing only whole files | A large file returns as the answer even when only one small function is relevant | Split files into function-level chunks before indexing |
| Ignoring comments and docstrings | Questions are usually phrased in plain English that lives in comments more than in variable names | Include comment and docstring text in the keyword index |

---

## 12. Real Company Usage

Sourcegraph GitHub code search and every AI coding assistant with repository-wide context are all running some version of this index-then-search pattern.

The difference at scale is mostly the parser and the ranking model. The core idea extract symbols once and search the index stays the same from a hundred files to a hundred million.

---

## 13. Hands-on Project: Build and Extend It

Build the RepoIndex class from section 6 first confirm your output matches what is shown above then extend it in one of the directions below.

- Swap the regex-based symbol extraction for the ast module so nested classes and decorated functions are indexed correctly.
- Add a rebuild method that only reindexes files whose content hash changed instead of scanning the whole codebase again.
- Combine the symbol index and the chunk index into one ask method that tries an exact match first then falls back to keyword search.
- Point the indexer at a real small project on disk instead of the in-memory files dictionary used here.
- Add a cross-reference index that records every place a symbol is called so who calls this becomes answerable too.
- Persist the index to a JSON file on disk and load it back on startup instead of rebuilding it every run.

![Four extension ideas branch out from the base RepoIndex: real parsing with ast incremental reindexing combined symbol and chunk lookup and indexing a real project on disk](images/build-your-own-repository-understanding-engine/1786050490028-256236245.png)

*Each extension builds directly on the RepoIndex from section 6.*

---

## 14. Production Tips and Debugging

The most common production bug in a system like this is a search that returns a confidently wrong file. The fix is not a better model it is better visibility into why a result scored the way it did.

Log the shared words behind every ranked result not just the final score. A ranking that looks wrong is usually explained in one glance once the shared words are visible.

Set a minimum score threshold before returning an answer at all. A search with zero shared words should say no match found not silently return whatever file happened to rank first.

```python
import re


def explain_search(query, filename, content):
    """Debug helper: shows exactly which words a query shares with a file,
    so a bad ranking is easy to explain instead of a mystery."""
    query_words = set(re.findall(r"[a-zA-Z_]+", query.lower()))
    file_words = set(re.findall(r"[a-zA-Z_]+", content.lower()))
    shared = query_words & file_words
    return {
        "file": filename,
        "shared_words": sorted(shared),
        "score": len(shared),
    }


if __name__ == "__main__":
    content = "def create_order(user_id, items):\n    # charge the user and save the new order\n    return charge_and_save(user_id, items)\n"
    result = explain_search("how does the app charge a user", "orders.py", content)
    print(result)

# Output:
# {'file': 'orders.py', 'shared_words': ['charge', 'the', 'user'], 'score': 3}

```

---

## 15. Performance at Scale

A dictionary-based index scales further than it looks. Building it is one pass over every file and after that every keyword lookup is a single dictionary access regardless of how many files there are.

The real cost at scale is rebuilding not querying. Rescanning ten thousand files on every save is the bottleneck that is exactly what the incremental hash-based reindexing from section 4 is built to avoid.

```python
import re
import time


def build_index(files):
    index = {}
    for filename, content in files.items():
        for word in set(re.findall(r"[a-zA-Z_]+", content.lower())):
            index.setdefault(word, set()).add(filename)
    return index


def linear_scan(files, word):
    return [f for f, content in files.items() if word in content.lower()]


def indexed_lookup(index, word):
    return index.get(word, set())


if __name__ == "__main__":
    # simulate a repo with 2000 small files
    files = {f"file_{i}.py": f"def handler_{i}(request):\n    return process_{i % 50}(request)\n" for i in range(2000)}

    start = time.perf_counter()
    for _ in range(20):
        linear_scan(files, "process_7")
    scan_time = time.perf_counter() - start

    index = build_index(files)
    start = time.perf_counter()
    for _ in range(20):
        indexed_lookup(index, "process_7")
    index_time = time.perf_counter() - start

    print(f"linear scan (20 queries): {scan_time:.4f}s")
    print(f"indexed lookup (20 queries): {index_time:.4f}s")
    print("indexed lookup is faster:", index_time < scan_time)

# Output:
# linear scan (20 queries): 0.0036s
# indexed lookup (20 queries): 0.0000s
# indexed lookup is faster: True

```

![A small repo can afford a full rescan every time but a large repo needs incremental reindexing of only the changed files plus sharding the index across workers for fast lookups at scale](images/build-your-own-repository-understanding-engine/1786050491766-608170133.png)

*Scaling up means reindexing less not searching harder.*

---

## 16. Frequently Asked Questions

Q: Why not just use embeddings and a vector database for this?

A: You can and larger systems often do. Keyword and symbol indexing is faster to build needs no model calls and answers exact where is X defined questions more precisely than similarity search alone.

Q: Does this handle questions across multiple files?

A: The version here returns the single best match. A real system usually returns the top few ranked results letting the agent read all of them if one is not enough.

Q: How is this different from grep?

A: Grep searches raw text on every run. This project searches a prebuilt index and understands the difference between a function definition and a comment mentioning the same word.

Q: What happens if two files score exactly the same?

A: The ranking keeps whichever order the sort happens to produce that is stable but arbitrary. A real system breaks ties with a secondary signal like how recently the file changed.

Q: Does the index need to be rebuilt from scratch after every commit?

A: No. The incremental approach in section 4 hashes each file and only reindexes the ones that actually changed so a single-file commit does a single file of work.

---

## 17. Quick Reference: Which Index Answers Which Question

The table below is a fast lookup for the two index types this project builds and when each one actually answers a question correctly.

| Question type | Index used | Example |
|---|---|---|
| Names a function or class directly | Symbol index | where is login defined |
| Describes behavior in plain English | Keyword index | how does the app charge a user |
| Needs the exact function not the whole file | Chunk index | how does create_order work |
| File changed since last index build | Content hash check | has auth.py changed since yesterday |

---

## 18. Self-Check: Test Your Understanding

1. Can you explain in one sentence why searching a prebuilt index is faster than rereading every file on every question?

2. What is the difference between a symbol index and a keyword index and which one answers where is X defined?

3. Why does function-level chunking give a better answer than returning the whole file a symbol lives in?

4. How does a content hash let an engine skip reindexing files that have not changed?

5. In the CodebaseAgent ask method why does the exact symbol check run before the fuzzy chunk search and not after?

---

## 19. Summary

A repository understanding engine is index once then search. Symbols answer exact questions keywords answer fuzzy ones and chunking keeps answers pointed at the right piece of code.

This project built both indexes by hand over a tiny codebase in plain Python with no external dependencies. Every result was verified by actually running the code not just described.

Production tools like Sourcegraph and tree-sitter based indexers scale the same idea to millions of files without changing the core mechanism just the parser and the storage layer underneath it.

The one habit worth keeping from this project is trying the exact match before the fuzzy one. That single ordering rule is most of what separates a good answer from a good guess.

