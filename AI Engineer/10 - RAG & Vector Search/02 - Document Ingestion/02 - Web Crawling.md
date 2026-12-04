# Web Crawling

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/web-crawling

The previous lesson covered data sources which are the many places RAG data comes from. This lesson covers web crawling. It is one specific and widely used technique for automatically gathering content from websites such as documentation portals and help centres.

![A crawler visiting pages and following links collecting content from the web](../images/web-crawling/1785844609317-116659768.png)

*This is exactly what web crawling does: it systematically visits pages and follows links to collect content.*

---

## 1. Introduction

### 1.1 What is it?

Web crawling means automatically visiting web pages and extracting their content and following their links to discover more pages. A crawler starts from one or more seed URLs and keeps a queue of pages still to visit. Crawling is about discovering pages. Scraping is about extracting specific data from a page. A RAG crawler usually does both: it finds every page and keeps the main text of each one.

### 1.2 Why does it exist?

Web crawling exists because copying hundreds or thousands of pages by hand is impractical and goes out of date quickly. An automated crawler can gather a whole site in minutes and run again whenever the site changes.

### 1.3 Why should you learn it?

Many RAG systems answer questions from web content such as product docs and help articles and public policy pages. Crawling well (staying in scope and respecting site rules and extracting clean text) decides how good that knowledge source will be.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student preparing a project report starts from one good article. It follows the references to related articles and from those to more references. The student skips sources that are off topic. A web crawler does the same thing automatically. It follows links from page to page and stays within a chosen scope.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A SaaS startup in Hyderabad wants its support assistant to answer from its public documentation site. The site has about 400 pages that link to each other and change every sprint. Web crawling gathers all of it automatically and can repeat the job after every release.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without web crawling the team would have to visit and copy every page by hand. The copy would go stale the moment the docs changed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Crawler | A program that automatically visits web pages and extracts content and links |
| Seed URL | The starting page or pages for a crawl |
| Frontier | The queue of discovered URLs that are still waiting to be visited |
| robots.txt | A file at the root of a site that tells crawlers which paths they may or may not fetch |
| Crawl scope | The rule that decides which links a crawler should follow such as same domain or a path prefix |
| Sitemap | An XML file listing a site's pages which lets a crawler find pages without following every link |

### 3.2 Fundamental principles

A crawler visits a page and extracts its content. It finds the links on that page and adds the new ones to the frontier. Then it visits the next page in the frontier and repeats this cycle until the frontier is empty or a page limit is reached. A set of already seen URLs makes sure no page is fetched twice.

![A crawler starting on a page extracting content finding links visiting each new link and repeating the cycle](../images/web-crawling/1785785421380-149506778.png)

*This repeating extract-and-follow cycle is exactly how a crawler can systematically cover an entire website.*

### 3.3 Important components

- A seed URL where crawling begins.
- A frontier queue and a seen set that track what to visit next and what was already found.
- A link extraction step that finds new URLs on the current page and turns relative links into full URLs.
- A scope rule and a robots.txt check that decide which discovered links may be followed.
- A content extractor that keeps the main text and drops scripts and menus and footers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with one or more seed URLs and read the site's robots.txt.
> - Take the next URL from the frontier and download the page if robots.txt allows it.
> - Extract the page text and the links on the page.
> - Normalise each link (make it absolute and drop #fragments) and keep only new links that are in scope.
> - Wait a short time to stay polite and repeat until the frontier is empty or the page limit is reached.

### 4.2 Internal processing

For each discovered link a crawler must decide whether to follow it. A link on the same domain and a relevant path usually gets followed. An external site or an irrelevant page such as a login or cart page usually does not.

![A discovered link being followed if it is on the same domain and a relevant path and not followed if it is an external site or irrelevant page](../images/web-crawling/1785785422781-567045620.png)

*This scope decision is exactly what keeps a crawler focused and prevents it from wandering endlessly across the entire internet.*

### 4.3 Data flow

Pages flow into the crawler one at a time. Each page's text flows out into the ingestion pipeline. Its links flow into the frontier of pages still to visit.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A responsible crawler reads a website's robots.txt rules first. It then crawls only the pages that the file allows and paces its requests. This is respectful and compliant crawling.

![A website having its robots.txt rules checked crawling only allowed pages resulting in respectful compliant crawling](../images/web-crawling/1785785424312-92371419.png)

*Following these rules is exactly what separates a responsible crawler from one that could cause problems or get blocked entirely.*

### 5.2 Component interaction

- Web crawling is one specific technique for gathering the web based data sources covered in the previous lesson.
- Content gathered by crawling flows into data cleaning and text normalisation later in this module before it is useful.
- The next lesson covers PDF parsing which handles file based sources instead of live web pages.

### 5.3 Scalability considerations

Crawling a large website needs careful pacing. Many crawlers keep to about one request per second per site and limit parallel connections. Large crawls also need a persistent frontier so a crash does not restart everything from zero.

### 5.4 Where it fits in production

Production ingestion pipelines schedule crawlers to run periodically or after a site is published. This keeps a RAG system's web based knowledge current.

---

## 6. Examples

### 6.1 Beginner example

Crawl a small site of five to ten pages such as a personal blog you own. Print each URL as it is crawled and check that every page was found once.

### 6.2 Intermediate example

Build a crawler that respects robots.txt and stays inside one documentation path such as /docs/. Add a page limit and a delay between requests. Then compare its results with the site's sitemap.xml to see if any pages were missed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Search engine crawlers such as Googlebot and Bingbot follow the same visit and extract and follow pattern taught here at enormous scale. Common Crawl is a non profit that publishes a free crawl of billions of web pages every month. Many language models used it as training data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working crawler. It uses requests to download pages and Python's built in html.parser to pull out the text and links so no extra parser library is needed. It checks robots.txt and uses a breadth first queue and stays on one domain and drops #fragments and waits between requests.

```python
import time
from collections import deque
from html.parser import HTMLParser
from urllib.parse import urldefrag, urljoin, urlparse
from urllib.robotparser import RobotFileParser

import requests

USER_AGENT = "DocsBot/1.0"


class PageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links, self.text, self.skip = [], [], 0

    def handle_starttag(self, tag, attrs):
        if tag in ("script", "style"):
            self.skip += 1
        href = dict(attrs).get("href")
        if tag == "a" and href:
            self.links.append(href)

    def handle_endtag(self, tag):
        if tag in ("script", "style"):
            self.skip -= 1

    def handle_data(self, data):
        if not self.skip and data.strip():
            self.text.append(data.strip())


def crawl(start_url, max_pages=20, delay=0.5):
    domain = urlparse(start_url).netloc
    robots = RobotFileParser(urljoin(start_url, "/robots.txt"))
    robots.read()

    queue, seen, pages = deque([start_url]), {start_url}, {}
    while queue and len(pages) < max_pages:
        url = queue.popleft()
        if not robots.can_fetch(USER_AGENT, url):
            print("blocked by robots.txt:", url)
            continue
        response = requests.get(url, headers={"User-Agent": USER_AGENT}, timeout=10)
        if response.status_code != 200 or "text/html" not in response.headers.get("Content-Type", ""):
            continue
        parser = PageParser()
        parser.feed(response.text)
        pages[url] = " ".join(parser.text)
        print("crawled:", url)

        for href in parser.links:
            link, _ = urldefrag(urljoin(url, href))
            if urlparse(link).netloc == domain and link not in seen:
                seen.add(link)
                queue.append(link)
        time.sleep(delay)
    return pages


if __name__ == "__main__":
    for url, text in crawl("http://localhost:8000/").items():
        print(url, "->", text)

```

Sample output when run against a small three page test site served on localhost (its robots.txt blocks /private/):

```text
crawled: http://localhost:8000/
crawled: http://localhost:8000/docs/install.html
crawled: http://localhost:8000/docs/usage.html
blocked by robots.txt: http://localhost:8000/private/keys.html
http://localhost:8000/ -> Docs home Install Usage Keys External
http://localhost:8000/docs/install.html -> Install Run pip install shopkit. Usage
http://localhost:8000/docs/usage.html -> Usage Call shopkit.start() to begin. Home
```

### 7.2 Code explanation

- PageParser collects link targets from anchor tags and the visible text. It ignores anything inside script and style tags.
- RobotFileParser reads robots.txt once and can_fetch checks every URL before it is downloaded.
- queue is the frontier. Using a deque with popleft gives breadth first order so pages near the start page are crawled first.
- seen stops the same URL from being queued twice. urldefrag removes #top style fragments so usage.html and usage.html#top count as one page.
- The netloc check enforces crawl scope. The external link and the robots blocked page are never downloaded.
- time.sleep(delay) keeps the crawler polite. The status and content type check skips errors and non HTML files.

### 7.3 Best coding practices

- Always check and respect a website's robots.txt rules before crawling it.
- Send a clear User-Agent and set a request timeout.
- Set a page limit and a delay between requests so you never overload the target website.
- Normalise URLs before checking the seen set or the same page will be crawled many times.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- BeautifulSoup and lxml which are popular for parsing HTML and extracting content. Scrapy is a full crawling framework.
- Playwright and Selenium for pages that need JavaScript to load their content.
- trafilatura for pulling the main article text out of a page without menus and footers.

### 8.2 Frameworks

Dedicated crawling frameworks like Scrapy provide built in scope control and request throttling and robots.txt support. They also handle retries and duplicate filtering.

### 8.3 Tools

Sitemap readers find a website's pages directly from sitemap.xml without discovering every link. LangChain also offers loaders such as RecursiveUrlLoader and SitemapLoader for quick experiments.

### 8.4 When to use each

Use a simple crawler for small static sites. Use a full framework like Scrapy for large crawls. Add a headless browser such as Playwright only for sites that render content with JavaScript because it is much slower.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automates gathering content from large interconnected websites.
- Can be scheduled to keep a knowledge source reasonably current over time.

### 9.2 Drawbacks

- Pages requiring login or heavy JavaScript rendering can be difficult to crawl.
- Poorly scoped crawling can waste resources on irrelevant pages or even get blocked by the target site.

### 9.3 Trade-offs

A rarely changing site only needs infrequent crawling while a frequently updated site needs crawling on a regular schedule to keep its content current.

![A rarely changing site needing infrequent crawling and a frequently updated site needing crawling on a regular schedule](../images/web-crawling/1785785425748-313265900.png)

*Matching crawl frequency to how often a site actually changes avoids both stale data and unnecessary crawling effort.*

### 9.4 Common mistakes

- Crawling too aggressively straining the target website or triggering a block.
- Not scoping the crawl properly wasting effort on irrelevant external pages.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always respects robots.txt and applies reasonable rate limiting when crawling any website.

### 10.2 Optimization techniques

Use a well-defined crawl scope from the start avoiding wasted effort on pages unrelated to the actual knowledge needed.

### 10.3 Performance recommendations

Schedule recrawls based on how frequently the target content actually changes rather than on a fixed arbitrary interval.

---

## 11. Real Company Usage

### 11.1 Google

Googlebot is Google's web crawler. Google documents how it follows robots.txt and sitemaps in its public Search Central guides. It is one of the largest crawling systems in the world.

### 11.2 OpenAI

OpenAI runs GPTBot to collect public web data for training and documents how site owners can block it in robots.txt. It also runs OAI-SearchBot for ChatGPT search results.

### 11.3 Meta

Meta documents its crawlers publicly. An example is facebookexternalhit which fetches pages to build link previews when someone shares a URL.

### 11.4 Common Crawl

Common Crawl is a non profit that crawls the web and releases the data for free. Its archives were a major part of the training data for many large language models including GPT-3.

### 11.5 Amazon

Amazon runs Amazonbot and documents how site owners can control it with robots.txt. Amazon Bedrock Knowledge Bases also offers a web crawler data source that ingests website pages into a RAG index.

### 11.6 Microsoft

Bingbot crawls the web for Microsoft Bing. Its results also ground Copilot answers.

### 11.7 Production architecture

A typical production system schedules crawlers to run periodically feeding freshly gathered web content into the broader document ingestion pipeline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple scope-limited crawler that gathers content from a small website you control or have permission to crawl.

### 12.2 Step-by-step implementation

1. Choose a small website with a handful of interconnected pages.
2. Check its robots.txt file to confirm crawling is allowed.
3. Write a crawler that starts from the homepage and follows only same-domain links.
4. Extract and store the text content from each page it visits.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated crawling framework with built-in rate limiting scheduling and robots.txt compliance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is following links outside the intended scope so the crawler wanders far beyond the relevant content. Another is not removing #fragments and query parameters such as ?utm_source so the same page is crawled many times.

### 13.2 Debugging techniques

If a crawl produces unexpected or irrelevant content check the scope rules deciding which links actually get followed.

### 13.3 Monitoring

Monitor crawl success rates and page counts over time watching for signs a website's structure has changed.

### 13.4 Logging

Log every URL visited and any errors encountered making it easier to diagnose crawling issues later.

### 13.5 Security

Never crawl pages that need a login without proper authorisation. Always respect a site's crawling rules and terms of service. Remember that crawled text may contain hidden instructions aimed at your language model (prompt injection) so treat it as untrusted data.

### 13.6 Cost optimization

Crawl only as frequently as content actually changes avoiding wasted compute and bandwidth on unnecessary recrawls.

---

## 14. Summary

### 14.1 Key takeaways

- Web crawling automatically visits pages extracts content and follows links to discover more.
- Respecting robots.txt and crawl scope keeps crawling responsible and efficient.
- Crawl frequency should match how often the target content actually changes.

### 14.2 Important points to remember

- A well-defined scope keeps a crawler from wandering into irrelevant territory.
- JavaScript-heavy pages may need specialized tools to crawl properly.
- The next lesson covers PDF parsing extracting text from document files.

### 14.3 Quick revision

Web crawling automatically visits web pages and extracts their content and follows links to discover more. It must stay in scope and respect site rules like robots.txt. The next lesson covers PDF parsing which extracts text from document files rather than live web pages.

