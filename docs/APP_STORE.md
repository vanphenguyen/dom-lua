# Đưa Đốm Lửa (Emberfield) lên App Store bằng Codemagic

Codemagic thay cho máy Mac: nó build bản iPhone rồi tải lên App Store Connect.
Cấu hình nằm trong `codemagic.yaml` ở gốc dự án.

**Bạn đã làm việc này cho MemoMate và Rót Đầy, nên phần lớn thiết lập dùng lại
được.** Bảng dưới nói rõ cái nào dùng lại, cái nào phải tạo mới.

## Cái gì dùng lại, cái gì tạo mới

| Thứ | Dùng lại? | Vì sao |
|---|---|---|
| Tài khoản Apple Developer (99 USD/năm) | **Dùng lại** | Một tài khoản chứa được nhiều app |
| Khóa API App Store Connect tên `codemagic` | **Dùng lại** | Khóa gắn với tài khoản, không gắn với app |
| Chứng chỉ **Apple Distribution** | **Dùng lại** | Chứng chỉ gắn với tài khoản |
| Mã app (Bundle ID) | **Tạo mới**: `com.phenv.emberfield` | Mỗi app một mã, không trùng được |
| App trên App Store Connect | **Tạo mới** | Đây là app khác |
| Provisioning profile | **Tạo mới** | Profile gắn với từng mã app |
| App trên Codemagic | **Tạo mới** | Trỏ vào repo `dom-lua` |

Mã app `com.phenv.emberfield` đã đặt sẵn trong code (iOS và `codemagic.yaml`).
Bạn **không phải sửa code**, chỉ cần đăng ký đúng mã đó bên phía Apple.

## 0. Thử trước, không cần tài khoản Apple

Có ba cách thử mà chưa cần trả tiền cho Apple:

**Cách nhanh nhất — chơi trên trình duyệt ngay tại máy bạn:**

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
cd D:\WORK\AI\dom-lua
flutter run -d chrome --release
```

Phải có chữ `--release`. Bản `debug` chạy chậm hơn nhiều lần, chơi sẽ thấy ì —
nhưng game này không có đồng hồ, nên bản `release` trên Chrome chơi **đúng
y như trên điện thoại**. Dùng nó để xem độ khó có hợp hay không.

**Trên Codemagic:** app dom-lua → **Start new build** → nhánh `main` →
workflow **iOS - Build thử (không cần Apple)**. Bước này chỉ kiểm tra bản
iPhone biên dịch được; kết quả không cài được lên máy.

**Xem thử trên máy ảo iPhone:** workflow **iOS - Bản cho máy ảo iPhone (xem
thử)**, xong bấm nút Quick Launch cạnh artifact `.app`. Lưu ý bản máy ảo là
bản `debug`, nên **đừng đánh giá độ khó từ nó**.

> **Chưa build được bản Android.** Dự án chưa có thư mục `android/`, và máy bạn
> không có Android SDK, cũng không có Java 17 (chỉ có Java 1.8). Muốn làm bản
> Android sau này thì xem mục cuối tài liệu này.

## 1. Đăng ký mã app với Apple

developer.apple.com → Account → Certificates, Identifiers & Profiles →
**Identifiers** → dấu **+** → App IDs → App.

- Description: `Emberfield`
- Bundle ID: chọn **Explicit**, nhập `com.phenv.emberfield`
- Không cần tích khả năng (capability) nào. Game chạy hoàn toàn trên máy,
  không thông báo, không mạng.

## 2. Tạo app trên App Store Connect

appstoreconnect.apple.com → Apps → dấu **+** → New App.

- Platform: iOS
- Name: `Emberfield`
- Primary language: English (U.S.)
- Bundle ID: chọn mã vừa đăng ký
- SKU: `emberfield-001`

Tạo xong, thêm ngôn ngữ **Vietnamese** cho trang app, và đặt tên ở đó là
`Đốm Lửa`.

## 3. Khóa API cho Codemagic

**Dùng lại khóa `codemagic` đã tạo. Không cần tạo mới.**

Kiểm tra: Codemagic → Teams → (tài khoản của bạn) → **Integrations** →
Developer Portal → Manage keys. Phải thấy một khóa tên **đúng** là `codemagic`,
vì `codemagic.yaml` gọi khóa theo tên này.

## 4. Chứng chỉ ký app

**Dùng lại chứng chỉ Apple Distribution đã có. Không cần tạo mới.**

Kiểm tra: Codemagic → Teams → (tài khoản của bạn) → **codemagic.yaml settings**
→ Code signing identities → tab **iOS certificates**. Phải thấy một chứng chỉ
loại Apple Distribution.

## 5. Hồ sơ cấp phép (provisioning profile) — phải tạo mới

Profile gắn với từng mã app, nên app mới bắt buộc có profile mới.

developer.apple.com → Profiles → dấu **+** → Distribution →
**App Store Connect**.

- Chọn App ID `com.phenv.emberfield`
- Chọn chứng chỉ Apple Distribution đã có
- Đặt tên, ví dụ `emberfield appstore`, rồi Generate

Quay lại Codemagic → Code signing identities → tab **iOS provisioning
profiles** → **Fetch profiles** → chọn hồ sơ vừa tạo.

Codemagic tự tìm profile khớp với `bundle_identifier: com.phenv.emberfield`
ghi trong `codemagic.yaml`, nên bạn **không phải nhập mã app vào giao diện
Codemagic**.

## 6. Chạy build

Codemagic → app dom-lua → **Start new build** → nhánh `main` → workflow
**iOS - App Store**.

- Nếu Codemagic hỏi kiểu cấu hình, chọn dùng `codemagic.yaml`.
- Build mất khoảng 10 đến 20 phút.
- Xong, bản build tự được tải lên App Store Connect, mục **TestFlight**
  (Apple xử lý thêm 10 đến 30 phút mới hiện).

## 7. Thử trên iPhone bằng TestFlight

App Store Connect → app → TestFlight → Internal Testing → tạo nhóm, thêm Apple
ID của bạn. Cài app **TestFlight** trên iPhone rồi cài bản thử.

**Đây là lúc phải chơi thật.** Những thứ chỉ máy thật mới kiểm được:

- **Rung và âm thanh.** Hai thứ này không chạy trên máy ảo và không chạy trên
  trình duyệt. Vào Cài đặt bật tắt thử cả hai.
- **Cảm giác chạm.** Ô tro có đủ to để ngón tay không bấm lẫn hay không, nhất
  là đồng tro 7×7 ở màn 20 trở lên.
- **Màn hình chờ.** Mở app phải thấy nền tối với một đốm lửa, **không được loé
  trắng**. Nếu thấy trắng thì màn hình chờ chưa đúng.

Độ khó thì không cần đợi TestFlight: chơi `flutter run -d chrome --release`
ở bước 0 là đủ, vì game không có đồng hồ.

Chỗ chỉnh độ khó, nếu cần: `machineAverage` và `levelSpec` trong
`lib/game/puzzle_gen.dart`. **Đọc cảnh báo ở đầu `CLAUDE.md` trước khi sửa** —
sửa sai là đồng tro hôm nay khác nhau giữa các máy.

## 8. Điền thông tin trang App Store

Nội dung viết sẵn, copy dán được: `docs/app-store/listing.md`. Trong đó có tên,
phụ đề, mô tả, từ khóa, danh mục, và cách bấm chọn mục Age Rating với App
Privacy.

Ảnh chụp màn hình **đã làm sẵn**, nằm ở `docs/app-store/screenshots/`: 30 ảnh,
đủ ba khổ Apple đòi (1290×2796, 1206×2622, 2064×2752), cả tiếng Việt và tiếng
Anh. Cách tải lên ghi trong `listing.md`, mục "Ảnh chụp màn hình".

Muốn làm lại ảnh:

```powershell
flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
python tool/make_store_shots.py
```

Trước khi tải lên, chạy hai công cụ tự soát:

```powershell
python tool/check_shots.py      # soát màu, kích thước, chữ có đọc được
python tool/check_listing.py    # soát giới hạn ký tự của Apple
```

## 9. Gửi duyệt

Bấm **Add for Review** rồi **Submit**. Apple thường duyệt trong 1 đến 3 ngày.

### Rủi ro bị từ chối, và cái gì đã làm để giảm

Apple hay từ chối game đơn giản theo ba điều khoản. Phân tích đầy đủ, kèm số
liệu thị trường, ở `docs/STORE_RISK.md`.

- **4.2 Minimum Functionality** — app quá đơn giản.
- **4.3(a) Spam** — trùng lặp với app khác của **cùng** nhà phát triển.
- **4.3(b) Spam** — mục quá bão hoà.

Những thứ đã làm trong bản này để giảm rủi ro. Cột "Kiểm bằng gì" là cách bạn
hoặc AI khác tự xác nhận, đừng tin bảng này mà không chạy:

| Việc | Tình trạng | Kiểm bằng gì |
|---|---|---|
| Biểu tượng app riêng, không để icon mặc định Flutter | Xong | `python tool/make_icon.py` rồi xem `assets/icon/icon.png` |
| Màn hình chờ riêng, nền tối, không loé trắng | Xong | Mở `ios/Runner/Base.lproj/LaunchScreen.storyboard`, tìm `backgroundColor` |
| Ba chế độ chơi khác nhau thật | Xong | `flutter test test/widget_test.dart` |
| 8 màn hình | Xong | `ls lib/screens` ra 8 file |
| 10 thành tích, mỗi cái một việc khó | Xong | `lib/game/medal.dart` |
| Bản đồ đồng tro, vẽ đúng đốm của từng ngày | Xong | `flutter test test/map_test.dart` |
| Rung và âm thanh, bật tắt được | Xong | `lib/services/feedback.dart` |
| Tôn trọng "Giảm chuyển động" của hệ thống | Xong | bài kiểm `reduce motion stops the coals breathing` |
| Hai ngôn ngữ, chọn được trong app | Xong | `lib/l10n/app_vi.arb` và `app_en.arb` |
| Khác hẳn hai game trước của cùng tác giả | Xong | `docs/STORE_RISK.md` mục 4.3(a) |
| Gửi vào mục Puzzle, không phải Arcade | Chưa làm, bạn chọn lúc điền form | `docs/app-store/listing.md` |
| Mô tả store nêu rõ điểm khác biệt | Xong | `docs/app-store/listing.md` |

**Vẫn còn rủi ro.** Nếu bị từ chối, Apple ghi rõ lý do; gửi nguyên văn lý do đó
cho AI để sửa. Hướng sửa thường là thêm nội dung chơi, không phải sửa chữ trong
mô tả.

## Số thứ tự build

Apple chỉ nhận bản có số build lớn hơn mọi bản đã tải lên. Workflow dùng ngày
giờ lúc build (giờ UTC, dạng `YYMMDDHHMM`) làm số build, nên số này luôn tăng
dù build ở tài khoản Codemagic nào. Nếu sau này build trên máy Mac, dùng cùng
cách:

```bash
flutter build ipa --release --build-number=$(date -u +%y%m%d%H%M)
```

## Mỗi lần ra bản mới

1. Tăng `version` trong `pubspec.yaml`.
2. Sửa `appVersion` trong `lib/screens/settings_screen.dart` cho khớp.
3. Đẩy lên `main`, chạy lại bước 6.
4. Tạo phiên bản mới trên App Store Connect và gửi duyệt.

Bước 2 dễ quên. Có bài kiểm bắt lỗi này: `flutter test` sẽ đỏ nếu hai số lệch
nhau.

## Nếu sau này muốn làm bản Android

Dự án chưa có thư mục `android/`. Muốn thêm:

```powershell
flutter create --platforms=android .
```

Rồi sửa hai chỗ:

- `pubspec.yaml`, khối `flutter_launcher_icons`: đổi `android: false` thành
  `android: true`, rồi chạy `dart run flutter_launcher_icons`.
- `codemagic.yaml`: thêm workflow `android-apk`, copy từ dự án Rót Đầy
  (`D:\WORK\AI\rot-day\codemagic.yaml`).

Máy bạn **không build được APK tại chỗ** vì thiếu Android SDK và chỉ có Java
1.8 (cần 17). Phải build trên Codemagic hoặc GitHub Actions.
