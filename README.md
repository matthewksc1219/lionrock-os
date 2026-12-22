# 獅山 OS / LionRock OS

> **狀態 Status：原型 ISO 0.1 已建成並完成初步開機驗證，尚未公開下載。Prototype ISO 0.1 built and boot-checked; not yet available for public download.**
> 名稱已定為獅山 OS / LionRock OS；商標查核與最終授權仍待完成，不聲稱已註冊。Name chosen; trademark checks and final licence still pending — no registration claimed.

## 繁體中文（香港）

獅山 OS是一個為香港舊電腦續命而設計的作業系統原型：

- **一般舊機用戶優先**：Windows 10 舊電腦、舊手提電腦、Windows 平板／2-in-1
- **通用 ISO**：一套映像對應不同品牌，預載常見 Wi-Fi／顯示／藍牙／音訊 firmware
- **Live 試用後安裝**：USB 開機先試用，不改硬盤；滿意才安裝到硬盤，可雙系統
- **自動驅動中心**：首次開機偵測硬件，只從可信簽署來源搜尋及安裝驅動／firmware
- **香港化中英雙語**：繁體中文（香港）＋ English，倉頡／速成／粵拼／普通話拼音
- **Windows 軟件**：Wine 輕量模式運行部分 `.exe`／`.msi`；完整 Windows 虛擬機模式為第二階段，需自備授權
- **安全中心**：防火牆、安全更新、沙盒、Wine 隔離、防騙提示；endpoint 三層（家庭免費／學校教會管理／公司 EDR 授權）
- **裝機後清單**：首次開機勾選必裝軟件，按硬件建議輕量／標準／完整包

限制要講清楚：不能保證所有 Windows 軟件或硬件 100% 相容；iPad 不能安裝為主系統；Android 平板只能逐型號實驗支援；32-bit-only 電腦不在第一版主線。

## English

LionRock OS is a prototype operating system designed to give Hong Kong's old computers a second life:

- **General old-PC users first**: Windows 10-era desktops, laptops and Windows tablets / 2-in-1s
- **One universal ISO** with common Wi-Fi / graphics / Bluetooth / audio firmware preloaded
- **Try before you install**: boot live from USB without touching your disk, then install (dual-boot supported)
- **Automatic driver centre**: detects hardware on first boot and installs drivers/firmware only from trusted signed sources
- **Hong Kong bilingual**: Traditional Chinese (Hong Kong) + English; Cangjie / Quick / Jyutping / Pinyin input
- **Windows software**: Wine for some `.exe` / `.msi` apps; full Windows VM mode is phase two and needs your own licence
- **Security centre**: firewall, signed updates, sandboxing, Wine isolation, anti-scam prompts; three endpoint tiers (home free / school & church managed / company EDR licence)
- **Post-install checklist**: pick essential software on first boot, with light / standard / full bundles by hardware

Honest limits: no guarantee that every Windows app or device works; iPad cannot run it as a main OS; Android tablets are per-model experimental only; 32-bit-only PCs are out of scope for v1.

## 文件 Docs

- [產品概覽 Overview](docs/overview.md)
- [硬件與平板 Hardware & tablets](docs/hardware.md)
- [驅動中心 Driver centre](docs/drivers.md)
- [安全與 Endpoint Security & endpoint](docs/security.md)
- [常見問題 FAQ](docs/faq.md)
- [原型狀態 Prototype status](docs/prototype-status.md)
- [路線圖 Roadmap](docs/roadmap.md)
- [產品網站 Website](website/index.html)

## 授權 Licence

待定，見 [LICENSE](LICENSE)。To be decided — see [LICENSE](LICENSE).
