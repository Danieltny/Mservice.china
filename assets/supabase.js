// Configuração compartilhada do portal.
// A chave pública (publishable) pode ficar no site. Nunca coloque a service_role key aqui.
const SUPABASE_URL = "https://jxgxhqbineyooccyobph.supabase.co";
const SUPABASE_KEY = "sb_publishable_647nS5Gjt4ubqwqgwQt3gw_9Qls2OKm";
const sb = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

// Etapas em português (painel do administrador) e em inglês (área do cliente).
const STAGES = ["Busca de fornecedores", "Verificação", "Amostras", "Decisão e pedido"];
const STAGES_EN = ["Supplier search", "Verification", "Samples", "Decision and order"];

function escHtml(s) {
  return String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
}

function fmtDate(iso, locale = "pt-BR") {
  return new Date(iso).toLocaleDateString(locale);
}

async function getUser() {
  const { data } = await sb.auth.getSession();
  return data.session?.user ?? null;
}

// Verdadeiro se o usuário tem linha na tabela admins (a RLS deixa ler só a própria linha).
async function isAdmin(userId) {
  const { data, error } = await sb.from("admins").select("user_id").eq("user_id", userId);
  return !error && data.length > 0;
}
