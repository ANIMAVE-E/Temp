# List the Very Slow Requests

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #202** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-very-slow-requests

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Write every request that took longer than 2 seconds to `~/slow.txt` as `<path> <response time>`, slowest first. When two requests have the same time, the path that sorts first comes first.

## Checks

Your answer passes when all of these are true:

- [ ] `slow.txt` lists the slow requests, slowest first

## Hints

<details><summary>Hint 1</summary>

Filter with `awk`, then sort on the time column numerically in reverse.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start list-very-slow-requests
```
