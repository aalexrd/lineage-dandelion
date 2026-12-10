#!/system/bin/sh
# Re-apply the recovery brightness after the panel has resumed (see init.recovery.mt6765.rc).
BL=/sys/class/leds/lcd-backlight/brightness
sleep 3
b=$(cat $BL)
[ "$b" -gt 0 ] 2>/dev/null || b=1023
echo 0 > $BL
echo $b > $BL
