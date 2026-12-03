# Application Logging & Log Rotation

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-application-logging-log-rotation

Imagine a user reports their checkout failed at 2pm yesterday. You open your app's logs. Every line looks the same. Every line is plain text with no timestamp pattern and no way to tell which lines belong to that one user's request. Finding the actual error means scrolling through thousands of unrelated lines by eye.

A real logging setup fixes this. Every log line carries a timestamp. Every log line carries a severity level. Every log line from one request carries the same unique ID. Errors land in their own file. Old log files get rotated out automatically instead of growing forever.

In this project you will add real structured logging to the Node.js app from earlier projects. You will trace one request across several log lines using nothing but a terminal. Every command is explained before you run it.

![An app event passes through a logger and becomes a structured JSON line written to a log file](../images/devops-engineering-project-application-logging-log-rotation/1787130059497-926143427.png)

*This one extra step turns scattered text into something you can search.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A Node.js app with real structured logging instead of plain console.log calls. Logs get written as searchable JSON. Errors get their own file. Old files rotate out automatically.- Add a real logging library to a Node.js app
> - Use log levels correctly instead of one plain console.log everywhere
> - Write logs to a file instead of only the terminal
> - Format every log line as searchable JSON
> - Separate error logs into their own dedicated file
> - Add a unique request ID to every log line for one request
> - Trace a single request across multiple log lines using that ID
> - Rotate log files automatically so they never grow forever
> - Search and filter logs efficiently from the terminal
> 

---

## 2. Prerequisites

- A Node.js app already running through PM2 on a Linux server. This is covered in the Deploy a Java/Node.js Application on Linux project.
- SSH access to that server along with a user that has sudo rights
- Basic comfort with a terminal
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single line of code. If you already run structured logging every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Log Level

A log level marks how serious a log line is. Common levels are error warn info and debug roughly ordered from most to least severe. Setting a minimum level lets you filter out noisy debug lines in production while still capturing every real error.

### 3.2 What Is Structured Logging

A plain console.log call produces free form text with no fixed shape. Structured logging instead produces a consistent object every time usually written out as JSON. A machine can parse a structured log line reliably. A machine cannot reliably parse a random sentence.

### 3.3 What Is a Logging Library

A logging library handles log levels file writing and formatting for you so you never have to build that machinery yourself. Winston is one of the most widely used logging libraries for Node.js and is what this project uses.

Popular alternatives include Pino which trades some flexibility for raw speed and Bunyan which predates both. All three share the same core idea of a leveled structured logger. The concepts learned here transfer directly even on a project that picks a different one.

### 3.4 What Is Log Rotation at the Application Level

Left alone a log file grows without limit. Application level rotation closes the current file on a schedule and starts a fresh one automatically. Old files past a certain age get deleted. This is different from the operating system level logrotate tool covered in the Linux Server Monitoring Script project. That tool rotates any file. This project's rotation lives inside the logging library itself.

Rotating inside the logging library itself means the rotation logic travels with the app wherever it gets deployed. It does not depend on a separate system tool being installed and configured correctly on every server.

### 3.5 What Is a Request ID

A request ID is a unique value generated the moment a request enters your app. Every log line produced while handling that one request carries the exact same ID. Searching logs for that one ID instantly reconstructs the full story of that single request.

Most request ID libraries generate a UUID. This is a long random value that is close to guaranteed to never collide with any other request ID ever generated anywhere even across millions of requests.

### 3.6 What Is a Log Transport

A transport is where Winston sends a log line. A file transport writes to disk. A console transport prints to the terminal. One logger can use several transports at once. The same log line can then reach more than one destination.

### 3.7 What Is JSON Logging

JSON logging means every log line is valid JSON on its own. A tool like jq can then parse any line and pull out a specific field instantly. That is nearly impossible to do reliably against free form text.

### 3.8 What Is Log Aggregation

A single server's log files are easy enough to search by hand. A real production system usually runs many servers at once. Log aggregation collects every server's logs into one central searchable place. This project stays on a single server. A dedicated aggregation stack like the ELK stack is covered in a later project.

> **Structure Now Pays Off Later**
> 
> The JSON format and request ID built in this project are exactly what a future log aggregation tool needs to work well. Adopting structured logging early means the eventual move to a centralized system needs no rework of the app itself.

### 3.9 What Is Sudo

Installing packages and managing log files in system folders both sometimes need administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.10 What Is Log Noise

Log noise is any log line that adds little real value while making the truly important lines harder to find. Logging every single incoming request at info level on a busy app can bury a rare but critical error under thousands of routine lines within minutes.

### 3.11 What Is a Correlation ID

A correlation ID is the same idea as a request ID stretched across more than one service. If a request passes from one app to another the same ID travels with it. You can then trace one user action across an entire chain of services and not just inside a single app.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every request generates its own unique ID the moment it arrives. Every log line produced while handling that request carries that same ID. Every log line gets written as a JSON object to a file. That file rotates automatically once a day and old files get removed after a set retention window.

![A request gets an ID which every log line for that request shares before being written as JSON and rotated daily](../images/devops-engineering-project-application-logging-log-rotation/1787130059758-659241594.png)

*This is the exact path a single request's logs take in this project.*

### 4.1 Why PM2's Own Logs Are Not Enough

PM2 already captures whatever your app prints to standard output. That capture is useful for a quick check. It has no concept of log levels. It has no request tracing. It has no rotation policy by default beyond what you configure separately. Real application logging adds all three on top of what PM2 already gives you for free.

![PM2 captures raw stdout with no structure unless the app itself already logs in a structured format](../images/devops-engineering-project-application-logging-log-rotation/1787130060135-87652527.png)

*This is exactly why the logging you add in this project still matters even with PM2 already running.*

### 4.2 How a Request ID Ties Logs Together

Without a request ID two overlapping requests handled at nearly the same time produce log lines that look completely unrelated even though some of them belong together. A shared ID is the only thing that reliably ties them back into one coherent story.

### 4.3 What Belongs in a Log Line and What Does Not

A useful log line includes enough context to act on without opening the source code. A password an API key or a full credit card number never belongs in a log line under any circumstance. Logs often live longer and reach more people than the original request ever did.

---

## 5. Step by Step Implementation

### Step 1: Confirm the App Is Running

Connect to your server and confirm the app from earlier projects is still running.

```bash
pm2 status
```

> 💡 **Verify**
> 
> You should see your app listed with a status of online.

### Step 2: Install Winston

Install the logging library into your app's project folder.

```bash
cd ~/myapp
npm install winston
```

### Step 3: Create a Logger Module

Keep logger setup in one dedicated file so every other file in the app can import the exact same configured logger.

```bash
nano logger.js
```

```javascript
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.Console(),
  ],
});

module.exports = logger;
```

### Step 4: Replace console.log With the Real Logger

Open app.js and swap out the old console.log call for the new logger.

```bash
nano app.js
```

```javascript
const logger = require('./logger');

app.get('/', (req, res) => {
  logger.info('Home route hit');
  res.send('Hello with real logging');
});

app.listen(PORT, () => {
  logger.info(`Server running on port ${PORT}`);
});
```

```bash
pm2 restart myapp
```

> 💡 **Verify**
> 
> pm2 logs myapp should now show JSON formatted lines instead of plain text. This confirms Winston is active.

### Step 5: Understand Log Levels in Practice

Add a few more log calls at different severity levels so you can see how filtering behaves.

```javascript
logger.error('This is a serious problem');
logger.warn('This might be a problem');
logger.info('Normal operation info');
logger.debug('Very detailed debug info');
```

![A log event only gets written when its severity meets or exceeds the logger's configured minimum level](../images/devops-engineering-project-application-logging-log-rotation/1787130059840-716560000.png)

*This is exactly why the debug line below will stay silent in the next step.*

> 💡 **Verify**
> 
> Since the logger was configured with level: info in step 3 the error warn and info lines should all appear but the debug line should stay silent.

### Step 6: Write Logs to a File

Add a file transport alongside the existing console transport.

```javascript
transports: [
  new winston.transports.Console(),
  new winston.transports.File({ filename: 'logs/combined.log' }),
],
```

```bash
mkdir -p logs
pm2 restart myapp
```

> 💡 **Verify**
> 
> cat logs/combined.log should show the same JSON lines that were also printed to pm2 logs myapp.

### Step 7: Separate Error Logs Into Their Own File

Add a second file transport that only captures error level lines.

```javascript
transports: [
  new winston.transports.Console(),
  new winston.transports.File({ filename: 'logs/combined.log' }),
  new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
],
```

```bash
pm2 restart myapp
```

![An error level log line lands in both error.log and combined.log while every other line only lands in combined.log](../images/devops-engineering-project-application-logging-log-rotation/1787130060083-785659788.png)

*This is exactly what the level field on the second file transport just enabled.*

> 💡 **Verify**
> 
> logger.error calls should now appear in both logs/error.log and logs/combined.log while info calls only appear in combined.log.

### Step 8: Confirm the JSON Format

Open the log file directly and confirm each line is real valid JSON.

```bash
tail -3 logs/combined.log
```

> 💡 **Verify**
> 
> Each line should start with a curly brace and contain fields like level message and timestamp. This is exactly the JSON format from section 3.7.

### Step 9: Add Daily Log Rotation

Install a rotation add on built specifically for Winston.

```bash
npm install winston-daily-rotate-file
```

Replace the plain file transport with a rotating one.

```javascript
const DailyRotateFile = require('winston-daily-rotate-file');

const rotateTransport = new DailyRotateFile({
  filename: 'logs/combined-%DATE%.log',
  datePattern: 'YYYY-MM-DD',
  maxFiles: '14d',
});
```

Add rotateTransport into the transports array in place of the plain combined.log file transport.

```bash
pm2 restart myapp
```

![A log file rotates into a new one each day and any file older than the retention window gets deleted automatically](../images/devops-engineering-project-application-logging-log-rotation/1787130059944-355958137.png)

*This is exactly what datePattern and maxFiles just configured.*

> 💡 **Verify**
> 
> ls logs should show a file named with today's date. It should look something like combined-2026-08-19.log.

### Step 10: Add a Unique Request ID

Install a small package that generates a request scoped unique ID for every incoming request.

```bash
npm install express-request-id
```

```javascript
const addRequestId = require('express-request-id')();
app.use(addRequestId);

app.get('/', (req, res) => {
  logger.info('Home route hit', { requestId: req.id });
  res.send('Hello with real logging');
});
```

```bash
pm2 restart myapp
```

> 💡 **Verify**
> 
> Each log line for a home route request should now include a requestId field with a fresh unique value every time.

### Step 11: Trace a Single Request Across Multiple Log Lines

Add a second log call in the same route so one request produces more than one line.

```javascript
app.get('/', (req, res) => {
  logger.info('Home route hit', { requestId: req.id });
  logger.info('Preparing response', { requestId: req.id });
  res.send('Hello with real logging');
});
```

```bash
pm2 restart myapp
curl http://localhost:3000
```

Grab the requestId from either of those two lines then search the log file for every line that shares it.

```bash
grep "<paste-the-requestId-here>" logs/combined-*.log
```

![Every log line produced while handling one request shares the same ID which grep can then search for directly](../images/devops-engineering-project-application-logging-log-rotation/1787130059890-671025599.png)

*This is exactly what just reconstructed this one request's full story from the file.*

> 💡 **Verify**
> 
> Both log lines for that single request should appear together. This confirms the ID really ties them into one story.

### Step 12: Add a Timestamp in a Consistent Format

Winston's default format already includes a timestamp field once configured explicitly.

```javascript
format: winston.format.combine(
  winston.format.timestamp(),
  winston.format.json(),
),
```

```bash
pm2 restart myapp
```

> 💡 **Verify**
> 
> Every new log line should now include a timestamp field in a consistent ISO format instead of relying on whatever time PM2 happened to print separately.

### Step 13: Search Logs Efficiently

Install a small JSON processing tool if it is not already available.

```bash
sudo apt install jq -y
```

Pull out just the message field from every error level line.

```bash
cat logs/error.log | jq -r '.message'
```

![jq reads a raw JSON log line and pulls out exactly the field you asked for](../images/devops-engineering-project-application-logging-log-rotation/1787130060026-430473402.png)

*This is exactly what just extracted every error message on its own.*

### Step 14: Compare PM2 Logs Against Application Logs

Run both side by side to see the practical difference this project just built.

```bash
pm2 logs myapp --lines 5
tail -5 logs/combined-*.log
```

> 💡 **Verify**
> 
> PM2's own view mixes everything together with no easy filtering. The application log file can be grepped by request ID filtered by level with jq and rotated automatically. PM2's own capture does none of that on its own.

### Step 15: Set a Sensible Log Level for Production

debug level logging is useful while developing but noisy and wasteful once live. Confirm the logger stays at info or higher for real production use.

```javascript
level: process.env.LOG_LEVEL || 'info',
```

This reads the level from an environment variable so it can be raised to debug temporarily during an investigation without editing code.

### Step 16: Add Request Duration to Every Log Line

Knowing how long a request took is often as useful as knowing what happened during it. Track the start time and log the difference once the response is sent.

```javascript
app.get('/', (req, res) => {
  const start = Date.now();
  logger.info('Home route hit', { requestId: req.id });
  res.send('Hello with real logging');
  logger.info('Request finished', { requestId: req.id, durationMs: Date.now() - start });
});
```

> 💡 **Verify**
> 
> The finished log line should now include a durationMs field showing roughly how many milliseconds that request took end to end.

### Step 17: Redact Sensitive Fields Automatically

Even careful developers occasionally log an object that accidentally contains a password field. This ties back to the concept from section 4.3. Add a simple format step that strips known sensitive keys before anything gets written.

```javascript
const redact = winston.format((info) => {
  if (info.password) info.password = '[REDACTED]';
  return info;
});

format: winston.format.combine(
  redact(),
  winston.format.timestamp(),
  winston.format.json(),
),
```

> 💡 **Verify**
> 
> Log an object containing a password field and confirm the written log line shows REDACTED instead of the real value.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real logging setup gets verified before it is considered production ready.

![A request gets an ID gets logged at each step gets written as JSON then rotates daily and stays searchable](../images/devops-engineering-project-application-logging-log-rotation/1787130060190-594483051.png)

*Every piece you built in this project chained together into one path.*

- Every log line is valid JSON with a timestamp field
- error level lines appear in both error.log and combined.log
- info level lines only appear in combined.log
- Every log line for one request shares the same requestId
- grep by requestId reconstructs a single request's full story
- A new dated log file appears each day
- jq can extract a specific field from any log line

```bash
tail -1 logs/combined-*.log | jq
```

> 💡 **Verify**
> 
> The output should show a nicely formatted JSON object with level message timestamp and requestId all present together.

---

## 7. Troubleshooting Common Issues

1. Log file never gets created at all. Confirm the logs folder exists first. Winston does not create missing parent folders on its own.
2. Every log line is missing the timestamp field. Confirm winston.format.timestamp is included inside format.combine and not left out by accident.
3. requestId is undefined in every log line. Confirm app.use(addRequestId) runs before any route that tries to read req.id. Middleware order matters in Express.
4. Debug lines never show up even after lowering the level. Confirm the app was restarted with pm2 restart myapp after the config change. An edited file has no effect until the process reloads it.
5. Old rotated log files never get deleted. Confirm maxFiles is set on the DailyRotateFile transport. Without it files accumulate forever with no cleanup.
6. jq reports a parse error on some lines. Confirm nothing is manually calling console.log anywhere in the app anymore. A stray plain text line breaks jq the moment it hits a non JSON line in the same file.

---

## 8. Cleaning Up

Remove old log files created while testing this project.

```bash
rm -rf ~/myapp/logs
```

> **Billing Reminder**
> 
> If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance on some instance types can still be billed for its attached storage.

---

## 9. What You Learned

- Why plain console.log calls are not enough for a real production app
- How log levels filter which lines get written
- How to write logs to a file separate from PM2's own capture
- How to separate error logs into their own dedicated file
- How structured JSON logging makes logs machine searchable
- How a request ID ties multiple log lines back into one story
- How daily log rotation keeps log files from growing forever
- How to search and extract fields from logs using grep and jq

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Ship these logs to a centralized system with the Centralized Logging with ELK Stack project
- Add request duration logging to spot slow endpoints
- Send a real alert when error.log grows past a threshold the same way the Linux Server Monitoring Script project did
- Add structured logging to the Java version of this app using a library like Logback
