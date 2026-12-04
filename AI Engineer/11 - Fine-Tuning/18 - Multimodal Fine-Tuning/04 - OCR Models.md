# OCR Models

*AI Engineer › Fine-Tuning › Multimodal Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/ocr-models

The previous lesson covered visual question answering where a model answers a question about an image. This lesson covers OCR models. OCR stands for optical character recognition. These models read the text inside an image and output it as plain text. You will see why and how to fine-tune them for documents such as Indian invoices and forms.

![An image containing text fine-tuned to read and extract that text with the model outputting the text found in the image](../images/ocr-models/1785873393500-641640606.png)

*This is exactly what OCR fine-tuning does: it trains a model to read text appearing within an image and output that text accurately.*

---

## 1. Introduction

### 1.1 What is it?

An OCR model takes an image of text and returns the characters it sees. The image may be a scanned page or a photo of a bill or a line of handwriting. Classic OCR engines such as Tesseract first find text regions and then recognise characters line by line. Modern OCR models are transformers. TrOCR pairs a vision encoder with a text decoder. Document VLMs such as Donut and Qwen-VL and Florence-2 can read a whole page and even return structured output.

Fine-tuning an OCR model means training it on images of your own documents paired with the correct text. After training it reads your fonts and layouts and scripts and scan quality much better.

### 1.2 Why does it exist?

A huge amount of information in India still lives on paper or in scanned PDFs. Examples are GST invoices and land records and hospital reports and handwritten forms. Without OCR none of it can be searched or fed to an LLM or stored in a database. General OCR works well on clean English print. It often fails on faded thermal receipts and stamps and mixed Hindi and English and handwriting. That is where fine-tuning helps.

### 1.3 Why should you learn it?

OCR is usually the first step of any document AI pipeline. If OCR makes errors every later step inherits them. That includes NER and RAG and LLM extraction. One wrong digit in a GSTIN or an account number can break an automated workflow. Knowing how to measure and improve OCR accuracy is a core document AI skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A clerk in a government office types old land records into a computer. She reads each line carefully and checks unclear digits twice. Over time she learns the handwriting of the patwari who wrote most of them. A fine-tuned OCR model learns the same thing. It gets better at the specific handwriting and stamps and formats it sees most often.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An accounts team processes 50000 vendor invoices a month. Many are phone photos of printed bills with GST numbers and HSN codes and amounts. Off the shelf OCR confuses O with 0 and 1 with l. It also misreads the faded totals on thermal paper. Each error means a manual correction. Fine-tuning an OCR model on a few thousand labeled invoice lines cuts the error rate. Far fewer invoices then need a human.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> VQA answered one question about an image. OCR reads all the text exactly. The output is a transcript rather than an answer. Many document questions are really OCR plus reasoning. So a strong OCR step makes document VQA and extraction much more reliable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| OCR | Optical character recognition. Turning text in an image into machine readable text |
| Text detection | Finding where text is in the image as boxes or polygons |
| Text recognition | Reading the characters inside one detected region |
| CER | Character error rate. Character edits needed to fix the output divided by characters in the true text |
| WER | Word error rate. The same idea counted in words |
| TrOCR | A transformer OCR model from Microsoft with an image encoder and a text decoder. It reads one text line at a time |
| OCR-free document model | A model such as Donut or a document VLM that reads a page and outputs text or JSON with no separate OCR engine |

### 3.2 Fundamental principles

VQA returns a short answer chosen by the model. OCR must return every character exactly as printed. There is no room for paraphrase. Rs 1,180 read as Rs 1,108 is a serious error even though it looks close. This is why OCR is measured with edit distance metrics.

![VQA answering a specific question about an image compared with OCR extracting all readable text from an image](../images/ocr-models/1785873395617-440527663.png)

*This comparison is exactly why OCR and visual question answering though both multimodal tasks serve different practical purposes.*

Classic pipelines split OCR into detection and recognition. End to end models read a full page in one pass. Line level recognisers such as TrOCR are simple to fine-tune and very accurate on cropped lines. Page level VLMs handle layout and tables but cost more per page.

### 3.3 Important components

- Text detection for line level pipelines. This can be a detector model or the layout step of an OCR engine.
- A recognition model such as TrOCR or a document VLM.
- Training pairs of image crops or pages with exact transcripts.
- Augmentation such as blur and rotation and low contrast and JPEG noise so the model sees real world quality.
- Evaluation with CER and WER on held out real images. Field level accuracy matters for key values such as totals and IDs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect real document images from production in the same quality users send.
> - Crop text lines or keep full pages depending on the model. Write exact transcripts.
> - Measure the base model's CER and WER on a held out set.
> - Fine-tune with augmentation. Labels are token ids of the transcript with padding set to -100.
> - Measure again overall and on key fields such as GSTIN and totals.
> - Add format checks such as the GSTIN checksum and route failures to review.

### 4.2 Internal processing

In TrOCR a ViT style encoder splits the line image into patches and encodes them. A text decoder then generates the transcript one token at a time while attending to those patch vectors. Training uses teacher forcing. The decoder sees the correct previous tokens and the loss is cross entropy on each next token. Document VLMs work the same way but read whole pages and place image tokens before a text prompt.

![Images paired with correct text content used to fine-tune a vision-language model learning to recognize and transcribe characters extracting new images](../images/ocr-models/1785873397236-656589089.png)

*This flow is exactly how OCR fine-tuning teaches a model to reliably read and extract text from images.*

### 4.3 Data flow

Common uses include invoices and receipts and KYC documents and bank statements and handwritten forms and signboards. Each has its own challenges. Receipts fade. KYC photos have glare. Forms mix printed labels with handwriting. Many Indian documents mix Devanagari or other Indic scripts with English.

![Common OCR use cases including digitizing scanned documents or receipts and reading text in photos of signs or labels](../images/ocr-models/1785873398754-606853874.png)

*This is exactly the kind of practical application OCR fine-tuning is used for in real projects.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Images are uploaded and cleaned up. Pre-processing fixes rotation and crops the page and increases contrast. The fine-tuned OCR model produces text with a confidence score. Post-processing applies format rules. The text then goes to NER or an LLM for extraction or into a search index for RAG.

![A vision-language model plus OCR training data fine-tuned to recognize and transcribe text deployed for document digitization or text extraction](../images/ocr-models/1785873400421-749127334.png)

*This end-to-end view is exactly how OCR fine-tuning fits into building a practical document digitization or text extraction system.*

### 5.2 Component interaction

- Visual question answering from the previous lesson often depends on OCR quality for document questions.
- Named entity recognition from the previous module can run on OCR text to pull out names and amounts.
- RAG systems from earlier in this course can index OCR text so scanned documents become searchable.
- The next lesson covers speech models which turn audio into text the way OCR turns images into text.

### 5.3 Scalability considerations

Line level models are fast and run well on GPUs in large batches. Page level VLMs cost more because each page becomes many image tokens. At high volume use a cheap OCR engine first. Send only low confidence pages to the expensive model.

### 5.4 Where it fits in production

OCR is the first model in most document AI systems. It runs right after upload and before extraction or classification or indexing. Its confidence scores decide which documents can flow straight through and which need a human.

---

## 6. Examples

### 6.1 Beginner example

Run Tesseract on five photos of bills and compute CER against hand typed transcripts with the code in section 7.1. Note which characters are most often confused.

### 6.2 Intermediate example

Crop 2000 text lines from real invoices and transcribe them. Fine-tune trocr-base-printed with the script in section 7.1. Compare CER on 200 held out lines before and after.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An expense app reads photographed restaurant and fuel bills. A general OCR engine handles the clean ones. Bills where the model's confidence is low or the total fails a sum check go to a fine-tuned document model trained on thousands of labeled Indian bills. The few that still fail go to a human. Over time the corrections are added to the training set.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block computes CER and WER with edit distance. It runs offline.

```python
def edit_distance(ref, hyp):
    prev = list(range(len(hyp) + 1))
    for i in range(1, len(ref) + 1):
        cur = [i] + [0] * len(hyp)
        for j in range(1, len(hyp) + 1):
            cost = 0 if ref[i - 1] == hyp[j - 1] else 1
            cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost)
        prev = cur
    return prev[-1]

def cer(ref, hyp):
    return edit_distance(ref, hyp) / len(ref)

def wer(ref, hyp):
    return edit_distance(ref.split(), hyp.split()) / len(ref.split())

if __name__ == "__main__":
    truth = "GSTIN 27AAPFU0939F1ZV Total Rs 1180.00"
    ocr_a = "GSTIN 27AAPFUO939F1ZV Total Rs 1180.00"
    ocr_b = "GSTIN 27AAPFU0939F1ZV Total Rs1180.00"

    for name, hyp in [("ocr_a", ocr_a), ("ocr_b", ocr_b)]:
        print(f"{name}: CER={cer(truth, hyp):.3f} WER={wer(truth, hyp):.3f}")
```

Output:

```text
ocr_a: CER=0.026 WER=0.200
ocr_b: CER=0.026 WER=0.400
```

Both outputs have one character error out of 38 so CER is the same. ocr_a has one wrong word out of 5. ocr_b lost a space so Rs and 1180.00 merge into one wrong word and one word goes missing. WER doubles. Notice too that ocr_a looks almost right to the eye. Yet the GSTIN now has the letter O instead of the digit 0 and is invalid. Always check key fields on their own.

The second block fine-tunes TrOCR on cropped text lines with a plain PyTorch loop and then reads a new line. It downloads the model and expects your own line images.

```python
import torch
from PIL import Image
from transformers import TrOCRProcessor, VisionEncoderDecoderModel

MODEL = "microsoft/trocr-base-printed"
processor = TrOCRProcessor.from_pretrained(MODEL)
model = VisionEncoderDecoderModel.from_pretrained(MODEL)
model.config.decoder_start_token_id = processor.tokenizer.cls_token_id
model.config.pad_token_id = processor.tokenizer.pad_token_id

train_rows = [
    ("line_0001.png", "GSTIN 27AAPFU0939F1ZV"),
    ("line_0002.png", "Total Rs 1180.00"),
]

def make_batch(rows):
    images = [Image.open(path).convert("RGB") for path, _ in rows]
    pixel_values = processor(images=images, return_tensors="pt").pixel_values
    labels = processor.tokenizer([text for _, text in rows], padding=True,
                                 return_tensors="pt").input_ids
    labels[labels == processor.tokenizer.pad_token_id] = -100
    return pixel_values, labels

optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(5):
    pixel_values, labels = make_batch(train_rows)
    loss = model(pixel_values=pixel_values, labels=labels).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    print(epoch, round(loss.item(), 4))

model.eval()
pixel_values = processor(images=Image.open("line_0003.png").convert("RGB"), return_tensors="pt").pixel_values
generated = model.generate(pixel_values, max_new_tokens=40)
print(processor.batch_decode(generated, skip_special_tokens=True)[0])
```

### 7.2 Code explanation

- edit_distance is the classic Levenshtein dynamic programme. It counts insertions and deletions and substitutions. It works on strings for CER and on lists of words for WER.
- TrOCRProcessor bundles an image processor that resizes and normalises the image and a tokenizer for the transcript.
- decoder_start_token_id and pad_token_id must be set on the model config. The model uses them to shift labels into decoder inputs.
- Padding positions in labels are set to -100 so they are ignored by the loss.
- model.generate reads a new image. batch_decode with skip_special_tokens=True returns the clean text.

### 7.3 Best coding practices

- Test on real production images and not only on synthetic or clean scans.
- Track CER for key fields such as amounts and IDs separately from the whole page.
- Keep transcripts exact. Do not fix spelling mistakes that are really printed on the document.
- Use augmentation that matches your real noise such as blur and skew and shadows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Tesseract which is a classic open source OCR engine with models for many scripts including Hindi and Tamil and Bengali.
- PaddleOCR and EasyOCR which provide deep learning detection and recognition with many languages.
- Hugging Face Transformers with TrOCR and Donut and document VLMs.
- docTR which is an end to end OCR library with detection and recognition models.

### 8.2 Frameworks

For VLM based OCR the same LoRA recipes from the previous lesson apply. Replace the question with an instruction such as read all text on this page and the answer with the transcript. For line level OCR a plain PyTorch loop or the Seq2SeqTrainer is enough.

### 8.3 Tools

Label Studio supports drawing boxes and typing transcripts. Synthetic data generators can render text in many fonts onto noisy backgrounds. This helps when real labeled lines are scarce but must be mixed with real images.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Clean printed English pages | Tesseract or a hosted OCR API |
| Many Indian scripts and layouts | PaddleOCR or a fine-tuned model trained on those scripts |
| Fixed format lines such as invoice fields | Fine-tuned TrOCR on cropped lines |
| Complex layouts and tables needing structured output | A document VLM or Donut style model fine-tuned to output JSON |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns paper and scans into searchable and processable text.
- Fine-tuning gives large accuracy gains on your specific documents.
- Confidence scores let you automate easy cases and review only hard ones.

### 9.2 Drawbacks

- Poor photos and handwriting and stamps still cause errors.
- Exact transcripts are slow to label.
- Page level VLMs can hallucinate text that is not on the page. That is dangerous for numbers.

### 9.3 Trade-offs

Line level OCR is cheap and precise but needs a detection step and loses layout. Page level VLMs keep layout and can output JSON directly but cost more and may invent text. Many teams combine them. They use classic OCR for text and a VLM for layout and hard cases. Rules cross check the two.

### 9.4 Common mistakes

- Training only on clean scans while users upload phone photos.
- Reporting average CER and ignoring errors in critical fields.
- Letting a VLM read numbers with no format or sum checks.
- Mixing train and test images from the same document.

---

## 10. Best Practices

### 10.1 Industry standards

Report CER and WER on a held out set of real documents. Also report field accuracy for key values. Split data by document so lines from one page never appear in both train and test.

### 10.2 Optimization techniques

Pre-process images. Deskew them and crop to the document and fix contrast. Fine-tune on your hardest real samples first. Add format rules such as GSTIN and PAN and IFSC patterns to catch and correct common confusions like O and 0.

### 10.3 Performance recommendations

Track CER by document type and by source such as scanner or phone or WhatsApp forward. Drops usually come from one source. Fix that source with targeted training data.

---

## 11. Real Company Usage

### 11.1 Google

Google Lens and the Cloud Vision API offer text detection in many languages. Google's Document AI adds parsers for invoices and other forms. Google also sponsored Tesseract development for years.

### 11.2 OpenAI

OpenAI's vision capable GPT models can transcribe text from images when asked. They are general models and not dedicated OCR engines. Important numbers should still be validated.

### 11.3 Meta Nougat

Meta AI released Nougat. It is an OCR-free transformer that converts scientific PDF pages into markup text including maths formulas.

### 11.4 Naver Clova Donut

Naver Clova released Donut which is an OCR-free document understanding transformer. It reads a document image and directly outputs structured JSON such as receipt fields. It can be fine-tuned with Hugging Face Transformers.

### 11.5 Amazon Textract

Amazon Textract extracts text and forms and tables from scanned documents. It also has an AnalyzeExpense API for invoices and receipts.

### 11.6 Microsoft

Microsoft Research created TrOCR which is used in section 7.1. Azure AI Document Intelligence offers OCR and prebuilt invoice and receipt models. It also supports custom models trained on your own labeled documents.

### 11.7 Production architecture

A typical pipeline has upload and quality checks and pre-processing. Then OCR with confidence scores. Then format rules and field extraction. Then a review queue. Corrected outputs become the next round of training data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an invoice line reader. Collect 300 photos of real bills and crop the GSTIN and total lines. Transcribe them and fine-tune TrOCR. Measure CER and field accuracy before and after. Add a GSTIN format check.

### 12.2 Step-by-step implementation

1. Crop and transcribe 300 key lines and split them by bill into train and test.
2. Run Tesseract and the base TrOCR on the test lines and compute CER with section 7.1 code.
3. Fine-tune TrOCR on the train lines with simple augmentation.
4. Compute CER and exact field accuracy again.
5. Add a regex for GSTIN and see how many remaining errors it catches.

### 12.3 Production-ready approach

Pin model versions. Pre-process every image. Return text with confidence. Validate key fields. Send failures to review. Retrain on reviewed data each quarter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include images rotated by EXIF data and never corrected. Another is labels with trailing spaces or different Unicode forms of the same Devanagari text which inflate CER. A third is the decoder start token not being set so the fine-tuned model outputs nothing useful.

### 13.2 Debugging techniques

Print the worst 20 lines by CER with their images. Group errors into confused characters and missed lines and wrong order and hallucinated text. Each group has a different fix.

### 13.3 Monitoring

Track mean confidence and the share of documents sent to review and the rate of field validation failures. A rise usually means a new document template or a new image source.

### 13.4 Logging

Log document ids and model versions and confidence and validation results. Avoid logging full OCR text of identity documents. Store it only where access is controlled.

### 13.5 Security

OCR inputs often include Aadhaar and PAN and bank details. Mask Aadhaar numbers as required. Restrict access to images and transcripts. Follow the Digital Personal Data Protection Act 2023. Text in images can also carry prompt injection when OCR output goes into an LLM. Treat it as data and not instructions.

### 13.6 Cost optimization

Use a cheap engine for clean pages and a fine-tuned or VLM model only for hard ones. Crop to the fields you need instead of reading whole pages.

---

## 14. Summary

### 14.1 Key takeaways

- OCR models turn text in images into machine readable text.
- Fine-tuning on your own documents fixes fonts and scripts and quality issues general OCR misses.
- Measure CER and WER and check key fields on their own.
- Combine models with pre-processing and format rules and review.

### 14.2 Important points to remember

- Train and test on real images from production.
- Set decoder_start_token_id and pad labels with -100 when fine-tuning TrOCR.
- The next lesson covers speech models which turn audio into text.

### 14.3 Quick revision

OCR models read text inside images. Classic pipelines detect then recognise while OCR-free models read whole pages. Fine-tune on exact transcripts of your own documents and measure CER and WER and field accuracy. The next lesson covers speech models.

