# Batch APIs

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/batch-apis

The previous lesson covered fine-tuning APIs training a custom version of a model. This lesson covers batch APIs a different concern: processing a large number of requests efficiently together rather than one at a time.

![Many requests submitted together to a batch API processed asynchronously with results returned once the whole batch completes](../images/batch-apis/1785911936044-845262529.png)

*This is exactly what batch APIs provide: processing a large set of requests together and returning results once the whole batch finishes.*

---

## 1. Introduction

### 1.1 What is it?

The Batch API lets you submit a large number of requests together as one job. The provider processes them in the background and you collect all the results later from a file.

On OpenAI you write a JSONL file where each line is one full API request with a custom_id. You upload it with client.files.create and purpose "batch" and start the job with client.batches.create. OpenAI promises to finish within a 24 hour completion window and charges about half the normal price for batched requests. Anthropic offers the same idea as Message Batches which you will see in the Anthropic module.

### 1.2 Why does it exist?

Sending thousands of separate requests means writing retry code and managing concurrency and staying under rate limits. It also costs full price even when nobody is waiting for the answer. Providers have spare capacity at quiet times so they let you hand over non urgent work in bulk for a discount and they run it when it suits them.

### 1.3 Why should you learn it?

Many real jobs are not interactive. Summarising an archive or labelling a dataset or embedding a document collection or running an evaluation set can all wait a few hours. Using the Batch API for them can halve the bill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A print shop that processes an entire day's orders together overnight rather than printing each order the instant it arrives works the same way as a batch API: grouping work for efficiency.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to generate summaries for a hundred thousand documents. Sending that many synchronous requests would have been slow and costly. Using the batch API processed the entire set efficiently and at lower cost.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Fine-tuning APIs covered in the previous lesson train a custom model. Batch APIs instead address a different problem: processing a large volume of requests efficiently.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch job | A single submission containing many individual requests |
| Input file | A JSONL file where each line has custom_id and method and url and body |
| custom_id | Your own unique id for each request. Results come back in any order so you match them with this |
| Completion window | How long the provider may take. OpenAI uses 24h |
| Output file | JSONL with one line per successful request holding the response |
| Error file | JSONL with the requests that failed and why |
| Asynchronous processing | Processing that happens in the background not while you wait |

### 3.2 Fundamental principles

A synchronous call holds a connection open until the answer arrives. A batch job returns immediately with a batch id. The work happens later and you check back. You trade waiting time for lower cost and much higher volume.

![Synchronous API calls having each request wait for an immediate response compared with the batch API processing many requests together with results returned later](../images/batch-apis/1785911938072-496487366.png)

*This comparison shows exactly what makes the batch API different: it trades immediacy for efficiency at scale.*

### 3.3 Important components

- A JSONL input file. Each line targets one endpoint such as /v1/chat/completions or /v1/responses or /v1/embeddings.
- The Files API to upload the input file with purpose batch.
- The batches API to create and retrieve and cancel and list jobs.
- The output and error files that you download with client.files.content once the job ends.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Prepare a file of many individual requests.
> - Submit the file as a single batch job.
> - The provider processes all requests asynchronously.
> - The application downloads the combined results file once complete.

### 4.2 Internal processing

After you create a batch the provider first validates the file (status validating). Bad JSON or a wrong endpoint fails the whole batch at this point. Then the job moves to in_progress and requests are run in the background using a separate rate limit pool so your normal live traffic is not affected. When all requests are done the provider writes the output files (finalizing) and the status becomes completed. Requests that are not done when the window ends are marked expired and you are not charged for them.

![Preparing a file of many individual requests submitting as a single batch job provider processing all requests asynchronously application downloading the combined results file](../images/batch-apis/1785911939660-877027903.png)

*This flow is exactly the practical process behind efficiently processing a large volume of requests.*

### 4.3 Data flow

Data moves like this. Your code writes input.jsonl and uploads it and gets a file id. It creates a batch with that file id and endpoint and window and gets a batch id. It polls the batch and reads request_counts to see progress. When the status is completed it downloads output_file_id and error_file_id and matches each line back to its source record by custom_id.

Reasons to use it are lower cost per request and higher throughput and no need to manage many concurrent connections or retry storms.

![Reasons to use the batch API including lower cost per request compared to synchronous calls higher throughput for large volumes of requests and no need to manage many concurrent synchronous connections](../images/batch-apis/1785911941187-76421088.png)

*Recognizing these benefits together is exactly what a developer needs to decide when batch processing is the right choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with a large volume of non-urgent requests bundles them into a single batch file and submits it. The provider processes the entire batch asynchronously and the application retrieves and processes the results file once ready.

![An application with a large volume of non-urgent requests requests bundled into a single batch file and submitted provider processing the entire batch asynchronously application retrieving and processing the results file once ready](../images/batch-apis/1785911942811-128798464.png)

*This end-to-end view is exactly how the batch API fits into a real application processing large volumes of requests.*

### 5.2 Component interaction

- The next lesson covers moderation APIs for checking content for policy violations.
- This connects to rate limiting and quotas from the LLM APIs Fundamentals module because batch jobs use their own limits instead of your live ones.
- It reuses the Files API from the previous lesson where fine-tuning data was uploaded the same way.
- The body of each line is the same request you send to chat completions or the Responses API or the embeddings API earlier in this module.

### 5.3 Scalability considerations

Each OpenAI batch file can hold up to 50,000 requests and be up to 200 MB. Larger jobs are split into several files and batches. Keep each batch to one model. Since you cannot predict exactly when a batch finishes design the pipeline so that later steps start when results arrive instead of at a fixed time.

### 5.4 Where it fits in production

Production applications use the batch API for tasks like bulk summarization large-scale data labeling and any non-urgent high-volume processing job.

---

## 6. Examples

### 6.1 Beginner example

Upload a prepared batch_input.jsonl and create the batch. The metadata field is a handy place for your own job label.

```python
from openai import OpenAI

client = OpenAI()

batch_file = client.files.create(
    file=open("batch_input.jsonl", "rb"),
    purpose="batch",
)

batch = client.batches.create(
    input_file_id=batch_file.id,
    endpoint="/v1/chat/completions",
    completion_window="24h",
    metadata={"job": "archive-summaries"},
)
print(batch.id, batch.status)
```

### 6.2 Intermediate example

Poll the batch every few minutes then download and read the results. Output lines can arrive in any order so always use custom_id to match them.

```python
import json
import time
from openai import OpenAI

client = OpenAI()
batch_id = "batch_abc123"

while True:
    batch = client.batches.retrieve(batch_id)
    counts = batch.request_counts
    print(batch.status, counts.completed if counts else 0, "of", counts.total if counts else "?")
    if batch.status in {"completed", "failed", "expired", "cancelled"}:
        break
    time.sleep(300)

if batch.output_file_id:
    output_text = client.files.content(batch.output_file_id).text
    for raw in output_text.splitlines():
        row = json.loads(raw)
        body = row["response"]["body"]
        print(row["custom_id"], body["choices"][0]["message"]["content"])

if batch.error_file_id:
    print(client.files.content(batch.error_file_id).text)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A media company used the batch API to generate summaries for its entire multi-year article archive overnight at a fraction of the cost of processing each article synchronously.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below handles the parts you write yourself. It builds correct input lines and checks that ids are unique and the file is within limits. It then parses an output file in the real format and separates successes from failures. The sample output is out of order and contains one failed request so you can see both cases. It runs offline.

```python
import json

MAX_REQUESTS = 50_000
MAX_BYTES = 200 * 1024 * 1024


def build_line(custom_id, article, model="gpt-4.1-mini"):
    return {
        "custom_id": custom_id,
        "method": "POST",
        "url": "/v1/chat/completions",
        "body": {
            "model": model,
            "messages": [
                {"role": "system", "content": "Summarise the article in one sentence."},
                {"role": "user", "content": article},
            ],
            "max_tokens": 60,
        },
    }


def build_batch_file(lines):
    ids = [line["custom_id"] for line in lines]
    if len(ids) != len(set(ids)):
        raise ValueError("custom_id values must be unique")
    if len({line["body"]["model"] for line in lines}) != 1:
        raise ValueError("one batch file should use one model")
    text = "\n".join(json.dumps(line) for line in lines) + "\n"
    if len(lines) > MAX_REQUESTS or len(text.encode()) > MAX_BYTES:
        raise ValueError("split into several batch files")
    return text


def parse_results(output_text):
    answers, failures = {}, {}
    for raw in output_text.splitlines():
        row = json.loads(raw)
        response = row.get("response")
        if row.get("error") or response is None or response["status_code"] != 200:
            failures[row["custom_id"]] = row.get("error") or response
            continue
        answers[row["custom_id"]] = response["body"]["choices"][0]["message"]["content"]
    return answers, failures


if __name__ == "__main__":
    articles = {
        "art-1": "Monsoon arrives in Kerala two days early this year.",
        "art-2": "Bengaluru metro opens a new line to Electronic City.",
        "art-3": "RBI keeps the repo rate unchanged.",
    }
    lines = [build_line(cid, text) for cid, text in articles.items()]
    batch_text = build_batch_file(lines)
    print("Lines in batch file:", len(batch_text.splitlines()))
    print(batch_text.splitlines()[0][:80] + "...")

    try:
        build_batch_file(lines + [lines[0]])
    except ValueError as error:
        print("Rejected:", error)

    sample_output = "\n".join([
        json.dumps({"custom_id": "art-3", "response": {"status_code": 200, "body": {"choices": [{"message": {"content": "The RBI held rates steady."}}]}}, "error": None}),
        json.dumps({"custom_id": "art-1", "response": {"status_code": 200, "body": {"choices": [{"message": {"content": "Monsoon reached Kerala early."}}]}}, "error": None}),
        json.dumps({"custom_id": "art-2", "response": {"status_code": 429, "body": {"error": {"message": "Rate limit"}}}, "error": None}),
    ])
    answers, failures = parse_results(sample_output)
    for cid in articles:
        print(cid, "->", answers.get(cid, "FAILED, retry later"))
    print("Failed ids:", list(failures))
```

Output:

```text
Lines in batch file: 3
{"custom_id": "art-1", "method": "POST", "url": "/v1/chat/completions", "body": ...
Rejected: custom_id values must be unique
art-1 -> Monsoon reached Kerala early.
art-2 -> FAILED, retry later
art-3 -> The RBI held rates steady.
Failed ids: ['art-2']
```

### 7.2 Code explanation

- build_line creates one request line in the exact shape the Batch API expects with custom_id and method and url and body.
- build_batch_file refuses duplicate ids and mixed models and files over the request or size limits before you upload anything.
- parse_results reads every output line and keeps the answer text for successes and collects anything with an error or a non 200 status as a failure.
- The results are printed in the original article order even though the output file listed art-3 first. This is why custom_id matters.
- art-2 failed with a 429 so a real pipeline would put it in a follow up batch or retry it synchronously.

### 7.3 Best coding practices

- Use a meaningful unique custom_id such as your database row id so results map straight back.
- Validate the JSONL locally before uploading because one bad line fails the whole batch.
- Poll at a relaxed interval such as every few minutes or use webhooks.
- Always read the error file and plan a retry path for failed or expired requests.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK with client.files and client.batches.
- The anthropic SDK with client.messages.batches for the Anthropic equivalent.
- pandas or plain json for building input files and joining results back to your data.

### 8.2 Frameworks

Workflow tools such as Airflow or Prefect or a simple cron job are often used to create a batch at night and pick up results in the morning and load them into a database.

### 8.3 Tools

The OpenAI dashboard lists batches with their status and request counts. Command line tools like jq help you inspect large JSONL output files quickly.

### 8.4 When to use each

Use the Batch API for large non urgent jobs such as archive summaries or offline evaluation or bulk embeddings. Use synchronous calls when a user is waiting. Use your own concurrent async code when you need results within minutes but the volume is too high for one by one calls.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Batched requests cost about half of synchronous ones on OpenAI.
- Batch jobs use a separate rate limit pool so huge jobs do not slow your live product.
- No retry or concurrency code for the happy path.

### 9.2 Drawbacks

- Not suitable when someone is waiting for the answer.
- Results can take up to the full 24 hour window and the timing is not predictable.
- Some requests may fail or expire so you still need a retry path.

### 9.3 Trade-offs

The batch API trades immediacy for lower cost and higher throughput at scale.

### 9.4 Common mistakes

- Using the Batch API for requests that need an immediate response.
- Duplicate or missing custom_id values that make results impossible to match.
- Assuming output order matches input order.
- Ignoring the error file and silently losing failed requests.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses the batch API for large non-urgent workloads and reserves synchronous calls for interactive user-facing requests.

### 10.2 Optimization techniques

Group requests into fewer larger batches within the limits. Put shared instructions in the same position at the start of every request so prompt caching can help where the provider supports it.

### 10.3 Performance recommendations

Poll every few minutes rather than every second. Start downstream steps when the batch reports completed rather than on a fixed clock.

---

## 11. Real Company Usage

### 11.1 Google

Google offers batch prediction for Gemini models on Vertex AI and a batch mode in the Gemini API.

### 11.2 OpenAI

OpenAI's Batch API processes large volumes of requests within 24 hours at about 50 percent lower cost.

### 11.3 Anthropic

Anthropic offers the Message Batches API which also processes requests asynchronously at a discount.

### 11.4 Mistral AI

Mistral AI also offers a batch inference API for processing large sets of requests at lower cost.

### 11.5 Amazon

Amazon Bedrock supports batch inference where input and output files live in S3.

### 11.6 Microsoft

Azure OpenAI offers global batch deployments for running large OpenAI workloads asynchronously at lower cost.

### 11.7 Production architecture

A typical production architecture schedules batch jobs for large non-urgent workloads then processes the results file once the job completes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an archive summariser. Read articles from a CSV and write a batch input file with one summary request per article. Submit it and poll and then write the summaries back next to each article by custom_id. Use the helpers from section 7.

### 12.2 Step-by-step implementation

1. Load articles with pandas and use the article id as custom_id.
2. Build lines with build_line and write the file with build_batch_file.
3. Upload the file and create the batch as in example 6.1.
4. Poll as in example 6.2 and download the output and error files.
5. Use parse_results and save the summaries and list the failed ids for a retry batch.

### 12.3 Production-ready approach

A production-ready approach assigns unique identifiers to every request polls job status at a reasonable interval and handles partial failures within a batch gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a duplicate custom_id and an endpoint in the lines that does not match the endpoint passed to batches.create and reading the output file as if it were in input order. Another is forgetting that a batch with one malformed line fails validation entirely.

### 13.2 Debugging techniques

If a batch fails check batch.errors for the validation message. If results look mismatched check custom_id uniqueness. Run one or two requests from the file synchronously to confirm the body is correct before submitting thousands.

### 13.3 Monitoring

Monitor batch job completion time and failure rate especially as batch size grows.

### 13.4 Logging

Log batch job submissions and their final status supporting debugging of failed or delayed batches.

### 13.5 Security

Handle batch files containing sensitive data with the same care applied to other sensitive data including secure storage and cleanup after processing.

### 13.6 Cost optimization

Move every workload that can wait to the Batch API since it costs about half. Combine it with smaller models where quality allows. Check the usage field of the batch to track tokens per job.

---

## 14. Summary

### 14.1 Key takeaways

- The Batch API runs many requests asynchronously from a JSONL file within a 24 hour window.
- It costs about half of synchronous calls and uses a separate rate limit pool.
- Results come back in any order so match them with custom_id.
- Always handle the error file and expired requests.

### 14.2 Important points to remember

- Use the batch API for large non-urgent volumes of requests.
- Assign unique identifiers to every request for reliable result matching.
- The next lesson covers moderation APIs checking content for policy violations.

### 14.3 Quick revision

The batch API processes many requests together asynchronously offering lower cost and higher throughput for large non-urgent workloads. The next lesson covers moderation APIs checking content for policy violations.

