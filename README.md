# Mihomo Manager · Linux ARM64

Ubuntu 22.04 ARM64 的中文终端管理工具。使用 systemd 用户服务，无需用 root 运行代理。仅面向单用户、具有正常登录会话的设备。未在其他发行版验证。

## 安装与首次使用

登录 GitHub，在 [Releases](https://github.com/cjq111222/mihomo-manager-arm64/releases/latest) 下载 deb 和 SHA256SUMS，在下载目录执行

```bash
dpkg --print-architecture   # 应为 arm64
sha256sum -c SHA256SUMS
sudo apt install ./mihomo-manager_1.0.0_arm64.deb
mihomo-manager
```

安装需要 APT 能取得缺少的依赖。请在新机器的普通用户终端操作。旧版 /usr/local/bin/mihomo-manager 会遮住新命令，旧服务也可能占用 7897，请勿直接叠装。

1. 选 6，粘贴可信的 HTTPS Clash YAML 订阅，隐藏输入。需能直接访问订阅。只读取 proxies 数组，忽略远端规则和监听配置。首次确认后选 y 启动，或稍后选 2。
2. 选 11 测试。选 15 才会设置当前用户的 GSettings、Bash、登录环境和支持 .chromium-browser.init 的 Chromium，随后重新登录桌面。Xfce 需继承 .profile，定制 VNC 服务及 Snap 浏览器可能需要手动指定 127.0.0.1:7897。Git HTTPS、pip、Conda 通过环境变量接入，应用自己的配置可能优先。
3. 选 5 手动更新，8 切节点，9 智能分流，10 全局，13 直连，12 恢复上一版配置与链接。全局模式跳过规则。规则模式优先直连局域网 IP，.cn 和中国大陆 IP 直连，其他默认 PROXY。未启用 TUN。自动选择组定期向 Google 发起连通性检查。
4. 选 16 恢复桌面和终端配置。仅停止服务可能令仍使用代理的程序断网。用户服务默认登录自启，如确需无人登录时运行，可自行执行 sudo loginctl enable-linger "$USER"。

## 维护

```bash
mihomo-manager status
mihomo-manager check
mihomo-manager nodes
mihomo-manager test
mihomo-manager update
systemctl --user status mihomo-manager
```

~/.config/mihomo-manager/ 中保存配置、明文订阅链接及上一版备份，目录权限 0700。不要分享此目录。更新前校验配置，运行时重启失败会尝试回滚。自定义规则请编辑 config.yaml，保留组名与端口。

## 卸载

先在使用过工具的每个账号执行恢复，再卸载软件，重新登录。卸载保留用户配置与备份。

```bash
mihomo-manager reset
sudo apt remove mihomo-manager
```

## 构建

在 Linux 下运行 bash build.sh，需要 dpkg-deb、curl、gzip、xz-utils。构建核验两个资源的 SHA-256。仓库保留 Country.mmdb 快照，若缺失且上游 latest 变化，校验会停止构建。安装包包含 [Mihomo v1.19.35](https://github.com/MetaCubeX/mihomo/tree/v1.19.35) 的官方 linux-arm64 内核与上游 LICENSE.mihomo，地理数据取自 [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat/releases/tag/latest)。此私有项目未附带任何个人节点或订阅。
