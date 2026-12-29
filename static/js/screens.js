// The FOG screens on the home page: shows each one for 5 seconds, and plays the clip of the small computer.
(function () {
  'use strict';
  var SHOW_MS = 5000;
  var root = document.getElementById('fog-screens');
  if (!root) { return; }
  var shots = root.querySelectorAll('.fog-screens__view img');
  var picks = root.querySelectorAll('.fog-screens__pick');
  var pause = root.querySelector('.fog-screens__pause');
  var clip = root.querySelector('.fog-client video');
  var at = 0;
  var timer = null;
  // A visitor who asked for less motion starts with the rotation off.
  var playing = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  // The pointer is on the screen: wait, so that nothing moves while they read.
  var held = false;

  function show(n) {
    at = n;
    shots.forEach(function (shot, i) {
      shot.classList.toggle('is-shown', i === n);
      if (i === n) {
        shot.removeAttribute('aria-hidden');
        picks[i].setAttribute('aria-current', 'true');
      } else {
        shot.setAttribute('aria-hidden', 'true');
        picks[i].removeAttribute('aria-current');
      }
    });
  }

  function next() {
    for (var i = 1; i < shots.length; i++) {
      var n = (at + i) % shots.length;
      // On a slow line, keep the current screen until the next one is loaded.
      if (!shots[n].complete) { return; }
      // A picture that failed to load has no width: go to the one after it.
      if (shots[n].naturalWidth) { show(n); return; }
    }
  }

  function run() {
    clearInterval(timer);
    timer = playing && !held && !document.hidden ? setInterval(next, SHOW_MS) : null;
    if (playing && !document.hidden) {
      // A browser can refuse to play, for example to save power. Its still picture stays.
      clip.play().catch(function () {});
    } else {
      clip.pause();
    }
  }

  function setPlaying(on) {
    playing = on;
    pause.setAttribute('aria-label', on ? 'Pause' : 'Play');
    pause.firstElementChild.textContent = on ? 'pause' : 'play_arrow';
    run();
  }

  function hold(on) {
    // Only a mouse: after a tap on a touch screen, nothing says that the finger left.
    return function (e) {
      if (e.pointerType === 'mouse') { held = on; run(); }
    };
  }

  // The script needs every screen now: a lazy one may never load while it is hidden.
  shots.forEach(function (shot) { shot.loading = 'eager'; });
  picks.forEach(function (pick, i) {
    pick.addEventListener('click', function () { show(i); setPlaying(false); });
  });
  pause.addEventListener('click', function () { setPlaying(!playing); });
  var lid = root.querySelector('.fog-screens__lid');
  lid.addEventListener('pointerenter', hold(true));
  lid.addEventListener('pointerleave', hold(false));
  document.addEventListener('visibilitychange', run);
  root.querySelector('.fog-screens__controls').hidden = false;
  setPlaying(playing);
}());
