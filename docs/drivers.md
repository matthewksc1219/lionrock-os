# 驅動中心 Driver Centre

- ISO 預載常見 firmware：Intel／Realtek／Broadcom／Atheros Wi-Fi、AMD 顯示、藍牙、音訊、CPU microcode
- 首次開機自動偵測 PCI／USB／ACPI 硬件
- 只從 Debian 官方簽署軟件庫、`non-free-firmware`、fwupd／LVFS 安裝
- 專有驅動／核心模組先提示確認，安裝前記錄狀態可回退
- 逐項報告：正常／已修復／需重啟／不支援／未測試

限制：Windows `.exe`／`.inf` 驅動一般不能直接用於 Linux；相機、指紋、筆壓感等可能逐型號不同。

The driver centre preloads common firmware, detects hardware on first boot,
and installs only from trusted signed sources, with rollback and honest
per-item status reporting.
