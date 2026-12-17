# Multiplataforma

Uma versão para a audiência de desenvolvedores, em Windows e Linux, ao lado do app de Mac. A base atual fica como está. A versão nova é outro programa. Ela começa pelo Windows. Os dois só viram uma base única se o MediaPipe, no seu Mac, acompanhar a postura tão bem quanto o Apple Vision, com o Google Meet aberto.

## Por que a base atual não viaja

O app é macOS 15 ou posterior, Swift 6.1, SwiftUI e Apple Vision, sem conta e sem servidor. Interface, câmera, detecção, aviso e preferências estão em APIs da Apple.

| Componente | Atual | Multiplataforma |
|---|---|---|
| Interface | SwiftUI | Tauri + React |
| Casca do processo | Swift | Rust, o do próprio Tauri |
| Detecção do corpo e do rosto | Apple Vision, em dois pedidos | [MediaPipe Pose Landmarker](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker) |
| Webcam | AVFoundation | OpenCV no experimento; câmera do webview no app |
| Configurações | UserDefaults | SQLite, arquivo local |
| Ícone e alertas | AppKit | Bandeja e aviso do Tauri |

O Pose Landmarker marca 33 pontos, em coordenadas da imagem e em coordenadas 3D, e publica API em Python e em JavaScript (`@mediapipe/tasks-vision`). Inclui ombros, olhos, orelhas e nariz. Um modelo só pode cobrir o que hoje são dois pedidos do Vision. O experimento é que diz se o tamanho do rosto e a inclinação saem desses pontos. Um detector de rosto separado entra só se essas duas medidas ficarem frouxas.

A casca já é Rust por causa do Tauri. A pose fica no caminho que o Google publica: Python no experimento, Tasks em JavaScript no app. Pose em Rust dependeria de binding de terceiros.

O OpenCV lê a câmera no protótipo, que é um script. No app, o quadro entra por `getUserMedia` no webview. O pacote não leva OpenCV.

Gravação, clipes, timelapse e FFmpeg ficam de fora. Esta base analisa os quadros em memória e não tem agenda de vídeo para transportar.

O SQLite guarda o que hoje está no `UserDefaults`: cinco medidas de referência, sensibilidade, atraso do alerta e totais do dia. É um arquivo na pasta de dados do app, sem servidor.

O modelo `.task` e o WebAssembly do MediaPipe vão dentro do app. A amostra oficial baixa o runtime de um CDN. O Postura continua sem rede.

Licença do app: GPL-3.0-only, como o Mac. O MediaPipe e o modelo estão em Apache 2.0, que a GPL versão 3 aceita incorporar.

## O que se traduz

A lógica muda de linguagem. O comportamento fica.

- Pontuação e calibração: cinco medidas, cinco segundos, mediana das amostras. As medidas de hoje são tamanho e altura do rosto, inclinação da cabeça, inclinação dos ombros e distância do rosto aos ombros. No MediaPipe elas saem dos landmarks, não da caixa do Vision.
- Ombros que somem: a transição de cerca de 1,8 s em que a estimativa ainda usa o último ombro (`TrackingMemory`).
- Alertas: verde de 75 a 100, amarelo de 65 a 74, vermelho de 0 a 64, atraso escolhido, dois segundos no verde antes de baixar o aviso.
- Uso já visto: calibrar, pausar, sensibilidade, atraso, acompanhamento com a janela fechada.

Os 33 pontos e o eixo Z abrem uma pontuação melhor depois. O detalhe, no app de Mac, está em [tracking](tracking.md). O porte começa reproduzindo as cinco medidas. Trocar o critério ao mesmo tempo mistura o teste do detector com um produto novo.

## Experimento, antes da interface

No seu Mac, um script Python com MediaPipe, sem Tauri. Começa pelo modelo lite. Se a pose tremer com a pessoa parada, repetir com o full antes de encerrar o MediaPipe.

Na mesma cadeira, luz e enquadramento do app atual:

- **Precisão.** Calibrar nos dois. Parado na referência, a pontuação fica no verde. Um desvio claro chega ao vermelho. A volta chega ao verde.
- **Estabilidade.** Parado, a faixa não fica alternando.
- **CPU e bateria.** Monitor de Atividade, no mesmo espírito de [bateria](bateria.md): impacto energético e CPU do script contra o Postura nativo. A sessão pode ser mais curta que as duas horas da meta, porque a pergunta aqui é qual detector pesa mais. Se o script ficar bem acima do app atual, o resultado volta para aquele plano antes de virar produto.
- **Google Meet.** Uma chamada, ou a prévia, com o Postura nativo aberto e a câmera ligada. Depois a mesma chamada com o script no lugar do app. A imagem do Meet segue nos dois.

Segue para a interface se a pontuação acompanhar a postura e o Meet mantiver a câmera. O consumo entra na decisão junto: um detector preciso que esgota a bateria não passa direto para o empacotamento.

## Se o experimento passar

Windows primeiro: bandeja, aviso, permissão de câmera, pausa quando a sessão bloqueia ou o sistema dorme, instalador. Linux com Wayland vem depois. Bandeja e câmera no Wayland são a maior incerteza conhecida, e por isso não são a primeira entrega.

O Mac nativo segue no `build.sh` atual. A base única, em que o Tauri também substitui o app de Mac, espera o mesmo experimento repetido na build Tauri do Mac: precisão, CPU e Meet.

## Esforço

Estimativa preliminar, com desenvolvimento assistido. As horas de clipes e timelapse saíram: não há o que portar. O total desce de 30–60 h para **26–52 h**.

| Entrega | Esforço |
|---|---:|
| Experimento Vision × MediaPipe neste Mac | 4–8 h |
| Interface e alertas no Windows | 6–12 h |
| Integrações (bandeja, aviso, pausa, câmera junto do Meet) | 8–16 h |
| Empacotamento e testes em máquina real | 8–16 h |
| **Total até um Windows usável** | **26–52 h** |

A interface só começa depois do experimento. A incerteza continua nos testes em máquina real: Linux com Wayland, consumo e videoconferência, sobretudo se algum app segurar a câmera com exclusividade no Windows.
