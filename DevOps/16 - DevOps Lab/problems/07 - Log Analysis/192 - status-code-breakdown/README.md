# Status Code Breakdown

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #192** · Full Access

Source: https://algorithmxlr8.io/solve-devops/status-code-breakdown

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Write one line per status code to `~/status.txt` as `<status> <count>`, sorted by status code.

## Checks

Your answer passes when all of these are true:

- [ ] `status.txt` has the count for each status

## Hints

<details><summary>Hint 1</summary>

Count the 9th field with `sort | uniq -c`, then swap the columns.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start status-code-breakdown
```
