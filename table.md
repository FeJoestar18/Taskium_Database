# Taskium - Table Model (Markdown Table Format)

Documento técnico de referência de tabelas com colunas, chaves e relacionamentos.

## Notação

- NN: NOT NULL
- PK: Primary Key
- FK: Foreign Key
- UQ: Unique
- Tipos: Int, V(x), Txt, Ts, Dt, Dec, Bool

---

## USERS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| cpf | V(14) | NN, UQ | | |
| email | V(100) | NN, UQ | | |
| telefone | V(15) | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

Relacionamentos de Usuários:

- USERS_ADDRESS.user_id
- USER_DETAILS.user_id
- USER_ANOTACOES.user_id
- USER_PREFERENCIAS.user_id
- TAREFAS.criado_por
- USER_TAREFAS.user_id
- COMENTARIOS.user_id
- AUDIT.user_id
- LOG_SESSOES.user_id
- HISTORICO_TAREFAS.user_id
- EVENTOS.user_id
- EVENTOS_USERS.user_id
- CONQUISTA_USERS.user_id
- REGULAMENTO_USERS.user_id
- ANEXOS.user_id
- NOTIFICACOES.user_id

---

## USERS_ADDRESS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| cep | V(10) | NN | | |
| rua | V(100) | NN | | |
| numero_rua | V(10) | NN | | |
| complemento | V(50) | | | |
| bairro | V(50) | NN | | |
| cidade | V(50) | NN | | |
| estado | V(50) | NN | | |
| pais | V(50) | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## USER_DETAILS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK, UQ | USERS(id) | Relacionamento 1:1 |
| data_de_aniversario | Dt | | | |
| telefone_reserva | V(15) | | | |
| email_reserva | V(100) | | | |
| role_id | Int | FK | ROLES(id) | |
| status_id | Int | FK | STATUS(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## ROLES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(50) | NN, UQ | | |
| descricao | V(200) | NN | | |
| permissao_id | Int | FK | PERMISSOES(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## STATUS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(50) | NN, UQ | | |
| descricao | V(200) | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## PERMISSOES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(50) | NN, UQ | | |
| descricao | V(200) | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## ANOTACOES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | V(200) | NN | | |
| anotacao | Txt | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## USER_ANOTACOES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| anotacoes_id | Int | FK | ANOTACOES(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## PREFERENCIAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| name | V(100) | NN | | |
| descricao | V(200) | NN | | |
| ativo | Bool | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## USER_PREFERENCIAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| preferencia_id | Int | FK | PREFERENCIAS(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## STATUS_TAREFA

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(50) | NN, UQ | | |
| cor | V(7) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## TAREFAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | Txt | | | |
| detalhes | Txt | | | |
| horas | Int | | | |
| status_tarefa_id | Int | FK | STATUS_TAREFA(id) | |
| criado_por | Int | FK | USERS(id) | |
| data_vencimento | Dt | | | |
| prioridade | V(20) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## USER_TAREFAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| tarefa_id | Int | FK | TAREFAS(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## COMENTARIOS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| descricao | Txt | NN | | |
| user_id | Int | FK | USERS(id) | |
| tarefa_id | Int | FK | TAREFAS(id) | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## HISTORICO_TAREFAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| tarefa_id | Int | FK | TAREFAS(id) | |
| old_status_value | V(50) | | | |
| new_status_value | V(50) | NN | | |
| motivo | Txt | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## EVENTOS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | Txt | | | |
| user_id | Int | FK | USERS(id) | |
| data_inicio | Ts | NN | | |
| data_fim | Ts | | | |
| localizacao | V(100) | | | |
| tipo_evento | V(50) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## EVENTOS_USERS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| evento_id | Int | FK | EVENTOS(id) | |
| status_participacao | V(20) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## PREMIACOES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | Txt | | | |
| valor | Dec(10,2) | | | |
| tipo | V(50) | | | |
| icone | V(100) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## CONQUISTAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | Txt | | | |
| premiacao_id | Int | FK | PREMIACOES(id) | |
| criterio | Txt | | | |
| pontos | Int | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## CONQUISTA_USERS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| conquista_id | Int | FK | CONQUISTAS(id) | |
| conquistado_em | Ts | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## REGULAMENTOS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| pdf | V(255) | NN | | |
| versao | V(20) | | | |
| ativo | Bool | | | |
| data_vigencia | Dt | NN | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## REGULAMENTO_USERS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| user_id | Int | FK | USERS(id) | |
| regulamento_id | Int | FK | REGULAMENTOS(id) | |
| aceito_em | Ts | NN | | |
| ip_address | V(45) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## CATEGORIAS_TAREFAS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| descricao | V(200) | | | |
| cor | V(7) | | | |
| icone | V(100) | | | |

---

## ANEXOS

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| nome | V(100) | NN | | |
| arquivo | V(255) | | | |
| tipo | V(50) | | | |
| tamanho | Int | | | |
| tarefa_id | Int | FK | TAREFAS(id) | |
| user_id | Int | FK | USERS(id) | |

---

## NOTIFICACOES

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| titulo | V(100) | NN | | |
| mensagem | Txt | | | |
| user_id | Int | FK | USERS(id) | |
| lida | Bool | | | |
| tipo | V(50) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |

---

## AUDIT

| Coluna | Tipo | Restrição | Referência | Observações |
|---|---|---|---|---|
| id | Int | PK | | |
| tabela | V(50) | NN | | |
| registro_id | Int | NN | | |
| operacao | V(20) | NN | | |
| user_id | Int | FK | USERS(id) | |
| dados_antigos | Txt | | | |
| dados_novos | Txt | | | |
| ip_address | V(45) | | | |
| created_at | Ts | NN | | |
| updated_at | Ts | NN | | |
