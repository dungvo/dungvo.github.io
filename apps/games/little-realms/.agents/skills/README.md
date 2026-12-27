# Little Realms · Godot 4

Nguồn [TheMarco/godot-game-skills](https://github.com/TheMarco/godot-game-skills/tree/06c2366a90ed6f5a286583e069c8358a351696d8) phiên bản `06c2366a90ed6f5a286583e069c8358a351696d8`, [giấy phép MIT](LICENSE). Dùng riêng cho repo. Chỉ nhập hai thư mục cần cho địa hình và kiểm thử. Đường dẫn đến ví dụ Seeded Room Lab trỏ về bản gốc trên GitHub.

- [Địa hình và trạng thái](godot-procedural-worlds/SKILL.md) dùng khi sửa ranh giới, cửa cống, vùng chồng nhau hoặc lưu vật phẩm.
- [Kiểm thử](godot-game-verification/SKILL.md) dùng với danh sách ở tests/garden.json. Chạy từ thư mục little-realms và kiểm tra cả báo cáo JSON. Kết quả Web kiểm tra riêng vì bộ chạy Web cũ hơn Godot nguồn.

```sh
python3 .agents/skills/godot-game-verification/scripts/run_checks.py --project godot --manifest tests/garden.json --output /tmp/little-realms-qa
```
