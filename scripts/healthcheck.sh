#!/bin/bash

LOG_FILE="/var/log/healthcheck.log"

generate_report() {
    echo "===== System Healthcheck ====="
    echo "Host: $(hostname)"
    echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Uptime: $(uptime -p)"
    
    LOAD_AVG=$(cat /proc/loadavg | awk '{print $1, $2, $3}')
    echo "Load Average: $LOAD_AVG"
    
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    echo "CPU: ${CPU_IDLE}% used"
  
    read -r total used free <<< $(free -m | awk '/^Mem:/ {print $2, $3, $4}')
    echo "Memory: total=${total}MB used=${used}MB free=${free}MB"
    
    DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
    echo "Disk: ${DISK_USAGE}% used"
    
    if [ "$DISK_USAGE" -gt 80 ]; then
        echo "WARNING: Disk usage is above 80%!"
    else
        echo "OK"
    fi
    
    echo "Top memory processes:"
    echo "PID COMMAND %MEM"
    ps -eo pid,comm,%mem --sort=-%mem | head -n 4 | tail -n 3 | awk '{printf "%-7s %-15s %s\n", $1, $2, $3}'
    echo ""
}

generate_report | tee -a "$LOG_FILE"

exit 0
