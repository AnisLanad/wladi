export type AdminRole = "admin" | "customer";

export type AdminUser = {
  id: string;
  email: string;
  phone: string | null;
  first_name: string;
  last_name: string;
  avatar_url: string;
  role: AdminRole;
  created_at: string;
  last_login?: string | null;
};

export function displayName(user: Pick<AdminUser, "first_name" | "last_name" | "email">): string {
  return `${user.first_name} ${user.last_name}`.trim() || user.email;
}

export function initials(user: Pick<AdminUser, "first_name" | "last_name" | "email">): string {
  const letters = [user.first_name, user.last_name]
    .map((part) => part.trim()[0])
    .filter(Boolean)
    .join("");
  return (letters || user.email[0] || "?").toUpperCase();
}
