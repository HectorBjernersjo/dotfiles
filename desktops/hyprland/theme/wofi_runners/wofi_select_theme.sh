command_file=$HOME/dotfiles/desktops/hyprland/theme/themes.txt

selection=$(cat "$command_file" | wofi --dmenu --prompt="Select Theme:")

if [ -n "$selection" ]; then
	$HOME/dotfiles/desktops/hyprland/theme/theme.sh "$selection"
fi
