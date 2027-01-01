# Runs on the NAC, sent over SSH by ./netcheck: nothing is copied there. It only reads.
# Everything is inside a function called on the last line, so that a script cut on the way does nothing.

read_all() {
    LC_ALL=C; PATH=/usr/sbin:/usr/bin:/sbin:/bin:$PATH; export LC_ALL PATH

    # BusyBox 1.21 (the NAC) wants "timeout -t SECONDS", newer ones "timeout SECONDS"
    if timeout -t 2 true 2>/dev/null; then LIMIT="timeout -t"
    elif timeout 2 true 2>/dev/null; then LIMIT="timeout"
    else LIMIT=""; fi

    # A section: a title, then lines starting with a space, so that no content can pass for a title.
    section() { echo "## $1"; shift; "$@" 2>&1 | sed 's/^/ /'; }

    # An empty answer and a command that failed must not look the same.
    checked() { "$@" && echo "read ok"; }

    # A call on the system bus: 2 s to answer, and killed after 4 s whatever happens.
    call() { $LIMIT 4 dbus-send --system --print-reply --reply-timeout=2000 --dest="$1" "$2" "$3" $4; }

    # A bus name can be a service that D-Bus would start when called. So ask who holds the name, and call
    # that process by its own address (":1.23"), which can start nothing.
    owner() {
        call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.GetNameOwner "string:$1" 2>&1 |
            sed -n -e 's/^ *string "\(:[0-9][0-9]*\.[0-9][0-9]*\)"$/\1/p' -e 's/^Error .*NameHasNoOwner.*/absent/p'
    }

    system() {
        sed -n 's/^VERSION_ID="*\([^"]*\)"*$/firmware \1/p' /etc/os-release
        read -r up rest < /proc/uptime && echo "uptime $up"
        read -r load rest < /proc/loadavg && echo "load $load"
    }

    box_traces() {
        [ -e /run/user/atb/atb_conditional_start ] && echo "mark yes"      # holds the box's MAC address: not read
        [ -r /run/user/atbcn/atb_usb.env ] && read -r name < /run/user/atbcn/atb_usb.env &&
            echo "interface ${name#*=}"     # "NAME", or "USB_ATB_PORT=NAME" for the Chinese box
        for d in /sys/bus/usb/devices/*; do
            [ -r "$d/idProduct" ] && [ -r "$d/product" ] || continue
            read -r id < "$d/idProduct"; read -r product < "$d/product"
            case "$product/$id" in
                "PSA PEUGEOT CITROEN/0201"|"PSA PEUGEOT CITROEN/01"[01][0-9]|"PSA PEUGEOT CITROEN/0120"|"ATB2 Composite Gadget/ffff") echo "usb $id" ;;
            esac
        done
        # MQTT connections made from another machine to the NAC's broker (port 1883 = 075B)
        cat /proc/net/tcp /proc/net/tcp6 2>/dev/null |
            awk '$2 ~ /:075B$/ && $4 == "01" { split($2, a, ":"); split($3, b, ":"); if (a[1] != b[1]) n++ } END { print "mqtt " n + 0 }'
    }

    interfaces() {
        for n in /sys/class/net/*; do
            i=${n##*/}; state=; link=; rx=; tx=; kind=other
            { read -r state < $n/operstate; read -r link < $n/carrier
              read -r rx < $n/statistics/rx_bytes; read -r tx < $n/statistics/tx_bytes; } 2>/dev/null
            [ -d $n/wireless ] || [ -e $n/phy80211 ] && kind=wifi
            echo "$i $kind ${state:--} ${link:--} ${rx:--} ${tx:--}"
        done
    }

    section system system
    section box_traces box_traces
    section interfaces interfaces
    section addresses checked ip addr
    section routes checked ip route
    section rules checked ip rule
    section dns checked sed -n 's/^nameserver[ 	]*//p' /etc/resolv.conf
    section wireless cat /proc/net/wireless

    if [ -z "$LIMIT" ]; then
        echo "## no_limit"           # no way to bound a call: make none
    else
        box=$(owner com.contiautomotive.TelematicBox.Manager)
        section box_service echo "${box:-no answer}"
        case "$box" in :*)
            for get in getPresenceStatus getATBType getConnectionStatus getBusyStatus getConnectionProperties; do
                answer=$(call "$box" /TelematicBoxManagerObj "com.contiautomotive.TelematicBox.Manager.$get" 2>&1)
                section "box.$get" echo "${answer:-no answer}"
                case "$answer" in ""|*NoReply*|*Timeout*|*Disconnected*) break ;; esac     # do not insist
            done ;;
        esac
        con=$(owner net.connman)
        section connman_service echo "${con:-no answer}"
        case "$con" in :*)
            section connman.services call "$con" / net.connman.Manager.GetServices ;;
        esac
    fi
    echo "## end"
}

# One small request through ONE interface, only for ./netcheck --test. "ping -I NAME" ties it to that interface.
test_one() {
    LC_ALL=C; PATH=/usr/sbin:/usr/bin:/sbin:/bin:$PATH; export LC_ALL PATH
    i=$1; n=/sys/class/net/$1
    refuse() { echo "## refused"; echo " $1"; echo "## end"; }
    case "$i" in ""|*[!A-Za-z0-9_.-]*|lo|usb*|eth*) refuse name; return ;; esac
    [ -d "$n" ] || { refuse gone; return; }
    # Checked again here, just before sending. Only a Wi-Fi card or a Bluetooth link, and never the telematics box.
    [ -d "$n/wireless" ] || [ -e "$n/phy80211" ] || case "$i" in bnep*) ;; *) refuse kind; return ;; esac
    box=; [ -r /run/user/atbcn/atb_usb.env ] && read -r box < /run/user/atbcn/atb_usb.env
    [ "$i" = "${box#*=}" ] && { refuse box; return; }
    d=$(readlink -f "$n/device")
    while [ -n "$d" ] && [ "$d" != / ]; do
        if [ -r "$d/product" ]; then
            read -r product < "$d/product"
            case "$product" in "PSA PEUGEOT CITROEN"*|ATB*) refuse box; return ;; esac
        fi
        d=${d%/*}
    done
    # BusyBox carries on without the tie if it cannot make it. Make sure, on this machine only, that it does try.
    case "$(ping -c 1 -W 1 -w 1 -I nosuchif 127.0.0.1 2>&1)" in *nosuchif*) ;; *) refuse tie; return ;; esac
    echo "## ping"
    ping -c 5 -W 2 -w 12 -I "$i" 1.1.1.1 2>&1 | sed 's/^/ /'
    echo "## end"
}

[ "${1:-}" = test ] && { test_one "${2:-}" </dev/null; exit 0; }; read_all </dev/null; exit 0
