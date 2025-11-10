# TeslaMate 部署指南

## 📋 部署前准备

### 系统要求
- **操作系统**: Ubuntu 22.04 x86_64
- **内存**: 至少 2GB RAM（您的 VPS 刚好满足）
- **磁盘**: 至少 10GB 可用空间
- **网络**: 需要能访问 Docker Hub 和 Tesla API

### 域名要求
- 确保域名 `pro.evpb.top` 已解析到您的 VPS IP
- 检查命令: `dig pro.evpb.top +short`

### 端口要求
- 80 (HTTP)
- 443 (HTTPS)
- 确保防火墙已开放这些端口

---

## 🚀 一键部署

### 步骤 1: 上传脚本到 VPS

```bash
# 方法 1: 使用 scp 上传
scp deploy-teslamate.sh root@your-vps-ip:/root/

# 方法 2: 直接在 VPS 上创建
nano deploy-teslamate.sh
# 粘贴脚本内容，保存退出
```

### 步骤 2: 赋予执行权限

```bash
chmod +x deploy-teslamate.sh
```

### 步骤 3: 运行部署脚本

```bash
sudo bash deploy-teslamate.sh
```

### 步骤 4: 按提示输入配置

脚本会询问以下信息：

1. **域名** (默认: pro.evpb.top)
   - 直接回车使用默认值

2. **TeslaMate 访问路径** (默认: /tesla)
   - 推荐使用默认值，或自定义如 `/teslamate`

3. **Grafana 访问路径** (默认: /grafana)
   - 推荐使用默认值

4. **访问用户名** (默认: admin)
   - 建议修改为您自己的用户名

5. **访问密码**
   - 设置一个强密码，需要输入两次确认

---

## 🔐 安全特性

### 1. HTTP Basic Auth 认证
- 所有访问都需要用户名和密码
- 密码使用 bcrypt 加密存储
- 防止未授权访问

### 2. 路径隔离
- TeslaMate 在独立路径 `/tesla` 下
- Grafana 在独立路径 `/grafana` 下
- 与现有 V2Ray 配置不冲突

### 3. HTTPS 加密
- 自动申请 Let's Encrypt SSL 证书
- 所有数据传输加密

### 4. 容器隔离
- 所有服务运行在 Docker 容器中
- 仅暴露必要端口到 localhost
- 通过 Caddy 反向代理访问

---

## 📱 访问 TeslaMate

### 首次访问

1. **打开浏览器访问**: `https://pro.evpb.top/tesla`

2. **输入 HTTP Basic Auth 凭据**:
   - 用户名: 您设置的用户名
   - 密码: 您设置的密码

3. **登录 Tesla 账号**:
   - 使用您的 Tesla 账号登录
   - 授权 TeslaMate 访问您的车辆数据

4. **开始使用**:
   - TeslaMate 会自动开始收集数据
   - 数据会实时显示在界面上

### 访问 Grafana 仪表板

1. **打开浏览器访问**: `https://pro.evpb.top/grafana`

2. **输入 HTTP Basic Auth 凭据**:
   - 用户名: 您设置的用户名
   - 密码: 您设置的密码

3. **登录 Grafana**:
   - 默认用户名: `admin`
   - 默认密码: `admin`
   - 首次登录会要求修改密码

4. **查看仪表板**:
   - 点击左侧菜单 → Dashboards
   - 选择您想查看的仪表板

---

## 🔧 常用管理命令

### 查看服务状态

```bash
cd /opt/teslamate
docker compose ps
```

### 查看日志

```bash
# 查看所有服务日志
cd /opt/teslamate
docker compose logs -f

# 查看特定服务日志
docker compose logs -f teslamate
docker compose logs -f grafana
docker compose logs -f database
```

### 重启服务

```bash
cd /opt/teslamate
docker compose restart

# 重启特定服务
docker compose restart teslamate
```

### 停止服务

```bash
cd /opt/teslamate
docker compose down
```

### 启动服务

```bash
cd /opt/teslamate
docker compose up -d
```

### 更新 TeslaMate

```bash
cd /opt/teslamate
docker compose pull
docker compose up -d
```

### 备份数据

```bash
# 备份数据库
cd /opt/teslamate
docker compose exec database pg_dump -U teslamate teslamate > backup_$(date +%Y%m%d).sql

# 备份整个配置
tar -czf teslamate_backup_$(date +%Y%m%d).tar.gz /opt/teslamate
```

---

## 🐛 故障排查

### 问题 1: 无法访问 TeslaMate

**检查步骤**:

```bash
# 1. 检查 Docker 容器状态
cd /opt/teslamate
docker compose ps

# 2. 检查 Caddy 状态
systemctl status caddy

# 3. 检查端口监听
sudo ss -tulpn | grep -E ':(80|443|4000|3000)'

# 4. 查看日志
docker compose logs teslamate
journalctl -u caddy -n 50
```

### 问题 2: 容器启动失败

```bash
# 查看详细日志
cd /opt/teslamate
docker compose logs

# 重启容器
docker compose down
docker compose up -d
```

### 问题 3: 内存不足

```bash
# 查看内存使用
free -h
docker stats

# 如果内存不足，可以临时停止 Grafana
docker compose stop grafana

# 需要查看数据时再启动
docker compose start grafana
```

### 问题 4: SSL 证书获取失败

```bash
# 检查域名解析
dig pro.evpb.top +short

# 检查防火墙
sudo ufw status
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# 查看 Caddy 日志
journalctl -u caddy -n 100
```

---

## 📊 性能优化建议

### 1. 内存优化

由于您的 VPS 内存只有 2GB，建议：

```bash
# 编辑 docker-compose.yml，添加内存限制
cd /opt/teslamate
nano docker-compose.yml

# 在每个服务下添加:
# mem_limit: 512m  # TeslaMate
# mem_limit: 256m  # Database
# mem_limit: 256m  # Grafana
```

### 2. 数据库优化

```bash
# 定期清理旧数据（保留最近 6 个月）
docker compose exec database psql -U teslamate -d teslamate -c "DELETE FROM positions WHERE date < NOW() - INTERVAL '6 months';"
```

### 3. 日志清理

```bash
# 清理 Docker 日志
docker system prune -a --volumes

# 清理 Caddy 日志
sudo truncate -s 0 /var/log/caddy/access.log
```

---

## 🔒 安全建议

### 1. 定期更新

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 更新 TeslaMate
cd /opt/teslamate
docker compose pull
docker compose up -d
```

### 2. 修改默认密码

```bash
# 修改 Grafana 密码
# 登录 Grafana 后在设置中修改

# 修改 HTTP Basic Auth 密码
# 需要重新运行部署脚本或手动修改 Caddyfile
```

### 3. 备份配置

```bash
# 定期备份
cp /opt/teslamate/.env /opt/teslamate/.env.backup
```

---

## 📞 获取帮助

### 查看配置信息

```bash
cat /opt/teslamate/.env
```

### 官方文档

- TeslaMate: https://docs.teslamate.org
- Caddy: https://caddyserver.com/docs

### 社区支持

- GitHub Issues: https://github.com/teslamate-org/teslamate/issues
- 论坛: https://github.com/teslamate-org/teslamate/discussions

---

## ⚠️ 重要提示

1. **保管好您的凭据**
   - HTTP Basic Auth 用户名和密码
   - Tesla 账号信息
   - 数据库密码（保存在 .env 文件中）

2. **定期备份数据**
   - 数据库包含您的所有车辆数据
   - 建议每周备份一次

3. **监控资源使用**
   - 定期检查内存和磁盘使用情况
   - 及时清理旧数据

4. **网络要求**
   - TeslaMate 需要持续访问 Tesla API
   - 确保网络连接稳定

---

## 🎉 完成

现在您可以安全地使用 TeslaMate 记录和分析您的 Tesla Model 3 数据了！

祝您使用愉快！🚗⚡

