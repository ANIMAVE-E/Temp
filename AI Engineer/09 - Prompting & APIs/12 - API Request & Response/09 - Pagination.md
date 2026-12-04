# Pagination

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/pagination

The previous lesson on retry mechanisms showed how to recover when a single call fails. This lesson handles a different problem. Some API calls return a list such as your uploaded files or your fine tuning jobs or your batch jobs. That list can hold thousands of items so the API sends it back one page at a time. This is called pagination.

![A large collection of results like all fine-tuned models returned in smaller manageable pages resulting in the client requesting additional pages as needed](../images/pagination/1785910910463-801999551.png)

*This is exactly what pagination does: breaking a large collection of results into smaller manageable pages the client can retrieve incrementally.*

---

## 1. Introduction

### 1.1 What is it?

Pagination means an API returns a long list in small chunks called pages. Each response holds one page of items plus a small piece of information that tells you how to ask for the next page. You keep asking until the API says there is nothing more.

### 1.2 Why does it exist?

A single response with 50,000 items would be slow to build and slow to send and heavy to parse. It would also hold a database query open for a long time on the server. Pages keep every response small and fast. They also let a client stop early when it has found what it needs.

### 1.3 Why should you learn it?

In LLM work you meet paginated endpoints all the time. Listing files and fine tuning jobs and batches and vector stores on OpenAI is paginated. So is listing message batches and models on Anthropic and listing models on Gemini. If you only read the first page your code will silently miss data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Search for running shoes on Flipkart and you get the first 40 results with a Next button at the bottom. Nobody wants all 8,000 results on one screen. Pagination gives an API the same Next button. The response says here are 20 items and here is how to get the next 20.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad team wrote a nightly cleanup script that deleted uploaded files older than 30 days. It called the list files endpoint once and deleted what came back. For months their storage bill kept growing. The script only ever saw the first page of results and thousands of older files were never touched. The fix was a few lines that followed the cursor until has_more was false.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The response body lesson described one request and one response. A list endpoint breaks that one to one picture because the data you want spans many responses. You need a loop with a clear stop condition and a way to carry your position from one request to the next.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Page | One response's worth of items from a longer list |
| Page size or limit | How many items you ask for per page. OpenAI list endpoints accept limit and cap it (often at 100) |
| Offset pagination | Ask for items by position such as skip 40 and take 20 |
| Cursor pagination | Ask for items that come after a marker such as the id of the last item you saw |
| Page token | An opaque string from the server that you send back to get the next page (Google style nextPageToken) |
| has_more | A flag in the response that says whether another page exists |

### 3.2 Fundamental principles

Offset pagination is simple. Page 3 with a page size of 20 means skip 40 and take 20. It breaks when the list changes while you read it. If a new item is added at the top then every item shifts down by one and you see one item twice. If an item is deleted you skip one. Cursor pagination avoids this. You ask for the 20 items after file-abc so new items at the top do not move your position. Most LLM provider APIs use cursors for this reason.

![Returning everything at once being slow and heavy for large collections compared with pagination using small fast pages fetched incrementally as needed](../images/pagination/1785910912504-493368134.png)

*This comparison shows exactly why pagination matters for any endpoint potentially returning a large number of results.*

### 3.3 Important components

- A page size parameter such as limit that controls how many items come back.
- A position marker. This is an offset number or a cursor such as after or after_id or a page token.
- A stop signal such as has_more being false or a missing next page token.
- Stable ordering on the server such as newest first by creation time so that pages do not overlap.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Request the first page with a limit and no cursor.
> - Process the items in data.
> - Check the stop signal. If has_more is false you are done.
> - Take the cursor for the next page. In OpenAI lists this is the id of the last item sent as after.
> - Request the next page with the same filters and the new cursor and repeat.

### 4.2 Internal processing

A typical OpenAI list response looks like this. object is list. data is an array of items. has_more is true or false. Many list endpoints also return first_id and last_id. Anthropic list responses use the same shape with after_id and before_id as the request parameters. Google APIs return a nextPageToken string instead and expect it back as pageToken.

![Client requesting the first page of a large result set server returning a limited page plus a continuation token client requesting the next page process repeating until all needed results retrieved](../images/pagination/1785910914182-657535327.png)

*This flow is exactly the practical process behind reliably retrieving a large collection of results without one massive slow request.*

### 4.3 Data flow

There are three common patterns. Offset based uses numbers such as offset and limit or page and per_page. Cursor based uses an item id such as after or starting_after. Token based uses an opaque token from the server. GitHub is a fourth variant because it puts the next page URL in a Link response header instead of the body.

![Common pagination patterns including cursor-based using a token to fetch the next page offset-based using a numeric starting point and a has more flag indicating additional pages exist](../images/pagination/1785910915844-321538033.png)

*Recognizing these common patterns is exactly what a developer needs to correctly implement pagination against any given API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The client owns the loop and the server owns the order. The server sorts the list in a fixed order and cuts it into pages. The client keeps the cursor between calls and joins or processes the pages. For large lists it is better to process each page as it arrives instead of storing everything in memory first.

![An application needing a full list of many resources requests fetching results page by page using pagination each page combined into a complete result set application having the full list without one massive request](../images/pagination/1785910917505-909982929.png)

*This end-to-end view is exactly how pagination lets an application reliably work with a collection of any size regardless of how large it grows.*

### 5.2 Component interaction

- It builds on the response body lesson because has_more and the cursor fields are part of the response body.
- Every page request is a GET with no side effect so the retry mechanisms from the previous lesson can safely retry a failed page.
- Rate limiting from the LLM APIs Fundamentals module matters here because reading many pages quickly can use up your request quota.
- The next lesson covers idempotency which decides whether requests that create or change data are safe to repeat.

### 5.3 Scalability considerations

Pagination lets an API serve a list of any size with predictable response times. Cursor pagination also scales better on the server. A database can jump straight to the row after the cursor using an index while a large offset forces it to read and throw away every skipped row.

### 5.4 Where it fits in production

In production you paginate whenever you sync or audit or clean up resources. Typical jobs are exporting all batch results or listing every fine tuning job for a cost report or deleting old files from a vector store.

---

## 6. Examples

### 6.1 Beginner example

The OpenAI Python SDK paginates for you. A list call returns a page object. Its data and has_more fields hold the first page. If you loop over the page object itself the SDK fetches the next pages as needed. The script below uses a fake server through httpx.MockTransport so it runs offline. The fake prints every request it receives so you can watch the after cursor move.

```python
import httpx
from openai import OpenAI

FILES = [
    {"id": f"file-{n}", "object": "file", "bytes": 1000 * n, "created_at": 1700000000 + n,
     "filename": f"notes-{n}.jsonl", "purpose": "batch", "status": "processed"}
    for n in range(1, 6)
]

def fake_api(request):
    limit = int(request.url.params.get("limit", 20))
    after = request.url.params.get("after")
    start = 0
    if after:
        start = [f["id"] for f in FILES].index(after) + 1
    page = FILES[start:start + limit]
    print("GET", request.url.path, dict(request.url.params))
    return httpx.Response(200, json={
        "object": "list",
        "data": page,
        "first_id": page[0]["id"] if page else None,
        "last_id": page[-1]["id"] if page else None,
        "has_more": start + limit < len(FILES),
    })

client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_api)),
)

first_page = client.files.list(limit=2)
print("first page:", [f.id for f in first_page.data], "has_more:", first_page.has_more)

all_ids = [f.id for f in client.files.list(limit=2)]
print("all files:", all_ids)
```

Output:

```text
GET /v1/files {'limit': '2'}
first page: ['file-1', 'file-2'] has_more: True
GET /v1/files {'limit': '2'}
GET /v1/files {'limit': '2', 'after': 'file-2'}
GET /v1/files {'limit': '2', 'after': 'file-4'}
all files: ['file-1', 'file-2', 'file-3', 'file-4', 'file-5']
```

The first list call fetched one page only. The second list call was looped over so the SDK sent three requests and stopped when has_more became false. You never built a cursor by hand.

### 6.2 Intermediate example

Sometimes you want control over each page. You might want to show progress or stop early or work on one page at a time to save memory. Page objects have has_next_page and get_next_page methods for this. This example adds up the size of all files one page at a time.

```python
import httpx
from openai import OpenAI

FILES = [
    {"id": f"file-{n}", "object": "file", "bytes": 1000 * n, "created_at": 1700000000 + n,
     "filename": f"notes-{n}.jsonl", "purpose": "batch", "status": "processed"}
    for n in range(1, 8)
]

def fake_api(request):
    limit = int(request.url.params.get("limit", 20))
    after = request.url.params.get("after")
    start = [f["id"] for f in FILES].index(after) + 1 if after else 0
    page = FILES[start:start + limit]
    return httpx.Response(200, json={
        "object": "list",
        "data": page,
        "has_more": start + limit < len(FILES),
    })

client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_api)),
)

total_bytes = 0
page = client.files.list(limit=3)
page_number = 1
while True:
    ids = [f.id for f in page.data]
    total_bytes += sum(f.bytes for f in page.data)
    print(f"page {page_number}: {ids}")
    if not page.has_next_page():
        break
    page = page.get_next_page()
    page_number += 1

print("total bytes:", total_bytes)
```

Output:

```text
page 1: ['file-1', 'file-2', 'file-3']
page 2: ['file-4', 'file-5', 'file-6']
page 3: ['file-7']
total bytes: 28000
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An edtech company in Noida runs thousands of fine tuning and batch jobs a month. A nightly report walks every page of the batch jobs list with a limit of 100. It stops as soon as it reaches jobs older than yesterday because the list is sorted newest first. It writes each job's status and token counts to their warehouse. Stopping early means the report makes 2 or 3 requests instead of reading the whole history every night.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a from scratch comparison of offset and cursor pagination. Both readers walk a list of jobs that is sorted newest first with a page size of 4. After the first page a new job is created and it lands at the top of the list just as it would in a real system. Watch what each reader returns.

```python
def new_store():
    return [f"job-{n:02d}" for n in range(10, 0, -1)]


def page_by_offset(store, offset, limit):
    return store[offset:offset + limit]


def page_by_cursor(store, after, limit):
    start = store.index(after) + 1 if after else 0
    page = store[start:start + limit]
    return {"data": page, "has_more": start + limit < len(store)}


def read_all_offset(store, limit=4):
    seen, offset = [], 0
    while True:
        page = page_by_offset(store, offset, limit)
        seen.extend(page)
        if offset == 0:
            store.insert(0, "job-11")
        if len(page) < limit:
            return seen
        offset += limit


def read_all_cursor(store, limit=4):
    seen, after = [], None
    while True:
        page = page_by_cursor(store, after, limit)
        seen.extend(page["data"])
        if after is None:
            store.insert(0, "job-11")
        if not page["has_more"]:
            return seen
        after = page["data"][-1]


def report(name, result):
    duplicates = sorted({j for j in result if result.count(j) > 1})
    print(f"{name}: {len(result)} items, duplicates: {duplicates}")
    print("   ", result)


if __name__ == "__main__":
    report("offset", read_all_offset(new_store()))
    report("cursor", read_all_cursor(new_store()))
```

Output:

```text
offset: 11 items, duplicates: ['job-07']
    ['job-10', 'job-09', 'job-08', 'job-07', 'job-07', 'job-06', 'job-05', 'job-04', 'job-03', 'job-02', 'job-01']
cursor: 10 items, duplicates: []
    ['job-10', 'job-09', 'job-08', 'job-07', 'job-06', 'job-05', 'job-04', 'job-03', 'job-02', 'job-01']
```

### 7.2 Code explanation

- page_by_offset slices by position. page_by_cursor finds the item named in after and returns the items that follow it.
- Both readers insert job-11 at the top after reading the first page to simulate a job created during the read.
- The offset reader asks for offset 4 next. Because everything shifted down by one it gets job-07 again. A deletion would instead make it skip an item.
- The cursor reader asks for items after job-07. The new item does not change that position so there are no duplicates and no gaps.
- job-11 is not in either result because it was created after the read started. A later sync will pick it up.

### 7.3 Best coding practices

- Loop until has_more is false or the next page token is missing. Never assume one page is the whole list.
- Prefer the SDK's auto pagination over hand written cursor code.
- Treat cursors and page tokens as opaque. Do not build or edit them yourself.
- Keep the same filters and sort order on every page request or the pages will not line up.
- Process large lists page by page instead of loading everything into memory.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI and Anthropic Python SDKs which return page objects that auto paginate when you iterate over them.
- boto3 paginators for AWS APIs such as Bedrock which follow NextToken for you.
- Google API client libraries which follow nextPageToken through pager objects.
- Python generators for your own APIs so that callers can write a simple for loop over all items.

### 8.2 Frameworks

If you build your own API with FastAPI you design pagination yourself. A common choice is to accept limit and after as query parameters and return data and has_more. Libraries such as fastapi-pagination can add offset and cursor pages for you.

### 8.3 Tools

Use an API client such as Postman or plain curl to look at a real list response. Check which field holds the cursor and what the maximum page size is before you write the loop.

### 8.4 When to use each

Use auto pagination when you need every item. Use manual page by page control when you need progress output or early stopping or per page error handling. Use cursor pagination when you design your own API for data that changes often. Offset pagination is fine for small lists that rarely change or for UIs that need jump to page 7.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every response stays small and fast however large the full list grows.
- Clients can stop early once they have what they need.
- Cursor pagination stays correct when items are added or removed during a read.

### 9.2 Drawbacks

- Reading a full list needs many round trips and each one counts against your rate limit.
- Offset pagination can return duplicates or skip items when the data changes.
- Cursor pagination cannot jump straight to page 50. You must walk the pages in order.
- A read that spans many pages is not a snapshot. Items created during the read may be missed.

### 9.3 Trade-offs

A bigger page size means fewer requests but slower and heavier responses. A smaller page size means quicker responses but more requests. For background jobs use the maximum page size the API allows. For a UI pick a size that fills one screen.

### 9.4 Common mistakes

- Reading only the first page and treating it as the full list.
- Using the wrong field as the cursor such as the first id instead of the last id. This creates an endless loop on the same page.
- Writing a while True loop with no stop condition when has_more is missing from an error response.
- Changing filters between pages so that page 2 belongs to a different query than page 1.

---

## 10. Best Practices

### 10.1 Industry standards

Most modern APIs use cursor or token pagination with a has_more flag or a next token. This includes OpenAI and Anthropic and Stripe and Google. Google's public API design guidance (AIP-158) standardises page_size and page_token and next_page_token.

### 10.2 Optimization techniques

Stop early when you can. If the list is sorted newest first and you only need today's items then break out of the loop at the first older item. Ask for only the fields you need if the API supports it.

### 10.3 Performance recommendations

Use the largest page size the API allows for batch jobs to cut round trips. Add a small pause or rely on retries for 429 when walking thousands of pages. Do not fetch pages in parallel with a cursor API because each page depends on the previous one.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI list endpoints such as files and fine tuning jobs and batches use cursor pagination with limit and after and return has_more. The official SDKs auto paginate when you iterate over the result as shown in section 6.1.

### 11.2 Anthropic

Anthropic list endpoints such as models and message batches accept limit with after_id or before_id and return has_more with first_id and last_id. The Python SDK also auto paginates.

### 11.3 Google

Google APIs including the Gemini API's models list use page tokens. You send pageSize and get back nextPageToken which you pass as pageToken in the next request. The pattern is documented in Google's API Improvement Proposals as AIP-158.

### 11.4 Stripe

Stripe list endpoints use limit with starting_after or ending_before and return has_more. Its client libraries offer auto pagination helpers. Stripe's design is one of the most copied cursor pagination styles.

### 11.5 Amazon Web Services

Most AWS list APIs including Amazon Bedrock return a NextToken when more results exist. The boto3 library provides paginator objects that follow NextToken for you.

### 11.6 GitHub

The GitHub REST API uses per_page and page parameters and returns the URLs of the next and last pages in the Link response header. Its GraphQL API uses cursors with first and after and a pageInfo object.

### 11.7 Production architecture

A typical production setup wraps every list endpoint in a generator that follows the cursor and yields items one by one. Callers write a simple for loop and never see cursors. The generator relies on the retry layer for failed pages and logs how many pages and items it read.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a resource auditor that lists every file in an OpenAI style API and reports the total size per purpose. Use httpx.MockTransport so it runs offline with a fake list of 250 files.

### 12.2 Step-by-step implementation

1. Create a fake list endpoint that supports limit and after and returns has_more.
2. Write a generator iter_files(client) that yields every file across all pages.
3. Group sizes by purpose and print a summary table.
4. Add a stop early option that ends the loop at the first file older than a given date.
5. Make the fake return 429 on one page and confirm the retry layer from the previous lesson recovers it.

### 12.3 Production-ready approach

A production ready version uses the SDK's auto pagination and the largest allowed limit and processes pages as they arrive. It logs pages and items read and has a safety cap on the number of pages so that a server bug cannot cause an endless loop.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The two most common bugs are reading only the first page and passing the wrong cursor. Passing the first id instead of the last id returns the same page forever. Forgetting to pass the cursor at all does the same.

### 13.2 Debugging techniques

If results look incomplete print has_more and the cursor for each page. If the loop never ends print the ids of each page and check whether the cursor is moving forward.

### 13.3 Monitoring

Watch the number of pages each job reads. A sudden jump means the list grew a lot or a stop condition broke. Also watch the time per page because a slow list endpoint can make a nightly job run into the morning.

### 13.4 Logging

Log the page number and item count and cursor for each page at debug level. At info level log a single summary line with total pages and items and time taken.

### 13.5 Security

Cursors and page tokens are opaque. Do not decode them or build them by hand because the provider can change their format at any time. If you build your own API sign or encrypt cursors so that clients cannot use them to reach data they should not see.

### 13.6 Cost optimization

List calls are usually free of token cost but they still count against request rate limits. Use the largest page size and stop early when you can. Cache the results of a full listing if several jobs need the same list.

---

## 14. Summary

### 14.1 Key takeaways

- Pagination returns a long list in pages with a marker that leads to the next page.
- Offset pagination is simple but can skip or repeat items when data changes. Cursor pagination stays correct.
- OpenAI and Anthropic use cursors with has_more and their SDKs auto paginate when you iterate.

### 14.2 Important points to remember

- Never assume the first page is the whole list.
- Loop until has_more is false or the next token is missing and keep the cursor opaque.
- Page requests are reads so they are safe to retry.
- The next lesson covers idempotency which makes requests that create or change data safe to retry.

### 14.3 Quick revision

Pagination splits long lists into pages. Follow the cursor until has_more is false and let the SDK do it for you when it can. Prefer cursors over offsets for data that changes. The next lesson covers idempotency.

