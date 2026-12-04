(() => {
  const section = document.querySelector('#gameplay-tham-khao');
  const screen = section.querySelector('.reference-screen');
  const credit = section.querySelector('.reference-credit');
  const links = [...section.querySelectorAll('[data-until]')];

  for (const link of links) {
    link.addEventListener('click', event => {
      if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      const source = new URL(link.href);
      const frame = document.createElement('iframe');
      const params = new URLSearchParams({
        start: source.searchParams.get('t'), end: link.dataset.until,
        autoplay: '1', playsinline: '1', rel: '0'
      });
      frame.src = 'https://www.youtube-nocookie.com/embed/' + source.searchParams.get('v') + '?' + params;
      frame.title = link.querySelector('strong').textContent;
      frame.allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture';
      frame.allowFullscreen = true;
      frame.referrerPolicy = 'strict-origin-when-cross-origin';
      document.querySelector('#vat-lieu video').pause();
      links.forEach(item => item.removeAttribute('aria-current'));
      link.setAttribute('aria-current', 'true');
      credit.href = link.href;
      credit.textContent = 'Mở trên YouTube · ' + link.dataset.credit;
      screen.replaceChildren(frame);
      screen.hidden = credit.hidden = false;
      screen.scrollIntoView({ block: 'nearest' });
    });
  }
})();
