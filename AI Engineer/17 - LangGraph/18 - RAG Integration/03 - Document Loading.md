# Document Loading

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/document-loading

Retriever Node assumed documents were already indexed as clean text. Document loading is the step before that. Real content rarely starts as plain text. It lives in PDFs and web pages and Word files and Markdown wikis that must be read and turned into text first.

LangChain provides document loaders for common formats. Each loader handles the extraction details of one source type and returns the same output shape. So your graph does not need custom parsing code for every format.

![Raw files PDFs and web pages document loaders clean structured text ready to index](../images/document-loading/1786089845771-893416585.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a documentation search first read PDF files as raw bytes and passed them to the embedding model. The embeddings were built from binary data and compression markers rather than words. Retrieval returned random pages. Switching to a proper PDF loader that extracts the text fixed retrieval straight away.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real content lives in many formats. Embedding models expect readable text. A raw file or HTML full of menus and scripts produces meaningless or noisy embeddings. Every later step from chunking to answering then works on bad input.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Document loaders extract clean readable text and useful metadata from real sources. That is the first step before any content can be embedded or retrieved.

---

## 2. Core Concepts

### 2.1 A loader per source type

LangChain has a loader class per source type. TextLoader reads plain text files. PyPDFLoader reads PDFs using the pypdf package. WebBaseLoader fetches a web page and parses it with BeautifulSoup. DirectoryLoader walks a folder and applies a loader to each matching file. Each loader needs its own extra package such as pypdf or beautifulsoup4.

### 2.2 Loaders produce Document objects

Every loader returns Document objects from langchain_core.documents. page_content holds the extracted text. metadata is a dict with source information. TextLoader sets source to the file path. PyPDFLoader returns one Document per page by default. Its metadata includes source and total_pages and page and page_label. Note that page is zero based so the first page is 0. page_label is the number printed on the page such as "iv" or "12".

### 2.3 Metadata matters for later citation

The metadata a loader keeps becomes the basis for Citation Generation later in this module. A RAG system can then tell a user exactly which file and page an answer came from. Add your own metadata at load time too such as department or document date. It is much harder to add later.

### 2.4 Loading is the first step not the last

Loaded documents are rarely ready to index directly. They usually need cleaning and then chunking into smaller pieces before embedding. The Chunking topic later in this module covers that.

### 2.5 Loading large collections

load() reads everything into memory and returns a list. lazy_load() returns an iterator that yields one Document at a time. Use lazy_load() for large folders so memory stays flat and you can clean and index documents as they stream in.

### 2.6 Where the loaders live today

Most classic loaders live in the langchain_community package. Recent releases of langchain-community print a DeprecationWarning on import saying the package is being sunset and pointing to standalone integration packages. The loaders in this lesson still work. For a new project check the LangChain integrations docs for a dedicated package for your source type such as langchain-unstructured for many file formats.

| Source Type | LangChain Loader | Extra Package | One Document Per |
|---|---|---|---|
| Plain text and Markdown files | TextLoader | None | File |
| PDF files | PyPDFLoader | pypdf | Page by default |
| Web pages | WebBaseLoader | beautifulsoup4 | URL |
| A folder of files | DirectoryLoader with loader_cls | Depends on loader_cls | File (or page for PDFs) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow loading documents**
> 
> - Identify the source format such as PDF or web page or plain text.
> - Choose the matching loader and install its extra package.
> - Call load() for a few files or lazy_load() for many.
> - Check the text. Drop empty documents and clean whitespace.
> - Add any metadata you will need later and pass the documents on to chunking.

![Different sources a PDF loader a web page loader a plain text loader](../images/document-loading/1786089847938-40335077.png)

---

## 4. Architecture & System Design

### 4.1 Loading as the RAG pipeline's starting point

Document loading is the first stage of the RAG pipeline in this module. Its output flows into chunking and then embedding and indexing. Retrieval and answering come after that. Loading usually runs offline as an ingestion job and not on every user question. When the sources change you rerun it for the changed files only.

---

## 5. Examples

### 5.1 A simple example

Loading a plain text file and inspecting the Document. The script first writes the file so it runs anywhere.

```python
from pathlib import Path
from langchain_community.document_loaders import TextLoader

Path("company_policy.txt").write_text(
    "Leave policy\nEmployees get 20 days of paid leave per year.\nUnused leave up to 10 days carries over.\n",
    encoding="utf-8",
)

loader = TextLoader("company_policy.txt", encoding="utf-8")
documents = loader.load()

print("Number of documents:", len(documents))
print("Content preview:", repr(documents[0].page_content[:60]))
print("Metadata:", documents[0].metadata)

```

Output:

```text
Number of documents: 1
Content preview: 'Leave policy\nEmployees get 20 days of paid leave per year.\nU'
Metadata: {'source': 'company_policy.txt'}
```

With langchain-community 0.4 you will also see the DeprecationWarning described in section 2.6 printed before this output. It does not stop the loader from working.

### 5.2 A slightly bigger example

Loading a PDF page by page and checking for pages with no text. Install pypdf first with pip install pypdf and use any PDF you have in place of annual_report.pdf.

```python
from langchain_community.document_loaders import PyPDFLoader

loader = PyPDFLoader("annual_report.pdf")
pages = loader.load()

print("Pages loaded:", len(pages))
first = pages[0]
print("Page index:", first.metadata["page"], "| printed label:", first.metadata.get("page_label"))
print("Source:", first.metadata["source"])
print("Text preview:", first.page_content[:200])

empty = [p.metadata["page"] for p in pages if not p.page_content.strip()]
if empty:
    print("Pages with no text layer (probably scanned, need OCR):", empty)

```

For a ten page report this prints Pages loaded: 10 and Page index: 0 for the first page. A scanned PDF has images of text and no text layer. Its pages come back with empty page_content. Those pages need OCR through a tool such as Tesseract or a loader that runs OCR before they can be indexed.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A legal research tool loads thousands of judgment PDFs page by page with PyPDFLoader. It stores the file name and the page_label in metadata for every page. When the RAG system answers it can cite the exact printed page of the judgment that lawyers would quote and not just the document title.

---

## 6. Code Implementation

The same TextLoader call in its simplest form. It assumes company_policy.txt already exists next to the script. The example in section 5.1 creates it.

```python
from langchain_community.document_loaders import TextLoader

loader = TextLoader("company_policy.txt", encoding="utf-8")
documents = loader.load()

print("Number of documents:", len(documents))
print("Content preview:", documents[0].page_content[:100])
print("Metadata:", documents[0].metadata)

```

Passing encoding="utf-8" avoids errors on Windows where the default encoding is often not UTF-8. Files with Hindi or other non English text need this most. TextLoader also accepts autodetect_encoding=True for files of unknown encoding.

---

## 7. Libraries & Ecosystem

- langchain_community.document_loaders for TextLoader and PyPDFLoader and WebBaseLoader and DirectoryLoader.
- pypdf for PDF text extraction and beautifulsoup4 for HTML parsing.
- langchain-unstructured and other standalone integration packages for many formats including Word and PowerPoint and scanned documents.
- The Document class from langchain_core.documents which is the common output of every loader.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles the format specific work of extracting text correctly.
- Keeps metadata such as source and page that later steps need for citations.
- Every loader returns the same Document shape so later steps do not care about the source format.

### 8.2 Limitations

- Extraction quality varies. Tables and multi column layouts in PDFs often come out jumbled.
- Scanned PDFs have no text layer and need OCR.
- Web pages bring menus and footers along with the content and may need cleaning.
- Loaded documents still need chunking before embedding.

### 8.3 Alternatives to consider

Once documents are loaded the next topic Embeddings covers the models that turn text into vectors. Chunking comes right after it and covers splitting loaded documents into pieces of the right size before they are embedded.

---

## 9. Best Practices

- Use the loader that matches the source format. Do not force a generic text loader on PDFs or HTML.
- Pass an explicit encoding to TextLoader.
- Add the metadata you will need for citations and filtering at load time.
- Inspect a sample of loaded text from every source type before indexing it.
- Use lazy_load() for large collections.

---

## 10. Real Company Usage

Every RAG system starts with loading. Reports come from PDFs. Public documentation comes from web pages. Internal knowledge often comes from wikis and drives.

Teams that build knowledge-heavy RAG systems spend real effort on extraction quality. A table that comes out as a jumble of numbers cannot be retrieved correctly no matter how good the embeddings are. Layout aware PDF parsers and OCR exist for this reason.

Metadata kept during loading is what makes citations and filters possible later. Examples are a filter for HR documents only or a link to page 12 of a policy.

---

## 11. Hands-on Project

Here is a small ingestion step. It loads every Markdown file in a folder with DirectoryLoader and TextLoader. Along the way it skips empty files and cleans whitespace and adds metadata. The script creates its own sample files so it runs offline.

```python
from pathlib import Path
from langchain_community.document_loaders import DirectoryLoader, TextLoader

docs_dir = Path("kb")
docs_dir.mkdir(exist_ok=True)
(docs_dir / "leave.md").write_text("# Leave\nEmployees get 20 days of paid leave per year.\n", encoding="utf-8")
(docs_dir / "remote.md").write_text("# Remote work\nRemote work is allowed up to 3 days per week.\n", encoding="utf-8")
(docs_dir / "draft.md").write_text("   \n", encoding="utf-8")
(docs_dir / "notes.txt").write_text("Not part of the knowledge base.\n", encoding="utf-8")

loader = DirectoryLoader(
    str(docs_dir),
    glob="**/*.md",
    loader_cls=TextLoader,
    loader_kwargs={"encoding": "utf-8"},
)

clean_documents = []
for doc in loader.lazy_load():
    text = " ".join(doc.page_content.split())
    if not text:
        print("Skipped empty file:", doc.metadata["source"])
        continue
    doc.page_content = text
    doc.metadata["file_name"] = Path(doc.metadata["source"]).name
    doc.metadata["department"] = "HR"
    clean_documents.append(doc)

for doc in sorted(clean_documents, key=lambda d: d.metadata["file_name"]):
    print(doc.metadata["file_name"], "|", doc.page_content)
print("Ready for chunking:", len(clean_documents), "documents")

```

Run this script. The glob pattern picks only Markdown files so notes.txt is ignored. The empty draft is skipped. The two real documents come out with clean text and added metadata ready for chunking. The DeprecationWarning from section 2.6 also prints first.

```text
Skipped empty file: kb/draft.md
leave.md | # Leave Employees get 20 days of paid leave per year.
remote.md | # Remote work Remote work is allowed up to 3 days per week.
Ready for chunking: 2 documents
```

---

## 12. Production Tips & Debugging

- Check extraction quality for complex sources such as scanned or table heavy PDFs.
- Always keep source and page metadata for the Citation Generation topic later in this module.
- Test with real documents from your users early and not just clean sample files.
- Set the USER_AGENT environment variable before using WebBaseLoader. Without it LangChain logs a warning and some sites block anonymous requests.

> **Common mistake**
> 
> Feeding raw file bytes or unprocessed HTML straight into an embedding model. The model receives noise instead of text and retrieval fails. A second mistake is forgetting that PyPDFLoader's page metadata is zero based and then citing the wrong page number to users.

---

## 13. Summary

Document loading extracts readable text and useful metadata from real sources such as PDFs and web pages and text files. It is the first step of every RAG pipeline.

- LangChain loaders for each format all return Document objects with page_content and metadata.
- PyPDFLoader gives one Document per page with a zero based page and a printed page_label.
- Metadata kept now enables citation later.
- The next topic Embeddings covers turning text into vectors. Chunking follows it.

