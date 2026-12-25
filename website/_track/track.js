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
  new MutationObserver(function () {
    items.forEach(function (item) {
      if (solved[item.section.id] || !item.section.querySelector(".exercise-grade.alert-success")) return;
      solved[item.section.id] = 1;
      mark(item);
      try { localStorage.setItem(key, JSON.stringify(solved)); } catch (error) { /* storage is off */ }
    });
  }).observe(document.querySelector("main") || document.body, { childList: true, subtree: true });
})();
