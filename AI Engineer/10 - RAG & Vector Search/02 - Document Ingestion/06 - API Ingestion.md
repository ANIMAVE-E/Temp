# API Ingestion

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/api-ingestion

The previous lesson covered database ingestion pulling data from structured systems. This lesson covers API ingestion pulling data from external services through their published interfaces instead of a direct database connection.

![Data pulled programmatically from an external API and added to the ingestion pipeline](../images/api-ingestion/1785844614178-343728140.png)

*This is exactly what API ingestion does: it pulls data from external services directly into the pipeline.*

---

## 1. Introduction

### 1.1 What is it?

API ingestion pulls data from a service by sending HTTP requests to its API and converting the returned data (usually JSON) into text documents with metadata for a RAG system.

Typical examples are pulling pages from Confluence or Notion tickets from Jira or Freshdesk records from Salesforce or Zoho CRM and posts from a company blog that exposes a REST API. You never touch the underlying database. You only see what the API returns.

### 1.2 Why does it exist?

Much valuable information lives inside SaaS tools and partner systems where you have no database access at all. The only supported way in is the published API with its own authentication pagination and rate limits. API ingestion is the pattern for reading that data reliably and repeatedly.

### 1.3 Why should you learn it?

API ingestion opens up access to a huge range of external data making it an essential technique for RAG systems that need more than just internal documents and databases.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Calling a business and asking a specific question gets a direct useful answer without needing to see their entire internal filing system. An API works the same way providing a structured way to ask for specific data without direct access to the underlying system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their assistant to answer questions using live data from a partner company's system that they can only access through that company's API. API ingestion solves this by pulling that external data in on a regular basis.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without API ingestion a RAG system would have no way to incorporate valuable data that lives entirely outside an organization's own databases and files.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| API | A defined interface an external service exposes for requesting data |
| Endpoint | One URL of the API such as /articles that returns one kind of data |
| Pagination | Splitting a large API response into multiple smaller pages |
| Cursor | An opaque token or next URL returned with a page that tells you how to fetch the following page |
| Rate limit | A cap on how many requests can be sent to an API within a given time |
| HTTP 429 | The status code an API returns when you exceed the rate limit often with a Retry-After header saying how long to wait |
| Exponential backoff | Waiting 1 then 2 then 4 seconds and so on between retries so a struggling API gets time to recover |

### 3.2 Fundamental principles

An ingestion job sends a request to an external API. The external service processes it and returns a JSON response that then gets converted into text documents.

![An ingestion job sending a request to an external API the external service returning a JSON response and this being converted into text documents](../images/api-ingestion/1785785778715-177706843.png)

*This request and response cycle is exactly how API ingestion pulls data from a service it does not have direct database access to.*

### 3.3 Important components

- An API endpoint defining exactly how to request specific data from the external service.
- Authentication credentials proving the ingestion job is authorized to access the data.
- A response parser converting the returned data format often JSON into usable text documents.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the relevant API endpoint and the data it can provide.
> - Authenticate the ingestion job to gain authorized access.
> - Send requests to the API handling pagination if the data spans multiple pages.
> - Convert the returned data into text documents for the rest of the ingestion pipeline.

### 4.2 Internal processing

A small dataset might return entirely in one request but a large dataset usually needs pagination retrieving the data page by page across multiple requests instead.

![A small dataset returning in one request and a large dataset needing pagination retrieved page by page](../images/api-ingestion/1785785780190-144230804.png)

*Handling pagination correctly is essential for reliably ingesting anything beyond a small simple API response.*

APIs paginate in three common ways. Page numbers (?page=3) are the simplest. Offset and limit (?offset=200&limit=100) are similar. Cursor pagination returns a next token or a next URL with every page and is the most reliable when data changes during the run because inserts do not shift the pages. Always follow whatever the API returns as the next pointer instead of guessing when to stop.

### 4.3 Data flow

Requests flow out to the external API and structured responses flow back in getting converted into text documents that join the rest of the ingestion pipeline.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An ingestion job authenticates using an API key or token producing an authenticated request that results in authorized data access from the external service.

![An ingestion job using an API key or token to make an authenticated request resulting in authorized data access](../images/api-ingestion/1785785783098-777294774.png)

*This authentication step is exactly what allows an ingestion job to access data an external service would otherwise keep protected.*

### 5.2 Component interaction

- API ingestion is one source type in this module alongside web crawling PDF parsing and database ingestion.
- Data returned through API ingestion still flows into data cleaning covered in the next lesson before it becomes usable.
- Incremental ingestion covered later in this module applies just as much to API sources as it does to databases. Many APIs accept a filter such as updated_since for exactly this.

### 5.3 Scalability considerations

An ingestion job sending many requests to an API can hit rate limits requiring the job to slow down or wait rather than overwhelming the external service.

![An ingestion job sending many requests checking whether an API rate limit was reached slowing down or waiting if so and continuing if not](../images/api-ingestion/1785785781643-792529197.png)

*Respecting rate limits is exactly what keeps API ingestion reliable and avoids getting the ingestion job blocked entirely.*

### 5.4 Where it fits in production

Production RAG systems commonly schedule API ingestion jobs to run periodically keeping external data reasonably current within the retrieval system.

---

## 6. Examples

### 6.1 Beginner example

Turning one JSON response into documents. The id and date go into metadata so later steps can cite and update them.

```python
import json

response_text = """
{"results": [
  {"id": 7, "title": "Monsoon delivery delays", "description": "Deliveries to Mumbai may take 2 extra days in July.", "updated_at": "2026-07-01"},
  {"id": 8, "title": "New pickup points", "description": "Pickup is now available at 40 metro stations in Delhi.", "updated_at": "2026-08-15"}
]}
"""

data = json.loads(response_text)
documents = [
    {"text": f"{item['title']}: {item['description']}",
     "metadata": {"source": "notices_api", "id": item["id"], "updated_at": item["updated_at"]}}
    for item in data["results"]
]
print(documents[1]["text"])
print(documents[1]["metadata"])
```

Output:

```text
New pickup points: Pickup is now available at 40 metro stations in Delhi.
{'source': 'notices_api', 'id': 8, 'updated_at': '2026-08-15'}
```

### 6.2 Intermediate example

Building an ingestion job that follows next links and lets the requests library retry 429 and 5xx responses with backoff. Retry honours the Retry-After header that most APIs send with a 429.

```python
import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

def make_session(api_key):
    retry = Retry(
        total=5,
        backoff_factor=1,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["GET"],
        respect_retry_after_header=True,
    )
    session = requests.Session()
    session.mount("https://", HTTPAdapter(max_retries=retry))
    session.headers["Authorization"] = f"Bearer {api_key}"
    return session

def fetch_all(session, url):
    while url:
        response = session.get(url, timeout=10)
        response.raise_for_status()
        data = response.json()
        yield from data["items"]
        url = data.get("next")
```

fetch_all is a generator so items can be turned into documents as they arrive instead of holding every page in memory.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Financial assistant applications often ingest live market data through external financial APIs keeping their retrieval-grounded answers current with the latest available information.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. To make it runnable without internet it starts a tiny local API that returns two articles per page and needs a bearer token. The ingestion function is the part you would reuse against a real API.

```python
import json
import os
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

import requests

ARTICLES = [{"id": i, "title": f"Article {i}", "description": f"Body of article {i}."} for i in range(1, 6)]

class FakeArticlesAPI(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Authorization") != "Bearer test-key":
            self.send_response(401)
            self.end_headers()
            return
        page = int(parse_qs(urlparse(self.path).query).get("page", ["1"])[0])
        start = (page - 1) * 2
        body = {"results": ARTICLES[start:start + 2], "next_page": page + 1 if start + 2 < len(ARTICLES) else None}
        payload = json.dumps(body).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, *args):
        pass

def get_with_retry(session, url, params, max_attempts=5):
    for attempt in range(max_attempts):
        response = session.get(url, params=params, timeout=10)
        if response.status_code in (429, 500, 502, 503, 504):
            wait = float(response.headers.get("Retry-After", 2 ** attempt))
            time.sleep(wait)
            continue
        response.raise_for_status()
        return response.json()
    raise RuntimeError(f"gave up on {url} after {max_attempts} attempts")

def ingest_from_api(base_url, api_key):
    session = requests.Session()
    session.headers["Authorization"] = f"Bearer {api_key}"
    documents = []
    page = 1
    while page is not None:
        data = get_with_retry(session, base_url, {"page": page})
        for item in data["results"]:
            documents.append({
                "text": f"{item['title']}: {item['description']}",
                "metadata": {"source": base_url, "id": item["id"]},
            })
        page = data["next_page"]
    return documents

server = ThreadingHTTPServer(("127.0.0.1", 0), FakeArticlesAPI)
threading.Thread(target=server.serve_forever, daemon=True).start()
base_url = f"http://127.0.0.1:{server.server_port}/articles"

docs = ingest_from_api(base_url, os.environ.get("ARTICLES_API_KEY", "test-key"))
server.shutdown()
print(len(docs), "documents ingested")
print(docs[-1]["text"])
```

Output:

```text
5 documents ingested
Article 5: Body of article 5.
```

### 7.2 Code explanation

- The original version called a placeholder URL so it could not run and it had no timeout and no status check. A 401 or 500 response would have crashed on data["results"] or looped forever.
- get_with_retry sets timeout=10 on every call retries 429 and 5xx responses and waits for Retry-After when the server sends it or for an exponentially growing delay otherwise.
- raise_for_status turns any other error such as 401 into an exception instead of silently ingesting nothing.
- The loop follows next_page from the response instead of guessing when the data ends. The key is read from an environment variable rather than written in code.

### 7.3 Best coding practices

- Always handle pagination properly to avoid silently missing data beyond the first page.
- Set a timeout on every request. requests waits forever by default.
- Retry only temporary failures (429 and 5xx) with backoff and fail loudly on 4xx errors such as 401 or 404.
- Keep API keys in environment variables or a secret manager and use a requests.Session to reuse connections.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The requests library a standard tool for making API calls in Python and httpx when you need async requests.
- urllib3 Retry and tenacity for retry and backoff logic.
- LangChain and LlamaIndex providing pre-built loaders (readers) for common services such as Confluence Notion GitHub and Jira.

### 8.2 Frameworks

Workflow orchestration tools such as Apache Airflow Prefect and Dagster schedule recurring API ingestion jobs retry failed runs and keep a history of what ran. Connector platforms such as Airbyte ship ready made API sources so you do not write pagination code for every SaaS tool.

### 8.3 Tools

API documentation and testing tools like Postman help understand an API's structure before writing ingestion code against it.

### 8.4 When to use each

Use API ingestion whenever relevant data lives behind an external service without direct database access.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Opens up access to valuable external data sources beyond an organization's own systems.
- Provides a structured well-defined way to request exactly the data needed.

### 9.2 Drawbacks

- Subject to the external service's rate limits and availability.
- Changes to an external API's structure can break ingestion without warning.

### 9.3 Trade-offs

API ingestion provides valuable access to external data but introduces a dependency on a service outside the organization's own control.

### 9.4 Common mistakes

- Ignoring pagination silently missing large portions of the available data.
- Sending requests too quickly triggering rate limits or getting temporarily blocked.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always handles pagination and rate limits gracefully when building any API ingestion job.

### 10.2 Optimization techniques

Cache API responses when appropriate avoiding redundant requests for data that has not actually changed.

### 10.3 Performance recommendations

Monitor an external API's documented rate limits and design ingestion jobs to stay comfortably within them.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft 365 Copilot connectors (earlier called Microsoft Graph connectors) pull content from outside services such as ServiceNow Salesforce and Jira through their APIs and index it so Copilot can ground its answers on it.

### 11.2 Amazon

Amazon Bedrock Knowledge Bases offer data source connectors for Confluence Salesforce and SharePoint. Each connector authenticates with the service API pages through the content and syncs it into the knowledge base.

### 11.3 GitHub

The GitHub REST API is a good public example of the rules this lesson covers. It paginates with a Link header that gives the next page URL and it enforces a documented hourly rate limit per authenticated user which any ingestion job must respect.

### 11.4 Open source

Airbyte and LlamaHub offer hundreds of open source API connectors. They are a good place to read real pagination and retry code before writing your own.

### 11.5 Production architecture

A typical production system runs API ingestion on a schedule from an orchestrator. Each run asks only for records updated since the last successful run respects rate limits with backoff stores the raw JSON for replay and then passes cleaned documents to chunking and embedding.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small ingestion job that pulls paginated data from a public API and converts it into text documents.

### 12.2 Step-by-step implementation

1. Choose a simple public API that returns paginated results.
2. Write an ingestion function that authenticates and requests the first page.
3. Extend it to loop through all remaining pages automatically.
4. Convert each returned item into a readable text document.

### 12.3 Production-ready approach

A production-ready approach handles authentication pagination and rate limits robustly with retry logic for transient failures.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is stopping after the first page of results silently missing the rest of the available data.

### 13.2 Debugging techniques

If ingested data seems incomplete check whether pagination is being handled correctly across every available page.

### 13.3 Monitoring

Monitor API ingestion job success rates and response times watching for signs the external service has changed or become unreliable.

### 13.4 Logging

Log the number of pages and records ingested from each API run supporting easier debugging and verification.

### 13.5 Security

Store API keys and credentials in environment variables or a secret manager and never embed them in ingestion code or commit them to Git. Ask for read only scopes when the API supports OAuth scopes. Respect the permissions of the source system: if a Confluence space is private to one team then store that in metadata and filter on it at retrieval time.

### 13.6 Cost optimization

Cache and reuse API responses where possible avoiding unnecessary repeated requests for unchanged data.

---

## 14. Summary

### 14.1 Key takeaways

- API ingestion pulls data from external services through their published interfaces.
- Pagination and rate limits are essential considerations for reliable API ingestion.
- It opens up access to valuable data beyond an organization's own systems.

### 14.2 Important points to remember

- Always handle authentication pagination and rate limits carefully.
- API ingestion introduces a dependency on an external service's availability and structure.
- The next lesson covers data cleaning preparing raw ingested text for use.

### 14.3 Quick revision

API ingestion pulls data from external services by sending requests to their published interfaces handling authentication pagination and rate limits along the way. The next lesson covers data cleaning the essential step of preparing all this raw ingested text regardless of its original source for actual use.

