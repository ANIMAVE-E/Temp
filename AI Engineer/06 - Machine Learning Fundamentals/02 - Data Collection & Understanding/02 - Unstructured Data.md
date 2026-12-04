# Unstructured Data

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/unstructured-data

The previous lesson covered structured data that fits neatly into rows and columns. This lesson covers the other broad shape of data: unstructured data that does not fit that neat form at all.

![Text images audio and video with no fixed rows or columns](../images/unstructured-data/1785841408876-557860867.png)

*This is exactly what unstructured data is: information that does not fit neatly into rows and columns.*

---

## 1. Introduction

### 1.1 What is it?

Unstructured data is information that has no predefined schema of named and typed fields. Examples are free text and images and audio and video. A photo is stored as a grid of pixel numbers but no single pixel position means the same thing across photos the way an age column does. That missing fixed meaning is what makes it unstructured.

### 1.2 Why does it exist?

Most real-world information like a customer review or a photo was never designed to fit into rows and columns. Unstructured data exists because this is how most information naturally occurs.

### 1.3 Why should you learn it?

Most algorithms in this sub course expect a table of numbers. Recognising unstructured data tells you that an extra step is needed first: turning the raw content into numeric columns. It also helps you decide when simple counts are enough and when you need Deep Learning or a pretrained model instead.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pile of handwritten letters has no built-in rows or columns. Someone has to read each one and pull out the useful information. Unstructured data works the same way needing extra effort before a model can use it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company has thousands of customer support emails but no structured record of what each customer actually complained about. That information exists but it is locked inside free text.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without recognizing unstructured data as a distinct category a team might struggle to understand why their text or image data will not work directly with the algorithms covered later in this course.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Free text | Written language with no fixed fields like an email or a review |
| Image data | A grid of pixel values where no single pixel position is a consistent feature across images |
| Audio data | Sound stored as a long sequence of amplitude samples such as 16000 per second |
| Feature extraction | Turning unstructured data into structured columns a model can use |
| Bag of words | A simple text feature method that counts how often each chosen word appears |
| Embedding | A list of numbers produced by a neural network that captures the meaning of a text or image |

### 3.2 Fundamental principles

Unstructured data has no built-in rows and columns. It needs extra processing to turn it into something a typical algorithm can actually use.

![Text like emails reviews and articles images and video and audio like recordings calls and music common forms of unstructured data](../images/unstructured-data/1785737337679-715210119.png)

*These three forms cover the vast majority of unstructured data you will encounter.*

### 3.3 Important components

- The raw unstructured content itself like a block of text or an image file.
- A processing step that extracts useful information from that raw content.
- The resulting structured features ready to feed into a model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the unstructured data you are working with like text images or audio.
> - Choose a technique to extract useful information from it.
> - Turn that extracted information into structured features like counts or scores.
> - Feed these new structured features into a model using the same techniques covered throughout this course.

### 4.2 Internal processing

![Unstructured data having no built-in columns extra work turning it into usable features and then it can feed into a model](../images/unstructured-data/1785737339228-491386937.png)

*This extra transformation step is exactly what separates unstructured data from the structured data covered in the previous lesson.*

### 4.3 Data flow

Raw unstructured content flows through an extraction step first. Only after this step does it become structured data ready for the rest of the pipeline covered in this course.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This course focuses mainly on structured data. Unstructured data like images and audio gets its full treatment in a separate more advanced Deep Learning course.

![This course focusing mostly on structured data with a separate Deep Learning course built for unstructured data](../images/unstructured-data/1785737340597-53100917.png)

*Deep Learning covered in a separate course is specifically built to handle unstructured data like images and text directly.*

### 5.2 Component interaction

- Simple text features like word counts and bag of words can plug straight into the algorithms covered later in this sub course. Module 4 covers text features in depth.
- Raw images and audio and long documents generally need Deep Learning models covered in the Deep Learning Fundamentals sub course.
- A common modern middle path is to run text or images through a pretrained model to get embeddings and then train a classical model on those numbers.
- All paths end with structured numeric features a model can learn from.

### 5.3 Scalability considerations

Unstructured data takes far more space per record than structured data. A row of ten customer fields is a few hundred bytes. One phone photo is often 2 to 5 megabytes and one minute of HD video can be over 100 megabytes. Teams usually keep the raw files in object storage such as Amazon S3 and store only paths and extracted features in tables.

### 5.4 Where it fits in production

Production systems handling unstructured data like a photo-sharing app typically use specialized processing pipelines before any modeling begins.

---

## 6. Examples

### 6.1 Beginner example

A folder of customer review text files is unstructured data. Each file is just a block of text with no columns. Some reviews are one line and some are a page long. Some are in Hinglish.

### 6.2 Intermediate example

Counting words and checking for words like "terrible" turns each review into a row of numbers. The table can then feed a classifier that predicts whether a review is negative. The code below does exactly this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank in India receives scanned KYC documents as images. An OCR system reads the text from each image. A parser then pulls out structured fields such as name and date of birth and PAN number into a table. Only after this extraction can the bank run checks or models on the data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that turns raw review text into two structured tables. The first holds hand made features. The second is a small bag of words table built with scikit-learn CountVectorizer.

```python
import pandas as pd
from sklearn.feature_extraction.text import CountVectorizer

reviews = [
    "This product is amazing and works great",
    "Terrible quality, broke after one day",
    "Good value for the price, would buy again",
]

simple_features = pd.DataFrame({
    "word_count": [len(r.split()) for r in reviews],
    "character_count": [len(r) for r in reviews],
    "has_negative_word": [int("terrible" in r.lower() or "broke" in r.lower()) for r in reviews],
})
print(simple_features)

vectorizer = CountVectorizer(vocabulary=["amazing", "great", "good", "terrible", "broke"])
word_counts = vectorizer.fit_transform(reviews)
bag_of_words = pd.DataFrame(word_counts.toarray(), columns=vectorizer.get_feature_names_out())
print(bag_of_words)

# Output:
#    word_count  character_count  has_negative_word
# 0           7               39                  0
# 1           6               37                  1
# 2           8               41                  0
#    amazing  great  good  terrible  broke
# 0        1      1     0         0      0
# 1        0      0     0         1      1
# 2        0      0     1         0      0
```

### 7.2 Code explanation

- reviews holds raw unstructured text with no built-in structure at all.
- simple_features holds hand made columns: length counts and a flag for negative words.
- CountVectorizer counts how often each word in its vocabulary appears in each review. Here the vocabulary is fixed to five words so the output stays small. Without the vocabulary argument it would learn every word in the reviews.
- Both tables are now structured data ready to feed into a model just like in the previous lesson.

### 7.3 Best coding practices

- Start with simple feature extraction before reaching for more complex techniques.
- Recognize when a problem genuinely needs Deep Learning rather than these simpler extraction methods.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas: organises extracted features into tables.
- scikit-learn: CountVectorizer and TfidfVectorizer turn text into numeric columns.
- Pillow and OpenCV: load and resize images. librosa: loads audio and computes features from it.
- sentence-transformers: turns sentences into embeddings using pretrained models.

### 8.2 Frameworks

Deep Learning frameworks covered in a separate course are specifically designed to work with raw unstructured data directly.

### 8.3 Tools

OCR tools such as Tesseract read text out of scanned images. Speech to text models such as Whisper turn audio into text. Both convert one kind of unstructured data into another that is easier to extract features from.

### 8.4 When to use each

Extract simple structured features when possible. Reach for Deep Learning when the patterns are too complex for simple extraction. The next lesson covers Tabular Data the specific structured format most algorithms in this course expect.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures rich real-world information that structured data alone often misses.
- Simple extraction techniques can unlock useful signal without needing Deep Learning.

### 9.2 Drawbacks

- Requires extra processing before most algorithms in this course can use it.
- Complex unstructured data often needs specialized techniques beyond this course's scope.

### 9.3 Trade-offs

Unstructured data trades the simplicity of structured data for richer more detailed real-world information at the cost of needing extra processing first.

### 9.4 Common mistakes

- Trying to feed raw unstructured data directly into an algorithm that expects structured input.
- Extracting overly simple features that miss the actual useful signal in the data.

---

## 10. Best Practices

### 10.1 Industry standards

Always extract structured features from unstructured data before feeding it into the algorithms covered in this course.

### 10.2 Optimization techniques

Start with simple interpretable features before considering more complex extraction techniques.

### 10.3 Performance recommendations

For genuinely complex unstructured data like images consider whether a Deep Learning approach would serve you better than manual feature extraction.

---

## 11. Real Company Usage

### 11.1 Google

Google Photos lets you search your own photos for words like "beach" or "dog" without ever tagging them. Image models extract that information from raw pixels.

### 11.2 OpenAI

OpenAI released Whisper in 2022 as an open source speech recognition model. It turns raw audio into text in many languages including Hindi.

### 11.3 Meta

Meta released the Segment Anything Model in 2023. It finds and outlines objects in images which turns raw pixels into structured shapes.

### 11.4 Netflix

Netflix has written about choosing artwork for each title per viewer. Systems analyse video frames and images to pick thumbnails that suit each viewer.

### 11.5 Amazon

AWS offers Textract which pulls text and tables and form fields out of scanned documents. It turns unstructured scans into structured records.

### 11.6 Microsoft

Microsoft offers Azure AI Document Intelligence which extracts fields from invoices and receipts and ID documents into structured JSON.

### 11.7 Production architecture

Production systems handling unstructured data typically include a dedicated extraction stage before any structured-data modeling begins.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extract simple structured features from a small set of unstructured text examples.

### 12.2 Step-by-step implementation

1. Collect a handful of short text examples like product reviews.
2. Extract simple features like word count and character count.
3. Organize these extracted features into a structured table.
4. Discuss what additional features might capture more useful information.

### 12.3 Production-ready approach

A production-ready approach documents exactly which features were extracted from unstructured data and why keeping the process transparent and repeatable.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is feeding raw text directly into an algorithm expecting numeric structured input causing an immediate error.

### 13.2 Debugging techniques

If an algorithm rejects your data check whether it is still in unstructured form and needs feature extraction first.

### 13.3 Monitoring

Monitor the quality of extracted features over time since unstructured data sources can shift in ways that affect extraction quality.

### 13.4 Logging

Log which extraction method was used to turn unstructured data into structured features supporting future debugging.

### 13.5 Security

Unstructured data like emails or documents often contains sensitive personal information. Handle it carefully.

### 13.6 Cost optimization

Processing large volumes of unstructured data especially images and audio can be computationally expensive. Plan for this cost.

---

## 14. Summary

### 14.1 Key takeaways

- Unstructured data does not fit neatly into rows and columns unlike the structured data from the previous lesson.
- It needs extra processing before most algorithms in this course can use it.
- Common forms include text images audio and video.

### 14.2 Important points to remember

- Extract structured features before feeding unstructured data into this course's algorithms.
- Pretrained models can turn text and images into embeddings that classical models can use.
- Complex unstructured data often needs Deep Learning covered in a separate sub course.

### 14.3 Quick revision

Unstructured data like text images and audio does not fit neatly into rows and columns and needs extra processing before use. The next lesson covers Tabular Data the specific structured format most algorithms in this course actually expect.

