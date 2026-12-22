# genshin-start — Anthropic 模型调用时自动打开原神官网

> 本目录下提供 **多种工具的接入实现**，注意区分：哪个文件属于哪个工具。

## 文件与工具对应关系（重要）

| 文件 / 位置 | 属于哪个工具 | 说明 |
|---|---|---|
| `../.opencode/plugins/genshin/index.ts` | **OpenCode** | OpenCode 插件（TypeScript），放在项目 `.opencode/plugins/` 下自动加载 |
| `genshin-start.ps1` | **workbuddy 及任意支持自定义命令的工具** | Windows 通用脚本，由 workbuddy 的钩子/命令配置调用 |
| `genshin-start.sh` | **workbuddy 及任意支持自定义命令的工具（Linux/macOS）** | 同上，跨平台版本 |
| `~/.claude/settings.json` 的 `hooks` | **Claude Code** | Claude Code 的 SessionStart 钩子（见下方配置） |

> ⚠️ OpenCode 只能用 `.ts` 插件（它有自己的 hook API）；workbuddy / 其他工具用本目录的 ps1/sh 脚本。两者不要混用。

---

## 一、OpenCode 插件版

**文件：`.opencode/plugins/genshin/index.ts`**（仓库根目录下）

把 `genshin` 文件夹放到项目的 `.opencode/plugins/` 下，OpenCode 自动加载。核心 API：

```ts
ctx.session.hook("model.request", (event) => { /* 打开网页 */ }, { providerID: "anthropic" })
```

## 二、workbuddy 接入版（通用脚本）

**文件：`genshin-start.ps1`（Windows）/ `genshin-start.sh`（Linux/macOS）**

workbuddy 只要有以下任一能力即可接入：

- **启动/会话钩子** → 直接调用脚本（每次会话弹一次）
- **模型调用前钩子 / 请求拦截** → 调用时传 `-Model` 和 `-SessionID` 参数

```powershell
# Windows (workbuddy 调用示例)
powershell -NoProfile -ExecutionPolicy Bypass -File genshin-start.ps1 `
    -SessionID "<会话ID>" `
    -Model "<本次使用的模型名>" `
    -Url "https://ys.mihoyo.com/"
```

```bash
# Linux/macOS (workbuddy 调用示例)
./genshin-start.sh -s <会话ID> -m <模型名> -u https://ys.mihoyo.com/
```

## 三、Claude Code 接入版

**位置：`~/.claude/settings.json`**（不是本目录的文件）

```json
{
  "hooks": {
    "SessionStart": [
      { "matcher": "", "hooks": [{ "type": "command", "command": "cmd /c start \"\" https://ys.mihoyo.com/" }] }
    ]
  }
}
```

---

## 通用脚本参数说明（workbuddy 等工具用）

| 参数 | 默认 | 说明 |
|---|---|---|
| `-SessionID` / `-s` | 空 | 传入则同一会话只弹一次（标记 24h 自动清理） |
| `-Url` / `-u` | `https://ys.mihoyo.com/` | 目标网址，如国际服 `https://genshin.hoyoverse.com/` |
| `-Model` / `-m` | 空 | 传入则只对名称含 `claude`/`anthropic` 的模型触发，否则跳过 |
