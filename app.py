
import streamlit as st
import requests

st.set_page_config(
    page_title="JPS NWBIG Intelligence",
    page_icon="⌚",
    layout="wide"
)

st.markdown("""
<style>
.stApp {
    background: #101114;
    color: #f2f2f2;
}
h1, h2, h3 {
    color: #e8e8e8;
}
.watch-card {
    background: #1b1d22;
    padding: 18px;
    border: 1px solid #33363d;
    border-radius: 12px;
    margin-bottom: 12px;
}
.small {
    color: #a5a7ad;
    font-size: 13px;
}
</style>
""", unsafe_allow_html=True)

st.title("JPS NWBIG INTELLIGENCE")
st.caption("Independent Watch Research Platform")

try:
    SUPABASE_URL = st.secrets["SUPABASE_URL"].replace("/rest/v1", "").rstrip("/")
    SUPABASE_KEY = st.secrets["SUPABASE_KEY"]

    headers = {
        "apikey": SUPABASE_KEY,
    
    }

    response = requests.get(
        f"{SUPABASE_URL}/rest/v1/catalog_overview",
        headers=headers,
        params={"select": "*", "order": "brand.asc"},
        timeout=20
    )
    if response.status_code != 200:
        st.error(f"Supabase respondeu: {response.status_code} - {response.text}")
        st.stop()
    watches = response.json()

except Exception as e:
    st.error(f"Erro de conexão: {e}")
    st.caption("Verifique as credenciais e as configurações do Supabase.")
    st.stop()

if not watches:
    st.warning("Nenhum relógio cadastrado.")
    st.stop()

brands = sorted(set(w["brand"] for w in watches))

col1, col2 = st.columns([2, 1])

with col1:
    search = st.text_input(
        "Pesquisar relógio ou referência",
        placeholder="Ex.: Submariner, Nautilus, 126610LN"
    )

with col2:
    selected_brand = st.selectbox(
        "Marca",
        ["Todas"] + brands
    )

filtered = watches

if selected_brand != "Todas":
    filtered = [
        w for w in filtered
        if w["brand"] == selected_brand
    ]

if search:
    term = search.lower()
    filtered = [
        w for w in filtered
        if term in (w.get("model") or "").lower()
        or term in (w.get("reference") or "").lower()
        or term in (w.get("brand") or "").lower()
    ]

st.divider()

st.markdown(
    f"**CATÁLOGO** · {len(filtered)} referências"
)

for watch in filtered:
    with st.container(border=True):
        left, right = st.columns([1, 2])

        with left:
            if watch.get("primary_image"):
                st.image(
                    watch["primary_image"],
                    use_container_width=True
                )
            else:
                st.markdown("### ⌚")
                st.caption("Imagem em preparação")

        with right:
            st.subheader(watch["model"])
            st.caption(watch["brand"])

            st.write(f"**Referência:** {watch['reference']}")

            if watch.get("movement"):
                st.write(f"**Movimento:** {watch['movement']}")

            if watch.get("diameter_mm"):
                st.write(
                    f"**Diâmetro:** {watch['diameter_mm']} mm"
                )

            if watch.get("release_year"):
                st.write(
                    f"**Ano:** {watch['release_year']}"
                )

            st.caption(
                f"Status NWBIG: {watch.get('nwbig_status', 'unverified')}"
            )

            with st.expander("Ver detalhes"):
                if watch.get("collection"):
                    st.write(
                        f"**Coleção:** {watch['collection']}"
                    )

                st.write(
                    watch.get("description")
                    or "Descrição em preparação."
                )

st.divider()
st.caption(
    "JPS NWBIG Intelligence · Independent research · Version 1.0"
)
