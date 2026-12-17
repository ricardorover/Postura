# Postura

[English](README.md) · [Privacidade](PRIVACY.md) · [Segurança](SECURITY.md) · [Contribuir](CONTRIBUTING.md)

O Postura compara a posição do rosto e dos ombros com uma referência escolhida por você. A análise roda no Mac com Apple Vision, sem conta, servidor ou dependências de terceiros.

## Compilar e executar

Requer macOS 15 ou posterior e Swift 6.1 ou superior, pelo Xcode ou pelas ferramentas de linha de comando. O `./build.sh` gera um binário universal (Apple Silicon e Intel). No Terminal, dentro da pasta do projeto, execute

```sh
./test.sh
./build.sh
open .build/Postura.app
```

A assinatura é local. Binários baixados não são notarizados e o Gatekeeper bloqueia a primeira abertura. A imagem de disco inclui Como abrir.txt: abra o app uma vez e depois clique em Abrir Mesmo Assim, em Ajustes do Sistema → Privacidade e Segurança. O app também pode ser compilado a partir do código. Com o [create-dmg](https://github.com/create-dmg/create-dmg) instalado (`brew install create-dmg`), execute `./release.sh` para testar e gerar um ZIP (app + código correspondente) e um DMG (arraste o app para Aplicativos). Um push de uma versão nova no `main` publica esse ZIP e esse DMG na release do GitHub.

## Primeiro uso

1. Ao abrir, o app tenta ligar a câmera. Se pedir permissão, use **Permitir câmera** na prévia. Enquadre um rosto e os dois ombros.
2. Clique em **Calibrar** e mantenha uma posição confortável por cinco segundos. Recalibre se mudar a inclinação da tela.
3. Em **Configurações**, ajuste sensibilidade e tempo de alerta se precisar. Fechar a janela mantém o app ativo. Use **Pausar câmera** ao lado de Calibrar (ou na barra de menus) para parar a captura.

Verde (75 a 100) indica proximidade da referência. Amarelo (65 a 74) é a faixa intermediária. Vermelho (0 a 64) dispara um alerta após o atraso escolhido. Ao voltar ao verde, o aviso permanece por dois segundos. Se os ombros sumirem, a estimativa passa a usar só o rosto após uma breve transição.

Luz, enquadramento e obstruções afetam a pontuação. Ela mede a semelhança com a referência e não avalia diretamente o alinhamento da coluna. O aplicativo não é um dispositivo médico.

## Licença

Copyright © 2026 Postura Contributors. GNU GPL versão 3 exclusivamente (SPDX `GPL-3.0-only`). Distribuído sem garantia. Consulte [LICENSE](LICENSE).

Antes da integração, cada autor externo precisa aceitar o [CLA individual](CLA.md), que concede ao mantenedor direitos adicionais de sublicenciamento comercial e proprietário.

## Próximos passos

Três planos, ainda sem implementação.

- [Tracking](docs/tracking.md). Sinais mais ricos de rosto e tronco superior, score por componente e feedback mais claro (cabeça / ombros / distância) — ainda por semelhança com a referência, sem ser dispositivo médico.
- [Multiplataforma](docs/multiplataforma.md). O app nativo do Mac continua. Uma versão à parte começa pelo Windows, depois de comparar Vision e MediaPipe neste Mac.
- [Bateria](docs/bateria.md). Medir a versão atual antes de mudar a captura. Depois, um painel de diagnóstico local e modos de captura, com preferência pelo adaptativo. Meta inicial: menos de 2 pontos percentuais de bateria por hora, se a medição mostrar que isso cabe.
