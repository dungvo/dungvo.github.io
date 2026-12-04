(() => {
  const gallery = document.getElementById('vat-lieu');
  const player = gallery.querySelector('video');
  const choices = [...gallery.querySelectorAll('[data-film]')];
  const title = gallery.querySelector('h2');
  const caption = gallery.querySelector('.film-caption');
  const slow = gallery.querySelector('.film-speed');
  const loop = gallery.querySelector('.film-loop');
  const compare = gallery.querySelector(".film-compare");
  const previousNotes = [
    'Sáu luồng lửa cuộn lên từ miệng lò. Nhìn qua vùng khí nóng để thấy mép gạch rung và ánh than hắt xuống nền.',
    'An gom lửa ở mũi kiếm rồi phóng ra một lưỡi lửa cong. Lớp lửa được tách từ phim quay thật và uốn theo chuyển động của chiêu.',
    'An kéo một dải nước khỏi đầu kiếm. Vòm đá phía sau biến dạng trong lớp nước mỏng, bọt văng khỏi mép khi dòng nước đổi hướng.',
    'Trích diễn hoạt từ Quality Slice 02. Ba lưỡi trăng rời An theo nhịp lệch nhau, đánh lõi đồng rồi đổi đường về khi An lướt.'
  ];
  const notes = [previousNotes[0],
    'Cận lưỡi thép khi xoay qua lò. Ánh cam chạy dọc mặt vát, lửa bám vào mép nóng rồi tàn bay tách ra.',
    'Mũi kiếm hạ xuống mặt nước. Nhìn phần thép chìm dưới mặt, vành nước dựng lên rồi vỡ thành giọt và lan ra thành sóng.',
    'Ba lưỡi trăng lần lượt chạm thân chuông đồng. Mặt thép đổi ánh theo góc xoay, chuông rung rồi lắng dần sau mỗi lần chạm.'
  ];
  let previous = false;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
  let index = 0;
  let repeat = false;
  let speed = 1;

  function show(i, autoplay, old = false) {
    index = i;
    const choice = choices[i];
    const original = choice.dataset.film === 'forge';
    previous = !original && old;
    compare.hidden = original;
    compare.setAttribute('aria-pressed', String(previous));
    compare.textContent = previous ? 'Trở về bản mới' : 'Xem bản trước';
    const file = 'reels/' + choice.dataset.film + (original || previous ? '' : '-study');
    choices.forEach((button, n) => button.setAttribute('aria-pressed', String(n === i)));
    title.textContent = choice.textContent.trim() + (previous ? ' · Bản trước' : '');
    caption.textContent = (previous ? previousNotes : notes)[i];
    player.setAttribute('aria-label', title.textContent);
    gallery.querySelector('.film-credit').hidden = choice.dataset.film !== 'cinder';
    player.poster = file + '.jpg';
    player.src = file + '.mp4';
    player.playbackRate = speed;
    if (autoplay) player.play().catch(() => { /* Native controls allow playback when autoplay is restricted. */ });
  }

  choices.forEach((button,i) => button.addEventListener('click', () => show(i,true)));
  player.addEventListener('loadedmetadata', () => { player.playbackRate = speed; });
  player.addEventListener('ended', () => show(repeat ? index : (index + 1) % choices.length, true, repeat && previous));
  compare.addEventListener('click', () => show(index, true, !previous));
  slow.addEventListener('click', () => {
    speed = speed === 1 ? .5 : 1;
    player.playbackRate = speed;
    slow.setAttribute('aria-pressed', String(speed === .5));
  });
  loop.addEventListener('click', () => {
    repeat = !repeat;
    loop.setAttribute('aria-pressed', String(repeat));
  });
  const selected = choices.findIndex(choice => '#' + choice.dataset.film === location.hash);
  show(Math.max(0, selected), !reduced);
  if (selected >= 0) gallery.scrollIntoView({block:"start"});
})();
