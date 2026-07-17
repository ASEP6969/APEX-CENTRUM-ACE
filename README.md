# APEX CENTRUM (ACE)

Agent otonom read-only untuk triase indikasi malware/trojan pada file lokal.
Dua lapis: **YARA** (signature, deterministic, gratis) → hanya file yang kena hit diteruskan ke **ACE** (LLM via opencode) untuk triase konteks.

## Setup
```
sudo apt install yara -y                     # atau: brew install yara
git clone https://github.com/Yara-Rules/rules.git ~/.config/ace/yara-rules
npm i -g opencode-ai && opencode auth login
mkdir -p ~/.config/opencode/agent && cp ace.md ~/.config/opencode/agent/ace.md
```

## Jalan manual
```
./ace-scan.sh /path/to/dir
```

## Cron otonom
```
*/30 * * * * /path/to/ace-scan.sh /path/to/dir >> ~/.local/share/ace/cron.log 2>&1
```

## Batasan
Bukan pengganti antivirus real-time. YARA = deteksi signature, ACE = triase kontekstual berbasis LLM (bisa keliru). Untuk perlindungan produksi, gabungkan dengan ClamAV/EDR sungguhan.
