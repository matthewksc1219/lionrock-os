# LionRock OS 公開測試版安全審計 Audit (2026-12-23)

## 發現同處理 Findings & actions
- root 同 hkuser 原有已知密碼 hash（原型預設）→ 兩者密碼已鎖定（shadow `!`），無已知特權密碼。Root and hkuser had known prototype password hashes; both now locked (`!`). No known privileged password.
- Live 登入行為：SDDM 自動登入 hkuser（無密碼）。live-config 開機時加 NOPASSWD sudo（/etc/sudoers.d/live，開機時產生，唔係燒入 ISO）——即 Live 環境任何用到部機嘅人都有管理員權限，呢個係 Live 試用嘅設計，唔好開啟遠端登入。安裝後請用安裝程式建立自己帳戶，並刪除/停用 hkuser 同自動登入（安裝流程未實測，見 RELEASE-NOTES）。
  Live behaviour: SDDM autologin as hkuser (no password); live-config adds passwordless sudo at boot (generated, not baked in). Anyone with physical access to the Live session is admin — do not enable remote login. After installing, use your own account and remove/disable hkuser + autologin (install flow not yet tested).
- SSH：無 openssh-server、無 host keys。No SSH server, no host keys.
- machine-id：/etc/machine-id 為空；/var/lib/dbus/machine-id 原有固定值 → 已改為指向 /etc/machine-id 嘅 symlink，開機生成。machine-id empty/generated per machine.
- ssl-cert snakeoil 私鑰原已燒入（所有安裝共用）→ 已移除私鑰同證書，加 lionrock-ssl-cert.service 首次開機逐機生成。Shared snakeoil key removed; per-machine generation on first boot.
- 個人資料/密鑰掃描：etc/home/root/usr/local 無 Matthew/電郵/API key/私鑰命中（CA 證書同 sane 設定檔屬正常套件檔案）。No personal data or secrets found.
- 日誌/快取：var/log 已清空、journal 清除、apt lists/cache 移除。Logs and apt caches cleared.
- 網絡連線設定：無預存 Wi-Fi/連線。No stored network connections.
- 安裝入口：桌面「安裝到硬盤」原為 0-byte 壞檔 → 已修復為 .desktop，經 hkos-install（Live sudo）啟動 Calamares，避免 pkexec 密碼提示。Broken 0-byte install entry fixed.

## 未驗證 Not verified
- Calamares 實際安裝、安裝後 hkuser/自動登入去留、真機、Hyper-V/VMware/VirtualBox。
