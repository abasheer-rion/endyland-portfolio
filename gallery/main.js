// Gallery lightbox. Without this script the photos are plain figures. With it, each photo opens in a dialog:
// Escape closes, Left and Right Arrow move between photos, Tab stays inside the dialog (the browser makes the
// page behind it inert), and focus returns to the photo that was opened.
(function () {
  var dlg = document.getElementById('g-lb');
  if (!dlg || typeof dlg.showModal !== 'function') return;
  var big = document.getElementById('g-lb-img');
  var cap = document.getElementById('g-lb-cap');
  var count = document.getElementById('g-lb-count');
  var prev = document.getElementById('g-lb-prev');
  var next = document.getElementById('g-lb-next');
  var close = document.getElementById('g-lb-close');
  var figs = Array.prototype.slice.call(document.querySelectorAll('.g-fig'));
  var buttons = [];
  var at = 0;

  function show(i) {
    at = (i + figs.length) % figs.length;
    var img = figs[at].querySelector('.g-img');
    big.src = img.currentSrc || img.src;
    big.alt = img.alt;
    big.width = img.getAttribute('width');
    big.height = img.getAttribute('height');
    cap.textContent = figs[at].querySelector('.g-cap').textContent + ' ' + figs[at].querySelector('.g-date').textContent;
    count.textContent = (at + 1) + ' of ' + figs.length;
  }
  figs.forEach(function (fig, i) {
    var img = fig.querySelector('.g-img');
    var b = document.createElement('button');
    b.type = 'button';
    b.className = 'g-open';
    b.setAttribute('aria-haspopup', 'dialog');
    img.parentNode.insertBefore(b, img);
    b.appendChild(img);
    buttons.push(b);
    b.addEventListener('click', function () { show(i); dlg.showModal(); close.focus(); });
  });
  prev.addEventListener('click', function () { show(at - 1); });
  next.addEventListener('click', function () { show(at + 1); });
  close.addEventListener('click', function () { dlg.close(); });
  dlg.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowLeft') { e.preventDefault(); show(at - 1); }
    else if (e.key === 'ArrowRight') { e.preventDefault(); show(at + 1); }
    else if (e.key === 'Tab') {
      var ring = [prev, next, close];
      var first = ring[0], last = ring[ring.length - 1];
      if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    }
  });
  dlg.addEventListener('click', function (e) { if (e.target === dlg) dlg.close(); });
  dlg.addEventListener('close', function () { buttons[at].focus(); });
})();
