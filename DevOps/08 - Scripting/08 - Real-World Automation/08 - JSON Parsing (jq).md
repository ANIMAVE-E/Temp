# JSON Parsing (jq)

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-json-parsing-jq

jq genuinely parses and queries structured JSON pairing naturally with curl using a filter expression to extract a real specific given field.

This closing topic of the module covers jq specifically exactly how a genuine real structured API response from the previous topic is actually processed.

It directly builds on API calls with curl covered in the previous topic since a real API response commonly actually returns structured JSON data.

This wraps up the real-world automation module before the final module covers DevOps scripting in dedicated genuine practical depth.

---

## 1. What is It?

jq genuinely parses and queries structured JSON pairing naturally with curl using a filter expression.

- Genuinely actually parses and queries real structured JSON data extracting a specific given actual field
- Pairs naturally with curl covered in the previous topic since a real API response commonly returns JSON data

![jq genuinely actually parses and queries real structured JSON data extracting exactly what a script needs](../images/scripting-json-parsing-jq/1785688839272-620103230.png)

*The core defining purpose this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real API response commonly returns structured JSON requiring an actual dedicated tool to reliably extract a specific field.

- Enables a genuine real script to reliably extract a specific field from a structured JSON API response
- Directly reuses API calls with curl covered in the previous topic as the real common source of this JSON data

---

## 3. Real-World Use Case

A script genuinely calls an API with curl then uses jq to extract a real specific field from the actual returned JSON response.

```bash
curl -s https://api.example.com/status | jq '.status'
```

---

## 4. How It Works

![curl genuinely directly pairs with jq piping a real raw JSON response into it for actual further structured processing](../images/scripting-json-parsing-jq/1785688840980-742808597.png)

*The essential common foundational pairing this specific tool actually relies on directly*

1. A script genuinely actually pipes a real raw JSON response commonly from curl directly into jq for processing
2. jq genuinely actually parses this real given JSON applying a defined actual filter expression against it
3. It genuinely actually outputs the real extracted specific field or value ready for a further real actual use

---

## 5. Syntax

![A jq filter expression genuinely actually extracts a real specific given field from a larger structured JSON document](../images/scripting-json-parsing-jq/1785688842707-270813513.png)

*The essential practical mechanism this specific tool actually relies on for extraction*

```bash
$ echo '{"status": "healthy", "uptime": 3600}' | jq '.status'
"healthy"
$ echo '{"status": "healthy", "uptime": 3600}' | jq -r '.uptime'
3600
```

- The -r flag genuinely actually outputs a raw real string without the surrounding actual JSON quote characters
- This directly reuses string operations covered in dedicated depth in the data types and operators module of this category

---

## 6. Hands-On Example

- Create a genuine simple sample JSON string containing several real distinct nested fields
- Use jq to genuinely extract one specific real field from this sample following the pattern shown here
- Combine curl and jq together following the pattern from the previous topic extracting a real live actual value

```bash
$ echo '{"user": {"name": "alice", "role": "admin"}}' | jq -r '.user.name'
```

---

## 7. Output and its Explanation

```text
alice
```

- This genuine output confirms jq actually correctly navigated the real nested JSON structure extracting the actual field
- A genuinely different filter path like.user.role would instead extract "admin" from this exact same document

---

## 8. Production Example

Production scripts commonly combine curl and jq to genuinely extract a real health status from an actual structured API response for automated real decision making.

```bash
STATUS=$(curl -s https://api.example.com/health | jq -r '.status')
if [ "$STATUS" != "healthy" ]; then
  echo "Service unhealthy: $STATUS" >&2
  exit 1
fi
```

This directly reuses the health check script covered in dedicated depth earlier in this same module.

---

## 9. Best Practices

- Use jq -r when a genuine extracted value will actually be used directly as a real plain shell string afterward
- Test a genuine jq filter expression against a real sample JSON document first confirming its actual correct path
- Combine jq with curl and set -euo pipefail covered in an earlier module forming a genuine robust real pipeline

---

## 10. Common Mistakes

- Writing a genuinely incorrect filter path causing jq to actually return null instead of the real intended field
- Forgetting the genuine -r flag leaving an actual unwanted surrounding JSON quote character in the extracted string

| Mistake | Consequence |
|---|---|
| Incorrect filter path written | jq genuinely actually returns null instead of the real intended expected field |
| -r flag forgotten for a plain string extraction | An unwanted genuine real surrounding JSON quote character remains in the value |

---

## 11. Security Performance & Cost Optimization

jq genuinely actually parses even a real large complex JSON document efficiently far more reliably than a fragile real manual text parse.

---

## 12. Limitations

jq genuinely actually requires a real correct and valid JSON input it cannot by itself parse a genuinely malformed or a non-JSON real response.

A genuinely deeply nested JSON structure can require a real longer more careful filter path to extract correctly.

---

## 13. Debugging & Troubleshooting

![jq returning null instead of a real value reveals the given filter path did not genuinely actually match the actual JSON](../images/scripting-json-parsing-jq/1785688844587-255374995.png)

*The correct direct diagnosis for this common revealing real filter mistake*

| Symptom | Fix |
|---|---|
| jq genuinely actually returned null instead of a real value | the filter path did not match review the actual JSON structure |
| jq genuinely actually reports a parse error | the input was likely not real valid JSON verify it directly first |

---

## 14. Key Takeaways

- jq genuinely actually parses and queries real structured JSON data from within a shell script
- It pairs naturally with curl covered in the previous topic processing a real API response
- A filter expression genuinely actually extracts a specific given field from a larger structured document
- A null result reveals the given filter path did not genuinely actually match the actual JSON structure
