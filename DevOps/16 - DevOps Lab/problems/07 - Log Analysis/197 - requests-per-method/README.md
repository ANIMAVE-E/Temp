# Requests per HTTP Method

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #197** · Full Access

Source: https://algorithmxlr8.io/solve-devops/requests-per-method

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Write one line per HTTP method to `~/methods.txt` as `<method> <count>` (without the quote character), sorted by method.

## Checks

Your answer passes when all of these are true:

- [ ] `methods.txt` has the count per method

## Hints

<details><summary>Hint 1</summary>

The method field starts with a double quote. Remove it with `tr -d '"'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start requests-per-method
```
