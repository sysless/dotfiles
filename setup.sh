#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE}")";
# Set by bootstrap.sh; fall back to this folder when setup.sh is run on its own
DOTFILES="${DOTFILES:-$PWD}"

if [ "$USER" == "root" ]; then
    echo 'This script is not intended to be run as root.'
    exit 1
fi

[ ! -d ~/.oh-my-zsh ] && sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

if [ `uname` == "Darwin" ]; then
  xcode-select -p
  [ "$?" == "2" ] && xcode-select --install

  # Brew packages
  [ ! -f /usr/local/bin/brew ] && [ ! -f /opt/homebrew/bin/brew ] && /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  export PATH=$PATH:/opt/homebrew/bin

  # Cask
  brew install --cask raycast google-chrome vlc spotify android-file-transfer discord whatsapp firefox readdle-spark elgato-control-center grammarly-desktop notion-calendar \
    zoom bambu-studio claude chatgpt logitech-g-hub insta360-link-controller tailscale-app
  # Cask Dev
  brew install --cask visual-studio-code antigravity-ide
  # Mac App Store
  brew install mas
  mas install 803453959 # Slack
  mas install 497799835 # Xcode
  mas install 425424353 # The Unarchiver
  mas upgrade

  [ ! -L ~/.myzshrc ] && ln -sf $DOTFILES/.myzshrc_mac ~/.myzshrc
  [ "$SHELL" != "/bin/zsh" ] && chpass -s /bin/zsh

  # symlink /home for compatibility with linux
  [ ! -L /home ] && sudo sed -i.bak 's|/home|#/home|' /etc/auto_master && \
    sudo automount -cv && \
    sudo rm -rf /home && \
    sudo ln -s /Users /home

  [ ! -d ~/Downloads/screencapture ] && mkdir ~/Downloads/screencapture && \
  defaults write com.apple.screencapture location /Users/hiten/Downloads/screencapture
  defaults write com.apple.Finder AppleShowAllFiles true

  # Swap Control and Command (left and right) on every keyboard connected now.
  # Uses the same per-keyboard setting as System Settings > Keyboard > Modifier Keys.
  swap_plist=() swap_json=()
  for pair in E0:E3 E3:E0 E4:E7 E7:E4; do
    src=$((0x7000000${pair%:*})) dst=$((0x7000000${pair#*:}))
    swap_plist+=("<dict><key>HIDKeyboardModifierMappingSrc</key><integer>$src</integer><key>HIDKeyboardModifierMappingDst</key><integer>$dst</integer></dict>")
    swap_json+=("{\"HIDKeyboardModifierMappingSrc\":$src,\"HIDKeyboardModifierMappingDst\":$dst}")
  done
  keymap_json=$(IFS=,; echo "{\"UserKeyMapping\":[${swap_json[*]}]}")
  hidutil list --matching keyboard | awk '/^Devices:/ {d=1; next} d && $1 ~ /^0x/ {print $1, $2}' | sort -u | \
  while read -r vendor product; do
    defaults -currentHost write -g "com.apple.keyboard.modifiermapping.$((vendor))-$((product))-0" -array "${swap_plist[@]}"
    # Also apply it now; macOS reads the setting above at the next login or replug
    hidutil property --matching "{\"VendorID\":$((vendor)),\"ProductID\":$((product))}" --set "$keymap_json" >/dev/null
  done

  # Always show Sound and Bluetooth in the menu bar
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Sound" -bool true
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Bluetooth" -bool true
  defaults -currentHost write com.apple.controlcenter Sound -int 16
  defaults -currentHost write com.apple.controlcenter Bluetooth -int 2
  killall ControlCenter

  # Remove the default apps from the Dock (first run only, so later Dock changes are kept)
  if [ "$(defaults read com.sysless.dotfiles dock-cleared 2>/dev/null)" != "1" ]; then
    defaults write com.apple.dock persistent-apps -array
    killall Dock
    defaults write com.sysless.dotfiles dock-cleared -bool true
  fi

  # Auto-hide the Dock
  defaults write com.apple.dock autohide -bool true
  # Keep desktops in a fixed order (do not rearrange them by most recent use)
  defaults write com.apple.dock mru-spaces -bool false
  killall Dock

  # TODO: install powerline fonts
  # TODO: change default browser
  # TODO: disable spotlight
  # TODO: install kensington works
elif [ `uname` == "Linux" ]; then
  # Linux?
	[ ! -f ~/.fonts/Monaco\ for\ Powerline.otf ] && wget -P ~/.fonts/ https://raw.githubusercontent.com/supermarin/powerline-fonts/master/Monaco/Monaco%20for%20Powerline.otf
fi

exit 0