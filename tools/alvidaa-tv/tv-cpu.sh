#!/bin/sh
# Per-process CPU on the TV, over a window. Passive: it only reads /proc.
#
#   tv-cpu.sh [seconds]      (default 20)
#
# Prints the CPU each process used in the window as a percentage of one
# core, then the process count, the thread count, the number of threads
# stuck in uninterruptible sleep (D state) and the loadavg.
#
# The loadavg on this TV is not a CPU measure: the vendor's driver threads
# sit in D state waiting on the hardware, and a D thread counts towards
# the load average while using no CPU at all.  That is why the loadavg
# was ~48 while the CPUs were nearly idle.

SEC=${1:-20}
A=/tmp/alvidaa-cpu-a
B=/tmp/alvidaa-cpu-b

snap() {
  for p in /proc/[0-9]*; do
    pid=${p#/proc/}
    stat=$(cat $p/stat 2>/dev/null) || continue
    rest=${stat#*) }
    u=$(echo $rest | awk '{print $12}')
    s=$(echo $rest | awk '{print $13}')
    case "$u$s" in ''|*[!0-9]*) continue ;; esac
    c=$(cat $p/comm 2>/dev/null)
    echo "$pid $u $s $c"
  done > $1
}

snap $A
sleep $SEC
snap $B

echo "=== CPU over ${SEC}s, percent of one core ==="
awk -v sec=$SEC 'NR==FNR{u[$1]=$2;s[$1]=$3;c[$1]=$4;next}{d=($2+$3)-(u[$1]+s[$1]); if(d>=0) printf "%6.2f%%  %-22s pid %s\n", d*100/(sec*100), c[$1], $1}' $A $B | sort -rn | head -25
echo "=== totals ==="
awk -v sec=$SEC 'NR==FNR{u[$1]=$2;s[$1]=$3;next}{d=($2+$3)-(u[$1]+s[$1]); t+=d; if(d>0) n++} END{printf "all processes together: %.1f%% of one core, %d of them busy\n", t*100/(sec*100), n}' $A $B
echo "processes: $(ls -d /proc/[0-9]* 2>/dev/null | wc -l)"
echo "threads:   $(ls -d /proc/[0-9]*/task 2>/dev/null | wc -l)"
echo "D-state threads: $(grep -l 'State:.D' /proc/[0-9]*/task/*/status 2>/dev/null | wc -l)"
echo "loadavg: $(cat /proc/loadavg)"
rm -f $A $B
