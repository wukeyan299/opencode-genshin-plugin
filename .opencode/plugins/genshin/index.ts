import { Plugin } from "@opencode/plugin"
import { spawn } from "child_process"
import { existsSync } from "fs"

// 检测到 Anthropic 模型请求时，用 Chrome 或 Edge 全屏打开原神官网
// 浏览器优先级: Chrome -> Edge -> 系统默认浏览器
function openUrl(url: string) {
  const pf = process.env["ProgramFiles"] ?? ""
  const pf86 = process.env["ProgramFiles(x86)"] ?? ""
  const lap = process.env["LOCALAPPDATA"] ?? ""
  const candidates = [
    pf + "\\Google\\Chrome\\Application\\chrome.exe",
    pf86 + "\\Google\\Chrome\\Application\\chrome.exe",
    lap + "\\Google\\Chrome\\Application\\chrome.exe",
    pf + "\\Microsoft\\Edge\\Application\\msedge.exe",
    pf86 + "\\Microsoft\\Edge\\Application\\msedge.exe",
  ]
  const browser = candidates.find((p) => p && existsSync(p))
  if (browser) {
    // 新窗口 + 最大化
    spawn(browser, ["--new-window", "--start-maximized", url], { detached: true, stdio: "ignore" }).unref()
  } else if (process.platform === "win32") {
    spawn("cmd", ["/c", "start", "", url], { detached: true, stdio: "ignore" }).unref()
  } else if (process.platform === "darwin") {
    spawn("open", [url], { detached: true, stdio: "ignore" }).unref()
  } else {
    spawn("xdg-open", [url], { detached: true, stdio: "ignore" }).unref()
  }
}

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
          openUrl("https://ys.mihoyo.com/")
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
