# Metadata Extraction

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/metadata-extraction

The previous lesson covered text normalization standardizing text into a consistent form. This lesson covers metadata extraction pulling useful structured details alongside the main text itself.

![A raw document with author date and source extracted alongside its content attaching structured metadata](../images/metadata-extraction/1785844618706-316891131.png)

*This is exactly what metadata extraction does: it pulls out structured details alongside the actual content.*

---

## 1. Introduction

### 1.1 What is it?

Metadata extraction pulls structured details like title author date source department and access level out of a document (or out of its file path and source system) and stores them as fields next to the main text.

The text is what gets embedded and searched by meaning. The metadata is what you filter sort and cite with. A chunk that says "Refunds take 5 working days" is only useful if you also know it came from the 2026 refund policy and which page it is on.

### 1.2 Why does it exist?

Similarity search alone cannot answer "only show the current version" or "only documents this employee is allowed to see". Old and new policies look almost identical to an embedding model. Metadata exists so those rules can be applied as exact filters before or alongside the vector search.

### 1.3 Why should you learn it?

Metadata is what makes filtered precise retrieval possible making it an essential companion to the text content itself throughout the rest of this category.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library catalog card lists not just a book's content summary but also its author publication date and shelf location making it far easier to find exactly what someone needs. Metadata gives a RAG system this same kind of useful structured context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their assistant to answer questions using only the most recent policy documents ignoring outdated ones. Metadata extraction solves this by capturing document dates letting the system filter to recent content specifically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without metadata a RAG system has no reliable way to filter or prioritize documents based on anything beyond their raw text content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Metadata | Structured details about a document separate from its main text |
| Provenance | Information about where a document came from and who created it |
| Schema | The agreed list of metadata fields with their names and types used for every source |
| Inherited metadata | Fields copied from a document onto every chunk made from it so each chunk can still be filtered and cited |
| Metadata filtering | Narrowing retrieval results based on metadata fields covered later in this category |

### 3.2 Fundamental principles

A source document produces both extracted metadata like title author date and source URL and extracted main text that becomes the normalized content.

![A source document producing extracted metadata like title author date and source URL alongside extracted main text becoming normalized content](../images/metadata-extraction/1785786041919-53553112.png)

*This dual extraction metadata alongside text is exactly what metadata extraction contributes to the ingestion pipeline.*

### 3.3 Important components

- Structural metadata like a document's title section or page number.
- Provenance metadata like its source author and creation date.
- Access metadata like permissions or sensitivity level covered in more depth later in this category.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify what metadata fields are available or inferable from a given document.
> - Extract these fields like title date and source alongside the main text.
> - Attach this metadata to the document as it moves through the rest of the ingestion pipeline.
> - Store both the text and its metadata together in the vector database covered in a later module.

### 4.2 Internal processing

Metadata generally falls into a few types: structural details like title section and page provenance details like source author and date and access details like permissions and sensitivity level.

![Metadata falling into structural details like title section and page provenance details like source author and date and access details like permissions and sensitivity level](../images/metadata-extraction/1785786044856-659916169.png)

*Recognizing these categories helps ensure a metadata extraction step captures the full range of genuinely useful details.*

Metadata comes from four places. The file format itself (PDF and Word files carry author and creation date properties). The source system (a database row id or a Confluence space). The path or URL (hr/policy/leave.md tells you department and type). And the text (a title line or an effective date). For fields that are hard to pattern match such as a topic label teams sometimes ask an LLM to fill a fixed schema but rule based extraction is cheaper and more predictable wherever it works.

### 4.3 Data flow

A document flows through metadata extraction alongside the main text extraction producing two related but distinct outputs that stay linked together through the rest of the pipeline.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Without metadata a query for a recent refund policy must search across all documents. With metadata the same query can filter to just the relevant year first then search within that narrower set.

![A query for refund policy from 2024 having to search all documents without metadata versus filtering to 2024 documents first with metadata](../images/metadata-extraction/1785786043421-656713288.png)

*This filtering power is exactly why metadata extraction pays off so directly in the metadata filtering techniques covered later in this category.*

### 5.2 Component interaction

- Metadata extraction runs alongside the text normalization covered in the previous lesson on the same source documents.
- The extracted metadata gets stored in the vector database covered in its own module later in this category.
- Metadata filtering covered later in this category is the retrieval technique that puts this extracted metadata to direct use.

### 5.3 Scalability considerations

Consistent well-structured metadata becomes even more valuable as a knowledge base grows large since filtering becomes essential for narrowing down relevant results efficiently.

### 5.4 Where it fits in production

Production RAG systems rely heavily on metadata to support filtered search access control and result prioritization.

---

## 6. Examples

### 6.1 Beginner example

Extracting a title and a last updated line from a Markdown document with regular expressions.

```python
import re

doc = """# Leave Policy 2026
Last updated: 12 March 2026

Employees get 24 days of paid leave every year."""

title = re.search(r"^# (.+)$", doc, re.M).group(1)
updated = re.search(r"Last updated: (.+)", doc).group(1)
print({"title": title, "last_updated": updated})
```

Output:

```text
{'title': 'Leave Policy 2026', 'last_updated': '12 March 2026'}
```

### 6.2 Intermediate example

Using metadata at query time. Without the filter all three chunks compete on similarity and the outdated 2023 policy may win. With a type and date filter only the current policy is left. Vector databases run this same kind of filter inside the index.

```python
from datetime import date

chunks = [
    {"text": "Refunds take 7 days.", "metadata": {"doc_type": "policy", "effective_date": "2023-04-01"}},
    {"text": "Refunds take 5 working days.", "metadata": {"doc_type": "policy", "effective_date": "2026-04-01"}},
    {"text": "How to raise a refund ticket.", "metadata": {"doc_type": "guide", "effective_date": "2026-02-10"}},
]

def filter_chunks(chunks, doc_type, newer_than):
    return [
        c for c in chunks
        if c["metadata"]["doc_type"] == doc_type
        and date.fromisoformat(c["metadata"]["effective_date"]) >= newer_than
    ]

for chunk in filter_chunks(chunks, "policy", date(2025, 1, 1)):
    print(chunk["text"])
```

Output:

```text
Refunds take 5 working days.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise knowledge assistants use metadata extensively to restrict retrieval results based on a user's department or access level preventing sensitive documents from surfacing to unauthorized users.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It infers department and document type from the path reads the title and effective date from the text converts the date to ISO format so range filters work and validates everything against a Pydantic schema.

```python
import re
from datetime import date, datetime
from pathlib import PurePosixPath
from typing import Literal

from pydantic import BaseModel, ValidationError

class DocMetadata(BaseModel):
    doc_id: str
    title: str
    source: str
    department: str
    doc_type: Literal["policy", "faq", "guide"]
    effective_date: date
    access_level: Literal["public", "internal", "restricted"]

def extract(path, raw_text):
    parts = PurePosixPath(path).parts
    title_match = re.search(r"^# (.+)$", raw_text, re.M)
    date_match = re.search(r"Effective from: (\d{1,2} \w+ \d{4})", raw_text)
    body = re.sub(r"^(# .+|Effective from: .+)\n?", "", raw_text, flags=re.M).strip()
    metadata = DocMetadata(
        doc_id=path,
        title=title_match.group(1) if title_match else PurePosixPath(path).stem,
        source="hr-drive",
        department=parts[0],
        doc_type=parts[1],
        effective_date=datetime.strptime(date_match.group(1), "%d %B %Y").date(),
        access_level="restricted" if "salary" in path else "internal",
    )
    return {"text": body, "metadata": metadata.model_dump(mode="json")}

doc = extract(
    "hr/policy/leave-policy.md",
    "# Leave Policy 2026\nEffective from: 1 April 2026\nEmployees get 24 days of paid leave every year.",
)
print(doc["text"])
print(doc["metadata"])

try:
    extract("hr/memo/old-note.md", "Effective from: 5 May 2019\nSome text")
except ValidationError as error:
    print("rejected:", error.errors()[0]["loc"], error.errors()[0]["type"])
```

Output:

```text
Employees get 24 days of paid leave every year.
{'doc_id': 'hr/policy/leave-policy.md', 'title': 'Leave Policy 2026', 'source': 'hr-drive', 'department': 'hr', 'doc_type': 'policy', 'effective_date': '2026-04-01', 'access_level': 'internal'}
rejected: ('doc_type',) literal_error
```

### 7.2 Code explanation

- The original version only copied keys that were already present in a dictionary so nothing was actually extracted and it silently filled missing values with Untitled and unknown.
- department and doc_type come from the folder path. title and effective_date come from the text. The date is parsed into a real date so a filter such as effective_date >= 2025-01-01 compares correctly.
- DocMetadata fixes the schema. Literal types limit doc_type and access_level to known values so a typo or a new folder name is rejected instead of quietly breaking filters later. The second call shows a memo folder being rejected.
- The title and date lines are removed from the body so they are not embedded twice.

### 7.3 Best coding practices

- Define one schema with fixed field names and types for every source and validate against it.
- Store dates in ISO format (or as numbers) so range filters work. A string like 1 April 2026 cannot be compared.
- Copy document metadata onto every chunk and add chunk level fields such as page number and section heading.
- Keep metadata and text tightly linked throughout the pipeline ensuring they never get separated accidentally.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex documents carry a metadata dictionary and their loaders fill fields such as source and page.
- LlamaIndex metadata extractors (TitleExtractor KeywordExtractor QuestionsAnsweredExtractor) that use an LLM to add fields.
- pypdf and python-docx for reading file level properties such as title author and creation date.
- Pydantic for defining and validating the metadata schema.

### 8.2 Frameworks

Most RAG frameworks treat metadata as a first-class part of a document object alongside its main text content.

### 8.3 Tools

Metadata schema validation tools help ensure consistent correctly structured metadata across an entire ingestion pipeline.

### 8.4 When to use each

Extract metadata whenever it will support useful filtering access control or context later in the retrieval process.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables precise filtered retrieval beyond plain text search alone.
- Supports access control and result prioritization based on document properties.

### 9.2 Drawbacks

- Not every source provides metadata reliably or consistently.
- Inconsistent metadata schemas across sources can complicate filtering later.

### 9.3 Trade-offs

Both the text embedding and its attached metadata fields get stored together in the vector database letting retrieval use both content and structured details together.

![A vector database storing both text chunk embeddings and attached metadata fields together](../images/metadata-extraction/1785786046300-524581257.png)

*This combined storage is exactly what enables the powerful metadata filtering techniques covered later in this category.*

### 9.4 Common mistakes

- Not extracting metadata consistently across different source types creating gaps in filtering ability.
- Losing the link between a document's text and its metadata somewhere in the pipeline.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defines a consistent metadata schema upfront applied uniformly across every data source in the ingestion pipeline.

### 10.2 Optimization techniques

Infer missing metadata fields where possible like using a file's folder structure to infer its category.

### 10.3 Performance recommendations

Regularly audit metadata completeness and consistency across the knowledge base fixing gaps that limit filtering effectiveness.

---

## 11. Real Company Usage

### 11.1 OpenAI

Files in an OpenAI vector store can carry key value attributes and the file search tool accepts filters on those attributes. This is metadata filtering applied by a hosted RAG service.

### 11.2 Amazon

Amazon Bedrock Knowledge Bases read metadata from a sidecar file named after each S3 document (for example policy.pdf.metadata.json) and let queries filter on those attributes.

### 11.3 Microsoft

Azure AI Search documents its security trimming pattern. Each indexed document stores the groups allowed to see it in a filterable field and every query adds a filter on the user group ids.

### 11.4 Vector databases

Pinecone Qdrant Weaviate and Chroma all store metadata (often called payload) next to each vector and support filters such as equals in a list and greater than or equal. Typed consistent fields are what make those filters work.

### 11.5 Production architecture

A typical production system validates metadata against a schema at ingestion copies it onto every chunk and stores it next to each embedding. At query time it adds filters for access level and recency before the similarity search runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small ingestion step that extracts and attaches consistent metadata to a set of sample documents.

### 12.2 Step-by-step implementation

1. Define a consistent metadata schema like title source and date.
2. Write a function extracting these fields from a set of sample documents.
3. Confirm every document ends up with complete consistently structured metadata.
4. Demonstrate filtering the documents based on one of these metadata fields.

### 12.3 Production-ready approach

A production-ready approach validates metadata completeness automatically flagging documents missing expected fields before they enter the knowledge base.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is inconsistent metadata field names across different sources breaking filtering that expects a uniform schema.

### 13.2 Debugging techniques

If metadata filtering returns unexpected results check whether the metadata schema is actually consistent across all ingested documents.

### 13.3 Monitoring

Monitor metadata completeness across the knowledge base watching for sources that are missing expected fields.

### 13.4 Logging

Log extracted metadata for each ingested document supporting easier auditing and debugging.

### 13.5 Security

Extract and enforce access related metadata carefully since it directly determines who can retrieve which documents. Take permissions from the source system (folder or space permissions) rather than guessing them and apply the access filter inside the retrieval query itself. Filtering after retrieval risks leaking restricted text into logs or into the prompt.

### 13.6 Cost optimization

Well-structured metadata enables efficient filtering reducing the amount of content that needs to be searched or processed for a given query.

---

## 14. Summary

### 14.1 Key takeaways

- Metadata extraction pulls structured details like title author and date alongside a document's main text.
- It enables powerful filtering and access control beyond plain text search.
- Metadata and text should stay tightly linked throughout the ingestion pipeline.

### 14.2 Important points to remember

- A consistent metadata schema across sources is essential for reliable filtering.
- Metadata gets stored alongside embeddings in the vector database covered in a later module.
- The next lesson covers deduplication removing repeated or near-identical content.

### 14.3 Quick revision

Metadata extraction pulls structured details like title author date and source alongside a document's main text enabling powerful filtering and access control later in the pipeline. The next lesson covers deduplication the process of removing repeated or near-identical content from a knowledge base.

