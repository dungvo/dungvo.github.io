/* Original, public-safe daily-practice curriculum. No learner records. */
(() => {
  "use strict";
  const units = [
  [
    "morning-routine",
    "Morning routines",
    "Sinh hoạt buổi sáng",
    [
      [
        "⏰ → 🛏️",
        "wake up early",
        "I usually wake up early.",
        "Tôi thường thức dậy sớm.",
        "Usually thường đứng trước động từ chính.",
        "Describe when you wake up."
      ],
      [
        "🚿 → 🎒",
        "get ready for",
        "I get ready for the day.",
        "Tôi chuẩn bị cho ngày mới.",
        "Get ready for + danh từ; get ready to + động từ.",
        "Say you prepare for a class."
      ],
      [
        "📚 → 💬",
        "practice every day",
        "I practice English every day.",
        "Tôi luyện tiếng Anh mỗi ngày.",
        "Every day là cụm chỉ tần suất; everyday là tính từ.",
        "Describe one daily habit."
      ]
    ],
    [
      "What do you do after waking up?",
      "I get ready for the day and practice English.",
      "Do you do that every day?",
      "Yes, I usually practice before breakfast."
    ]
  ],
  [
    "daily-commute",
    "The daily commute",
    "Đi làm hằng ngày",
    [
      [
        "🏠 → 🚌",
        "leave home",
        "I leave home before eight.",
        "Tôi rời nhà trước tám giờ.",
        "Before + mốc giờ.",
        "Say when you leave home."
      ],
      [
        "🚗 → 🚦",
        "get stuck in traffic",
        "Sometimes I get stuck in traffic.",
        "Đôi khi tôi bị kẹt xe.",
        "Get stuck in diễn tả bị mắc kẹt.",
        "Explain a travel delay."
      ],
      [
        "🕒 → 🏢",
        "it takes me",
        "It takes me thirty minutes to get to work.",
        "Tôi mất ba mươi phút để đến chỗ làm.",
        "It takes + người + thời lượng + to V.",
        "Describe a journey duration."
      ]
    ],
    [
      "How do you get to work?",
      "I usually take the bus.",
      "How long does it take?",
      "It takes me thirty minutes, unless I get stuck in traffic."
    ]
  ],
  [
    "office-routine",
    "At the office",
    "Sinh hoạt công sở",
    [
      [
        "🏢 → 💻",
        "arrive at the office",
        "When I arrive at the office, I check my messages.",
        "Khi đến văn phòng, tôi kiểm tra tin nhắn.",
        "Arrive at + địa điểm cụ thể; arrive in + thành phố/quốc gia.",
        "Say what you do when you arrive."
      ],
      [
        "📋 → ⭐",
        "set my priorities",
        "Before I start working, I set my priorities.",
        "Trước khi làm việc, tôi xác định ưu tiên.",
        "Before + mệnh đề hoặc V-ing.",
        "Describe how you plan a day."
      ],
      [
        "🎯 → ✅",
        "focus on",
        "I focus on the most important task first.",
        "Tôi tập trung vào việc quan trọng nhất trước.",
        "Focus on + danh từ/V-ing.",
        "Explain what you focus on."
      ]
    ],
    [
      "What do you do first at work?",
      "I check my messages and set my priorities.",
      "What are you focusing on today?",
      "I'm focusing on a report that is due tomorrow."
    ]
  ],
  [
    "evening-routine",
    "An evening routine",
    "Sinh hoạt buổi tối",
    [
      [
        "🏢 → 🏠",
        "head home",
        "After work, I head home.",
        "Sau giờ làm, tôi về nhà.",
        "Head home không cần to.",
        "Say where you go after work."
      ],
      [
        "📖 → 🔁",
        "review what I learned",
        "I review what I learned before going to bed.",
        "Tôi ôn lại điều đã học trước khi đi ngủ.",
        "Before + V-ing khi cùng chủ ngữ.",
        "Describe how you review a lesson."
      ],
      [
        "🌙 → 🛋️",
        "look forward to",
        "I look forward to spending time with friends and winding down.",
        "Tôi mong được gặp bạn bè và thư giãn.",
        "Look forward to + danh từ/V-ing; khác to + V chỉ mục đích.",
        "Say what you are looking forward to."
      ]
    ],
    [
      "What are your plans for tonight?",
      "I'm going to head home and relax.",
      "Do you study in the evening?",
      "Yes, I review what I learned and wind down before bed."
    ]
  ],
  [
    "weekend-plans",
    "Making weekend plans",
    "Kế hoạch cuối tuần",
    [
      [
        "📅 → 🌳",
        "be going to",
        "I'm going to visit a park this weekend.",
        "Tôi dự định đi công viên cuối tuần này.",
        "Be going to + V diễn tả dự định.",
        "Share a weekend plan."
      ],
      [
        "☕ → 🤝",
        "meet up with",
        "I'm meeting up with a friend on Saturday.",
        "Tôi hẹn gặp một người bạn vào thứ Bảy.",
        "Hiện tại tiếp diễn có thể diễn tả lịch hẹn đã sắp xếp.",
        "Describe an arranged meeting."
      ],
      [
        "🛏️ → 🔋",
        "get some rest",
        "I might stay home and get some rest.",
        "Tôi có thể ở nhà nghỉ ngơi.",
        "Might + V diễn tả khả năng chưa chắc chắn.",
        "Share an uncertain plan."
      ]
    ],
    [
      "Any plans for the weekend?",
      "I'm going to visit a park.",
      "What about Sunday?",
      "I might stay home and get some rest."
    ]
  ],
  [
    "week-one-review",
    "Tell the story of a day",
    "Tổng ôn: kể một ngày",
    [
      [
        "☀️ → 🏢",
        "after that",
        "I woke up early. After that, I went to work.",
        "Tôi thức dậy sớm. Sau đó tôi đi làm.",
        "After that nối các sự kiện; went là quá khứ của go.",
        "Link two past actions."
      ],
      [
        "🏢 → 🎯",
        "when I arrived",
        "When I arrived, I checked my priorities.",
        "Khi đến nơi, tôi kiểm tra các việc ưu tiên.",
        "When + quá khứ đơn xác định thời điểm.",
        "Retell what happened at work."
      ],
      [
        "🌙 → 📖",
        "before going to bed",
        "Before going to bed, I reviewed my notes.",
        "Trước khi ngủ, tôi ôn ghi chú.",
        "Before + V-ing; reviewed diễn tả việc đã xảy ra.",
        "Finish a story about yesterday."
      ]
    ],
    [
      "How was your day yesterday?",
      "I woke up early and went to work.",
      "What did you do in the evening?",
      "I reviewed my notes before going to bed."
    ]
  ],
  [
    "talking-about-habits",
    "Habits and frequency",
    "Thói quen và tần suất",
    [
      [
        "📆 → 🔁",
        "usually",
        "I usually read during my lunch break.",
        "Tôi thường đọc sách trong giờ nghỉ trưa.",
        "Usually đứng trước động từ chính nhưng sau be.",
        "Describe a usual habit."
      ],
      [
        "📆 → 2️⃣",
        "twice a week",
        "I exercise twice a week.",
        "Tôi tập thể dục hai lần mỗi tuần.",
        "Twice a week thường đứng cuối câu.",
        "Describe how often you exercise."
      ],
      [
        "📱 → ⏳",
        "try to avoid",
        "I try to avoid checking my phone at night.",
        "Tôi cố tránh xem điện thoại ban đêm.",
        "Try to + V; avoid + V-ing.",
        "Describe a habit you want to change."
      ]
    ],
    [
      "How often do you exercise?",
      "I exercise twice a week.",
      "Is there a habit you want to change?",
      "I try to avoid checking my phone at night."
    ]
  ],
  [
    "family-responsibilities",
    "Making time for people",
    "Gia đình và trách nhiệm",
    [
      [
        "📅 → 🤝",
        "make time for",
        "I try to make time for my family.",
        "Tôi cố dành thời gian cho gia đình.",
        "Make time for + người/hoạt động.",
        "Say what you make time for."
      ],
      [
        "📋 → ✅",
        "be responsible for",
        "I'm responsible for organizing the event.",
        "Tôi có trách nhiệm tổ chức sự kiện.",
        "Responsible for + danh từ/V-ing.",
        "Explain a shared responsibility."
      ],
      [
        "🌱 → 🧑‍🏫",
        "set a good example",
        "I want to set a good example for others.",
        "Tôi muốn làm gương tốt cho người khác.",
        "Want to + V; set an example for someone.",
        "Explain one way to set an example."
      ]
    ],
    [
      "How do you balance work and home?",
      "I try to make time for my family.",
      "How do you share responsibilities?",
      "We're each responsible for different tasks."
    ]
  ],
  [
    "problem-solving-conversation",
    "Explain a problem and next action",
    "Trình bày vấn đề và bước tiếp theo",
    [
      [
        "⚠️ → 🧰",
        "deal with",
        "We're dealing with a delayed report.",
        "Chúng tôi đang xử lý một báo cáo bị chậm.",
        "Deal with nói về xử lý tình huống, không nhất thiết đã giải quyết.",
        "Describe an issue being handled."
      ],
      [
        "🔎 → 💡",
        "figure out the cause",
        "We need to figure out the cause before changing anything.",
        "Chúng tôi cần tìm ra nguyên nhân trước khi thay đổi.",
        "Figure out nhấn mạnh hiểu ra qua suy nghĩ; xem thêm bài Discover and solve.",
        "Describe an investigation step."
      ],
      [
        "✅ → 📊",
        "make sure",
        "I'll make sure the report is correct.",
        "Tôi sẽ đảm bảo báo cáo chính xác.",
        "Make sure + mệnh đề; không cần of trước mệnh đề.",
        "Say how you will verify the result."
      ]
    ],
    [
      "What's the status of the report?",
      "We're dealing with a delay.",
      "What's your next step?",
      "We'll figure out the cause and make sure the report is correct."
    ]
  ],
  [
    "feelings-and-stress",
    "Describe feelings and pressure",
    "Diễn đạt cảm xúc và áp lực",
    [
      [
        "📚 → 😵",
        "feel overwhelmed",
        "I feel overwhelmed when I have too many tasks.",
        "Tôi cảm thấy quá tải khi có quá nhiều việc.",
        "Feel + tính từ; overwhelmed mô tả người trải nghiệm.",
        "Describe how a busy day feels."
      ],
      [
        "🌳 → 🧘",
        "clear my mind",
        "A short walk helps me clear my mind.",
        "Đi bộ một chút giúp tôi thư thái đầu óc.",
        "Help + người + V hoặc to V.",
        "Say what helps you relax."
      ],
      [
        "🪜 → 🏁",
        "one step at a time",
        "Although I'm busy, I take things one step at a time.",
        "Dù bận, tôi xử lý từng bước một.",
        "Although + mệnh đề, không thêm but trong cùng cấu trúc.",
        "Explain how you handle pressure."
      ]
    ],
    [
      "How are you feeling today?",
      "A little overwhelmed, actually.",
      "What helps you manage it?",
      "A short walk helps me clear my mind."
    ]
  ],
  [
    "giving-opinions",
    "Give an opinion politely",
    "Trình bày quan điểm",
    [
      [
        "💬 → 🤝",
        "I see your point",
        "I see your point, but I have a different concern.",
        "Tôi hiểu ý bạn, nhưng có một mối lo khác.",
        "Acknowledge trước khi nêu khác biệt.",
        "Disagree respectfully."
      ],
      [
        "⚖️ → 🏆",
        "more important than",
        "Quality is more important than speed in this case.",
        "Chất lượng quan trọng hơn tốc độ trong tình huống này.",
        "More + tính từ dài + than.",
        "Compare two priorities."
      ],
      [
        "💡 → 📌",
        "from my perspective",
        "From my perspective, we should test the idea first.",
        "Theo góc nhìn của tôi, chúng ta nên thử nghiệm trước.",
        "Should + V để đề xuất.",
        "Offer a recommendation."
      ]
    ],
    [
      "Should we rush the release?",
      "I see your point, but quality matters.",
      "What would you suggest?",
      "From my perspective, we should test the idea first."
    ]
  ],
  [
    "making-decisions",
    "Explain a decision",
    "Đưa ra quyết định",
    [
      [
        "➕ → ⚖️ → ➖",
        "weigh the pros and cons",
        "Let's weigh the pros and cons before we decide.",
        "Hãy cân nhắc ưu và nhược điểm trước khi quyết định.",
        "Let's + V đề xuất cùng hành động.",
        "Suggest comparing two options."
      ],
      [
        "⏱️ → 🗓️",
        "in the long run",
        "This approach may save time in the long run.",
        "Cách này có thể tiết kiệm thời gian về lâu dài.",
        "May + V nói khả năng, không đảm bảo kết quả.",
        "Describe a possible long-term benefit."
      ],
      [
        "📝 → 🏃",
        "I'd rather",
        "I'd rather spend time planning than rush.",
        "Tôi thà dành thời gian lập kế hoạch hơn là vội vàng.",
        "Would rather + V + than + V.",
        "State a preference and contrast."
      ]
    ],
    [
      "Which approach should we choose?",
      "Let's weigh the pros and cons.",
      "What do you prefer?",
      "I'd rather test a small version first. It may save time in the long run."
    ]
  ],
  [
    "week-two-review",
    "A week of challenges and decisions",
    "Tổng ôn: thử thách và quyết định",
    [
      [
        "📋 → 😵",
        "had to / felt",
        "I had several tasks to deal with, so I felt overwhelmed.",
        "Tôi có nhiều việc phải xử lý nên thấy quá tải.",
        "Had, felt là quá khứ; so nối kết quả.",
        "Describe a past challenge and feeling."
      ],
      [
        "🔎 → 💡 → ✅",
        "figured out",
        "I figured out the cause and made sure the solution worked.",
        "Tôi tìm ra nguyên nhân và kiểm tra giải pháp hoạt động.",
        "Figured và made là quá khứ; made sure + mệnh đề.",
        "Describe a solved problem."
      ],
      [
        "⚖️ → 🤝 → 🌱",
        "although / in the long run",
        "Although I was busy, I made time for others.",
        "Dù bận, tôi dành thời gian cho người khác.",
        "Although không đi kèm but trong cùng mệnh đề; thêm in the long run để nói mục tiêu dài hạn.",
        "Explain a choice despite a difficulty."
      ]
    ],
    [
      "What was your biggest challenge this week?",
      "I had several tasks to deal with.",
      "How did you handle it?",
      "I weighed the pros and cons and took things one step at a time."
    ]
  ],
  [
    "customer-insight-presentation",
    "Present a customer insight proposal",
    "Trình bày đề xuất Customer Insight",
    [
      [
        "🎯 → 📊",
        "the main purpose of",
        "The main purpose of this project is to help teams understand customer needs.",
        "Mục đích chính của dự án là giúp các nhóm hiểu nhu cầu khách hàng.",
        "The main purpose of X is to + V; help + người + V.",
        "State the purpose of a hypothetical data project."
      ],
      [
        "🗃️ → 📈 → 🔎",
        "turn data into actionable insights",
        "We want to turn data into actionable insights, not just report a trend.",
        "Chúng ta muốn chuyển dữ liệu thành hiểu biết có thể dùng để hành động, không chỉ báo cáo xu hướng.",
        "Turn A into B; analytics mô tả điều đang xảy ra, insight khám phá ý nghĩa và nguyên nhân khả dĩ; hai khái niệm có thể chồng lấn.",
        "Explain the difference between showing a trend and investigating why it matters."
      ],
      [
        "👟 → 👥 → 💡",
        "put yourself in someone’s shoes",
        "Put yourself in the shoes of a business user and consider what action the evidence supports.",
        "Đặt mình vào vị trí người dùng nghiệp vụ và xem bằng chứng hỗ trợ hành động nào.",
        "Put yourself in someone's shoes là thành ngữ; consider + mệnh đề hoặc V-ing. Kiểm chứng giả thuyết trước khi kết luận nguyên nhân.",
        "Ask a team to think from a business user's perspective."
      ]
    ],
    [
      "What is the purpose of this proposal?",
      "We want to turn customer data into actionable insights.",
      "How is that different from a dashboard?",
      "A dashboard might show a trend. We would investigate possible drivers, propose an action and measure the result."
    ]
  ]
];
  for (const [slug,title,vi,phrases,dialogue] of units) {
    const id = "daily-" + slug;
    const slides = phrases.map(([visual,chunk,example,meaning,rule,prompt]) => ({
      type:"build", title:chunk, sub:meaning,
      items:[["Chunk",chunk,"Reusable expression"],["Example",example,meaning]],
      takeaway:example, en:"Start with the meaning: "+chunk+". Listen to the complete example. "+example+" Now hide the text and try a new example.",
      vi:rule, audio:example, prompt, answer:example,
      visual, cue:meaning
    }));
    const [q,a,q2,a2]=dialogue;
    slides.push({type:"dialogue",title:"Connect the conversation.",sub:"Listen, then answer aloud before revealing the example.",
      items:[["Partner",q,"Opening question"],["Speaker",a,"Answer"],["Partner",q2,"Follow-up"],["Speaker",a2,"Answer with detail"]],
      takeaway:a2,en:q+" "+a+" "+q2+" "+a2,vi:"Luyện hai vai. Trả lời từng câu hỏi trước khi nghe đáp án. Nối ý thay vì dịch từng từ.",audio:q+" "+a+" "+q2+" "+a2,prompt:q+" "+q2,answer:a+" "+a2,visual:"💬 → 💭 → 🗣️",cue:"Trả lời một câu hỏi rồi bổ sung chi tiết."});
    slides.push({type:"recall",title:"Speak without looking.",sub:"Evening review • retrieve, transfer, teach back.",
      items:phrases.map(p=>["Recall",p[3],p[1]]),takeaway:"Use the three expressions in a connected answer.",
      en:"First recall the three expressions. Then tell a connected story for one minute. Explain one grammar pattern to a beginner and give a different example. Compare with the model after speaking.",
      vi:"Ôn ba cụm từ, tự nói 1–2 phút, giải thích một mẫu câu rồi áp dụng vào tình huống mới. Tự kiểm tra, không chấm phát âm tự động.",
      audio:phrases.map(p=>p[2]).join(" "),prompt:phrases.map(p=>p[3]).join(" • ")+" — Say a connected story using all three ideas.",answer:phrases.map(p=>p[2]).join(" "),visual:"🧠 → 🔁 → 🎙️",cue:"Nhớ ba cụm từ và kể chuyện trong một phút."});
    window.ENGLISH_KNOWLEDGE.push({id,category:"Daily practice",level:"A1–B1",title,vi,goal:"Use three expressions in a connected conversation.",benefit:vi+" · học và ôn phản xạ.",practice:"speaking",practiceLabel:"Speaking Lab",accent:"mint",slides});
    window.STUDIO_SCENES[id]=slides.map((s,i)=>["cue:"+id+":"+i,s.cue,s.title,s.type==="dialogue"?s.takeaway:s.type==="recall"?s.takeaway:s.audio,s.cue,s.en,s.vi,s.visual]);
  }
})();
