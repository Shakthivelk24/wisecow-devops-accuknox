
#!/bin/bash

# System Health Monitoring Script

LOG_FILE="system_health.log"

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

ALERT=0

log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

echo "======================================"
echo "       LINUX SYSTEM HEALTH REPORT"
echo "======================================"

# 1. CPU Usage
read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE1=$((idle + iowait))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE2=$((idle + iowait))

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
    -v i1="$IDLE1" -v i2="$IDLE2" \
    'BEGIN { printf "%.2f", (t2-t1 > 0 ? 100*(1-(i2-i1)/(t2-t1)) : 0) }')

echo "CPU Usage: $CPU_USAGE%"

if awk -v usage="$CPU_USAGE" -v limit="$CPU_THRESHOLD" \
    'BEGIN { exit !(usage > limit) }'; then
    log_message "ALERT: CPU usage exceeded $CPU_THRESHOLD%"
    ALERT=1
fi

# 2. Memory Usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')

echo "Memory Usage: $MEMORY_USAGE%"

if awk -v usage="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" \
    'BEGIN { exit !(usage > limit) }'; then
    log_message "ALERT: Memory usage exceeded $MEMORY_THRESHOLD%"
    ALERT=1
fi

# 3. Disk Usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: $DISK_USAGE%"

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    log_message "ALERT: Disk usage exceeded $DISK_THRESHOLD%"
    ALERT=1
fi

# 4. Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes: $PROCESS_COUNT"

echo ""
echo "Top 5 CPU-consuming processes:"
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6

echo ""

if [ "$ALERT" -eq 0 ]; then
    log_message "System health is NORMAL. All metrics are within thresholds."
else
    log_message "System health WARNING. Check the alerts above."
fi

echo "Log file: $LOG_FILE"
echo "======================================"

exit "$ALERT"
