# Recursive Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/recursive-chunking

The previous lesson covered fixed chunking splitting text by a fixed character count. This lesson covers recursive chunking a smarter strategy that tries to split along natural text boundaries first only falling back to a fixed cut when necessary.

![A document split by paragraph then sentence then word until chunks are small enough](../images/recursive-chunking/1785844678988-481536085.png)

*This is exactly what recursive chunking does: it splits progressively at natural boundaries until chunks reach the right size.*

---

## 1. Introduction

### 1.1 What is it?

Recursive chunking splits text using an ordered list of separators. It first tries the biggest natural boundary such as a blank line between paragraphs. Any piece that is still larger than the chunk size is split again with the next separator such as a single newline or a sentence end and then a space. Only when nothing else works does it cut at a fixed character position. Small neighbouring pieces are then merged back together until each chunk is as close to the size limit as possible.

### 1.2 Why does it exist?

Recursive chunking exists to preserve the natural structure of text as much as possible avoiding the awkward splits that plain fixed chunking covered in the previous lesson can produce.

### 1.3 Why should you learn it?

Recursive chunking is one of the most widely used practical chunking strategies offering a strong balance between simplicity and respecting a document's real structure.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone dividing a long article into shareable pieces naturally tries to cut between paragraphs first only resorting to cutting mid-paragraph if a piece is still too long. Recursive chunking follows this exact same natural common-sense approach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team switches from fixed chunking to recursive chunking after noticing too many retrieved chunks cut off mid-sentence confusing their language model. Recursive chunking solves this by respecting paragraph and sentence boundaries whenever possible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a smarter approach like recursive chunking a chunking pipeline is left choosing between simple but awkward fixed cuts or building complex custom logic from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Recursive chunking | Splitting text using a hierarchy of separators from largest to smallest |
| Separator hierarchy | The ordered list of boundaries tried such as blank line then newline then space |
| Merge step | Joining small neighbouring pieces until the next piece would cross the chunk size |
| Fallback split | The final fixed character cut used only if no natural boundary fits |
| Length function | How size is measured. len counts characters and a tokenizer counts tokens |

### 3.2 Fundamental principles

Recursive chunking tries splitting by paragraph first. If a piece is still too big it tries the next separator such as a line break or a sentence end. If it is still too big it falls back to a fixed character split as a last resort. Pieces that are small enough are packed together in order so the chunk count stays low.

![Trying to split by paragraph first then by sentence if still too big then falling back to a fixed character split as a last resort](../images/recursive-chunking/1785786519851-172464190.png)

*This ordered fallback approach is exactly what makes recursive chunking smarter than the plain fixed chunking covered in the previous lesson.*

### 3.3 Important components

- A separator hierarchy ordering which boundaries to try first like paragraphs before sentences.
- A size check determining whether a piece is already small enough to keep as is.
- A fallback mechanism ensuring every piece eventually reaches an acceptable size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Try splitting the text at the largest natural boundary which is usually a blank line between paragraphs.
> - Walk through the pieces in order and pack them into the current chunk while it stays under the size limit.
> - When a single piece is larger than the limit on its own split that piece again with the next separator such as a newline or a sentence end.
> - Repeat down the list. Fall back to a fixed character cut only if no separator keeps the piece small enough.

### 4.2 Internal processing

A document with paragraphs and sentences goes through a recursive splitter producing chunks that respect these natural breaks rather than cutting through them arbitrarily.

![A document with paragraphs and sentences going through a recursive splitter producing chunks that respect natural breaks](../images/recursive-chunking/1785786521350-589667617.png)

*This respect for natural structure is exactly what distinguishes recursive chunking's output from the plain fixed chunking covered previously.*

### 4.3 Data flow

Text flows through each level of the separator hierarchy in turn only proceeding to the next smaller separator type when a piece remains too large after the current attempt.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Fixed chunking often lands its cut mid-sentence. Recursive chunking usually lands its cut at a paragraph or sentence end instead producing noticeably cleaner chunk boundaries.

![Fixed chunking landing its cut mid-sentence often and recursive chunking usually landing its cut at a paragraph or sentence end](../images/recursive-chunking/1785786522764-524108319.png)

*This cleaner boundary behavior is exactly the practical improvement recursive chunking offers over the simpler approach covered in the previous lesson.*

### 5.2 Component interaction

- Recursive chunking builds directly on the fixed chunking covered in the previous lesson using it only as a last-resort fallback.
- Semantic chunking covered in the next lesson goes even further by splitting based on meaning rather than structural boundaries alone.
- Chunk overlap covered later in this module can be combined with recursive chunking for even better context preservation.

### 5.3 Scalability considerations

Recursive chunking requires slightly more processing than plain fixed chunking since it needs to check multiple separator types though this cost remains modest for most documents.

### 5.4 Where it fits in production

Recursive chunking is one of the most commonly used default chunking strategies in production RAG systems offering a strong balance of simplicity and quality.

---

## 6. Examples

### 6.1 Beginner example

Split a small shipping and returns page with LangChain's RecursiveCharacterTextSplitter. Its default separators are a blank line then a newline then a space then a single character.

```python
from langchain_text_splitters import RecursiveCharacterTextSplitter

doc = """Shipping
Orders above Rs 499 ship free across India. Metro orders arrive in two days.

Returns
You can return an item within 7 days. Refunds take 5 business days after pickup.

Support
Write to us on WhatsApp between 9 am and 9 pm."""

splitter = RecursiveCharacterTextSplitter(chunk_size=90, chunk_overlap=0)
for n, chunk in enumerate(splitter.split_text(doc), start=1):
    print(n, repr(chunk))

# Output:
# 1 'Shipping\nOrders above Rs 499 ship free across India. Metro orders arrive in two days.'
# 2 'Returns\nYou can return an item within 7 days. Refunds take 5 business days after pickup.'
# 3 'Support\nWrite to us on WhatsApp between 9 am and 9 pm.'
```

Each chunk is one whole section with its heading. The splitter never needed to go below the blank line separator because every section fit in 90 characters.

### 6.2 Intermediate example

Split the same page with a pure fixed character splitter and with the recursive splitter at the same size. Then count how many chunks end cleanly at a full stop.

```python
from langchain_text_splitters import CharacterTextSplitter, RecursiveCharacterTextSplitter

doc = """Shipping
Orders above Rs 499 ship free across India. Metro orders arrive in two days.

Returns
You can return an item within 7 days. Refunds take 5 business days after pickup.

Support
Write to us on WhatsApp between 9 am and 9 pm."""

fixed = CharacterTextSplitter(separator="", chunk_size=90, chunk_overlap=0)
recursive = RecursiveCharacterTextSplitter(chunk_size=90, chunk_overlap=0)

def clean_end(chunk):
    return chunk.rstrip().endswith((".", "!", "?"))

for name, splitter in [("fixed", fixed), ("recursive", recursive)]:
    chunks = splitter.split_text(doc)
    clean = sum(clean_end(c) for c in chunks)
    print(f"{name:9} chunks={len(chunks)} clean_endings={clean}")
    print("  first chunk ends with:", repr(chunks[0][-20:]))

# Output:
# fixed     chunks=3 clean_endings=1
#   first chunk ends with: 've in two days.\n\nRet'
# recursive chunks=3 clean_endings=3
#   first chunk ends with: ' arrive in two days.'
```

Both produce three chunks. The fixed splitter ends its first chunk with the word Ret from the next heading while every recursive chunk ends on a sentence.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech help centre has 400 Markdown articles. The team uses RecursiveCharacterTextSplitter with Markdown separators and a 400 token limit measured by tiktoken. Headings stay attached to their sections so a question about UPI refunds retrieves the Refunds section with its heading. The team logs how often the splitter falls back to cutting at spaces and finds it happens only in long pasted tables which they then handle separately.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working recursive chunker written from scratch. It keeps each separator attached to the piece before it so no text is lost and it strips spaces at chunk edges.

```python
def recursive_chunk(text, chunk_size, separators=("\n\n", ". ", " ", "")):
    if len(text) <= chunk_size:
        return [text.strip()] if text.strip() else []
    separator, finer = separators[0], separators[1:]
    if separator == "":
        pieces = list(text)
    else:
        parts = text.split(separator)
        pieces = [p + separator for p in parts[:-1]] + [parts[-1]]
    chunks, current = [], ""
    for piece in pieces:
        if len(piece) > chunk_size:
            if current.strip():
                chunks.append(current.strip())
            current = ""
            chunks.extend(recursive_chunk(piece, chunk_size, finer))
        elif len(current) + len(piece) <= chunk_size:
            current += piece
        else:
            if current.strip():
                chunks.append(current.strip())
            current = piece
    if current.strip():
        chunks.append(current.strip())
    return chunks

text = ("Refunds take 5 business days.\n\n"
        "Orders above Rs 499 ship free. Orders below that pay Rs 40. "
        "Cash on delivery works in most pin codes.")
for chunk in recursive_chunk(text, chunk_size=60):
    print(repr(chunk))

# Output:
# 'Refunds take 5 business days.'
# 'Orders above Rs 499 ship free. Orders below that pay Rs 40.'
# 'Cash on delivery works in most pin codes.'
```

### 7.2 Code explanation

- If the text already fits the function returns it as one chunk. This is the base case that stops the recursion.
- The text is split on the current separator and the separator is kept on each piece so the original text can be rebuilt.
- Pieces are packed into current until the next one would cross chunk_size. Then the chunk is saved and a new one starts.
- A piece that is too big on its own is passed back into recursive_chunk with the finer separators. This call to itself is what gives the strategy its name.
- The empty string separator is the last resort and cuts character by character so every piece eventually fits.
- In the output the blank line split the text into two parts. The second part was too long so it was split at sentence ends and packed into two chunks.

### 7.3 Best coding practices

- Order separators from largest and most meaningful like paragraphs down to smallest and most mechanical like plain characters.
- Test the resulting chunks against real documents to confirm boundaries actually turn out clean.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain RecursiveCharacterTextSplitter from the langchain-text-splitters package. Default separators are blank line then newline then space then empty string. from_language gives separator lists for Markdown and Python and many other languages. from_tiktoken_encoder measures size in tokens.
- LlamaIndex SentenceSplitter which splits on paragraphs then sentences then words and packs them up to a token limit.
- Microsoft Semantic Kernel TextChunker which splits plain text and Markdown into lines and then packs lines into paragraphs under a token limit.

The separator list matters as much as the size. The code below splits the same Markdown guide twice. The first splitter uses Markdown separators and keeps each heading with its section. The second uses the default list with a token limit and leaves the Payments and Refunds headings as tiny chunks of 2 and 3 tokens.

```python
import tiktoken
from langchain_text_splitters import Language, RecursiveCharacterTextSplitter

enc = tiktoken.get_encoding("cl100k_base")

guide = """# Setup
Install the app from the Play Store and sign in with your phone number.

## Payments
Add a UPI ID under Settings. Card payments need a one time OTP.

## Refunds
Refunds take 5 business days and go back to the same UPI ID."""

splitter = RecursiveCharacterTextSplitter.from_language(
    Language.MARKDOWN, chunk_size=120, chunk_overlap=0
)
for chunk in splitter.split_text(guide):
    print(len(enc.encode(chunk)), "tokens |", chunk.splitlines()[0])

token_splitter = RecursiveCharacterTextSplitter.from_tiktoken_encoder(
    encoding_name="cl100k_base", chunk_size=20, chunk_overlap=0
)
for chunk in token_splitter.split_text(guide):
    print(len(enc.encode(chunk)), "tokens |", chunk.splitlines()[0])

# Output:
# 18 tokens | # Setup
# 19 tokens | ## Payments
# 21 tokens | ## Refunds
# 18 tokens | # Setup
# 2 tokens | ## Payments
# 16 tokens | Add a UPI ID under Settings. Card payments need a one time OTP.
# 3 tokens | ## Refunds
# 17 tokens | Refunds take 5 business days and go back to the same UPI ID.
```

### 8.2 Frameworks

Most RAG frameworks default to some form of recursive chunking reflecting how widely useful this strategy has proven to be.

### 8.3 Tools

Chunk boundary visualization tools help confirm recursive chunking is actually respecting paragraph and sentence structure as intended.

### 8.4 When to use each

Use recursive chunking as a strong default choice for most text-based documents moving to semantic chunking covered next when meaning-based boundaries matter even more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces noticeably cleaner chunk boundaries than plain fixed chunking.
- Adapts automatically to different document structures through its separator hierarchy.

### 9.2 Drawbacks

- Still relies on structural boundaries not actual meaning to decide where to split.
- Slightly more complex to implement and reason about than plain fixed chunking.

### 9.3 Trade-offs

A separator list tries paragraph breaks then sentences then words in order using whichever one keeps chunks well-sized for the specific piece of text being split.

![A separator list trying paragraph break then sentence then word in order using whichever keeps chunks well-sized](../images/recursive-chunking/1785786524383-660370079.png)

*This ordered flexibility is exactly what lets recursive chunking adapt gracefully to text with very different structures.*

### 9.4 Common mistakes

- Choosing a separator order that does not match the actual structure of the target documents.
- Assuming recursive chunking alone guarantees meaningful chunks when semantic chunking covered next addresses meaning even more directly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses recursive chunking as a reliable general-purpose default for most text-based RAG applications.

### 10.2 Optimization techniques

Customize the separator hierarchy to match the specific structure of the target document type like markdown headers for technical documentation.

### 10.3 Performance recommendations

Review a sample of resulting chunks manually to confirm the separator hierarchy is producing genuinely clean meaningful boundaries.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain's documentation recommends RecursiveCharacterTextSplitter as the splitter to start with for generic text. It is used in a large share of LangChain RAG tutorials and starter templates.

### 11.2 LlamaIndex

LlamaIndex uses SentenceSplitter as its default node parser. It follows the same idea of trying paragraph and sentence boundaries before cutting words.

### 11.3 Microsoft

Semantic Kernel ships TextChunker for preparing text for embeddings. It splits on newlines and then sentence punctuation and then spaces before packing lines into paragraphs under a token budget.

### 11.4 Chroma

Chroma published a technical report in 2024 on evaluating chunking strategies. It compared recursive character splitting with fixed token splitting and semantic methods and showed that the right chunk size mattered as much as the strategy.

### 11.5 Production architecture

A typical production system uses recursive chunking as its default strategy with a token based length function and a separator list chosen per document type. Markdown gets heading separators and code gets function and class separators.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a recursive chunking function and compare its output against fixed chunking on the same multi-paragraph document.

### 12.2 Step-by-step implementation

1. Take a document with multiple paragraphs and sentences.
2. Chunk it using the fixed chunking approach from the previous lesson.
3. Chunk the same document using recursive chunking.
4. Compare the two sets of chunks noting where recursive chunking produces cleaner boundaries.

### 12.3 Production-ready approach

A production-ready approach customizes the separator hierarchy specifically for the target document types testing the resulting chunk quality carefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a separator hierarchy that does not match the actual document structure like expecting paragraph breaks in text that has none.

### 13.2 Debugging techniques

If chunks still look awkward verify the separator hierarchy actually matches how the target documents are structured.

### 13.3 Monitoring

Monitor how often recursive chunking falls back to the final most mechanical separator that can signal a mismatched separator hierarchy.

### 13.4 Logging

Log which separator level was actually used for each chunk helping diagnose whether the hierarchy fits the content well.

### 13.5 Security

Ensure chunk-level metadata stays correctly linked to its source document regardless of which separator level produced the final cut.

### 13.6 Cost optimization

Recursive chunking adds only modest extra processing cost compared to fixed chunking a small price for meaningfully better chunk quality.

---

## 14. Summary

### 14.1 Key takeaways

- Recursive chunking tries a hierarchy of natural boundaries before falling back to a fixed cut.
- It produces noticeably cleaner chunk boundaries than plain fixed chunking.
- It remains one of the most widely used default chunking strategies.

### 14.2 Important points to remember

- Customize the separator hierarchy to match the actual structure of the target documents.
- Recursive chunking still relies on structure not meaning to decide where to split.
- The next lesson covers semantic chunking splitting based on meaning itself.

### 14.3 Quick revision

Recursive chunking tries splitting along a hierarchy of natural boundaries like paragraphs then sentences only falling back to a fixed cut when necessary producing much cleaner chunks than a plain fixed-length approach. The next lesson covers semantic chunking that goes even further by splitting based on actual meaning rather than structural boundaries alone.

