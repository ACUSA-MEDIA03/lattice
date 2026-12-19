import type { AccountRole } from "@/lib/generated/prisma/enums";

export const AREAS = [
  "homepage",
  "school_updates",
  "events",
  "gallery",
  "resources",
  "social_links",
  "faqs",
  "feedback",
  "leadership",
  "payments",
  "roles_access",
  "payment_reps",
] as const;
export type Area = (typeof AREAS)[number];

// draft: saves wait for a Content admin's approval.
export type AccessLevel = "none" | "view" | "draft" | "edit";

const RANK: Record<AccessLevel, number> = { none: 0, view: 1, draft: 2, edit: 3 };

const NONE: Record<Area, AccessLevel> = {
  homepage: "none",
  school_updates: "none",
  events: "none",
  gallery: "none",
  resources: "none",
  social_links: "none",
  faqs: "none",
  feedback: "none",
  leadership: "none",
  payments: "none",
  roles_access: "none",
  payment_reps: "none",
};

export const PERMISSIONS: Record<AccountRole, Record<Area, AccessLevel>> = {
  super_admin: {
    homepage: "edit",
    school_updates: "edit",
    events: "edit",
    gallery: "edit",
    resources: "edit",
    social_links: "edit",
    faqs: "edit",
    feedback: "edit",
    leadership: "edit",
    payments: "view",
    roles_access: "edit",
    payment_reps: "edit",
  },
  content_admin: {
    ...NONE,
    homepage: "edit",
    school_updates: "edit",
    events: "edit",
    gallery: "edit",
    resources: "edit",
    social_links: "edit",
    faqs: "edit",
    feedback: "view",
    leadership: "view",
  },
  contributor: {
    ...NONE,
    school_updates: "draft",
    events: "draft",
    gallery: "draft",
    resources: "draft",
    faqs: "draft",
  },
  gallery_manager: { ...NONE, gallery: "edit" },
  feedback_handler: { ...NONE, feedback: "edit" },
  payments_viewer: { ...NONE, payments: "view" },
  payments_manager: { ...NONE, payment_reps: "edit" },
};

export function accessLevel(role: AccountRole, area: Area): AccessLevel {
  return PERMISSIONS[role][area];
}

export function can(role: AccountRole, area: Area, level: Exclude<AccessLevel, "none">): boolean {
  return RANK[PERMISSIONS[role][area]] >= RANK[level];
}

export function needsApproval(role: AccountRole, area: Area): boolean {
  return PERMISSIONS[role][area] === "draft";
}

export function canApprove(role: AccountRole): boolean {
  return role === "super_admin" || role === "content_admin";
}

export function canManageAccount(actor: AccountRole, targetRole: AccountRole): boolean {
  if (actor === "super_admin") return true;
  if (actor === "payments_manager") return targetRole === "payments_viewer";
  return false;
}
