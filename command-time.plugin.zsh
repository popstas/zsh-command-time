_command_time_preexec() {
  export ZSH_COMMAND_TIME=""
  local exc
  for exc in $ZSH_COMMAND_TIME_EXCLUDE; do
    [[ $1 == *"$exc"* ]] && return
  done

  _command_time_timer=$SECONDS
  ZSH_COMMAND_TIME_MSG=${ZSH_COMMAND_TIME_MSG-"Time: %s"}
  ZSH_COMMAND_TIME_COLOR=${ZSH_COMMAND_TIME_COLOR-"default"}
  ZSH_COMMAND_TIME_NO_COLOR=${ZSH_COMMAND_TIME_NO_COLOR-""}
}

_command_time_precmd() {
  local timer_show
  if [[ -n $_command_time_timer ]]; then
    timer_show=$(($SECONDS - $_command_time_timer))
    if [[ -n $TTY ]] && [[ $timer_show -ge ${ZSH_COMMAND_TIME_MIN_SECONDS:-3} ]]; then
      export ZSH_COMMAND_TIME="$timer_show"
      if [[ -n $ZSH_COMMAND_TIME_MSG ]]; then
        zsh_command_time
      fi
    fi
    unset _command_time_timer
  fi
}

# Splits $ZSH_COMMAND_TIME into reply=(total_sec days hours min sec).
# If SECONDS is a float, sec has $1 decimal places (default 2, at most 9).
zsh_command_time_parts() {
  emulate -LR zsh
  local -i digits=${1:-2}
  # 10**digits must stay a non-zero 64-bit integer.
  digits=$(( digits < 0 ? 0 : digits > 9 ? 9 : digits ))
  local -i scale=$(( 10 ** digits )) scaled total_sec
  local sec
  # Round once, so that 59.996 carries into the minute.
  scaled=$(( ZSH_COMMAND_TIME * scale + 0.5 ))
  total_sec=$(( scaled / scale ))
  sec=$(( total_sec % 60 ))
  if [[ $ZSH_COMMAND_TIME == *.* ]] && (( digits > 0 )); then
    printf -v sec '%d.%0*d' $sec $digits $(( scaled % scale ))
  fi
  reply=($total_sec $(( total_sec / 86400 )) $(( total_sec / 3600 % 24 )) $(( total_sec / 60 % 60 )) $sec)
}

zsh_command_time() {
  emulate -LR zsh
  local total_sec days hours min sec_fmt timer_show color msg_on time_on time_off esc msg
  local -a reply
  if [[ -n $ZSH_COMMAND_TIME ]]; then
    zsh_command_time_parts ${ZSH_COMMAND_TIME_PRECISION:-2}
    total_sec=$reply[1] days=$reply[2] hours=$reply[3] min=$reply[4] sec_fmt=$reply[5]
    if [[ "$total_sec" -lt 60 ]]; then # less than 1 minute
        timer_show="${sec_fmt}s"
    elif [[ "$total_sec" -lt 3600 ]]; then  # less than 1 hour
        timer_show="${min}m ${sec_fmt}s"
    elif [[ "$days" -eq 0 ]]; then  # less than 1 day
        timer_show="${hours}h ${min}m ${sec_fmt}s"
    else # 1 day or more
        timer_show="${days}d ${hours}h ${min}m ${sec_fmt}s"
    fi
    if [[ -z $ZSH_COMMAND_TIME_NO_COLOR ]]; then
        if [[ "$total_sec" -lt ${ZSH_COMMAND_TIME_SECONDS_GREEN:-60} ]]; then
            color="green"
        elif [[ "$total_sec" -lt ${ZSH_COMMAND_TIME_SECONDS_YELLOW:-180} ]]; then
            color="yellow"
        else
            color="red"
        fi
    fi
    # Only the colour codes go through prompt expansion, the message only through printf.
    # %F{} renders black, so an empty colour must emit nothing.
    if [[ -n $ZSH_COMMAND_TIME_COLOR ]]; then
      esc="%F{$ZSH_COMMAND_TIME_COLOR}"; msg_on=${(%)esc}
    fi
    if [[ -n $color ]]; then
      esc="%F{$color}"; time_on=${(%)esc}
      time_off=${msg_on:-${(%):-%f}}
    fi
    printf -v msg "$ZSH_COMMAND_TIME_MSG" "$time_on$timer_show$time_off"
    print -r -- "$msg_on$msg${msg_on:+${(%):-%f}}"
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _command_time_precmd
add-zsh-hook preexec _command_time_preexec
