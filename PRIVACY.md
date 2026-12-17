# Privacidade / Privacy

O Postura usa a câmera após você iniciar o monitoramento. A janela pode ser fechada com a análise ainda ativa. Use **Pausar câmera** na barra de menus para encerrar a sessão da câmera ou **Sair** para encerrar o app. O app tenta pausar durante o bloqueio e retomar após o desbloqueio se estava ativo.

Os quadros são analisados em memória pelo Apple Vision. O Postura não grava fotos, vídeos ou áudio e não inclui telemetria nem envia os dados para um servidor. A prévia pode aparecer nos alertas e ficar visível durante o compartilhamento da tela.

As preferências do macOS guardam cinco medidas de referência, sensibilidade, atraso do alerta e totais por dia (tempo acompanhado e tempo próximo da referência). Os totais não expiram automaticamente. Para apagar essas preferências, encerre o Postura e use o comando abaixo na pasta que contém Postura.app. Isso também apaga configurações antigas desse identificador. O acesso à câmera pode ser revogado nos Ajustes do Sistema.

## English

Monitoring starts on request. Closing the window can leave the camera running. Use **Pausar câmera** in the menu bar to stop capture or **Sair** to quit. The app attempts to pause on lock and resume on unlock if previously active.

Apple Vision processes frames in memory. Postura saves no photos, videos or audio, includes no analytics and sends no data to a server. Alerts include a camera preview that can be visible when sharing your screen.

macOS preferences store five calibration measurements, sensitivity, alert delay and daily totals (tracked time and time near the reference) without automatic expiry. To erase these preferences, quit Postura and run the command below from the directory containing Postura.app. This also resets legacy settings under that identifier. Revoke camera access in System Settings.

```sh
bundle_id=$(plutil -extract CFBundleIdentifier raw Postura.app/Contents/Info.plist) && test -n "$bundle_id" && defaults delete "$bundle_id"
```
