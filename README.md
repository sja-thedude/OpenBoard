<div align="center">

# OpenBoard

**A modern, multi-tenant project management & collaboration platform built with Ruby on Rails 7 and Hotwire.**

Kanban boards with drag-and-drop, real-time notifications, time tracking, labels, attachments and a clean Tailwind UI — organised around teams (organizations), projects and tasks.

[![Ruby](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org)
[![Rails](https://img.shields.io/badge/Rails-7.2-CC0000?logo=rubyonrails&logoColor=white)](https://rubyonrails.org)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Hotwire](https://img.shields.io/badge/Hotwire-Turbo%20%2B%20Stimulus-5cb85c)](https://hotwired.dev)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind-4-06B6D4?logo=tailwindcss&logoColor=white)](https://tailwindcss.com)

</div>

---

## Overview

OpenBoard is a Trello/Jira-style workspace where each **organization** owns its own projects, boards, tasks and team members. Authentication is handled by Devise, authorization by Pundit, and the interactive board experience is powered by Hotwire (Turbo + Stimulus) with Sortable.js for drag-and-drop. Notifications are delivered live over Action Cable.

## Features

- **Multi-tenancy** — every user belongs to an organization; all data is scoped per organization.
- **Authentication & roles** — Devise sign-up/in/out with three roles: `admin`, `manager`, `member`.
- **Authorization** — Pundit policies enforce per-role permissions across projects, tasks and settings.
- **Kanban boards** — drag-and-drop tasks between columns and reorder columns (Stimulus + Sortable.js), with optimistic UI and server-side persistence.
- **Task detail modal** — description, threaded comments, labels, file attachments, time tracking and a per-task activity log, all rendered with Turbo Frames.
- **Dashboard** — tasks assigned to me, overdue tasks, per-project progress bars and a recent activity feed.
- **Project settings** — manage members & permissions, create labels, and archive projects.
- **Organization settings** — billing/plan overview, team management and member invitations.
- **Global search** — search across tasks, projects and comments from anywhere.
- **Real-time notifications** — in-app bell icon with an unread count, updated live via Action Cable.
- **JSON API** — token-ready, versioned endpoints (`/api/v1`) for a future mobile app.

## Screenshots

> Screenshots live in [`docs/screenshots/`](docs/screenshots). Capture or refresh them by running the app with the seed data below.

| Dashboard | Kanban Board |
| --- | --- |
| ![Dashboard](docs/screenshots/dashboard.png) | ![Kanban board](docs/screenshots/board.png) |

| Task Detail | Organization Settings |
| --- | --- |
| ![Task detail modal](docs/screenshots/task.png) | ![Organization settings](docs/screenshots/settings.png) |

## Tech Stack

| Layer | Choice |
| --- | --- |
| Framework | Ruby on Rails 7.2 |
| Language | Ruby 3.4 |
| Database | PostgreSQL |
| Front-end | Hotwire (Turbo + Stimulus), Tailwind CSS, Sortable.js |
| Auth | Devise (authentication) + Pundit (authorization) |
| Files | Active Storage |
| Real-time | Action Cable (Redis adapter in production) |
| Deploy | Render.com |

## Data Model

```
Organization ─┬─ User (admin / manager / member, avatar)
              ├─ Label (name, color)
              └─ Project (active / archived)
                   └─ Board (kanban / list)
                        └─ Column (position)
                             └─ Task (priority, status, due_date, assignee, position)
                                  ├─ Comment
                                  ├─ TaskLabel ── Label
                                  ├─ Attachment (Active Storage file)
                                  ├─ TimeEntry (hours, date)
                                  └─ Activity (activity log)

User ── Notification (message, read, link)
```

## Getting Started

### Prerequisites

- Ruby 3.4.x
- PostgreSQL 14+
- Node.js 18+ (optional; Tailwind is built via the bundled standalone binary)
- Redis (only required for Action Cable in production; development uses the async adapter)

### Setup

```bash
# 1. Clone
git clone https://github.com/sja-thedude/OpenBoard.git
cd OpenBoard

# 2. Install dependencies
bundle install

# 3. Create, migrate and seed the database
bin/rails db:create db:migrate db:seed

# 4. Start the app (Rails + Tailwind watcher)
bin/dev
```

The app runs at **http://localhost:3000**.

### Demo Accounts

The seed data creates the **Acme Inc** organization with three projects and a populated board. Sign in with:

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@acme.test` | `password` |
| Manager | `manager@acme.test` | `password` |
| Member | `member@acme.test` | `password` |

## Running Tests

```bash
bin/rails test
```

## API

A versioned JSON API is available under `/api/v1` for a future mobile client:

```
GET    /api/v1/projects
GET    /api/v1/projects/:id
GET    /api/v1/boards/:id
GET    /api/v1/tasks
GET    /api/v1/tasks/:id
PATCH  /api/v1/tasks/:id
GET    /api/v1/notifications
```

Requests authenticate with the standard Devise session; the structure is ready to layer token auth on top.

## Deployment (Render.com)

This repo includes a [`render.yaml`](render.yaml) Blueprint that provisions a web service, a PostgreSQL database and a Redis instance.

1. Push the repository to GitHub.
2. In Render, choose **New → Blueprint** and point it at this repo.
3. Render reads `render.yaml`, builds with `bin/render-build.sh`, runs migrations, and boots Puma.
4. Set the `RAILS_MASTER_KEY` environment variable (from `config/master.key`).

`DATABASE_URL` and `REDIS_URL` are wired automatically by the Blueprint.

## Project Structure

```
app/
├── channels/        # Action Cable (NotificationsChannel)
├── controllers/     # Web + Api::V1 controllers
├── javascript/      # Stimulus controllers (sortable, modal, notifications, search)
├── models/          # Domain models
├── policies/        # Pundit authorization policies
└── views/           # Tailwind + Turbo views
config/              # Routes, Devise, importmap, deploy config
db/                  # Migrations + seeds
```

## License

Released under the [MIT License](LICENSE).
