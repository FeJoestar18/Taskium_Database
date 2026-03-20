# Taskium – Database Diagram

Relational database designed to support **user management**, **projects**, **tasks**, and **events**.
It includes **role-based access control (RBAC)**, **activity tracking**, **notifications**, and **polymorphic structures** for flexible associations.

Built with scalability, organisation, and real-world application in mind.

---

## 📁 Files

| File | Description |
|------|-------------|
| [`schema.sql`](schema.sql) | Full PostgreSQL DDL – tables, indexes, triggers, and seed data |
| [`diagram.md`](diagram.md) | Mermaid ER diagram of all tables and their relationships |

---

## 🗂️ Schema Sections

### 1 – Role-Based Access Control (RBAC)

| Table | Purpose |
|-------|---------|
| `roles` | Named roles (admin, manager, member, viewer) |
| `permissions` | Granular resource/action pairs (e.g. `task.create`) |
| `role_permissions` | Many-to-many mapping of roles → permissions |

### 2 – Users

| Table | Purpose |
|-------|---------|
| `users` | User accounts with soft-delete support |
| `user_roles` | Many-to-many mapping of users → roles (with auditing) |

### 3 – Projects

| Table | Purpose |
|-------|---------|
| `projects` | Project records with lifecycle status |
| `project_members` | Users within a project and their project-level role |

### 4 – Labels

| Table | Purpose |
|-------|---------|
| `labels` | Colour-coded labels; scoped per project or global |

### 5 – Tasks

| Table | Purpose |
|-------|---------|
| `tasks` | Core task entity – supports subtasks via `parent_task_id` |
| `task_assignments` | Explicit multi-assignee junction table |
| `task_labels` | Many-to-many task ↔ label mapping |
| `task_dependencies` | Typed task-to-task dependency graph (blocks / relates_to / …) |

### 6 – Events

| Table | Purpose |
|-------|---------|
| `events` | Calendar events (meetings, deadlines, milestones, reminders) |
| `event_attendees` | Per-user attendance status (pending / accepted / declined / tentative) |

### 7 – Polymorphic Structures

| Table | Attaches to |
|-------|-------------|
| `comments` | `task`, `project`, `event`, `comment` (threaded replies) |
| `attachments` | `task`, `project`, `event`, `comment` |

Both tables use the `(commentable_type, commentable_id)` / `(attachable_type, attachable_id)` pattern.

### 8 – Activity Tracking

| Table | Purpose |
|-------|---------|
| `activity_logs` | Immutable audit trail for every write operation; captures `old_values` / `new_values` as JSONB |

### 9 – Notifications

| Table | Purpose |
|-------|---------|
| `notifications` | Per-user notification inbox; polymorphic link to source entity |

---

## ⚙️ Design Decisions

- **PostgreSQL** is the target database; CITEXT, INET, JSONB, and ENUM types are used throughout.
- **Soft deletes** on `users`, `projects`, `tasks`, and `comments` via a `deleted_at` column.
- **Auto-updating `updated_at`** is handled by a shared `set_updated_at()` trigger applied to all mutable tables.
- **Polymorphic associations** use a `_type` / `_id` column pair with a checked ENUM (`entity_type`) to keep associations type-safe.
- **Seed data** in `schema.sql` pre-populates the four default roles and their permission grants so the application can bootstrap immediately.

---

## 🚀 Getting Started

```bash
# Create the database
createdb taskium

# Apply the schema (includes seed data)
psql -d taskium -f schema.sql
```

---

## 📊 ER Diagram

See [`diagram.md`](diagram.md) for the full Mermaid ER diagram rendered on GitHub.
