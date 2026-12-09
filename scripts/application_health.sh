
#!/bin/bash

# Application Health Checker

URL="${1:-http://localhost:4499}"
LOG_FILE="application_health.log"

echo "======================================"
echo "       APPLICATION HEALTH CHECK"
echo "======================================"

echo "Checking application: $URL"

HTTP_STATUS=$(curl -L -sS -o /dev/null \
    -w "%{http_code}" \
    --connect-timeout 5 \
    --max-time 10 \
    "$URL" 2>/dev/null)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

if [[ "$HTTP_STATUS" =~ ^[0-9]{3}$ ]] &&
   [ "$HTTP_STATUS" -ge 200 ] &&
   [ "$HTTP_STATUS" -lt 400 ]; then

    echo "Status: UP"
    echo "HTTP Status Code: $HTTP_STATUS"

    echo "[$TIMESTAMP] UP - $URL - HTTP $HTTP_STATUS" >> "$LOG_FILE"

    exit 0
else
    echo "Status: DOWN"
    echo "HTTP Status Code: ${HTTP_STATUS:-000}"

    echo "[$TIMESTAMP] DOWN - $URL - HTTP ${HTTP_STATUS:-000}" >> "$LOG_FILE"

    exit 1
fi
