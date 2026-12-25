// The "Track" design: panels that open from a track, "you are here" while
// reading, and solved exercises. Every page still works without this script:
// the tracks are ordinary links and all panels are shown.
(function () {
  "use strict";
  document.documentElement.classList.add("trk-js");

  // The script runs at the end of the page. The navigation is written at the
  // top of the text; move it above the page columns so it spans the window.
  var above = document.querySelector(".trk-above");
  var columns = document.getElementById("quarto-content");
  if (above && columns) columns.parentNode.insertBefore(above, columns);

  // On a narrow screen, bring the current module into view.
  var here = document.querySelector('.trk-strip a[aria-current]');
  if (here) {
    var strip = here.closest(".trk-scroll");
    strip.scrollLeft = here.offsetLeft - strip.clientWidth / 2 + here.offsetWidth / 2;
  }

  // Course map (home page) and week (module page): a block opens its panel.
  document.querySelectorAll('[data-track="course"], [data-track="week"]').forEach(function (track) {
    var links = Array.prototype.slice.call(track.querySelectorAll(".trk-line > a"));
    var shape = track.querySelector(".trk-zoom polygon");
    var line = track.querySelector(".trk-line");

    // Quarto rewrites "#x" links to full URLs, so targets are read from link.hash.
    function zoom(link) {
      var box = line.getBoundingClientRect(), at = link.getBoundingClientRect();
      if (!box.width) return;
      var from = (at.left - box.left) / box.width * 1000, to = (at.right - box.left) / box.width * 1000;
      shape.setAttribute("points", from + ",4 " + to + ",4 1000,40 0,40");
    }
    function open(link) {
      links.forEach(function (other) {
        if (other === link) other.setAttribute("aria-current", "true");
        else other.removeAttribute("aria-current");
      });
      var panel = document.getElementById(link.hash.slice(1));
      Array.prototype.forEach.call(panel.parentNode.children, function (other) {
        other.classList.toggle("is-on", other === panel);
      });
      zoom(link);
    }
    links.forEach(function (link) {
      link.addEventListener("click", function (event) {
        if (event.ctrlKey || event.metaKey || event.shiftKey) return;
        event.preventDefault();
        open(link);
      });
    });
    var asked = links.find(function (link) { return link.hash === location.hash; });
    open(asked || links[0]);
    var refit = function () { zoom(track.querySelector('.trk-line > a[aria-current]')); };
    window.addEventListener("resize", refit);
    if (document.fonts) document.fonts.ready.then(refit);
  });

  // Sections of a guide, exercises of a practice page: mark the one on screen.
  var list = document.querySelector(".trk-sections");
  if (!list) return;
  var items = Array.prototype.slice.call(list.querySelectorAll(".trk-line > a")).map(function (link) {
    return { link: link, section: document.getElementById(link.hash.slice(1)) };
  }).filter(function (item) { return item.section; });
  var note = list.querySelector("[data-here]");
  var header = document.getElementById("quarto-header");
  var current = null;

  function describe(item) {
    note.textContent = "";
    if (!item) return;
    var name = document.createElement("b");
    name.textContent = item.link.dataset.name;
    note.append(name, " (" + item.link.dataset.note + ")");
  }
  function place() {
    // The site header slides away while scrolling down; stay just below it.
    var hidden = header && header.classList.contains("headroom--unpinned");
    var top = header && !hidden ? header.offsetHeight : 0;
    list.parentNode.style.setProperty("--trk-top", top + "px");
    // A section jumped to lands about 90 px below the track once the header has
    // slid away (scroll-margin-top in track.css), so the reading line sits 120 px below.
    var line = list.getBoundingClientRect().bottom + 120, found = null;
    items.forEach(function (item) { if (item.section.getBoundingClientRect().top <= line) found = item; });
    found = found || items[0];
    if (found === current) return;
    current = found;
    items.forEach(function (item) {
      if (item === found) item.link.setAttribute("aria-current", "location");
      else item.link.removeAttribute("aria-current");
    });
    describe(found);
    var scroller = list.querySelector(".trk-scroll");
    if (scroller.scrollWidth > scroller.clientWidth) {
      scroller.scrollLeft = found.link.offsetLeft - scroller.clientWidth / 2;
    }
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
  items.forEach(function (item) {
    ["mouseenter", "focus"].forEach(function (type) { item.link.addEventListener(type, function () { describe(item); }); });
    ["mouseleave", "blur"].forEach(function (type) { item.link.addEventListener(type, function () { describe(current); }); });
  });
  place();

  // Solved exercises are remembered in this browser only.
  if (list.dataset.track !== "exercises") return;
  var key = "track-solved:" + location.pathname.split("/").pop();
  var solved = {};
  try { solved = JSON.parse(localStorage.getItem(key)) || {}; } catch (error) { /* storage is off */ }
  function mark(item) {
    if (item.link.classList.contains("is-solved")) return;
    item.link.classList.add("is-solved");
    item.link.setAttribute("aria-label", item.link.getAttribute("aria-label") + ", solved");
  }
  items.forEach(function (item) { if (solved[item.section.id]) mark(item); });
  new MutationObserver(function () {
    items.forEach(function (item) {
      if (solved[item.section.id] || !item.section.querySelector(".exercise-grade.alert-success")) return;
      solved[item.section.id] = 1;
      mark(item);
      try { localStorage.setItem(key, JSON.stringify(solved)); } catch (error) { /* storage is off */ }
    });
  }).observe(document.querySelector("main"), { childList: true, subtree: true });
})();
