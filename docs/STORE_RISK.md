# Rủi ro bị App Store từ chối

Game đơn giản là loại bị Apple soi kỹ nhất. Game này có **bốn** rủi ro. Rủi ro số 2 là rủi ro riêng
của chủ dự án, không phải rủi ro chung, và nó là rủi ro lớn nhất.

## Rủi ro 1: mục 4.2, app quá đơn giản

Apple từ chối app "chỉ có một tính năng". Một game chạm ô để hiện số, nếu chỉ có thế, dễ bị xếp vào đây.

Những thứ sau có trong game **để giảm rủi ro này**, không phải để cho vui. Đừng bỏ bớt:

- Ba chế độ chơi, trong đó **Tập suy** không giới hạn lượt, dùng để học luật.
- Bốn mức khó chọn được.
- **Bản đồ đồng tro**: xem lại từng đề đã giải theo tháng. Đây là tính năng thật, có nội dung thật.
- Mười huy chương, màn hình Thành tích.
- Màn hình Cách chơi có chơi thử được ngay trong đó.
- Nút chép kết quả ra chữ để dán cho bạn bè.
- Rung, âm thanh, hai ngôn ngữ chọn được trong app.
- Biểu tượng app riêng và màn hình chờ riêng. Icon mặc định của Flutter gần như chắc chắn bị từ chối.

Bảy màn hình, liệt kê ở `docs/GAME_DESIGN.md`. Trong ô ghi chú cho người duyệt phải kể thẳng từng
chế độ và từng màn hình, như `listing.md` của Rót Đầy đã làm. Người duyệt mở app 90 giây rồi quyết;
không nói thì họ không tìm ra.

**Game này nhẹ rủi ro 4.2 hơn hai game trước**, vì nó là game giải đố có bàn, có số, có nhiều mức.
Nhìn vào là thấy có việc để làm.

## Rủi ro 2: mục 4.3(a), bị coi là trùng với hai game trước của cùng chủ

**Đây là rủi ro lớn nhất, và nó không nằm ở game mà nằm ở hồ sơ người làm.**

Chủ dự án đã có hoặc đang làm:

| Game | Cơ chế |
|---|---|
| Rót Đầy (đã lên store) | một ngón, canh thời điểm, mức cho phép hẹp dần |
| Lia Sỏi / Seven Ripples (đang làm) | một ngón, canh thời điểm, mức cho phép hẹp dần |

Nếu game thứ ba cũng là "một ngón, canh thời điểm, mức cho phép hẹp dần" thì ba app cùng một khuôn
từ một người đẩy lên store. Đó đúng là thứ mục 4.3(a) nhắm vào. Rủi ro không phải cộng thêm, nó
**nhân lên**: app thứ ba bị soi vì có app thứ nhất và thứ hai.

**Đó là lý do chính để chọn cơ chế suy luận.** Không phải vì nó hay hơn, mà vì nó khác **loại**:

| | Hai game trước | Game này |
|---|---|---|
| Kỹ năng cần | tay nhanh, canh nhịp | nghĩ, loại trừ |
| Có đồng hồ? | có, đo bằng phần nghìn giây | **không có** |
| Thua vì | tay sai | nghĩ sai |
| Chơi lại được ngay? | có, và phải có | có, nhưng không gấp |
| Một ván dài | 10 đến 70 giây | 1 đến 4 phút |
| Xếp loại trên store | Arcade / Action | **Puzzle / Board** |

Dòng cuối quan trọng về thủ tục: **phải nộp vào mục Puzzle**, không nộp vào Arcade. Khác mục thì
không bị so trực tiếp với hai app kia.

Việc phải làm, không được bỏ:

1. **Tên chế độ không được theo khuôn cũ.** Hai game trước đều là "X hôm nay / X liên tục / Tập X".
   Game này là **Đồng tro hôm nay / Đốm nối đốm / Tập suy**. Chữ "Đốm nối đốm" cố ý không phải "Đốm
   liên tục".
2. **Chữ trên store viết mới hoàn toàn.** Không chép khung mô tả của Rót Đầy. Không dùng lại các câu
   kiểu "một thao tác, càng chơi càng khó".
3. **Ảnh store phải cho thấy bàn ô và các con số.** Người xem phải hiểu đây là game nghĩ, không phải
   game bấm nhanh.
4. **Trong ghi chú cho người duyệt, nói thẳng**: cùng một người làm, nhưng đây là game suy luận không
   có đồng hồ, khác hai app kia chỗ nào. Nói trước thì không bị coi là che.

## Rủi ro 3: mục 4.3(b), chen vào nhánh đã đông

Mục 4.3 có hai phần hay bị lẫn:

| Phần | Nhắm vào |
|---|---|
| **4.3(a)** | Một người đẩy nhiều app cùng khuôn; hoặc app giống app người khác |
| **4.3(b)** | Chen vào nhánh đã quá đông, bị từ chối **trừ khi** app hay hơn hẳn |

Nguồn: [Guideline 4.3(a) vs 4.3(b)](https://ptkd.com/journal/guideline-4-3-a-vs-4-3-b-spam-vs-commercial-clones).

Tôi tự tra API của Apple ngày 27/11/2026, kho Mỹ. Nhánh suy luận là nhánh **trống nhất trong các
nhánh còn có người tìm**: 16 app, chỉ **một** app vượt 5 000 lượt đánh giá, và app đó mới 7 205 lượt.
So với nhánh xếp khối có 30 app vượt 5 000 lượt. Bảng đầy đủ ở `docs/TRENDS.md` mục 3.

Nên rủi ro 4.3(b) ở đây **thấp**. Nhưng vẫn có một chỗ phải cẩn thận: **dò mìn**. Nhánh đó có 23 app,
7 app vượt 5 000 lượt, và người duyệt nhìn một bàn ô vuông có số thì nghĩ ngay tới dò mìn.

Ba điểm khác dò mìn, phải làm cho rõ:

| | Dò mìn | Game này |
|---|---|---|
| Số nghĩa là gì | đếm mìn trong 8 ô kề | **khoảng cách** tới đốm gần nhất, xa bao nhiêu cũng nói |
| Mục tiêu | tránh | **tìm** |
| Chạm sai | chết ngay | mất một lượt |
| Có phải nhắm mắt chọn? | cuối màn thường phải đoán, chọn sai là mất cả màn | **không bao giờ**: chạm ô nào cũng cho thêm tin, chạm trúng đốm là tốt |

Điểm cuối là điểm bán được, nhưng **phải viết cho đúng**. Câu được phép dùng trên store:

> **Không bao giờ phải nhắm mắt chọn. Mỗi đề có đúng một đáp án, và mọi lần chạm đều cho thêm tin.**

Hai câu **không được** dùng, vì sai:

| Câu sai | Vì sao sai |
|---|---|
| "Chỉ chạm ô an toàn cũng giải được" | Có những đề mà muốn biết đốm ở ô `A` hay ô `B` kề bên thì **phải chạm vào một trong hai**. Tới 90% đề 6×6 bốn đốm có tình huống này |
| "Không bao giờ phải đoán" (nói trần) | Nghe như không bao giờ phải thử. Thực tế có lúc phải thử, nhưng thử **không mất gì**: chạm trúng đốm là tìm được, chạm trượt thì con số cho biết đốm ở đâu |

Chỗ khác dò mìn thật sự nằm ở **giá của một lần thử**: trong dò mìn, chọn sai là chết. Ở đây, chạm
vào ô có đốm là việc tốt. Đó mới là điều người chơi dò mìn chờ nghe, và nó đúng.

Số đo và giải thích đầy đủ ở `docs/PUZZLE_MATH.md` mục 2.

## Rủi ro 4: tên app

Tôi tra API của Apple ngày 27/11/2026:

| Tên | Kết quả |
|---|---|
| **Emberfield** | **Sạch.** Không app nào trùng tên. Không game nào có chữ "Ember" đáng kể |
| Ember Field (hai chữ) | Sạch, nhưng rời rạc, dễ bị tìm nhầm |
| Embers | Đã có 5 app trùng |
| Ember | Đã có 26 app trùng |
| Warmer Colder | Sạch, nhưng nghe như game đố chữ |
| Lanternfield | Sạch về nghĩa, nhưng đã có 1 app trùng y hệt |
| **Đốm Lửa** | **Sạch.** Tra kho Việt Nam ra 0 kết quả |

**Quyết: tên tiếng Anh `Emberfield`, tên tiếng Việt `Đốm Lửa`, mã app `com.phenv.emberfield`.**

`Emberfield` hay ở ba điểm: sạch; là một chữ liền nên tìm ra đúng app; và nó nói về **cánh đồng**,
tức nói về cái bàn chơi, không nói về hòn đá hay cái ly như hai game trước.

**Chưa làm:** chưa tra Google Play, chưa tra nhãn hiệu đã đăng ký. Phải tra trước khi lên store. Cách
tra ở `docs/ROADMAP.md` bước cuối.

## Rủi ro 5: tuổi 4+

Không rượu bia, không tiền thật, không mạng, không thu dữ liệu. Trả lời "không" cho mọi câu hỏi xếp
tuổi thì ra 4+.

Hai chỗ cần để ý, vì chủ đề là lửa:

- **Không vẽ con vật nào bị cháy hay bị thương.** Đồng tro để trống.
- **Không vẽ nhà cháy, không vẽ người.** Cảnh là đồng cỏ sau khi lửa đã tắt, lúc gần sáng. Lửa trong
  game là đốm than ấm, không phải lửa đang thiêu.

Chữ dùng trong game nên là "đốm", "than", "tro", "ấm". Tránh "cháy", "thiêu", "đốt".

## Bảng theo dõi trước khi gửi duyệt

| Việc | Xong? |
|---|---|
| Nộp vào mục **Puzzle**, không phải Arcade | |
| Ghi chú cho người duyệt liệt kê đủ 3 chế độ và 8 màn hình | |
| Ghi chú nói rõ khác Rót Đầy và Seven Ripples chỗ nào | |
| Mô tả có câu "không bao giờ phải nhắm mắt chọn" (đúng nguyên văn ở rủi ro 3) | |
| Mô tả **không** có câu "chỉ chạm ô an toàn cũng giải được" | |
| Mô tả nói rõ khác dò mìn chỗ nào | |
| Ảnh store số 1 cho thấy bàn ô và các con số | |
| Ảnh store số 2 cho thấy Bản đồ đồng tro | |
| Chữ mô tả viết mới, không chép khung của Rót Đầy | |
| Tên chế độ không theo khuôn "X hôm nay / X liên tục / Tập X" | |
| Icon riêng, màn hình chờ riêng | |
| Tra tên trên Google Play | |
| Tra nhãn hiệu "Emberfield" | |
| Không có người, nhà cháy, hay con vật bị thương | |
