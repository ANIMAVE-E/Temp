# 95th Percentile Response Time

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #204** · Full Access

Source: https://algorithmxlr8.io/solve-devops/p95-response-time

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

What is the 95th percentile response time? Use the nearest-rank method: sort all response times from smallest to largest and take the value at position `ceil(0.95 × N)`, where N is the number of requests and positions start at 1. Write it exactly as it appears in the log to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

`ceil(a / b)` for whole numbers is `(a + b - 1) / b` in shell arithmetic.

</details>

<details><summary>Hint 2</summary>

Print one line by number with `sed -n 'Np'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start p95-response-time
```
