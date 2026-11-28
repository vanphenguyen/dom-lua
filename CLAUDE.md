# Ghi chú cho người (hoặc AI) làm project này

> ## TRẠNG THÁI (27/11/2026, 23:35): app chạy được, 8 màn hình, 59 bài kiểm xanh. Chưa ai chơi thử trên máy thật.
>
> Kiểm lại bằng lệnh, **đừng tin chữ ở đây**:
>
> ```powershell
> # dat bien moi truong truoc (xem muc "Chay lenh tren may nay")
> flutter analyze                       # phai ra "No issues found!"
> flutter test                           # phai ra "All tests passed!" (53 bai)
> python tool/check_shots.py             # soat 18 anh man hinh
> python tool/check_shots_selftest.py    # chung minh cong cu soat con bat duoc loi
> python tool/check_listing.py           # soat gioi han ky tu cua Apple
> flutter run -d chrome --release        # choi thu, PHAI co --release
> ```
>
> Việc tiếp theo: chủ dự án chơi thử trong Chrome và nói độ khó có hợp hay không.
> Sau đó đưa lên GitHub rồi build bản iPhone (`docs/APP_STORE.md`).

Đọc hết file này trước khi làm gì. Đọc xong là đủ để bắt tay vào việc.

**Quy tắc về chính file này:** chỉ được ghi một việc vào mục "Đã làm" khi file kết quả **đã có thật
trên ổ đĩa**. Ở project trước (Lia Sỏi), file này khai 5 tài liệu là "đã làm" trong khi chưa viết file
nào, và phiên sau phải mất công đi tìm. Đừng lặp lại.

## Project này là gì, và đang ở đâu

Game điện thoại giải đố, chơi một mình, không cần mạng.

- Tên tiếng Việt: **Đốm Lửa**
- Tên tiếng Anh: **Emberfield**
- Mã app: `com.phenv.emberfield`
- Nộp store vào mục **Puzzle**, không phải Arcade. Lý do ở `docs/STORE_RISK.md` rủi ro 2.

**Luật trong một câu:** dưới đồng tro có vài đốm lửa; chạm vào một ô, ô đó cho biết đốm gần nhất cách
mấy bước; tìm hết đốm trước khi hết lượt chạm.

**App đã chạy được, 8 màn hình, có icon và ảnh store.** Việc còn lại quan trọng nhất là chủ dự án
chơi thử trong Chrome. Xem khung trạng thái ở đầu file.

Hai project trước của cùng chủ:

| Project | Chỗ | Trạng thái |
|---|---|---|
| **Rót Đầy** (`com.phenv.rotday`) | `D:\WORK\AI\rot-day` | đã lên App Store, bản 1.0.1 |
| **Lia Sỏi / Seven Ripples** | `D:\WORK\AI\lia-soi` | **đã giao cho AI khác làm. Đừng sửa thư mục đó** |

Lấy lại từ Rót Đầy: cách lưu dữ liệu, cách dịch, cách chụp ảnh store, cách vẽ icon, file cấu hình
build. **Không lấy luật chơi, cách vẽ, nội dung chữ, tên chế độ.** Bảng chi tiết ở
`docs/GAME_DESIGN.md`.

## Vì sao game này khác hẳn hai game trước, và vì sao điều đó quan trọng

Hai game trước đều là **một ngón, canh thời điểm, mức cho phép hẹp dần**. Ba game cùng khuôn từ một
người đẩy lên store là tự xin bị soi theo mục 4.3(a) của Apple. Rủi ro không cộng thêm, nó **nhân lên**.

Game này khác **loại**, không chỉ khác chủ đề:

| | Hai game trước | Game này |
|---|---|---|
| Kỹ năng | tay nhanh, canh nhịp | nghĩ, loại trừ |
| Đồng hồ | có, đo phần nghìn giây | **không có** |
| Thua vì | tay sai | nghĩ sai |
| Một ván | 10 đến 70 giây | 1 đến 4 phút |
| Mục trên store | Arcade | **Puzzle** |

Việc không có đồng hồ kéo theo một chuỗi cái lợi về kỹ thuật, và đây là lý do mạnh nhất để chọn cơ chế này:

| | Game canh thời gian | Game này |
|---|---|---|
| Độ trễ màn hình mỗi máy mỗi khác | phá game | **không ảnh hưởng** |
| Màn hình chỉnh nhịp | bắt buộc | **không cần** |
| Chơi thử trong Chrome | chỉ đúng một phần | **đúng hoàn toàn** |
| Kiểm tra tự động | chỉ nói luật đúng/sai | **nói được cả độ khó** |
| Chốt độ khó cần gì | ngón tay thật trên máy thật | **máy tự mô phỏng được** |

Dòng cuối là cái lợi lớn nhất. Độ khó của game này đã **đo xong bằng mô phỏng trước khi viết code**.
Với hai game trước thì không có cách nào làm vậy. Số đo ở `docs/PUZZLE_MATH.md`.

## Cách làm việc với chủ dự án

Chủ dự án **không phải lập trình viên**. Vì vậy:

- Trả lời bằng **tiếng Việt**, câu ngắn, không dùng từ chuyên môn mà không giải thích.
- Khi đổi giao diện, **kèm ảnh chụp màn hình**. Không chụp được thì nói rõ là không chụp được.
- Khi có việc chủ dự án phải tự làm (bấm nút trên web Apple, tải ảnh lên store), **nói rõ bấm vào đâu**.
- **Đừng hỏi lại những thứ tự quyết định được.** Quyết rồi báo lại là đã quyết thế nào và vì sao.
- Chủ dự án hay hỏi "cái này có cần không", "Apple có bắt bẻ không". Trả lời thẳng, có thì nói có.
- Chủ dự án hay đưa nhận xét của AI khác vào để đối chiếu, và hay hỏi lại một câu rất đúng chỗ.
  Kiểm lại bằng lệnh thật rồi nói rõ chỗ nào mình sai, đừng chống.
- **Không khai việc chưa làm.** Đây là thứ chủ dự án đã bắt được một lần.

## Chạy lệnh trên máy này

Flutter **không cài vào hệ thống**, nằm ở `D:\WORK\AI\tools\flutter`. Máy không cho ghi vào thư mục
AppData mặc định, nên **mọi lệnh flutter/dart phải đặt lại biến môi trường trước**:

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
```

Không làm thế thì lệnh lỗi "Access is denied" hoặc "Flutter failed to write to a file".

Tình trạng máy, kiểm ngày 27/11/2026:

| Thứ | Tình trạng |
|---|---|
| Flutter | 3.50.0, Dart 3.14. Dùng được ngay |
| Chạy thử trong Chrome | **Được.** Và với game này là đủ |
| Bản Windows | Không. Thiếu Visual Studio |
| Bản APK Android | Không. Thiếu Android SDK và Java 17 (máy có Java 1.8 từ 2018, quá cũ) |
| Ổ C | còn 11,2 GB. Đừng cài gì vào đây |
| Ổ D | còn 37,6 GB |
| Python kèm numpy, Pillow | `C:\Users\phenv\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe` |
| IP máy trong mạng nội bộ | `10.7.25.83` (kiểm lại bằng `Get-NetIPAddress`) |

**Chủ dự án đã quyết: chưa làm bản Android.** Làm bản iPhone trước. Hướng dẫn cài Android SDK để sau,
ở phụ lục `docs/ROADMAP.md`.

**Thiếu Android không cản gì game này.** Không có đồng hồ nên chơi trong Chrome cho kết quả đúng như
chơi trên điện thoại, chỉ khác chỗ bấm chuột thay cho chạm tay.

Mạng hay đứt giữa lúc tải gói. `flutter pub get` lỗi "Connection closed while receiving data" thì chạy
lại vài lần. `git clone` thường đứt; tải file nén bằng `Invoke-WebRequest` thì được.

## Cách đưa code lên GitHub (dễ làm sai)

Máy này **không đẩy code lên GitHub được** (`git ls-remote` lỗi ngay). Chủ dự án **tự tải file lên
bằng trang web GitHub**, kéo thả thư mục vào.

### Lần đầu: thư mục đã gom sẵn

Repo trên GitHub chưa có. Lần tải lên đầu tiên dùng thư mục đã gom sẵn:

```
D:\WORK\AI\tools\tmp\tai-len-dom-lua
```

133 file, **2,2 MB**. Đã bỏ hết phần máy tự sinh (`build`, `.dart_tool`, `.idea`,
`Generated.xcconfig`) và bỏ 30 MB ảnh. Thư mục này **đã kiểm là chạy độc lập được**: chạy
`flutter pub get`, `flutter analyze`, `flutter test` (59 bài xanh) và `flutter build web --release`
ngay trong đó, tất cả đều qua. Nên máy build của GitHub hay Codemagic tải về cũng chạy được.

**Vì sao bỏ ảnh.** 30 MB trong tổng 32 MB là hai thư mục ảnh (`tool/screenshots/`,
`docs/app-store/screenshots/`). Chúng do code vẽ ra, chạy lại là giống từng điểm ảnh, và **không
có gì trên GitHub đọc chúng** — `flutter test` chỉ chạy thư mục `test/`, không chạy `tool/`. Kéo thả
2 MB qua trình duyệt thì dễ, 32 MB thì rất mệt. Ảnh vẫn nằm trên ổ đĩa của chủ dự án. `.gitignore`
đã ghi rõ hai thư mục này cùng lý do.

### Những lần sau

1. So file trên máy với file trên GitHub, bằng cách lấy mã băm từng file:
   `https://api.github.com/repos/<chủ>/<repo>/git/trees/main?recursive=1`
   rồi so với `git hash-object <file>`. File chữ phải đổi `\r\n` thành `\n` trước khi so, không thì
   file nào cũng hiện là khác.
2. Gom **đúng** những file đã đổi vào một thư mục tạm, giữ nguyên cấu trúc, ví dụ
   `D:\WORK\AI\tools\tmp\tai-len-github`.
3. Nói chủ dự án mở trang GitHub, bấm **Add file** > **Upload files**, kéo các thư mục con vào, rồi
   bấm **Commit changes**.
4. Chỉ ra một file để kiểm lại sau khi tải, kèm dung lượng đúng.

**Đừng** tải lên `android/local.properties`, `ios/Flutter/Generated.xcconfig`, `android/gradlew`, hay
file nào do máy tự sinh.

**Sau khi tải lên, bật GitHub Pages một lần:** repo → Settings → Pages → ô Source chọn
**GitHub Actions**. Apple bắt buộc có địa chỉ chính sách riêng tư, và trang đó
(`https://vanphenguyen.github.io/dom-lua/privacy.html`) do `.github/workflows/pages.yml` tự đăng.

## Luật không được phá

### 1. Đề hôm nay phải giống nhau trên mọi máy

Sinh từ số thứ tự ngày, bằng bộ sinh số ngẫu nhiên **tự viết** (`lib/game/prng.dart`, chép nguyên từ
Rót Đầy, 30 dòng). Không dùng `Random` của Dart, vì nó có thể đổi giữa các bản Dart.

Sau khi app lên store:

- **Không sửa** `Prng`, `puzzleGen`, `dailyNumber`, hay cách chọn bàn và số đốm theo ngày trong tuần.
- **Không đổi** các hằng số trong `docs/PUZZLE_MATH.md`.
- **Không đổi** cách tính khoảng cách (hiện là khoảng cách vua đi).

Muốn đổi thì phải đổi cả cách đánh số ngày (thêm một "mùa" mới), chứ không sửa trực tiếp. Phải có bài
kiểm tra tự động khóa cứng đề của vài ngày cụ thể.

Lỗ hổng đã biết: "một lần trong ngày" **không chặn được thật**, vì game offline. Xóa app cài lại, hay
đổi ngày trên máy, là chơi lại được. **Chấp nhận**, Wordle cũng vậy. Đừng dựng máy chủ vì chuyện này.

### 2. Không bao giờ để người chơi phải nhắm mắt chọn

Đây là tính chất bán được của game, và là chỗ dò mìn bị người chơi chê. Nhưng **phải phát biểu cho
đúng**, vì bản đầu của tài liệu này nói quá.

Đã thử **hết** mọi cách đặt đốm cho các cỡ bàn game dùng (6×6 bốn đốm, 6×6 năm đốm, 7×7 năm đốm, tổng
2,3 triệu cách, cộng các cỡ nhỏ hơn): không cặp nào cho cùng một bảng khoảng cách. Nên **chạm hết bàn
thì luôn suy ra được đúng một đáp án**.

Nhưng điều đó **không** có nghĩa là tránh được mọi ô có đốm. Có những đề mà muốn biết đốm ở ô `A` hay
ô `B` kề bên thì **phải chạm vào một trong hai** (tới 90% đề 6×6 bốn đốm có tình huống này). Chỗ khác
dò mìn nằm ở **giá của một lần thử**: ở dò mìn chọn sai là chết, ở đây chạm trúng đốm là việc tốt.

Nên:

- Câu được dùng trên store: **"Không bao giờ phải nhắm mắt chọn. Mỗi đề có đúng một đáp án, và mọi
  lần chạm đều cho thêm tin."**
- **Không** viết "chỉ chạm ô an toàn cũng giải được". Câu đó sai.
- Bài kiểm tra số 1 trong `test/game_test.dart` khóa tính chất này, nhưng chỉ cho 5×5 và 6×6 với 2–3
  đốm. Các cỡ lớn hơn đã kiểm bằng Python (`D:\WORK\AI\tools\tmp\amb.py`), quá chậm để chạy trong test.
- Đổi cách tính khoảng cách là **phải đo lại toàn bộ** `docs/PUZZLE_MATH.md`.

Số đo và giải thích đầy đủ ở `docs/PUZZLE_MATH.md` mục 2.

### 3. Không làm giả độ khó

Không âm thầm nới số lượt khi thấy người chơi sắp thua. Không đổi vị trí đốm giữa màn. Không cho đề
dễ hơn sau khi thua mấy lần.

Lý do: cái làm người chơi quay lại là **tin rằng mình thắng được nếu nghĩ kỹ hơn**. Và trong game suy
luận, người chơi giỏi **phát hiện ra được** là bị lừa, vì họ kiểm lại được bằng logic.

Thay vào đó dùng cách trung thực, mạnh hơn: lúc người chơi hết lượt, tính xem với những gì họ đã biết
thì còn mấy khả năng. Nếu còn đúng một thì hiện **"Đốm cuối đã có thể suy ra được"** rồi chỉ vào ô đó.
Chi tiết ở `docs/PUZZLE_MATH.md` mục 6.

### 4. Độ khó tăng bằng cách thêm đốm, không bằng cách nới bàn

Tôi đo được: bàn 6×6 và 7×7 cùng 3 đốm đều cần khoảng 9,7 lượt. Cỡ bàn **gần như không đổi độ khó**,
vì số hiện ra là khoảng cách nên mỗi lần chạm cho tin về cả bàn.

Nên nới bàn chỉ làm rối mắt và khó chạm trên điện thoại. **Không nới quá 7×7.** Số đo ở
`docs/PUZZLE_MATH.md` mục 3.

## Giao diện: không được nhìn như máy làm

Chủ dự án đã từ chối một bản giao diện của Rót Đầy vì "nhìn xấu và AI quá". Phải tránh:

- Viền đen dày quanh mọi hình, kiểu hình vẽ phẳng.
- Nền tím hoặc xanh chuyển sang hồng, chữ có bóng phát sáng, biểu tượng lấp lánh.
- Màu mặc định của Flutter (`Colors.deepPurple`).
- Dùng emoji thay cho biểu tượng.
- Thẻ trắng bo góc giống nhau xếp đầy màn hình, chữ xám nhạt dưới mọi tiêu đề.

Game này **không dùng tím**, không dùng chuyển màu tím sang hồng. Đồng tro chỉ có xám ấm, cam, đỏ
than, và chút hồng nhạt ở trời. Năm màu là đủ.

Có công cụ dò các lỗi này, đã tải sẵn:

```powershell
node D:\WORK\AI\tools\unslop-anything\skills\unslop-anything\scripts\detect.js --platform mobile lib/
```

Nó đọc được code Flutter, nhưng **không** nhận xét được về hình vẽ trong game. Phần đó phải tự nhìn.

Cách vẽ nhiều lớp mỏng: xem `D:\WORK\AI\rot-day\lib\widgets\glass_painter.dart` (23 KB). Lấy **cách
nghĩ**, không lấy nội dung.

## Thứ tự làm: máy giải trước, giao diện sau

**Việc đầu tiên là viết máy giải tự động, trước cả giao diện.** Máy giải là thứ định ra độ khó, kiểm
đề có giải được không, và viết câu lúc người chơi thua. Không có nó thì không biết đề sinh ra có chơi
được hay không.

Làm xong máy giải và bộ sinh đề thì **đã biết game có chơi được hay không**, mà chưa vẽ một nét nào.
Toàn bộ kiểm bằng `flutter test`. Chi tiết ở `docs/ROADMAP.md` bước 2.

Năm bài kiểm tra bắt buộc, hai bài đầu không được phép sai:

1. Không đề nào trùng bảng số (giữ cho game luôn công bằng).
2. Đề hôm nay khóa cứng (giữ cho mọi máy nhận cùng đề).
3. Máy giải cần đúng số lượt đã đo.
4. Mọi đề sinh ra đều giải được trong số lượt cho phép.
5. Sinh đề không quá 300 phần nghìn giây.

## Đã làm, và chưa làm

**Đừng tin mục này. Chạy lệnh ở khung trạng thái đầu file để tự xác nhận.** Mục này được viết lại
ngày 27/11/2026 lúc 22:45, sau khi app đã chạy được.

### Tài liệu thiết kế

Năm file dưới đây **có thật trên ổ đĩa**. Chúng là bản thiết kế, viết trước khi có code:

| File | Nội dung |
|---|---|
| `docs/PUZZLE_MATH.md` | **File quan trọng nhất.** Luật viết cho máy, chứng minh đề luôn có một đáp án, số lượt máy cần, công thức độ khó, cách sinh đề |
| `docs/GAME_DESIGN.md` | Ba chế độ, Bản đồ đồng tro, 10 huy chương, 8 màn hình, cách vẽ |
| `docs/TRENDS.md` | Xu hướng thị trường kèm nguồn, bảng đo mức cạnh tranh 10 nhánh game, lý do chọn và lý do bỏ từng ứng viên |
| `docs/STORE_RISK.md` | 5 rủi ro bị Apple từ chối, bảng theo dõi trước khi gửi duyệt |
| `docs/ROADMAP.md` | 10 bước kèm lệnh cụ thể |

Cũng đã làm, bằng mô phỏng trên máy này:

- Đo mức cạnh tranh của 10 nhánh game trên App Store Mỹ, qua API của Apple.
- Thử hết 2 583 571 cách đặt đốm trên 10 cỡ bàn, gồm **cả ba cỡ game thật sự dùng**, xác nhận không
  đề nào trùng bảng số.
- Cho máy tự giải để đo số lượt cần cho 7 cỡ bàn.
- Đếm số hình đốm khác nhau, để biết bản đồ có bị lặp hình không.
- Tra tên `Emberfield` và `Đốm Lửa` trên App Store Mỹ và Việt Nam.

### Code: app chạy được, `flutter analyze` sạch, `flutter test` 59 bài xanh

**Phần ruột (luật chơi, không dính giao diện):**

| File | Việc |
|---|---|
| `lib/game/prng.dart` | bộ sinh số ngẫu nhiên, chép nguyên từ Rót Đầy |
| `lib/game/board.dart` | bàn ô, khoảng cách vua đi |
| `lib/game/round.dart` | một ván: chạm, đếm lượt, thắng/thua |
| `lib/game/solver.dart` | máy giải, đếm khả năng còn lại (`deduce`) |
| `lib/game/puzzle_gen.dart` | sinh đề, đề hôm nay, bảng màn, bộ nhớ đệm đề |
| `lib/game/calendar.dart` | ngày tháng, đổi số ngày thành ngày lịch |
| `lib/game/mode.dart` | ba chế độ chơi, bốn mức Tập suy |
| `lib/game/medal.dart` | 10 thành tích |
| `lib/game/share_text.dart` | chữ chép ra để gửi bạn bè |

**Giao diện, 8 màn hình:**

| File | Màn hình |
|---|---|
| `lib/screens/home_screen.dart` | màn chính, ba chế độ |
| `lib/screens/play_screen.dart` | đang chơi, dùng cho cả ba chế độ |
| `lib/screens/daily_done_screen.dart` | xem lại ngày đã chơi |
| `lib/screens/map_screen.dart` | Bản đồ đồng tro |
| `lib/screens/medals_screen.dart` | Thành tích |
| `lib/screens/how_to_screen.dart` | Cách chơi, có bàn chơi thử thật |
| `lib/screens/practice_screen.dart` | chọn mức Tập suy |
| `lib/screens/settings_screen.dart` | Cài đặt |

**Phần vẽ và phần dùng chung:**

| File | Việc |
|---|---|
| `lib/theme.dart` | bảng màu (5 họ màu), kiểu chữ, màu con số theo khoảng cách |
| `lib/widgets/ash_painter.dart` | nền đồng tro nhiều lớp, và đốm lửa bung ra |
| `lib/widgets/field_board.dart` | bàn ô người chơi chạm |
| `lib/widgets/ember_ticker.dart` | nhịp chuyển động, **tôn trọng "Giảm chuyển động"** |
| `lib/services/store.dart` | lưu kỷ lục, bản đồ, thành tích vào máy |
| `lib/services/feedback.dart` | rung và âm thanh (lớp tên `Cue`, không phải `Feedback`) |
| `lib/l10n/app_vi.arb`, `app_en.arb` | chữ tiếng Việt và tiếng Anh |

**Bài kiểm (59 bài):**

| File | Kiểm gì |
|---|---|
| `test/game_test.dart` | năm bài bắt buộc, cộng bài đề hôm nay khóa cứng |
| `test/calendar_test.dart` | ngày tháng, đối chiếu 4 383 ngày với `DateTime` |
| `test/widget_test.dart` | ba chế độ, lần chơi đầu, biển báo đổi bàn, Giảm chuyển động |
| `test/map_test.dart` | bản đồ **thật sự** vẽ đốm của từng ngày |
| `test/daily_test.dart` | mỗi ngày chỉ chơi một lần, không ghi đè kết quả |
| `test/share_test.dart` | chữ gửi bạn bè **không** để lộ đường đi của người chơi |
| `test/meta_test.dart` | số phiên bản khớp nhau, hai file dịch khớp nhau, các hằng số bị đóng băng |

**Công cụ:**

| File | Việc |
|---|---|
| `tool/measure.dart` | đo lại số lượt máy cần |
| `tool/screenshots_test.dart` | chụp 18 ảnh iPhone + 18 ảnh iPad |
| `tool/check_shots.py` | soát màu, kích thước, chữ có đọc được |
| `tool/check_shots_selftest.py` | **chứng minh công cụ trên còn bắt được lỗi** |
| `tool/make_icon.py` | vẽ icon app và ảnh màn hình chờ |
| `tool/make_store_shots.py` | lắp ảnh vào khung điện thoại, đủ 3 khổ Apple đòi |
| `tool/check_listing.py` | soát giới hạn ký tự của Apple, soát `codemagic.yaml` |

Những việc đã sửa sau khi soát lại code, ngày 27/11/2026. Ghi ra để đừng làm lại cho sai:

- **`machineAverage` đã sửa cho khớp máy giải thật.** Nó từng để số của bản mô phỏng Python
  (6,0 / 9,8 / 12,8 / 15,5) trong khi máy giải Dart chỉ cần 5,84 / 8,81 / 11,30 / 14,87. Hậu quả nếu
  để nguyên: người chơi luôn được dư khoảng 11% lượt, và **màn 26 trở đi không bao giờ khó như thiết
  kế**. Bảng số lượt ở `docs/PUZZLE_MATH.md` mục 4 đã cập nhật theo.
- **Câu bán hàng đã sửa cho đúng.** Bài "không đề nào trùng bảng số" tính cả ô có đốm (ô đó hiện 0),
  nên nó không chứng minh được điều mạnh như tài liệu đầu nói. Có những đề mà muốn biết đốm ở ô `A`
  hay `B` kề bên thì phải chạm vào một trong hai (tới 90% đề 6×6 bốn đốm). Chạm trúng đốm không bị
  phạt nên vẫn giải được. Câu đúng để dùng ở `docs/STORE_RISK.md` rủi ro 3.
- **PHẢI dùng gói `material_ui`, đừng đổi về `flutter/material.dart`.** Tôi đã làm sai việc này một
  lần: đổi 4 file sang `package:flutter/material.dart` rồi khai rằng gói ngoài là không cần. Sai.
  Mở file này mà xem:
  `D:\WORK\AI\tools\flutter\packages\flutter\lib\material.dart` — nó có dòng
  `@Deprecated('Use package:material_ui instead. Deprecated after v3.47.0-0.0.pre')`.
  Flutter 3.50 đã khai tử `flutter/material.dart`.

  **Vì sao tôi tin sai:** `analysis_options.yaml` tắt cảnh báo `deprecated_member_use` (bắt buộc tắt,
  vì mã dịch tự sinh vẫn `import 'package:flutter/material.dart'`). Tắt rồi nên `flutter analyze`
  không hề báo gì, và tôi tưởng là ổn. **`flutter analyze` sạch không chứng minh được điều này.**

  Hệ quả kéo theo, cũng dễ sai: hai gói `material_ui` và `flutter_localizations` **đều** xuất lớp tên
  `GlobalMaterialLocalizations` và `CupertinoLocalizations`, mà chúng là **hai lớp khác nhau**. Trộn
  hai họ thì `MaterialApp` báo "locale vi is not supported" dù cả hai gói đều có tiếng Việt. Vì vậy
  `lib/app.dart` dùng `GlobalMaterialLocalizations.delegates` (số nhiều, của `material_ui`) chứ không
  tự ghép tay từng delegate.

Những lỗi tìm ra và đã sửa trong lúc viết giao diện, ngày 27/11/2026:

- **Bản đồ đồng tro giật nửa giây.** Mỗi ô ngày đều gọi `dailyPuzzle`, mà hàm đó phải *giải thử* nhiều
  cách xếp mới chọn được một cách. Đo được: mở một tháng tốn **170 ms**, tháng toàn ngày thứ Sáu tốn
  **636 ms**, một ô cá biệt tới 21 ms. Đã thêm bộ nhớ đệm (`_dailyCache`) và `warmDailyCache` chạy rải
  ra từng khung hình; lần sau nhanh gấp 4 700 lần (36 µs). Ô ngày giờ chỉ **lấy cái đã có**
  (`cachedDailyPuzzle`), không tự sinh trong lúc vẽ.
- **Chơi lại "Đồng tro hôm nay" ghi đè kết quả cũ.** Thua rồi chơi lại là biến thành thắng, chuỗi ngày
  đứt cũng vá lại được. `Store.saveDaily` giờ **bỏ qua** nếu ngày đó đã có kết quả, và thẻ trên màn
  chính mở `DailyDoneScreen` (xem lại) thay vì chia ván mới. Khóa bằng `test/daily_test.dart`.
- **Nút ghi "Quay lại" nhưng lại chia ván mới.** Ở chế độ hôm nay, nhãn nút là `backHome` nhưng lại gọi
  `onNext`. `onHome` thì truyền vào mà không ai dùng.
- **Màn hình chờ loé trắng.** `LaunchScreen.storyboard` để nền trắng mặc định, trong khi app nền tối —
  mở app thấy trắng loé rồi sập tối, nhìn như lỗi. Đã đổi sang `Ash.night` (0x231E1C).
- **Phần chân màn hình tràn 8 điểm ảnh** lúc thắng, vì tôi cố định chiều cao 168. Đổi sang
  `minHeight`, nên bật chữ to cũng không vỡ.
- **Chuyển động vô hạn làm `pumpAndSettle` treo.** `AnimationController..repeat()` không bao giờ
  "lắng". Sửa bằng cách tôn trọng cài đặt **"Giảm chuyển động"** của hệ thống (`EmberTicker`): vừa
  đúng về trợ năng, vừa kiểm thử được.
- **Rung/âm thanh chặn màn hình.** Tôi `await` phần rung **trước** khi vẽ lại, nên con số chỉ đổi sau
  khi nền tảng trả lời. Giờ vẽ trước, rung sau (`unawaited`).
- **`flutter pub get` luôn đứt ở gói `jni`.** `shared_preferences_android` kéo theo `jni`, pub đòi bản
  1.2.1 mà mạng máy này luôn đứt ở đúng gói đó. Kho máy có 1.1.2 (bản Rót Đầy đang chạy), nên
  `pubspec.yaml` có khối `dependency_overrides: jni: 1.1.2`. **Đừng bỏ** cho tới khi `pub get` chạy
  được mà không cần nó.
- **`flutter_launcher_icons` cấu hình `android: true` nhưng không có thư mục `android/`** → lỗi. Đã
  đổi thành `android: false`, giữ lại phần cấu hình để sau này thêm.
- **Lớp tên `Feedback` trùng với lớp có sẵn của Flutter.** Đã đổi tên thành `Cue`.
- **Công cụ soát ảnh của tôi lúc đầu báo sai.** Phép đo bảng màu tràn số (`int16`) nên **luôn trả 0%**,
  tức mọi chữ "ok" về màu đều vô nghĩa; phép nhận "trùng ảnh" thu nhỏ quá thô nên gộp sai ảnh Việt với
  ảnh Anh; phép đo tương phản dùng phân vị 99 nên chấm sai màn hình ít chữ. Đã sửa cả ba, và viết
  `tool/check_shots_selftest.py` để **tự chứng minh công cụ còn bắt được 8 kiểu lỗi cố ý**. Nếu sau
  này nới ngưỡng trong `check_shots.py`, **phải chạy lại file self-test**.
- **Số đếm ký tự trong `listing.md` tôi ghi sai 3 chỗ** (ước lượng thay vì đo). `tool/check_listing.py`
  giờ đọc chữ thật ra đếm, nên không sai nữa được.

### Chưa làm

Xếp theo mức quan trọng. Ba việc đầu là việc của chủ dự án, không phải của AI.

1. **Chưa ai chơi thử.** Đây là việc còn lại quan trọng nhất. Máy giải nói đề giải được, nhưng
   **không nói được game có vui hay không**, chữ có dễ hiểu hay không, màn 26 có khó quá hay không.
   Chạy `flutter run -d chrome --release` rồi chơi vài ván.
2. **Chưa đưa lên GitHub.** Thư mục này chưa có git. Cách tải lên ở mục "Cách đưa code lên GitHub".
3. **Chưa tạo app trên App Store Connect** cho `com.phenv.emberfield`. Từng bước ở `docs/APP_STORE.md`.

Việc nhỏ hơn, biết là chưa làm:

- **Chưa có âm thanh riêng.** Hiện dùng tiếng tách của hệ thống (`SystemSound`) như Rót Đầy, nên app
  không mang file nhạc nào. Muốn có tiếng than nổ lách tách thì phải thêm gói phát âm thanh và file
  âm thanh.
- **Chưa thử rung trên máy thật.** Rung không chạy trong Chrome và không chạy trên máy ảo.
- **Chưa tra Google Play, chưa tra nhãn hiệu đã đăng ký.** Chỉ tra App Store (API của Apple, Mỹ,
  27/11/2026): không có app nào tên `Emberfield` hay `Đốm Lửa`; `Ember` và `Embers` thì đã có người
  dùng.
- **Chưa biết lượng người tìm từng từ khóa.** Máy này không có công cụ tra cái đó.
- **Chưa có bản Android.** Thư mục `android/` chưa tồn tại. Cách thêm ở cuối `docs/APP_STORE.md`.
- **Chưa đo lại `machineAverage` bằng số mẫu lớn.** Số hiện tại đo với 300 đề mỗi cỡ
  (`dart run tool/measure.dart 300`). Muốn chắc hơn thì chạy 2000, nhưng **nếu số đo lệch thì đừng
  sửa** sau khi app đã lên store — xem Luật 1.
- Ảnh App Store đã có 30 file ở `docs/app-store/screenshots/`, nhưng **chưa ai nhìn bằng mắt**. Tôi
  kiểm bằng đo điểm ảnh (`tool/check_shots.py`), không xem được ảnh.

### Những chỗ tôi chưa tự kiểm được, nói rõ ra

Để AI hay người sau không tưởng là đã kiểm:

| Việc | Vì sao chưa kiểm được |
|---|---|
| Ảnh có đẹp hay không | Model tôi dùng không đọc được ảnh. Tôi chỉ đo được màu, kích thước, độ tương phản bằng Python |
| Cảm giác chạm trên điện thoại | Không có máy thật |
| Rung và âm thanh | Không chạy trong Chrome |
| Game có vui hay không | Không có cách nào đo |
| Chữ tiếng Việt có tự nhiên hay không | Tôi viết ra, nên không phải người đánh giá khách quan |