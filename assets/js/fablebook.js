// Fablebook shipped hooks. Authored source; bin/build_chrome_assets copies it byte-for-byte to priv/static/fablebook.js.
(() => {
  const announceCanvasState = (state, screen) => {
    if (window.parent === window) return;

    try {
      window.parent.postMessage(
        { type: "fablebook:canvas", state, screen, search: window.location.search },
        window.location.origin
      );
    } catch (_error) {
      // A parent that is no longer available keeps its own loading status.
    }
  };

  const sameDocument = (url) =>
    url.pathname === window.location.pathname && url.search === window.location.search;

  const destination = (url) => url.pathname + url.search;

  const FablebookCanvas = {
    mounted() {
      const intercept = (event) => {
        if (event.defaultPrevented) return;
        if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;

        const target = event.target instanceof Element ? event.target : null;
        if (!target) return;

        const anchor = target.closest("a[href]");
        const form = target.closest("form[action]");

        if (anchor && event.type === "click") {
          if (anchor.hasAttribute("download") || anchor.hasAttribute("data-phx-link")) return;
          if (anchor.hasAttribute("phx-click") || anchor.closest("[phx-click]")) return;
          if (anchor.target && anchor.target !== "_self") return;

          const url = new URL(anchor.href, document.baseURI);
          if (url.protocol !== "http:" && url.protocol !== "https:") return;
          if (url.origin !== window.location.origin) return;
          if (sameDocument(url)) return;

          event.preventDefault();
          this.pushEvent("fablebook_navigate", { path: destination(url) });
          return;
        }

        if (form && event.type === "submit") {
          if (form.hasAttribute("phx-submit")) return;
          if (form.target && form.target !== "_self") return;

          const submitter = event.submitter;
          const action =
            submitter && submitter.hasAttribute("formaction") ? submitter.formAction : form.action;
          const url = new URL(action, document.baseURI);
          if (url.protocol !== "http:" && url.protocol !== "https:") return;
          if (url.origin !== window.location.origin) return;

          event.preventDefault();
          this.pushEvent("fablebook_navigate", { path: destination(url) });
        }
      };

      const statusRequest = (event) => {
        if (event.origin !== window.location.origin || event.source !== window.parent) return;

        const message = event.data;
        if (
          message &&
          message.type === "fablebook:canvas-status-request" &&
          message.screen === this.el.dataset.screen
        ) {
          announceCanvasState("ready", this.el.dataset.screen);
        }
      };

      this.intercept = intercept;
      this.statusRequest = statusRequest;
      this.el.addEventListener("click", intercept, true);
      this.el.addEventListener("submit", intercept, true);
      window.addEventListener("message", statusRequest);

      announceCanvasState("ready", this.el.dataset.screen);
    },
    destroyed() {
      this.el.removeEventListener("click", this.intercept, true);
      this.el.removeEventListener("submit", this.intercept, true);
      window.removeEventListener("message", this.statusRequest);
    }
  };

  const FablebookJourneySteps = {
    mounted() {
      this.revealStep();
    },
    updated() {
      this.revealStep();
    },
    revealStep() {
      const id = this.el.dataset.selectedStep;
      if (id === this.previousStep) return;
      this.previousStep = id;
      if (!id || window.location.hash) return;

      requestAnimationFrame(() => {
        const step = document.getElementById(id);
        if (!step || !this.el.contains(step)) return;
        step.scrollIntoView({ block: "start" });
        step.querySelector("h3")?.focus({ preventScroll: true });
      });
    }
  };

  const FablebookCopyScenario = {
    mounted() {
      this.copyScenario = async () => {
        try {
          const source = this.el.dataset.copySource;
          if (typeof source !== "string" || !window.navigator.clipboard?.writeText) {
            throw new Error("Clipboard access is unavailable");
          }

          await window.navigator.clipboard.writeText(source);
          this.pushEvent("scenario_copy_result", { status: "copied" });
        } catch (_error) {
          this.pushEvent("scenario_copy_result", { status: "failed" });
        }
      };

      this.el.addEventListener("click", this.copyScenario);
    },
    destroyed() {
      this.el.removeEventListener("click", this.copyScenario);
    }
  };

  window.FablebookHooks = {
    FablebookCanvas,
    FablebookCopyScenario,
    FablebookJourneySteps
  };
})();
