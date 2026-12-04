# Extracting Information from Websites

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-extracting-information-from-websites

Many browser agent tasks are about reading rather than clicking. Prices and results and listings all live on web pages. The tempting approach is to hand the page text to the model and ask for the numbers. That approach mixes up columns and stops at the first page. It even fills gaps from memory. **Extracting information from websites** reliably works the other way round. Code reads the page structure into named fields. It follows every page and checks every value. A missing value stays missing. The model works only on the clean data that comes out.

![From the price pages code reads cells by their headers and follows every page. It checks each value and the model summarises the clean rows](../images/aad-extracting-information-from-websites/overview.png)

*Code reads and checks. The model only summarises.*

This lesson covers which parts of extraction belong to code and which to the model. It also covers checking values and following pages. A Python example then reads a two page garlic price table and flags a bad row and a missing variety.

---

## 1. Understanding Extraction

These words describe pulling data out of pages.

- **Extraction:** Turning what a page shows into structured data.
- **Structured data:** Rows with named fields such as variety and price.
- **Header mapping:** Matching each column to a field by its heading text.
- **Pagination:** Data split across several pages joined by Next links.
- **Validation:** Rules that check whether an extracted value makes sense.
- **Missing value:** A field the page does not show which must stay empty.
- **Provenance:** The source address and time recorded with each row.

> 💡 **Think of It Like This**
> 
> Think of a clerk at the garlic mandi in Mandsaur copying the price board into a register. He copies column by column under the right headings. He turns every page of the notice book.
> 
> If a variety is not on the board today he leaves its line blank. He never writes yesterday's rate there. He notes the date and the board he copied from and he circles any rate that looks impossible.
> 
> **Copying under headings is header mapping and turning every page is pagination. The blank line is a missing value and the circle is validation.**

---

## 2. A Real Story: The Columns the Model Mixed Up

Mandsaur in Madhya Pradesh has one of the biggest garlic markets in India. Traders watch the morning prices closely before they sell.

### 2.1 The Setup

A garlic trader in Mandsaur used a browser agent to pull the morning prices from the mandi board's website. Owner Rajendra Dhakad shared the prices with buyers before noon. Developer Kirti Porwal gave the page text to the model and asked it to list the prices.

### 2.2 What Went Wrong

The model mixed up the minimum and modal price columns on two rows. It never looked at the second page. For one variety missing that day it wrote the price from the day before.

Rajendra sold 120 quintals of Ladwa garlic at what he thought was the modal price. It was really the minimum. That gap of Rs 800 a quintal cost him Rs 96,000.

![The whole page text was given to the model. It mixed up the min and modal columns so Ladwa was sold at the minimum price and Rs 96,000 was lost](../images/aad-extracting-information-from-websites/model-read.png)

*The model read the page like a story and not like a table.*

### 2.3 Reading With Code

Kirti moved the reading from the model to code.

> 💡 **Step by Step**
> 
> - Code read the table cells and matched each column by its heading.
> - The agent followed the Next link until no pages were left.
> - Prices became numbers and were checked against simple rules.
> - A variety missing from the site stayed empty and was marked missing.
> - Each row kept the source address and the time it was read.
> - The model only wrote a short summary from the clean rows.

---

## 3. Code or Model for Reading

Each part of extraction suits one of the two.

| Job | Better Done By | Why |
|---|---|---|
| Reading table cells | Code | Exact and the same every time |
| Matching columns to fields | Code using header names | Columns may move |
| Following pages | Code | A model may stop early |
| Checking values | Code | Rules never get tired |
| Summarising clean rows | The model | It writes clear words |
| Reading messy free text | The model with checks | Code struggles with it |

When a page has real structure such as a table or a list use it. Save the model for the parts that truly need language.

---

## 4. Checking What You Extract

Every value pulled from a page should pass simple checks before anyone uses it.

![Raw cell text such as 5,300 is turned into a number. If min is within modal within max the row is kept. If not it is flagged for a person](../images/aad-extracting-information-from-websites/checks.png)

*One rule caught a row that the site itself got wrong.*

- **Parse carefully:** Remove commas and turn text into numbers.
- **Range rules:** A modal price must sit between the minimum and the maximum.
- **Counts:** Check that you read as many rows as the page claims.
- **Missing stays missing:** Never fill a gap with an old or guessed value.
- **Keep the source:** Store the address and the time with every row.

> **Golden Rule**
> 
> Never let the model fill a missing value from memory. A gap must stay a gap.

---

## 5. Pages and Volume

Data often spreads over many pages. Read them all and read them gently.

- **Follow Next:** Click the Next link until it no longer exists.
- **Wait for each page:** Wait for the new address before reading again.
- **Cap the pages:** Stop at a set limit so a broken link cannot loop forever.
- **Remove repeats:** The same row may show up on two pages.
- **Go slowly:** Pause between pages. Check the site's robots.txt and terms and prefer an official download or API when the site offers one.

---

## 6. Extract a Table in Python

This example serves a garlic price table over two pages. Code reads each row by its headings and follows the Next link. It turns prices into numbers and checks them. Last it compares the result with the varieties the trader wanted and reports any that are missing.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
from urllib.parse import parse_qs, urlparse

from playwright.async_api import async_playwright

SITE = "https://mandi-board.example/garlic"
ROWS = {
    1: [("Desi", "4,200", "5,100", "5,600"), ("Ladwa", "6,100", "6,900", "7,400"), ("Mahadev", "5,000", "5,700", "6,200")],
    2: [("Riawan", "5,800", "5,300", "5,900"), ("Jamnagari", "4,600", "5,200", "5,500")],
}
WANTED = ["Desi", "Ladwa", "Mahadev", "Riawan", "Jamnagari", "Ooty"]
MAX_PAGES = 20


def page_html(n):
    body = "".join(f"<tr><td>{v}</td><td>{a}</td><td>{b}</td><td>{c}</td></tr>" for v, a, b, c in ROWS[n])
    nxt = f'<a href="{SITE}?page={n + 1}">Next</a>' if n + 1 in ROWS else ""
    return (f"<h1>Garlic prices in Rs a quintal page {n}</h1><table><tr><th>Variety</th><th>Min price</th>"
            f"<th>Modal price</th><th>Max price</th></tr>{body}</table>{nxt}")


async def serve(route):
    n = int(parse_qs(urlparse(route.request.url).query).get("page", ["1"])[0])
    await route.fulfill(content_type="text/html", body=page_html(n))


async def read_table(page):
    headers = [h.strip().lower().replace(" price", "") for h in await page.locator("th").all_inner_texts()]
    rows = []
    for row in await page.locator("tr:has(td)").all():
        cells = [c.strip() for c in await row.locator("td").all_inner_texts()]
        rows.append(dict(zip(headers, cells)))
    return rows


def clean(row, source):
    prices = {k: int(row[k].replace(",", "")) for k in ("min", "modal", "max")}
    ok = prices["min"] <= prices["modal"] <= prices["max"]
    check = "ok" if ok else "modal outside min and max so flagged"
    return {"variety": row["variety"], **prices, "check": check, "source": source}


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.route(f"{SITE}**", serve)
        await page.goto(SITE)
        found, pages = [], 0
        while True:
            pages += 1
            rows = await read_table(page)
            print(f"page {pages}  {len(rows)} rows read from the table")
            found += [clean(r, page.url) for r in rows]
            next_link = page.get_by_role("link", name="Next")
            if await next_link.count() == 0 or pages == MAX_PAGES:
                break
            await next_link.click()
            await page.wait_for_url(f"**page={pages + 1}")
        print()
        print(f"{'variety':<11}{'min':>7}{'modal':>7}{'max':>7}  check")
        by_name = {r["variety"]: r for r in found}
        for name in WANTED:
            r = by_name.get(name)
            if r is None:
                print(f"{name:<11}  not on the site today so left empty")
            else:
                print(f"{name:<11}{r['min']:>7}{r['modal']:>7}{r['max']:>7}  {r['check']}")
        print()
        print(f"pages read {pages}  rows {len(found)}  Riawan came from {by_name['Riawan']['source']}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as garlic_prices.py and run `python garlic_prices.py`.

```text
page 1  3 rows read from the table
page 2  2 rows read from the table

variety        min  modal    max  check
Desi          4200   5100   5600  ok
Ladwa         6100   6900   7400  ok
Mahadev       5000   5700   6200  ok
Riawan        5800   5300   5900  modal outside min and max so flagged
Jamnagari     4600   5200   5500  ok
Ooty         not on the site today so left empty

pages read 2  rows 5  Riawan came from https://mandi-board.example/garlic?page=2
```

### 6.3 How the Code Works

1. **page_html and serve.** Build the two price pages and the Next link between them.
2. **read_table.** Reads the headings and then each row into a dictionary keyed by heading.
3. **clean.** Turns prices into numbers and checks that the modal sits between min and max. It also stores the page address the row came from.
4. **The while loop.** Follows Next until there is no Next link or MAX_PAGES is reached and waits for each new page.
5. **by_name.** Keys rows by variety so a row repeated on two pages is kept only once.
6. **WANTED.** The varieties the trader needs so missing ones are reported and never guessed.

Look at the table. The Riawan row was flagged because its modal price sat below its minimum. That was a mistake on the site itself. Ooty was not on the site that day so its line stayed empty. The last line shows the source kept with a row so anyone can check it against the site.

### 6.4 Try These Changes Yourself

1. Swap the Min and Max columns on page 2 and see the header mapping still read them right.
2. Add a third page and check that the loop picks it up.
3. Add the time each row was read next to its source and print one full row.

---

## 7. Common Mistakes

These mistakes turn a website into wrong numbers.

### 7.1 Mistakes Teams Make

- Asking the model to read prices from raw page text.
- Matching columns by their position.
- Stopping at the first page.
- Filling gaps from memory or yesterday's data.
- Using numbers with no range checks.
- Keeping no record of the source and the time.

> **Golden Rule**
> 
> Match columns by their headings and never by their order. Sites move columns more often than they rename them.

---

## 8. Interview Questions

These questions check whether you can extract data reliably.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why read tables with code instead of the model? | Code is exact and never mixes up columns. |
| What is header mapping? | Matching each column to a field by its heading. |
| How should a missing value be handled? | Leave it empty and mark it missing. |
| What is a simple price check? | The modal price must sit between the minimum and the maximum. |
| How do you read paginated data? | Follow Next until it is gone with a cap on pages. |
| What is provenance? | The source address and time stored with each row. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Code reads structure and the model summarises.
- Match columns by headings.
- Follow every page with a cap.
- Check values and flag the odd ones.
- Keep gaps as gaps and record the source.

### 9.2 What Comes Next

Reading is half the job. The next lesson **Filling Forms** covers entering data on pages.

