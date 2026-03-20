-- =============================================================================
-- Taskium – Relational Database Schema
-- =============================================================================
-- Supports: user management, projects, tasks, events, role-based access
--           control (RBAC), activity tracking, notifications, and polymorphic
--           structures for flexible associations.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Extensions (PostgreSQL)
-- -----------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "pgcrypto";   -- gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS "citext";     -- case-insensitive text

-- =============================================================================
-- SECTION 1 – ROLE-BASED ACCESS CONTROL (RBAC)
-- =============================================================================

CREATE TABLE roles (
    id          SERIAL       PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE permissions (
    id          SERIAL       PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    resource    VARCHAR(50)  NOT NULL,   -- e.g. 'project', 'task', 'event'
    action      VARCHAR(50)  NOT NULL,   -- e.g. 'create', 'read', 'update', 'delete'
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (resource, action)
);

CREATE TABLE role_permissions (
    role_id       INT NOT NULL REFERENCES roles(id)       ON DELETE CASCADE,
    permission_id INT NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

-- =============================================================================
-- SECTION 2 – USERS
-- =============================================================================

CREATE TABLE users (
    id            SERIAL       PRIMARY KEY,
    username      CITEXT       NOT NULL UNIQUE,
    email         CITEXT       NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(150),
    avatar_url    VARCHAR(500),
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    deleted_at    TIMESTAMPTZ                            -- soft delete
);

CREATE TABLE user_roles (
    user_id     INT         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id     INT         NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    assigned_by INT         REFERENCES users(id) ON DELETE SET NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, role_id)
);

-- =============================================================================
-- SECTION 3 – PROJECTS
-- =============================================================================

CREATE TYPE project_status AS ENUM ('active', 'completed', 'archived', 'on_hold');

CREATE TABLE projects (
    id          SERIAL         PRIMARY KEY,
    name        VARCHAR(200)   NOT NULL,
    description TEXT,
    status      project_status NOT NULL DEFAULT 'active',
    owner_id    INT            NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    start_date  DATE,
    end_date    DATE,
    created_at  TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ                               -- soft delete
);

CREATE TYPE project_member_role AS ENUM ('admin', 'member', 'viewer');

CREATE TABLE project_members (
    project_id INT                 NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id    INT                 NOT NULL REFERENCES users(id)    ON DELETE CASCADE,
    role       project_member_role NOT NULL DEFAULT 'member',
    joined_at  TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    PRIMARY KEY (project_id, user_id)
);

-- =============================================================================
-- SECTION 4 – LABELS
-- =============================================================================

CREATE TABLE labels (
    id         SERIAL       PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    color      CHAR(7)      NOT NULL DEFAULT '#808080', -- hex color, e.g. #FF5733
    project_id INT          REFERENCES projects(id) ON DELETE CASCADE, -- NULL = global
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (name, project_id)
);

-- =============================================================================
-- SECTION 5 – TASKS
-- =============================================================================

CREATE TYPE task_status   AS ENUM ('todo', 'in_progress', 'review', 'done', 'cancelled');
CREATE TYPE task_priority AS ENUM ('low', 'medium', 'high', 'urgent');

CREATE TABLE tasks (
    id               SERIAL        PRIMARY KEY,
    title            VARCHAR(500)  NOT NULL,
    description      TEXT,
    status           task_status   NOT NULL DEFAULT 'todo',
    priority         task_priority NOT NULL DEFAULT 'medium',
    project_id       INT           REFERENCES projects(id) ON DELETE SET NULL,
    parent_task_id   INT           REFERENCES tasks(id)    ON DELETE SET NULL, -- subtask support
    reporter_id      INT           NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    assignee_id      INT           REFERENCES users(id)    ON DELETE SET NULL,
    due_date         TIMESTAMPTZ,
    estimated_hours  NUMERIC(6,2),
    actual_hours     NUMERIC(6,2),
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    deleted_at       TIMESTAMPTZ                           -- soft delete
);

CREATE TABLE task_assignments (
    task_id     INT         NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    user_id     INT         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    assigned_by INT         REFERENCES users(id) ON DELETE SET NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (task_id, user_id)
);

CREATE TABLE task_labels (
    task_id  INT NOT NULL REFERENCES tasks(id)  ON DELETE CASCADE,
    label_id INT NOT NULL REFERENCES labels(id) ON DELETE CASCADE,
    PRIMARY KEY (task_id, label_id)
);

CREATE TYPE dependency_type AS ENUM ('blocks', 'is_blocked_by', 'relates_to', 'duplicates');

CREATE TABLE task_dependencies (
    task_id           INT             NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    depends_on_task_id INT            NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    dependency_type   dependency_type NOT NULL DEFAULT 'relates_to',
    PRIMARY KEY (task_id, depends_on_task_id),
    CHECK (task_id <> depends_on_task_id)
);

-- =============================================================================
-- SECTION 6 – EVENTS
-- =============================================================================

CREATE TYPE event_type AS ENUM ('meeting', 'deadline', 'milestone', 'reminder', 'other');

CREATE TABLE events (
    id          SERIAL      PRIMARY KEY,
    title       VARCHAR(300) NOT NULL,
    description TEXT,
    event_type  event_type   NOT NULL DEFAULT 'other',
    start_time  TIMESTAMPTZ  NOT NULL,
    end_time    TIMESTAMPTZ,
    is_all_day  BOOLEAN      NOT NULL DEFAULT FALSE,
    location    VARCHAR(500),
    project_id  INT          REFERENCES projects(id) ON DELETE SET NULL,
    created_by  INT          NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CHECK (end_time IS NULL OR end_time >= start_time)
);

CREATE TYPE attendance_status AS ENUM ('pending', 'accepted', 'declined', 'tentative');

CREATE TABLE event_attendees (
    event_id   INT               NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id    INT               NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
    status     attendance_status NOT NULL DEFAULT 'pending',
    responded_at TIMESTAMPTZ,
    PRIMARY KEY (event_id, user_id)
);

-- =============================================================================
-- SECTION 7 – POLYMORPHIC STRUCTURES
-- =============================================================================

-- Supported entity types shared across polymorphic tables
CREATE TYPE entity_type AS ENUM ('task', 'project', 'event', 'comment');

-- ------- Comments (threaded, polymorphic) ------------------------------------

CREATE TABLE comments (
    id               SERIAL      PRIMARY KEY,
    content          TEXT        NOT NULL,
    author_id        INT         NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    commentable_type entity_type NOT NULL,
    commentable_id   INT         NOT NULL,
    parent_comment_id INT        REFERENCES comments(id) ON DELETE SET NULL, -- threaded replies
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at       TIMESTAMPTZ                           -- soft delete
);

CREATE INDEX idx_comments_commentable ON comments (commentable_type, commentable_id)
    WHERE deleted_at IS NULL;

-- ------- Attachments (polymorphic) -------------------------------------------

CREATE TABLE attachments (
    id               SERIAL       PRIMARY KEY,
    file_name        VARCHAR(255) NOT NULL,
    file_path        TEXT         NOT NULL,
    file_size        BIGINT       NOT NULL,               -- bytes
    mime_type        VARCHAR(127) NOT NULL,
    uploader_id      INT          NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    attachable_type  entity_type  NOT NULL,
    attachable_id    INT          NOT NULL,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_attachments_attachable ON attachments (attachable_type, attachable_id);

-- =============================================================================
-- SECTION 8 – ACTIVITY TRACKING
-- =============================================================================

CREATE TABLE activity_logs (
    id          BIGSERIAL    PRIMARY KEY,
    user_id     INT          REFERENCES users(id) ON DELETE SET NULL,
    action      VARCHAR(100) NOT NULL,   -- e.g. 'created', 'updated', 'deleted', 'assigned'
    entity_type VARCHAR(50)  NOT NULL,   -- e.g. 'task', 'project', 'event'
    entity_id   INT          NOT NULL,
    old_values  JSONB,                   -- state before the change
    new_values  JSONB,                   -- state after the change
    ip_address  INET,
    user_agent  TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_activity_logs_entity   ON activity_logs (entity_type, entity_id);
CREATE INDEX idx_activity_logs_user     ON activity_logs (user_id, created_at DESC);

-- =============================================================================
-- SECTION 9 – NOTIFICATIONS
-- =============================================================================

CREATE TABLE notifications (
    id               BIGSERIAL    PRIMARY KEY,
    recipient_id     INT          NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    sender_id        INT          REFERENCES users(id) ON DELETE SET NULL,
    type             VARCHAR(100) NOT NULL,  -- e.g. 'task_assigned', 'comment_added', 'event_reminder'
    title            VARCHAR(300) NOT NULL,
    message          TEXT,
    is_read          BOOLEAN      NOT NULL DEFAULT FALSE,
    read_at          TIMESTAMPTZ,
    notifiable_type  entity_type,           -- polymorphic: optional link to source entity
    notifiable_id    INT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_recipient ON notifications (recipient_id, is_read, created_at DESC);

-- =============================================================================
-- SECTION 10 – TRIGGERS: auto-update updated_at
-- =============================================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'users', 'roles', 'permissions',
        'projects', 'tasks', 'events', 'comments'
    ] LOOP
        EXECUTE format(
            'CREATE TRIGGER trg_%s_updated_at
             BEFORE UPDATE ON %I
             FOR EACH ROW EXECUTE FUNCTION set_updated_at()',
            t, t
        );
    END LOOP;
END;
$$;

-- =============================================================================
-- SECTION 11 – SEED: default roles & permissions
-- =============================================================================

INSERT INTO roles (name, description) VALUES
    ('admin',   'Full access to all resources'),
    ('manager', 'Can manage projects, tasks, and events'),
    ('member',  'Can view and update assigned tasks'),
    ('viewer',  'Read-only access');

INSERT INTO permissions (name, description, resource, action) VALUES
    -- projects
    ('project.create', 'Create a project',  'project', 'create'),
    ('project.read',   'View a project',    'project', 'read'),
    ('project.update', 'Update a project',  'project', 'update'),
    ('project.delete', 'Delete a project',  'project', 'delete'),
    -- tasks
    ('task.create',    'Create a task',     'task',    'create'),
    ('task.read',      'View a task',       'task',    'read'),
    ('task.update',    'Update a task',     'task',    'update'),
    ('task.delete',    'Delete a task',     'task',    'delete'),
    ('task.assign',    'Assign a task',     'task',    'assign'),
    -- events
    ('event.create',   'Create an event',   'event',   'create'),
    ('event.read',     'View an event',     'event',   'read'),
    ('event.update',   'Update an event',   'event',   'update'),
    ('event.delete',   'Delete an event',   'event',   'delete'),
    -- users
    ('user.create',    'Create a user',     'user',    'create'),
    ('user.read',      'View a user',       'user',    'read'),
    ('user.update',    'Update a user',     'user',    'update'),
    ('user.delete',    'Delete a user',     'user',    'delete');

-- admin → all permissions
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r CROSS JOIN permissions p WHERE r.name = 'admin';

-- manager → projects + tasks + events (no user management)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r JOIN permissions p ON p.resource IN ('project','task','event')
WHERE r.name = 'manager';

-- member → read projects, create/read/update tasks, read events
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r JOIN permissions p
    ON (p.resource = 'project' AND p.action = 'read')
    OR (p.resource = 'task'    AND p.action IN ('create','read','update'))
    OR (p.resource = 'event'   AND p.action = 'read')
WHERE r.name = 'member';

-- viewer → read-only on everything
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r JOIN permissions p ON p.action = 'read'
WHERE r.name = 'viewer';
