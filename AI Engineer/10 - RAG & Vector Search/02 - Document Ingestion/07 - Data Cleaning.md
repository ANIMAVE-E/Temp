# Data Cleaning

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/data-cleaning

The previous lesson covered API ingestion pulling data from external services. This lesson covers data cleaning the essential step of preparing raw ingested text regardless of its original source before it moves further through the pipeline.

![Raw ingested data with noise and errors removed producing clean data ready for use](../images/data-cleaning/1785844615616-397111152.png)

*This is exactly what data cleaning does: it removes noise and errors before the data moves further through the pipeline.*

---

## 1. Introduction

### 1.1 What is it?

Data cleaning removes noise errors and irrelevant clutter from raw extracted text leaving clean readable content ready for the rest of the ingestion pipeline.

Noise here means anything that is in the extracted text but is not part of what the document actually says. Examples are HTML tags and script code from web pages page numbers and running headers from PDFs cookie banners and menus and words broken across lines with a hyphen.

### 1.2 Why does it exist?

Data cleaning exists because raw text extracted from PDFs web pages OCR or APIs often contains formatting artifacts errors and clutter that would otherwise hurt retrieval quality.

### 1.3 Why should you learn it?

Every chunk you embed costs money and takes a slot in the context window. If a chunk is half navigation menu and half content its embedding is half wrong too. Clean input is one of the cheapest ways to improve retrieval quality and it is often skipped by teams who jump straight to tuning embeddings or prompts.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A messy disorganized desk makes it much harder to find an important document quickly even if that document is technically somewhere in the pile. Uncleaned noisy text creates this same kind of difficulty for a retrieval system trying to find relevant information.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their RAG system retrieves oddly formatted chunks full of leftover HTML tags and broken line breaks. Data cleaning solves this by stripping out this clutter before the text ever reaches chunking and embedding.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without data cleaning noise from the original source format tends to carry through the entire pipeline quietly degrading retrieval quality at every later stage.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Noise | Irrelevant clutter or artifacts left over from extraction |
| Boilerplate | Text repeated on every page such as menus footers copyright lines and running headers |
| HTML entity | An encoded character such as the nbsp entity (a non breaking space) that must be decoded back to a real character |
| De-hyphenation | Joining a word that a PDF split across two lines such as "with-" and "in" |
| Cleaning pipeline | A sequence of steps that removes noise from raw text |
| Source-specific cleaning | Cleaning steps tailored to the particular quirks of one data source type |

### 3.2 Fundamental principles

Raw text full of extra spaces HTML tags and broken lines goes through a cleaning pipeline. The result is clean readable text ready for the next steps in the ingestion process.

![Raw text full of extra spaces HTML tags and broken lines going through a cleaning pipeline producing clean readable text](../images/data-cleaning/1785785867865-361847121.png)

*This transformation from noisy raw text to clean text is exactly what data cleaning accomplishes for every source covered earlier in this module.*

### 3.3 Important components

- Raw extracted text carrying whatever noise its original source introduced.
- A cleaning pipeline applying a sequence of fixes to remove that noise.
- Clean output text ready for normalization and chunking in the steps ahead.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify common noise patterns in the raw extracted text like leftover tags or broken formatting.
> - Apply cleaning rules to strip out this noise systematically.
> - Check the cleaned text for readability and correctness.
> - Pass the cleaned text forward into normalization and chunking covered in upcoming lessons.

### 4.2 Internal processing

Common raw text issues include leftover HTML tags extra whitespace and broken line breaks and encoding errors or stray symbols each needing its own specific cleaning treatment.

![Common raw text issues including leftover HTML tags extra whitespace and broken line breaks and encoding errors or stray symbols](../images/data-cleaning/1785785869318-904317569.png)

*Recognizing these common categories of noise helps in designing cleaning rules that actually address the real problems present in extracted text.*

One rule matters more than the rest. Remove noise but keep structure. Paragraph breaks headings and list items tell the chunker in the next module where one idea ends and the next begins. So the cleaner should collapse runs of spaces and join lines that a PDF wrapped in the middle of a sentence but it should keep a blank line between paragraphs.

### 4.3 Data flow

Raw text flows in from whichever source produced it PDF web page OCR or API and clean text flows out ready for the shared steps that follow regardless of original source.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A PDF source needs fixing for broken line wraps repeated headers and page numbers. A web source needs stripping of HTML scripts menus and ads. Text from scanned pages (OCR) needs correcting for likely recognition mistakes such as 0 read as O. Each source type benefits from its own tailored cleaning steps.

![A PDF source needing broken line wrap fixes a web source needing HTML and ad stripping and an OCR source needing correction of likely OCR mistakes](../images/data-cleaning/1785785870749-71934302.png)

*This source-specific tailoring is exactly why a good cleaning pipeline often needs to know where its input text actually came from.*

### 5.2 Component interaction

- Data cleaning applies to text extracted through web crawling PDF parsing database ingestion and API ingestion covered earlier in this module.
- It feeds directly into text normalization covered in the next lesson that standardizes the cleaned text further.
- Clean text ultimately determines how well chunking covered in the next module can split content into meaningful pieces.

### 5.3 Scalability considerations

Cleaning rules need to run efficiently across potentially huge volumes of ingested text making simple well-tested rules preferable to slow overly complex ones.

### 5.4 Where it fits in production

Every production ingestion pipeline includes a data cleaning stage since skipping it tends to quietly degrade the entire system's retrieval quality.

---

## 6. Examples

### 6.1 Beginner example

Removing stray HTML tags entities and extra spaces from a short snippet. Note that tags are replaced with a space not an empty string. Otherwise "policy:

Refunds" would become "policy:Refunds".

```python
import html
import re

raw = "<p>Refund&nbsp;policy:</p><p>Refunds   take 5 days.</p>"
text = re.sub(r"<[^>]+>", " ", raw)
text = html.unescape(text)
text = re.sub(r"\s+", " ", text).strip()
print(text)
```

Output:

```text
Refund policy: Refunds take 5 days.
```

### 6.2 Intermediate example

A source-aware cleaner that picks rules by source type and refuses to trust a rule that removes too much. If more than half the text disappears the document is kept raw and flagged for review because that usually means a rule is wrong rather than the document being mostly noise.

```python
import re

def clean_web(text):
    text = re.sub(r"(?i)^(share this|subscribe now|accept cookies).*$", "", text, flags=re.M)
    return re.sub(r"\n{3,}", "\n\n", text).strip()

def clean_pdf(text):
    text = re.sub(r"(?m)^\s*Page \d+ of \d+\s*$", "", text)
    text = re.sub(r"(\w)-\n(\w)", r"\1\2", text)
    return re.sub(r"\n{3,}", "\n\n", text).strip()

CLEANERS = {"web": clean_web, "pdf": clean_pdf}

def clean_document(doc, max_removed=0.5):
    cleaned = CLEANERS.get(doc["source_type"], str.strip)(doc["text"])
    removed = 1 - len(cleaned) / max(len(doc["text"]), 1)
    if removed > max_removed:
        print(f"WARNING {doc['id']}: cleaning removed {removed:.0%} of the text, keeping raw for review")
        return {**doc, "needs_review": True}
    return {**doc, "text": cleaned, "raw_text": doc["text"]}

docs = [
    {"id": "faq-1", "source_type": "web", "text": "Accept cookies to continue\nEMI is available on orders above Rs 3000 with HDFC ICICI and SBI credit cards for 3 to 12 months.\nShare this page"},
    {"id": "hb-4", "source_type": "pdf", "text": "Page 4 of 9\nWarranty cov-\ners manufacturing defects for one year."},
    {"id": "promo", "source_type": "web", "text": "Subscribe now for offers\nOK"},
]
for doc in docs:
    result = clean_document(doc)
    print(result["id"], "->", repr(result["text"]))
```

Output:

```text
faq-1 -> 'EMI is available on orders above Rs 3000 with HDFC ICICI and SBI credit cards for 3 to 12 months.'
hb-4 -> 'Warranty covers manufacturing defects for one year.'
WARNING promo: cleaning removed 93% of the text, keeping raw for review
promo -> 'Subscribe now for offers\nOK'
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise RAG systems dedicate significant engineering effort to data cleaning since even small amounts of leftover noise across millions of ingested documents can meaningfully hurt overall retrieval quality.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working cleaning pipeline using only the Python standard library. clean_html drops scripts menus and footers and keeps block tags as paragraph breaks. clean_pdf_text removes lines repeated on every page and page numbers then rejoins hyphenated and wrapped lines.

```python
import html
import re
from collections import Counter
from html.parser import HTMLParser

class TextExtractor(HTMLParser):
    BLOCK_TAGS = {"p", "div", "li", "h1", "h2", "h3", "br", "tr"}
    SKIP_TAGS = {"script", "style", "nav", "footer"}

    def __init__(self):
        super().__init__()
        self.parts = []
        self.skip_depth = 0

    def handle_starttag(self, tag, attrs):
        if tag in self.SKIP_TAGS:
            self.skip_depth += 1
        elif tag in self.BLOCK_TAGS:
            self.parts.append("\n\n")

    def handle_endtag(self, tag):
        if tag in self.SKIP_TAGS and self.skip_depth:
            self.skip_depth -= 1

    def handle_data(self, data):
        if not self.skip_depth:
            self.parts.append(data)

def clean_html(raw_html):
    parser = TextExtractor()
    parser.feed(raw_html)
    return tidy_whitespace(html.unescape("".join(parser.parts)))

def clean_pdf_text(pages):
    line_counts = Counter(line.strip() for page in pages for line in set(page.splitlines()) if line.strip())
    repeated = {line for line, count in line_counts.items() if count == len(pages) and len(pages) > 1}
    kept = []
    for page in pages:
        lines = [l for l in page.splitlines() if l.strip() not in repeated and not re.fullmatch(r"\s*Page \d+( of \d+)?\s*", l)]
        kept.append("\n".join(lines))
    text = "\n".join(kept)
    text = re.sub(r"(\w)-\n(\w)", r"\1\2", text)
    text = re.sub(r"(?<!\n)\n(?!\n)", " ", text)
    return tidy_whitespace(text)

def tidy_whitespace(text):
    text = re.sub(r"[ \t ]+", " ", text)
    text = re.sub(r" *\n *", "\n", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()

web = "<html><script>track()</script><nav>Home | Login</nav><h2>Refund&nbsp;policy</h2><p>Refunds   take <b>5</b> days.</p><footer>Copyright 2026</footer></html>"
print(repr(clean_html(web)))

pdf_pages = [
    "Acme Retail Handbook\nReturns are accepted with-\nin 30 days of delivery.\n\nPage 1 of 2",
    "Acme Retail Handbook\nOpen boxes need a\nquality check first.\n\nPage 2 of 2",
]
print(repr(clean_pdf_text(pdf_pages)))
```

Output:

```text
'Refund policy\n\nRefunds take 5 days.'
'Returns are accepted within 30 days of delivery.\n\nOpen boxes need a quality check first.'
```

### 7.2 Code explanation

- The original version replaced tags with nothing and then turned every newline into a space. That glued words from neighbouring tags together and threw away all paragraph structure. It also left script text and HTML entities such as nbsp in place.
- TextExtractor is built on html.parser from the standard library. It skips the contents of script style nav and footer tags and inserts a blank line at block tags such as p h2 and li.
- clean_pdf_text treats any line that appears on every page as a running header and drops it along with Page N of M lines.
- The (\w)-\n(\w) rule joins words split at a line end. It will also join a real hyphenated word that happened to break at a line end such as well-known so review samples if your documents use many hyphenated terms.
- tidy_whitespace collapses spaces but keeps at most one blank line between paragraphs.

### 7.3 Best coding practices

- Test cleaning rules against real messy samples from every actual data source not just clean ideal examples.
- Keep a copy of the original raw text alongside the cleaned version supporting debugging if something goes wrong.
- Replace tags with whitespace instead of deleting them and keep paragraph breaks for the chunker.
- Measure how much text each rule removes and flag documents where cleaning removed far more than usual.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- BeautifulSoup and lxml for parsing HTML and removing tags cleanly.
- trafilatura and readability-lxml for pulling the main article text out of a web page and dropping menus and footers.
- The unstructured library whose cleaners module has helpers such as clean_extra_whitespace group_broken_paragraphs and replace_unicode_quotes.
- Python re for custom rules specific to your own sources.

### 8.2 Frameworks

Many document processing frameworks include built-in cleaning utilities as part of their ingestion pipeline.

### 8.3 Tools

Text diffing tools help compare raw and cleaned text side by side verifying that cleaning rules work as intended.

### 8.4 When to use each

Apply source-specific cleaning rules tailored to the particular quirks of each data source rather than relying on one generic rule set for everything.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes noise that would otherwise degrade chunking embedding and retrieval quality.
- Improves the overall readability and usefulness of ingested text.

### 9.2 Drawbacks

- Overly aggressive cleaning rules can accidentally remove meaningful content.
- Different sources need different cleaning approaches adding some upfront design effort.

### 9.3 Trade-offs

Messy uncleaned text tends to produce poor chunk boundaries and embeddings leading to weaker retrieval quality overall. Clean well-prepared text produces better chunk boundaries and embeddings leading to stronger retrieval quality.

![Messy uncleaned text producing poor chunk boundaries and embeddings leading to weaker retrieval and clean well-prepared text producing better chunk boundaries and embeddings leading to stronger retrieval](../images/data-cleaning/1785785872301-67729103.png)

*This direct chain from text quality through to final retrieval quality is exactly why data cleaning deserves real deliberate attention.*

### 9.4 Common mistakes

- Applying overly aggressive cleaning rules that strip out meaningful content along with the noise.
- Using the same generic cleaning rules for every source ignoring their different specific quirks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice treats data cleaning as a dedicated carefully tested stage rather than an afterthought bolted onto extraction.

### 10.2 Optimization techniques

Build cleaning rules incrementally testing each one against real samples before combining them into a full pipeline.

### 10.3 Performance recommendations

Regularly sample and review cleaned output catching new noise patterns introduced by new or changed data sources.

---

## 11. Real Company Usage

### 11.1 Google

The C4 dataset described in the 2019 T5 paper from Google is a well documented cleaning recipe for web text. It kept only lines ending in terminal punctuation. It dropped lines with fewer than three words and pages with fewer than five sentences. It removed pages containing a curly bracket (a sign of code) or lorem ipsum placeholder text and kept only one copy of any repeated three sentence span.

### 11.2 Microsoft

Azure AI Document Intelligence returns paragraphs from its layout model with roles such as pageHeader pageFooter and pageNumber. Pipelines use these roles to drop headers and footers instead of writing their own detection rules.

### 11.3 Hugging Face

The FineWeb dataset from Hugging Face used trafilatura to extract main text from Common Crawl pages and then applied filters adapted from C4 and earlier work. The full pipeline is published in its datatrove library.

### 11.4 Open source

Unstructured an open source document processing library ships ready made cleaning functions and is used inside the LangChain and LlamaIndex loaders for many file types.

### 11.5 Production architecture

A typical production ingestion pipeline applies source-specific cleaning immediately after extraction. It stores both the raw and cleaned text with a cleaner version number so documents can be re-cleaned when a rule changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a cleaning pipeline that handles noise specific to at least two different data source types.

### 12.2 Step-by-step implementation

1. Gather sample raw text from a PDF source and a web source.
2. Identify the specific noise patterns present in each.
3. Write cleaning rules tailored to each source's specific issues.
4. Compare the cleaned output against the original raw text to confirm the noise was removed without losing real content.

### 12.3 Production-ready approach

A production-ready approach maintains source-specific cleaning rules testing and updating them as new noise patterns get discovered over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a cleaning rule that is too aggressive accidentally stripping out meaningful words along with actual noise.

### 13.2 Debugging techniques

If retrieval quality seems off inspect a sample of cleaned text directly checking for both leftover noise and accidentally removed content.

### 13.3 Monitoring

Monitor the length and structure of cleaned text over time watching for signs a cleaning rule is behaving unexpectedly.

### 13.4 Logging

Log a sample of raw and cleaned text pairs for each source supporting easier review and debugging of cleaning rules.

### 13.5 Security

Cleaning is a good place to catch content that should not reach the index. Web pages can hide text from human readers (for example white text or display:none elements) that carries instructions aimed at the LLM which is a form of prompt injection. Drop hidden elements where you can and run a check for personal data such as phone numbers and PAN or Aadhaar numbers before the text is embedded.

### 13.6 Cost optimization

Keep cleaning rules simple and efficient since they need to run across potentially very large volumes of ingested text.

---

## 14. Summary

### 14.1 Key takeaways

- Data cleaning removes noise errors and clutter from raw extracted text.
- Different sources need different tailored cleaning approaches.
- Clean text directly improves chunking embedding and retrieval quality downstream.

### 14.2 Important points to remember

- Overly aggressive cleaning can accidentally remove meaningful content.
- Data cleaning applies to every source type covered earlier in this module.
- The next lesson covers text normalization standardizing text into a consistent form.

### 14.3 Quick revision

Data cleaning removes noise errors and clutter from raw extracted text regardless of its original source directly improving downstream retrieval quality. The next lesson covers text normalization that takes this cleaned text one step further standardizing it into a consistent predictable form.

