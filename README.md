# Taskium Database

## Visão geral

Taskium Database define o esquema relacional de um sistema de gestão de tarefas colaborativo e gamificado. Com modelagem de usuários, roles/permissões, tarefas, eventos, histórico, anotações e conquistas, o projeto suporta rastreamento completo de atividades, controle de acesso e jornada do usuário.

### Características principais

- Usuários e perfis detalhados (USERS, USERS_ADDRESS, USER_DETAILS)
- Autenticação e autorização com papéis, status e permissões (ROLES, STATUS, PERMISSOES)
- Gestão completa de tarefas, progresso e histórico (TAREFAS, STATUS_TAREFA, HISTORICO_TAREFAS, USER_TAREFAS, COMENTARIOS)
- Eventos e participação de equipe (EVENTOS, EVENTOS_USERS)
- Gamificação e recompensas (PREMIACOES, CONQUISTAS, CONQUISTA_USERS)
- Preferências e anotações personalizáveis (PREFERENCIAS, ANOTACOES e tabelas associativas)
- Modelo auditável com timestamps padrão em todas as tabelas

### Por que usar

- Arquitetura normalizada e extensível;
- Facilita integração com APIs REST/GraphQL;
- Base sólida para apps de produtividade, CRM interno ou plataformas de engajamento de usuários.
