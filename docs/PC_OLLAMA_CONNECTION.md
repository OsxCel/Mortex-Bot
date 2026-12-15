# Mortex Android → PC Ollama bağlantısı

Android uygulaması Ollama'yı telefonda değil, aynı yerel ağdaki Windows bilgisayarında kullanır. Android'deki `localhost` / `127.0.0.1` telefonun kendisini gösterdiği için PC'nin LAN IPv4 adresi kullanılmalıdır.

## Windows bilgisayarında

1. Telefon ve PC'yi aynı Wi-Fi ağına bağla.
2. Ollama masaüstü uygulamasını tamamen kapat.
3. PowerShell'de kullanıcı ortam değişkenini ayarla:

   ```powershell
   [Environment]::SetEnvironmentVariable('OLLAMA_HOST', '0.0.0.0:11434', 'User')
   ```

4. Ollama'yı yeniden başlat. Gerekirse terminalden `ollama serve` çalıştır.
5. Windows Güvenlik Duvarı'nda yalnızca Özel ağ profili için TCP 11434'e izin ver. Yönetici PowerShell:

   ```powershell
   New-NetFirewallRule -DisplayName 'Mortex Ollama LAN' -Direction Inbound -Protocol TCP -LocalPort 11434 -Action Allow -Profile Private
   ```

6. `ipconfig` komutuyla Wi-Fi/Ethernet bağdaştırıcısının IPv4 adresini bul (ör. `192.168.1.50`).
7. PC'de `ollama list` ile model adlarını kontrol et.

## Android Mortex'te

1. Ayarlar → Model Provider → **Ollama (PC Mortex)** seç.
2. PC adresini `http://192.168.1.50:11434` biçiminde gir; örnekteki IP'yi kendi PC IP'nle değiştir.
3. **Bağlantıyı test et ve modelleri getir** düğmesine bas.
4. Listeden bilgisayarda kurulu modeli seç (ör. `qwen3.5:4b`) ve Kaydet'e bas.

Uygulama modelleri `GET /api/tags` üzerinden listeler; sohbet isteklerini Ollama'nın OpenAI uyumlu `/v1/chat/completions` uç noktasına gönderir. API anahtarı gerekmez.

## Güvenlik

Ollama'nın 11434 portunu internete yönlendirme ve modeminde port yönlendirme açma. Yalnızca güvendiğin özel LAN'da kullan. Windows ağ profilinin **Private/Özel** olduğundan emin ol. Bu yapılandırma PC'nin IP adresi değişirse Android ayarındaki adresin de güncellenmesini gerektirir.
