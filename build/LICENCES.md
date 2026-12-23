# 授權清單摘要 Licence inventory summary

- 基礎：Debian 13 (trixie) amd64，套件來自 Debian 官方庫（main / non-free-firmware）。完整套件清單見 package-list.txt（1,700 個套件）；每個套件嘅版權/授權全文保留喺系統 /usr/share/doc/<套件>/copyright。
  Base: Debian 13 amd64 from official Debian repositories. Full list in package-list.txt; per-package copyright/licence texts retained in /usr/share/doc/<package>/copyright.
- 主要軟件：Linux kernel 6.12 (GPL-2.0)、KDE Plasma 6.3 (GPL/LGPL)、SDDM、Calamares 3.3.14 (GPL-3.0)、Firefox ESR (MPL-2.0)、LibreOffice (MPL-2.0/LGPL)、Wine 10 (LGPL-2.1)、Fcitx5 (LGPL/GPL)、Noto CJK 字體 (SIL OFL)。
- Firmware（Debian non-free-firmware 分類，各廠商專有授權，只准以 firmware 形式再分發）：firmware-iwlwifi (Intel)、firmware-realtek、firmware-brcm80211 (Broadcom)、firmware-atheros (Qualcomm Atheros)、firmware-amd-graphics (AMD)、firmware-misc-nonfree、firmware-linux-nonfree、firmware-sof-signed、intel-microcode、amd64-microcode。詳情見各套件 copyright 檔。
- 獅山 OS 自家腳本（hkos-* 驅動/安全/硬件檢查等）：項目最終授權未定，商標查核未完成；「獅山 OS / LionRock OS」名稱不聲稱已註冊。Project licence and trademark checks are still pending; the name is not claimed as registered.
- Secure Boot：ISO 未簽署，部份電腦可能要喺 BIOS/UEFI 停用 Secure Boot 先開到機。Secure Boot unsigned.
