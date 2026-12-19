-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "account_role" AS ENUM ('super_admin', 'content_admin', 'contributor', 'gallery_manager', 'feedback_handler', 'payments_viewer', 'payments_manager');

-- CreateEnum
CREATE TYPE "content_status" AS ENUM ('draft', 'in_review', 'changes_requested', 'published');

-- CreateEnum
CREATE TYPE "feedback_status" AS ENUM ('new', 'in_progress', 'resolved');

-- CreateEnum
CREATE TYPE "school_update_type" AS ENUM ('notice', 'official_letter', 'newsletter');

-- CreateEnum
CREATE TYPE "event_entry" AS ENUM ('free', 'ticketed');

-- CreateEnum
CREATE TYPE "leadership_body" AS ENUM ('executive_committee', 'acusa_media');

-- CreateEnum
CREATE TYPE "contact_kind" AS ENUM ('emergency', 'office', 'chat');

-- CreateEnum
CREATE TYPE "social_platform" AS ENUM ('instagram', 'tiktok', 'whatsapp', 'spotify');

-- CreateEnum
CREATE TYPE "term_status" AS ENUM ('draft', 'scheduled', 'current', 'past');

-- CreateEnum
CREATE TYPE "email_status" AS ENUM ('queued', 'sent', 'failed');

-- CreateTable
CREATE TABLE "accounts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "matric_number" TEXT NOT NULL,
    "full_name" TEXT NOT NULL,
    "role" "account_role" NOT NULL,
    "role_title" TEXT NOT NULL,
    "email" TEXT,
    "password_hash" TEXT,
    "setup_code_hash" TEXT,
    "setup_code_expires_at" TIMESTAMPTZ(6),
    "failed_sign_ins" INTEGER NOT NULL DEFAULT 0,
    "locked_until" TIMESTAMPTZ(6),
    "last_sign_in_at" TIMESTAMPTZ(6),
    "access_ends_at" TIMESTAMPTZ(6),
    "added_by" UUID,
    "removed_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sign_in_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "token_hash" TEXT NOT NULL,
    "account_id" UUID NOT NULL,
    "last_active_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "ip_address" INET NOT NULL,
    "user_agent" TEXT NOT NULL,
    "ended_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sign_in_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "activity_log" (
    "id" BIGSERIAL NOT NULL,
    "account_id" UUID,
    "action" TEXT NOT NULL,
    "entity_type" TEXT,
    "entity_id" UUID,
    "summary" TEXT NOT NULL,
    "details" JSONB,
    "ip_address" INET,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "activity_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "feedback_messages" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "message" TEXT NOT NULL,
    "sender_name" TEXT,
    "sender_email" TEXT,
    "status" "feedback_status" NOT NULL DEFAULT 'new',
    "assigned_to" UUID,
    "resolved_at" TIMESTAMPTZ(6),
    "sender_ip_hash" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "feedback_messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "feedback_replies" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "feedback_id" UUID NOT NULL,
    "account_id" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "email_log_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "feedback_replies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_log" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "to_email" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "status" "email_status" NOT NULL DEFAULT 'queued',
    "provider_message_id" TEXT,
    "error" TEXT,
    "sent_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "email_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "files" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "storage_path" TEXT NOT NULL,
    "original_name" TEXT NOT NULL,
    "mime_type" TEXT NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "width" INTEGER,
    "height" INTEGER,
    "uploaded_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "files_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "site_settings" (
    "key" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "updated_by" UUID NOT NULL,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "site_settings_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "school_updates" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "type" "school_update_type" NOT NULL,
    "body" TEXT NOT NULL,
    "attachment_file_id" UUID,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "published_at" TIMESTAMPTZ(6),
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "school_updates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "starts_at" TIMESTAMPTZ(6) NOT NULL,
    "venue" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "flyer_file_id" UUID,
    "entry" "event_entry" NOT NULL,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ticket_types" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "event_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "price_kobo" INTEGER NOT NULL,
    "capacity" INTEGER,
    "sales_end_at" TIMESTAMPTZ(6),
    "is_on_sale" BOOLEAN NOT NULL DEFAULT true,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ticket_types_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gallery_albums" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "tag" TEXT NOT NULL,
    "event_id" UUID,
    "taken_on" DATE NOT NULL,
    "cover_photo_id" UUID,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "highlight_order" INTEGER,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "gallery_albums_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gallery_photos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "album_id" UUID NOT NULL,
    "file_id" UUID NOT NULL,
    "caption" TEXT,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "gallery_photos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "leadership_terms" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "label" TEXT NOT NULL,
    "status" "term_status" NOT NULL DEFAULT 'draft',
    "started_on" DATE NOT NULL,
    "ended_on" DATE,
    "end_outgoing_access" BOOLEAN NOT NULL DEFAULT true,
    "outgoing_media_head_days" INTEGER DEFAULT 14,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "leadership_terms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "leadership_teams" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "term_id" UUID NOT NULL,
    "body" "leadership_body" NOT NULL,
    "group_photo_file_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "leadership_teams_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "leaders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "team_id" UUID NOT NULL,
    "full_name" TEXT,
    "position" TEXT NOT NULL,
    "photo_file_id" UUID,
    "show_contact" BOOLEAN NOT NULL DEFAULT false,
    "contact_phone" TEXT,
    "contact_email" TEXT,
    "matric_number" TEXT,
    "admin_role" "account_role",
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "leaders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "resource_links" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "label" TEXT NOT NULL,
    "description" TEXT,
    "url" TEXT NOT NULL,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "resource_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contacts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "label" TEXT NOT NULL,
    "kind" "contact_kind" NOT NULL,
    "phone" TEXT NOT NULL,
    "note" TEXT,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "contacts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "social_links" (
    "platform" "social_platform" NOT NULL,
    "handle" TEXT,
    "url" TEXT NOT NULL,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "social_links_pkey" PRIMARY KEY ("platform")
);

-- CreateTable
CREATE TABLE "faqs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "question" TEXT NOT NULL,
    "answer" TEXT NOT NULL,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "status" "content_status" NOT NULL DEFAULT 'draft',
    "created_by" UUID NOT NULL,
    "submitted_at" TIMESTAMPTZ(6),
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "faqs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "accounts_matric_number_key" ON "accounts"("matric_number");

-- CreateIndex
CREATE UNIQUE INDEX "sign_in_sessions_token_hash_key" ON "sign_in_sessions"("token_hash");

-- CreateIndex
CREATE INDEX "sign_in_sessions_account_id_idx" ON "sign_in_sessions"("account_id");

-- CreateIndex
CREATE INDEX "activity_log_created_at_idx" ON "activity_log"("created_at" DESC);

-- CreateIndex
CREATE INDEX "activity_log_entity_type_entity_id_idx" ON "activity_log"("entity_type", "entity_id");

-- CreateIndex
CREATE INDEX "feedback_messages_status_created_at_idx" ON "feedback_messages"("status", "created_at" DESC);

-- CreateIndex
CREATE INDEX "feedback_messages_sender_ip_hash_created_at_idx" ON "feedback_messages"("sender_ip_hash", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "feedback_replies_email_log_id_key" ON "feedback_replies"("email_log_id");

-- CreateIndex
CREATE INDEX "feedback_replies_feedback_id_created_at_idx" ON "feedback_replies"("feedback_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "files_storage_path_key" ON "files"("storage_path");

-- CreateIndex
CREATE UNIQUE INDEX "school_updates_slug_key" ON "school_updates"("slug");

-- CreateIndex
CREATE INDEX "school_updates_status_published_at_idx" ON "school_updates"("status", "published_at" DESC);

-- CreateIndex
CREATE UNIQUE INDEX "events_slug_key" ON "events"("slug");

-- CreateIndex
CREATE INDEX "events_status_starts_at_idx" ON "events"("status", "starts_at");

-- CreateIndex
CREATE INDEX "ticket_types_event_id_sort_order_idx" ON "ticket_types"("event_id", "sort_order");

-- CreateIndex
CREATE UNIQUE INDEX "gallery_albums_slug_key" ON "gallery_albums"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "gallery_albums_cover_photo_id_key" ON "gallery_albums"("cover_photo_id");

-- CreateIndex
CREATE INDEX "gallery_albums_status_taken_on_idx" ON "gallery_albums"("status", "taken_on" DESC);

-- CreateIndex
CREATE INDEX "gallery_photos_album_id_status_sort_order_idx" ON "gallery_photos"("album_id", "status", "sort_order");

-- CreateIndex
CREATE UNIQUE INDEX "leadership_terms_label_key" ON "leadership_terms"("label");

-- CreateIndex
CREATE UNIQUE INDEX "leadership_teams_term_id_body_key" ON "leadership_teams"("term_id", "body");

-- CreateIndex
CREATE INDEX "leaders_team_id_sort_order_idx" ON "leaders"("team_id", "sort_order");

-- CreateIndex
CREATE INDEX "resource_links_status_sort_order_idx" ON "resource_links"("status", "sort_order");

-- CreateIndex
CREATE INDEX "contacts_status_sort_order_idx" ON "contacts"("status", "sort_order");

-- CreateIndex
CREATE INDEX "faqs_status_sort_order_idx" ON "faqs"("status", "sort_order");

-- AddForeignKey
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_added_by_fkey" FOREIGN KEY ("added_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sign_in_sessions" ADD CONSTRAINT "sign_in_sessions_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activity_log" ADD CONSTRAINT "activity_log_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "feedback_messages" ADD CONSTRAINT "feedback_messages_assigned_to_fkey" FOREIGN KEY ("assigned_to") REFERENCES "accounts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "feedback_replies" ADD CONSTRAINT "feedback_replies_feedback_id_fkey" FOREIGN KEY ("feedback_id") REFERENCES "feedback_messages"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "feedback_replies" ADD CONSTRAINT "feedback_replies_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "feedback_replies" ADD CONSTRAINT "feedback_replies_email_log_id_fkey" FOREIGN KEY ("email_log_id") REFERENCES "email_log"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "files" ADD CONSTRAINT "files_uploaded_by_fkey" FOREIGN KEY ("uploaded_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "site_settings" ADD CONSTRAINT "site_settings_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "school_updates" ADD CONSTRAINT "school_updates_attachment_file_id_fkey" FOREIGN KEY ("attachment_file_id") REFERENCES "files"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "school_updates" ADD CONSTRAINT "school_updates_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "school_updates" ADD CONSTRAINT "school_updates_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "events" ADD CONSTRAINT "events_flyer_file_id_fkey" FOREIGN KEY ("flyer_file_id") REFERENCES "files"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "events" ADD CONSTRAINT "events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "events" ADD CONSTRAINT "events_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket_types" ADD CONSTRAINT "ticket_types_event_id_fkey" FOREIGN KEY ("event_id") REFERENCES "events"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_albums" ADD CONSTRAINT "gallery_albums_event_id_fkey" FOREIGN KEY ("event_id") REFERENCES "events"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_albums" ADD CONSTRAINT "gallery_albums_cover_photo_id_fkey" FOREIGN KEY ("cover_photo_id") REFERENCES "gallery_photos"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_photos" ADD CONSTRAINT "gallery_photos_album_id_fkey" FOREIGN KEY ("album_id") REFERENCES "gallery_albums"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_photos" ADD CONSTRAINT "gallery_photos_file_id_fkey" FOREIGN KEY ("file_id") REFERENCES "files"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_photos" ADD CONSTRAINT "gallery_photos_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gallery_photos" ADD CONSTRAINT "gallery_photos_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leadership_teams" ADD CONSTRAINT "leadership_teams_term_id_fkey" FOREIGN KEY ("term_id") REFERENCES "leadership_terms"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leadership_teams" ADD CONSTRAINT "leadership_teams_group_photo_file_id_fkey" FOREIGN KEY ("group_photo_file_id") REFERENCES "files"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leaders" ADD CONSTRAINT "leaders_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "leadership_teams"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leaders" ADD CONSTRAINT "leaders_photo_file_id_fkey" FOREIGN KEY ("photo_file_id") REFERENCES "files"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "resource_links" ADD CONSTRAINT "resource_links_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "resource_links" ADD CONSTRAINT "resource_links_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "faqs" ADD CONSTRAINT "faqs_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "faqs" ADD CONSTRAINT "faqs_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "accounts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Hand-written: not expressible in schema.prisma.

ALTER TABLE "ticket_types"
    ADD CONSTRAINT "ticket_types_price_kobo_positive" CHECK ("price_kobo" > 0),
    ADD CONSTRAINT "ticket_types_capacity_positive" CHECK ("capacity" IS NULL OR "capacity" > 0);

ALTER TABLE "resource_links"
    ADD CONSTRAINT "resource_links_url_https" CHECK ("url" LIKE 'https://%');

ALTER TABLE "gallery_albums"
    ADD CONSTRAINT "gallery_albums_status_draft_or_published" CHECK ("status" IN ('draft', 'published'));

ALTER TABLE "files"
    ADD CONSTRAINT "files_size_bytes_positive" CHECK ("size_bytes" > 0);

ALTER TABLE "leadership_terms"
    ADD CONSTRAINT "leadership_terms_ended_after_started" CHECK ("ended_on" IS NULL OR "ended_on" >= "started_on"),
    ADD CONSTRAINT "leadership_terms_media_head_days_positive" CHECK ("outgoing_media_head_days" IS NULL OR "outgoing_media_head_days" > 0);

CREATE UNIQUE INDEX "leadership_terms_one_current"
    ON "leadership_terms" ("status") WHERE "status" = 'current';

CREATE UNIQUE INDEX "leadership_terms_one_upcoming"
    ON "leadership_terms" ((true)) WHERE "status" IN ('draft', 'scheduled');

CREATE FUNCTION "activity_log_reject_change"() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path = ''
AS $$
BEGIN
    RAISE EXCEPTION 'activity_log is append-only: % is not allowed', TG_OP;
END;
$$;

CREATE TRIGGER "activity_log_no_update_or_delete"
    BEFORE UPDATE OR DELETE ON "activity_log"
    FOR EACH ROW EXECUTE FUNCTION "activity_log_reject_change"();

CREATE TRIGGER "activity_log_no_truncate"
    BEFORE TRUNCATE ON "activity_log"
    FOR EACH STATEMENT EXECUTE FUNCTION "activity_log_reject_change"();

CREATE VIEW "approval_queue" WITH (security_invoker = true) AS
    SELECT 'school_updates'::text AS "entity_type", "id" AS "entity_id", "title" AS "label", "created_by", "submitted_at"
      FROM "school_updates" WHERE "status" = 'in_review'
    UNION ALL
    SELECT 'events', "id", "name", "created_by", "submitted_at"
      FROM "events" WHERE "status" = 'in_review'
    UNION ALL
    SELECT 'faqs', "id", "question", "created_by", "submitted_at"
      FROM "faqs" WHERE "status" = 'in_review'
    UNION ALL
    SELECT 'gallery_photos', p."id", COALESCE(p."caption", a."title"), p."created_by", p."submitted_at"
      FROM "gallery_photos" p JOIN "gallery_albums" a ON a."id" = p."album_id"
     WHERE p."status" = 'in_review'
    UNION ALL
    SELECT 'resource_links', "id", "label", "created_by", "submitted_at"
      FROM "resource_links" WHERE "status" = 'in_review'
    UNION ALL
    SELECT 'contacts', "id", "label", "created_by", "submitted_at"
      FROM "contacts" WHERE "status" = 'in_review';

ALTER TABLE "accounts"          ENABLE ROW LEVEL SECURITY;
ALTER TABLE "sign_in_sessions"  ENABLE ROW LEVEL SECURITY;
ALTER TABLE "activity_log"      ENABLE ROW LEVEL SECURITY;
ALTER TABLE "feedback_messages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "feedback_replies"  ENABLE ROW LEVEL SECURITY;
ALTER TABLE "email_log"         ENABLE ROW LEVEL SECURITY;
ALTER TABLE "files"             ENABLE ROW LEVEL SECURITY;
ALTER TABLE "site_settings"     ENABLE ROW LEVEL SECURITY;
ALTER TABLE "school_updates"    ENABLE ROW LEVEL SECURITY;
ALTER TABLE "events"            ENABLE ROW LEVEL SECURITY;
ALTER TABLE "ticket_types"      ENABLE ROW LEVEL SECURITY;
ALTER TABLE "gallery_albums"    ENABLE ROW LEVEL SECURITY;
ALTER TABLE "gallery_photos"    ENABLE ROW LEVEL SECURITY;
ALTER TABLE "leadership_terms"  ENABLE ROW LEVEL SECURITY;
ALTER TABLE "leadership_teams"  ENABLE ROW LEVEL SECURITY;
ALTER TABLE "leaders"           ENABLE ROW LEVEL SECURITY;
ALTER TABLE "resource_links"    ENABLE ROW LEVEL SECURITY;
ALTER TABLE "contacts"          ENABLE ROW LEVEL SECURITY;
ALTER TABLE "social_links"      ENABLE ROW LEVEL SECURITY;
ALTER TABLE "faqs"              ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE
    api_role text;
BEGIN
    FOREACH api_role IN ARRAY ARRAY['anonymous', 'anon', 'authenticated'] LOOP
        IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = api_role) THEN
            EXECUTE format('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM %I', api_role);
            EXECUTE format('REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM %I', api_role);
            EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM %I', api_role);
            EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM %I', api_role);
        END IF;
    END LOOP;
END;
$$;
