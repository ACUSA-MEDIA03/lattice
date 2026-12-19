import "dotenv/config";

import { randomInt } from "node:crypto";
import { hash } from "@node-rs/argon2";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../lib/generated/prisma/client";
import {
  HOMEPAGE_SECTIONS,
  siteSettingSchemas,
  type SiteSettingKey,
  type SiteSettingValue,
} from "../lib/site-settings-schema";

const SETUP_CODE_TTL_MS = 48 * 60 * 60 * 1000;
const SETUP_CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";

const connectionString = process.env.DIRECT_URL ?? process.env.DATABASE_URL;
if (!connectionString) {
  throw new Error("Set DIRECT_URL or DATABASE_URL before seeding. See .env.example.");
}
const db = new PrismaClient({ adapter: new PrismaPg({ connectionString }) });

function requiredEnv(name: string): string {
  const value = process.env[name]?.trim();
  if (!value) throw new Error(`${name} is not set. See .env.example.`);
  return value;
}

function makeSetupCode(): string {
  const chars = Array.from({ length: 8 }, () => SETUP_CODE_ALPHABET[randomInt(SETUP_CODE_ALPHABET.length)]);
  return `${chars.slice(0, 4).join("")}-${chars.slice(4).join("")}`;
}

const DEFAULT_SETTINGS: { [K in SiteSettingKey]: SiteSettingValue<K> } = {
  hero: {
    headline: "Representing every student at ACU.",
    description:
      "ACUSA is the elected student body of Ajayi Crowther University. We take your concerns to management and keep campus informed.",
    photoFileId: null,
  },
  stats: [
    { value: "4,000+", label: "Students" },
    { value: "10+", label: "Events" },
    { value: "22", label: "Student leaders" },
  ],
  homepage_sections: HOMEPAGE_SECTIONS.map((key) => ({ key, visible: true })),
  join_media: {
    intro: "Write, design, shoot or post for campus. The team has units for:",
    units: [
      "Social media",
      "Graphics",
      "Web design",
      "Content writing",
      "Content creation",
      "Photography",
      "Videography",
    ],
    whatsappUrl: "https://wa.me/2347025735703",
  },
};

const SOCIAL_LINKS = [
  { platform: "instagram", handle: "@acusamedia", url: "https://www.instagram.com/acusamedia" },
  { platform: "tiktok", handle: "@acusamedia", url: "https://www.tiktok.com/@acusamedia" },
  { platform: "whatsapp", handle: "+234 702 573 5703", url: "https://wa.me/2347025735703" },
] as const;

async function seedFirstAdmin() {
  const matricNumber = requiredEnv("BOOTSTRAP_ADMIN_MATRIC").toUpperCase();
  const fullName = requiredEnv("BOOTSTRAP_ADMIN_NAME");
  const roleTitle = process.env.BOOTSTRAP_ADMIN_ROLE_TITLE?.trim() || "Executive President";

  const existing = await db.account.findUnique({ where: { matricNumber } });
  if (existing) {
    console.log(`Account ${matricNumber} already exists; left unchanged.`);
    return existing;
  }

  const setupCode = makeSetupCode();
  const admin = await db.$transaction(async (tx) => {
    const account = await tx.account.create({
      data: {
        matricNumber,
        fullName,
        role: "super_admin",
        roleTitle,
        setupCodeHash: await hash(setupCode),
        setupCodeExpiresAt: new Date(Date.now() + SETUP_CODE_TTL_MS),
      },
    });
    await tx.activityLog.create({
      data: {
        accountId: null,
        action: "account.created",
        entityType: "accounts",
        entityId: account.id,
        summary: `set up the first Super admin, ${fullName}`,
        details: { role: "super_admin", roleTitle, by: "seed" },
      },
    });
    return account;
  });

  console.log(`\nCreated Super admin ${fullName} (${matricNumber}).`);
  console.log(`One-time setup code: ${setupCode}`);
  console.log("It expires in 48 hours and is not stored anywhere in plain text.\n");
  return admin;
}

async function seedSettings(adminId: string) {
  for (const key of Object.keys(DEFAULT_SETTINGS) as SiteSettingKey[]) {
    const value = siteSettingSchemas[key].parse(DEFAULT_SETTINGS[key]);
    await db.siteSetting.upsert({
      where: { key },
      create: { key, value, updatedById: adminId },
      update: {},
    });
  }
}

async function seedSocialLinks() {
  await db.socialLink.createMany({ data: [...SOCIAL_LINKS], skipDuplicates: true });
}

async function main() {
  const admin = await seedFirstAdmin();
  await seedSettings(admin.id);
  await seedSocialLinks();
  console.log("Seed finished.");
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(() => db.$disconnect());
