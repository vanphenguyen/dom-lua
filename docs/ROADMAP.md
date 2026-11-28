# Làm gì trước, làm gì sau

> ## Đến đâu rồi (27/11/2026, 23:15)
>
> | Bước | Tình trạng |
> |---|---|
> | 1. Tạo project | **xong** |
> | 2. Máy giải và bộ sinh đề | **xong** |
> | 3. Giao diện trần | **xong** (giờ đã thay bằng giao diện thật) |
> | 4. Chơi thử và sửa số | **việc của chủ dự án.** `flutter run -d chrome --release` |
> | 5. Vẽ | **xong** |
> | 6. Phần còn lại (3 chế độ, bản đồ, thành tích, dịch, lưu) | **xong** |
> | 7. Icon và màn hình chờ | **xong** |
> | 8. Bản iPhone | **chưa.** Cần đưa code lên GitHub trước. Xem `docs/APP_STORE.md` |
> | 9. Ảnh cho store | **xong**, 30 ảnh ở `docs/app-store/screenshots/` |
> | 10. Trước khi gửi duyệt | **chưa** |
>
> Kiểm bằng lệnh ở khung đầu `CLAUDE.md`, đừng tin bảng này.

**Việc đầu tiên là viết máy giải tự động, trước cả giao diện.** Lý do: máy giải là thứ định ra độ
khó, kiểm đề có giải được không, và viết câu "bạn đã có đủ dữ kiện" lúc người chơi thua. Không có nó
thì không biết đề mình sinh ra có chơi được hay không.

Cách làm này đã chứng minh là đúng: lúc viết giao diện, mọi lỗi tìm ra đều là lỗi giao diện (bản đồ
giật, nút sai việc, chữ tràn), **không có lỗi nào về luật chơi**. Danh sách lỗi đã sửa ở `CLAUDE.md`.

Đây là chỗ khác hẳn hai game trước. Rót Đầy và Lia Sỏi đo bằng phần nghìn giây nên phải có ngón tay
thật mới biết đúng sai. Game này **máy tự chơi được**, nên gần như mọi thứ kiểm được bằng
`flutter test` ngay trên máy này.

## Điều kiện máy, đã kiểm ngày 27/11/2026

| Thứ | Tình trạng |
|---|---|
| Flutter | 3.50.0, Dart 3.14 ở `D:\WORK\AI\tools\flutter`. Dùng được ngay |
| Chạy thử trong Chrome | **Được.** Và với game này là đủ giá trị |
| Bản Windows | Không. Thiếu Visual Studio |
| Bản APK Android | Không. Thiếu Android SDK và Java 17 |
| Python kèm numpy | Có, ở `C:\Users\phenv\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe` |

**Chủ dự án đã quyết: chưa làm bản Android.** Làm bản iPhone trước. Nên không cài Android SDK lúc này.

**Và với game này, thiếu Android không phải vấn đề.** Game không có đồng hồ, nên độ trễ màn hình
không ảnh hưởng gì. Chơi thử trong Chrome trên máy này cho kết quả **đúng như** chơi trên điện thoại,
chỉ khác chỗ bấm chuột thay cho chạm tay. Hai game trước không có được điều đó.

Mọi lệnh flutter/dart phải đặt lại biến môi trường trước, nếu không sẽ lỗi "Access is denied":

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
```

## Bước 1: Tạo project

```powershell
cd D:\WORK\AI
flutter create --org com.phenv --project-name emberfield dom-lua-app
```

`flutter create` không chạy được trong thư mục đã có file, nên tạo ở `dom-lua-app` rồi chuyển `docs`
và `CLAUDE.md` sang, rồi đổi tên thư mục thành `dom-lua`.

Chép ngay từ Rót Đầy, không sửa gì:

| Chép | Từ |
|---|---|
| `lib/game/prng.dart` | `D:\WORK\AI\rot-day\lib\game\prng.dart` |
| `analysis_options.yaml` | `D:\WORK\AI\rot-day\analysis_options.yaml` |
| `.gitignore` | `D:\WORK\AI\rot-day\.gitignore` |
| `l10n.yaml` | `D:\WORK\AI\rot-day\l10n.yaml` |
| `.github/workflows/pages.yml` | `D:\WORK\AI\rot-day\.github\workflows\pages.yml` |

Rồi `flutter analyze` và `flutter test` cho chạy được trước khi viết gì thêm.

## Bước 2: Máy giải và bộ sinh đề. Không có giao diện

Đây là bước dài nhất và quan trọng nhất. **Không vẽ gì ở bước này.** Toàn bộ kiểm bằng `flutter test`.

Cần ba file:

| File | Việc |
|---|---|
| `lib/game/board.dart` | bàn ô, bảng khoảng cách vua đi, tính số hiện ra |
| `lib/game/solver.dart` | máy giải: đếm số lượt cần, và đếm số khả năng còn lại |
| `lib/game/puzzle_gen.dart` | sinh đề, tự kiểm bằng máy giải, dùng `Prng` |

Công thức và cách viết ở `docs/PUZZLE_MATH.md` mục 1, 3, 5.

Bài kiểm tra phải có, theo thứ tự quan trọng:

1. **Không đề nào trùng bảng số.** Thử hết mọi cách đặt đốm cho bàn 5×5 và 6×6 với 2 và 3 đốm, kiểm
   không có hai cách nào cho cùng bảng khoảng cách. Tôi đã kiểm bằng Python (`PUZZLE_MATH.md` mục 2);
   bài test này khóa lại tính chất đó trong Dart.
2. **Máy giải cần đúng số lượt đã đo.** Cho máy giải 60 đề của mỗi cỡ, so với bảng ở
   `PUZZLE_MATH.md` mục 3. Cho phép lệch 10%, vì có yếu tố ngẫu nhiên.
3. **Đề hôm nay khóa cứng.** Đề của ngày số 1, 100, 365 không bao giờ đổi.
4. **Mọi đề sinh ra đều giải được** trong số lượt cho phép, thử 500 đề liền.
5. **Sinh đề không quá 300 phần nghìn giây**, kể cả bàn 7×7 năm đốm.

Bài 1 và bài 3 là hai bài **không được phép sai**. Bài 1 giữ cho game luôn công bằng, bài 3 giữ cho
đề hôm nay giống nhau trên mọi máy.

Làm xong bước này thì **đã biết game có chơi được hay không**, mà chưa vẽ một nét nào.

## Bước 3: Giao diện trần

Bàn ô bằng ô vuông xám, số đen, chữ đen trên nền trắng. Không vẽ đẹp.

Phải có: bàn chạm được, số hiện ra, đếm lượt còn lại, thắng thua, chơi lại bằng một lần chạm.

```powershell
flutter run -d chrome --release
```

Dùng `--release`. Bản debug của Flutter web chạy chậm, nhìn giật, dễ làm mình kết luận sai về game.

## Bước 4: Chơi thử và sửa số

Chủ dự án chơi, trong Chrome. Việc cần đo:

| Câu hỏi | Nếu sai thì sửa gì |
|---|---|
| Có hiểu luật mà không cần đọc hướng dẫn? | hiệu ứng vòng vuông sáng mờ ở bước 5 |
| Màn 1 đến 3 có nhàm không? | bỏ mức 2 đốm, vào luôn 3 đốm |
| Có lúc nào thấy nhắm mắt chọn mà **mất cả màn**? | **lỗi nặng.** Xem lại bài test số 1 |
| Có lúc phải thử ô `A` hay ô `B` kề nhau? | bình thường, không phải lỗi. Xem `PUZZLE_MATH.md` mục 2 |
| Thua có thấy mình sai thật không? | câu nói lúc thua, `PUZZLE_MATH.md` mục 6 |
| Có muốn bấm chơi lại ngay không? | nếu không thì xem lại thang độ khó |
| Một đề dài bao lâu? | mong đợi 1 đến 4 phút |

Bảng các số cần sửa ở `docs/PUZZLE_MATH.md` mục 9. **Chỉ sang bước 5 khi hai câu cuối trả lời tốt.**

Nếu giao diện trần đã làm người ta muốn chơi lại thì phần còn lại chỉ là làm cho đẹp. Nếu chưa thì vẽ
đẹp cũng không cứu được, và lúc đó phải đổi luật chứ không đổi hình.

## Bước 5: Vẽ

Thứ tự và lý do ở `docs/GAME_DESIGN.md` mục "Cách vẽ": đốm lửa lúc tìm được, con số, vòng vuông sáng
mờ, mặt tro, khói và trời.

Cái **vòng vuông sáng mờ** là thứ phải làm cho tốt. Nó dạy luật mà không cần chữ.

Cách vẽ nhiều lớp lấy từ `D:\WORK\AI\rot-day\lib\widgets\glass_painter.dart`. Lấy cách nghĩ, không
lấy nội dung.

Chạy công cụ dò giao diện kiểu máy làm, sau mỗi màn hình:

```powershell
node D:\WORK\AI\tools\unslop-anything\skills\unslop-anything\scripts\detect.js --platform mobile lib/
```

Nó đọc được code Flutter nhưng **không** nhận xét được về hình vẽ trong game. Phần đó phải tự nhìn.

## Bước 6: Phần còn lại

Theo thứ tự: ba chế độ → lưu kỷ lục → **Bản đồ đồng tro** → nút chép kết quả → huy chương → Thành
tích → Cách chơi → Cài đặt → hai thứ tiếng.

Bản đồ đồng tro làm sớm, trước huy chương. Nó là thứ giữ người chơi qua tuần thứ hai, và là thứ không
có đối ứng ở hai game trước.

## Bước 7: Icon và màn hình chờ

Chép cách làm từ `D:\WORK\AI\rot-day\tool\make_icon.py`: vẽ bằng Python và Pillow, vẽ to gấp 3 rồi
thu nhỏ cho mịn, xuất ra `assets/icon/`, rồi `dart run flutter_launcher_icons`.

Yêu cầu của Apple: ảnh vuông 1024×1024, **không trong suốt**, **không tự bo góc**.

Icon nên là: một đốm than đỏ ấm trên nền tro xám, có vài ô lưới mờ phía sau. Phải nhận ra ở cỡ nhỏ
nhất; kiểm bằng cách thu về 60 px rồi nhìn, như đã làm cho Rót Đầy.

## Bước 8: Bản iPhone

1. Chép `codemagic.yaml` từ Rót Đầy, **bỏ workflow `android-apk`**, giữ `ios-check`, `ios-simulator`,
   `ios-release`.
2. Chạy **`ios-check`** trước. Workflow này **không cần tài khoản Apple**, chỉ để xem bản iPhone có
   build được không. Làm sớm, đừng đợi tới lúc gửi duyệt mới biết lỗi.
3. Tạo app trên App Store Connect cho `com.phenv.emberfield`, **chọn mục Puzzle**, rồi chạy
   `ios-release`.

Tài khoản Apple, khóa API Codemagic và chứng chỉ Apple Distribution dùng chung với Rót Đầy và
MemoMate. Mã app, provisioning profile và app trên App Store Connect thì tạo mới.

Các bước bấm trên web Apple: làm theo `D:\WORK\AI\rot-day\docs\APP_STORE.md`.

Game này **không cần nhiều vòng TestFlight để chỉnh số**, khác Lia Sỏi. Vì không có đồng hồ nên con
số chốt được trên Chrome rồi. TestFlight chỉ để xem có chạm nhầm ô không trên màn hình nhỏ.

## Bước 9: Ảnh cho store

Chép `tool/screenshots_test.dart` và `tool/make_store_shots.py` từ Rót Đầy, sửa tên màn hình và tiêu đề.

Cần cả ảnh iPhone 6.9" (1290×2796) **và** ảnh iPad 13" (2064×2752). Rót Đầy đã quên ảnh iPad một lần.

**Ảnh số 1 phải cho thấy bàn ô và các con số**, để người xem hiểu ngay là game nghĩ. Ảnh số 2 phải
cho thấy Bản đồ đồng tro. Lý do ở `docs/STORE_RISK.md` rủi ro 2 và 3.

## Bước 10: Trước khi gửi duyệt

1. Tra tên và nhãn hiệu:
   - Google Play: `https://play.google.com/store/search?q=emberfield&c=apps`
   - Nhãn hiệu Mỹ: `https://tmsearch.uspto.gov`
   - Nhãn hiệu Việt Nam: `http://wipopublish.ipvietnam.gov.vn`
   - App Store:
     `Invoke-RestMethod "https://itunes.apple.com/search?term=emberfield&entity=software&limit=25&country=us"`
2. Đi hết bảng theo dõi ở cuối `docs/STORE_RISK.md`.
3. Viết `docs/APP_STORE.md` và `docs/app-store/listing.md`. Chép khung từ Rót Đầy nhưng **viết chữ
   mới hoàn toàn**.

## Phụ lục: khi nào làm bản Android

Cài Android SDK và Java 17 vào **ổ D** (ổ C chỉ còn 11,2 GB). Cần tải 4 đến 6 GB.

```powershell
$t = 'D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"

Invoke-WebRequest 'https://aka.ms/download-jdk/microsoft-jdk-17-windows-x64.zip' -OutFile "$t\tmp\jdk17.zip"
Expand-Archive "$t\tmp\jdk17.zip" "$t\jdk17-tmp" -Force
Move-Item (Get-ChildItem "$t\jdk17-tmp" -Directory)[0].FullName "$t\jdk17"

Invoke-WebRequest 'https://dl.google.com/android/repository/commandlinetools-win-13114758_latest.zip' -OutFile "$t\tmp\cmdline.zip"
Expand-Archive "$t\tmp\cmdline.zip" "$t\tmp\cmdline-x" -Force
New-Item -ItemType Directory -Force "$t\android-sdk\cmdline-tools" | Out-Null
Move-Item "$t\tmp\cmdline-x\cmdline-tools" "$t\android-sdk\cmdline-tools\latest"

$env:JAVA_HOME = "$t\jdk17"; $env:ANDROID_HOME = "$t\android-sdk"
$env:Path = "$t\jdk17\bin;$t\android-sdk\cmdline-tools\latest\bin;$env:Path"
sdkmanager --sdk_root="$t\android-sdk" "platform-tools" "platforms;android-36" "build-tools;36.0.0"

$env:PUB_CACHE="$t\pub-cache"; $env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:Path = "$t\flutter\bin;$env:Path"
flutter config --android-sdk "$t\android-sdk" --jdk-dir "$t\jdk17"
flutter doctor --android-licenses
flutter doctor -v
```

Số hiệu `commandlinetools-win-...` và `android-36` có thể đã đổi. Xem
[trang tải Android](https://developer.android.com/studio#command-line-tools-only) hoặc chạy
`sdkmanager --list`.

Cài xong phải thêm vào khối biến môi trường ở `CLAUDE.md` và sửa bảng tình trạng máy:

```powershell
$env:JAVA_HOME="$t\jdk17"
$env:ANDROID_HOME="$t\android-sdk"
$env:ANDROID_SDK_ROOT="$t\android-sdk"
$env:Path="$t\jdk17\bin;$t\android-sdk\platform-tools;$env:Path"
```

Game này không cần bật tần số quét cao và không cần đo độ trễ từng máy, vì không có đồng hồ.

## Những việc không làm

- Không đồng hồ đếm ngược.
- Không bảng xếp hạng toàn cầu. Cần máy chủ, mà game này offline.
- Không quảng cáo, không mua trong app.
- Không trả tiền để biết đáp án.
- Không làm giả độ khó. `docs/PUZZLE_MATH.md` mục 6.
- Không nới bàn quá 7×7. `docs/PUZZLE_MATH.md` mục 3.
- Không vẽ người, nhà cháy, hay con vật bị thương.
- **Chưa làm bản Android.**
