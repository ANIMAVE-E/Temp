# Which IP Caused the Most 500s?

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #207** · Full Access

Source: https://algorithmxlr8.io/solve-devops/ip-with-most-500s

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Which client IP received the most `500` responses? If several tie, pick the one that sorts first. Write only the IP to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

Filter the 500s, count by IP, sort by count and then by IP.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start ip-with-most-500s
```
