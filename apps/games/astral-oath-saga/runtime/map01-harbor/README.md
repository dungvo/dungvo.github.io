# Map 1 · Làng Bến Sương

[Play the standalone preview](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/) · [Game CI](https://github.com/dungvo/dungvo.github.io/actions/runs/50637856379) · [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/50648591999)

Godot source `4ebcaced138455a8e377f148c7d554fc60c2f9e5` on `work/aos-sprint/Map01-20261220-1800`. The preview commit `775dfac1bf14cb49d48ba22b16cbf8f484bf7123` adds only the nine verified export files and build-info.json under map-1/. The original play/ and the game source on main are unchanged.

## What changed

Choose Aren and tap the first house door. The action row now shows Vào nhà above the new shore artwork with party portraits, HP and EXP. The house gives medicine once. Save and load live in the top-right menu. The harbor backdrop and cast are original generated artwork for this project. No new runtime plugin. Story details and tuning remain PROPOSED.

| Earlier Web export | Reviewed Web export |
|---|---|
| ![First cottage, old](../map01-coastal-20261220/final-web-desktop.jpg) | ![First cottage, new](desktop-arrived.jpg) |

[Touch controls](touch-ready.jpg) · [Gift dialogue](touch-visit.jpg) · [Godot camera clip](move.mp4) · [Test evidence](tests.txt) · [SHA-256](web-checksums.txt)

## Review

The first export attempt failed with an empty cast texture. A nonempty verified replacement and a load check fixed it. Run 50637856379 passed all 19 suites, Xvfb capture, export and Chrome desktop and emulated touch smoke. The real scene driver finished the two routes on turns 5 and 7. The displayed results above are from that export. The follow-up CI separately exercises reload, the deployed URL, the nine file hashes and production.py --check on the original checkout.

Full M1 remains open for physical Safari review, gameplay polish, trading, optional promotion, late rescue design and owner acceptance. Only the unlock is stored for Map 2.
