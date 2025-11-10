# TeslaMate 快速参考

## 🚀 快速部署（3 步完成）

```bash
# 1. 上传并赋予执行权限
chmod +x deploy-teslamate.sh

# 2. 运行部署脚本
sudo bash deploy-teslamate.sh

# 3. 按提示输入配置信息
# - 域名: pro.evpb.top (回车使用默认)
# - TeslaMate 路径: /tesla (回车使用默认)
# - Grafana 路径: /grafana (回车使用默认)
# - 用户名: 自定义
# - 密码: 设置强密码
```

---

## 📱 访问地址

| 服务 | 地址 | 说明 |
|------|------|------|
| **TeslaMate** | `https://pro.evpb.top/tesla` | 主界面，管理车辆 |
| **Grafana** | `https://pro.evpb.top/grafana` | 数据可视化仪表板 |

**登录凭据**: 部署时设置的用户名和密码

---

## 🔧 常用命令

### 服务管理

```bash
# 进入工作目录
cd /opt/teslamate

# 查看状态
docker compose ps

# 查看日志
docker compose logs -f

# 重启服务
docker compose restart

# 停止服务
docker compose down

# 启动服务
docker compose up -d
```

### 单独管理服务

```bash
cd /opt/teslamate

# 重启 TeslaMate
docker compose restart teslamate

# 重启 Grafana
docker compose restart grafana

# 重启数据库
docker compose restart database

# 查看特定服务日志
docker compose logs -f teslamate
```

### 系统管理

```bash
# 查看内存使用
free -h
docker stats

# 查看磁盘使用
df -h

# 查看 Caddy 状态
systemctl status caddy

# 重启 Caddy
systemctl restart caddy
```

---

## 🔐 安全配置

### 当前安全措施

✅ **HTTP Basic Auth** - 双重认证保护  
✅ **HTTPS 加密** - Let's Encrypt SSL 证书  
✅ **路径隔离** - 独立访问路径  
✅ **容器隔离** - Docker 容器安全  
✅ **本地端口** - 仅 localhost 可访问  

### 访问流程

```
用户访问 → HTTPS 加密 → HTTP Basic Auth → Caddy 反向代理 → TeslaMate 容器
```

---

## 📊 配置文件位置

| 文件 | 路径 | 说明 |
|------|------|------|
| **Docker Compose** | `/opt/teslamate/docker-compose.yml` | 容器配置 |
| **环境变量** | `/opt/teslamate/.env` | 密码和密钥 |
| **Caddy 配置** | `/etc/caddy/Caddyfile` | 反向代理配置 |
| **Caddy 日志** | `/var/log/caddy/access.log` | 访问日志 |

---

## 🐛 快速故障排查

### 问题: 无法访问 TeslaMate

```bash
# 1. 检查容器状态
cd /opt/teslamate && docker compose ps

# 2. 检查 Caddy
systemctl status caddy

# 3. 查看日志
docker compose logs teslamate
journalctl -u caddy -n 50
```

### 问题: 内存不足

```bash
# 临时停止 Grafana（节省内存）
cd /opt/teslamate
docker compose stop grafana

# 需要时再启动
docker compose start grafana
```

### 问题: 容器无法启动

```bash
# 查看详细错误
cd /opt/teslamate
docker compose logs

# 完全重启
docker compose down
docker compose up -d
```

---

## 💾 备份与恢复

### 快速备份

```bash
# 备份数据库
cd /opt/teslamate
docker compose exec database pg_dump -U teslamate teslamate > backup_$(date +%Y%m%d).sql

# 备份配置
tar -czf teslamate_backup_$(date +%Y%m%d).tar.gz /opt/teslamate
```

### 恢复数据

```bash
# 恢复数据库
cd /opt/teslamate
cat backup_20250110.sql | docker compose exec -T database psql -U teslamate teslamate
```

---

## 🔄 更新 TeslaMate

```bash
cd /opt/teslamate

# 拉取最新镜像
docker compose pull

# 重启服务
docker compose up -d

# 查看版本
docker compose exec teslamate cat VERSION
```

---

## 📈 性能监控

### 查看资源使用

```bash
# 实时监控
docker stats

# 查看内存
free -h

# 查看磁盘
df -h

# 查看数据库大小
cd /opt/teslamate
docker compose exec database psql -U teslamate -d teslamate -c "SELECT pg_size_pretty(pg_database_size('teslamate'));"
```

### 清理优化

```bash
# 清理 Docker 缓存
docker system prune -a

# 清理旧数据（保留 6 个月）
cd /opt/teslamate
docker compose exec database psql -U teslamate -d teslamate -c "DELETE FROM positions WHERE date < NOW() - INTERVAL '6 months';"

# 清理日志
sudo truncate -s 0 /var/log/caddy/access.log
```

---

## 🔑 重要信息

### 查看配置

```bash
# 查看所有配置（包含密码）
cat /opt/teslamate/.env

# 查看访问地址
grep -E "DOMAIN|PATH" /opt/teslamate/.env
```

### 修改密码

```bash
# 修改 HTTP Basic Auth 密码需要：
# 1. 重新生成密码哈希
docker run --rm caddy:latest caddy hash-password --plaintext "新密码"

# 2. 编辑 Caddyfile
sudo nano /etc/caddy/Caddyfile

# 3. 重启 Caddy
sudo systemctl restart caddy
```

---

## 📞 获取帮助

### 查看日志

```bash
# TeslaMate 日志
cd /opt/teslamate && docker compose logs -f teslamate

# Caddy 日志
journalctl -u caddy -f

# 系统日志
journalctl -xe
```

### 官方资源

- 📚 文档: https://docs.teslamate.org
- 💬 讨论: https://github.com/teslamate-org/teslamate/discussions
- 🐛 问题: https://github.com/teslamate-org/teslamate/issues

---

## ⚡ 快速命令速查

```bash
# 一键重启所有服务
cd /opt/teslamate && docker compose restart && systemctl restart caddy

# 一键查看所有日志
cd /opt/teslamate && docker compose logs --tail=50

# 一键检查状态
cd /opt/teslamate && docker compose ps && systemctl status caddy

# 一键备份
cd /opt/teslamate && docker compose exec database pg_dump -U teslamate teslamate > backup_$(date +%Y%m%d).sql

# 一键更新
cd /opt/teslamate && docker compose pull && docker compose up -d
```

---

## 🎯 首次使用流程

1. **访问 TeslaMate**: `https://pro.evpb.top/tesla`
2. **输入 HTTP Basic Auth 凭据**
3. **使用 Tesla 账号登录**
4. **授权访问车辆数据**
5. **等待数据开始收集**
6. **访问 Grafana 查看仪表板**: `https://pro.evpb.top/grafana`
7. **Grafana 默认密码**: admin/admin（首次登录需修改）

---

## ⚠️ 注意事项

- ✅ 所有数据仅您可见（HTTP Basic Auth 保护）
- ✅ 数据存储在您的 VPS 上
- ✅ 不会与第三方共享数据
- ⚠️ 定期备份数据库
- ⚠️ 监控内存使用（VPS 内存有限）
- ⚠️ 保管好 .env 文件中的密钥

---

**祝您使用愉快！** 🚗⚡

