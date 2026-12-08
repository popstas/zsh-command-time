_command_time_preexec() {
  export ZSH_COMMAND_TIME=""
  local exc
  for exc in $ZSH_COMMAND_TIME_EXCLUDE; do
    [[ $1 == *"$exc"* ]] && return
  done

  _command_time_timer=$SECONDS
  ZSH_COMMAND_TIME_MSG=${ZSH_COMMAND_TIME_MSG-"Time: %s"}
  ZSH_COMMAND_TIME_COLOR=${ZSH_COMMAND_TIME_COLOR-""}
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

zsh_command_time() {
  local days hours min sec sec_fmt timer_show color msg_on time_on time_off esc msg
  if [[ -n $ZSH_COMMAND_TIME ]]; then
    # Round to centiseconds once, so that 59.996 carries into the minute.
    typeset -i cs=$(( ZSH_COMMAND_TIME * 100 + 0.5 ))
    typeset -i total_sec=$(( cs / 100 ))
    typeset -i sec=$(( total_sec % 60 ))
    typeset -i min=$(( total_sec / 60 % 60 ))
    typeset -i hours=$(( total_sec / 3600 % 24 ))
    typeset -i days=$(( total_sec / 86400 ))
    sec_fmt=$sec
    if [[ "$ZSH_COMMAND_TIME" == *.* ]]; then
      # If SECONDS is a float, we limit the precision to 2 decimal places
      printf -v sec_fmt '%d.%02d' $sec $(( cs % 100 ))
    fi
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
