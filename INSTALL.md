# ARM64 测试记录

在 RK3588 / Ubuntu 22.04 上进行 APT 安装模拟及 deb 解包测试。未替换开发板原服务。对独立 HOME 使用测试节点，在随机本地端口启动包内的真实内核。测试模拟了服务状态，未启动真实用户 systemd 单元，未加载私人订阅。

在仓库根目录使用普通用户复测

```bash
set -e
sha256sum -c SHA256SUMS
work=$(mktemp -d)
dpkg-deb -x ./mihomo-manager_1.0.0_arm64.deb "$work"
script="$PWD/smoke.py"
(cd "$work" && /usr/bin/python3 -I "$script")
```

测试会生成临时配置，不读取既有用户的节点。工作目录保留了解包文件。

已安装 GitHub CLI 并已登录此私有仓库的用户也可直接执行

```bash
set -e
mkdir -p ~/Downloads/mm-1.0.0
cd ~/Downloads/mm-1.0.0
gh release download v1.0.0 -R cjq111222/mihomo-manager-arm64 -p '*.deb' -p SHA256SUMS
sha256sum -c SHA256SUMS
sudo apt install ./mihomo-manager_1.0.0_arm64.deb
mihomo-manager
```
