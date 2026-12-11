// OpenDiag page. Only this page loads this file.
import { setupPage } from '../page.js';

setupPage();

// The packets in the diagram pause while it is off screen.
const io = new IntersectionObserver((es) => {
  for (const e of es) { if (e.isIntersecting) e.target.unpauseAnimations?.(); else e.target.pauseAnimations?.(); }
});
for (const svg of document.querySelectorAll('svg.arch')) io.observe(svg);
