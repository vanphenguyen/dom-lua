# Nội dung trang App Store

Copy từng khối dưới đây dán vào App Store Connect. Giới hạn ký tự là của Apple,
con số trong ngoặc là độ dài thật của chữ đã viết, nên dán vào là vừa.

Trang App Store có hai ngôn ngữ: **Tiếng Việt** và **English (U.S.)**. Trong App
Store Connect, chọn ngôn ngữ ở ô bên phải chữ "App Store" rồi dán phần tương ứng.

---

## Thông tin chung (không theo ngôn ngữ)

| Ô | Điền |
|---|---|
| Bundle ID | `com.phenv.emberfield` |
| SKU | `emberfield-001` |
| Primary category | **Games → Puzzle** |
| Secondary category | **Games → Board** |
| Age rating | **4+** |
| Price | Free |
| In-App Purchases | Không có |
| Ads | Không có |

**Vì sao chọn Puzzle, không chọn Arcade:** game này là suy luận, không có phản xạ
và không có đồng hồ. Mục Arcade đã quá đông game cùng kiểu, Apple soi điều 4.3(b)
(mục quá bão hoà) nặng hơn ở đó. Lý do đầy đủ ở `docs/STORE_RISK.md`.

### Age rating — bấm chọn thế nào

Apple hỏi một loạt câu, chọn **None / No** cho tất cả. Riêng mấy câu dễ nhầm:

- Cartoon or Fantasy Violence → **None**
- Horror/Fear Themes → **None** (đốm lửa không phải cảnh cháy, không có người)
- Alcohol, Tobacco, or Drug Use → **None**
- Contests → **None**
- Unrestricted Web Access → **No**
- Gambling → **No**

Kết quả phải ra **4+**. Nếu ra 9+ thì có câu bấm sai, bấm lại.

### App Privacy — khai thế nào

Chọn **"No, we do not collect data from this app"**.

Khai thế là đúng: app không có mạng, không có thư viện quảng cáo hay đo đếm nào.
Kỷ lục và huy chương nằm trong `shared_preferences`, tức là file riêng của app
trên điện thoại, không gửi đi đâu. Xoá app là mất.

---

## Tiếng Việt

### App Name (30 ký tự)

```
Đốm Lửa
```

(7 ký tự)

### Subtitle (30 ký tự)

```
Tìm đốm lửa dưới lớp tro
```

(24 ký tự)

### Promotional Text (170 ký tự — sửa được bất cứ lúc nào, không cần duyệt lại)

```
Mỗi ngày một đồng tro mới, ai cũng chơi cùng một đề. Chạm vào tro, con số cho biết đốm gần nhất cách mấy bước. Không quảng cáo, không cần mạng.
```

(143 ký tự)

### Description (4000 ký tự)

```
Một đồng tro sau cơn lửa. Dưới lớp tro còn vài đốm than đang ấm. Bạn chạm vào một ô tro, con số hiện ra cho biết đốm gần nhất cách đó mấy bước — đi ngang, đi dọc hay đi chéo đều tính là một bước. Số 0 nghĩa là bạn vừa tìm thấy một đốm.

Tìm hết đốm trước khi hết lượt chạm. Không có đồng hồ, không ai giục. Chơi lúc nào cũng được, dừng lúc nào cũng được.

BA CÁCH CHƠI

Đồng tro hôm nay — mỗi ngày một đề, giống nhau trên mọi máy. Xong rồi chép kết quả gửi bạn bè xem ai cần ít lượt hơn. Kết quả chỉ cho thấy đốm nằm ở đâu, không tiết lộ đường đi của bạn, nên gửi đi không làm mất vui của người chưa chơi.

Đốm nối đốm — đi từng màn, càng sau càng ít lượt dư. Những màn đầu còn thoải mái, đến màn 26 thì số lượt vừa đúng bằng số lượt máy cần: muốn qua thì phải nghĩ không thừa một bước nào.

Tập suy — không giới hạn lượt chạm, không ghi kỷ lục. Chọn đồng tro to nhỏ, hai đến năm đốm, chạm thoải mái cho quen tay.

KHÔNG BAO GIỜ PHẢI NHẮM MẮT CHỌN

Chạm trúng đốm là việc tốt, không phải thua. Và mọi lần chạm đều cho thêm tin, kể cả lần tưởng như vô ích. Thua là vì tiêu lượt chưa khéo, không phải vì không may.

Thua rồi, app nói thẳng lúc đó còn mấy chỗ có thể, và đốm cuối đã suy ra được hay chưa. Biết mình thiếu một bước suy luận thì lần sau khác ngay.

BẢN ĐỒ ĐỒNG TRO

Mỗi ngày chơi xong, ô ngày đó sáng lên đúng hình những đốm hôm ấy. Tháng nào chơi đủ thì cả tháng sáng. Ngày nào hơn máy thì sáng hơn. Ô đã sáng không bao giờ tối lại.

MƯỜI THÀNH TÍCH

Không có cái nào kiểu "mở app 10 lần". Mỗi thành tích là một việc khó thật: thắng mà lượt nào cũng chạm trúng đốm, thắng bằng số lượt ít hơn máy cần, bảy ngày liền, cả một tháng, tới màn 30.

KHÔNG CÓ GÌ LÀM BẠN KHÓ CHỊU

Không quảng cáo. Không bán gì trong app. Không cần tạo tài khoản. Không cần mạng — tải về một lần là chơi được trên máy bay, dưới tàu điện, ở đâu cũng được. Không thu thập dữ liệu gì; kỷ lục nằm trong điện thoại của bạn và không đi đâu cả.

Có tiếng Việt và tiếng Anh, chọn được trong app. Tắt được âm thanh và rung. Nếu điện thoại bạn đang bật "Giảm chuyển động" thì app cũng nằm im theo.

Chơi được từ 4 tuổi. Không có người, không có con vật, không có nhà cháy — chỉ có tro, than và những con số.
```

(2184 ký tự)

### Keywords (100 ký tự, cách nhau bằng dấu phẩy, không có dấu cách sau phẩy)

```
giải đố,suy luận,logic,trí tuệ,dò mìn,không mạng,offline,mỗi ngày,rèn trí,không quảng cáo
```

(89 ký tự)

Không nhắc lại chữ "Đốm Lửa" trong keywords: tên app đã được tìm thấy sẵn, dùng
lại chỗ đó là mất suất cho từ khác.

### What's New in This Version

```
Bản đầu tiên.
```

### Support URL

```
https://github.com/vanphenguyen/dom-lua/issues
```

### Privacy Policy URL

```
https://vanphenguyen.github.io/dom-lua/privacy.html
```

Trang này do `.github/workflows/pages.yml` tự đăng mỗi khi đẩy code lên `main`.
Phải bật GitHub Pages một lần: repo → **Settings** → **Pages** → ô **Source**
chọn **GitHub Actions**. Mở thử địa chỉ trên, thấy chữ là xong.

### Marketing URL

Để trống.

---

## English (U.S.)

### App Name (30 characters)

```
Emberfield
```

(10 characters)

### Subtitle (30 characters)

```
Find the embers in the ash
```

(26 characters)

### Promotional Text (170 characters)

```
One field a day, the same for everyone. Touch the ash and the number tells you how far the nearest ember is. No ads, no timer, no internet needed.
```

(146 characters)

### Description (4000 characters)

```
A field the fire has already left. Under the ash, a few coals are still warm. Touch a square and a number appears: how many steps away the nearest ember is. Sideways, up, down and diagonal all count as one step. A zero means you found one.

Find them all before the touches run out. There is no clock and nothing hurrying you. Play when you like, stop when you like.

THREE WAYS TO PLAY

Today's Field — one puzzle a day, the same on every phone. When you finish, copy the result and send it to a friend to see who needed fewer touches. The result shows where the embers were, never the route you took, so sending it spoils nothing.

Ember to Ember — level after level, with less and less room to spare. The early levels are forgiving; by level 26 you get exactly as many touches as the machine needs, and getting through means not wasting a single one.

Practice — no limit on touches and nothing recorded. Pick a field size and two to five embers, and touch as much as you like.

YOU NEVER HAVE TO GUESS BLIND

Touching an ember is a good thing, not a mistake. And every touch tells you something, even the ones that feel wasted. Losing means you spent your touches poorly, not that you were unlucky.

When you do lose, the game tells you plainly how many places were still possible, and whether the last ember could already have been worked out. Knowing you were one deduction short changes how you play the next one.

THE FIELD MAP

Each day you finish lights up that day's square with the actual embers from it. Finish a whole month and the whole month is lit. Beat the machine and the square burns brighter. A lit square never goes dark again.

TEN ACHIEVEMENTS

None of them are "opened the app ten times". Each one is a real feat: winning with every single touch landing on an ember, winning in fewer touches than the machine needs, seven days in a row, a whole month, reaching level 30.

NOTHING TO ANNOY YOU

No ads. Nothing to buy. No account to make. No internet needed — download it once and it plays on a plane, on the underground, anywhere. No data collected at all; your records stay on your phone and go nowhere.

English and Vietnamese, switchable inside the app. Sound and vibration can both be turned off. If your phone has "Reduce Motion" on, the game holds still too.

Suitable from age 4. No people, no animals, no burning buildings — just ash, coals and numbers.
```

(2386 characters)

### Keywords (100 characters)

```
logic,deduction,puzzle,minesweeper,offline,brain,daily,mastermind,reasoning,no ads,thinking
```

(91 characters)

### What's New in This Version

```
First release.
```

---

## Ảnh chụp màn hình

Đã làm sẵn, nằm ở `docs/app-store/screenshots/`. Làm lại bằng ba lệnh:

```powershell
flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
python tool/make_store_shots.py
```

App Store Connect đòi đúng ba khổ sau, và đã có đủ:

| Khổ ảnh | Dùng cho | Tên file |
|---|---|---|
| 1290 × 2796 | iPhone 6.9" (bắt buộc) | `vi-1290x2796-*.png` |
| 1206 × 2622 | iPhone 6.3" | `vi-1206x2622-*.png` |
| 2064 × 2752 | iPad 13" (bắt buộc nếu bán cho iPad) | `vi-ipad-*.png` |

Mỗi khổ có 5 ảnh, đánh số 1 đến 5, **tải lên đúng thứ tự đó**:

1. `1-daily` — đang chơi, thấy rõ con số trên tro
2. `2-home` — ba chế độ chơi
3. `3-map` — bản đồ đồng tro
4. `4-medals` — thành tích
5. `5-how-to` — cách chơi

Ảnh tiếng Việt (`vi-`) cho trang tiếng Việt, ảnh tiếng Anh (`en-`) cho trang
tiếng Anh.

### Cách tải lên

1. Vào App Store Connect → chọn app → mục **App Store** bên trái.
2. Chọn ngôn ngữ ở ô trên cùng bên phải (Tiếng Việt hoặc English).
3. Kéo 5 ảnh của khổ **iPhone 6.9"** vào ô ảnh đầu tiên.
4. Bấm sang tab **iPhone 6.3"**, kéo 5 ảnh khổ đó vào.
5. Bấm sang tab **iPad 13"**, kéo 5 ảnh iPad vào.
6. Đổi ngôn ngữ và làm lại từ bước 3.

Nếu Apple báo ảnh sai kích thước thì chạy lại `python tool/make_store_shots.py`;
script tự kiểm kích thước và báo lỗi nếu lệch một điểm ảnh.

---

## Chưa làm, cần biết trước khi gửi duyệt

- **Chưa chơi thử trên iPhone thật.** Máy làm game không có Android SDK và
  không có macOS, nên mới kiểm được trên trình duyệt. Game không có đồng hồ nên
  trình duyệt chạy đúng như điện thoại, nhưng cảm giác chạm thì vẫn phải thử máy
  thật.
- **Chưa kiểm tên "Emberfield" trên Google Play và cơ sở dữ liệu nhãn hiệu.**
  Đã tra App Store (iTunes Search API, Mỹ, 27/11/2026): không có app nào tên
  `Emberfield` hay `Đốm Lửa`. Riêng `Ember` và `Embers` thì đã có người dùng.
- **Chưa tạo app trên App Store Connect.** Các bước ở `docs/APP_STORE.md`.
