# Projeto Final — Pipeline de Dados: Qualidade do ar em Anápolis (GO)

**Disciplina:** Data Science · Engenharia de Software — UniEVANGÉLICA · **Grupo 6**

## Tema e pergunta-guia

**Tema:** qualidade do ar em Anápolis (GO), com foco nas partículas finas (PM2.5 e PM10).

**Pergunta-guia:** *Queimadas e tempo seco explicam os piores dias de ar em Anápolis?*

Período analisado: **01/01/2023 a 31/12/2025** (três anos completos, três temporadas secas).
O período começa em 2023 porque a fonte principal (modelo CAMS no Open-Meteo) só tem dados para Anápolis a partir de 03/08/2022.

## Integrantes

| Nome | Matrícula | GitHub |
|---|---|---|
| Emanuel Corrêa Carneiro | 2412111 | @eccarneiro |
| Felipe da Silva Pereira Alves | 2310995 | @fdasilvapa |
| Cauã Barbosa de Alcântara| 2321172 | @kaka4004 |
| Caique Moran de Souza | 2312478 | @caiquemoran |

## Fontes de dados

| # | Fonte | Papel | Publicador | Link | Formato | Data da coleta |
|---|---|---|---|---|---|---|
| 1 | Open-Meteo **Air Quality API** (modelo CAMS global): PM10, PM2.5, CO, O₃, SO₂, poeira, UV — horário, Anápolis | **Principal** (trabalho de limpeza) | Open-Meteo / Copernicus (CAMS) | [documentação](https://open-meteo.com/en/docs/air-quality-api) · [consulta usada](https://air-quality-api.open-meteo.com/v1/air-quality?latitude=-16.3267&longitude=-48.9522&hourly=pm10,pm2_5,dust,uv_index,carbon_dioxide,carbon_monoxide,uv_index_clear_sky,ozone,sulphur_dioxide&timezone=America%2FSao_Paulo&domains=cams_global&start_date=2025-01-01&end_date=2025-12-31) | API → JSON | 02/12/2026 |
| 2 | Open-Meteo **Historical Weather API** (reanálise ERA5): temperatura, umidade, chuva, vento — horário, Anápolis | Nova 1 — clima | Open-Meteo / ECMWF | [documentação](https://open-meteo.com/en/docs/historical-weather-api) · [consulta usada](https://archive-api.open-meteo.com/v1/archive?latitude=-16.3267&longitude=-48.9522&hourly=temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m,wind_direction_10m&timezone=America%2FSao_Paulo&start_date=2025-01-01&end_date=2025-12-31) | API → JSON | 02/12/2026 |
| 3 | **INPE — Programa Queimadas**: focos de calor detectados pelo satélite de referência (2023 e 2024: recorte GO; 2025: Brasil, filtrado para GO) | Nova 2 — queimadas (**publicador diferente**) | INPE | [portal](https://terrabrasilis.dpi.inpe.br/queimadas/portal/) · [arquivos anuais](https://dataserver-coids.inpe.br/queimadas/queimadas/focos/csv/anual/) | CSV (.zip) | 02/12/2026 |

As URLs exatas de cada arquivo baixado (um por ano) e a data de coleta estão em
[`dados/brutos/registro_coleta.csv`](dados/brutos/registro_coleta.csv). Os arquivos brutos estão versionados em `dados/brutos/` (≈ 8 MB no total).

**Chave de junção:** `data` (dia, fuso `America/Sao_Paulo`). Ar e clima são horários e foram agregados por dia.
Os focos do INPE vêm em UTC, foram convertidos para a hora local e contados por dia.

## Estrutura do repositório

```
projeto-final-data-science-gp-06/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # respostas das APIs (JSON) e CSVs do INPE (.zip) + registro_coleta.csv
│   ├── tratados/      # CSVs após limpeza e integração
│   └── projeto.db     # (CP2) banco SQLite
├── notebooks/
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb            # (CP2)
│   └── 03_eda_visualizacao.ipynb   # (CP3)
├── sql/consultas.sql               # (CP2)
├── figuras/                        # gráficos em PNG (CP3)
└── docs/                           # dicionário, diagrama, resumo executivo, slides (entrega final)
```

## Como rodar

```bash
pip install -r requirements.txt
cd notebooks
jupyter notebook 01_extracao_integracao.ipynb   # Kernel → Restart & Run All
```

Na primeira execução sem os arquivos brutos, o notebook baixa tudo das APIs e grava em `dados/brutos/`.
Depois disso, ele usa os arquivos locais.

## Status

- [x] **CP1:** fontes extraídas, limpas, chave harmonizada e merges validados (`indicator=True`, `validate=`)
- [ ] CP2: banco SQLite e consultas
- [ ] CP3: perguntas, hipóteses e rascunho do painel
- [ ] Entrega final: resumo executivo, slides e vídeo do pitch

## Vídeo do pitch

_(link será adicionado na entrega final)_
