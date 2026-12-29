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

  // Room for a focus ring above and below a control.
  const ringRoom = 8;

  // Scrolls the parent page until a control inside a Canvas frame is on screen.
  const revealInParent = (frame, control) => {
    const page = window.parent;
    const outside = () => {
      const box = control.getBoundingClientRect();
      const top = frame.getBoundingClientRect().top + frame.clientTop + box.top;
      return { above: top - ringRoom, below: top + box.height + ringRoom - page.innerHeight };
    };

    let { above, below } = outside();
    if (above >= 0 && below <= 0) return;

    frame.scrollIntoView({ block: "nearest" });
    // A frame taller than the page can still leave the control outside it.
    ({ above, below } = outside());
    if (above < 0) page.scrollBy(0, above);
    else if (below > 0) page.scrollBy(0, Math.min(above, below));
  };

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

      // A text field matches :focus-visible on a click too, and a click must not move the page.
      this.pointerUsed = () => {
        this.byPointer = true;
      };
      this.keyboardUsed = () => {
        this.byPointer = false;
      };

      // With no control focused the frame itself is the tab stop, and no selector in the parent page
      // matches a frame whose document has focus. The chrome draws its ring from this attribute.
      this.markFrame = () => {
        const frame = window.frameElement;
        if (!frame) return;

        // The body and the Canvas's own scroller both hold the screen; a control never does.
        const active = document.activeElement;
        const onFrame =
          !this.byPointer && document.hasFocus() && (!active || active.contains(this.el));
        frame.toggleAttribute("data-fablebook-focus", onFrame);
        if (onFrame) frame.scrollIntoView({ block: "nearest" });
      };
      // The window takes focus before a control inside it does, so look once both have happened.
      this.windowFocused = () => setTimeout(this.markFrame);
      this.windowBlurred = () => {
        this.byPointer = false;
        window.frameElement?.removeAttribute("data-fablebook-focus");
      };

      // The Canvas document is fixed, so the browser never scrolls the parent page to keyboard focus inside it.
      this.reveal = (event) => {
        const frame = window.frameElement;
        if (!frame || this.byPointer || !event.target.matches(":focus-visible")) return;
        revealInParent(frame, event.target);
      };

      this.intercept = intercept;
      this.statusRequest = statusRequest;
      this.el.addEventListener("focusin", this.reveal);
      document.addEventListener("pointerdown", this.pointerUsed, true);
      document.addEventListener("keydown", this.keyboardUsed, true);
      document.addEventListener("focusin", this.markFrame);
      window.addEventListener("focus", this.windowFocused);
      window.addEventListener("blur", this.windowBlurred);
      this.el.addEventListener("click", intercept, true);
      this.el.addEventListener("submit", intercept, true);
      window.addEventListener("message", statusRequest);

      this.paintGround();
      this.markJourneyAction();
      // Focus can reach the frame before the socket connects.
      this.markFrame();
      announceCanvasState("ready", this.el.dataset.screen);
    },
    updated() {
      this.paintGround();
      this.markJourneyAction();
    },
    markJourneyAction() {
      const action = window.frameElement?.dataset.journeyAction;
      if (!action) return;
      const controls = this.el.querySelectorAll('button, a, [role="button"]');
      const matches = Array.from(controls).filter(control => {
        const label = control.getAttribute("aria-label") || control.textContent;
        return label.replace(/\s+/g, " ").trim() === action;
      });
      for (const control of controls) {
        control.toggleAttribute("data-fablebook-journey-action", matches.length === 1 && matches[0] === control);
      }
    },
    paintGround() {
      const ground = this.el.parentElement;
      const root = this.el.firstElementChild;
      if (!ground || !root) return;

      const background = getComputedStyle(root).backgroundColor;
      const opaque = !["rgba(0, 0, 0, 0)", "transparent", ""].includes(background);
      const fullBleed = root.getBoundingClientRect().width >= ground.clientWidth * 0.9;

      if (fullBleed && opaque) {
        ground.style.background = background;
      } else {
        ground.style.removeProperty("background");
      }
    },
    destroyed() {
      this.el.removeEventListener("focusin", this.reveal);
      document.removeEventListener("pointerdown", this.pointerUsed, true);
      document.removeEventListener("keydown", this.keyboardUsed, true);
      document.removeEventListener("focusin", this.markFrame);
      window.removeEventListener("focus", this.windowFocused);
      window.removeEventListener("blur", this.windowBlurred);
      window.frameElement?.removeAttribute("data-fablebook-focus");
      this.el.removeEventListener("click", this.intercept, true);
      this.el.removeEventListener("submit", this.intercept, true);
      window.removeEventListener("message", this.statusRequest);
    }
  };

  const FablebookJourneySteps = {
    mounted() {
      this.selectStep = (hash = window.location.hash) => {
        for (const link of document.querySelectorAll(".journey-step-index a")) {
          if (link.hash === hash) link.setAttribute("aria-current", "step");
          else link.removeAttribute("aria-current");
        }
      };
      this.jumpToStep = () => {
        this.selectStep();
        const heading = document.getElementById(window.location.hash.slice(1));
        if (heading?.closest(".journey-step")) {
          heading.focus({ preventScroll: true });
          heading.scrollIntoView();
        }
      };
      this.trackScroll = () => {
        const steps = document.querySelectorAll(".journey-step");
        if (!steps.length) return;
        const line = window.innerHeight / 3;
        const visible = Array.from(steps).find(step => step.getBoundingClientRect().bottom > line);
        const heading = visible?.querySelector("h3");
        this.selectStep(heading && visible.getBoundingClientRect().top <= line ? "#" + heading.id : "");
      };
      this.jumpToStep();
      window.addEventListener("scroll", this.trackScroll, { passive: true });
      window.addEventListener("hashchange", this.jumpToStep);
      window.addEventListener("phx:page-loading-stop", this.jumpToStep);
    },
    updated() {
      this.selectStep();
    },
    destroyed() {
      window.removeEventListener("scroll", this.trackScroll);
      window.removeEventListener("hashchange", this.jumpToStep);
      window.removeEventListener("phx:page-loading-stop", this.jumpToStep);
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

  const themeKey = "fablebook:theme";
  const themeValues = ["system", "light", "dark"];

  const storedTheme = () => {
    try {
      const value = window.localStorage.getItem(themeKey);
      return themeValues.includes(value) ? value : "system";
    } catch (_error) {
      return "system";
    }
  };

  const systemPrefersDark = () =>
    window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;

  const applyToCanvasFrames = (resolved) => {
    document.querySelectorAll("iframe").forEach((frame) => {
      try {
        const doc = frame.contentDocument;
        if (doc && doc.documentElement) doc.documentElement.dataset.fablebookTheme = resolved;
      } catch (_error) {
        // A cross-origin frame keeps its own scheme.
      }
    });
  };

  const applyTheme = (value) => {
    const resolved = value === "system" ? (systemPrefersDark() ? "dark" : "light") : value;
    document.documentElement.dataset.fablebookTheme = resolved;
    applyToCanvasFrames(resolved);
  };

  const FablebookTheme = {
    mounted() {
      this.media = window.matchMedia ? window.matchMedia("(prefers-color-scheme: dark)") : null;

      this.onSystemChange = () => {
        if (storedTheme() === "system") applyTheme("system");
      };

      this.onSelect = (event) => {
        const option = event.target.closest("[data-theme-value]");
        if (!option) return;

        try {
          window.localStorage.setItem(themeKey, option.dataset.themeValue);
        } catch (_error) {
          // A browser without storage keeps the choice for this page only.
        }

        applyTheme(option.dataset.themeValue);
        this.sync();
      };

      this.media?.addEventListener("change", this.onSystemChange);
      this.el.addEventListener("click", this.onSelect);
      applyTheme(storedTheme());
      this.sync();
    },
    sync() {
      const value = storedTheme();
      this.el.querySelectorAll("[data-theme-value]").forEach((option) => {
        option.setAttribute("aria-pressed", String(option.dataset.themeValue === value));
      });
    },
    destroyed() {
      this.media?.removeEventListener("change", this.onSystemChange);
      this.el.removeEventListener("click", this.onSelect);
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

  const syncStrip = (list) => {
    const option = list.querySelector('[aria-current="page"]');
    if (option) option.scrollIntoView({ block: "nearest", inline: "nearest" });

    const overflow = list.scrollWidth > list.clientWidth + 1;
    list.dataset.fadeStart = overflow && list.scrollLeft > 1 ? "true" : "false";
    list.dataset.fadeEnd =
      overflow && list.scrollLeft + list.clientWidth < list.scrollWidth - 1 ? "true" : "false";
  };

  const FablebookStates = {
    mounted() {
      this.strips = [...this.el.querySelectorAll("[data-scroll-strip]")];
      this.sync = () => this.strips.forEach(syncStrip);
      this.strips.forEach((list) =>
        list.addEventListener("scroll", () => syncStrip(list), { passive: true })
      );
      this.sync();
    },
    updated() {
      this.sync();
    }
  };

  const toggleControls = (event) => {
    if (event.defaultPrevented || event.metaKey || event.ctrlKey || event.altKey) return;
    if (event.key !== "?") return;

    const target = event.target;
    const tag = target?.tagName;

    if (["INPUT", "TEXTAREA", "SELECT"].includes(tag) || target?.isContentEditable) return;

    const toggle = document.getElementById("scenario-attrs-toggle");
    if (!toggle) return;

    event.preventDefault();
    toggle.click();
  };

  document.addEventListener("keydown", stepScenarios);
  document.addEventListener("keydown", toggleControls);

  const applyStoredTheme = () => applyTheme(storedTheme());

  document.addEventListener(
    "load",
    (event) => {
      if (event.target?.tagName === "IFRAME") applyStoredTheme();
    },
    true
  );

  window.addEventListener("phx:page-loading-stop", applyStoredTheme);

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", applyStoredTheme, { once: true });
  } else {
    applyStoredTheme();
  }

  window.FablebookHooks = {
    FablebookCanvas,
    FablebookCopyScenario,
    FablebookJourneySteps,
    FablebookStates,
    FablebookTheme
  };
})();
