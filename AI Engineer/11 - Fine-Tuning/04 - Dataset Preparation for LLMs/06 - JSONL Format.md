# JSONL Format

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/jsonl-format

The previous lesson covered the prompt completion format which is a simple structure for single exchanges. This lesson covers JSONL. It is the file format in which most fine-tuning data is stored and shared and uploaded whatever the content structure inside it.

![Example one example two and example three each stored as one JSON line](../images/jsonl-format/1785860792077-293635173.png)

*This is exactly what JSONL is: one complete JSON object per line making a dataset easy to read and process one example at a time.*

---

## 1. Introduction

### 1.1 What is it?

JSONL is short for JSON Lines. It is a text file where every line is one complete and independent JSON object and lines are separated by a newline character. One line holds one training example. The file as a whole is not a valid JSON document. There are no square brackets around it and no commas between lines.

### 1.2 Why does it exist?

A normal JSON file holds the whole dataset as one big array. To read a single example a standard parser must load the entire file into memory and one broken character anywhere makes the whole file unreadable. With JSONL each line is parsed on its own. You can stream a 50 GB file line by line and append new examples to the end and find a broken record by its line number.

### 1.3 Why should you learn it?

JSONL is the de facto file format for fine-tuning data. The OpenAI and Google Vertex AI and Amazon Bedrock fine-tuning services take JSONL uploads and Hugging Face datasets and TRL read it directly. Every dataset format in this module from instruction pairs to chat messages ends up as JSONL.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A ledger with one transaction per line is far easier to read append to and process one entry at a time than a single giant document describing every transaction at once. JSONL gives datasets this same simple line-by-line structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A single huge JSON array of two million examples has to be loaded fully into memory just to read one of them. One stray character on line 1,500,000 makes the whole file fail to parse. JSONL lets each example be read and checked independently so a pipeline can stream the data and skip or report only the broken lines.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The prompt completion format and the messages format from earlier lessons define what goes inside each example. JSONL is the container they are saved in. Getting the container right means the training job reads every example you prepared and nothing else.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON object | One structured record in curly braces such as one training example |
| Line delimited | A format where each line is one complete record ending in a newline character |
| Escaping | Writing special characters inside strings in their escaped form. A newline inside a text becomes \n so the record stays on one line |
| Streaming | Processing a file one line at a time rather than loading it all at once |
| Schema | The set of keys every record must have such as messages or prompt and completion |
| UTF-8 | The text encoding JSONL files should use so Hindi and other scripts are stored correctly |

### 3.2 Fundamental principles

A JSON file must be loaded all at once while JSONL lets you read one example per line. Three rules keep a JSONL file valid. Every line must be a complete JSON object. No record may contain a raw newline because json.dumps escapes newlines inside strings as \n for you. Every record should follow the same schema so the training tool finds the keys it expects.

![A single large JSON file needing to be loaded all at once compared with JSONL allowing one example to be read at a time](../images/jsonl-format/1785860794313-727296363.png)

*This comparison is exactly why JSONL became so popular for datasets: it scales far better to large numbers of examples.*

### 3.3 Important components

- JSON objects covered in this lesson as the individual records making up the file.
- Line delimiting covered here as what makes each record independent and separately readable.
- Streaming covered here as the practical benefit this structure enables.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a set of prepared training examples.
> - Convert each example into one JSON object.
> - Write each object as its own single line in a file.
> - End up with a single JSONL file representing the whole dataset.

### 4.2 Internal processing

Writing is a loop that calls json.dumps on each example and writes the result followed by a newline. Reading is a loop over the file that calls json.loads on each non blank line. Because each line is independent a reader can stop after the first 100 lines or split the file across workers or skip a broken line without affecting the rest.

![Prepared examples converted to JSON objects written one per line producing a single JSONL file](../images/jsonl-format/1785860795882-468233648.png)

*This flow is exactly the standard JSONL creation pattern turning a full dataset into a simple line-delimited file.*

### 4.3 Data flow

In a typical data flow cleaned examples are written to train.jsonl and validation.jsonl. The files are validated and versioned and then uploaded to a fine-tuning service or loaded with Hugging Face datasets. Large corpora are often split into many JSONL shards and compressed with gzip or zstd. Libraries can read the compressed files directly.

![JSONL being easy to stream line by line simple to append to and widely supported by fine-tuning tools](../images/jsonl-format/1785860797568-641082694.png)

*These are exactly the practical benefits that made JSONL the standard choice across the fine-tuning ecosystem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset is converted to JSONL producing one line per example uploaded directly to a fine-tuning service.

![A dataset converted to JSONL with one line per example uploaded directly to a fine-tuning service](../images/jsonl-format/1785860799185-948402897.png)

*This end-to-end view is exactly how JSONL fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the tokenization pipeline which reads these JSONL records and turns their text into model ready tokens.
- The prompt completion format and the chat messages format from earlier lessons are both stored as JSONL.
- The dataset versioning lesson in Module 3 applies here since JSONL files are usually what gets versioned.

### 5.3 Scalability considerations

JSONL scales to very large datasets because examples can be processed one at a time. For very large data split it into shards of a few hundred MB each so many workers can read in parallel. Compression usually shrinks JSONL text several times over.

### 5.4 Where it fits in production

Production fine-tuning pipelines almost always accept JSONL. A common setup keeps separate train and validation files in object storage such as S3 with a version in the path and a validation step that runs before any upload.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is three examples written as three lines. Notice there are no square brackets and no commas between lines.

```json
{"prompt":"Capital of India?","completion":" New Delhi"}
{"prompt":"Capital of Japan?","completion":" Tokyo"}
{"prompt":"Capital of Kenya?","completion":" Nairobi"}
```

### 6.2 Intermediate example

An intermediate example appends new examples to an existing file without rewriting it and then loads the file with Hugging Face datasets.

```python
import json
from datasets import load_dataset

with open("train.jsonl", "a", encoding="utf-8") as f:
    f.write(json.dumps({"prompt": "Capital of Peru?", "completion": " Lima"}) + "\n")

dataset = load_dataset("json", data_files="train.jsonl", split="train")
print(dataset)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team collects new reviewed conversations every day. A job appends them to a dated JSONL shard and runs a validator that checks every line for valid JSON and the messages key and role order. Only shards that pass are copied to the training bucket. The next fine-tuning run reads all approved shards for a pinned dataset version.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below writes chat examples to a JSONL file in UTF-8 and appends a record with the wrong schema and a truncated line. A streaming validator then reports each bad line by its number and counts the good ones.

```python
import json

def write_jsonl(path, examples, mode="w"):
    with open(path, mode, encoding="utf-8") as f:
        for example in examples:
            f.write(json.dumps(example, ensure_ascii=False) + "\n")

def iter_jsonl(path, required=("messages",)):
    with open(path, encoding="utf-8") as f:
        for line_no, line in enumerate(f, start=1):
            if not line.strip():
                continue
            try:
                record = json.loads(line)
            except json.JSONDecodeError as err:
                yield line_no, None, f"invalid JSON: {err.msg}"
                continue
            missing = [key for key in required if key not in record]
            if missing:
                yield line_no, None, f"missing keys: {missing}"
                continue
            yield line_no, record, None

examples = [
    {"messages": [{"role": "user", "content": "Say hello in Hindi"},
                  {"role": "assistant", "content": "नमस्ते"}]},
    {"messages": [{"role": "user", "content": "Write two lines:\nfirst and second"},
                  {"role": "assistant", "content": "first\nsecond"}]},
]
write_jsonl("train.jsonl", examples)
write_jsonl("train.jsonl", [{"prompt": "old format", "completion": " oops"}], mode="a")
with open("train.jsonl", "a", encoding="utf-8") as f:
    f.write('{"messages": [{"role": "user", "content": "cut off here}\n')

good = 0
for line_no, record, error in iter_jsonl("train.jsonl"):
    if error:
        print(f"line {line_no}: {error}")
    else:
        good += 1
print("valid records:", good)

with open("train.jsonl", encoding="utf-8") as f:
    print(f.readline().strip())
    print(f.readline().strip())
```

```text
line 3: missing keys: ['messages']
line 4: invalid JSON: Invalid control character at
valid records: 2
{"messages": [{"role": "user", "content": "Say hello in Hindi"}, {"role": "assistant", "content": "नमस्ते"}]}
{"messages": [{"role": "user", "content": "Write two lines:\nfirst and second"}, {"role": "assistant", "content": "first\nsecond"}]}
```

### 7.2 Code explanation

- write_jsonl writes one json.dumps result per line. ensure_ascii=False keeps the Hindi text readable instead of \u escapes and encoding="utf-8" stores it correctly.
- The second example has newlines inside its text. json.dumps writes them as \n so the record still sits on one line as the last printed line shows.
- iter_jsonl is a generator so it reads one line at a time and never loads the whole file. It yields the line number with each result.
- Line 3 is valid JSON but uses the old prompt completion schema so the schema check catches it. Line 4 was cut off mid string so json.loads fails.

### 7.3 Best coding practices

- Always open JSONL files with encoding="utf-8" and write with ensure_ascii=False when the data has non English text.
- Write with json.dumps and never build JSON strings by hand.
- Validate every line for both JSON syntax and the expected schema and report the line number.
- Skip blank lines when reading and make sure the file ends with a newline so appends start on a fresh line.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The Python json module covers writing and reading JSONL in a few lines.
- Hugging Face datasets loads JSONL with load_dataset("json", data_files=...) including gzip compressed files.
- pandas reads and writes JSONL with read_json(path, lines=True) and to_json(path, orient="records", lines=True).
- orjson is a faster drop in for json when files are very large.

### 8.2 Frameworks

Fine-tuning services and frameworks such as the OpenAI fine-tuning API and Vertex AI and Amazon Bedrock and Hugging Face TRL and Axolotl all accept JSONL. Each expects its own schema inside the lines so check the docs for the exact keys.

### 8.3 Tools

jq is a command line tool that processes JSONL line by line. A command such as jq -c . train.jsonl > /dev/null fails on the first bad line. wc -l counts records. Many hosted services also run their own format check after upload and report the first bad lines.

### 8.4 When to use each

Use JSONL as the default for fine-tuning datasets. Use Parquet when a dataset is very large and mostly read in columns for analysis. Hugging Face datasets can convert between the two.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- JSONL scales well to very large datasets through line-by-line processing.
- It is simple to append to without rewriting an entire file.

### 9.2 Drawbacks

- JSONL is text so it is larger on disk than a binary columnar format such as Parquet unless compressed.
- Nothing in the format enforces a schema so records with missing or renamed keys slip in unless you validate them.
- It has no built in way to represent relationships between separate examples.

### 9.3 Trade-offs

JSONL trades the compact size and enforced types of formats such as Parquet for simplicity and easy streaming and appending.

### 9.4 Common mistakes

- Wrapping the records in square brackets with commas which makes it a JSON array and not JSONL.
- Leaving truncated or malformed lines after an interrupted write.
- Mixing records with different schemas in one file.
- Opening files without encoding="utf-8" so non English text is corrupted on some systems.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses UTF-8 JSONL with one example per line and a documented schema for fine-tuning datasets.

### 10.2 Optimization techniques

Validate each line for syntax and schema as it is written or read so malformed records are caught immediately rather than in the middle of a training job.

### 10.3 Performance recommendations

Process very large JSONL files as a stream and split them into compressed shards so they can be read in parallel.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI expects supervised tuning datasets for Gemini models as JSONL files in Cloud Storage with one example per line.

### 11.2 OpenAI

OpenAI's fine-tuning API expects training and validation data as JSONL files where each line is one example in its documented format.

### 11.3 Allen Institute for AI

AI2 distributes its Dolma pre-training corpus as gzip compressed JSON Lines files with one document per line which shows the format working at the scale of trillions of tokens.

### 11.4 Databricks

Databricks released its Dolly 15k instruction dataset as a single JSONL file with one instruction and context and response record per line.

### 11.5 Amazon

Amazon Bedrock model customisation takes training and validation data as JSONL files stored in S3.

### 11.6 Microsoft

Microsoft's Azure OpenAI fine-tuning takes JSONL training files in the same format as the OpenAI API.

### 11.7 Production architecture

A typical production pipeline writes cleaned examples to versioned JSONL shards. It validates them and uploads them to a fine-tuning service or loads them with Hugging Face datasets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that validates a JSONL dataset and prints a report of bad lines and record count and schema problems.

### 12.2 Step-by-step implementation

1. Write a function that writes a list of examples to JSONL in UTF-8.
2. Write a streaming reader that yields the line number with each record or error.
3. Add a schema check for the keys your training tool expects.
4. Test it on a file with a truncated line and a wrong schema line and a blank line.
5. Load the clean file with Hugging Face datasets to confirm it is accepted.

### 12.3 Production-ready approach

A production ready approach validates every line during writing and reading. It streams large files and splits them into shards. It refuses to upload a file that has any bad line.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a single malformed line breaking a training job partway through loading. It is usually caused by an interrupted write or by text pasted in by hand. Another is a JSON array saved with a .jsonl name.

### 13.2 Debugging techniques

When a training job fails to parse data run a line by line validator to find the exact line number. Then print that line and the one before it because a missing newline often joins two records together.

### 13.3 Monitoring

Track JSONL file size and line count over time watching for unexpected changes.

### 13.4 Logging

Log any line that fails to parse during validation including its line number for easy correction.

### 13.5 Security

Review JSONL files for sensitive information before they are shared or uploaded to external services.

### 13.6 Cost optimization

Streaming large JSONL files rather than loading them fully into memory reduces infrastructure cost during processing.

---

## 14. Summary

### 14.1 Key takeaways

- JSONL stores one JSON object per line making datasets easy to stream and append to.
- It is the near-universal standard format across fine-tuning platforms and tools.
- Validating each line individually catches errors that could otherwise break a training job.

### 14.2 Important points to remember

- Use JSONL as the default format for fine-tuning datasets.
- Validate every line individually especially for very large files.
- The next lesson covers the tokenization pipeline converting formatted text into model ready tokens.

### 14.3 Quick revision

JSONL stores one JSON object per line making it the standard scalable format for fine-tuning datasets across nearly every tool. The next lesson covers the tokenization pipeline converting formatted text into model ready tokens.

