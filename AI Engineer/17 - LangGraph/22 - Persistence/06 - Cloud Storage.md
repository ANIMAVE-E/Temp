# Cloud Storage

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/cloud-storage

The File Storage topic saved generated files to local disk. That works for a single server. Once a deployment runs on several servers a file saved by one server does not exist on the others. The previous topic ended on exactly this limitation.

Cloud object stores such as Amazon S3 and Google Cloud Storage and Azure Blob Storage fix it. Every server saves files to the same shared and durable store. Any server can then read any file no matter which server created it.

![Cloud Storage a shared object store reachable from any server replacing a single machine local disk](../images/cloud-storage/1786092053950-596833717.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine the reporting agent from the previous topic. It worked on one machine during testing. In production it ran on three servers behind a load balancer. A report created by server 1 could not be downloaded when the next request landed on server 2 because the file lived only on server 1's disk. Moving reports to an S3 bucket fixed it. Every server could now reach every file.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A multi server deployment needs one place for files that every server can reach. A single machine's disk cannot provide that and a shared network drive is slow and fragile to run yourself.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Object stores are shared and very durable and scale without any disk management. They can also hand files straight to users through signed links so your app servers do not have to stream large downloads.

---

## 2. Core Concepts

### 2.1 Object stores over local disks

An object store keeps files as objects inside a bucket. Each object has a key such as reports/cust-42/2026-Q3.txt. The slashes look like folders but the key is just a name. You read and write objects over HTTPS with an SDK such as boto3 so any server with the right credentials can reach them.

### 2.2 The same reference pattern

The pattern from the previous topic stays the same. The database and the graph state store only a reference. Now the reference is the bucket and object key instead of a local path. Store the key rather than a full URL so you can change domains or add a CDN later.

### 2.3 Uploading and retrieving objects

put_object uploads bytes under a key and get_object reads them back. Set ContentType on upload so browsers open the file correctly. A node uploads the file and returns the key as a normal state update as in Module 2. For large files use upload_file which splits the upload into parts automatically.

### 2.4 Signed URLs for downloads

Keep the bucket private. When a user needs a file your API checks that the user may see it and then creates a presigned URL with generate_presigned_url. The link works for a short time such as 15 minutes and lets the browser download straight from S3. Your server never streams the bytes.

### 2.5 Lifecycle rules for retention

A bucket lifecycle rule deletes objects automatically after a number of days or moves them to cheaper storage. A rule on the reports/ prefix that expires objects after 90 days replaces the cleanup job from the previous topic. Remember to also clear or ignore database references to expired files.

### 2.6 When local disk still suffices

A single server app or local development can keep using local disk from the previous topic. Cloud storage becomes necessary once more than one server must share the same files or once you need durability beyond one disk.

| Deployment shape | Best fit | Reference stored |
|---|---|---|
| Single server or local development | Local disk from the previous topic | Relative file path |
| Several servers or containers | Cloud Storage this topic | Bucket and object key |
| Users downloading files | Cloud Storage with presigned URLs | Key plus a short lived link made on request |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using cloud storage across servers**
> 
> - A node creates the file content on whichever server handled the request.
> - It builds a key from cleaned values such as reports/customer/period.txt.
> - It uploads with put_object and sets ContentType.
> - It returns the key as a state update and the app stores the key in its database.
> - Any server later reads the object by key or creates a presigned URL for the user.
> - A lifecycle rule deletes old objects automatically.

![Server 1 and Server 2 both reaching the same file through Cloud Storage the same object reachable from either server](../images/cloud-storage/1786092056040-814046039.png)

---

## 4. Architecture & System Design

### 4.1 A shared store behind a load balanced deployment

Every server behind the load balancer talks to the same bucket. No request depends on which server created a file. Servers can be added or replaced freely because none of them holds files on its own disk.

### 4.2 Credentials and access

Never put access keys in code. On AWS give the server an IAM role through EC2 instance profiles or ECS task roles or EKS service accounts and boto3 finds the credentials on its own. Grant only the actions the app needs such as s3:PutObject and s3:GetObject on one bucket. Keep Block Public Access turned on and share files through presigned URLs.

### 4.3 S3 compatible stores

Many stores speak the S3 API. Cloudflare R2 and MinIO and DigitalOcean Spaces work with boto3 when you pass endpoint_url to boto3.client. The code in this lesson then works with them almost unchanged.

---

## 5. Examples

### 5.1 A simple example

A LangGraph node uploads a note to a bucket and returns only the key. It needs boto3 and AWS credentials and an existing bucket.

```python
from typing import TypedDict
import boto3
from langgraph.graph import StateGraph, START, END

s3 = boto3.client("s3", region_name="ap-south-1")
BUCKET_NAME = "agent-generated-reports"

class State(TypedDict):
    ticket_id: str
    notes: str
    report_key: str

def upload_note(state: State) -> dict:
    key = f"tickets/{state['ticket_id']}.txt"
    s3.put_object(Bucket=BUCKET_NAME, Key=key, Body=state["notes"].encode("utf-8"))
    return {"report_key": key}

builder = StateGraph(State)
builder.add_node("upload_note", upload_note)
builder.add_edge(START, "upload_note")
builder.add_edge("upload_note", END)
graph = builder.compile()

result = graph.invoke({"ticket_id": "T-1001", "notes": "Customer asked for a GST invoice copy."})
print("Key in state:", result["report_key"])
```

Output:

```text
Key in state: tickets/T-1001.txt
```

### 5.2 A slightly bigger example

A download link function. It checks the object exists with head_object and then creates a presigned URL valid for 15 minutes. A missing object returns None so your API can answer 404.

```python
import boto3
from botocore.exceptions import ClientError

s3 = boto3.client("s3", region_name="ap-south-1")
BUCKET_NAME = "agent-generated-reports"
KEY = "reports/cust-42/2026-Q3.txt"

def download_link(key: str, minutes: int = 15) -> str | None:
    try:
        s3.head_object(Bucket=BUCKET_NAME, Key=key)
    except ClientError as err:
        if err.response["Error"]["Code"] == "404":
            return None
        raise
    return s3.generate_presigned_url(
        "get_object",
        Params={"Bucket": BUCKET_NAME, "Key": key},
        ExpiresIn=minutes * 60,
    )

url = download_link(KEY)
print("Link for existing report:", url.split("?")[0] if url else None)
print("Link expires in 900 seconds:", "X-Amz-Expires=900" in url if url else None)
print("Link for missing report:", download_link("reports/cust-42/1999-Q1.txt"))
```

Output when the report exists:

```text
Link for existing report: https://agent-generated-reports.s3.amazonaws.com/reports/cust-42/2026-Q3.txt
Link expires in 900 seconds: True
Link for missing report: None
```

The printed link has its signature query string cut off. The full URL carries the signature and expiry so it stops working after 15 minutes.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document generation agent runs on five servers behind a load balancer. Every report goes to a private S3 bucket under reports/customer/date. MongoDB stores the key next to the request details. When a user clicks download the API checks ownership and returns a presigned URL. A lifecycle rule moves reports to cheaper storage after 30 days and deletes them after a year.

---

## 6. Code Implementation

Upload generated content to an S3 bucket and return its key. The key is built from cleaned values and ContentType is set.

```python
import re
import boto3

s3 = boto3.client("s3", region_name="ap-south-1")
BUCKET_NAME = "agent-generated-reports"

def safe_part(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]", "_", value)

def upload_report(content: str, customer_id: str, period: str) -> str:
    key = f"reports/{safe_part(customer_id)}/{safe_part(period)}.txt"
    s3.put_object(
        Bucket=BUCKET_NAME,
        Key=key,
        Body=content.encode("utf-8"),
        ContentType="text/plain; charset=utf-8",
    )
    return key

key = upload_report("Quarterly summary for customer 42", "cust-42", "2026-Q3")
print("Uploaded report with key:", key)
```

Output:

```text
Uploaded report with key: reports/cust-42/2026-Q3.txt
```

The key uses the customer and period instead of the current time. Uploading the same report again replaces the object instead of creating a duplicate.

---

## 7. Libraries & Ecosystem

- boto3 the AWS SDK for Python for S3 and other AWS services.
- google-cloud-storage and azure-storage-blob for Google Cloud Storage and Azure Blob Storage.
- moto which fakes AWS services in memory so you can test S3 code without an account.
- aioboto3 when you need S3 calls inside async FastAPI routes.
- MongoDB or PostgreSQL from earlier topics to store the object keys.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Every server reaches the same files.
- Very high durability with no disks to manage.
- Presigned URLs let users download straight from storage.
- Lifecycle rules handle retention without a cleanup job.

### 8.2 Limitations

- Each call goes over the network so it is slower than local disk.
- You pay for storage and requests and data transfer out.
- Credentials and bucket permissions must be set up correctly or files can leak.

### 8.3 Alternatives to consider

For a single server deployment or local development File Storage from the previous topic stays simpler. Cloud storage earns its extra setup once several servers must share files.

---

## 9. Best Practices

- Store only the key in the database and in graph state.
- Keep buckets private and share files with short lived presigned URLs.
- Use IAM roles instead of access keys in code and grant the smallest set of actions.
- Set ContentType on upload and clean every value used in a key.
- Add a lifecycle rule on generated file prefixes.

---

## 10. Real Company Usage

Amazon S3 is the most widely used object store and its API is copied by Cloudflare R2 and MinIO and many others. AWS states S3 is designed for 99.999999999 percent durability.

Presigned URLs are the standard way web apps let users download private files from S3 without making the bucket public.

Teams usually start on local disk during development and move generated files to a bucket when they deploy to more than one server.

---

## 11. Hands-on Project

This project simulates two servers sharing one bucket. It uses moto's mock_aws so it runs on your laptop with no AWS account and no cost. Install boto3 and moto first. Server 1 runs the graph and uploads a report. Server 2 reads it back by key. The bucket also gets a 90 day lifecycle rule.

```python
import re
from typing import TypedDict
import boto3
from moto import mock_aws
from langgraph.graph import StateGraph, START, END

BUCKET_NAME = "agent-generated-reports"
REGION = "ap-south-1"

def safe_part(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]", "_", value)

class State(TypedDict):
    customer_id: str
    period: str
    summary_text: str
    report_key: str

def build_graph(s3):
    def generate_and_upload_report(state: State) -> dict:
        key = f"reports/{safe_part(state['customer_id'])}/{safe_part(state['period'])}.txt"
        content = f"Report for {state['customer_id']} ({state['period']})\n\n{state['summary_text']}\n"
        s3.put_object(
            Bucket=BUCKET_NAME,
            Key=key,
            Body=content.encode("utf-8"),
            ContentType="text/plain; charset=utf-8",
        )
        return {"report_key": key}

    builder = StateGraph(State)
    builder.add_node("generate_and_upload_report", generate_and_upload_report)
    builder.add_edge(START, "generate_and_upload_report")
    builder.add_edge("generate_and_upload_report", END)
    return builder.compile()

with mock_aws():
    setup = boto3.client("s3", region_name=REGION)
    setup.create_bucket(
        Bucket=BUCKET_NAME,
        CreateBucketConfiguration={"LocationConstraint": REGION},
    )
    setup.put_bucket_lifecycle_configuration(
        Bucket=BUCKET_NAME,
        LifecycleConfiguration={
            "Rules": [{
                "ID": "expire-reports",
                "Filter": {"Prefix": "reports/"},
                "Status": "Enabled",
                "Expiration": {"Days": 90},
            }]
        },
    )

    server_1 = boto3.client("s3", region_name=REGION)
    server_2 = boto3.client("s3", region_name=REGION)

    graph = build_graph(server_1)
    result = graph.invoke({
        "customer_id": "cust-42",
        "period": "2026-Q3",
        "summary_text": "Spending rose 12 percent mainly on software licences.",
    })
    key = result["report_key"]
    print("Server 1 uploaded:", key)

    obj = server_2.get_object(Bucket=BUCKET_NAME, Key=key)
    print("Server 2 read", obj["ContentLength"], "bytes of", obj["ContentType"])
    print(obj["Body"].read().decode("utf-8"), end="")

    rule = server_2.get_bucket_lifecycle_configuration(Bucket=BUCKET_NAME)["Rules"][0]
    print("Lifecycle rule:", rule["ID"], "expires after", rule["Expiration"]["Days"], "days")
```

Output:

```text
Server 1 uploaded: reports/cust-42/2026-Q3.txt
Server 2 read 84 bytes of text/plain; charset=utf-8
Report for cust-42 (2026-Q3)

Spending rose 12 percent mainly on software licences.
Lifecycle rule: expire-reports expires after 90 days
```

Server 2 read the file using only the key that server 1 put in graph state. To use a real bucket remove the with mock_aws() block and the create_bucket call and point BUCKET_NAME at a bucket your IAM role can access.

---

## 12. Production Tips & Debugging

- AccessDenied usually means the IAM role lacks s3:PutObject or s3:GetObject on that bucket or prefix.
- NoCredentialsError means boto3 found no credentials. Check the instance role or the AWS_PROFILE in use.
- A presigned URL that fails right away often has a region mismatch. Create the client with the bucket's region.
- Use moto in unit tests so tests never touch a real bucket.
- Watch request costs when many small files are written. Batch or combine where you can.

> **Common mistake**
> 
> Making the bucket public so the frontend can download files. Anyone who guesses a key can then read every customer's report. Keep the bucket private and hand out short lived presigned URLs after checking ownership.

---

## 13. Summary

Cloud Storage gives every server the same shared and durable place for files. It removes the single machine limit of local disk.

- Store the object key in the database and in state and never the bytes.
- Keep buckets private and use presigned URLs and IAM roles.
- Use lifecycle rules for retention.
- This closes Module 22 on Persistence. It covered SQLite and PostgreSQL and Redis and MongoDB and File Storage and Cloud Storage for an application's own data next to the Module 11 checkpointers. Module 23 starts with FastAPI Integration.

