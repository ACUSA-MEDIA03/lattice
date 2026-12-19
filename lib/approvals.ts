import "server-only";

import { db, type DbClient } from "@/lib/db";

export const APPROVAL_ENTITY_TYPES = [
  "school_updates",
  "events",
  "faqs",
  "gallery_photos",
  "resource_links",
  "contacts",
] as const;
export type ApprovalEntityType = (typeof APPROVAL_ENTITY_TYPES)[number];

export type ApprovalQueueItem = {
  entityType: ApprovalEntityType;
  entityId: string;
  label: string;
  createdById: string;
  submittedAt: Date | null;
};

type Row = {
  entity_type: ApprovalEntityType;
  entity_id: string;
  label: string;
  created_by: string;
  submitted_at: Date | null;
};

export async function getApprovalQueue(client: DbClient = db): Promise<ApprovalQueueItem[]> {
  const rows = await client.$queryRaw<Row[]>`
    SELECT entity_type, entity_id, label, created_by, submitted_at
      FROM approval_queue
     ORDER BY submitted_at ASC NULLS LAST`;
  return rows.map((r) => ({
    entityType: r.entity_type,
    entityId: r.entity_id,
    label: r.label,
    createdById: r.created_by,
    submittedAt: r.submitted_at,
  }));
}

export async function countPendingApprovals(client: DbClient = db): Promise<number> {
  const [row] = await client.$queryRaw<{ count: number }[]>`
    SELECT count(*)::int AS count FROM approval_queue`;
  return row?.count ?? 0;
}
