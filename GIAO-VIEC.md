# Prompt để giao việc cho AI

Chủ dự án: mở file này, chép phần trong khung ở mục 2, dán vào AI mới. Không cần sửa gì.

## 1. Vì sao cần file này

AI đọc `CLAUDE.md` thấy mục "Đã làm" liệt kê một loạt thứ rồi kết luận cả app đã xong. Đó là lỗi của
cách viết tài liệu, không phải lỗi của anh.

Prompt dưới đây chặn lỗi đó bằng cách **bắt AI tự chạy lệnh rồi dán kết quả ra** trước khi nói bất cứ
điều gì về trạng thái dự án.

**Trạng thái thật lúc 23:15 ngày 27/11/2026**, tôi đã chạy lệnh và xác nhận:

| Phần | Tình trạng |
|---|---|
| Máy giải, bộ sinh đề | **xong** |
| Ba chế độ chơi, 8 màn hình, bản đồ, 10 thành tích | **xong** |
| Vẽ, bảng màu, tiếng Việt + tiếng Anh, icon, màn hình chờ | **xong** |
| `flutter analyze` sạch, `flutter test` 59 bài xanh | **xong** |
| 30 ảnh App Store, nội dung trang store, hướng dẫn gửi duyệt | **xong** |
| Chủ dự án chơi thử | **chưa** |
| Đưa lên GitHub, build bản iPhone, gửi duyệt | **chưa** |

Nên **app chạy được rồi**, nhưng chưa ai chơi thử và chưa lên store.

**File này vẫn dùng được cho lần giao việc sau.** Phần prompt ở mục 2 không nói app xong đến đâu; nó
bắt AI tự chạy lệnh rồi dán kết quả ra. Chủ dự án chỉ cần chép và dán, không phải sửa gì.

## 2. Prompt để dán vào AI (chép từ đây)

```
Đọc D:\WORK\AI\dom-lua\CLAUDE.md và các file trong D:\WORK\AI\dom-lua\docs\.

TRƯỚC KHI NÓI BẤT CỨ ĐIỀU GÌ VỀ TRẠNG THÁI DỰ ÁN, chạy các lệnh này và dán kết quả thật ra:

  cd D:\WORK\AI\dom-lua
  $t='D:\WORK\AI\tools'
  $env:TEMP="$t\tmp"; $env:TMP="$t\tmp"; $env:APPDATA="$t\appdata"
  $env:LOCALAPPDATA="$t\localappdata"; $env:PUB_CACHE="$t\pub-cache"
  $env:Path="$t\flutter\bin;$env:Path"
  flutter analyze
  flutter test

Phần ruột (máy giải, bộ sinh đề) ĐÃ XONG và test phải xanh hết. Giao diện mới ở mức TRẦN.
App CHƯA XONG: chưa có 3 chế độ, chưa có Bản đồ đồng tro, chưa có huy chương, chưa vẽ,
chưa có icon, chưa có ảnh store.

Nếu bạn định nói "dự án đã hoàn thành" thì bạn đã đọc sai. Dừng lại và đọc lại.

VIỆC CỦA BẠN: <ghi việc cụ thể vào đây, lấy từ docs/ROADMAP.md>

ĐƯỢC PHÉP VÀ NÊN DÙNG SUBAGENT:
Bạn được phép tạo subagent để chia việc cho nhanh. Nên dùng khi có nhiều phần độc lập.
Cách chia tốt: mỗi subagent làm MỘT màn hình hoặc MỘT phần tách biệt, kèm đủ thông tin
để nó tự làm (nó không thấy cuộc nói chuyện này).

  Ví dụ chia việc cho bước 6:
    - subagent 1: màn hình Thành tích + 10 huy chương
    - subagent 2: Bản đồ đồng tro
    - subagent 3: màn hình Cách chơi + Cài đặt
    - subagent 4: dịch sang tiếng Anh bằng file .arb

Quy tắc khi dùng subagent:
- Mỗi subagent phải được giao kèm: đường dẫn D:\WORK\AI\dom-lua, khối biến môi trường ở trên,
  và tên file docs cần đọc. Không có thì nó sẽ lỗi "Access is denied" hoặc làm sai thiết kế.
- KHÔNG cho hai subagent sửa cùng một file. Chia theo file, không chia theo việc chồng nhau.
- KHÔNG cho subagent nào sửa lib/game/ (phần ruột đã chốt và đã có test khóa).
- Sau khi mọi subagent xong, BẠN phải tự chạy lại flutter analyze và flutter test rồi dán
  kết quả. Đừng tin lời subagent báo.

BẮT BUỘC:
- Mọi lệnh flutter/dart phải đặt biến môi trường như trên. Không làm thì lỗi "Access is denied".
- Dùng package:flutter/material.dart. Đừng thêm gói ngoài nào khi chưa hỏi.
- Các con số ở docs/PUZZLE_MATH.md đã chốt và có test khóa. Thấy số nào có vẻ sai thì NÓI RA
  và hỏi, đừng tự sửa.
- Chưa làm bản Android. Chủ dự án đã quyết. Đừng cài Android SDK.
- Trả lời bằng tiếng Việt, câu ngắn. Chủ dự án không phải lập trình viên.

CẤM:
- Cấm nói một việc đã làm khi chưa chạy lệnh để kiểm. Dán kết quả lệnh ra làm bằng.
- Cấm sửa lib/game/ và test/game_test.dart mà không nói trước.
- Cấm sửa thư mục D:\WORK\AI\lia-soi và D:\WORK\AI\rot-day. Chỉ đọc để tham khảo.

KHI XONG, báo lại đúng 4 thứ:
1. Kết quả thật của flutter analyze và flutter test (dán nguyên văn, cả phần lỗi nếu có).
2. Số bài kiểm tra xanh trên tổng số bài.
3. Danh sách file bạn đã tạo hoặc sửa.
4. Những việc bạn CHƯA làm.
```

Phần `<ghi việc cụ thể vào đây>` thì điền theo bước tiếp theo trong `docs/ROADMAP.md`. Hiện tại là:

> Làm bước 5 và 6: vẽ (vòng gợn sáng mờ, mặt tro, đốm lửa), rồi ba chế độ, Bản đồ đồng tro,
> huy chương, các màn hình còn lại, lưu dữ liệu, dịch hai thứ tiếng.

## 3. Vì sao prompt viết như vậy

| Chỗ trong prompt | Chặn kiểu sai nào |
|---|---|
| Bắt chạy lệnh **trước khi trả lời** | AI đọc lướt rồi đoán trạng thái dự án |
| Nói trước là test phải xanh, app chưa xong | AI chạy lệnh nhưng vẫn đọc sai kết quả |
| Câu "nếu định nói đã hoàn thành thì đã đọc sai" | Đúng câu sai mà AI đã mắc |
| Cho phép subagent, kèm cách chia theo file | AI làm tuần tự rất chậm, hoặc chia việc chồng nhau rồi ghi đè lẫn nhau |
| Bắt tự chạy lại test sau khi subagent xong | Subagent báo xong nhưng code không chạy |
| Cấm sửa `lib/game/` | AI tự đổi con số đã chốt rồi mọi đề đổi theo |
| Cấm thêm gói ngoài | Đã xảy ra một lần: AI thêm gói `material_ui` thay cho `flutter/material` |
| Bắt báo "những việc chưa làm" | AI im lặng về phần còn thiếu |

Chỗ quan trọng nhất là **bắt dán kết quả lệnh thật**. AI rất dễ nói "đã chạy test, xanh hết" mà không
chạy. Khi bị buộc dán nguyên văn thì việc đó khó hơn nhiều.

## 4. Cách tự kiểm khi nghi AI nói quá

Ba lệnh này không cần biết lập trình. Mở PowerShell, dán vào:

```powershell
cd D:\WORK\AI\dom-lua

# 1. Bao nhieu file code, va o dau
Get-ChildItem lib -Recurse -Filter *.dart | Select-Object Name, Length

# 2. Bao nhieu man hinh da co
Get-ChildItem lib\screens -Filter *.dart -ErrorAction SilentlyContinue | Select-Object Name

# 3. Test co that su xanh khong
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"; $env:APPDATA="$t\appdata"
$env:LOCALAPPDATA="$t\localappdata"; $env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
flutter test
```

Lệnh 2 cho biết ngay app xong đến đâu: thiết kế cần **8 màn hình** (`docs/GAME_DESIGN.md`). Hiện có
đủ 8 file. Thấy ít hơn nghĩa là có người xóa mất.

Một câu hỏi kiểm rất nhanh khi AI nói đã làm xong việc gì: **"mở file đó đọc cho tôi 10 dòng đầu"**.
File không có thì AI phải nhận.

## 5. Mẹo dùng chung

- **Luôn hỏi "chưa làm gì" trước khi hỏi "đã làm gì".** AI trả lời câu đầu trung thực hơn nhiều.
- **Giao một hoặc hai bước.** Giao "làm cả app" thì AI làm sơ sơ mọi thứ rồi báo xong.
- **Việc nào chia được thì bảo nó dùng subagent.** Vẽ 6 màn hình tuần tự rất lâu; chia ra thì nhanh
  hơn nhiều, miễn là mỗi subagent giữ file riêng.
- **Đòi bằng chứng là kết quả lệnh, không phải lời kể.**
