# Tracking (rosto e coluna)

Hoje o Postura compara um pacote de medidas com a referência calibrada. A pontuação é semelhança com essa referência, não um diagnóstico de alinhamento da coluna. O README já deixa isso explícito.

A direção desejada é um tracking mais legível: posição do **rosto/cabeça** e indícios de **tronco/coluna** (via ombros e relação rosto–ombros), com feedback por parte do corpo. Continua sendo semelhança visual com a referência calibrada — não diagnóstico médico.

## O que a versão atual já mede

Em `Camera.swift` / `Scoring.swift`, a análise local pede retângulo do rosto e pose do corpo (ombros). A referência e a pontuação usam cinco valores:

| Medida | Ideia |
|---|---|
| Tamanho do rosto | Distância aproximada da câmera |
| Altura do rosto | Posição vertical na imagem |
| Inclinação da cabeça | Cabeça em relação ao eixo |
| Inclinação dos ombros | Linha ombro–ombro |
| Distância rosto–ombros | Proximidade cabeça/tronco no quadro |

Quando os ombros somem, há uma janela curta e depois estimativa só com o rosto. Abaixo de 75, a janela e o aviso mostram a frase do componente que mais penaliza: "Rosto mais perto da tela", "Cabeça mais baixa", "Cabeça inclinada", "Ombros inclinados" ou "Rosto mais perto dos ombros". No verde essa frase some e fica "Próximo da referência". O título do aviso continua genérico ("Ajuste a postura") e a barra de menus mostra só o número. A prévia já desenha os pontos usados (rosto, ou rosto e os dois ombros), sem linha nem rótulo.

## O que melhorar

1. **Landmarks de rosto mais ricos** — além da caixa do rosto, pontos estáveis (olhos, nariz) para inclinação e orientação da cabeça.
2. **Sinal de tronco/coluna proxy** — a webcam de notebook quase nunca vê a lombar; a hipótese de trabalho é combinar linha dos ombros, altura relativa rosto–ombros e, se o Vision/pose permitir com qualidade aceitável, pontos de tronco superiores. Continua sendo *indício visual*, não exame clínico.
3. **Score por componente** — por exemplo cabeça, ombros e distância da tela, cada um ok / fora, além do score agregado.
4. **Feedback em português** — a frase de hoje descreve o desvio e só aparece abaixo de 75. Passar a frases curtas e acionáveis (“Levante um pouco o olhar”, “Alinhe os ombros”), visíveis também no título do aviso, e não só no componente que mais penaliza.
5. **Overlay na prévia** — além dos pontos já desenhados, linhas e rótulos leves na janela principal (opcional nos alertas), para a pessoa entender o que o app está vendo.

Fora de escopo neste plano: gamificação (nível/XP), nuvem, treino com modelo próprio e qualquer linguagem de diagnóstico médico.

## Fases

### Fase 1 — Inventário e protótipo local

Mapear, no Mac atual, quais landmarks do Apple Vision (rosto + corpo) são estáveis em uso real (luz de escritório, pessoa sentada, webcam embutida). Anotar taxa de perda de ombros e de pontos do rosto.

Entregar um modo de diagnóstico na prévia (só local): desenhar os pontos candidatos que a pontuação ainda não usa, sem mudar a pontuação publicada. Os pontos de rosto e ombros que já aparecem continuam.

### Fase 2 — Componentes e calibração

Estender a calibração para guardar, por componente, a referência necessária. Manter o fluxo de 5 s e a mediana, se continuar estável.

Definir limiares por componente alinhados às faixas atuais (75 / 65), documentados em código e no README. O score agregado continua existindo para a barra de menus.

### Fase 3 — Feedback e overlay

Mensagens acionáveis por componente na janela e, com parcimônia, no aviso flutuante. Overlay com linhas e rótulos, desligável em Configurações (ligado por padrão na primeira calibração ajuda; no dia a dia pode cansar).

Revisar o aviso legal: continua **não** sendo dispositivo médico; o texto deixa claro que “coluna” aqui é aproximação visual a partir de ombros/tronco superior.

## Critérios de pronto

- Em sessão típica, a pessoa vê qual componente saiu e o que fazer. A frase única de hoje, que só aparece abaixo de 75, deixa de ser o único feedback.
- Cabeça e ombros têm sinal próprio; distância da tela permanece explícita se continuar útil.
- Sem regressão grave de bateria em relação à medição da [bateria](bateria.md) (a taxa ~7 Hz e o VGA seguem como teto até lá).
- Testes sintéticos cobrem os novos limiares e o fallback “só rosto”.

## Ordem com os outros planos

Este plano melhora o Mac nativo. A [multiplataforma](multiplataforma.md) só herda a lógica depois que MediaPipe (ou equivalente) provar as mesmas medidas. A [bateria](bateria.md) mede e eventualmente reduz a taxa de análise; landmarks a mais na Fase 1 precisam entrar na conta energética.
