-- Expand the existing writer allowlist while preserving tasks, versions, feedback and private state.

CREATE TABLE collab_tasks_next (
  id TEXT PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  brand TEXT NOT NULL CHECK (brand IN ('haoqi','bayer')),
  module TEXT NOT NULL,
  writer_id TEXT NOT NULL CHECK (writer_id IN ('yangyang','april','xiwen')),
  writer_name TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('review_pending','writer_action','confirmed')),
  ai_draft TEXT NOT NULL DEFAULT '',
  initial_draft TEXT NOT NULL,
  current_version INTEGER NOT NULL DEFAULT 1,
  reuse_as_fewshot INTEGER NOT NULL DEFAULT 0 CHECK (reuse_as_fewshot IN (0,1)),
  writer_unread INTEGER NOT NULL DEFAULT 0 CHECK (writer_unread IN (0,1)),
  reviewer_unread INTEGER NOT NULL DEFAULT 1 CHECK (reviewer_unread IN (0,1)),
  confirmed_by TEXT,
  confirmed_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE collab_versions_next (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_id TEXT NOT NULL,
  version_no INTEGER NOT NULL,
  content TEXT NOT NULL,
  author_id TEXT NOT NULL,
  author_name TEXT NOT NULL,
  source TEXT NOT NULL,
  created_at TEXT NOT NULL,
  UNIQUE(task_id, version_no),
  FOREIGN KEY(task_id) REFERENCES collab_tasks_next(id) ON DELETE CASCADE
);

CREATE TABLE collab_feedback_next (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_id TEXT NOT NULL,
  round_no INTEGER NOT NULL,
  content TEXT NOT NULL,
  author_id TEXT NOT NULL CHECK (author_id = 'yixi'),
  author_name TEXT NOT NULL,
  created_at TEXT NOT NULL,
  UNIQUE(task_id, round_no),
  FOREIGN KEY(task_id) REFERENCES collab_tasks_next(id) ON DELETE CASCADE
);


CREATE TABLE collab_requirement_workspaces_next (
  actor_id TEXT PRIMARY KEY CHECK (actor_id IN ('yangyang','april','xiwen','yixi','siyu')),
  raw_text TEXT NOT NULL DEFAULT '',
  draft_items_json TEXT NOT NULL DEFAULT '[]',
  updated_at TEXT NOT NULL
);

CREATE TABLE collab_requirements_next (
  id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL CHECK (owner_id IN ('yangyang','april','xiwen','yixi','siyu')),
  owner_name TEXT NOT NULL,
  scope TEXT NOT NULL CHECK (scope IN ('ao','opinion','both')),
  category TEXT NOT NULL CHECK (category IN ('direction','client_rule','prohibition','preference')),
  instruction TEXT NOT NULL,
  source_text TEXT NOT NULL DEFAULT '',
  reason_text TEXT NOT NULL DEFAULT '',
  siyu_approved_at TEXT,
  yixi_approved_at TEXT,
  confirmed_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);


CREATE TABLE collab_browser_state_next (
  actor_id TEXT NOT NULL CHECK (actor_id IN ('yangyang','april','xiwen','yixi','siyu')),
  storage_key TEXT NOT NULL,
  value_text TEXT,
  deleted INTEGER NOT NULL DEFAULT 0 CHECK (deleted IN (0,1)),
  updated_at TEXT NOT NULL,
  PRIMARY KEY (actor_id, storage_key)
);

INSERT INTO collab_tasks_next SELECT * FROM collab_tasks;

INSERT INTO collab_versions_next SELECT * FROM collab_versions;

INSERT INTO collab_feedback_next SELECT * FROM collab_feedback;

INSERT INTO collab_requirement_workspaces_next SELECT * FROM collab_requirement_workspaces;

INSERT INTO collab_requirements_next SELECT * FROM collab_requirements;

INSERT INTO collab_browser_state_next SELECT * FROM collab_browser_state;

UPDATE sqlite_sequence SET seq = MAX(seq, COALESCE((SELECT seq FROM sqlite_sequence old WHERE old.name = SUBSTR(sqlite_sequence.name, 1, LENGTH(sqlite_sequence.name)-5)), seq)) WHERE name IN ('collab_versions_next', 'collab_feedback_next');

INSERT INTO sqlite_sequence(name,seq) SELECT old.name||'_next',old.seq FROM sqlite_sequence old WHERE old.name IN ('collab_versions','collab_feedback') AND NOT EXISTS (SELECT 1 FROM sqlite_sequence WHERE name=old.name||'_next');

DROP TABLE collab_browser_state;

DROP TABLE collab_requirements;

DROP TABLE collab_requirement_workspaces;

DROP TABLE collab_feedback;

DROP TABLE collab_versions;

DROP TABLE collab_tasks;

ALTER TABLE collab_tasks_next RENAME TO collab_tasks;

ALTER TABLE collab_versions_next RENAME TO collab_versions;

ALTER TABLE collab_feedback_next RENAME TO collab_feedback;

ALTER TABLE collab_requirement_workspaces_next RENAME TO collab_requirement_workspaces;

ALTER TABLE collab_requirements_next RENAME TO collab_requirements;

ALTER TABLE collab_browser_state_next RENAME TO collab_browser_state;

CREATE INDEX IF NOT EXISTS idx_collab_tasks_writer_updated ON collab_tasks(writer_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_collab_tasks_status_updated ON collab_tasks(status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_collab_versions_task ON collab_versions(task_id, version_no);

CREATE INDEX IF NOT EXISTS idx_collab_feedback_task ON collab_feedback(task_id, round_no);

CREATE INDEX IF NOT EXISTS idx_collab_requirements_owner_updated ON collab_requirements(owner_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_collab_requirements_confirmed_updated ON collab_requirements(confirmed_at, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_collab_browser_state_actor_updated ON collab_browser_state(actor_id, updated_at DESC);
