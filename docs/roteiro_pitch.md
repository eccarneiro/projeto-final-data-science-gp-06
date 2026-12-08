# Roteiro do pitch (alvo: ~6 min, limite 5 a 7)

Slides: [`pitch_slides.pdf`](pitch_slides.pdf). Quatro integrantes, cada um fala numa parte contínua. As falas são sugestão: leiam em voz alta uma vez e troquem pelas palavras de vocês.

| Parte | Quem | Slides | Tempo |
|---|---|---|---|
| 1. Pergunta e dados | Emanuel | 1 a 4 | ~1:30 |
| 2. Tratamento e banco | Felipe | 5 a 7 | ~1:30 |
| 3. Achados | Cauã | 8 a 11 | ~1:45 |
| 4. Comunicação e conclusão | Caique | 12 a 14 | ~1:30 |

---

## Parte 1 — Emanuel (slides 1 a 4)

**Slide 1 (capa, ~10 s)**
"Olá, somos o Grupo 6. Eu sou o Emanuel e, junto com o Felipe, o Cauã e o Caique, vamos mostrar como respondemos a uma pergunta: queimadas e tempo seco explicam os piores dias de ar em Anápolis?"

**Slide 2 (o problema, ~30 s)**
"Todo ano, na estação seca do Cerrado, de maio a outubro, as queimadas aumentam e a fumaça pode viajar até a cidade. As partículas finas, o PM2.5, entram nos pulmões, e a OMS recomenda no máximo 15 microgramas por metro cúbico por dia. Nossa hipótese era simples: mais focos de fogo e ar mais seco significam ar pior."

**Slide 3 (os dados, ~30 s)**
"Para testar, usamos três fontes reais e públicas. Qualidade do ar e clima, da Open-Meteo, e os focos de calor do INPE, com 14.400 focos em Goiás. São três publicadores e três formatos diferentes, cobrindo 1.096 dias, de 2023 a 2025."

**Slide 4 (pipeline, ~20 s)**
"O projeto segue um pipeline. Guardamos os dados brutos, o notebook 1 limpa e integra, o notebook 2 carrega tudo num banco SQLite e o notebook 3 faz a análise e gera o painel final. Agora o Felipe explica o tratamento."

---

## Parte 2 — Felipe (slides 5 a 7)

**Slide 5 (limpeza, ~35 s)**
"As três fontes não conversavam entre si. Os focos do INPE vêm em UTC e alguns números chegavam como texto, então convertemos para a hora local e corrigimos os tipos. Removemos duplicatas, interpolamos só lacunas de até 3 horas e validamos os limites físicos de cada variável. Depois padronizamos tudo em torno de uma chave, o dia, e fizemos os merges com validação. Um detalhe importante: dia sem foco virou zero, não dado faltante."

**Slide 6 (banco e SQL, ~35 s)**
"Carregamos os dados num banco SQLite com cinco tabelas, chaves primárias e estrangeiras, e escrevemos 12 consultas, com JOINs, CTE, funções de janela e uma view. Também validamos a carga contra os CSVs. Já na consulta 4 apareceu uma surpresa: a estação seca tem PM2.5 médio de 4,9, menor que os 5,8 da estação chuvosa."

**Slide 7 (achado 1, ~25 s)**
"Primeiro achado: o ar de Anápolis é limpo quase sempre. Só 13 dos 1.096 dias passaram do limite da OMS, e 11 deles foram em 2024. O pior dia foi 28 de setembro de 2024, com 36 microgramas. Passo para o Cauã."

---

## Parte 3 — Cauã (slides 8 a 11)

**Slide 8 (achado 2, ~25 s)**
"O pico de fogo acontece em agosto e setembro, mas o PM2.5 médio mais alto vem em setembro e outubro. As duas curvas não andam na mesma proporção, então só olhar o mês já mostra que a história não é simples."

**Slide 9 (achado 3, ~30 s)**
"No dia a dia, a contagem de focos em Goiás tem correlação fraca e negativa com o PM2.5, menos 0,22. Já o vento tem menos 0,52: vento fraco, ar pior. Isso refuta a nossa segunda hipótese. E tem mais: só cerca de 9% dos focos acontecem a menos de 100 quilômetros de Anápolis."

**Slide 10 (achado 4, ~30 s)**
"O que fez diferença foi o fogo regional acumulado, isto é, os focos num raio de 300 quilômetros nos últimos 7 dias. Com fogo alto, a fatia de dias ruins sobe de 3,8% para 15,8% quando o ar está úmido, e de 0% para 7,5% quando está seco. O ar seco, sozinho, não piora o ar."

**Slide 11 (painel final, ~20 s)**
"Este painel resume tudo: o ar quase sempre limpo, o pico de fogo em agosto e setembro, o efeito do vento e o efeito do fogo regional. Passo para o Caique."

---

## Parte 4 — Caique (slides 12 a 14)

**Slide 12 (antes e depois, ~30 s)**
"Também cuidamos da comunicação. À esquerda, o gráfico antes: cores em arco-íris, dois eixos misturados e um título que não diz nada. À direita, o depois: uma mensagem no título, cor só nos meses que importam e dois painéis lado a lado. É o mesmo dado, mas agora ele conta uma história."

**Slide 13 (recomendações, ~35 s)**
"Então, queimadas e tempo seco explicam os piores dias? Em parte. Recomendamos alertar a população com base no fogo regional e no vento, e não só na contagem de focos no estado. Também recomendamos concentrar a prevenção de agosto a outubro, sobretudo em anos de seca severa, e instalar uma estação local de PM2.5 para validar o modelo."

**Slide 14 (limitações, ~25 s)**
"Para ser honestos sobre os limites: o PM2.5 vem de um modelo, e não de uma estação em Anápolis; foco de calor não é fumaça; temos só 13 dias extremos; e não modelamos o transporte da fumaça. O próximo passo é incluir a trajetória do vento. Obrigado! Ficamos à disposição para perguntas."

---

## Dicas de gravação

* **Todos precisam aparecer e falar.** A checklist da entrega exige isso. Gravem em chamada (Meet, Teams ou Zoom) com todos com a câmera aberta e compartilhando o PDF dos slides.
* **Cronometrem.** Um ensaio completo antes de gravar. Se passar de 7 minutos, cortem a fala do slide 8 ou do slide 12. Se ficar abaixo de 5, abram mais o slide 4 (pipeline) ou o 11 (painel).
* **Números para decorar:** 1.096 dias · 14.400 focos · 13 dias acima de 15 µg/m³ (11 em 2024) · vento −0,52 · focos em GO −0,22 · fogo regional: 3,8% → 15,8% (úmido) e 0% → 7,5% (seco).
* **Possíveis perguntas:** "por que o ar seco não piora o ar?" (dias secos são ventosos e dispersam a fumaça; dias úmidos têm ar parado). "O dado é confiável?" (é modelado, ver slide 14).
* **Depois de gravar:** subir como YouTube "não listado" ou Google Drive com acesso "qualquer pessoa com o link", abrir numa aba anônima para testar, e colocar o link no README (seção "Vídeo do pitch") e no campo da tarefa.
