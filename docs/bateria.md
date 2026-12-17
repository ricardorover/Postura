# Bateria

Medir o Postura como ele está hoje. Só depois disso vale um painel de diagnóstico e modos de captura. A meta inicial é um consumo adicional abaixo de **2 pontos percentuais de bateria por hora**, no uso típico (pessoa no enquadramento, câmera ligada, janela fechada). A medição diz se essa meta cabe nesta máquina.

## O que a versão atual já faz

A sessão da câmera fica ligada o tempo todo em que o monitoramento está ativo. O preset é VGA (640×480). A prévia usa essa mesma sessão na janela e no aviso.

A análise não acompanha cada quadro da câmera. Em `Camera.swift`, Vision só roda quando passou pelo menos **0,145 s** desde a análise anterior, cerca de **7 vezes por segundo**. Cada análise pede retângulo do rosto e pose do corpo (ombros). Quadros que chegam antes disso voltam na hora, sem Vision. O sensor e a sessão continuam ativos.

O app já solta a câmera ao bloquear a tela, ao dormir o monitor, ao dormir o Mac e quando a sessão do usuário fica inativa, e retoma se o monitoramento estava ligado.

Dois limites do código entram em qualquer modo mais lento:

- Um vão maior que **1,6 s** entre análises zera a pontuação, o alerta e deixa de somar o tempo de "Hoje".
- Sem quadro por **4 s**, o vigia trata a câmera como caída e tenta reconectar.

Uma análise por segundo ainda passa nos dois. Uma a cada 2 s (0,5/s), não. Modo ausente ou econômico abaixo de 1/s precisa alargar esses limites de propósito, para um intervalo combinado não parecer falha de vídeo.

A câmera ligada pode pesar tanto quanto o Vision. Baixar a taxa de análise deixa o sensor aceso. A fase 1 separa esses dois custos.

## Fase 1 — Medir esta versão

Usar o Monitor de Atividade e a porcentagem de bateria do macOS, sem mudar o intervalo de 0,145 s.

O impacto energético e a CPU média servem para comparar uma versão com a outra em sessões curtas. A meta dos 2 pontos percentuais sai da carga da bateria: porcentagem no início, porcentagem no fim, dividido pelas horas. O macOS anda de 1 em 1 ponto, então cada condição pede **cerca de 2 horas** na bateria, com brilho, apps de fundo e modelo anotados. Energia na tomada não entra nessa conta.

Três condições, nesta ordem:

| | Condição | O que isola |
|---|---|---|
| A | Postura encerrado | O Mac sem o app |
| B | App aberto, câmera pausada | O processo parado na barra de menus |
| C | Uso típico: calibrado, pessoa no quadro, janela fechada, sem aviso na tela | Câmera mais análise, do jeito que o app fica no dia a dia |

Se C passar folgado dos 2 pontos acima de A, vale uma quarta hora para ver o que domina:

| | Condição | O que isola |
|---|---|---|
| D | Câmera ligada, ninguém no quadro, janela fechada | Sessão da câmera com pouco Vision útil |
| E | Igual a C, com a janela e a prévia abertas | Custo da prévia em cima de C |

Em cada sessão, anotar no Monitor de Atividade a média do processo Postura: impacto energético, CPU e memória. A diferença de pontos percentuais por hora entre C e A é o consumo adicional. B perto de A significa que o app pausado quase não entra na conta. D perto de C significa que a câmera acesa explica a maior parte, e que mudar só a taxa de análise mexe pouco.

Modelo de registro:

| Data | Mac e macOS | Condição | Início | Fim | Horas | Pontos/h | Energia | CPU média | RAM |
|---|---|---|---|---|---|---|---|---|---|
| | | A | | | | | | | |
| | | B | | | | | | | |
| | | C | | | | | | | |

A linha de base fica nesta página, com data, antes de qualquer modo novo.

## Fase 2 — Painel no próprio app

Uma seção **Diagnóstico** dentro de Configurações, só na tela, sem gravar histórico e sem enviar nada. O que o app já guarda (referência, sensibilidade, atraso, totais do dia) continua igual.

| Métrica | Exemplo | De onde vem |
|---|---:|---|
| CPU atual | 4,2% | uso do processo |
| CPU média | 3,8% | média desde que esta sessão de monitoramento ligou |
| Memória | 128 MB | pegada do processo |
| Análises por segundo | 6,9 | contador ao lado do intervalo de 0,145 s |
| Tempo de monitoramento | 2h15 | relógio desta sessão, separado do total "Hoje" |
| Descarga do Mac | 8%/h | carga da bateria do sistema desde que o painel abriu, ou desde que o cabo saiu |

Os números da tabela são ilustração. A descarga é a do Mac inteiro, com esse rótulo. O painel também mostra se a câmera está ligada, o intervalo efetivo e o modo de captura, quando a fase 3 existir.

Impacto energético continua no Monitor de Atividade. Reproduzir a nota de energia da Apple dentro do app mistura fontes e não substitui a fase 1.

## Fase 3 — Modos de captura

Entram depois da linha de base. Se C já ficar abaixo de 2 pontos por hora acima de A, os modos ficam como escolha de resposta, e a regra passa a ser não piorar essa medida.

| Modo | Análises por segundo | Intervalo |
|---|---:|---:|
| Desempenho | 10 | 0,10 s |
| Equilibrado | 4 | 0,25 s |
| Econômico | 1 | 1,0 s |
| Adaptativo | 0,5–6 | conforme o quadro |

A preferência é o **adaptativo**, com histerese: a taxa sobe no mesmo ciclo em que a pontuação cai, e só desce depois de alguns segundos estáveis no verde. Assim um quadro isolado não fica oscilando a câmera.

Enquanto houver pessoa no quadro, o chão é **1 análise por segundo**. Isso respeita o vão de 1,6 s que hoje zera o alerta e o total do dia. O atraso do alerta (5 a 60 s) já soma o tempo entre análises, então 1/s ainda completa esse atraso. O que fica mais lento é perceber o instante em que a postura saiu do verde. Por isso a taxa sobe no desvio, em vez de ficar alta o tempo todo.

| Situação | Pontuação | Taxa |
|---|---|---:|
| Perto da referência, estável | 75–100 | 1/s |
| Faixa intermediária | 65–74 | 4/s |
| Afastado da referência | 0–64 | 6/s |
| Saiu da cadeira | sem rosto, além da espera que já existe (~1,8 s) | 0,5/s |

A linha de 0,5/s é o caso "saiu da cadeira", e ela pede mudança explícita nos dois limites (1,6 s e 4 s), marcada como intervalo ocioso. Sem isso, o app zera a sessão ou reconecta a câmera sozinho.

Esse modo mexe em dois controles separados:

1. **Taxa de análise.** Quanto Vision roda. É o que a tabela acima descreve. Com a pessoa estável, é o controle certo.
2. **Sessão da câmera.** O sensor segue aceso mesmo a 1/s. Se a fase 1 mostrar D perto de C, o passo seguinte é soltar a sessão quando ninguém está no quadro e acordar em rajadas (a cada vários segundos), não ligar e desligar a cada amostra. Abrir a `AVCaptureSession` leva tempo e acende o indicador da câmera. Uma rajada espaçada no caso ausente é o ensaio. Com a pessoa presente, a sessão fica contínua e a taxa é que varia.

Uma alavanca posterior, também condicionada à medição: no verde estável, o retângulo do rosto é barato e a pose dos ombros é o pedido caro. Dá para manter o rosto na taxa da tabela e pedir os ombros com menos frequência, disparando a pose na hora se o rosto se mover. Isso muda o que a pontuação enxerga, então fica depois dos modos de taxa, com a mesma comparação A/C.

O plano de [tracking](tracking.md) pode pedir mais landmarks na mesma análise. Essa fase entra na comparação A/C antes de virar padrão.

## Pronto quando

- As condições A, B e C estão preenchidas nesta página, com data.
- O painel mostra as métricas da fase 2, com a descarga nomeada como a do Mac.
- O modo adaptativo é selecionável e o painel mostra a taxa efetiva.
- Uma nova condição C, no mesmo protocolo, fica abaixo de 2 pontos percentuais por hora acima de A. Se a primeira C já cumprir a meta, o critério vira manter esse número.
