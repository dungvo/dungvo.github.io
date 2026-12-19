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
  const art = {
    "think-in-chunks":"Intent → Chunk → Speech",
    "to-for":"TO →  /  FOR ♥",
    "discover-solve":"Discover → Understand → Fix",
    "time-and-experience":"Then  ·····→  Now",
    "ed-endings":"/t/  ·  /d/  ·  /ɪd/",
    "clarify-meetings":"Ask → Check → Act",
    "structured-interview":"Context → Action → Result"
  };
  const labels = {compare:"Compare",flow:"Understand the process",build:"Build the message",dialogue:"In conversation",recall:"Teach it back",timeline:"Connect time and meaning"};
  const pad = n => String(n).padStart(2,"0");
  function persist() {
    try { localStorage.setItem(key, JSON.stringify([...completed])); return true; } catch { return false; }
  }
  function renderLibrary() {
    const total = decks.reduce((sum,d)=>sum+d.slides.length,0);
    $("catalogSummary").textContent = decks.length + " chủ đề chuyên sâu · " + total + " slides · luyện nói & lời dẫn song ngữ";
    $("libraryProgress").textContent = completed.size + " / " + decks.length;
    $("libraryMeter").style.width = (completed.size/decks.length*100) + "%";
    $("filters").innerHTML = categories.map(item=>'<button class="filter" data-filter="'+esc(item)+'" aria-pressed="'+(category===item)+'">'+esc(item)+'</button>').join("");
    $("deckGrid").innerHTML = decks.filter(item=>category==="All"||item.category===category).map(item=>'<button class="deck-card" data-deck="'+esc(item.id)+'" data-accent="'+esc(item.accent)+'"><span class="deck-art"><span class="art-label">'+esc(item.category)+'</span><span class="art-main">'+esc(art[item.id] || item.title)+'</span></span><span class="deck-body"><span class="deck-meta"><span>'+esc(item.level)+' · '+item.slides.length+' slides</span><span>'+(completed.has(item.id)?'✓ Teach-back done':'')+'</span></span><span class="deck-title">'+esc(item.title)+'</span><span class="deck-vi">'+esc(item.vi)+'</span><span class="benefit">'+esc(item.benefit)+'</span><span class="deck-cta"><span>Open lesson</span><span aria-hidden="true">→</span></span></span></button>').join("");
  }
  function stopAudio() {
    if ("speechSynthesis" in window) speechSynthesis.cancel();
    $("audioStatus").textContent = "";
  }
  function speak(rate) {
    stopAudio();
    if (!("speechSynthesis" in window) || !("SpeechSynthesisUtterance" in window)) {
      $("audioStatus").textContent = "Thiết bị này không hỗ trợ đọc văn bản. Bạn vẫn có thể đọc to ví dụ."; return;
    }
    const text = deck.slides[slideIndex].audio;
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = "en-US"; utterance.rate = rate;
    const voices = speechSynthesis.getVoices().filter(voice=>voice.lang.toLowerCase().startsWith("en"));
    const voice = voices.find(v=>v.lang.toLowerCase()==="en-us") || voices[0];
    if (voice) utterance.voice = voice;
    utterance.onstart = ()=>{$("audioStatus").textContent = rate<1?"Đang đọc chậm…":"Đang đọc ví dụ…";};
    utterance.onend = ()=>{$("audioStatus").textContent = "";};
    utterance.onerror = event=>{if (!["canceled","interrupted"].includes(event.error)) $("audioStatus").textContent="Không phát được âm thanh. Hãy kiểm tra giọng đọc và âm lượng của thiết bị.";};
    speechSynthesis.speak(utterance);
  }
  function renderSlide() {
    const s = deck.slides[slideIndex];
    stopAudio();
    $("slide").dataset.type = s.type;
    $("slide").dataset.accent = deck.accent;
    const arrows = ["flow","build","timeline"].includes(s.type);
    const cards = s.items.map((item,i)=>{
      const card='<div class="slide-card"><span class="slide-label">'+esc(item[0])+'</span><strong class="slide-value" lang="en">'+esc(item[1])+'</strong><span class="slide-detail" lang="en">'+esc(item[2])+'</span></div>';
      return (arrows&&i>0?'<span class="arrow" aria-hidden="true">'+(s.type==="build"?"+":"→")+'</span>':"")+card;
    }).join("");
    $("slide").innerHTML = '<p class="slide-kicker">'+esc(labels[s.type])+'</p><h2 id="slideTitle" lang="en">'+esc(s.title)+'</h2><p class="slide-sub" lang="en">'+esc(s.sub)+'</p><div class="slide-art">'+cards+'</div><p class="takeaway"><span>Remember</span><strong lang="en">'+esc(s.takeaway)+'</strong></p><div class="slide-footer"><span>ENGLISH KNOWLEDGE STUDIO · '+esc(deck.category.toUpperCase())+'</span><span>'+pad(slideIndex+1)+' / '+pad(deck.slides.length)+'</span></div>';
    $("slideSelect").value = String(slideIndex);
    $("prevSlide").disabled = slideIndex===0;
    $("nextSlide").disabled = slideIndex===deck.slides.length-1;
    $("slideMeter").style.width = ((slideIndex+1)/deck.slides.length*100)+"%";
    $("counter").textContent = "Slide "+(slideIndex+1)+" / "+deck.slides.length;
    $("slideOutline").querySelectorAll("button").forEach((button,i)=>{
      if (i===slideIndex) button.setAttribute("aria-current","step");
      else button.removeAttribute("aria-current");
    });
    $("noteEn").textContent = s.en; $("noteVi").textContent = s.vi;
    $("recallPrompt").textContent = s.prompt; $("recallAnswer").textContent = s.answer;
    $("recallAnswer").hidden = true;
    $("reveal").textContent = "Hiện câu gợi ý"; $("reveal").setAttribute("aria-expanded","false");
    $("copyNotes").textContent = "Copy";
    $("teachBack").hidden = slideIndex!==deck.slides.length-1;
    $("markComplete").setAttribute("aria-pressed",String(completed.has(deck.id)));
    $("markComplete").textContent = completed.has(deck.id)?"✓ Đã trình bày":"Tôi đã trình bày";
    document.title = s.title + " · English Knowledge Studio";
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
      $("slideOutline").innerHTML=deck.slides.map((s,i)=>'<li><button class="outline-btn" data-slide="'+i+'"><span>'+pad(i+1)+'</span>'+esc(s.title)+'</button></li>').join("");
      $("slideSelect").innerHTML=deck.slides.map((s,i)=>'<option value="'+i+'">'+pad(i+1)+' · '+esc(s.title)+'</option>').join("");
    }
    slideIndex=Math.max(0,Math.min(deck.slides.length-1,index));
    $("library").hidden=true; $("viewer").hidden=false;
    renderSlide();
    if (first) window.scrollTo(0,0);
  }
  function showLibrary() {
    stopAudio(); setPresentation(false); $("viewer").hidden=true; $("library").hidden=false;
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
    if (on) {window.scrollTo(0,0); $("exitPresent").focus();}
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
    showNotes=!showNotes; $("study").hidden=!showNotes;
    if (!showNotes) stopAudio();
    $("toggleNotes").setAttribute("aria-pressed",String(!showNotes));
    $("toggleNotes").textContent=showNotes?"Ẩn ghi chú":"Hiện ghi chú";
  });
  $("present").addEventListener("click",()=>{stopAudio();setPresentation(true);});
  $("exitPresent").addEventListener("click",()=>{setPresentation(false); $("present").focus();});
  $("listen").addEventListener("click",()=>speak(.96));
  $("slow").addEventListener("click",()=>speak(.72));
  $("stopAudio").addEventListener("click",stopAudio);
  $("copyNotes").addEventListener("click",async()=>{
    try {await navigator.clipboard.writeText(deck.slides[slideIndex].en);$("copyNotes").textContent="Copied";}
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
