### tomdowjr's .zshrc - macOS Monterey - 12/05/2026


### ZSH Startup files: https://zsh.sourceforge.io/Intro/intro_3.html

## ZSH CheatSheet: https://gist.github.com/ClementNerma/1dd94cb0f1884b9c20d1ba0037bdcde2

## Unicode char ref: https://www.compart.com/en/unicode/


##-----------------------------------------------------------------------------------------
## ~ NOTES
##-----------------------------------------------------------------------------------------
##
## * Algorythmn's ZSH Env for Exploration & Whimsy..... *
##
##     "solid rice script; very cool" - S. Benner
##
##
## Latest vers available @
##     https://github.com/EidolexTheMysterial/AZEEAW
##
##
## To first change shell to zsh:
##    [Termux] apt update && apt upgrade
##    [Termux via F-Droid] termux-change-repo [set appropriate locale]
##    [Termux+] pkg i curl git zsh
##
##    chsh -s zsh
##
## +uses Oh-My-Zsh: https://ohmyz.sh/
##
## +macOS setup uses MacPorts: https://www.macports.org/install.php
##
## +for Termux, it is recommended to use the version from F-Droid; Ggl Play vers is
##  older and has issues with Go binaries, etc.:
##
##     https://f-droid.org/en/
##     https://f-droid.org/en/packages/com.termux/
##
## +errors for plugins 'hitchhiker' and 'chucknorris' can be ignored on Termux start
## +('source' cmd for omz is set to redirect stderr to /dev/null)
##
## +custom funcs and aliases require commands from:
##
##     https://github.com/ibraheemdev/modern-unix
##
##  including: bat, choose, fzf, lsd, procs, ripgrep (just install 'em all! ;~)
##
##
## +see chk_env() func to setup required dependencies (and some kewl stuff+)
##
## +see '### plugins' section for additional setup
##
## +see '### custom vars' for settings that control overrides, etc.
##
## +you may need to edit\comment out parts of '### custom evals' and '### exports' to
##  prevent errors at startup (and/or alter behavior), though all are wrapped in checks
##


###
### tested on:
### - macOS 12.7.6, zsh 5.8.1 + 5.9.2
### - Termux (Ggl Play + F-Droid), zsh 5.9.1 + 5.9.2
###
### checked w/zsh-lint
###

##-----------------------------------------------------------------------------------------
## ~ TODO
##-----------------------------------------------------------------------------------------
##
## - other 'Net svcs: https://github.com/chubin/awesome-console-services
##
## - check for MacPorts
## - add get_cmds() to show custom funcs+
## - add get_colortxt(txt colorname) helper
## - add get_symbol(name) helper : https://www.compart.com/en/unicode/
## - add get_bar(char len color) separator helper
##
## - gem lolcat [moe@busyloop.net = better] vs. port lolcat : can't get gem to work on macOS
##
## - move funcs to new file
## - move aliases to new file
##
## - add func to setup dependencies, detect env [done, chk_env()]
## - update for zsh plugins (-autosuggestions, -syntax-highlighting) [done, upg_plugins()]
##


### zshrc start

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="muse"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{11}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# disable security audits, slightly faster (same as: compinit -C)
# safe for sole-owner machines
#
# fix potential security issues w/ (set proper write-flags):
#       compaudit | xargs chmod g-w,o-w
# ZSH_DISABLE_COMPFIX="true"


### pick up cowsay, cowthink, ls before aliases and plugin overrides
### rg -v = return lines that do not match
ORIG_COWSAY_CMD=$(where cowsay | rg -v "go/bin" | tail -n 1)
ORIG_COWTHINK_CMD=$(where cowthink | rg -v "go/bin" | tail -n 1)
ORIG_LS_CMD=$(where ls | tail -n 1)


### plugins

## https://github.com/ohmyzsh/ohmyzsh/wiki/plugins

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.

## plugins from Termux
# plugins=(aliases chucknorris common-aliases colored-man-pages colorize dnote emoji-clock evalcache fancy-ctrl-z fzf fzf-tab gh git gnu-utils hitchhiker jsontools npm sudo systemadmin web-search zsh-interactive-cd zsh-navigation-tools zsh-autosuggestions zsh-syntax-highlighting)
plugins=(aliases brew chucknorris colored-man-pages colorize common-aliases colored-man-pages dnote emoji-clock evalcache fancy-ctrl-z fnm fzf fzf-tab gh git gnu-utils hitchhiker iterm2 jsontools macos macports npm podman sudo systemadmin vscode web-search zsh-interactive-cd zsh-navigation-tools zsh-autosuggestions zsh-syntax-highlighting)


## to use colorize (ccat, cless):
#
# pip install pygments
# (requires restart on Termux)
#

## zsh-interactive-cd uses fzf
#
# sudo port install fzf | pkg i fzf
#

##
## see chk_env()
##
## use upg_plugins() to keep custom plugins up to date
##


source $ZSH/oh-my-zsh.sh


# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

export EDITOR="nano"
export VISUAL="nano"


# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"


### custom vars

# C-string literal; can be embedded in strings: print "this is${CNL}a test"
CNL=$'\n'
# backspace
CDEL=$'\u08'
# clear screen
CCLR=$'\033c'
# disable cursor
CDCUR='\e[?25l'
# enable cursor
CECUR='\e[?25h'

# zsh param-expansion
# used in log_msg() for time-stamps
CUST_FN_DATEFMT="%D{%m\/%d\/%y @ %I:%M:%S %p}"


# set to 1 to use lsd instead of ls
OVERRIDE_LS=1

# set to 1 to use cowsaylol\cowthinklol instead of cowsay\cowthink
OVERRIDE_COWSAY=1

CUST_FN_COWLOL_RANDIMG_PATH="$HOME/.local/last-cowlol-img.txt"

# set to 1 to override cowsaylol\cowthinklol default to use '-n' to preserve whitespace
# (equivalent to passing --norm)
OVERRIDE_COWSAY_ALWAYS_NORM=0

# COWSAY_BIN=$(which cowsay)

# set to 1 to always do 'omz update' in chk_updates()
CUST_FN_CHK_U_OMZUPD=1


# set to 1 to set here() and fndy() to prefer yazi\fzf_view (macOS)
CUST_FN_FNDY_USESHELL=0


# default location for weather() func (-d flag)
# leave blank for auto-detection
CUST_FN_WEATHER_LOC="Parkland WA 98445"


# set to 1 to show a greeting in welcome()
CUST_FN_WELCOME_GREETING=1
# set to 1 to show a 1-line weather report in welcome()
CUST_FN_WELCOME_WEATHER=1


## welcome() args : -r = set welcome() to use random seed for lolcat
CUST_FN_WELCOME_ARGS=(-r)
## Termux: -c = to clear the terminal 1st
# CUST_FN_WELCOME_ARGS=(-c -r)

# cowthink img(s) for welcome()
# leave blank for default ("three-eyes")
# list imgs w/ print -l $(cowsay -l)
# set to array of images to use random one from set: (dragon-and-cow tux bunny)
# CUST_FN_WELCOME_COWLOL_IMG="vader-koala"
CUST_FN_WELCOME_COWLOL_IMG=(alpaca tux sus dragon vader dragon-and-cow eyes luke-koala vader-koala sus)


# used by gnews funcs (get_gnews(), search_gnews())
#
# get API key for free from:
#     https://gnews.io
#
# create .key file with: print "[key]" >$HOME/.local/gnews.key
#
GNEWS_API_KEY=""

GNEWS_CACHE_DIR="$HOME/.local/gnews"

GNEWS_API_KEYFILE="$HOME/.local/gnews.key"


# if GNEWS_API_KEYFILE exists, set GNEWS_API_KEY to its contents
# $(<file) is faster than: $(cat file)
[[ -s $GNEWS_API_KEYFILE ]] && GNEWS_API_KEY=$(<$GNEWS_API_KEYFILE)


# from: https://emojicombos.com/newspaper-ascii-art
#
CUST_FN_GNEWS_PPR_ART="
⠀⠀⢸⣿⣿⣶⣶⣦⣤⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣤⣴⣶⣶⠿⣿⡇⠀⠀
⠀⠀⢸⣿⣈⣉⠙⠛⠻⠿⣿⣶⣤⡀⠀⠀⢀⣤⣶⠿⠛⠋⠉⠀⠀⠀⢸⡇⠀⠀
⠀⠀⢸⣿⠛⠻⣿⢷⣶⣦⣤⣈⡉⣿⡇⢸⡟⠉⠀⠀⠀⠀⠀⠀⠀⢀⣼⡇⠀⠀
⠀⠀⢸⣿⠿⠶⣿⣤⣴⣿⣏⣉⣙⣿⡇⢸⡇⠀⠀⣀⣀⣤⣴⣶⠿⠿⣿⡇⠀⠀
⠀⠀⢸⣷⣶⣤⣤⣤⣄⣈⣉⠙⠛⣿⡇⢸⣷⠾⠟⠛⢉⣿⣧⣤⣴⣶⣿⡇⠀⠀
⠀⠀⢸⣯⣤⣄⣸⣿⣏⠙⠛⠛⠛⣿⡇⢸⣿⣴⣶⡿⠿⠛⠛⣿⣇⣤⣽⡇⠀⠀
⠀⠀⢸⡏⠉⠛⠛⠛⢿⡿⠿⢿⣶⣿⡇⢸⣿⣉⣤⣤⡶⠾⠛⠛⢉⣉⣽⡇⠀⠀
⠀⠀⢸⡇⠀⠀⠀⠀⢸⡷⠶⢤⣤⣿⡇⢸⣿⣉⣥⣿⣶⣶⠞⠛⠋⠉⢹⡇⠀⠀
⠀⠀⢸⡇⠀⠀⠀⠀⢸⣷⣦⣤⣤⣿⡇⢸⣿⠋⣉⣉⣨⣿⠀⣿⣿⡇⢸⡇⠀⠀
⠀⠀⢸⣇⣀⣀⣀⡀⢸⣧⣄⣉⣉⣿⡇⢸⣿⠛⠋⣉⣹⣿⣀⣉⣉⣠⣼⡇⠀⠀
⠀⠀⠈⠉⠉⠉⠉⠛⠛⠛⠿⠿⢿⣿⡇⢸⣿⡿⠿⠿⠛⠛⠛⠉⠉⠉⠉⠁⠀⠀
"


# from: https://github.com/RagingTiger/dragon
#
# store using HereDocument syntax to properly escape chars
DA_DRAGON=$(<<-'EOF'

                             ___====-_  _-====___
                       _--~~~#####// '  ` \\#####~~~--_
                     -~##########// (    ) \\##########~-_
                   -############//  |\^^/|  \\############-
                 _~############//   (O||O)   \\############~_
                ~#############((     \\//     ))#############~
               -###############\\    (oo)    //###############-
              -#################\\  / `' \  //#################-
             -###################\\/  ()  \//###################-
            _#/|##########/\######(  (())  )######/\##########|\#_
            |/ |#/\#/\#/\/  \#/\##|  \()/  |##/\#/  \/\#/\#/\#| \|
            `  |/  V  V  `   V  )||  |()|  ||(  V   '  V /\  \|  '
               `   `  `      `  / |  |()|  | \  '      '<||>  '
                               (  |  |()|  |  )\        /|/
                              __\ |__|()|__| /__\______/|/
                             (vvv(vvvv)(vvvv)vvv)______|/

EOF
)


# Rememeber, Remember, the 5th of November,
# The Gunpowder Treason and Plot;
# I See No Reason Why the Gunpowder Treason
# Should Ever Be Forgot....
#
# from: https://emojicombos.com/anonymous-(guy-fawkes)-ascii-art
#
#
# lolfy print $DA_ANON
#
#
##
## "Who? Who is but the form following the function of what,
## and what I am is a man in a mask."
##
## - Alan Moore's "V for Vendetta"
##
#
DA_ANON="
⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⣀⣀⣤⣤⣴⣶⣶⣶⣶⣶⣶⣶⣶⣶⣶⣶⣶⣶⣦⣤⣤⣄⣀⡀⠄⠄⠄⠄⠄
⠄⠄⠄⠄⣴⣿⣿⡿⣿⢿⣟⣿⣻⣟⡿⣟⣿⣟⡿⣟⣿⣻⣟⣿⣻⢿⣻⡿⣿⢿⣷⣆⠄⠄⠄
⠄⠄⠄⢘⣿⢯⣷⡿⡿⡿⢿⢿⣷⣯⡿⣽⣞⣷⣻⢯⣷⣻⣾⡿⡿⢿⢿⢿⢯⣟⣞⡮⡀⠄⠄
⠄⠄⠄⢸⢞⠟⠃⣉⢉⠉⠉⠓⠫⢿⣿⣷⢷⣻⣞⣿⣾⡟⠽⠚⠊⠉⠉⠉⠙⠻⣞⢵⠂⠄⠄
⠄⠄⠄⢜⢯⣺⢿⣻⣿⣿⣷⣔⡄⠄⠈⠛⣿⣿⡾⠋⠁⠄⠄⣄⣶⣾⣿⡿⣿⡳⡌⡗⡅⠄⠄
⠄⠄⠄⢽⢱⢳⢹⡪⡞⠮⠯⢯⡻⡬⡐⢨⢿⣿⣿⢀⠐⡥⣻⡻⠯⡳⢳⢹⢜⢜⢜⢎⠆⠄⠄
⠄⠄⠠⣻⢌⠘⠌⡂⠈⠁⠉⠁⠘⠑⢧⣕⣿⣿⣿⢤⡪⠚⠂⠈⠁⠁⠁⠂⡑⠡⡈⢮⠅⠄⠄
⠄⠄⠠⣳⣿⣿⣽⣭⣶⣶⣶⣶⣶⣺⣟⣾⣻⣿⣯⢯⢿⣳⣶⣶⣶⣖⣶⣮⣭⣷⣽⣗⠍⠄⠄
⠄⠄⢀⢻⡿⡿⣟⣿⣻⣽⣟⣿⢯⣟⣞⡷⣿⣿⣯⢿⢽⢯⣿⣻⣟⣿⣻⣟⣿⣻⢿⣿⢀⠄⠄
⠄⠄⠄⡑⡏⠯⡯⡳⡯⣗⢯⢟⡽⣗⣯⣟⣿⣿⣾⣫⢿⣽⠾⡽⣺⢳⡫⡞⡗⡝⢕⠕⠄⠄⠄
⠄⠄⠄⢂⡎⠅⡃⢇⠇⠇⣃⣧⡺⡻⡳⡫⣿⡿⣟⠞⠽⠯⢧⣅⣃⠣⠱⡑⡑⠨⢐⢌⠂⠄⠄
⠄⠄⠄⠐⠼⣦⢀⠄⣶⣿⢿⣿⣧⣄⡌⠂⠢⠩⠂⠑⣁⣅⣾⢿⣟⣷⠦⠄⠄⡤⡇⡪⠄⠄⠄
⠄⠄⠄⠄⠨⢻⣧⡅⡈⠛⠿⠿⠿⠛⠁⠄⢀⡀⠄⠄⠘⠻⠿⠿⠯⠓⠁⢠⣱⡿⢑⠄⠄⠄⠄
⠄⠄⠄⠄⠈⢌⢿⣷⡐⠤⣀⣀⣂⣀⢀⢀⡓⠝⡂⡀⢀⢀⢀⣀⣀⠤⢊⣼⡟⡡⡁⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠈⢢⠚⣿⣄⠈⠉⠛⠛⠟⠿⠿⠟⠿⠻⠻⠛⠛⠉⠄⣠⠾⢑⠰⠈⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⠄⠑⢌⠿⣦⡡⣱⣸⣸⣆⠄⠄⠄⣰⣕⢔⢔⠡⣼⠞⡡⠁⠁⠄⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⠄⠄⠄⠑⢝⢷⣕⡷⣿⡿⠄⠄⠠⣿⣯⣯⡳⡽⡋⠌⠄⠄⠄⠄⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠙⢮⣿⣽⣯⠄⠄⢨⣿⣿⡷⡫⠃⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠘⠙⠝⠂⠄⢘⠋⠃⠁⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄
⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄⠄
"


## Priest of the Great Old Ones...
##
#
# from: https://emojicombos.com/cthulhu-ascii-art
#
# https://www.cnbc.com/2023/06/12/lovecraft-joshi-shoggoth-ai-meme.html
#
DA_CTHULHU="
⠀⠀⠀⠀⠀⠀⠀⣠⡤⠶⡄⠀⠀⠀⠀⠀⠀⠀⢠⠶⣦⣀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⢀⣴⣿⡟⠀⠈⣀⣾⣝⣯⣿⣛⣷⣦⡀⠀⠈⢿⣿⣦⡀⠀⠀⠀⠀
⠀⠀⠀⣴⣿⣿⣿⡇⠀⢼⣿⣽⣿⢻⣿⣻⣿⣟⣷⡄⠀⢸⣿⣿⣾⣄⠀⠀⠀
⠀⠀⣞⣿⣿⣿⣿⣷⣤⣸⣟⣿⣿⣻⣯⣿⣿⣿⣿⣀⣴⣿⣿⣿⣿⣯⣆⠀⠀
⠀⡼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣜⡆⠀
⢠⣟⣯⣿⣿⣿⣷⢿⣫⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣬⣟⠿⣿⣿⣿⣿⡷⣾⠀
⢸⣯⣿⣿⡏⠙⡇⣾⣟⣿⡿⢿⣿⣿⣿⣿⣿⢿⣟⡿⣿⠀⡟⠉⢹⣿⣿⢿⡄
⢸⣯⡿⢿⠀⠀⠱⢈⣿⢿⣿⡿⣏⣿⣿⣿⣿⣿⣿⣿⣿⣀⠃⠀⢸⡿⣿⣿⡇
⢸⣿⣇⠈⢃⣴⠟⠛⢉⣸⣇⣹⣿⣿⠚⡿⣿⣉⣿⠃⠈⠙⢻⡄⠎⠀⣿⡷⠃
⠈⡇⣿⠀⠀⠻⣤⠠⣿⠉⢻⡟⢷⣝⣷⠉⣿⢿⡻⣃⢀⢤⢀⡏⠀⢠⡏⡼⠀
⠀⠘⠘⡅⠀⣔⠚⢀⣉⣻⡾⢡⡾⣻⣧⡾⢃⣈⣳⢧⡘⠤⠞⠁⠀⡼⠁⠀⠀
⠀⠀⠀⠸⡀⠀⢠⡎⣝⠉⢰⠾⠿⢯⡘⢧⡧⠄⠀⡄⢻⠀⠀⠀⢰⠁⠀⠀⠀
⠀⠀⠀⠀⠁⠀⠈⢧⣈⠀⠘⢦⠀⣀⠇⣼⠃⠰⣄⣡⠞⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠸⢤⠼⠁⠀⠀⠳⣤⡼⠀⠀⠀⠀⠀⠀
"

# Tenta-Skull....
DA_CTHULHU2="
⠀⠀⠀⠀⠀⠀⣀⡀⠀⠀⣀⣤⣶⣾⣿⣿⣷⣶⣤⣀⠀⠀⣀⣀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠜⠉⣿⡆⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧⢰⣿⠉⠃⠀⠀⠀⠀⠀
⠀⢀⣤⣴⣦⣄⣴⠟⣸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡎⢻⣦⣠⣴⣦⣄⠀⠀
⠀⡞⠁⣠⣾⢿⣧⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⣽⡿⣷⣄⠈⢷⠀
⠀⣠⣾⠟⠁⢸⣿⠀⠘⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠁⠀⣿⡇⠈⠻⣷⣄⠀
⣰⡿⠁⠀⢀⣾⣏⣾⣄⣰⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣇⣰⣷⣹⣷⠀⠀⠈⢿⣆
⣿⡇⠀⢠⣾⠏⢸⣿⣿⣿⣿⠋⢻⣿⣿⣿⣿⡟⠙⣿⣿⣿⣿⡇⠹⣷⡀⠀⢸⣿
⠹⣿⣴⡿⠋⠀⠈⠛⠉⣹⣿⣦⣄⡹⣿⣿⣋⣠⣶⣿⣏⠉⠛⠁⠀⠙⢿⣦⣿⠏
⠀⣸⣿⠿⠿⣿⣾⣿⡿⠿⣿⣿⣿⣿⡆⢰⣿⣿⣿⣿⠿⢿⣿⣶⣿⠿⠿⣻⣇⠀
⠀⣿⡇⢀⣴⣶⣤⣀⣴⣿⠿⣻⡿⣿⣧⣾⣿⢿⣟⠿⣿⣦⣀⣤⣶⣦⠀⢸⣿⠀
⠀⢿⣧⠈⠃⢀⣵⣿⡋⠁⢀⣿⡷⣿⡇⢻⣿⣿⣿⡀⠈⢛⣿⣮⡀⠘⠀⣼⡟⠀
⠀⠈⠻⣷⣤⣟⣋⣿⣧⣴⡿⠋⠀⣿⡇⢸⣿⠀⠙⢿⣦⣼⣿⣙⣻⣤⣾⠟⠁⠀
⠀⠀⠀⠈⢽⣿⠛⢻⣏⢉⣤⣶⣶⣿⠁⠈⣿⣶⣶⣤⡉⣽⡟⠛⣿⡏⠁⠀⠀⠀
⠀⠀⠀⠀⠈⠿⣷⣾⣾⣟⣉⣠⣿⢿⡇⢸⠿⣿⣄⣙⣻⣷⣷⣾⠿⠁⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠙⠻⠿⠛⢁⡼⠃⠘⢦⡈⠛⠿⠟⠃⠀⠀⠀⠀⠀⠀⠀⠀
"


# from: https://emojicombos.com/christmas-ascii-art
#
DA_XDAYS="
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡴⠟⣹⡲⣍⡉⠻⣍⠹⣗⢶⣤⣀⣀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢘⡷⠼⣇⣠⡼⠉⢷⡈⢳⡈⣧⠙⣦⢹⠘⡟⢶⠛⠛⠳⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⡶⠛⠉⠀⢴⠀⠙⣦⠼⠋⢳⡀⡇⢈⣄⡾⠋⠉⠉⣿⡀⠀⢀⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣯⠀⠀⠀⠀⠈⠀⢠⠈⢷⠒⠋⡷⠟⢉⢉⣤⠀⠀⠀⠈⠙⠛⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠛⠒⠒⠒⠶⢾⡏⢰⣿⣷⣿⠁⡴⠋⢉⣈⣳⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⡀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⣠⣶⣦⣴⡇⠻⢴⣞⣟⣸⣃⡴⠋⠉⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢴⠋⣷⣴⢦⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⢿⣉⠉⠘⢷⣾⣇⠀⠈⠁⡼⠿⣻⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⣛⣳⣽⣡⡿⣲⡄
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⣯⣤⣄⠠⡶⠛⠙⠓⠒⠺⣟⣯⣿⠇⠀⣄⢰⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠁⠀⣻⣝⣿⣿⣷
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⠷⠇⠀⠀⠀⠀⣸⣿⣽⠟⠀⠀⡿⢸⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⢿⣿⣍⣹⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡼⢳⡀⠀⠀⠀⠀⠀⠀⠀⠀⠙⠉⠀⢀⣤⠼⠁⠚⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⣦⣌⣿⡁⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⠃⠈⣧⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⡴⠚⣦⣠⣤⣀⣠⠴⣾⡲⢾⣏⠛⠻⡇⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡟⠀⠀⠸⣆⠀⠀⠀⠀⠀⠀⠀⠀⣀⣤⠶⠶⠶⠶⢤⣄⣸⣏⠀⣠⢻⣄⠀⠈⢿⣇⠸⣧⠈⠻⣷⡀⣇⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡾⠀⠀⠀⣴⠛⠉⢻⡄⠀⢀⣀⣠⡾⠋⠀⠀⠀⠀⠀⠀⠀⠉⠙⢻⠁⢀⣽⢷⡀⠘⣿⡀⢿⣧⠀⠻⣷⣜⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⢀⣤⡴⠟⠀⣀⡀⠀⢻⣄⣠⣾⡁⢰⣟⣭⣿⠁⠀⠀⠀⠀⠀⠀⠀⠀⢰⠀⠈⠷⡏⠀⣨⣇⠀⢿⡇⠸⣿⡄⠀⠻⣿⡇⠀
⠀⠀⠀⠀⠀⢀⣠⣼⣏⡀⠀⠀⡟⠁⢹⡆⠀⠀⠀⠀⣉⣿⡛⠛⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⠃⠀⠀⣷⠛⠁⢿⡄⠘⣿⡄⠹⣿⣰⠶⠋⠀⠀
⠀⠀⠀⠀⠀⢾⡀⠀⣹⣿⠄⠀⠓⠒⠚⠁⠀⠀⠀⢸⣿⣃⣹⠀⠙⢷⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢘⡷⠚⣹⠁⠀⡿⡇⠀⠹⣿⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠈⠉⣉⣩⠟⠀⠀⠀⠀⢠⡞⠉⠉⢶⠀⠻⣏⠉⠀⠀⠈⠛⠷⣦⡀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡧⠶⠹⢦⡀⢿⡇⢀⣀⡿⠀⠀⠀⠀
⠀⠀⠀⠀⠀⢰⣛⠉⠀⢀⣤⢤⣀⠀⠸⣧⣀⣀⡼⠀⠀⠈⠻⣆⣠⠀⠀⠀⠈⠛⠳⣦⡀⠀⠀⠀⠀⠀⠸⣇⢀⣠⠚⡷⡾⠟⠋⠉⠁⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢀⡇⢠⡏⠀⠀⣻⠀⠀⠀⠉⠁⠀⠀⠀⠀⣼⠁⠈⣧⠀⠀⠀⠀⠀⠀⠙⠳⡄⠀⠀⣀⡤⢼⣇⣠⡴⠟⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⣀⣤⠶⠟⠀⠀⠻⠶⠶⠋⢠⠖⠒⢦⠀⠀⠀⠀⠀⠹⣶⡶⢋⣶⡗⢶⣶⣀⣀⣀⣺⠟⠲⢶⣷⣀⠀⠉⠀⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⢀⣠⠞⠉⢠⠞⠛⠛⣆⠀⠀⠀⠀⠹⢦⣤⠞⠀⣠⠖⠒⡆⠀⠈⣽⣿⣤⣤⠀⠀⠀⣠⡞⠁⠀⠀⠈⠉⠉⠙⠛⠛⠿⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀
⠸⡅⠀⠀⠸⣄⣀⣠⡟⠀⠀⣀⡤⢤⡀⠀⠀⠀⢿⣄⣀⡇⠀⢸⡁⠀⢸⡧⠾⠛⢻⠏⠀⠀⠀⠀⠸⢶⣶⠶⣆⣰⠶⠟⠋⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠛⠶⠦⣄⠀⠉⠁⠀⠀⢰⡏⠀⠀⣹⠀⠀⠀⠀⠈⠁⠀⠀⠈⠛⠒⢻⣅⡀⠀⣿⠀⠀⠀⠀⠀⠀⠘⣿⣷⣽⣛⣽⣗⣀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⡴⠒⠛⠀⠀⠀⠀⠀⠈⠛⠒⠚⠋⠀⠀⠀⢀⣤⠖⢦⡀⠀⠀⣀⣀⣈⣹⠇⢻⣆⠀⠀⠀⠀⠀⠀⠀⢸⠿⠥⢾⠁⠉⢷⡀⠀⠀⠀⠀⠀⠀
⠀⠈⠉⠳⠶⢦⣀⣀⣠⠤⠤⠤⣄⣀⣴⣤⡤⣤⣼⣅⠀⢀⡷⠶⠚⠉⠀⠉⠁⠀⠀⠙⠷⣦⡀⠀⠀⢀⣀⣤⣄⣀⣀⠀⠀⠈⢷⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠉⠉⠀⠀⠀⠀⠀⣿⣿⣿⡇⠀⠀⠙⠛⠛⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡇⠀⠀⣯⠁⠀⠀⠀⢻⡄⠀⠤⠾⣇⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣤⠴⢶⣯⣭⣭⡿⠶⠦⣤⣄⠀⠀⠀⠀⠀⠀⢀⣠⡴⠶⠖⠒⠚⠛⠀⠀⠙⠓⢦⣄⠀⠀⠙⢦⣘⣛⡿⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠸⣏⣁⣀⣀⣀⣀⣀⣀⣀⣀⣀⡽⠀⠀⠀⠀⠀⠀⢸⡃⠀⡞⠀⢀⡆⠀⠀⠀⠀⠀⠀⠘⣇⠀⠀⠀⠉⠉⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠉⠉⠉⠉⠉⠉⠉⠀⠀⠀⠀⠀⠀⠀⠀⠈⠛⠛⠓⠒⠚⠒⠒⠒⠒⠒⠒⠚⠛⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
"


### autoloads

## Load standard colors
#autoload -Uz colors && colors

## enable exception handling
#autoload throw catch

# will be used later to keep .zcompdump cache for 24hrs [not setup currently]
#autoload -Uz compinit

# Use zsh's run-help, which will display information for zsh builtins.
# (will run 'man $1' if not a zsh built-in)
autoload run-help

# enable regexp-replace cmd
# (-U = alias expansion is suppressed when the function is loaded)
# (-z = ensures loading using zsh style)
autoload -Uz regexp-replace


### custom functions

CUST_FN_NONEVAL='_none_'
CUST_FN_NAVAL='NA'

CUST_FN_MSG_RSTRT='You may need to restart the env for changes to take effect (run: resrc -or- reset_env)'

CUST_FN_ERR1=255
CUST_FN_ERR1_MSG='App name/partial/"rx" required'


# settings for log_msg()
#
# see: get_logmsg_vars(), set\unset_logmsg_file(), set\unset_logmsg_stripansi()
#
CUST_FN_LOGMSG_FILEOUT=""
CUST_FN_LOGMSG_STRIPANSI=0


# RegEx: not alpha-num
RX_NOT_ALPHA_NUM="[^a-zA-Z0-9]"

# RegEx: not alpha-num or _ or -
RX_NOT_ALPHA_NUM_UH="[^a-zA-Z0-9_-]"


# sequence to end %K{..}%F{..} block
CHAR_BLK_END_BGFG="%f%k"


# check if shell var is defined
#
# see "Update: With Functions" in:
#   https://unhexium.net/zsh/how-to-check-variables-in-zsh/
#
#
# example to check for $TERMUX_VERSION:
#
# if defined TERMUX_VERSION; then print "Termux detected"; fi
#
function defined {
    [[ -n "${(tP)1}" ]]
}

# return if given plugin exists
function plugin_exists {
    omz plugin info $1 &>/dev/null
    return $?
}


function omzplug_info {
    function get_hlp {
        print -r '
# output info about an omz plugin, displayed via: batnp -l md (markdown)
# will also display related funcs, if found
#
# pass "-h", "--help" to show this text
# pass "-d", "--dark" as 2nd arg to use DarkNeon theme (vs. Monokai Extended default)
# pass "-g", "--gruv" as 2nd arg to use gruvbox-dark theme (vs. Monokai Extended default)
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local plg zsh_pfx plg_path exec cust_fl

    plg=$1
    cust_fl=0

    plug_path=plugins/${plg}/${plg}.plugin.zsh

    if [[ -s $ZSH_CUSTOM/$plug_path ]]; then
        zsh_pfx=$ZSH_CUSTOM
        cust_fl=1
    else
        zsh_pfx=$ZSH
    fi

    plug_path="$zsh_pfx/$plug_path"

    # set syntax-hl lang to "markdown"
    exec=(batnp -l md)

    if has_flag "$2" 'd' "dark"; then
        exec+=(--theme "DarkNeon")
    fi

    if has_flag "$2" 'g' "gruv"; then
        exec+=(--theme "gruvbox-dark")
    fi

    # dbg_msg $exec

    print ""

    omz plugin info $plg | $exec

    if [[ -s $plug_path ]]; then
        if (( cust_fl == 1 )); then
            log_msg -i --no-ed-lf "[custom plugin]"
        fi

        log_msg -p -i "related functions (from: $plug_path):"

        print -n -P "%F{34}%B"
        print -n -l ${(ok)functions_source[(Re)$plug_path]} | sd "$" "()"
        print -P "%b%f\n"
    fi
}


# trim whitespace at start of given string
#
# note: doesn't work when trailing space(s) is present, due to greedy op
#
# example:
#
# print "start: $(trim_start '  \n \r  test')"
#
function trim_start {
    print "${1##*( )}"
}

# trim whitespace from string using regex (default: all surrounding)
#
# pass "-s", "--start" as extra arg to only trim from the start of arg
# pass "-e", "--end" as extra arg to only trim from the end of arg
# pass "--space" as extra arg to use regex-replace w/POSIX [[:space:]] char-class
#
#
# example:
#
# print "[$(trim_str ' \r \t \n   this is a test  \r \t   ' --end)]"
#
function trim_str {
    local str otr_args

    str="$1"

    shift

    otr_args="$*"

    # trim trailing whitespace
    if ! has_flag "$otr_args" 's' "start"; then
        if has_flag "$otr_args" '' "space"; then
            regexp-replace str "[[:space:]]+$" ""
        else
            # -A = treat whole string as one line
            str=$(print "$str" | sd -A '\s+$' '')
        fi
    fi

    # trim leading whitespace
    if ! has_flag "$otr_args" 'e' "end"; then
        if has_flag "$otr_args" '' "space"; then
            regexp-replace str "^[[:space:]]+" ""
        else
            str=$(print "$str" | sd -A '^\s+' '')
        fi
    fi

    print "$str"
}

# trim all whitespace around string
#
function trim_all {
    local str; str="$1"

    # -A = treat whole string as one line
    str=$(print -r -- "$str" | sd -A '^\s+|\s+$' '') &>/dev/null

    print -r -- "$str"
}


# check if 1st arg exists as a binary, func, or alias
#
# pass 2nd arg to also check for type: alias, builtin, command, function
#
#
# examples:
#
# if exec_exists sneakers; then print 'My voice is my PassWord...' | nms; fi
#
# if exec_exists here alias; then echo "Yes"; fi
#
function exec_exists {
    # -w = only return type
    local has_exec; has_exec=(whence -w)

    if [[ -n $2 ]]; then
        if [[ $($has_exec $1) =~ $2 ]]; then
            return 0
        fi

        return 1
    else
        $has_exec $1 &>/dev/null
        return $?
    fi
}

# check if 1st arg exists in the built-in $commands array
# faster than exec_exists, but doesn't find aliases or funcs
#
# example:
#
# if cmd_exists bat; then print '<~~!! Bat Country !!~~>'; fi
#
#
function cmd_exists {
    return $(( 1 - ${+commands[$1]} ))
}


function show_custom_cmds {
    function get_hlp {
        print -r '
# shows names of custom functions in this file (~/.zshrc)
#
# pass "-h", "--help" as 1st arg to show this text
# pass "-a", "--all" to show all custom funcs, including from plugins, etc.
# pass "-l", "--list" to show one cmd per-line
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local cmds_ttl prnt_args xcl_lst cmd_lst

    cmds_ttl="Algy's Custom Funcs:"

    prnt_args=()

    xcl_lst=(
        matrix
        mcfly-history-widget
        mcfly_exit_logger
        mcfly_prompt_command
        restore_stderr
        run_with_word_wrap
        suppres_stderr
        y
        z
        zi
    )


    if has_flag "$*" 'l' "list"; then
        prnt_args=(-l)
    fi

    # (o) = alpha-sort; (k) = expand keys from assoc-array
    cmd_lst=( ${(ok)functions_source[(Re)$HOME/.zshrc]} )

    if ! has_flag "$*" 'a' "all"; then
        # filter cmds starting with _
        # rg -o = show only matches
        cmd_lst=( $( print -l $cmd_lst | rg -o "^[^_]+.*" ) )

        # rmv xcl_lst exclusions
        for itm in $xcl_lst; do
            cmd_lst=( ${(@)cmd_lst:#$itm} )
        done
    else
        cmds_ttl="All Custom Funcs:"
    fi

    log_msg -i $cmds_ttl

    print -n -P "%F{34}%B"
    print $prnt_args $cmd_lst | sd "( |$)" "() " | fold -s -w $(( COLUMNS - 8 ))
    print -P "%b%f"
}


function show_help {
    local fn msg

    # get the callers name
    fn="${funcstack[-1]}"

    # get help-text from caller's inner-func
    msg="$(get_hlp)"
    # convert # at the start of each line to ' | '
    msg="$(trim_all $msg | sd '^#' ' | ')"

    print -P "\n%F{46}$fn%F{154}() %F{44}help:%F{79}\n_\n |"

    print -r -n $msg

    print -P "\n_|%f\n"
}


function what {
    function get_hlp {
        print -r '
# presents various info about the given arg
#
# pass "-h", "--help" as 1st arg to show this text
# pass "-f", "--full" [funcs] as additional arg to show full function listing
# pass "-d", "--dark" [funcs] as 2nd arg to use DarkNeon theme for functions
# pass "-d", "--ext" [funcs] as 2nd arg to use Monokai Extended theme for functions
# pass "-g", "--group" [aliases] as additional arg to show other aliases in same group
# pass "-w", "--wis" as additional arg to show "whereis" info for arg
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local exec typ bat_args info_exec bat_thm
    local full_fl grp_fl wis_fl

    exec="$1"
    typ=$(whence -w "$exec" | choose 1) 2>/dev/null

    bat_thm="gruvbox-dark"
    bat_args=(-l bash --theme)

    # flags

    full_fl=0
    grp_fl=0
    wis_fl=0


    info_exec=(where "\"$exec\"")

    shift

    if has_flag "$*" 'f' "full"; then
        full_fl=1
    fi

    if has_flag "$*" 'd' "dark"; then
        bat_thm="DarkNeon"
    fi

    if has_flag "$*" 'e' "ext"; then
        bat_thm="Monokai Extended"
    fi

    if has_flag "$*" 'g' "group"; then
        grp_fl=1
    fi

    if has_flag "$*" 'w' "wis"; then
        wis_fl=1
    fi


    if [[ $typ == "global" ]]; then
        typ="global alias"
    fi

    log_msg -i "info for:%f%k %F{121}%B${exec}%b%f {%K{22}%F{226}${typ}%f%k}"

    if (( full_fl == 0 )); then
        if cmd_exists $exec; then
            log_msg --no-st-lf --no-ed-lf -- "%F{172}passes cmd_exists()%f"
        fi

        if exec_exists $exec; then
            log_msg --no-st-lf --no-ed-lf -- "%F{172}passes exec_exists()%f"
        fi
    fi


    if [[ $typ == "function" ]]; then
        bat_args+=($bat_thm)
        info_exec=(whence -f $exec)

        if (( full_fl == 0 )); then
            print ""
        fi

        whence -v $exec
        print ""

        if (( full_fl == 0 )); then
            $info_exec | bat $bat_args -n -r :5
            print "\n     ... (add '-f' for full view)\n"
        else
            $info_exec | batnp $bat_args
            print ""

            return
        fi
    else
        log_msg -i "$info_exec"
        ${info_exec//\"/}

        if (( wis_fl == 1 )); then
            info_exec=(whereis "\"$exec\"")

            log_msg -i "$info_exec"
            print -l $(${info_exec//\"/})
        fi
    fi

    log_msg -i "related aliases (als \"$exec\"):"

    als $exec

    if (( grp_fl == 1 )); then
        local grp=$(als $exec | head -n 1 | ansifilter | sd "\[|\]" "")

        log_msg -i "related aliases (als -g \"$grp\"):"

        als -g $grp
    fi

    print ""
}


function cpy_alias {
    function get_hlp {
        print -r '
# copy val of alias in 1st arg to alias in 2nd arg
# will create new alias or edit existing one
#
#
# examples:
#
# cpy_alias cowthink cwt
#
# (to copy global aliases)
# cpy_alias 'G' GG
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local al_cur; al_cur=$1

    # is it in global or normal aliases lists?
    if (( ${+galiases[$al_cur]} || ${+aliases[$al_cur]} )); then
        local al_new al_cur_val alias_args remap_extxt

        al_new=$2

        al_cur_val=$(whence "$al_cur")

        alias_args=()

        # -g = global alias, can expand anywhere, not just at start of line
        if (( ${+galiases[$al_cur]} )); then
            alias_args=(-g)
        fi

        remap_extxt="alias $alias_args $al_new=\"${al_cur_val}\""

        #print -r -u2 "(al_cur_val: $al_cur_val)"
        #print -r -u2 "(remap_extxt: $remap_extxt)"

        # eval needed due to quoting, etc.
        eval $remap_extxt
    else
        err_msg "$al_cur: not an alias"
    fi
}

# same as cpy_alias, but removes alias in 1st arg at the end
#
function remap_alias {
    cpy_alias "$1" "$2"

    # if copy was successful, rmv old alias
    if (( $? == 0 )); then
        unalias "$1"
    fi
}


# seed $RANDOM with date in secs + nanosecs since epoch
#
# from: https://www.bashsupport.com/zsh/variables/random/
#
function seed_rand {
    if defined SKIPPED_SEED_RAND_SLEEP; then
        sleep .035
    else
        SKIPPED_SEED_RAND_SLEEP=1
    fi

    # SEED $RANDOM with "seconds since epoch" followed by "nanoseconds" to enforce different values
    # if N isn't expanded, replace with "0000"
    RANDOM=${$(date "+%s%N")/N/0000}
}


# repeat a character (1st arg) for 2nd arg times
#
# example:
#
# repeat_char '-' 20
function repeat_char {
    print -r -- "${(pl:$2::$1:)}"
}


# prompt user with msg (1st arg or "Continue?") and wait for y/n input
#
# example:
#
# if ask_yesno; then print "[ yes ]"; else print "[ no ]"; fi
#
function ask_yesno {
    local ask_msg ret_code

    ask_msg="${1:-Continue?}"

    # read -q : any key other than 'y' is 'n'
    read -q "choice?] $ask_msg [y/n]"
    ret_code=$?

    print ""

    return $ret_code
}


# use bat to display full file, w/o pagination (-P)
#
# pass "--txt" as 1st arg to add: --strip-ansi=always
#
function batnp {
    local xtra_args; xtra_args=()

    if has_flag "$1" '' "txt"; then
        xtra_args+=('--strip-ansi=always')
        shift
    fi

    bat -P $xtra_args "$@"
}


# use 1st arg as figlet font
#
function figfont {
    local fnt; fnt="$1"

    shift

    figlet -f "$HOME/.local/config/figlet/$fnt" "$@"
}

# needs Shadow.flf (https://rdkang.com/posts/figlet-font/)
# see chk_env(), will curl file
#
#
# example:
#
# figlets -w 10 "this_is_a_test"
#
#
function figlets {
    figfont "Shadow" "$@"
}


# show current time (HH:MM:SS) via figlets (shadow-font)
# can run in a seperate win, etc.
#
# pass "-n", "--norm" to use normal Figlet font
# pass "-l", "--lol" to use lolcat
#
function figclock {
    local fig_exec lol_fl st_str

    fig_exec=(figlets)
    lol_fl=0

    if has_flag "$*" 'l' "lol"; then
        lol_fl=1
    fi

    if has_flag "$*" 'n' "norm"; then
        fig_exec=(figlet)
    fi


    st_str="${CCLR}${CDCUR}${CNL}%B"

    while :; do
        dt_str=$(print -P "%D\{%H:%M:%S\}")

        if (( lol_fl == 0 )); then
            print -P "%K{20}${st_str}%F{154}"
            $fig_exec -- "- $dt_str -"
        else
            print -P $st_str
            $fig_exec -- "- $dt_str -" | lolcat
            print ${CDCUR}
        fi

        sleep 1
    done
}

# countdown from given val and speak "count down complete" at end
#
# pass "-d", "--down" to count down from next arg (seconds)
# pass "-s", "--say" to say each second
# pass "-m", "--msg" to say the next arg at end instead of default
# pass "-n", "--norm" to use normal Figlet font
# pass "-l", "--lol" to use lolcat
#
function figtimer {
    local fig_exec st_str hrs mins secs sp_exec sl_time end_ph
    local lol_fl cdwn_fl say_fl

    fig_exec=(figlets)
    sp_exec=(espeak)

    hrs=0
    mins=0
    secs=0

    end_ph="count down complete"

    # default to 1 sec delay
    sl_time=1

    # flags

    lol_fl=0
    cdwn_fl=0
    say_fl=0

    if [[ $(uname) == "Darwin" ]]; then
        sp_exec=(Say)
    elif (( ${HOST_SPEECH_ENABLED:-0} == 1 )) && cmd_exists host-say; then
        # Python bridge created by Warp for podman use
        sp_exec=(host-say)
    fi

    # walk through args
    while (( $# != 0 )); do
        if has_flag "$1" 'd' "down"; then
            cdwn_fl=1

            shift

            secs=$1
        elif has_flag "$1" 'l' "lol"; then
            lol_fl=1
        elif has_flag "$1" 'm' "msg"; then
            shift

            end_ph="$1"
        elif has_flag "$1" 'n' "norm"; then
            fig_exec=(figlet)
        elif has_flag "$1" 's' "say"; then
            say_fl=1

            # for short countdowns; assume speech takes about 1/2 a sec
            sl_time=.45
        fi

        shift
    done

    st_str="${CCLR}${CDCUR}${CNL}%B"

    while (( secs >= 0 )); do
        dt_str=$(print -P "$secs")

        if (( lol_fl == 0 )); then
            print -P "%K{20}${st_str}%F{154}"
            $fig_exec -- "[ $dt_str ]"
        else
            print -P $st_str
            $fig_exec -- "[ $dt_str ]" | lolcat
            print ${CDCUR}
        fi

        if (( say_fl == 1 )); then
            $sp_exec $secs
        fi

        if (( secs > 0 )); then
            sleep $sl_time
        fi

        (( secs-- ))
    done

    $sp_exec $end_ph

    print ${CECUR}
}


# curl 1st arg, piped to chafa with all other args
#
# example:
#
# curl2chafa "https://www.slashgear.com/img/gallery/6-tech-brands-owned-by-best-buy/l-intro-1792394046.jpg" --scale .2
#
function curl2chafa {
    local url; url="$1"

    shift

    print ""
    curl -sL "$url" | chafa "$@"
    print ""
}


# pass uname as 1st arg (optional)
function get_hostinfo {
    local uname env_pgm

    uname=${1:-$(uname)}

    # env title
    env_pgm="${TERM_PROGRAM:-~TTY~}"

    if defined TERMUX_VERSION; then
        env_pgm="$uname (Android)"
    fi

    print "$SHORT_HOST - $env_pgm (${COLUMNS}x${LINES})"
}

# formats date to mm/dd/yy hh:mm am\pm
function fmt_date {
    # date -d "2023-01-01 18:00:00" +"%d/%m/%Y %I:%M %p"
    date -d "$1" +"%m/%d/%Y %I:%M %p"
}


function lolfy {
    function get_hlp {
        print -r '
# execute args, piped to lolcat
#
# pass "-e", "--eval" as additional arg to use eval
# pass "-s", "--seed" as additional arg to set lol_seed to be next arg
#
#
# example:
#
# lolfy duf
#
# lolfy ls -a -l
#
# lolfy omzplug_info jsontools
#
# (to use an alias:)
# lolfy -e luna
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local exec args lol_seed eval_fl

    exec=(print -r)
    args=()

    lol_seed=$RANDOM

    eval_fl=0

    # walk through args
    while (( $# != 0 )); do
        if has_flag "$1" 'e' "eval"; then
            eval_fl=1

            exec=(eval)
        elif has_flag "$1" 's' "seed"; then
            shift

            lol_seed=$1
        else
            args+=($1)
        fi

        shift
    done

    if (( eval_fl == 0 )); then
        # execute args and store output
        args=$($args)
    fi

    $exec $args | lolcat --seed $lol_seed

    print ""
}


# returns arg surrounded by start/end + word-boundary detection for RegEx
#
function xact_match {
    print -r "(^|$RX_NOT_ALPHA_NUM_UH)$1($|$RX_NOT_ALPHA_NUM_UH)"
}


# check if "[1st arg]" contains "-[2nd arg]" or "--[3rd arg]" (short+long forms)
#
#
# examples, see tst_flag() below
#
function has_flag {
    # if 1st arg doesn't start with "-", return false
    if [[ ${1:0:1} != '-' ]]; then
        return $CUST_FN_ERR1
    fi

    # handle arg passed as e.g. ' ';  set to unlikely string if empty (short: -NA-, long: --NA--)
    # group short and long with "|" RegEx 'or'
    local flag_chk; flag_chk="-${$(trim_all $2):-$CUST_FN_NAVAL-}|--${$(trim_all $3):-$CUST_FN_NAVAL--}"

    # print -r -u2 "\n[ 1st arg: {$1} -- flag_chk: {$flag_chk} ]\n"

    # ensure partials do not match (surround flag_chk with xact_match sets)
    if [[ "$1" =~ $(xact_match "($flag_chk)") ]]; then
        return 0
    fi

    return $CUST_FN_ERR1
}


# check if "-t" or "--test" was passed
function tst_flag {
    local all_args; all_args="$*"

    # is it in all args
    if has_flag "$all_args" 't' "test"; then
        print "[found '-t'/'--test' in arg-list]"
    fi

    # is it the 2nd arg
    if has_flag "$2" 't' "test"; then
        print "[found '-t'/'--test' as 2nd arg]"
    fi

    # is it in all args (w/o long form)
    if has_flag "$all_args" 't'; then
        print "[found '-t' in arg-list (w/o long form)]"
    fi

    # is it in all args (w/o short form)
    if has_flag "$all_args" '' "test"; then
        print "[found '--test' in arg-list (w/o short form)]"
    fi

    # partial-match test : is '--te' in arg-list
    if has_flag "$all_args" '' "te"; then
        print "[found '--te' in arg-list]"
    else
        print "['--te' not found in arg-list]"
    fi
}


function log_msg {
    function get_hlp {
        print -r '
# output 1st arg to stdout w/wrapper ( "[ passed string ]" )
#
# pass "-h", "--help" as 1st arg to show this text
# pass "-e", "--err" as arg to prepend a red 'x' mark (mutually exclusive w/-i, -w)
# pass "-i", "--info" as arg to prepend a white info mark (mutually exclusive w/-e, -w)
# pass "-w", "--warn" as arg to prepend a yellow warn mark (mutually exclusive w/-e, -i)
# pass "-s", "--ok" as arg to prepend a green "success" checkmark
# pass "-p", "--pp-lf" as arg to prepend an additional linefeed at the start
# pass "-a", "--ap-lf" as arg to append an additional linefeed at the end
# pass "-n", "--no-wrp" as arg to remove wrapping-brackets
# pass "-t", "--tstamp" as arg to prepend timestamps
# pass "--sterr" to use: print -u2 [stderr]
# pass "--no-ed-lf" as arg to remove ending newline (mutually exclusive w/-a)
# pass "--no-st-lf" as arg to remove starting newline (mutually exclusive w/-p)
#
# pass "--" to end arg-processing and assume rest is part of msg
#
#
# -to tee to file, see: set_logmsg_file(), unset_logmsg_file()
# -note: tee`ing will disable --sterr
#
# also see: get_logmsg_vars(), set_logmsg_stripansi(), unset_logmsg_stripansi()
#
#
# examples:
#
# log_msg "test output" -a -p -s
#
# log_msg --no-st-lf --no-ed-lf -- "-- this has problematic hyphens -e"
#
'
#
# TODO
#
# - add option to remove color, use ansifilter
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local msg start end start_pad end_pad pr_exec xtra_args tee_exec
    local wrap_fl time_fl

    msg=""

    start=""
    end=""

    start_pad="\n"
    end_pad="\n"

    pr_exec=(print -P)
    xtra_args=()

    # flags

    wrap_fl=1
    time_fl=0

    # walk through args
    while (( $# != 0 )); do
        if [[ "$1" == "--" ]]; then
            shift

            # append everything after this flag to msg
            msg="$msg${msg:+ }$*"

            break

        elif has_flag "$1" 'e' "err"; then
            # add a bold red UTF-16 X-mark in front
            start="%F{196}%B\u2718%b%f %K{88}%F{226}%B"
            end="%b$CHAR_BLK_END_BGFG"

        elif has_flag "$1" 'i' "info"; then
            # add a bold UTF-16 'flower punctuation' mark in front
            start="%F{157}%B\u2055%b%f %K{19}%F{154}"
            end=$CHAR_BLK_END_BGFG

        elif has_flag "$1" 'w' "warn"; then
            # add a bold yellow UTF-16 Warn mark in front
            start="%F{11}%B\u26A0%b%f %K{240}%F{228}"
            end=$CHAR_BLK_END_BGFG

        elif has_flag "$1" 's' "ok"; then
            # add a bold green UTF-16 checkmark in front
            start="%F{82}%B\u2713%b%f "

        elif has_flag "$1" 'a' "ap-lf"; then
            end_pad="\n\n"

        elif has_flag "$1" 'p' "pp-lf"; then
            start_pad="\n\n"

        elif has_flag "$1" '' "no-st-lf"; then
            start_pad=""

        elif has_flag "$1" '' "no-ed-lf"; then
            end_pad=""

        elif has_flag "$1" '' "sterr"; then
            xtra_args+=(-u2)

        elif has_flag "$1" 't' "tstamp"; then
            time_fl=1

        elif has_flag "$1" 'n' "wrp"; then
            wrap_fl=0

        else
            # concatenate remaining strings
            # redecleration generally faster than +=
            # ${msg:+ } = if msg is not empty, add a space in between
            msg="$msg${msg:+ }$1"
        fi

        shift
    done


    if (( time_fl == 1 )); then
        # add timestamp in front
        start="%K{54}%F{228}${CUST_FN_DATEFMT}%f%k %B\u27EB%b $start"
    fi

    if (( wrap_fl == 1 )); then
        # start with bold cyan '[ '
        start="%F{51}%B[%b%f $start"
        # end with bold cyan ' ]'
        end="$end %F{51}%B]%b%f"
    fi

    # print -P = prompt expansion, allows for bg\fg color options, etc.
    # pr_exec=(print -r $xtra_args '--' "$start_pad$start$msg$end$end_pad")
    pr_exec+=($xtra_args '--' "$start_pad$start$msg$end$end_pad")

    if [[ -z $CUST_FN_LOGMSG_FILEOUT ]]; then
        if (( CUST_FN_LOGMSG_STRIPANSI == 0 )); then
            $pr_exec
        else
            $pr_exec | ansifilter
        fi
    else
        # tee -a = append to file
        tee_exec=(tee -a $CUST_FN_LOGMSG_FILEOUT)

        # rmv output to stderr for file output
        pr_exec=( ${(@)pr_exec:#-u2} )

        if (( CUST_FN_LOGMSG_STRIPANSI == 0 )); then
            $pr_exec | $tee_exec
        else
            $pr_exec | ansifilter | $tee_exec
        fi
    fi
}

# displays log_msg() global vars
#
function get_logmsg_vars {
    log_msg -i --no-ed-lf -- "CUST_FN_LOGMSG_STRIPANSI: $CUST_FN_LOGMSG_STRIPANSI"
    log_msg -i --no-st-lf -- "CUST_FN_LOGMSG_FILEOUT: ${CUST_FN_LOGMSG_FILEOUT:-[not set]}"
}

# sets global flag to strip ansi form all log_msg() output
#
function set_logmsg_stripansi {
    log_msg "log_msg: Stripping ANSI"

    CUST_FN_LOGMSG_STRIPANSI=1
}

# unsets global flag to strip ansi form all log_msg() output
#
function unset_logmsg_stripansi {
    log_msg "log_msg: No longer Stripping ANSI"

    CUST_FN_LOGMSG_STRIPANSI=0
}

# sets file-path for tee'ing log_msg() output to
#
# pass "-p", "--plain" to strip ANSI from logging to file
#
function set_logmsg_file {
    log_msg -i --no-ed-lf -- "Setting log_msg() file out to: $1"

    if has_flag "$2" 'p' "plain"; then
        log_msg -i --no-st-lf --no-ed-lf -- "Stripping ANSI"

        CUST_FN_LOGMSG_STRIPANSI=1
    fi

    print ""

    CUST_FN_LOGMSG_FILEOUT=$1
}

# clears file-path for tee'ing log_msg() output
#
function unset_logmsg_file {
    CUST_FN_LOGMSG_STRIPANSI=0
    CUST_FN_LOGMSG_FILEOUT=""

    log_msg -i "Unsetting log_msg() file out"
}


function err_msg {
    function get_hlp {
        print -r '
# output 1st arg to stderr and return 2nd arg (or $CUST_FN_ERR1)
#
# pass "-h", "--help" as 1st arg to show this text
# pass "--hdr" as arg to alter "err" header to be next arg
#
# also accepts all log_msg() flags
#
#
# examples:
#
# err_msg "Invalid input" 200
#
# err_msg "testing testing 1...2...3" 12 --hdr "MY-ERR_MSG"
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local hdr msg errnum xtra_args

    hdr="err"

    msg=""
    errnum=$CUST_FN_ERR1

    xtra_args=()


    # walk through args
    while (( $# != 0 )); do
        if [[ "$1" == "--" ]]; then
            shift

            msg="$msg${msg:+ }$*"

            break

        elif has_flag "$1" '' "hdr"; then
            shift

            hdr="$1"

        # if $1 is a number, use it as error num return
        elif [[ $1 =~ "^[[:digit:]]+$" ]]; then
            errnum=$1

        # pass any other flags through to log_msg()
        elif [[ ${1:0:1} == '-' ]]; then
            xtra_args+=$1

        else
            msg="$msg${msg:+ }$1"
        fi

        shift
    done

    msg="\u27EA$hdr\u27EB %B$msg%b"

    log_msg -e --sterr $xtra_args -- "$msg"
    return $errnum
}

function dbg_msg {
    function get_hlp {
        print -r '
# output msg to stderr, but with 'flower punctuation'-styling
#
# pass "-h", "--help" as 1st arg to show this text
# pass "--hdr" as arg to alter "dbg" header to be next arg
#
# also accepts all log_msg() flags
#
#
# examples:
#
# dbg_msg "my debug info"
#
# dbg_msg "testing testing 1...2...3" --hdr "MY-DBG_MSG"
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local hdr msg xtra_args

    hdr="dbg"

    msg=""

    xtra_args=()

    # walk through args
    while (( $# != 0 )); do
        if [[ "$1" == "--" ]]; then
            shift

            msg="$msg${msg:+ }$*"

            break

        elif has_flag "$1" '' "hdr"; then
            shift

            hdr="$1"

        # pass any other flags through to log_msg()
        elif [[ ${1:0:1} == '-' ]]; then
            xtra_args+=$1

        else
            msg="$msg${msg:+ }$1"
        fi

        shift
    done

    msg="\u27EA$hdr\u27EB $msg"

    log_msg -i --sterr $xtra_args -- "$msg"
}


function chk_env {
    function get_hlp {
        print -r '
# add/update/refresh external dependencies
#
# MacPorts will scan for issues on existing pkgs
#
# pass "-a", "--all" to install/verify all dependencies
# pass "-f", "--fun" to install fun cmds (libcaca, sl, ...)
#
#
# Recommended to first run:
#    chk_env -a
#
'
#
# TODO
#
# - Termux additions: pip install pygments
# - ask for Node vers mgr, set in config or var
# - detect Termux, list for exclusions (fnm)
#
# - ask for each section, or -a flag (done)
# - -f = fun (libcaca [cacafire], sl [train animation]) [done]
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    # will become global func during run (may remain until reset [macOS])
    function install_pkgs {
        # convert passed in pkg mgr string to space-separated array
        local mgr; mgr=( ${=1} )

        shift

        # iterate over remaining args and install pkgs
        for itm in $*; do
            log_msg "installing: $itm"
            $mgr $itm
        done
    }


    local pkg_mgr_ttl pkg_mgr cur_dir dir_lst do_upd cmd_lst trx_gem_lst npm_lst plugin_lst zsh_path 
    local plug_path alt_cmd_lsts trx_lst pac_lst xcl_lsts trx_xcl_lst pac_xcl_lst
    local fun_lst trx_fun_lst nms_path trx_games_path
    local mac_fl trx_fl all_fl fun_fl

    # flags
    mac_fl=0
    trx_fl=0
    all_fl=0
    fun_fl=0

    do_upd=0
    chk_git=""

    # default to generic apt for most Linux distros
    pkg_mgr_ttl="apt"
    pkg_mgr=(apt install)

    cur_dir=$(pwd)

    dir_lst=( "$HOME/.local/config/figlet" "$GNEWS_CACHE_DIR" )

    cmd_lst=( "ansifilter" "bat" "broot" "chafa" "choose" "cowsay" "curl" "duf" "dust" "espeak" "fd" "file" "figlet" "fnm" "fortune" "fzf" "go" "gping" "hackernews-tui" "jq" "lsd" "mcfly" "lazygit" "lolcat" "nano" "ncurses" "neofetch" "nmap" "onefetch" "pandoc" "poppler" "procs" "ripgrep" "rust" "sd" "shellcheck" "tmux" "tmux-pasteboard" "w3m" "yazi" "zoxide" )

    trx_lst=( "root-repo" "x11-repo" "autoconf" "automake" "build-essential" "clang" "dnote" "golang" "hnterm" "make" "ncurses-utils" "nodejs" "ruby" "which" "wuzz" )

    pac_lst=( "espeak-ng" "fortune-mod" "pandoc-cli" )

    # create associate-array for alt-lists
    typeset -A alt_cmd_lsts
    alt_cmd_lsts=(
        [termux]=trx_lst
        [pacman]=pac_lst
    )

    # hnterm and hackernews-tui pull from same src
    # tmux-pasteboard is for legacy support
    trx_xcl_lst=( "fnm" "go" "hackernews-tui" "lolcat" "tmux-pasteboard" )

    pac_xcl_lst=( "ansifilter" "espeak" "fortune" "hackernews-tui" "pandoc" "tmux-pasteboard" )

    # create associate-array for Excludes
    typeset -A xcl_lsts
    xcl_lsts=(
        [termux]=trx_xcl_lst
        [pacman]=pac_xcl_lst
    )


    # Termux : gem version of lolcat is superior to pip
    trx_gem_lst=( "lolcat" )

    npm_lst=( "esbuild" "google-closure-compiler" "npm-check-updates" )
    plugin_lst=( "mroth/evalcache" "Aloxaf/fzf-tab" )

    # path to custom plugins
    zsh_path="${ZSH_CUSTOM:-~/.oh-my-zsh/custom}"

    # for fun commands: nms, sneakers
    nms_path="$HOME/no-more-secrets"
    # for fun commands: termux_games
    trx_games_path="$HOME/termux_games"

    fun_lst=( "angband" "cmatrix" "frotz" "libcaca" "moria" "nethack" "sl" )
    # hollywood not available on MacPorts
    trx_fun_lst=( "hollywood" "nyancat" )


    # determine main pkg mgr

    if defined TERMUX_VERSION; then
        log_msg -i -- "-- Termux detected --"

        trx_fl=1

        pkg_mgr_ttl="pkg"
        pkg_mgr=(pkg install)

        # add Termux cmds
        cmd_lst=( ${(@)cmd_lst} ${(@P)${alt_cmd_lsts[termux]}} )

        # rmv Termux exclusions
        for itm in ${(P)${xcl_lsts[termux]}}; do
            cmd_lst=( ${(@)cmd_lst:#$itm} )
        done
    elif cmd_exists pacman; then
        pkg_mgr_ttl="pacman"
        pkg_mgr=(sudo pacman -S)

        # add Pacman cmds
        cmd_lst=( ${(@)cmd_lst} ${(@P)${alt_cmd_lsts[pacman]}} )

        # rmv Arch exclusions
        for itm in ${(P)${xcl_lsts[pacman]}}; do
            cmd_lst=( ${(@)cmd_lst:#$itm} )
        done
    elif [[ "$(uname)" == "Darwin" ]]; then
        mac_fl=1

        pkg_mgr_ttl="'ports"
        pkg_mgr=(sudo port install)
    fi

    # check flags

    if has_flag "$*" 'a' "all"; then
        all_fl=1
    fi

    # if -f passed, add fun_lst to cmd_lst
    if has_flag "$*" 'f' "fun"; then
        fun_fl=1
    fi


    # begin

    cd $HOME

    log_msg -i "+- Host Info: $(get_hostinfo) -- Main Pkg mgr: $pkg_mgr_ttl -+"

    log_msg -- "---- chk_env : add/clean/verify dependencies  $(emoji-clock) ----"


    # create missing dirs

    if (( all_fl == 1 )) || ask_yesno "Add directories?"; then
        log_msg "+- creating dirs +-"

        for itm in $dir_lst; do
            mkdir -p $itm
        done
    fi

    print ""

    # main pkg mgr

    if (( all_fl == 1 )) || ask_yesno "Add $pkg_mgr_ttl pkgs (initial installs may take some time)?"; then
        log_msg -p "+- checking cmds ( $pkg_mgr_ttl ) -+"

        install_pkgs "$pkg_mgr" $cmd_lst

        log_msg -i -p "Installing latest Neo-cowsay & Neo-cowthink via Go"

        go install github.com/Code-Hex/Neo-cowsay/cmd/v2/cowsay@latest
        go install github.com/Code-Hex/Neo-cowsay/cmd/v2/cowthink@latest

        # install Dnote
        #
        # https://www.getdnote.com/
        # https://github.com/dnote/dnote
        #
        # Termux pkg vers is behind, but this install causes issues
        #
        if (( trx_fl == 0 )); then
            if cmd_exists dnote; then
                log_msg -i "Updating dnote"
            else
                log_msg -i "Adding dnote"
            fi

            # install/update DNote
            # Linux, macOS, FreeBSD, Windows
            # install snippet from:
            #    https://github.com/dnote/dnote#installation
            #
            # (works despite 'root privelege' complaint on macOS)
            curl -s https://www.getdnote.com/install | sh

            print ""

            # add/update hnterm
            #
            # install snippet from:
            #    https://github.com/ggerganov/hnterm

            do_upd=1

            if [[ ! -s $HOME/hnterm ]]; then
                log_msg -i "Adding hnterm"

                git clone https://github.com/ggerganov/hnterm --recursive
            else
                log_msg -i "Updating hnterm"

                chk_git=$(git -C $HOME/hnterm pull)

                print -r -- $chk_git

                if [[ $chk_git == 'Already up to date.' ]]; then
                    do_upd=0
                fi
            fi

            if (( do_upd == 1 )); then
                cd hnterm

                mkdir -p build

                cd build

                cmake ..
                make
            else
                log_msg -i "hnterm up to date, skipping..."
            fi
        fi

        if (( mac_fl == 1 )); then
            # install wuzz for macOS via go
            log_msg -i -p "Installing latest wuzz via Go"

            go install github.com/asciimoo/wuzz@latest
        fi
    fi

    print ""

    # Termux gems

    if (( trx_fl == 1 )); then
        if (( all_fl == 1 )) || ask_yesno "Add gems?"; then
            log_msg "+- checking gems -+"

            # iterate over trx_gem_lst and install gems
            for itm in $trx_gem_lst; do
                log_msg "installing: $itm"
                gem install $itm
            done
        else
            print ""
        fi
    fi

    # install For Fun cmds

    if (( fun_fl == 1 )); then
        log_msg -i "+- Adding For Fun Cmds -+"

        cmd_lst=( ${(@)fun_lst} )

        if (( trx_fl == 1 )); then
            cmd_lst=( ${(@)cmd_lst} ${(@)trx_fun_lst} )
        fi

        install_pkgs "$pkg_mgr" $cmd_lst

        # install/update Termux Games
        #
        # https://termux.achik.us/termux-games-installation-usage-commands/
        if (( trx_fl == 1 )); then
            if [[ ! -s $HOME/termux_games ]]; then
                log_msg -i -- "Adding termux_games"

                git clone https://github.com/Achik-Ahmed/termux_games

                log_msg -i "-- Installing --"

                bash $trx_games_path/install_games.sh
            else
                log_msg -i -- "Updating $trx_games_path"

                git -C $HOME/termux_games pull
            fi
        elif (( mac_fl == 1 )); then
            # BrogueCE app repros cli experience
            # if macOS complains, right-click .app -> Open (repeat)
            log_msg -i "D/l BrogueCE for macOS @ https://github.com/tmewett/BrogueCE"
        fi

        if ! exec_exists sneakers; then
            if (( all_fl == 1 )) || ask_yesno "Install nms + sneakers?"; then
                log_msg -i -- "Adding nms + sneakers"

                ## could use pkg: no-more-secrets, but is behind

                # add nms + sneakers
                #
                # from: https://github.com/bartobri/no-more-secrets
                #
                git clone https://github.com/bartobri/no-more-secrets.git

                cd $nms_path

                make nms
                make sneakers

                if (( trx_fl == 0 )); then
                    sudo make install
                fi
            fi
        elif [[ -s $nms_path ]]; then
            log_msg -i "Updating $nms_path"

            git -C $nms_path pull
        fi

        log_msg -i -a 'try: print -r \\$DA_DRAGON | nms'
    fi


    # omz plugins

    if (( all_fl == 1 )) || ask_yesno "Add plugins?"; then
        log_msg "+- checking plugins -+"

        plug_path=""

        # iterate over plugin_lst and install if missing
        for itm in $plugin_lst; do
            if [[ $itm =~ "/" ]]; then
                # grab string up to first /
                plug_path=${itm%%/*}
                # grab everything after first /
                itm=${itm#*/}
            else
                plug_path="zsh-users"
            fi

            # dbg_msg "plug_path: $plug_path -- itm: $itm"

            if plugin_exists $itm; then
                log_msg -w "$itm found, use 'upg_plugins' to update"
            else
                log_msg "installing plugin: $itm"
                git clone https://github.com/${plug_path}/${itm} $zsh_path/plugins/$itm
            fi
        done
    fi

    print ""


    # npm

    if cmd_exists npm; then
        if (( all_fl == 1 )) || ask_yesno "Add npm pkgs?"; then
            log_msg -p "+- checking npm pkgs -+"

            # iterate over npm_lst and install pkgs
            for itm in $npm_lst; do
                log_msg "installing npm pkg: $itm"
                npm --location=global install $itm
            done
        fi

        print ""
    fi

    # figlet Shadow font
    if (( all_fl == 1 )) || ask_yesno "Add figlet Shadow font?"; then
        log_msg -p "+- pulling Shadow.flf for figlet -+"

        curl https://raw.githubusercontent.com/xero/figlet-fonts/master/ANSI%20Shadow.flf > $HOME/.local/config/figlet/Shadow.flf
    fi

    ## disabled, prefer yazi
    ##
    ## https://github.com/kamiyaa/joshuto
    # if (( trx_fl == 1 )) && ask_yesno "Install/Update Joshuto? (may take some time)"; then
    #     cargo install --git https://github.com/kamiyaa/joshuto.git --force

    #     print ""
    # fi


    # return to original dir
    cd $cur_dir

    log_msg -s -p -- "---- chk_env : done  $(emoji-clock) ----"

    log_msg -i -a -- "$CUST_FN_MSG_RSTRT"
}


# upgrade zsh plugins cloned via git (evalcache, fzf-tab, ....)
#
#
# TODO
#
# - test for each plugin: omz plugin info fzf-tab &>/dev/null && print "true" [done]
#
function upg_plugins {
    local plugin_lst zsh_path upd_lst hdr

    plugin_lst=( "evalcache" "fzf-tab" )

    zsh_path="${ZSH_CUSTOM:-~/.oh-my-zsh/custom}"
    upd_lst=()

    # build new list with existing plugins only
    for itm in $plugin_lst; do
        plugin_exists $itm && upd_lst+=( $itm )

        # print "[ plugin path: '$zsh_path/plugins/$itm' ]"
        # print "[ $(omz plugin info $itm &>/dev/null && print 'plugin exists' || print 'plugin not present') ]\n"
    done

    # prepend "$zsh_path/plugins/" in front of each item
    upd_lst=( ${upd_lst/#/"$zsh_path/plugins/"} )

    # print -r $upd_lst

    hdr=$(print -P "%F{51}%B[%f pulling latest for {} %F{51}]%b%f")

    print ""

    ## xargs -I assumes -L1 (run cmd for each item)
    #print ${(F)upd_lst} | xargs -I{} \
    #    sh -c "echo '$hdr\n'; git -C {} pull; echo"

    for itm in $upd_lst; do
        lolfy log_msg -i "pulling latest for: %F{199}$itm%f"

        git -C $itm pull

        print ""
    done

    print ""
}


function bstat {
    function get_hlp {
        print -r '
# show vers of build tools
#
# pass "-l", "--lol" to pipe to lolcat
# pass "-r", "--rand" to use a random seed for lolcat
#
'
#
# TODO
#
# - replace column?:  print -C 2 ${(f)"$(ls -1 --color=always)"}
#
# - add go, ruby, gem [done]
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local lol_seed lol_exec host_info neo_start cmd_start bin_arr
    local neo_exec col_exec pr_exec hdr_pad sep_len sep_bar sep_blu sep_grn nd_vers
    local lolcat_fl

    # flags
    lolcat_fl=0

    lol_seed=42 # So long, and thanks for all the Fish....
    lol_exec=(lolcat --seed)

    host_info=$(get_hostinfo)

    neo_start="~ "
    # start each line w/cyan close-bracket
    cmd_start="%F{51}%B]%b%f"

    # gather bin versions in one array for piping
    bin_arr=()

    # output basic sys info
    neo_exec=(neofetch "distro" "os" "shell" "memory")
    col_exec=(column -t -s ':')

    pr_exec=(print -P)

    hdr_pad="$(repeat_char '-' 4)"

    # setup colored separators
    sep_len=$(( 27 + ${#host_info} ))
    sep_bar=$(repeat_char '_' $sep_len)

    sep_blu="%F{27}%B$sep_bar%b%f"
    sep_grn="%F{47}%B$sep_bar%b%f"


    if has_flag "$*" 'l' "lol"; then
        if cmd_exists lolcat; then
            lolcat_fl=1

            if has_flag "$*" 'r' "rand"; then
                seed_rand

                lol_seed=$RANDOM
            fi
        else
            log_msg -w "lolcat not found, ignoring (run chk_env to fix) ..."
        fi
    fi

    # output header
    print -P "\n$sep_blu\n"
    log_msg --no-st-lf --no-ed-lf -- "%K{19}$hdr_pad  %F{11}%BBuild Env:%b%f %F{77}%B$host_info%b%f  $hdr_pad%k"
    print -P "$sep_blu\n"


    if (( lolcat_fl == 0 )); then
        $neo_exec | sd "^" "$neo_start" | $col_exec
    else
        $neo_exec | sd "^" "$neo_start" | $col_exec | $lol_exec $lol_seed
    fi

    print -P "\n$sep_grn\n"

    # gather bin vers
    if cmd_exists flutter; then
        bin_arr+=("$cmd_start $(flutter --version | head -n 1 | choose :1)") &>/dev/null
    fi

    if cmd_exists dart; then
        bin_arr+=("$cmd_start Dart_SDK $(dart --version | choose 3)")
    fi

    if cmd_exists gem; then
        bin_arr+=("$cmd_start Gem $(gem --version)")
    fi

    if cmd_exists go; then
        bin_arr+=("$cmd_start Go $(go version | choose 2)")
    fi

    if cmd_exists npm; then
        nd_vers=$(node -v)

        # remove 'v' at start
        bin_arr+=("$cmd_start Node ${nd_vers/v/}")

        bin_arr+=("$cmd_start NPM $(npm -v)")
    fi

    if cmd_exists pyenv; then
        bin_arr+=("$cmd_start Python $(pyenv version | choose 0)")
        bin_arr+=("$cmd_start PyEnv $(pyenv --version | choose 1)")
    elif cmd_exists python; then
        bin_arr+=("$cmd_start Python $(python --version | choose 1)")
    fi

    if cmd_exists pip; then
        bin_arr+=("$cmd_start PIP $(pip --version | choose 1)")
    fi

    if cmd_exists ruby; then
        bin_arr+=("$cmd_start Ruby $(ruby --version | choose 1)")
    fi

    if cmd_exists rustc; then
        bin_arr+=("$cmd_start Rust $(rustc --version | choose 1)")
    fi

    # (F) = convert to new-line separated
    pr_exec+=( ${(F)bin_arr} )
    col_exec=(column -t)

    # output tbl-formatted versions
    if (( lolcat_fl == 0 )); then
        $pr_exec | $col_exec
    else
        $pr_exec | $col_exec | $lol_exec $(( 32767 - $lol_seed ))
    fi

    # end
    print -P "$sep_grn\n\n"
}


function chk_updates {
    function get_hlp {
        print -r '
# check for updates & perform upgrades for pkg-mgrs: apt, pkg, 'brew, 'ports, & npm Globals
#
# pass "-a", "--all" to perform check & upgrade for all (bypass read prompts)
# pass "-f", "--force" to skip interactive prompts for upgrades (apt/brew/port)
# pass "-c", "--check" to only check/bypass upgrades
# pass "-t", "--test" to do --dry-run/-y for upgrades
# pass "-v", "--verbose" to do verbose and extra logging
# pass "-d", "--debug" to output config + flags
#
'
#
# TODO
#
# - "-t" for timestamps?
# - add -h, --help help output
# - check for npm-check-updates
# - add pip support(?)
# - msg for: check-only, verbose, etc.
#
# - add cleanup option [in progress, clean_pkgs()]
# - npm supports --dry-run flag [done, issue w/npm, skip?]
# - debug flag [done]
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local all_args upd_exec log_args hdr

    all_args="$*"

    upd_exec=()

    log_args=()

    # config : set to 1 for pkg mgrs to skip
    CUST_FN_CHK_U_SKIP_OMZ=0
    CUST_FN_CHK_U_SKIP_APT=1
    CUST_FN_CHK_U_SKIP_PKG=0
    CUST_FN_CHK_U_SKIP_BREW=0
    CUST_FN_CHK_U_SKIP_PACMAN=0
    CUST_FN_CHK_U_SKIP_PORT=0
    CUST_FN_CHK_U_SKIP_NPM=0

    # flags
    CUST_FN_CHK_U_FL_CHKALL=0
    CUST_FN_CHK_U_FL_FORCEUPG=0
    CUST_FN_CHK_U_FL_ONLYCHK=0
    CUST_FN_CHK_U_FL_DRYRUN=0
    CUST_FN_CHK_U_FL_VERBOSE=0
    CUST_FN_CHK_U_FL_DBG=0


    if has_flag "$all_args" 'a' "all"; then
        CUST_FN_CHK_U_FL_CHKALL=1
    fi

    if has_flag "$all_args" 'f' "force"; then
        CUST_FN_CHK_U_FL_FORCEUPG=1
    fi

    if has_flag "$all_args" 'c' "check"; then
        CUST_FN_CHK_U_FL_ONLYCHK=1
    fi

    if has_flag "$all_args" 't' "test"; then
        CUST_FN_CHK_U_FL_DRYRUN=1
    fi

    if has_flag "$all_args" 'v' "verbose"; then
        CUST_FN_CHK_U_FL_VERBOSE=1

        # add timestamp flag to log msgs
        log_args+=(-t)
    fi

    if has_flag "$all_args" 'd' "debug"; then
        CUST_FN_CHK_U_FL_DBG=1
    fi


    # begin
    log_msg $log_args -- "chk_updates - start $(emoji-clock)"


    ## debug
    if (( CUST_FN_CHK_U_FL_DBG == 1 )); then
        dbg_msg  -a $log_args -- "flags + config:\n\n$(set | rg 'CUST_FN_CHK_U_(FL|SKIP)_')\n"

        # print vars, one per line, sorted (o)
        # print -l ${(ok)parameters} | rg "CUST_FN_CHK_U_FL_"
    fi

    ## OMZ

    if (( CUST_FN_CHK_U_SKIP_OMZ == 0 )); then
        if (( CUST_FN_CHK_U_OMZUPD == 1 || CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "Update omz?"; then
            upd_exec=($ZSH/tools/upgrade.sh)

            log_msg "$upd_exec"

            $upd_exec

            print ""

            ### trailing ampersand = run in bg
            ## omz update &
            ## local omz_pid=$!

            ## sleep .5

            ### wait for bg job to finish
            ## wait #$omz_pid
        fi
    fi

    print ""

    ## Termux+: apt

    if (( CUST_FN_CHK_U_SKIP_APT == 0 )) && cmd_exists apt; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check apt?"; then
            # store cmd as an array to execute later
            upd_exec=(apt update)

            log_msg $log_args -- "$upd_exec"
            $upd_exec

            if (( CUST_FN_CHK_U_FL_ONLYCHK == 0 )); then
                CUST_FN_CHK_U_APT_EXEC=(apt upgrade)

                # '-t' flag
                if (( CUST_FN_CHK_U_FL_DRYRUN == 1 )); then
                    CUST_FN_CHK_U_APT_EXEC+=(--dry-run)
                fi

                # '-f' flag
                if (( CUST_FN_CHK_U_FL_FORCEUPG == 1 )); then
                    CUST_FN_CHK_U_APT_EXEC+=(-y)
                fi

                # print -r "] _apt_upg_exec: $CUST_FN_CHK_U_APT_EXEC"

                log_msg $log_args -- "$CUST_FN_CHK_U_APT_EXEC"
                $CUST_FN_CHK_U_APT_EXEC
            fi
        fi

        print ""
    fi # if cmd_exists apt


    ## Termux: pkg

    if (( CUST_FN_CHK_U_SKIP_PKG == 0 )) && cmd_exists pkg; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check pkg?"; then
            upd_exec=(pkg update)

            log_msg $log_args -- "$upd_exec"
            $upd_exec

            if (( CUST_FN_CHK_U_FL_ONLYCHK == 0 )); then
                CUST_FN_CHK_U_PKG_EXEC=(pkg upgrade)

                # print -r "] _pkg_upg_exec: $CUST_FN_CHK_U_PKG_EXEC"

                log_msg $log_args -- "$CUST_FN_CHK_U_PKG_EXEC"

                if ((  $CUST_FN_CHK_U_FL_DRYRUN == 1 )); then
                    log_msg -w $log_args -- "dry-run not supported, skipping..."
                else
                    $CUST_FN_CHK_U_PKG_EXEC
                fi
            fi
        fi

        print ""
    fi # if cmd_exists pkg


    ## Arch: pacman

    if (( CUST_FN_CHK_U_SKIP_PACMAN == 0 )) && cmd_exists pacman; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check pacman (will upgrade also)?"; then
            upd_exec=(pacman -Syu)

            log_msg $log_args -- "$upd_exec"
            $upd_exec

        fi

        print ""
    fi # if cmd_exists pacman


    ## macOS: HomeBrew

    if (( CUST_FN_CHK_U_SKIP_BREW == 0 )) && cmd_exists brew; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check 'brew?"; then
            upd_exec=(brew update)

            # '-v' passed, add --verbose flag
            if (( CUST_FN_CHK_U_FL_VERBOSE == 1 )); then
                upd_exec+=(--verbose)
            fi

            log_msg $log_args -- "$upd_exec"
            $upd_exec

            if (( CUST_FN_CHK_U_FL_ONLYCHK == 0 )); then
                CUST_FN_CHK_U_BREW_EXEC=(brew upgrade)

                # '-t' passed, add --dry-run flag
                if (( CUST_FN_CHK_U_FL_DRYRUN == 1 )); then
                    CUST_FN_CHK_U_BREW_EXEC+=(--dry-run)
                fi

                # '-f' passed, add -y (non-interactive) flag
                if (( CUST_FN_CHK_U_FL_FORCEUPG == 1 )); then
                    CUST_FN_CHK_U_BREW_EXEC+=(-y)
                fi

                # '-v' passed, add --verbose flag
                if (( CUST_FN_CHK_U_FL_VERBOSE == 1 )); then
                    CUST_FN_CHK_U_BREW_EXEC+=(--verbose)
                fi

                # print -r "] _brew_upg_exec: $CUST_FN_CHK_U_BREW_EXEC"

                log_msg $log_args -- "$CUST_FN_CHK_U_BREW_EXEC"
                $CUST_FN_CHK_U_BREW_EXEC
            fi
        fi

        print ""
    fi # if cmd_exists brew


    ## macOS: MacPorts

    if (( CUST_FN_CHK_U_SKIP_PORT == 0 )) && cmd_exists port; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check 'ports?"; then
            # assume verbose mode
            # port is finicky with arg placement...
            upd_exec=(sudo port -v selfupdate)

            # no '-v' flag
            if (( CUST_FN_CHK_U_FL_VERBOSE == 0 )); then
                # remove '-v' verbose flag
                upd_exec[3]=()
            fi

            log_msg $log_args -- "$upd_exec"
            $upd_exec

            if (( CUST_FN_CHK_U_FL_ONLYCHK == 0 )); then
                # assume non-interactive + verbose + dry-run modes
                CUST_FN_CHK_U_PORT_EXEC=(sudo port -N -v -y upgrade outdated)

                # no '-t' flag
                if (( CUST_FN_CHK_U_FL_DRYRUN == 0 )); then
                    # remove '-y' --dry-run flag
                    CUST_FN_CHK_U_PORT_EXEC[5]=()
                fi

                # no '-v' flag
                if (( CUST_FN_CHK_U_FL_VERBOSE == 0 )); then
                    # remove '-v' verbose flag
                    CUST_FN_CHK_U_PORT_EXEC[4]=()
                fi

                # no '-f' flag
                if (( CUST_FN_CHK_U_FL_FORCEUPG == 0 )); then
                    # remove '-N' non-interactive flag
                    CUST_FN_CHK_U_PORT_EXEC[3]=()
                fi

                # print -r "] _port_upg_exec: $CUST_FN_CHK_U_PORT_EXEC"

                log_msg $log_args -- "$CUST_FN_CHK_U_PORT_EXEC"
                $CUST_FN_CHK_U_PORT_EXEC
            fi
        fi

        print ""
    fi # if cmd_exists port


    ## npm Globals - uses npm pkg: npm-check-updates (ncu)

    if (( CUST_FN_CHK_U_SKIP_NPM == 0 )) && cmd_exists npm; then
        if (( CUST_FN_CHK_U_FL_CHKALL == 1 )) || ask_yesno "check npm?"; then
            upd_exec=(ncu -g --format no-group)

            # '-v' passed, add --verbose flag
            if (( CUST_FN_CHK_U_FL_VERBOSE == 1 )); then
                upd_exec+=(--verbose)
            fi

            log_msg $log_args -- "$upd_exec"
            $upd_exec

            if (( CUST_FN_CHK_U_FL_ONLYCHK == 0 )); then
                ### could just be:
                ###
                #
                # ncu -g --format lines | choose 0 -f '@' | xargs -t -I {} -L1 npm --location=global install {} 1>/dev/null
                #
                #### but where's the fun in that?  8~D
                ####

                # '-v' passed, remove --verbose flag
                if (( CUST_FN_CHK_U_FL_VERBOSE == 1 )); then
                    upd_exec[-1]=()
                fi

                # get list from npm-check-updates for global installs
                # suppress any additional output
                CUST_FN_CHK_U_NCU_LST=$($upd_exec) 2>/dev/null

                # print -r "] _ncu_lst: {{$CUST_FN_CHK_U_NCU_LST}}"


                ### test : hardcoded multiline output from tests
# CUST_FN_CHK_U_NCU_LST=$(print "  corepack                       0.35.0  →        0.36.0
#   google-closure-compiler  20260824.0.0  →  20260826.0.0
#   npm                            1.xx.x  →        xxxxxx
#
# ncu itself cannot upgrade global packages. Run the following to upgrade all global packages:
#
# npm -g install corepack@0.36.0 google-closure-compiler@20260826.0.0
# ")
                ### test


                # take 1st col/word from each line only
                CUST_FN_CHK_U_NCU_LST=$(print $CUST_FN_CHK_U_NCU_LST | choose 0)

                # print -r "] _ncu_lst 2: {{$CUST_FN_CHK_U_NCU_LST}}"

                # convert new-line separated text into spaces-separated array
                # (f) = join lines with spaces (empty lines ignored)
                CUST_FN_CHK_U_NPM_ARR=( ${(f)CUST_FN_CHK_U_NCU_LST} )

                # remove last 2 entries (ncu + npm) from footer
                # or all entries if up to date
                CUST_FN_CHK_U_NPM_ARR[-1]=() && CUST_FN_CHK_U_NPM_ARR[-1]=()

                # print "] _npm_arr: $CUST_FN_CHK_U_NPM_ARR\n] count: ${#CUST_FN_CHK_U_NPM_ARR}"

                # get length of array
                CUST_FN_CHK_U_NPM_ARRLEN=${#CUST_FN_CHK_U_NPM_ARR}

                # print "] _npm_arrlen: $CUST_FN_CHK_U_NPM_ARRLEN"

                # ensure npm is updated first, if needed
                if (( ${CUST_FN_CHK_U_NPM_ARR[(ie)npm]} <= $CUST_FN_CHK_U_NPM_ARRLEN )); then
                    CUST_FN_CHK_U_NPM_ARR=( "npm" "${(@)CUST_FN_CHK_U_NPM_ARR:#npm}" )
                fi

                log_msg -i $log_args -- "%K{242}%Bnpm updates:%b%k ${CUST_FN_CHK_U_NPM_ARR:-$CUST_FN_NONEVAL}"

                # only perform updates if array not empty
                if (( CUST_FN_CHK_U_NPM_ARRLEN > 0 )); then
                    # cmd to run on each pkg
                    # suppress output to stdout (1>/dev/null, will still show errs)
                    CUST_FN_CHK_U_NPM_EXEC=(npm --location=global install {} '1>/dev/null')

                    # '-t' passed : add --dry-run flag
                    if (( CUST_FN_CHK_U_FL_DRYRUN == 1 )); then
                        # remove redirect to /dev/null and add --dry-run flag
                        CUST_FN_CHK_U_NPM_EXEC[-1]=(--dry-run)
                        # add 'end flags' mark for potential removal
                        CUST_FN_CHK_U_NPM_EXEC+=(--)
                    fi

                    # '-v' passed, remove redirect if present
                    if (( CUST_FN_CHK_U_FL_VERBOSE == 1 )); then
                        # remove redirect to /dev/null or -- and add --verbose flag
                        CUST_FN_CHK_U_NPM_EXEC[-1]=(--verbose)
                    fi

                    # remove -- 'end flags' mark, if still present
                    CUST_FN_CHK_U_NPM_EXEC="${(@)CUST_FN_CHK_U_NPM_EXEC:#--}"

                    # setup hdr for each update
                    hdr=$(log_msg "$CUST_FN_CHK_U_NPM_EXEC")

                    # (F) = convert array to new-line separated for piping
                    # xargs -I assumes -L1 (run cmd for each item)
                    print ${(F)CUST_FN_CHK_U_NPM_ARR} | xargs -I{} \
                        sh -c "echo '$hdr\n'; $CUST_FN_CHK_U_NPM_EXEC"
                fi
            fi
        else
            print ""
        fi

    fi # if cmd_exists npm


    log_msg -s -p $log_args -- "chk_updates - end   $(emoji-clock)"

    log_msg -i -a "$CUST_FN_MSG_RSTRT"
}


function clean_pkgs {
    function get_hlp {
        print -r '
# perform cleanup for pkg-mgrs: apt, pkg, 'brew, 'ports, & npm Globals
#
# pass "-a", "--all" to perform clean for all pkg mgrs
#
'
#
# TODO
#
# - default to asking (ask_yesno) [done]
#
# - flags for:
#       --all [done]
#       --prune
#       --clearcaches
#       --dry-run\--test
#
# - --clean flag to clear npm_modules:
#     rm -rf node_modules && npm install
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local all_args; all_args="$*"

    # config : set to 1 for pkg mgrs to skip
    CUST_FN_CHK_U_SKIP_APT=1
    CUST_FN_CHK_U_SKIP_PKG=0
    CUST_FN_CHK_U_SKIP_BREW=0
    CUST_FN_CHK_U_SKIP_PORT=0
    CUST_FN_CHK_U_SKIP_NPM=0

    # flags
    CUST_FN_CHK_U_CLEANALL=0


    if has_flag "$all_args" 'a' "all"; then
        CUST_FN_CHK_U_CLEANALL=1
    fi


    # begin
    log_msg "clean_pkgs - start $(emoji-clock)"


    ## Termux: apt

    if (( CUST_FN_CHK_U_SKIP_APT == 0 )) && cmd_exists apt; then
        if (( CUST_FN_CHK_U_CLEANALL == 1 )) || ask_yesno "clean apt?"; then
            log_msg "apt clean"
            apt clean

            log_msg "apt autoremove"
            apt autoremove

            print ""
        fi
    fi


    ## Termux: pkg

    if (( CUST_FN_CHK_U_SKIP_PKG == 0 )) && cmd_exists pkg; then
        if (( CUST_FN_CHK_U_CLEANALL == 1 )) || ask_yesno "clean pkg?"; then
            log_msg "pkg clean"
            pkg clean

            log_msg "pkg autoclean"
            pkg autoclean

            print ""
        fi
    fi


    ##  macOS: HomeBrew

    if (( CUST_FN_CHK_U_SKIP_BREW == 0 )) && cmd_exists brew; then
        if (( CUST_FN_CHK_U_CLEANALL == 1 )) || ask_yesno "clean 'brew?"; then
            log_msg "brew cleanup"
            brew cleanup

            log_msg "brew autoremove"
            brew autoremove

            # to preview: brew cleanup -n

            # brew cleanup --prune=all to remove all cached downloads
            # brew cleanup -s to scrub the cache while keeping downloads for currently installed packages

            print ""
        fi
    fi

    ## macOS: MacPorts

    if (( CUST_FN_CHK_U_SKIP_PORT == 0 )) && cmd_exists port; then
        if (( CUST_FN_CHK_U_CLEANALL == 1 )) || ask_yesno "clean 'ports?"; then
            log_msg "port clean --all installed"
            sudo port clean --all installed

            log_msg "port -f uninstall inactive"
            sudo port -f uninstall inactive

            # remove unused dependencies
            # to view: port echo leaves
            # sudo port uninstall leaves

            print ""
        fi
    fi


    ## npm Globals

    if (( CUST_FN_CHK_U_SKIP_NPM == 0 )) && cmd_exists npm; then
        if (( CUST_FN_CHK_U_CLEANALL == 1 )) || ask_yesno "clean npm?"; then
            # no longer recommended, add flag to use:
            # npm --location=global cache clean --force

            log_msg "npm --location=global cache verify"
            npm --location=global cache verify

            print ""
        fi
    fi


    log_msg "clean_pkgs - end   $(emoji-clock)" -a -s
}


function cowsaylol {
    function get_hlp {
        print -r '
# calls cowsay+think with output from fortune, piped through lolcat
#
# text is piped to cowsay with -n by default
#
# accepts all [Neo-]cowsay flags, plus:
#
# pass "-h", "--help" as 1st arg to show this text + cowsay -h
# pass "-m", "--msg" to set text to output (optional)
# pass "-i", "--imgs" to select a random img from a set: -i "tux small bunny"
# pass "--norm" to use normal cowsay output (do not add -n)
# pass "--fig" to set Figlet mode; pass num as next arg to set the column-width (figlet -w [num]);
#              will ignore "-W [num]" cowsay width setting (mutually exclusive)
# pass "--list" to call: cowsay -l
# pass "--show-all" to see an example of all cowsay imgs (cowsay -l)
# pass "--think" to use cowthink
# pass "--rand" to use a random cowsay img (internal vers; saves img name to CUST_FN_COWLOL_RANDIMG_PATH)
# pass "--seed" to set a seed for lolcat, or $RANDOM if not provided: --seed 222
# pass "--neo" to use Neo-cowsay
# pass "--hiker" to use hitchhiker for fortune
# pass "--chuck" to use chuck[norris] for fortune
# pass "--frtfile" to use next arg as fortune-file
#
# pass "--" to end arg-processing and assume rest is part of msg
#
#
# examples:
#
# cowsaylol -m "Now is the Winter of our Discontent ..." -W 8 --seed $RANDOM
#
# figlet -w 150 "$\$GOT MY MIND ON MY MONEY...$\$" | cowthinklol -g -T "$" # ultra-greedy...
#
# cowthinklol -m "$(figlet -w 120 'GOT MY MIND ON MY MONEY...')" -g -T "$"
#
# print "      this is a string w/padding               " | cowthinklol
#
# cowsaylol "$(print "this\nis\na\ttest")" --seed
#
# cowsaylol --fig --seed --rand
#
# cowsaylol --help --seed 42
#
# cowsaylol -m "Pffffft" -e "><" -T "{}"
#
# cowthinklol
#
# cowthinklol --neo --rand --super "$(wttr)"
#
'
#
# TODO
#
# - issues with Neo-cowsay, can't pipe to it (done)
#
    }

    # allow -h/--help to use rest of args

    function get_cowsay_imgs {
        local img_lst=( $(print -l $($cow_exec -l)) )

        # if we have Neo-cowsay, remove 1st line and exclude imgs in $img_xcl_lst
        if (( neo_fl == 1 )); then
            # skip first 4 elements ("Cow" "files" "in" "binary:")
            img_lst[1]=() && img_lst[1]=() && img_lst[1]=() && img_lst[1]=()
        fi

        # rmv excluded imgs
        for itm in $(get_cowsay_xclimgs); do
            img_lst=( ${(@)img_lst:#$itm} )
        done

        print -l $img_lst
    }

    local cow_exec pr_exec frt_exec lcat_seed cow_msg cow_args xtra_args img_lst img_xcl_lst lcat_args
    local showall_fl norm_fl rand_fl list_fl neo_fl think_fl

    cow_exec=($ORIG_COWSAY_CMD)
    pr_exec=(print -r)
    frt_exec=(fortune)

    lcat_seed=42

    cow_msg=""

    cow_args=()
    xtra_args=()

    img_lst=""

    lcat_args=()

    # flags

    showall_fl=0
    norm_fl=0
    rand_fl=0
    list_fl=0
    neo_fl=0
    think_fl=0


    ### suppress stderr for block
    ## suppres_err

    if ! cmd_exists lolcat; then
        log_msg -w "lolcat not found, exiting (run chk_env to fix) ..."
        return
    fi


    # walk through args
    while (( $# != 0 )); do
        if [[ "$1" == "--" ]]; then
            shift

            cow_msg="$cow_msg${cow_msg:+ }$*"

            break

        elif has_flag "$1" 'm' "msg"; then
            shift

            cow_msg="$1"
        elif has_flag "$1" 'i' "imgs"; then
            rand_fl=1

            shift

            img_lst=($1)
        elif has_flag "$1" 'l' "list"; then
            list_fl=1
        elif has_flag "$1" '' "norm"; then
            norm_fl=1
        elif has_flag "$1" '' "show-all"; then
            showall_fl=1
        elif has_flag "$1" '' "think"; then
            think_fl=1

            cow_exec=($ORIG_COWTHINK_CMD)
        elif has_flag "$1" '' "fig"; then
            if cmd_exists figlet; then
                pr_exec=(figlet)

                if [[ $2 =~ "^[[:digit:]]+$" ]]; then
                    shift

                    pr_exec+=(-w $1)
                fi
            else
                log_msg -w "figlet not found, ignoring (run chk_env to fix) ..."
            fi
        elif has_flag "$1" '' "rand"; then
            rand_fl=1
        elif has_flag "$1" '' "seed"; then
            # if 2nd arg is a #, use it as seed
            if [[ $2 =~ "^[[:digit:]]+$" ]]; then
                shift

                lcat_seed=$1
            else
                seed_rand

                lcat_seed=$RANDOM
            fi

        elif has_flag "$1" '' "neo"; then
            neo_fl=1

        elif has_flag "$1" '' "hiker"; then
            frt_exec+=($ZSH/plugins/hitchhiker/fortunes/hitchhiker)

        elif has_flag "$1" '' "chuck"; then
            frt_exec+=($ZSH/plugins/chucknorris/fortunes/chucknorris)

        elif has_flag "$1" '' "frtfile"; then
            shift

            frt_exec+=($1)

        # if arg is a cowsay flag, add it to cow_args
        elif [[ ${1:0:1} == '-' ]]; then
            cow_args+=($1)

            # if flag takes an arg, add it to cow_args
            # -e, -f, -T, -W
            if [[ "$1" =~ "^-[efTW]$" ]]; then
                shift

                cow_args+=($1)
            fi
        else
            cow_msg="$cow_msg${cow_msg:+ }$1"
        fi

        shift
    done

    if (( neo_fl == 1 )); then
        local go_path=$HOME/go/bin/

        if (( think_fl == 0 )); then
            cow_exec=($go_path/cowsay)
        else
            cow_exec=($go_path/cowthink)
        fi
    fi

    lcat_args=(--seed $lcat_seed)

    # detect -h\--help
    if has_flag "$cow_args" 'h' "help"; then
        log_msg -i -- "cowsaylol by tomdowjr - cowsay+lolcat w/extras" | lolcat --seed $RANDOM

        show_help | lolcat $lcat_args

        # replace --help w/-h for Neo-cowsay
        cow_args=(-h)
    fi


    ## restore_err

    # detect piped input

    # -t 0 = stdin is terminal
    if [[ ! -t 0 ]]; then
        # dbg_msg "piped input"

        # read all piped input
        # -r = newlines preserved, -d '' = stop at EOF, -u 0 = read from pipe
        # IFS= : preserve surrounding whitespace
        IFS= read -r -d '' -u 0 cow_msg


        ### not needed w/current setup ---------------------------------------
        # sd : convert \s to \\s
        # add a newline to the end of each line
        #while IFS= read -r -u 0 line; do
        #    cow_msg="$cow_msg$(print -r "$line" | sd '\\' '\\')${NL}"
        #done
        ### ------------------------------------------------------------------


        # rmv final newline
        cow_msg=${cow_msg:0:-1}

        #print -P "$cow_msg"
    fi


    # use 'fortune' if no msg set
    cow_msg="${cow_msg:-$($frt_exec)}"


    # --fig and -W [num] are mutually exclusive
    if [[ $pr_exec =~ "^figlet" ]]; then
        local new_args foundW_fl

        new_args=()
        foundW_fl=0

        # rmv -W [num], if present
        for itm in $cow_args; do
            if (( foundW_fl == 0 )) && [[ $itm != "-W" ]]; then
                new_args+=($itm)
            elif [[ $itm == "-W" ]]; then
                foundW_fl=1
            elif (( foundW_fl == 1 )); then
                foundW_fl=0
            fi
        done

        cow_args=$new_args

        # dbg_msg $new_args
    fi

    # if -W or --norm was passed, don't add -n (= disable wrapping\honor all whitespace)
    if (( OVERRIDE_COWSAY_ALWAYS_NORM == 0 && norm_fl == 0 )) && ! has_flag "$cow_args" 'W'; then
        xtra_args=(-n)
    fi


    # determine random img to use
    if (( showall_fl == 0 && rand_fl == 1 )); then
        local img_arr img_ndx cowlol_img

        # if img_lst is empty, gather imgs from cowsay -l
        if [[ -z $img_lst ]]; then
            img_lst=( $(get_cowsay_imgs) )
        fi

        # dbg_msg $img_lst

        img_arr=( ${=img_lst} )

        # ensure a new rand num
        seed_rand

        img_ndx=$(( RANDOM % ${#img_arr} ))

        # 1-based array handling
        if (( img_ndx == 0 )); then
            img_ndx=${#img_arr}
        fi

        cowlol_img="$img_arr[$img_ndx]"
        # handle sub-shells
        print -r -- $cowlol_img > $CUST_FN_COWLOL_RANDIMG_PATH

        # dbg_msg "img_arr: $img_arr -- len: ${#img_arr}"
        # dbg_msg "img_ndx: $img_ndx"

        cow_args+=(-f "$cowlol_img")
    fi


    # begin

    #dbg_msg "cow_exec: {$cow_exec} - cow_args: {$cow_args} - xtra_args: {$xtra_args} - pr_exec: {$pr_exec}"
    #dbg_msg "lcat_args: {$lcat_args}"


    if (( list_fl == 1 )); then
            print ""
            get_cowsay_imgs | lolcat $lcat_args
            print ""

            return;
    elif (( showall_fl == 1 )); then
        local cow_lst cow_arr

        cow_arr=( $(get_cowsay_imgs) )
        # cow_arr=( ${(f)cow_lst} )

        # print -l "$cow_lst"
        cow_args+=(-f)

        for itm in $cow_arr; do
            log_msg "cow img: $itm" -p

            # disable word-wrapping; must be last arg
            itm+=($xtra_args)

            if (( neo_fl == 0 )); then
                $pr_exec -- "$cow_msg" | $cow_exec $cow_args $itm | lolcat $lcat_args
            else
                $cow_exec $cow_args $itm "$cow_msg" | lolcat $lcat_args
            fi
        done
    else
        print ""

        cow_args+=($xtra_args)

        if (( neo_fl == 0 )); then
            $pr_exec -- "$cow_msg" | $cow_exec $cow_args | lolcat $lcat_args
        else
            # handle Neo-cowsay
            if has_flag "$cow_args" '' "super"; then
                $cow_exec $cow_args "$($pr_exec $cow_msg)"
            else
                $cow_exec $cow_args "$($pr_exec $cow_msg)" | lolcat $lcat_args
            fi
        fi
    fi

    print ""
}

# use cowthink
function cowthinklol {
    cowsaylol --think "$@"
}

# show the name of the last cowsay\think img used
# (works with cowsaylol --rand, not cowsay's -r)
function get_cowlol_randimg {
    local cowlol_img; cowlol_img=$(<$CUST_FN_COWLOL_RANDIMG_PATH)
    dbg_msg "%Blast cowsaylol --rand img:%b %F{220}${cowlol_img:-$CUST_FN_NONEVAL}%f"
}


function show_da_dragon {
    function get_hlp {
        print -r '
# show $DA_DRAGON ASCII-art
#
# pass "-a", "--anon" to use DA_ANON
# pass "-c", "--cthul" to use DA_CTHULHU
# pass "-c2", "--cthul2" to use DA_CTHULHU2
# pass "-x", "--xdays" to use DA_XDAYS
# pass "--cow" to use !! COW_MODE !!
# pass "-p", "--pfft" to use PFFFFTTT!!! (cow-mode only)
#
'
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local pr_exec da_art da_ttl cow_args seed_arg

    pr_exec=(print -r)

    da_art=$DA_DRAGON
    da_ttl="DRAGON"

    cow_args=(-e ")(")


    if has_flag "$*" 'a' "anon"; then
        da_art=$DA_ANON
        da_ttl="ANON"

        # ensure Unicode in appropriate $DA_... vars is displayed correctly via Neo-cowsay
        cow_args+=(--neo)
    elif has_flag "$*" 'c' "cthul"; then
        da_art=$DA_CTHULHU
        da_ttl="CTHULHU"

        cow_args+=(--neo)
    elif has_flag "$*" 'c2' "cthul2"; then
        da_art=$DA_CTHULHU2
        da_ttl="CTHULHU2"

        cow_args+=(--neo)
    elif has_flag "$*" 'x' "xdays"; then
        da_art=$DA_XDAYS
        da_ttl="X-Days"

        cow_args+=(--neo)
    fi

    if has_flag "$*" 'p' "pfft"; then
        cow_args+=(-e "><" -T "{}")
    fi


    seed_rand

    seed_arg=('--seed' $RANDOM)

    if has_flag "$*" '' "cow"; then
        cow_args+=($seed_arg)

        $pr_exec "!! DA $da_ttl !!${CNL} $da_art" | cowthinklol $cow_args
    else
        $pr_exec $da_art | lolcat $seed_arg
    fi
}


# run google-closure-compiler on given file
function js_chk {
    google-closure-compiler --compilation_level ADVANCED_OPTIMIZATIONS \
        --warning_level VERBOSE --summary_detail_level 3 --js $1
}


# outdated, see quit_cmd below
function kill_cmd_old {
    kill -9 $(ps -A | rg -i $1 | choose 0 | head -n 1) 2>/dev/null; return 0
}

# uses procs to find a given search pattern (regex), sorted by ProcID descending
#
# lowest ProcID for given search assumed to be app
#
# pass "-f", "--full" as 2nd arg to show full list for match
#
# e.g. to find Visual Studio Code: fd_cmd code --or-- fd_cmd "vis.*code"
#
function fd_cmd {
    if [[ -z $1 ]]; then
        err_msg "$CUST_FN_ERR1_MSG"
    else
        # store cmd as an array to execute later
        CUST_FN_FD_CMD_PROCS_EXEC=(procs --regex $1 --sortd PID)

        shift

        if has_flag "$1" 'f' "full"; then
            $CUST_FN_FD_CMD_PROCS_EXEC
        else
            $CUST_FN_FD_CMD_PROCS_EXEC | tail -n 1
        fi
    fi
}

# send signal 15 for 'clean' Quit (allows saves, etc.)
#
# example:
#
# quit_cmd dock
#
function quit_cmd {
    if [[ -z $1 ]]; then
        err_msg "$CUST_FN_ERR1_MSG"
    else
        kill -15 $(fd_cmd $1 | choose 0) 2>/dev/null \
            && log_msg -s "quit done" || err_msg "quit_cmd failed"
    fi
}

# send signal 9 for Force-Quit
#
# pass "-f", "--force" as 2nd arg to bypass key-prompt
#
function kill_cmd {
    if [[ -z $1 ]]; then
        err_msg "$CUST_FN_ERR1_MSG"
    elif has_flag "$2" 'f' "force" || ask_yesno "Will Force-Quit, Continue?"; then
        kill -9 $(fd_cmd $1 | choose 0) 2>/dev/null \
            && log_msg -s "kill done" || err_msg "kill_cmd failed"
    else
        log_msg -a "Did you want quit_cmd?"
    fi
}


# show passed in text as a figlet w/shadow
# pass file as 2nd arg to pick up it's date
#
function show_shadow_ttl {
    local ttl dt dt_pfx

    ttl="$1"
    dt=$(date)
    dt_pfx=""

    shift

    # if we have a file, get the last mod date
    if [[ -n "$1" ]]; then
        dt=$(date -r "$1")
        dt_pfx="Last mod:"
    fi

    # print title
    print -P "%F{46}%B$(figlets -w $COLUMNS '\"'$ttl\")%b%f\n"

    # datestamp
    print -P " %F{180}{%f $dt_pfx $(fmt_date $dt) %F{180}}%f\n"
}


function get_gnews {
    function get_hlp {
        print -r '
# retrieve news from https://gnews.io, using 1st arg as the category
#
# pass "-h", "--help" as 1st arg to show this text
# pass "-r", "--raw" to show JSON output
# pass "-v", "--view" as 1st flag to view a specific artcle #: teknews -v 4
# pass "-t", "--title" to show given arg as title w/datestamp
# pass "-n", "--no-ppr" to supress the ASCII-art newspaper
# pass "-m", "--max" to set the max num of headlines to retrieve
# pass "-l", "--lang" to set the language to use
# pass "-c", "--country" to set the country to use
# pass "--re-pull" to refresh related file in $GNEWS_CACHE_DIR
# pass "--search" to perform a search query
# pass "--thumbs" to see img thumbnails in article list
# pass "--ppr" to specify a var to use for ASCII-art
# pass "--cow" for !!COW-MODE!!
#
#
# Query Syntax:
#
# https://docs.gnews.io/query-syntax
# https://docs.gnews.io/endpoints/search-endpoint#query-syntax
#
#
# examples:
#
# [see helpers: search_gnews(), scinews(), teknews(), wrldnews(), hacker(), aitek()]
#
# get_gnews science (pull articles for Category "science")
#
# get_gnews --search wef (produce file with search results for 'wef'; written to gnews-search-wef.json)
#
# get_gnews --search wef -v 7 (view the 7th article in gnews-search-wef.json)
#
'
#
# TODO
#
# - pull output into file, use as source [in progress]
# - flag to re-pull file [done, --re-pull]
# - flag to pull story by # (teknews -v 5) [done]
#
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local gnews_base_url max_headlines lang country gnews_file gnews_cat news_json srch_term
    local ttl view_num itm_num cols jq_cmd src_cmd ppr_art val
    local raw_fl repull_fl thumbs_fl cow_fl ppr_fl

    gnews_base_url="https://gnews.io/api/v4"

    max_headlines=10
    lang="en"
    country="us"

    gnews_file=""
    gnews_cat=""

    news_json=""
    srch_term=""

    ttl=""
    view_num=0

    itm_num=0

    # add a bit of padding for word=wrap
    cols=$(( COLUMNS - 10 ))

    jq_cmd=""

    ppr_art=$CUST_FN_GNEWS_PPR_ART

    # flags

    raw_fl=0
    repull_fl=0
    thumbs_fl=0
    cow_fl=0
    ppr_fl=1


    # walk through args
    while (( $# != 0 )); do
        if has_flag "$1" '' "search"; then
            shift

            srch_term="$1"

            gnews_file="gnews-search-$1.json"
        elif has_flag "$1" 'n' "no-ppr"; then
            ppr_fl=0
        elif has_flag "$1" 'r' "raw"; then
            raw_fl=1
        elif has_flag "$1" 't' "title"; then
            shift

            ttl="$1"
        elif has_flag "$1" 'v' "view"; then
            shift

            view_num=$1
        elif has_flag "$1" 'm' "max"; then
            shift

            max_headlines=$1
        elif has_flag "$1" 'l' "lang"; then
            shift

            lang=$1
        elif has_flag "$1" 'c' "country"; then
            shift

            country=$1
        elif has_flag "$1" '' "re-pull"; then
            repull_fl=1
        elif has_flag "$1" '' "ppr"; then
            shift

            ppr_art=$1
        elif has_flag "$1" '' "thumbs"; then
            thumbs_fl=1
        elif has_flag "$1" '' "cow"; then
            cow_fl=1

            log_msg -i "!! GET_GNEWS COW MODE !!"
        else
            # assume arg is category
            gnews_cat="$1"
            gnews_file="gnews-$1.json"
        fi

        shift
    done

    #dbg_msg "gnews_file: $gnews_file - view_num: $view_num"
    #dbg_msg "gnews_cat: $gnews_cat - srch_term: $srch_term"

    # set file to write cache to
    gnews_file="$GNEWS_CACHE_DIR/$gnews_file"

    if [[ ! -f $gnews_file ]] || (( repull_fl == 1 )); then
        log_msg -i --no-ed-lf -- "lang: $lang -- country: $country -- max_headlines: $max_headlines"

        if [[ -z "$srch_term" ]]; then
            ## https://gnews.io/api/v4/top-headlines?apikey=[api-key]&lang=en&country=us&max=10&category=technology

            log_msg -i --no-st-lf -- "cURLing results from gnews.io - Category: $gnews_cat"

            news_json=$(curl -s --get "$gnews_base_url/top-headlines" \
                --data-urlencode "max=$max_headlines" \
                --data-urlencode "lang=$lang" \
                --data-urlencode "country=$country" \
                --data-urlencode "apikey=$GNEWS_API_KEY" \
                --data-urlencode "category=$gnews_cat"
            )
        else
            ## https://gnews.io/api/v4/search?apikey=[api-key]&q=wef&max=10

            log_msg -i --no-st-lf -- "cURLing results from gnews.io - Search: $srch_term"

            news_json=$(curl -s --get "$gnews_base_url/search" \
                --data-urlencode "max=$max_headlines" \
                --data-urlencode "lang=$lang" \
                --data-urlencode "apikey=$GNEWS_API_KEY" \
                --data-urlencode "q=$srch_term"
            )
        fi

        log_msg -i --no-st-lf --no-ed-lf -- "'encoding' JSON to: $gnews_file"

        # escape $s + %s to prevent param-expansion
        news_json=${news_json//\$/\\uFE69}
        news_json=${news_json//\%/\\uFE6A}
        # news_json=${news_json//\\\"/\\u0022}

        # change \" to '' to prevent breaking jq cmd
        news_json=$(print -r $news_json | sd '\\"' "''")

        print -r $news_json > $gnews_file
    fi

    log_msg -i -- "loading from: $gnews_file"

    news_json=$(<$gnews_file)

    #print -r $news_json

    ## view given article

    if (( view_num != 0 )); then
        # jq uses 0-based indexes
        jq_cmd=".articles[$(( view_num - 1 ))]"

        if (( raw_fl == 0 )); then
            src_cmd='print \"\(.source.name)\" | figlet -w $cols'

            # jq requires ' to wrap internal cmds
            jq_cmd+=' | "%F{63}%B$('

            if (( cow_fl == 1 )); then
                src_cmd+=' | cowsaylol --rand'
            fi

            jq_cmd+=$src_cmd

            # fold -s = word-wrap on spaces; -w = column width
            jq_cmd+=')~~ %b%f\(.source.url)~~$(curl -fsL --fail-early --connect-timeout 8 --max-redirs 3 \"\(.image)\" | chafa --scale 1)~~ \u26AB  %F{115}%B$(print \"\(.title)\" | fold -s -w $cols)%b%f~~ \u2693  %F{82}~%f %K{19}%F{43}\(.url)%f%k ~~ %F{180}{%f Published @ $(fmt_date \(.publishedAt)) %F{180}}%f~~ %F{147}%B'

            if (( cow_fl == 0 )); then
                jq_cmd+='$(print \"\(.description)\" | fold -s -w $cols)'
            else
                # use Neo-cowsay to properly handle potential Unicode
                jq_cmd+='$(cowthinklol -W $cols --neo --rand \"\(.description)\")'
            fi

            jq_cmd+='%b%f~~ %F{247}%B$(print \"\(.content)\" | fold -s -w $cols)%b%f"'

            # print -r $news_json | jq -r $jq_cmd | read -r val
            val=$(print -r $news_json | jq -r $jq_cmd | sd '~~' '\n\n')

            # 2&> = prevent errs from e.g. curl unauth'ed access
            print -P $val 2>/dev/null

            print "\n"
        else
            print -r $news_json | jq -r $jq_cmd
            print ""
        fi

        return
    elif (( raw_fl == 1 )); then
        print -r $news_json | jq -r
        print ""

        return
    fi

    ## show list of articles

    if [[ -n $srch_term && -z $ttl ]]; then
        ttl=$srch_term
    fi

    if (( ppr_fl == 1 )); then
        print -P "%F{87}%B"
        lolfy print -r -n "$(trim_all $ppr_art)"
        print -P "%b%f"
    fi


    # print title
    show_shadow_ttl "$ttl" "$gnews_file"

    jq_cmd='.articles[] | "\u26AB %F{115}%B'

    if (( cow_fl == 0 )); then
        jq_cmd+=' $(print \"\(.title)\" | fold -s -w $cols)'
    else
        jq_cmd+='$(print \"\(.title)\" | cowthinklol --rand)'
    fi

    jq_cmd+='%b%f~~ \u2693 %F{121}~%f %K{19}%F{43}\(.url)%f%k'

    if (( thumbs_fl == 1 )); then
        jq_cmd+='~~$(curl -fsL --fail-early --connect-timeout 3 --max-redirs 3 \"\(.image)\" | chafa --scale .3)'
    fi

    jq_cmd+='~~"'

    print -r $news_json | jq -r $jq_cmd | while read -r val; do
        val="$(print -r $val | sd '~~' '\n\n')\n"

        if (( thumbs_fl == 0 )); then
            val="$val\n"
        fi

        log_msg -- "%F{190}$(( ++itm_num ))%f $val" 2>/dev/null
    done

    print "\n"
}


# search gnews for passed in term
#
# accepts all get_gnews() flags
#
#
# examples:
#
# search_gnews "wef world bank"
#
# search_gnews "\"world war\"" -v 4
#
function search_gnews {
    local term gnews_args

    term=""
    gnews_args=()

    while (( $# != 0 )); do
        if [[ ${1:0:1} == '-' ]]; then
            gnews_args+=($1)

            # -c, -l, -m, -t, -v, --ppr
            if [[ "$1" =~ "^-([clmtv]|-country|-lang|-max|-ppr|-title|-view)$" ]]; then
                shift

                gnews_args+=("$1")
            fi
        else
            # not a flag, assume it is part of term
            term="$term${term:+ }$1"
        fi

        shift
    done

    # dbg_msg "term: $term -- gnews_args: $gnews_args"

    get_gnews --search "$term" $gnews_args
}


#
#
# examples:
#
# teknews
# teknews -v 1
# teknews -v 3 --re-pull
#
function teknews {
    get_gnews -t "TEK-NEWS" "technology" "$@"
}

function scinews {
    get_gnews -t "SCI-NEWS" "science" "$@"
}

function wrldnews {
    get_gnews -t "WRLD-NEWS" "world" "$@"
}

function hacker {
    search_gnews --ppr "$DA_ANON" -t "HAX0R NEWS" "hacker" "$@"
}

function aitek {
    search_gnews --ppr "$DA_CTHULHU" -t "AI-TEK NEWS" "ai tech" "$@"
}


function weather {
    function get_hlp {
        print -r '
# retrieves local weather for passed in city/zip/etc.
# or auto-detect location if not passed
#
# pass "-h", "--help" as 1st arg to show this text
# pass "-d", "--default" to use $CUST_FN_WEATHER_LOC as location
# pass "-s", "--short" for short-form output
# pass "-n", "--norm" to force full output
# pass "-l", "--lol" to pipe to lolcat
# pass "-r", "--rand" to use a random seed for lolcat
# pass "-f", "--fail" to set curl to --fail-early mode
# pass "-x", "--xper" to use v2 expeerimental vers
# pass "--moon" to get moon phase info
# pass "--no-st-lf" to disable starting newline
# pass "--no-ed-lf" to disable final newline
# pass "--fmt" to override standard format (use after -s)
# pass "--diag" to show a raw curl test to wttr.in
# pass "--cow" for !! COW-MODE !!
#
#
# uses wttr.in:
#
# https://github.com/chubin/wttr.in
#
#
# will replace spaces with + for curl in $CUST_FN_WEATHER_LOC, loc and fmt
#
#
# example:
#
# weather -s Parkland WA
#
# weather 98445 -l
#
# (most accurate form)
# weather Seattle WA 98121
# weather -l -r San Francisco CA 94114
#
# (try different formatting)
# weather -d --fmt '%l: %C'
#
'
#
# TODO
#
# - --rand for --cow? add --seed
#
    }

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local wttr_base_url loc fmt curl_args lol_args
    local moon_fl lolcat_fl no_start_lf no_end_lf

    wttr_base_url="wttr.in"

    loc=""
    fmt=""

    curl_args=(-s)
    lol_args=()

    # flags

    moon_fl=0
    lolcat_fl=0
    cow_fl=0
    no_start_lf=0
    no_end_lf=0


    # walk through args
    while (( $# != 0 )); do
        if has_flag "$1" 'd' "default"; then
            loc="${CUST_FN_WEATHER_LOC// /+}"

        elif has_flag "$1" 'f' "fail"; then
            curl_args+=(-f --fail-early)

        elif has_flag "$1" 'l' "lol"; then
            if cmd_exists lolcat; then
                lolcat_fl=1
            else
                log_msg -w "lolcat not found, ignoring (run chk_env to fix) ..."
            fi

        elif has_flag "$1" '' "moon"; then
            moon_fl=1

        elif has_flag "$1" 'r' "rand"; then
            lol_args+=(--seed $RANDOM)

        elif has_flag "$1" 's' "short"; then
            fmt="&format=%l:+%C+%c+%t+~+Feels+Like:+%f+~+Moon+Phase:+%m\n"

        elif has_flag "$1" 'n' "norm"; then
            fmt=""
        elif has_flag "$1" '' "no-st-lf"; then
            no_start_lf=1
        elif has_flag "$1" '' "no-ed-lf"; then
            no_end_lf=1

        elif has_flag "$1" '' "fmt"; then
            shift

            fmt="&format=${1// /+}\n"
        elif has_flag "$1" 'x' "xper"; then
            wttr_base_url="v2.$wttr_base_url"

        elif has_flag "$1" '' "diag"; then
            local curl_exec=(curl "wttr.in/")

            log_msg -i "running: $curl_exec"

            $curl_exec

            print ""

            return
        elif has_flag "$1" '' "cow"; then
            cow_fl=1
        else
            # not a flag, assume it is part of location
            loc="$loc${loc:++}$1"
        fi

        shift
    done

    # curl "wttr.in/ParklandWA?format=%l:+%c+%C+%t+%m\n"


    wttr_base_url="https://$wttr_base_url"


    if (( no_start_lf == 0 && cow_fl == 0 )); then
        print ""
    fi

    # -s = silent (no curl progress)
    curl_exec=(curl $curl_args)

    if (( moon_fl == 0 )); then
        # "?u" = use US system
        curl_exec+=("$wttr_base_url/${loc}?u$fmt")
    else
        curl_exec+=("$wttr_base_url/moon")
    fi

    #print -r -u2 "curl_exec: $curl_exec"

    if (( cow_fl == 1 )); then
        curl_exec=(cowsaylol --neo --seed --rand --bold -W $COLUMNS "$(print ""; print $($curl_exec)) ")
    fi

    if (( lolcat_fl == 0 )); then
        $curl_exec
    else
        $curl_exec | lolcat $lol_args
    fi

    if (( no_end_lf == 0 )); then
        print ""
    fi
}


function welcome {
    function get_hlp {
        print -r '
# display welcome text and info
#
# will display short-form in VSCode shell
#
# pass "-c", "--clear" as arg to clr screen before output
# pass "-r", "--rand" to use a random seed for lolcat
# pass "-s", "--short" as arg to just show da`bunny  8~D
#
#
# retest w/: reset_env
#        or: unset CUST_FN_WELCOME_SHOWN && resrc
#
'
#
    }

    # check if necessary cmds exist
    if ! cmd_exists lolcat || ! cmd_exists figlet; then
        log_msg -w "welcome(): This appears to be a fresh env, to setup run: chk_env"
        return
    fi

    if has_flag "$1" 'h' "help"; then
        show_help
        return
    fi


    local uname env_ttl lol_seed lcat_seed lcat_args lcat_seed_arg msg_exec
    local short_fl

    # flags

    short_fl=0

    # vars

    uname=$(uname)
    # arg for env title (figlet)
    env_ttl="-Shell Env: $uname-"

    # setup lolcat args to randomize color
    lol_seed=42 # So long, and thanks for all the Fish....

    lcat_seed=$(( RANDOM % $lol_seed ))

    # seed for lolcat
    lcat_args=(--seed $lcat_seed)

    # seed for cowthinklol
    lcat_seed_arg=(--seed $(( 32767 - $lcat_seed )))

    # cowthink cmd : -W set wrap-width, -b Borg-ify
    msg_exec=(cowthinklol -W $COLUMNS -b)


    # cowthink img to use ("three-eyes" by default)
    if [[ "$TERM_PROGRAM" == "vscode" ]] || has_flag "$*" 's' "short"; then
        # set short form and use da'bunny for VSCode shell
        msg_exec+=(-f bunny)

        # set short-mode
        short_fl=1
    elif [[ ${(t)CUST_FN_WELCOME_COWLOL_IMG} == *array* ]]; then
        # if we have a list of imgs, use -i
        msg_exec+=(-i "$CUST_FN_WELCOME_COWLOL_IMG")
    else
        msg_exec+=(-f ${CUST_FN_WELCOME_COWLOL_IMG:-three-eyes})
    fi

    # add msg : user + host info
    msg_exec+=(-m "Welcome, ${USERNAME:-User} [ on: $(get_hostinfo $uname) ]")


    # override env_ttl
    if defined TERMUX_VERSION; then
        env_ttl="TERMUX"

        # add additional args to change colors (different on macOS)
        lcat_args+=(-p 10 -F 188)
    elif [[ "$uname" == "Darwin" ]]; then
        env_ttl="macOS"
    fi

    # begin

    # dbg_msg "msg_exec: $msg_exec"

    if has_flag "$*" 'c' "clear"; then
        clear
    fi

    if (( short_fl == 0 )); then
        print "\n"
        figlet -w $COLUMNS "~$env_ttl~" | lolcat $lcat_args
    fi

    $msg_exec $lcat_seed_arg


    if (( short_fl == 0 )); then
        # show a greeting msg
        if (( CUST_FN_WELCOME_GREETING == 1 )); then
            local msg ndx phrs_arr

            msg=""
            ndx=0

            phrs_arr=(
                "Welcome to the Shell-Zone...."
                "'Greetings, Program!' - Flynn, TRON (1982)"
                "Algorythmn's Realm...."
                "OMZ in the Shell"
                "Have you cowsaylol'ed Today?"
                "{0ns0l3 {0wb0y...."
                "I'm going In...."
                "In Da Zone...."
                "Keep Calm and ZSH On...."
                "Null Sweat, Chummer'.... (Shadowrun)"
                "Show custom funcs with: show_custom_cmds (many have -h/--help)"
            )

            ndx=$(( RANDOM % ${#phrs_arr} ))

            # 1-based array handling
            if (( ndx == 0 )); then
                ndx=${#phrs_arr}
            fi

            lolfy log_msg -i $phrs_arr[$ndx]
        elif (( CUST_FN_WELCOME_WEATHER == 1 )); then
            print ""
        fi

        # show current conditions
        if (( CUST_FN_WELCOME_WEATHER == 1 )); then
            # set to use default loc (-d = $CUST_FN_WEATHER_LOC) + lolcat (-l) + short form (-s)
            # -f = fail falst curl-mode
            local wthr_args=(-d -l -s -f '--no-st-lf')

            if has_flag "$*" 'r' "rand"; then
                wthr_args+=(-r)
            fi

            # dbg_msg "wthr_args: $wthr_args -- $*"

            lolfy print -P "%F{82}%B~%b%F{57}{%f %K{19}%F{118}Current conditions \u2600%f %k $(weather $wthr_args) %F{57}}%f%F{82}%B~%b"
        fi
    fi

    if (( short_fl == 0 )); then
        local dt_cmd dt_str cur_yr cur_dt_sec hld_start hld_end

        dt_cmd=(date)

        # ensure we use g[nu]date on macOS
        if [[ $(uname) == "Darwin" ]]; then
            dt_cmd=(gdate)
        fi

        # get: month-day
        dt_str="$(print -P %D\{%m-%d\})"

        cur_yr=$(print -P %D{%Y})
        # +%s = seconds since epoch
        # cur_dt_sec=$($dt_cmd -d "2027-01-08" +%s)
        cur_dt_sec=$($dt_cmd +%s)
        # range for ``Holidays``
        hld_start=$($dt_cmd -d "$cur_yr-11-21" +%s)
        hld_end=$($dt_cmd -d "$(( cur_yr + 1 ))-01-07" +%s)

        if [[ $dt_str == "11-05" ]]; then
            lolfy log_msg -i --no-st-lf "Remember, Remember, the 5th of November ..."

            lolfy print -r -n "$(trim_all $DA_ANON)"
        elif (( cur_dt_sec >= hld_start && cur_dt_sec <= hld_end )); then
            lolfy log_msg -i --no-st-lf '%B*}~~{%% !! H*PPY HOLID*YS !! %%}~~{*%b'

            lolfy print -r -n "$(trim_all $DA_XDAYS)"
        fi
    fi
}


# execute a series of tests on the above funcs
function test_cust_fns {
    local tst_var tst_var2

    tst_var="    this has some padding    "
    tst_var2="    this-has-start-padding"

    log_msg "+-  Custom Func Tests  -- Start  -+"

    ## logging tests

    log_msg -- "--  log_msg() Tests  --"

    log_msg "This shows success (-s)" -s
    log_msg "This shows warn (-w)" -w
    log_msg "This shows err (-e)" -e
    log_msg "This shows info (-i)" -i

    log_msg "This shows a Timestamp (-t)" -t

    log_msg "This shows info w/Timestamp (-i -t)" -i -t

    dbg_msg "(dbg_msg) This is a Dbg Msg"
    dbg_msg "(dbg_msg) This tries to add an extra flag" -x
    dbg_msg "(dbg_msg) Dbg w/Timestamp" -t

    # unknown flag for dbg_msg() (-w) becomes part of msg
    dbg_msg "(dbg_msg) Timestamp + Unknown flag" -t -z
    dbg_msg "(dbg_msg) Unknown flag + Timestamp" -z -t

    dbg_msg "(dbg_msg) this sets a custom hdr" --hdr "NEW-DBG"

    err_msg "(err_msg) This is an Error msg"
    err_msg "(err_msg) Err w/Timestamp" -t

    err_msg "(err_msg) this sets a custom hdr" --hdr "NEW-ERR"


    ## matching-flag in string tests

    # this breaks (winds up eating the 2nd str, and interprets '-w' flag)
    log_msg "issue: will eat other str starting w/-:" "-  this is a test -w"

    # this works
    log_msg -- "-- used, will show other string starting w/-:" "-  this is a test -w"


    ## trim tests

    log_msg -- "--  trim_start() Test  --"

    print "{raw str w/start padding: $tst_var2}\n"

    print "trim_start: [$(trim_start $tst_var2)]"

    log_msg -p -- "--  trim_str() Tests  --"

    print "{raw str w/padding: $tst_var}\n"

    print "(default): [$(trim_str $tst_var)]"
    print "(--end):   [$(trim_str $tst_var --end)]"
    print "(--start): [$(trim_str $tst_var --start)]"

    log_msg -p -- "--  trim_all() Tests  --"

    print "trim_all: [$(trim_all $tst_var)]"


    ## cowsaylol tests

    log_msg -p --no-ed-lf -- "--  cowsaylol() Tests  --"

    cowsaylol -m "This is a simple test" --seed 42
    cowsaylol "$(print "this\nis\na\ttest\nw/rand")" --seed --rand
    cowthinklol -m "This is another test w/--rand" -b --seed --rand


    # pipe tests
    print "          test w/whitespace           " | cowsaylol
    print "       test w/whitespace + --norm    " | cowsaylol --norm

    figlet -w $COLUMNS "HOW YA' DOIN'?" | cowthinklol -r

    cowthinklol -m "THIS IS A 130 COL FIG-TEST" --fig 130
    cowthinklol -m "THIS IS A 44 COL FIG-TEST" --fig 44 -e "><" -T "{}"

    cowsaylol -m "THIS IS A 33 COL FIG-TEST" --fig 33 "and another string"

    cowthinklol --fig -m "--this is my msg" -f tux
    # test -- flag
    cowsaylol -f small --fig -- "--this is one other msg"


    ## DA_DRAGON!

    log_msg -p --no-ed-lf -- "--  show_da_dragon() Tests  --"

    show_da_dragon
    show_da_dragon --cow


    log_msg -s -a "+-  Custom Func Tests  -- End    -+"
}


function get_cowsay_xclimgs {
    local xcl_lst xcl_rev_lst

    xcl_lst=()

    xcl_rev_lst=(
        ""\c\i\n\a\t\a\s""
        ""\d\e\z\i\m\o\d\o\s""
        ""\n\i\-\d\a\e\h""
        ""\s\r\a\e\b\e\l\e\t""
    )

    for itm in $xcl_rev_lst; do
        # reverse str in $itm
        xcl_lst+=( ${(j::)${(Oas::)itm}} )
    done

    print ${(o)xcl_lst}
}


function fndy {
    # use current dir if no args
    local dir; dir=${1:-.}

    if (( CUST_FN_FNDY_USESHELL == 0 )) && [[ $(uname) == "Darwin" ]]; then
        # open Finder win w/dir highlighted
        open -R $dir
    elif cmd_exists yazi; then
        # open yazi at specified dir
        yazi $dir
    elif cmd_exists fzf; then
        # open fzf viewer at specified dir
        fzf_view $dir
    else
        log_msg -w "fndy(): No dir viewer found"
    fi
}

function here {
    if (( CUST_FN_FNDY_USESHELL == 0 )) && [[ $(uname) == "Darwin" ]]; then
        # open Finder win at current dir
        open $(pwd)
    elif cmd_exists yazi; then
        # open yazi at current dir
        yazi
    elif cmd_exists fzf; then
        # open fzf viewer at current dir
        fzf_view
    else
        log_msg -w "here(): No dir viewer found"
    fi
}


# clear screen and source ~/.zshrc
function resrc {
    clear
    # ensure cursor is enabled
    print ${CECUR}

    source ~/.zshrc
}

# clear screen, wipe & reload env after unsetting startup vars
function reset_env {
    unset CUST_FN_WELCOME_SHOWN
    unset SKIPPED_SEED_RAND_SLEEP

    clear

    ## recommended way to clear env for OMZ
    ## alias for 'exec zsh', which completely restarts the Zsh process
    omz reload
}


# from Brave/Leo search:
run_with_word_wrap () {
    if [[ -t 1 ]]; then
        stdbuf -oL -eL "$@" 2>&1 | fold -s -w "$COLUMNS"
        return ${pipestatus[1]}
    else
        "$@"
    fi
}

# from Brave/Leo search
function suppres_stderr {
    exec 7>&2           # save stderr to free file-descriptor
    exec 2>/dev/null    # silence stderr
}

function restore_stderr {
    exec 2>&7           # restore stderr
    exec 7>&-           # close the spare fd
}


# show color codes #s in given color
#
# codes can be used in formatting: print -P "%F{128}color 128%f"
#
# pass "-l", "--list" to change from table default
#
# from Leo/Brave search
#
function show_colors256 {
    local i

    print ""

    if has_flag "$*" 'l' "list"; then
        for i in {0..255}; do
            print -P -- "$i: %F{$i}Test%f"
        done
    else
        # Display 256 color palette
        for i in {0..255}; do
            printf "\e[38;5;${i}m%3d \e[0m" "$i"
            if (( i % 12 == 11 )); then
                echo
            fi
        done
    fi

    print "\n"
}


## taken from: https://github.com/junegunn/fzf#customizing-the-look
#
# open fzf viewer in current dir, or 1st arg if specified
#
# for img-preview on Termux: pkg i chafa
# to prevent err on Termux: pkg i file
#
# fzf-preview.sh: https://raw.githubusercontent.com/junegunn/fzf/refs/heads/master/bin/fzf-preview.sh
#
function fzf_view {
    if [[ -n $1 ]]; then
        cd $1
    fi

    fzf --style full \
        --preview 'fzf-preview.sh {}' --bind 'focus:transform-header:file --brief {}'

    if [[ -n $1 ]]; then
        cd -
    fi
}


# from: https://yazi-rs.github.io/docs/quick-start/
#
# will change to viewed dir when exiting with 'q'
# use 'Q' to quit w/o changing dirs
#
function y {
    local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [[ "$cwd" != "$PWD" ]] && [[ -d "$cwd" ]] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}


## taken from: https://github.com/rothgar/mastering-zsh/blob/master/docs/helpers/functions.md
#
matrix() {
    echo -e "\e[1;40m" ; clear ; while :; do echo $LINES $COLUMNS $(( $RANDOM % $COLUMNS)) $(( $RANDOM % 72 )) ;sleep 0.05; done|awk '{ letters="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$%^&*()"; c=$4;        letter=substr(letters,c,1);a[$3]=0;for (x in a) {o=a[x];a[x]=a[x]+1; printf "\033[%s;%sH\033[2;32m%s",o,x,letter; printf "\033[%s;%sH\033[1;37m%s\033[0;0H",a[x],x,letter;if (a[x] >= $1) { a[x]=0; } }}'
}


### aliases

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"


# Source - https://stackoverflow.com/a/7060716
# Posted by ches, modified by community. See post 'Timeline' for change history
# Retrieved 2026-08-30, License - CC BY-SA 4.0

# needs 'autoload run-help' (moved to '### autoloads' section above)
# Remove the default of run-help being aliased to man
unalias run-help 2>/dev/null

# will run 'man $1' if not a zsh built-in
alias help='run-help'


# replace ls with lsd
if (( OVERRIDE_LS == 1 )) && ! defined LS_OVERRIDE_DONE; then
    # map ol to orig ls
    alias ol=${ORIG_LS_CMD:-/bin/ls}

    alias ls='lsd'

    LS_OVERRIDE_DONE=1
fi

# replace cowsay\think with cowsay\thinklol
if (( OVERRIDE_COWSAY == 1 )) && ! defined COWSAY_OVERRIDE_DONE; then
    # map olcowsay to orig cowsay
    alias olcowsay=$ORIG_COWSAY_CMD
    alias olcowthink=$ORIG_COWTHINK_CMD

    alias cowsay='cowsaylol'
    alias cowthink='cowthinklol'

    # set to wrap at $COLUMNS - 25
    alias hitchhiker_cow='hitchhiker | cowsay -W $(( COLUMNS - 25 ))'

    COWSAY_OVERRIDE_DONE=1
fi

if [[ -s $HOME/go/bin/cowsay ]]; then
    # add aliases for underlying bins
    alias gcowsay=$HOME/go/bin/cowsay
    alias gcowthink=$HOME/go/bin/cowthink
fi


alias cls='clear'

alias lll='lsd -l --group-directories-first'
alias lla='lsd -l -a --group-directories-first'

alias nr='npm run'

alias npmg='npm --location=global'

# saver --list, saver hermit
alias saver='omz shellsaver'

# all the things.... (well, most..)
alias wttr='weather -d -s -l -r'

# show moon phase
alias luna="weather --moon"


# correct chuck & hitchhiker alias for Termux (rmv "-a"; also works on macOS)
alias chuck='fortune $ZSH/plugins/chucknorris/fortunes/chucknorris'
alias hitchhiker='fortune $ZSH/plugins/hitchhiker/fortunes/hitchhiker'


# create a clean shell env (ignore global+user config files)
#
# from: https://helpful.wiki/zsh/
alias clean_env='exec -c -l zsh -d -f'


if [[ -s $HOME/hnterm/build/bin ]]; then
    alias hnterm='~/hnterm/build/bin/hnterm'
fi


# see chk_env() -f for fun cmds
# check for compiled bin
if defined TERMUX_VERSION && [[ -s "$HOME/no-more-secrets/bin/nms" ]]; then
    alias nms="$HOME/no-more-secrets/bin/nms"
    alias sneakers="$HOME/no-more-secrets/bin/sneakers"
fi

if defined TERMUX_VERSION && [[ -s "$HOME/termux_games" ]]; then
    alias trx_games="bash $HOME/termux_games/play_games.sh"
fi


# get Brogue Community Edition (Mac/Lin/Win) from:
#       https://github.com/tmewett/BrogueCE
#
#       https://brogue.fandom.com/wiki/Brogue_Wiki
#
if [[ -s /Applications/Brogue\ CE.app ]]; then
    alias brogue='open /Applications/Brogue\ CE.app'
fi


### custom evals

## comment out if you don't want fast node manager
## to look for .node-version/.nvmrc/et al. files
if cmd_exists fnm; then
    _evalcache fnm env --use-on-cd --shell zsh \
        || eval "$(fnm env --use-on-cd --shell zsh)"
fi

if cmd_exists mcfly; then
    _evalcache mcfly init zsh \
        || eval "$(mcfly init zsh)"
fi

if cmd_exists zoxide; then
    _evalcache zoxide init zsh \
        || eval "$(zoxide init zsh)"
fi


# Set up fzf key bindings and fuzzy completion
## (not needed w/plugin present)
# cmd_exists fzf && source <(fzf --zsh)


### exports

## user config paths (broot, dnote, mcfly, zoxide, ...)
##
## https://dev.to/captainsafia/what-the-heck-is-xdgdatahome-1il3
##
## you may need to run: mkdir -p $HOME/.local/config
## see chk_env()
##
export XDG_CONFIG_HOME="$HOME/.local/config"
export XDG_DATA_HOME="$HOME/.local/share"


# on Termux, add Go binaries to start of $PATH
defined TERMUX_VERSION && [[ -s $HOME/go/bin ]] && export PATH=$(go env GOPATH)/bin:$PATH


# from iTerm2 : iTerm2 menu -> Install Shell Integration
[[ -s "${HOME}/.iterm2_shell_integration.zsh" ]] && source "${HOME}/.iterm2_shell_integration.zsh"


# personal + web scripts
[[ -d $HOME/dev/scripts ]] && export PATH=$PATH:$HOME/dev/scripts:$HOME/dev/scripts/web


# for cargo installs
[[ -d $HOME/.cargo/bin ]] && export PATH="$PATH:$HOME/.cargo/bin"


# added by broot

## macOS:
[[ -d $HOME/Library/Application\ Support/org.dystroy.broot/launcher ]] && \
source $HOME/Library/Application\ Support/org.dystroy.broot/launcher/bash/br

## Termux+:
[[ -d $HOME/.local/config/broot/launcher ]] && \
source $HOME/.local/config/broot/launcher/bash/br


## https://github.com/pyenv/pyenv
export PYENV_ROOT="$HOME/.pyenv"
if [[ -d $PYENV_ROOT/versions ]]; then
    export PATH="$PYENV_ROOT/bin:$PATH"

    _evalcache pyenv init - zsh \
        || eval "$(pyenv init - zsh)"
fi

## https://github.com/bitrise-io/envman
# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"


### remap aliases

# change br alias for 'brew reinstall' (brew plugin) to brr to prefer br for broot
cmd_exists brew && remap_alias br brr &>/dev/null

#unalias br &>/dev/null

# change alias for CA (common-aliases plugin) to CAT
# allows you to do: weather San Jose CA
remap_alias 'CA' 'CAT' &>/dev/null

##unalias "CA" &>/dev/null


## call welcome() func one time per session (e.g. sub-shells, resrc() won't call it again)

function chk_welcome {
    local vscode_fl has_shown_val

    # dbg_msg "] $CUST_FN_WELCOME_SHOWN"

    vscode_fl=0
    has_shown_val=1

    # detect Visual Studio Code shell
    if [[ "$TERM_PROGRAM" == "vscode" ]]; then
        vscode_fl=1
        has_shown_val=2
    fi

    if (( ${CUST_FN_WELCOME_SHOWN:-0} != has_shown_val )); then
        if (( vscode_fl == 0 )); then
            welcome $CUST_FN_WELCOME_ARGS
        else
            welcome -r
        fi
    fi

    export CUST_FN_WELCOME_SHOWN=$has_shown_val
}


# don't run if in Android Studio, etc.
if [[ -z "$INTELLIJ_ENVIRONMENT_READER" ]]; then
    chk_welcome
fi

