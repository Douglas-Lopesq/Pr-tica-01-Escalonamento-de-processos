#!/usr/bin/env bash
# Atalho para o ambiente Linux da disciplina de Sistemas Operacionais.
set -euo pipefail

IMAGEM="${SO_IMAGE:-so-ifrn}"
PASTA="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

uso() {
    cat <<'EOF'
Uso:
  ./so.sh [shell]             Abre um terminal no ambiente
  ./so.sh build               (Re)constrói a imagem Docker
  ./so.sh run arquivo.c [...] Compila e executa um programa C
  ./so.sh exec "comando"       Executa um comando no container em execução
  ./so.sh limpar              Remove a imagem local
EOF
}

precisa_docker() {
    if ! command -v docker >/dev/null 2>&1; then
        echo "Erro: Docker não encontrado. Instale e inicie o Docker primeiro." >&2
        exit 1
    fi
    if ! docker info >/dev/null 2>&1; then
        echo "Erro: não foi possível acessar o daemon do Docker. Inicie o Docker e tente novamente." >&2
        exit 1
    fi
}

construir() {
    docker build -t "$IMAGEM" "$PASTA"
}

garantir_imagem() {
    if ! docker image inspect "$IMAGEM" >/dev/null 2>&1; then
        construir
    fi
}

argumentos_run=(run --rm -it --name so-lab -v "$PASTA:/so" -w /so --cap-add=SYS_PTRACE)

# No Linux, executar com o UID/GID do usuário evita criar arquivos root na pasta montada.
if [[ "$(uname -s)" == Linux ]]; then
    argumentos_run+=(--user "$(id -u):$(id -g)" -e HOME=/tmp)
fi

acao="${1:-shell}"
case "$acao" in
    build)
        precisa_docker
        construir
        ;;
    shell)
        precisa_docker
        garantir_imagem
        docker "${argumentos_run[@]}" "$IMAGEM" /bin/bash -i
        ;;
    run)
        precisa_docker
        if [[ $# -lt 2 ]]; then
            echo "Erro: informe o arquivo .c a compilar." >&2
            uso >&2
            exit 2
        fi
        fonte="$2"
        shift 2
        garantir_imagem
        docker "${argumentos_run[@]}" "$IMAGEM" /bin/bash -lc \
            'fonte="$1"; shift; bin="${fonte%.*}"; gcc -Wall -Wextra -g -pthread -fopenmp -o "$bin" "$fonte" && exec "./$bin" "$@"' \
            so-lab-run "$fonte" "$@"
        ;;
    exec)
        precisa_docker
        if [[ $# -lt 2 ]]; then
            echo 'Erro: informe o comando entre aspas, por exemplo: ./so.sh exec "gcc --version"' >&2
            exit 2
        fi
        shift
        docker exec -it so-lab /bin/bash -lc "$*"
        ;;
    limpar|clean)
        precisa_docker
        docker image rm -f "$IMAGEM"
        ;;
    -h|--help|help)
        uso
        ;;
    *)
        echo "Erro: ação desconhecida: $acao" >&2
        uso >&2
        exit 2
        ;;
esac