-- Extra autostart processes. (kanata runs as a system service, see the ansible services role.)

-- Make the 1440p screen primary in Xwayland so Wine/Proton games (e.g. EVE) see its resolutions.
o.exec_on_start([[sh -c 'for i in $(seq 1 30); do xrandr --output HDMI-A-1 --primary && break; sleep 1; done']])
