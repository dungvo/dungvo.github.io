# Little Realms · Hướng dẫn nối việc từ VB01 r4

[Chơi r4](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r4/) · [Mốc r3](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r3/) · [Chơi Story](https://dungvo.github.io/apps/games/little-realms/story/) · [Ảnh, kết quả và giới hạn](VB01.md) · [Mã nguồn r4 cố định](https://github.com/dungvo/dungvo.github.io/tree/61e49503d101ab172a6d4b6da4a6b6c0a682cb42/apps/games/little-realms)

## 1. Hiểu game trước khi sửa

Little Realms là game khám phá cùng một khu vườn ở ba kích thước. Khi thu nhỏ, vật quen như rễ khế hay dòng nước trở thành địa danh. Các mốc phải giúp người chơi nhận ra mình đang ở đâu và tìm được đường về. Xem [phạm vi và 14 vấn đề](../MASTER-SPEC.md), [tỉ lệ](../DESIGN-SCALE.md), [hướng mỹ thuật](../ART-DIRECTION.md) và [lộ trình](../PHASES.md).

**Hướng Story First đã chốt về thiết kế**. Bắt đầu ở cỡ người, thấy cây bất thường, đi tìm dụng cụ, tình cờ vào phòng nghiên cứu, phát hiện thiết bị thay đổi kích thước rồi nhận tín hiệu cầu cứu. Tín hiệu dẫn ra hiên và mở hành trình. Mỗi nhiệm vụ có nguyên nhân, kết quả thấy được và manh mối cho nhiệm vụ kế. Đây là [định hướng cốt truyện](../STORY-DESIGN.md), các mục S01–S03 còn phải triển khai và nghiệm thu theo từng phần.

**Phần đã chạy trong VB01**. Đây là sân thử độc lập 10 × 10 m. Đèn hang tắt, người chơi mang đốm sáng qua cầu, đèn sáng rồi hiện dấu chân. Chơi lại bắt đầu lượt mới. Không đọc hoặc ghi save Story, không có phòng nghiên cứu, đổi cỡ hay tự vào hang trong mẫu này. Giữ nguyên đường dẫn Story, scene chính, bản vườn và các gói r1–r3. P12 vẫn hoãn. Xem [quy tắc](../AGENTS.md), [biên bản mới nhất](../HANDOFF.md) và [tiêu chí hình ảnh](../VISUAL-BENCHMARK.md).

## 2. Môi trường và tệp cần mở

Phiên bản dưới đây là mốc đã dùng, không phải yêu cầu nâng cấp máy.

| Công việc | Công cụ đã dùng | Nguồn và vai trò |
| --- | --- | --- |
| Dựng nhân vật | Blender 4.3.2, Python đi kèm Blender | [Scout.blend](../art/cute/Scout.blend) chỉnh tay, [scout.py](../art/cute/scout.py) dựng lại từ đầu, [export_scout.py](../art/cute/export_scout.py) chỉ xuất |
| Nhập và điều khiển | Godot 4.8 stable 6b1d9928d, cấu hình Mobile, kiểm tra headless | [project.godot](../godot/project.godot), [GroveLight.tscn](../godot/GroveLight.tscn), [grove_light.gd](../godot/grove_light.gd), [ScoutCute.glb](../godot/ScoutCute.glb) |
| Vật liệu | Godot Shader Language | [Màu đỉnh Cute](../godot/scout_cute.gdshader), [nước ở nhánh kind 1](../godot/grove_paint.gdshader), [hình học vườn và Adventure](../godot/grove_art.gd) |
| Đóng gói | Python 3.12.16, [build_visual.py](../play/build_visual.py) | [HTML r4](../releases/vb01-r4/index.html) giải nén journey.bin thành PCK, nạp bằng [runtime dùng chung](../../astral-oath-saga/releases/lab-03/) Godot Web 4.4.1 49a5bc7b6, GL Compatibility |
| Kiểm thử | Node.js 24.24.0 cục bộ, Playwright 1.55.1 trong job Chrome, Ubuntu 24.04, SwiftShader | [Bài kiểm tra Godot](../godot/grove_light_check.gd), [chơi](../tests/vb01-browser.cjs), [so hình](../tests/vb01-compare.cjs), [đo khoảng khung hình](../tests/vb01-frames.cjs) |

Để tái hiện đúng bản đã phát hành, chạy từ máy có Git và các công cụ trên. Nếu đã có repo, dùng nhánh riêng, kiểm tra thay đổi trước khi chuyển nhánh. Khi phát triển mới, bắt đầu từ main mới nhất để nhận cả tài liệu và bản sửa sau r4.

```sh
git clone https://github.com/dungvo/dungvo.github.io.git
cd dungvo.github.io
git switch -c review-cute 61e49503d101ab172a6d4b6da4a6b6c0a682cb42
cd apps/games/little-realms
node specs/session.cjs
blender --version
godot --version
python3 --version
node --version
```

## 3. Từ Blender đến nhân vật chơi được

1. Mở art/cute/Scout.blend. Chọn Material Preview để xem màu. Dùng phím số 1, Ctrl + 1 và 3 trên bàn phím số để nhìn trước, sau và nghiêng, hoặc dùng View → Viewpoint. Giữ một bản sao trước khi sửa.
2. Trong Outliner chọn Head, Tab vào Edit Mode. Chọn một đỉnh trên lọn tóc gáy, dùng L khi trỏ chuột vào lọn để chọn phần nối liền. Chỉnh từng lọn, kiểm tra khoảng hở với tai và khăn từ cả hai bên. Không gộp bộ phận, thay tâm xoay hay xóa thuộc tính màu Paint. Đổi hình học trong Edit Mode giúp giữ gốc xoay. Lưu bản làm việc.
3. Giữ đúng 11 mesh độc lập. Head, Coat và Scarf đi cùng hai bên Left và Right, mỗi bên gồm Arm, Leg, Shin, Boot. Leg là đùi, Shin là cẳng chân. Khăn quấn cổ nằm trên Coat, hai đuôi khăn dùng chung Scarf. Chưa có rig xương hoặc mô phỏng vải.
4. Chọn **một** trong hai cách xuất sau. Dùng đường dẫn của bản sao nếu đang sửa bản sao.

**Đã sửa bằng tay**. Xuất ra tệp tạm, kiểm tra lệnh thành công rồi mới thay GLB. Không chạy lại bộ sinh hình sau bước này.

```sh
blender -b art/cute/Scout.blend --python-exit-code 1 -P art/cute/export_scout.py -- /tmp/scout-review.glb &&
cp /tmp/scout-review.glb godot/ScoutCute.glb
```

**Dựng lại bằng mã**. Chỉ chạy trên nhánh sạch hoặc sau khi sao lưu. Lệnh xóa cảnh trong tiến trình Blender này và ghi lại cả Scout.blend lẫn ScoutCute.glb. Muốn giữ chỉnh sửa thủ công khi tái tạo, chuyển các thay đổi cần thiết vào hàm tuft và các khối dựng hình trong scout.py trước.

```sh
blender -b --factory-startup --python-exit-code 1 -P art/cute/scout.py
```

Tùy chọn xem ba góc ngoại tuyến bằng `(cd art/cute && blender -b Scout.blend -P turnaround.py)`. Lệnh ghi đè turnaround.jpg. Đây là **Concept Art**, chỉ phục vụ kiểm hình khối. Xem [nguồn và quyền sử dụng](../ASSET-LICENSES.md). Không đưa ảnh tham khảo vào gói hoặc kho công khai.

## 4. Mở trong Godot và hiểu chuyển động

Import godot/project.godot, mở GroveLight.tscn rồi nhấn F6. F5 chạy Meadow của dự án chính. Có thể dùng `godot --path godot GroveLight.tscn` trên máy có đồ họa. Đợi nhập tài nguyên xong. Mẫu r4 gốc ghi `SCOUT_GLB_READY 762024`, `VB01_R4` và `VB01_READY`. Sau khi sửa, số byte có thể đổi. Nếu thiếu dòng GLB, kiểm tra 11 tên mesh, tên tệp viết hoa và đường dẫn trong load_scout. Khi lỗi, nhân vật dự phòng r2 vẫn có thể hiện. Luôn xem log và ảnh.

- **Tóc**. Hai lớp lọn cong quanh gáy với độ dài lệch nhau và khối nền thu vào trong. Giữ khuôn mặt, khăn, yếm và túi của Cute.
- **Bước**. advance tính quãng đường sau va chạm. Tốc độ tối đa 1,27 đơn vị/giây và một chu kỳ hai bước 0,62 đơn vị giữ như r3. scout_step đưa chân trụ ngược hướng tiến của thân trong nửa chu kỳ. Chân còn lại nhấc theo cung, đầu gối gập theo đích cổ chân và mũi giày nghiêng theo dốc. Mặt ván tròn có bù cao tối đa 0,034 đơn vị. Đây là xấp xỉ mặt cầu. Cần xem lại khi đi chéo và đổi hướng.
- **Nhịp**. pose_scout điều chỉnh độ nhún, đầu và đuôi khăn. Tay đối chân. Khi dừng, biên độ giảm về 0. Khăn vẫn có dao động nhẹ lúc đứng. Adventure giữ cách đi cũ.
- **Nước**. Dùng mipmap, vân thưa hơn và vùng phản sáng nhỏ hơn. Không thay hình học, camera hay đường đi. Lá tam giác vẫn còn. Chưa có Terrain3D, PBR đầy đủ hay LOD nhân vật.

## 5. Dựng và thử ở máy cá nhân

Chạy từ apps/games/little-realms. Chọn thư mục báo cáo riêng để giữ lại lần lỗi. Lệnh thứ hai dùng lại dữ liệu nhập của lần đầu khi chưa sửa dự án.

```sh
runner=.agents/skills/godot-game-verification/scripts/run_checks.py
python3 "$runner" --project godot --manifest tests/vb01.json --timeout 240 --output /tmp/vb-focus
python3 "$runner" --project godot --manifest tests/garden.json --skip-import --timeout 240 --output /tmp/vb-garden
python3 play/build_visual.py
python3 -m http.server 8080 --bind 127.0.0.1 --directory ../../..
```

Đọc metadata/report.json và logs của mỗi lần chạy, kiểm số bài đã chọn, số đạt và timeout từng bài. Nếu một bài hết giờ, giữ log gốc và chạy lại riêng bằng cùng lệnh với `--filter garden` hoặc tên bài phù hợp và thư mục kết quả khác. Không hạ tiêu chí để lấy PASS. Máy chủ phải phục vụ từ gốc repo vì trình nạp cần JavaScript và WASM dùng chung ngoài little-realms.

Mở [r4 tại máy](http://127.0.0.1:8080/apps/games/little-realms/releases/vb01-r4/). Nếu đứng ở màn tải, mở Network kiểm tra index.js, index.wasm và journey.bin. Gói Web chỉ chứa các tệp trong danh sách build_visual.py. Khi thêm shader hoặc tài nguyên, nhớ thêm vào danh sách và thử lại Web 4.4.1. Không đưa bộ thử, file .blend hay ảnh mẫu vào gói chạy.

Ở cửa sổ lệnh thứ hai, từ cùng thư mục, dùng Chrome cài sẵn qua CHROME_BIN hoặc cho Playwright tải Chromium. Ví dụ dưới đây tách phụ thuộc kiểm thử khỏi dự án. Không đặt SOFTWARE_GL nếu muốn thử tăng tốc phần cứng và cần ghi GPU thực dùng.

```sh
qa=$(mktemp -d)
npm install --prefix "$qa" --no-save --ignore-scripts playwright@1.55.1
export NODE_PATH="$qa/node_modules"
"$qa/node_modules/.bin/playwright" install chromium
export SOFTWARE_GL=1
export PROOF_DIR="$qa/proof"
root=http://127.0.0.1:8080/apps/games/little-realms/releases
export GAME_URL="$root/vb01-r4/"
node tests/vb01-browser.cjs
node tests/vb01-browser.cjs --touch
for rev in r3 r4; do
  GAME_URL="$root/vb01-$rev/" node tests/vb01-compare.cjs "$rev"
  GAME_URL="$root/vb01-$rev/" node tests/vb01-frames.cjs
done
```

## 6. Phát hành riêng trên Pages

1. Với bản mới, sao chép thư mục releases/vb01-r4 sang tên mới, đổi nhãn HTML, khóa cache, đường ra trong build_visual.py, log VB01_R4 trong grove_light.gd, danh sách phiên bản được phép trong vb01-compare.cjs và URL kiểm thử. Giữ nguyên gói r4 để đối chiếu.
2. Trước khi đẩy, chạy lại các bước trên với URL mới. Kiểm tra `git status --short`, `git diff --stat`, nội dung file và thay đổi nhị phân. Đưa vào commit mã, nguồn .blend, GLB, thông tin giấy phép, test, HTML và journey.bin của bản mới. Loại .blend1, .godot, node_modules, ảnh tham khảo và log tạm. Đừng đổi Story hoặc thay thế runtime dùng chung.
3. Đẩy nhánh lên GitHub, dùng PR vào main nếu cần duyệt. Với repo này, commit r4 trên main đã kích hoạt [pages build and deployment](https://github.com/dungvo/dungvo.github.io/actions/runs/53127055053). Chỉ phát hành lên main trong phạm vi đã được cho phép. Kiểm tra job build và deploy theo đúng SHA.
4. So sánh HTML và gói trên URL công khai. Thử lại bằng trình duyệt ở URL đó. Nếu sai, kiểm tra SHA, phiên bản cache trong HTML, đường dẫn và trạng thái deploy trước khi báo đã phát hành.

```sh
root=https://dungvo.github.io/apps/games/little-realms/releases
export GAME_URL="$root/vb01-r4/"
curl -fsSL "$GAME_URL" -o /tmp/vb-page.html && cmp /tmp/vb-page.html releases/vb01-r4/index.html
curl -fsSL "${GAME_URL}journey.bin?v=vb01r4" -o /tmp/vb-pack.bin && cmp /tmp/vb-pack.bin releases/vb01-r4/journey.bin
node tests/vb01-browser.cjs
node tests/vb01-browser.cjs --touch
```

Chạy lại cả vòng lặp r3/r4 ở trên với root công khai và thư mục PROOF_DIR mới. [Cấu hình QA r4](https://github.com/dungvo/dungvo.github.io/blob/2d51d77ddf63faab9303a420e117198671454c97/.github/workflows/little-realms-vb01-r4.yml) nằm trên nhánh thử riêng, không mặc định chạy trên main. Đổi tên nhánh, URL và SHA-256 mong đợi khi tái dùng. Quay lui bằng liên kết r3 hoặc Story, không cần đổi save.

## 7. Lặp lại vòng review

- Đọc nhận xét người chơi, tách cảm nhận khỏi số đo. Ghi thay đổi muốn thử và điều kiện kiểm tra trong [spec, plan, tasks](../specs/028-world-foundation-visual/). Mỗi lần giữ nguyên các yếu tố còn lại, nhất là góc máy và tốc độ.
- **Actual Gameplay**. Khung 1100 × 650, Cute, Xem gần ngay điểm xuất phát. Giữ W thẳng qua đốm sáng đến khi đèn bật và dừng hẳn ở giới hạn đường. Thả W, chờ ổn định, chụp gáy, sau đó đổi Toàn cảnh. Chụp lại cả hai bản trên cùng trình duyệt. Tóc và khăn có nhịp chờ, vân nước chuyển động. Ảnh giữa bước chỉ minh họa vì không đồng bộ pha tuyệt đối.
- Chơi thêm một lượt đổi C sau khi nhặt sáng, đi tiếp, kiểm tra dấu chân, R hoặc Chơi lại. Lặp bằng kéo và chạm. Quan sát lúc khởi bước, dừng, đổi hướng, qua mép ván, tóc nhìn từ sau và độ rõ của mặt nước. Khi có thiết bị, ghi lại Safari trên máy thật, nhiệt, bộ nhớ, mức pin và độ mượt sau khi chơi kéo dài.
- Lưu ảnh nguyên gốc vào thư mục bằng chứng riêng cho lần mới. Lưu URL, SHA gameplay, trình duyệt, thiết bị, góc, thời gian tải, khoảng khung hình, lỗi và giới hạn trong handoffs/VB01.md. Lưu bản cũ trước khi thay. Chạy `node tests/vb01-review.cjs` và `node specs/review.cjs VB01`. Cập nhật HANDOFF, PHASES và tasks. Bộ kiểm hồ sơ không thể thay người chơi duyệt hình.
- **Đề xuất tiếp theo**. Nếu tóc đạt khi xem thực tế, ưu tiên xem video quay chậm bước chéo và mép ván rồi thử cụm lá có đường cong ở tiền cảnh. Mỗi đề xuất cần bằng chứng mới. Không tự động tích hợp vào Story hoặc mở rộng toàn bản đồ.
