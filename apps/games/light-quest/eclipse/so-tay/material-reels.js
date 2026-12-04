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
  const wideNotes = [notes[0],
    'An chạy lấy đà, đưa kiếm qua vai rồi phóng lửa vào chuông. Theo dõi lửa rời mép thép và chuông nghiêng sau cú đánh.',
    'An đẩy một ngọn sóng dọc mép bến đá. Khi sóng vỗ vào vành chuông, nước bắn lên và dư sóng lan ra trên mặt hồ.',
    'Ba lưỡi trăng lần lượt rời An, vòng lên đánh chuông rồi tìm về khi An nhảy lùi trên cầu.'
  ];
  const surges = {
    cinder: {
      current: '-surge', prior: '-wide',
      caption: 'Lửa phóng thành dòng từ mũi kiếm tới Chuông Tàn, bùng ngược lên thân đồng rồi rơi tàn xuống nền lò.',
      priorCaption: wideNotes[1]
    },
    tide: {
      current: '-breaker', prior: '-surge',
      caption: 'Mũi sóng dựng lên từ bến đá. Theo dõi hình vòm đá và ánh đồng đổi hướng trong lớp nước, rồi mép sóng gập xuống, tung giọt và để lại vệt bọt trên hồ.',
      priorCaption: 'Nước dâng từ bến đá thành một con sóng cao. Ngọn sóng cuộn quanh vành chuông, vỡ ra thành bọt và nước tràn.'
    }
  };
  const angleLabel = gallery.querySelector('.film-angle');
  const angle = angleLabel.querySelector('select');
  const chapters = gallery.querySelector('.duel-chapters');
  const duelCaption = 'An giao đấu với Chuông Tàn trên cầu đá. Bật loa để nghe ba hồi chuông và chọn từng hồi để xem lại.';
  chapters.querySelectorAll('button').forEach(button => button.addEventListener('click', () => {
    player.currentTime = Number(button.dataset.second);
    player.play().catch(() => {});
  }));
  let previous = false;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
  let index = 0;
  let repeat = false;
  let speed = 1;

  function show(i, autoplay, old = false) {
    index = i;
    const choice = choices[i];
    const duel = choice.dataset.film === 'song-dau';
    const original = duel || choice.dataset.film === 'forge';
    chapters.hidden = !duel;
    previous = !original && old;
    compare.hidden = original;
    angleLabel.hidden = original;
    compare.setAttribute('aria-pressed', String(previous));
    compare.textContent = previous ? 'Trở về bản mới' : 'Xem bản trước';
    const film = choice.dataset.film;
    const surge = angle.value === 'wide' ? surges[film] : null;
    let suffix = original || previous ? '' : '-' + angle.value;
    if (surge) suffix = previous ? surge.prior : surge.current;
    const file = 'reels/' + film + suffix;
    choices.forEach((button, n) => button.setAttribute('aria-pressed', String(n === i)));
    title.textContent = choice.textContent.trim() + (previous ? ' · Bản trước' : '');
    const baseline = previous ? previousNotes[i] : angle.value === 'wide' ? wideNotes[i] : notes[i];
    caption.textContent = duel ? duelCaption : surge ? (previous ? surge.priorCaption : surge.caption) : baseline;
    player.setAttribute('aria-label', title.textContent);
    gallery.querySelector('.film-credit').hidden = !(duel || choice.dataset.film === 'cinder');
    player.poster = file + '.jpg';
    player.src = file + '.mp4';
    player.playbackRate = speed;
    if (autoplay) player.play().catch(() => { /* Native controls allow playback when autoplay is restricted. */ });
  }

  choices.forEach((button,i) => button.addEventListener('click', () => show(i,true)));
  player.addEventListener('loadedmetadata', () => { player.playbackRate = speed; });
  player.addEventListener('ended', () => show(repeat ? index : (index + 1) % choices.length, true, repeat && previous));
  angle.addEventListener('change', () => show(index, true));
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
  const hash = location.hash.slice(1);
  const selected = choices.findIndex(choice => [choice.dataset.film, choice.dataset.film+'-wide'].includes(hash));
  angle.value = selected >= 0 && !hash.endsWith('-wide') ? 'study' : 'wide';
  show(Math.max(0, selected), !reduced);
  if (selected >= 0) gallery.scrollIntoView({block:"start"});
})();
