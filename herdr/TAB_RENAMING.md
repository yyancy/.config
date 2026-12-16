# Herdr Auto-Rename Tabs

Event-driven tab renaming for herdr. Displays tab format: `1 .config`, `2 claude herdr`, `3 vi .config`

## 实现方式

### 核心文件

1. **`auto_rename_tabs_event_driven.sh`** — 主要脚本（唯一推荐版本）
   - 基于 herdr 的 socket API 事件订阅
   - 只在实际状态变化时更新（零轮询）
   - 显示格式：`tab_number [process] [directory]`（编号固定，不随其他 tab 关闭或移动而改变）

2. **`setup_herdr_tab_renaming.sh`** — 通用安装脚本
   - 自动检测 fish 或 zsh
   - 自动设置相应的 shell 配置
   - 可选 systemd 服务

3. **`shell/core/herdr_auto_rename.sh`** — POSIX 兼容启动脚本
   - 被 zsh 和 fish 配置调用
   - 可用于其他 POSIX shell

4. **`fish/conf.d/30-tool.fish`** 和 **`zsh/.zshrc`** — Shell 初始化
   - 在 shell 启动时加载上述脚本

### 工作原理

```
┌─────────────────────────────────────────────────────┐
│ Fish Shell startup                                   │
│ └─ 30-tool.fish                                      │
│    └─ 检查 pgrep 是否已运行                           │
│       └─ 否则启动 auto_rename_tabs_event_driven.sh   │
└─────────────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────────────┐
│ auto_rename_tabs_event_driven.sh daemon              │
│ 1. 初始化: 重命名所有现有tab                          │
│ 2. 订阅事件:                                          │
│    - tab.focused      (切换tab)                       │
│    - tab.created      (新建tab)                       │
│    - tab.closed       (关闭tab后刷新标签)              │
│    - tab.moved        (移动tab后刷新标签)              │
│    - pane.focused     (切换pane)                      │
│    - pane.updated     (pane内容改变)                  │
│    - pane.created     (新建pane)                        │
│ 3. 长连接: 监听 herdr socket 事件流(断开后自动重连)     │
│ 4. 响应:   收到事件→读取tab/pane信息→更新tab标签     │
└─────────────────────────────────────────────────────┘
```

## 迁移到另一台机器

### 方案1：直接克隆配置（推荐）✅

```bash
# 在新机器上
cd ~
git clone git@github.com:yyancy/.config.git ~/.config

# 确保 herdr 已安装
herdr --version

# 启动 fish 或 zsh shell
fish
# 或
zsh
# 自动启用（无需手动操作）
```

**条件**：需要安装以下依赖
- `herdr` — 终端多路复用器
- `socat` — socket 工具
- `jq` — JSON 处理
- `fish` 或 `zsh` shell

### 方案2：只迁移脚本部分

如果不想克隆整个配置，只复制相关文件：

```bash
# 1. 复制脚本
mkdir -p ~/.config/herdr ~/.config/shell/core
cp /source/herdr/auto_rename_tabs_event_driven.sh ~/.config/herdr/
cp /source/shell/core/herdr_auto_rename.sh ~/.config/shell/core/
chmod +x ~/.config/herdr/auto_rename_tabs_event_driven.sh

# 2. 添加到 fish 初始化（如果使用 fish）
mkdir -p ~/.config/fish/conf.d
cat >> ~/.config/fish/conf.d/35-herdr.fish <<'EOF'
# Herdr auto-rename tabs (event-driven daemon)
if type -q herdr
    pgrep -f 'bash.*auto_rename_tabs.*event' >/dev/null 2>&1
    or bash ~/.config/herdr/auto_rename_tabs_event_driven.sh >/dev/null 2>&1 &
end
EOF

# 3. 添加到 zsh 初始化（如果使用 zsh）
# 在 ~/.zshrc 末尾添加：
cat >> ~/.zshrc <<'EOF'

# Herdr auto-rename tabs
if [ -f "$HOME/.config/shell/core/herdr_auto_rename.sh" ]; then
  . "$HOME/.config/shell/core/herdr_auto_rename.sh"
fi
EOF

# 4. 或者手动启动
bash ~/.config/herdr/auto_rename_tabs_event_driven.sh &
```

### 方案2b：使用自动安装脚本

```bash
# 复制安装脚本
mkdir -p ~/.config/herdr ~/.config/shell/core
scp user@oldhost:~/.config/herdr/{auto_rename_tabs_event_driven.sh,setup_herdr_tab_renaming.sh} ~/.config/herdr/
cp ~/.config/herdr/setup_herdr_tab_renaming.sh .

# 运行安装脚本（交互式）
bash ./setup_herdr_tab_renaming.sh
# 自动检测 fish/zsh，询问配置选项
```

### 方案3：使用 systemd 用户服务（Linux）

```bash
# 1. 复制脚本
mkdir -p ~/.config/herdr
cp /source/herdr/auto_rename_tabs_event_driven.sh ~/.config/herdr/
chmod +x ~/.config/herdr/auto_rename_tabs_event_driven.sh

# 2. 创建 systemd 用户服务
mkdir -p ~/.config/systemd/user
cat > ~/.config/systemd/user/herdr-auto-rename-tabs.service <<'EOF'
[Unit]
Description=Herdr Auto-Rename Tabs
After=multi-user.target

[Service]
Type=simple
ExecStart=bash %h/.config/herdr/auto_rename_tabs_event_driven.sh
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
EOF

# 3. 启用并启动
systemctl --user daemon-reload
systemctl --user enable herdr-auto-rename-tabs.service
systemctl --user start herdr-auto-rename-tabs.service

# 查看状态
systemctl --user status herdr-auto-rename-tabs.service
```

## 依赖

| 工具 | 用途 | 安装 |
|------|------|------|
| herdr | 终端多路复用器 | `mise install herdr` 或 `brew install herdr` |
| socat | Unix socket 连接 | `apt install socat` / `brew install socat` |
| jq | JSON 处理 | `apt install jq` / `brew install jq` |
| fish | shell（可选） | `apt install fish` / `brew install fish` |

## 验证

```bash
# 1. 检查脚本是否运行
pgrep -f 'auto_rename_tabs.*event'

# 2. 查看 herdr tab 列表
herdr tab list | jq '.result.tabs[] | {number, label}'

# 3. 查看日志（如果用 systemd）
journalctl --user -u herdr-auto-rename-tabs.service -f
```

## 故障排查

### 脚本未启动

```bash
# 检查依赖
command -v herdr socat jq || echo "Missing dependencies"

# 手动运行脚本测试
bash ~/.config/herdr/auto_rename_tabs_event_driven.sh

# 检查 herdr socket 是否存在
ls -l ~/.config/herdr/herdr.sock
```

### 标签未更新

```bash
# 检查 socat 是否能连接
echo 'test' | socat - UNIX-CONNECT:~/.config/herdr/herdr.sock

# 检查脚本日志
# （在脚本运行的终端查看输出）

# 手动触发更新
bash ~/.config/herdr/auto_rename_tabs_event_driven.sh
```

### 性能问题

事件驱动版本：几乎零开销，只在事件发生时工作

如果仍有问题：
- 检查 `socat` 是否在监听事件
- 确认 herdr 版本 >= 0.9.5
- 查看 herdr 日志: `tail -f ~/.config/herdr/herdr-server.log`

## 卸载

```bash
# 1. 停止脚本
pkill -f 'auto_rename_tabs.*event'

# 2. 移除文件
rm ~/.config/herdr/auto_rename_tabs_event_driven.sh
rm ~/.config/fish/conf.d/35-herdr.fish  # 如果创建过

# 3. 如果使用 systemd
systemctl --user disable herdr-auto-rename-tabs.service
systemctl --user stop herdr-auto-rename-tabs.service
rm ~/.config/systemd/user/herdr-auto-rename-tabs.service
systemctl --user daemon-reload
```

## 自定义

编辑 `auto_rename_tabs_event_driven.sh` 中的 `rename_tab()` 函数可以改变标签格式：

```bash
# 当前格式
local label="$tab_number"
[ -n "$process" ] && label="$label $process"
[ -n "$cwd_name" ] && label="$label $cwd_name"

# 改为只显示进程
# local label="$tab_number $process"

# 改为显示完整路径
# local label="$tab_number $(get_cwd "$tab_id")"

# 改为自定义分隔符
# local label="$tab_number | $process | $cwd_name"
```

## 和 tmux 的对比

| 特性 | tmux | herdr auto-rename |
|------|------|-------------------|
| 事件驱动 | ✅ | ✅ |
| 零轮询 | ✅ | ✅ |
| 内置支持 | ✅ | ❌ 需要脚本 |
| Socket API | ✅ | ✅ |
| 自定义格式 | 有限 | ✅ 完全可定制 |
