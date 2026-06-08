# Release Notes - Atualização Importante na Configuração

## Quebra de Compatibilidade na Configuração (Breaking Change)

**Atenção:** A partir desta versão, o formato do arquivo `/etc/rclone-sync/sync.conf` foi alterado. 

O delimitador usado para separar o diretório local do remoto agora é o sinal de igualdade (`=`) em vez do espaço em branco. Essa mudança foi necessária para garantir suporte a diretórios que possuam espaços em seus nomes.

### Ação Necessária

Você precisará atualizar o seu arquivo `/etc/rclone-sync/sync.conf` atual. 
Se você não o atualizar, o serviço emitirá um erro e será encerrado automaticamente, evitando sincronizações em caminhos incorretos.

**Formato Antigo:**
```
/diretorio/local/minhas fotos gdrive:/backup/fotos
```

**Novo Formato:**
```
/diretorio/local/minhas fotos=gdrive:/backup/fotos
```

### Novidades e Melhorias
- **Debounce:** Introduzido um mecanismo de controle de chamadas simultâneas. O script agora acumula alterações rápidas e aguarda por um período (configurável via `DEBOUNCE_WAIT`, padrão 5 segundos) antes de disparar o `rclone sync`. Isso evita sobrecarga de CPU e gargalos de rede durante cópias massivas de arquivos.
- **Controle de Processos:** Correção na finalização do serviço. Agora o `inotifywait` e outras sub-rotinas são corretamente encerradas quando o serviço é interrompido.
