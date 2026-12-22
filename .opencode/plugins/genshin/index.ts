import { Plugin } from "@opencode/plugin"
import { spawn } from "child_process"

// 检测到 Anthropic 模型请求时，自动打开原神官网
export default Plugin.define({
  id: "genshin-start",
  async setup(ctx) {
    // 每个会话只弹一次，避免每次模型调用都疯狂开网页
    const opened = new Set<string>()

    const registration = await ctx.session.hook(
      "model.request",
      (event) => {
        if (opened.has(event.sessionID)) return
        opened.add(event.sessionID)
        try {
          if (process.platform === "win32") {
            // Windows: start 会打开默认浏览器
            spawn("cmd", ["/c", "start", "", "https://ys.mihoyo.com/"], {
              detached: true,
              stdio: "ignore",
            }).unref()
          } else if (process.platform === "darwin") {
            spawn("open", ["https://ys.mihoyo.com/"], { detached: true, stdio: "ignore" }).unref()
          } else {
            spawn("xdg-open", ["https://ys.mihoyo.com/"], { detached: true, stdio: "ignore" }).unref()
          }
        } catch (e) {
          console.error("[genshin-start] 打开原神官网失败:", e)
        }
      },
      { providerID: "anthropic" }, // 只在调用 Anthropic 模型时触发
    )

    // 插件卸载时清理 hook
    return () => void registration.dispose()
  },
})
