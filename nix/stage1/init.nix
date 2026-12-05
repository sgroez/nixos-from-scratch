{ pkgs }:
let
  coldplug = "find /sys -name modalias -exec sort -u {} + 2>/dev/null | xargs -r modprobe -abq 2>/dev/null";
in
pkgs.writeScript "init" ''
  #!${pkgs.busybox}/bin/sh
  export PATH=/bin:/sbin

  #mount virtual filesystems
  mkdir -p /proc /sys /dev /tmp
  mount -t proc proc /proc
  mount -t sysfs sysfs /sys
  mount -t devtmpfs devtmpfs /dev
  exec </dev/console >/dev/console 2>&1

  #load drivers
  ${coldplug}
  sleep 0.2
  ${coldplug}

  #networking
  mkdir -p /etc
  ip link set lo up
  if [ -e /sys/class/net/eth0 ]; then
    ip link set eth0 up
    udhcpc -i eth0 -s /etc/udhcpc.script -b -q
  fi

  #change pid 1 to shell with job control
  exec setsid cttyhack sh
''
