# Code Assistant

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/code-assistant

The previous lesson covered customer support bots designing a system for automated customer help. This lesson covers code assistants applying RAG specifically to the unique challenges of programming help.

![A codebase with RAG retrieving relevant code for a question helping explain or suggest changes](../images/code-assistant/1785845552683-20189571.png)

*This is exactly what a code assistant does: it uses RAG over a codebase to answer questions and help with changes.*

---

## 1. Introduction

### 1.1 What is it?

A code assistant is a RAG system that helps developers by finding relevant code in a repository explaining what it does and answering questions grounded in that actual code. Typical questions are where do we create refunds what calls this function and how is retry logic done in this service.

### 1.2 Why does it exist?

A code assistant exists because large codebases are hard to fully hold in mind and developers benefit from a tool that can quickly find and explain relevant code.

### 1.3 Why should you learn it?

Code is not prose. It has strict structure exact identifiers and cross-file references. Code assistants therefore adapt chunking and retrieval from earlier modules: split by functions and classes match identifiers exactly and often let an agent search the repository with tools. These choices come up in every design discussion about AI coding tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a senior developer who knows the codebase well where a specific function is defined or how a particular module works saves significant time compared to searching manually. A code assistant gives every developer this same knowledgeable helper.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer new to a large codebase struggles to find where specific functionality lives or how existing code is meant to be used. A code assistant solves this by retrieving and explaining relevant code directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a code assistant developers spend significant time manually searching and reading through large codebases to understand functionality that a well-designed RAG tool could surface instantly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Code assistant | A RAG system helping developers by retrieving and explaining relevant code |
| Code-aware chunking | Splitting code by function or class boundaries rather than fixed size |
| Code-aware embedding | An embedding model trained specifically to understand source code |
| Abstract syntax tree (AST) | The parsed tree structure of source code that exposes functions classes and their line numbers |
| tree-sitter | A parser library that builds syntax trees for many programming languages |
| Agentic code search | Letting the model call search tools such as grep or file read on demand instead of relying only on a pre-built index |

### 3.2 Fundamental principles

A codebase gets chunked by function or class not fixed size embedded with a code-aware model producing a searchable code index.

![A codebase chunked by function or class not fixed size embedded with code-aware model producing searchable code index](../images/code-assistant/1785798766360-59495489.png)

*This code-specific chunking directly adapts the chunking techniques covered in an earlier module respecting the natural structure of source code rather than arbitrary size limits.*

### 3.3 Important components

- Code-aware chunking respecting function and class boundaries rather than fixed-size splits.
- A code-aware embedding model understanding programming language syntax and semantics.
- Tool calling covered in an earlier module potentially letting the assistant run tests or linters directly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Chunk the codebase respecting function and class boundaries.
> - Embed these chunks using a code-aware embedding model.
> - Retrieve relevant code for a developer's question.
> - Generate an explanation or answer grounded in this retrieved actual code.

### 4.2 Internal processing

Code assistant query types include finding where a function is defined explaining what a piece of code does and finding usage examples across the codebase. They need different retrieval. Exact lookups such as where is create_refund defined are best served by keyword search ripgrep or a language server. Conceptual questions such as how do we handle retries benefit from embeddings. Good assistants combine both.

![Code assistant query types including find where a function is defined explain what a piece of code does and find usage examples across the codebase](../images/code-assistant/1785798767842-800121861.png)

*Handling this range of query types well is exactly what distinguishes a genuinely useful code assistant from a generic document search tool.*

### 4.3 Data flow

A code assistant agent can use a search tool covered in an earlier module and a run tests or linter tool both extending its capability beyond pure retrieval.

![A code assistant agent using search tool covered in earlier module and run tests or linter tool](../images/code-assistant/1785798769361-586534063.png)

*This tool use directly applies the tool calling and agentic RAG concepts covered in an earlier module letting the assistant take useful actions beyond just answering questions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An entire large codebase cannot fit fully in a context window while retrieved relevant functions only fit efficiently and keep the assistant focused.

![Entire large codebase not fitting in context window and retrieved relevant functions only fitting efficiently and staying focused](../images/code-assistant/1785798770844-644711494.png)

*This retrieval-based focusing is exactly why RAG rather than simply pasting an entire codebase into a prompt is the right approach for genuinely large software projects.*

### 5.2 Component interaction

- A code assistant adapts chunking covered in an earlier module specifically for code structure.
- It can use tool calling covered in an earlier module to run tests or linters as part of its assistance.
- Research assistants covered in the next lesson apply similar retrieval-based principles to deep investigative questions instead.

### 5.3 Scalability considerations

A code assistant needs incremental indexing covered in an earlier module because a busy repository changes many times a day. Hash every file and re-chunk and re-embed only files whose hash changed. A Merkle tree of hashes lets the system find changed files quickly even in a large monorepo.

### 5.4 Where it fits in production

Code assistants fit well into development teams working with large complex codebases where finding and understanding existing code is a genuine time sink.

---

## 6. Examples

### 6.1 Beginner example

Code search fails if identifiers are treated as single words. createRefund create_refund and a question about refunds should all match. Splitting camelCase and snake_case into parts fixes this.

```python
import re

def code_tokens(text):
    text = re.sub(r"([a-z])([A-Z])", r"\1 \2", text)
    return [t.lower() for t in re.findall(r"[A-Za-z0-9]+", text.replace("_", " "))]

print(code_tokens("def createRefund(paymentId):"))
print(code_tokens("def create_refund(payment_id):"))
print(code_tokens("how do we refund a payment"))
```

```text
['def', 'create', 'refund', 'payment', 'id']
['def', 'create', 'refund', 'payment', 'id']
['how', 'do', 'we', 'refund', 'a', 'payment']
```

Both naming styles produce the same tokens and the plain English question now shares refund and payment with the code.

### 6.2 Intermediate example

Retrieval alone cannot tell whether a suggested change works. Give the assistant a tool that runs the tests and returns a short result. Below is the function and its tool definition in the OpenAI Responses API format. It needs pytest installed in the project and is meant to be called by the model through tool calling.

```python
import subprocess
import sys

def run_tests(test_path, timeout_s=120):
    result = subprocess.run(
        [sys.executable, "-m", "pytest", "-q", test_path],
        capture_output=True,
        text=True,
        timeout=timeout_s,
    )
    tail = "\n".join(result.stdout.strip().splitlines()[-5:])
    return {"passed": result.returncode == 0, "summary": tail}

RUN_TESTS_TOOL = {
    "type": "function",
    "name": "run_tests",
    "description": "Run the pytest suite at a path and return pass or fail with the last lines of output",
    "parameters": {
        "type": "object",
        "properties": {"test_path": {"type": "string"}},
        "required": ["test_path"],
    },
}
```

The timeout stops a hanging test from blocking the assistant and returning only the last lines keeps the tool output small enough for the context window. Run such tools inside a sandbox or container because the model is executing code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Modern development tools such as GitHub Copilot Cursor and Amazon Q Developer integrate codebase-aware assistants directly into the editor. They retrieve relevant files and symbols for each question and some can also run commands or tests before proposing a change.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It chunks Python source with the ast module into top-level functions and class methods keeps file path and line numbers for citations and retrieves with BM25 over split identifiers.

```python
import ast
import re
from rank_bm25 import BM25Okapi

SOURCE = '''
import requests

class PaymentClient:
    def __init__(self, api_key):
        self.api_key = api_key

    def create_refund(self, payment_id, amount):
        """Refund part or all of a captured payment."""
        return requests.post(f"/payments/{payment_id}/refund", json={"amount": amount})

async def fetch_invoice(invoice_id):
    """Download an invoice PDF by id."""
    return invoice_id

def retry_with_backoff(fn, attempts=3):
    for i in range(attempts):
        try:
            return fn()
        except Exception:
            if i == attempts - 1:
                raise
'''

def chunk_python(source, path):
    tree = ast.parse(source)
    chunks = []
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            chunks.append((node.name, node))
        elif isinstance(node, ast.ClassDef):
            for item in node.body:
                if isinstance(item, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    chunks.append((f"{node.name}.{item.name}", item))
    return [
        {"name": name, "path": path, "lines": (n.lineno, n.end_lineno), "code": ast.get_source_segment(source, n)}
        for name, n in chunks
    ]

def code_tokens(text):
    text = re.sub(r"([a-z])([A-Z])", r"\1 \2", text)
    return [t.lower() for t in re.findall(r"[A-Za-z0-9]+", text.replace("_", " "))]

chunks = chunk_python(SOURCE, "billing/payments.py")
bm25 = BM25Okapi([code_tokens(c["name"] + " " + c["code"]) for c in chunks])

def find_code(question, top_k=1):
    scores = bm25.get_scores(code_tokens(question))
    best = sorted(range(len(chunks)), key=lambda i: -scores[i])[:top_k]
    return [(chunks[i]["name"], chunks[i]["path"], chunks[i]["lines"]) for i in best]

print([c["name"] for c in chunks])
print(find_code("where do we refund a payment"))
print(find_code("retry logic with backoff"))
```

```text
['PaymentClient.__init__', 'PaymentClient.create_refund', 'fetch_invoice', 'retry_with_backoff']
[('PaymentClient.create_refund', 'billing/payments.py', (8, 10))]
[('retry_with_backoff', 'billing/payments.py', (16, 22))]
```

### 7.2 Code explanation

- chunk_python walks only the top level of the module and the bodies of classes. Using ast.walk on every FunctionDef would also emit nested helper functions as separate chunks and lose the class name of methods.
- AsyncFunctionDef is included so async functions such as fetch_invoice are not silently skipped.
- Each chunk keeps its qualified name file path and start and end line so the answer can cite billing/payments.py lines 8 to 10.
- code_tokens splits snake_case and camelCase so the question about refunding a payment matches create_refund.

### 7.3 Best coding practices

- Chunk by natural code structure function or class boundaries rather than arbitrary fixed-size splits.
- Use a code-aware embedding model where possible better capturing programming semantics than a generic text model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tree-sitter for parsing code structure across many programming languages and Python's built-in ast module for Python only.
- Code embedding models such as Voyage AI's voyage-code models and Jina AI's code embeddings.
- ripgrep and language servers for fast exact symbol and reference lookup.
- LangChain and LlamaIndex code splitters that chunk by language syntax.

### 8.2 Frameworks

Modern AI-powered coding tools build extensively on RAG principles for codebase-aware assistance.

### 8.3 Tools

Static analysis and linting tools can be integrated as additional capabilities for a more thorough code assistant.

### 8.4 When to use each

Build a code assistant for development teams working with large complex codebases needing fast accurate code discovery and explanation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly speeds up finding and understanding relevant code in large codebases.
- Can extend beyond pure retrieval into useful actions like running tests using tool calling covered in an earlier module.

### 9.2 Drawbacks

- Requires code-specific chunking and embedding for best results adding some implementation complexity.
- Codebases change frequently requiring reliable incremental indexing to stay current.

### 9.3 Trade-offs

Code assistants trade some added implementation complexity for significantly improved developer productivity on large complex codebases.

### 9.4 Common mistakes

- Using generic fixed-size text chunking instead of code-aware chunking breaking functions apart awkwardly.
- Not keeping the code index current as the codebase changes through ongoing development.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses code-aware chunking respecting function and class boundaries paired with a code-specific embedding model.

### 10.2 Optimization techniques

Use incremental indexing covered in an earlier module to keep the code index current with frequent development changes.

### 10.3 Performance recommendations

Combine retrieval with tool calling covered in an earlier module for a more capable assistant that can verify its suggestions.

---

## 11. Real Company Usage

### 11.1 GitHub Copilot

GitHub Copilot Chat can use an index of the repository so answers draw on relevant code from the whole codebase and not only the files open in the editor.

### 11.2 Cursor

Cursor's documentation describes its codebase indexing: files are split into chunks and embedded and a Merkle tree of file hashes is used so that only changed files are re-indexed.

### 11.3 Aider

The open source tool Aider builds a repository map with tree-sitter. It lists important classes and function signatures and ranks them with a graph algorithm so the most relevant ones fit in the prompt.

### 11.4 Meta CodeCompose

Meta described CodeCompose its internal AI code authoring tool in a 2023 paper about deploying it to thousands of its own developers.

### 11.5 Amazon Q Developer

Amazon Q Developer the successor to CodeWhisperer can index a local workspace so its chat answers questions about the project's own code.

### 11.6 Anthropic Claude Code

Claude Code takes a different route. Instead of a pre-built embedding index it searches the repository on demand with tools such as grep glob and file reads. This avoids stale indexes at the cost of more tool calls per question.

### 11.7 Production architecture

A typical production code assistant combines code-aware chunking keyword and embedding retrieval agentic search tools and sandboxed test execution into one developer productivity tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a code assistant with function-level chunking and test it on a small real codebase.

### 12.2 Step-by-step implementation

1. Implement function-level chunking for a small Python codebase.
2. Embed and index these code chunks.
3. Build a query interface answering questions about specific functions.
4. Test with questions like where is a function defined and what does it do.

### 12.3 Production-ready approach

A production-ready approach uses code-aware embeddings incremental indexing for frequent changes and integrates tool calling for verification.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is chunking code with fixed-size splits cutting functions apart awkwardly and hurting retrieval quality.

### 13.2 Debugging techniques

If retrieved code looks incomplete or fragmented verify the chunking strategy respects actual function and class boundaries.

### 13.3 Monitoring

Monitor index freshness relative to the actual codebase catching cases where recent changes are not yet reflected.

### 13.4 Logging

Log developer queries and retrieved code helping identify gaps in coverage or chunking quality.

### 13.5 Security

Ensure code assistant access respects the same repository permissions developers already have never exposing restricted code.

### 13.6 Cost optimization

Use incremental indexing covered in an earlier module to avoid the cost of fully reprocessing the entire codebase on every change.

---

## 14. Summary

### 14.1 Key takeaways

- A code assistant retrieves and explains relevant code grounded in an actual codebase.
- Code-aware chunking respecting function and class boundaries is essential for good retrieval quality.
- Tool calling can extend the assistant beyond retrieval into useful actions like running tests.

### 14.2 Important points to remember

- Chunk code by natural structure not fixed size.
- Keep the code index current with incremental indexing as the codebase changes.
- The next lesson covers research assistants designing a system for deep investigative questions.

### 14.3 Quick revision

A code assistant retrieves and explains relevant code using code-aware chunking that respects function and class boundaries for high-quality retrieval. The next lesson covers research assistants exploring how to design a system for deep investigative questions requiring more extensive reasoning.

