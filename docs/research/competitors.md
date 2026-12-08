# Đối thủ trên App Store và Google Play

Tài liệu này trả lời câu hỏi: ngoài kia đã có những app nào làm việc giống Subdock, chúng
tự giới thiệu mình thế nào, đặt tên và vẽ icon ra sao, và còn chỗ trống nào chưa ai chiếm.
Nó sinh ra vì hai quyết định đang chờ: đặt tên chính thức cho app, và vẽ logo. Cả hai đều
cần biết thị trường đang dùng những tên và hình gì để tránh lẫn vào đám đông.

Đọc xong, người đọc biết được bốn nhóm app đang cạnh tranh, những app gần định vị của
Subdock nhất, những biểu tượng và tiền tố tên đã quá đông, và khoảng trống app có thể nói
là của riêng mình.

Cách làm: bốn lượt tra song song trên App Store (chủ yếu storefront Mỹ, thêm storefront Việt
Nam) và Google Play, mỗi lượt một nhóm app, kiểm cùng ngày **07/12/2026**. Điểm và số lượt
đánh giá lấy từ iTunes Lookup API và trang Google Play, không lấy từ bài review bên thứ ba.
Phần khai thác đánh giá một sao của Bobby và Chronicle đã có ở `docs/product-spec.md` nên
không làm lại ở đây.

## Kết luận

1. **Cả ngành nói về tiền, không ai nói về mất mát.** Nhóm gói đăng ký bán "tiết kiệm tiền",
   nhóm hoá đơn bán "tránh phí trả chậm và giữ điểm tín dụng". Không app nào xếp các mục
   theo hậu quả khi lỡ hạn, và không app nào gọi tên trường hợp mất số điện thoại vì SIM
   trả trước hết hạn.
2. **App gần định vị của Subdock nhất đều rất nhỏ.** Expi viết đúng câu *"for the deadlines
   that really hurt when you miss them"*, Keepdate có hơn 60 mẫu mục điền sẵn chu kỳ, và
   "Chronicle: Track Every Date" theo dõi cả giấy tờ lẫn hoá đơn. Cả ba có dưới 1.000 lượt
   tải hoặc chỉ vài lượt đánh giá.
3. **Android gần như bỏ trống cho app nhập tay, không tài khoản.** Trong 15 app gói đăng ký
   khảo sát, bốn app có bản Android đều đòi liên kết ngân hàng. Các app iOS mạnh nhất về
   quyền riêng tư (Bobby, Chronicle, Due, Subtrack, Orbit, Subo) đều không có bản Android.
4. **Tiền tố "Sub-" đã bão hoà.** Một lượt tra trả về 27 thương hiệu khác nhau bắt đầu bằng
   "Sub-". Các nhóm Expiry-, Renew-, Remind- cũng đông như vậy.
5. **Tên "Subdock" đã có người dùng, đúng loại app, nên phải đổi.** Chủ dự án đã chọn
   **SubShield** ngày 08/12/2026. Trên Google Play có "SubDock:
   Subscription Manager" của QuantPixel Group (Slovakia), cùng mô hình ngoại tuyến, không
   tài khoản, phát hành tháng 11/2026. Trên App Store có "Subdeck", chỉ khác một chữ. Tên
   miền `subdock.app` là một phần mềm bảo hiểm cho nhà thầu, `subdock.com` đang rao bán.
6. **Ở Việt Nam chưa có app lớn nào mà việc chính là nhắc hạn.** Ví điện tử và app nhà
   mạng chỉ nhắc những khoản chúng thu được tiền. Từ khoá "nhắc gia hạn" trên Google Play
   gần như toàn ra app nhạc.

Đề xuất tên và logo dựa trên các kết luận này nằm ở mục [Tên và logo](#tên-và-logo) cuối
tài liệu.

## Nhóm 1: app theo dõi gói đăng ký

Mười lăm app trên App Store Mỹ, xếp theo số lượt đánh giá. "Tài khoản" ghi app có bắt đăng
nhập hoặc liên kết ngân hàng không.

| App | Đánh giá (US) | Giá | Android | Tài khoản |
|---|---|---|---|---|
| [Rocket Money](https://apps.apple.com/us/app/id1130616675) | 4,47 · 413.787 | Miễn phí, Premium $2.99–$9.99 | Có, 10 triệu+ | Liên kết ngân hàng |
| [Bobby](https://apps.apple.com/us/app/id1059152023) | 4,75 · 8.051 | Mở khoá lẻ $0.99–$2.99 | Không thấy | Không. Cập nhật gần nhất 12/2025 |
| [Subpilot](https://apps.apple.com/us/app/id6751181747) | 4,60 · 7.142 | Bắt buộc trả, $9.99–$99.99 | Không thấy | Có theo dõi người dùng |
| [Hiatus](https://apps.apple.com/us/app/id977040079) | 4,16 · 6.919 | $9.99–$59.99 | Có, 500 nghìn+ | Liên kết ngân hàng |
| [MonoBoost](https://apps.apple.com/us/app/id6740202306) | 4,38 · 6.733 | $6.99/tuần – $99.99/năm | Có, 50 nghìn+ | Thu dữ liệu tài chính |
| [Chronicle](https://apps.apple.com/us/app/id572561420) | 4,83 · 3.962 | Pro $14.99 | Không thấy | Đồng bộ qua máy chủ riêng |
| [Feenko](https://apps.apple.com/us/app/id6747262759) | 4,20 · 1.946 | $9.99/tuần, $59.99/năm | Không thấy | Liên kết ngân hàng |
| [Subscription Manager (Kango)](https://apps.apple.com/us/app/id1259029889) | 4,46 · 1.678 | $0.99/tháng – $29.99 | Không thấy | Không |
| [Subscription Stopper](https://apps.apple.com/us/app/id6448767732) | 4,49 · 688 | $5.99–$11.99/tháng | Có, 100 nghìn+ | Có, xác thực hai bước |
| [Subtrack](https://apps.apple.com/us/app/id1519946553) | 4,52 · 192 | $8.99 một lần | Không thấy | Không, iCloud |
| [Touchbits Subscriptions](https://apps.apple.com/us/app/id1577082754) | 4,66 · 175 | $2.99/năm, $6.99 trọn đời | Không thấy | Không, iCloud |
| [Orbit](https://apps.apple.com/us/app/id6692620188) | 4,71 · 134 | $12.99–$39.99 | Không thấy | Không, dữ liệu trên máy |
| [Subpli](https://apps.apple.com/us/app/id6752722752) | 4,74 · 128 | $1.99/tháng – $29.99 trọn đời | Không thấy | Có đăng nhập, có chế độ khách |
| [Subo](https://apps.apple.com/us/app/id6741823650) | 4,85 · 84 | Miễn phí 6 mục, $24.99 trọn đời | Không thấy | Không, iCloud |
| [SubGuard](https://apps.apple.com/us/app/id6447958086) | 4,56 · 9 | $2.99/tuần, $24.99/năm | Không thấy | Tự nhận không thu dữ liệu, nhãn App Store lại khai có theo dõi |

Nhóm này chia hai. Một nửa liên kết ngân hàng hoặc "huỷ hộ", thu phí theo tuần và khai có
theo dõi người dùng. Nửa kia nhập tay, của nhà phát triển độc lập, lấy quyền riêng tư làm
điểm bán và thường bán gói trọn đời, vì một app chống thuê bao mà lại bán thuê bao thì nghe
trái tai.

Ba app đáng chú ý riêng:

- **Subo** là app duy nhất trong nhóm nhắc tới gói trả trước (*prepaid plans*) và ngày hết
  gói, có mục "Heads up" cho khoản gia hạn theo năm. Nhưng mục đó xếp theo **số tiền lớn**,
  không theo thứ sẽ mất.
- **Orbit** là app duy nhất trong mười lăm app có tiếng Việt.
- **Bobby**, app nhập tay được đánh giá cao nhất, đã gần một năm không cập nhật.

## Nhóm 2: app nhắc hoá đơn

Mười hai app trên App Store Mỹ và năm app chỉ có trên Android.

| App | Đánh giá | Giá | Tài khoản | Cách nhắc |
|---|---|---|---|---|
| [Bills Organizer & Reminder](https://apps.apple.com/us/app/id1352782733) | 4,69 · 25.331 | Miễn phí có quảng cáo, mở khoá $3.99–$5.99 | Không, iCloud | Trước hạn, số đếm trên biểu tượng app. Đứng yên từ 04/2024 |
| [Bills Manager](https://apps.apple.com/us/app/id834370671) | 4,77 · 8.188 | Miễn phí, bỏ quảng cáo $5.99 | Không | Tự chọn số ngày và giờ |
| [Bill Tracker Pro](https://apps.apple.com/us/app/id1059461492) | 4,62 · 5.253 | $5.99–$11.99/tháng | Có, liên kết ngân hàng | Đánh dấu đã trả ngay từ thông báo |
| [Bill Organizer (Space-O)](https://apps.apple.com/us/app/id514301848) | 4,35 · 4.897 | $4.99/tháng, miễn phí 5 hoá đơn | Có khi đồng bộ | **Ba nấc: trước 1 tuần, trước 1 ngày, đúng ngày** |
| [Chronicle](https://apps.apple.com/us/app/id572561420) | 4,83 · 3.962 | Pro $14.99 | Có | Xem `docs/product-spec.md` |
| [Due](https://apps.apple.com/us/app/id390017969) | 4,66 · 2.858 | $7.99 trả trước | Không | **Nhắc lại tự động** mỗi 1 tới 60 phút tới khi bấm xong |
| [My Bills++](https://apps.apple.com/us/app/id1229150756) | 4,34 · 2.626 | $1.99 một lần | Không, không thu dữ liệu | Có hoãn, số đếm trên biểu tượng |
| [Bills Monitor Pro](https://apps.apple.com/us/app/id468993411) | 4,63 · 1.705 | $0.99 + $9.99/năm | Không | Trước hạn và khi quá hạn |
| [TimelyBills](https://apps.apple.com/us/app/id1454624499) | 4,56 · 1.115 | $0.99/tháng – $39.99/năm | Có, liên kết ngân hàng | Bản Android 1 triệu+ lượt tải |
| [Bill Organizer + Reminders](https://apps.apple.com/us/app/id6737248419) | 4,85 · 358 | $9.99 trọn đời | Không, không thu dữ liệu | Không ghi cụ thể |
| [Bills Reminder (Handy Apps)](https://play.google.com/store/apps/details?id=com.handyapps.billsreminder) | 4,06 · 8.129 | Android | Không | **Báo trước 5 ngày, rồi nhắc mỗi ngày tới khi trả**. Đứng yên từ 06/2023 |
| [Easy Bills Reminder](https://play.google.com/store/apps/details?id=com.aa3.easybillsreminder) | 4,38 · 6.834 | Android | Không | Nhắc mỗi ngày tới khi trả. Đứng yên từ 04/2020 |

Gần như tất cả bán cùng một nỗi sợ: phí trả chậm và điểm tín dụng. App lớn đang dần thành
app ngân sách, có liên kết ngân hàng và trợ lý AI. App có điểm cao và ít bị chê nhất lại
thường là app mua một lần.

Prism, app trả hoá đơn từng phổ biến, đã đóng cửa ngày 20/02/2024
([nguồn](https://getfinny.app/blog/best-bill-tracker-apps-2026)).

## Nhóm 3: app theo dõi hạn giấy tờ, bảo hành và gia hạn

Đây là nhóm gần với cách Subdock hiểu về mình nhất: theo dõi mọi thứ có ngày hết hạn, không
riêng tiền. Nhóm rất đông nhưng gần như toàn app của một người làm, ra mắt 2025 tới 2026, có
0 tới 5 lượt đánh giá.

| App | Nền tảng, quy mô | Giá | Tài khoản | Điểm đáng chú ý |
|---|---|---|---|---|
| [Expires!](https://apps.apple.com/us/app/id1161393775) | iOS, 4,7 · 147 | Pro $9.99 | Không, iCloud | Lâu năm nhất (từ 2016), còn cập nhật |
| [Document Expiry](https://apps.apple.com/us/app/id1643313779) | iOS, 4,4 · 24 | $2.99 một lần | Không, iCloud | Hộ chiếu, bằng lái, bảo hiểm; gán cho từng người |
| [Keepdate](https://play.google.com/store/apps/details?id=app.keepdate) | iOS và Android, 100+ lượt tải | €2.99/năm hoặc €9.99 | Không, không thu dữ liệu | **Hơn 60 mẫu điền sẵn chu kỳ và nấc nhắc**, nhắc tiếp khi quá hạn |
| [Expi](https://apps.apple.com/us/app/id6760186117) | iOS và Android, 50+ lượt tải | $14.99/năm, $29.99 trọn đời | Không | **Nấc nhắc mặc định khác nhau theo nhóm**, kiểm giấy tờ trước chuyến đi |
| [ExpiNotif](https://play.google.com/store/apps/details?id=com.jto.informatique.identitapp) | iOS và Android, 10 nghìn+ | $6.99/năm | **Bắt buộc tài khoản** | Lớn nhất nhóm trên Android |
| [Deadlinr](https://apps.apple.com/app/id6757941172) | iOS, 5,0 · 5 | $9.99 trọn đời | Không, iCloud | Gộp gói đăng ký, giấy tờ, thực phẩm, thuốc |
| [Expiry Guard](https://play.google.com/store/apps/details?id=com.ackbiz.expiryguard) | iOS và Android, 100+ | Không kiểm được | Không | Đọc giấy tờ bằng camera, nhắm vào giấy tờ Ấn Độ |
| [RenewalKit](https://apps.apple.com/us/app/id6758590671) | iOS, 5,0 · 1 | $59.99 trọn đời | Không | Đắt nhất nhóm |
| [Warranty Keeper](https://play.google.com/store/apps/details?id=com.warranty_keeper) | iOS và Android, 4,3 · 339 | Miễn phí | **Bắt buộc tài khoản** | Chỉ bảo hành |

Hai thứ nhóm này coi là tiêu chuẩn mà Subdock không có:

- **Đọc ngày hết hạn từ ảnh chụp giấy tờ** (Keepdate, Expi, Expiry Guard, RenewalKit), làm
  ngay trên máy bằng nhận dạng chữ của hệ điều hành.
- **Gán mục cho từng người trong gia đình** (Document Expiry, Expi, Expiry Guard).

Subdock không bắt buộc phải có hai thứ này với định vị hiện tại, nhưng người dùng sẽ so.

Ngoài lề: các app đếm ngược ngày (Countdown Star 217 nghìn lượt đánh giá, Days 13 nghìn)
lớn hơn cả nhóm này hàng trăm lần nhưng không quản lý hạn. Các tên dạng "Expiry…" dính chung
kết quả tìm kiếm với app theo dõi hạn dùng thực phẩm, ví dụ BEEP có 500 nghìn+ lượt tải.

## Nhóm 4: thị trường Việt Nam

**App nhỏ có việc chính là nhắc hạn.** Có, nhưng đều rất nhỏ:

| App | Store | Quy mô | Làm gì |
|---|---|---|---|
| [RenewDoc: Nhắc Gia Hạn](https://play.google.com/store/apps/details?id=com.lteam.renewdoc&hl=vi&gl=VN) | Android | 10+ | Hộ chiếu, visa, CCCD, bằng lái cả gia đình |
| [Quản lý - Nhắc hạn sử dụng](https://play.google.com/store/apps/details?id=com.appbridgevietnam.expiryreminder&hl=vi&gl=VN) | Android | 500+ | Chủ yếu thực phẩm, thuốc; có thêm bảo hành, giấy tờ. Không tài khoản |
| [Quản lý đăng ký & Lời nhắc](https://play.google.com/store/apps/details?id=com.appandtools.subscriptionmanager&hl=vi&gl=VN) | Android | 10+ | **Gần Subdock nhất**: gói đăng ký, gói cước, bảo hiểm, dùng thử, 264 dịch vụ mẫu, ngoại tuyến |
| [M-SubCare](https://apps.apple.com/vn/app/m-subcare-subs-warranty/id6751073544) | iOS | 4,82 · 34 | Gói đăng ký và bảo hành, chỉ tiếng Anh |
| [SubCycle](https://apps.apple.com/vn/app/subcycle-subscription-tracker/id6745495729) | iOS | 5,0 · 2 | Gói đăng ký, Wi-Fi, gói cước, tên miền. Không máy chủ |
| [Pay Beacon](https://apps.apple.com/vn/app/pay-beacon-renewal-reminders/id6812927805) | iOS | 5,0 · 1 | Gói đăng ký và hạn đăng kiểm xe, có tiếng Việt |

**App lớn chỉ nhắc khoản chúng thu được tiền.** MoMo nhắc cước trả sau, phí bảo hiểm và hoá
đơn của nhà cung cấp có liên kết. Money Lover và Sổ Thu Chi MISA nhắc hoá đơn định kỳ và nợ,
nhưng chỉ là tính năng phụ và cần tài khoản. App nhà mạng (My VNPT 3,0★, My MobiFone 2,6★
trên Play) cho xem hạn gói khi người dùng tự mở ra xem.

**Người dùng Việt đang dựa vào:** tin nhắn của nhà mạng, ví điện tử, thông báo tiền điện
qua Zalo, và app sổ chi tiêu. Chỗ hở nằm ở những thứ **không có hoá đơn nào đẩy tới**: hạn
SIM trả trước, giấy tờ, bảo hiểm mua ngoài, gói trả qua App Store hay Google Play. Tin nhắn
nhà mạng còn rơi đúng vào cái SIM ít được nhìn tới. Đã có người suýt mất số đẹp vì SIM nằm
trong một máy không dùng ([Báo Đầu Tư](https://baodautu.vn/suyt-mat-sim-so-dep-vi-quen-su-dung-d12527.html)).

## Đối thủ cần theo dõi

Năm app có định vị chạm vào Subdock, dù hiện đều nhỏ:

| App | Vì sao đáng để mắt |
|---|---|
| **Expi** | Nói đúng câu "deadlines that really hurt", có nấc nhắc theo nhóm, có cả iOS và Android |
| **Keepdate** | Danh mục mẫu điền sẵn chu kỳ và nấc nhắc, không tài khoản, cả hai nền tảng |
| **Chronicle: Track Every Date** ([iOS](https://apps.apple.com/us/app/id6754361392)) | Hoá đơn cộng giấy tờ, bằng lái, hộ chiếu, bảo hành; nhắc chạy không cần mạng |
| **Subo** | Gói trả trước, ngày hết gói, xếp mục "Heads up" theo tiền |
| **Quản lý đăng ký & Lời nhắc** | Cùng ý tưởng, tiếng Việt, ngoại tuyến, có gói cước |

Chưa app nào trong năm app này xếp mục theo hậu quả, nhắc tới việc mất số điện thoại, hay
ghi ngày hết hạn từ đâu ra.

## Icon trong ngành

Đã quá đông, dùng là lẫn:

| Biểu tượng | Ai đang dùng |
|---|---|
| Chữ "$" hoặc đồng xu | Kango, Subtrack, Subpli, Bills Manager, Bill Tracker Pro, My Bills++, BillOut, MoBill… (hơn 10 app) |
| Dấu tick | Bills Organizer, Space-O, Kovba, Due, Keepdate, Expiry Guard, Warranty Keeper |
| Phong bì hoặc tờ hoá đơn | Bill Tracker Pro, Bills Monitor, Easy Bills, My Bills++ |
| Chữ cái viết tắt | Rocket Money (R), Hiatus (h), Feenko (F), Subpilot, Stopper và SubGuard (cùng chữ S) |
| Khiên | Expiry Guard, Warranty Keeper |
| Chuông | ExpiNotif, RenewalKit, Bills Organizer (Vora) |
| Vòng tròn thời gian | Expires!, Expi, Document Expiry, SkyXoft |
| Mũi tên quay vòng | Subtrack, SubGuard |
| Nền xanh dương | Khoảng 7 trên 15 app gói đăng ký và 7 trên 17 app hoá đơn |

Hai app lớn nhất nhóm hoá đơn (Bills Organizer và Space-O) có icon gần như trùng nhau: hai
tờ giấy xếp chồng có dấu tick.

**Icon nhận ra được đều kể một vật cụ thể, không phải một ký hiệu:** con dấu "PAID" đỏ của
Chronicle, con sóc của Bobby, cái vỉ đập ruồi của Subscription Stopper, và vòng đồng hồ báo
thức đơn sắc của Due. Icon của Due đáng học nhất: một hình đơn giản, một màu, nói đúng
"nhắc đúng giờ".

**Chưa ai dùng:** đồng hồ cát, thẻ SIM, giấy tờ có hạn, ổ khoá, mỏ neo hay bến cảng, và bất
cứ hình nào nói về "thứ quý giá sắp mất".

## Tên trong ngành

- **Ghép từ khoá** chiếm đa số: `Bill(s) + Organizer/Manager/Monitor + Reminder`,
  `Subscription Manager`, `Expiry Tracker`. Cả chục app trùng gần như nguyên văn.
- **Tiền tố đã bão hoà:** Sub- (27 thương hiệu), Expiry/Expi- (Expires!, Expi, ExpiNotif,
  Expiry Guard, Expiree…), Renew- (RenewalKit, Renewly có hai app khác nhau, Renewd), Remind-.
- **Hậu tố đã bão hoà:** -Keeper, -Guard, -Kit, -Vault, -Pro, -++.
- **Tên có cá tính chỉ đếm trên đầu ngón tay:** Chronicle, Due, Orbit, Hiatus, Bobby. Đó cũng
  là những app người dùng nhắc tên được. "Due" là ví dụ tốt nhất: một từ, nói về thời hạn.

## Giá

| Kiểu | Mức giá | Ai |
|---|---|---|
| Miễn phí có quảng cáo, mở khoá một lần | $2 tới $6 | Bills Organizer, Bills Manager |
| Mua một lần | $1.99 tới $14.99 | My Bills++, Subtrack, Due, Chronicle, Expires!, Deadlinr |
| Miễn phí có giới hạn số mục, rồi trả | Giới hạn 5 tới 6 mục | Subo, Keepdate, Space-O |
| Thuê bao | $3 tới $12 mỗi tháng, $15 tới $60 mỗi năm | Bill Tracker Pro, TimelyBills, Orbit |
| Thuê bao theo tuần | $3 tới $10 mỗi tuần | MonoBoost, Feenko, SubGuard, RemindMe |

Thuê bao theo tuần gắn với app liên kết ngân hàng hoặc "huỷ hộ", và đi kèm nhãn có theo dõi
người dùng.

## Khoảng trống Subdock có thể chiếm

1. **Xếp theo hậu quả khi lỡ hạn.** Chưa app nào làm, kể cả các app gần nhất.
2. **SIM trả trước và mất số điện thoại.** Không app nào gọi tên. Ở Việt Nam đây là nỗi đau
   có thật và không kênh nào đang lo.
3. **Một danh sách gồm cả gói đăng ký, hoá đơn, giấy tờ, bảo hiểm**, có danh mục mẫu kèm giá
   và nguồn giá. Keepdate có mẫu nhưng không có giá. Không app nào ghi ngày hết hạn từ đâu
   ra.
4. **Cả iOS lẫn Android, nhập tay, không tài khoản.** Chỉ vài app rất nhỏ làm được cả ba.
5. **Tiếng Việt thật.** Trong khoảng 45 app quốc tế đã khảo sát, chỉ Orbit có tiếng Việt.
6. **Nhãn quyền riêng tư nói thật.** SubGuard và Bills Manager quảng cáo không thu dữ liệu
   nhưng nhãn store khai có theo dõi. Một app khai "Data Not Collected" mà đúng như vậy là
   lợi thế, với điều kiện nó đúng.

## Tên và logo

### Vì sao phải đổi tên

Google Play đã có "SubDock: Subscription Manager" của QuantPixel Group, cùng loại, cùng mô
hình ngoại tuyến, phát hành trước. Ra mắt cùng tên là bị lẫn trên store, và nếu bên đó đăng
ký nhãn hiệu thì có nguy cơ bị yêu cầu gỡ app.

Chủ dự án muốn giữ **cách chơi chữ với "Sub"** và không thích chữ "dock". Vì tiền tố "Sub-"
đã có 27 thương hiệu, ghép "Sub" với một danh từ bất kỳ sẽ chìm; tên đáng giữ là tên mà phần
sau mang thêm một nghĩa thứ hai.

### Tám mươi sáu tên đã kiểm

Mỗi tên được tra trên App Store (US và VN), Google Play, tên miền `.com` và `.app`, và tìm
nhãn hiệu qua web. Apple bắt tên app phải là duy nhất, nên một app đã giữ đúng nguyên chữ là
chặn luôn tên đó trên App Store.

**Mười hai tên chơi chữ với Sub:**

| Kết luận | Tên | Lý do chính |
|---|---|---|
| **Sạch** | **Subchime** | Không app, công ty hay repo nào dùng. Tra RDAP thấy `subchime.com` và `subchime.app` **có vẻ chưa ai đăng ký** |
| Sạch | Subtell | Không app nào trùng; chỉ có Subtell Limited làm một app sức khoẻ. `subtell.app` có vẻ còn trống, `.com` đã có chủ nhưng không có trang |
| Sạch | Subdate | Không app nào trùng, `.app` có vẻ còn trống, `.com` đang rao bán. Chữ "date" dễ đọc thành hẹn hò |
| Rủi ro vừa | Subrosa | Chưa ai làm app gói đăng ký, nhưng có app "SUB ROSA" ngành ăn uống và nhãn SUB ROSA cho phần mềm bảo mật (nhóm 9) |
| Rủi ro vừa | Subadub | Là tên một tiện ích trình duyệt học ngoại ngữ qua phụ đề Netflix, nên "sub" bị hiểu là phụ đề |
| Trùng nặng | Subdue, Subring, Subloop, Subscope, Subping, Subtick, Subtotal | Mỗi tên đã có **ít nhất một app theo dõi gói đăng ký** giữ đúng tên. Subtotal còn có đơn nhãn hiệu phần mềm ở Mỹ |
| Trùng nặng | Subtly | App tài chính cùng tên, và "Subtl Subscription Tracker" trên Play |
| Trùng nặng | Subito | Subito.it, chợ rao vặt lớn nhất nước Ý, 10 triệu+ lượt cài |

**Ba mươi tên Sub ghép hậu tố, kiểm ngày 08/12/2026.** Subtrack không cần kiểm: đó là app
"Subtrack Subscriptions Tracker" có 192 lượt đánh giá, đã nằm trong bảng nhóm 1.

| Kết luận | Tên | Ghi chú |
|---|---|---|
| **Sạch** | **Subbuzz** | Không app nào. `.app` có vẻ chưa đăng ký, `.com` đang rao bán ở HugeDomains |
| Sạch | Subwhen | Không app nào. `.app` có vẻ chưa đăng ký, `.com` vừa bị mua để đỗ (11/2026) |
| Sạch | Subhold | Không app nào. `.app` có vẻ chưa đăng ký, `.com` là trang đỗ. Đuôi "ld" là cụm phụ âm cuối, người Việt dễ đọc vấp |
| Sạch | Subknock | Không app nào, cả hai tên miền có vẻ chưa đăng ký. "Knock" đọc ra hơi lạ: gõ cửa, tiếng máy kêu |
| Rủi ro vừa | Subtrace | Startup Subtrace (YC W25) làm phần mềm quan sát API; cả hai tên miền có chủ |
| Rủi ro vừa | SubShield | Không app nào đúng tên trên hai store. Nhưng `subshield.app` đăng ký 12/2025 và vừa được gia hạn, `.com` có chủ từ 2009, có một trang beta "subs shield" làm nhắc gia hạn gói đăng ký, và họ "khiên" đã đông: SubGuard (hai app), SubSafe, SubSentry. Icon khiên cũng đã có Expiry Guard và Warranty Keeper dùng |
| Rủi ro vừa | Subtone, Subdial, Subsoon, Subnext, Subshelf | Khác ngành nhưng đã có app, thương hiệu hoặc sản phẩm cùng tên; Subnext có app thanh toán hoá đơn |
| Trùng nặng | Subtrail, Subwatch, Subscout, Subradar, Subsight, Subbell, Subnudge, Subcue, Subtime, Subclock, Subkeep, Subnest, Subkeeper, Subhub, Subzy, Subbie, Subsy, Subio, Subify | Mỗi tên đã có app theo dõi gói đăng ký hoặc hoá đơn dùng đúng tên. Subradar có 9 app trên App Store, trong đó một bản Android chạy ngoại tuyến cùng định vị với app này. Subio là app quản lý gói đăng ký của một nhà phát triển Việt |
| Trùng nặng | Subround | Chưa có app, nhưng cả `.com` lẫn `.app` vừa được đăng ký đầu 2026, nhiều khả năng sắp có sản phẩm |

Ghép "Sub" với một từ tiếng Anh thông dụng gần như chắc chắn đụng một app theo dõi gói đăng
ký có từ trước: 19 trên 30 tên trùng nặng.

**Hai mươi bốn tên Sub theo hướng "bảo vệ", kiểm ngày 08/12/2026.** Bỏ ra từ đầu các chữ đã
biết là đông: shield, guard, safe, sentry, keeper, keep, vault, watch.

| Kết luận | Tên | Ghi chú |
|---|---|---|
| **Sạch, cả hai tên miền có vẻ trống** | **Subbrella**, Subaegis, Subcastle, Subrampart | Không app, công ty hay sản phẩm nào dùng |
| Sạch, `.app` có vẻ trống | Subarmor, Subhaven, Subangel, Subhalo, Sublatch, Substeward | `.com` đã có chủ hoặc đang rao bán. "Armor" dễ bị đọc thành app bảo mật |
| Rủi ro vừa | Subfort, Subtower, Submoat, Subvisor, Subcloak, Sublookout, Subcover | `.com` có chủ; Subcloak là công ty kiểm thử bảo mật, "Lookout" là thương hiệu bảo mật lớn, SubCover là SaaS cho giáo viên dạy thay |
| Trùng nặng | Subwall, Subhelm, Subwarden, Subward, Subsentinel, Subpatrol, Subbutler | Mỗi tên đã có app theo dõi gói đăng ký. SubHelm và SubWarden còn quảng cáo đúng "không tài khoản, ngoại tuyến" |

Hướng bảo vệ sạch hơn hẳn hướng theo dõi hay nhắc: 10 trên 24 tên còn dùng được, so với 4 trên
30 ở đợt trước. Lý do có lẽ là các app theo dõi gói đăng ký chưa nghĩ tới hình ảnh thành trì,
áo giáp hay cái ô.

**Hai mươi tên không có "Sub", kiểm trước khi biết chủ dự án muốn chơi chữ với Sub:**

| Kết luận | Tên |
|---|---|
| Sạch hoặc rủi ro vừa | Moorly, Mooring, Graceday, Heed, Tenure, Kipa |
| Trùng nặng | Duly, Dueloop, Duebell, Duesday, Ondue, Mindue, Lapsa, Lapsewise, Vigil, Tidemark, Gracely, Mora, Kairo, Ahead |

Bài học: **cách chơi chữ dễ nghĩ ra nhất đều đã có người lấy**, và phần lớn mới đăng ký
trong năm 2026. Subdue, Subring, Subloop, Subscope, Subping mỗi tên có từ một tới bốn app
theo dõi gói đăng ký. Tên còn trống là tên phải nghĩ thêm một bước.

### Quyết định: SubShield

Ngày 08/12/2026 chủ dự án chọn **SubShield**, logo là **cái khiên bên trong, mũi tên gia
hạn chạy vòng tròn bên ngoài**. Các hướng Subchime và Subbrella bên dưới được giữ lại làm hồ
sơ, không còn là đề xuất. Sáu biến thể logo nằm ở khung "SubShield" trên trang so sánh logo.

Những rủi ro đã biết lúc chọn, ghi lại để khỏi phải tra lần nữa:

- Không app nào giữ đúng tên SubShield trên hai store.
- `subshield.app` đăng ký 12/2025 và vừa được gia hạn, `subshield.com` có chủ từ 2009, nên
  phải dùng tên miền khác (ví dụ `getsubshield.app`) hoặc mua lại.
- Có một trang beta "subs shield" làm nhắc gia hạn gói đăng ký.
- Họ tên "khiên" đã đông (SubGuard, SubSafe, SubSentry), và icon khiên đã có Expiry Guard,
  Warranty Keeper dùng. Vòng mũi tên gia hạn bao quanh là thứ làm icon khác đi.

Việc phải làm: tra nhãn hiệu chính thức (USPTO nhóm 9 và 42, WIPO, Cục Sở hữu trí tuệ Việt
Nam), chọn tên miền, giữ chỗ tên trên App Store Connect và Google Play Console.

### Đề xuất tên trước khi chốt: Subchime

*Chime* là tiếng chuông reo. Tên đọc ra đúng việc app làm: **gói đăng ký, và tiếng chuông
nhắc trước khi tới hạn**. Trong tiếng Anh còn có *chime in*, tức là lên tiếng đúng lúc.

- Cả `.com` lẫn `.app` có vẻ còn trống. Ở hướng nhắc hạn chỉ hai tên được như vậy, tên kia
  là Subknock.
- Khớp thẳng với hướng logo đang đi: cái chuông trong vòng gia hạn. Tên và hình nói cùng
  một chuyện.
- Đọc: "sấp-chaim" trong tiếng Việt, hai âm tiết, phụ âm cuối là một chữ "m" đơn, không có
  cụm phụ âm cuối. Đây là điều kiện đã làm loại "Subsist" trước đây.

Dự phòng, theo thứ tự:

1. **Subbuzz**: *buzz* là tiếng rung của điện thoại khi có thông báo, nên cũng nói "nhắc".
   Nghe vui hơn Subchime nhưng nhẹ hơn, và `.com` phải mua lại.
2. **Subtell**: đọc gần như *subtle*, và "tell" là app báo cho bạn biết. `.app` còn trống.
3. **Subwhen**: câu hỏi người dùng thật sự hỏi ("gói này khi nào tới hạn"), nhưng ghép
   một từ để hỏi vào tên thì đọc hơi gượng.

Subdate, Subhold và Subknock cũng sạch nhưng yếu hơn: "date" dễ đọc thành hẹn hò, "hold" có
cụm phụ âm cuối, "knock" gợi tiếng máy kêu.

### Nếu đi hướng bảo vệ: Subbrella

*Sub* ghép với *brella* đọc gần như *umbrella*, cái ô. Đây là cách chơi chữ duy nhất trong
các đợt kiểm mà cả từ ghép nghe ra thành một từ có thật, chứ không chỉ là "Sub" cộng một
danh từ.

- Cái ô là che cho thứ bên dưới khỏi bị ướt, tức là đúng ý "bảo vệ khỏi rủi ro" mà không
  dùng tới khiên, thứ đã đông (SubGuard, SubShield, Expiry Guard, Warranty Keeper).
  Trong tiếng Anh, *umbrella policy* còn là loại bảo hiểm che phủ những gì các hợp đồng khác
  bỏ sót.
- Không app nào trong khoảng 45 app đối thủ đã xem dùng hình cái ô.
- Cả `subbrella.com` lẫn `subbrella.app` có vẻ chưa ai đăng ký.
- Đọc: "sấp-bre-la" trong tiếng Việt, toàn âm tiết mở.

Rủi ro cần biết: hình cái ô quen thuộc trong app thời tiết và app bảo hiểm, nên logo phải
có thêm một chi tiết nói về hạn (một vòng gia hạn, hay một chuông nhỏ dưới tán ô) để không
bị đọc thành app dự báo mưa.

Tên dự phòng cùng hướng: **Subaegis** (*aegis* là tấm khiên của thần Zeus, *under the
aegis of* là "dưới sự che chở của", cả hai tên miền có vẻ trống), nhưng chữ "ae" khó đánh
vần và nhiều người không biết đọc thế nào. Rồi **Subhaven** (nơi trú ẩn an toàn, `.app` có
vẻ trống).

Việc phải làm trước khi chốt:

1. Đăng ký `subchime.com` và `subchime.app` ngay. Kết quả RDAP chỉ đúng tại ngày kiểm, và
   trong ngành này tên đang bị chiếm theo tuần.
2. Tra nhãn hiệu chính thức ở USPTO (nhóm 9 là phần mềm, nhóm 42 là dịch vụ phần mềm),
   WIPO Global Brand Database và Cục Sở hữu trí tuệ Việt Nam.
3. Giữ chỗ tên trên App Store Connect và Google Play Console.
4. Trên store đặt kèm phần mô tả, ví dụ "Subchime: Renewal Reminders", vì cái tên tự đặt không
   tự mang từ khoá tìm kiếm.

### Đề xuất logo

Hướng người dùng đã chọn là **vòng gia hạn cộng một dấu hiệu nhắc hạn**. Đối chiếu với icon
trong ngành:

| Biến thể đã vẽ | Trùng với ai | Kết luận |
|---|---|---|
| Vòng hở có chấm ở đỉnh | Expi: vòng xanh hở, chấm đỏ ở đỉnh | Bỏ |
| Đồng hồ báo thức có mũi tên vòng | Due: vòng đồng hồ có hai núm chuông | Bỏ |
| Chuông trong vòng gia hạn | Chuông đứng riêng đã có (ExpiNotif, RenewalKit), nhưng chuông nằm trong mũi tên vòng thì chưa thấy | **Giữ** |

Với tên Subchime, biến thể "chuông trong vòng gia hạn" là chính cái tên vẽ ra: vòng là gói
đăng ký lặp lại theo kỳ, chuông là *chime*. Hướng vẽ tiếp:

- Cho chuông một dáng riêng thay cho chuông thông báo phổ thông, để khác ExpiNotif và
  RenewalKit. Có thể thêm hai vệt sóng nhỏ cạnh chuông để nói "đang reo", nếu chúng còn
  đọc được ở cỡ 29pt.
- Giữ một màu nhấn trên nền sáng. Ngành đang đông xanh dương, nên cân nhắc một màu ít gặp
  hơn như xanh mòng két hay xanh rêu nước biển, và kiểm lại bản một màu cho iOS tinted và
  Android themed.
- Tránh phao cứu sinh dù nó cũng là một vòng có ý "cứu khỏi mất mát": đó là icon chuẩn của
  nút Trợ giúp trong rất nhiều phần mềm.

## Giới hạn của khảo sát

- Điểm và lượt đánh giá là của storefront Mỹ, trừ nhóm Việt Nam. Storefront khác có thể khác
  nhiều.
- "Không thấy bản Android" nghĩa là tìm trên Google Play theo tên và theo package id không
  ra, chưa chắc là không có.
- Số ngày nhắc trước của nhiều app không ghi trên trang store nên không kiểm được.
- Kiểm trùng tên dựa trên tìm kiếm web và store, **không phải tra nhãn hiệu chính thức**. Trước
  khi chốt tên phải tra USPTO, EUIPO và Cục Sở hữu trí tuệ Việt Nam.
