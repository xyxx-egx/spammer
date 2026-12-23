#!/usr/bin/env bash
set -u

GRN="\033[32m"; RED="\033[31m"; YLW="\033[33m"
CYN="\033[36m"; DIM="\033[2m"; BOLD="\033[1m"
BLU="\033[34m"; RST="\033[0m"

PY="${PY:-python3}"
PY_VERSION="${PY_VERSION:-3.14}"
SERVER_URL="${SERVER_URL:-https://www.olx.co.id}"

ROW_INIT=14
ROW_PY=15
ROW_NET=16
ROW_SRV=17
ROW_DEPS=18
ROW_FOOT=20

show_cursor() { printf "\033[?25h"; }

cleanup() {
  show_cursor
  printf "\033[%d;1H" $((ROW_FOOT + 2))
  printf "\n"
}
trap cleanup EXIT

# Clear screen + home
printf "\033[2J\033[H"

# Banner
printf "\n"
printf "  ${CYN}======================================================================${RST}\n"
printf "${BLU}"
cat << 'ART'
  ______   _______    ______   __       __  __       __  ________  _______  
 /      \ /       \  /      \ /  \     /  |/  \     /  |/        |/       \ 
/$$$$$$  |$$$$$$$  |/$$$$$$  |$$  \   /$$ |$$  \   /$$ |$$$$$$$$/ $$$$$$$  |
$$ \__$$/ $$ |__$$ |$$ |__$$ |$$$  \ /$$$ |$$$  \ /$$$ |$$ |__    $$ |__$$ |
$$      \ $$    $$/ $$    $$ |$$$$  /$$$$ |$$$$  /$$$$ |$$    |   $$    $$< 
 $$$$$$  |$$$$$$$/  $$$$$$$$ |$$ $$ $$/$$ |$$ $$ $$/$$ |$$$$$/    $$$$$$$  |
/  \__$$ |$$ |      $$ |  $$ |$$ |$$$/ $$ |$$ |$$$/ $$ |$$ |_____ $$ |  $$ |
$$    $$/ $$ |      $$ |  $$ |$$ | $/  $$ |$$ | $/  $$ |$$       |$$ |  $$ |
 $$$$$$/  $$/       $$/   $$/ $$/      $$/ $$/      $$/ $$$$$$$$/ $$/   $$/ 
ART
printf "${RST}"
printf "  ${CYN}======================================================================${RST}\n"
printf "\n"

# Hide cursor during animation
printf "\033[?25l"

# --- Drawing helpers (all use cursor positioning, no scrolling) ---
bar_row() {
  local row="$1" label="$2"
  local n=30 i=0
  while [ $i -le $n ]; do
    local f=$i e=$((n-i)) pct=$((i*100/n))
    local fill rest
    fill=$(printf '%*s' $f '' | tr ' ' '=')
    rest=$(printf '%*s' $e '' | tr ' ' '-')
    printf "\033[%d;1H\033[2K  ${CYN}%-10s${RST} ${DIM}[${RST}${GRN}%s${RST}${DIM}%s]${RST} ${YLW}%3d%%${RST}" \
      "$row" "[$label]" "$fill" "$rest" "$pct"
    i=$((i+1))
    sleep 0.02
  done
}

set_ok() {
  printf "\033[%d;1H\033[2K  ${CYN}%-10s${RST} ${GRN}[ OK ]${RST} %s" \
    "$1" "[$2]" "$3"
}
set_fail() {
  printf "\033[%d;1H\033[2K  ${CYN}%-10s${RST} ${RED}[FAIL]${RST} %s" \
    "$1" "[$2]" "$3"
}
set_info() {
  printf "\033[%d;1H\033[2K  ${CYN}%-10s${RST} ${YLW}[....]${RST} %s" \
    "$1" "[$2]" "$3"
}

spin_row() {
  local row="$1" label="$2" msg="$3"; shift 3
  local chars="|/-\\" i=0
  "$@" >/dev/null 2>&1 &
  local pid=$!
  local rc=0
  while kill -0 $pid 2>/dev/null; do
    local c="${chars:$((i%4)):1}"
    printf "\033[%d;1H\033[2K  ${CYN}%-10s${RST} ${YLW}[%s]${RST} %s" \
      "$row" "[$label]" "$c" "$msg"
    i=$((i+1))
    sleep 0.1
  done
  wait $pid || rc=$?
  return $rc
}

fail_footer() {
  printf "\033[%d;1H\033[2K  ${RED}${BOLD}[ ABORT ]${RST} %s" "$ROW_FOOT" "$1"
}
pass_footer() {
  printf "\033[%d;1H\033[2K  ${GRN}${BOLD}[ PASS ]${RST} ${DIM}all checks passed -> launching${RST}" "$ROW_FOOT"
}

# --- INIT ---
bar_row $ROW_INIT "INIT"
set_ok $ROW_INIT "INIT" "terminal cleared"

# --- PYTHON ---
bar_row $ROW_PY "PYTHON"
PYV=$($PY -c 'import sys;print(str(sys.version_info.major)+"."+str(sys.version_info.minor))' 2>/dev/null || echo "0.0")
if [ "$PYV" != "$PY_VERSION" ]; then
  set_fail $ROW_PY "PYTHON" "required $PY_VERSION, found $PYV"
  fail_footer "python version mismatch"
  exit 1
fi
set_ok $ROW_PY "PYTHON" "version $PYV"

# --- NETWORK ---
bar_row $ROW_NET "NETWORK"
if command -v curl >/dev/null 2>&1 && curl -sf --max-time 3 -o /dev/null https://www.google.com 2>/dev/null; then
  set_ok $ROW_NET "NETWORK" "reachable (https)"
elif ping -c 1 -W 3 8.8.8.8 >/dev/null 2>&1; then
  set_ok $ROW_NET "NETWORK" "reachable (icmp)"
else
  set_fail $ROW_NET "NETWORK" "unreachable"
  fail_footer "network down"
  exit 1
fi

# --- SERVER ---
bar_row $ROW_SRV "SERVER"
CODE="000"
if command -v curl >/dev/null 2>&1; then
  CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$SERVER_URL" 2>/dev/null || echo "000")
fi
if [ "$CODE" -ge 200 ] 2>/dev/null && [ "$CODE" -lt 500 ] 2>/dev/null; then
  set_ok $ROW_SRV "SERVER" "$SERVER_URL (HTTP $CODE)"
else
  set_fail $ROW_SRV "SERVER" "$SERVER_URL (HTTP $CODE)"
  fail_footer "server unreachable"
  exit 1
fi

# --- DEPS ---
bar_row $ROW_DEPS "DEPS"
if $PY -c "import requests, curl_cffi" >/dev/null 2>&1; then
  set_ok $ROW_DEPS "DEPS" "dependencies present"
else
  set_info $ROW_DEPS "DEPS" "installing dependencies..."
  if spin_row $ROW_DEPS "DEPS" "installing dependencies..." $PY -m pip install --quiet requests curl_cffi; then
    set_ok $ROW_DEPS "DEPS" "dependencies installed"
  else
    set_fail $ROW_DEPS "DEPS" "install failed"
    fail_footer "dependency install failed"
    exit 1
  fi
fi

pass_footer
show_cursor
