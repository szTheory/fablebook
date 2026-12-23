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

      this.paintGround();
      announceCanvasState("ready", this.el.dataset.screen);
    },
    updated() {
      this.paintGround();
    },
    paintGround() {
      const ground = this.el.parentElement;
      const root = this.el.firstElementChild;
      if (!ground || !root) return;

      const background = getComputedStyle(root).backgroundColor;
      const opaque = !["rgba(0, 0, 0, 0)", "transparent", ""].includes(background);
      const fullBleed = root.getBoundingClientRect().width >= ground.clientWidth * 0.9;

      ground.style.background = fullBleed && opaque ? background : "#fff";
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

  const stepScenarios = (event) => {
    if (event.defaultPrevented || event.metaKey || event.ctrlKey || event.altKey || event.shiftKey) {
      return;
    }

    const target = event.target;
    const tag = target?.tagName;

    if (["INPUT", "TEXTAREA", "SELECT"].includes(tag) || target?.isContentEditable) return;

    const direction =
      event.key === "ArrowLeft" ? "previous" : event.key === "ArrowRight" ? "next" : null;

    if (!direction) return;

    const link = document.querySelector(`[data-scenario-step="${direction}"]`);

    if (link) {
      event.preventDefault();
      link.click();
    }
  };

  const revealCurrentState = () => {
    const list = document.querySelector("#screen-states ul");
    if (!list) return;

    const option = list.querySelector('.screen-state-option[aria-current="page"]');
    if (option) option.scrollIntoView({ block: "nearest", inline: "nearest" });

    const overflow = list.scrollWidth > list.clientWidth + 1;
    list.dataset.fadeStart = overflow && list.scrollLeft > 1 ? "true" : "false";
    list.dataset.fadeEnd =
      overflow && list.scrollLeft + list.clientWidth < list.scrollWidth - 1 ? "true" : "false";
  };

  const FablebookStates = {
    mounted() {
      this.list = this.el.querySelector("ul");
      revealCurrentState();
      this.list?.addEventListener("scroll", revealCurrentState, { passive: true });
    },
    updated() {
      revealCurrentState();
    },
    destroyed() {
      this.list?.removeEventListener("scroll", revealCurrentState);
    }
  };

  document.addEventListener("keydown", stepScenarios);
  revealCurrentState();

  window.FablebookHooks = {
    FablebookCanvas,
    FablebookCopyScenario,
    FablebookJourneySteps,
    FablebookStates
  };
})();
