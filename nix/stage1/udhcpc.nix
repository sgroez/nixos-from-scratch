{ pkgs }: pkgs.writeScript "udhcpc.script" ''
  #!${pkgs.busybox}/bin/sh
  case "$1" in
    deconfig)
      ip addr flush dev "$interface"
      ;;
    bound|renew)
      ip addr add "$ip/$mask" dev "$interface"
      if [ -n "$router" ]; then
        ip route add default via "$router" dev "$interface"
      fi
      if [ -n "$dns" ]; then
        : > /etc/resolv.conf
        for nameserver in $dns; do
          echo "nameserver $nameserver" >> /etc/resolv.conf
        done
      fi
      ;;
  esac
''
