#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE}")";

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
    zoom bambu-studio claude chatgpt logi-options+ logitech-g-hub insta360-link-controller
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

  # Swap Control and Command on all keyboards (left and right), now and at every login
  keymap='{"UserKeyMapping":[
    {"HIDKeyboardModifierMappingSrc":0x7000000E0,"HIDKeyboardModifierMappingDst":0x7000000E3},
    {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E0},
    {"HIDKeyboardModifierMappingSrc":0x7000000E4,"HIDKeyboardModifierMappingDst":0x7000000E7},
    {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E4}
  ]}'
  hidutil property --set "$keymap" >/dev/null
  mkdir -p ~/Library/LaunchAgents
  cat > ~/Library/LaunchAgents/com.sysless.swap-ctrl-cmd.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.sysless.swap-ctrl-cmd</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>$(echo "$keymap" | tr -d ' \n')</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
PLIST

  # Remove the default apps from the Dock (first run only, so later Dock changes are kept)
  if [ "$(defaults read com.sysless.dotfiles dock-cleared 2>/dev/null)" != "1" ]; then
    defaults write com.apple.dock persistent-apps -array
    killall Dock
    defaults write com.sysless.dotfiles dock-cleared -bool true
  fi

  # TODO: install powerline fonts
  # TODO: change default browser
  # TODO: sound icon
  # TODO: bluetooth icon
  # TODO: disable spotlight
  # TODO: install kensington works
elif [ `uname` == "Linux" ]; then
  # Linux?
	[ ! -f ~/.fonts/Monaco\ for\ Powerline.otf ] && wget -P ~/.fonts/ https://raw.githubusercontent.com/supermarin/powerline-fonts/master/Monaco/Monaco%20for%20Powerline.otf
fi

exit 0