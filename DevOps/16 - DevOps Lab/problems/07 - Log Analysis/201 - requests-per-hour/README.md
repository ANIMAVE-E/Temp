# Requests per Hour

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #201** · Full Access

Source: https://algorithmxlr8.io/solve-devops/requests-per-hour

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Write one line per hour of the day that has traffic to `~/per-hour.txt` as `<HH> <count>`, in hour order.

## Checks

Your answer passes when all of these are true:

- [ ] `per-hour.txt` has the request count per hour

## Hints

<details><summary>Hint 1</summary>

The hour is the second `:`-separated part of the timestamp field.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start requests-per-hour
```
