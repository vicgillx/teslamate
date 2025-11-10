#!/bin/bash

#############################################
# TeslaMate 一键部署和管理脚本
# 适用于 Ubuntu 22.04
# 包含安全配置和 Caddy 反向代理
#
# 使用方法:
#   部署: sudo bash deploy-teslamate.sh install
#   重启: sudo bash deploy-teslamate.sh restart
#   升级: sudo bash deploy-teslamate.sh upgrade
#   帮助: sudo bash deploy-teslamate.sh help
#############################################

set -e  # 遇到错误立即退出

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查是否为 root 用户
check_root() {
    if [ "$EUID" -ne 0 ]; then 
        log_error "请使用 root 权限运行此脚本"
        log_info "使用命令: sudo bash $0"
        exit 1
    fi
}

# 检查系统要求
check_requirements() {
    log_info "检查系统要求..."
    
    # 检查内存
    total_mem=$(free -m | awk '/^Mem:/{print $2}')
    if [ "$total_mem" -lt 1800 ]; then
        log_warn "系统内存只有 ${total_mem}MB，推荐至少 2GB"
        read -p "是否继续安装？(y/n): " continue_install
        if [ "$continue_install" != "y" ]; then
            exit 1
        fi
    else
        log_info "内存检查通过: ${total_mem}MB"
    fi
    
    # 检查磁盘空间
    available_disk=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
    if [ "$available_disk" -lt 10 ]; then
        log_error "磁盘空间不足，至少需要 10GB 可用空间"
        exit 1
    else
        log_info "磁盘空间检查通过: ${available_disk}GB 可用"
    fi
}

# 安装 Docker
install_docker() {
    if command -v docker &> /dev/null; then
        log_info "Docker 已安装: $(docker --version)"
        return
    fi
    
    log_info "安装 Docker..."
    
    # 更新包索引
    apt-get update
    
    # 安装依赖
    apt-get install -y \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # 添加 Docker 官方 GPG 密钥
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    
    # 设置 Docker 仓库
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # 安装 Docker Engine
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    
    # 启动 Docker
    systemctl start docker
    systemctl enable docker
    
    log_info "Docker 安装完成: $(docker --version)"
}

# 配置用户输入
configure_settings() {
    log_info "配置 TeslaMate 设置..."
    echo ""
    
    # 域名
    read -p "请输入您的域名 (默认: pro.evpb.top): " DOMAIN
    DOMAIN=${DOMAIN:-pro.evpb.top}
    
    # TeslaMate 访问路径
    read -p "请输入 TeslaMate 访问路径 (默认: /tesla): " TESLA_PATH
    TESLA_PATH=${TESLA_PATH:-/tesla}
    
    # Grafana 访问路径
    read -p "请输入 Grafana 访问路径 (默认: /grafana): " GRAFANA_PATH
    GRAFANA_PATH=${GRAFANA_PATH:-/grafana}
    
    # HTTP Basic Auth 用户名
    read -p "请输入访问用户名 (默认: admin): " AUTH_USER
    AUTH_USER=${AUTH_USER:-admin}
    
    # HTTP Basic Auth 密码
    while true; do
        read -sp "请输入访问密码: " AUTH_PASS
        echo ""
        read -sp "请再次输入密码: " AUTH_PASS_CONFIRM
        echo ""
        if [ "$AUTH_PASS" = "$AUTH_PASS_CONFIRM" ]; then
            break
        else
            log_error "两次密码不一致，请重新输入"
        fi
    done
    
    # 数据库密码
    DB_PASS=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)
    log_info "已自动生成数据库密码"
    
    # 加密密钥
    ENCRYPTION_KEY=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
    log_info "已自动生成加密密钥"
    
    echo ""
    log_info "配置摘要:"
    echo "  域名: https://${DOMAIN}"
    echo "  TeslaMate 访问地址: https://${DOMAIN}${TESLA_PATH}"
    echo "  Grafana 访问地址: https://${DOMAIN}${GRAFANA_PATH}"
    echo "  访问用户名: ${AUTH_USER}"
    echo ""
    
    read -p "确认以上配置？(y/n): " confirm
    if [ "$confirm" != "y" ]; then
        log_error "用户取消安装"
        exit 1
    fi
}

# 创建 TeslaMate 目录和配置
create_teslamate_config() {
    log_info "创建 TeslaMate 配置..."
    
    # 创建工作目录
    TESLAMATE_DIR="/opt/teslamate"
    mkdir -p "$TESLAMATE_DIR"
    cd "$TESLAMATE_DIR"
    
    # 创建 docker-compose.yml
    cat > docker-compose.yml <<EOF
services:
  teslamate:
    image: teslamate/teslamate:latest
    restart: always
    environment:
      - ENCRYPTION_KEY=${ENCRYPTION_KEY}
      - DATABASE_USER=teslamate
      - DATABASE_PASS=${DB_PASS}
      - DATABASE_NAME=teslamate
      - DATABASE_HOST=database
      - MQTT_HOST=mosquitto
      - TZ=Asia/Shanghai
    ports:
      - 127.0.0.1:4000:4000
    volumes:
      - ./import:/opt/app/import
    cap_drop:
      - all
    depends_on:
      - database
      - mosquitto

  database:
    image: postgres:16-alpine
    restart: always
    environment:
      - POSTGRES_USER=teslamate
      - POSTGRES_PASSWORD=${DB_PASS}
      - POSTGRES_DB=teslamate
      - TZ=Asia/Shanghai
    volumes:
      - teslamate-db:/var/lib/postgresql/data
    shm_size: 256mb

  grafana:
    image: teslamate/grafana:latest
    restart: always
    environment:
      - DATABASE_USER=teslamate
      - DATABASE_PASS=${DB_PASS}
      - DATABASE_NAME=teslamate
      - DATABASE_HOST=database
      - GF_SERVER_ROOT_URL=https://${DOMAIN}${GRAFANA_PATH}
      - GF_SERVER_SERVE_FROM_SUB_PATH=true
      - TZ=Asia/Shanghai
    ports:
      - 127.0.0.1:3000:3000
    volumes:
      - teslamate-grafana-data:/var/lib/grafana
    depends_on:
      - database

  mosquitto:
    image: eclipse-mosquitto:2
    restart: always
    command: mosquitto -c /mosquitto-no-auth.conf
    volumes:
      - mosquitto-conf:/mosquitto/config
      - mosquitto-data:/mosquitto/data

volumes:
  teslamate-db:
  teslamate-grafana-data:
  mosquitto-conf:
  mosquitto-data:
EOF

    log_info "docker-compose.yml 创建完成"
    
    # 保存配置信息
    cat > .env <<EOF
DOMAIN=${DOMAIN}
TESLA_PATH=${TESLA_PATH}
GRAFANA_PATH=${GRAFANA_PATH}
AUTH_USER=${AUTH_USER}
AUTH_PASS=${AUTH_PASS}
DB_PASS=${DB_PASS}
ENCRYPTION_KEY=${ENCRYPTION_KEY}
EOF
    
    chmod 600 .env
    log_info "配置信息已保存到 ${TESLAMATE_DIR}/.env"
}

# 启动 TeslaMate
start_teslamate() {
    log_info "启动 TeslaMate 容器..."
    
    cd "$TESLAMATE_DIR"
    docker compose pull
    docker compose up -d
    
    log_info "等待服务启动..."
    sleep 10
    
    # 检查容器状态
    if docker compose ps | grep -q "Up"; then
        log_info "TeslaMate 容器启动成功"
    else
        log_error "TeslaMate 容器启动失败"
        docker compose logs
        exit 1
    fi
}

# 生成 Caddy 配置
generate_caddy_config() {
    log_info "生成 Caddy 配置..."
    
    # 生成 bcrypt 密码哈希
    HASH_PASS=$(docker run --rm caddy:latest caddy hash-password --plaintext "$AUTH_PASS")
    
    # 备份原配置
    if [ -f /etc/caddy/Caddyfile ]; then
        cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.backup.$(date +%Y%m%d_%H%M%S)
        log_info "已备份原 Caddyfile"
    fi
    
    # 创建新配置
    cat > /etc/caddy/Caddyfile <<EOF
${DOMAIN}:443 {
    # V2Ray WebSocket 代理（保持原有配置）
    handle /vmess-ws* {
        reverse_proxy 127.0.0.1:5054 {
            header_up Upgrade {header.Upgrade}
            header_up Connection {header.Connection}
            header_up Host {host}
            header_up X-Real-IP {remote_host}
            transport http {
                versions 1.1
            }
        }
    }

    # TeslaMate Web 界面（需要认证）
    handle_path ${TESLA_PATH}* {
        basicauth {
            ${AUTH_USER} ${HASH_PASS}
        }
        reverse_proxy 127.0.0.1:4000
    }

    # Grafana 仪表板（需要认证）
    handle_path ${GRAFANA_PATH}* {
        basicauth {
            ${AUTH_USER} ${HASH_PASS}
        }
        reverse_proxy 127.0.0.1:3000
    }

    # 其他路径返回 404（隐藏特征）
    handle {
        respond "Not Found" 404
    }

    tls vicgiljsy@gmail.com
    
    log {
        output file /var/log/caddy/access.log
        format console
    }
}

# HTTP 自动重定向到 HTTPS
:80 {
    redir https://{host}{uri}
}
EOF

    log_info "Caddy 配置已更新"
}

# 重启 Caddy
restart_caddy() {
    log_info "重启 Caddy 服务..."
    
    # 验证配置
    if caddy validate --config /etc/caddy/Caddyfile; then
        log_info "Caddy 配置验证通过"
    else
        log_error "Caddy 配置验证失败"
        exit 1
    fi
    
    # 重启服务
    systemctl restart caddy
    sleep 3
    
    if systemctl is-active --quiet caddy; then
        log_info "Caddy 服务重启成功"
    else
        log_error "Caddy 服务启动失败"
        systemctl status caddy
        exit 1
    fi
}

# 显示安装信息
show_info() {
    echo ""
    echo "=========================================="
    log_info "TeslaMate 安装完成！"
    echo "=========================================="
    echo ""
    echo "📱 访问信息:"
    echo "  TeslaMate: https://${DOMAIN}${TESLA_PATH}"
    echo "  Grafana:   https://${DOMAIN}${GRAFANA_PATH}"
    echo ""
    echo "🔐 登录凭据:"
    echo "  用户名: ${AUTH_USER}"
    echo "  密码: ${AUTH_PASS}"
    echo ""
    echo "📂 安装目录: ${TESLAMATE_DIR}"
    echo "📝 配置文件: ${TESLAMATE_DIR}/.env"
    echo ""
    echo "=========================================="
    echo "� 如何使用"
    echo "=========================================="
    echo ""
    echo "1️⃣  首次登录 TeslaMate:"
    echo "   • 访问: https://${DOMAIN}${TESLA_PATH}"
    echo "   • 输入 HTTP Basic Auth 凭据（上面的用户名和密码）"
    echo "   • 使用您的 Tesla 账号登录"
    echo "   • 授权 TeslaMate 访问您的车辆数据"
    echo ""
    echo "2️⃣  查看数据仪表板:"
    echo "   • 访问: https://${DOMAIN}${GRAFANA_PATH}"
    echo "   • 输入 HTTP Basic Auth 凭据"
    echo "   • Grafana 登录（默认 admin/admin，首次需修改）"
    echo "   • 浏览各种精美的数据仪表板"
    echo ""
    echo "=========================================="
    echo "🔧 管理命令"
    echo "=========================================="
    echo ""
    echo "使用管理脚本（推荐）:"
    echo "  重启服务: sudo bash $0 restart"
    echo "  升级版本: sudo bash $0 upgrade"
    echo "  查看状态: sudo bash $0 status"
    echo "  查看日志: sudo bash $0 logs"
    echo "  备份数据: sudo bash $0 backup"
    echo "  显示帮助: sudo bash $0 help"
    echo ""
    echo "或使用 Docker Compose:"
    echo "  查看日志: cd ${TESLAMATE_DIR} && docker compose logs -f"
    echo "  重启服务: cd ${TESLAMATE_DIR} && docker compose restart"
    echo "  停止服务: cd ${TESLAMATE_DIR} && docker compose down"
    echo "  启动服务: cd ${TESLAMATE_DIR} && docker compose up -d"
    echo ""
    echo "=========================================="
    echo "🔄 如何重启"
    echo "=========================================="
    echo ""
    echo "方法 1 - 使用管理脚本（推荐）:"
    echo "  sudo bash $0 restart"
    echo ""
    echo "方法 2 - 使用 Docker Compose:"
    echo "  cd ${TESLAMATE_DIR}"
    echo "  docker compose restart"
    echo ""
    echo "方法 3 - 重启特定服务:"
    echo "  cd ${TESLAMATE_DIR}"
    echo "  docker compose restart teslamate  # 只重启 TeslaMate"
    echo "  docker compose restart grafana    # 只重启 Grafana"
    echo ""
    echo "=========================================="
    echo "⬆️  如何升级 TeslaMate"
    echo "=========================================="
    echo ""
    echo "方法 1 - 使用管理脚本（推荐）:"
    echo "  sudo bash $0 upgrade"
    echo ""
    echo "方法 2 - 手动升级:"
    echo "  cd ${TESLAMATE_DIR}"
    echo "  docker compose pull              # 拉取最新镜像"
    echo "  docker compose down              # 停止服务"
    echo "  docker compose up -d             # 启动新版本"
    echo ""
    echo "升级说明:"
    echo "  • 升级会自动保留您的数据和配置"
    echo "  • 升级前会自动备份配置文件"
    echo "  • 建议升级前先备份数据库: sudo bash $0 backup"
    echo ""
    echo "=========================================="
    echo "💾 如何备份数据"
    echo "=========================================="
    echo ""
    echo "自动备份（推荐）:"
    echo "  sudo bash $0 backup"
    echo ""
    echo "手动备份:"
    echo "  cd ${TESLAMATE_DIR}"
    echo "  docker compose exec database pg_dump -U teslamate teslamate > backup.sql"
    echo ""
    echo "备份位置: ${TESLAMATE_DIR}/backups/"
    echo ""
    echo "=========================================="
    echo "⚠️  重要提示"
    echo "=========================================="
    echo ""
    echo "  ✅ 所有数据仅您可见（HTTP Basic Auth 保护）"
    echo "  ✅ 数据存储在您的 VPS 上，不会共享给第三方"
    echo "  ✅ 定期备份数据库（建议每周一次）"
    echo "  ⚠️  请妥善保管登录凭据"
    echo "  ⚠️  配置信息保存在 ${TESLAMATE_DIR}/.env"
    echo "  ⚠️  监控内存使用（VPS 内存有限）"
    echo ""
    echo "=========================================="
    echo ""
    log_info "祝您使用愉快！🚗⚡"
    echo ""
}

# 显示帮助信息
show_help() {
    cat <<EOF
========================================
  TeslaMate 部署和管理脚本
========================================

使用方法:
  sudo bash $0 [命令]

可用命令:
  install   - 安装 TeslaMate（首次部署）
  restart   - 重启 TeslaMate 服务
  upgrade   - 升级 TeslaMate 到最新版本
  status    - 查看服务状态
  logs      - 查看服务日志
  backup    - 备份数据库
  help      - 显示此帮助信息

示例:
  # 首次安装
  sudo bash $0 install

  # 重启服务
  sudo bash $0 restart

  # 升级到最新版本
  sudo bash $0 upgrade

  # 查看服务状态
  sudo bash $0 status

  # 查看日志
  sudo bash $0 logs

  # 备份数据库
  sudo bash $0 backup

========================================
EOF
}

# 重启服务
restart_service() {
    log_info "重启 TeslaMate 服务..."

    TESLAMATE_DIR="/opt/teslamate"

    if [ ! -d "$TESLAMATE_DIR" ]; then
        log_error "TeslaMate 未安装，请先运行: sudo bash $0 install"
        exit 1
    fi

    cd "$TESLAMATE_DIR"

    log_info "停止服务..."
    docker compose down

    log_info "启动服务..."
    docker compose up -d

    log_info "等待服务启动..."
    sleep 10

    log_info "检查服务状态..."
    docker compose ps

    echo ""
    log_info "TeslaMate 服务已重启"

    # 显示访问信息
    if [ -f .env ]; then
        source .env
        echo ""
        echo "访问地址:"
        echo "  TeslaMate: https://${DOMAIN}${TESLA_PATH}"
        echo "  Grafana:   https://${DOMAIN}${GRAFANA_PATH}"
    fi
}

# 升级服务
upgrade_service() {
    log_info "升级 TeslaMate 到最新版本..."

    TESLAMATE_DIR="/opt/teslamate"

    if [ ! -d "$TESLAMATE_DIR" ]; then
        log_error "TeslaMate 未安装，请先运行: sudo bash $0 install"
        exit 1
    fi

    cd "$TESLAMATE_DIR"

    # 备份当前版本
    log_info "备份当前配置..."
    cp docker-compose.yml docker-compose.yml.backup.$(date +%Y%m%d_%H%M%S)

    # 拉取最新镜像
    log_info "拉取最新 Docker 镜像..."
    docker compose pull

    # 重启服务
    log_info "重启服务以应用更新..."
    docker compose down
    docker compose up -d

    log_info "等待服务启动..."
    sleep 10

    # 显示版本信息
    log_info "检查新版本..."
    echo ""
    echo "TeslaMate 版本信息:"
    docker compose exec teslamate cat VERSION 2>/dev/null || echo "无法获取版本信息"

    echo ""
    log_info "升级完成！"

    # 显示访问信息
    if [ -f .env ]; then
        source .env
        echo ""
        echo "访问地址:"
        echo "  TeslaMate: https://${DOMAIN}${TESLA_PATH}"
        echo "  Grafana:   https://${DOMAIN}${GRAFANA_PATH}"
    fi
}

# 查看服务状态
show_status() {
    log_info "查看 TeslaMate 服务状态..."

    TESLAMATE_DIR="/opt/teslamate"

    if [ ! -d "$TESLAMATE_DIR" ]; then
        log_error "TeslaMate 未安装，请先运行: sudo bash $0 install"
        exit 1
    fi

    cd "$TESLAMATE_DIR"

    echo ""
    echo "=========================================="
    echo "Docker 容器状态:"
    echo "=========================================="
    docker compose ps

    echo ""
    echo "=========================================="
    echo "资源使用情况:"
    echo "=========================================="
    docker stats --no-stream

    echo ""
    echo "=========================================="
    echo "Caddy 服务状态:"
    echo "=========================================="
    systemctl status caddy --no-pager -l

    # 显示访问信息
    if [ -f .env ]; then
        source .env
        echo ""
        echo "=========================================="
        echo "访问信息:"
        echo "=========================================="
        echo "  TeslaMate: https://${DOMAIN}${TESLA_PATH}"
        echo "  Grafana:   https://${DOMAIN}${GRAFANA_PATH}"
        echo "  用户名: ${AUTH_USER}"
        echo "=========================================="
    fi
}

# 查看日志
show_logs() {
    log_info "查看 TeslaMate 服务日志..."

    TESLAMATE_DIR="/opt/teslamate"

    if [ ! -d "$TESLAMATE_DIR" ]; then
        log_error "TeslaMate 未安装，请先运行: sudo bash $0 install"
        exit 1
    fi

    cd "$TESLAMATE_DIR"

    echo ""
    log_info "显示最近 50 行日志（按 Ctrl+C 退出）..."
    echo ""

    docker compose logs --tail=50 -f
}

# 备份数据库
backup_database() {
    log_info "备份 TeslaMate 数据库..."

    TESLAMATE_DIR="/opt/teslamate"

    if [ ! -d "$TESLAMATE_DIR" ]; then
        log_error "TeslaMate 未安装，请先运行: sudo bash $0 install"
        exit 1
    fi

    cd "$TESLAMATE_DIR"

    # 创建备份目录
    BACKUP_DIR="$TESLAMATE_DIR/backups"
    mkdir -p "$BACKUP_DIR"

    # 备份文件名
    BACKUP_FILE="$BACKUP_DIR/teslamate_backup_$(date +%Y%m%d_%H%M%S).sql"

    log_info "正在备份数据库到: $BACKUP_FILE"

    # 执行备份
    docker compose exec -T database pg_dump -U teslamate teslamate > "$BACKUP_FILE"

    # 压缩备份
    log_info "压缩备份文件..."
    gzip "$BACKUP_FILE"

    BACKUP_FILE="${BACKUP_FILE}.gz"
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

    echo ""
    log_info "备份完成！"
    echo "  文件: $BACKUP_FILE"
    echo "  大小: $BACKUP_SIZE"
    echo ""

    # 显示所有备份
    log_info "现有备份文件:"
    ls -lh "$BACKUP_DIR"
}

# 安装主函数
install_main() {
    echo "=========================================="
    echo "  TeslaMate 一键部署脚本"
    echo "  适用于 Ubuntu 22.04"
    echo "=========================================="
    echo ""

    check_root
    check_requirements
    install_docker
    configure_settings
    create_teslamate_config
    start_teslamate
    generate_caddy_config
    restart_caddy
    show_info
}

# 主函数
main() {
    # 获取命令参数
    COMMAND=${1:-help}

    case "$COMMAND" in
        install)
            install_main
            ;;
        restart)
            check_root
            restart_service
            ;;
        upgrade)
            check_root
            upgrade_service
            ;;
        status)
            check_root
            show_status
            ;;
        logs)
            check_root
            show_logs
            ;;
        backup)
            check_root
            backup_database
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            log_error "未知命令: $COMMAND"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 运行主函数
main "$@"

