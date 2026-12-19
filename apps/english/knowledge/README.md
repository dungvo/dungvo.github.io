# English Knowledge Studio

Web-native visual lessons within Chunk Lab, inspired by the local AI Studio Customer Insight presentation preview. This is not a PowerPoint export or a replacement for the existing practice app.

## Experience
- Library: category filter, level estimate, learning outcome, number of slides, teach-back completion.
- Reader: one idea per slide, examples arranged by relationship (comparison, process, sentence building, conversation or recap), slide outline, deep links, normal/slow browser audio, English speaker script and a Vietnamese explanation.
- Presenter: distraction-free slide surface, previous/next controls and arrow keys; Escape exits. On small screens the slide reflows instead of shrinking text to an unreadable 16:9 canvas.
- Recall: reveal a model answer after trying aloud. Each deck ends with an optional, self-reported teach-back challenge, stored under `chunkLabKnowledgeTeachbackV1` and isolated from the existing practice records. It is not a language assessment.
- Existing tools remain canonical for exercises and spaced practice; links lead into the corresponding original Chunk Lab view. This layer does not claim to import or restyle every pre-existing chunk or lesson.

## Authoring
Add an object to `lessons.js` with a unique stable URL-safe `id`, `category`, estimated `level`, English `title`, Vietnamese `vi`, specific English `goal`, Vietnamese `benefit`, existing `practice` view hash, `practiceLabel`, and `accent` (mint, gold, blue).

Every slide has:
- `type`: compare, flow, build, dialogue, timeline, or recall.
- `title`: one message, not just a topic title.
- `sub`: one sentence explaining the purpose.
- `items`: 2–4 tuples of label, meaningful English example, and explanation; choose a layout that represents the actual language relationship.
- `takeaway`: a memorable, qualified rule or complete example.
- `en`: a natural spoken English script; `vi`: plain Vietnamese explanation, including exceptions where necessary.
- `audio`: original English examples for system speech synthesis.
- `prompt` and `answer`: active retrieval / transfer task with a model answer, not an auto-graded response.

Recommended arc: question → mental model → contrast → connected conversation → teach-back. Use only public-safe original examples and existing public training material. Do not include private chat transcripts, personal assessments, employer names/data or identifiable incidents. Keep real-world examples synthetic and avoid making claims about outcomes without evidence.

## Verify
Run `node apps/english/knowledge/test-content.cjs` from the root and `node --check apps/english/knowledge/studio.js`. For visual QA, serve the repo with a static server and open `/apps/english/knowledge/`. Test all slides at desktop and phone sizes; verify no clipped content, keyboard and pointer navigation, notes, reveal, browser back/forward and completion persistence. Verify the two entry links on the original app and the return links. Actual voice availability differs by browser and platform. Never claim an automated test proves pronunciation fluency.

Initial release: seven original decks / 35 slides. Future work: convert existing curriculum topics and reusable chunks to curated decks, add more visual patterns as needed, and link to exact listening exercises where stable IDs exist. Preserve every original session and progress key.
