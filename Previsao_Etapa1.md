# Prática 1 — Escalonamento de Processos
## Previsão manual · Etapa 1

**Aluno(a):** ______________________________  
**Matrícula:** 20231094040020  
**Conferência:** C124

> O roteiro exige a previsão feita à mão e a entrega de uma foto da folha. Este documento organiza os cálculos para conferência; transcreva-os à mão antes de entregar a Etapa 1.

### Carga individual

| Processo | Chegada | Duração | Prioridade |
|---|---:|---:|---:|
| P1 | 0 | 8 | 1 |
| P2 | 0 | 6 | 1 |
| P3 | 2 | 5 | 2 |
| P4 | 4 | 8 | 5 |
| P5 | 7 | 3 | 4 |

**Convenções:** menor prioridade numérica é mais alta; desempate pela ordem de entrada na fila; no RR, quantum = 2 e chegadas do instante entram antes do processo preemptado. Retorno = fim − chegada; espera total = retorno − duração; resposta = primeiro início − chegada. Trocas contam apenas mudanças entre processos diferentes, sem custo no tempo simulado.

## FCFS

**Gantt (instante : processo):** `0 P1 8 P2 14 P3 19 P4 27 P5 30`

| Processo | Fim | Retorno | Espera | Resposta |
|---|---:|---:|---:|---:|
| P1 | 8 | 8 | 0 | 0 |
| P2 | 14 | 14 | 8 | 8 |
| P3 | 19 | 17 | 12 | 12 |
| P4 | 27 | 23 | 15 | 15 |
| P5 | 30 | 23 | 20 | 20 |

**Médias:** retorno 17,00; espera 11,00; resposta 11,00; trocas de contexto 4.

## SJF (não preemptivo)

**Gantt (instante : processo):** `0 P2 6 P3 11 P5 14 P1 22 P4 30`

| Processo | Fim | Retorno | Espera | Resposta |
|---|---:|---:|---:|---:|
| P1 | 22 | 22 | 14 | 14 |
| P2 | 6 | 6 | 0 | 0 |
| P3 | 11 | 9 | 4 | 4 |
| P4 | 30 | 26 | 18 | 18 |
| P5 | 14 | 7 | 4 | 4 |

**Médias:** retorno 14,00; espera 8,00; resposta 8,00; trocas de contexto 4.

## SRTF

**Gantt (instante : processo):** `0 P2 6 P3 7 P5 10 P3 14 P1 22 P4 30`

| Processo | Fim | Retorno | Espera | Resposta |
|---|---:|---:|---:|---:|
| P1 | 22 | 22 | 14 | 14 |
| P2 | 6 | 6 | 0 | 0 |
| P3 | 14 | 12 | 7 | 4 |
| P4 | 30 | 26 | 18 | 18 |
| P5 | 10 | 3 | 0 | 0 |

**Médias:** retorno 13,80; espera 7,80; resposta 7,20; trocas de contexto 5.

## Round Robin (quantum 2)

**Gantt (instante : processo):** `0 P1 2 P2 4 P3 6 P1 8 P4 10 P2 12 P3 14 P5 16 P1 18 P4 20 P2 22 P3 23 P5 24 P1 26 P4 30`

| Processo | Fim | Retorno | Espera | Resposta |
|---|---:|---:|---:|---:|
| P1 | 26 | 26 | 18 | 0 |
| P2 | 22 | 22 | 16 | 2 |
| P3 | 23 | 21 | 16 | 2 |
| P4 | 30 | 26 | 18 | 4 |
| P5 | 24 | 17 | 14 | 7 |

**Médias:** retorno 22,40; espera 16,40; resposta 3,00; trocas de contexto 14.

## Prioridade preemptiva

**Gantt (instante : processo):** `0 P1 8 P2 14 P3 19 P5 22 P4 30`

| Processo | Fim | Retorno | Espera | Resposta |
|---|---:|---:|---:|---:|
| P1 | 8 | 8 | 0 | 0 |
| P2 | 14 | 14 | 8 | 8 |
| P3 | 19 | 17 | 12 | 12 |
| P4 | 30 | 26 | 18 | 18 |
| P5 | 22 | 15 | 12 | 12 |

**Médias:** retorno 16,00; espera 10,00; resposta 10,00; trocas de contexto 4.

## Parte B — previsão de CPU pelos pesos nice

Peso nice 0 = 1024; peso nice 8 = 172. Percentual previsto = peso individual ÷ soma dos pesos × 100.

| Cenário | Cálculo | Previsão |
|---|---|---|
| nice 0 × nice 8 | 1024 / (1024 + 172); 172 / 1196 | nice 0: 85,62%; nice 8: 14,38% |
| nice 0 × nice 8 × nice 8 | 1024 / 1368; 172 / 1368 | nice 0: 74,85%; cada nice 8: 12,57% |
| nice 8 × nice 8 | 172 / (172 + 172) | 50% para cada processo |

**Conferência da previsão:** a menor espera prevista é do SRTF (7,80); a menor resposta é do RR (3,00). O SRTF reduz o tempo total na fila, enquanto o RR permite que todos iniciem cedo. O SRTF preempta P3 em t=7, quando P5 chega com duração 3 e P3 tem 4 restantes.
