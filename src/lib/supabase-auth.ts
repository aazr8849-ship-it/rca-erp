/**
 * 从Supabase cookie中读取JWT token
 * 用于在RLS启用后，客户端fetch请求能通过认证
 */
export function getAuthToken(): string | null {
  if (typeof window === "undefined") return null;

  // Supabase SSR 把session存在 sb-<ref>-auth-token cookie里
  const cookies = document.cookie.split(";");
  for (const cookie of cookies) {
    const [name, value] = cookie.trim().split("=");
    if (name && name.startsWith("sb-") && name.endsWith("-auth-token")) {
      try {
        // cookie值是 base64 编码的 JSON，包含 access_token
        const decoded = atob(decodeURIComponent(value));
        const parsed = JSON.parse(decoded);
        return parsed.access_token || parsed[0]?.access_token || null;
      } catch {
        // 解析失败，尝试直接当token用
        return value || null;
      }
    }
  }
  return null;
}

/**
 * 获取带认证的headers（用于fetch请求）
 */
export function getAuthHeaders(): Record<string, string> {
  const SUPABASE_KEY = "sb_publishable_uMcpiqTcs3HUbcZu5asyVw_k_bes_1b";
  const headers: Record<string, string> = {
    apikey: SUPABASE_KEY,
  };
  const token = getAuthToken();
  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  } else {
    headers["Authorization"] = `Bearer ${SUPABASE_KEY}`;
  }
  headers["Content-Type"] = "application/json";
  return headers;
}
