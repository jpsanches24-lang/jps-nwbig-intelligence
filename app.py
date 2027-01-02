import streamlit as st
import requests
from collections import defaultdict
from urllib.parse import urlparse

st.set_page_config(
    page_title="JPS NWBIG Intelligence",
    page_icon="⌚",
    layout="wide"
)

st.markdown("""
<style>
/* Fontes locais de sistema: evita bloqueio/espera de fontes externas no primeiro carregamento. */
.stApp { background: radial-gradient(ellipse at 50% -18%, #29251d 0%, #111214 48%, #0b0c0e 100%); color: #e9e5dc; }
h1, h2, h3, p, label, span, div { font-family: 'DM Sans', sans-serif; }
[data-testid="stHeader"] { background: transparent; }
.block-container { padding-top: 2rem; max-width: 1500px; }
.jps-masthead { position:relative; overflow:hidden; padding:30px 34px 27px; margin:0 0 22px; border:1px solid #66543a; border-radius:8px; background:radial-gradient(ellipse at 88% 20%,rgba(151,111,48,.20),transparent 34%),linear-gradient(112deg,rgba(29,27,23,.99),rgba(10,11,13,.99) 62%,rgba(30,25,18,.98)); box-shadow:0 18px 55px rgba(0,0,0,.38),inset 0 0 35px rgba(190,151,82,.035); }
.jps-masthead:after { content:'✧'; position:absolute; right:5%; top:5px; color:rgba(199,164,101,.14); font-size:150px; line-height:1; pointer-events:none; }
.jps-masthead > * { position:relative; z-index:1; }
.jps-topline { min-height:66px; }
.jps-title { margin:17px 0 2px; color:#e8d4aa; font-family:'Bodoni Moda','Didot','Bodoni MT',serif; font-optical-sizing:auto; font-weight:500; font-size:clamp(38px,5.2vw,64px); line-height:1.02; letter-spacing:1.1px; text-shadow:0 1px 0 rgba(255,239,202,.22),0 3px 18px rgba(198,164,101,.16); }
.jps-masthead:before { content:''; position:absolute; inset:0; background:linear-gradient(90deg,transparent 0%,rgba(194,162,103,.07) 50%,transparent 100%); pointer-events:none; }
.jps-topline { display:flex; align-items:center; gap:14px; color:#bca477; font-size:10px; letter-spacing:3.5px; text-transform:uppercase; font-weight:600; }
.jps-monogram { display:inline-flex; align-items:center; justify-content:center; width:64px; height:64px; color:#d7c49a; flex:0 0 64px; }
.jps-monogram svg { width:64px; height:64px; display:block; filter:drop-shadow(0 2px 8px rgba(195,165,110,.18)); }
.jps-brandline { display:flex; align-items:center; gap:18px; }
.jps-brandcopy { display:flex; flex-direction:column; gap:5px; }
.jps-brandcopy strong { color:#d7c49a; font-family:'Cormorant Garamond',serif; font-size:14px; letter-spacing:3px; font-weight:500; }
.jps-brandcopy small { color:#9d968a; font-size:9px; letter-spacing:2.5px; text-transform:uppercase; }
.jps-title { margin:17px 0 2px; color:#f1ede4; font-family:'Cormorant Garamond',serif; font-weight:500; font-size:clamp(35px,5vw,59px); line-height:.98; letter-spacing:1.5px; }
.jps-title span { color:#f0dfb9; font-style:italic; font-weight:400; letter-spacing:.3px; }
.jps-subtitle { margin-top:13px; color:#aaa49a; font-size:11px; letter-spacing:2px; text-transform:uppercase; }
.jps-rule { width:100%; height:1px; margin-top:22px; background:linear-gradient(90deg,#a88d5b,rgba(168,141,91,.15) 75%,transparent); }
.jps-edition { position:absolute; right:30px; top:25px; display:flex; flex-direction:column; align-items:flex-end; gap:9px; color:#81765f; font-size:9px; letter-spacing:2px; text-align:right; text-transform:uppercase; }
.jps-motto { color:#d7c49a; font-family:'Cormorant Garamond',serif; font-style:italic; font-size:21px; line-height:1.05; letter-spacing:.2px; text-transform:none; }
.jps-edition-meta { font-size:8px; line-height:1.6; letter-spacing:1.5px; }
/* Refined editorial typography */
h1, h2, h3, [data-testid="stMetricValue"], .jps-motto {
  font-family:'Cormorant Garamond', Georgia, serif !important;
}
.jps-title {
  font-family:'Bodoni Moda','Didot','Bodoni MT',serif !important;
  font-optical-sizing:auto;
  font-weight:500 !important;
  letter-spacing:1.25px;
}
.jps-title span { font-family:'Bodoni Moda','Didot','Bodoni MT',serif !important; font-style:italic; font-weight:400 !important; letter-spacing:.35px; }
h1 { font-weight:500 !important; letter-spacing:.3px; }
h2 { font-weight:500 !important; letter-spacing:.2px; }
h3 { font-weight:600 !important; letter-spacing:.15px; }
.stTabs [data-baseweb="tab"] {
  font-family:'Cormorant Garamond', Georgia, serif !important;
  font-size:16px !important; font-weight:600; letter-spacing:.15px;
}
[data-testid="stMetricLabel"], [data-testid="stCaptionContainer"] {
  font-family:'DM Sans', sans-serif !important; letter-spacing:.25px;
}
[data-testid="stMetric"] { background:linear-gradient(145deg,#1d1d1c,#151618); border:1px solid #39352d; padding:14px; border-radius:4px; }
[data-testid="stMetricLabel"] { color:#aaa18f; }
[data-testid="stMetricValue"] { color:#e4d2aa; font-family:'Cormorant Garamond',serif; }
.stTabs [data-baseweb="tab-list"] { gap:7px; border-bottom:1px solid #39352d; }
.stTabs [data-baseweb="tab"] { color:#aaa49a; font-size:12px; }
.stTabs [aria-selected="true"] { color:#d6bd8b !important; border-bottom-color:#b89a62 !important; }
div[data-testid="stVerticalBlockBorderWrapper"] { border-color:#39352d; }

/* Responsive layout: preserve the premium identity on phones */
@media (max-width: 768px) {
  .block-container { padding: 1rem .75rem 2rem !important; }
  .jps-masthead { padding: 20px 17px 18px; margin-bottom: 15px; border-radius: 7px; }
  .jps-masthead:after { right:-28px; top:35px; font-size:105px; }
  .jps-topline { min-height:48px; gap:8px; letter-spacing:1.5px; }
  .jps-brandline { gap:10px; }
  .jps-monogram, .jps-monogram svg { width:48px; height:48px; flex-basis:48px; }
  .jps-brandcopy { gap:3px; }
  .jps-brandcopy strong { font-size:10px; letter-spacing:1.5px; line-height:1.25; }
  .jps-brandcopy small { font-size:8px; letter-spacing:1px; }
  .jps-edition { position:static; margin:12px 0 0 58px; align-items:flex-start; text-align:left; font-size:8px; letter-spacing:1.2px; line-height:1.6; }
  .jps-motto { font-size:18px; }
  .jps-edition-meta { font-size:7px; }
  .jps-title { margin:17px 0 5px; font-family:'Bodoni Moda','Didot','Bodoni MT',serif !important; font-size:clamp(29px,8vw,43px); font-weight:500 !important; line-height:1.04; letter-spacing:.2px; overflow-wrap:anywhere; }
  .jps-subtitle { margin-top:10px; font-size:9px; letter-spacing:1px; line-height:1.6; }
  .jps-rule { margin-top:15px; }
  .stTabs [data-baseweb="tab-list"] { gap:3px; overflow-x:auto; flex-wrap:nowrap; scrollbar-width:thin; padding-bottom:3px; }
  .stTabs [data-baseweb="tab"] { flex:0 0 auto; min-width:max-content; padding:10px 12px; font-size:11px; }
  div[data-testid="stHorizontalBlock"] { flex-wrap:wrap; gap:.65rem; }
  div[data-testid="stHorizontalBlock"] > div[data-testid="column"] { flex:1 1 calc(50% - .65rem) !important; min-width:calc(50% - .65rem) !important; width:calc(50% - .65rem) !important; }
  [data-testid="stMetric"] { padding:10px 9px; min-height:88px; border-radius:7px; }
  [data-testid="stMetricLabel"] { font-size:10px !important; line-height:1.25; }
  [data-testid="stMetricValue"] { font-size:25px !important; line-height:1.15; }
  [data-testid="stMetricDelta"] { font-size:10px !important; }
  div[data-testid="stVerticalBlockBorderWrapper"] { border-radius:8px; }
  .stDataFrame, [data-testid="stDataFrame"] { max-width:100%; overflow-x:auto; }
  h1 { font-size:1.65rem !important; }
  h2 { font-size:1.35rem !important; }
  h3 { font-size:1.15rem !important; }
  button[kind="secondary"], button[kind="primary"] { min-height:42px; }
}
@media (max-width: 390px) {
  .block-container { padding-left:.55rem !important; padding-right:.55rem !important; }
  .jps-brandcopy strong { font-size:9px; letter-spacing:1px; }
  .jps-title { font-size:28px; }
  div[data-testid="stHorizontalBlock"] > div[data-testid="column"] { flex-basis:100% !important; min-width:100% !important; width:100% !important; }
}
</style>
""", unsafe_allow_html=True)

st.markdown("""
<div class="jps-masthead">
  <div class="jps-topline">
    <div class="jps-brandline">
      <span class="jps-monogram">
        <svg viewBox="0 0 100 100" role="img" aria-label="JPS monogram">
          <circle cx="50" cy="50" r="45" fill="none" stroke="#a88d5b" stroke-width="1.2"/>
          <circle cx="50" cy="50" r="39" fill="none" stroke="#6f5b39" stroke-width=".7"/>
          <g stroke="#cbb17d" stroke-width="1.4">
            <path d="M50 8v7 M50 85v7 M8 50h7 M85 50h7 M20.3 20.3l5 5 M74.7 74.7l5 5 M79.7 20.3l-5 5 M25.3 74.7l-5 5"/>
          </g>
          <path d="M39 19l5-8 6 5 6-5 5 8" fill="none" stroke="#d7c49a" stroke-width="2" stroke-linejoin="round"/>
          <text x="50" y="65" text-anchor="middle" fill="#e6d2a5" font-family="Georgia,serif" font-size="30" letter-spacing="-2">JPS</text>
          <path d="M50 70l-3 9h6z" fill="#c3a56e"/>
        </svg>
      </span>
      <span class="jps-brandcopy"><strong>INDEPENDENT HOROLOGY RESEARCH</strong><small>Research · Analyse · Decide</small></span>
    </div>
  </div>
  <div class="jps-edition"><span class="jps-motto">Know More.<br>Buy Better.</span><span class="jps-edition-meta">Research platform<br>Vol. 01 · 2026</span></div>
  <div class="jps-title">JPS <span>WATCH</span> INTELLIGENCE</div>
  <div class="jps-subtitle">NWBIG · SUPER REP · RÉPLICA · INTELIGÊNCIA DE MERCADO</div>
  <div class="jps-rule"></div>
</div>
""", unsafe_allow_html=True)

try:
    SUPABASE_URL = st.secrets["SUPABASE_URL"].replace("/rest/v1", "").rstrip("/")
    SUPABASE_KEY = st.secrets["SUPABASE_KEY"]
except Exception:
    st.error("Credenciais do Supabase não encontradas. Configure SUPABASE_URL e SUPABASE_KEY nos Secrets.")
    st.stop()

BASE_URL = f"{SUPABASE_URL}/rest/v1"
HEADERS = {
    "apikey": SUPABASE_KEY,
    "Authorization": f"Bearer {SUPABASE_KEY}",
    "Accept-Profile": "public",
}

# Acesso editorial opcional: o catálogo continua público e somente usuários
# autenticados e incluídos na allowlist podem consultar/gravar decisões.
if "editorial_access_token" not in st.session_state:
    st.session_state.editorial_access_token = None
    st.session_state.editorial_refresh_token = None
    st.session_state.editorial_user = None
    st.session_state.editorial_email = None

def editorial_auth_headers(token=None):
    access_token = token or st.session_state.get("editorial_access_token")
    return {
        "apikey": SUPABASE_KEY,
        "Authorization": f"Bearer {access_token}",
        "Accept-Profile": "public",
        "Content-Type": "application/json",
    }

def editorial_refresh_session():
    refresh_token = st.session_state.get("editorial_refresh_token")
    if not refresh_token:
        editorial_logout()
        return False
    try:
        response = requests.post(
            f"{SUPABASE_URL}/auth/v1/token",
            params={"grant_type": "refresh_token"},
            headers={"apikey": SUPABASE_KEY, "Content-Type": "application/json"},
            json={"refresh_token": refresh_token},
            timeout=10,
        )
        if response.status_code != 200:
            editorial_logout()
            return False
        data = response.json()
        st.session_state.editorial_access_token = data.get("access_token")
        st.session_state.editorial_refresh_token = data.get("refresh_token")
        st.session_state.editorial_expires_at = time.time() + int(data.get("expires_in", 3600)) - 60
        return bool(st.session_state.editorial_access_token and st.session_state.editorial_refresh_token)
    except requests.RequestException:
        editorial_logout()
        return False

def editorial_logout():
    token = st.session_state.get("editorial_access_token")
    if token:
        try:
            requests.post(
                f"{SUPABASE_URL}/auth/v1/logout",
                headers=editorial_auth_headers(token),
                timeout=8,
            )
        except requests.RequestException:
            pass
    st.session_state.editorial_access_token = None
    st.session_state.editorial_refresh_token = None
    st.session_state.editorial_user = None
    st.session_state.editorial_email = None

with st.sidebar.expander("🔐 Acesso editorial", expanded=False):
    if st.session_state.get("editorial_access_token") and st.session_state.get("editorial_email"):
        st.success(f"Sessão editorial: {st.session_state.editorial_email}")
        if st.button("Encerrar sessão editorial", key="editorial_logout"):
            editorial_logout()
            st.rerun()
    else:
        with st.form("editorial_login_form"):
            editorial_login_email = st.text_input("E-mail", key="editorial_login_email")
            editorial_login_password = st.text_input("Senha", type="password", key="editorial_login_password")
            editorial_login_submit = st.form_submit_button("Entrar")
        if editorial_login_submit:
            try:
                login_response = requests.post(
                    f"{SUPABASE_URL}/auth/v1/token",
                    params={"grant_type": "password"},
                    headers={"apikey": SUPABASE_KEY, "Content-Type": "application/json"},
                    json={"email": editorial_login_email.strip().lower(), "password": editorial_login_password},
                    timeout=12,
                )
                if login_response.status_code != 200:
                    st.error("Não foi possível autenticar. Confira o e-mail e a senha.")
                else:
                    login_data = login_response.json()
                    access_token = login_data.get("access_token")
                    user_response = requests.get(
                        f"{SUPABASE_URL}/auth/v1/user",
                        headers=editorial_auth_headers(access_token),
                        timeout=8,
                    )
                    user_data = user_response.json() if user_response.status_code == 200 else {}
                    verified_email = str(user_data.get("email") or "").strip().lower()
                    if not verified_email:
                        st.error("O Supabase não retornou uma identidade válida para esta sessão.")
                    else:
                        allow_response = requests.get(
                            f"{BASE_URL}/editorial_editors",
                            headers=editorial_auth_headers(access_token),
                            params={"select": "email,enabled", "email": f"eq.{verified_email}", "limit": 1},
                            timeout=8,
                        )
                        allow_rows = allow_response.json() if allow_response.status_code == 200 else []
                        if not allow_rows:
                            st.error("Conta autenticada, mas sem autorização editorial. Solicite inclusão na lista de editores.")
                        else:
                            st.session_state.editorial_access_token = access_token
                            st.session_state.editorial_refresh_token = login_data.get("refresh_token")
                            st.session_state.editorial_user = user_data.get("id")
                            st.session_state.editorial_email = verified_email
                            st.success("Acesso editorial autorizado.")
                            st.rerun()
            except requests.RequestException as exc:
                st.error(f"Falha de conexão com o serviço de autenticação: {exc}")

# Renova a sessão antes de consultar/gravar dados editoriais; tokens expirados
# não devem deixar a interface aparentar que o editor continua autenticado.
if st.session_state.get("editorial_access_token") and time.time() >= st.session_state.get("editorial_expires_at", 0):
    editorial_refresh_session()

editorial_decisions = []
editorial_decisions_error = None
if st.session_state.get("editorial_access_token"):
    try:
        decisions_response = requests.get(
            f"{BASE_URL}/editorial_review_decisions",
            headers=editorial_auth_headers(),
            params={"select": "*", "order": "reviewed_at.desc", "limit": 1000},
            timeout=10,
        )
        if decisions_response.status_code == 200:
            editorial_decisions = decisions_response.json()
        else:
            editorial_decisions_error = f"{decisions_response.status_code}: {decisions_response.text[:250]}"
    except requests.RequestException as exc:
        editorial_decisions_error = str(exc)


@st.cache_data(ttl=900, show_spinner=False)
def fetch_all_tables():
    # Consultas independentes em paralelo: reduz a espera inicial e em cada
    # atualização do Streamlit sem alterar o conteúdo nem a estrutura do banco.
    specs = {
        "watches": ("catalog_overview", "brand.asc,model.asc", 1000),
        "watch_images": ("watch_images", "display_order.asc,created_at.asc", 1000),
        "factories": ("factories", "name.asc", 1000),
        "aliases": ("factory_aliases", "alias.asc", 1000),
        "versions": ("factory_model_versions", "created_at.desc", 1000),
        "observations": ("factory_observations", "recorded_at.desc", 1000),
        "sources": ("evidence_sources", "captured_at.desc", 1000),
        "watch_evidence_links": ("watch_evidence_links", "created_at.desc", 1000),
        "assessments": ("factory_assessments", "assessed_at.desc", 1000),
        "observation_relationships": ("observation_relationships", "created_at.desc", 1000),
        "evidence_source_relationships": ("evidence_source_relationships", "created_at.desc", 1000),
        "genuine_prices": ("genuine_market_prices", "observed_at.desc", 1000),
        "monitoring_targets": ("monitoring_targets", "feed_label.asc", 1000),
        "monitoring_runs": ("monitoring_runs", "started_at.desc", 20),
        "monitoring_discoveries": ("monitoring_discoveries", "created_at.desc", 1000),
        "editorial_history": ("editorial_classification_history", "changed_at.desc", 1000),
    }

    def load_one(item):
        key, (table, order, limit) = item
        try:
            # PostgREST limita cada resposta; tabelas com mais de 1.000 linhas
            # precisam de páginas sucessivas para não desaparecerem da análise.
            rows = []
            offset = 0
            while True:
                response = requests.get(
                    f"{BASE_URL}/{table}",
                    headers=HEADERS,
                    params={"select": "*", "order": order, "limit": limit, "offset": offset},
                    timeout=8,
                )
                if response.status_code != 200:
                    return key, [], f"{response.status_code}: {response.text[:300]}"
                page = response.json()
                rows.extend(page)
                # Descobertas podem acumular dezenas de milhares de linhas; o painel usa as 1.000 mais recentes para manter o carregamento responsivo.
                if key == "monitoring_discoveries" or len(page) < limit:
                    break
                offset += limit
            return key, rows, None
        except requests.RequestException as exc:
            return key, [], str(exc)

    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(max_workers=len(specs)) as pool:
        loaded = list(pool.map(load_one, specs.items()))

    # load_one retorna (chave, dados, erro); convertemos explicitamente
    # para chave -> (dados, erro), evitando ValueError ao montar o dict.
    results = {key: (rows, error) for key, rows, error in loaded}

    data = {key: results[key][0] for key in specs}
    errors = {key: results[key][1] for key in specs}
    return data, errors

_data, _errors = fetch_all_tables()
watches = _data["watches"]
watch_images = _data["watch_images"]
factories = _data["factories"]
aliases = _data["aliases"]
versions = _data["versions"]
observations = _data["observations"]
sources = _data["sources"]
watch_evidence_links = _data["watch_evidence_links"]
assessments = _data["assessments"]
observation_relationships = _data["observation_relationships"]
evidence_source_relationships = _data["evidence_source_relationships"]
genuine_prices = _data["genuine_prices"]
monitoring_targets = _data["monitoring_targets"]
monitoring_runs = _data["monitoring_runs"]
monitoring_discoveries = _data["monitoring_discoveries"]
editorial_history = _data["editorial_history"]

catalog_error = _errors["watches"]
watch_images_error = _errors["watch_images"]
factories_error = _errors["factories"]
aliases_error = _errors["aliases"]
versions_error = _errors["versions"]
observations_error = _errors["observations"]
sources_error = _errors["sources"]
links_error = _errors["watch_evidence_links"]
assessments_error = _errors["assessments"]
relationships_error = _errors["observation_relationships"]
source_relationships_error = _errors["evidence_source_relationships"]
prices_error = _errors["genuine_prices"]
monitoring_targets_error = _errors["monitoring_targets"]
monitoring_runs_error = _errors["monitoring_runs"]
monitoring_discoveries_error = _errors["monitoring_discoveries"]
editorial_history_error = _errors["editorial_history"]

if catalog_error:
    st.error(f"Não foi possível carregar o catálogo: {catalog_error}")
    st.stop()

watch_by_id = {w.get("watch_id"): w for w in watches}
factory_by_id = {f.get("id"): f for f in factories}
version_by_id = {v.get("id"): v for v in versions}
source_by_id = {s.get("id"): s for s in sources}
observation_by_id = {o.get("id"): o for o in observations}
images_by_watch = defaultdict(list)
for image_row in watch_images:
    if image_row.get("image_url"):
        images_by_watch[image_row.get("watch_id")].append(image_row)

links_by_watch = defaultdict(list)
links_by_source = defaultdict(list)
for link in watch_evidence_links:
    links_by_watch[link.get("watch_id")].append(link)
    links_by_source[link.get("evidence_source_id")].append(link)
aliases_by_factory = defaultdict(list)
for alias in aliases:
    aliases_by_factory[alias.get("factory_id")].append(alias)

# Índices em memória evitam varrer todas as observações para cada relógio.
observations_by_version = defaultdict(list)
for observation in observations:
    observations_by_version[observation.get("factory_model_version_id")].append(observation)
assessments_by_version = defaultdict(list)
for assessment in assessments:
    assessments_by_version[assessment.get("factory_model_version_id")].append(assessment)
versions_by_watch = defaultdict(list)
versions_by_factory = defaultdict(list)
for version in versions:
    versions_by_watch[version.get("watch_id")].append(version)
    versions_by_factory[version.get("factory_id")].append(version)

observations_by_source = defaultdict(list)
observation_source_ids = set()
for observation in observations:
    source_id = observation.get("evidence_source_id")
    if source_id:
        observations_by_source[source_id].append(observation)
        observation_source_ids.add(source_id)

source_relationships_by_source = defaultdict(list)
for relationship in evidence_source_relationships:
    source_id = relationship.get("source_id")
    related_source_id = relationship.get("related_source_id")
    if source_id:
        source_relationships_by_source[source_id].append(relationship)
    if related_source_id and related_source_id != source_id:
        source_relationships_by_source[related_source_id].append(relationship)

def source_origin(source):
    origin = (source or {}).get("author_or_community")
    if origin:
        return str(origin).strip().casefold()
    url = (source or {}).get("url")
    if url:
        try:
            return urlparse(url).netloc.casefold().removeprefix("www.")
        except Exception:
            return None
    return None

def source_dedup_key(source):
    """Uma publicação/URL conta uma única vez, mesmo se houver vários registros internos."""
    source = source or {}
    url = str(source.get("url") or "").strip()
    if url:
        return "url:" + url.rstrip("/").casefold()
    title = str(source.get("title") or source.get("source_name") or "").strip().casefold()
    return "title:" + title if title else "id:" + str(source.get("id") or "")


observations_by_version_category = defaultdict(list)
for observation in observations:
    observations_by_version_category[(observation.get("factory_model_version_id"), observation.get("category"))].append(observation)

def category_evidence_gate(version_id, category):
    # Uma publicação conta uma vez, mesmo quando possui observações repetidas
    # ou vários registros internos. Fontes inacessíveis/incompatíveis não sustentam
    # a elegibilidade comparativa até que sejam revalidadas.
    relevant = observations_by_version_category.get((version_id, category), [])
    valid_sources = {}
    firsthand = False
    for obs in relevant:
        src = source_by_id.get(obs.get("evidence_source_id"), {})
        if src.get("audit_status") in ("inaccessible", "mismatch"):
            continue
        if not (src.get("url") or src.get("title") or src.get("source_name")):
            continue
        key = source_dedup_key(src)
        valid_sources.setdefault(key, src)
        if obs.get("evidence_level") in ("firsthand", "documented_test"):
            firsthand = True
    origins = {source_origin(src) for src in valid_sources.values() if source_origin(src)}
    count = len(valid_sources)
    return count >= 1, count, len(origins), firsthand


def is_family_level_only(version):
    """Evita recomendar fábrica quando a associação disponível é apenas por família/variante."""
    notes = str((version or {}).get("notes") or "").casefold()
    label = str((version or {}).get("version_label") or "").casefold()
    text = notes + " " + label
    family_markers = (
        "family-level", "family recommendation", "family-level recommendation",
        "family-level association", "recomendação de família", "recomendacao de familia",
        "associação por família", "associacao por familia",
        "aplicação editorial por família", "aplicacao editorial por familia",
        "não confirma o sufixo", "nao confirma o sufixo",
        "sem sufixo", "não confirmada para esta referência",
        "nao confirmada para esta referencia",
        "não confirma esta referência exata", "nao confirma esta referencia exata",
        "exact suffix", "exact reference variant"
    )
    exact_markers = (
        "exact-reference qc", "qc de referência exata", "qc de referencia exata",
        "qc individual desta referência", "qc individual desta referencia",
        "referência exata confirmada", "referencia exata confirmada",
        "exact reference qc", "qc da referência exata", "qc da referencia exata"
    )
    return any(marker in text for marker in family_markers) and not any(
        marker in text for marker in exact_markers
    )


def reference_intelligence(watch):
    watch_id = watch.get("watch_id")
    watch_versions = versions_by_watch.get(watch_id, [])
    candidates = []
    classification_text = [str(watch.get("nwbig_status") or ""), str(watch.get("description") or "")]
    for version in watch_versions:
        factory = factory_by_id.get(version.get("factory_id"), {})
        version_obs = observations_by_version.get(version.get("id"), [])
        # Uma observação só pode sustentar a fábrica desta referência quando
        # a fonte foi auditada como acessível e vinculada editorialmente ao
        # relógio exato. Fontes pendentes ou apenas associadas à versão/família
        # não contam como menções verificadas no ranking.
        editorial_source_ids = {
            link.get("evidence_source_id")
            for link in links_by_watch.get(watch_id, [])
            if link.get("link_status") == "editorial_match"
            and source_by_id.get(link.get("evidence_source_id"), {}).get("audit_status") == "accessible"
        }
        evidence = []
        evidence_seen = set()
        positive_count = 0
        positive_evidence_keys = set()
        for obs in version_obs:
            src = source_by_id.get(obs.get("evidence_source_id"), {})
            if obs.get("evidence_source_id") not in editorial_source_ids:
                continue
            if src.get("audit_status") != "accessible":
                continue
            if not (src.get("url") or src.get("title") or src.get("source_name")):
                continue
            source_key = source_dedup_key(src)
            if source_key in evidence_seen:
                continue
            evidence_seen.add(source_key)
            evidence.append((obs, src))
            if obs.get("sentiment") == "positive":
                positive_evidence_keys.add(source_key)
            positive_count = len(positive_evidence_keys)
            classification_text.extend([str(obs.get("claim") or ""), str(src.get("title") or ""), str(src.get("source_name") or "")])
        classification_text.append(str(version.get("version_label") or ""))
        # Registros históricos/inativos continuam alimentando a classificação e a trilha de evidências,
        # mas não podem aparecer como melhor fábrica atualmente recomendada.
        factory_name = str(factory.get("name") or "").strip()
        # Placeholders editoriais não podem ser apresentados como fábricas.
        if (evidence and factory_name
                and factory_name.casefold() not in ("não identificada", "nao identificada", "unknown", "unidentified")
                and factory.get("identity_confidence") not in ("unverified", "disputed")
                and not is_family_level_only(version)
                and version.get("status") not in ("discontinued", "inactive")
                and factory.get("status") not in ("discontinued", "inactive")):
            scores = [float(a.get("score")) for a in assessments_by_version.get(version.get("id"), [])
                      if a.get("score") is not None]
            # Exibir a fábrica mais mencionada nas evidências disponíveis,
            # sem transformar volume de menções em garantia de qualidade.
            candidates.append({
                "factory": factory.get("name"),
                "score": sum(scores) / len(scores) if scores else None,
                "positive": positive_count,
                "evidence_count": len(evidence),
                "sources": list(dict.fromkeys(
                    src.get("author_or_community") or src.get("title") or src.get("source_name")
                    for _, src in evidence
                    if src.get("author_or_community") or src.get("title") or src.get("source_name")
                )),
                "evidence_keys": [source_dedup_key(src) for _, src in evidence],
                "positive_evidence_keys": list(positive_evidence_keys),
            })
    # Consolida versões da mesma fábrica e deduplica URLs em toda a referência.
    # Isso evita que várias versões internas ou registros repetidos inflem a contagem.
    consolidated = {}
    for item in candidates:
        name = item["factory"]
        current = consolidated.setdefault(name, {
            "factory": name, "evidence_keys": set(), "positive_evidence_keys": set(),
            "scores": [], "sources": []
        })
        current["evidence_keys"].update(item.get("evidence_keys", []))
        current["positive_evidence_keys"].update(item.get("positive_evidence_keys", []))
        if item["score"] is not None:
            current["scores"].append(item["score"])
        current["sources"].extend(item["sources"])
    candidates = []
    for item in consolidated.values():
        scores = item.pop("scores")
        keys = item.pop("evidence_keys")
        candidates.append({
            "factory": item["factory"],
            "score": sum(scores) / len(scores) if scores else None,
            "positive": len(item["positive_evidence_keys"]),
            "evidence_count": len(keys),
            "sources": list(dict.fromkeys(item["sources"])),
        })
    # Frequência de fontes independentes primeiro; notas são critério secundário.
    candidates.sort(key=lambda item: (
        item["evidence_count"],
        item["positive"],
        item["score"] if item["score"] is not None else -1
    ), reverse=True)
    # Regra editorial acordada: qualquer avaliação NWBIG/Super Rep registrada
    # com ao menos uma evidência deve aparecer na respectiva aba. A idade da
    # anotação, ressalvas de família/variante ou ausência de QC adicional não
    # apagam a recomendação. A atribuição e a fábrica ficam visíveis no detalhe.
    tiers = set()
    for version in watch_versions:
        version_id = version.get("id")
        for assessment in assessments_by_version.get(version_id, []):
            category = str(assessment.get("category") or "").strip().casefold().replace(" ", "_")
            if category not in ("nwbig", "super_rep"):
                continue
            try:
                evidence_count = int(assessment.get("evidence_count") or 0)
            except (TypeError, ValueError):
                evidence_count = 0
            if evidence_count < 1:
                continue
            if category == "nwbig":
                tiers.add("NWBIG")
            elif category == "super_rep":
                tiers.add("Super Rep")
    # Regra editorial do catálogo: referências sem classificação NWBIG/Super Rep
    # ficam na aba Réplica como categoria residual, sem afirmar fábrica confirmada.
    if not tiers:
        tiers.add("Replica")
    tier_order = [tier for tier in ("NWBIG", "Super Rep", "Replica") if tier in tiers]
    classification = " · ".join(tier_order)
    return classification, (candidates[0] if candidates else None)

# Calcula a inteligência de cada referência uma única vez por execução do app.
# As abas reutilizam o resultado em vez de repetir a mesma análise.
reference_intelligence_by_watch = {
    watch.get("watch_id"): reference_intelligence(watch)
    for watch in watches
}


def assessment_scope_labels(assessment, version):
    """Return explicit provenance/scope labels without changing community tiers."""
    text = " ".join([
        str(assessment.get("assessor_notes") or ""),
        str(version.get("notes") or ""),
        str(version.get("version_label") or "")
    ]).casefold()
    labels = []
    family_terms = ("family-level", "family level", "family recommendation", "family guide",
                    "nível de família", "por família", "guia comunitário", "guide-level")
    exact_uncertain_terms = ("exact reference", "exact suffix", "referência exata não",
                             "sufixo não confirmado", "não transferir", "not transfer",
                             "not cover", "does not cover", "not listed", "not confirmed")
    factory_conflict_terms = ("factory attribution", "attribution is resolved", "names vf, not zf",
                              "identifies qf", "not vsf", "mismatch", "fábrica permanece",
                              "factory identity", "unverified")
    contradiction_terms = ("do not assess", "not assess as", "não classificar", "should not be assessed",
                           "do not transfer", "does not cover", "not cover", "not listed",
                           "not considered super rep", "not considered nwbig",
                           "neither zf nor m+", "remove unsupported super rep label",
                           "do not assign super rep", "not assign super rep",
                           "not a current recommendation", "not current guide")
    if any(term in text for term in family_terms):
        labels.append("Recomendação de família")
    if any(term in text for term in exact_uncertain_terms):
        labels.append("Referência/variante exata não confirmada")
    if any(term in text for term in factory_conflict_terms):
        labels.append("Atribuição de fábrica contestada ou não verificada")
    if any(term in text for term in contradiction_terms):
        labels.append("Ressalva incompatível com a avaliação — revisão editorial necessária")
    if not labels:
        labels.append("Escopo da recomendação não detalhado")
    return labels

# Navegação principal por marca → modelo → referência.
# A página inicial começa apenas com os wordmarks das marcas.
if "jps_selected_brand" not in st.session_state:
    st.session_state["jps_selected_brand"] = None
if "jps_selected_model" not in st.session_state:
    st.session_state["jps_selected_model"] = None
if "jps_selected_reference" not in st.session_state:
    st.session_state["jps_selected_reference"] = None

brand_names = sorted({str(w.get("brand")) for w in watches if w.get("brand")})
brand_counts = {brand: sum(1 for w in watches if w.get("brand") == brand) for brand in brand_names}

st.markdown("""
<style>
div[class*='st-key-brand_'] button {min-height:104px; display:flex; align-items:center; justify-content:center;
 background:linear-gradient(145deg,#20201d,#111214); border:1px solid #625239;
 border-radius:8px; padding:16px 10px; text-align:center; color:#e8d7b5;
 font-family:'Cormorant Garamond',Georgia,serif; font-size:21px; letter-spacing:1.2px;
 box-shadow:inset 0 0 22px rgba(190,151,82,.035);}
.brand-caption {color:#918878;font-size:9px;letter-spacing:1.1px;text-transform:uppercase;text-align:center;margin-top:9px;line-height:1.5}
.brand-wordmark {min-height:72px;display:flex;align-items:center;justify-content:center;text-align:center;color:#e8d7b5;font-family:'Cormorant Garamond',Georgia,serif;font-size:clamp(17px,1.7vw,25px);font-weight:500;letter-spacing:1.1px;line-height:1.15;padding:8px 2px;text-transform:uppercase}
div[class*='st-key-brand_'] button {min-height:42px!important;font-size:11px!important;letter-spacing:1px!important;text-transform:uppercase}
.model-tile {background:linear-gradient(145deg,#1d1e20,#111214);border:1px solid #39352d;border-radius:7px;padding:10px 12px}
.reference-tile {background:#171819;border:1px solid #39352d;border-radius:7px;padding:12px}
</style>
""", unsafe_allow_html=True)

selected_brand = st.session_state.get("jps_selected_brand")
selected_model = st.session_state.get("jps_selected_model")
selected_reference = st.session_state.get("jps_selected_reference")

if not selected_brand:
    st.markdown("## Explore por maison")
    st.caption(f"{len(brand_names)} maisons no catálogo · selecione uma para abrir modelos e referências")
    brand_search = st.text_input(
        "Buscar marca",
        placeholder="Buscar maison...",
        key="jps_brand_search",
        label_visibility="collapsed",
    )
    visible_brands = [
        brand for brand in brand_names
        if brand_search.strip().casefold() in brand.casefold()
    ] if brand_search.strip() else brand_names
    if visible_brands:
        brand_cols = st.columns(4)
        for idx, brand in enumerate(visible_brands):
            with brand_cols[idx % 4]:
                with st.container(border=True):
                    st.markdown(
                        f"<div class='brand-wordmark'>{brand}</div>"
                        f"<div class='brand-caption'>{brand_counts[brand]} referências no acervo</div>",
                        unsafe_allow_html=True,
                    )
                    if st.button("Explorar maison  →", key=f"brand_{idx}", use_container_width=True):
                        st.session_state["jps_selected_brand"] = brand
                        st.session_state["jps_selected_model"] = None
                        st.session_state["jps_selected_reference"] = None
                        st.rerun()
    else:
        st.info("Nenhuma maison encontrada com esse nome.")
else:
    nav_back, nav_path = st.columns([1, 5])
    with nav_back:
        if st.button("← Todas as marcas", key="back_brands"):
            st.session_state["jps_selected_brand"] = None
            st.session_state["jps_selected_model"] = None
            st.session_state["jps_selected_reference"] = None
            st.rerun()
    st.markdown(f"## {selected_brand}")
    brand_watches = [w for w in watches if w.get("brand") == selected_brand]
    model_names = sorted({str(w.get("model") or "Modelo não especificado") for w in brand_watches})
    st.caption(f"{len(model_names)} modelos · {len(brand_watches)} referências")
    if not selected_model:
        st.markdown("### Modelos e famílias")
        model_cols = st.columns(3)
        for idx, model in enumerate(model_names):
            model_refs = [w for w in brand_watches if (w.get("model") or "Modelo não especificado") == model]
            with model_cols[idx % 3]:
                with st.container(border=True):
                    st.markdown(f"**{model}**")
                    collections = sorted({str(w.get("collection")) for w in model_refs if w.get("collection")})
                    if collections:
                        st.caption(" · ".join(collections[:2]))
                    st.caption(f"{len(model_refs)} referência(s)")
                    if st.button("Ver referências", key=f"model_{idx}", use_container_width=True):
                        st.session_state["jps_selected_model"] = model
                        st.session_state["jps_selected_reference"] = None
                        st.rerun()
    else:
        if selected_reference:
            detail_watch = watch_by_id.get(selected_reference)
            if not detail_watch or detail_watch.get("brand") != selected_brand:
                st.session_state["jps_selected_reference"] = None
                st.rerun()
            if st.button("← Voltar às referências", key="back_reference_list"):
                st.session_state["jps_selected_reference"] = None
                st.rerun()
            detail_classification, detail_factory = reference_intelligence_by_watch.get(selected_reference, ("Não classificado", None))
            st.markdown(f"## {detail_watch.get('brand') or ''} · {detail_watch.get('model') or ''}")
            st.markdown(f"# Referência {detail_watch.get('reference') or 'Não informada'}")
            hero_col, summary_col = st.columns([1.15, 1.85], gap="large")
            with hero_col:
                if detail_watch.get("primary_image"):
                    st.image(detail_watch["primary_image"], use_container_width=True)
                else:
                    st.markdown("<div style='height:300px;display:flex;align-items:center;justify-content:center;background:linear-gradient(145deg,#202329,#101114);border:1px solid #39352d;border-radius:8px;font-size:72px'>⌚</div>", unsafe_allow_html=True)
            with summary_col:
                st.markdown("### Visão editorial")
                if "NWBIG" in detail_classification:
                    st.success("NWBIG")
                if "Super Rep" in detail_classification:
                    st.info("Super Rep")
                if "Replica" in detail_classification:
                    st.caption("Réplica · sem classificação NWBIG/Super Rep")
                st.write(detail_watch.get("description") or "Descrição ainda não cadastrada.")
                if detail_factory:
                    st.metric("Fábrica com maior volume de evidências verificadas", detail_factory.get("factory") or "Não identificada")
                    st.caption("Indicador de volume documental, não garantia de qualidade nem consenso.")
                else:
                    st.caption("Ainda não há base verificada suficiente para destacar uma fábrica.")
            detail_images = images_by_watch.get(selected_reference, [])
            if detail_images:
                st.markdown("### Galeria de imagens")
                st.caption(f"{len(detail_images)} imagem(ns) cadastrada(s). As imagens permanecem vinculadas exclusivamente a esta referência.")
                primary_images = [row for row in detail_images if row.get("is_primary")]
                secondary_images = [row for row in detail_images if not row.get("is_primary")]
                ordered_images = primary_images + secondary_images
                gallery_cols = st.columns(min(3, len(ordered_images)))
                for image_index, image_row in enumerate(ordered_images):
                    with gallery_cols[image_index % len(gallery_cols)]:
                        with st.container(border=True):
                            st.image(image_row["image_url"], use_container_width=True)
                            if image_row.get("is_primary"):
                                st.caption("Imagem principal")
                            elif image_index == 0:
                                st.caption("Imagem cadastrada")
                            if image_row.get("source_url"):
                                st.markdown(f"[Consultar origem]({image_row['source_url']})")
            elif watch_images_error:
                st.warning(f"Não foi possível carregar a galeria: {watch_images_error}")
            else:
                st.caption("Ainda não há imagens adicionais cadastradas para esta referência.")
            st.markdown("### Ficha técnica")
            st.caption("Dados de referência disponíveis no catálogo. Campos sem cadastro não são preenchidos por inferência.")
            core_specs = [
                ("Coleção", detail_watch.get("collection")),
                ("Movimento", detail_watch.get("movement")),
                ("Diâmetro", detail_watch.get("diameter_mm")),
                ("Dimensões da caixa", detail_watch.get("case_dimensions")),
            ]
            production_specs = [
                ("Ano de lançamento", detail_watch.get("release_year")),
                ("Início da produção", detail_watch.get("production_start_year")),
                ("Fim da produção", detail_watch.get("production_end_year")),
                ("Situação de produção", detail_watch.get("production_status")),
            ]
            def render_spec_group(title, entries):
                st.markdown(f"**{title}**")
                cols = st.columns(4)
                for idx, (label, value) in enumerate(entries):
                    with cols[idx % 4]:
                        with st.container(border=True):
                            st.caption(label)
                            st.markdown(f"**{value if value not in (None, '') else 'Não informado'}**")
            render_spec_group("Características principais", core_specs)
            render_spec_group("Histórico de produção", production_specs)
            st.markdown("### Fábricas, versões e evidências")
            detail_versions = versions_by_watch.get(selected_reference, [])
            if detail_versions:
                st.markdown("### Comparativo documental de fábricas e versões")
                st.caption("Comparação restrita a esta referência exata. Cada linha representa uma versão cadastrada; gerações e variantes não são fundidas. Os indicadores medem documentação disponível, não desempenho comprovado.")
                comparison_rows = []
                for comparison_version in detail_versions:
                    comparison_factory = factory_by_id.get(comparison_version.get("factory_id"), {})
                    comparison_obs = observations_by_version.get(comparison_version.get("id"), [])
                    comparison_sources = set()
                    for comparison_obs_item in comparison_obs:
                        comparison_source = source_by_id.get(comparison_obs_item.get("evidence_source_id"), {})
                        if comparison_source.get("url") or comparison_source.get("title") or comparison_source.get("source_name"):
                            comparison_sources.add(source_dedup_key(comparison_source))
                    positive_n = sum(1 for item in comparison_obs if str(item.get("sentiment") or "").casefold() == "positive")
                    negative_n = sum(1 for item in comparison_obs if str(item.get("sentiment") or "").casefold() == "negative")
                    neutral_n = sum(1 for item in comparison_obs if str(item.get("sentiment") or "").casefold() == "neutral")
                    mixed_n = sum(1 for item in comparison_obs if str(item.get("sentiment") or "").casefold() == "mixed")
                    comparison_assessments = assessments_by_version.get(comparison_version.get("id"), [])
                    assessment_labels = []
                    for comparison_assessment in comparison_assessments:
                        category_label = comparison_assessment.get("category") or "Categoria não informada"
                        score_value = comparison_assessment.get("score")
                        assessment_labels.append(
                            f"{category_label}: {float(score_value):.1f}/10" if score_value is not None else str(category_label)
                        )
                    comparison_rows.append({
                        "Fábrica reportada": comparison_factory.get("name") or "Não informada",
                        "Versão exata cadastrada": comparison_version.get("version_label") or "Não especificada",
                        "Status": comparison_version.get("status") or "Não informado",
                        "Identidade": comparison_factory.get("identity_confidence") or "Não informada",
                        "Fontes distintas": len(comparison_sources),
                        "Observações": len(comparison_obs),
                        "Positivas": positive_n,
                        "Negativas": negative_n,
                        "Neutras": neutral_n,
                        "Mistas": mixed_n,
                        "Avaliações registradas": " · ".join(assessment_labels) if assessment_labels else "Nenhuma"
                    })
                st.dataframe(comparison_rows, use_container_width=True, hide_index=True)
                st.caption("Não há ranking automático. Uma contagem maior de fontes ou observações não significa que a fábrica seja melhor. Confira as evidências individuais abaixo.")
            if not detail_versions:
                st.info("Nenhuma associação de fábrica/versão cadastrada para esta referência.")
            for version in detail_versions:
                factory = factory_by_id.get(version.get("factory_id"), {})
                factory_name = factory.get("name") or "Fábrica não informada"
                version_label = version.get("version_label") or "Versão não especificada"
                with st.expander(f"{factory_name} · {version_label}", expanded=True):
                    version_meta = []
                    if version.get("status"):
                        version_meta.append(f"Status da versão: {version.get('status')}")
                    if factory.get("identity_confidence"):
                        version_meta.append(f"Confiança da identidade: {factory.get('identity_confidence')}")
                    if version_meta:
                        st.caption(" · ".join(version_meta))
                    if version.get("notes"):
                        st.write(version.get("notes"))

                    version_assessments = assessments_by_version.get(version.get("id"), [])
                    if version_assessments:
                        st.markdown("**Avaliações registradas**")
                        for assessment in version_assessments:
                            metrics = []
                            if assessment.get("evidence_count") is not None:
                                metrics.append(f"{assessment.get('evidence_count')} evidência(s)")
                            if assessment.get("score") is not None:
                                metrics.append(f"nota {float(assessment['score']):.1f}/10")
                            if assessment.get("confidence") is not None:
                                metrics.append(f"confiança {float(assessment['confidence']):.2f}")
                            st.markdown(f"- **{assessment.get('category') or 'Categoria não informada'}**" + (" · " + " · ".join(metrics) if metrics else ""))
                            if assessment.get("assessor_notes"):
                                st.caption(assessment.get("assessor_notes"))

                    version_observations = observations_by_version.get(version.get("id"), [])
                    if version_observations:
                        sentiment_groups = {
                            "positive": [], "negative": [], "neutral": [], "mixed": [], "unclassified": []
                        }
                        for observation in version_observations:
                            sentiment = str(observation.get("sentiment") or "").strip().casefold()
                            sentiment_groups.get(sentiment, sentiment_groups["unclassified"]).append(observation)

                        st.markdown("**Balanço das observações**")
                        sentiment_cols = st.columns(4)
                        sentiment_cols[0].metric("Positivas", len(sentiment_groups["positive"]))
                        sentiment_cols[1].metric("Negativas", len(sentiment_groups["negative"]))
                        sentiment_cols[2].metric("Neutras", len(sentiment_groups["neutral"]))
                        sentiment_cols[3].metric("Mistas / sem rótulo", len(sentiment_groups["mixed"]) + len(sentiment_groups["unclassified"]))

                        category_sentiments = defaultdict(set)
                        for observation in version_observations:
                            category = observation.get("category") or "Categoria não informada"
                            sentiment = str(observation.get("sentiment") or "").strip().casefold()
                            if sentiment in ("positive", "negative", "neutral", "mixed"):
                                category_sentiments[category].add(sentiment)
                        conflicting_categories = [
                            category for category, values in category_sentiments.items()
                            if "positive" in values and "negative" in values
                        ]
                        if conflicting_categories:
                            st.warning("Há registros positivos e negativos na mesma categoria: " + " · ".join(sorted(conflicting_categories)) + ". Isso indica evidências divergentes, não uma conclusão automática.")

                        sentiment_labels = [
                            ("positive", "Evidências positivas"),
                            ("negative", "Evidências negativas"),
                            ("neutral", "Registros neutros"),
                            ("mixed", "Registros mistos"),
                            ("unclassified", "Sem classificação de sentimento"),
                        ]
                        for sentiment_key, sentiment_title in sentiment_labels:
                            group = sentiment_groups[sentiment_key]
                            if not group:
                                continue
                            with st.expander(f"{sentiment_title} · {len(group)}", expanded=(sentiment_key == "negative" or bool(conflicting_categories))):
                                for observation in group:
                                    source = source_by_id.get(observation.get("evidence_source_id"), {})
                                    source_label = source.get("author_or_community") or source.get("title") or source.get("source_name") or "Fonte não identificada"
                                    published_date = str(source.get("published_at") or "Data não informada")[:10]
                                    recorded_date = str(observation.get("recorded_at") or "Data não informada")[:10]
                                    st.markdown(f"**{source_label}** · publicação: {published_date} · registro: {recorded_date}")
                                    st.write(observation.get("claim") or observation.get("observation") or "Sem descrição textual.")
                                    evidence_meta = [
                                        str(observation.get("category") or "categoria não informada"),
                                        str(observation.get("evidence_level") or "nível de evidência não informado")
                                    ]
                                    if source.get("audit_status"):
                                        evidence_meta.append("auditoria: " + str(source.get("audit_status")))
                                    if source.get("reliability_level"):
                                        evidence_meta.append("confiabilidade cadastrada: " + str(source.get("reliability_level")))
                                    st.caption(" · ".join(evidence_meta))
                                    if source.get("url"):
                                        st.markdown(f"[Abrir publicação original]({source['url']})")
                    else:
                        st.caption("Sem observações vinculadas a esta versão.")
            # Indicadores de cobertura documental da referência (não são notas de qualidade).
            detail_version_ids = {v.get("id") for v in detail_versions if v.get("id")}
            detail_observations = [
                obs for version_id in detail_version_ids
                for obs in observations_by_version.get(version_id, [])
            ]
            detail_source_ids = {
                obs.get("evidence_source_id") for obs in detail_observations
                if obs.get("evidence_source_id")
            }
            detail_source_keys = {
                source_dedup_key(source_by_id.get(source_id, {}))
                for source_id in detail_source_ids
                if source_by_id.get(source_id)
                and (source_by_id[source_id].get("url") or source_by_id[source_id].get("title") or source_by_id[source_id].get("source_name"))
            }
            detail_component_labels = {
                "case": "Caixa", "dial": "Mostrador", "hands": "Ponteiros",
                "bezel": "Bezel", "crystal": "Cristal", "bracelet": "Pulseira",
                "movement": "Movimento", "finishing": "Acabamento",
                "consistency": "Consistência", "service": "Serviço",
                "qc": "Controle de qualidade", "other": "Outros"
            }
            covered_components = {
                detail_component_labels.get(obs.get("category"), str(obs.get("category") or "Outros"))
                for obs in detail_observations if obs.get("category")
            }
            direct_source_count = len({
                source_dedup_key(source_by_id.get(link.get("evidence_source_id"), {}))
                for link in links_by_watch.get(selected_reference, [])
                if source_by_id.get(link.get("evidence_source_id"))
                and (source_by_id[link.get("evidence_source_id")].get("url") or source_by_id[link.get("evidence_source_id")].get("title") or source_by_id[link.get("evidence_source_id")].get("source_name"))
            })
            st.markdown("### Cobertura documental")
            st.caption("Indicadores de volume e abrangência dos registros disponíveis para esta referência; não representam validação de qualidade.")
            coverage_cols = st.columns(4)
            coverage_cols[0].metric("Versões registradas", len(detail_versions))
            coverage_cols[1].metric("Observações", len(detail_observations))
            coverage_cols[2].metric("Fontes nas observações", len(detail_source_keys))
            coverage_cols[3].metric("Componentes documentados", len(covered_components))
            if covered_components:
                st.caption("Componentes com ao menos um registro: " + " · ".join(sorted(covered_components)))
            st.caption(f"Fontes relacionadas diretamente à referência: {direct_source_count} · vínculos contextuais separados das observações atribuídas a versões/fábricas.")

            st.markdown("### Auditoria das fontes desta referência")
            st.caption("A auditoria resume apenas metadados e relações editoriais já cadastrados. Relações não confirmadas não são tratadas como duplicidade ou independência.")
            detail_source_ids_all = set(detail_source_ids)
            detail_source_ids_all.update(
                link.get("evidence_source_id")
                for link in links_by_watch.get(selected_reference, [])
                if link.get("evidence_source_id")
            )
            detail_sources = [
                source_by_id[source_id] for source_id in detail_source_ids_all
                if source_id in source_by_id
            ]
            audit_counts = {
                "accessible": sum(1 for src in detail_sources if src.get("audit_status") == "accessible"),
                "not_checked": sum(1 for src in detail_sources if src.get("audit_status") in (None, "", "not_checked")),
                "inaccessible": sum(1 for src in detail_sources if src.get("audit_status") == "inaccessible"),
                "mismatch": sum(1 for src in detail_sources if src.get("audit_status") == "mismatch"),
            }
            audit_cols = st.columns(4)
            audit_cols[0].metric("Acessíveis", audit_counts["accessible"])
            audit_cols[1].metric("Não auditadas", audit_counts["not_checked"])
            audit_cols[2].metric("Inacessíveis", audit_counts["inaccessible"])
            audit_cols[3].metric("Conteúdo divergente", audit_counts["mismatch"])

            detail_source_id_set = {src.get("id") for src in detail_sources if src.get("id")}
            confirmed_relations = [
                rel for rel in evidence_source_relationships
                if rel.get("review_status") == "confirmed_editorial"
                and rel.get("source_id") in detail_source_id_set
                and rel.get("related_source_id") in detail_source_id_set
            ]
            relation_counts = {
                kind: sum(1 for rel in confirmed_relations if rel.get("relationship_type") == kind)
                for kind in ("duplicate", "repost", "same_discussion", "independent", "contextual")
            }
            st.write(
                f"Relações confirmadas: duplicadas {relation_counts['duplicate']} · "
                f"republicações {relation_counts['repost']} · mesma discussão {relation_counts['same_discussion']} · "
                f"independentes {relation_counts['independent']} · contextuais {relation_counts['contextual']}."
            )
            if detail_sources:
                with st.expander("Ver fontes e situação individual da auditoria", expanded=False):
                    for detail_source in sorted(detail_sources, key=lambda item: (item.get("audit_status") or "not_checked", item.get("title") or item.get("source_name") or "")):
                        detail_source_label = detail_source.get("title") or detail_source.get("source_name") or detail_source.get("author_or_community") or "Fonte sem título"
                        detail_source_meta = [
                            str(detail_source.get("audit_status") or "not_checked"),
                            str(detail_source.get("reliability_level") or "confiabilidade não avaliada"),
                            str(detail_source.get("author_or_community") or "comunidade/autoria não informada")
                        ]
                        st.markdown(f"**{detail_source_label}**")
                        st.caption(" · ".join(detail_source_meta))
                        if detail_source.get("url"):
                            st.markdown(f"[Abrir fonte]({detail_source['url']})")
                        source_relations = [
                            rel for rel in confirmed_relations
                            if rel.get("source_id") == detail_source.get("id")
                            or rel.get("related_source_id") == detail_source.get("id")
                        ]
                        if source_relations:
                            relation_labels = []
                            for relation in source_relations:
                                relation_type = relation.get("relationship_type") or "relação não especificada"
                                other_id = relation.get("related_source_id") if relation.get("source_id") == detail_source.get("id") else relation.get("source_id")
                                other_source = source_by_id.get(other_id, {})
                                other_label = other_source.get("title") or other_source.get("source_name") or "outra fonte"
                                relation_labels.append(f"{relation_type}: {other_label}")
                            st.caption("Relações confirmadas: " + " · ".join(relation_labels))
                        else:
                            st.caption("Nenhuma relação editorial confirmada com outra fonte desta referência.")
            else:
                st.info("Ainda não há fontes vinculadas para auditar nesta referência.")

            direct_rows = []
            direct_seen = set()
            for link in links_by_watch.get(selected_reference, []):
                source = source_by_id.get(link.get("evidence_source_id"), {})
                source_key = source_dedup_key(source)
                if source_key in direct_seen or not (source.get("url") or source.get("title") or source.get("source_name")):
                    continue
                direct_seen.add(source_key)
                direct_rows.append((link, source))
            if direct_rows:
                st.markdown("### Fontes relacionadas à referência")
                st.caption("Contexto geral da referência; estas publicações não são atribuídas automaticamente a uma fábrica.")
                for link, source in direct_rows:
                    source_label = source.get("author_or_community") or source.get("title") or source.get("source_name") or "Fonte"
                    source_date = str(source.get("published_at") or source.get("captured_at") or "Data não informada")[:10]
                    st.markdown(f"- **{source_label}** · {source_date} · {link.get('link_status') or 'status não informado'}")
                    if link.get("relevance_note"):
                        st.caption(link.get("relevance_note"))
                    if source.get("url"):
                        st.markdown(f"[Abrir publicação]({source['url']})")

            if detail_observations:
                st.markdown("### Linha do tempo das evidências por versão")
                st.caption("Registros abaixo estão vinculados às versões/fábricas cadastradas para esta referência. A data da observação e a data da publicação são mantidas distintas.")
                timeline_items = []
                for observation in detail_observations:
                    source = source_by_id.get(observation.get("evidence_source_id"), {})
                    version = version_by_id.get(observation.get("factory_model_version_id"), {})
                    factory = factory_by_id.get(version.get("factory_id"), {})
                    timeline_items.append((str(observation.get("recorded_at") or source.get("published_at") or source.get("captured_at") or ""), observation, source, version, factory))
                timeline_items.sort(key=lambda item: item[0], reverse=True)
                for _, observation, source, version, factory in timeline_items:
                    source_label = source.get("author_or_community") or source.get("title") or source.get("source_name") or "Fonte não identificada"
                    published = str(source.get("published_at") or "não informada")[:10]
                    recorded = str(observation.get("recorded_at") or "não informada")[:10]
                    heading = f"{factory.get('name') or 'Fábrica não informada'} · {version.get('version_label') or 'versão não especificada'}"
                    with st.container(border=True):
                        st.markdown(f"**{heading}**")
                        st.caption(f"{source_label} · publicação: {published} · registro: {recorded}")
                        st.write(observation.get("claim") or observation.get("observation") or "Sem descrição textual.")
                        meta = [
                            str(observation.get("category") or "categoria não informada"),
                            str(observation.get("evidence_level") or "nível de evidência não informado"),
                            str(observation.get("sentiment") or "sentimento não informado")
                        ]
                        if source.get("audit_status"):
                            meta.append("auditoria: " + str(source.get("audit_status")))
                        st.caption(" · ".join(meta))
                        if source.get("url"):
                            st.markdown(f"[Consultar fonte original]({source['url']})")
            else:
                st.caption("Ainda não há observações vinculadas às versões desta referência para compor uma linha do tempo.")

        else:
            model_watches = [w for w in brand_watches if (w.get("model") or "Modelo não especificado") == selected_model]
            if st.button("← Voltar aos modelos", key="back_models"):
                st.session_state["jps_selected_model"] = None
                st.session_state["jps_selected_reference"] = None
                st.rerun()
            st.markdown(f"### {selected_model}")
            st.caption(f"{len(model_watches)} referência(s) cadastrada(s) · filtre por referência e classificação")
            filter_col, tier_col = st.columns([2, 1])
            with filter_col:
                reference_query = st.text_input(
                    "Buscar referência",
                    placeholder="Ex.: 126610, RM055, 5711",
                    key="jps_reference_search",
                )
            with tier_col:
                tier_filter = st.selectbox(
                    "Classificação",
                    ["Todas", "NWBIG", "Super Rep", "Réplica"],
                    key="jps_reference_tier",
                )
            visible_model_watches = []
            for candidate in model_watches:
                candidate_ref = str(candidate.get("reference") or "")
                candidate_text = " ".join(str(candidate.get(field) or "") for field in ("reference", "model", "collection", "movement"))
                if reference_query.strip().casefold() not in candidate_text.casefold():
                    continue
                candidate_classification, _ = reference_intelligence_by_watch.get(candidate.get("watch_id"), ("Replica", None))
                candidate_tiers = candidate_classification.split(" · ")
                if tier_filter == "NWBIG" and "NWBIG" not in candidate_tiers:
                    continue
                if tier_filter == "Super Rep" and "Super Rep" not in candidate_tiers:
                    continue
                if tier_filter == "Réplica" and "Replica" not in candidate_tiers:
                    continue
                visible_model_watches.append(candidate)
            st.caption(f"{len(visible_model_watches)} de {len(model_watches)} referências")
            if not visible_model_watches:
                st.info("Nenhuma referência corresponde aos filtros selecionados.")
            card_cols = st.columns(3)
            for card_index, watch in enumerate(sorted(visible_model_watches, key=lambda item: str(item.get("reference") or ""))):
                with card_cols[card_index % 3]:
                    with st.container(border=True):
                        if watch.get("primary_image"):
                            st.image(watch["primary_image"], use_container_width=True)
                        else:
                            st.markdown(
                                "<div style='height:190px;display:flex;align-items:center;justify-content:center;"
                                "background:linear-gradient(145deg,#202329,#101114);border-radius:8px;"
                                "border:1px solid #343840;font-size:52px'>⌚</div>",
                                unsafe_allow_html=True,
                            )
                        st.markdown(f"**{selected_brand} · {selected_model}**")
                        st.markdown(f"**Ref. {watch.get('reference') or 'Não informada'}**")
                        classification, best_factory = reference_intelligence_by_watch.get(watch.get("watch_id"), ("Não classificado", None))
                        displayed_tiers = classification.split(" · ")
                        if "NWBIG" in displayed_tiers:
                            st.success("NWBIG")
                        if "Super Rep" in displayed_tiers:
                            st.info("Super Rep")
                        if "Replica" in displayed_tiers:
                            st.caption("Réplica · sem classificação NWBIG/Super Rep")
                        if not any(tier in displayed_tiers for tier in ("NWBIG", "Super Rep", "Replica")):
                            st.caption("Classificação: em avaliação")
                        if best_factory:
                            st.markdown(f"**Fábrica com maior volume de evidências verificadas:** {best_factory['factory']}")
                            if best_factory["score"] is not None:
                                st.caption(f"Avaliação média registrada: {best_factory['score']:.1f}/10")
                            else:
                                st.caption(f"{best_factory['positive']} relato(s) positivo(s) · {best_factory['evidence_count']} evidência(s)")
                            if best_factory["sources"]:
                                st.caption("Fontes: " + " · ".join(best_factory["sources"][:2]))
                        else:
                            st.caption("Sem evidências verificadas suficientes para destacar uma fábrica neste resumo")
                        st.caption("Este resumo destaca apenas fábricas com observações verificadas e fontes acessíveis; não substitui a lista completa de fábricas e recomendações exibida nos detalhes. Ausência de destaque não é avaliação negativa.")
                        if st.button("Abrir ficha completa", key=f"open_reference_{watch.get('watch_id')}", use_container_width=True):
                            st.session_state["jps_selected_reference"] = watch.get("watch_id")
                            st.rerun()
                        with st.expander("Ficha técnica e descrição"):
                            st.write(watch.get("description") or "Descrição técnica ainda não cadastrada.")
                            detail_rows = [
                                ("Coleção", watch.get("collection")),
                                ("Movimento", watch.get("movement")),
                                ("Diâmetro", watch.get("diameter_mm")),
                                ("Dimensões da caixa", watch.get("case_dimensions")),
                                ("Ano de lançamento", watch.get("release_year")),
                                ("Início de produção", watch.get("production_start_year")),
                                ("Fim de produção", watch.get("production_end_year")),
                                ("Situação", watch.get("production_status")),
                            ]
                            for detail_label, detail_value in detail_rows:
                                if detail_value not in (None, ""):
                                    st.markdown(f"- **{detail_label}:** {detail_value}")

                            st.markdown("---")
                            st.markdown("**Histórico de fábricas e evidências**")
                            reference_versions = versions_by_watch.get(watch.get("watch_id"), [])
                            if not reference_versions:
                                st.caption("Nenhuma associação de fábrica/versão cadastrada para esta referência.")
                            for version in reference_versions:
                                factory = factory_by_id.get(version.get("factory_id"), {})
                                factory_name = factory.get("name") or "Fábrica não informada"
                                version_label = version.get("version_label") or "Versão não especificada"
                                association_notes = version.get("notes")
                                st.markdown(f"**{factory_name}** · {version_label}")
                                metadata = []
                                if version.get("status"):
                                    metadata.append(f"status: {version.get('status')}")
                                if factory.get("identity_confidence"):
                                    metadata.append(f"identidade: {factory.get('identity_confidence')}")
                                if metadata:
                                    st.caption(" · ".join(metadata))
                                if association_notes:
                                    st.caption(association_notes)

                                version_assessments = assessments_by_version.get(version.get("id"), [])
                                if version_assessments:
                                    for assessment in version_assessments:
                                        category = assessment.get("category") or "Categoria não informada"
                                        assessment_bits = []
                                        if assessment.get("evidence_count") is not None:
                                            assessment_bits.append(f"{assessment.get('evidence_count')} evidência(s)")
                                        if assessment.get("score") is not None:
                                            assessment_bits.append(f"nota {float(assessment['score']):.1f}/10")
                                        if assessment.get("confidence") is not None:
                                            assessment_bits.append(f"confiança {float(assessment['confidence']):.2f}")
                                        st.markdown(f"- **Avaliação {category}**" + (" · " + " · ".join(assessment_bits) if assessment_bits else ""))
                                        scope_labels = assessment_scope_labels(assessment, version)
                                        st.caption(" · ".join(scope_labels))
                                        if assessment.get("assessor_notes"):
                                            st.caption(assessment.get("assessor_notes"))

                                version_observations = observations_by_version.get(version.get("id"), [])
                                if version_observations:
                                    for observation in version_observations:
                                        source = source_by_id.get(observation.get("evidence_source_id"), {})
                                        claim = observation.get("claim") or observation.get("observation") or "Observação sem descrição textual."
                                        source_name = source.get("author_or_community") or source.get("title") or source.get("source_name") or "Fonte não identificada"
                                        source_date = str(source.get("published_at") or source.get("captured_at") or "Data não informada")[:10]
                                        evidence_meta = " · ".join(str(value) for value in (observation.get("category"), observation.get("evidence_level"), observation.get("sentiment")) if value)
                                        st.markdown(f"- {source_name} · {source_date}" + (f" · {evidence_meta}" if evidence_meta else ""))
                                        st.caption(claim)
                                        if source.get("url"):
                                            st.markdown(f"[Abrir publicação original]({source['url']})")
                                else:
                                    st.caption("Sem observações vinculadas a esta versão.")

                            direct_sources = []
                            direct_seen = set()
                            for link in links_by_watch.get(watch.get("watch_id"), []):
                                source = source_by_id.get(link.get("evidence_source_id"), {})
                                source_key = source_dedup_key(source)
                                if source_key in direct_seen or not (source.get("url") or source.get("title") or source.get("source_name")):
                                    continue
                                direct_seen.add(source_key)
                                direct_sources.append((link, source))
                            if direct_sources:
                                st.markdown("**Fontes relacionadas à referência (contexto geral)**")
                                st.caption("Estas fontes estão ligadas à referência, mas não são atribuídas automaticamente a uma fábrica.")
                                for link, source in direct_sources:
                                    source_name = source.get("author_or_community") or source.get("title") or source.get("source_name") or "Fonte"
                                    source_date = str(source.get("published_at") or source.get("captured_at") or "Data não informada")[:10]
                                    st.markdown(f"- {source_name} · {source_date} · {link.get('link_status') or 'status não informado'}")
                                    if link.get("relevance_note"):
                                        st.caption(link.get("relevance_note"))
                                    if source.get("url"):
                                        st.markdown(f"[Abrir fonte]({source['url']})")


if selected_brand:
    # Renderização sob demanda: somente a seção selecionada é construída.
    st.markdown("### Classificações principais")
    main_section = st.radio(
        "Explore as classificações",
        ["🏆 NWBIG", "💎 Super Rep", "🔹 Réplica"],
        horizontal=True,
        key="main_section",
        label_visibility="collapsed",
    )
    other_section = st.selectbox(
        "Outras áreas do Intelligence",
        ["Classificações principais", "⌚ Catálogo", "🏭 Fábricas", "⚖️ Comparar referência", "💰 Genuínos e preços", "📚 Evidências", "🔎 Procedência e alertas", "🧠 Inteligência editorial", "📡 Monitoramento"],
        key="other_section",
    )
    app_section = main_section if other_section == "Classificações principais" else other_section

    def render_classified_references(tier, key_prefix):
        st.subheader("Referências " + ("Réplica — sem classificação NWBIG/Super Rep" if tier == "Replica" else tier))
        if tier == "Replica":
            st.caption("Aba residual do catálogo: referências sem classificação NWBIG ou Super Rep validada. A inclusão aqui não confirma a existência de uma réplica comercial nem identifica uma fábrica.")
        else:
            st.caption("Exibição de recomendações NWBIG e Super Rep registradas no catálogo. Menções antigas também são mantidas, com crédito à fonte e à fábrica associada; cada anotação representa a posição daquela fonte, não um consenso universal.")
        if selected_brand:
            chosen_brand = selected_brand
            st.caption(f"Marca selecionada: {chosen_brand} · use ← Todas as marcas para trocar")
        else:
            brand_choices = ["Todas"] + sorted({str(w.get("brand")) for w in watches if w.get("brand")})
            chosen_brand = st.selectbox("Marca", brand_choices, key=key_prefix + "_brand")
        classified = []
        for watch in watches:
            classification, best_factory = reference_intelligence_by_watch.get(watch.get("watch_id"), ("Não classificado", None))
            if tier in classification.split(" · ") and (chosen_brand == "Todas" or watch.get("brand") == chosen_brand):
                classified.append((watch, best_factory))
        classified.sort(key=lambda item: (str(item[0].get("brand") or ""), str(item[0].get("reference") or "")))
        st.metric("Referências exibidas", len(classified))
        if not classified:
            st.info("Ainda não há referências nesta categoria.")
        for watch, best_factory in classified:
            with st.container(border=True):
                col_image, col_info = st.columns([1, 2.5])
                with col_image:
                    if watch.get("primary_image"):
                        st.image(watch["primary_image"], use_container_width=True)
                    else:
                        st.markdown("⌚")
                with col_info:
                    st.markdown(f"**{watch.get('brand') or ''} · {watch.get('model') or ''}**")
                    st.markdown(f"**Referência {watch.get('reference') or 'não informada'}**")
                    all_classifications, _ = reference_intelligence_by_watch.get(
                        watch.get("watch_id"), ("Não classificado", None)
                    )
                    other_tiers = [
                        label for label in ("NWBIG", "Super Rep")
                        if label != tier and label in all_classifications.split(" · ")
                    ]
                    if other_tiers:
                        st.caption(
                            "Também possui anotação em: " + " · ".join(other_tiers)
                            + ". As recomendações e fábricas são apresentadas separadamente por fonte."
                        )
                    evidence_rows = []
                    # Deduplicar a fonte dentro de cada fábrica/versão, nunca entre
                    # fábricas diferentes: a mesma publicação pode recomendar mais
                    # de uma fábrica e precisa manter os dois créditos.
                    evidence_seen_keys = set()
                    assessment_rows = []
                    for version in versions_by_watch.get(watch.get("watch_id"), []):
                        version_assessments = []
                        if tier in ("NWBIG", "Super Rep"):
                            for assessment in assessments_by_version.get(version.get("id"), []):
                                category = str(assessment.get("category") or "").strip().casefold().replace(" ", "_")
                                try:
                                    evidence_count = int(assessment.get("evidence_count") or 0)
                                except (TypeError, ValueError):
                                    evidence_count = 0
                                if category == tier.casefold().replace(" ", "_") and evidence_count > 0:
                                    version_assessments.append(assessment)
                        if version_assessments:
                            factory = factory_by_id.get(version.get("factory_id"), {})
                            for assessment in version_assessments:
                                assessment_rows.append((
                                    assessment,
                                    factory.get("name") or "Fábrica não informada",
                                    version.get("version_label") or "Versão não especificada",
                                    version.get("id")
                                ))
                        for obs in observations_by_version.get(version.get("id"), []):
                            src = source_by_id.get(obs.get("evidence_source_id"), {})
                            # Mostrar apenas fontes realmente associadas à versão
                            # desta fábrica. Evita atribuir à recomendação NWBIG/
                            # Super Rep links genéricos de catálogo do relógio.
                            if not (src.get("url") or src.get("title")):
                                continue
                            source_key = (version.get("factory_id"), source_dedup_key(src))
                            if source_key in evidence_seen_keys:
                                continue
                            evidence_seen_keys.add(source_key)
                            factory = factory_by_id.get(version.get("factory_id"), {})
                            evidence_rows.append((
                                obs, src, factory.get("name") or "Fábrica não informada",
                                version.get("version_label") or "Versão não especificada"
                            ))
                    for assessment, factory_name, version_label, version_id in assessment_rows:
                        details = []
                        if assessment.get("confidence") is not None:
                            details.append(f"confiança {float(assessment['confidence']):.2f}")
                        if assessment.get("score") is not None:
                            details.append(f"nota {float(assessment['score']):.1f}/10")
                        suffix = " · " + " · ".join(details) if details else ""
                        st.markdown(f"- **Anotação {tier} — {factory_name}** · {version_label}{suffix}")
                        scope_version = version_by_id.get(version_id, {})
                        st.caption(" · ".join(assessment_scope_labels(assessment, scope_version)))
                        if assessment.get("assessor_notes"):
                            st.caption(assessment.get("assessor_notes"))
                        linked_source_available = any(
                            (source_by_id.get(obs.get("evidence_source_id"), {}).get("url")
                             or source_by_id.get(obs.get("evidence_source_id"), {}).get("title"))
                            for obs in observations_by_version.get(version_id, [])
                        )
                        if not linked_source_available:
                            st.caption(
                                "Crédito da recomendação preservado na nota editorial acima; "
                                "o link individual da publicação ainda não está associado a esta versão."
                            )
                    displayed_sources = set()
                    for obs, src, factory_name, version_label in evidence_rows:
                        source_name = src.get("author_or_community") or src.get("title") or "Fonte comunitária"
                        date_text = str(src.get("published_at") or src.get("captured_at") or "Data não informada")[:10]
                        claim = obs.get("claim") or obs.get("observation") or "Avaliação registrada sem descrição textual."
                        st.markdown(f"- **{factory_name}** · {version_label} · {source_name} · {date_text}  \n  {claim}")
                        if src.get("url"):
                            st.markdown(f"  [Abrir fonte]({src['url']})")
                        displayed_sources.add(source_dedup_key(src))
                    # Fontes ligadas diretamente à referência são exibidas como
                    # contexto geral. Não são atribuídas a uma fábrica específica.
                    direct_source_rows = []
                    direct_source_seen = set()
                    for link in links_by_watch.get(watch.get("watch_id"), []):
                        src = source_by_id.get(link.get("evidence_source_id"), {})
                        if not (src.get("url") or src.get("title")):
                            continue
                        source_key = source_dedup_key(src)
                        if source_key in direct_source_seen or source_key in displayed_sources:
                            continue
                        direct_source_seen.add(source_key)
                        direct_source_rows.append((link, src))
                    if direct_source_rows:
                        st.markdown("**Fontes relacionadas à referência (contexto geral; não atribuídas a uma fábrica específica)**")
                        for link, src in direct_source_rows[:8]:
                            source_name = src.get("author_or_community") or src.get("title") or "Fonte comunitária"
                            date_text = str(src.get("published_at") or src.get("captured_at") or "Data não informada")[:10]
                            status_text = link.get("link_status") or "status não informado"
                            relevance = link.get("relevance_note") or src.get("title") or ""
                            st.markdown(f"- {source_name} · {date_text} · {status_text}")
                            if relevance:
                                st.caption(relevance)
                            if src.get("url"):
                                st.markdown(f"  [Abrir publicação]({src['url']})")
                        if len(direct_source_rows) > 8:
                            st.caption(f"Mais {len(direct_source_rows) - 8} fontes relacionadas disponíveis no painel de evidências.")
                    # Quando não há observação ligada à versão, a anotação
                    # editorial permanece visível em assessor_notes acima; não
                    # acrescentamos fontes genéricas da referência como se fossem
                    # a origem daquela recomendação.
                    if not assessment_rows and not evidence_rows and not displayed_sources:
                        st.caption("Sem fonte acessível e editorialmente confirmada para exibir.")

    if app_section == "🏆 NWBIG":
        render_classified_references("NWBIG", "nwbig_tab")
    elif app_section == "💎 Super Rep":
        render_classified_references("Super Rep", "superrep_tab")
    elif app_section == "🔹 Réplica":
        render_classified_references("Replica", "replica_tab")

    if app_section == "⌚ Catálogo":
        st.subheader("Catálogo de relógios")
        c1, c2, c3, c4 = st.columns([2, 1, 1, 1])
        with c1:
            search = st.text_input("Pesquisar marca, modelo, coleção, movimento ou referência", placeholder="Ex.: Submariner, Nautilus, 126610LN", key="catalog_search")
        with c2:
            brand_options = ["Todas"] + sorted({w.get("brand", "") for w in watches if w.get("brand")})
            selected_brand = st.selectbox("Marca", brand_options)
        with c3:
            collection_options = ["Todas"] + sorted({w.get("collection", "") for w in watches if w.get("collection")})
            selected_collection = st.selectbox("Coleção", collection_options)
        with c4:
            image_filter = st.selectbox("Imagem", ["Todas", "Com imagem", "Sem imagem"])
        filtered = watches
        if selected_brand != "Todas":
            filtered = [w for w in filtered if w.get("brand") == selected_brand]
        if selected_collection != "Todas":
            filtered = [w for w in filtered if w.get("collection") == selected_collection]
        if image_filter == "Com imagem":
            filtered = [w for w in filtered if w.get("primary_image")]
        elif image_filter == "Sem imagem":
            filtered = [w for w in filtered if not w.get("primary_image")]
        if search:
            term = search.casefold()
            searchable_fields = ("brand", "model", "reference", "collection", "movement", "description")
            filtered = [w for w in filtered if term in " ".join(str(w.get(k) or "") for k in searchable_fields).casefold()]
        sort_mode = st.selectbox("Ordenar resultados", ["Marca e referência", "Marca e modelo", "Referência (A–Z)"])
        if sort_mode == "Marca e modelo":
            filtered = sorted(filtered, key=lambda w: (str(w.get("brand") or ""), str(w.get("model") or ""), str(w.get("reference") or "")))
        elif sort_mode == "Referência (A–Z)":
            filtered = sorted(filtered, key=lambda w: str(w.get("reference") or ""))
        else:
            filtered = sorted(filtered, key=lambda w: (str(w.get("brand") or ""), str(w.get("reference") or "")))
        total_filtered = len(filtered)
        page_size = 36
        total_pages = max(1, (total_filtered + page_size - 1) // page_size)
        page = st.number_input("Página", min_value=1, max_value=total_pages, value=1, step=1, key="catalog_page")
        start = (int(page) - 1) * page_size
        page_items = filtered[start:start + page_size]
        st.caption(f"{total_filtered} referências encontradas · página {int(page)} de {total_pages} · exibindo {len(page_items)}")
        st.markdown("### Catálogo de referências")
        st.caption("Pesquisa textual compacta. As fotografias aparecem somente dentro da navegação por marca e modelo.")
        image_count = sum(1 for w in filtered if w.get("primary_image"))
        st.caption(f"{image_count} referências com imagem · {total_filtered - image_count} aguardando imagem")
        compact_rows = [{
            "Marca": watch.get("brand") or "",
            "Modelo": watch.get("model") or "",
            "Referência": watch.get("reference") or "",
            "Coleção": watch.get("collection") or "",
            "Movimento": watch.get("movement") or "",
            "Diâmetro": f"{watch['diameter_mm']} mm" if watch.get("diameter_mm") is not None else "",
            "Ano": watch.get("release_year") or "",
            "Status": watch.get("nwbig_status") or "Não avaliado",
        } for watch in page_items]
        st.dataframe(compact_rows, use_container_width=True, hide_index=True)
        st.caption("Abra uma marca na página principal para visualizar as fotos dentro dos cartões de suas referências.")

    if app_section == "🏭 Fábricas":
        st.subheader("Diretório de fábricas")
        st.info("Os nomes e avaliações só serão exibidos quando houver registros e fontes. Nenhuma classificação é presumida.")
        if factories_error or versions_error or aliases_error:
            st.warning(f"Falha ao consultar dados: {factories_error or versions_error or aliases_error}")
        elif not factories:
            st.warning("Ainda não há fábricas cadastradas. A estrutura está pronta para receber dados documentados.")
        else:
            for factory in factories:
                related = [v for v in versions if v.get("factory_id") == factory.get("id")]
                with st.expander(f"{factory.get('name', 'Fábrica')} · {len(related)} referência(s)/versão(ões)"):
                    st.write(f"**Situação:** {factory.get('status', 'unknown')}")
                    st.write(f"**Confiança na identidade:** {factory.get('identity_confidence', 'unverified')}")
                    if factory.get("notes"):
                        st.write(factory["notes"])
                    factory_aliases = aliases_by_factory.get(factory.get("id"), [])
                    if factory_aliases:
                        st.write("**Aliases registrados:**")
                        for alias in factory_aliases:
                            details = " · confiança: " + str(alias.get("confidence", "unverified"))
                            if alias.get("source_name"):
                                details += " · fonte: " + str(alias.get("source_name"))
                            st.markdown("- " + str(alias.get("alias")) + details)
                    else:
                        st.caption("Nenhum alias documentado.")
                    if related:
                        for version in related:
                            watch = watch_by_id.get(version.get("watch_id"), {})
                            st.markdown(
                                f"- **{watch.get('brand', 'Marca?')} {watch.get('model', '')}** "
                                f"({watch.get('reference', 'referência?')}) — "
                                f"versão: {version.get('version_label') or 'não informada'}; "
                                f"estado: {version.get('status', 'unknown')}"
                            )

    if app_section == "⚖️ Comparar referência":
        st.subheader("Comparação por referência exata")
        if not watches:
            st.info("Cadastre referências no catálogo para habilitar a comparação.")
        else:
            labels = {
                f"{w.get('brand', '')} · {w.get('model', '')} · {w.get('reference', '')}": w
                for w in watches
            }
            selected_label = st.selectbox("Selecione a referência", list(labels))
            selected_watch = labels[selected_label]
            matching_versions = [v for v in versions if v.get("watch_id") == selected_watch.get("watch_id")]
            st.markdown(f"### {selected_watch.get('brand')} {selected_watch.get('model')}")
            st.caption(f"Referência genuína: {selected_watch.get('reference')}")
            if matching_versions:
                st.markdown("#### Matriz comparativa por componente")
                st.caption("Resumo editorial dos relatos cadastrados por fábrica. A contagem de origens é apenas indicativa: comunidades, autores e domínios podem se sobrepor e não comprovam independência. Sentimento não comprova qualidade.")
                component_matrix = [("case", "Caixa"), ("dial", "Mostrador"), ("bezel", "Bezel"), ("crystal", "Cristal"), ("bracelet", "Pulseira"), ("movement", "Movimento")]
                matrix_rows = []
                for component_key, component_label in component_matrix:
                    row = {"Componente": component_label}
                    for matrix_version in matching_versions:
                        matrix_factory = factory_by_id.get(matrix_version.get("factory_id"), {})
                        factory_label = matrix_factory.get("name") or "Fábrica não identificada"
                        component_items = [item for item in observations if item.get("factory_model_version_id") == matrix_version.get("id") and item.get("category") == component_key]
                        positive = sum(1 for item in component_items if item.get("sentiment") == "positive")
                        negative = sum(1 for item in component_items if item.get("sentiment") == "negative")
                        mixed = sum(1 for item in component_items if item.get("sentiment") == "mixed")
                        neutral = sum(1 for item in component_items if item.get("sentiment") == "neutral" or not item.get("sentiment"))
                        origins = {source_origin(source_by_id.get(item.get("evidence_source_id"), {})) for item in component_items}
                        origins.discard(None)
                        summary = "Sem registros" if not component_items else f"+{positive} / -{negative} / ±{mixed} / neutros {neutral}; {len(component_items)} relatos; {len(origins)} origem(ns) declarada(s)"
                        row[factory_label] = summary
                    matrix_rows.append(row)
                st.dataframe(matrix_rows, use_container_width=True, hide_index=True)
                st.markdown("**Critério de confiança editorial**")
                st.caption("Baixa: relatos isolados, comunitários ou atribuição não verificada. Média: múltiplos relatos coerentes de origens realmente distintas, com referência e componente identificados. Alta: evidência técnica/documental verificável e corroborada de forma independente. A confiança não é calculada automaticamente enquanto as fontes não forem auditadas.")
                st.markdown("**Relações editoriais entre fontes**")
                if source_relationships_error:
                    st.warning(f"Não foi possível carregar relações entre fontes: {source_relationships_error}")
                else:
                    source_ids_for_watch = {item.get("evidence_source_id") for item in observations if item.get("factory_model_version_id") in {v.get("id") for v in matching_versions} and item.get("evidence_source_id")}
                    source_ids_for_watch.update(link.get("evidence_source_id") for link in links_by_watch.get(selected_watch.get("watch_id"), []) if link.get("evidence_source_id"))
                    related_source_edges = [rel for rel in evidence_source_relationships if rel.get("source_id") in source_ids_for_watch or rel.get("related_source_id") in source_ids_for_watch]
                    if not related_source_edges:
                        st.caption("Nenhuma relação de duplicidade, republicação ou independência foi revisada para estas fontes. A independência permanece não confirmada.")
                    else:
                        for rel in related_source_edges:
                            source_a = source_by_id.get(rel.get("source_id"), {})
                            source_b = source_by_id.get(rel.get("related_source_id"), {})
                            st.write(f"**{source_a.get('title', 'Fonte A')}** ↔ **{source_b.get('title', 'Fonte B')}**")
                            st.caption(f"Relação: {rel.get('relationship_type')} · Revisão: {rel.get('review_status')} · {rel.get('rationale') or 'Sem justificativa editorial.'}")
                st.markdown("**Detalhamento por componente**")
                for component_key, component_label in component_matrix:
                    with st.expander(component_label):
                        found = False
                        for matrix_version in matching_versions:
                            matrix_factory = factory_by_id.get(matrix_version.get("factory_id"), {})
                            component_items = [item for item in observations if item.get("factory_model_version_id") == matrix_version.get("id") and item.get("category") == component_key]
                            if component_items:
                                found = True
                                st.markdown(f"**{matrix_factory.get('name', 'Fábrica não identificada')}**")
                                for item in component_items:
                                    src = source_by_id.get(item.get("evidence_source_id"), {})
                                    st.write(item.get("claim") or "Observação sem descrição.")
                                    st.caption(f"Sentimento: {item.get('sentiment', 'não informado')} · Nível: {item.get('evidence_level', 'não informado')} · Fonte: {src.get('title', 'não identificada')}")
                                    if src.get("url"):
                                        st.markdown(f"[Abrir fonte]({src['url']})")
                        if not found:
                            st.caption("Nenhuma observação cadastrada para este componente.")

            linked_evidence = links_by_watch.get(selected_watch.get("watch_id"), [])
            st.markdown("#### Evidências vinculadas diretamente à referência")
            if links_error:
                st.warning(f"Não foi possível carregar os vínculos de evidência: {links_error}")
            elif not linked_evidence:
                st.info("Nenhuma fonte foi vinculada diretamente a esta referência.")
            else:
                for link in linked_evidence:
                    src = source_by_id.get(link.get("evidence_source_id"), {})
                    with st.container(border=True):
                        st.markdown(f"**{src.get(chr(116)+chr(105)+chr(116)+chr(108)+chr(101)) or src.get(chr(115)+chr(111)+chr(117)+chr(114)+chr(99)+chr(101)+chr(95)+chr(110)+chr(97)+chr(109)+chr(101)) or 'Fonte sem título'}**")
                        st.caption(f"Status editorial: {link.get('link_status', 'needs_review')} · Tipo: {src.get('source_type', 'não informado')} · Confiabilidade: {src.get('reliability_level', 'não avaliada')}")
                        st.write(link.get("relevance_note") or "Sem nota editorial.")
                        if src.get("url"):
                            st.markdown(f"[Abrir fonte original]({src['url']})")
            if not matching_versions:
                st.warning("Ainda não existem versões de fábricas documentadas para esta referência. Não há base para declarar uma vencedora.")
            else:
                for version in matching_versions:
                    factory = factory_by_id.get(version.get("factory_id"), {})
                    version_observations = [o for o in observations if o.get("factory_model_version_id") == version.get("id")]
                    version_scores = [a for a in assessments if a.get("factory_model_version_id") == version.get("id")]
                    with st.container(border=True):
                        st.subheader(factory.get("name", "Fábrica não identificada"))
                        st.caption(f"Versão: {version.get('version_label') or 'não informada'} · Estado: {version.get('status', 'unknown')} · Identidade: {factory.get('identity_confidence', 'unverified')}")
                        if factory.get("identity_confidence") in ("unverified", "disputed") or version.get("status") == "unknown":
                            st.info("Identificação comunitária não verificada. O nome da fábrica e a versão são rótulos reportados nas fontes, não comprovação independente de procedência ou produção atual.")
                        st.write(f"**Observações registradas:** {len(version_observations)}")

                        st.markdown("#### Inteligência por componente")
                        st.caption("Cada componente é apresentado separadamente. A ausência de registros significa falta de evidência cadastrada, não defeito ou inferioridade.")
                        component_labels = {
                            "case": "Caixa e acabamento",
                            "dial": "Mostrador e impressão",
                            "bezel": "Bezel e inserto",
                            "crystal": "Cristal e antirreflexo",
                            "bracelet": "Pulseira e fecho",
                            "movement": "Movimento e funcionamento",
                            "hands": "Ponteiros",
                            "finishing": "Acabamento geral",
                            "qc": "Controle de qualidade",
                            "consistency": "Consistência entre unidades",
                            "service": "Serviço e manutenção",
                            "other": "Outros aspectos",
                        }
                        core_components = ["case", "dial", "bezel", "crystal", "bracelet", "movement"]
                        component_columns = st.columns(3)
                        for component_index, component_key in enumerate(core_components):
                            component_observations = [o for o in version_observations if o.get("category") == component_key]
                            with component_columns[component_index % 3]:
                                with st.container(border=True):
                                    st.markdown(f"**{component_labels[component_key]}**")
                                    st.metric("Registros", len(component_observations))
                                    if not component_observations:
                                        st.caption("Sem evidência cadastrada.")
                                    else:
                                        for component_obs in component_observations:
                                            component_source = source_by_id.get(component_obs.get("evidence_source_id"), {})
                                            st.write(component_obs.get("claim") or "Observação sem descrição.")
                                            st.caption(
                                                f"Relato: {component_obs.get('evidence_level', 'não informado')} · "
                                                f"Sentimento: {component_obs.get('sentiment', 'não informado')}"
                                            )
                                            if component_source.get("title"):
                                                st.caption(f"Fonte: {component_source.get('title')}")
                                            if component_source.get("url"):
                                                st.markdown(f"[Abrir evidência]({component_source['url']})")

                        st.markdown("**Linha do tempo documentada**")
                        first_seen = version.get("first_seen_at")
                        last_seen = version.get("last_seen_at")
                        if first_seen or last_seen:
                            st.caption(f"Primeiro registro informado: {first_seen or 'não documentado'} · Último registro informado: {last_seen or 'não documentado'}")
                        else:
                            st.caption("Datas de primeira e última aparição ainda não foram documentadas.")
                        timeline_items = []
                        for obs in version_observations:
                            src = source_by_id.get(obs.get("evidence_source_id"), {})
                            event_date = obs.get("observed_at") or src.get("published_at")
                            timeline_items.append({
                                "Data do evento": event_date or "Data não confirmada",
                                "Categoria": obs.get("category") or "não informada",
                                "Observação": obs.get("claim") or "",
                                "Fonte": src.get("title") or "Fonte sem título",
                                "URL": src.get("url") or "",
                            })
                        timeline_items.sort(key=lambda item: item["Data do evento"] if item["Data do evento"] != "Data não confirmada" else "9999", reverse=True)
                        if timeline_items:
                            st.dataframe(timeline_items, use_container_width=True, hide_index=True)
                        else:
                            st.info("Ainda não há eventos documentados para esta versão.")

                        st.markdown("**Relações entre evidências**")
                        if relationships_error:
                            st.warning(f"Não foi possível carregar relações entre observações: {relationships_error}")
                        else:
                            version_observation_ids = {o.get("id") for o in version_observations}
                            related_links = [
                                rel for rel in observation_relationships
                                if rel.get("observation_id") in version_observation_ids
                                or rel.get("related_observation_id") in version_observation_ids
                            ]
                            if not related_links:
                                st.caption("Nenhuma relação editorial foi registrada entre observações desta versão.")
                            else:
                                for rel in related_links:
                                    left = observation_by_id.get(rel.get("observation_id"), {})
                                    right = observation_by_id.get(rel.get("related_observation_id"), {})
                                    left_source = source_by_id.get(left.get("evidence_source_id"), {})
                                    right_source = source_by_id.get(right.get("evidence_source_id"), {})
                                    with st.container(border=True):
                                        st.caption(f"Relação: {rel.get('relationship_type')} · Revisão: {rel.get('review_status')}")
                                        st.write(f"**Observação A:** {left.get('claim') or 'Não disponível'}")
                                        if left_source.get("title"):
                                            st.caption(f"Fonte A: {left_source.get('title')}")
                                        st.write(f"**Observação B:** {right.get('claim') or 'Não disponível'}")
                                        if right_source.get("title"):
                                            st.caption(f"Fonte B: {right_source.get('title')}")
                                        st.write(f"Justificativa editorial: {rel.get('rationale') or 'Não informada'}")

                        if version_scores:
                            eligible_scores = []
                            withheld_scores = []
                            for assessment in version_scores:
                                eligible, count, origin_count, has_firsthand = category_evidence_gate(version.get("id"), assessment.get("category"))
                                if eligible:
                                    eligible_scores.append({
                                        "Categoria": assessment.get("category"),
                                        "Nota": assessment.get("score"),
                                        "Confiança": assessment.get("confidence"),
                                        "Evidências observadas": count,
                                        "Origens distintas": origin_count,
                                        "Avaliado em": assessment.get("assessed_at"),
                                    })
                                else:
                                    withheld_scores.append(
                                        str(assessment.get("category")) + ": sem fonte vinculada ("
                                        + str(count) + " observação(ões), " + str(origin_count) + " origem(ns))"
                                    )
                            if eligible_scores:
                                st.markdown("**Avaliações com pelo menos uma fonte vinculada**")
                                st.dataframe(eligible_scores, use_container_width=True, hide_index=True)
                            if withheld_scores:
                                st.warning("Avaliação não exibida como resultado comparativo: o mínimo de evidência não foi atingido.\n\n" + "\n".join("- " + item for item in withheld_scores))
                        else:
                            st.caption("Sem notas técnicas registradas.")
                        for obs in version_observations:
                            src = source_by_id.get(obs.get("evidence_source_id"), {})
                            st.markdown(f"- **{obs.get('category')} · {obs.get('sentiment')}** — {obs.get('claim')}")
                            if src.get("url"):
                                st.markdown(f"  Fonte: [{src.get('title') or src.get('source_name') or 'Abrir fonte'}]({src['url']})")
                            elif src.get("title"):
                                st.caption(f"Fonte: {src['title']}")

    if app_section == "💰 Genuínos e preços":
        st.subheader("Preço de referência do relógio genuíno")
        st.caption("Valores observados em fontes identificadas. Preço pedido, preço de venda e preço oficial são categorias distintas.")
        if prices_error:
            st.warning(f"Não foi possível consultar preços: {prices_error}")
        elif not genuine_prices:
            st.info("Ainda não há preços cadastrados. Nenhum valor estimado será inventado.")
        else:
            price_rows = []
            for p in genuine_prices:
                watch = watch_by_id.get(p.get("watch_id"), {})
                price_rows.append({
                    "Marca": watch.get("brand", ""),
                    "Modelo": watch.get("model", ""),
                    "Referência": watch.get("reference", ""),
                    "Valor": p.get("price"),
                    "Moeda": p.get("currency"),
                    "Tipo": p.get("price_type"),
                    "Condição": p.get("condition"),
                    "Região": p.get("market_region"),
                    "Data observada": p.get("observed_at"),
                    "Fonte": p.get("source_name"),
                    "Link": p.get("source_url"),
                })
            st.dataframe(price_rows, use_container_width=True, hide_index=True)
            st.caption("Conversões cambiais não são gravadas como preço original; serão exibidas apenas quando houver taxa e data de referência confiáveis.")

    if app_section == "📚 Evidências":
        st.subheader("Biblioteca de evidências")
        st.caption("Fontes comunitárias são material de pesquisa, não autenticação nem comprovação independente de procedência.")
        if sources_error or observations_error or links_error:
            st.warning(f"Falha ao consultar evidências: {sources_error or observations_error or links_error}")
        elif not sources:
            st.info("Nenhuma fonte cadastrada ainda.")
        else:
            source_types = ["Todos"] + sorted({s.get("source_type", "other") for s in sources})
            reliability_types = ["Todos"] + sorted({s.get("reliability_level", "unassessed") for s in sources})
            audit_types = ["Todos"] + sorted({s.get("audit_status", "not_checked") for s in sources})
            fc1, fc2, fc3 = st.columns(3)
            with fc1:
                selected_source_type = st.selectbox("Tipo de fonte", source_types, key="evidence_type_filter")
            with fc2:
                selected_reliability = st.selectbox("Confiabilidade cadastrada", reliability_types, key="evidence_reliability_filter")
            with fc3:
                selected_audit = st.selectbox("Auditoria editorial", audit_types, key="evidence_audit_filter")
            filtered_sources = sources
            if selected_source_type != "Todos":
                filtered_sources = [s for s in filtered_sources if s.get("source_type", "other") == selected_source_type]
            if selected_reliability != "Todos":
                filtered_sources = [s for s in filtered_sources if s.get("reliability_level", "unassessed") == selected_reliability]
            if selected_audit != "Todos":
                filtered_sources = [s for s in filtered_sources if s.get("audit_status", "not_checked") == selected_audit]
            audit_counts = {
                status: sum(1 for s in sources if s.get("audit_status", "not_checked") == status)
                for status in ("not_checked", "accessible", "inaccessible", "mismatch")
            }
            st.caption(
                f"Exibindo {len(filtered_sources)} de {len(sources)} fontes · "
                f"Auditadas e acessíveis: {audit_counts['accessible']} · "
                f"Pendentes: {audit_counts['not_checked']} · "
                f"Inacessíveis: {audit_counts['inaccessible']} · "
                f"Incompatíveis: {audit_counts['mismatch']}"
            )
            relationship_types = ("duplicate", "repost", "same_discussion", "independent", "contextual")
            relationship_counts = {
                kind: sum(1 for rel in evidence_source_relationships if rel.get("relationship_type") == kind and rel.get("review_status") == "confirmed_editorial")
                for kind in relationship_types
            } if not source_relationships_error else {}
            if source_relationships_error:
                st.warning(f"Relações entre fontes indisponíveis: {source_relationships_error}")
            else:
                confirmed_edges = sum(relationship_counts.values())
                st.caption(
                    f"Relações editoriais confirmadas: {confirmed_edges} · "
                    f"Duplicadas: {relationship_counts['duplicate']} · "
                    f"Republicações: {relationship_counts['repost']} · "
                    f"Mesma discussão: {relationship_counts['same_discussion']} · "
                    f"Independentes: {relationship_counts['independent']}"
                )
                st.info("Fontes sem relação editorial confirmada não são consideradas independentes automaticamente.")
            audit_labels = {
                "not_checked": "Não auditada",
                "accessible": "Acessível e conferida",
                "inaccessible": "Acesso indisponível",
                "mismatch": "Conteúdo incompatível",
            }
            for source in filtered_sources:
                with st.container(border=True):
                    st.markdown(f"**{source.get('title', 'Fonte sem título')}**")
                    st.caption(f"{source.get('source_type', 'other')} · Confiabilidade: {source.get('reliability_level', 'unassessed')} · Auditoria: {audit_labels.get(source.get('audit_status', 'not_checked'), 'Não auditada')} · Publicado: {source.get('published_at') or 'data não informada'}")
                    if source.get("author_or_community"):
                        st.write(f"Comunidade/autor: {source['author_or_community']}")
                    if source.get("notes"):
                        st.write(source["notes"])
                    if source.get("audit_notes"):
                        st.info(source["audit_notes"])
                    if source.get("audited_at"):
                        st.caption(f"Última auditoria: {source['audited_at']}")
                    if source.get("url"):
                        st.markdown(f"[Abrir fonte original]({source['url']})")
                    related = observations_by_source.get(source.get("id"), [])
                    reference_links = links_by_source.get(source.get("id"), [])
                    st.caption(f"{len(related)} observação(ões) de fábrica · {len(reference_links)} vínculo(s) direto(s) com referência(s)")
                    source_relations = source_relationships_by_source.get(source.get("id"), [])
                    if source_relations:
                        st.markdown("**Relações editoriais desta fonte**")
                        for rel in source_relations:
                            other_id = rel.get("related_source_id") if rel.get("source_id") == source.get("id") else rel.get("source_id")
                            other = source_by_id.get(other_id, {})
                            st.caption(
                                f"{rel.get('relationship_type')} · {rel.get('review_status')} · "
                                f"{other.get('title', 'Fonte relacionada')}"
                            )
                            if rel.get("rationale"):
                                st.write(rel.get("rationale"))
                    else:
                        st.caption("Independência editorial ainda não revisada.")
                    for link in reference_links:
                        watch = watch_by_id.get(link.get("watch_id"), {})
                        st.markdown(f"- Referência: **{watch.get('brand', '')} {watch.get('model', '')} ({watch.get('reference', 'não informada')})** · revisão editorial: {link.get('link_status', 'needs_review')}")

    if app_section == "🔎 Procedência e alertas":
        st.subheader("Procedência, histórico e alertas")
        st.caption("Este painel separa rótulos usados pela comunidade de identidades comprovadas. Alertas indicam lacunas documentais, não provam fraude.")

        st.markdown("### Cobertura documental por referência")
        coverage_rows = []
        for watch in watches:
            watch_id = watch.get("watch_id")
            watch_versions = versions_by_watch.get(watch_id, [])
            watch_version_ids = {v.get("id") for v in watch_versions}
            watch_observations = [o for o in observations if o.get("factory_model_version_id") in watch_version_ids]
            direct_links = links_by_watch.get(watch_id, [])
            source_ids = {
                o.get("evidence_source_id") for o in watch_observations if o.get("evidence_source_id")
            } | {
                link.get("evidence_source_id") for link in direct_links if link.get("evidence_source_id")
            }
            if watch_versions or direct_links or watch_observations:
                coverage_rows.append({
                    "Marca": watch.get("brand", ""),
                    "Modelo": watch.get("model", ""),
                    "Referência": watch.get("reference", ""),
                    "Fábricas reportadas": len({v.get("factory_id") for v in watch_versions if v.get("factory_id")}),
                    "Registros de versão": len(watch_versions),
                    "Observações": len(watch_observations),
                    "Fontes distintas": len(source_ids),
                    "Vínculos diretos": len(direct_links),
                })
        if coverage_rows:
            st.dataframe(coverage_rows, use_container_width=True, hide_index=True)
        else:
            st.info("Ainda não há referências com cobertura documental.")

        alert_rows = []
        for version in versions:
            factory = factory_by_id.get(version.get("factory_id"), {})
            watch = watch_by_id.get(version.get("watch_id"), {})
            version_obs = observations_by_version.get(version.get("id"), [])
            linked_sources = {o.get("evidence_source_id") for o in version_obs if o.get("evidence_source_id")}
            identity = factory.get("identity_confidence", "unverified")
            if identity in ("unverified", "disputed"):
                alert_rows.append({
                    "Nível": "Atenção",
                    "Referência": watch.get("reference", "não informada"),
                    "Fábrica reportada": factory.get("name", "não identificada"),
                    "Alerta": "Identidade/procedência não verificada",
                    "Detalhe": "O nome aparece nas fontes, mas não há confirmação independente."
                })
            if version.get("status") == "unknown":
                alert_rows.append({
                    "Nível": "Atenção",
                    "Referência": watch.get("reference", "não informada"),
                    "Fábrica reportada": factory.get("name", "não identificada"),
                    "Alerta": "Versão ou situação atual desconhecida",
                    "Detalhe": "Não há confirmação documental de lote, versão atual ou continuidade de produção."
                })
            if len(linked_sources) < 2:
                alert_rows.append({
                    "Nível": "Informativo",
                    "Referência": watch.get("reference", "não informada"),
                    "Fábrica reportada": factory.get("name", "não identificada"),
                    "Alerta": "Base documental limitada",
                    "Detalhe": f"Apenas {len(linked_sources)} fonte(s) distinta(s) vinculada(s) às observações desta versão."
                })

        if alert_rows:
            st.dataframe(alert_rows, use_container_width=True, hide_index=True)
        else:
            st.success("Nenhum alerta documental foi identificado pelas regras atuais.")

        st.markdown("### Histórico de observações")
        history_rows = []
        for obs in observations:
            version = version_by_id.get(obs.get("factory_model_version_id"), {})
            factory = factory_by_id.get(version.get("factory_id"), {})
            watch = watch_by_id.get(version.get("watch_id"), {})
            source = source_by_id.get(obs.get("evidence_source_id"), {})
            history_rows.append({
                "Data registrada": obs.get("recorded_at"),
                "Referência": watch.get("reference", "não informada"),
                "Fábrica reportada": factory.get("name", "não identificada"),
                "Categoria": obs.get("category"),
                "Sentimento": obs.get("sentiment"),
                "Nível da evidência": obs.get("evidence_level"),
                "Observação": obs.get("claim"),
                "Fonte": source.get("title", "fonte não localizada"),
                "URL": source.get("url")
            })
        if history_rows:
            st.dataframe(history_rows, use_container_width=True, hide_index=True)
        else:
            st.info("Ainda não há observações para compor o histórico.")

        st.markdown("### Verificação de fontes e atribuições")
        st.write("Uma fonte pode mencionar uma fábrica sem comprovar que a unidade analisada foi produzida por ela. Por isso, o sistema mantém separadas a atribuição comunitária, a identidade da fábrica e a evidência técnica.")
        for factory in factories:
            factory_versions = versions_by_factory.get(factory.get("id"), [])
            with st.expander(f"{factory.get('name')} · identidade: {factory.get('identity_confidence', 'unverified')}"):
                st.write(factory.get("notes") or "Sem nota de procedência.")
                if not factory_versions:
                    st.caption("Nenhuma referência vinculada.")
                for version in factory_versions:
                    watch = watch_by_id.get(version.get("watch_id"), {})
                    st.markdown(f"- **{watch.get('brand', '')} {watch.get('model', '')} ({watch.get('reference', '')})** · versão: {version.get('version_label') or 'não informada'} · estado: {version.get('status', 'unknown')}")

    if app_section == "🧠 Inteligência editorial":
        st.subheader("Painel de inteligência editorial")
        st.caption("Visão operacional da cobertura documental. Indicadores medem o estado da pesquisa, não a qualidade real de uma fábrica ou relógio.")

        total_sources = len(sources)
        total_observations = len(observations)
        total_direct_links = len(watch_evidence_links)
        audited_accessible = sum(1 for src in sources if src.get("audit_status") == "accessible")
        pending_audit = sum(1 for src in sources if src.get("audit_status", "not_checked") == "not_checked")
        inaccessible = sum(1 for src in sources if src.get("audit_status") == "inaccessible")
        mismatched = sum(1 for src in sources if src.get("audit_status") == "mismatch")
        unlinked_sources = sum(1 for src in sources if not links_by_source.get(src.get("id")) and src.get("id") not in observation_source_ids)

        k1, k2, k3, k4 = st.columns(4)
        k1.metric("Fontes cadastradas", total_sources)
        k2.metric("Observações técnicas", total_observations)
        k3.metric("Fontes acessíveis", audited_accessible)
        k4.metric("Fontes pendentes", pending_audit)

        st.markdown("### Pendências editoriais")
        pending_rows = []
        for src in sources:
            issues = []
            if src.get("audit_status", "not_checked") == "not_checked":
                issues.append("Auditoria de acesso pendente")
            if not src.get("url"):
                issues.append("Sem URL")
            if src.get("reliability_level", "unassessed") == "unassessed":
                issues.append("Confiabilidade não avaliada")
            if not links_by_source.get(src.get("id")) and not any(obs.get("evidence_source_id") == src.get("id") for obs in observations):
                issues.append("Sem vínculo com referência/observação")
            if issues:
                pending_rows.append({
                    "Fonte": src.get("title") or "Sem título",
                    "Tipo": src.get("source_type") or "Não informado",
                    "Auditoria": src.get("audit_status") or "not_checked",
                    "Pendências": " · ".join(issues),
                    "URL": src.get("url") or ""
                })
        if pending_rows:
            st.dataframe(pending_rows, use_container_width=True, hide_index=True)
        else:
            st.success("Nenhuma pendência editorial identificada pelas regras atuais.")

        st.markdown("### Cobertura por componente")
        component_names = {
            "case": "Caixa", "dial": "Mostrador", "hands": "Ponteiros",
            "bezel": "Bezel", "crystal": "Cristal", "bracelet": "Pulseira",
            "movement": "Movimento", "finishing": "Acabamento",
            "consistency": "Consistência", "service": "Serviço",
            "qc": "Controle de qualidade", "other": "Outros"
        }
        component_rows = []
        for key, label in component_names.items():
            count = sum(1 for obs in observations if obs.get("category") == key)
            if count:
                component_rows.append({"Componente": label, "Observações cadastradas": count})
        if component_rows:
            st.dataframe(component_rows, use_container_width=True, hide_index=True)
        else:
            st.info("Ainda não há observações classificadas por componente.")

        st.markdown("### Integridade do catálogo")
        st.caption("Cobertura calculada com os registros carregados nesta sessão. Ausência de dado significa documentação ainda não cadastrada ou não disponível na consulta; não é uma avaliação negativa do relógio.")
        catalog_audit_rows = []
        for watch in watches:
            watch_id = watch.get("watch_id")
            watch_versions = versions_by_watch.get(watch_id, [])
            watch_observations = [
                obs for version in watch_versions
                for obs in observations_by_version.get(version.get("id"), [])
            ]
            watch_assessments = [
                assessment for version in watch_versions
                for assessment in assessments_by_version.get(version.get("id"), [])
            ]
            image_count = len(images_by_watch.get(watch_id, []))
            source_ids_for_watch = {
                obs.get("evidence_source_id") for obs in watch_observations
                if obs.get("evidence_source_id")
            }
            source_ids_for_watch.update(
                link.get("evidence_source_id")
                for link in links_by_watch.get(watch_id, [])
                if link.get("evidence_source_id")
            )
            missing_items = []
            if image_count == 0:
                missing_items.append("Imagem")
            if not watch.get("movement"):
                missing_items.append("Movimento")
            if not watch.get("diameter"):
                missing_items.append("Diâmetro")
            if not watch.get("description"):
                missing_items.append("Descrição")
            if not watch_versions:
                missing_items.append("Versão/fábrica")
            if not watch_observations:
                missing_items.append("Observações técnicas")
            if not source_ids_for_watch:
                missing_items.append("Fontes")
            if not watch_assessments:
                missing_items.append("Avaliações")
            catalog_audit_rows.append({
                "Marca": watch.get("brand") or "Não informada",
                "Modelo": watch.get("model") or "",
                "Referência": watch.get("reference") or "Não informada",
                "Imagens": image_count,
                "Versões": len(watch_versions),
                "Observações": len(watch_observations),
                "Fontes": len(source_ids_for_watch),
                "Avaliações": len(watch_assessments),
                "Lacunas": " · ".join(missing_items) if missing_items else "Cobertura básica preenchida",
            })

        audit_totals = st.columns(4)
        audit_totals[0].metric("Referências no catálogo", len(watches))
        audit_totals[1].metric("Com imagem", sum(1 for row in catalog_audit_rows if row["Imagens"] > 0))
        audit_totals[2].metric("Com observações", sum(1 for row in catalog_audit_rows if row["Observações"] > 0))
        audit_totals[3].metric("Com fontes", sum(1 for row in catalog_audit_rows if row["Fontes"] > 0))
        catalog_gaps = [row for row in catalog_audit_rows if row["Lacunas"] != "Cobertura básica preenchida"]
        if catalog_gaps:
            st.dataframe(catalog_gaps, use_container_width=True, hide_index=True)
            st.caption(f"{len(catalog_gaps)} de {len(watches)} referências apresentam ao menos uma lacuna nos campos monitorados.")
        else:
            st.success("Todas as referências têm cobertura básica nos campos monitorados.")

        st.markdown("### Lacunas por referência")
        core_components = {
            "case": "Caixa",
            "dial": "Mostrador",
            "bezel": "Bezel",
            "crystal": "Cristal",
            "bracelet": "Pulseira",
            "movement": "Movimento",
        }
        gap_rows = []
        for watch in watches:
            watch_id = watch.get("watch_id")
            watch_versions = [v for v in versions if v.get("watch_id") == watch_id]
            if not watch_versions:
                gap_rows.append({
                    "Referência": watch.get("reference") or "Não informada",
                    "Modelo": watch.get("model") or "",
                    "Fábricas reportadas": 0,
                    "Componentes sem observação": ", ".join(core_components.values()),
                    "Cobertura": "Sem versão/fábrica documentada",
                })
                continue
            missing = []
            for component_key, component_label in core_components.items():
                has_observation = any(
                    observations_by_version_category.get((version.get("id"), component_key))
                    for version in watch_versions
                )
                if not has_observation:
                    missing.append(component_label)
            if missing:
                gap_rows.append({
                    "Referência": watch.get("reference") or "Não informada",
                    "Modelo": watch.get("model") or "",
                    "Fábricas reportadas": len({v.get("factory_id") for v in watch_versions if v.get("factory_id")}),
                    "Componentes sem observação": ", ".join(missing),
                    "Cobertura": f"{len(core_components) - len(missing)}/{len(core_components)} componentes",
                })
        if gap_rows:
            st.dataframe(gap_rows, use_container_width=True, hide_index=True)
        else:
            st.success("Todas as referências cadastradas possuem ao menos uma observação em cada componente principal.")

        st.markdown("### Relações entre fontes")
        if source_relationships_error:
            st.warning(f"Não foi possível consultar relações entre fontes: {source_relationships_error}")
        else:
            rel_counts = {
                kind: sum(1 for rel in evidence_source_relationships if rel.get("relationship_type") == kind and rel.get("review_status") == "confirmed_editorial")
                for kind in ("duplicate", "repost", "same_discussion", "independent", "contextual")
            }
            st.write(f"Duplicadas: {rel_counts['duplicate']} · Republicações: {rel_counts['repost']} · Mesma discussão: {rel_counts['same_discussion']} · Independentes confirmadas: {rel_counts['independent']} · Contextuais: {rel_counts['contextual']}")
            st.caption("Relações ainda não revisadas não entram nas contagens confirmadas.")

        st.markdown("### Qualidade e consistência por marca")
        st.caption("Indicadores de completude documental. Não são notas de qualidade dos relógios nem recomendações de compra.")
        brand_quality = defaultdict(lambda: {
            "references": 0, "with_images": 0, "with_sources": 0,
            "with_observations": 0, "with_assessments": 0, "gaps": 0
        })
        for row in catalog_audit_rows:
            brand_name = row["Marca"]
            stats = brand_quality[brand_name]
            stats["references"] += 1
            stats["with_images"] += int(row["Imagens"] > 0)
            stats["with_sources"] += int(row["Fontes"] > 0)
            stats["with_observations"] += int(row["Observações"] > 0)
            stats["with_assessments"] += int(row["Avaliações"] > 0)
            stats["gaps"] += int(row["Lacunas"] != "Cobertura básica preenchida")
        brand_rows = []
        for brand_name, stats in sorted(brand_quality.items()):
            brand_rows.append({
                "Marca": brand_name,
                "Referências": stats["references"],
                "Com imagem": stats["with_images"],
                "Com fontes": stats["with_sources"],
                "Com observações": stats["with_observations"],
                "Com avaliações": stats["with_assessments"],
                "Referências com lacunas": stats["gaps"],
            })
        if brand_rows:
            st.dataframe(brand_rows, use_container_width=True, hide_index=True)

        st.markdown("### Evidências contraditórias para revisão")
        conflict_rows = []
        for version in versions:
            version_observations = observations_by_version.get(version.get("id"), [])
            by_category = defaultdict(set)
            category_counts = defaultdict(lambda: {"positive": 0, "negative": 0, "neutral": 0, "mixed": 0})
            for obs in version_observations:
                category = obs.get("category") or "Categoria não informada"
                sentiment = str(obs.get("sentiment") or "").strip().casefold()
                if sentiment in category_counts[category]:
                    category_counts[category][sentiment] += 1
                    by_category[category].add(sentiment)
            conflicted = [
                category for category, values in by_category.items()
                if "positive" in values and "negative" in values
            ]
            if conflicted:
                watch = watch_by_id.get(version.get("watch_id"), {})
                factory = factory_by_id.get(version.get("factory_id"), {})
                for category in conflicted:
                    counts = category_counts[category]
                    conflict_rows.append({
                        "Marca": watch.get("brand") or "",
                        "Referência": watch.get("reference") or "",
                        "Fábrica": factory.get("name") or "Não informada",
                        "Versão exata": version.get("version_label") or "Não informada",
                        "Componente": category,
                        "Positivas": counts["positive"],
                        "Negativas": counts["negative"],
                        "Leitura editorial": "Evidências divergentes — revisar contexto, lote e data",
                    })
        if conflict_rows:
            st.dataframe(conflict_rows, use_container_width=True, hide_index=True)
            st.caption("Conflitos não são resolvidos automaticamente. Verifique se os relatos tratam da mesma geração, componente, lote e período.")
        else:
            st.info("Nenhum conflito positivo/negativo foi detectado nos sentimentos atualmente cadastrados.")

        st.markdown("### Possíveis fontes repetidas")
        url_groups = defaultdict(list)
        for src in sources:
            raw_url = str(src.get("url") or "").strip()
            if not raw_url:
                continue
            try:
                parsed = urlparse(raw_url)
                normalized_url = (parsed.netloc.casefold() + parsed.path.rstrip("/")).casefold()
                if parsed.query:
                    normalized_url += "?" + parsed.query
            except Exception:
                normalized_url = raw_url.casefold().rstrip("/")
            if normalized_url:
                url_groups[normalized_url].append(src)
        repeated_url_rows = []
        for normalized_url, grouped_sources in url_groups.items():
            if len(grouped_sources) < 2:
                continue
            repeated_url_rows.append({
                "URL normalizada": normalized_url,
                "Registros": len(grouped_sources),
                "Títulos": " | ".join(str(src.get("title") or src.get("source_name") or "Sem título") for src in grouped_sources),
                "IDs": " | ".join(str(src.get("id") or "") for src in grouped_sources),
                "Revisão": "Possível duplicidade cadastral — confirmar manualmente",
            })
        if repeated_url_rows:
            st.dataframe(repeated_url_rows, use_container_width=True, hide_index=True)
            st.caption("URLs iguais ou equivalentes são apenas candidatas a duplicidade cadastral. Não são apagadas, fundidas nem classificadas automaticamente.")
        else:
            st.success("Nenhuma URL repetida foi encontrada entre os registros carregados.")

        st.markdown("### Fontes sem vínculo documental")
        isolated_source_rows = []
        for src in sources:
            source_id = src.get("id")
            linked_to_watch = bool(links_by_source.get(source_id))
            linked_to_observation = source_id in observation_source_ids
            if not linked_to_watch and not linked_to_observation:
                isolated_source_rows.append({
                    "Fonte": src.get("title") or src.get("source_name") or "Sem título",
                    "Comunidade/autoria": src.get("author_or_community") or "Não informada",
                    "Auditoria": src.get("audit_status") or "not_checked",
                    "Confiabilidade": src.get("reliability_level") or "unassessed",
                    "URL": src.get("url") or "",
                    "Ação editorial": "Identificar referência e contexto antes de atribuir",
                })
        if isolated_source_rows:
            st.dataframe(isolated_source_rows, use_container_width=True, hide_index=True)
        else:
            st.success("Todas as fontes cadastradas têm ao menos um vínculo com referência ou observação.")

        st.markdown("### Relações de fontes aguardando revisão")
        if not source_relationships_error:
            unreviewed_relationships = [
                rel for rel in evidence_source_relationships
                if rel.get("review_status") != "confirmed_editorial"
            ]
            pending_relation_rows = []
            for rel in unreviewed_relationships:
                source_a = source_by_id.get(rel.get("source_id"), {})
                source_b = source_by_id.get(rel.get("related_source_id"), {})
                pending_relation_rows.append({
                    "Fonte A": source_a.get("title") or source_a.get("source_name") or str(rel.get("source_id") or ""),
                    "Relação sugerida": rel.get("relationship_type") or "Não especificada",
                    "Fonte B": source_b.get("title") or source_b.get("source_name") or str(rel.get("related_source_id") or ""),
                    "Revisão": rel.get("review_status") or "Pendente",
                })
            if pending_relation_rows:
                st.dataframe(pending_relation_rows, use_container_width=True, hide_index=True)
            else:
                st.caption("Não há relações pendentes cadastradas.")

        st.markdown("### Próximas prioridades de pesquisa")
        st.write("- Auditar as fontes pendentes e confirmar se o conteúdo corresponde à referência e ao componente.")
        st.write("- Registrar observações negativas e contraditórias com o mesmo rigor aplicado às positivas.")
        st.write("- Identificar fontes realmente independentes antes de consolidar confiança.")
        st.write("- Preencher lacunas de caixa, cristal e movimento sem presumir resultados.")

    if app_section == "📡 Monitoramento":
        st.subheader("Monitoramento contínuo")
        st.caption("Descobertas automáticas ficam pendentes de revisão. O sistema não aprova fontes, fábricas ou conclusões automaticamente.")

        if monitoring_targets_error or monitoring_runs_error or monitoring_discoveries_error:
            st.error("Não foi possível carregar os dados do monitoramento: " + str(monitoring_targets_error or monitoring_runs_error or monitoring_discoveries_error))
        else:
            latest = monitoring_runs[0] if monitoring_runs else {}
            enabled_targets = sum(1 for target in monitoring_targets if target.get("enabled"))
            failed_targets = sum(1 for target in monitoring_targets if target.get("last_error"))
            pending_discoveries = sum(1 for item in monitoring_discoveries if item.get("discovery_status") == "linked_needs_review")
            m1, m2, m3, m4 = st.columns(4)
            m1.metric("Alvos ativos", enabled_targets)
            m2.metric("Última execução", latest.get("status", "Ainda não executado"))
            m3.metric("Descobertas pendentes", pending_discoveries)
            m4.metric("Alvos com erro", failed_targets)

            st.markdown("### Resultado da última execução")
            if latest:
                r1, r2, r3, r4, r5 = st.columns(5)
                r1.metric("Alvos verificados", latest.get("targets_checked", 0))
                r2.metric("Entradas lidas", latest.get("entries_seen", 0))
                r3.metric("Fontes novas", latest.get("sources_created", 0))
                r4.metric("Vínculos criados", latest.get("links_created", 0))
                r5.metric("Erros", latest.get("errors_count", 0))
                if latest.get("status") == "completed" and not latest.get("targets_checked"):
                    st.info("Execução concluída sem erros, mas nenhum alvo estava vencido para nova consulta. Cada alvo respeita o intervalo de coleta configurado.")
                elif latest.get("status") == "completed" and not latest.get("entries_seen"):
                    st.warning("Os alvos consultados responderam, mas não retornaram entradas. Isso valida a execução, não a descoberta de novas evidências.")
                if latest.get("summary"):
                    st.caption(latest["summary"])

            st.markdown("### Histórico de execuções")
            run_rows = [{
                "Início": run.get("started_at"),
                "Status": run.get("status"),
                "Alvos": run.get("targets_checked", 0),
                "Entradas": run.get("entries_seen", 0),
                "Fontes novas": run.get("sources_created", 0),
                "Vínculos": run.get("links_created", 0),
                "Duplicatas": run.get("duplicates_skipped", 0),
                "Excluídas (Clean)": run.get("clean_excluded", 0),
                "Erros": run.get("errors_count", 0),
                "Resumo": run.get("summary") or ""
            } for run in monitoring_runs]
            if run_rows:
                st.dataframe(run_rows, use_container_width=True, hide_index=True)
            else:
                st.info("Nenhuma execução registrada ainda.")

            st.markdown("### Alvos de coleta")
            target_rows = [{
                "Referência": watch_by_id.get(target.get("watch_id"), {}).get("reference", "Referência não localizada"),
                "Feed": target.get("feed_label"),
                "Ativo": "Sim" if target.get("enabled") else "Não",
                "Última verificação": target.get("last_checked_at"),
                "Último sucesso": target.get("last_success_at"),
                "Erro": target.get("last_error") or ""
            } for target in monitoring_targets]
            if target_rows:
                st.dataframe(target_rows, use_container_width=True, hide_index=True)

            st.markdown("### Evolução documental por fábrica e referência")
            st.caption("A evolução abaixo mede quando versões, observações e avaliações foram cadastradas. Não comprova quando uma fábrica alterou fisicamente um produto.")
            evolution_rows = []
            for version in versions:
                watch = watch_by_id.get(version.get("watch_id"), {})
                factory = factory_by_id.get(version.get("factory_id"), {})
                version_observations = observations_by_version.get(version.get("id"), [])
                version_assessments = assessments_by_version.get(version.get("id"), [])
                version_source_ids = {
                    obs.get("evidence_source_id") for obs in version_observations
                    if obs.get("evidence_source_id")
                }
                observation_dates = [
                    str(obs.get("recorded_at")) for obs in version_observations
                    if obs.get("recorded_at")
                ]
                assessment_dates = [
                    str(assessment.get("assessed_at")) for assessment in version_assessments
                    if assessment.get("assessed_at")
                ]
                evolution_rows.append({
                    "Marca": watch.get("brand") or "",
                    "Referência": watch.get("reference") or "Não informada",
                    "Fábrica": factory.get("name") or "Não informada",
                    "Versão exata": version.get("version_label") or "Não especificada",
                    "Estado cadastrado": version.get("status") or "Não informado",
                    "Criada no banco": version.get("created_at") or "",
                    "Observação mais recente": max(observation_dates) if observation_dates else "",
                    "Avaliação mais recente": max(assessment_dates) if assessment_dates else "",
                    "Observações": len(version_observations),
                    "Fontes distintas": len(version_source_ids),
                    "Avaliações": len(version_assessments),
                })
            if evolution_rows:
                evolution_rows.sort(
                    key=lambda row: row["Observação mais recente"] or row["Criada no banco"] or "",
                    reverse=True
                )
                st.dataframe(evolution_rows, use_container_width=True, hide_index=True)
            else:
                st.info("Ainda não há versões de fábrica cadastradas para acompanhar.")

            st.markdown("### Comparação documental entre fábricas")
            st.caption("Comparação restrita à mesma referência exata. Linhas com versões distintas permanecem separadas; volume documental não é nota de qualidade.")
            comparison_by_watch = defaultdict(list)
            for version in versions:
                watch_id = version.get("watch_id")
                if watch_id:
                    comparison_by_watch[watch_id].append(version)
            comparison_watch_rows = []
            for watch_id, watch_versions in comparison_by_watch.items():
                if len({version.get("factory_id") for version in watch_versions if version.get("factory_id")}) < 2:
                    continue
                watch = watch_by_id.get(watch_id, {})
                for version in watch_versions:
                    factory = factory_by_id.get(version.get("factory_id"), {})
                    version_observations = observations_by_version.get(version.get("id"), [])
                    version_source_ids = {
                        obs.get("evidence_source_id") for obs in version_observations
                        if obs.get("evidence_source_id")
                    }
                    comparison_watch_rows.append({
                        "Marca": watch.get("brand") or "",
                        "Referência exata": watch.get("reference") or "",
                        "Fábrica": factory.get("name") or "Não informada",
                        "Versão": version.get("version_label") or "Não especificada",
                        "Observações": len(version_observations),
                        "Fontes": len(version_source_ids),
                        "Componentes documentados": len({
                            obs.get("category") for obs in version_observations
                            if obs.get("category")
                        }),
                        "Status cadastrado": version.get("status") or "Não informado",
                    })
            if comparison_watch_rows:
                st.dataframe(comparison_watch_rows, use_container_width=True, hide_index=True)
                st.caption("A tabela mostra cobertura documental comparável, não superioridade técnica. Confira datas, fontes, lotes e componentes antes de qualquer conclusão.")
            else:
                st.info("Não há referências exatas com duas ou mais fábricas cadastradas para comparação.")

            st.markdown("### Prioridade de pesquisa por referência")
            priority_rows = []
            for watch in watches:
                watch_id = watch.get("watch_id")
                watch_versions = versions_by_watch.get(watch_id, [])
                watch_observations = [
                    obs for version in watch_versions
                    for obs in observations_by_version.get(version.get("id"), [])
                ]
                source_ids = {
                    obs.get("evidence_source_id") for obs in watch_observations
                    if obs.get("evidence_source_id")
                }
                source_ids.update(
                    link.get("evidence_source_id")
                    for link in links_by_watch.get(watch_id, [])
                    if link.get("evidence_source_id")
                )
                image_count = len(images_by_watch.get(watch_id, []))
                missing = []
                if not image_count:
                    missing.append("imagem")
                if not watch_versions:
                    missing.append("fábrica/versão")
                if not watch_observations:
                    missing.append("evidência técnica")
                if not source_ids:
                    missing.append("fonte")
                if not watch.get("movement"):
                    missing.append("movimento")
                if not watch.get("diameter"):
                    missing.append("diâmetro")
                if missing:
                    priority_rows.append({
                        "Marca": watch.get("brand") or "",
                        "Modelo": watch.get("model") or "",
                        "Referência": watch.get("reference") or "",
                        "Lacunas": len(missing),
                        "Prioridade sugerida": "Alta" if len(missing) >= 4 else "Média" if len(missing) >= 2 else "Baixa",
                        "Itens a pesquisar": ", ".join(missing),
                    })
            priority_rows.sort(key=lambda row: (-row["Lacunas"], row["Marca"], row["Referência"]))
            if priority_rows:
                st.dataframe(priority_rows, use_container_width=True, hide_index=True)
                st.caption("Prioridade é calculada somente pela quantidade de campos documentais ausentes; não altera classificação editorial.")
            else:
                st.success("Nenhuma lacuna nos campos usados para priorização.")

            st.markdown("### Distribuição das descobertas")
            discovery_status_labels = {
                "linked_needs_review": "Vinculadas — revisar",
                "duplicate": "Duplicatas detectadas",
                "no_exact_reference_match": "Sem correspondência exata",
                "excluded_clean": "Excluídas pelo filtro",
                "invalid_entry": "Entrada inválida",
                "error": "Erro de processamento",
            }
            discovery_status_counts = defaultdict(int)
            discovery_brand_counts = defaultdict(lambda: defaultdict(int))
            for discovery in monitoring_discoveries:
                status_key = discovery.get("discovery_status") or "sem_status"
                discovery_status_counts[status_key] += 1
                watch = watch_by_id.get(discovery.get("watch_id"), {})
                brand_key = watch.get("brand") or "Referência não localizada"
                discovery_brand_counts[brand_key][status_key] += 1
            discovery_metric_cols = st.columns(3)
            discovery_metric_cols[0].metric("Descobertas recentes carregadas", len(monitoring_discoveries))
            discovery_metric_cols[1].metric("Vinculadas para revisão", discovery_status_counts["linked_needs_review"])
            discovery_metric_cols[2].metric("Sem correspondência exata", discovery_status_counts["no_exact_reference_match"])
            st.caption("Indicadores e filas desta seção consideram as até 1.000 descobertas mais recentes, ordenadas por data de detecção; não representam o total histórico de 48 mil registros.")
            discovery_status_rows = [
                {"Estado": discovery_status_labels.get(status, status), "Quantidade": count}
                for status, count in sorted(discovery_status_counts.items(), key=lambda item: (-item[1], item[0]))
            ]
            if discovery_status_rows:
                st.dataframe(discovery_status_rows, use_container_width=True, hide_index=True)
            discovery_brand_rows = []
            for brand_name, counts in sorted(discovery_brand_counts.items()):
                discovery_brand_rows.append({
                    "Marca": brand_name,
                    "Para revisar": counts.get("linked_needs_review", 0),
                    "Duplicatas": counts.get("duplicate", 0),
                    "Sem correspondência exata": counts.get("no_exact_reference_match", 0),
                    "Excluídas": counts.get("excluded_clean", 0),
                    "Inválidas/erros": counts.get("invalid_entry", 0) + counts.get("error", 0),
                })
            if discovery_brand_rows:
                with st.expander("Distribuição por marca", expanded=False):
                    st.dataframe(discovery_brand_rows, use_container_width=True, hide_index=True)

            st.markdown("### Vínculos de fontes que exigem revisão")
            review_link_rows = []
            for link in watch_evidence_links:
                link_status = link.get("link_status")
                if link_status not in ("needs_review", "disputed"):
                    continue
                watch = watch_by_id.get(link.get("watch_id"), {})
                source = source_by_id.get(link.get("evidence_source_id"), {})
                review_link_rows.append({
                    "Marca": watch.get("brand") or "",
                    "Referência": watch.get("reference") or "Não localizada",
                    "Fonte": source.get("title") or source.get("source_name") or "Sem título",
                    "Comunidade/autoria": source.get("author_or_community") or "",
                    "Vínculo": link_status,
                    "Auditoria da fonte": source.get("audit_status") or "not_checked",
                    "Nota": link.get("relevance_note") or "",
                    "URL": source.get("url") or "",
                })
            if review_link_rows:
                st.caption(f"{len(review_link_rows)} vínculo(s) marcados para revisão ou contestados. Isso não altera a classificação editorial da referência.")
                st.dataframe(review_link_rows, use_container_width=True, hide_index=True)
            else:
                st.success("Nenhum vínculo de fonte está marcado como needs_review ou disputed.")

            st.markdown("### Atividade recente do monitoramento")
            activity_rows = []
            for item in monitoring_discoveries:
                watch = watch_by_id.get(item.get("watch_id"), {})
                target = next((candidate for candidate in monitoring_targets if candidate.get("id") == item.get("target_id")), {})
                source = source_by_id.get(item.get("evidence_source_id"), {})
                activity_rows.append({
                    "Data de detecção": item.get("created_at") or "",
                    "Data de publicação": item.get("published_at") or "",
                    "Marca": watch.get("brand") or "",
                    "Referência": watch.get("reference") or "Não localizada",
                    "Feed": target.get("feed_label") or "Feed não identificado",
                    "Estado": discovery_status_labels.get(item.get("discovery_status"), item.get("discovery_status") or "Sem estado"),
                    "Título": item.get("title") or "",
                    "Fonte cadastrada": source.get("title") or "",
                    "URL descoberta": item.get("discovered_url") or "",
                })
            activity_rows.sort(key=lambda row: row["Data de detecção"], reverse=True)
            if activity_rows:
                with st.expander("Abrir linha do tempo de atividade (até 200 registros mais recentes)", expanded=False):
                    st.dataframe(activity_rows[:200], use_container_width=True, hide_index=True)

            st.markdown("### Histórico de classificação editorial")
            st.caption("Registro automático de alterações futuras em classificação, confiança, nota e justificativa. O histórico começa na ativação do gatilho; alterações anteriores não podem ser reconstruídas retroativamente.")
            if editorial_history_error:
                st.error("Não foi possível carregar o histórico editorial: " + str(editorial_history_error))
            else:
                history_rows = []
                for entry in editorial_history:
                    watch = watch_by_id.get(entry.get("watch_id"), {})
                    history_rows.append({
                        "Data da alteração": entry.get("changed_at") or "",
                        "Marca": watch.get("brand") or "",
                        "Referência": watch.get("reference") or "Referência não localizada",
                        "Classificação anterior": entry.get("previous_classification") or "Não definida",
                        "Nova classificação": entry.get("new_classification") or "Não definida",
                        "Confiança anterior": entry.get("previous_confidence") or "",
                        "Nova confiança": entry.get("new_confidence") or "",
                        "Justificativa anterior": entry.get("previous_rationale") or "",
                        "Nova justificativa": entry.get("new_rationale") or "",
                        "Nota anterior": entry.get("previous_note") or "",
                        "Nova nota": entry.get("new_note") or "",
                        "Papel de origem": entry.get("actor_role") or "Não identificado",
                        "Ator ID": entry.get("actor_id") or "Não identificado",
                    })
                if history_rows:
                    st.metric("Alterações registradas", len(history_rows))
                    st.dataframe(history_rows, use_container_width=True, hide_index=True)
                else:
                    st.info("Nenhuma alteração editorial foi registrada desde a ativação do histórico. O estado atual do catálogo foi preservado.")

            st.markdown("### Central de revisão editorial")
            st.caption("Fila de triagem das descobertas automáticas. Cada item deve ser conferido na fonte original e na referência exata antes de qualquer decisão. Esta interface é de consulta; não aprova nem altera classificações.")
            review_status_options = ["Todos os estados", "linked_needs_review", "no_exact_reference_match", "duplicate", "invalid_entry", "error"]
            selected_review_status = st.selectbox(
                "Filtrar fila por estado",
                review_status_options,
                key="editorial_review_status_filter"
            )
            review_brand_options = ["Todas as marcas"] + sorted({
                watch_by_id.get(item.get("watch_id"), {}).get("brand") or "Referência não localizada"
                for item in monitoring_discoveries
            })
            selected_review_brand = st.selectbox(
                "Filtrar fila por marca",
                review_brand_options,
                key="editorial_review_brand_filter"
            )
            review_queue_rows = []
            for item in monitoring_discoveries:
                status_key = item.get("discovery_status") or "sem_status"
                watch = watch_by_id.get(item.get("watch_id"), {})
                source = source_by_id.get(item.get("evidence_source_id"), {})
                target = next((candidate for candidate in monitoring_targets if candidate.get("id") == item.get("target_id")), {})
                brand_label = watch.get("brand") or "Referência não localizada"
                if selected_review_status != "Todos os estados" and status_key != selected_review_status:
                    continue
                if selected_review_brand != "Todas as marcas" and brand_label != selected_review_brand:
                    continue
                review_queue_rows.append({
                    "Detecção": item.get("created_at") or "",
                    "Publicação": item.get("published_at") or source.get("published_at") or "",
                    "Estado": discovery_status_labels.get(status_key, status_key),
                    "Marca": brand_label,
                    "Modelo": watch.get("model") or "",
                    "Referência exata": watch.get("reference") or "Não vinculada",
                    "Título encontrado": item.get("title") or source.get("title") or "Sem título",
                    "Comunidade/autoria": source.get("author_or_community") or "",
                    "Feed": target.get("feed_label") or "",
                    "Auditoria da fonte": source.get("audit_status") or "not_checked",
                    "URL original": item.get("discovered_url") or source.get("url") or "",
                    "Detalhe da descoberta": item.get("detail") or "",
                })
            review_queue_rows.sort(key=lambda row: row["Detecção"], reverse=True)
            review_queue_metric = st.columns(3)
            review_queue_metric[0].metric("Itens na fila filtrada", len(review_queue_rows))
            review_queue_metric[1].metric("Com referência vinculada", sum(1 for row in review_queue_rows if row["Referência exata"] != "Não vinculada"))
            review_queue_metric[2].metric("Sem vínculo exato", sum(1 for row in review_queue_rows if row["Referência exata"] == "Não vinculada"))
            if review_queue_rows:
                st.dataframe(review_queue_rows[:200], use_container_width=True, hide_index=True)
                st.caption("Exibindo até 200 itens mais recentes após os filtros. A fila considera as até 1.000 descobertas recentes carregadas pelo aplicativo.")
            else:
                st.info("Nenhuma descoberta corresponde aos filtros selecionados.")

            # Decisões editoriais são append-only: não alteram o status da descoberta
            # nem a classificação NWBIG/Super Rep da referência.
            decision_labels = {
                "accepted_as_relevant": "Aceita como relevante",
                "rejected_not_relevant": "Rejeitada como não relevante",
                "needs_more_context": "Exige mais contexto",
                "duplicate": "Duplicata",
            }
            latest_decision_by_discovery = {}
            for decision_row in editorial_decisions:
                latest_decision_by_discovery.setdefault(decision_row.get("discovery_id"), decision_row)

            if editorial_decisions_error:
                st.warning("Não foi possível carregar o histórico de decisões: " + editorial_decisions_error)

            if st.session_state.get("editorial_access_token") and review_queue_rows:
                st.markdown("#### Registrar decisão editorial")
                st.caption("Apenas editores autenticados e autorizados podem registrar decisões. Cada envio cria um novo registro auditável; decisões anteriores não são sobrescritas.")
                item_by_label = {}
                for item in monitoring_discoveries:
                    watch = watch_by_id.get(item.get("watch_id"), {})
                    source = source_by_id.get(item.get("evidence_source_id"), {})
                    title = item.get("title") or source.get("title") or "Sem título"
                    ref = watch.get("reference") or "Sem referência exata"
                    brand = watch.get("brand") or "Marca não identificada"
                    label = f"{brand} · {ref} · {title[:90]} · {str(item.get('id') or '')[:8]}"
                    item_by_label[label] = item
                selected_review_label = st.selectbox(
                    "Descoberta a revisar",
                    list(item_by_label.keys()),
                    key="editorial_selected_discovery"
                )
                selected_review_item = item_by_label[selected_review_label]
                previous_decision = latest_decision_by_discovery.get(selected_review_item.get("id"))
                if previous_decision:
                    st.info(
                        "Última decisão: "
                        + decision_labels.get(previous_decision.get("decision"), previous_decision.get("decision", ""))
                        + " · "
                        + str(previous_decision.get("reviewed_at") or "")
                    )
                    st.caption("Justificativa anterior: " + str(previous_decision.get("rationale") or ""))
                with st.form("editorial_decision_form"):
                    chosen_decision = st.selectbox(
                        "Decisão",
                        options=list(decision_labels.keys()),
                        format_func=lambda value: decision_labels[value],
                    )
                    decision_rationale = st.text_area(
                        "Justificativa (mínimo de 10 caracteres)",
                        max_chars=3000,
                    )
                    save_decision = st.form_submit_button("Registrar decisão")
                if save_decision:
                    if len(decision_rationale.strip()) < 10:
                        st.error("Escreva uma justificativa com pelo menos 10 caracteres.")
                    else:
                        decision_payload = {
                            "discovery_id": selected_review_item.get("id"),
                            "watch_id": selected_review_item.get("watch_id"),
                            "evidence_source_id": selected_review_item.get("evidence_source_id"),
                            "decision": chosen_decision,
                            "rationale": decision_rationale.strip(),
                        }
                        try:
                            save_response = requests.post(
                                f"{BASE_URL}/editorial_review_decisions",
                                headers={
                                    **editorial_auth_headers(),
                                    "Prefer": "return=representation",
                                },
                                json=decision_payload,
                                timeout=12,
                            )
                            if save_response.status_code in (200, 201):
                                st.success("Decisão registrada no histórico editorial.")
                                st.rerun()
                            else:
                                st.error(
                                    "A decisão não foi gravada. "
                                    + f"Resposta do Supabase ({save_response.status_code}): "
                                    + save_response.text[:350]
                                )
                        except requests.RequestException as exc:
                            st.error("Falha ao gravar a decisão: " + str(exc))
            elif not st.session_state.get("editorial_access_token"):
                st.info("Entre pelo painel 'Acesso editorial' na barra lateral para registrar e consultar decisões. A navegação pública permanece disponível.")


            st.markdown("### Descobertas recentes")
            discovery_rows = []
            for item in monitoring_discoveries[:100]:
                watch = watch_by_id.get(item.get("watch_id"), {})
                discovery_rows.append({
                    "Data": item.get("created_at"),
                    "Referência": watch.get("reference", "não localizada"),
                    "Status": item.get("discovery_status"),
                    "Título": item.get("title"),
                    "Detalhe": item.get("detail") or "",
                    "URL": item.get("discovered_url") or ""
                })
            if discovery_rows:
                st.dataframe(discovery_rows, use_container_width=True, hide_index=True)
            else:
                st.info("Ainda não há descobertas registradas.")

            st.markdown("### Fila de revisão prioritária")
            pending_items = [
                item for item in monitoring_discoveries
                if item.get("discovery_status") == "linked_needs_review"
            ]
            pending_items.sort(key=lambda item: item.get("created_at") or "", reverse=True)
            if pending_items:
                st.caption(f"{len(pending_items)} descoberta(s) aguardando conferência. Abra a fonte original e confirme se o conteúdo trata exatamente da referência indicada antes de usar qualquer informação.")
                for item in pending_items:
                    watch = watch_by_id.get(item.get("watch_id"), {})
                    source = source_by_id.get(item.get("evidence_source_id"), {})
                    ref_label = watch.get("reference") or "Referência não localizada"
                    with st.container(border=True):
                        st.markdown(f"**{ref_label} · {item.get('title') or 'Fonte sem título'}**")
                        st.caption(f"Detectada em: {item.get('created_at') or 'data não informada'} · Estado: pendente de revisão editorial")
                        st.write(item.get("detail") or "Descoberta automática; conteúdo ainda não auditado.")
                        source_url = source.get("url") or item.get("discovered_url")
                        if source_url:
                            st.markdown(f"[Abrir fonte original]({source_url})")
                        st.caption("Não atribuir fábrica, não criar observação técnica e não considerar esta descoberta como evidência validada antes da leitura.")
            else:
                st.success("Não há descobertas automáticas aguardando revisão.")

            st.markdown("### Integridade do catálogo e das evidências")
            st.caption("Diagnóstico somente de leitura. Nenhuma referência, fábrica, versão ou classificação é alterada automaticamente.")
            if versions_error or observations_error or assessments_error or sources_error or source_relationships_error:
                st.warning("Diagnóstico parcial: não foi possível carregar todos os dados de versões, observações, avaliações, fontes e relações. " + str(versions_error or observations_error or assessments_error or sources_error or source_relationships_error))
            else:
                version_groups = defaultdict(list)
                for version in versions:
                    version_key = (
                        version.get("factory_id"),
                        version.get("watch_id"),
                        (version.get("version_label") or "").strip().casefold()
                    )
                    version_groups[version_key].append(version)
                duplicate_version_groups = [
                    group for group in version_groups.values()
                    if len(group) > 1
                ]
                missing_source_urls = [
                    source for source in sources
                    if not (source.get("url") or "").strip()
                ]
                unreviewed_source_links = [
                    rel for rel in evidence_source_relationships
                    if rel.get("review_status") not in ("confirmed_editorial", "rejected_editorial")
                ]
                versions_without_observations = [
                    version for version in versions
                    if not observations_by_version.get(version.get("id"))
                ]
                versions_without_any_detail = [
                    version for version in versions
                    if not observations_by_version.get(version.get("id"))
                    and not assessments_by_version.get(version.get("id"))
                ]
                low_strength_observations = [
                    observation for observation in observations
                    if observation.get("evidence_level") in ("single_report", "unverified")
                ]
                q1, q2, q3 = st.columns(3)
                q1.metric("Grupos de versões duplicadas", len(duplicate_version_groups))
                q2.metric("Fontes sem URL", len(missing_source_urls))
                q3.metric("Relações entre fontes sem revisão final", len(unreviewed_source_links))
                q4, q5, q6 = st.columns(3)
                q4.metric("Versões sem observações", len(versions_without_observations))
                q5.metric("Versões sem observação nem avaliação", len(versions_without_any_detail))
                q6.metric("Relatos únicos / não verificados", len(low_strength_observations))
                st.caption("Ausência de observações não prova que uma versão seja incorreta. Relatos únicos e não verificados permanecem visíveis, mas não devem ser tratados como testes repetidos ou validação técnica.")

                tier_catalog_differences = []
                tier_dual_classifications = []
                for tier_watch in watches:
                    tier_watch_id = tier_watch.get("watch_id")
                    dynamic_classification, _ = reference_intelligence_by_watch.get(tier_watch_id, ("Replica", None))
                    dynamic_tiers = [label for label in ("NWBIG", "Super Rep") if label in dynamic_classification.split(" · ")]
                    stored_classification = str(tier_watch.get("editorial_classification") or "").strip()
                    if dynamic_tiers and stored_classification not in dynamic_tiers:
                        tier_factories = []
                        tier_assessment_notes = []
                        tier_version_labels = []
                        for tier_version in versions_by_watch.get(tier_watch_id, []):
                            tier_factory = factory_by_id.get(tier_version.get("factory_id"), {})
                            for tier_assessment in assessments_by_version.get(tier_version.get("id"), []):
                                tier_category = str(tier_assessment.get("category") or "").strip().casefold().replace(" ", "_")
                                if tier_category not in ("nwbig", "super_rep") or int(tier_assessment.get("evidence_count") or 0) < 1:
                                    continue
                                tier_label = "NWBIG" if tier_category == "nwbig" else "Super Rep"
                                tier_factories.append(f"{tier_label}: {tier_factory.get('name') or 'Não identificada'}")
                                tier_version_labels.append(tier_version.get("version_label") or "Versão não especificada")
                                if tier_assessment.get("assessor_notes"):
                                    tier_assessment_notes.append(str(tier_assessment.get("assessor_notes")))
                        tier_catalog_differences.append({
                            "Marca": tier_watch.get("brand") or "",
                            "Modelo": tier_watch.get("model") or "",
                            "Referência": tier_watch.get("reference") or "",
                            "Classificação calculada pelas avaliações": " · ".join(dynamic_tiers),
                            "Campo editorial armazenado": stored_classification or "Não informado",
                            "Fábrica(s) da avaliação": " | ".join(dict.fromkeys(tier_factories)),
                            "Versão(ões) cadastradas": " | ".join(dict.fromkeys(tier_version_labels)),
                            "Ressalvas registradas": " | ".join(dict.fromkeys(tier_assessment_notes)),
                            "Watch ID": tier_watch_id or ""
                        })
                    if len(dynamic_tiers) > 1:
                        tier_dual_classifications.append({
                            "Marca": tier_watch.get("brand") or "",
                            "Modelo": tier_watch.get("model") or "",
                            "Referência": tier_watch.get("reference") or "",
                            "Classificações comunitárias registradas": " · ".join(dynamic_tiers),
                            "Nota": "A referência aparece nas duas abas; cada recomendação mantém sua própria fonte e fábrica."
                        })
                st.metric("Diferenças entre avaliações comunitárias e campo editorial armazenado", len(tier_catalog_differences))
                if tier_catalog_differences:
                    with st.expander("Conferir diferenças de classificação (sem alteração automática)", expanded=False):
                        st.caption("A classificação exibida nas abas é calculada pelas avaliações NWBIG/Super Rep com evidência registrada. O campo editorial armazenado pode estar desatualizado; esta lista é diagnóstica e não altera dados.")
                        st.dataframe(tier_catalog_differences, use_container_width=True, hide_index=True)
                st.metric("Referências com menções em NWBIG e Super Rep", len(tier_dual_classifications))
                if tier_dual_classifications:
                    with st.expander("Ver referências com classificações comunitárias simultâneas", expanded=False):
                        st.caption("Menções diferentes são preservadas em ambas as abas. Não representam necessariamente consenso nem uma classificação única.")
                        st.dataframe(tier_dual_classifications, use_container_width=True, hide_index=True)

                tier_assessment_gaps = []
                for tier_assessment in assessments:
                    tier_category = str(tier_assessment.get("category") or "").strip().casefold().replace(" ", "_")
                    if tier_category not in ("nwbig", "super_rep") or int(tier_assessment.get("evidence_count") or 0) < 1:
                        continue
                    tier_version = version_by_id.get(tier_assessment.get("factory_model_version_id"), {})
                    tier_watch_id = tier_version.get("watch_id")
                    tier_version_id = tier_version.get("id")
                    tier_obs = observations_by_version.get(tier_version_id, [])

                    # Só considera fontes ligadas às observações desta versão exata.
                    # Um vínculo editorial no nível do relógio, isoladamente, não prova
                    # que a fonte sustenta esta fábrica/versão.
                    version_source_ids = list(dict.fromkeys(
                        observation.get("evidence_source_id")
                        for observation in tier_obs
                        if observation.get("evidence_source_id")
                    ))
                    version_sources = [
                        source_by_id.get(source_id, {})
                        for source_id in version_source_ids
                    ]
                    version_sources_with_url = [
                        source for source in version_sources
                        if (source.get("url") or "").strip()
                    ]
                    watch_editorial_links = [
                        link for link in links_by_watch.get(tier_watch_id, [])
                        if link.get("link_status") == "editorial_match"
                    ]
                    editorial_link_source_ids = {
                        link.get("evidence_source_id")
                        for link in watch_editorial_links
                        if link.get("evidence_source_id")
                    }
                    watch_editorial_sources_with_url = {
                        source_id for source_id in editorial_link_source_ids
                        if (source_by_id.get(source_id, {}).get("url") or "").strip()
                    }
                    exact_source_matches = [
                        source_id for source_id in version_source_ids
                        if source_id in editorial_link_source_ids
                    ]
                    exact_source_matches_with_url = [
                        source_id for source_id in exact_source_matches
                        if (source_by_id.get(source_id, {}).get("url") or "").strip()
                    ]

                    if (not tier_obs or not version_sources_with_url
                            or not exact_source_matches_with_url):
                        tier_watch = watch_by_id.get(tier_watch_id, {})
                        tier_factory = factory_by_id.get(tier_version.get("factory_id"), {})
                        if not tier_obs and watch_editorial_sources_with_url:
                            trace_status = "Menção editorial ligada à referência; sem observação técnica da versão exata"
                        elif not tier_obs:
                            trace_status = "Sem observação vinculada à versão exata e sem fonte editorial com URL"
                        elif not version_sources_with_url:
                            trace_status = "Observação da versão sem fonte com URL"
                        elif not exact_source_matches_with_url:
                            trace_status = "Fonte da versão sem vínculo editorial exato com a referência"
                        else:
                            trace_status = "Rastreabilidade parcial"
                        tier_assessment_gaps.append({
                            "Classificação": "NWBIG" if tier_category == "nwbig" else "Super Rep",
                            "Marca": tier_watch.get("brand") or "",
                            "Modelo": tier_watch.get("model") or "",
                            "Referência exata": tier_watch.get("reference") or "",
                            "Fábrica": tier_factory.get("name") or "Não identificada",
                            "Versão": tier_version.get("version_label") or "",
                            "Evidências declaradas na avaliação": tier_assessment.get("evidence_count"),
                            "Observações vinculadas à versão": len(tier_obs),
                            "Fontes distintas vinculadas à versão": len(version_source_ids),
                            "Fontes da versão com URL": len(version_sources_with_url),
                            "Fontes editoriais da referência (qualquer fábrica/versão)": len(editorial_link_source_ids),
                            "Fontes editoriais da referência com URL": len(watch_editorial_sources_with_url),
                            "Fontes também vinculadas editorialmente à referência": len(exact_source_matches),
                            "Fontes coincidentes com URL": len(exact_source_matches_with_url),
                            "Diagnóstico": trace_status,
                            "Avaliação": tier_assessment.get("assessor_notes") or "",
                            "Assessment ID": tier_assessment.get("id") or ""
                        })
                st.metric("Avaliações NWBIG/Super Rep com rastreabilidade incompleta", len(tier_assessment_gaps))
                if tier_assessment_gaps:
                    with st.expander("Auditar avaliações NWBIG/Super Rep sem trilha completa", expanded=False):
                        st.caption("A classificação permanece visível conforme a regra editorial. Esta lista apenas sinaliza que a trilha de evidência precisa ser completada ou conferida; não rebaixa nem remove recomendações comunitárias.")
                        st.dataframe(tier_assessment_gaps, use_container_width=True, hide_index=True)

                tier_scope_review_rows = []
                for scope_assessment in assessments:
                    scope_category = str(scope_assessment.get("category") or "").strip().casefold().replace(" ", "_")
                    if scope_category not in ("nwbig", "super_rep") or int(scope_assessment.get("evidence_count") or 0) < 1:
                        continue
                    scope_version = version_by_id.get(scope_assessment.get("factory_model_version_id"), {})
                    scope_watch_id = scope_version.get("watch_id")
                    scope_watch = watch_by_id.get(scope_watch_id, {})
                    scope_factory = factory_by_id.get(scope_version.get("factory_id"), {})
                    scope_text = " ".join([
                        str(scope_assessment.get("assessor_notes") or ""),
                        str(scope_version.get("notes") or ""),
                        str(scope_version.get("version_label") or "")
                    ]).casefold()
                    scope_terms = ("family-level", "family level", "nível de família", "por família",
                                   "referência exata não", "exact reference", "exact suffix",
                                   "sufixo não confirmado", "não transferir", "not transfer",
                                   "do not assess", "not assess as", "não classificar",
                                   "not cover", "does not cover", "not listed",
                                   "not confirmed for this exact", "factory attribution",
                                   "not considered super rep", "not considered nwbig",
                                   "neither zf nor m+", "remove unsupported super rep label",
                                   "do not assign super rep", "not assign super rep",
                                   "not a current recommendation", "not current guide")
                    if not any(term in scope_text for term in scope_terms):
                        continue
                    scope_links = links_by_watch.get(scope_watch_id, [])
                    tier_scope_review_rows.append({
                        "Classificação": "NWBIG" if scope_category == "nwbig" else "Super Rep",
                        "Marca": scope_watch.get("brand") or "",
                        "Modelo": scope_watch.get("model") or "",
                        "Referência cadastrada": scope_watch.get("reference") or "",
                        "Fábrica": scope_factory.get("name") or "Não identificada",
                        "Versão": scope_version.get("version_label") or "",
                        "Vínculos editoriais": sum(1 for item in scope_links if item.get("link_status") == "editorial_match"),
                        "Vínculos contestados": sum(1 for item in scope_links if item.get("link_status") == "disputed"),
                        "Vínculos em revisão": sum(1 for item in scope_links if item.get("link_status") == "needs_review"),
                        "Ressalva de escopo": scope_assessment.get("assessor_notes") or scope_version.get("notes") or "",
                        "Assessment ID": scope_assessment.get("id") or ""
                    })
                st.metric("Avaliações com ressalva de família/variante", len(tier_scope_review_rows))
                if tier_scope_review_rows:
                    with st.expander("Revisar recomendações de família aplicadas a referências específicas", expanded=False):
                        st.caption("Lista de auditoria de escopo. Mantém a menção comunitária visível e mostra quando a fonte descreve uma família, variante ou sufixo diferente. Não altera tiers nem fábrica.")
                        st.dataframe(tier_scope_review_rows, use_container_width=True, hide_index=True)

                if versions_without_any_detail:
                    coverage_gap_rows = []
                    for gap_version in versions_without_any_detail:
                        gap_watch = watch_by_id.get(gap_version.get("watch_id"), {})
                        gap_factory = factory_by_id.get(gap_version.get("factory_id"), {})
                        coverage_gap_rows.append({
                            "Marca": gap_watch.get("brand") or "",
                            "Modelo": gap_watch.get("model") or "",
                            "Referência exata": gap_watch.get("reference") or "",
                            "Fábrica cadastrada": gap_factory.get("name") or "Não identificada",
                            "Identidade da fábrica": gap_factory.get("identity_confidence") or "Não informada",
                            "Versão": gap_version.get("version_label") or "Sem rótulo",
                            "Status da versão": gap_version.get("status") or "Não informado",
                            "Primeira observação": gap_version.get("first_seen_at") or "",
                            "Última observação": gap_version.get("last_seen_at") or "",
                            "Notas": gap_version.get("notes") or "",
                            "ID": gap_version.get("id") or ""
                        })
                    with st.expander("Ver versões sem observações nem avaliações (lista completa)", expanded=False):
                        st.caption("Lista de cobertura documental. Não representa uma conclusão de que a fábrica ou a versão não exista; apenas indica que ainda não há observações técnicas ou avaliações associadas no banco.")
                        st.dataframe(coverage_gap_rows, use_container_width=True, hide_index=True)

                if duplicate_version_groups:
                    duplicate_rows = []
                    for group in duplicate_version_groups:
                        first = group[0]
                        watch = watch_by_id.get(first.get("watch_id"), {})
                        factory = factory_by_id.get(first.get("factory_id"), {})
                        duplicate_rows.append({
                            "Fábrica": factory.get("name", "Não identificada"),
                            "Referência": watch.get("reference", "Não identificada"),
                            "Versão": first.get("version_label") or "Sem rótulo",
                            "Registros": len(group),
                            "IDs": ", ".join(str(row.get("id")) for row in group)
                        })
                    with st.expander("Ver possíveis duplicidades de versões", expanded=True):
                        st.dataframe(duplicate_rows, use_container_width=True, hide_index=True)
                        st.warning("Conferir histórico e vínculos antes de consolidar. Nenhum registro foi removido.")
                if missing_source_urls:
                    with st.expander("Ver fontes sem URL", expanded=False):
                        st.dataframe([{
                            "Tipo": source.get("source_type"),
                            "Título": source.get("title"),
                            "Comunidade/autor": source.get("author_or_community"),
                            "Auditoria": source.get("audit_status"),
                            "Confiabilidade": source.get("reliability_level")
                        } for source in missing_source_urls[:100]], use_container_width=True, hide_index=True)
                        st.caption("Fontes sem URL podem ser registros internos ou importações incompletas; precisam de conferência antes de serem consideradas rastreáveis.")
                if unreviewed_source_links:
                    with st.expander("Ver relações entre fontes pendentes de revisão", expanded=False):
                        st.dataframe([{
                            "Origem": source_by_id.get(rel.get("source_id"), {}).get("title", rel.get("source_id")),
                            "Relacionada": source_by_id.get(rel.get("related_source_id"), {}).get("title", rel.get("related_source_id")),
                            "Relação": rel.get("relationship_type"),
                            "Status": rel.get("review_status"),
                            "Justificativa": rel.get("rationale") or ""
                        } for rel in unreviewed_source_links[:100]], use_container_width=True, hide_index=True)
                if not duplicate_version_groups and not missing_source_urls and not unreviewed_source_links:
                    st.success("Nenhum problema de integridade identificado nas verificações disponíveis.")

    st.divider()
    st.caption("JPS NWBIG Intelligence · Pesquisa independente · Avaliações sujeitas a evidências e atualização")