# Error Rate per Endpoint

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #203** · Full Access

Source: https://algorithmxlr8.io/solve-devops/error-rate-per-endpoint

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

For every path, count how many requests failed (status `400` or higher) out of all its requests. Write one line per path to `~/error-rate.txt` as `<path> <failed>/<total>` (for example `/login 3/25`), sorted by path.

## Checks

Your answer passes when all of these are true:

- [ ] `error-rate.txt` has `failed/total` per path

## Hints

<details><summary>Hint 1</summary>

Keep two counters per path in `awk` arrays. Use `e[p] + 0` so paths with no errors print `0`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start error-rate-per-endpoint
```
