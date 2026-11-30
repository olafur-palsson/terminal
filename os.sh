#!/bin/bash

## Terminal
alias nvim="/home/oli/Data/Downloads/nvim-linux-x86_64/bin/nvim"
alias nn="nvim ."
alias cat="batcat"

# Constants
var HISTTIMEFORMAT "%y-%m-%dT%T "
var HISTFILESIZE ""
var HISTSIZE ""

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

backlight() {
  local b=$(( $1 * 50 ))
  sudo sh -c "echo $b > /sys/class/backlight/intel_backlight/brightness"
}

audio() {
    wpctl set-default $1
    pactl list short sink-inputs | cut -f1 | xargs -I{} pactl move-sink-input $1
}

p() {
    local player=`qdbus | grep mpris`
    local pl=`trim $player`
    qdbus $player /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player.PlayPause
    
}

trim() {
    local x="$*"
    x="${x#"${x%%[![:space:]]*}"}"   # leading
    x="${x%"${x##*[![:space:]]}"}"   # trailing
    printf '%s' "$x"
}

iswayland() {
  echo $XDG_SESSION_TYPE
}

math () {
  local expression="$@"
  awk "BEGIN { print $expression }"
}

img() {
    wl-paste | xargs okular 
}

honor() {
  bluetoothctl power on
  bluetoothctl connect "10:28:74:92:54:A1"
}

jbl-one() {
  bluetoothctl power on
  bluetoothctl connect "78:5E:A2:6E:7F:8A"
}

portuse() {
  lsof -i ":$1"
}

alias search_files="grep -rnw . -e"

# Show disk usage of each folder in a folder
disk_use() {
  du -h --max-depth=1 | sort -rh
}

# foreach file in dir
foreach-file() {
  for file in .; do
    echo $@
  done
}

# Kill process by regex expression
killregex() {
  ps -Alf |grep -i $1 |grep -v grep |awk -F' ' '{print $4}' |xargs kill -9
}

killlist() {
  ps -Alf |grep -i $1 |grep -v grep|awk -F' ' '{print $15}' 
}

# Kills all processes that match $1, if $2 is provided, run $2 else run $1
refresh_process() {
  killregex $1
  if [ -z "$2" ]; then
    eval "$1"
  else
    eval "$2"
  fi
}

redo2() {
  local a=$(history | grep "^\s$1" | cut --delimiter=" " -f 5-)
  eval "$a"
}

redo() {
  banner "Pick command"
  local command=`history \
    | sort -rn \
    | sed -e "s/[0-9]\+  [0-9-]\+T[0-9:]\{8\} //g" \
    | uniq \
    | gum filter`
  # local command=`history \
  #   | 
  #   | uniq \
  #   | gum filter`
  if [ -z "$command" ]; then
    echo "No command"
  else
    echo "Executing $command"
    eval $command
  fi
}

# Update and upgrade all
alias update='pkcon update -y'

# Sedpipe with less writing, use like 'ls * | sedpp replaceThis withThis'
sedpp() {
	xargs sed -i 's/'$1'/'$2'/g'
}

alias jqdocs="cat $TERMINAL/resources/jqdocs.txt"

# Use sed with the pipe like this 'ls * | sedpipe "s/replaceThis/withThis/"' or some other s command
alias sedpipe="xargs sed -i "$1

# Display all 256 terminal colors
showcolors() {
  for color in {0..255}; do
    printf "\e[38;5;%sm %s \n" $color $color
  done
}

killregex() {
  ps -Alf |grep -i $1 |grep -v grep |awk -F' ' '{print $4}' |xargs kill -9
}

alias formatjsonclipboard="clipboard | jq | clipboard"
alias pp="wl-paste | json_pp"
alias ppc="wl-paste | json_pp | wl-copy"
# alias shitson='awk '\''{gsub(/\\r\\n|\\r|\\n/," ");gsub(/\\t/,"\t");while(match($0,/\\./))$0=substr($0,1,RSTART-1)substr($0,RSTART+1)}1'\'' | awk '\''{sub(/^"/,"");sub(/"$/,"")}1'\'''
shitson() {
  local in; in=$(cat)
  # Not valid JSON on its own (e.g. `"{...}", "Key": "{...}"`): wrap it in an object
  if ! jq empty <<<"$in" 2>/dev/null; then
    [[ $in =~ ^[[:space:]]*\"\{ ]] && in="\"Request\": $in"   # first value lost its key
    in="{${in%,}}"
  fi
  # Decode strings holding JSON objects/arrays, at any depth; plain strings like "7098" stay strings
  jq 'def deep: if type == "string" and test("^\\s*[\\[{\"]") then (try (fromjson | deep) catch .)
               elif type == "object" or type == "array" then map_values(deep) else . end; deep' <<<"$in"
}
alias unfuckjson='shitson'
alias ppfuck="wl-paste | shitson | json_pp"

# Search history of bash
alias searchhistory="history | grep"

# Probably the best bash function I have made
watch_do() {
  # Very useful. Syntax true if recursive:  watch_do src '*.js' 'npm run build' [true]
  regex="$2";
  cmd="$3";
  recursive="$4"
  rec=""
  text=""
  [[ $recursive = "true" ]] && rec="r"
  [[ $recursive = "true" ]] && text="recursively"

  echo "Executing          $cmd "
  echo "For all that match $regex "
  echo "In                 $1 "
  echo "$text.";
  echo ""
  inotifywait -m"$rec"  "$1" -e close_write |
    while read path action file; do
      echo "$file" | grep -Eq "$regex" && eval "$cmd"
    done
}

unthrottle_wifi() {
  sudo wondershaper wlp0s20f3 clear
}

throttle_wifi() {
  local num=$1
  if [[ -z "$num" ]]
  then
    local num=1
  fi
  sudo wondershaper wlp0s20f3 $(( $num * 1024 )) $(( $num * 256))
}

