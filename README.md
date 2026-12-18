# Lenovo ThinkPad X280 — Arch Linux & Hyprland Setup

Repository di backup, configurazione e documentazione tecnica per **Lenovo ThinkPad X280 (Type 20KE)** con **Arch Linux**, kernel **XanMod**, e ambiente desktop Wayland basato su **Hyprland** e **Waybar**.

---

## 💻 Specifiche Hardware di Riferimento

| Componente | Specifiche / Note |
|---|---|
| **Dispositivo** | Lenovo ThinkPad X280 (`20KES9WF00`) |
| **Processore** | Intel Core 8th Gen (Kaby Lake-R, es. i5-8250U / i7-8550U) |
| **Scheda Grafica** | Intel UHD Graphics 620 (`i915`) |
| **Display** | 12.5" IPS Full HD (1920x1080) — Calibrato con profilo ICC dedicato |
| **Audio** | Realtek ALC257 (`snd-hda-intel` ottimizzato con codec Lenovo) |
| **Rete / Wi-Fi** | Intel Dual Band Wireless-AC 8265 (`iwlwifi` / `iwlmvm`) |
| **Input** | Tastiera ThinkPad retroilluminata, TrackPoint, ClickPad multitouch |
| **Kernel** | `linux-xanmod` (`x64v3`) / Linux standard con bootloader `systemd-boot` |

---

## 🗂️ Struttura del Repository

```text
Thinkpad-x280/
├── README.md                           # Questa documentazione
├── etc/
│   ├── greetd/                         # Display manager greetd (autologin continuo Hyprland)
│   ├── modprobe.d/                     # Moduli kernel, parametri driver e blacklist
│   ├── udev/rules.d/                   # Regole udev (lid switch, webcam, autosuspend USB)
│   ├── tlp.d/                          # Gestione energetica TLP e soglie batteria
│   └── system/                         # Configurazioni di sistema e boot
│       ├── boot/                       # systemd-boot (loader.conf, voci arch / xanmod)
│       ├── mkinitcpio.conf             # Initramfs ottimizzato (lz4, moduli i915 nvme)
│       ├── pacman.conf                 # Configurazione repository e opzioni pacman
│       ├── sudoers                     # Regole privilegi
│       └── kernel_x280.config          # Configurazione kernel personalizzato per X280
├── dotfiles/
│   ├── hypr/                           # Hyprland compositor (Lua config, hypridle, hyprlock, hyprsunset)
│   ├── waybar/                         # Waybar status bar (config, stili, script)
│   ├── zsh/                            # Shell ZSH (.zshrc, alias, prompt)
│   └── config/                         # Configurazioni app utente (kitty, mpv, mako, mimeapps, yay)
├── scripts/
│   ├── battery/                        # Script monitoraggio e alert stato batteria
│   ├── streaming/                      # Script dirette PIP mpv (skytg24, telemia, bugalalla)
│   ├── system/                         # Script manutenzione (update.sh, fix vari)
│   └── wayland/                        # Overlay wob (volume, luminosità) e display control
├── packages/                           # Liste pacchetti ufficiali e AUR installati
└── assets/
    ├── icc/                            # Profilo colore ICC calibrato per display X280
    └── wallpapers/                     # Sfondi desktop
```

---

## ⚙️ Dettagli delle Ottimizzazioni

### 1. Risparmio Energetico e Batteria (`etc/tlp.d/`)
I ThinkPad dispongono di controller di carica avanzati supportati dal kernel. Le soglie impostate preservano le celle al litio dall'usura prematura:
- **`00-thresholds.conf`**: Imposta soglia di avvio ricarica a **75%** e arresto a **80%** (`START_CHARGE_THRESH_BAT0=75`, `STOP_CHARGE_THRESH_BAT0=80`). Se collegato alla corrente, il portatile alimenta il sistema senza mantenere la batteria al 100%.
- **`10-battery.conf`**: Quando scollegato dalla rete, imposta il governor della CPU su `powersave`, `balance_power`, disabilita il boost termico (`CPU_BOOST=0`) e abilita `PCIE_ASPM` e runtime power management.
- **`20-ac.conf`**: Sotto alimentazione AC, il sistema passa al profilo prestazioni massime (`balance_performance`, CPU boost e `CPU_HWP_DYN_BOOST` attivi, risparmio energetico bus disattivato per latenza minima), affiancato da **`thermald`** per la gestione termica attiva DPTF/RAPL sotto carico prolungato.

### 2. Scheda Video e Display (`etc/modprobe.d/i915.conf` e Kernel Boot)
- **`enable_fbc=1`**: Attiva il *Framebuffer Compression* per ridurre i consumi energetici dello schermo.
- **`enable_psr=0`**: Disattiva il *Panel Self Refresh*, evitando il noto freeze/sfarfallio del display che affligge le GPU integrate Intel di 8ª generazione su Wayland.
- **`enable_dpcd_backlight=3`**: Abilita il controllo della luminosità nativo via DPCD.
- **Profilo ICC (`assets/icc/x280-lcd.icc`)**: Profilo colore ottimizzato per il pannello IPS AUO B125HAN02.2 con Black Point Compensation (BPC) per eliminare il black crush, abbinato al filtro luce blu nativo **`hyprsunset`** (`dotfiles/hypr/hyprsunset.conf`, CTM/gamma hardware senza overhead shader) gestito da `scripts/wayland/display-control` (attivabile con `Win + W` o clic su Waybar).
- **Gestione Monitor Esterni / TV 4K (`dotfiles/hypr/configs/monitors.lua`)**: Configurazione automatica con negoziazione dinamica della risoluzione (`preferred`, es. `3840x2160@60Hz` HDMI 2.0 su TV 4K Hisense) e scala HiDPI `2` per televisori 4K (43"–50") collegati via HDMI (`HDMI-A-1`/`HDMI-A-2`) o USB-C Thunderbolt (`DP-2`), isolando il profilo colore calibrato sul solo display integrato.
- **Clamshell Mode su Coperchio (`dotfiles/hypr/configs/binds.lua`)**: Gestione nativa in Hyprland Lua degli eventi `switch:on:Lid Switch` e `switch:off:Lid Switch`: alla chiusura del coperchio disattiva `eDP-1` (`hl.monitor({ output = "eDP-1", disabled = true })`) **solo se è collegato un monitor esterno** (liberando CRTC e risorse GPU sulla Intel HD 620), e alla riapertura ripristina `eDP-1` con scaling `1.25` e profilo ICC tramite `hyprctl reload`.

### 3. Audio ThinkPad ALC257 & Ottimizzazione Software DSP
I portatili ThinkPad con codec Realtek ALC257 soffrono tipicamente di volume percepito molto basso, audio gracchiante ad alto volume per risonanza della scocca e limitazioni fisiche degli altoparlanti da 1W:
- **Driver kernel (`etc/modprobe.d/thinkpad-audio-unified.conf`)**:
  - Forza `model=alc257-lenovo` sul driver `snd-hda-intel`.
  - Disabilita il power-save intermittente (`power_save=0`) che causava ritardi e click/pop all'attivazione del flusso audio.
  - Corregge l'allineamento buffer (`position_fix=1`) per prevenire xrun/desync audio.
- **PipeWire Smart Filter EQ (`dotfiles/config/pipewire/pipewire.conf.d/10-thinkpad-x280-eq.conf`)**:
  - Catena filtri dedicata agli altoparlanti integrati (passa-alto a 95 Hz + boost moderati su calore 250 Hz, dialoghi 1.8 kHz e chiarezza 6.5 kHz).
  - Configurata come **WirePlumber Smart Filter** (`filter.smart = true`, mirata esclusivamente a `alsa_output.pci-0000_00_1f.3.analog-stereo`): in questo modo l'audio verso TV 4K / HDMI (`hdmi-stereo`) bypassa automaticamente l'equalizzatore del portatile senza tagliare i bassi, mentre l'EQ si riattiva in automatico scollegando il cavo HDMI.
- **MPV (`dotfiles/config/mpv/`)**:
  - Filtri `dynaudnorm` + `highpass=f=120` in `mpv.conf` per livellamento dinamico automatico del parlato nei film/video (+12 dB max senza clipping).
  - Tasto rapido `n` in `input.conf` per commutare i filtri al volo quando si collegano cuffie.
- **Firefox Developer Edition (`dotfiles/firefox/user.js`)**:
  - Normalizzazione a `media.volume_scale = "1.0"` per eliminare la saturazione a onde quadre e distorsione digitale su YouTube e piattaforme streaming.

### 4. Regole Udev (`etc/udev/rules.d/`)
- **`99-hyprland-lid-dpms.rules`**: Spegne o riaccende automaticamente lo schermo tramite `hyprctl dispatch dpms off/on` quando il coperchio del ThinkPad viene chiuso o riaperto.
- **`99-webcam.rules`**: Imposta automaticamente frequenza anti-sfarfallio a 50Hz (`power_line_frequency=1`) e nitidezza della webcam interna Chicony.
- **`50-usb-powersave.rules`**: Gestisce il risparmio energetico del lettore schede Realtek USB integrato.

### 5. Bootloader Systemd-Boot & Avvio sotto i 10s (`etc/system/boot/`, `etc/system/fstab`)
Configurazione a caricamento rapido (**boot completo sotto i 10 secondi**, `systemd-analyze`: `4.243s` firmware + `357ms` loader + `560ms` kernel + `1.834s` initrd + `2.969s` userspace = **`9.965s`**, `graphical.target` in `2.368s`):
- **Parametri kernel (`xanmod-v3.conf`)**: `quiet loglevel=3 systemd.show_status=auto rd.udev.log_level=3 i915.enable_psr=0 i915.enable_dpcd_backlight=3 i915.enable_guc=2 8250.nr_uarts=0 tpm_tis.force=0 tpm_tis.interrupts=0 rootflags=noatime,commit=30 audit=0 nowatchdog`
- Riduce scritture su NVMe (`noatime,commit=30`), elimina porte seriali legacy non presenti (`8250.nr_uarts=0`), disattiva interrupt TPM e watchdog kernel per ridurre tempi di boot, cicli CPU e consumi.
- **Mount & Servizi**: `/boot` montato on-demand (`noauto,x-systemd.automount` in `etc/system/fstab`) e servizi di sistema ridotti all'essenziale (rimosso `proton-vpn-cli` / disabilitato `proton.VPN.service`, `tailscaled` avviato on-demand).

### 6. Dirette Streaming PIP (`scripts/streaming/`, `dotfiles/hypr/configs/`)
Gli alias/funzioni `skytg24`, `telemia` e `bugalalla` in `.zshrc` avviano le rispettive dirette (`mpv` / `streamlink`) in modalità Picture-in-Picture flottante in alto a destra (`560×315` in `950, 48`):
- **Regola Hyprland (`rules.lua`)**: Match diretto su `class = "^(mpv-pip)$"` (`--wayland-app-id=mpv-pip`) con `float = true`, opacità `1.0 override`, `no_blur = true` e `no_shadow = true`.
- **Fix sfarfallio terminale (`appearance.lua` + script)**: Per evitare il lampeggio trasparente di `kitty` dovuto allo swallow nativo verso una finestra figlio floating, gli script impostano il titolo del terminale a `noswallow` (escluso tramite `swallow_exception_regex = "^(fly-kitty|noswallow)$"`), parcheggiano la finestra `kitty` su `special:swallow` tramite `hyprctl dispatch` e la ripristinano automaticamente sul workspace originale alla chiusura di `mpv`.

### 7. Ecosistema Nativo Hyprland & Wayland (`dotfiles/hypr/`, `scripts/system/apply-wayland-migration.sh`)
Per ridurre i consumi di RAM/batteria sull'X280 ed eliminare dipendenze X11/XWayland e GTK/KDE ridondanti, i componenti di sessione sono unificati sullo stack nativo Hyprland (`hyprtoolkit` + `systemd --user`), mantenendo **Atril** (PDF) e **Nemo** (file manager GUI):
- **Autologin & Display Manager (`etc/greetd/config.toml`)**: `greetd` su `vt = 1` con `[default_session]` su `/usr/bin/start-hyprland` (autologin diretto al boot e riavvio automatico immediato della sessione dopo `SUPER + E` / `hyprshutdown` senza richiesta credenziali).
- **Servizi utente systemd (`systemctl --user`)**: `hyprpaper.service`, `hyprsunset.service`, `hyprpolkitagent.service` avviati automaticamente tramite `graphical-session.target` da `start-hyprland`.
- **Launcher & Appunti**: `rofi` 2.1.2 (Wayland nativo, `dotfiles/config/rofi/nord-card.rasi` ispirato a `snes19xx/surface-dots` con banner wallpaper, pillole circolari e selezione Nord + Electric Blue su `SUPER + D` / `SUPER + SHIFT + D`) e `cliphist` integrato in `rofi -dmenu` (`SUPER + V`).
- **Lockscreen**: `hyprlock` (`dotfiles/hypr/hyprlock.conf`, tema Nord + Electric Blue, blocco esclusivamente manuale con `SUPER + CTRL + L`; `hypridle.service` disabilitato).
- **Sessione, Audio, Screenshot e Media**: `hyprshutdown` (chiusura pulita dei client Wayland su `SUPER + E` / `Escape` / `Delete`), `hyprpwcenter` (mixer PipeWire da Waybar al posto di `pavucontrol`), `hyprshot` (`SUPER + Print` / `SUPER + SHIFT + Print` al posto di `grimblast-git`), `imv` (visualizzatore immagini Wayland nativo al posto di `feh`/`gthumb`) e scratchpad `Nota` unificato su `kitty` (`dotfiles/config/kitty/nota.conf` + `scripts/wayland/nota.sh`, rimuovendo `alacritty`).
- **Pulizia residui**: rimozione di `xiccd` (demone ICC X11), `gammastep`, `hyprshade`, `neofetch-git`, `connman` e `dhcpcd`.

### 8. Accesso Samba On-Click su Nemo (`dotfiles/config/gtk-3.0/bookmarks`, `scripts/system/setup-nemo-samba.sh`)
Per accedere rapidamente con un clic dalla barra laterale di **Nemo** ai server domestici (senza montaggio all'avvio in `fstab` e senza richieste ripetute di credenziali):
- **Segnalibri GTK-3.0 (`dotfiles/config/gtk-3.0/bookmarks`)**: include `PRODESK600` (`smb://192.168.1.118/home-prodesk/`) e `VORKE` (`smb://192.168.0.8/`).
- **Tuning client Samba (`dotfiles/smb/smb.conf` → `~/.smb/smb.conf`)**: forza `SMB2/SMB3`, cifratura `client smb encrypt = desired` e `TCP_NODELAY IPTOS_LOWDELAY` (~29–31 MiB/s su GVFS-SMB senza mai bloccare la GUI di Nemo quando ci si trova fuori dalla rete dei server).
- **Credenziali su GNOME Keyring (`scripts/system/setup-nemo-samba.sh`)**: utilizza `gvfs-smb` + `libsecret` (schema `org.gnome.keyring.NetworkPassword`) e imposta `org.gnome.system.smb workgroup = WORKGROUP`, compatibile con SMB2/SMB3 cifrato e firmato (`smb encrypt = required`, `server signing = mandatory`). Nessuna password è salvata nel repository: dopo un ripristino basta eseguire `setup-nemo-samba.sh`.

### 9. Jellyfin On-Demand con VA-API Intel (`etc/jellyfin/`)
Configurazione di **Jellyfin** adattata all'hardware Kaby Lake del ThinkPad X280 (Intel Core i5-7200U / HD Graphics 620), mantenendo `jellyfin.service` fermo e disabilitato di default:
- **Transcoding VA-API (`etc/jellyfin/encoding.xml` → `/etc/jellyfin/encoding.xml`)**: throttling abilitato (`EnableThrottling=true`, `ThrottleDelaySeconds=180`), decodifica hardware completa su `/dev/dri/renderD128` (`h264`, `hevc`, `mpeg2video`, `vc1`, `vp8`, `vp9` inclusi 10-bit HEVC e VP9), encoding hardware H.264 attivo e utente `jellyfin` nei gruppi `render` e `video`.
- **Rete locale (`etc/jellyfin/network.xml` → `/etc/jellyfin/network.xml`)**: subnet locali configurate per entrambe le LAN (`192.168.1.0/24`, `192.168.0.0/24`) e Tailscale (`100.64.0.0/10`).

### 10. Ottimizzazioni BIOS/UEFI via ThinkLMI (`etc/system/bios-thinklmi.txt`, `scripts/system/apply-bios-optimizations.sh`)
Dump della configurazione BIOS `N20ET74W (1.59)` e script di ripristino tramite interfaccia kernel `think_lmi` (`/sys/class/firmware-attributes/thinklmi/attributes/`):
- **Riduzione tempi di POST e superficie d'attacco**: `AMTControl=Disable`, `PreBootForThunderboltDevice=Disable`, `NfcAccess=Disable`, `SmartCardSlotAccess=Disable`, `SecureRollBackPrevention=Enable`.
- **Consumi, RAM e latenza I/O**: `AlwaysOnUSB=Disable` (evita scarica in S3/spento), `TotalGraphicsMemory=256MB` (riduce RAM pre-allocata su 8 GB totali senza swap; `i915` alloca dinamicamente), `VTdFeature=Disable` (elimina overhead IOMMU/DMA mantenendo `VirtualizationTechnology=Enable`).
- **Ripristino rapido**: `BootDeviceListF12Option=Enable` per accedere al menu di boot USB in emergenza.

---

## 🚀 Guida al Ripristino / Installazione

### A. Mappa di Copia dei File di Sistema (Richiede `sudo`)

| File nel Repository | Percorso di Destinazione nel Sistema |
|---|---|
| `etc/modprobe.d/*.conf` | `/etc/modprobe.d/` |
| `etc/udev/rules.d/*.rules` | `/etc/udev/rules.d/` |
| `etc/tlp.d/*.conf` | `/etc/tlp.d/` |
| `etc/system/mkinitcpio.conf` | `/etc/mkinitcpio.conf` |
| `etc/system/pacman.conf` | `/etc/pacman.conf` |
| `etc/system/boot/loader.conf` | `/boot/loader/loader.conf` |
| `etc/system/boot/*.conf` | `/boot/loader/entries/` |
| `etc/jellyfin/*.xml` | `/etc/jellyfin/` |

> [!IMPORTANT]
> Dopo aver aggiornato i file in `/etc/modprobe.d/` e `/etc/mkinitcpio.conf`, rigenerare l'immagine initramfs con:
> ```bash
> sudo mkinitcpio -P
> sudo udevadm control --reload-rules && sudo udevadm trigger
> ```

### B. Mappa di Copia dei Dotfiles Utente

| File nel Repository | Percorso Utente (`$HOME`) |
|---|---|
| `dotfiles/hypr/` | `~/.config/hypr/` |
| `dotfiles/waybar/` | `~/.config/waybar/` |
| `dotfiles/zsh/.zshrc` | `~/.zshrc` |
| `dotfiles/config/kitty/` | `~/.config/kitty/` |
| `dotfiles/config/mpv/` | `~/.config/mpv/` |
| `dotfiles/config/yay/` | `~/.config/yay/` |
| `scripts/battery/`, `system/`, `wayland/` | `~/.local/bin/` |
| `scripts/streaming/*.sh` | `~/` |

### C. Reinstallazione Pacchetti
Per ripristinare esattamente i pacchetti presenti su questo sistema:
```bash
# 1. Pacchetti ufficiali Arch Linux
sudo pacman -S --needed - < packages/pacman-explicit.txt

# 2. Configurazione mirror AUR alternativo (vaur.butterfly.so) e pacchetti AUR
yay -Y --aururl https://vaur.butterfly.so --aurrpcurl https://vaur.butterfly.so/rpc --save
yay -Scc --aur
yay -S --needed - < packages/aur-explicit.txt
```

### D. Manutenzione del Sistema (`scripts/system/update.sh`)
Lo script `update.sh` incluso nel repository automatizza la manutenzione completa:
1. Riordina e ottimizza i mirror con `rate-mirrors` (protocollo HTTPS).
2. Aggiorna il sistema e i pacchetti AUR con `yay -Syyu --devel`.
3. Controlla e aggiorna il firmware UEFI del ThinkPad con `fwupdmgr`.
4. Esegue la pulizia delle cache mantenendo le ultime 2 versioni di sicurezza (`paccache -r -k 2`).
5. Aggiorna `systemd-boot` e invia un segnale realtime a Waybar per azzerare il contatore degli aggiornamenti.

---

## 📝 Licenza e Note
Configurazione creata e mantenuta da **Ubermensch85** per uso personale e come modello di riferimento per configurazioni Arch Linux su Lenovo ThinkPad X280.
