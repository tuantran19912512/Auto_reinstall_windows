# WinAuto — Cài lại Windows không cần USB

Công cụ nhỏ gọn (1 file `.ps1`, không cần cài đặt, không cần USB) để **cài lại Windows ngay trên máy đang chạy**.
Toàn bộ quá trình tự động: chọn ISO → công cụ tự tạo WinPE → khởi động lại 1 lần → cài Windows → chạy OOBE tự động →
khôi phục driver/Wi-Fi → cài phần mềm → dọn dẹp → khởi động lại → tự mở UltraViewer.

Giao diện **sáng, tiếng Việt có dấu**, hiển thị tiến trình theo phần trăm. Ở cả hai giai đoạn (trên Windows và trong WinPE)
**không có cửa sổ cmd nào hiện lên**.

---

## 1. Yêu cầu

| Thành phần | Yêu cầu |
|---|---|
| Windows hiện tại | Windows 10 / 11 (64-bit), còn chạy được |
| Quyền | Administrator |
| Bộ cài | File `.iso` / `install.wim` / `install.esd` của Windows cần cài |
| Ổ đĩa | Xem mục "Vùng đệm" bên dưới |
| Firmware | UEFI hoặc BIOS đều được (công cụ tự nhận diện) |
| Mạng | Cần internet sau khi cài xong (driver, Wi-Fi, winget, CTT) — xem ghi chú offline bên dưới |

**Không cần** USB, không cần vào BIOS, không cần chia lại ổ đĩa bằng tay.

> **Offline / mạng công ty hạn chế:** các bước winget/CTT đều cần Internet. Nếu máy đích không có Internet
> hoặc bị chặn GitHub/christitus.com, các bước này sẽ được **bỏ qua sạch** (có log rõ ràng), phần còn lại vẫn chạy.
> Với máy không có Internet, bạn có thể chạy tool từ source (`src\WinAuto.ps1`) và đặt sẵn
> `Microsoft.DesktopAppInstaller_*.msixbundle` vào `payload\winget\` — payload đó sẽ được chép vào
> `C:\WinAuto\winget\` và `postinstall.ps1` sẽ cài App Installer từ file local thay vì tải về.

---

## 2. Cách chạy

1. Giải nén `WinAuto-v1.0.18.zip` (hoặc chỉ cần `WinAuto.ps1` + `WinAuto.cmd`).
2. Nháy đúp vào **`WinAuto.cmd`**.
   - Nếu bị SmartScreen: `More info` → `Run anyway`.
   - Công cụ sẽ tự xin quyền Admin (UAC).
3. Tab **1. Nguồn cài đặt**: bấm `Chọn file...` → chọn ISO/WIM/ESD → công cụ đọc danh sách phiên bản
   **trực tiếp từ file, không mount ổ đĩa** → chọn phiên bản. Dòng đang chọn có nền xanh nhạt, chữ đậm dễ đọc.
4. Tab **2. Cấu hình**: chọn ổ đích, tên máy, tài khoản, các tùy chọn.
5. Tab **3. Phần mềm** / **4. Bloatware**: tick những gì muốn cài / muốn xóa.
   - **Tìm trên winget + Store**: nhập từ khóa (chrome, zip, vlc, zscaler…) → bấm **Tìm** → bấm vào dòng kết quả để **thêm thẳng vào danh sách cài** (khỏi cần rời app để search).
   - **Danh sách phần mềm/bloatware được lưu tự động** tại `%APPDATA%\WinAuto\` (`apps.json`, `bloat.json`) — đóng/mở lại vẫn giữ nguyên phần mềm bạn đã thêm, nguồn đã chọn và mức tick. Bấm **"Khôi phục mặc định"** để xóa bản lưu và trở về mặc định.
   - **Nút "Xem trước WinPE"** (trên thanh nút phía dưới): mô phỏng **toàn bộ giao diện WinPE** trên Windows hiện tại
     (các bước chạy, log, thanh tiến trình, màn "Hoàn tất") — an toàn tuyệt đối, không format/không cài gì.
6. (Khuyến nghị) Bấm **`Kiểm tra hệ thống`** để xem báo cáo chi tiết: từng mục `[ĐẠT]`, `[CHÚ Ý]`, `[LỖI]`
   kèm kết luận. Tab **6. Nhật ký** cũng ghi đầy đủ nội dung này.
7. Sau khi cài xong, trên Desktop có shortcut **"WinAuto - Nhật ký cài đặt"** → mở cửa sổ **Xem báo cáo cài đặt**
   (từng bước đã chạy, dòng [OK]/[WARN]/[ERR] tô màu, thống kê số dòng lỗi) — mở lại bất cứ lúc nào.
8. Bấm **`BẮT ĐẦU CÀI ĐẶT`** → xác nhận.

Công cụ sẽ:
- sao lưu driver + profile Wi-Fi,
- copy `install.wim` vào vùng đệm cùng `winpe.wim` có giao diện riêng,
- tạo 1 boot entry **dùng 1 lần** (`bcdedit /bootsequence`),
- hẹn giờ khởi động lại (20 giây, hủy bằng `shutdown /a`).

Sau khi khởi động lại, máy vào **WinPE có giao diện riêng** (có thanh %), tự format, áp dụng image, `bcdboot`,
rồi tự khởi động lại vào Windows mới.

---

## 3. Giao diện trong WinPE

- Hiện **% tiến trình**, thời gian đã trôi / còn lại, 7 bước, log cuốn.
- **Không có cửa sổ cmd nào**: mọi lệnh (diskpart, dism, bcdboot) được chạy ẩn,
  kết quả ghi ra file tạm và giao diện đọc lại.
- Hiện hộp xác nhận "Sẵn sàng cài Windows" với đếm ngược (mặc định 20 giây) → có thể bấm **Hủy**
  để khởi động lại Windows cũ mà không làm gì.
- Nếu lỗi: hiện mã lỗi + log, nút **Khởi động lại** / **Thử lại từ đầu**.
- File log: `\WinAuto\stage\pe-log.txt` trên vùng đệm, và được copy vào
  `C:\Windows\Temp\winauto-pe.log` của Windows mới.

---

## 4. Checkbox / tùy chọn nghĩa là gì

| Tùy chọn | Tác dụng |
|---|---|
| Tắt BitLocker trước khi cài | Tắt BitLocker ổ đích và **chờ giải mã xong** (tối đa 180 phút). Nếu BitLocker đang bật, recovery key được lưu vào `staging\payload\bitlocker-keys.json`. |
| Sao lưu driver & cài lại sau | `Export-WindowsDriver` (dự phòng `pnputil /export-driver`) ra vùng đệm, sau khi cài xong cài lại bằng `pnputil /add-driver /install`. |
| Lưu Wi-Fi & kết nối lại | `netsh wlan export profile key=clear`, sau khi cài xong `add profile` + `connect` lại đúng SSID cũ. |
| Xóa bloatware sau khi cài | Gỡ Appx + provisioned package theo tab 4. |
| Cài phần mềm theo danh sách (winget) | Cài theo tab 3. Nếu máy mới chưa có winget, công cụ tự tải App Installer mới nhất. |
| Chạy dọn dẹp ChristITSToolbox | Tải `christitus.com/win`, chạy tweak. Nếu tải/chạy thất bại → dùng **dọn dẹp nội bộ** (DISM component cleanup + xóa temp). |
| Kiểm tra & khởi động UltraViewer | Chỉ khi UltraViewer **đã được cài** (qua winget hoặc có sẵn): tạo scheduled task `onlogon` + mở ngay. |
| Giữ lại bản sao driver trên máy mới | Nếu **không** tick: `C:\WinAuto\drivers` bị xóa sau khi cài lại driver. |
| Cài .NET 3.5 (từ ISO) + SMB 1.0 | `dism /online /Enable-Feature NetFx3` từ SXS nhúng trong payload (~70 MB). Phục vụ app legacy cần .NET 3.5. |
| Tắt Windows Update tự restart + tạm dừng 35 ngày | `NoAutoRebootWithLoggedOnUsers=1` + `PausedUpdatesExpiryTime` = nay + 35 ngày. Máy không tự reboot giữa chừng. |
| Đặt DNS Cloudflare (1.1.1.1) | Chỉ trên adapter đang dùng DHCP — không override DNS thủ công. Cải thiện tốc độ/DNS lọc. |
| Tắt quảng cáo / tips / gợi ý (Windows) | Tắt toàn bộ ContentDeliveryManager + CloudContent policies + Widgets + Copilot. |
| Đưa icon hệ thống ra Desktop | Bật icon hệ thống **thật** cho user hiện tại: **This PC**, **Control Panel**, **Network** (registry `HideDesktopIcons\NewStartPanel` = 0; Windows tự vẽ icon hệ thống) + **Devices and Printers** là 1 shortcut `shell:::{A8A91A66-3A7D-4424-8D24-04E180695C7A}` trên Public Desktop (icon hệ thống `DeviceCenter.dll`) — không tạo shortcut trùng cho 3 icon có sẵn toggle. Bật mặc định. |
| Chặn WPS Office ra mạng | Chặn **outbound** toàn bộ exe WPS/Kingsoft tìm thấy (quét `ProgramFiles`, `Program Files (x86)`, `%LOCALAPPDATA%\Kingsoft`) bằng Windows Firewall — WPS không tự update / không gọi về mạng. Quét sau bước cài phần mềm, no-op nếu không có WPS. Bật mặc định. |
| Tối ưu RAM (dropdown) | Chọn 1 trong 3 mức (tại tab 2, mặc định **Không tối ưu**): `Không tối ưu` (mặc định) / `4 GB — tối ưu nặng` (Visual effects best performance + tắt SysMain + **Windows Search Delayed Start** (vẫn bật cho Outlook/Explorer; không chạy ngay lúc boot) + tắt scheduled tasks telemetry) / `8 GB — tối ưu nhẹ` (Visual effects + scheduled tasks telemetry; giữ SysMain/Search). Áp sau khi cài phần mềm xong (step riêng, cùng try-catch). |

**Ngôn ngữ / Múi giờ / Bộ gõ / Ngày giờ** (tab 2 — **mặc định: Mỹ · giờ Việt Nam (UTC+7) · bàn phím US · dd/MM/yyyy · 12 giờ AM/PM**):
- **Ngôn ngữ / khu vực**: dropdown 12 ngôn ngữ (Culture/SystemLocale/UI). Mặc định **English · United States**.
- **Múi giờ**: dropdown riêng, ghi thẳng vào unattend.xml. Mặc định **UTC+7 · Hà Nội / TP.HCM**.
- **Bộ gõ**:
  - `English (US) — bàn phím US` **(mặc định)**: Windows dùng tiếng Anh UI, bàn phím US — OOBE (unattend `InputLocale`) lẫn sau khi cài đều en-US.
  - `Tiếng Việt — Telex` / `Tiếng Việt — VNI`: language list giữ theo cài đặt ngôn ngữ + InputMethodTip vi (`042A:{...}{...Telex}` / Number Key). Nếu ảnh Windows thiếu gói ngôn ngữ vi (ảnh en-US) → tool tự lui về bàn phím US và ghi log WARN.
  - `Tự động theo ngôn ngữ đã chọn`: hành vi cũ (vi-VN → Telex...).
- **Ngày giờ**: dropdown định dạng — `dd/MM/yyyy · 12 giờ (AM/PM)` **(mặc định)** / `dd/MM/yyyy · 24 giờ` / `M/d/yyyy · 12 giờ (US)` / `Tự động theo ngôn ngữ`. Nếu để chế độ tự động thì format theo Culture; ngược lại registry `HKCU\Control Panel\International` được ghi đè (sShortDate, sTimeFormat, sShortTime, iTime, iTLZero, s1159/s2359).

**Tên máy**: chọn "Giữ tên hiện tại" hoặc đặt tên mới (1-15 ký tự, không dấu, không dấu cách, không ký tự đặc biệt).

**Tài khoản**: luôn tạo 1 tài khoản **thuộc nhóm Administrators**. Chọn "Giữ tên người dùng hiện tại"
để dùng lại tên cũ (mật khẩu mới nhập lại), hoặc đặt tên mới.

**Tự động đăng nhập**: ghi `AutoLogon` vào `unattend.xml` cho vài lần đăng nhập đầu để công cụ chạy tiếp
không cần bấm gì. Mật khẩu được ghi **dạng plaintext** trong `C:\Windows\Panther\unattend.xml`
(xem mục Cảnh báo).

---

## 5. Vùng đệm

Công cụ cần chỗ ~ **(dung lượng install.wim + 800 MB + 2 GB nếu sao lưu driver)**.

Thứ tự ưu tiên:
1. **Ổ đĩa NTFS khác ổ đích** còn đủ chỗ trống → dùng `<X>:\WinAuto`.
2. Nếu không có: **thu nhỏ ổ đích** (chỉ khi ổ đích là phân vùng **cuối cùng** trên đĩa) và tạo
   phân vùng mới nhãn `WINAUTO_STAGE` → dùng `<X>:\WinAuto`.
   - Sau khi cài xong, công cụ xóa phân vùng này và **nối rộng C: lại** (chỉ xóa khi nhãn đúng là
     `WINAUTO_STAGE`, để tránh xóa nhầm).
   - Yêu cầu ổ đích còn trống ít nhất `cần dùng + 6 GB`, và sau khi nhỏ vẫn còn >= 40 GB.

Nếu cả 2 cách đều không được, công cụ báo lỗi và **không làm gì** (không format, không tạo boot entry).

---

## 6. Trình tự tự động sau khi vào Windows mới

`firstlogon.cmd` (chạy chế độ STA, cửa sổ WPF riêng, sáng, không cmd) → `postinstall.ps1` (cửa sổ WPF tiến trình 0→100%):

1. Chờ mạng (tối đa 8 phút). Không có mạng → **các bước cần Internet (winget/CTT) được bỏ qua sạch**, có log rõ ràng, các bước local vẫn chạy.
2. Kiểm tra/tắt BitLocker lần 2.
3. Tweak cá nhân + **sửa WinRE** nếu thiếu/hỏng.
**3b. Kiểm tra BCD** (winload path + bootmgfw.efi) — **tự sửa bằng bcdboot** nếu lỗi; nếu không sửa được → log lỗi + không tự reboot.
4. Cài lại driver → `pnputil /scan-devices`.
5. Khôi phục profile Wi-Fi + kết nối lại SSID cũ.
6. Gỡ bloatware.
7. Cài phần mềm (winget; tự cài winget nếu thiếu; **chọn nguồn theo từng phần mềm**: `Tự động` = thử winget rồi
   msstore, hoặc ép `winget`/`msstore` ở cột Nguồn). **Windows 10 mới cài thường thiếu winget** — công cụ sẽ tự tải
   App Installer từ Internet (GitHub → aka.ms/getwinget → bundle local ở `C:\WinAuto\winget\`) rồi mới cài phần mềm.
   Nếu vẫn không cài được (không mạng / Store bị chặn / bị gỡ), bước này sẽ **ghi log rõ ràng và bỏ qua**, các bước
   khác vẫn chạy tiếp.
8. ChristITSToolbox (hoặc dọn dẹp nội bộ; lỗi 1 bước không chặn các bước còn lại).
9. Cài **toàn bộ font VNI** (bộ VNI Full — 126 font, nhúng sẵn trong payload) vào `C:\Windows\Fonts` + đăng ký trong Registry.
10. Tạo shortcut **UniKey / EVKey** trên Desktop (và Start Menu): tự dò exe qua Registry Uninstall + đường dẫn thông dụng — hỗ trợ cả `UniKeyNT.exe` và `EVKey.exe`.
11. Xóa vùng đệm (và nối rộng C: nếu công cụ đã tạo phân vùng).
12. UltraViewer: kiểm tra đã cài → tạo task `onlogon` + mở.
13. Bật lại auto-logon.
14. Khởi động lại sau 60 giây → lần đăng nhập kế tiếp hiện **màn hình "HỆ THỐNG ĐÃ SẴN SÀNG"** (full-screen, card trắng canh giữa):
    ✓ driver/Wi-Fi/phần mềm đã khôi phục · tên máy + Windows · tóm tắt OK/cảnh báo · nút **BẮT ĐẦU SỬ DỤNG**.
    Nếu có lỗi trong cài đặt → màn hình đổi sang **"CÀI ĐẶT CHƯA HOÀN TẤT"** + số lỗi + hướng dẫn liên hệ kỹ thuật.
    Chỉ hiện 1 lần duy nhất (HKLM RunOnce), chỉ khi BCD hợp lệ (nếu BCD lỗi thì không hiện — xử lý tay trước).

Mỗi bước chạy trong try/catch riêng — lỗi 1 bước được ghi vào log và bỏ qua, các bước sau vẫn chạy tiếp.

Log: `C:\WinAuto\logs\postinstall-<thời gian>.log` và `firstlogon.log`.

---

## 7. Hủy / phục hồi

| Tình huống | Cách xử lý |
|---|---|
| Đã bấm `BẮT ĐẦU CÀI ĐẶT`, đang đếm ngược 20s | `shutdown /a` |
| Đã tạo boot entry nhưng chưa khởi động lại | `bcdedit /delete {GUID} /f` (GUID in trong log; hoặc xem `bcdedit /enum all` mục "WinAuto Setup"). Xóa cả device options: `bcdedit /delete {GUID-options} /f`. |
| Đang ở màn hình xác nhận trong WinPE (chưa bấm cài) | Bấm **Hủy** → máy khởi động lại Windows cũ, không mất dữ liệu. |
| Sau khi format + áp dụng image, BCD không hợp lệ | WinPE hiển thị **"BCD KHÔNG HỢP LỆ — NGUY HIỂM"** và **không tự reboot**. Không tắt máy — gọi kỹ thuật viên xử lý thủ công (hoặc bấm **"Thử lại từ đầu"** để chạy lại từ đầu — sẽ format lại). |
| Vào Windows mới rồi thấy màn "Nhật ký cài đặt" có dòng ERR đỏ về BCD | Vẫn boot bình thường — vì tab "Nhật ký" của tool có chức năng kiểm tra+tự sửa BCD (2 tầng). Nếu thấy ERR về BCD nghĩa là tầng WinPE đã sửa được (hoặc gọi kỹ thuật). |
| Đã bấm cài và WinPE đang chạy | **Không có nút Hủy** trong quá trình cài. Muốn dừng chỉ còn cách ép reboot/nút nguồn. |
| WinPE lỗi giữa chừng | Màn hình lỗi → **Khởi động lại**. Nếu lỗi trước bước "Áp dụng image" thì Windows cũ vẫn còn nguyên; nếu đã qua bước format+áp dụng thì phân vùng đích là Windows mới (chưa boot được vì bcdboot chưa chạy). |
| Đã qua format + apply image rồi ép reboot | Phân vùng đích là Windows mới (chưa cấu hình xong). Vì đích = chính C: nên BCD cũ trỏ đúng vào C: → máy boot vào Windows mới dở dang (OOBE chạy, driver chạy, phần mềm/CTT có thể bị bỏ qua). **Không được xem là hoàn tất** — chạy lại tool hoặc hoàn tất tay. |
| Muốn dọn sạch | Xóa thư mục `WinAuto` trên vùng đệm (hoặc xóa phân vùng `WINAUTO_STAGE` bằng Disk Management). |

---

## 8. Cảnh báo quan trọng

- **MẤT DỮ LIỆU**: phân vùng đích bị **format**. Hãy backup dữ liệu quan trọng ra ổ khác / cloud trước.
- **Mật khẩu auto-logon lưu plaintext** trong `unattend.xml` (`C:\Windows\Panther\unattend.xml`) và
  trong registry `Winlogon\DefaultPassword`. Sau khi cài xong, nên đổi mật khẩu hoặc tắt auto-logon
  (`netplwiz`). Công cụ xóa `C:\WinAuto\config.json` (chứa mật khẩu) sau khi chạy xong.
- **Đừng tắt máy / rút điện** trong khi: copy image, áp dụng image, giải mã BitLocker. Mất điện lúc áp dụng
  thì Windows mới hỏng, phải làm lại.
- Công cụ **không** phá cấu trúc phân vùng hiện có (không tạo lại ESP/MSR). Máy cần có ESP (UEFI) hoặc
  phân vùng System Active (BIOS) hợp lệ. Nếu công cụ không tìm thấy → báo lỗi và dừng.
- **Không** hỗ trợ: cài Windows 32-bit, máy dùng RAID/Storage Spaces đặc biệt, ổ đích có nhiều phân vùng
  ẩn sau nó (khi phải tạo vùng đệm).
- Nếu máy **đang** chạy chính phân vùng sẽ format: sau khi khởi động lại không còn đường lui (Windows cũ bị xóa).
  Hãy chắc chắn đã backup.
- WinRE của máy hỏng và không có WinRE trong image → công cụ sẽ báo lỗi ở bước tạo WinPE.
  Có thể tự sửa trước ở tab **5. WinRE**.

---

## 9. Xuất bản 1 file

```
powershell -NoProfile -ExecutionPolicy Bypass -File build\Build.ps1
```

Tạo ra:
- `dist\WinAuto.ps1` — 1 file duy nhất (payload + thư viện nhúng base64)
- `dist\WinAuto.cmd` — launcher
- `WinAuto-v1.0.18.zip` — để gửi qua mạng

Chỉ cần gửi **1 file `WinAuto.ps1`** (kèm `WinAuto.cmd` cho tiện) là đủ.

---

## 10. Kiểm tra trước khi dùng

```
powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\SelfTest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\SmokeTest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\BuildTest.ps1
```

- `SelfTest`: cú pháp, XAML, JSON, `unattend.xml`, đọc WIM thật (tạo wim tạm), JScript của HTA, các hàm hệ thống.
- `SmokeTest`: nạp giao diện thật (không hiển thị), build config, không format / không tạo boot entry.
- `BuildTest`: chạy `dist\WinAuto.ps1` (chế độ 1 file) không hiển thị, kiểm tra thư viện + payload nhúng và runspace nền.

Cả 3 đều **không thay đổi gì trên máy**.

---

## 11. Cấu trúc thư mục

```
WinAuto.cmd                 launcher
src\WinAuto.ps1             entry point (GUI)
src\lib\00-Util.ps1         log, progress, JSON, tiện ích
src\lib\10-Source.ps1       đọc ISO/WIM/ESD không mount
src\lib\20-Backup.ps1       driver, Wi-Fi, danh sách app/bloat
src\lib\30-WinRE.ps1        kiểm tra / sửa WinRE
src\lib\40-BitLocker.ps1    tắt BitLocker + lưu recovery key
src\lib\50-Staging.ps1      vùng đệm, tạo WinPE, BCD
src\lib\60-Unattend.ps1     unattend.xml, tên máy/user, HTA runtime
src\lib\70-Deploy.ps1       điều phối toàn bộ
src\lib\75-Irst.ps1         Intel IRST/VMD: detect + xuất driver
src\lib\80-Ui.ps1           giao diện WPF (sáng, tiếng Việt có dấu)
payload\peui.hta            GUI WinPE (có %)
payload\pe-setup.cmd        dự phòng nếu WinPE không có HTA
payload\postinstall.ps1     tự động hóa sau khi cài
payload\firstlogon.cmd      gọi postinstall ẩn
payload\SetupComplete.cmd   chạy trước OOBE
payload\apps.json           danh sách phần mềm
payload\bloat.json          danh sách bloatware
payload\ctt.json            cấu hình ChristITSToolbox
build\Build.ps1             đóng gói 1 file
tests\SelfTest.ps1          kiểm tra tĩnh
tests\SmokeTest.ps1         kiểm tra giao diện
tests\BuildTest.ps1         kiểm tra file build 1 file
```

---

## 12. Intel IRST / VMD (thế hệ 10+)

Các máy **Intel Core đời 10 trở lên** (Ice Lake 10xx, Tiger Lake 11xx, Alder Lake 12xx, Raptor Lake 13xx,
Core Ultra…) thường bật **VMD** (Volume Management Device) → ổ NVMe sẽ "tàng hình" với bản cài Windows
mới nếu thiếu driver **IRST** (Intel Rapid Storage Technology) → Windows vừa cài xong không boot được.

Công cụ xử lý **tự động - không cần internet, không cần USB:**

1. **Kiểm tra** ở tab **2. Cấu hình** / **Kiểm tra hệ thống**: nếu máy là Intel đời 10+ và có controller
   VMD/RST/RAID, dòng **IRST (VMD)** sẽ hiện `[CHÚ Ý]` — và chip dòng trạng thái sẽ thêm `IRST: cần`.
2. Khi bấm **BẮT ĐẦU CÀI ĐẶT**, công cụ đọc đúng controller máy đang boot, **xuất driver đó ra từ driver
   store** (`pnputil /export-driver`) vào `drivers\irst-genNN` trong vùng staging — khớp chính xác với máy,
   không đoán, không tải trên mạng.
3. Driver này được dùng ở 3 chỗ:
   - **WinPE**: thêm driver vào `winpe.wim` (`Add-WindowsDriver`) → WinPE nhìn thấy ổ NVMe.
   - **Windows mới**: nạp offline (`dism /Add-Driver`) ngay sau khi áp dụng image → lần boot đầu tiên thấy ổ.
   - **Postinstall**: cài lại qua `pnputil /add-driver` để chắc chắn.

Nếu máy không phải Intel hoặc Intel đời thấp hơn 10 và không có VMD → dòng IRST hiện `[ĐẠT]` và
không làm gì thêm. Máy AMD/khác hãng không bị ảnh hưởng.

Nếu máy cần IRST nhưng không xuất được driver (driver store bị hỏng), công cụ sẽ **cảnh báo rõ ràng** ở
nhật ký cài đặt; khi đó cần có Internet trên máy đích hoặc nạp driver VMD từ USB.

---

## 13. Nhật ký phiên bản

### v1.0.18 (18/11/2026) — Windows Search Delayed Start thay vì tắt
- Theo phản hồi "nhiều máy dùng Outlook nên không tắt Search được": **WSearch chuyển sang `AutomaticDelayedStart`** — vẫn bật đầy đủ cho Outlook / File Explorer; chỉ **không chạy ngay lúc boot**. Outlook mở sẽ tự kích hoạt indexer. Search vẫn mạnh như cũ.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.18`.

### v1.0.17 (18/11/2026) — tối ưu RAM cho máy yếu
- Tab 2 thêm dropdown **Tối ưu RAM**: `Không tối ưu` (mặc định) / **`4 GB — tối ưu nặng`** (Visual effects best performance + tắt SysMain + **WSearch Delayed Start** + tắt scheduled tasks telemetry) / **`8 GB — tối ưu nhẹ`** (Visual effects + scheduled tasks telemetry; giữ SysMain/Search).
- Scheduled tasks telemetry được tắt an toàn: chỉ áp cho task tìm thấy/phù hợp (`Application Experience`, `Customer Experience Improvement Program`); task nào trên Win11 không có → tự bỏ qua, không lỗi.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.17`.

### v1.0.16 (18/11/2026) — icon "Devices and Printers" chuẩn máy
- **Shortcut "Devices and Printers"** trước đây dùng `DeviceCenter.dll,-1000` (biểu tượng trắng/missing), nay đặt đúng **`DeviceCenter.dll,0`** — chính là biểu tượng printer trong Control Panel → Devices and Printers.
- Tool **tự xóa shortcut cũ** trước khi tạo shortcut mới (đảm bảo luôn dùng icon đúng, không bị trùng – không bị kẹt icon cũ trên máy khách).
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.16`.

### v1.0.15 (18/11/2026) — rút ngắn đếm ngược chuẩn bị cài
- Đếm ngược trước khi reboot (sau khi chuẩn bị bộ cài xong) rút từ **60s → 20s** — áp cho cả thanh trạng thái, tiêu đề cửa sổ, nút hủy `shutdown /a`.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.15`.

### v1.0.14 (18/11/2026) — Wi-Fi tự kết nối + Desktop icons theo hình
- **Wi-Fi (Win10/Win11)**: tự tìm tên interface (không hardcode `"Wi-Fi"`), bật `WlanSvc`, bật adapter nếu bị tắt, import profile, connect lại SSID cũ, kiểm tra kết nối **locale-insensitive** (vi/en đều nhận), log rõ từng bước. Sửa lỗi `interface="Wi-Fi"` làm toàn bộ bước này vô dụng trên máy có tên adapter khác.
- **Desktop icon settings**: This PC + Control Panel (2 CLSID: classic + Win11) + Network + Recycle Bin = bật (native icon, registry `HideDesktopIcons`, cả HKCU + HKU\.DEFAULT); User's Files = tắt — đúng như hình.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.14`.

### v1.0.13 (18/11/2026) — UX tìm kiếm gọn gàng
- Sau khi bấm **thêm** một phần mềm từ kết quả tìm kiếm: ô tìm được xóa sạch và **bảng kết quả tự thu gọn** (trước đây cứ mở trơ trơ).
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.13`.

### v1.0.12 (18/11/2026) — nút "Đặt làm mặc định" + sửa lỗi mất danh sách trên máy mới
- Tab 3 thêm nút **Đặt làm mặc định**: lưu danh sách đang tick thành mặc định cho các lần cài sau — ghi ra **cả** `%APPDATA%\WinAuto\apps.json` **lẫn** `default-apps.json` ngay trong thư mục tool (copy tool sang máy khác vẫn giữ mặc định).
- **Sửa lỗi tiềm ẩn**: `Get-WaDefaultApps`/`Get-WaDefaultBloat` trước đây được gọi nhưng chưa từng được định nghĩa → máy mới tinh (chưa từng tick) sẽ lỗi khi mở tool. Giờ hai hàm này được định nghĩa đúng (đọc từ payload nhúng, fallback sang file trong thư mục `payload\`), và danh sách mặc định lấy theo thứ tự: `%APPDATA%\WinAuto\apps.json` → `default-apps.json` trong thư mục tool → payload nhúng.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.12`.

### v1.0.11 (18/11/2026) — mặc định phần mềm theo danh sách đã tick
- **Danh sách mặc định của tool giờ = đúng danh sách bạn đang tick**: Google Chrome · 7-Zip · VCRedist ×2 (x64/x86) · UniKey · UltraViewer · WPS Office · Zalo · Foxit Reader · K-Lite Codec Full (bật sẵn) — các app còn lại giữ tắt, tích sau khi cần.
- Nguồn cài giữ nguyên theo danh sách của bạn (Zalo/Foxit/K-Lite/UltraViewer/WPS = <code>winget</code>).
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.11`.

### v1.0.10 (18/11/2026) — tắt Widgets (Win10/Win11) thật sự
- **Sửa lỗi "Consumer Features" báo OK nhưng không làm gì**: 2 policy HKLM thiếu key cha nên bị `catch { }` nuốt âm thầm. Nay tool tự tạo key cha (`HKLM\SOFTWARE\Policies\Microsoft\Dsh` và `...\Windows\Windows Feeds`) rồi mới set policy.
- Thêm policy `HKLM\...\Dsh\AllowNewsAndInterests = 0` (News and Interests Win10 + Widgets Win11), `HKLM\...\Windows Feeds\EnableFeeds = 0`, và `HKCU\...\Explorer\Advanced\TaskbarDa = 0` (ẩn nút Widgets trên taskbar) + Copilot policy, tất cả được log rõ kết quả.
- **Thêm mục bloatware `Widgets (Win11)`** (`MicrosoftWindows.Client.WebExperiences`, mặc định tick): postinstall gỡ cả provisioned lẫn installed package — tắt hẳn Widgets trên Win11. Trên Win10 không có package này → tự bỏ qua, không lỗi.
- Máy Win10/Win11 hay Win10 sẽ có Widgets tắt bằng policy; nếu muốn gỡ luôn package thì để tick mặc định.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.10`.

### v1.0.9 (17/11/2026) — mặc định an toàn + khôi phục v1.0.7
- **Sửa lỗi v1.0.8 bị rollback nhầm**: bản 1.0.8 được đóng gói từ nguồn cũ → **mất dropdown Bộ gõ**, bấm BẮT ĐẦU CÀI ĐẶT sẽ báo lỗi cấu hình. v1.0.9 khôi phục đầy đủ và thêm phần bên dưới.
- **Mặc định mới** (vẫn đổi được tất cả): Ngôn ngữ = **English · United States**, Múi giờ = **UTC+7 · Hà Nội / TP.HCM**, Bộ gõ = **English (US)**, Ngày giờ = **dd/MM/yyyy · 12 giờ (AM/PM)**.
- Tab 2 thêm dropdown **Ngày giờ**: `dd/MM/yyyy · 12 giờ (AM/PM)` (mặc định) / `dd/MM/yyyy · 24 giờ` / `M/d/yyyy · 12 giờ (US)` / `Tự động theo ngôn ngữ` — postinstall ghi `HKCU\Control Panel\International`.
- Danh sách app tự sắp xếp (tính năng của v1.0.8, nay được giữ lại): mục đã tick lên trên, chưa tick xuống dưới.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.9`.

### v1.0.7 (17/11/2026) — chọn bộ gõ
- Tab 2 thêm dropdown **Bộ gõ**: `English (US)` (**mặc định**) / `Tiếng Việt — Telex` / `Tiếng Việt — VNI` / `Tự động theo ngôn ngữ`.
- unattend.xml giờ nhận đúng bộ gõ đã chọn (`InputLocale`) — trước đây luôn ghi cứng `en-US` nhưng TZ vẫn cố định SE Asia; giờ **TimeZone cũng theo dropdown Múi giờ** (không còn cố định).
- Postinstall áp bộ gõ bằng `Set-WinUserLanguageList` với InputMethodTip tương ứng; nếu ảnh Windows thiếu gói vi → tự lui về bàn phím US + log WARN.
- Config mới: `inputMethod` trong `config.json`.

### v1.0.6 (17/11/2026) — icon hệ thống đúng chuẩn + chống trùng
- **This PC / Control Panel / Network**: dùng toggle hệ thống `HideDesktopIcons\NewStartPanel` = 0 → Windows tự vẽ **icon hệ thống thật** cho user hiện tại (không shortcut, không trùng, F5/đăng nhập lại là hiện).
- **Devices and Printers**: chỉ 1 shortcut trên Public Desktop (icon `DeviceCenter.dll`) — Windows không có toggle cho icon này nên shortcut là bắt buộc.
- **Sửa gốc nhân đôi icon**: trước đây tool tạo shortcut ở **cả** Public Desktop **lẫn** Desktop của user → mỗi icon hiện 2 lần với user hiện tại. Giờ mọi shortcut tool tạo (Devices and Printers, UniKey/EVKey, nhật ký cài đặt, báo cáo bàn giao) chỉ còn tạo trên **Public Desktop** → mỗi user thấy đúng 1 lần.

### v1.0.5 (17/11/2026) — gọn tab Phần mềm
- **Bỏ hàng “Mã winget / Tên hiển thị / Thêm”** — thừa, đã có ô **Tìm trên winget + Store** để thêm app.
- Nút **Khôi phục mặc định** dời xuống dòng nút dưới (cùng Lưu danh sách / Kiểm tra id).
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.5`.

### v1.0.4 (17/11/2026) — WPS Office: chặn auto-update
- Thêm tuỳ chọn **"Chặn WPS Office ra mạng (không cho auto-update)"** (mặc định BẬT): sau bước cài phần mềm,
  postinstall quét thư mục `Kingsoft` trong cả 3 vị trí cài điển hình và tạo firewall-rule chặn **outbound** cho mọi exe — WPS không update, không gọi về mạng nhưng vẫn soạn thảo bình thường (offline).
- Danh sách phần mềm mặc định thêm **WPS Office** (`Kingsoft.WPSOffice`) — mặc định **chưa tick**; tick ở tab 3 để cài khi thiết lập máy.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.4`.

### v1.0.3 (17/11/2026) — icon hệ thống ra Desktop
- Thêm tuỳ chọn **"Đưa icon hệ thống ra Desktop"** (mặc định BẬT): postinstall tạo 4 shortcut trên Desktop
  (cả Public Desktop lẫn Desktop user hiện tại) — **This PC**, **Control Panel**, **Network**, **Devices and Printers**,
  target `explorer.exe shell:::{CLSID}`, icon hệ thống chuẩn.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.3`.

### v1.0.2 (17/11/2026) — tab Phần mềm: Lưu + Sửa + Kiểm tra id
- Thêm nút **Lưu danh sách** (lưu thủ công `apps.json`; vẫn tự lưu khi tick/đổi nguồn như trước).
- Thêm nút **Kiểm tra id (winget/Store)**: quét toàn bộ id trong danh sách — mỗi app báo `[OK]` / `[KHÔNG TÌM THẤY]`
  cho cả 2 nguồn winget và msstore (chính là lỗi id `UltraViewer.UltraViewer` / `Zalo.Zalo` bị catalog đổi tên — `0x8A150014`).
- Mỗi dòng phần mềm có nút **Sửa**: sửa id / tên hiển thị / nguồn ngay trong tool (popup, không cần sửa JSON tay).
- Chi tiết từng dòng [OK]/[KHÔNG TÌM THẤY] được ghi vào tab 6. Nhật ký; nếu có id lỗi tool sẽ chỉ cách bấm "Sửa" để đổi id.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.2`.

### v1.0.1 (17/11/2026) — sửa lỗi cài phần mềm + BCD
- **Sửa lỗi winget không cài được dù máy có mạng**: App Installer mới nhất bắt buộc có framework
  `Microsoft.WindowsAppRuntime.1.8` (và VCLibs >= 14.0.33519.0) — máy Windows 10 mới cài thiếu cả 2.
  Tool giờ tự tải + cài 2 dependency này trước khi cài App Installer (fallback tải từ NuGet;
  log rõ từng bước `Dep OK/FAIL`, trước đây lỗi bị nuốt im lặng).
- **Sửa lỗi `Invoke-WaBcdRepair` is not recognized** (lỗi `[ERR]` ở bước BCD của postinstall):
  nhúng trực tiếp 4 hàm BCD (`Test-WaUefi`, `Get-WaBootEspLetter`, `Test-WaBcdStoreUefi`, `Invoke-WaBcdRepair`) vào postinstall.
- **Danh sách ứng dụng mặc định**: cập nhật id theo winget catalog mới — `UltraViewer.UltraViewer` → `DucFabulous.UltraViewer`,
  `Zalo.Zalo` → `VNGCorp.Zalo` (catalog đổi publisher id → máy báo `0x8A150014` = không tìm thấy gói, app bị bỏ qua).
- Sửa nhỏ: bộ lọc dependency x64 thả nhầm thư mục `x64` vào danh sách (WARN giả `Dep FAIL: x64`); thêm `-File`.
- Phiên bản hiển thị trong tool/log: `WaVersion = 1.0.1`.

### v1.0.0 — bản đầu tiên
