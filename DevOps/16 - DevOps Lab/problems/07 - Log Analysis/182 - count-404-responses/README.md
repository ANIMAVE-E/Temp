# Count 404 Responses

**Topic:** Log Analysis · **Level 1** (Easy) · **Problem #182** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-404-responses

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

How many requests got a `404` status? Write just the number to `~/answer.txt`. Be careful: a `404` can also appear inside a size or a time.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

The status code is the 9th whitespace-separated field, so match it exactly with `awk '$9 == 404'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start count-404-responses
```
