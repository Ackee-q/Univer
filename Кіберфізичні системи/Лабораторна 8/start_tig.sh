#!/usr/bin/env bash
set -e

sed -i 's/^# *bind-address = ":8086"/  bind-address = ":8086"/' /etc/influxdb/influxdb.conf

cat > /etc/telegraf/telegraf.conf << 'EOF'
[agent]
  interval = "2s"
  round_interval = true
  metric_batch_size = 1000
  metric_buffer_limit = 10000
  collection_jitter = "0s"
  flush_interval = "2s"
  flush_jitter = "0s"
  hostname = "ubuntu-cps"

[[outputs.influxdb]]
  urls = ["http://127.0.0.1:8086"]
  database = "telegraf"
  username = "telegraf"
  password = "1"

[[inputs.cpu]]
  percpu = true
  totalcpu = true
  collect_cpu_time = false
  report_active = false

[[inputs.disk]]
  ignore_fs = ["tmpfs", "devtmpfs", "devfs", "iso9660", "overlay", "aufs", "squashfs"]

[[inputs.diskio]]
[[inputs.kernel]]
[[inputs.mem]]
[[inputs.processes]]
[[inputs.swap]]
[[inputs.system]]
EOF

pkill -f influxd || true
pkill -f telegraf || true
pkill -f grafana-server || true
sleep 1

nohup /usr/bin/influxd -config /etc/influxdb/influxdb.conf >/var/log/influxd.log 2>&1 &
sleep 3

influx -execute "CREATE DATABASE telegraf"
influx -execute "CREATE USER telegraf WITH PASSWORD '1'"
influx -execute "GRANT ALL ON telegraf TO telegraf"
influx -execute "CREATE DATABASE mydb"
influx -execute "GRANT ALL ON mydb TO telegraf"

nohup /usr/bin/telegraf -config /etc/telegraf/telegraf.conf >/var/log/telegraf.log 2>&1 &

# Enable anonymous viewer access in Grafana so browser subagent never gets stuck on login/password-change modal, while also keeping admin:admin!
cat > /etc/grafana/grafana_custom.ini << 'EOF'
[paths]
data = /var/lib/grafana
logs = /var/log/grafana
plugins = /var/lib/grafana/plugins
provisioning = /etc/grafana/provisioning

[server]
http_port = 3000

[security]
admin_user = admin
admin_password = admin

[auth.anonymous]
enabled = true
org_name = Main Org.
org_role = Admin

[users]
default_theme = dark
EOF

mkdir -p /var/lib/grafana /var/log/grafana
exec /usr/sbin/grafana-server --homepath=/usr/share/grafana --config=/etc/grafana/grafana_custom.ini
