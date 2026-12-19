import "server-only";

import { db, type DbClient } from "@/lib/db";
import {
  siteSettingSchemas,
  type SiteSettingKey,
  type SiteSettingValue,
} from "@/lib/site-settings-schema";

export {
  HOMEPAGE_SECTIONS,
  siteSettingSchemas,
  type HomepageSection,
  type SiteSettingKey,
  type SiteSettingValue,
} from "@/lib/site-settings-schema";

export async function getSetting<K extends SiteSettingKey>(
  key: K,
  client: DbClient = db,
): Promise<SiteSettingValue<K> | null> {
  const row = await client.siteSetting.findUnique({ where: { key } });
  if (!row) return null;
  return siteSettingSchemas[key].parse(row.value) as SiteSettingValue<K>;
}

export async function setSetting<K extends SiteSettingKey>(
  key: K,
  value: SiteSettingValue<K>,
  accountId: string,
  client: DbClient = db,
): Promise<void> {
  const parsed = siteSettingSchemas[key].parse(value);
  await client.siteSetting.upsert({
    where: { key },
    create: { key, value: parsed, updatedById: accountId },
    update: { value: parsed, updatedById: accountId },
  });
}
