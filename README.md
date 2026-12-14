# Prática 01 — Escalonamento de processos

## Ambiente Docker

O ambiente usa Ubuntu 24.04 com GCC, GDB, Valgrind, `strace`, páginas de manual e
as ferramentas utilizadas nas atividades. Na pasta do projeto, construa a imagem
e abra o terminal do laboratório:

```bash
./so.sh build
./so.sh
```

No Linux, se necessário, torne o script executável uma vez com `chmod +x so.sh`.
Também é possível iniciá-lo com `bash so.sh`.

Os arquivos do projeto são montados em `/so`; alterações feitas dentro ou fora
do container permanecem na pasta do computador. Para compilar e executar um
programa diretamente:

```bash
./so.sh run escalona.c
./so.sh run pesos_nice.c 5 0 5
```

No terminal do container, os comandos equivalentes são:

```bash
gcc -Wall -Wextra -O2 -o escalona escalona.c
./escalona MATRICULA todos
gcc -Wall -Wextra -O2 -o pesos_nice pesos_nice.c
./pesos_nice 5 0 5
```

O container recebe somente a capacidade `SYS_PTRACE`, necessária para depurar
processos com GDB/strace; o perfil seccomp padrão do Docker permanece ativo.
O teste com `nice` negativo requer `CAP_SYS_NICE` adicional e não é habilitado
por padrão.

Para remover a imagem local e liberar espaço, execute `./so.sh limpar`.