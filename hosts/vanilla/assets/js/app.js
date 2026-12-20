// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/vanilla"
import topbar from "../vendor/topbar"

const announceCanvasState = (state, screen) => {
  if (window.parent === window) return

  try {
    window.parent.postMessage(
      {type: "fablebook:canvas", state, screen, search: window.location.search},
      window.location.origin
    )
  } catch (_error) {
    // A parent that is no longer available keeps its own loading status.
  }
}

const sameDocument = (url) =>
  url.pathname === window.location.pathname && url.search === window.location.search

const destination = (url) => url.pathname + url.search

const fablebookHooks = {
  FablebookCanvas: {
    mounted() {
      const intercept = (event) => {
        if (event.defaultPrevented) return
        if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return

        const target = event.target instanceof Element ? event.target : null
        if (!target) return

        const anchor = target.closest("a[href]")
        const form = target.closest("form[action]")

        if (anchor && event.type === "click") {
          if (anchor.hasAttribute("download") || anchor.hasAttribute("data-phx-link")) return
          if (anchor.hasAttribute("phx-click") || anchor.closest("[phx-click]")) return
          if (anchor.target && anchor.target !== "_self") return

          const url = new URL(anchor.href, document.baseURI)
          if (url.protocol !== "http:" && url.protocol !== "https:") return
          if (url.origin !== window.location.origin) return
          if (sameDocument(url)) return

          event.preventDefault()
          this.pushEvent("fablebook_navigate", {path: destination(url)})
          return
        }

        if (form && event.type === "submit") {
          if (form.hasAttribute("phx-submit")) return
          if (form.target && form.target !== "_self") return

          const submitter = event.submitter
          const action = submitter && submitter.hasAttribute("formaction")
            ? submitter.formAction
            : form.action
          const url = new URL(action, document.baseURI)
          if (url.protocol !== "http:" && url.protocol !== "https:") return
          if (url.origin !== window.location.origin) return

          event.preventDefault()
          this.pushEvent("fablebook_navigate", {path: destination(url)})
        }
      }

      this.intercept = intercept
      this.el.addEventListener("click", intercept, true)
      this.el.addEventListener("submit", intercept, true)

      announceCanvasState("ready", this.el.dataset.screen)
    },
    destroyed() {
      this.el.removeEventListener("click", this.intercept, true)
      this.el.removeEventListener("submit", this.intercept, true)
    }
  }
}

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, ...fablebookHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

