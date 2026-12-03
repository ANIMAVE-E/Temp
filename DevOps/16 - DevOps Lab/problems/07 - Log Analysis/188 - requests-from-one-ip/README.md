# Count Requests from One IP

**Topic:** Log Analysis · **Level 1** (Easy) · **Problem #188** · Full Access

Source: https://algorithmxlr8.io/solve-devops/requests-from-one-ip

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

How many requests came from `192.168.1.15`? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right value

## Hints

<details><summary>Hint 1</summary>

Anchor the pattern at the start of the line and end it with a space so `192.168.1.150` would not match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start requests-from-one-ip
```
