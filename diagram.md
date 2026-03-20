# Taskium – Entity Relationship Diagram

```mermaid
erDiagram

    %% ── RBAC ────────────────────────────────────────────────────────────────
    roles {
        int     id          PK
        varchar name        UK
        text    description
        ts      created_at
        ts      updated_at
    }

    permissions {
        int     id          PK
        varchar name        UK
        text    description
        varchar resource
        varchar action
        ts      created_at
    }

    role_permissions {
        int role_id       FK
        int permission_id FK
    }

    roles        ||--o{ role_permissions : "grants"
    permissions  ||--o{ role_permissions : "granted via"

    %% ── USERS ───────────────────────────────────────────────────────────────
    users {
        int     id            PK
        citext  username      UK
        citext  email         UK
        varchar password_hash
        varchar full_name
        varchar avatar_url
        bool    is_active
        ts      created_at
        ts      updated_at
        ts      deleted_at
    }

    user_roles {
        int user_id     FK
        int role_id     FK
        int assigned_by FK
        ts  assigned_at
    }

    users ||--o{ user_roles      : "has"
    roles ||--o{ user_roles      : "assigned to"
    users ||--o{ user_roles      : "assigns (assigned_by)"

    %% ── PROJECTS ─────────────────────────────────────────────────────────────
    projects {
        int     id          PK
        varchar name
        text    description
        enum    status
        int     owner_id    FK
        date    start_date
        date    end_date
        ts      created_at
        ts      updated_at
        ts      deleted_at
    }

    project_members {
        int  project_id FK
        int  user_id    FK
        enum role
        ts   joined_at
    }

    users    ||--o{ projects        : "owns"
    projects ||--o{ project_members : "has member"
    users    ||--o{ project_members : "belongs to"

    %% ── LABELS ───────────────────────────────────────────────────────────────
    labels {
        int     id         PK
        varchar name
        char    color
        int     project_id FK
        ts      created_at
    }

    projects ||--o{ labels : "has (project-scoped)"

    %% ── TASKS ────────────────────────────────────────────────────────────────
    tasks {
        int      id              PK
        varchar  title
        text     description
        enum     status
        enum     priority
        int      project_id      FK
        int      parent_task_id  FK
        int      reporter_id     FK
        int      assignee_id     FK
        ts       due_date
        numeric  estimated_hours
        numeric  actual_hours
        ts       created_at
        ts       updated_at
        ts       deleted_at
    }

    task_assignments {
        int task_id     FK
        int user_id     FK
        int assigned_by FK
        ts  assigned_at
    }

    task_labels {
        int task_id  FK
        int label_id FK
    }

    task_dependencies {
        int  task_id            FK
        int  depends_on_task_id FK
        enum dependency_type
    }

    projects ||--o{ tasks             : "contains"
    tasks    ||--o{ tasks             : "subtask of (parent_task_id)"
    users    ||--o{ tasks             : "reports"
    users    ||--o{ tasks             : "assigned to (assignee_id)"
    tasks    ||--o{ task_assignments  : "has assignment"
    users    ||--o{ task_assignments  : "assigned"
    tasks    ||--o{ task_labels       : "tagged with"
    labels   ||--o{ task_labels       : "applied to"
    tasks    ||--o{ task_dependencies : "depends on"

    %% ── EVENTS ───────────────────────────────────────────────────────────────
    events {
        int     id          PK
        varchar title
        text    description
        enum    event_type
        ts      start_time
        ts      end_time
        bool    is_all_day
        varchar location
        int     project_id  FK
        int     created_by  FK
        ts      created_at
        ts      updated_at
    }

    event_attendees {
        int  event_id    FK
        int  user_id     FK
        enum status
        ts   responded_at
    }

    projects ||--o{ events          : "hosts"
    users    ||--o{ events          : "creates"
    events   ||--o{ event_attendees : "has attendee"
    users    ||--o{ event_attendees : "attends"

    %% ── POLYMORPHIC ──────────────────────────────────────────────────────────
    comments {
        int  id                PK
        text content
        int  author_id         FK
        enum commentable_type
        int  commentable_id
        int  parent_comment_id FK
        ts   created_at
        ts   updated_at
        ts   deleted_at
    }

    attachments {
        int     id              PK
        varchar file_name
        varchar file_path
        bigint  file_size
        varchar mime_type
        int     uploader_id     FK
        enum    attachable_type
        int     attachable_id
        ts      created_at
    }

    users    ||--o{ comments    : "writes"
    comments ||--o{ comments    : "reply to (parent_comment_id)"
    users    ||--o{ attachments : "uploads"

    %% ── ACTIVITY TRACKING ────────────────────────────────────────────────────
    activity_logs {
        bigint  id          PK
        int     user_id     FK
        varchar action
        varchar entity_type
        int     entity_id
        jsonb   old_values
        jsonb   new_values
        inet    ip_address
        text    user_agent
        ts      created_at
    }

    users ||--o{ activity_logs : "performs"

    %% ── NOTIFICATIONS ────────────────────────────────────────────────────────
    notifications {
        bigint  id              PK
        int     recipient_id    FK
        int     sender_id       FK
        varchar type
        varchar title
        text    message
        bool    is_read
        ts      read_at
        enum    notifiable_type
        int     notifiable_id
        ts      created_at
    }

    users ||--o{ notifications : "receives (recipient)"
    users ||--o{ notifications : "sends (sender)"
```

## Table Overview

| Section | Tables |
|---------|--------|
| **RBAC** | `roles`, `permissions`, `role_permissions` |
| **Users** | `users`, `user_roles` |
| **Projects** | `projects`, `project_members` |
| **Labels** | `labels` |
| **Tasks** | `tasks`, `task_assignments`, `task_labels`, `task_dependencies` |
| **Events** | `events`, `event_attendees` |
| **Polymorphic** | `comments`, `attachments` |
| **Activity** | `activity_logs` |
| **Notifications** | `notifications` |

> **Polymorphic columns** (`commentable_type / commentable_id`, `attachable_type / attachable_id`, `notifiable_type / notifiable_id`, `entity_type / entity_id`) follow the Rails-style pattern: the `_type` column holds the entity name (`'task'`, `'project'`, `'event'`, `'comment'`) and the `_id` column holds the primary key in that entity's table.
