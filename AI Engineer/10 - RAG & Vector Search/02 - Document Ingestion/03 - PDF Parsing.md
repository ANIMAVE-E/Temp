# PDF Parsing

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/pdf-parsing

The previous lesson covered web crawling which gathers data from live websites. This lesson covers PDF parsing. It extracts usable text from one of the most common document formats that organisations rely on.

![A PDF file with text and structure extracted becoming usable content for the pipeline](../images/pdf-parsing/1785844611145-202279638.png)

*This is exactly what PDF parsing does: it pulls readable text and structure out of a PDF file.*

---

## 1. Introduction

### 1.1 What is it?

PDF parsing extracts usable text and tables and other content from PDF files. It converts them into a form that the rest of a RAG pipeline can clean and chunk and embed. A good parser also keeps useful structure such as page numbers and headings and table rows.

### 1.2 Why does it exist?

PDF parsing exists because a PDF is designed for consistent visual display and not for easy text extraction. Inside a PDF the text is stored as instructions like "draw these characters at this x and y position". There is often no notion of a paragraph or a column or a table. A parser has to rebuild reading order from those positions.

### 1.3 Why should you learn it?

PDFs are one of the most common document formats in business. Think of policies and contracts and invoices and annual reports and research papers. In many RAG projects the quality of PDF parsing sets an upper limit on answer quality. If a table comes out scrambled no retriever or model can recover the right number.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine giving someone a photograph of a newspaper page and asking them to type it out. The page looks perfectly clear to a human. But the typist still has to work out which column to read first and where each article ends and how a table's rows line up. A PDF parser faces the same challenge. The page looks clean but the text must be carefully pulled out in the right order.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank in Mumbai has years of circulars and policy documents saved as PDFs and wants its staff assistant to answer questions from them. Some are digital exports and some are scanned copies of signed letters. PDF parsing turns the digital ones into searchable text with page numbers. It also flags the scanned ones for OCR.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without proper PDF parsing a large part of an organisation's written knowledge stays locked in a format a RAG system cannot use. Poor parsing is just as bad. Merged columns and broken tables lead to wrong chunks and confident wrong answers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| PDF parser | A tool that extracts text and structure from PDF files |
| Digital PDF | A PDF where text is stored as real characters you can select and copy |
| Scanned PDF | A PDF where pages are only images with no real embedded text; it needs OCR |
| Reading order | The order in which text should be read which a parser must rebuild from character positions |
| Layout aware parsing | Parsing that detects columns and headings and tables instead of reading text line by line |
| Metadata | Information about the file such as title and author and creation date and page count |

### 3.2 Fundamental principles

A PDF file goes through a PDF parser that handles text and tables and images. The result is structured usable text ready for the rest of the ingestion pipeline.

![A PDF file going through a PDF parser handling text tables and images producing structured usable text](../images/pdf-parsing/1785785507249-240413793.png)

*This extraction process is exactly what turns a visually formatted PDF into text a RAG system can actually work with.*

### 3.3 Important components

- A PDF parsing library that handles the technical details of reading the file format.
- A check that decides whether each page has real text or needs OCR.
- Layout detection that identifies how text and tables and columns are arranged on each page.
- Metadata extraction that keeps details like title and author and page numbers alongside the main text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a PDF file into a parsing library and handle password protected files.
> - Extract the raw text page by page and keep the page number with each piece of text.
> - Flag pages with little or no text as likely scanned pages that need OCR.
> - Handle tables and multi column layouts with a layout aware tool since these confuse simple extraction.
> - Extract useful metadata like the document title alongside the text.

### 4.2 Internal processing

A simple single column layout is easy to extract correctly. A two column layout can come out with lines from both columns mixed together. A table can come out as a flat stream of numbers with no clue which column each one belongs to. These layouts need specialised handling.

![A simple single-column text layout being easy to extract and a multi-column or table-heavy layout being harder to extract correctly](../images/pdf-parsing/1785785508685-665532316.png)

*This layout complexity is one of the biggest practical challenges in reliable PDF parsing.*

### 4.3 Data flow

A PDF file flows into the parser. Text with page numbers and any extracted metadata flows out. It is then ready for the cleaning and chunking steps covered later in this module and in the next module.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A digital PDF stores text directly and works well with standard parsing. A scanned PDF is really just an image of text and needs OCR instead. OCR is covered in the next lesson.

![A digital PDF with text stored directly working well with standard parsing and a scanned PDF being just an image needing OCR](../images/pdf-parsing/1785785510300-399408453.png)

*Recognizing this difference upfront is exactly what determines which extraction approach a specific PDF actually needs.*

### 5.2 Component interaction

- PDF parsing handles one specific kind of data source from the data sources lesson earlier in this module.
- OCR in the next lesson handles the scanned PDF case that standard parsing cannot.
- Extracted PDF text flows into data cleaning and metadata extraction which are both covered later in this module.

### 5.3 Scalability considerations

Parsing a large collection of PDFs can be compute heavy. Layout aware and OCR based parsers can take seconds per page. Process files in parallel batches and cache the parsed output so each unchanged file is parsed only once.

### 5.4 Where it fits in production

Production ingestion pipelines usually include a dedicated PDF parsing stage because so much organisational content still lives in this format.

---

## 6. Examples

### 6.1 Beginner example

Extract the plain text from a simple single column PDF such as a one page leave policy. Print it and compare it with the original.

### 6.2 Intermediate example

Extract both text and a table correctly from a multi section PDF such as a company's quarterly results. Use pdfplumber's table extraction or a layout aware tool and check that each number lands in the right row and column.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Legal and financial firms rely heavily on PDF parsing to make years of contracts and filings and reports searchable in RAG based research assistants. Annual reports are a classic hard case because they mix two column text with large financial tables.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example with pypdf (install it with pip install pypdf). It extracts text page by page and keeps page numbers for citations. It flags pages with almost no text as likely scanned pages for OCR and reads the title safely.

```python
from pypdf import PdfReader


def parse_pdf(file_path, min_chars=20):
    reader = PdfReader(file_path)
    if reader.is_encrypted:
        reader.decrypt("")

    pages = []
    for number, page in enumerate(reader.pages, start=1):
        text = (page.extract_text() or "").strip()
        pages.append({"page": number, "text": text, "needs_ocr": len(text) < min_chars})

    info = reader.metadata
    title = info.title if info and info.title else None
    return {"title": title, "page_count": len(reader.pages), "pages": pages}


if __name__ == "__main__":
    result = parse_pdf("policy_document.pdf")
    print(result["title"], "|", result["page_count"], "pages")
    for page in result["pages"]:
        status = "send to OCR" if page["needs_ocr"] else f"{len(page['text'])} characters"
        print(f"page {page['page']}: {status}")

```

Output for a two page test file where page 1 has three lines of real text and page 2 is a blank page standing in for a scanned image:

```text
Leave Policy 2026 | 2 pages
page 1: 105 characters
page 2: send to OCR
```

### 7.2 Code explanation

- PdfReader loads the PDF and gives access to each page through reader.pages.
- is_encrypted and decrypt("") open PDFs that are encrypted with an empty user password which is common for files that only restrict printing or copying.
- extract_text pulls the text from each page. The or "" guard and strip keep the code safe on pages with no text.
- needs_ocr marks pages with fewer than min_chars characters. These are probably scanned images and should go to OCR.
- reader.metadata can be None for many PDFs so the code checks it before reading the title. The original version crashed on such files.

### 7.3 Best coding practices

- Always test PDF parsing on real messy documents and not only clean examples.
- Keep the page number with every piece of text so answers can cite the exact page.
- Detect scanned pages and send them to OCR (next lesson) instead of expecting standard parsing to read them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pypdf for simple text and metadata extraction and pdfplumber for tables and character positions.
- PyMuPDF which is a fast parser with good layout handling.
- Unstructured and Docling and Marker for layout aware parsing into elements or Markdown.

### 8.2 Frameworks

Most RAG frameworks include built in PDF loaders. Examples are PyPDFLoader in LangChain and the PDF readers in LlamaIndex. These usually wrap one of the libraries above.

### 8.3 Tools

Layout analysis tools detect tables and columns and headers more reliably than plain text extraction. Cloud services such as Amazon Textract and Azure AI Document Intelligence and Google Document AI offer this as a managed API.

### 8.4 When to use each

Use pypdf or PyMuPDF for simple single column PDFs. Use pdfplumber when you need tables. Use a layout aware tool or a cloud document service for complex reports and forms.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unlocks a huge amount of organisational knowledge stored as PDFs.
- Can extract useful metadata and page numbers that make answers citable.

### 9.2 Drawbacks

- Complex layouts like multi column text or tables can confuse simple extraction methods.
- Scanned PDFs need a completely different approach called OCR which is covered in the next lesson.
- Headers and footers and page numbers repeat on every page and need cleaning before chunking.

### 9.3 Trade-offs

Simple parsing tools are fast and free and work well on simple documents. They can fail badly on complex layouts. Layout aware tools are slower and sometimes paid but they keep tables and reading order intact.

### 9.4 Common mistakes

- Assuming all PDFs are digital when many are actually scanned images needing OCR instead.
- Not validating extracted text against the original document missing extraction errors in complex layouts.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice detects whether a PDF is digital or scanned before choosing the appropriate extraction method.

### 10.2 Optimization techniques

Use a layout-aware parsing tool specifically for documents known to contain tables or multi-column text.

### 10.3 Performance recommendations

Sample and manually review a portion of extracted text from any new document type catching extraction issues before they affect retrieval quality.

---

## 11. Real Company Usage

### 11.1 Google

Google Document AI offers layout and form parsers that extract text and tables and key value pairs from PDFs. Vertex AI Search uses layout aware parsing when it ingests documents for RAG.

### 11.2 OpenAI

OpenAI models can take PDF files as input. They read both the extracted text and an image of each page so charts and tables are visible to the model.

### 11.3 Meta

Meta AI released Nougat in 2023. It is a model that converts PDFs of scientific papers into markup and keeps equations and tables that plain text extraction breaks.

### 11.4 IBM

IBM Research released Docling as open source in 2024. It converts PDFs into structured Markdown or JSON with layout analysis and table structure recognition. It is widely used in RAG ingestion pipelines.

### 11.5 Amazon

Amazon Textract extracts printed and handwritten text and forms and tables from PDFs and images. Amazon Bedrock Knowledge Bases can also use advanced parsing for complex PDFs.

### 11.6 Microsoft

Azure AI Document Intelligence (formerly Form Recognizer) provides a layout model that returns text and tables and reading order. Microsoft also open sourced MarkItDown which converts PDFs and Office files to Markdown for language models.

### 11.7 Production architecture

A typical production ingestion pipeline routes PDFs through a dedicated parsing stage detecting and handling scanned pages separately through OCR.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small PDF parsing tool that extracts text and metadata from a real multi-page PDF document.

### 12.2 Step-by-step implementation

1. Find a real PDF document with multiple pages.
2. Extract its text content page by page using a PDF parsing library.
3. Extract its metadata like title and page count.
4. Manually verify the extracted text matches the original document accurately.

### 12.3 Production-ready approach

A production-ready approach detects scanned versus digital PDFs automatically routing each to the appropriate extraction method.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is getting empty text from a scanned PDF and indexing nothing without noticing. Another is mixed up sentences from two column pages that produce chunks no question can match.

### 13.2 Debugging techniques

If extracted text looks wrong or empty check whether the PDF is scanned. Try selecting text in a PDF viewer. If nothing can be selected the page is an image. If the text is jumbled try a layout aware parser and compare.

### 13.3 Monitoring

Monitor extraction success rates across a document collection flagging files that produce suspiciously little or garbled text.

### 13.4 Logging

Log which parsing method and settings were used for each PDF aiding future debugging and reprocessing.

### 13.5 Security

Handle PDF metadata carefully since it can contain author names or internal paths the author did not mean to share. Also treat PDFs as untrusted input. Parse them in an isolated worker with time and memory limits because malformed files can crash or hang a parser.

### 13.6 Cost optimization

Use simple fast parsing for straightforward documents reserving more expensive layout-aware tools for genuinely complex ones.

---

## 14. Summary

### 14.1 Key takeaways

- PDF parsing extracts usable text tables and metadata from PDF files.
- Digital PDFs parse directly while scanned PDFs need OCR instead.
- Complex layouts like tables and columns require more careful extraction handling.

### 14.2 Important points to remember

- Always verify extracted text against the original document for accuracy.
- Detecting digital versus scanned PDFs upfront determines the correct extraction approach.
- The next lesson covers OCR handling scanned documents and images.

### 14.3 Quick revision

PDF parsing extracts usable text and tables and metadata from PDF files. It works well for digital PDFs but scanned ones need a different approach. The next lesson covers OCR which is the technique for extracting text from scanned documents and images.

