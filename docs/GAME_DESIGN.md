# Thiết kế game

Luật và các con số ở `docs/PUZZLE_MATH.md`. File này nói về chế độ chơi, màn hình, phần tích lũy và
cách vẽ.

## Tên

- Tiếng Việt: **Đốm Lửa**
- Tiếng Anh: **Emberfield**
- Mã app: `com.phenv.emberfield`

Tôi tra API của Apple ngày 27/11/2026: `Emberfield` **không trùng app nào**, và không game nào có chữ
"Ember" đáng kể (app lớn nhất có chữ đó là `Ember Jackpot Casino`, khác loại hẳn). Tra `Đốm Lửa` trên
kho Việt Nam ra **0 kết quả**.

Tránh tên chỉ có `Ember` hay `Embers`: có 26 app trùng.

## Luật trong một câu

**Dưới đồng tro có vài đốm lửa. Chạm vào một ô, ô đó cho biết đốm gần nhất cách mấy bước. Tìm hết đốm
trước khi hết lượt chạm.**

Một câu là yêu cầu, không phải mong muốn. Người lạ đọc trên store phải hiểu ngay.

## Ba chế độ

### 1. Đồng tro hôm nay

Mỗi ngày một đề, **giống nhau trên mọi máy**. Chơi một lần trong ngày.

Số đốm đổi theo ngày trong tuần, để tuần có nhịp:

| Ngày | Bàn | Đốm | Lượt |
|---|---|---|---|
| Thứ hai đến thứ năm | 6×6 | 3 | 12 |
| Thứ sáu, thứ bảy | 6×6 | 4 | 15 |
| Chủ nhật | 6×6 | 3 | **16** |

Chủ nhật nhẹ là có ý: một ngày dễ để người chơi không bỏ chuỗi ngày. Nhưng chủ nhật **không** dùng bàn
nhỏ 5×5 hai đốm, mà vẫn 6×6 ba đốm, chỉ cho thừa lượt. Lý do: bàn 5×5 hai đốm chỉ có **14 hình khác
nhau**, nên chơi vài tháng là hình lặp lại và người chơi nhớ được đáp án thay vì phải suy luận. Bàn
6×6 ba đốm có 187 hình. Số đo ở `docs/PUZZLE_MATH.md` mục 2b.

Xong thì hiện: số lượt đã dùng, số lượt được phép, và **số lượt máy cần** cho đúng đề đó. Dòng cuối
là chỗ hay: người chơi so được mình với máy. "Bạn 10 lượt, máy 11 lượt" là một cảm giác tốt, và nó
thật.

Có nút chép kết quả ra chữ để dán cho bạn bè, kiểu Wordle:

```
Đốm Lửa 27/11
🔥🔥🔥 10/12 lượt
⬜⬜🔥⬜⬜⬜
⬜⬜⬜⬜🔥⬜
⬜🔥⬜⬜⬜⬜
```

Hình vẽ chỉ hiện vị trí đốm, **không** hiện đường đi của người chơi, nên không làm lộ cách giải.

Lỗ hổng đã biết: "một lần trong ngày" **không chặn được thật**, vì game offline. Xóa app cài lại, hay
đổi ngày trên máy, là chơi lại được. **Chấp nhận.** Wordle cũng vậy. Đừng dựng máy chủ vì chuyện này.

### 2. Đốm nối đốm

Chế độ chính, chơi bao nhiêu cũng được. Màn nối màn, càng về sau càng ít lượt so với việc phải làm.
Bảng độ khó từng màn ở `docs/PUZZLE_MATH.md` mục 4.

Thua là hết, ghi lại màn cao nhất. Chạm một lần là chơi lại, **dưới 400 ms**.

Ba chỗ đổi số đốm (màn 4, 10, 20) phải có một nhịp nghỉ, hiện chữ **"Đồng tro rộng hơn"**.

### 3. Tập suy

Chọn mức rồi chơi, **không tính điểm, không giới hạn lượt**.

| Mức | Bàn | Đốm |
|---|---|---|
| Dễ | 5×5 | 2 |
| Thường | 6×6 | 3 |
| Khó | 6×6 | 4 |
| Rất khó | 7×7 | 5 |

Không giới hạn lượt là điểm chính của chế độ này: người mới cần được chạm bừa cho hiểu luật đã. Và
người chơi lâu dùng nó để thử cách đi mới mà không mất kỷ lục.

Chế độ này cũng là thứ chống rủi ro Apple cho là app quá đơn giản. Đừng bỏ.

## Phần tích lũy lâu dài: Bản đồ đồng tro

Đây là thứ giữ người chơi qua tuần thứ hai, và nó **chỉ có ở game này** (hai game trước của chủ dự án
không có gì tương đương).

Mỗi ngày giải xong "Đồng tro hôm nay" thì ngày đó thành **một ô nhỏ trên bản đồ**, vẽ đúng hình các
đốm của ngày đó. Bản đồ xếp theo tháng, nên sau một tháng nó thành một tấm thảm nhỏ gồm những đề
mình đã giải.

Màu của mỗi ô theo kết quả:

| Kết quả | Màu ô |
|---|---|
| Thắng, dùng ít lượt hơn máy | lửa cam sáng |
| Thắng | than đỏ ấm |
| Thua | tro xám |
| Chưa chơi | trống, viền mờ |

Vì sao cách này tốt hơn một thanh tiến độ:

- **Nội dung là do người chơi làm ra.** Mỗi ô là một đề thật họ đã giải.
- **Không bao giờ lùi.** Ô đã sáng thì sáng mãi. Chơi tệ hôm nay không xóa hôm qua.
- **Rẻ để làm.** Chỉ cần lưu vị trí đốm và số lượt đã dùng của từng ngày.
- **Nhìn ra ngay chỗ trống.** Ô xám và ô trống nằm đó, và đó là cái làm người ta không muốn bỏ ngày.

Nguyên tắc ghép "thư giãn" với "bứt rứt": **cái bứt rứt nằm trong một đề; cái tích lũy lâu dài không
bao giờ mất.**

## Huy chương

Mười cái. Mỗi cái nói một việc cụ thể, không cái nào chỉ là "chơi nhiều".

| Huy chương | Điều kiện |
|---|---|
| Đốm đầu | tìm được đốm đầu tiên |
| Tay không | thắng một đề mà không chạm sai ô nào (mọi lượt đều trúng đốm) |
| Hơn máy | thắng một đề bằng ít lượt hơn máy cần |
| Hơn máy ba lần | làm được việc trên ba lần |
| Một tuần | giải bảy ngày liền ở Đồng tro hôm nay |
| Một tháng | ô sáng kín một tháng trên bản đồ |
| Màn mười | tới màn 10 ở Đốm nối đốm |
| Màn hai mươi | tới màn 20 |
| Màn ba mươi | tới màn 30, tức chơi ngang máy |
| Năm đốm | thắng một đề 7×7 năm đốm |

"Tay không" gần như không thể làm được ở bàn to, nên nó là cái để người chơi giỏi đuổi theo ở bàn 5×5.

## Các màn hình

| Màn hình | File | Có gì |
|---|---|---|
| Màn chính | `home_screen.dart` | ba chế độ, nút tới bản đồ, nút cài đặt |
| Chơi | `play_screen.dart` | bàn ô, số lượt còn lại, số đốm còn lại. Hết đề thì phần kết quả hiện ngay dưới bàn, kèm câu nói đã đủ tin hay chưa (`PUZZLE_MATH.md` mục 6) |
| Xem lại ngày đã chơi | `daily_done_screen.dart` | hình đồng tro hôm đó, kết quả, nút chép kết quả |
| Bản đồ đồng tro | `map_screen.dart` | thảm ô theo tháng, chuyển tháng được |
| Thành tích | `medals_screen.dart` | 10 huy chương, kỷ lục, số ngày liền |
| Cách chơi | `how_to_screen.dart` | ba hình, mỗi hình một câu. Chơi thử được ngay trong đó |
| Chọn mức Tập suy | `practice_screen.dart` | bốn mức, mỗi mức kèm hình đồng tro thu nhỏ |
| Cài đặt | `settings_screen.dart` | tiếng Việt / tiếng Anh, âm thanh, rung, số phiên bản |

Tám màn hình. Không có màn hình nào cần mạng.

Hai chỗ khác thiết kế ban đầu, và lý do:

- **"Hết đề" không thành màn hình riêng.** Kết quả hiện ngay dưới bàn ô, nên người chơi vẫn thấy
  những con số mình đã lật — mà đó đúng là thứ họ muốn xem lại lúc vừa thua.
- **Thêm màn "Xem lại ngày đã chơi".** Cần có, vì mỗi ngày chỉ chơi một lần. Không có nó thì chạm vào
  thẻ "Đồng tro hôm nay" sau khi chơi xong sẽ chia ván mới và ghi đè kết quả cũ (lỗi này đã xảy ra
  thật, xem `CLAUDE.md`).

**Không cần màn hình chỉnh nhịp.** Game không đo thời gian nên không có chuyện độ trễ máy làm sai kết
quả. Đây là chỗ nhẹ hơn hai game trước rất nhiều.

## Cách vẽ

Chủ dự án đã từ chối một bản giao diện của Rót Đầy vì "nhìn xấu và AI quá". Những thứ phải tránh ghi
ở `CLAUDE.md`.

Cảnh: một cánh đồng sau khi lửa đã tắt, lúc gần sáng. Tro xám ấm, không xám lạnh. Vài sợi khói mảnh.
Trời phía xa hơi hồng.

Thứ tự vẽ, theo mức quan trọng:

1. **Đốm lửa lúc tìm được.** Đây là thứ người chơi chờ cả đề. Phải đáng. Lửa bùng từ dưới tro, tro
   bay lên, ánh sáng lan ra các ô bên cạnh rồi lắng xuống thành than đỏ thở nhẹ.
2. **Con số trên ô.** Phải đọc được tức thì. Số lớn thì chữ nhạt, số nhỏ thì chữ đậm và ấm hơn, nên
   "nóng" và "lạnh" nhìn thấy được mà không cần đọc.
3. **Vòng vuông sáng mờ** hiện vùng cách `d` bước. Thứ này dạy luật mà không cần chữ.
4. **Mặt tro.** Nhiều lớp mỏng: nền xám ấm, hạt lấm tấm, vài vệt sáng như than còn ngún.
5. **Khói và trời.** Vẽ sau cùng, và vẽ nhẹ. Đây là chỗ dễ làm quá tay thành nhìn như máy làm.

Cách vẽ nhiều lớp mỏng lấy từ `D:\WORK\AI\rot-day\lib\widgets\glass_painter.dart` (23 KB). Ở đó thủy
tinh và nước được dựng bằng viền mảnh, chuyển màu ngang, hình bầu dục tạo chiều sâu, bóng đổ, vệt
sáng. Lấy **cách nghĩ**, không lấy nội dung.

Về màu: **không dùng tím, không dùng chuyển màu tím sang hồng.** Đồng tro chỉ có xám ấm, cam, đỏ
than, và một chút hồng nhạt ở trời. Năm màu là đủ.

## Lấy lại gì từ Rót Đầy

| Lấy | Việc |
|---|---|
| `lib/game/prng.dart` | bộ sinh số ngẫu nhiên tự viết, 30 dòng, chép nguyên |
| `lib/services/score_store.dart` | cách lưu bằng `shared_preferences` |
| cách dịch bằng file `.arb` | `l10n.yaml` chép nguyên |
| `tool/screenshots_test.dart` | chụp ảnh store tự động |
| `tool/make_store_shots.py` | ghép ảnh kèm chữ |
| `tool/make_icon.py` | vẽ icon bằng Python và Pillow |
| `codemagic.yaml` | build bản iPhone |
| `.github/workflows/pages.yml` | phát hành bản web |

**Không lấy:** luật chơi, cách vẽ, nội dung chữ trên store, tên chế độ.

Tên chế độ phải khác hẳn khung "X hôm nay / X liên tục / Tập X" của hai game trước. Đó là lý do chế
độ 2 tên là **Đốm nối đốm** chứ không phải "Đốm liên tục". Lý do đầy đủ ở `docs/STORE_RISK.md`.

## Vì sao game này giữ người chơi

Bốn thứ, theo mức mạnh:

1. **Mỗi lần chạm đều được thêm tin.** Không có lượt nào vô ích. Khác game canh thời gian: ở đó một
   cái giật tay là mất sạch.
2. **Lúc hai con số giao nhau và chỉ còn đúng một ô.** Đó là lúc hay nhất của game, và nó đến vài lần
   mỗi đề.
3. **Hết lượt mà biết là mình đã có đủ dữ kiện.** Cái bứt rứt này trung thực, và nó làm người ta bấm
   chơi lại.
4. **Ô trống trên bản đồ.** Thứ này làm việc chậm, qua nhiều tuần.

## Những việc không làm

- Không đồng hồ đếm ngược. Thêm đồng hồ là biến game này thành game canh thời gian, mất hết cái lợi
  ghi ở `docs/TRENDS.md` mục 4.
- Không bảng xếp hạng toàn cầu. Cần máy chủ, mà game này offline.
- Không quảng cáo, không mua trong app.
- Không gợi ý trả tiền để biết đáp án.
- Không làm giả độ khó. Lý do ở `docs/PUZZLE_MATH.md` mục 6.
- Không nới bàn quá 7×7. Lý do ở `docs/PUZZLE_MATH.md` mục 3.
- Không vẽ con vật nào bị cháy hay bị thương. Để độ tuổi 4+.
