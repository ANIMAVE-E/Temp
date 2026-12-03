# Which Endpoints Return 5xx?

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #193** · Full Access

Source: https://algorithmxlr8.io/solve-devops/paths-with-server-errors

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

List every path that returned at least one 5xx status, each once, sorted, to `~/broken-paths.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `broken-paths.txt` lists each failing path once, sorted

## Hints

<details><summary>Hint 1</summary>

Filter on the status, print the path, then `sort -u`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start paths-with-server-errors
```
