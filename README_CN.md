# TeslaMate 一键部署脚本使用说明

## 📖 脚本功能

这是一个功能完整的 TeslaMate 部署和管理脚本，支持：

- ✅ **一键安装** - 自动安装 Docker、TeslaMate 及所有依赖
- ✅ **安全配置** - HTTP Basic Auth + HTTPS 加密
- ✅ **服务管理** - 重启、升级、查看状态
- ✅ **数据备份** - 自动备份数据库
- ✅ **日志查看** - 实时查看服务日志
- ✅ **与现有服务共存** - 不影响您的 V2Ray 配置

---

## 🚀 快速开始

### 1. 上传脚本到 VPS

```bash
# 方法 1: 使用 scp 上传
scp deploy-teslamate.sh root@your-vps-ip:/root/

# 方法 2: 直接在 VPS 上创建
nano deploy-teslamate.sh
# 粘贴脚本内容，Ctrl+X 保存
```

### 2. 赋予执行权限

```bash
chmod +x deploy-teslamate.sh
```

### 3. 首次安装

```bash
sudo bash deploy-teslamate.sh install
```

按提示输入配置信息即可！

---

## 📋 所有可用命令

### 查看帮助

```bash
sudo bash deploy-teslamate.sh help
```

### 安装 TeslaMate（首次部署）

```bash
sudo bash deploy-teslamate.sh install
```

**说明**: 
- 自动检查系统要求
- 安装 Docker 和 Docker Compose
- 配置 TeslaMate 和 Grafana
- 更新 Caddy 配置
- 启动所有服务

**需要输入**:
- 域名（默认: pro.evpb.top）
- TeslaMate 访问路径（默认: /tesla）
- Grafana 访问路径（默认: /grafana）
- 访问用户名（建议自定义）
- 访问密码（设置强密码）

---

### 重启服务

```bash
sudo bash deploy-teslamate.sh restart
```

**说明**: 
- 停止所有 TeslaMate 容器
- 重新启动所有服务
- 显示服务状态和访问地址

**使用场景**:
- 修改配置后需要重启
- 服务出现异常需要重启
- 系统重启后服务未自动启动

---

### 升级 TeslaMate

```bash
sudo bash deploy-teslamate.sh upgrade
```

**说明**: 
- 自动备份当前配置
- 拉取最新 Docker 镜像
- 重启服务应用更新
- 显示新版本信息

**特点**:
- ✅ 自动保留数据和配置
- ✅ 升级前自动备份
- ✅ 无需手动操作

**建议**: 升级前先备份数据库

```bash
sudo bash deploy-teslamate.sh backup
```

---

### 查看服务状态

```bash
sudo bash deploy-teslamate.sh status
```

**显示内容**:
- Docker 容器运行状态
- 资源使用情况（CPU、内存）
- Caddy 服务状态
- 访问地址和凭据

---

### 查看服务日志

```bash
sudo bash deploy-teslamate.sh logs
```

**说明**: 
- 显示最近 50 行日志
- 实时跟踪新日志
- 按 Ctrl+C 退出

**使用场景**:
- 排查服务异常
- 查看 Tesla API 连接状态
- 监控数据收集情况

---

### 备份数据库

```bash
sudo bash deploy-teslamate.sh backup
```

**说明**: 
- 导出 PostgreSQL 数据库
- 自动压缩备份文件
- 保存到 `/opt/teslamate/backups/`
- 显示备份文件大小

**备份文件命名**: `teslamate_backup_YYYYMMDD_HHMMSS.sql.gz`

**建议**: 
- 每周备份一次
- 升级前必须备份
- 定期下载备份到本地

---

## 🔧 使用示例

### 完整部署流程

```bash
# 1. 上传脚本
scp deploy-teslamate.sh root@your-vps-ip:/root/

# 2. 登录 VPS
ssh root@your-vps-ip

# 3. 赋予执行权限
chmod +x deploy-teslamate.sh

# 4. 运行安装
sudo bash deploy-teslamate.sh install

# 5. 按提示输入配置
# - 域名: pro.evpb.top (回车)
# - TeslaMate 路径: /tesla (回车)
# - Grafana 路径: /grafana (回车)
# - 用户名: myusername
# - 密码: ********

# 6. 等待安装完成（约 5-10 分钟）

# 7. 访问 TeslaMate
# 打开浏览器: https://pro.evpb.top/tesla
```

---

### 日常维护

```bash
# 每周备份数据
sudo bash deploy-teslamate.sh backup

# 查看服务状态
sudo bash deploy-teslamate.sh status

# 查看日志（排查问题）
sudo bash deploy-teslamate.sh logs

# 重启服务（如果需要）
sudo bash deploy-teslamate.sh restart
```

---

### 升级流程

```bash
# 1. 备份数据（重要！）
sudo bash deploy-teslamate.sh backup

# 2. 升级到最新版本
sudo bash deploy-teslamate.sh upgrade

# 3. 查看服务状态
sudo bash deploy-teslamate.sh status

# 4. 访问 TeslaMate 验证
# https://pro.evpb.top/tesla
```

---

## 📱 如何使用 TeslaMate

### 首次登录

1. **访问 TeslaMate**
   ```
   https://pro.evpb.top/tesla
   ```

2. **输入 HTTP Basic Auth 凭据**
   - 用户名: 安装时设置的用户名
   - 密码: 安装时设置的密码

3. **登录 Tesla 账号**
   - 使用您的 Tesla 账号和密码
   - 授权 TeslaMate 访问车辆数据

4. **开始使用**
   - TeslaMate 会自动开始收集数据
   - 数据会实时显示在界面上

---

### 查看数据仪表板

1. **访问 Grafana**
   ```
   https://pro.evpb.top/grafana
   ```

2. **输入 HTTP Basic Auth 凭据**
   - 用户名: 安装时设置的用户名
   - 密码: 安装时设置的密码

3. **登录 Grafana**
   - 默认用户名: `admin`
   - 默认密码: `admin`
   - 首次登录会要求修改密码

4. **浏览仪表板**
   - 点击左侧菜单 → Dashboards
   - 选择您想查看的仪表板
   - 例如: Battery Health, Charges, Drives 等

---

## 🔄 如何重启服务

### 方法 1: 使用管理脚本（推荐）

```bash
sudo bash deploy-teslamate.sh restart
```

**优点**: 
- 一键完成
- 自动检查状态
- 显示访问信息

---

### 方法 2: 使用 Docker Compose

```bash
# 重启所有服务
cd /opt/teslamate
docker compose restart

# 重启特定服务
docker compose restart teslamate  # 只重启 TeslaMate
docker compose restart grafana    # 只重启 Grafana
docker compose restart database   # 只重启数据库
```

---

### 方法 3: 完全停止后重启

```bash
cd /opt/teslamate
docker compose down    # 停止所有服务
docker compose up -d   # 启动所有服务
```

---

## ⬆️ 如何升级 TeslaMate

### 方法 1: 使用管理脚本（推荐）

```bash
# 1. 备份数据
sudo bash deploy-teslamate.sh backup

# 2. 升级
sudo bash deploy-teslamate.sh upgrade
```

**自动完成**:
- ✅ 备份配置文件
- ✅ 拉取最新镜像
- ✅ 重启服务
- ✅ 显示版本信息

---

### 方法 2: 手动升级

```bash
cd /opt/teslamate

# 1. 备份配置
cp docker-compose.yml docker-compose.yml.backup

# 2. 拉取最新镜像
docker compose pull

# 3. 停止服务
docker compose down

# 4. 启动新版本
docker compose up -d

# 5. 查看版本
docker compose exec teslamate cat VERSION
```

---

## 💾 如何备份数据

### 自动备份（推荐）

```bash
sudo bash deploy-teslamate.sh backup
```

**备份内容**:
- PostgreSQL 数据库完整导出
- 自动压缩为 .sql.gz 格式
- 保存到 `/opt/teslamate/backups/`

---

### 手动备份

```bash
cd /opt/teslamate

# 备份数据库
docker compose exec database pg_dump -U teslamate teslamate > backup_$(date +%Y%m%d).sql

# 压缩备份
gzip backup_$(date +%Y%m%d).sql

# 备份配置文件
tar -czf config_backup_$(date +%Y%m%d).tar.gz docker-compose.yml .env
```

---

### 下载备份到本地

```bash
# 从 VPS 下载备份文件
scp root@your-vps-ip:/opt/teslamate/backups/teslamate_backup_*.sql.gz ./
```

---

## 🐛 故障排查

### 问题 1: 无法访问 TeslaMate

```bash
# 1. 查看服务状态
sudo bash deploy-teslamate.sh status

# 2. 查看日志
sudo bash deploy-teslamate.sh logs

# 3. 检查 Caddy
systemctl status caddy

# 4. 重启服务
sudo bash deploy-teslamate.sh restart
```

---

### 问题 2: 容器无法启动

```bash
# 查看详细日志
cd /opt/teslamate
docker compose logs

# 重启容器
docker compose down
docker compose up -d
```

---

### 问题 3: 内存不足

```bash
# 查看内存使用
free -h
docker stats

# 临时停止 Grafana（节省内存）
cd /opt/teslamate
docker compose stop grafana

# 需要时再启动
docker compose start grafana
```

---

## 📞 获取帮助

### 查看配置信息

```bash
cat /opt/teslamate/.env
```

### 查看访问地址

```bash
sudo bash deploy-teslamate.sh status
```

### 官方文档

- TeslaMate: https://docs.teslamate.org
- GitHub: https://github.com/teslamate-org/teslamate

---

## ⚠️ 重要提示

1. **保管好凭据**
   - HTTP Basic Auth 用户名和密码
   - 配置文件 `/opt/teslamate/.env`

2. **定期备份**
   - 建议每周备份一次
   - 升级前必须备份

3. **监控资源**
   - VPS 内存有限（2GB）
   - 定期检查内存使用情况

4. **网络要求**
   - 需要访问 Tesla API
   - 确保网络连接稳定

---

## 🎉 完成

现在您可以轻松管理 TeslaMate 了！

**常用命令速记**:
```bash
sudo bash deploy-teslamate.sh install   # 安装
sudo bash deploy-teslamate.sh restart   # 重启
sudo bash deploy-teslamate.sh upgrade   # 升级
sudo bash deploy-teslamate.sh status    # 状态
sudo bash deploy-teslamate.sh logs      # 日志
sudo bash deploy-teslamate.sh backup    # 备份
sudo bash deploy-teslamate.sh help      # 帮助
```

祝您使用愉快！🚗⚡

