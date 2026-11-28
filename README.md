# Đốm Lửa / Emberfield

Game giải đố suy luận, chơi một mình, không cần mạng. `com.phenv.emberfield`

**Luật trong một câu:** dưới đồng tro có vài đốm lửa; chạm vào một ô, ô đó cho biết đốm gần nhất cách
mấy bước; tìm hết đốm trước khi hết lượt chạm.

Không có đồng hồ. Người chơi ngồi nghĩ bao lâu cũng được.

## Đang ở đâu

Cập nhật 27/11/2026. **Kiểm bằng lệnh ở mục dưới, đừng tin bảng này.**

| Phần | Tình trạng |
|---|---|
| Máy giải, bộ sinh đề, một ván (`lib/game/`) | xong |
| Ba chế độ chơi, 8 màn hình, Bản đồ đồng tro, 10 thành tích | xong |
| Vẽ đồng tro, bảng màu, tiếng Việt + tiếng Anh | xong |
| Icon app, màn hình chờ | xong |
| 30 ảnh App Store, đủ 3 khổ Apple đòi | xong |
| `flutter analyze` sạch, `flutter test` 59 bài xanh | xong |
| **Chưa ai chơi thử** | việc còn lại quan trọng nhất |
| Chưa đưa lên GitHub, chưa tạo app trên App Store Connect | chưa |
| Chưa có âm thanh riêng (dùng tiếng tách hệ thống) | chưa |
| Chưa có bản Android | chưa |

## Chạy thử

Flutter nằm ở `D:\WORK\AI\tools\flutter`, không cài vào hệ thống. Phải đặt biến môi trường trước, nếu
không sẽ lỗi "Access is denied":

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"

flutter analyze                      # phải ra "No issues found!"
flutter test                         # phải ra "All tests passed!" (59 bài)
flutter run -d chrome --release      # chơi thử
dart run tool/measure.dart 300       # đo lại số lượt máy giải cần
```

Dùng `--release`. Bản debug của Flutter web chạy chậm, dễ làm mình kết luận sai về độ khó.

Làm lại ảnh và icon, rồi tự soát:

```powershell
$py='C:\Users\phenv\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe'

flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
& $py tool/make_store_shots.py       # lắp ảnh vào khung điện thoại
& $py tool/make_icon.py              # vẽ lại icon (mất ~35 giây)
dart run flutter_launcher_icons      # tạo icon cho iOS và web

& $py tool/check_shots.py            # soát màu, kích thước, chữ có đọc được
& $py tool/check_shots_selftest.py   # chứng minh công cụ trên còn bắt được lỗi
& $py tool/check_listing.py          # soát giới hạn ký tự của Apple
```

Chưa làm bản Android (chưa có Android SDK, và chủ dự án đã quyết để sau). Game không đo thời gian nên
chơi trong Chrome cho kết quả đúng như chơi trên điện thoại.

## Tài liệu

Đọc `CLAUDE.md` trước. Giao việc cho AI khác thì dùng `GIAO-VIEC.md`.

| File | Nội dung |
|---|---|
| `CLAUDE.md` | bàn giao: trạng thái thật, luật không được phá, cách chạy lệnh |
| `GIAO-VIEC.md` | prompt chép sẵn để giao việc cho AI khác |
| `docs/PUZZLE_MATH.md` | quan trọng nhất: công thức độ khó, số lượt máy cần, cách sinh đề |
| `docs/GAME_DESIGN.md` | ba chế độ, Bản đồ đồng tro, 10 huy chương, 8 màn hình, cách vẽ |
| `docs/TRENDS.md` | số liệu thị trường, lý do chọn cơ chế này |
| `docs/STORE_RISK.md` | rủi ro bị Apple từ chối, bảng theo dõi trước khi gửi |
| `docs/ROADMAP.md` | làm gì trước, làm gì sau |

## Hai chỗ dễ làm sai

**Đừng sửa các con số trong `lib/game/puzzle_gen.dart`.** Đổi `machineAverage` là mọi đề và mọi số
lượt đổi theo, nên người chơi cũ mất kỷ lục và đề hôm nay khác nhau giữa các máy. Lý do đầy đủ ở
`CLAUDE.md` mục "Luật không được phá".

**Đừng viết trên store rằng "chỉ chạm ô an toàn cũng giải được".** Câu đó sai. Câu đúng ở
`docs/STORE_RISK.md` rủi ro 3.
