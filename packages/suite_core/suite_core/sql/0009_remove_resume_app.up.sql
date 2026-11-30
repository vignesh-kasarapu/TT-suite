-- The Resume Evaluator leaves the suite: `resume` is no longer an app anywhere.
--
-- A database that never ran 0006 (it was deleted with the application) already has the
-- four-app CHECK from 0002 and 0003, so this is a no-op there. A database that did run it
-- carries 'resume' in both constraints and may hold access rows and role requests for it.
--
-- Access rows go first: the constraint cannot be narrowed while a row still breaks it. The
-- rows are the grants themselves, and the application they pointed at no longer exists.

DELETE FROM app.app_access   WHERE app = 'resume';
DELETE FROM app.role_request WHERE app = 'resume';

-- Both CHECKs were declared inline or by name; they are found by what they check.
DO $$
DECLARE
  c record;
BEGIN
  FOR c IN
    SELECT conrelid::regclass AS tbl, conname FROM pg_constraint
     WHERE conrelid IN ('app.app_access'::regclass, 'app.role_request'::regclass) AND contype = 'c'
       AND pg_get_constraintdef(oid) LIKE '%kanban%'
  LOOP
    EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', c.tbl, c.conname);
  END LOOP;
END
$$;

ALTER TABLE app.app_access
  ADD CONSTRAINT app_access_app_check CHECK (app IN ('kanban', 'lms', 'expense', 'ams'));
ALTER TABLE app.role_request
  ADD CONSTRAINT role_request_app_check CHECK (app IN ('kanban', 'lms', 'expense', 'ams'));
