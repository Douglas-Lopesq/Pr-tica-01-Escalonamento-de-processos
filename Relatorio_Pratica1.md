# Prática 1 — Escalonamento de Processos · Relatório

**Aluno(a):** ______________________________  
**Matrícula:** 20231094040020  
**Conferência:** C124  
**Execução:** 13/12/2026

## Carga individual e Etapa 2 — confronto das médias

| Processo | Chegada | Duração | Prioridade |
|---|---:|---:|---:|
| P1 | 0 | 8 | 1 |
| P2 | 0 | 6 | 1 |
| P3 | 2 | 5 | 2 |
| P4 | 4 | 8 | 5 |
| P5 | 7 | 3 | 4 |

Valores por algoritmo: **retorno / espera total / resposta / trocas de contexto**. RR usa quantum 2.

| Algoritmo | Previsão manual | Programa original | Programa corrigido |
|---|---|---|---|
| FCFS | 17,00 / 11,00 / 11,00 / 4 | 17,00 / 11,00 / 11,00 / 4 | 17,00 / 11,00 / 11,00 / 4 |
| SJF | 14,00 / 8,00 / 8,00 / 4 | 14,00 / 8,00 / 8,00 / 4 | 14,00 / 8,00 / 8,00 / 4 |
| SRTF | 13,80 / 7,80 / 7,20 / 5 | 13,80 / 7,20 / 7,20 / 5 | 13,80 / 7,80 / 7,20 / 5 |
| RR q=2 | 22,40 / 16,40 / 3,00 / 14 | 22,60 / 1,60 / 1,60 / 26 | 22,40 / 16,40 / 3,00 / 14 |
| Prioridade | 16,00 / 10,00 / 10,00 / 4 | 16,00 / 10,00 / 10,00 / 4 | 16,00 / 10,00 / 10,00 / 4 |

FCFS, SJF e Prioridade conferiram. No SRTF, o Gantt conferiu, mas a espera total original não. O RR original divergiu no Gantt e nas métricas; após as correções, todos os resultados conferem com a previsão.

### Diferenças da Etapa 2

| Algoritmo | Processo/métrica | Minha previsão | Programa original | Quem errou? / motivo |
|---|---|---:|---:|---|
| SRTF | Espera média | 7,80 | 7,20 | Programa: reportava o tempo de resposta no campo espera; a fila após preempção não era contabilizada. |
| RR q=2 | Gantt, quantum e trocas | fatias de até 2; 14 trocas | várias fatias de 1; 26 trocas | Programa: a fatia de CPU não era reiniciada ao despachar outro processo. |
| RR q=2 | Espera / resposta médias | 16,40 / 3,00 | 1,60 / 1,60 | Programa: a métrica espera usava a fórmula da resposta. |

FCFS, SJF e Prioridade: sem diferenças na previsão e no programa original.

## Etapa 3 — defeitos encontrados e correções

| Defeito | Código antes → depois | Conceito | Evidência da saída |
|---|---|---|---|
| **Round Robin: quantum acumulado entre processos.** A fatia não era zerada ao trocar de processo; por isso o quantum 2 virava fatias de 1 tick. | Antes: `cur = retira(escolhe(a, p));`<br>Depois, em [escalona.c](escalona.c#L153): `cur = retira(escolhe(a, p)); fatia = 0;` | Cada despacho inicia um novo quantum para o processo selecionado. | Original: P1 0–2, P2 2–3, P3 3–4… e 26 trocas. Corrigido: P1 0–2, P2 2–4, P3 4–6… e 14 trocas. |
| **Espera calculava apenas resposta.** `início − chegada` não conta o tempo na fila depois de uma preempção. | Antes: `return p->inicio - p->chegada;`<br>Depois, em [escalona.c](escalona.c#L122): `return p->fim - p->chegada - p->duracao;` | Espera total = retorno − duração; resposta continua sendo primeiro início − chegada. | Espera média SRTF: 7,20 original → 7,80 corrigida. No RR corrigido, resposta média 3,00 e espera média 16,40. |

**Gantt SRTF:** `0 P2 6 P3 7 P5 10 P3 14 P1 22 P4 30`. Em t=7, P5 (duração 3) preempta P3, que tem 4 restantes.

## Etapa 4 — escalonador real do Linux

Peso nice 0 = 1024; peso nice 8 = 172. Previsão: 0×8 = 85,62%/14,38%; 0×8×8 = 74,85%/12,57%/12,57%; 8×8 = 50%/50%. Medições de 5 segundos executadas no container:

| Execução | % medida (vs. prevista) | PIDs | Trocas involuntárias |
|---|---|---|---|
| 0 × 8 | 85,6% / 14,4% (85,6% / 14,4%) | 15 / 16 | 593 / 267 |
| 0 × 8 × 8 | 74,8% / 12,7% / 12,6% (74,9% / 12,6% / 12,6%) | 16 / 17 / 18 | 575 / 232 / 239 |
| 8 × 8 | 50,0% / 50,0% (50% / 50%) | 17 / 18 | 862 / 875 |

As medições ficaram muito próximas do esperado; pequenas diferenças vêm de arredondamento e variação do escalonamento. Dois processos com o mesmo nice têm pesos iguais e dividem a CPU igualmente.

## Respostas às questões do roteiro

1. **Menor espera média:** SRTF, 7,80. **Menor resposta média:** RR, 3,00. SRTF reduz o tempo total na fila; RR dá a todos oportunidade de iniciar cedo, mas multiplica as retomadas.
2. P5 foi o mais prejudicado no FCFS: esperou 20 unidades (só começou em t=27). No SJF, sua espera caiu para 4 (começou em t=11); no RR, foi 14 (primeira execução em t=14), conforme os Gantts.
3. Sim. Em t=7, P5 chegou com duração 3 e tirou P3 da CPU; P3 tinha 4 unidades restantes. P3 retomou em t=10.
4. RR teve **10 trocas a mais** que FCFS (14 contra 4). Cada troca real consome tempo do kernel para salvar/restaurar contexto e pode prejudicar caches/TLB; o simulador considera custo zero.
5. Sim: 85,6%/14,4%; 74,8%/12,7%/12,6%; e 50%/50%. No caso N×N, pesos iguais significam partes iguais da CPU, qualquer que seja N.

> **Pendências do roteiro:** anexar foto da previsão escrita à mão e inserir link do vídeo (até 3 min) após gravá-lo. Saídas completas: [saida-original.txt](saida-original.txt), [saida-corrigida.txt](saida-corrigida.txt) e [pesos.txt](pesos.txt).
