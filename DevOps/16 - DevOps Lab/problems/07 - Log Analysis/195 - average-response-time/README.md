# Average Response Time

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #195** · Full Access

Source: https://algorithmxlr8.io/solve-devops/average-response-time

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

What is the average response time over all requests? Write it with exactly 3 decimal places (for example `1.234`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

`printf "%.3f"` rounds to 3 decimal places.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start average-response-time
```
