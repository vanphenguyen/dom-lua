# Xu hướng thị trường, và vì sao chọn cơ chế này

Viết ngày 27/11/2026. Mọi con số trong file này tôi tự tra, có ghi cách tra để kiểm lại.

## 1. Loại game nào đang sống tốt

Game giải đố (puzzle) là loại lớn và bền nhất trong game chơi nhẹ. Vài con số từ báo cáo thị trường:

- Thị trường game và đồ giải đố năm 2025 khoảng **22,5 tỉ đô**, dự báo 26,3 tỉ đô năm 2026
  ([Grand View Research](https://www.grandviewresearch.com/industry-analysis/games-puzzles-market)).
- Game giải đố giữ người chơi lại tốt: tỉ lệ còn chơi sau một ngày khoảng **50%** với một game khá
  ([tổng hợp số liệu 2026](https://www.genzopia.com/blog/puzzle-games-statistics-2026)).
- Nhưng giá mua một người chơi mới khoảng **1,5 đô**, đắt hơn game siêu nhẹ nhiều. Nghĩa là **không
  có tiền quảng cáo thì không chen vào các nhánh lớn được.** Đây là điều kiện quyết định mọi lựa chọn
  ở dưới.

## 2. Thói quen "mỗi ngày một đề" đã thành thật, không còn là trào lưu

Đây là xu hướng đáng bám nhất cho một người làm game một mình.

- New York Times ghi trong báo cáo tài chính 2025 rằng Wordle và Connections là **trụ cột** để kéo
  người đọc và bán gói thuê tháng. Gói game của họ gồm Crossword, Mini, Wordle, Connections,
  Spelling Bee ([The Daily Unfold](https://www.thedailyunfold.com/articles/daily-games-2026-puzzle-habit-wordle-connections-pips)).
- Năm 2026 thói quen này **mạnh hơn lúc Wordle mới nổi**, không yếu đi
  ([games-mostly](https://games-mostly.com/news/wordle-in-2026-daily-puzzle-habit-still-strong/)).
- Lý do tâm lý: mỗi ngày chỉ một đề nên **không chơi được nữa là hết**. Cái hết đó làm người ta nhớ
  hôm sau ([phân tích](https://wordlyplay.com/blog/psychology-of-wordle-why-one-puzzle-a-day-is-addictive)).

Rút ra: **chế độ "đề hôm nay" không phải tính năng phụ. Nó là lý do người ta mở app lại.**

## 3. Nhưng phải đo xem nhánh nào còn chỗ

Tôi tra API tìm kiếm của Apple (kho Mỹ) ngày 27/11/2026, chỉ đếm app xếp loại Games, lọc theo tên.
Cách tra ở mục 7.

| Nhánh | Số app | Trên 5 000 lượt đánh giá | App mạnh nhất |
|---|---|---|---|
| Xếp khối (Block Blast) | 37 | **30** | Block Blast 2 885 189 lượt |
| Phân loại màu (Ball/Water Sort) | 44 | **30** | Magic Sort 760 771 lượt |
| Domino / Pips | 24 | 10 | Domino Dreams 399 552 lượt |
| Nonogram / Picross | 45 | 8 | Nonogram.com 197 174 lượt |
| Dò mìn (Minesweeper) | 23 | 7 | Minesweeper Puzzle Bomb 65 770 lượt |
| Nối điểm / Zip | 26 | 5 | Dot Link 125 350 lượt |
| Vẽ một nét (One Line) | 27 | 3 | One Line 73 587 lượt |
| **Suy luận kiểu Mastermind** | **16** | **1** | Dominant Mind 7 205 lượt |
| Battleship Solitaire / Bimaru | 1 | 0 | 2 lượt |
| Lights Out | 16 | 0 | 38 lượt |

Đọc bảng này:

- **Hai nhánh đầu là cấm địa.** Có 30 app trên 5 000 lượt. Không có tiền quảng cáo thì vào là chết.
- **Bốn nhánh giữa đã có người thắng rõ.** Vào được, nhưng phải hay hơn hẳn một app đã có 70 000 đến
  200 000 lượt. Rất khó cho người làm một mình.
- **Nhánh suy luận còn trống.** 16 app, chỉ **một** app vượt 5 000 lượt, và app đó mới 7 205 lượt.
- **Lights Out trống hẳn nhưng không ai tìm.** App mạnh nhất 38 lượt. Đây là trống vì không có cầu,
  khác với trống vì chưa ai làm tốt. Không chọn.

## 4. Vì sao chọn nhánh suy luận

Ba lý do, theo thứ tự quan trọng.

**Thứ nhất, cầu đã được chứng minh ở chỗ khác.** Wordle chính là một game suy luận: đoán, nhận phản
hồi, loại trừ, đoán tiếp. Hàng triệu người chơi mỗi ngày. Nhưng trên App Store, nhánh suy luận dạng
lưới gần như không có ai làm tử tế. Có cầu mà thiếu cung.

**Thứ hai, nó không cần canh thời gian.** Đây là lý do về kỹ thuật, và nó quan trọng hơn vẻ ngoài.

Hai game trước của chủ dự án (Rót Đầy, Lia Sỏi) đều đo bằng phần nghìn giây. Cái đó kéo theo một chuỗi
khó: độ trễ màn hình mỗi máy mỗi khác, phải có màn hình chỉnh nhịp, phải thử trên máy thật mới biết
game có chơi được không, và kiểm tra tự động gần như không nói được gì về chất lượng.

Game suy luận **không có đồng hồ**. Người chơi ngồi nghĩ bao lâu cũng được. Hệ quả:

| | Game canh thời gian | Game suy luận |
|---|---|---|
| Độ trễ máy | phá game | không ảnh hưởng |
| Màn hình chỉnh nhịp | bắt buộc | không cần |
| Thử trên Chrome có giá trị? | chỉ một phần | **có giá trị hoàn toàn** |
| Kiểm tra tự động | chỉ nói được luật đúng/sai | **nói được cả độ khó** |
| Chốt độ khó cần gì | ngón tay thật trên máy thật | **máy tính tự mô phỏng được** |

Dòng cuối là cái lợi lớn nhất. Độ khó của game suy luận **đo được bằng cách cho máy tự giải hàng
nghìn đề**. Tôi đã làm việc đó, kết quả ở `docs/PUZZLE_MATH.md`. Với hai game trước thì không có cách
nào làm vậy.

**Thứ ba, nó khác hẳn hai game trước.** Cùng một người đẩy ba game "một ngón, canh thời điểm, mức cho
phép hẹp dần" lên store là tự xin bị soi theo mục 4.3(a). Chi tiết ở `docs/STORE_RISK.md`.

## 5. Vì sao không chọn các ứng viên khác

| Ứng viên | Vì sao bỏ |
|---|---|
| Xếp khối, phân loại màu | 30 app trên 5 000 lượt. Cấm địa |
| Nonogram | 45 app, 8 app lớn. Và đề nonogram hay phải vẽ tay, không sinh tự động được |
| Domino / Pips | NYT vừa ra Pips, nhánh này sắp đông thêm |
| Vẽ một nét | Đề phải dựng tay từng màn, không sinh tự động được. Người làm một mình sẽ cạn đề |
| Dò mìn | Có cầu, nhưng là game đã có từ 1990, ai cũng biết luật. Làm bản thứ 24 thì không có gì mới |
| Lights Out | Trống vì không ai tìm |
| Battleship Solitaire | Trống thật, cơ chế hay, nhưng luật mất ba câu mới giải thích xong |

Về Battleship Solitaire: nhánh này chỉ có 1 app với 2 lượt đánh giá, trống hơn cả nhánh tôi chọn.
Tôi vẫn bỏ vì luật của nó cần nói đến tàu dài tàu ngắn, hàng cột, tàu không được kề nhau. Game của
chủ dự án cần luật nói xong trong **một câu**, vì đó là điều kiện để người lạ hiểu ngay trên store.

## 6. Cơ chế đã chọn

**Một cánh đồng tro. Dưới tro có vài đốm lửa. Chạm vào một ô, ô đó cho biết đốm gần nhất cách bao
nhiêu bước. Số 0 là tìm được. Tìm hết đốm trước khi hết lượt chạm.**

Đó là toàn bộ luật. Một câu, một thao tác, không đồng hồ.

Nó khác dò mìn ở ba điểm, và phải giữ ba điểm này để không bị coi là bản dò mìn thứ 24:

| | Dò mìn | Game này |
|---|---|---|
| Số hiện ra nghĩa là gì | đếm số mìn trong 8 ô kề | khoảng cách tới đốm **gần nhất**, xa bao nhiêu cũng nói |
| Mục tiêu | **tránh** mìn | **tìm** đốm |
| Chạm sai | chết ngay | mất một lượt |
| Giá của một lần thử | chọn sai ô là **chết, mất cả màn** | chạm trúng đốm là **việc tốt**, chỉ mất một lượt |

Điểm cuối là điểm bán được, và phải phát biểu cho đúng. Trong dò mìn, cuối màn thường còn hai ô mà
không cách nào biết ô nào có mìn, chọn sai là mất cả màn. Game này cũng có lúc phải thử ô `A` hay ô
`B`, **nhưng thử không mất gì**: chạm trúng đốm là tìm được, chạm trượt thì con số cho biết đốm ở đâu.
Chi tiết và số đo ở `docs/PUZZLE_MATH.md` mục 2.

Vì số hiện ra là khoảng cách chứ không phải số đếm, mỗi lần chạm cho tin về **cả bàn**, không chỉ về
8 ô xung quanh. Nên bàn 7×7 ba đốm vẫn giải được trong khoảng 9 lượt, và 7×7 năm đốm trong khoảng 15
lượt. Số đo ở `docs/PUZZLE_MATH.md` mục 3.

## 7. Cách tra lại các con số ở mục 3

```powershell
$r = Invoke-RestMethod "https://itunes.apple.com/search?term=mastermind+code+breaker&entity=software&limit=25&country=us"
$r.results | ? { $_.primaryGenreName -eq 'Games' } |
  Select-Object trackName, userRatingCount, currentVersionReleaseDate |
  Sort-Object userRatingCount -Descending | Format-Table -AutoSize
```

Đổi `term=` để tra nhánh khác. Lưu ý hai điều:

- `limit` tối đa là 200, nhưng API chỉ trả app khớp từ khóa, **không trả hết nhánh**. Nên các con số
  ở mục 3 là **mức sàn**, thực tế nhiều app hơn. Dùng để so các nhánh với nhau thì vẫn đúng.
- Đổi `country=vn` để xem kho Việt Nam.

## 8. Những gì chưa tra

- **Chưa tra Google Play.** Chỉ tra App Store.
- **Chưa tra nhãn hiệu đã đăng ký** cho tên nào.
- **Chưa biết có bao nhiêu người tìm từ khóa nào.** API của Apple không cho biết lượng tìm kiếm. Mọi
  câu về "có cầu hay không" ở trên là suy ra từ số lượt đánh giá, không phải đo trực tiếp.
- Số lượt đánh giá **không phải** số người chơi. Dùng để so sánh tương đối thì được.
