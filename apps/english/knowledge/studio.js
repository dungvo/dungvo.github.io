(() => {
  "use strict";
  const decks = window.ENGLISH_KNOWLEDGE;
  const $ = id => document.getElementById(id);
  const esc = value => String(value).replace(/[&<>"']/g, char => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[char]));
  const key = "chunkLabKnowledgeTeachbackV1";
  let completed = new Set();
  try { const saved = JSON.parse(localStorage.getItem(key) || "[]"); if (Array.isArray(saved)) completed = new Set(saved.filter(id => decks.some(deck => deck.id === id))); } catch {}
  let deck = decks[0], slideIndex = 0, category = "All", showNotes = true, presenting = false;
  const categories = ["All", ...new Set(decks.map(item=>item.category))];
  const scenes = window.STUDIO_SCENES;
  const scene = () => scenes[deck.id][slideIndex];
  const imagePath = id => "scenes/" + String(id).padStart(2, "0") + ".webp";
  const pictureMarkup = (entry,size) => typeof entry[0] === "number" ? `<img width="${size}" height="${size}" src="${imagePath(entry[0])}" alt="">` : `<span class="mnemonic" aria-hidden="true">${esc(entry[7])}</span>`;
  const clean = text => text.replace(/[*]/g,"").replaceAll(" / ", " ").replace(/[→·]/g, ", ");
  const highlight = text => esc(text).replace(/[*][*]([^*]+)[*][*]/g, '<mark class="contrast">$1</mark>').replace(/[*]([^*]+)[*]/g, '<mark>$1</mark>');
  let recalling = false, playing = null;
  const pad = n => String(n).padStart(2,"0");
  function persist() {
    try { localStorage.setItem(key, JSON.stringify([...completed])); return true; } catch { return false; }
  }
  function renderLibrary() {
    const total = decks.reduce((sum,d)=>sum+d.slides.length,0);
    $("catalogSummary").textContent = decks.length + " chủ đề · " + total + " slide tình huống";
    $("libraryProgress").textContent = completed.size + " / " + decks.length;
    $("libraryMeter").style.width = (completed.size/decks.length*100) + "%";
    $("filters").innerHTML = categories.map(item=>'<button class="filter" data-filter="'+esc(item)+'" aria-pressed="'+(category===item)+'">'+esc(item)+'</button>').join("");
    $("deckGrid").innerHTML = decks.filter(item=>category==="All"||item.category===category).map(item=>{
      const cover = scenes[item.id][0];
      return `<button class="deck-card" data-deck="${esc(item.id)}">
        ${pictureMarkup(cover,362)}
        <span class="deck-body">
          <small>${esc(item.category)} · ${esc(item.level)} ${completed.has(item.id)?" · ✓ Đã giảng":""}</small>
          <strong lang="en">${esc(item.title)}</strong>
          <span>${esc(item.benefit)}</span>
        </span></button>`;
    }).join("");
  }
  function stopAudio() {
    playing = null;
    if ("speechSynthesis" in window) speechSynthesis.cancel();
    $("audioStatus").textContent = "";
    $("stopAudio").hidden=true;
  }
  function speak(rate,script=false) {
    stopAudio();
    const fail=()=>{ $("audioStatus").textContent="Không phát được âm thanh. Kiểm tra giọng tiếng Anh trên thiết bị."; };
    if (!("speechSynthesis" in window && "SpeechSynthesisUtterance" in window)) return fail();
    const text = script ? scene()[5] : clean(scene()[3]);
    const u = new SpeechSynthesisUtterance(text);
    u.lang="en-US"; u.rate=rate;
    const voices = speechSynthesis.getVoices().filter(v=>/^en/i.test(v.lang));
    const voice = voices.find(v=>/^en-US$/i.test(v.lang)) || voices[0];
    if(voice) u.voice=voice;
    playing = u;
    $("stopAudio").hidden=false;
    u.onend = u.onerror = event=>{
      if (playing!==u) return;
      playing=null; $("stopAudio").hidden=true;
      if(event.type==="error") fail();
    };
    speechSynthesis.speak(u);
  }
  function syncStudy() {
    $("study").hidden = recalling || !showNotes || presenting;
    $("toggleNotes").disabled=recalling;
    $("toggleNotes").setAttribute("aria-pressed",String(!showNotes));
    $("toggleNotes").textContent=showNotes?"Ẩn ghi chú":"Hiện ghi chú";
    $("memory").setAttribute("aria-pressed",String(recalling));
    $("memory").textContent=recalling?"Xem câu mẫu":"Nhìn tranh tự nói";
    $("viewer").classList.toggle("recalling",recalling);
    $("listen").hidden=$("slow").hidden=recalling;
    $("slideSelect").replaceChildren(...deck.slides.map((s,i)=>{
      const name=recalling ? "Cảnh "+(i+1) : pad(i+1)+" · "+scenes[deck.id][i][2];
      return new Option(name,String(i),false,i===slideIndex);
    }));
    document.title = (recalling?"Nhìn tranh tự nói":scene()[2]) + " · English Knowledge Studio";
  }
  function drawPicture() {
    const [id,alt,idea,example,cue] = scene();
    const picture = document.createElement(typeof id === "number" ? "img" : "div");
    if (typeof id === "number") {
      picture.alt=alt; picture.width=362; picture.height=362;
      picture.onerror=()=>{picture.replaceWith(Object.assign(document.createElement("p"),{textContent:alt}));};
      picture.src=imagePath(id);
    } else {
      picture.className="mnemonic";
      picture.setAttribute("aria-hidden","true");
      picture.textContent=scene()[7];
    }
    const text = document.createElement("div");
    text.className="idea";
    text.innerHTML = recalling ?
      `<h2 id="slideTitle" lang="vi">${esc(cue)}</h2>` :
      `<h2 id="slideTitle">${esc(idea)}</h2><p>${highlight(example)}</p>`;
    $("slide").replaceChildren(picture,text);
    syncStudy();
  }
  function renderSlide() {
    const s = deck.slides[slideIndex];
    stopAudio();
    drawPicture();
    $("prevSlide").disabled = slideIndex===0;
    $("nextSlide").disabled = slideIndex===deck.slides.length-1;
    $("slideMeter").style.width = ((slideIndex+1)/deck.slides.length*100)+"%";
    $("counter").textContent = "Slide "+(slideIndex+1)+" / "+deck.slides.length;
    $("slideOutline").querySelectorAll("button").forEach((button,i)=>{
      if (i===slideIndex) button.setAttribute("aria-current","step");
      else button.removeAttribute("aria-current");
    });
    $("noteEn").textContent = scene()[5]; $("noteVi").textContent = scene()[6];
    $("more").open=false;
    $("examples").innerHTML = `<h3 lang="en">${esc(s.title)}</h3><p>${esc(s.vi)}</p>
      <dl>${s.items.map(([label,value,detail])=>`<dt>${esc(label)}</dt><dd><b lang="en">${esc(value)}</b> <span>${esc(detail)}</span></dd>`).join("")}</dl>
      <p lang="en">${esc(s.en)}</p><strong lang="en">${esc(s.takeaway)}</strong>`;
    $("recallPrompt").textContent = s.prompt; $("recallAnswer").textContent = s.answer;
    $("recallAnswer").hidden = true;
    $("reveal").textContent = "Hiện câu gợi ý"; $("reveal").setAttribute("aria-expanded","false");
    $("copyNotes").textContent = "Sao chép";
    $("teachBack").hidden = slideIndex!==deck.slides.length-1;
    $("markComplete").setAttribute("aria-pressed",String(completed.has(deck.id)));
    $("markComplete").textContent = completed.has(deck.id)?"✓ Đã trình bày":"Tôi đã trình bày";
  }
  function showDeck(selected,index) {
    const first = $("viewer").hidden;
    if (first || deck.id!==selected.id) {
      deck=selected;
      $("lessonCategory").textContent = deck.category.toUpperCase()+" · "+deck.level;
      $("lessonTitle").textContent = deck.title; $("lessonVi").textContent=deck.vi;
      $("lessonGoal").textContent=deck.goal; $("lessonBenefit").textContent=deck.benefit;
      $("outlineCount").textContent=deck.slides.length+" slides";
      $("practiceLink").href="../#"+deck.practice;
      $("practiceLink").textContent="Luyện tiếp · "+deck.practiceLabel+" →";
      $("practiceLinkBottom").href=$("practiceLink").href;
      $("practiceLinkBottom").textContent=$("practiceLink").textContent;
      $("slideOutline").innerHTML=scenes[deck.id].map((entry,i)=>
        `<li><button class="outline-btn" aria-label="Cảnh ${i+1}" data-slide="${i}">${pictureMarkup(entry,54)}<span>${esc(entry[2])}</span></button></li>`).join("");
    }
    slideIndex=Math.max(0,Math.min(deck.slides.length-1,index));
    $("library").hidden=true; $("viewer").hidden=false;
    renderSlide();
    if (first) window.scrollTo({top:0,behavior:"instant"});
    else if ($("slide").getBoundingClientRect().top < -2) $("slide").scrollIntoView({block:"start",behavior:"instant"});
  }
  function showLibrary() {
    stopAudio(); recalling=false; setPresentation(false); $("viewer").hidden=true; $("library").hidden=false;
    renderLibrary(); document.title="English Knowledge Studio · Chunk Lab"; window.scrollTo(0,0);
  }
  function route() {
    const raw = location.hash.slice(1);
    const [id,number] = raw.split("/");
    const selected = decks.find(item=>item.id===id);
    if (selected) {
      const parsed = Number.parseInt(number,10);
      showDeck(selected, Number.isFinite(parsed)?parsed-1:0);
    } else showLibrary();
  }
  function navigate(id,index=0) {
    const hash=id==="library"?"#library":"#"+id+"/"+(index+1);
    if (location.hash===hash) route(); else location.hash=hash;
  }
  function move(n) {
    if ($("viewer").hidden) return;
    const next=Math.max(0,Math.min(deck.slides.length-1,n));
    if (next!==slideIndex) navigate(deck.id,next);
  }
  function setPresentation(on) {
    presenting=on; document.body.classList.toggle("presentation-mode",on);
    $("present").setAttribute("aria-pressed",String(on)); $("exitPresent").hidden=!on;
    if (!$("viewer").hidden) syncStudy();
    if (on) {window.scrollTo(0,0); $("exitPresent").focus({preventScroll:true});}
  }
  $("filters").addEventListener("click",event=>{
    const button=event.target.closest("[data-filter]"); if (!button) return; category=button.dataset.filter; renderLibrary();
    [...$("filters").children].find(item=>item.dataset.filter===category)?.focus();
  });
  $("deckGrid").addEventListener("click",event=>{
    const button=event.target.closest("[data-deck]"); if (button) navigate(button.dataset.deck);
  });
  $("startLearning").addEventListener("click",()=>navigate(decks[0].id));
  $("backLibrary").addEventListener("click",()=>navigate("library"));
  $("slideOutline").addEventListener("click",event=>{
    const button=event.target.closest("[data-slide]"); if (button) move(Number(button.dataset.slide));
  });
  $("slideSelect").addEventListener("change",event=>move(Number(event.target.value)));
  $("prevSlide").addEventListener("click",()=>move(slideIndex-1));
  $("nextSlide").addEventListener("click",()=>move(slideIndex+1));
  $("toggleNotes").addEventListener("click",()=>{
    showNotes=!showNotes;
    if (!showNotes) stopAudio();
    syncStudy();
  });
  $("memory").addEventListener("click",()=>{
    stopAudio(); recalling=!recalling; drawPicture();
  });
  $("readNotes").addEventListener("click",()=>speak(.86,true));
  $("present").addEventListener("click",()=>{stopAudio();setPresentation(true);});
  $("exitPresent").addEventListener("click",()=>{setPresentation(false); $("present").focus();});
  $("listen").addEventListener("click",()=>speak(.96));
  $("slow").addEventListener("click",()=>speak(.72));
  $("stopAudio").addEventListener("click",stopAudio);
  $("copyNotes").addEventListener("click",async()=>{
    try {await navigator.clipboard.writeText(scene()[5]);$("copyNotes").textContent="Copied";}
    catch {const range=document.createRange();range.selectNodeContents($("noteEn"));const selection=window.getSelection();selection.removeAllRanges();selection.addRange(range);$("copyNotes").textContent="Select & copy";}
  });
  $("reveal").addEventListener("click",()=>{
    const answer=$("recallAnswer"); answer.hidden=!answer.hidden;
    $("reveal").setAttribute("aria-expanded",String(!answer.hidden));
    $("reveal").textContent=answer.hidden?"Hiện câu gợi ý":"Ẩn câu gợi ý";
  });
  $("markComplete").addEventListener("click",()=>{
    if (completed.has(deck.id)) completed.delete(deck.id); else completed.add(deck.id);
    const saved=persist();
    $("markComplete").setAttribute("aria-pressed",String(completed.has(deck.id)));
    $("markComplete").textContent=completed.has(deck.id)?"✓ Đã trình bày":"Tôi đã trình bày";
    if (!saved) $("audioStatus").textContent="Không lưu được vào trình duyệt; thay đổi chỉ có hiệu lực trong phiên này.";
  });
  document.addEventListener("keydown",event=>{
    if (event.key==="Escape"&&presenting){setPresentation(false);$("present").focus();return;}
    if ($("viewer").hidden || event.altKey||event.ctrlKey||event.metaKey||["INPUT","SELECT","TEXTAREA"].includes(event.target.tagName)||event.target.isContentEditable) return;
    if (event.key==="ArrowRight"){event.preventDefault();move(slideIndex+1);}
    if (event.key==="ArrowLeft"){event.preventDefault();move(slideIndex-1);}
  });
  window.addEventListener("hashchange",route);
  route();
})();
