selection=$(echo -e "all\n$(ls "$HOME/dotfiles/desktops/hyprland/wallpapers/$(cat $HOME/dotfiles/desktops/hyprland/wallpapers/theme.txt)")" | wofi --dmenu --prompt="Select wallpaper style...")

if [ -n "$selection" ]; then
	$HOME/dotfiles/desktops/hyprland/theme/wallpaper/wallpaper_style.sh "$selection"
fi
