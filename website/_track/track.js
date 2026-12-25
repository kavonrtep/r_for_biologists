// The "Track" design: the reading position in the compact bar, and solved
// exercises. Every page still works without this script: all navigation is
// ordinary links, and the Sections menu lists the sections with their labels.
(function () {
  "use strict";
  document.documentElement.classList.add("trk-js");

  // The script runs at the end of the page. The navigation is written at the
  // top of the text; move it above the page columns so it spans the window.
  var above = document.querySelector(".trk-above");
  var columns = document.getElementById("quarto-content");
  if (above && columns) columns.parentNode.insertBefore(above, columns);

  // Menus (native <details>): one open at a time; Escape or a click outside closes
  // them, and Escape returns the focus to the menu's button.
  var pops = Array.prototype.slice.call(document.querySelectorAll("details.trk-pop"));
  pops.forEach(function (pop) {
    pop.addEventListener("toggle", function () {
      if (!pop.open) return;
      pops.forEach(function (other) { if (other !== pop) other.open = false; });
      var here = pop.querySelector(".trk-mod[open]");
      var panel = pop.querySelector(".trk-panel");
      if (here && panel && panel.scrollHeight > panel.clientHeight) panel.scrollTop = here.offsetTop - 8;
    });
    pop.addEventListener("click", function (event) { if (event.target.closest(".trk-panel a")) pop.open = false; });
  });
  document.addEventListener("keydown", function (event) {
    if (event.key !== "Escape") return;
    pops.forEach(function (pop) {
      if (!pop.open) return;
      pop.open = false;
      if (pop.contains(document.activeElement)) pop.querySelector("summary").focus();
    });
  });
  document.addEventListener("click", function (event) {
    pops.forEach(function (pop) { if (pop.open && !pop.contains(event.target)) pop.open = false; });
  });

  // On a narrow screen, bring the current module and the current part into view.
  document.querySelectorAll(".trk-strip a[aria-current], .trk-tabs a[aria-current]").forEach(function (here) {
    var strip = here.closest(".trk-scroll");
    if (strip && strip.scrollWidth > strip.clientWidth) {
      strip.scrollLeft = here.offsetLeft - strip.offsetLeft - strip.clientWidth / 2 + here.offsetWidth / 2;
    }
  });

  // Pages outside the sidebar: mark their menu item, as Quarto does for its own pages.
  var crumbs = document.querySelector(".trk-crumbs[data-menu]");
  if (crumbs) {
    // Above the title, where a breadcrumb is expected (without the script it stays below).
    var title = document.getElementById("title-block-header");
    if (title) { title.parentNode.insertBefore(crumbs, title); crumbs.classList.add("is-above"); }
    var target = new URL(crumbs.querySelector("a").getAttribute("href"), location.href).href;
    document.querySelectorAll("#quarto-header .nav-link").forEach(function (link) {
      if (link.href === target) { link.classList.add("active"); link.setAttribute("aria-current", "page"); }
    });
  }

  var bar = document.querySelector(".trk-compact");
  if (!bar) return;
  var header = document.getElementById("quarto-header");
  var counter = bar.querySelector(".trk-here");
  var summary = counter ? counter.textContent : "";
  var fill = bar.querySelector(".trk-bar i");
  // Quarto rewrites "#x" links to full URLs, so targets are read from link.hash.
  var items = Array.prototype.slice.call(bar.querySelectorAll(".trk-menu a")).map(function (link) {
    return { link: link, name: link.textContent, section: document.getElementById(link.hash.slice(1)) };
  }).filter(function (item) { return item.section; });
  var toc = {};
  document.querySelectorAll("#TOC a[href]").forEach(function (link) { if (link.hash) toc[link.hash.slice(1)] = link; });
  var current = null, top = 0;

  // "On this page" gets the labels of the Sections menu: Write/Read/Aware, Core/Extra.
  items.forEach(function (item) {
    var tag = item.link.parentNode.querySelector(".trk-tag"), entry = toc[item.section.id];
    if (tag && entry) entry.appendChild(tag.cloneNode(true));
  });

  function place() {
    // The site header slides away while scrolling down; stay just below it.
    var hidden = header && header.classList.contains("headroom--unpinned");
    top = header && !hidden ? header.offsetHeight : 0;
    document.documentElement.style.setProperty("--trk-top", top + "px");
    bar.classList.toggle("is-stuck", bar.getBoundingClientRect().top <= top + 1 && window.scrollY > 0);
    if (!items.length) return;
    // A section counts as being read once its heading is in the upper part of the window.
    var line = bar.getBoundingClientRect().bottom + Math.min(160, window.innerHeight / 4), found = null;
    items.forEach(function (item) { if (item.section.getBoundingClientRect().top <= line) found = item; });
    // A short last section never reaches the line: at the bottom of the page it is the one being read.
    var last = items[items.length - 1];
    if (window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2 &&
        last.section.getBoundingClientRect().top < window.innerHeight) found = last;
    if (found === current) return;
    current = found;
    document.dispatchEvent(new CustomEvent("trk:section", { detail: found ? { id: found.section.id, name: found.name } : null }));
    var index = found ? items.indexOf(found) : -1;
    items.forEach(function (item) {
      if (item === found) item.link.setAttribute("aria-current", "location");
      else item.link.removeAttribute("aria-current");
    });
    if (found) {
      counter.textContent = counter.dataset.noun + " " + (index + 1) + " of " + items.length + ": " + found.name;
    } else {
      counter.textContent = summary;
    }
    fill.style.width = ((index + 1) / items.length * 100) + "%";
  }
  var waiting = false;
  function schedule() {
    if (waiting) return;
    waiting = true;
    requestAnimationFrame(function () { waiting = false; place(); });
  }
  window.addEventListener("scroll", schedule, { passive: true });
  window.addEventListener("resize", schedule);
  if (header) new MutationObserver(schedule).observe(header, { attributes: true, attributeFilter: ["class"] });
  place();

  // Solved exercises are remembered in this browser only, under the same key
  // as before the redesign, so earlier progress is kept.
  if (counter && counter.dataset.track !== "exercises") return;
  var key = "track-solved:" + location.pathname.split("/").pop();
  var solved = {};
  try { solved = JSON.parse(localStorage.getItem(key)) || {}; } catch (error) { /* storage is off */ }
  function mark(item) {
    [item.link, toc[item.section.id]].forEach(function (link) {
      if (!link || link.classList.contains("is-solved")) return;
      link.classList.add("is-solved");
      var note = document.createElement("span");
      note.className = "trk-solved";
      note.textContent = "solved";
      link.appendChild(note);
    });
  }
  items.forEach(function (item) { if (solved[item.section.id]) mark(item); });

  // Core practice: show all exercises or only the core ones, count the solved core
  // exercises, and link to the first unsolved one. Sections are only hidden, so the
  // editors keep what the student typed.
  var core = items.filter(function (item) { return item.link.dataset.kind === "core"; });
  var updateCore = function () {};
  if (core.length) {
    var tools = document.createElement("div");
    tools.className = "trk-practice-tools";
    tools.innerHTML = '<span role="group" aria-label="Exercises shown"><button type="button" data-show="all" aria-pressed="true">All exercises</button>' +
      '<button type="button" data-show="core" aria-pressed="false">Core only</button></span> <span class="trk-core-count" aria-live="polite"></span> <a class="trk-continue"></a>';
    items[0].section.parentNode.insertBefore(tools, items[0].section);
    var count = tools.querySelector(".trk-core-count"), next = tools.querySelector(".trk-continue");
    var buttons = Array.prototype.slice.call(tools.querySelectorAll("button"));
    var warmup = items[0].link.dataset.kind !== "core";
    updateCore = function () {
      var done = core.filter(function (item) { return solved[item.section.id]; }).length;
      count.textContent = done + " of " + core.length + " core exercises solved";
      var open = core.filter(function (item) { return !solved[item.section.id]; })[0];
      if (open) {
        next.href = "#" + open.section.id;
        next.textContent = (done ? "Continue core practice: " : "Start with the first core exercise: ") + open.name;
        next.title = done || !warmup ? "" : "The first exercise is an optional warm-up";
      } else {
        var after = document.querySelector(".trk-pager .trk-next");
        next.textContent = "All core exercises solved" + (after ? ". Next: " + after.querySelector(".trk-target").textContent : "");
        if (after) next.href = after.href; else next.removeAttribute("href");
      }
    };
    var show = function (mode) {
      buttons.forEach(function (button) { button.setAttribute("aria-pressed", String(button.dataset.show === mode)); });
      items.forEach(function (item) {
        var hide = mode === "core" && item.link.dataset.kind !== "core";
        [item.section, item.link.parentNode, toc[item.section.id] && toc[item.section.id].parentNode].forEach(function (element) {
          if (element) element.classList.toggle("trk-filtered", hide);
        });
      });
    };
    buttons.forEach(function (button) { button.addEventListener("click", function () { show(button.dataset.show); }); });
    // A link to an exercise that the filter hides shows all exercises again.
    var reveal = function () {
      var target = location.hash && document.getElementById(decodeURIComponent(location.hash.slice(1)));
      if (target && target.closest(".trk-filtered")) { show("all"); target.scrollIntoView(); }
    };
    window.addEventListener("hashchange", reveal);
    updateCore();
  }

  new MutationObserver(function () {
    items.forEach(function (item) {
      if (solved[item.section.id] || !item.section.querySelector(".exercise-grade.alert-success")) return;
      solved[item.section.id] = 1;
      mark(item);
      try { localStorage.setItem(key, JSON.stringify(solved)); } catch (error) { /* storage is off */ }
      updateCore();
    });
  }).observe(document.querySelector("main") || document.body, { childList: true, subtree: true });
})();

// Progress kept in this browser only: where the student was reading (for
// "Continue reading" on the home page) and the checklist of each week. Exercise
// success stays under its own keys above. Nothing here is sent anywhere.
(function () {
  "use strict";
  var KEY = "r_for_biologists:progress:v1";
  var data = null, saved = true;
  function load() {
    if (data) return data;
    try { data = JSON.parse(localStorage.getItem(KEY)); } catch (error) { data = null; }
    if (!data || typeof data !== "object" || data.version !== 1) data = { version: 1, last: null, recent: [], checked: {} };
    if (!Array.isArray(data.recent)) data.recent = [];
    if (!data.checked || typeof data.checked !== "object") data.checked = {};
    return data;
  }
  function save() {
    try { localStorage.setItem(KEY, JSON.stringify(data)); saved = true; } catch (error) { saved = false; }
  }
  try { localStorage.setItem(KEY + ":test", "1"); localStorage.removeItem(KEY + ":test"); } catch (error) { saved = false; }

  // A small inline "Are you sure?" instead of a browser dialog.
  function confirmInline(button, question, action) {
    button.addEventListener("click", function () {
      var box = document.createElement("span");
      box.className = "trk-confirm";
      box.innerHTML = '<span></span> <button type="button" data-answer="yes">Yes</button> <button type="button" data-answer="no">No</button>';
      box.firstChild.textContent = question;
      button.hidden = true;
      button.parentNode.insertBefore(box, button.nextSibling);
      box.querySelector("[data-answer=no]").focus();
      box.addEventListener("click", function (event) {
        var answer = event.target.dataset && event.target.dataset.answer;
        if (!answer) return;
        box.remove();
        button.hidden = false;
        button.focus();
        if (answer === "yes") action();
      });
    });
  }

  // 1. Remember the reading position on module pages (not on the overview).
  var bar = document.querySelector(".trk-compact[data-page]");
  if (bar && !document.querySelector(".trk-parts") && saved) {
    var page = bar.dataset.page, label = bar.dataset.label;
    var remember = function (section) {
      var d = load();
      if (d.last && d.last.page === page && d.last.section === (section ? section.id : "")) return;
      d.last = { page: page, section: section ? section.id : "", sectionName: section ? section.name : "" };
      d.recent = [{ page: page }].concat(d.recent.filter(function (r) { return r && r.page !== page; })).slice(0, 4);
      save();
    };
    var d0 = load();
    if (!d0.last || d0.last.page !== page) remember(null);
    var timer = null;
    document.addEventListener("trk:section", function (event) {
      clearTimeout(timer);
      if (event.detail) timer = setTimeout(function () { remember(event.detail); }, 1200);
    });
  }

  // 2. "Continue reading" on the home page. Destinations and names come from the
  //    course's own list of pages; anything else in storage is ignored.
  var panel = document.querySelector(".trk-resume[data-pages]");
  if (panel && saved) {
    var pages = {};
    try { pages = JSON.parse(panel.dataset.pages); } catch (error) { pages = {}; }
    var d = load();
    var last = d.last && pages[d.last.page] ? d.last : null;
    var dismissed = false;
    try { dismissed = sessionStorage.getItem(KEY + ":hidden") === "1"; } catch (error) { /* ignore */ }
    if (last && !dismissed) {
      var link = function (href, text) {
        var a = document.createElement("a");
        a.href = href;
        a.textContent = text;
        return a;
      };
      var title = document.createElement("p");
      title.innerHTML = "<b>Continue reading</b> ";
      var where = document.createElement("span");
      where.textContent = pages[last.page].label + (last.sectionName ? " · " + last.sectionName : "");
      title.appendChild(where);
      var actions = document.createElement("p");
      actions.appendChild(link(last.page + (last.section ? "#" + encodeURIComponent(last.section) : ""), last.section ? "Resume this section" : "Open this page"));
      actions.appendChild(document.createTextNode(" · "));
      actions.appendChild(link(pages[last.page].module, "Open the module overview"));
      panel.appendChild(title);
      panel.appendChild(actions);
      var recent = d.recent.filter(function (r) { return r && pages[r.page] && r.page !== last.page; }).slice(0, 3);
      if (recent.length) {
        var more = document.createElement("p");
        more.className = "trk-recent";
        more.appendChild(document.createTextNode("Recently: "));
        recent.forEach(function (r, i) {
          if (i) more.appendChild(document.createTextNode(" · "));
          more.appendChild(link(r.page, pages[r.page].label));
        });
        panel.appendChild(more);
      }
      var foot = document.createElement("p");
      foot.className = "trk-resume-foot";
      foot.innerHTML = 'Saved in this browser only, not on other devices. <button type="button" class="trk-forget">Forget</button> <button type="button" class="trk-hide">Hide</button>';
      panel.appendChild(foot);
      confirmInline(foot.querySelector(".trk-forget"), "Forget where you were reading? Solved exercises and checklists stay.", function () {
        d.last = null;
        d.recent = [];
        save();
        panel.hidden = true;
      });
      foot.querySelector(".trk-hide").addEventListener("click", function () {
        try { sessionStorage.setItem(KEY + ":hidden", "1"); } catch (error) { /* ignore */ }
        panel.hidden = true;
      });
      panel.hidden = false;
    }
  }

  // 3. The checklist of the week on a module page.
  var list = document.querySelector(".trk-checklist");
  if (list) {
    var d2 = load();
    var rows = Array.prototype.slice.call(list.querySelectorAll("li[data-task]"));
    var countEl = list.querySelector(".trk-check-count");
    var update = function () {
      var required = rows.filter(function (row) { return !row.dataset.optional; });
      var done = required.filter(function (row) { return d2.checked[row.dataset.task]; }).length;
      countEl.textContent = "· " + done + " of " + required.length + " done";
    };
    rows.forEach(function (row) {
      if (row.dataset.optional) return;
      var box = document.createElement("input");
      box.type = "checkbox";
      box.checked = !!d2.checked[row.dataset.task];
      box.setAttribute("aria-label", "Done: " + row.querySelector(".trk-phase").textContent + ", " + row.querySelector("a").textContent);
      box.addEventListener("change", function () {
        if (box.checked) d2.checked[row.dataset.task] = true; else delete d2.checked[row.dataset.task];
        save();
        update();
      });
      row.insertBefore(box, row.firstChild);
    });
    var tools = document.createElement("p");
    tools.className = "trk-check-tools";
    tools.innerHTML = '<span>Your marks, kept in this browser. Ticking a box does not hand anything in.</span> <button type="button">Reset this week</button>';
    if (!saved) tools.firstChild.textContent = "This browser does not keep your marks: they are lost when you leave the page.";
    list.appendChild(tools);
    var module = list.dataset.module + "/";
    confirmInline(tools.querySelector("button"), "Clear this week's marks?", function () {
      Object.keys(d2.checked).forEach(function (task) { if (task.indexOf(module) === 0) delete d2.checked[task]; });
      save();
      rows.forEach(function (row) { row.querySelector("input").checked = false; });
      update();
    });
    update();
  }

  // 4. A link to a section can land too high while the code editors are still being
  //    laid out: return to the section a few times, until the student scrolls.
  if (location.hash) {
    var target = null;
    try { target = document.getElementById(decodeURIComponent(location.hash.slice(1))); } catch (error) { target = null; }
    if (target) {
      var moved = false;
      ["wheel", "touchstart", "keydown", "mousedown"].forEach(function (type) {
        window.addEventListener(type, function () { moved = true; }, { passive: true, once: true });
      });
      [600, 1500, 3000].forEach(function (ms) {
        setTimeout(function () { if (!moved && !target.closest(".trk-filtered")) target.scrollIntoView(); }, ms);
      });
    }
  }
})();
