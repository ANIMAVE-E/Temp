# OCR

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/ocr

The previous lesson covered pose estimation which locates keypoints on a person's body. This lesson covers OCR which locates and reads text inside images. It is the last task in this Computer Vision Tasks module.

![An image containing text with regions located and recognized producing extracted readable text](../images/ocr/1785843514024-31952512.png)

*This is exactly what OCR does: it locates and reads text that appears within an image.*

---

## 1. Introduction

### 1.1 What is it?

OCR stands for optical character recognition. It reads text out of an image and turns pixels that look like letters into real text that a program can search and copy and edit. The input can be a scanned page or a phone photo of a bill or a screenshot or a number plate.

### 1.2 Why does it exist?

A scanned document or a photo contains no real text at all. It only contains pixels arranged to look like writing. Something has to find where the text is and recognise each character before any software can use it. OCR is that something.

### 1.3 Why should you learn it?

OCR is everywhere in Indian products. Apps read PAN and Aadhaar cards during KYC. Expense apps read printed bills. Toll and parking systems read number plates. Modern OCR is also a neat example of a CNN working together with a sequence model and it unlocks scanned documents for search and RAG systems that later courses cover.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When you look at a photo of a handwritten note you see letters even though the photo itself holds only coloured dots. Your eyes first spot where the lines of writing are and then read each line. OCR gives a computer the same two step ability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company has years of paper records that were scanned into PDFs but standard PDF parsing returns nothing useful since those scans are really just images. OCR solves this by actually reading the text out of those scanned images.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without OCR scanned records and photographed bills and signboards would stay as pictures. Nobody could search them or copy text from them or feed them into other software. Typing them by hand does not scale to millions of pages.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| OCR | Optical character recognition. Reading text out of an image |
| Text detection | Finding the regions of an image that contain words or lines of text |
| Text recognition | Converting one cropped text region into a string of characters |
| CTC | Connectionist Temporal Classification. A loss and decoding method that lets a model output text without knowing where each character starts |
| Confidence score | How certain the engine is about a recognised word |
| CER and WER | Character error rate and word error rate. Edit distance to the true text divided by its length |
| Scan quality | Resolution and contrast and skew of the image which strongly affect accuracy |

### 3.2 Fundamental principles

A modern OCR system works in two stages. A text detector finds every word or line in the image and returns a box or polygon for each. A text recognizer then reads each cropped region left to right and outputs characters with a confidence score.

![A scanned page as just an image going through an OCR engine that recognizes characters producing actual searchable text](../images/ocr/1785785598413-528645812.png)

*This recognition step is exactly what turns a picture of a page into text that software can search and edit.*

### 3.3 Important components

- Preprocessing such as converting to grayscale and fixing contrast and straightening skewed scans.
- A text detection model such as EAST or DBNet or CRAFT that finds text regions.
- A text recognition model such as a CRNN that reads one region at a time.
- Post processing that fixes common mistakes using a dictionary or language model and rebuilds reading order and layout.
- A confidence score for each word so uncertain results can be checked.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Clean the image by converting it to grayscale and fixing contrast and straightening any skew.
> - Run text detection to find every word or line and its position.
> - Crop each region and run text recognition to read its characters.
> - Put the words back in reading order and attach a confidence score to each.
> - Send low confidence words for review and pass the rest to the application.

### 4.2 Internal processing

A classic recognizer is the CRNN. A CNN turns the cropped text line into a sequence of feature columns from left to right. A recurrent layer reads that sequence so each column knows its neighbours. The model then predicts one character or a special blank symbol for every column. Because a single letter can span several columns the raw output looks like HH-ELL-LOO. CTC decoding merges repeated characters and removes blanks to give HELLO. A blank between the two L columns is what keeps the double L. Tesseract 4 and later use an LSTM recognizer built on the same idea. Newer models such as TrOCR from Microsoft use a transformer encoder and decoder instead.

Recognition quality drops quickly with poor input. Blur and low resolution and skew and shadows all hurt accuracy. A clear high resolution scan usually gives accurate results while a blurry or tilted photo gives many errors.

![A clear high-resolution scan producing accurate OCR and a blurry or skewed scan producing error-prone OCR](../images/ocr/1785785599880-212709573.png)

*This sensitivity to scan quality is one of the most important practical factors to manage when relying on OCR.*

### 4.3 Data flow

An image flows through preprocessing and then the detector which outputs boxes. Each box is cropped and resized to a fixed height and sent to the recognizer. The recognizer outputs characters and confidence scores. The final result is a list of words with their positions and scores ready for search or form filling or manual review.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

OCR applies to scanned paper documents and photos of whiteboards or signs and screenshots containing text. Each source needs slightly different preprocessing. Scans need deskewing while photos of signs need text detection that handles curved and tilted words.

![OCR applying to scanned paper documents photos of whiteboards or signs and screenshots with text](../images/ocr/1785785601531-537548449.png)

*This range of sources shows how broadly useful OCR is for turning image based content into usable text.*

### 5.2 Component interaction

- Text detection works like the object detection lesson from earlier in this module but the objects are words or lines.
- Text recognition combines a CNN backbone from earlier modules with sequence modelling that the Sequence Models and RNN modules explain in depth.
- Document AI systems combine OCR with layout analysis to find tables and fields and reading order.
- The next module starts with R-CNN which begins a detailed look at the object detection models used across vision tasks including text detection.

### 5.3 Scalability considerations

OCR is more compute heavy than reading text from a digital file because it runs a detector and a recognizer on every page. Run it only on pages that have no embedded text layer. Batch pages on a GPU for deep learning engines. Tesseract runs on CPU and scales well by processing many pages in parallel.

### 5.4 Where it fits in production

Production pipelines first check whether a document already has real text. Only image pages and photos go through OCR. The output is stored with word positions so a viewer can highlight the matched words on the original page.

---

## 6. Examples

### 6.1 Beginner example

See how a recognizer turns per column predictions into text. The code fakes the output of a CRNN for 11 columns over a tiny alphabet with a blank symbol. CTC greedy decoding merges repeats and drops blanks. The code then measures OCR quality with character error rate which is the standard metric.

```python
import numpy as np

alphabet = ["-", "E", "L", "O", "H"]

frame_predictions = ["H", "H", "-", "E", "L", "L", "-", "L", "O", "O", "-"]
probs = np.full((len(frame_predictions), len(alphabet)), 0.02)
for t, ch in enumerate(frame_predictions):
    probs[t, alphabet.index(ch)] = 0.92

def ctc_greedy_decode(probs):
    best = probs.argmax(axis=1)
    text, previous = [], None
    for idx in best:
        if idx != previous and alphabet[idx] != "-":
            text.append(alphabet[idx])
        previous = idx
    return "".join(text)

print("Per frame:", "".join(alphabet[i] for i in probs.argmax(axis=1)))  # HH-ELL-LOO-
print("Decoded:", ctc_greedy_decode(probs))  # HELLO

def edit_distance(a, b):
    d = np.arange(len(b) + 1)
    for i, ca in enumerate(a, 1):
        prev, d[0] = d[0], i
        for j, cb in enumerate(b, 1):
            prev, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, prev + (ca != cb))
    return int(d[-1])

truth = "INVOICE 2025"
ocr_output = "lNV0ICE 2O25"
errors = edit_distance(ocr_output, truth)
print("Character errors:", errors)  # 3
print("CER:", round(errors / len(truth), 3))  # 0.25

```

The decoder turns HH-ELL-LOO- into HELLO. The blank between the two L groups is what keeps the double letter. The second part compares an OCR output with the true text. The output mixes up l with I and 0 with O and O with 0. Those three substitutions give a CER of 0.25 on a 12 character string. Look alike characters are the most common OCR errors which is why invoice and ID pipelines validate fields with patterns.

### 6.2 Intermediate example

Process a folder of scanned bills through OCR and pull out the total amount and date with regular expressions. Flag any page whose average confidence is low or whose fields fail validation so a person can check it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Government and healthcare organisations use OCR to digitise decades of paper records so they can be searched for the first time. Banks and fintech apps use it to read ID cards and cheques during onboarding.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs Tesseract on a scanned page. It needs the Tesseract program installed on the machine and the pytesseract and Pillow packages. For Hindi text install the Hindi language data and pass lang='hin' or lang='eng+hin'.

```python
import pytesseract
from PIL import Image, ImageOps

def run_ocr(image_path, min_conf=60):
    image = Image.open(image_path).convert("L")
    image = ImageOps.autocontrast(image)

    text = pytesseract.image_to_string(image, lang="eng")
    data = pytesseract.image_to_data(image, lang="eng",
                                     output_type=pytesseract.Output.DICT)

    words = [(w, float(c)) for w, c in zip(data["text"], data["conf"])
             if w.strip() and float(c) >= 0]
    confs = [c for _, c in words]
    average = sum(confs) / len(confs) if confs else 0.0
    low = [w for w, c in words if c < min_conf]
    return {"text": text, "confidence": average, "low_confidence_words": low}

result = run_ocr("scanned_page.png")
print("Extracted text:", result["text"][:100])
print("Average confidence:", round(result["confidence"], 1))
print("Words to review:", result["low_confidence_words"])

```

### 7.2 Code explanation

- convert('L') turns the image to grayscale and autocontrast stretches faint text so it stands out.
- image_to_string runs detection and recognition and returns the full text.
- image_to_data returns one entry per word with its position and confidence. Rows for whole blocks and lines have confidence -1 and empty text so the code skips them.
- The average is computed only over real words and the code handles a page with no words safely.
- Words below min_conf are returned separately for review.

### 7.3 Best coding practices

- Preprocess images by straightening skewed scans and fixing contrast before OCR.
- Scan at around 300 DPI because very low resolution text loses the strokes that separate similar letters.
- Always check confidence scores and flag low confidence results for review.
- Validate extracted fields with patterns such as date formats or PAN number format.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Tesseract is a free open source engine with support for over 100 languages including Hindi and other Indian scripts.
- EasyOCR and PaddleOCR and docTR are open source deep learning OCR libraries with separate detection and recognition models.
- Cloud services such as Google Cloud Vision and Amazon Textract and Azure AI Document Intelligence add layout and table and form extraction.
- Vision language models can also read text from images and answer questions about documents but they can invent text so their output still needs checks.

### 8.2 Frameworks

Document processing frameworks such as unstructured and docling detect image pages and run OCR on them automatically before splitting the text for search or RAG.

### 8.3 Tools

OpenCV and Pillow handle preprocessing such as grayscale conversion and thresholding and deskewing. Labelling tools let annotators draw text boxes and type the correct text to build training and test sets.

### 8.4 When to use each

Use Tesseract for clean printed scans on a budget. Use EasyOCR or PaddleOCR for photos and scene text. Use a cloud document service when you need tables and forms and handwriting at high accuracy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unlocks scanned and photographed content that would otherwise be completely unusable.
- Provides confidence scores that help identify potentially unreliable extractions.

### 9.2 Drawbacks

- Accuracy depends heavily on scan quality and resolution and orientation.
- Handwriting and stylised fonts and curved text remain much harder than clean print.
- OCR is more expensive than extracting text that already exists in a digital file.

### 9.3 Trade-offs

High confidence OCR output can be trusted directly while low confidence output should be flagged for review rather than used blindly.

![OCR output having a confidence score per word with high confidence being trusted and low confidence being flagged for review](../images/ocr/1785785602998-576864978.png)

*This confidence-based filtering is exactly how a production system can manage OCR's occasional unreliability responsibly.*

### 9.4 Common mistakes

- Trusting OCR output without checking confidence scores.
- Skipping preprocessing which is often the cheapest way to improve accuracy.
- Running OCR on digital PDFs that already contain real text.
- Using the wrong language setting so Hindi or mixed script text comes out as garbage.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice preprocesses images before OCR and reviews low confidence words rather than trusting raw output. Accuracy is reported as CER and WER on a labelled sample of real documents.

### 10.2 Optimization techniques

Improve scan resolution and correct skew before running OCR. These steps often help more than any engine setting. For a narrow domain such as one bill format fine tuning the recognizer on a few thousand labelled crops gives a large gain.

### 10.3 Performance recommendations

Sample and manually verify OCR output regularly especially for documents where mistakes are costly such as invoices and medical records.

---

## 11. Real Company Usage

### 11.1 Google

Google Lens reads and translates text from the phone camera. Google has also led development of the open source Tesseract engine since 2006.

### 11.2 Amazon

Amazon Textract is an AWS service that extracts text and tables and form fields from scanned documents.

### 11.3 Microsoft

Microsoft offers the Read OCR model in Azure AI Vision and Azure AI Document Intelligence. Microsoft researchers also published TrOCR a transformer based recognizer.

### 11.4 Meta

Facebook described Rosetta in 2018 a system that detects and recognises text in images posted on its platform at very large scale.

### 11.5 Apple

Apple added Live Text in iOS 15 so users can select and copy text from any photo directly on the device.

### 11.6 Tesseract

Tesseract began at HP in the 1980s and was open sourced in 2005. Version 4 added an LSTM based recognizer and it remains one of the most used free OCR engines.

### 11.7 Production architecture

A typical production system checks whether each page has real text and routes image pages through OCR. It stores words with positions and confidence and sends low confidence pages to a review queue before the text joins the rest of the pipeline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a bill reader that extracts the date and the total amount from photos of printed bills.

### 12.2 Step-by-step implementation

1. Collect ten photos or scans of printed bills and type the correct date and total for each.
2. Run them through an OCR engine after grayscale and contrast preprocessing.
3. Extract the date and total with regular expressions and compare with your typed values.
4. Compute the CER of the full text and list which characters were most often confused.

### 12.3 Production-ready approach

A production ready approach preprocesses every image and checks confidence scores automatically. It validates extracted fields and routes failures to a human review queue. It tracks CER on a labelled sample over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is running OCR on a blurry or skewed image without any preprocessing which produces many errors. Another is averaging confidence over the block and line rows that Tesseract marks with -1.

### 13.2 Debugging techniques

If OCR output looks garbled check the input first. Look at the scan quality and the rotation and the language setting. Then check whether detection found the right regions by drawing the word boxes on the image.

### 13.3 Monitoring

Monitor average confidence and the share of pages sent to review. A sudden rise often means a new scanner or a new document format.

### 13.4 Logging

Log confidence scores and word boxes with the extracted text so uncertain extractions can be traced back and reviewed later.

### 13.5 Security

Scanned documents often contain personal data such as ID numbers and addresses. Protect them exactly like the paper originals and mask sensitive fields in logs.

### 13.6 Cost optimization

Apply OCR only to pages that have no real text layer. Downscale very large photos to a sensible resolution and cache results so the same document is never processed twice.

---

## 14. Summary

### 14.1 Key takeaways

- OCR reads text out of images in two stages of detection and recognition.
- Recognizers such as CRNN predict a character or blank per column and CTC decoding turns that into text.
- Scan quality strongly affects accuracy and preprocessing is the cheapest fix.
- CER and WER measure accuracy and confidence scores flag words that need review.

### 14.2 Important points to remember

- Look alike characters such as 0 and O or 1 and l cause most errors.
- Run OCR only on image content not on digital documents that already have text.
- The next lesson starts the Object Detection Models module with R-CNN.

### 14.3 Quick revision

OCR reads text from images by first detecting text regions and then recognising the characters in each one. Accuracy depends heavily on scan quality and is measured with CER and WER. The next lesson begins the Object Detection Models module with R-CNN.

