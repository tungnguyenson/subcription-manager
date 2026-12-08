# Logo SubShield

Thư mục này giữ logo của app sau khi đổi tên từ Subdock sang SubShield (08/12/2026). Ý
của logo: cái khiên khoét chữ S nằm bên trong, mũi tên gia hạn chạy vòng bên ngoài. Khiên
nói app che cho người dùng khỏi mất thứ không lấy lại được, vòng mũi tên nói gói đăng ký
tự gia hạn theo kỳ. Lý do chọn tên và đối chiếu với icon của đối thủ nằm ở
`docs/research/competitors.md`, mục "Tên và logo".

Có hai phương án, cùng hình, khác cách vẽ:

| Tệp | Phương án | Mô tả |
|---|---|---|
| `subshield-a.svg` | A · Nền chuyển màu đậm | Ô xanh dương chuyển sang chàm, vòng và khiên trắng, chữ S lấy lại màu nền |
| `subshield-b.svg` | B · Khiên kính mờ | Nền gradient sáng của app, khiên kính trắng có vệt sáng và bóng đổ, vòng chuyển màu xanh |

Tệp `.png` đi kèm là bản render 1024 px để xem nhanh. Nguồn chuẩn là tệp `.svg`. Chữ S
trong đó đã được đổi thành đường vẽ lấy từ `assets/fonts/BeVietnamPro-Bold.ttf`, nên tệp
không cần font nào cài sẵn để render đúng.

**Icon app đang dùng phương án B.**

## Đổi icon app sang phương án khác

Một lệnh sinh lại toàn bộ icon iOS (`ios/Runner/Assets.xcassets/AppIcon.appiconset`) và
Android (`android/app/src/main/res/mipmap-*`), cần `rsvg-convert` (`brew install librsvg`):

```bash
python3 tool/gen_app_icon.py design/logo/subshield-a.svg
```

Sau đó build lại app. Đầu tệp `tool/gen_app_icon.py` giải thích ba lớp `background`,
`glyph`, `mono` trong mỗi SVG, và vì sao Android cần chúng tách riêng.

## Sửa logo

Mỗi SVG dùng hệ toạ độ 100 × 100, phủ kín cả ô vuông, không bo góc: iOS và Android tự cắt
góc theo hình của chúng. Giữ mọi chi tiết của nhóm `glyph` trong bán kính khoảng 41 đơn vị
quanh tâm, không thì Android cắt mất khi đặt icon vào khung tròn.

Thêm chi tiết nào vào `glyph` thì thêm bản một màu tương ứng vào `mono`. Nhóm đó là thứ
Android 13 dùng cho themed icon, và nó chỉ đọc độ trong suốt, không đọc màu: mọi chỗ khác
màu trong `glyph` phải thành lỗ thủng thật trong `mono`, như chữ S đang được khoét bằng
`mask`.
