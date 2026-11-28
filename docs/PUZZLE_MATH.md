# Trái tim của game: cách sinh đề và cách định độ khó

File này là file quan trọng nhất trong thư mục. Mọi con số ở đây **đã được đo bằng mô phỏng**, không
phải ước lượng. Cách đo ghi ở mục 8 để kiểm lại.

Đây là điểm khác lớn nhất so với hai game trước (Rót Đầy, Lia Sỏi): hai game đó đo bằng phần nghìn
giây nên phải có ngón tay thật mới biết đúng sai. Game này **máy tự chơi được**, nên độ khó chốt được
trước khi viết một dòng code giao diện.

## 1. Luật, viết cho máy

Bàn `N×N` ô. Dưới `K` ô có đốm lửa. Người chơi chạm một ô, ô đó hiện một số:

```
so hien ra = min( khoang_cach(o_vua_cham, dom) )  voi moi dom chua tim
```

`khoang_cach` là **khoảng cách vua đi** (tiếng Anh: Chebyshev): đi ngang, dọc hay chéo đều tính 1 bước.

```
khoang_cach((r1,c1), (r2,c2)) = max( |r1-r2| , |c1-c2| )
```

Số 0 nghĩa là ô vừa chạm **chính là** một đốm. Đốm đó hiện ra và sáng lên.

Hết lượt chạm mà chưa tìm đủ `K` đốm thì thua.

### Vì sao chọn khoảng cách vua đi, không chọn kiểu đi ngang-dọc

Đi ngang-dọc (Manhattan) thì tập các ô cách `d` bước là một **hình thoi**. Đi kiểu vua thì là một
**hình vuông**, trùng với lưới ô, nên mắt nhìn ra ngay. Trong một game cốt ở chỗ nhìn ra vùng khả
năng, cái đó quan trọng.

Thêm nữa, đi kiểu vua cho **ít số khác nhau hơn** (bàn 7×7 chỉ có số 0 đến 6, kiểu kia có 0 đến 12).
Ít số thì giao diện gọn, và một lần chạm cho ít tin hơn nên đề khó hơn một chút. Tôi đo được kiểu vua
cần khoảng 10,0 lượt còn kiểu ngang-dọc cần 8,8 lượt cho cùng bàn 7×7 ba đốm.

**Nếu sau này đổi sang kiểu ngang-dọc thì phải đo lại toàn bộ mục 2 và mục 3.** Các số dưới đây chỉ
đúng cho kiểu vua đi.

## 2. Đề luôn có đúng một đáp án. Đã chứng minh bằng cách thử hết

Đây là tính chất quan trọng nhất của game, và là thứ bán được.

Tôi thử **toàn bộ** các cách đặt đốm trên 10 cỡ bàn, tổng **2 583 571 cách**, rồi so bảng khoảng cách
của từng cách với nhau. Ba dòng in đậm là **các cỡ bàn game thật sự dùng**:

| Bàn | Số đốm | Số cách đặt | Số cách bị trùng bảng số |
|---|---|---|---|
| 4×4 | 2 | 120 | **0** |
| 5×5 | 2 | 300 | **0** |
| 5×5 | 3 | 2 300 | **0** |
| 6×6 | 2 | 630 | **0** |
| 6×6 | 3 | 7 140 | **0** |
| 7×7 | 3 | 18 424 | **0** |
| 7×7 | 4 | 211 876 | **0** |
| **6×6** | **4** | **58 905** | **0** |
| **6×6** | **5** | **376 992** | **0** |
| **7×7** | **5** | **1 906 884** | **0** |

**Không một cặp nào trùng.** Nghĩa là nếu người chơi chạm hết cả bàn thì luôn suy ra được đúng một
đáp án. Không bao giờ có hai đáp án cùng khớp. **Không bao giờ phải đoán mò.**

Đây đúng là chỗ người chơi dò mìn hay chê: trong dò mìn, cuối màn thường còn hai ô mà không cách nào
biết ô nào có mìn, phải nhắm mắt chọn. Game này không có tình huống đó, và **phải nói điều đó trên
trang store**.

### Sửa lại ngày 27/11/2026: bảng trên nói ít hơn mình tưởng

Bảng trên so số của **mọi ô, kể cả ô có đốm** (ô đó hiện 0). Nên hai cách đặt khác nhau thì luôn
khác bảng, chẳng cần thử. Bài kiểm tra số 1 trong `test/game_test.dart` vẫn chạy, nhưng nó chỉ khóa
lại điều hiển nhiên đó.

Câu hỏi đúng hơn: có cặp cách đặt A, B nào mà **mọi ô không phải đốm** của cả hai đều hiện cùng số
không? Đã thử hết bằng Python (`D:\WORK\AI\tools\tmp\amb.py`). **Có:**

| Bàn | Đốm | Cách đặt | Cách đặt có ít nhất một "bạn trùng" |
|---|---|---|---|
| 5×5 | 2 | 300 | 38% |
| 6×6 | 2 | 630 | 22% |
| 6×6 | 3 | 7 140 | 61% |
| 6×6 | 4 | 58 905 | 90% |

Dạng hay gặp: hai đốm sát nhau ở mép bàn, đốm thật nằm ở ô `A` hoặc ô `B` kề bên:

```
A B X . . .      X là đốm có trong cả hai cách đặt
```

Muốn biết đốm ở `A` hay `B` thì phải **chạm vào `A`** (hoặc `B`). Nhưng đây **không phải đoán mò kiểu
dò mìn**: chạm trúng đốm là tốt, không bị phạt. Chạm `A` thì hoặc ra 0 (tìm được), hoặc ra một số cho
biết đốm ở `B`. Hai khả năng đều cho đủ tin, chỉ tốn thêm tối đa một lượt. Máy giải đã tính cả lượt
đó vào số "máy cần", nên đề nào bộ sinh đề nhận thì đều giải được trong số lượt cho phép.

Vậy câu trên store nên là **"Không bao giờ phải đoán mò: mỗi đề có đúng một đáp án, và mọi lần chạm
đều cho thêm tin"**. Đừng viết "chỉ chạm ô an toàn cũng giải được", vì câu đó sai.

Lưu ý: tính chất này đã thử hết nên chắc chắn, nhưng chỉ chắc chắn **cho kiểu vua đi** và **cho các
cỡ bàn trong bảng**. Phải có bài kiểm tra tự động khóa lại tính chất này cho đúng các cỡ bàn mà game
dùng.

## 2b. Đủ hình để không trùng trong nhiều năm

Bản đồ đồng tro (xem `docs/GAME_DESIGN.md`) vẽ lại hình các đốm của từng ngày. Nên phải biết: chơi
một năm thì hình có bị lặp không?

Tôi đếm số **hình khác nhau**, trong đó hai hình chỉ khác nhau do quay hoặc lật thì coi là một:

| Bàn | Đốm | Số cách đặt | Số hình khác nhau (kể cả quay/lật là một) |
|---|---|---|---|
| 5×5 | 2 | 300 | 14 |
| 6×6 | 2 | 630 | 20 |
| 6×6 | 3 | 7 140 | **187** |
| 7×7 | 3 | 18 424 | 360 |
| 6×6 | 4 | 58 905 | **2 239** |
| 7×7 | 4 | 211 876 | 6 138 |
| 7×7 | 5 | 1 906 884 | 73 413 |

Đọc bảng này cho chế độ Đồng tro hôm nay (`GAME_DESIGN.md`):

- Thứ hai đến thứ năm dùng 6×6 ba đốm: **187 hình**, mà một năm chỉ có khoảng 208 ngày loại này. Hình
  sẽ bắt đầu lặp trong năm đầu. **Chấp nhận được**, vì vị trí cụ thể trên bàn vẫn khác (1 320 cách
  nếu không tính quay/lật), người chơi không nhận ra.
- Thứ sáu và thứ bảy dùng 6×6 bốn đốm: **2 239 hình**, đủ cho hơn 20 năm.
- Chủ nhật dùng 5×5 hai đốm: chỉ **14 hình**. Hình sẽ lặp sau khoảng ba tháng.

Điểm cuối là một vấn đề thật. Chủ nhật mà hình lặp lại thì người chơi lâu năm nhận ra ngay, và họ đoán
được đáp án bằng cách nhớ, không bằng cách suy luận. Hai cách chữa:

1. Chủ nhật đổi thành **6×6 hai đốm** (20 hình, vẫn ít) rồi vẫn cho 8 lượt. Dễ, nhưng chưa giải quyết hẳn.
2. Chủ nhật đổi thành **6×6 ba đốm nhưng cho nhiều lượt hơn** (ví dụ 16 lượt thay vì 12). Vẫn nhẹ vì
   thừa lượt, mà có 187 hình.

**Chọn cách 2.** Nó giữ được ý "chủ nhật nhẹ" mà không bị lặp hình. Phải sửa bảng ở
`docs/GAME_DESIGN.md` cho khớp khi làm tới đó.

## 3. Độ khó đo được: máy cần bao nhiêu lượt

Tôi viết một máy giải tự động, chơi theo cách này: ở mỗi bước, xét mọi ô chưa chạm, chọn ô nào **chia
tập khả năng còn lại thành các nhóm đều nhau nhất**. Đó là cách chơi chắc tay, không phải cách chơi
hoàn hảo, nên người chơi giỏi có thể làm tốt hơn.

Cho máy giải nhiều đề lấy ngẫu nhiên, đếm **tổng số lượt chạm** (gồm cả những lượt chạm trúng đốm):

| Bàn | Số đốm | Máy cần, trung bình | 95% số đề cần không quá |
|---|---|---|---|
| 5×5 | 2 | 6,0 | 8 |
| 6×6 | 2 | 6,0 | 8 |
| 6×6 | 3 | 9,8 | 13 |
| 7×7 | 3 | 9,6 | 12 |
| 6×6 | 4 | 12,4 | 15 |
| 7×7 | 4 | 13,3 | 16 |
| 6×6 | 5 | 15,3 | 18 |

### Đo lại bằng máy giải Dart, ngày 27/11/2026

Máy giải thật trong app (`lib/game/solver.dart`) giỏi hơn bản Python một chút: nó xét hết mọi khả
năng còn lại thay vì lấy mẫu, và khi hai ô chia đều như nhau thì chọn ô có nhiều khả năng là đốm hơn.
Chạy `dart run tool/measure.dart 200`, 200 đề mỗi cỡ:

| Bàn | Số đốm | Máy cần, trung bình | 95% số đề cần không quá |
|---|---|---|---|
| 5×5 | 2 | 5,8 | 8 |
| 6×6 | 2 | 6,0 | 8 |
| 6×6 | 3 | 8,7 | 11 |
| 7×7 | 3 | 9,2 | 12 |
| 6×6 | 4 | 11,3 | 15 |
| 7×7 | 4 | 12,0 | 15 |
| 6×6 | 5 | 14,2 | 18 |
| 7×7 | 5 | 14,7 | 19 |

Kết luận "cỡ bàn gần như không đổi độ khó" vẫn đúng.

**Đã sửa trong code ngày 27/11/2026.** `machineAverage` trong `lib/game/puzzle_gen.dart` lúc đầu còn
để số Python (6,0 / 9,8 / 12,8 / 15,5), trong khi máy giải Dart chỉ cần 5,84 / 8,81 / 11,30 / 14,87.
Hậu quả nếu để nguyên: số lượt cho người chơi tính từ con số cao hơn thực tế khoảng 11%, nên người
chơi luôn được dư, và **màn 26 trở đi không bao giờ khó như thiết kế**. Nay dùng đúng số đo của máy
giải thật.

Mỗi số đốm trong game chỉ đi với **một** cỡ bàn (2 đốm ở 5×5; 3 và 4 đốm ở 6×6; 5 đốm ở 7×7), nên
`B(K)` lấy đúng số của cặp đó, không lấy trung bình nhiều cỡ bàn.

### Phát hiện quan trọng: cỡ bàn gần như không đổi độ khó

Nhìn cột "máy cần": bàn 6×6 và 7×7 cùng 3 đốm đều khoảng 9,7 lượt. Cùng 4 đốm thì 12,4 và 13,3.
Chênh rất ít.

Lý do: số hiện ra là **khoảng cách**, nên một lần chạm cho tin về **cả bàn**, không chỉ về 8 ô kề
bên như dò mìn. Bàn to thêm thì mỗi lần chạm cũng loại được nhiều hơn.

Hệ quả cho việc làm game: **làm bàn to hơn không làm game khó hơn, chỉ làm nó rối mắt và khó chạm
hơn trên điện thoại.** Độ khó phải tăng bằng cách **thêm đốm**, không bằng cách nới bàn.

Số máy cần, gom theo số đốm, gọi là `B(K)`. **Đây là số đang dùng trong code**
(`machineAverage` ở `lib/game/puzzle_gen.dart`), đo bằng máy giải Dart:

```
B(2) = 5,84     B(3) = 8,81     B(4) = 11,30    B(5) = 14,87
```

Số cũ (6,0 / 9,8 / 12,8 / 15,5) là của bản mô phỏng Python, **đừng dùng lại**.

## 4. Công thức số lượt cho người chơi

```
so_luot(n) = tran( B(K(n)) * noi_long(n) )          // tran = lam tron len

noi_long(n) = max( 1,00 ; 1,45 * 0,985^(n-1) )
```

`n` là số thứ tự màn trong chế độ không giới hạn.

Ý nghĩa: màn đầu người chơi được **nhiều hơn máy cần 45%**, nên thoải mái. Mỗi màn bớt đi 1,5%. Đến
màn **26** thì hết nới lỏng, người chơi chỉ còn đúng số lượt máy cần. Từ đó trở đi phải chơi gần như
hoàn hảo.

Bàn và số đốm theo màn:

| Màn | Bàn | Số đốm |
|---|---|---|
| 1 – 3 | 5×5 | 2 |
| 4 – 9 | 6×6 | 3 |
| 10 – 19 | 6×6 | 4 |
| 20 trở lên | 7×7 | 5 |

Bảng tra, tính sẵn:

| Màn | Bàn | Đốm | Nới lỏng | Số lượt | Máy cần |
|---|---|---|---|---|---|
| 1 – 3 | 5×5 | 2 | 1,450 – 1,407 | 9 | 5,84 |
| 4 – 5 | 6×6 | 3 | 1,386 – 1,365 | 13 | 8,81 |
| 6 – 9 | 6×6 | 3 | 1,345 – 1,285 | 12 | 8,81 |
| 10 – 11 | 6×6 | 4 | 1,266 – 1,247 | 15 | 11,30 |
| 12 – 16 | 6×6 | 4 | 1,228 – 1,156 | 14 | 11,30 |
| 17 – 19 | 6×6 | 4 | 1,139 – 1,105 | 13 | 11,30 |
| 20 | 7×7 | 5 | 1,088 | 17 | 14,87 |
| 21 – 25 | 7×7 | 5 | 1,072 – 1,009 | 16 | 14,87 |
| 26 trở lên | 7×7 | 5 | 1,000 | 15 | 14,87 |

Bảng này **lấy từ code đang chạy**, không phải tính tay. Lấy lại bất cứ lúc nào bằng `levelSpec(n)`
trong `lib/game/puzzle_gen.dart`, và bài kiểm tra `level table` trong `test/game_test.dart` khóa lại
20 ô của bảng. Sửa `machineAverage` là bảng này đổi theo, và bài kiểm tra đó sẽ đỏ: đó là chủ ý.

Để ý ba chỗ **số lượt tăng lên** (màn 4, màn 10, màn 20). Đó là lúc thêm đốm. Người chơi được thêm
lượt nhưng việc phải làm nặng hơn nhiều. Chỗ đó phải có một nhịp nghỉ trong game: hiện chữ
**"Đồng tro rộng hơn"** rồi mới vào màn.

## 5. Luật sinh đề: phải kiểm tra trước khi đưa cho người chơi

Mọi đề đều có đúng một đáp án (mục 2), nhưng **không phải đề nào cũng giải xong trong số lượt cho
phép**. Nên bộ sinh đề phải tự kiểm:

```
sinh_de(n):
    lap toi da 200 lan:
        dat K dom vao cac o ngau nhien (dung Prng, khong dung Random cua Dart)
        cho may giai thu de do
        neu may_can <= so_luot(n) - 1:
            nhan de nay
    neu het 200 lan van khong duoc:
        giam so dom di 1, lam lai
```

Vì sao trừ 1 ở chỗ `so_luot(n) - 1`: để người chơi còn dư ít nhất một lượt so với máy. Không có chỗ
dư đó thì màn nào cũng phải chơi hoàn hảo, kể cả màn 1.

**Máy giải phải chạy ngay trong app, bằng Dart.** Không tính trước rồi nhét vào file, vì chế độ không
giới hạn sinh đề vô hạn. Máy giải bàn 7×7 với 5 đốm phải xét 1 906 884 khả năng, nên phải viết cho
chạy nhanh:

- Lưu tập khả năng bằng chỉ số số nguyên, không bằng đối tượng.
- Tính sẵn bảng khoảng cách `N×N` lần `N×N` một lần rồi dùng lại.
- Khi chọn ô để thử, **không cần xét hết mọi ô**: lấy ngẫu nhiên 12 ô rồi chọn ô tốt nhất trong 12 ô
  đó cũng gần bằng chọn tốt nhất toàn bàn, mà nhanh hơn nhiều.
- Nếu vẫn chậm, **chỉ xét một mẫu 20 000 khả năng** thay vì cả triệu. Mục đích là ước lượng độ khó,
  không cần chính xác tuyệt đối.

Phải đo thời gian sinh đề trên điện thoại thật. **Không được quá 300 phần nghìn giây**, vì người chơi
bấm "màn tiếp" là phải có đề ngay.

## 6. Cách tạo cảm giác bứt rứt, mà vẫn trung thực

Đây là chỗ game này mạnh hơn hai game trước, vì **máy giải biết được người chơi đã có đủ tin hay
chưa**.

Khi người chơi hết lượt mà còn đốm chưa tìm, tính xem: với đúng những gì người chơi đã biết, tập khả
năng còn lại có bao nhiêu phần tử?

| Tình huống | Hiện lên |
|---|---|
| Chỉ còn 1 khả năng | **"Đốm cuối đã có thể suy ra được."** rồi chỉ vào ô đó |
| Còn 2 đến 4 khả năng | "Còn 3 chỗ có thể. Thêm một lượt nữa là ra." |
| Còn nhiều hơn 4 | "Chưa đủ tin. Lần sau thử chạm vào giữa bàn trước." |

Dòng đầu là dòng mạnh nhất. Nó nói với người chơi: **bạn không bị xử oan, bạn đã có đủ dữ kiện mà
không nhìn ra.** Cái bứt rứt đó làm người ta bấm chơi lại ngay, và nó **trung thực hoàn toàn**.

So với Rót Đầy hiện `Muộn 31 ms` thì đây là cùng một ý, nhưng mạnh hơn, vì lỗi về suy luận thì sửa
được còn lỗi về tay thì không.

**Không được làm những việc sau:**

- Không âm thầm nới số lượt khi thấy người chơi sắp thua.
- Không âm thầm đổi vị trí đốm giữa màn.
- Không cho đề dễ hơn sau khi thua mấy lần liền.

Lý do: cái làm người chơi quay lại là **tin rằng mình thắng được nếu nghĩ kỹ hơn**. Lừa họ một lần là
mất cái đó. Và trong game suy luận, người chơi giỏi **phát hiện ra được** là bị lừa, vì họ kiểm tra
lại được bằng logic.

## 7. Hiệu ứng khi chạm, và vì sao nó không được nhanh quá

Vì game không có đồng hồ, cái giữ nhịp là hiệu ứng khi chạm. Đề xuất:

| Việc | Thời gian |
|---|---|
| Tro bay lên, số hiện ra | 180 ms |
| Vòng vuông sáng mờ, hiện vùng cách `d` bước | 260 ms, rồi tắt dần trong 400 ms |
| Chạm trúng đốm: lửa bùng, rung một nhịp | 450 ms |
| Tìm đủ đốm: cả bàn ấm lên | 900 ms |
| Vào màn mới sau khi thắng | tổng không quá 1 500 ms |
| Chơi lại sau khi thua | **dưới 400 ms** |

Cái vòng vuông sáng mờ ở dòng 2 là thứ **phải có**. Nó làm việc suy luận hiện ra thành hình, nên người
mới chơi hiểu luật mà không cần đọc. Nhưng chỉ hiện của **lần chạm vừa rồi**, không hiện của mọi lần
đã chạm, không thì bàn rối không nhìn được.

Nên có nút **"xem lại"** giữ ngón tay vào một số cũ thì hiện lại vòng của số đó. Đây là trợ giúp về
mắt, không phải trợ giúp về đáp án, nên không làm game dễ đi.

## 8. Cách chạy lại các con số ở trên

Mã mô phỏng tôi dùng không lưu lại thành file (chạy trực tiếp). Phải viết lại bằng Dart trong
`test/solver_test.dart`. Nhưng muốn kiểm nhanh bằng Python thì đây là cốt lõi:

```python
import itertools, numpy as np

N, K = 6, 3
cells = [(r, c) for r in range(N) for c in range(N)]
n = len(cells)
D = np.zeros((n, n), dtype=np.int8)
for i, (r1, c1) in enumerate(cells):
    for j, (r2, c2) in enumerate(cells):
        D[i, j] = max(abs(r1 - r2), abs(c1 - c2))      # khoang cach vua di

cfgs = np.array(list(itertools.combinations(range(n), K)), dtype=np.int32)

# kiem tra khong co de nao trung bang so
seen = set()
for cfg in cfgs:
    seen.add(D[:, cfg].min(axis=1).tobytes())
print('so de:', len(cfgs), ' so bang so khac nhau:', len(seen))   # hai so phai bang nhau
```

Python có sẵn ở `C:\Users\phenv\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe`,
kèm numpy.

## 9. Các số cần sửa sau khi chơi thử

| Nếu thấy | Sửa |
|---|---|
| Màn 1 đến 3 nhàm, xong quá nhanh | bỏ mức 2 đốm, bắt đầu luôn từ 3 đốm |
| Màn 10 trở đi khó đột ngột | giảm `0,985` xuống `0,99` cho hẹp chậm hơn |
| Người chơi không bao giờ tới màn 20 | nới mức sàn từ `1,00` lên `1,08` |
| Người chơi chơi mãi không thua | hạ mức sàn xuống `0,95` |
| Bàn 7×7 khó chạm trên điện thoại nhỏ | giữ 6×6, thêm đốm lên 6 thay vì nới bàn |
| Màn mới lâu hiện ra | giảm số khả năng lấy mẫu trong máy giải |

**Mọi con số trong file này chưa ai chơi thử.** Chúng đúng về mặt toán, nhưng "đúng" không có nghĩa
là "chơi hay". Phải chơi rồi sửa, và sửa xong phải ghi lại vào file này.
