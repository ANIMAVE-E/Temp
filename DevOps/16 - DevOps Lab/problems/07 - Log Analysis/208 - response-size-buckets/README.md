# Group Responses by Size

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #208** · Full Access

Source: https://algorithmxlr8.io/solve-devops/response-size-buckets

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Group requests by response size into 4 buckets and write them to `~/buckets.txt` in this order, as `<bucket> <count>`:

- `0-499`
- `500-999`
- `1000-1499`
- `1500+`

Write every bucket, even if its count is 0.

## Checks

Your answer passes when all of these are true:

- [ ] `buckets.txt` has the 4 buckets in order

## Hints

<details><summary>Hint 1</summary>

Use `if / else if` in `awk` to pick a bucket for each line, and print the counters in the `END` block.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start response-size-buckets
```
