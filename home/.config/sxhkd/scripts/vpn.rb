#!/usr/bin/env ruby

configs = `sudo fd -t f -e conf . /etc/wireguard`
  .lines
  .map { |file| File.basename(file.strip, ".conf") }
  .reject { |name| name == "wg0" }

active = configs.find { |name| system("ip link show #{name} > /dev/null 2>&1") }

unless active
  interface = `printf '%s\n' #{configs.map { |c| "'#{c}'" }.join(' ')} | rofi -dmenu -p "VPN"`.strip

  exit if interface.empty? || !configs.include?(interface)

  system "dunstify -r 104 VPN接続中"
  success = system "sudo wg-quick up #{interface}"
  ip = `curl -4 ifconfig.co`.strip
  notification = success ? "-t 0 VPN有効 #{ip}" : "VPNエラー"
else
  system "sudo wg-quick down #{active}"
  notification = $?.success? ? "VPN無効" : "VPNエラー"
end

exec "dunstify -r 104 #{notification}"
