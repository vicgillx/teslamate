# TeslaMate 命令速查表

## 🚀 管理脚本命令

```bash
# 查看帮助
sudo bash deploy-teslamate.sh help

# 首次安装
sudo bash deploy-teslamate.sh install

# 重启服务
sudo bash deploy-teslamate.sh restart

# 升级版本
sudo bash deploy-teslamate.sh upgrade

# 查看状态
sudo bash deploy-teslamate.sh status

# 查看日志
sudo bash deploy-teslamate.sh logs

# 备份数据
sudo bash deploy-teslamate.sh backup
```

---

## 🔧 Docker Compose 命令

```bash
# 进入工作目录
cd /opt/teslamate

# 查看容器状态
docker compose ps

# 查看日志（实时）
docker compose logs -f

# 查看特定服务日志
docker compose logs -f teslamate
docker compose logs -f grafana
docker compose logs -f database

# 重启所有服务
docker compose restart

# 重启特定服务
docker compose restart teslamate
docker compose restart grafana
docker compose restart database

# 停止所有服务
docker compose down

# 启动所有服务
docker compose up -d

# 停止特定服务
docker compose stop grafana

# 启动特定服务
docker compose start grafana

# 拉取最新镜像
docker compose pull

# 查看资源使用
docker stats
```

---

## 📊 系统监控命令

```bash
# 查看内存使用
free -h

# 查看磁盘使用
df -h

# 查看容器资源使用
docker stats

# 查看端口监听
sudo ss -tulpn | grep -E ':(80|443|4000|3000)'

# 查看 Caddy 状态
systemctl status caddy

# 查看 Caddy 日志
journalctl -u caddy -n 50
```

---

## 💾 备份与恢复

```bash
# 自动备份（推荐）
sudo bash deploy-teslamate.sh backup

# 手动备份数据库
cd /opt/teslamate
docker compose exec database pg_dump -U teslamate teslamate > backup_$(date +%Y%m%d).sql

# 压缩备份
gzip backup_$(date +%Y%m%d).sql

# 查看备份文件
ls -lh /opt/teslamate/backups/

# 下载备份到本地
scp root@your-vps-ip:/opt/teslamate/backups/teslamate_backup_*.sql.gz ./

# 恢复数据库
cd /opt/teslamate
cat backup.sql | docker compose exec -T database psql -U teslamate teslamate
```

---

## 🔄 升级流程

```bash
# 方法 1: 使用脚本（推荐）
sudo bash deploy-teslamate.sh backup   # 先备份
sudo bash deploy-teslamate.sh upgrade  # 再升级

# 方法 2: 手动升级
cd /opt/teslamate
docker compose pull
docker compose down
docker compose up -d

# 查看版本
docker compose exec teslamate cat VERSION
```

---

## 🔍 故障排查

```bash
# 查看所有服务状态
sudo bash deploy-teslamate.sh status

# 查看详细日志
sudo bash deploy-teslamate.sh logs

# 查看特定容器日志
cd /opt/teslamate
docker compose logs teslamate
docker compose logs database
docker compose logs grafana

# 检查容器是否运行
docker compose ps

# 重启所有服务
sudo bash deploy-teslamate.sh restart

# 完全重启
cd /opt/teslamate
docker compose down
docker compose up -d

# 查看 Caddy 错误
journalctl -u caddy -n 100

# 手动启动 Caddy 查看错误
sudo caddy run --config /etc/caddy/Caddyfile
```

---

## 🧹 清理与优化

```bash
# 清理 Docker 缓存
docker system prune -a

# 清理旧数据（保留 6 个月）
cd /opt/teslamate
docker compose exec database psql -U teslamate -d teslamate -c "DELETE FROM positions WHERE date < NOW() - INTERVAL '6 months';"

# 清理 Caddy 日志
sudo truncate -s 0 /var/log/caddy/access.log

# 查看数据库大小
cd /opt/teslamate
docker compose exec database psql -U teslamate -d teslamate -c "SELECT pg_size_pretty(pg_database_size('teslamate'));"

# 优化数据库
docker compose exec database psql -U teslamate -d teslamate -c "VACUUM ANALYZE;"
```

---

## 📝 配置文件位置

```bash
# Docker Compose 配置
/opt/teslamate/docker-compose.yml

# 环境变量（密码、密钥）
/opt/teslamate/.env

# Caddy 配置
/etc/caddy/Caddyfile

# Caddy 日志
/var/log/caddy/access.log

# 备份目录
/opt/teslamate/backups/
```

---

## 🔐 查看配置信息

```bash
# 查看所有配置
cat /opt/teslamate/.env

# 查看访问地址
grep -E "DOMAIN|PATH" /opt/teslamate/.env

# 查看数据库密码
grep DB_PASS /opt/teslamate/.env

# 查看加密密钥
grep ENCRYPTION_KEY /opt/teslamate/.env
```

---

## 🌐 访问地址

```bash
# TeslaMate Web 界面
https://pro.evpb.top/tesla

# Grafana 仪表板
https://pro.evpb.top/grafana

# 测试 HTTP 重定向
curl -I http://pro.evpb.top

# 测试 HTTPS
curl -I https://pro.evpb.top/tesla
```

---

## 🔧 Caddy 管理

```bash
# 查看 Caddy 状态
systemctl status caddy

# 重启 Caddy
systemctl restart caddy

# 停止 Caddy
systemctl stop caddy

# 启动 Caddy
systemctl start caddy

# 验证配置
caddy validate --config /etc/caddy/Caddyfile

# 格式化配置
caddy fmt --overwrite /etc/caddy/Caddyfile

# 查看 Caddy 日志
journalctl -u caddy -f

# 手动运行 Caddy（调试）
sudo caddy run --config /etc/caddy/Caddyfile
```

---

## 📱 首次使用流程

```bash
# 1. 安装
sudo bash deploy-teslamate.sh install

# 2. 访问 TeslaMate
# 浏览器打开: https://pro.evpb.top/tesla

# 3. 输入 HTTP Basic Auth 凭据
# 用户名: 安装时设置的用户名
# 密码: 安装时设置的密码

# 4. 登录 Tesla 账号
# 使用 Tesla 账号授权

# 5. 查看 Grafana
# 浏览器打开: https://pro.evpb.top/grafana
# Grafana 默认: admin/admin
```

---

## ⚡ 快捷操作

```bash
# 一键重启所有服务
cd /opt/teslamate && docker compose restart && systemctl restart caddy

# 一键查看所有日志
cd /opt/teslamate && docker compose logs --tail=50

# 一键检查状态
cd /opt/teslamate && docker compose ps && systemctl status caddy --no-pager

# 一键备份
sudo bash deploy-teslamate.sh backup

# 一键升级
sudo bash deploy-teslamate.sh backup && sudo bash deploy-teslamate.sh upgrade

# 查看实时资源使用
watch -n 1 'free -h && echo "" && docker stats --no-stream'
```

---

## 🆘 紧急情况

```bash
# 服务无响应 - 强制重启
cd /opt/teslamate
docker compose down --remove-orphans
docker compose up -d

# 内存不足 - 临时停止 Grafana
docker compose stop grafana

# 数据库损坏 - 恢复备份
cd /opt/teslamate
docker compose down
# 删除数据卷
docker volume rm teslamate_teslamate-db
# 重新启动
docker compose up -d
# 恢复备份
cat backup.sql | docker compose exec -T database psql -U teslamate teslamate

# Caddy 无法启动 - 检查配置
sudo caddy validate --config /etc/caddy/Caddyfile
sudo caddy run --config /etc/caddy/Caddyfile

# 完全重置（谨慎！）
cd /opt/teslamate
docker compose down -v  # 删除所有数据
rm -rf /opt/teslamate
# 重新安装
sudo bash deploy-teslamate.sh install
```

---

## 📊 性能监控

```bash
# 实时监控容器资源
docker stats

# 查看内存使用
free -h

# 查看磁盘使用
df -h

# 查看数据库大小
cd /opt/teslamate
docker compose exec database psql -U teslamate -d teslamate -c "SELECT pg_size_pretty(pg_database_size('teslamate'));"

# 查看表大小
docker compose exec database psql -U teslamate -d teslamate -c "SELECT schemaname, tablename, pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size FROM pg_tables WHERE schemaname = 'public' ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC LIMIT 10;"

# 查看数据库连接数
docker compose exec database psql -U teslamate -d teslamate -c "SELECT count(*) FROM pg_stat_activity;"
```

---

## 🔑 密码管理

```bash
# 查看当前密码
cat /opt/teslamate/.env

# 修改 HTTP Basic Auth 密码
# 1. 生成新密码哈希
docker run --rm caddy:latest caddy hash-password --plaintext "新密码"

# 2. 编辑 Caddyfile
sudo nano /etc/caddy/Caddyfile
# 替换 basicauth 中的密码哈希

# 3. 重启 Caddy
sudo systemctl restart caddy

# 修改 Grafana 密码
# 登录 Grafana 后在设置中修改
```

---

## 📞 获取帮助

```bash
# 脚本帮助
sudo bash deploy-teslamate.sh help

# 查看配置
cat /opt/teslamate/.env

# 查看日志
sudo bash deploy-teslamate.sh logs

# 官方文档
# https://docs.teslamate.org
```

---

**保存此文件以便快速查找命令！** 📋

