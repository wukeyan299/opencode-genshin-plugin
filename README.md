# opencode-genshin-plugin

OpenCode 插件：当调用 **Anthropic** 模型时，自动用默认浏览器打开 [原神官网](https://ys.mihoyo.com/)。

## 原理

通过 `ctx.session.hook("model.request", ..., { providerID: "anthropic" })` 精确拦截 Anthropic 模型请求，每个会话只触发一次，避免重复弹窗。支持 Windows / macOS / Linux。

## 安装

把 `opencode-genshin-plugin` 目录放到项目的 `.opencode/plugins/` 下（或放到 `opencode.json` 的 `plugins` 配置中），OpenCode 会自动加载，无需重启。

## 文件结构

```
.opencode/plugins/genshin/index.ts   # 插件实现
```

## 自定义

- 修改 `opened` 去重逻辑可改为每次调用都触发
- 修改 URL 即可跳转其他页面（如国际服 `https://genshin.hoyoverse.com/`）
