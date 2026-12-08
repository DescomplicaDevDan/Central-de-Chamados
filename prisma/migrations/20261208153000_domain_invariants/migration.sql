-- Enforce row-level domain invariants in PostgreSQL as defense in depth.
-- Authorization, transition ownership, and multi-row atomicity remain server responsibilities.

ALTER TABLE "User"
  ADD CONSTRAINT "User_email_normalized_check"
    CHECK ("email" = lower(btrim("email")));

ALTER TABLE "Ticket"
  ADD CONSTRAINT "Ticket_title_trimmed_length_check"
    CHECK (char_length(btrim("title")) BETWEEN 5 AND 120),
  ADD CONSTRAINT "Ticket_description_trimmed_length_check"
    CHECK (char_length(btrim("description")) BETWEEN 20 AND 5000),
  ADD CONSTRAINT "Ticket_state_fields_check"
    CHECK (
      (
        "status" = 'OPEN'
        AND "assigneeId" IS NULL
        AND "resolution" IS NULL
        AND "resolvedAt" IS NULL
      )
      OR (
        "status" = 'IN_PROGRESS'
        AND "assigneeId" IS NOT NULL
        AND "resolution" IS NULL
        AND "resolvedAt" IS NULL
      )
      OR (
        "status" = 'RESOLVED'
        AND "assigneeId" IS NOT NULL
        AND "resolution" IS NOT NULL
        AND char_length(btrim("resolution")) BETWEEN 10 AND 5000
        AND "resolvedAt" IS NOT NULL
      )
    );

ALTER TABLE "Comment"
  ADD CONSTRAINT "Comment_content_trimmed_length_check"
    CHECK (char_length(btrim("content")) BETWEEN 1 AND 2000);

ALTER TABLE "TicketHistory"
  ADD CONSTRAINT "TicketHistory_action_fields_check"
    CHECK (
      (
        "action" = 'OPENED'
        AND "fromStatus" IS NULL
        AND "toStatus" = 'OPEN'
        AND "assignedUserId" IS NULL
        AND "commentId" IS NULL
      )
      OR (
        "action" = 'ASSIGNED'
        AND "fromStatus" = 'OPEN'
        AND "toStatus" = 'IN_PROGRESS'
        AND "assignedUserId" IS NOT NULL
        AND "commentId" IS NULL
      )
      OR (
        "action" = 'COMMENTED'
        AND "fromStatus" IS NULL
        AND "toStatus" IS NULL
        AND "assignedUserId" IS NULL
        AND "commentId" IS NOT NULL
      )
      OR (
        "action" = 'RESOLVED'
        AND "fromStatus" = 'IN_PROGRESS'
        AND "toStatus" = 'RESOLVED'
        AND "assignedUserId" IS NULL
        AND "commentId" IS NULL
      )
    );
