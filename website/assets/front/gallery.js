// Front-page figure gallery: arrows and dots for a scroll-snap track. The arrows
// wrap around: next after the last figure shows the first, and back again.
// Without JavaScript the track still scrolls and every figure is reachable.
(function () {
  "use strict";

  function setUp(gallery) {
    var track = gallery.querySelector(".gallery-track");
    var slides = Array.prototype.slice.call(track.querySelectorAll(".gallery-slide"));
    var dots = Array.prototype.slice.call(gallery.querySelectorAll(".gallery-dot"));
    var arrows = Array.prototype.slice.call(gallery.querySelectorAll(".gallery-arrow"));
    if (!slides.length) return;

    // A slide's position inside the track's scrolled content. offsetLeft is
    // measured from the page, not the track, and is wrong by the page margin.
    function leftOf(slide) {
      return slide.getBoundingClientRect().left - track.getBoundingClientRect().left + track.scrollLeft;
    }

    function current() {
      var middle = track.scrollLeft + track.clientWidth / 2;
      var best = 0;
      var smallest = Infinity;
      slides.forEach(function (slide, index) {
        var centre = leftOf(slide) + slide.offsetWidth / 2;
        var distance = Math.abs(centre - middle);
        if (distance < smallest) {
          smallest = distance;
          best = index;
        }
      });
      return best;
    }

    function show(index) {
      var slide = slides[(index % slides.length + slides.length) % slides.length];
      track.scrollTo({
        left: leftOf(slide) - (track.clientWidth - slide.offsetWidth) / 2,
        behavior: "smooth"
      });
    }

    function update() {
      var index = current();
      dots.forEach(function (dot, i) {
        dot.classList.toggle("is-current", i === index);
        dot.setAttribute("aria-selected", i === index ? "true" : "false");
      });
    }

    arrows.forEach(function (arrow) {
      arrow.addEventListener("click", function () {
        show(current() + Number(arrow.dataset.step));
      });
    });

    dots.forEach(function (dot) {
      dot.setAttribute("role", "tab");
      dot.addEventListener("click", function () {
        show(Number(dot.dataset.slide));
      });
    });

    var waiting = false;
    track.addEventListener("scroll", function () {
      if (waiting) return;
      waiting = true;
      window.requestAnimationFrame(function () {
        waiting = false;
        update();
      });
    });

    window.addEventListener("resize", update);
    gallery.classList.add("has-controls");
    update();
  }

  function start() {
    Array.prototype.forEach.call(document.querySelectorAll("[data-gallery]"), setUp);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start);
  } else {
    start();
  }
})();
