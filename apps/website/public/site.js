document.documentElement.classList.add('js');
const toggle = document.querySelector('.menu-toggle');
const nav = document.querySelector('#main-nav');
function closeMenu() {
  toggle?.setAttribute('aria-expanded', 'false');
  nav?.classList.remove('is-open');
}
toggle?.addEventListener('click', () => {
  const expanded = toggle.getAttribute('aria-expanded') !== 'true';
  toggle.setAttribute('aria-expanded', String(expanded));
  nav.classList.toggle('is-open', expanded);
});
nav?.addEventListener('click', event => {
  if (event.target.closest('a')) closeMenu();
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && toggle?.getAttribute('aria-expanded') === 'true') {
    closeMenu();
    toggle.focus();
  }
});
document.addEventListener('click', event => {
  if (!event.target.closest('.header-inner')) closeMenu();
});
window.matchMedia('(min-width: 761px)').addEventListener('change', closeMenu);

// Keep the poster still until play is requested. Native controls take over
// after that first click; without JavaScript, they remain available throughout.
for (const video of document.querySelectorAll('.phone-frame video')) {
  const play = document.createElement('button');
  play.type = 'button';
  play.className = 'video-play';
  play.setAttribute('aria-label', 'Play Pocket Mayhem gameplay video');
  const icon = document.createElement('span');
  icon.className = 'play-triangle';
  icon.setAttribute('aria-hidden', 'true');
  play.append(icon);
  video.parentElement.append(play);
  video.controls = false;
  play.addEventListener('click', async () => {
    play.disabled = true;
    play.setAttribute('aria-label', 'Loading gameplay video');
    try {
      await video.play();
    } catch {
      // Let the browser explain playback/network errors and offer a retry.
    } finally {
      video.controls = true;
      play.hidden = true;
      video.focus();
    }
  });
}
