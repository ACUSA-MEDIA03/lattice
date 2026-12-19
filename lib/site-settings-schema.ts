import { z } from "zod";

export const HOMEPAGE_SECTIONS = [
  "executive_slideshow",
  "payments",
  "school_updates",
  "upcoming_events",
  "recent_highlights",
  "student_resources",
  "what_acusa_does",
  "know_who_represents_you",
  "join_acusa_media",
  "important_contacts",
  "faqs",
  "feedback_form",
] as const;
export type HomepageSection = (typeof HOMEPAGE_SECTIONS)[number];

export const siteSettingSchemas = {
  hero: z.object({
    headline: z.string().trim().min(1).max(120),
    description: z.string().trim().min(1).max(400),
    photoFileId: z.uuid().nullable(),
  }),

  stats: z
    .array(
      z.object({
        value: z.string().trim().min(1).max(12),
        label: z.string().trim().min(1).max(40),
      }),
    )
    .max(6),

  homepage_sections: z
    .array(z.object({ key: z.enum(HOMEPAGE_SECTIONS), visible: z.boolean() }))
    .refine((list) => new Set(list.map((s) => s.key)).size === list.length, {
      message: "Each section can appear only once",
    }),

  join_media: z.object({
    intro: z.string().trim().min(1).max(300),
    units: z.array(z.string().trim().min(1).max(40)).max(12),
    whatsappUrl: z.url({ protocol: /^https$/ }),
  }),
} as const;

export type SiteSettingKey = keyof typeof siteSettingSchemas;
export type SiteSettingValue<K extends SiteSettingKey> = z.infer<(typeof siteSettingSchemas)[K]>;
