#!/usr/bin/env bash
# Quyndal resource probe — captures the OS-overhead measurement taxonomy.
# Dependency-free (no python/smem/powertop required); degrades gracefully.
#
# Usage: quyndal-probe.sh [duration_seconds] [outdir]
#   duration_seconds : sampling window for idle CPU / IRQ / context-switch rates (default 10)
#   outdir           : output directory (default benchmarks)
#
# Outputs:
#   <outdir>/probe-<UTC>.txt   human-readable report
#   <outdir>/probe-<UTC>.env   machine-readable KEY=VALUE
#   <outdir>/probe-<UTC>.pss   top processes by PSS (KB<TAB>PID<TAB>COMM)
#
# Design notes:
#   - Memory is reported in kB exactly as /proc/meminfo; MB conversion is for display.
#   - "used" is intentionally NOT reported: /proc/meminfo MemFree is not "used";
#     reclaimable cache (Cached+SReclaimable) must be kept separate from anon memory.
#   - IRQ/s and ctxt/s are used as tool-free proxies for wakeup/activity rate
#     (powertop is optional and not assumed).
#   - PSS is preferred over RSS for shared pages (integrated GPU / shared libs).
set -euo pipefail

DUR=${1:-10}
OUT=${2:-benchmarks}
mkdir -p "$OUT"

have() { command -v "$1" >/dev/null 2>&1; }
mi()   { awk -v k="$1:" '$1==k{print $2; exit}' /proc/meminfo; }
psi()  { awk -v l="$2" '$1==l{for(i=2;i<=NF;i++){split($i,a,"="); if(a[1]=="avg10"){print a[2]}}}' /proc/pressure/"$1" 2>/dev/null || echo 0; }

case "$DUR" in ''|*[!0-9]*) echo "duration must be an integer" >&2; exit 2;; esac

TS=$(date -u +%Y%m%dT%H%M%SZ)
REPORT="$OUT/probe-$TS.txt"
ENVOUT="$OUT/probe-$TS.env"
PSSOUT="$OUT/probe-$TS.pss"

HOST=$(hostname 2>/dev/null || echo unknown)
KERNEL=$(uname -r)
OS=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown}" || echo unknown)
NCPU=$(nproc 2>/dev/null || echo 0)
MODEL=$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null || echo unknown)
[ -n "$MODEL" ] || MODEL=unknown

# ---- memory taxonomy (kB) ----
MT=$(mi MemTotal); MF=$(mi MemFree); MA=$(mi MemAvailable)
BUF=$(mi Buffers); CA=$(mi Cached); SR=$(mi SReclaimable); SH=$(mi Shmem)
ANON=$(mi AnonPages); SLAB=$(mi Slab); PT=$(mi PageTables)
ST=$(mi SwapTotal); SF=$(mi SwapFree)
ZT=0; ZU=0
if have zramctl; then
  read -r ZT ZU < <(zramctl --noheadings --bytes --output SIZE,DATA 2>/dev/null | awk '{t+=$1;u+=$2} END{print t+0, u+0}')
fi

# ---- pressure (PSI avg10) ----
PC=$(psi cpu some); PM=$(psi memory some); PMF=$(psi memory full)
PI=$(psi io some);  PIF=$(psi io full)

# ---- unit counts ----
SVC=$(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | wc -l || echo 0)
TMR=$(systemctl list-timers --no-legend 2>/dev/null | wc -l || echo 0)
SOCK=$(systemctl list-units --type=socket --state=listening --no-legend 2>/dev/null | wc -l || echo 0)

# ---- activity sample (CPU idle %, IRQ/s, ctxt/s) ----
read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < <(grep -m1 '^cpu ' /proc/stat)
C1=$(awk '/^ctxt /{print $2; exit}' /proc/stat)
I1=$(awk '/^intr /{print $2; exit}' /proc/stat)
sleep "$DUR"
read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < <(grep -m1 '^cpu ' /proc/stat)
C2=$(awk '/^ctxt /{print $2; exit}' /proc/stat)
I2=$(awk '/^intr /{print $2; exit}' /proc/stat)
T1=$((u1+n1+s1+i1+w1+q1+sq1+st1)); T2=$((u2+n2+s2+i2+w2+q2+sq2+st2))
DT=$((T2-T1)); DI=$(((i2-i1)+(w2-w1)))
IDLE=$(awk -v di="$DI" -v dt="$DT" 'BEGIN{ if (dt>0) printf "%.2f", 100*di/dt; else printf "0.00" }')
INTR=$(awk -v d="$DUR" -v a="$I1" -v b="$I2" 'BEGIN{printf "%.1f",(b-a)/d}')
CTXT=$(awk -v d="$DUR" -v a="$C1" -v b="$C2" 'BEGIN{printf "%.1f",(b-a)/d}')
LOAD=$(awk '{print $1" "$2" "$3}' /proc/loadavg)

# ---- top PSS (kB) ----
: > "$PSSOUT"
for p in /proc/[0-9]*; do
  pid=${p#/proc/}
  [ -r "$p/smaps_rollup" ] || continue
  pss=$(awk '/^Pss:/{s+=$2} END{print s+0}' "$p/smaps_rollup" 2>/dev/null) || continue
  [ "${pss:-0}" -gt 0 ] || continue
  comm=$(tr -d '\n' < "$p/comm" 2>/dev/null) || continue
  printf '%s\t%s\t%s\n' "$pss" "$pid" "$comm" >> "$PSSOUT"
done
sort -rn "$PSSOUT" -o "$PSSOUT"

# ---- boot ----
BOOT=""; BLAME=""
if have systemd-analyze; then
  BOOT=$(systemd-analyze 2>/dev/null | head -1 || true)
  BLAME=$(systemd-analyze blame --no-pager 2>/dev/null | head -10 || true)
fi

# ---- kernel configuration of interest ----
KCFG=""
CFG=/boot/config-$KERNEL
[ -r "$CFG" ] || CFG=/proc/config.gz
if [ -r "$CFG" ]; then
  KCFG=$(case "$CFG" in *.gz) zcat "$CFG";; *) cat "$CFG";; esac | \
    grep -E '^CONFIG_(NO_HZ|HZ=|PREEMPT|PSI=|ZRAM=|ZSWAP=|SCHED_AUTOGROUP|SCHED_CORE|X86_INTEL_PSTATE|MEMCG=)' | sort || true)
fi

# ---- env (machine-readable) ----
{
  echo "TS=$TS"; echo "HOST=$HOST"; echo "OS=$OS"; echo "KERNEL=$KERNEL"
  echo "NCPU=$NCPU"; echo "MODEL=$MODEL"; echo "DURATION=$DUR"
  echo "MEMTOTAL_KB=$MT"; echo "MEMFREE_KB=$MF"; echo "MEMAVAILABLE_KB=$MA"
  echo "BUFFERS_KB=$BUF"; echo "CACHED_KB=$CA"; echo "SRECLAIM_KB=$SR"; echo "SHMEM_KB=$SH"
  echo "ANON_KB=$ANON"; echo "SLAB_KB=$SLAB"; echo "PAGETABLES_KB=$PT"
  echo "SWAPTOTAL_KB=$ST"; echo "SWAPFREE_KB=$SF"; echo "ZRAM_SIZE_B=$ZT"; echo "ZRAM_DATA_B=$ZU"
  echo "PSI_CPU_SOME=$PC"; echo "PSI_MEM_SOME=$PM"; echo "PSI_MEM_FULL=$PMF"
  echo "PSI_IO_SOME=$PI"; echo "PSI_IO_FULL=$PIF"
  echo "SERVICES_RUNNING=$SVC"; echo "TIMERS=$TMR"; echo "SOCKETS_LISTENING=$SOCK"
  echo "IDLE_PCT=$IDLE"; echo "IRQ_PER_S=$INTR"; echo "CTXT_PER_S=$CTXT"; echo "LOADAVG=$LOAD"
} > "$ENVOUT"

# ---- human report ----
mb() { awk -v k="$1" 'BEGIN{printf "%.1f", k/1024}'; }
{
  echo "Quyndal resource probe"
  echo "  time:        $TS"
  echo "  host:        $HOST ($OS, kernel $KERNEL)"
  echo "  cpu:         $MODEL  (${NCPU} threads)"
  echo "  sample:      ${DUR}s"
  echo
  echo "MEMORY (MB unless noted)"
  echo "  MemTotal:      $(mb "$MT")"
  echo "  MemFree:       $(mb "$MF")"
  echo "  MemAvailable:  $(mb "$MA")"
  echo "  AnonPages:     $(mb "$ANON")   # real process memory"
  echo "  Cached:        $(mb "$CA")   # reclaimable"
  echo "  SReclaimable:  $(mb "$SR")   # reclaimable (slab)"
  echo "  Buffers:       $(mb "$BUF")"
  echo "  Shmem:         $(mb "$SH")   # shared (GPU/libs)"
  echo "  Slab:          $(mb "$SLAB")"
  echo "  PageTables:    $(mb "$PT")"
  echo "  SwapTotal/Free:$(mb "$ST") / $(mb "$SF")"
  echo "  zram:          size=$((ZT/1024/1024))MB data=$((ZU/1024/1024))MB"
  echo
  echo "PRESSURE (PSI avg10 %)"
  echo "  cpu some=$PC   mem some=$PM full=$PMF   io some=$PI full=$PIF"
  echo
  echo "ACTIVITY over ${DUR}s"
  echo "  idle:          ${IDLE}%"
  echo "  interrupts/s:  $INTR"
  echo "  ctxt-switch/s: $CTXT"
  echo "  loadavg:       $LOAD"
  echo
  echo "UNITS"
  echo "  services running: $SVC   timers: $TMR   listening sockets: $SOCK"
  echo
  echo "TOP PROCESSES BY PSS"
  awk -F'\t' 'NR<=15{printf "  %8.1f MB  %-8s %s\n", $1/1024, $2, $3}' "$PSSOUT"
  echo
  echo "BOOT"
  echo "  ${BOOT:-unavailable}"
  if [ -n "$BLAME" ]; then echo "  top blame:"; echo "$BLAME" | sed 's/^/    /'; fi
  echo
  echo "KERNEL CONFIG"
  [ -n "$KCFG" ] && echo "$KCFG" | sed 's/^/  /' || echo "  (config not readable)"
} > "$REPORT"

cat "$REPORT"
echo
echo "wrote: $REPORT"
echo "wrote: $ENVOUT"
echo "wrote: $PSSOUT"
