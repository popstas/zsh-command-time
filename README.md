# zsh-command-time

Plugin that output `time: xx` after long commands and export `ZSH_COMMAND_TIME` variable for usage in your scripts.

Example output with `typeset -F SECONDS`:

![screenshot](screen1.png)

It similar builin feature [REPORTTIME](http://zsh.sourceforge.net/Doc/Release/Parameters.html), but it outputs only
if user + system time >= `REPORTTIME` in config. For example:
```bash
$ time sleep 3
sleep 3  0,00s user 0,00s system 0% cpu 3,008 total
```
Sleep don't consume any cpu time and `REPORTTIME` "don't see" such idle commands.

If you need to monitor only cpu-angry commands, use `REPORTTIME` instead this plugin.


## Requirements
zsh 5.3 or newer.


## Install with antigen
```bash
antigen bundle popstas/zsh-command-time
```

## Install with zplug
```bash
zplug "popstas/zsh-command-time"
```


## Install for oh-my-zsh

Download:
```bash
git clone https://github.com/popstas/zsh-command-time.git ~/.oh-my-zsh/custom/plugins/command-time
```
And add `command-time` to `plugins` in `.zshrc`.


## Configuration

You can override defaults in `.zshrc`:
```bash
# Use floating point numbers for time.
typeset -F SECONDS

# If command execution time above min. time, plugins will output time.
ZSH_COMMAND_TIME_MIN_SECONDS=3

# Decimal places of seconds with `typeset -F SECONDS`, 0 to 9.
ZSH_COMMAND_TIME_PRECISION=2

# Message to display, a printf format: %s is the time, %% is a literal %.
# Set to "%s" to show only the time, or to "" to disable the output.
ZSH_COMMAND_TIME_MSG="Execution time: %s"
# Prompt escapes such as %B are not expanded in it, expand them yourself:
# ZSH_COMMAND_TIME_MSG="${(%):-%BExecution time%b}: %s"

# Message color. Default is "default": the terminal's default color.
ZSH_COMMAND_TIME_COLOR="cyan"

# Don’t colorize the output based on the duration. Default colors: green < 1 min, yellow < 3 min, red >= 3 min.
ZSH_COMMAND_TIME_NO_COLOR="1"

# Exclude some commands
ZSH_COMMAND_TIME_EXCLUDE=(vim mcedit)
```

### Customization
You can customize view of the plugin by redefinition of function
`zsh_command_time`.

The helper `zsh_command_time_parts [digits]` splits `$ZSH_COMMAND_TIME` into
`reply=(total_sec days hours min sec)`, rounded once, so that `59.996` becomes
`1 min 0.00 s` and never `60.00 s`. If `SECONDS` is a float, `sec` has `digits`
decimal places (default 2, at most 9). Declare `local -a reply` to keep it out of the global scope.

There is an example of custom definition `zsh_command_time`:
```bash
zsh_command_time() {
    [[ -n $ZSH_COMMAND_TIME ]] || return 0
    local -a reply
    local -i hours min
    local sec color timer_show msg
    zsh_command_time_parts 3
    hours=$(( reply[1] / 3600 )) min=$reply[4] sec=$reply[5]
    if (( hours )); then
        color=red timer_show="$hours h. $min min. $sec s."
    elif (( min >= 3 )); then
        color=red timer_show="$min min. $sec s."
    elif (( min )); then
        color=yellow timer_show="$min min. $sec s."
    else
        color=green timer_show="$sec s."
    fi
    printf -v msg "$ZSH_COMMAND_TIME_MSG" "$timer_show"
    # Escape % so that prompt expansion sees only the colour codes
    print -P "%F{$color}${msg//\%/%%}%f"
}
```

You can see result of this function on the following screenshot:

![screenshot](screen2.jpg)

Variable `$ZSH_COMMAND_TIME` contains execution time in seconds. We calculate
how many minutes and hours it was and print this information to terminal.
* Commands that were executed less than one minute highlights by green color.
* Commands that were executed less than three minutes highlights by yellow color.
* Commands that were executed three minutes or more highlights by red color.

## Usage with [powerlevel9k](https://github.com/bhilburn/powerlevel9k) theme
You should not want to use this plugin with powerlevel9k.
Since powerlevel9k v0.6.0 theme have native segment 
[command_execution_time](https://github.com/bhilburn/powerlevel9k#command_execution_time)
(see [PR](https://github.com/bhilburn/powerlevel9k/pull/402)), so you can just add it to your prompt:
```bash
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status background_jobs vcs command_execution_time time)
```

If you still want to use it with powerlevel9k, add custom element in `.zshrc`:
```bash
POWERLEVEL9K_CUSTOM_COMMAND_TIME="zsh_command_time"
POWERLEVEL9K_CUSTOM_COMMAND_TIME_BACKGROUND="253" # white
POWERLEVEL9K_CUSTOM_COMMAND_TIME_FOREGROUND="000" # black
```

And add element `custom_command_time` to your prompt:
```bash
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status background_jobs vcs custom_command_time time)
```


## Provision with ansible
~~Plugin `command-time` included in ansible role [viasite-ansible/ansible-role-zsh](https://github.com/viasite-ansible/ansible-role-zsh)
with other useful plugins.~~ Plugin excluded from viasite-ansible.zsh, but you can still check role.
