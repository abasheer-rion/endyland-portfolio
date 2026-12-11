// Guest parking app project page. Only this page loads this file.
// setupPage() adds the entrances. The packets in the flow diagram pause while the diagram is off screen.
import { setupPage } from '../page.js';

setupPage();

const io = new IntersectionObserver((es) => {
  for (const e of es) { if (e.isIntersecting) e.target.unpauseAnimations?.(); else e.target.pauseAnimations?.(); }
});
for (const svg of document.querySelectorAll('svg.arch')) io.observe(svg);
