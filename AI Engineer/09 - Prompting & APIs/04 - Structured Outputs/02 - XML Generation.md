# XML Generation

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/xml-generation

The previous lesson covered JSON generation. This lesson covers XML generation a different structured output format well suited to certain use cases where JSON is not the best fit like deeply nested or mixed content data.

![Data needing nested labeled structure requested as XML tags instead resulting in clearly nested self-describing output produced](../images/xml-generation/1785880990470-408957245.png)

*This is exactly what XML generation does: producing clearly nested self-describing output using tags well suited to certain structured data needs.*

---

## 1. Introduction

### 1.1 What is it?

XML generation means prompting a model to produce its response inside XML tags so that each piece of data sits in a named element such as 349. Elements can nest inside each other and can carry attributes like currency="INR". Your code then parses the tags to pull out the data. It is used both for full XML documents that another system needs and for lightweight tags like  that simply mark which part of a reply is which.

### 1.2 Why does it exist?

XML generation exists for two reasons. Some systems such as SOAP web services many banking and government integrations and file formats like SVG and Office documents are built on XML so asking for XML avoids a conversion step. And tags are easy for both models and code to work with when a reply mixes free text with structure because the text can sit naturally between the tags without the quote escaping JSON needs.

### 1.3 Why should you learn it?

Knowing when to reach for XML instead of JSON rounds out your structured output toolkit useful whenever a downstream system or task specifically calls for it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A nested outline with sections and sub-sections clearly labeled and indented can be easier to follow for certain deeply hierarchical content than a flat list. XML's nested tags serve a similar purpose for structured data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team integrating with a legacy enterprise system that only accepted XML found that prompting a model directly for XML output avoided a separate JSON-to-XML conversion step.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Delimiter-based prompting covered in an earlier module already used XML-style tags for separating prompt sections. This lesson extends that same tag-based approach to full structured output.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| XML | A tag based structured format using nested labelled elements |
| Element | One tagged piece of data in an XML document like 349 |
| Attribute | A name and value written inside an opening tag like |
| Root element | The single outer element that contains everything else. A well formed document has exactly one |
| Well formed XML | XML that follows the syntax rules: one root every tag closed in the right order and special characters like & and < escaped |
| Entity escaping | Writing & as & and < as < inside text so the parser does not mistake them for markup |

### 3.2 Fundamental principles

JSON is compact and great for simple key-value data. XML is more verbose but self-describing good for deep nesting or mixed content.

![JSON being compact and great for simple key-value data compared with XML being more verbose but self-describing and good for deep nesting or mixed content](../images/xml-generation/1785880992286-177299403.png)

*This comparison shows exactly where XML tends to have an edge over JSON: deeply nested structures or content mixing text with structure.*

### 3.3 Important components

- Clearly named tags defining exactly what each piece of data represents.
- Proper nesting reflecting the hierarchical relationship between different pieces of data.
- Well-formed structure with every opening tag matched by a closing tag.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the tags needed for each piece of data.
> - Instruct the model to respond using those XML tags.
> - The model generates nested tagged output.
> - The application parses the XML structure directly.

### 4.2 Internal processing

Models produce XML token by token just like any other text and nothing forces the output to be valid. The usual failures are predictable: prose or markdown code fences around the XML an unescaped & inside a name a tag that is opened but never closed or a different tag name from the one requested. Robust code therefore extracts the root element from the reply first then parses it and handles a parse error instead of crashing. Unlike JSON where OpenAI and Gemini offer schema constrained decoding most APIs do not enforce XML so validation is your job.

![Defining the tags needed instructing the model to respond using XML tags model generating nested tagged output application parsing the XML structure directly](../images/xml-generation/1785880993889-213956886.png)

*This flow is exactly the practical process for getting a model's output into a well-structured tag-based XML format.*

### 4.3 Data flow

The data flows from your prompt (which shows the exact tag shape and the escaping rule) to the model's raw text reply then through an extraction step that finds the root element then an XML parser and finally into Python objects your code can use. XML generation helps most for deeply nested or mixed content data for systems already standardised on XML and for delimiter style prompting where tags mark input and output sections.

![Where XML generation helps most including deeply nested or mixed content data systems already standardized on XML and delimiter-style prompting for input and output](../images/xml-generation/1785880995537-838833904.png)

*Recognizing these situations is exactly what tells you when XML is the better structured format choice over JSON.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application working with a system expecting XML requests nested XML tags in the prompt. The model generates structured tagged XML and the application parses the XML into usable data.

![An application working with a system expecting XML prompt requesting nested XML tags model generating structured tagged XML application parsing the XML into usable data](../images/xml-generation/1785880997151-648482594.png)

*This end-to-end view is exactly how XML generation fits into a real system that specifically requires or benefits from this format.*

### 5.2 Component interaction

- The next lesson covers markdown generation structured formatting for readable content.
- This connects directly to JSON generation covered in the previous lesson as an alternative structured format suited to different use cases.
- It also connects to delimiter-based prompting covered in an earlier module sharing the same underlying tag-based syntax.

### 5.3 Scalability considerations

XML output uses more tokens than equivalent JSON because every element name is written twice. In the token count example in section 7 the same two products cost 39 tokens as XML and 30 as JSON so XML is about 30 percent more expensive here. Across millions of calls that difference matters.

### 5.4 Where it fits in production

Production systems use XML generation specifically when integrating with XML-based systems or handling genuinely hierarchical mixed content data.

---

## 6. Examples

### 6.1 Beginner example

Ask for Blue Mug349 and show that exact shape in the prompt. A shown template is followed much more reliably than a description of the tags.

### 6.2 Intermediate example

Split a reply into sections with tags: ask the model to reason inside  and give the final reply inside . Your code shows only the answer to the user and keeps the reasoning in logs. The third code example in section 7 does exactly this with a simple regular expression.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An enterprise integration tool requests XML output specifically because the downstream legacy system only accepts XML avoiding a separate format conversion step entirely.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first script builds a prompt that shows the exact XML shape then parses a simulated model reply. The reply is wrapped in prose and a code fence the way models often answer so the code extracts the  element before parsing. A second reply with an unescaped & shows how a parse error is caught.

```python
import re
import xml.etree.ElementTree as ET


def build_xml_prompt(text):
    return (
        "Extract every product mentioned in the text below.\n"
        "Respond with only well-formed XML in exactly this shape and nothing else:\n"
        "<products>\n"
        '  <product currency="INR">\n'
        "    <name>...</name>\n"
        "    <price>...</price>\n"
        "  </product>\n"
        "</products>\n"
        "Escape & as &amp; and < as &lt; inside text.\n\n"
        f"<text>\n{text}\n</text>"
    )


def extract_xml(response_text, root_tag):
    match = re.search(rf"<{root_tag}\b.*?</{root_tag}>", response_text, re.DOTALL)
    if match is None:
        raise ValueError(f"No <{root_tag}> element found in the response")
    return match.group(0)


def parse_products(response_text):
    try:
        root = ET.fromstring(extract_xml(response_text, "products"))
    except (ValueError, ET.ParseError) as error:
        return {"error": str(error)}
    return [
        {
            "name": p.findtext("name"),
            "price": float(p.findtext("price")),
            "currency": p.get("currency"),
        }
        for p in root.findall("product")
    ]


if __name__ == "__main__":
    print(build_xml_prompt("The Blue Mug costs 349 rupees and the Tea & Coffee Set costs 1299 rupees."))
    print()

    simulated_response = """Here is the XML you asked for:
```xml
<products>
  <product currency="INR"><name>Blue Mug</name><price>349</price></product>
  <product currency="INR"><name>Tea &amp; Coffee Set</name><price>1299</price></product>
</products>
```"""
    print("Parsed:", parse_products(simulated_response))

    broken_response = "<products><product><name>Tea & Coffee Set</name><price>1299</price></product></products>"
    print("Broken:", parse_products(broken_response))
```

Running it prints:

```text
Extract every product mentioned in the text below.
Respond with only well-formed XML in exactly this shape and nothing else:
<products>
  <product currency="INR">
    <name>...</name>
    <price>...</price>
  </product>
</products>
Escape & as &amp; and < as &lt; inside text.

<text>
The Blue Mug costs 349 rupees and the Tea & Coffee Set costs 1299 rupees.
</text>

Parsed: [{'name': 'Blue Mug', 'price': 349.0, 'currency': 'INR'}, {'name': 'Tea & Coffee Set', 'price': 1299.0, 'currency': 'INR'}]
Broken: {'error': 'not well-formed (invalid token): line 1, column 30'}
```

The second script measures the token cost of the same data in JSON and XML with tiktoken (pip install tiktoken).

```python
import json
import tiktoken

encoding = tiktoken.get_encoding("o200k_base")

products = [{"name": "Blue Mug", "price": 349}, {"name": "Steel Bottle", "price": 499}]

as_json = json.dumps({"products": products})
as_xml = "<products>" + "".join(
    f"<product><name>{p['name']}</name><price>{p['price']}</price></product>" for p in products
) + "</products>"

print(as_json, "->", len(encoding.encode(as_json)), "tokens")
print(as_xml, "->", len(encoding.encode(as_xml)), "tokens")
```

Running it prints:

```text
{"products": [{"name": "Blue Mug", "price": 349}, {"name": "Steel Bottle", "price": 499}]} -> 30 tokens
<products><product><name>Blue Mug</name><price>349</price></product><product><name>Steel Bottle</name><price>499</price></product></products> -> 39 tokens
```

The third script shows the most common everyday use of XML tags in LLM apps: splitting a reply into sections and pulling out only the part you need.

```python
import re


def get_tag(text, tag):
    match = re.search(rf"<{tag}>(.*?)</{tag}>", text, re.DOTALL)
    return match.group(1).strip() if match else None


simulated_response = """<thinking>
The order was delivered 8 days ago and the return window is 10 days.
</thinking>
<answer>
Yes. You can return it for 2 more days.
</answer>"""

print("Shown to user:", get_tag(simulated_response, "answer"))
print("Kept in logs:", get_tag(simulated_response, "thinking"))
```

Running it prints:

```text
Shown to user: Yes. You can return it for 2 more days.
Kept in logs: The order was delivered 8 days ago and the return window is 10 days.
```

### 7.2 Code explanation

- build_xml_prompt shows the full tag shape including the root element and the attribute and states the escaping rule so the model has no guesswork.
- extract_xml uses a regular expression to find the  element inside the reply which removes any explanation text or code fences around it.
- parse_products uses ElementTree findall findtext and get to read nested elements and attributes and converts price to a number. A parse error or a missing root becomes an error value instead of a crash.
- The broken reply fails at column 30 because Tea & Coffee contains a raw & which is not legal in XML text.
- get_tag in the third script works on tagged sections even when the full reply is not a valid XML document because it only looks for one tag pair.

### 7.3 Best coding practices

- Always wrap XML parsing in error handling since a model can occasionally produce malformed or unmatched tags.
- Keep the requested tag structure as simple as the task allows reducing the risk of malformed nesting.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- xml.etree.ElementTree in the Python standard library for parsing XML.
- defusedxml a drop in safer wrapper around the standard parsers recommended for untrusted input such as model output.
- lxml a faster more feature rich library that also supports XML Schema validation.

### 8.2 Frameworks

LangChain's XMLOutputParser in langchain_core.output_parsers adds format instructions to a prompt and parses the XML reply into nested Python dictionaries. It uses defusedxml by default so that package must be installed.

### 8.3 Tools

XML Schema (XSD) validators such as the one in lxml confirm a model's XML matches the exact structure a downstream system expects before you send it on.

### 8.4 When to use each

Use XML when integrating with an XML-based system or handling deeply nested mixed content. Use JSON for most other structured output needs given its typically more compact size.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- XML handles deep nesting and mixed text and structure more naturally than JSON in some cases.
- XML integrates directly with systems and standards already built around it.

### 9.2 Drawbacks

- XML output is generally more verbose than equivalent JSON using more tokens for the same data.
- A model can occasionally produce malformed XML especially with deep nesting.

### 9.3 Trade-offs

XML generation trades some extra verbosity and token cost for compatibility with systems and use cases specifically suited to its tag-based structure.

### 9.4 Common mistakes

- Defaulting to XML when JSON would be simpler and more token-efficient for the task.
- Not validating that the generated XML is actually well-formed before parsing it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reaches for XML specifically when a downstream system requires it or the data structure is genuinely well suited to nested tags.

### 10.2 Optimization techniques

Keep tag names concise and the nesting structure as shallow as the task genuinely requires reducing both token cost and malformation risk.

### 10.3 Performance recommendations

Validate generated XML against an expected XSD schema when a downstream system is strict and retry the request with the parser error message included when validation fails.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's prompting documentation recommends XML tags for structuring both prompts and outputs and suggests asking Claude to put its final reply inside tags such as  so code can extract it.

### 11.2 OpenAI and Google

OpenAI Structured Outputs and Gemini's response schema feature are built around JSON schemas and do not enforce XML. When a system needs XML from these models you rely on prompting with a shown template plus your own parsing and validation.

### 11.3 Financial messaging

Payment messaging standards such as ISO 20022 used by SWIFT and many national payment systems are XML based so AI tools that draft or transform payment messages must produce valid XML.

### 11.4 SVG and documents

SVG images are XML so asking a model to draw an icon or chart as SVG is XML generation and the same well formed rules apply.

### 11.5 Production architecture

A typical production architecture uses XML generation specifically for integrations requiring it defaulting to JSON elsewhere for its more compact structure.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small data extraction tool that requests XML output for a nested data structure and safely parses the result.

### 12.2 Step-by-step implementation

1. Define a nested data structure needed for a task.
2. Build a prompt requesting XML output with appropriate tags.
3. Simulate a response and parse it safely.
4. Handle a simulated malformed XML response gracefully.

### 12.3 Production-ready approach

A production-ready approach uses XML specifically where required validates the response for well-formedness and handles parsing errors gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an unescaped & or < inside text a missing root element when the model returns several sibling elements and prose or code fences around the XML that make the parser fail on the very first character.

### 13.2 Debugging techniques

When XML parsing fails log the raw response text to see exactly where a tag mismatch or malformation occurred.

### 13.3 Monitoring

Monitor the rate of XML parsing failures over time since a rising rate can signal a prompt or model change worth investigating.

### 13.4 Logging

Log both the raw response and the parsing result making XML-related issues straightforward to diagnose after the fact.

### 13.5 Security

Treat model output as untrusted input. Parse it with defusedxml or a parser configured to refuse external entities and DTDs so a manipulated reply cannot read local files or blow up memory with nested entity expansion.

### 13.6 Cost optimization

Prefer JSON over XML when there is no specific need for XML since XML's extra verbosity adds unnecessary token cost.

---

## 14. Summary

### 14.1 Key takeaways

- XML generation requests structured output using nested labeled tags.
- It suits deeply nested or mixed content data and systems already standardized on XML.
- JSON remains the more compact generally preferred default for most structured output needs.
- Show the exact tag shape in the prompt then extract the root element and parse with error handling.

### 14.2 Important points to remember

- Reach for XML specifically when a system or data structure genuinely calls for it.
- Always validate generated XML for well-formedness before parsing.
- The next lesson covers markdown generation structured formatting for readable content.

### 14.3 Quick revision

XML generation requests structured output using nested labeled tags well suited to deeply nested data or systems requiring XML specifically. The next lesson covers markdown generation structured formatting for readable content.

