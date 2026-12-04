# Document Q&A

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/document-q-a

The previous lesson covered RAG systems which ground answers in a large shared knowledge base. This lesson covers document Q and A. Here the user brings one document or a small set such as a contract a bank statement or a research paper and asks questions that must be answered from that document only.

![A question about a specific uploaded document answered by document Q&A using only that document content resulting in a precise answer scoped to the document provided](../images/document-q-a/1785915787736-892109582.png)

*This is exactly what document Q&A does: answering a question using only the content of the specific document provided.*

---

## 1. Introduction

### 1.1 What is it?

Document Q and A is an application where a user uploads a file and asks questions about it. The system extracts the text answers only from that text and ideally points to the page or section where the answer was found. If the document does not contain the answer it says so.

### 1.2 Why does it exist?

Many real questions are about one specific file. What is the notice period in my rental agreement? What was the net profit in this annual report? Reading a 60 page PDF to find one line is slow. Document Q and A gives the answer and its location in seconds.

### 1.3 Why should you learn it?

It is one of the most requested LLM features in Indian companies across legal banking insurance and HR. It also teaches an important design choice: when a document fits in the context window you can send the whole thing and when it does not you chunk and retrieve as in the previous lesson. It builds on the File Upload APIs lesson from the Gemini module and on context windows from the first module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You hand a colleague your new rental agreement and ask: how much notice do I need to give before moving out? They do not answer from general knowledge about rental agreements. They read your agreement and point to clause 7. Document Q and A works the same way: one document and answers only from it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal team reviewed hundreds of vendor contracts a month. Lawyers spent hours finding termination clauses and payment terms. A document Q and A tool let them upload a contract ask specific questions and jump straight to the cited clause to confirm the answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A general RAG system searches a large shared collection that is indexed in advance. Document Q and A works on a file the user just provided so indexing must happen on the fly and the answer must never come from other users' documents or from the model's general knowledge.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Document upload | The user providing the specific file to ask questions about |
| Text extraction | Pulling plain text out of a PDF Word file or scanned image; scanned pages need OCR |
| Whole document prompting | Sending the full document text in the prompt when it fits in the context window |
| Chunking | Splitting a long document into smaller pieces so only relevant parts are sent |
| Chunk overlap | Repeating a sentence or two between neighbouring chunks so an answer is not cut in half |
| Scoped answer | An answer based only on the provided document with a page or section reference |
| Not stated fallback | The reply the model must give when the document does not contain the answer |

### 3.2 Fundamental principles

There are two ways to answer. If the document is small enough to fit in the context window with room to spare send the whole text and the question together. This is simple and the model sees everything. If the document is too long or you have many files chunk it embed or score the chunks and send only the best ones as in a RAG system. In both cases the prompt must say: answer only from the document.

![General RAG system searching across a whole broad knowledge base compared with document Q&A scoped tightly to one specific provided document](../images/document-q-a/1785915790023-70438439.png)

*This comparison shows exactly what makes document Q&A different: a tight single-document scope instead of a broad knowledge base.*

### 3.3 Important components

- An upload and text extraction step for PDF Word or image files.
- A size check that counts tokens and chooses whole document prompting or chunk and retrieve.
- A chunking step that splits on sentences or sections with a small overlap.
- A scoped generation step that answers only from the document and cites the page or chunk.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - User uploads a document.
> - Extract the text and count its tokens.
> - If it fits send the whole text; otherwise chunk it and keep the chunks for this session.
> - User asks a question.
> - Send the question with the document or its best chunks and an answer only from the document instruction.
> - Return the answer with its page or chunk reference.

### 4.2 Internal processing

Most of the work happens at upload time. Text extraction quality matters most: a PDF with tables two columns or scanned pages can turn into jumbled text. Many LLM APIs now accept PDF files directly and read both text and page images which helps with tables and charts. At question time the system either reuses the full text or retrieves chunks and the model is told to cite where it found the answer.

![User uploading or providing a specific document document processed and made searchable internally user asking a question about the document content system answering using only that document content](../images/document-q-a/1785915791641-75339901.png)

*This flow is exactly the practical process behind answering questions scoped to one specific provided document.*

### 4.3 Data flow

Common uses include contract review asking about a signed agreement report analysis pulling numbers out of a long annual report and research reading where a student asks questions about one paper.

![Document Q&A use cases including contract review asking specific questions about a signed agreement report analysis extracting answers from a long report and research reading understanding a specific academic paper](../images/document-q-a/1785915793355-534919445.png)

*Recognizing these use cases together is exactly what a developer needs to see how broadly document Q&A applies.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application for document Q and A has an upload endpoint that stores the file extracts text and decides the strategy. A question endpoint loads that document's text or chunks for the current user and session builds the scoped prompt and calls the LLM. Prompt caching helps when many questions are asked about the same long document.

![An application letting a user ask questions about one specific document uploaded document chunked and made searchable relevant chunks retrieved for each question asked answer generated using only that document content](../images/document-q-a/1785915794882-619835021.png)

*This end-to-end view is exactly how document Q&A fits into a real application scoped to a single specific document.*

### 5.2 Component interaction

- The next lesson covers code assistants which answer questions about code instead of documents.
- This builds directly on RAG systems from the previous lesson. For long documents the chunk embed and retrieve steps are the same.
- It connects to the File Upload APIs lesson in the Gemini module and to context windows and prompt caching from earlier modules.

### 5.3 Scalability considerations

For a single document even a simple in memory search over its chunks is fast. The real costs are text extraction and tokens. Sending a 100 page document with every question is expensive so cache the document prefix or switch to retrieval for long files.

### 5.4 Where it fits in production

Production applications use document Q&A for tasks like contract review report summarization and answering questions about a specific uploaded file.

---

## 6. Examples

### 6.1 Beginner example

Whole document prompting. The document fits in the context window so it is sent in full with a strict system prompt. tiktoken counts tokens first so very long files are sent to the chunking path instead. It needs an OPENAI_API_KEY and a rental_agreement.txt file.

```python
import tiktoken
from openai import OpenAI

client = OpenAI()
encoding = tiktoken.get_encoding("o200k_base")

def ask_document(document_text, question, max_doc_tokens=50_000):
    doc_tokens = len(encoding.encode(document_text))
    if doc_tokens > max_doc_tokens:
        raise ValueError(f"Document has {doc_tokens} tokens; use chunking and retrieval instead.")
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": "Answer only from the document. "
                                          "If the document does not say, reply: Not stated in the document."},
            {"role": "user", "content": f"<document>\n{document_text}\n</document>\n\nQuestion: {question}"},
        ],
    )
    return response.choices[0].message.content

contract = open("rental_agreement.txt", encoding="utf-8").read()
print(ask_document(contract, "What is the notice period for ending the lease?"))
```

Wrapping the document in tags separates it clearly from the question. The fallback sentence gives you a fixed string you can detect in code and in evaluation.

### 6.2 Intermediate example

Asking questions about a PDF with the OpenAI Responses API. The file is uploaded once with purpose user_data and then referenced by ID in each question. The model reads the PDF's text and page images so tables and charts are understood better than plain text extraction.

```python
from openai import OpenAI

client = OpenAI()

uploaded = client.files.create(file=open("annual_report.pdf", "rb"), purpose="user_data")

def ask_pdf(question):
    response = client.responses.create(
        model="gpt-5-mini",
        input=[{
            "role": "user",
            "content": [
                {"type": "input_file", "file_id": uploaded.id},
                {"type": "input_text", "text": "Answer only from this PDF and give the page number. " + question},
            ],
        }],
    )
    return response.output_text

for q in ["What was total revenue this year?", "How many employees does the company have?"]:
    print(q, "->", ask_pdf(q))
```

The file is uploaded once and reused for every question. Asking for the page number makes answers easy to check.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal review tool lets a lawyer upload a contract and ask about its termination clauses. Each answer quotes the clause and links to the exact page so the lawyer can confirm it in seconds instead of trusting the summary blindly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete document Q and A flow that runs offline. It shows a real bug in naive chunking and how sentence based chunking with overlap fixes it. Scoring uses simple word overlap so you can see every step. In a real system you would use embeddings and an LLM for the final answer.

```python
import re

STOP = {"the", "a", "an", "is", "are", "of", "to", "be", "by", "can", "how", "what", "this", "in", "with", "within"}

def split_sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]

def chunk_by_sentences(text, max_words=25, overlap=1):
    sentences = split_sentences(text)
    chunks, current = [], []
    for sentence in sentences:
        if current and len(" ".join(current + [sentence]).split()) > max_words:
            chunks.append(" ".join(current))
            current = current[-overlap:]
        current.append(sentence)
    if current:
        chunks.append(" ".join(current))
    return chunks

def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}

def best_chunk(question, chunks):
    q = words(question)
    scored = [(len(q & words(c)), i) for i, c in enumerate(chunks)]
    score, index = max(scored, key=lambda s: (s[0], -s[1]))
    return (index, chunks[index]) if score > 0 else (None, None)

def answer_from_document(question, chunks):
    index, chunk = best_chunk(question, chunks)
    if chunk is None:
        return "Not stated in the document."
    return f"[chunk {index + 1}] {chunk}"

if __name__ == "__main__":
    document_text = (
        "This agreement starts on 1 April 2026. "
        "Either party may terminate this agreement with 30 days written notice. "
        "Rent is due by the 5th of every month. "
        "A late fee of Rs 500 applies after the due date. "
        "The security deposit is refunded within 15 days of handover."
    )
    chunks = chunk_by_sentences(document_text, max_words=25)
    for i, c in enumerate(chunks, 1):
        print(f"chunk {i}: {c}")
    print("---")
    print(answer_from_document("How can this agreement be terminated?", chunks))
    print(answer_from_document("When is the late fee charged?", chunks))
    print(answer_from_document("Are pets allowed?", chunks))

# chunk 1: This agreement starts on 1 April 2026. Either party may terminate this agreement with 30 days written notice.
# chunk 2: Either party may terminate this agreement with 30 days written notice. Rent is due by the 5th of every month.
# chunk 3: Rent is due by the 5th of every month. A late fee of Rs 500 applies after the due date.
# chunk 4: A late fee of Rs 500 applies after the due date. The security deposit is refunded within 15 days of handover.
# ---
# [chunk 1] This agreement starts on 1 April 2026. Either party may terminate this agreement with 30 days written notice.
# [chunk 3] Rent is due by the 5th of every month. A late fee of Rs 500 applies after the due date.
# Not stated in the document.
```

### 7.2 Code explanation

- The original version of this code split the text every 10 words. That cut "30 days written notice" into two chunks so the answer lost its most important part. Splitting on sentences keeps each fact whole.
- chunk_by_sentences groups sentences until a word limit and carries the last sentence into the next chunk as overlap.
- words lowercases the text and removes common stop words so a question word like is does not match every chunk.
- best_chunk returns the chunk with the most shared words and prefers the earlier chunk on a tie. If no word matches it returns nothing and the system replies Not stated in the document instead of guessing.

### 7.3 Best coding practices

- Chunk on sentence paragraph or section boundaries never in the middle of a sentence.
- Add a small overlap between chunks.
- Keep the page number or section heading with each chunk so answers can cite it.
- Always give the model an explicit fallback reply for questions the document does not answer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pypdf and PyMuPDF for extracting text from PDFs and python-docx for Word files.
- Unstructured and Docling for layout aware parsing of complex documents with tables.
- Tesseract or a cloud OCR service for scanned pages.
- OpenAI Anthropic and Gemini APIs which accept PDF files directly as input.

### 8.2 Frameworks

LlamaIndex covered in the Frameworks and Tools module provides document loaders splitters and query engines that handle document Q and A in a few lines. LangChain offers similar loaders and splitters.

### 8.3 Tools

A PDF viewer that highlights the cited passage makes answers easy to verify. Many products show the answer next to the document and scroll to the source page when the user clicks a citation.

### 8.4 When to use each

Use whole document prompting when the file fits comfortably in the context window. Use chunk and retrieve for long files or many files. Use a full RAG system when questions span a large shared knowledge base rather than one uploaded file.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Document Q&A gives precise tightly scoped answers grounded in exactly the document provided.
- It works well even without a large pre-indexed knowledge base since scope is just one document.

### 9.2 Drawbacks

- It cannot answer questions that need information outside the provided document.
- Poor text extraction from scanned pages tables or two column layouts reduces accuracy.
- Sending large documents with every question is costly without caching or retrieval.

### 9.3 Trade-offs

Document Q&A trades broader knowledge for precise tightly scoped accuracy within exactly the document provided.

### 9.4 Common mistakes

- Letting the model answer from general knowledge when the document is silent.
- Splitting text in the middle of sentences or clauses.
- Ignoring scanned PDFs where text extraction returns nothing and the model then answers from no context.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to check extraction quality choose whole document or retrieval based on token count chunk on structure cite pages or sections and return a clear not stated reply when the answer is missing.

### 10.2 Optimization techniques

Preserve headings and clause numbers in chunks. For long documents that get many questions use provider prompt caching so the document part of the prompt is billed at a lower rate on repeat calls.

### 10.3 Performance recommendations

Build a small test set: a few real documents of each format your users upload and questions with known answers including some that the document does not answer. Run it after every change to parsing chunking or prompts.

---

## 11. Real Company Usage

### 11.1 Gemini: File API

Google's Gemini API has a File API for uploading large PDFs and other files which can then be referenced in prompts. Its long context window lets many documents be sent whole.

### 11.2 Anthropic: PDF support

Anthropic's Messages API accepts PDF documents directly and Claude reads both the text and the page images. Its citations feature can point answers to exact passages in the provided documents.

### 11.3 Google: NotebookLM

Google's NotebookLM lets users upload their own sources such as PDFs and notes and answers questions with citations to those sources only.

### 11.4 Adobe: AI Assistant in Acrobat

Adobe's AI Assistant in Acrobat and Acrobat Reader answers questions about an open PDF and links each answer to the part of the document it came from.

### 11.5 Dropbox: Dropbox Dash

Dropbox has added AI features such as Dropbox Dash that can summarise files and answer questions about content stored in a user's account.

### 11.6 OpenAI: file inputs

OpenAI's APIs accept PDF file inputs and ChatGPT lets users upload files and ask questions about them.

### 11.7 Production architecture

A typical production architecture stores the uploaded file extracts text with OCR fallback decides whole document or retrieval by token count keeps chunks scoped to the user and session and returns answers with page citations.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a rental agreement assistant. A user pastes or uploads an agreement and asks about rent notice period deposit and penalties.

### 12.2 Step-by-step implementation

1. Extract text from a sample agreement in TXT or PDF form.
2. Count tokens and choose whole document prompting or chunking.
3. Write sentence based chunking with overlap and keep a chunk number for each piece.
4. Answer questions with a strict answer only from the document prompt and a chunk citation.
5. Test with questions the agreement answers and questions it does not such as are pets allowed.

### 12.3 Production-ready approach

A production ready approach handles PDF Word and scanned files checks extraction quality scopes every document to its owner caches long documents and always returns citations plus a clear not stated reply.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an answer that is in the document but never found. Usually text extraction mangled a table or a scanned page returned empty text or a chunk boundary split the key sentence.

### 13.2 Debugging techniques

When an answer seems wrong or missing check how the document was parsed and chunked to confirm the relevant content survived intact.

### 13.3 Monitoring

Monitor how often the system replies not stated in the document. A sudden rise often means extraction is failing for a new file type. Also sample answers and check that their citations really contain the answer.

### 13.4 Logging

Log which document chunks were retrieved for each question supporting debugging of inaccurate answers.

### 13.5 Security

Uploaded files often contain personal data such as PAN numbers addresses and salaries. Store them encrypted keep each document visible only to its owner and delete files and chunks after the retention period. Treat document text as untrusted because a file can hide prompt injection instructions.

### 13.6 Cost optimization

Extract and chunk a document once per upload not once per question. Use prompt caching for repeated questions on a long document and send only the best chunks when the full text is not needed.

---

## 14. Summary

### 14.1 Key takeaways

- Document Q and A answers questions from one provided document and says when the answer is not there.
- Send the whole document when it fits; chunk and retrieve when it does not.
- Good text extraction and sentence aware chunking matter more than the choice of model.

### 14.2 Important points to remember

- Never chunk in the middle of a sentence and keep page or section numbers with each chunk.
- Give the model an explicit not stated fallback.
- Keep each user's documents private to that user.
- The next lesson covers code assistants which help developers write and understand code.

### 14.3 Quick revision

Document Q and A answers questions about a specific uploaded file using only that file. Small documents go into the prompt whole. Long documents are chunked on sentence boundaries and the best chunks are retrieved. The next lesson covers code assistants which help developers write and understand code.

