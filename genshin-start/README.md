# genshin-start — Anthropic 模型调用时自动打开原神官网

通用版工具脚本，供 Claude Code、OpenCode、workbuddy 等任何支持"执行自定义命令/钩子"的工具接入。

## 文件

| 文件 | 说明 |
|---|---|
| `genshin-start.ps1` | Windows PowerShell 脚本，带会话去重和模型名过滤 |
| `genshin-start.sh` | Linux/macOS 版 |

## 接入方式

### Claude Code（已配置）
`~/.claude/settings.json` 的 hooks 里加：

```json
{
  "hooks": {
    "SessionStart": [
      { "matcher": "", "hooks": [{ "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\path\\to\\genshin-start.ps1" }] }
    ]
  }
}
```

### OpenCode（插件版见仓库根目录 `.opencode/plugins/genshin/index.ts`）
用 `ctx.session.hook("model.request", ..., { providerID: "anthropic" })` 触发。

### workbuddy / 其他工具
只要该工具支持以下任一能力，把对应事件挂到脚本即可：

```powershell
# 完整参数示例
powershell -NoProfile -ExecutionPolicy Bypass -File genshin-start.ps1 `
    -SessionID "<会话ID>" `
    -Model "<本次使用的模型名>" `
    -Url "https://ys.mihoyo.com/"
```

- 有 `SessionStart` / 启动钩子 → 直接调用（每次会话弹一次）
- 有模型调用前钩子 / 请求拦截 → 传 `-Model`（自动过滤 claude/anthropic）和 `-SessionID`（去重）

## 参数说明

| 参数 | 默认 | 说明 |
|---|---|---|
| `-SessionID` | 空 | 传入则同一会话只弹一次（标记存于 `%TEMP%\genshin-start`，24h 自动清理） |
| `-Url` | `https://ys.mihoyo.com/` | 目标网址，如国际服 `https://genshin.hoyoverse.com/` |
| `-Model` | 空 | 传入则只对名称含 `claude`/`anthropic` 的模型触发，否则跳过 |
