# Find the Slowest Response

**Topic:** Log Analysis · **Level 1** (Easy) · **Problem #187** · Full Access

Source: https://algorithmxlr8.io/solve-devops/slowest-response-time

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

What is the largest response time in the log? Write it exactly as it appears (for example `1.725`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

The response time is the last field, `$NF` in `awk`.

</details>

<details><summary>Hint 2</summary>

Sort numerically and take the last line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start slowest-response-time
```
