# Nhắc hạn của Subdock: cơ chế, giải pháp, và những chỗ còn hở

Tài liệu này giải thích Subdock nhắc bạn bằng cách nào, giải pháp vừa làm để bịt lỗ hổng
lớn nhất, và **những trường hợp nó vẫn không nhắc được**. Viết để bạn đọc và tự quyết xem
còn chỗ nào chưa yên tâm.

Đây không phải tài liệu kỹ thuật cho người sửa code. Chỗ nào có con số thì con số đó đã
được đo trên điện thoại thật, không phải chép lại từ tài liệu của ai.

Thứ tự đọc: thuật ngữ, cơ chế hiện tại, giải pháp, giới hạn của giải pháp, rủi ro còn để
ngỏ, rồi bảng tổng kết đã làm gì và chưa làm gì.

## 1. Thuật ngữ

Năm từ dùng suốt tài liệu, định nghĩa một lần ở đây:

| Từ | Nghĩa trong tài liệu này |
|---|---|
| **cái hẹn** | Một lời dặn kiểu "ngày 01/02 lúc 08:30 hãy hiện thông báo này". App giao nó cho điện thoại giữ. |
| **hàng chờ** | Chỗ điện thoại cất các cái hẹn cho tới ngày giờ đã dặn. |
| **suất** | Một chỗ trong hàng chờ. Điện thoại chỉ nhận số lượng có hạn. |
| **nấc nhắc** | Một lần nhắc trước hạn, ví dụ "báo trước 3 ngày". Một mục có thể có nhiều nấc. |
| **thang nhắc** | Các nấc của một mục. Nhiều nhất hai nấc, mặc định một nấc báo trước 3 ngày. |

## 2. Cơ chế hiện tại

### 2.1. Subdock không tự canh giờ

Đây là điều nền tảng, và mọi thứ còn lại là hệ quả của nó.

Subdock không chạy ngầm và không tự đếm ngày. Khi bạn thêm một mục, app tính ra ngày giờ
cần nhắc rồi **giao cái hẹn cho điện thoại giữ**, sau đó app tắt hẳn. Tới ngày, điện thoại
lấy cái hẹn ra và hiện thông báo, kể cả khi app không được mở lần nào.

Điện thoại không cho app chạy ngầm liên tục, nên đây là cách duy nhất. Và nó có nghĩa là:
**mọi giới hạn của app đều là giới hạn của cái hàng chờ đó.** Điện thoại nhận bao nhiêu cái
hẹn, giữ chúng trong bao lâu, và bỏ cái nào khi quá tải, đều do điện thoại quyết.

### 2.2. Thang nhắc, và những cái hẹn app tính ra

**Thang nhắc là một hoặc hai nấc, chọn trong `1, 3, 7, 14, 30` ngày trước hạn.** Mục mới
bắt đầu ở một nấc 3 ngày. Đổi được ở ba chỗ, và cả ba nay đưa ra đúng một danh sách: ô
`Nhắc tôi` trên form thêm mục, hàng `Nhắc hạn` trong Cài đặt cho mục thêm về sau, và màn
Nhắc hạn của từng mục, nơi duy nhất nói ra ngày cụ thể mỗi nấc rơi vào.

Với mỗi mục còn đang theo dõi và chưa bị tắt nhắc, app sinh ra ba loại cái hẹn:

| Loại | Sinh ra khi nào | Bao nhiêu cái |
|---|---|---|
| **Nấc trước hạn** | Theo thang bạn đặt, mặc định báo trước 3 ngày | Nhiều nhất hai |
| **Nhắc kiểm lại ngày** | Nhóm nào bật, ví dụ mỗi 60 ngày kiểm lại hạn SIM | Một cái |
| **Hoãn** | Bạn tự bấm "nhắc lại sau 3 ngày" | Một cái |

Nghĩa là **một mục chiếm nhiều nhất hai suất trong hoàn cảnh thường**, và đó là con số cả
phần còn lại của tài liệu này dựa vào.

Hai luật đi kèm, đều đáng biết:

**Cái hẹn đã qua giờ trong hôm nay thì bỏ.** Lúc 18:40, một mục hẹn 08:30 đã hết chuyện để
nói trong ngày, còn mục hẹn 21:00 thì chưa. So theo từng mục, vì giờ gửi là của từng mục.

**Nấc trước hạn qua rồi thì mất hẳn, không dời sang mai.** Một nấc gọi tên một ngày cụ thể
so với hạn; dời nó sang mai là nói "còn 3 ngày" vào ngày còn hai ngày.

### 2.3. App không nhắc lại sau khi đã quá hạn

Trước đây có. Một mục quá hạn nhận thêm một lời nhắc mỗi ngày cho tới khi bạn ghi nhận đã
xong. Đã bỏ hẳn, và có hai lý do.

**Lý do thứ nhất là nguyên tắc.** Thứ đáng gửi là lời nhắc lúc tai nạn chưa xảy ra. Quá hạn
rồi thì hậu quả tự tới: dịch vụ bị cắt, hoặc nhà cung cấp tự gửi thông báo. Một dòng chữ
nữa của app ở đó lặp lại tin bạn sắp nhận được từ nơi khác.

**Lý do thứ hai là cái giá.** Nhắc lại sau hạn là loại cái hẹn duy nhất **không đếm được**:
một cái mỗi ngày, mãi mãi, chừng nào việc chưa xong. Để trị nó, app phải mang ba luật chia
phần chỉ tồn tại vì nó. Cả ba đã bỏ cùng nó.

Số đo trước khi bỏ: một danh sách 11 mục, trong đó có **một** mục quá hạn nhắc hằng ngày,
tiêu hết 50 suất và rớt 21 cái hẹn của các mục khác.

### 2.4. Ngân sách 50 suất, và cách chia

Điện thoại chỉ nhận có hạn, nên app đặt cho mình một ngân sách **50 cái hẹn cho toàn bộ
danh sách**. Con số 50 ở đâu ra thì mục 5.1 nói.

Vì mỗi mục chiếm nhiều nhất hai suất, phép tính đọc ra được: **50 dịch vụ nếu mỗi mục một
nấc, 25 dịch vụ nếu mỗi mục hai nấc.** Đó là toàn bộ lý do thang nhắc bị chặn ở hai: mỗi
nấc thêm vào mua sự chắc chắn cho một mục bằng một nửa số mục app kham được.

Cách chia là **theo vòng**: vòng đầu lấy cái hẹn gần nhất của **từng** mục, vòng hai lấy
cái thứ hai của từng mục. Mọi mục được nói một lần trước khi mục nào được nói lần thứ hai.

Trước đây app xếp tất cả theo ngày rồi cắt. Nghe hợp lý, nhưng nó cho ra kết quả tệ: một
mục quá hạn nhắc hằng ngày sinh ra sáu mươi cái ngày gần nhất, chiếm sạch suất, và **mọi
mục khác im hoàn toàn** mà không màn nào nói ra. Loại cái hẹn đó không còn, nhưng luật chia
theo vòng thì giữ, vì nó là thứ làm con số 25 ở trên đúng.

### 2.5. App tính lại khi nào

Ba thời điểm: khi có dòng nào trong dữ liệu đổi, khi bạn mở lại app, và khi app khởi động.

Không có thời điểm thứ tư. **Không có hẹn giờ qua nửa đêm**: mở app để im từ hôm trước sang
hôm sau thì bản tính vẫn cũ cho tới lần mở kế tiếp.

## 3. Bốn chỗ có thể đứt

Một lời nhắc tới được tay bạn phải đi qua bốn bước. Đứt ở bước nào cũng là im lặng.

1. **App tính đúng ngày cần nhắc.** Phần này nằm trong code của app và có bộ test khoá lại.
2. **Điện thoại nhận giữ cái hẹn.** Đây là chỗ có giới hạn số lượng.
3. **Điện thoại giữ nó cho tới ngày.** Khởi động lại máy, gỡ app, dọn dẹp bộ nhớ đều động
   tới bước này.
4. **Điện thoại hiện thông báo và bạn nhìn thấy.** Quyền thông báo, chế độ Không làm phiền,
   trình tiết kiệm pin nằm ở đây.

App chỉ nắm chắc bước 1. Ba bước còn lại thuộc về điện thoại, và việc của app là **biết
mình đang bị chặn ở đâu và nói ra**.

## 4. Giải pháp: hẹn lặp

### 4.1. Chuyện đã hỏng

Đây là phần đáng đọc kỹ nhất, vì nó ảnh hưởng tới **mọi người dùng**, không riêng ai.

Trước đây mỗi cái hẹn chỉ dùng **một lần**: bắn xong là biến mất khỏi hàng chờ. Và app chỉ
tính cho **kỳ đến hạn gần nhất**, không tính cho các kỳ sau.

Ghép hai điều đó lại: ai không mở app trong khoảng một chu kỳ sẽ mất hết nhắc hạn. Với gói
hàng tháng thì khoảng một tháng.

Điều dễ hiểu nhầm nhất: **chuyện này không liên quan tới ngân sách 50 hay trần 64.** Người
có ba dịch vụ cũng tịt sau một tháng y hệt người có ba mươi ba. Cái trần là một vấn đề
khác, nhỏ hơn.

### 4.2. Cách sửa

Điện thoại nhận một kiểu hẹn khác: **hẹn lặp**. Thay vì "ngày 17/09 lúc 08:30", app dặn
"ngày 17 hàng tháng lúc 08:30". Cái hẹn đó tốn đúng **một suất** và bắn mãi mãi, không cần
app chạy lại lần nào.

Điều này quan trọng và dễ bỏ qua: **trần của điện thoại đếm số cái hẹn, không đếm số lần
bắn.** Một cái hẹn lặp chiếm một suất rồi bắn hàng trăm lần. Chính kỹ sư của Apple xác nhận
điều đó trên diễn đàn của họ.

Chỉ **nấc trước hạn** được lặp. Ba loại kia thì không, và đều có lý do riêng: nhắc lại sau
hạn phải nói khác nhau mỗi lần và phải dừng ngay khi việc xong; hoãn bản chất là một lần;
nhắc kiểm lại ngày chạy theo chu kỳ riêng không khớp kiểu lặp nào của điện thoại.

## 5. Giới hạn của giải pháp

### 5.1. Trần của điện thoại, đã đo trên máy

Những con số này thường được chép qua chép lại trên internet mà không ai kiểm. Nên đã đo
lại bằng một bài test chạy trên thiết bị thật, ở `integration_test/notification_ceiling_test.dart`.

| Máy | Nhận giữ tối đa | Quá thì sao |
|---|---|---|
| iPhone, iOS 26.5 | **64 cái hẹn** | Giữ 64 cái **được đưa vào sau cùng**, vứt phần đưa vào trước |
| Pixel 4 XL, Android 13 | **500 cái hẹn** | **Báo lỗi** thay vì bỏ bớt |

Bốn điều rút ra, cả bốn đều đã đo chứ không suy đoán:

**iPhone giữ đúng 64.** Đưa 65 thì nó giữ 64. Đưa 128 cũng chỉ giữ 64. Subdock chỉ đưa vào
50, chừa lại 14 suất, nên không bao giờ chạm trần. Mười bốn suất đó là biên an toàn cho một
con số mới đo trên một máy và một phiên bản hệ điều hành.

**iPhone vứt cái đưa vào trước, không vứt cái xa nhất.** Đây là chỗ trước đây tài liệu của
chính dự án ghi ngược. Hậu quả: app đưa cái quan trọng nhất vào đầu tiên, nên nếu có ngày
nào vượt trần thì đúng những cái đó bị vứt. Đã sửa bằng cách đưa vào theo thứ tự ngược lại.

**Android báo lỗi chứ không bỏ bớt.** Cái thứ 501 làm hệ thống ném ra một lỗi, và một lỗi
như vậy làm hỏng cả lượt đặt lịch. Nghĩa là vượt trần trên Android thì người dùng mất
**sạch** nhắc hạn chứ không mất bớt vài cái. Đây cũng là máy Google chứ không phải Samsung,
nên đó là giới hạn chung của Android chứ không phải đặc thù một hãng. Vì Android nguy hiểm
hơn nên app áp chung ngân sách 50 chặt hơn cho cả hai nền tảng.

**Chưa cấp quyền thông báo thì iPhone không giữ cái nào.** Đưa 40 cái, hỏi lại thì nó nói
đang giữ 0. Quyền không chỉ chặn ở khâu hiện thông báo lên màn hình, nó chặn ngay từ khâu
nhận. Vì vậy Subdock kiểm quyền trước rồi mới đặt lịch, và chưa có quyền thì nó không đặt
gì cả, cũng không tự nhận là đã đặt xong.

### 5.2. Không phải mục nào cũng lặp được

Đây là chỗ tôi suýt viết sai, và nó đáng để bạn kiểm lại.

Điện thoại lặp theo **một ngày cố định trong tháng**. Mà app không đặt lịch vào ngày đến
hạn, nó đặt vào **ngày đến hạn trừ đi số ngày báo trước**. Hai thứ đó không đứng yên như
nhau.

Ví dụ thật: Netflix đến hạn mùng 5, báo trước 7 ngày.

| Kỳ | Đến hạn | Ngày nhắc |
|---|---|---|
| Tháng 1 | 05/01 | 29/12 |
| Tháng 2 | 05/02 | 29/01 |
| Tháng 3 | 05/03 | **26/02** |
| Tháng 4 | 05/04 | 29/03 |

Ngày đến hạn đứng yên ở mùng 5. Ngày nhắc nhảy giữa 26 và 29 vì tháng Hai ngắn. Không có
ngày cố định nào để lặp, nên mục này **không lặp được**, dù nó là gói hàng tháng chính hiệu.

Ngược lại, đến hạn ngày 20 báo trước 3 ngày thì ngày nhắc luôn là 17. Lặp được.

App không tự suy ra bằng công thức. Nó **tính thử 14 kỳ tới** rồi xem các ngày có trùng
nhau không. Trùng thì lặp, không trùng thì thôi. Mười bốn kỳ đủ đi qua một tháng Hai và một
năm nhuận, nên nếu có chỗ lệch thì nó lộ ra.

### 5.3. Cái gì còn tịt sau một chu kỳ

Danh sách những mục **vẫn** mất nhắc hạn nếu bạn không mở app:

| Loại mục | Vì sao không lặp được |
|---|---|
| Gói hàng tháng có ngày nhắc rơi sang tháng trước | Ngày nhắc trôi, xem ví dụ Netflix ở trên |
| Gói hàng quý, nửa năm | Điện thoại không có kiểu lặp nào khớp |
| Chu kỳ tự gõ, ví dụ mỗi 10 ngày | Như trên |
| Trả góp có số kỳ hữu hạn | Lặp mãi thì nó đòi tiền cả sau khi trả xong kỳ cuối |
| Gói đã huỷ mà còn hạn dùng | Kỳ đã trả tiền kết thúc vào một ngày, chỉ app mở lên mới đóng được |
| Nhắc kiểm lại ngày, mỗi 60 ngày | 60 ngày không khớp kiểu lặp nào |
| Hoãn nhắc lại sau 3 ngày | Bản chất là một lần |

Ước lượng che phủ: với thang mặc định báo trước 3 ngày, khoảng **81%** ngày đến hạn lặp
được. Báo trước 1 ngày thì **87%**. Báo trước 7 ngày còn **68%**. Báo trước 30 ngày trên
gói hàng tháng thì **không ngày nào**.

**Nấc càng gần hạn thì càng lặp được**, và đó là một trong ba lý do mặc định là 3 ngày chứ
không phải 7 hay 30. Nếu bạn đang chọn nấc cho một gói hàng tháng thì đây là bảng nên nhìn.

### 5.4. Vậy mục nào của bạn chắc chắn được nhắc

Bảng này là phần đáng dùng nhất khi bạn tự soát danh sách của mình.

| Loại mục | Không mở app một tháng | Không mở app một năm |
|---|---|---|
| Hộ chiếu, bằng lái, giấy tờ hạn nhiều năm | **Vẫn nhắc** | **Vẫn nhắc** |
| Gói hàng năm | **Vẫn nhắc** | **Vẫn nhắc** nếu ngày nhắc cố định |
| Gói hàng tháng, ngày nhắc cố định | **Vẫn nhắc** | **Vẫn nhắc** |
| Gói hàng tháng, ngày nhắc trôi | **Tịt** | Tịt |
| Gói hàng quý, nửa năm | Vẫn nhắc kỳ gần nhất | **Tịt** |
| SIM trả trước | Theo đúng hai dòng gói hàng tháng ở trên | Như bên trái |

Mục hạn dài lại là mục an toàn nhất, và đó là điều ngược với trực giác. Lý do: hộ chiếu còn
500 ngày có một cái hẹn đặt sẵn cho ngày thứ 497, nằm im trong hàng chờ suốt thời gian đó,
không cần app mở lần nào. Còn Netflix hàng tháng thì phụ thuộc vào việc nó có lặp được
không.

## 6. Rủi ro còn để ngỏ

### 6.1. Rủi ro mới vừa nhận vào: nhắc thừa

Hẹn lặp không miễn phí. Trước đây không cái hẹn nào bắn hai lần, nên app **không bao giờ
nhắc thừa**. Giờ thì nhắc thừa được.

Bạn ghi nhận đã trả sớm, đổi ngày, hay huỷ gói, mà không mở app lại, thì cái nhắc vẫn tới
theo ngày cũ. Nó chỉ được sửa ở lần mở app kế tiếp.

Đó là đổi **im lặng** lấy **sai lệch**. Tôi cho là đáng, vì im lặng làm bạn mất một thứ
không lấy lại được, còn nhắc thừa chỉ tốn một cú vuốt. Nhưng đây là một cuộc đổi chác, và
bạn nên biết mình đang đổi cái gì.

### 6.2. Bạn không nhìn ra được mục nào đang im

Đây là chỗ tôi cho là đáng lo nhất trong toàn bộ tài liệu.

Hai mục nằm cạnh nhau trong danh sách, một cái nhắc mãi mãi, một cái tịt sau một tháng, và
**trên màn hình chúng giống hệt nhau**. Hiện app chỉ nói "mục này không được đặt lịch" ở
trong màn chi tiết của đúng mục đó. Người có sáu mươi mục không có cách nào biết mười mục
đang im.

### 6.3. Những chỗ ngoài tầm với của app

Ba trường hợp app không làm gì được, kể cả khi mọi thứ bên trên đều đúng.

**Android tự tắt app.** Trình quản lý pin của Xiaomi, Oppo, Vivo, Huawei có thể ép dừng
những app ít dùng. App bị ép dừng thì mọi cái hẹn của nó bị huỷ, và chúng không quay lại
cho tới khi người dùng tự mở app. Một app nhắc hạn mở vài lần một năm đúng là loại app dễ
bị nhắm nhất. App không phát hiện được chuyện này từ bên trong.

**iPhone dọn app ít dùng.** Nếu bạn bật *Offload Unused Apps* trong Cài đặt, iPhone có thể
gỡ phần thân app khi máy sắp hết dung lượng, giữ lại dữ liệu. App bị gỡ thì các cái hẹn mất
theo. Apple **không công bố** sau bao lâu thì một app bị coi là ít dùng; điều kiện họ nêu
là sắp hết dung lượng, không phải một khoảng thời gian. Con số "12 ngày" lan truyền trên
internet không có nguồn nào của Apple. Câu hỏi này đã được hỏi trên diễn đàn Apple
Developer từ 2018 và tới nay chưa ai của Apple trả lời.

**Người dùng tắt quyền thông báo về sau.** App phát hiện được và nói ra, nhưng không sửa hộ
được.

### 6.4. Câu hỏi chưa có lời đáp

**Ghi sang lịch thì lịch nào?** Lịch tạo trên máy chết theo máy, tức là không chống được
mất điện thoại, mà đó là một nửa lý do làm tính năng này. Lịch gắn với tài khoản iCloud hay
Google thì sống sót, nhưng app phải hỏi thêm một câu và người dùng phải có tài khoản.

**Tiêu đề sự kiện có cần chế độ kín đáo không?** Sự kiện lịch hiện trên màn khoá và có thể
chia sẻ cho người khác. Dòng "Hộ chiếu hết hạn 12/03" nói ra một thứ không phải ai cũng
muốn nói.

**Có nâng ngân sách từ 50 lên gần 64 không?** Trần 64 giờ là số đo chứ không phải số trích,
nên nâng được. Nhưng 64 mới đo trên một máy và một phiên bản, và Android thì vượt trần là
mất sạch. Chưa nâng.

**Máy chủ đẩy thông báo và gửi email** vẫn để ngỏ, không loại bỏ. Ưu điểm riêng của nó:
muốn dùng máy chủ thì phải có danh tính người dùng, thường là email, nên nó gửi được cả khi
app đã bị gỡ khỏi máy. Cái giá là Subdock phải có tài khoản và máy chủ, tức là bỏ đúng lời
hứa đầu tiên của app. Lý do đầy đủ ghi ở `docs/product-spec.md` mục 7.6.

## 7. Bảng tổng kết: đã xử lý và chưa xử lý

| Vấn đề | Tình trạng | Ở đâu |
|---|---|---|
| Không biết trần thật là bao nhiêu, chỉ chép lại | **Đã đo** trên iPhone và Pixel | Mục 5.1 |
| iPhone vứt nhầm cái quan trọng nhất khi quá tải | **Đã sửa**, đưa vào theo thứ tự ngược | Mục 5.1 |
| Vượt trần trên Android làm mất sạch nhắc hạn | **Đã chặn** bằng ngân sách 50 chung cho hai nền tảng | Mục 2.3 |
| Chưa cấp quyền mà app vẫn tưởng đã đặt lịch | **Đã sửa**, kiểm quyền trước khi đặt | Mục 5.1 |
| Một mục quá hạn ăn sạch suất của cả danh sách | **Đã sửa**, bỏ nhắc lại sau hạn, chia theo vòng | Mục 2.3, 2.4 |
| Mục hạn xa không có nhắc hạn nào, màn hình lại nói thang đã chạy hết | **Đã sửa**, bỏ trần 60 ngày cho nấc trước hạn | Mục 2.2 |
| Không trả lời được "bao nhiêu dịch vụ thì đầy" | **Đã sửa**, mỗi mục nhiều nhất hai suất, nên 25 tới 50 dịch vụ | Mục 2.4 |
| Ba màn hình đưa ra ba danh sách nấc khác nhau | **Đã sửa**, một danh sách `1, 3, 7, 14, 30` | Mục 2.2 |
| Nấc mặc định đặt trong Cài đặt không được đọc ở đâu cả | **Đã sửa**, mục mới nhận đúng nấc đó | Mục 2.2 |
| Không mở app một chu kỳ là mất hết nhắc hạn | **Đã sửa một phần**, khoảng 81% ở thang mặc định | Mục 4, 5.2, 5.3 |
| Gói hàng quý, nửa năm, chu kỳ tự gõ vẫn tịt | **Chưa**, cần lịch hệ thống | Mục 5.3 |
| Nhắc thừa sau khi đổi ngày mà chưa mở lại app | **Chưa**, là đánh đổi đã chấp nhận | Mục 6.1 |
| Không có chỗ nào nói cả danh sách đang có mấy mục im | **Chưa làm**, việc tiếp theo | Mục 6.2 |
| Ghi sang lịch của bạn | **Chưa làm**, đã có bản mô tả giao diện | `docs/design-brief-calendar.md` |
| App bị ép dừng, bị dọn, bị tắt quyền | **Không sửa được từ trong app** | Mục 6.3 |

Hai việc chưa làm, theo thứ tự ưu tiên:

**Một, một chỗ nói ra tình trạng ở cấp toàn app.** Nói cả việc mục nào đang lặp mục nào
không. Đây là việc gấp hơn sau khi có hẹn lặp, đúng vì lý do ở mục 6.2.

**Hai, ghi sang lịch của bạn.** Đây là thứ duy nhất bịt được hết những lỗ còn lại. Lịch
không có trần số lượng, nhận mọi ngày cụ thể mà app tính ra, đồng bộ theo tài khoản nên
sang máy mới vẫn còn, và quan trọng nhất: **sự kiện trong lịch không thuộc về Subdock**,
nên app bị gỡ, bị dọn, hay bị ép dừng thì chúng vẫn còn.

## 8. Cách tự kiểm

**Nút Gửi thử một nhắc hạn**, ở màn Nhắc hạn. Nó đi qua đúng đường mà một nhắc hạn thật đi,
chứ không phải hiện một thông báo ngay lập tức. Nó chứng minh được cả bốn bước ở mục 3 đều
thông, và nó báo lại kèm tên múi giờ, vì múi giờ sai từng làm nhắc 08:30 tới lúc 15:30.

**Bài đo trần**, nếu bạn muốn kiểm lại các con số ở mục 5.1 trên một máy khác:

```bash
flutter test integration_test/notification_ceiling_test.dart -d <android-device-id>

flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/notification_ceiling_test.dart \
  -d <ios-device-id>
```

Bài này không bắn thông báo nào vào máy: mọi thứ nó đặt đều cho ngày cách đây một tháng trở
lên, và nó xoá sạch lúc kết thúc. Nhưng vì xoá sạch nên **các nhắc hạn thật trên máy cũng
bị xoá theo**. Mở Subdock lên một lần là chúng được đặt lại.
