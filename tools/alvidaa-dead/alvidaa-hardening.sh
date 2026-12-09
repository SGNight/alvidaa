#!/bin/sh
# alvidaa hardening loop v2 - Toshiba 55M650ME / V0000.09.09C.P0930.
#
# Everything here is RAM-only or owned by another daemon, so it is re-applied
# on a loop instead of once:
#   - iptables ACCEPT for the su lanes: the firewall chain is rebuilt at boot,
#     and the chain ends in DROP, so an unopened port is silently unreachable
#   - iptables REJECT for Google's DoH endpoints (RAM-only rules)
#   - /var/local/etc/resolv.conf (the DHCP client rewrites it)
#   - the DNS filter on 127.0.0.1:53 (restart it if it died)
#   - the su daemon on 2323/2324 (restart it if it died)
#   - the debloated files (the cloud re-pushes the domain map and the log
#     policy, so the patched copies are restored whenever they drift)
#
# v2 fixes:
#   - opens BOTH su ports (2323 shell, 2324 command). v1 opened only 2323,
#     so the command lane was dropped by the vendor chain's final DROP and
#     the host saw a timeout, not a refusal.
#   - derives the allowed subnet from the TV's LIVE address instead of a
#     hardcoded 192.168.0.0/24, so a DHCP change does not lock the host
#     out. This is what "connect once the device is on the network" needs:
#     the rule follows the network the TV actually joined.
#   - the liveness checks are identity-aware: a pid that is alive but is
#     some other process (a recycled pid from the previous boot) does not
#     count as the daemon running.
#   - the loop is immortal instead of 240 x 30s. A two-hour budget meant
#     that a TV left on overnight lost the lanes the next morning. The
#     kill switch is re-checked every iteration, so it still disarms
#     without editing this file.
#
# v3 adds:
#   - the de-ad lane: the YouTube app's interception.  The lane is four
#     things a reboot takes away (the bind mount that carries our CA
#     into the app's trust store, the app-scoped resolver, the iptables
#     rules that steer the app's DNS to it, and the relay), so the loop
#     calls the lane script every iteration and the lane comes back on
#     its own.
#
# Started by /var/local/otaTest.sh at boot, and by hand during a session.
umask 022
BASE=/var/local
LOG=$BASE/alvidaa-root.log
IPT=/usr/local/bin/iptables
RESOLV=$BASE/etc/resolv.conf
SU_PORT=2323
SU_CMD_PORT=2324
SU_LAN_FALLBACK=192.168.0.0/24
DNS_DIR=$BASE/vidaa-adblocker
DNS_BIN=$DNS_DIR/vidaa-adblocker
DNS_PID=$DNS_DIR/vidaa-adblocker.pid
DNS_LIST=$DNS_DIR/blocklist.txt
MAP=/APPS/domain/domain_list.json
MAP_PATCH=$DNS_DIR/domain_list.patched.json
POLICY=/APPS/varlocal/logservice/xml/report_policy_xml_file.xml
POLICY_PATCH=$DNS_DIR/report_policy.patched.xml
POLICY2=/APPS/varlocal/logservice/xml/report_obtained_policy_xml_file.xml
POLICY2_PATCH=$DNS_DIR/report_obtained_policy.patched.xml
# the de-ad user script: staged here, copied into the engine's userjs dir
USERJS_SRC=$BASE/alvidaa/youtube-dead.user.js
USERJS_DIR=/var/local/webengine/odin_home_browser/userjs

export PATH=$BASE/bin:$PATH

# The TV's own IPv4 on the wired/wireless LAN, or empty when the network is
# not up yet. ifconfig is the only tool that reports it here.
tv_lan() {
  ip=$(ifconfig 2>/dev/null | sed -n 's/.*inet addr:\([0-9][0-9.]*\).*/\1/p' | sed -n '/^127\./!p' | sed -n '1p')
  [ -n "$ip" ] && echo "$ip"
}

# The /24 the TV is on, derived from its address. The host that drives this
# TV sits on the same /24, so this is the scope the lanes need.
lan_net() {
  ip=$(tv_lan)
  [ -n "$ip" ] || return 1
  echo "$ip" | awk -F. '{print $1"."$2"."$3".0/24"}'
}

# Is this pid a live instance of the named daemon?
#
# A pid that merely exists is not enough: after a reboot the kernel hands
# the old pids to other processes, and the pidfile on the persistent
# partition still names one of them. The cmdline is what tells them apart.
daemon_running() {
  _pid=$1
  _name=$2
  [ -n "$_pid" ] || return 1
  [ -d "/proc/$_pid" ] || return 1
  _cl=$(cat "/proc/$_pid/cmdline" 2>/dev/null)
  [ -n "$_cl" ] || return 1
  case "$_cl" in
    *"$_name"*) ;;
    *) return 1 ;;
  esac
  # the client half of the same binary is a one-shot, not the daemon
  case "$_cl" in
    *--host*) return 1 ;;
  esac
  return 0
}

i=0
while [ 1 = 1 ]; do
  # the kill switch, re-checked every iteration so an immortal loop still
  # disarms without this file being edited
  if [ -s $BASE/hook.off ]; then
    echo "kill switch - hardening loop exit" >> $LOG
    break
  fi

  # The hook starts the daemons a moment before this loop begins, so the
  # first iteration can see no pidfile yet and start a second copy. Give
  # them time to write theirs before deciding that anything is missing.
  if [ $i -eq 0 ]; then
    sleep 15
  fi

  # --- the su lanes: both ports, on the subnet the TV actually joined ---
  LAN=$(lan_net)
  [ -n "$LAN" ] || LAN=$SU_LAN_FALLBACK
  if [ -x $IPT ]; then
    for p in $SU_PORT $SU_CMD_PORT; do
      $IPT -C FIREWALL_IN_EULAON -p tcp -s $LAN --dport $p -j ACCEPT 2>/dev/null
      if [ $? -ne 0 ]; then
        # drop every ACCEPT we left for this port on another subnet, or a
        # DHCP change leaves the host locked out behind an orphaned rule
        for old in $($IPT -S FIREWALL_IN_EULAON 2>/dev/null | sed -n "s/^-A FIREWALL_IN_EULAON -s \([0-9./]*\) -p tcp -m tcp --dport $p -j ACCEPT$/\1/p"); do
          $IPT -D FIREWALL_IN_EULAON -p tcp -s $old --dport $p -j ACCEPT 2>/dev/null
        done
        $IPT -I FIREWALL_IN_EULAON 1 -p tcp -s $LAN --dport $p -j ACCEPT 2>/dev/null
        echo "iptables ACCEPT added for tcp/$p from $LAN" >> $LOG
      fi
    done
  fi

  # --- the resolver: point it at the local filter ---
  if [ -w $RESOLV ]; then
    CUR=$(head -n 1 $RESOLV 2>/dev/null)
    if [ "$CUR" != "nameserver 127.0.0.1" ]; then
      printf 'nameserver 127.0.0.1\nnameserver 94.140.14.15\nnameserver 94.140.15.16\noptions timeout:2 attempts:2\n' > $RESOLV
      echo "resolver re-pinned to the local DNS filter" >> $LOG
    fi
  fi

  # --- the DNS filter: alive means a live vidaa-adblocker, not a live pid ---
  DPID=
  [ -s $DNS_PID ] && DPID=$(cat $DNS_PID 2>/dev/null)
  if ! daemon_running "$DPID" vidaa-adblocker; then
    if [ -x $DNS_BIN ]; then
      rm -f $DNS_PID
      "$DNS_BIN" --listen 127.0.0.1 --port 53 --blocklist $DNS_LIST --pidfile $DNS_PID >> $DNS_DIR/vidaa-adblocker.log 2>&1 &
      echo "dns filter restarted" >> $LOG
    fi
  fi

  # --- the su daemon: alive means a live vidaa-su, not a live pid ---
  SPID=
  [ -s $BASE/vidaa-su.pid ] && SPID=$(cat $BASE/vidaa-su.pid 2>/dev/null)
  if ! daemon_running "$SPID" vidaa-su; then
    if [ -x $BASE/vidaa-su ]; then
      rm -f $BASE/vidaa-su.pid
      "$BASE/vidaa-su" -p $SU_PORT --cmd-port $SU_CMD_PORT --pidfile $BASE/vidaa-su.pid >> $BASE/vidaa-su.log 2>&1 &
      echo "su daemon restarted" >> $LOG
    fi
  fi

  # --- debloat: restore the patched files when the cloud pushes them back ---
  # md5 comparison, not grep -q: grep's exit status is unreliable here.
  for pair in "$MAP $MAP_PATCH" "$POLICY $POLICY_PATCH" "$POLICY2 $POLICY2_PATCH"; do
    LIVE=${pair%% *} ; PATCH=${pair#* }
    if [ -f $LIVE ] && [ -f $PATCH ]; then
      A=$(md5sum $LIVE 2>/dev/null); A=${A%% *}
      B=$(md5sum $PATCH 2>/dev/null); B=${B%% *}
      if [ "$A" != "$B" ]; then
        cat $PATCH > $LIVE 2>>$LOG && echo "debloated $LIVE restored" >> $LOG
      fi
    fi
  done

  # --- the de-ad user script: the engine wipes its userjs directory when its
  # version.json bumps, so the script is restored, not installed once. The
  # staged copy is the truth; the engine's directory is only the target.
  if [ -f "$USERJS_SRC" ] && [ -d "$USERJS_DIR" ]; then
    DEST=$USERJS_DIR/alvidaa-youtube-dead.user.js
    A=$(md5sum "$USERJS_SRC" 2>/dev/null); A=${A%% *}
    B=$(md5sum "$DEST" 2>/dev/null); B=${B%% *}
    if [ "$A" != "$B" ]; then
      if cp "$USERJS_SRC" "$DEST" 2>>$LOG; then
        # the engine's own scripts carry the browser account; match it, so
        # the engine can read and later replace the file without complaint
        ref=$(ls "$USERJS_DIR" 2>/dev/null | grep '\.user\.js$' | head -n 1)
        if [ -n "$ref" ]; then
          ids=$(ls -ln "$USERJS_DIR/$ref" 2>/dev/null | awk '{print $4":"$5}')
          [ -n "$ids" ] && chown "$ids" "$DEST" 2>/dev/null
        fi
        echo "de-ad user script (re)installed" >> $LOG
      fi
    fi
  fi

  # --- DoH escape hatch: Google's DoH endpoints, by IP only. A hostname
  # match would also cut this TV's own sessions, so these are address rules.
  $IPT -C OUTPUT -p tcp -d 8.8.8.8 --dport 443 -j REJECT 2>/dev/null
  if [ $? -ne 0 ]; then
    $IPT -I OUTPUT 1 -p tcp -d 8.8.8.8 --dport 443 -j REJECT 2>/dev/null
    $IPT -I OUTPUT 1 -p tcp -d 8.8.4.4 --dport 443 -j REJECT 2>/dev/null
    $IPT -I OUTPUT 1 -p tcp -d 8.8.8.8 --dport 853 -j REJECT 2>/dev/null
    $IPT -I OUTPUT 1 -p tcp -d 8.8.4.4 --dport 853 -j REJECT 2>/dev/null
    echo "DoH escape blocked (8.8.8.8/8.8.4.4 :443,:853)" >> $LOG
  fi

  # --- the de-ad lane: the YouTube app's interception -------------------
  # The lane script is idempotent: it only touches what is missing, so
  # calling it every 30 seconds costs nothing and puts the lane back
  # after a reboot or a firewall rebuild.
  if [ -x $BASE/alvidaa/youtube/lane.sh ]; then
    $BASE/alvidaa/youtube/lane.sh >> $LOG 2>&1
  fi

  i=$((i+1))
  sleep 30
done
