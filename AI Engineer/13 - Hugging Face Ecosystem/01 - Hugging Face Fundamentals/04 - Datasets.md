# Datasets

*AI Engineer › Hugging Face Ecosystem › Hugging Face Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/datasets

The previous lesson looked inside a model repository. This lesson covers datasets. They are the Hugging Face equivalent for data: a huge collection of ready made and consistently formatted datasets on the Hub that you can load with one line of code.

![Raw data scattered across files formats and sources Hugging Face Datasets providing a consistent ready-to-use collection resulting in real data loaded in one line ready for training or evaluation](../images/datasets/1785937843092-516141835.png)

*This is exactly what Hugging Face Datasets provides: real usable data loaded in one line without the usual scattered inconsistent mess.*

---

## 1. Introduction

### 1.1 What is it?

Hugging Face Datasets means two things. On the Hub it is a collection of hundreds of thousands of dataset repositories each with a dataset card that explains its source and structure and license. In Python it is the datasets library whose load_dataset function downloads any of them and returns the same kind of table object every time.

### 1.2 Why does it exist?

It exists because collecting and cleaning raw data by hand is slow and repetitive. Every source also used its own format such as CSV or JSON or a folder of text files. Reusing someone else's data meant writing new loading code each time. The datasets library hides those formats behind one interface.

### 1.3 Why should you learn it?

Models from the previous lesson are only half of any project. You need data to fine tune them and to evaluate them fairly. Almost every training example later in this category starts with load_dataset so this lesson sets up the basic ideas you will use again and again.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a pre stocked pantry where every ingredient is already cleaned and labelled and measured. A cook can start cooking right away instead of first going to the market. Hugging Face Datasets gives a training project that same head start with data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanted to compare a new sentiment model against published results. They spent days scraping and cleaning their own movie reviews and their numbers still could not be compared with anyone else's. Loading the standard IMDB benchmark from the Hub took one line and gave them exactly the same train and test split everyone else reports on.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Models from the previous lesson need real data to train on and to be evaluated against. Hugging Face Datasets provides that data in one consistent form so the same training code works across many datasets.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dataset card | The README of a dataset repo describing its source and structure and intended use and license |
| Features | The named columns of a dataset and their types such as a string column for text and a ClassLabel column for labels |
| ClassLabel | A feature type that stores labels as integers and keeps the matching names such as 0 for neg and 1 for pos |
| Split | A named part of a dataset such as train or validation or test |
| Configuration or subset | A named variant inside one dataset repo such as sst2 inside nyu-mll/glue that you pass as the second argument to load_dataset |
| Dataset and DatasetDict | A Dataset is one table. A DatasetDict is a dictionary of splits where each value is a Dataset |
| Apache Arrow | The columnar file format the library stores data in. Files are memory mapped from disk so a large dataset does not have to fit in RAM |

### 3.2 Fundamental principles

Manually collecting and cleaning raw data is slow and repetitive and error prone. Hugging Face Datasets instead gives you ready made collections with a fixed schema. Whatever the original files were the library converts them once into Arrow files in a local cache. After that every dataset behaves the same way: you index rows like a list and read columns by name and transform them with map and filter.

![Manually collecting and cleaning raw data being slow repetitive and error-prone compared with Hugging Face Datasets providing ready-made consistently formatted collections directly](../images/datasets/1785937845123-822016124.png)

*This comparison shows exactly what Hugging Face Datasets saves: real tedious data collection and cleaning work most projects would otherwise need to redo.*

### 3.3 Important components

- The dataset card documenting a dataset's source and structure and license and known biases.
- Features which are the typed columns that define exactly what data a dataset contains.
- Splits such as train and validation and test already organised and ready to use.
- Configurations for repos that hold several related datasets.
- The local Arrow cache that makes the second load of a dataset almost instant.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Search the Hub for a dataset matching your task and open the dataset viewer to look at real rows.
> - Read the dataset card for its source and license and splits.
> - Load it with load_dataset using its repo id and optionally a configuration and split.
> - Inspect the features and a few rows.
> - Use the data for training or evaluation or exploration.

### 4.2 Internal processing

When you call load_dataset with a repo id the library downloads the data files from the Hub. Most Hub datasets are stored as Parquet files and the Hub converts many others to Parquet automatically. The library then converts them into Arrow files in ~/.cache/huggingface/datasets and memory maps them. Reading a row only touches the part of the file it needs. Since datasets 4.0 the library no longer runs Python loading scripts from dataset repos so old code that passed trust_remote_code for a scripted dataset must switch to a version of that dataset stored as plain data files.

![Searching the Hub for a dataset matching your task reviewing the dataset card explaining its source and structure loading the dataset directly with the Datasets library data ready for training evaluation or exploration immediately](../images/datasets/1785937846813-455227391.png)

*This flow is exactly the practical process behind finding and using a real dataset from Hugging Face.*

### 4.3 Data flow

Data flows from the Hub to the local cache and then into a Dataset object. From there map adds or changes columns and filter drops rows and the result can be handed to a tokenizer and then to the Trainer or a PyTorch DataLoader. Each step returns a new Dataset and caches its result on disk.

![Why use Hugging Face Datasets instead of collecting data manually including providing thousands of ready-made well-documented datasets loading consistently in one line no matter the original data format and handling large datasets efficiently without loading everything into memory](../images/datasets/1785937848543-188113879.png)

*Recognizing these benefits together is exactly what a developer needs to see why Hugging Face Datasets is the standard starting point for real training or evaluation data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A project that needs training or evaluation data finds a dataset on the Hub and loads it. The library returns a consistent table structure that feeds straight into a tokenizer and a training or evaluation pipeline.

![A project needing training or evaluation data quickly dataset found and loaded directly from the Hub consistent ready-to-use data structure available immediately data fed directly into a training or evaluation pipeline](../images/datasets/1785937850228-862820100.png)

*This end-to-end view is exactly how Hugging Face Datasets fits into a real project needing data fast.*

### 5.2 Component interaction

- The next lesson covers Spaces which host and share interactive AI demos on the Hub.
- This builds directly on models from the previous lesson.
- It also connects to the Datasets module later in this category which goes deeper into loading and splits and processing and mapping and streaming.

### 5.3 Scalability considerations

Because data is memory mapped from Arrow files the library can work with datasets bigger than your RAM. For datasets bigger than your disk such as web scale text corpora you pass streaming=True and rows are read over the network as you iterate. Streaming is covered later in this category.

### 5.4 Where it fits in production

Production teams use the Hub both to benchmark against standard public datasets and to host their own private training and evaluation data in private dataset repos with version history.

---

## 6. Examples

### 6.1 Beginner example

Load one split of a small movie review dataset and look at its size and columns and first rows. Notice that the first rows are all label 1. This dataset is stored sorted by label which is why you shuffle before training.

```python
from datasets import load_dataset

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes", split="train")
print(len(reviews), "rows")
print(reviews.column_names)
for row in reviews.select(range(3)):
    print(row["label"], row["text"][:60])
```

Output:

```text
8530 rows
['text', 'label']
1 the rock is destined to be the 21st century's new " conan " 
1 the gorgeously elaborate continuation of " the lord of the r
1 effective but too-tepid biopic
```

### 6.2 Intermediate example

Most real work needs more than one split and a little processing. This example prints every split size and uses filter and map and to_pandas. These are the operations you will use most often and the Datasets module later covers each one in depth.

```python
from datasets import load_dataset

splits = load_dataset("cornell-movie-review-data/rotten_tomatoes")
print({name: split.num_rows for name, split in splits.items()})

train = splits["train"]
short = train.filter(lambda row: len(row["text"].split()) <= 10)
print("short reviews:", short.num_rows)

with_length = train.map(lambda row: {"n_words": len(row["text"].split())})
print("new columns:", with_length.column_names)
print("average words:", round(sum(with_length["n_words"]) / with_length.num_rows, 1))

df = splits["validation"].to_pandas()
print(df["label"].value_counts().sort_index().to_dict())
```

Output:

```text
{'train': 8530, 'validation': 1066, 'test': 1066}
short reviews: 1214
new columns: ['text', 'label', 'n_words']
average words: 21.0
{0: 533, 1: 533}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine tuning a sentiment model for movie reviews evaluates it on the standard IMDB test split. Their accuracy can then be compared directly with published baselines because everyone uses the exact same 25,000 test reviews.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a script that loads the IMDB movie review dataset and inspects its splits and features and labels.

```python
from datasets import load_dataset

imdb = load_dataset("stanfordnlp/imdb")
print(imdb)

train = imdb["train"]
print(train.features)
example = train[0]
print(example["label"], train.features["label"].int2str(example["label"]), "|", example["text"][:80])
print("label counts:", {name: train["label"].count(i) for i, name in enumerate(train.features["label"].names)})
```

Output:

```text
DatasetDict({
    train: Dataset({
        features: ['text', 'label'],
        num_rows: 25000
    })
    test: Dataset({
        features: ['text', 'label'],
        num_rows: 25000
    })
    unsupervised: Dataset({
        features: ['text', 'label'],
        num_rows: 50000
    })
})
{'text': Value('string'), 'label': ClassLabel(names=['neg', 'pos'])}
0 neg | I rented I AM CURIOUS-YELLOW from my video store because of all the controversy 
label counts: {'neg': 12500, 'pos': 12500}
```

### 7.2 Code explanation

- load_dataset with only a repo id returns a DatasetDict with every split. This repo has train and test and an unlabelled unsupervised split.
- The canonical id is stanfordnlp/imdb. The short name imdb still redirects on the Hub but full owner/name ids are clearer.
- train.features shows the schema. label is a ClassLabel so int2str turns 0 into neg.
- Counting labels shows the training split is perfectly balanced at 12,500 reviews each. Always check balance before choosing a metric.
- The first download is about 80 MB. Later runs load from the local cache.

### 7.3 Best coding practices

- Always inspect a dataset's features and a few rows before using it.
- Pass split when you only need one split. Note that some formats still download all files even if you ask for one split.
- Use full owner/name repo ids and pin a revision for reproducible experiments.
- Shuffle before training since some datasets are stored sorted by label.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- datasets which is the core Hugging Face library for loading and processing datasets.
- pandas and Polars which datasets can convert to and from with to_pandas and from_pandas.
- PyArrow which stores the data underneath.

### 8.2 Frameworks

The Trainer API in the Training Models module accepts a Dataset directly. A Dataset can also be passed to a PyTorch DataLoader after setting its format to torch tensors.

### 8.3 Tools

The dataset viewer on the Hub shows real rows and column statistics in the browser before you download anything. The hf command line tool can download dataset repos with hf download and the repo type set to dataset.

### 8.4 When to use each

Use load_dataset with a Hub id for public or private Hub datasets. Use load_dataset with csv or json or parquet and data_files for your own local files so they get the same interface. Write fully custom loading code only for formats the library cannot read.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Hugging Face Datasets provides a huge number of ready made and documented datasets across many tasks and languages.
- It loads every dataset in one line into the same structure regardless of the original file format.
- Arrow memory mapping and caching make large datasets practical on a laptop.

### 9.2 Drawbacks

- Not every dataset on the Hub is equally clean or well-documented requiring some judgment when choosing one.
- A very large dataset can still take significant time and bandwidth to download fully.

### 9.3 Trade-offs

Hugging Face Datasets trades some control over data collection for a dramatic head start using existing well-organized data.

### 9.4 Common mistakes

- Using a dataset without reading its card and missing context about its source or license or known biases.
- Training on a dataset stored sorted by label without shuffling it first.
- Loading an entire massive dataset when streaming covered later in this category would be more appropriate.
- Copying old tutorials that rely on dataset loading scripts which current versions of the library no longer run.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always reviews a dataset's card and inspects a sample before committing to it for training or evaluation.

### 10.2 Optimization techniques

Load only the specific split needed for a given task and consider streaming for a genuinely massive dataset.

### 10.3 Performance recommendations

Cache downloaded datasets locally avoiding repeated downloads of the same large dataset across multiple runs.

---

## 11. Real Company Usage

### 11.1 Hugging Face FineWeb

Hugging Face's own FineWeb dataset is a cleaned web text corpus of about 15 trillion tokens published on the Hub for pretraining language models. It is a common example of a dataset that you stream rather than download.

### 11.2 OpenAI

OpenAI's GSM8K grade school maths benchmark and HumanEval coding benchmark are published on the Hub under the openai organisation and are loaded with load_dataset in many evaluation scripts.

### 11.3 Google

Google published the FLEURS speech dataset on the Hub which covers about 100 languages including many Indian languages and is used to evaluate speech recognition models.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras publishes Indian language datasets on the Hub for translation and transliteration and speech which are a natural starting point for Indic projects.

### 11.5 Stanford NLP

The Stanford NLP group's IMDB movie review dataset used in this lesson lives on the Hub as stanfordnlp/imdb and remains a standard beginner sentiment benchmark.

### 11.6 Allen Institute for AI

AI2 publishes large open pretraining datasets such as C4 and Dolma on the Hub so that open models can be trained and studied on documented data.

### 11.7 Production architecture

A typical production setup uses public Hub datasets for standard benchmarking and keeps the team's own training and evaluation data in private dataset repos. Each training run logs the dataset repo id and revision it used.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Load a dataset from the Hub and explore its structure and contents and label balance.

### 12.2 Step-by-step implementation

1. Load the rotten_tomatoes dataset with all its splits and print the size of each split.
2. Print the features and a few sample rows.
3. Use filter to keep only short reviews and map to add a word count column.
4. Convert the validation split to pandas and check its label balance.
5. Explain how ready made splits save effort compared to splitting raw data yourself.

### 12.3 Production-ready approach

A production ready approach reviews dataset cards and inspects samples before committing. It pins the dataset revision and caches downloads so repeated runs do not download again.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is assuming feature names without checking them. For example one dataset calls its text column text and another calls it sentence. That causes a KeyError later in the pipeline. Another is forgetting that labels are integers and comparing them with strings.

### 13.2 Debugging techniques

When a data pipeline fails print the dataset's features and one row to confirm the real structure. Print the DatasetDict itself to see every split and its row count.

### 13.3 Monitoring

Watch the dataset repos you depend on for new commits. A newer version might fix a data quality issue but it also changes your results so update your pinned revision on purpose.

### 13.4 Logging

Log the exact dataset repo id and configuration and revision used in every experiment so results can be reproduced.

### 13.5 Security

Check a dataset's license before using it especially in a product you will sell. Some datasets are gated and need you to accept terms. Datasets scraped from the web can also contain personal data so review the card for how it was collected.

### 13.6 Cost optimization

Using an existing well-suited dataset avoids the significant cost of manually collecting and cleaning equivalent data from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Hugging Face Datasets provides a huge number of ready made and consistently formatted datasets.
- A dataset card plus features plus splits give a clear documented structure to work from.
- Data is stored as memory mapped Arrow files so large datasets do not need to fit in memory.
- map and filter return new datasets and to_pandas bridges to the tools you already know.

### 14.2 Important points to remember

- Always review a dataset's card and inspect a sample before using it.
- Load only the specific split needed for a given task.
- The next lesson covers Spaces which host and share interactive AI demos on the Hub.

### 14.3 Quick revision

Hugging Face Datasets provides a huge number of ready made data collections that load in one line into the same structure and are ready for training or evaluation. The next lesson covers Spaces which host and share interactive AI demos on the Hub.

