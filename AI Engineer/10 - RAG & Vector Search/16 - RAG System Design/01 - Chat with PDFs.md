# Chat with PDFs

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/chat-with-pdfs

The previous module covered production RAG running RAG systems reliably at real-world scale. This lesson starts a final module on RAG system design beginning with chat with PDFs a complete practical application combining techniques from throughout this course.

![A user uploading a PDF and getting questions answered grounded in that specific PDF](../images/chat-with-pdfs/1785845546992-441163163.png)

*This is exactly what chat with PDFs does: it lets a user ask questions and get answers grounded in a specific document they uploaded.*

---

## 1. Introduction

### 1.1 What is it?

Chat with PDFs is a RAG application where a user uploads a document such as a rental agreement a research paper or a company annual report and asks questions about it in plain language. The system answers only from the document and points to the page each answer came from so the user can check it.

### 1.2 Why does it exist?

Chat with PDFs exists because reading and searching through long documents manually is slow and a conversational interface makes finding specific information far faster.

### 1.3 Why should you learn it?

Chat with PDFs is usually the first complete RAG system people build. It touches every stage covered in this course: parsing chunking embedding retrieval prompting and citation. That makes it an ideal starting point for this system design module and a common warm-up question in RAG interviews.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Instead of reading an entire lengthy contract to find one specific clause asking a knowledgeable assistant to find and explain it directly saves significant time. Chat with PDFs gives every document this same conversational shortcut.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user has a long dense document and needs specific information quickly but manually searching through it is slow and error-prone. Chat with PDFs solves this by letting the user simply ask their question directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a chat-with-document tool users are left manually searching through long files a slow process that a well-designed RAG system can make dramatically faster.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chat with PDFs | A RAG application for conversational question-answering over uploaded documents |
| Document parsing | Extracting text and structure from a PDF file |
| Text layer | The selectable text inside a digital PDF. Scanned PDFs are only images and have none |
| OCR | Optical character recognition which turns page images into text |
| Page-level citation | Referencing the specific page or section an answer came from |
| Long-context stuffing | Sending the whole document to a model with a large context window instead of retrieving chunks |

### 3.2 Fundamental principles

A PDF gets uploaded parsed and chunked embedded and indexed and then retrieved and generated producing a conversational answer.

![A PDF uploaded parsed and chunked embedded and indexed retrieved and generated producing conversational answer](../images/chat-with-pdfs/1785798507090-303655653.png)

*This full pipeline draws directly on document ingestion chunking embeddings and retrieval all covered throughout earlier modules of this course.*

### 3.3 Important components

- A document parser extracting text and structure from the uploaded PDF.
- The chunking embedding and retrieval pipeline covered throughout this course.
- A citation mechanism referencing exactly which page or section supports each answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Parse the uploaded PDF extracting its text content and structure.
> - Chunk this content using techniques covered in an earlier module preserving page references.
> - Embed and index these chunks for fast retrieval.
> - Answer user questions conversationally retrieving relevant chunks and citing their source pages.

### 4.2 Internal processing

Four decisions shape the design. First the parser: digital PDFs have a text layer but scanned ones need OCR and tables often need a layout-aware parser. Second the chunking strategy: keep page numbers and section headings with every chunk. Third the citation format: ask the model to cite pages and check that it did. Fourth retrieval versus long context: many current models accept hundreds of thousands of tokens and the OpenAI Anthropic and Google APIs accept PDF files directly. For one short PDF sending the whole text can be simpler and more accurate. Retrieval wins when documents are long when there are many of them or when the same document is queried again and again because each question then sends only a few chunks.

![Key design decisions including chunking strategy for mixed PDF content citation to specific page or section and handling tables and images within PDFs](../images/chat-with-pdfs/1785798508567-717561950.png)

*These specific decisions are exactly where general techniques covered throughout this course need to be adapted thoughtfully for the particular challenges PDFs present.*

### 4.3 Data flow

Chunking embeddings and retrieval all covered throughout this course get combined into one complete working application.

![Chunking embeddings retrieval covered throughout this course being combined into one complete working application](../images/chat-with-pdfs/1785798510162-279252141.png)

*This combination is exactly what makes chat with PDFs a fitting first example in this system design module showing how individually covered techniques come together in practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single PDF has a simple retrieval scope while many PDFs need metadata filtering covered in an earlier module to search across the right documents.

![A single PDF having simple retrieval scope and many PDFs needing metadata filtering covered in earlier module](../images/chat-with-pdfs/1785798511695-886532911.png)

*This distinction matters for how the system scales from a simple single-document tool into a more general multi-document search application.*

### 5.2 Component interaction

- Chat with PDFs combines document ingestion chunking and embeddings all covered in earlier modules into a complete pipeline.
- It relies on citation prompting covered in an earlier module to reference specific pages accurately.
- Enterprise search covered in the next lesson extends this same pattern to a much larger organization-wide document collection.

### 5.3 Scalability considerations

A chat-with-PDF tool handling many documents or many concurrent users needs the production practices covered in the previous module such as caching and incremental indexing.

### 5.4 Where it fits in production

Chat with PDFs fits well as a standalone tool or as a feature integrated into a larger document management or research application.

---

## 6. Examples

### 6.1 Beginner example

Parsing comes first. pypdf reads the text layer page by page. A page that comes back empty is usually a scanned image and needs OCR before it can be chunked. This snippet needs pip install pypdf and a PDF file on disk.

```python
from pypdf import PdfReader

def parse_pdf(path):
    reader = PdfReader(path)
    pages = []
    for page in reader.pages:
        text = " ".join((page.extract_text() or "").split())
        pages.append(text)
    return pages

pages = parse_pdf("rental_agreement.pdf")
needs_ocr = [i + 1 for i, text in enumerate(pages) if not text]
print(len(pages), "pages | pages with no text layer:", needs_ocr)
```

Collapsing whitespace with split and join removes the broken line breaks that PDF extraction often produces. Keeping the list index gives you the page number for citations later.

### 6.2 Intermediate example

After retrieval the model writes the answer. Do not trust that it cited correctly. Check that every cited page was actually in the retrieved context. The answer function needs an OpenAI API key and is not called here while check_citations runs offline.

```python
import re
from openai import OpenAI

def answer(prompt, model="gpt-5-mini"):
    client = OpenAI()
    response = client.responses.create(model=model, input=prompt)
    return response.output_text

def check_citations(answer_text, retrieved_pages):
    cited = {int(p) for p in re.findall(r"\[p\.(\d+)\]", answer_text)}
    if not cited:
        return "no citation"
    if not cited <= set(retrieved_pages):
        return f"cites pages that were not retrieved: {sorted(cited - set(retrieved_pages))}"
    return "ok"

print(check_citations("Two months written notice is needed [p.3].", [3, 1]))
print(check_citations("Two months notice is needed [p.7].", [3, 1]))
print(check_citations("Two months notice is needed.", [3, 1]))
```

```text
ok
cites pages that were not retrieved: [7]
no citation
```

An answer with a made up page or no citation at all can be retried with a stricter prompt or shown with a warning.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consumer and professional tools such as ChatGPT Google NotebookLM and Adobe Acrobat's AI Assistant let users upload contracts research papers or reports and ask direct questions. The answers point back to passages in the source so users can verify them instead of reading the whole document.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable pipeline from parsed pages to a citation-ready prompt. It chunks each page with overlap keeps the page number on every chunk retrieves with BM25 and builds a prompt that forces page citations. Swap BM25 for embeddings or hybrid search for better recall on paraphrased questions.

```python
import re
from rank_bm25 import BM25Okapi

def chunk_pages(pages, max_words=60, overlap=15):
    chunks = []
    for page_num, text in enumerate(pages, start=1):
        words = text.split()
        step = max_words - overlap
        for start in range(0, max(len(words) - overlap, 1), step):
            piece = " ".join(words[start:start + max_words])
            chunks.append({"page": page_num, "text": piece})
    return chunks

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

class PdfIndex:
    def __init__(self, chunks):
        self.chunks = chunks
        self.bm25 = BM25Okapi([tokenize(c["text"]) for c in chunks])

    def search(self, question, top_k=2):
        scores = self.bm25.get_scores(tokenize(question))
        order = sorted(range(len(scores)), key=lambda i: -scores[i])
        return [self.chunks[i] for i in order[:top_k] if scores[i] > 0]

def build_prompt(question, hits):
    context = "\n".join(f"[p.{h['page']}] {h['text']}" for h in hits)
    return (
        "Answer only from the context. Cite pages like [p.3]. "
        "If the answer is not in the context say you could not find it.\n\n"
        f"Context:\n{context}\n\nQuestion: {question}"
    )

pages = [
    "Rental agreement between the owner and the tenant for a flat in Pune.",
    "The monthly rent is 25000 rupees payable before the 5th of every month.",
    "Either party may end the agreement with two months written notice. The security deposit is refunded within 30 days of handover.",
]

index = PdfIndex(chunk_pages(pages))
hits = index.search("How much notice is needed to end the agreement?")
print([h["page"] for h in hits])
print(build_prompt("How much notice is needed to end the agreement?", hits))
```

```text
[3, 1]
Answer only from the context. Cite pages like [p.3]. If the answer is not in the context say you could not find it.

Context:
[p.3] Either party may end the agreement with two months written notice. The security deposit is refunded within 30 days of handover.
[p.1] Rental agreement between the owner and the tenant for a flat in Pune.

Question: How much notice is needed to end the agreement?
```

### 7.2 Code explanation

- chunk_pages splits each page into windows of 60 words with 15 words of overlap and stores the page number with every chunk.
- PdfIndex builds a BM25 index over the chunks and returns only chunks with a positive score.
- build_prompt labels each chunk with its page and tells the model to cite pages and to admit when the answer is missing.
- Page 3 ranks first because it contains notice and agreement. Page 1 comes second only because it shares the word agreement which is why a relevance threshold or reranker helps.

### 7.3 Best coding practices

- Preserve page and section metadata throughout the pipeline enabling accurate citation.
- Handle PDF parsing edge cases such as tables and scanned images gracefully.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pypdf the maintained successor of PyPDF2 for reading the text layer and pdfplumber for tables and word positions.
- PyMuPDF for very fast extraction though its AGPL licence matters for commercial products.
- Layout-aware parsers such as Docling and Unstructured which keep headings tables and reading order.
- LangChain's PyPDFLoader in langchain_community and LlamaIndex's SimpleDirectoryReader for loading PDFs into a RAG pipeline.

### 8.2 Frameworks

Most RAG frameworks provide dedicated PDF loaders as a standard starting point for this kind of application.

### 8.3 Tools

OCR tools turn scanned pages into text. Tesseract is the common open source choice while Amazon Textract Google Document AI and Azure AI Document Intelligence also extract tables and form fields.

### 8.4 When to use each

Build a chat with PDFs system whenever users need fast conversational access to information buried in long documents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically speeds up finding specific information within long documents.
- Provides an accessible natural language interface requiring no special search skills.

### 9.2 Drawbacks

- PDF parsing can struggle with complex layouts tables and scanned images.
- Answer quality depends heavily on the chunking and citation quality of the underlying pipeline.

### 9.3 Trade-offs

Chat with PDFs trades some parsing complexity especially for complex documents for a dramatically improved information access experience.

### 9.4 Common mistakes

- Not preserving page metadata making accurate citation impossible.
- Using a chunking strategy poorly suited to the specific document's structure such as ignoring section boundaries.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice preserves page and section metadata throughout the pipeline and always includes citations in generated answers.

### 10.2 Optimization techniques

Use a chunking strategy covered in an earlier module appropriate to the document type respecting natural section boundaries where possible.

### 10.3 Performance recommendations

Cache parsed and embedded results for previously uploaded documents avoiding redundant processing.

---

## 11. Real Company Usage

### 11.1 Google NotebookLM

Google's NotebookLM lets users upload PDFs and other sources and answers with inline citations that jump to the supporting passage in the source.

### 11.2 OpenAI

ChatGPT accepts PDF uploads and the OpenAI API accepts PDF files as model input so developers can ask questions about a document without writing their own parser.

### 11.3 Meta Nougat

Meta AI released Nougat in 2023. It converts academic PDFs including mathematical formulas into markdown which shows how hard plain text extraction is for scientific papers.

### 11.4 Adobe Acrobat

Adobe added an AI Assistant to Acrobat in 2024. It answers questions about an open PDF and links its answers back to the source text.

### 11.5 Amazon Textract

Amazon Textract extracts text tables and form fields from scanned PDFs and images and is often used as the OCR step before chunking.

### 11.6 Anthropic

Anthropic's Claude API accepts PDF documents directly and its citations feature can point each claim in an answer to the exact passage in the supplied document.

### 11.7 Production architecture

A typical production chat with PDFs system combines robust parsing careful chunking and citation-aware generation into one complete application.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a complete chat with PDFs application and test it with a real moderately complex document.

### 12.2 Step-by-step implementation

1. Parse a real PDF document extracting text with page numbers preserved.
2. Chunk embed and index this content using techniques covered throughout this course.
3. Build a conversational interface that retrieves relevant chunks and cites source pages.
4. Test with a range of factual questions and verify citation accuracy.

### 12.3 Production-ready approach

A production-ready approach handles diverse PDF structures robustly caches processed documents and applies the full production practices covered in the previous module.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not handling PDFs with complex layouts tables or scanned images producing garbled or incomplete extracted text.

### 13.2 Debugging techniques

If answers seem wrong or incomplete inspect the raw parsed text to check whether the PDF was extracted correctly.

### 13.3 Monitoring

Monitor parsing success rate across uploaded documents catching document types the system struggles with.

### 13.4 Logging

Log document processing and query results covered through the logging practices in an earlier lesson for debugging and quality tracking.

### 13.5 Security

Ensure uploaded documents are scoped to the correct user applying the access control principles covered in an earlier module.

### 13.6 Cost optimization

Cache processed document embeddings avoiding redundant embedding cost if the same document gets processed multiple times.

---

## 14. Summary

### 14.1 Key takeaways

- Chat with PDFs lets users conversationally ask questions about uploaded documents.
- It combines document parsing chunking embedding retrieval and citation all covered throughout this course.
- PDF-specific challenges like tables and scanned images need careful handling.

### 14.2 Important points to remember

- Preserve page and section metadata throughout the pipeline for accurate citation.
- Choose a chunking strategy appropriate to the document's actual structure.
- The next lesson covers enterprise search designing a system for organization-wide knowledge.

### 14.3 Quick revision

Chat with PDFs combines document parsing chunking embedding retrieval and citation into a complete application letting users conversationally query uploaded documents. The next lesson covers enterprise search exploring how to extend this same pattern to organization-wide knowledge across many documents and users.

