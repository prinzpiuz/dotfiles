
# Inter: UI font everywhere except code (fontconfig sans-serif, GTK, Qt, dunst,
# fuzzel, sway titles). The variable package names the family "Inter Variable";
# ~/.config/fontconfig/fonts.conf maps "Inter" to it.
APT += fonts-inter-variable
APT += fonts-jetbrains-mono fonts-firacode fonts-noto-color-emoji fonts-powerline

# FiraCode Nerd Font is installed via custom target in Makefile (nerd-fonts),
# which downloads with wget and extracts with unzip
APT += wget unzip
