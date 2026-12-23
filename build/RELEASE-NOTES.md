# 獅山 OS LionRock OS 0.1 公開測試版 Public Test Release

舊機有獅山精神，繼續行。 / Keep old computers going.

## ⚠️ 測試版警告 Prototype warnings
- 呢個係**公開測試版**，唔係正式版。請先用 USB Live 試用，唔好直接安裝喺有重要資料嘅電腦；安裝前必須備份。
  This is a **public test build**, not a final release. Try it Live from USB first; do not install on a machine with important data without a backup.
- 商標查核同項目最終授權未完成，名稱不聲稱已註冊。Trademark checks and final project licence are pending; the name is not claimed as registered.
- Secure Boot 未簽署：部份電腦要喺 BIOS/UEFI 停用 Secure Boot 先開到機。Secure Boot is unsigned; some PCs need it disabled in BIOS/UEFI.
- Live 登入：自動登入 hkuser（無密碼），Live 環境有免密碼管理員權限；任何用到部機嘅人都係管理員，唔好開啟遠端登入。安裝後請用自己帳戶，並刪除/停用 hkuser 同自動登入。
  Live login: autologin as hkuser (no password) with passwordless admin in the Live session only. Anyone with physical access is admin; do not enable remote login. After installing, use your own account and remove/disable hkuser and autologin.

## 內容 Contents
Debian 13 + KDE Plasma 6.3 + Calamares 3.3.14；繁體中文（香港）+ English；倉頡/速成/粵拼/拼音（Fcitx5）；Firefox ESR、LibreOffice、Wine 10（部分 Windows 軟件，唔保證全部行到）；預載 Intel/Realtek/Broadcom/Atheros Wi-Fi、AMD 顯示、音訊等 firmware；驅動中心、安全中心、簡易模式。
Debian 13 + KDE Plasma 6.3 + Calamares 3.3.14; Traditional Chinese (HK) + English; Cangjie/Quick/Jyutping/Pinyin (Fcitx5); Firefox ESR, LibreOffice, Wine 10 (some Windows apps, not guaranteed); preloaded Wi-Fi/graphics/audio firmware; driver centre, security centre, simple mode.

## 已驗證 Verified
- 本地原型 ISO（同一套件清單同 overlay）開機（QEMU 無 KVM 純模擬，2GB RAM）去到 KDE 桌面截圖驗證；CI 建置版本另有 QEMU serial log 去到 graphical.target/SDDM 檢查同截圖，結果見 Release 附件 qemu-serial.log / qemu-screenshot.ppm。CI ISO 同本地 ISO 位元組唔同（套件版本隨 Debian 更新），驗證層級以 CI 附件為準。
  Local prototype (same package list + overlay) booted to the KDE desktop in QEMU (screenshot-verified). The CI-built ISO is additionally checked in QEMU (serial log to graphical.target/SDDM + screenshot, attached to the release). CI and local ISOs are not byte-identical; judge verification by the CI attachments.
- ISO 大小細過 2GiB，可單檔放 GitHub Release；SHA256 見 SHA256SUMS.txt。Under 2GiB single file; SHA256 in SHA256SUMS.txt.
- 安全審計：預設密碼已鎖定、無 SSH host keys、machine-id 逐機生成、共用 snakeoil 私鑰已移除（見 AUDIT.md）。

## 未驗證 / 已知問題 Unverified / known issues
- Calamares 實際安裝到硬盤未實測；安裝後 hkuser/自動登入去留未驗證。Calamares install to disk NOT tested.
- 真舊機、Fujitsu/其他平板（觸控/筆/相機/旋轉）、Hyper-V、VMware、VirtualBox 未實測。Real old PCs, tablets, Hyper-V/VMware/VirtualBox NOT tested.
- Fcitx 會彈 Wayland 設定提示；中文輸入未真人打字驗證。Fcitx shows a Wayland configuration notice; typing not human-verified.
- NVIDIA 專有驅動不預裝（防黑屏），要用安全顯示模式/驅動中心處理。NVIDIA proprietary driver not preinstalled.
- Windows .exe/.inf 驅動一般不能用於 Linux；相機/指紋/特殊平板功能可能不支援。
- 支援期未正式公佈（方向跟 Debian 13）；授權清單見 LICENCES.md 同 package-list.txt。

## 使用方法 How to try
1. 下載 ISO，核對 SHA256。Download and verify SHA256.
2. 用 Ventoy / Rufus / balenaEtcher 寫入 USB（會清除 USB 資料）。Write to USB (erases the USB).
3. USB 開機，揀「試用 Try」——不改硬盤。Boot from USB, choose Try (does not modify the disk).
4. 試 Wi-Fi、音訊、打印、輸入法同驅動中心報告；滿意先考慮安裝，安裝前備份。Test hardware first; back up before any install.
