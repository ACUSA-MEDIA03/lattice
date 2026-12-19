import "server-only";

import { db, type DbClient } from "@/lib/db";
import type { Prisma } from "@/lib/generated/prisma/client";

export type ActivityEntry = {
  accountId: string | null;
  action: string;
  entityType?: string;
  entityId?: string;
  summary: string;
  details?: Prisma.InputJsonValue;
  ipAddress?: string;
};

export async function logActivity(entry: ActivityEntry, client: DbClient = db): Promise<void> {
  await client.activityLog.create({
    data: {
      accountId: entry.accountId,
      action: entry.action,
      entityType: entry.entityType,
      entityId: entry.entityId,
      summary: entry.summary,
      details: entry.details,
      ipAddress: entry.ipAddress,
    },
  });
}

export async function getRecentActivity(limit = 10, client: DbClient = db) {
  return client.activityLog.findMany({
    orderBy: { createdAt: "desc" },
    take: limit,
    select: {
      id: true,
      action: true,
      summary: true,
      createdAt: true,
      account: { select: { fullName: true, roleTitle: true } },
    },
  });
}
