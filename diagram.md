# Taskium Database Diagram

## Legenda rápida

- Cardinalidade: `||` = 1, `o{` = N.
- Tipos/flags: Int, V(x), Txt, Ts, Dt, Dec, Bool; NN, PK, FK, UQ.
- Campos de auditoria: `created_at`, `updated_at` (exceto onde não declarados).

## Diagrama ER

```mermaid
erDiagram
    USERS ||--o{ USERS_ADDRESS : user_id
    USERS ||--|| USER_DETAILS : user_id
    USER_DETAILS }o--|| ROLES : role_id
    USER_DETAILS }o--|| STATUS : status_id
    ROLES }o--|| PERMISSOES : permissao_id

    USERS ||--o{ USER_ANOTACOES : user_id
    ANOTACOES ||--o{ USER_ANOTACOES : anotacoes_id

    USERS ||--o{ USER_PREFERENCIAS : user_id
    PREFERENCIAS ||--o{ USER_PREFERENCIAS : preferencia_id

    STATUS_TAREFA ||--o{ TAREFAS : status_tarefa_id
    USERS ||--o{ TAREFAS : criado_por
    USERS ||--o{ USER_TAREFAS : user_id
    TAREFAS ||--o{ USER_TAREFAS : tarefa_id
    USERS ||--o{ COMENTARIOS : user_id
    TAREFAS ||--o{ COMENTARIOS : tarefa_id
    USERS ||--o{ HISTORICO_TAREFAS : user_id
    TAREFAS ||--o{ HISTORICO_TAREFAS : tarefa_id
    CATEGORIAS_TAREFAS ||--o{ TAREFAS : categoria_id

    USERS ||--o{ EVENTOS : user_id
    USERS ||--o{ EVENTOS_USERS : user_id
    EVENTOS ||--o{ EVENTOS_USERS : evento_id

    PREMIACOES ||--o{ CONQUISTAS : premiacao_id
    USERS ||--o{ CONQUISTA_USERS : user_id
    CONQUISTAS ||--o{ CONQUISTA_USERS : conquista_id

    USERS ||--o{ REGULAMENTO_USERS : user_id
    REGULAMENTOS ||--o{ REGULAMENTO_USERS : regulamento_id

    USERS ||--o{ AUDIT : user_id
    USERS ||--o{ LOG_SESSOES : user_id

    USERS ||--o{ ANEXOS : user_id
    TAREFAS ||--o{ ANEXOS : tarefa_id

    USERS ||--o{ NOTIFICACOES : user_id
```

## Observações

- `CATEGORIAS_TAREFAS` se relaciona a `TAREFAS` via campo `categoria_id` assumido (a coluna é implícita na descrição).
- Para tipos e colunas completas, consulte a seção de tabelas em [README.md](README.md).
