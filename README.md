# Cloudflare DDNS Updater

A simple Bash script to automatically update Cloudflare DNS records when your public IP address changes. Designed for environments with dynamic IPs.

## Features

- Detects current public IP using Cloudflare
- Compares against existing DNS records & updates records when there is no match
- Sends notifications via Pushover on success/failure

## Setup

1. Clone or download the repository

2. Update `tokens.txt` to match your given information

```
CLOUDFLARE_API_TOKEN=your_api_token
CLOUDFLARE_ZONE_ID=your_zone_id

PUSHOVER_API_TOKEN=your_pushover_app_token
PUSHOVER_USER_TOKEN=your_pushover_user_token

declare -A RECORDS
RECORDS["example.com"]="record_id_1"
RECORDS["home.example.com"]="record_id_2"
```

3. Make the script executable

```
chmod +x script.sh
```

4. Run the script

```
./script.sh
```

## Automation

You can run this script periodically using cron:

```
*/5 * * * * /path/to/script.sh
```

## Author
- Alexander Munoz
- alex@napend.com
- 04-24-2026
