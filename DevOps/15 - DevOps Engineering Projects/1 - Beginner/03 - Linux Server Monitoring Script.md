# Linux Server Monitoring Script

*DevOps Engineering Projects › beginner*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-linux-server-monitoring-script

Imagine your server ran out of disk space at 3am and nobody knew until users started complaining the next morning. By then even the logs could barely write themselves since there was no space left. A problem that could have been caught early instead became a real outage.

Most servers do not fail suddenly. They give warning signs first. Disk usage creeps up. Memory usage climbs. Load average spikes during traffic surges. If something is watching these numbers and shouting the moment they cross a safe limit you get a warning while there is still time to act.

In this project you will write a bash script that checks disk memory and CPU load on a schedule and sends an alert the moment any of them cross a threshold you decide. You will run it manually first understand every line then hand it over to cron so it runs on its own forever.

![Cron triggers the monitoring script which checks thresholds and either logs the result or sends an alert](../images/devops-engineering-project-linux-server-monitoring-script/1787127306626-978027208.png)

*This is the entire job of the script you are about to build.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A bash script that checks disk memory and load on a schedule logs every result and pushes a real alert to a chat webhook the moment something crosses a threshold you set.- Launch and connect to a Linux server
> - Read disk usage with df and memory usage with free
> - Write a bash script from scratch line by line
> - Add configurable thresholds for disk memory and load
> - Log every check to a file with a timestamp
> - Send a real alert to a chat webhook when a threshold is crossed
> - Test the alert path safely without waiting for a real emergency
> - Schedule the script with cron so it runs on its own
> - Confirm cron ran it
> - Rotate the script's own log file so it never grows forever
> 

---

## 2. Prerequisites

- A Linux server running Ubuntu 22.04. A free tier AWS EC2 t2.micro instance works fine. A local VM or WSL also works for practice.
- SSH access to that server along with a user that has sudo rights
- Basic comfort with a terminal. You do not need any prior scripting experience
- A free Slack or Discord webhook URL. Both take under a minute to create and either works the same way
- About 60 to 90 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch a single command. If you already write bash scripts every day feel free to skip ahead to the architecture section.

### 3.1 What Is a Bash Script

A bash script is just a text file full of the same commands you would normally type one by one into a terminal. Instead of typing them every time you save them into a file and run that file whenever you need those commands executed together.

### 3.2 What Is a Shell Variable

A shell variable is a named container for a value inside a script. Instead of writing the number 80 five separate times in your script you store it once in a variable called something like DISK_THRESHOLD and refer to that name everywhere. Change the value in one place and the whole script updates.

### 3.3 What Is Standard Output and Standard Error

Every command running on Linux has two separate output channels. Standard output carries normal results and standard error carries error messages. Keeping them separate means you can save normal output to one file and errors to another instead of mixing everything together.

### 3.4 What Is an Exit Code

Every command that finishes running leaves behind a small number called an exit code. A zero means the command succeeded. Any non zero number means something went wrong. Scripts check this number constantly to decide what to do next.

### 3.5 What Is Cron

Cron is a background service that comes built into almost every Linux server. Its only job is to wake up on a schedule and run whatever commands you have told it to run. It does not need you logged in or a terminal open. It runs quietly in the background on its own.

### 3.6 What Is a Cron Expression

A cron expression is the five field pattern that tells cron exactly when to run something. It covers minute hour day of month month and day of week in that order. A pattern like star slash 5 star star star star means run this every 5 minutes of every hour of every day.

### 3.7 What Is a Webhook

A webhook is a plain URL that a service like Slack or Discord gives you. Sending a small JSON message to that URL using a tool like curl makes a message appear instantly inside that service. It is one of the simplest ways a script can notify a human.

### 3.8 What Is Log Rotation

Log rotation is the practice of not letting a log file grow forever. A tool called logrotate periodically renames compresses or deletes old log files based on rules you set. It keeps only a fixed window of recent history instead of one endlessly growing file.

### 3.9 What Is Sudo

A regular user cannot read every system file or write into certain protected folders by default. sudo stands for superuser do and it temporarily runs a single command with full administrator rights after checking your password. You will see it before any command that installs software or touches a system wide folder.

### 3.10 What Is a Conditional

A conditional is how a script makes a decision. The if then fi structure runs a block of code only when a condition is true. Every threshold check in this script is a conditional. It reads a number then decides whether to set an alert message based on whether that number is high enough.

### 3.11 What Is a Function

A function is a named block of code you can call again and again instead of copying and pasting it. This script wraps its alert sending logic in one function called send_alert so all three checks can trigger the exact same alert code without repeating it three separate times.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Every run of this script follows the same pattern. Cron wakes the script up on its own schedule. The script reads current disk memory and load numbers compares each one against a threshold you set writes the result to a log file and sends an alert only if something has crossed the line.

![Script collects disk memory and load then either sends a webhook alert or writes a normal log entry](../images/devops-engineering-project-linux-server-monitoring-script/1787127307112-878387535.png)

*This decision repeats for every single run of the script.*

### 4.1 Why Cron Instead of Leaving a Terminal Open

You could technically run this script in an infinite loop inside a terminal but that has the exact same weakness a manually started application has. The moment your SSH session ends the script dies with it. Cron runs as its own background service completely independent of any login session.

![Cron runs as a background service regardless of whether anyone is logged in](../images/devops-engineering-project-linux-server-monitoring-script/1787127307242-835302569.png)

*This is exactly why cron is the right tool for this job instead of a terminal loop.*

### 4.2 Why a Webhook Instead of Checking Logs by Hand

A log file only helps if someone opens and reads it. A webhook alert pushes the warning straight to a chat channel the moment something crosses a threshold so you find out immediately instead of discovering it during your next manual check.

### 4.3 Choosing Good Threshold Values

80 percent is a reasonable starting point for both disk and memory on most small servers. It stays high enough to avoid false alarms from normal daily usage but low enough to leave real time to react. A threshold set too low buries you in noisy alerts you start ignoring. A threshold set too high defeats the entire purpose of catching a problem early.

### 4.4 What This Script Does Not Cover

This script checks three numbers on one server. It does not track history over time. It does not compare trends across multiple servers. It does not distinguish a real problem from a short lived spike. A dedicated monitoring stack like Prometheus and Grafana solves all three of those. That is exactly why section 10 points you there as a natural next step once this simple version has taught you the underlying idea.

---

## 5. Step by Step Implementation

### Step 1: Get a Linux Server Ready

If you already have a Linux server with a public IP you can skip ahead to step 2. If not launch a free tier Ubuntu 22.04 EC2 instance from the AWS console.

1. Sign in to the AWS console and search for EC2 in the top search bar
2. Click Launch Instance and give it a name such as my-monitor-server
3. Under Application and OS Images pick Ubuntu then select Ubuntu Server 22.04 LTS
4. Under Instance Type pick t2.micro so it stays inside the free tier
5. Under Key Pair click Create New Key Pair name it and download the .pem file
6. Under Network Settings confirm Allow SSH traffic is checked
7. Click Launch Instance then wait for its Instance State column to turn into Running

Lock down the key file's permissions then connect over SSH.

```bash
chmod 400 my-key.pem
ssh -i my-key.pem ubuntu@<your-server-public-ip>
```

> 💡 **Verify**
> 
> You should land on an Ubuntu shell prompt that looks like ubuntu@ip-xxx-xx-xx-xx followed by a dollar sign. That confirms you are connected to your server.

### Step 2: Create a Project Folder

Keep everything for this script in one dedicated folder.

```bash
mkdir ~/monitor && cd ~/monitor
```

### Step 3: Check Disk Usage Manually With df

Before writing any script get comfortable reading the raw command output first. df shows disk space usage and the -h flag prints sizes in a human readable form like GB instead of raw byte counts.

```bash
df -h /
```

> 💡 **Verify**
> 
> Look at the column labelled Use%. That single number without the percent sign is exactly what your script will be comparing against a threshold later.

### Step 4: Check Memory Usage Manually With free

free shows how much memory is in use versus available. The -m flag prints the numbers in megabytes which is easier to read than raw bytes.

```bash
free -m
```

> 💡 **Verify**
> 
> Look at the Mem row. The used and total columns are what your script will divide to calculate a percentage.

### Step 5: Check System Load Manually With uptime

uptime prints three load average numbers representing the last 1 5 and 15 minutes. A load number close to your server's CPU core count means it is close to fully busy. A number well above that means it is overloaded.

```bash
uptime
```

> 💡 **Verify**
> 
> Note the first of the three load numbers. Also run nproc to see how many CPU cores your server has since load needs to be judged relative to that number and not as a fixed value.

### Step 6: Create the Script File

Create the script file and open it in an editor.

```bash
nano monitor.sh
```

The very first line of any bash script is called a shebang. It tells the operating system exactly which program should run the rest of the file. Type this as the first line.

```bash
#!/bin/bash
```

### Step 7: Add Configurable Thresholds as Variables

Right below the shebang line add every setting your script needs as a variable at the very top. Keeping them together in one place means you never have to hunt through the whole script to change a limit later.

```bash
DISK_THRESHOLD=80
MEM_THRESHOLD=80
LOAD_THRESHOLD=$(nproc)
LOG_FILE="/home/ubuntu/monitor/monitor.log"
WEBHOOK_URL="https://hooks.slack.com/services/your/webhook/url"
```

DISK_THRESHOLD and MEM_THRESHOLD are percentages. LOAD_THRESHOLD uses the nproc command to automatically match your server's real CPU core count instead of a hardcoded guess.

### Step 8: Add the Disk Check Logic

Add this block right after the variables. It reads the same df output from step 3 pulls out just the number from the Use% column and stores it in a variable.

```bash
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
  ALERT_MSG="Disk usage is at ${DISK_USAGE} percent"
fi
```

awk pulls out the fifth column of the second line of df's output. This is exactly the percentage you looked at by eye in step 3. tr strips the percent sign so the value is a plain number bash can compare.

### Step 9: Add the Memory Check Logic

Add a similar block for memory. It calculates a percentage from the used and total columns you saw in step 4.

```bash
MEM_USAGE=$(free | awk 'NR==2 {printf "%.0f", $3/$2 * 100}')
if [ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]; then
  ALERT_MSG="${ALERT_MSG} Memory usage is at ${MEM_USAGE} percent"
fi
```

This line divides used memory by total memory and multiplies by 100 to get a percentage. It rounds to a whole number since bash cannot compare decimal values directly.

### Step 10: Add the Load Check Logic

Add a block for load average. It uses the same uptime command you tested by hand in step 5.

```bash
CURRENT_LOAD=$(uptime | awk -F'load average:' '{print $2}' | awk -F, '{print $1}' | tr -d ' ')
LOAD_EXCEEDED=$(echo "$CURRENT_LOAD >= $LOAD_THRESHOLD" | bc)
if [ "$LOAD_EXCEEDED" -eq 1 ]; then
  ALERT_MSG="${ALERT_MSG} Load average is at ${CURRENT_LOAD}"
fi
```

Load average can be a decimal value like 2.35 so this uses a small calculator tool called bc instead of bash's own comparison operators which only understand whole numbers.

> **Why bc Instead of Plain Bash Comparison**
> 
> Bash's own built in comparison operators like -ge only understand whole numbers. A load average like 2.35 would break a plain bash comparison. bc is a small command line calculator that can compare decimal values and returns 1 for true or 0 for false. The script reads that value the same way it reads any other exit style result.

![Each metric gets read then compared against its own threshold before deciding to alert or just log](../images/devops-engineering-project-linux-server-monitoring-script/1787127307417-530018439.png)

*This exact pattern repeats three times once each for disk memory and load.*

### Step 11: Add Logging With Timestamps

Every run should leave a trace in a log file regardless of whether anything crossed a threshold. Add this block near the end of the script.

```bash
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "${TIMESTAMP} Disk:${DISK_USAGE}% Mem:${MEM_USAGE}% Load:${CURRENT_LOAD}" >> "$LOG_FILE"
```

The double greater than sign appends a new line to the log file instead of overwriting it. Every run adds one more line to a growing history.

### Step 12: Add the Webhook Alert Function

Wrap the actual alert sending logic in its own function so all three checks can reuse the exact same code instead of repeating it three separate times.

```bash
send_alert() {
  curl -s -X POST -H 'Content-type: application/json' \
    --data "{\"text\":\"Server Alert: ${ALERT_MSG}\"}" \
    "$WEBHOOK_URL"
}

if [ -n "$ALERT_MSG" ]; then
  send_alert
fi
```

The if block only calls send_alert when ALERT_MSG has content in it. That means at least one of the three checks above set an alert message. curl's -s flag keeps the output quiet so it does not clutter your log file.

> **Practical Tip**
> 
> Point WEBHOOK_URL at a private test channel while you are building this and not the real team channel everyone watches. Switch it to the real channel only after step 14 confirms the alert path works end to end.

### Step 13: Make the Script Executable and Run It Manually

Save and exit the editor then give the script permission to run as a program.

```bash
chmod +x monitor.sh
```

Run it directly and check its own exit code right after.

```bash
./monitor.sh
echo $?
```

> 💡 **Verify**
> 
> The script should run without printing any error. echo $? should print 0 confirming the script itself exited successfully. Then check the log file with cat monitor.log to see your first real entry.

![A command's exit code of zero means success and any non zero value means something failed](../images/devops-engineering-project-linux-server-monitoring-script/1787127307611-98518615.png)

*This is exactly what echo dollar question mark is reading right after your script runs.*

### Step 14: Test the Alert Path Safely

You do not want to wait for a real emergency to find out if your alert works. Temporarily edit DISK_THRESHOLD near the top of the script down to a number guaranteed to trigger such as 1. Then run the script again.

```bash
./monitor.sh
```

> 💡 **Verify**
> 
> A message should appear in your Slack or Discord channel within a few seconds. Once confirmed set DISK_THRESHOLD back to a real value like 80 and save the file again.

![The script sends a JSON payload through curl to a webhook URL which turns it into a chat message](../images/devops-engineering-project-linux-server-monitoring-script/1787127307558-585285385.png)

*This is the exact path your alert message just took.*

### Step 15: Schedule It With Cron

Open your personal crontab file for editing.

```bash
crontab -e
```

Add this single line at the bottom of the file then save and exit. It tells cron to run your script every 5 minutes using the exact cron expression pattern from section 3.6.

```bash
*/5 * * * * /home/ubuntu/monitor/monitor.sh
```

![Cron wakes up every minute checks if the current time matches a scheduled entry and runs the job if it does](../images/devops-engineering-project-linux-server-monitoring-script/1787127307363-722622461.png)

*Your new crontab line is exactly what cron is now checking against every minute.*

### Step 16: Confirm Cron Ran It

Wait at least 5 minutes then check whether the log file grew a new line on its own without you running the script by hand.

```bash
tail -5 monitor.log
```

You can also check the system's own cron activity log to confirm cron attempted the job.

```bash
grep CRON /var/log/syslog | tail -5
```

> **Distro Difference**
> 
> Newer Ubuntu versions sometimes route this through systemd's own journal instead of a plain text file. If /var/log/syslog does not exist on your server try journalctl -u cron --since today instead.

> 💡 **Verify**
> 
> You should see a fresh timestamp in monitor.log that you did not create yourself along with a matching CRON entry in syslog around the same time.

### Step 17: Rotate the Script's Own Log File

Left alone monitor.log would grow forever. Create a logrotate config so the system handles this automatically.

```bash
sudo nano /etc/logrotate.d/monitor
```

```text
/home/ubuntu/monitor/monitor.log {
  daily
  rotate 7
  compress
  missingok
  notifempty
}
```

This keeps 7 days of history compresses older logs to save space and quietly does nothing if the log file happens to be missing or empty instead of throwing an error.

```bash
sudo logrotate -f /etc/logrotate.d/monitor
```

![Once a log file hits its size or date limit logrotate compresses it and starts a fresh empty log](../images/devops-engineering-project-linux-server-monitoring-script/1787127307662-977924760.png)

*Running logrotate with the -f flag forces this to happen right now instead of waiting for its real schedule.*

### Step 18: View the Full Script Together

Here is the complete monitor.sh assembled from every piece you wrote across steps 6 through 12. Compare it against your own file if anything behaves unexpectedly.

```bash
#!/bin/bash

DISK_THRESHOLD=80
MEM_THRESHOLD=80
LOAD_THRESHOLD=$(nproc)
LOG_FILE="/home/ubuntu/monitor/monitor.log"
WEBHOOK_URL="https://hooks.slack.com/services/your/webhook/url"

DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
  ALERT_MSG="Disk usage is at ${DISK_USAGE} percent"
fi

MEM_USAGE=$(free | awk 'NR==2 {printf "%.0f", $3/$2 * 100}')
if [ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]; then
  ALERT_MSG="${ALERT_MSG} Memory usage is at ${MEM_USAGE} percent"
fi

CURRENT_LOAD=$(uptime | awk -F'load average:' '{print $2}' | awk -F, '{print $1}' | tr -d ' ')
LOAD_EXCEEDED=$(echo "$CURRENT_LOAD >= $LOAD_THRESHOLD" | bc)
if [ "$LOAD_EXCEEDED" -eq 1 ]; then
  ALERT_MSG="${ALERT_MSG} Load average is at ${CURRENT_LOAD}"
fi

send_alert() {
  curl -s -X POST -H 'Content-type: application/json' \
    --data "{\"text\":\"Server Alert: ${ALERT_MSG}\"}" \
    "$WEBHOOK_URL"
}

if [ -n "$ALERT_MSG" ]; then
  send_alert
fi

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "${TIMESTAMP} Disk:${DISK_USAGE}% Mem:${MEM_USAGE}% Load:${CURRENT_LOAD}" >> "$LOG_FILE"
```

### Step 19: Adjust the Schedule Interval

Every 5 minutes is a reasonable default but cron can run your script on almost any schedule. Edit the crontab line from step 15 to match how urgently you want to know about a problem.

```bash
*/1 * * * * /home/ubuntu/monitor/monitor.sh
*/15 * * * * /home/ubuntu/monitor/monitor.sh
0 * * * * /home/ubuntu/monitor/monitor.sh
```

*Every minute, every 15 minutes, and once every hour on the hour*

Running every minute gives the fastest warning but also writes the most log lines. Pick an interval that matches how quickly a real problem could get worse on your server.

---

## 6. Testing the Full Setup

Before calling this project done run through every check below in order. This is exactly how a real deployment gets verified before it is considered production ready.

![Cron triggers all three checks together and either sends one combined alert or logs a normal entry](../images/devops-engineering-project-linux-server-monitoring-script/1787127307716-669048701.png)

*Every piece you built in this project working together on a single scheduled run.*

- ./monitor.sh runs without printing any error
- monitor.log shows a new line every time it runs
- Lowering a threshold and running the script triggers a real webhook message
- crontab -l shows the scheduled entry
- monitor.log gets a fresh entry on its own a few minutes after cron should have fired
- grep CRON /var/log/syslog shows cron attempted the job
- The logrotate config file exists and passes a forced test run

```bash
crontab -l
```

> 💡 **Verify**
> 
> You should see your */5 * * * * line listed exactly as you saved it. If crontab -l shows nothing the line was never saved correctly and step 15 needs to be repeated.

---

## 7. Troubleshooting Common Issues

1. Script runs manually but cron never seems to fire it. Cron uses a very minimal environment compared to your interactive shell so relative paths and missing commands are the most common cause. Always use full absolute paths inside a cron script.
2. Webhook alert never arrives even though the script ran with no error. Test the exact curl command by itself outside the script first. A wrong webhook URL or a typo in the JSON payload are the two most common causes.
3. Permission denied when running ./monitor.sh. The script was never made executable. Run chmod +x monitor.sh again and confirm with ls -l monitor.sh.
4. df or free output parses incorrectly inside the script. Different Linux distributions format these commands slightly differently. Always test your awk command against the real output on your exact server before trusting it inside the script.
5. Cron runs the script but the log file never updates. This usually means the script uses a relative path for LOG_FILE which resolves differently under cron's environment. Use a full absolute path for every file the script touches.
6. Log file keeps growing forever even after adding logrotate. Confirm the config file sits directly inside /etc/logrotate.d and test it manually with sudo logrotate -f before waiting for its real schedule.

---

## 8. Cleaning Up

Remove the cron entry once you are done practicing so the script stops running in the background.

```bash
crontab -e
```

If you want to keep this monitoring script running for real going forward leave the crontab entry in place and make sure the webhook URL always points to a channel someone is watching.

> **Cleanup Note**
> 
> Delete the */5 * * * * line you added in step 15 then save and exit. If you launched a real AWS EC2 instance for this project terminate it from the console once you are fully done. A stopped instance can still be billed for its attached storage.

---

## 9. What You Learned

- How to read disk usage with df memory usage with free and load average with uptime
- How to write a bash script from scratch using variables and conditionals
- What standard output standard error and exit codes mean
- How cron runs independent of any login session
- How to write and read a five field cron expression
- How to send a real alert to a chat channel using a webhook and curl
- How to safely test an alert path without waiting for a real emergency
- How to confirm cron ran a scheduled job
- How log rotation keeps a growing log file under control

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Add a check for a specific process staying alive and restart it if it has crashed
- Send alerts through email as well as a webhook using a tool like mailx
- Graph these same metrics over time using a real monitoring stack like Prometheus and Grafana instead of a plain log file
- Turn this script into a proper systemd timer instead of a crontab entry
