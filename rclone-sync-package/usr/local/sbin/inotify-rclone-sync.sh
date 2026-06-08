#!/bin/bash

# Controle de processos órfãos
cleanup() {
    echo "Encerrando processos de sincronização em background..."
    pkill -P $$
    exit 0
}
trap cleanup SIGINT SIGTERM

# Configuration file
CONFIG_FILE="/etc/rclone-sync/sync.conf"
RCLONE_CONFIG="/root/.config/rclone/rclone.conf" 

# Extrai o valor de DEBOUNCE_WAIT (tempo em segundos). Se não existir, define como 5.
DEBOUNCE_WAIT=$(grep -E "^DEBOUNCE_WAIT=" "$CONFIG_FILE" | cut -d'=' -f2 | tr -d ' ')
DEBOUNCE_WAIT=${DEBOUNCE_WAIT:-5}

# Read the configuration file line by line
while read -r line; do
    # Remove leading/trailing whitespace
    line=$(echo "$line" | xargs)

    # Ignore empty lines and comments
    [ -z "$line" ] && continue
    [[ "$line" =~ ^#.*$ ]] && continue
    
    # Ignore the DEBOUNCE_WAIT declaration line itself
    [[ "$line" =~ ^DEBOUNCE_WAIT=.* ]] && continue

    # Validação do formato (exatamente um '=')
    num_equals=$(echo "$line" | tr -cd '=' | wc -c)
    if [ "$num_equals" -ne 1 ]; then
        echo "ERRO: Configuração inválida detectada no sync.conf."
        echo "Linha: '$line'"
        echo "Por favor, atualize o arquivo /etc/rclone-sync/sync.conf."
        echo "É obrigatório usar exatamente um sinal de '=' para separar o diretório local do remoto."
        echo "Exemplo: /diretorio/local=gdrive:/diretorio/remoto"
        exit 1
    fi

    # Separa os diretórios
    IFS='=' read -r local_dir remote_dir <<< "$line"

    # Monitor each directory listed in the configuration file
    /usr/bin/inotifywait -m -r -e modify,create,delete,move "$local_dir" |
    while true; do
        # Aguarda o primeiro evento
        read -r directory events filename || break
        
        # Debounce: continua lendo e descartando eventos até haver uma pausa de $DEBOUNCE_WAIT segundos
        while read -t "$DEBOUNCE_WAIT" -r directory events filename; do
            continue
        done
        
        # Dispara a sincronização
		/usr/bin/rclone sync -v --config "$RCLONE_CONFIG" "$local_dir" "$remote_dir" --syslog ## Loglevel: default (Error, Notice); -q (E); -v (E, N, I), -vv (E, N, I, D)
    done &
done < "$CONFIG_FILE"

wait
