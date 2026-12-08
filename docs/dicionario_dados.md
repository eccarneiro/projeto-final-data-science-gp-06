# Dicionário de dados

Banco `dados/projeto.db` (SQLite), criado por `notebooks/02_etl_sql.ipynb`. Período: 01/01/2023 a 31/12/2025, município de Anápolis (GO) — lat −16,3267, lon −48,9522. Todas as datas estão no fuso `America/Sao_Paulo` (formato `AAAA-MM-DD`).

Fluxo do pipeline: ver [`diagrama_pipeline.png`](diagrama_pipeline.png).

## Relacionamentos

```
dim_data (PK data) ─┬─ 1:1 ─ qualidade_ar (PK/FK data)
                    ├─ 1:1 ─ clima        (PK/FK data)
                    ├─ 1:0..1 ─ focos_dia (PK/FK data)   -- só existem linhas em dias com foco
                    └─ 1:N ─ focos_detalhe (FK data)
vw_base_diaria = dim_data ⨝ qualidade_ar ⨝ clima ⟕ focos_dia  (dias sem foco viram 0)
```

## `dim_data` — calendário (1.096 linhas)
| Coluna | Tipo | Descrição |
|---|---|---|
| `data` | TEXT (PK) | Dia |
| `ano` | INTEGER | Ano |
| `mes` | INTEGER | Mês (1–12) |
| `estacao` | TEXT | `seca` (mai–out) ou `chuvosa` (nov–abr) — definição do grupo, baseada no regime do Cerrado |

## `qualidade_ar` — fonte principal (1.096 linhas)
Fonte: Open-Meteo Air Quality API (modelo CAMS global, Copernicus). Dado **modelado**, horário, agregado por dia.
| Coluna | Tipo | Unidade | Descrição |
|---|---|---|---|
| `data` | TEXT (PK, FK) | | Dia |
| `horas_registradas` | INTEGER | h | Horas com medição no dia (1–24) |
| `pm2_5_media` / `pm2_5_max` | REAL | µg/m³ | Média e máximo diário de partículas finas (≤ 2,5 µm) |
| `pm10_media` / `pm10_max` | REAL | µg/m³ | Média e máximo diário de partículas inaláveis (≤ 10 µm) |
| `co_media` | REAL | µg/m³ | Monóxido de carbono, média diária |
| `o3_max` | REAL | µg/m³ | Ozônio, máximo diário |
| `so2_media` | REAL | µg/m³ | Dióxido de enxofre, média diária |
| `poeira_max` | REAL | µg/m³ | Poeira mineral, máximo diário |
| `uv_max` | REAL | índice | Índice UV máximo diário |
| `horas_pm25_outlier` | INTEGER | h | Horas do dia com PM2.5 sinalizado como outlier na limpeza |

## `clima` — fonte nova 1 (1.096 linhas)
Fonte: Open-Meteo Historical Weather API (reanálise ERA5, ECMWF), horário → diário.
| Coluna | Tipo | Unidade | Descrição |
|---|---|---|---|
| `data` | TEXT (PK, FK) | | Dia |
| `temp_media_c` / `temp_max_c` | REAL | °C | Temperatura do ar a 2 m: média e máxima |
| `umidade_media_pct` / `umidade_min_pct` | REAL | % | Umidade relativa: média e mínima (0–100) |
| `chuva_mm` | REAL | mm | Precipitação total no dia (≥ 0) |
| `vento_medio_kmh` | REAL | km/h | Velocidade média do vento a 10 m (≥ 0) |

## `focos_dia` — fonte nova 2, agregada (783 linhas)
Fonte: INPE — Programa Queimadas, satélite de referência. Só tem os dias com ao menos um foco em Goiás.
| Coluna | Tipo | Descrição |
|---|---|---|
| `data` | TEXT (PK, FK) | Dia (convertido de UTC para hora local) |
| `focos_go` | INTEGER | Focos de calor detectados em Goiás no dia |
| `focos_ate_100km` | INTEGER | Desses, quantos a até 100 km de Anápolis |
| `focos_ate_300km` | INTEGER | Desses, quantos a até 300 km de Anápolis |
| `dist_foco_mais_proximo_km` | REAL | Distância (km) do foco mais próximo; vazio nos dias sem foco |

## `focos_detalhe` — um foco por linha (14.400 linhas)
| Coluna | Tipo | Descrição |
|---|---|---|
| `id_bdq` | INTEGER (PK) | Identificador do foco no BDQueimadas |
| `foco_id` | TEXT | Identificador único (hash) do INPE |
| `lat`, `lon` | REAL | Coordenadas do foco |
| `estado`, `municipio`, `bioma` | TEXT | Localização administrativa (`municipio` em maiúsculas, sem acento) |
| `data_hora_local` | TEXT | Data e hora da detecção, hora de Brasília |
| `dist_anapolis_km` | REAL | Distância do foco até Anápolis (km) |
| `data` | TEXT (FK) | Dia da detecção |

## `vw_base_diaria` — view analítica (1.096 linhas)
Junta as tabelas acima. Colunas extras: `ano`, `mes`, `estacao`; `focos_go`, `focos_ate_100km`, `focos_ate_300km` aparecem como **0** (e não vazio) nos dias sem foco. É a base usada no notebook 03.

## Variáveis derivadas (notebook 03)
| Nome | Definição |
|---|---|
| `foco_alto_7d` | Soma de `focos_ate_300km` nos últimos 7 dias no quartil superior |
| `ar_seco` | `umidade_min_pct` < 30 % |
| dia ruim | PM2.5 médio diário ≥ percentil 95 (≈ 11 µg/m³) |
| limite OMS | 15 µg/m³ (referência diária da OMS, 2021) |

## Fontes
Ver o [README](../README.md#fontes-de-dados) e `dados/brutos/registro_coleta.csv` (URL e data de coleta de cada arquivo).
