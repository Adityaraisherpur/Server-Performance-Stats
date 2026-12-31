
#!/bin/bash

# Server Performance Monitoring Script

echo "========================================"
echo "        SERVER PERFORMANCE STATS"
echo "========================================"
echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo "========================================"

# 1. Total CPU Usage
echo -e "\n===== CPU USAGE ====="

read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat
prev_idle=$((idle + iowait))
prev_total=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat
curr_idle=$((idle + iowait))
curr_total=$((user + nice + system + idle + iowait + irq + softirq + steal))

diff_idle=$((curr_idle - prev_idle))
diff_total=$((curr_total - prev_total))

awk -v total="$diff_total" -v idle="$diff_idle" \
'BEGIN {
    if (total > 0)
        printf "Total CPU Usage: %.2f%%\n", (total-idle)*100/total;
    else
        print "CPU Usage: N/A";
}'

# 2. Memory Usage
echo -e "\n===== MEMORY USAGE ====="

free -h

free -k | awk '/^Mem:/ {
    printf "Used Memory: %.2f%%\n", $3/$2*100;
    printf "Free Memory: %.2f%%\n", $4/$2*100;
    if (NF >= 7)
        printf "Available Memory: %.2f%%\n", $7/$2*100;
}'

# 3. Total Disk Usage
echo -e "\n===== DISK USAGE ====="

df -hP -x tmpfs -x devtmpfs

df -Pk -x tmpfs -x devtmpfs | awk '
NR > 1 && !seen[$1]++ {
    total += $2;
    used += $3;
    free += $4;
}
END {
    if (total > 0) {
        printf "\nTotal Disk: %.2f GB\n", total/1048576;
        printf "Used Disk: %.2f GB (%.2f%%)\n",
               used/1048576, used/total*100;
        printf "Free Disk: %.2f GB (%.2f%%)\n",
               free/1048576, free/total*100;
    }
}'

# 4. Top 5 Processes by CPU Usage
echo -e "\n===== TOP 5 CPU PROCESSES ====="

ps -eo pid,user,comm,pcpu --sort=-pcpu | head -n 6

# 5. Top 5 Processes by Memory Usage
echo -e "\n===== TOP 5 MEMORY PROCESSES ====="

ps -eo pid,user,comm,pmem --sort=-pmem | head -n 6

echo -e "\n========================================"
echo "       SERVER STATS COMPLETED"
echo "========================================"
