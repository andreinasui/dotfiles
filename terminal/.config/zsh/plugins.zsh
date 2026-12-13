# load zgenom
# make sure zgenom is installed
if [[ ! -d "$ZPLUGSDIR/zgenom" ]]; then
  git clone https://github.com/jandamm/zgenom "$ZPLUGSDIR/zgenom"
fi

source  "$ZPLUGSDIR/zgenom/zgenom.zsh"

# Check for plugin and zgenom updates every 7 days
# This does not increase the startup time.
zgenom autoupdate

# if the init script doesn't exist
if ! zgenom saved; then
    echo "Creating a zgenom save"

    # Add this if you experience issues with missing completions or errors mentioning compdef.
    # zgenom compdef

    # Ohmyzsh base library
    zgenom ohmyzsh

    # Ohmyzsh plugins
    zgenom ohmyzsh plugins/sudo
    zgenom ohmyzsh plugins/docker --completion
    zgenom ohmyzsh plugins/z 

    # other plugins
    zgenom load zsh-users/zsh-syntax-highlighting
    zgenom load zsh-users/zsh-completions
    zgenom load lukechilds/zsh-better-npm-completion

    # Prompt: oh-my-posh binary from GitHub releases (needs `gh`).
    # The extension re-checks the release version on every regeneration
    # (i.e. on autoupdate). The asset is a bare binary, so make it
    # executable and expose it as `oh-my-posh` ourselves.
    zgenom load jandamm/zgenom-ext-release
    omp_asset="posh-linux-${${$(uname -m)/x86_64/amd64}/aarch64/arm64}"
    zgenom release JanDeDobbeleer/oh-my-posh --pattern "$omp_asset" --no-bin
    omp_dir="$(zgenom api clone_dir JanDeDobbeleer/oh-my-posh --branch ___release)"
    if [[ -f "$omp_dir/$omp_asset" ]]; then
      chmod +x "$omp_dir/$omp_asset"
      rm -f "$ZGENOM_SOURCE_BIN/oh-my-posh"  # relink after a version bump
      zgenom bin "$omp_dir" --location "$omp_asset" --name oh-my-posh
    fi
    unset omp_asset omp_dir

    # save all to init script
    zgenom save

    # Compile your zsh files
    # zgenom compile "$ZDOTDIR/.zshrc"
    zgenom compile $ZDOTDIR

    # You can perform other "time consuming" maintenance tasks here as well.
    # If you use `zgenom autoupdate` you're making sure it gets
    # executed every 7 days.

    # rbenv rehash
fi
