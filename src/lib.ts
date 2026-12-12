import { createClient } from '@supabase/supabase-js';
const url = import.meta.env.VITE_SUPABASE_URL as string | undefined;
const key = import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined;
export const configured = Boolean(url && key && !url.includes('YOUR_PROJECT') && !key.includes('YOUR_SUPABASE'));
export const supabase = configured ? createClient(url!, key!) : null;
export type Profile = { id: string; full_name: string; email: string; status: 'pending'|'approved'|'rejected'; role: 'member'|'admin'; avatar_url?: string|null };
