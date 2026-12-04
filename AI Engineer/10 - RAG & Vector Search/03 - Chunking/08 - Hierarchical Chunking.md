# Hierarchical Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hierarchical-chunking

The previous lesson covered parent-child chunking linking small chunks to bigger context using two levels. This lesson covers hierarchical chunking extending that same idea across multiple nested levels that mirror a document's real structure.

![A document broken into sections and sections broken into paragraphs forming a hierarchy](../images/hierarchical-chunking/1785844686800-976832505.png)

*This is exactly what hierarchical chunking does: it organizes chunks in levels from document down to paragraph.*

---

## 1. Introduction

### 1.1 What is it?

Hierarchical chunking organizes chunks into a tree with three or more nested levels such as document then chapter then section then paragraph. Every chunk knows its parent and its children. Search usually runs on the small leaf chunks and the system then climbs the tree to pull in as much surrounding context as the question needs.

### 1.2 Why does it exist?

Hierarchical chunking exists because many real documents have more than two levels of structure and preserving this full hierarchy helps retrieval navigate between broad and specific context flexibly.

### 1.3 Why should you learn it?

Hierarchical chunking is especially valuable for long deeply organized documents making it an important technique for handling complex real-world content.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A book's table of contents organizes content into chapters sections and paragraphs letting a reader navigate at whatever level of detail they need. Hierarchical chunking gives a RAG system this same flexible multi-level navigation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team working with lengthy deeply nested technical manuals finds that a simple two-level parent-child structure still is not flexible enough. Hierarchical chunking solves this by preserving the manual's full chapter section and paragraph structure.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without hierarchical chunking deeply structured documents lose much of their organizational richness once flattened into a simple single-level or two-level chunk structure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hierarchy | A multi-level structure like document chapter section and paragraph |
| Node | A single element within the hierarchy at any level |
| Leaf node | A node with no children. Usually the smallest chunk and the one that gets embedded |
| Breadcrumb | The path of titles from the root to a node such as Manual then Cards then Refunds |
| Level navigation | Moving up or down the hierarchy to find broader or more specific context |
| Auto merging | Replacing many matched leaves with their common parent when most of the parent's leaves match |

### 3.2 Fundamental principles

A document contains chapter 1 and chapter 2. Chapter 1 contains section 1.1 and section 1.2. Section 1.1 contains individual paragraphs forming a full multi-level tree structure.

![A document containing chapters chapters containing sections and sections containing paragraphs forming a multi-level tree](../images/hierarchical-chunking/1785787028167-472717338.png)

*This full tree structure is exactly what hierarchical chunking preserves unlike the flatter approaches covered earlier in this module.*

### 3.3 Important components

- Multiple hierarchy levels like document chapter section and paragraph. Headings in Markdown or HTML or PDF outlines usually supply them.
- Parent and child links stored on every node.
- A breadcrumb or heading path stored with each leaf. Adding it to the text that gets embedded helps search tell apart two paragraphs that look alike.
- A navigation rule that decides how far up the tree to climb. Fixed levels and auto merging are the two common rules.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a document's natural structural levels like chapters sections and paragraphs.
> - Split the document into nodes at each of these levels preserving their nested relationships.
> - Embed and index the most specific lowest-level nodes for precise search.
> - Allow retrieval to navigate up the hierarchy for broader context whenever needed.

### 4.2 Internal processing

When a query matches a paragraph the system can navigate up the hierarchy using the section for nearby context or the chapter for even broader context if that turns out to be needed.

![A query matching a paragraph navigating up the hierarchy to the section for nearby context and to the chapter for broader context if needed](../images/hierarchical-chunking/1785787029685-830408558.png)

*This flexible navigation is exactly the added capability hierarchical chunking provides beyond the simpler two-level parent-child approach.*

### 4.3 Data flow

A query flows into the lowest-level search index and matched nodes can flow upward through the hierarchy pulling in progressively broader context as needed.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Flat chunking uses one level and no real structure staying simple but losing the document's organization. Hierarchical chunking uses multiple levels and preserves structure adding complexity but reflecting the document's real organization.

![Flat chunking using one level with no structure being simple but losing organization and hierarchical chunking using multiple levels preserving structure being more complex but reflecting real organization](../images/hierarchical-chunking/1785787031318-995872417.png)

*This trade-off between simplicity and structural fidelity is exactly what distinguishes hierarchical chunking from the flatter strategies covered earlier in this module.*

### 5.2 Component interaction

- Hierarchical chunking generalizes the two-level parent-child chunking covered in the previous lesson.
- It uses the recursive and sentence chunking strategies covered earlier in this module to cut leaf nodes that are still too long.
- Contextual chunking in the next lesson adds a short description of where a chunk sits to the chunk text itself. A breadcrumb from the hierarchy is the simplest form of that context.

### 5.3 Scalability considerations

Maintaining a full hierarchy adds more structure and metadata overhead than a flat chunking approach though this cost is usually well justified for genuinely complex documents.

### 5.4 Where it fits in production

Production systems use hierarchical chunking specifically for long deeply structured content like technical manuals legal documents and books.

---

## 6. Examples

### 6.1 Beginner example

Represent a small payments manual as a nested dictionary and walk it to print every leaf with its breadcrumb.

```python
manual = {
    "title": "Payments Manual",
    "children": [
        {"title": "UPI", "children": [
            {"title": "Setup", "text": "Link your bank account and create a UPI PIN."},
            {"title": "Limits", "text": "Most banks allow Rs 1 lakh per day."},
        ]},
        {"title": "Cards", "children": [
            {"title": "Saving a card", "text": "Cards are saved as tokens."},
            {"title": "Refunds to cards", "text": "Refunds take 5 to 7 business days."},
        ]},
    ],
}

def walk(node, path=()):
    path = path + (node["title"],)
    if "text" in node:
        print(" > ".join(path), "|", node["text"])
    for child in node.get("children", []):
        walk(child, path)

walk(manual)

# Output:
# Payments Manual > UPI > Setup | Link your bank account and create a UPI PIN.
# Payments Manual > UPI > Limits | Most banks allow Rs 1 lakh per day.
# Payments Manual > Cards > Saving a card | Cards are saved as tokens.
# Payments Manual > Cards > Refunds to cards | Refunds take 5 to 7 business days.
```

Two leaves can look alike out of context. Limits under UPI and a Limits page under Cards would be confused if the chunk text did not carry the path.

### 6.2 Intermediate example

Auto merging is a smarter way to climb the tree. If most leaves of one section are retrieved the section itself is sent instead of the pieces. This is the rule LlamaIndex's AutoMergingRetriever uses with a default ratio of 0.5.

```python
sections = {
    "UPI": ["upi-setup", "upi-limits", "upi-failures"],
    "Cards": ["card-save", "card-refunds", "card-limits"],
}
section_text = {
    "UPI": "Full UPI section with setup and limits and failed payment steps.",
    "Cards": "Full Cards section with saving and refunds and limits.",
}

def auto_merge(hit_ids, threshold=0.5):
    merged, used = [], set()
    for section, leaf_ids in sections.items():
        hits = [leaf for leaf in leaf_ids if leaf in hit_ids]
        if len(hits) / len(leaf_ids) > threshold:
            merged.append(("section", section, section_text[section]))
            used.update(hits)
    for leaf in hit_ids:
        if leaf not in used:
            merged.append(("leaf", leaf, None))
    return merged

retrieved = ["upi-limits", "card-refunds", "upi-setup", "upi-failures"]
for kind, name, text in auto_merge(retrieved):
    print(kind, name, text or "")

# Output:
# section UPI Full UPI section with setup and limits and failed payment steps.
# leaf card-refunds 
```

Three of three UPI leaves were retrieved so they merged into the full UPI section. Only one of three Cards leaves matched so that leaf stays on its own.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank builds an assistant over a 600 page operations manual. The manual has parts and chapters and sections and numbered clauses. Each clause is a leaf and its breadcrumb such as Part 3 then KYC then Video KYC is added to the embedded text. A question about video KYC timings matches one clause. The assistant sends the whole Video KYC section to the model and shows the breadcrumb as the citation so staff can open the right page.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It parses Markdown headings into a tree and searches the leaf paragraphs with BM25 using their breadcrumb as extra text. Then it climbs from the matched leaf to its level 2 section and returns the whole section.

```python
import re
from rank_bm25 import BM25Okapi

MANUAL = """# Payments Manual
## UPI
### Setup
Link your bank account and create a UPI PIN in the app.
### Limits
UPI payments are limited to Rs 1 lakh per day for most banks.
## Cards
### Saving a card
Cards are saved as tokens so the full card number is never stored.
### Refunds to cards
Card refunds reach the card in 5 to 7 business days."""

def build_tree(markdown):
    nodes = {"root": {"id": "root", "title": "root", "level": 0, "parent": None, "children": [], "text": ""}}
    stack = ["root"]
    for line in markdown.splitlines():
        heading = re.match(r"(#+)\s+(.*)", line)
        if heading:
            level = len(heading.group(1))
            while nodes[stack[-1]]["level"] >= level:
                stack.pop()
            node_id = f"h{len(nodes)}"
            nodes[node_id] = {"id": node_id, "title": heading.group(2), "level": level,
                              "parent": stack[-1], "children": [], "text": ""}
            nodes[stack[-1]]["children"].append(node_id)
            stack.append(node_id)
        elif line.strip():
            node_id = f"p{len(nodes)}"
            nodes[node_id] = {"id": node_id, "title": None, "level": 99, "parent": stack[-1],
                              "children": [], "text": line.strip()}
            nodes[stack[-1]]["children"].append(node_id)
    return nodes

def breadcrumb(nodes, node_id):
    path = []
    while nodes[node_id]["parent"]:
        node_id = nodes[node_id]["parent"]
        if nodes[node_id]["title"] != "root":
            path.append(nodes[node_id]["title"])
    return " > ".join(reversed(path))

def full_text(nodes, node_id):
    node = nodes[node_id]
    parts = [node["text"]] if node["text"] else []
    for child in node["children"]:
        parts.append(full_text(nodes, child))
    return " ".join(p for p in parts if p)

def ancestor(nodes, node_id, level):
    while nodes[node_id]["level"] > level and nodes[node_id]["parent"]:
        node_id = nodes[node_id]["parent"]
    return node_id

def search(nodes, query, context_level=2):
    leaves = [n for n in nodes.values() if n["level"] == 99]
    tok = lambda s: re.findall(r"[a-z0-9]+", s.lower())
    bm25 = BM25Okapi([tok(breadcrumb(nodes, n["id"]) + " " + n["text"]) for n in leaves])
    scores = bm25.get_scores(tok(query))
    best = leaves[max(range(len(leaves)), key=lambda i: scores[i])]
    section = ancestor(nodes, best["id"], context_level)
    return best, section

nodes = build_tree(MANUAL)
leaf, section = search(nodes, "how long do card refunds take")
print("matched :", leaf["text"])
print("path    :", breadcrumb(nodes, leaf["id"]))
print("context :", nodes[section]["title"], "->", full_text(nodes, section))

# Output:
# matched : Card refunds reach the card in 5 to 7 business days.
# path    : Payments Manual > Cards > Refunds to cards
# context : Cards -> Cards are saved as tokens so the full card number is never stored. Card refunds reach the card in 5 to 7 business days.
```

### 7.2 Code explanation

- build_tree keeps a stack of open headings. A new heading pops every heading at the same or deeper level so it attaches to the right parent.
- Paragraph lines become leaf nodes with level 99 under the heading that is currently open.
- breadcrumb walks parent links up to the root and returns the heading path.
- search indexes only leaves but adds the breadcrumb to each leaf's text. That is why the query about card refunds finds the leaf under Cards.
- ancestor climbs until it reaches the requested level. full_text then gathers every leaf under that node so the model sees the whole Cards section.

### 7.3 Best coding practices

- Design the hierarchy to genuinely mirror the document's real natural structure.
- Index the most specific lowest-level nodes for search while keeping higher-level nodes available for broader context.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex HierarchicalNodeParser which splits text at several chunk sizes (default 2048 then 512 then 128 tokens) and links them. AutoMergingRetriever then merges matched leaves into parents.
- LangChain MarkdownHeaderTextSplitter and HTMLHeaderTextSplitter which split on headings and store the heading path as metadata on every chunk.
- Unstructured and Docling which parse PDFs and Word files into elements with titles and parent links so you can rebuild the hierarchy.
- RAPTOR from Stanford researchers which builds a tree by clustering chunks and summarising each cluster then searches across all levels of the tree.

### 8.2 Frameworks

More advanced RAG frameworks increasingly support full hierarchical chunk structures not just simple two-level parent-child patterns.

### 8.3 Tools

Document structure analysis tools help automatically detect a document's natural chapter and section boundaries.

### 8.4 When to use each

Use hierarchical chunking for long deeply structured documents and simpler chunking strategies for shorter flatter content.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Preserves a document's full natural organizational structure.
- Enables flexible navigation between specific and broad context as needed.

### 9.2 Drawbacks

- More complex to implement and maintain than flat or two-level chunking.
- Requires documents to actually have a meaningful detectable hierarchy to benefit from.

### 9.3 Trade-offs

Simple short documents work fine with flat chunking alone while long deeply structured documents genuinely benefit from the added complexity of hierarchical chunking.

![Simple short documents being fine with flat chunking and long deeply structured documents benefiting from hierarchical chunking](../images/hierarchical-chunking/1785787032967-679007832.png)

*This fit between document type and chunking approach is exactly what should guide whether hierarchical chunking is worth its added complexity.*

### 9.4 Common mistakes

- Applying hierarchical chunking to simple flat documents that do not actually need it.
- Building an inaccurate hierarchy that does not genuinely reflect the document's real structure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves hierarchical chunking for genuinely long deeply structured documents where the added complexity pays off.

### 10.2 Optimization techniques

Automatically detect structural markers like headers to build an accurate hierarchy rather than defining it manually.

### 10.3 Performance recommendations

Test retrieval quality with and without hierarchical navigation to confirm the added complexity genuinely improves results.

---

## 11. Real Company Usage

### 11.1 LlamaIndex

LlamaIndex documents auto merging retrieval built on HierarchicalNodeParser as one of its standard advanced retrieval patterns.

### 11.2 LangChain

LangChain's header based splitters attach Header 1 and Header 2 style metadata to every chunk which keeps the document hierarchy available at retrieval time.

### 11.3 Stanford

The RAPTOR paper published at ICLR 2024 showed that searching a tree of summaries built from the leaves improved question answering on long documents compared to flat retrieval.

### 11.4 Amazon

Amazon Bedrock Knowledge Bases call their two level parent and child option hierarchical chunking. It is the simplest version of this idea.

### 11.5 Production architecture

A typical production system parses headings into a tree and embeds only leaves with their breadcrumbs. It stores higher levels as plain text and climbs or merges at query time within a token budget.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small hierarchical chunk structure for a document with chapters sections and paragraphs then navigate between levels.

### 12.2 Step-by-step implementation

1. Create a simple document with two chapters each containing a couple of sections.
2. Represent this structure as a hierarchical tree in code.
3. Search the lowest-level nodes for a query match.
4. Navigate up the hierarchy from the matched node to retrieve broader context.

### 12.3 Production-ready approach

A production-ready approach automatically detects a document's structural markers to build an accurate hierarchy rather than relying on manual definition.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is building an inaccurate hierarchy that does not match the document's actual structure leading to confusing navigation.

### 13.2 Debugging techniques

If hierarchical navigation returns unexpected context verify the hierarchy accurately reflects the source document's real organization.

### 13.3 Monitoring

Monitor how often retrieval actually uses hierarchical navigation confirming the added complexity is providing real value.

### 13.4 Logging

Log the full navigation path taken for each retrieval from the matched node up through any higher levels accessed.

### 13.5 Security

Ensure access control metadata propagates correctly across all levels of the hierarchy not just the lowest most specific level.

### 13.6 Cost optimization

Index only the lowest most specific level for search storing higher levels as plain text to avoid unnecessary embedding costs.

---

## 14. Summary

### 14.1 Key takeaways

- Hierarchical chunking organizes chunks across multiple nested levels mirroring a document's structure.
- It generalizes the two-level parent-child chunking covered in the previous lesson.
- It is especially valuable for long deeply structured documents.

### 14.2 Important points to remember

- Only the most specific level typically needs to be embedded and indexed for search.
- An inaccurate hierarchy can lead to confusing or unhelpful navigation.
- The next lesson covers contextual chunking adding explanatory context directly into each chunk.

### 14.3 Quick revision

Hierarchical chunking organizes chunks across multiple nested levels like chapters sections and paragraphs mirroring a document's real structure and allowing flexible navigation between specific and broad context. The next lesson covers contextual chunking that enriches individual chunks by adding explanatory context directly into them.

