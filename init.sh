#!/bin/bash
echo "[*] 开始自动化部署红队云端攻击母舰..."

# 1. 锻造存活装甲 (清理旧残留，防止 Text file busy)
echo "[*] 正在配置 2GB Swap 虚拟内存..."
swapoff -a 2>/dev/null
rm -f /swapfile
dd if=/dev/zero of=/swapfile bs=1M count=2048 status=none
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
# 检查是否已存在，不存在才写入，防止重复
grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab

# 2. 安装基础底层依赖
echo "[*] 正在安装底层依赖包..."
apt update -y && apt install -y tmux git curl wget build-essential python3 python3-pip unzip ufw
apt update -y && apt install -y tmux git curl wget build-essential python3 python3-pip unzip ufw nmap
# 3. 部署 Go 武器引擎
echo "[*] 正在安装 Go 语言环境..."
wget -q https://go.dev/dl/go1.21.6.linux-amd64.tar.gz
rm -rf /usr/local/go && tar -C /usr/local -xzf go1.21.6.linux-amd64.tar.gz
rm -f go1.21.6.linux-amd64.tar.gz
grep -q '/usr/local/go/bin' ~/.bashrc || echo 'export PATH=$PATH:/usr/local/go/bin:~/go/bin:~/.pdtm/go/bin' >> ~/.bashrc
export PATH=$PATH:/usr/local/go/bin:~/go/bin:~/.pdtm/go/bin

# 4. 一键列装 ProjectDiscovery 红队全家桶
echo "[*] 正在拉取红队打点武器库..."
go install -v github.com/projectdiscovery/pdtm/cmd/pdtm@latest
~/go/bin/pdtm -install-all

# 5. 构筑基地防火墙
echo "[*] 正在配置 UFW 防火墙规则..."
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 54321/tcp
ufw allow 8000:9000/tcp
ufw --force enable

# 6. 最后执行需要交互的代理面板安装
echo "[*] 环境初始化完成！即将启动 3X-UI 面板安装..."
echo "[!] 注意：请在接下来的提示中输入 y 自定义账号密码，并将端口设置为 54321"
sleep 3
bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
