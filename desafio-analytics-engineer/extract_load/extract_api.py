import requests
import time
from extract_load.config import API_BASE_URL

# Mapeando os endpoints conforme a doc
ENDPOINTS = {
    "tickets": "/tickets",
    "users": "/users",
    "organizations": "/organizations",
    "groups": "/groups",
    "ticket_metrics": "/ticket_metrics",
    "ticket_sla_events": "/ticket_sla_events"
}

def fetch_data_page(endpoint_path, page=1, page_size=1000):
    """Bate na API e pega uma página de dados."""
    url = f"{API_BASE_URL}{endpoint_path}"
    params = {"page": page, "page_size": page_size}
    try:
        response = requests.get(url, params=params)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.RequestException as e:
        print(f"Erro ao pegar {endpoint_path} pagina {page}: {e}")
        return None

def fetch_all_data(endpoint_name, endpoint_path):
    """Loop pra pegar todas as páginas até acabar."""
    all_items = []
    page = 1
    
    while True:
        print(f"Fichando {endpoint_name} pagina {page}...")
        data_response = fetch_data_page(endpoint_path, page=page)
        
        if not data_response:
            break
            
        items = data_response.get("data", [])
        if not items:
            break
            
        all_items.extend(items)
        
        # Se não tiver próxima, vaza do loop
        if not data_response.get("has_next"):
            break
            
        page += 1
        time.sleep(0.1) # Calma lá pra não derrubar a API
        
    return all_items

def extract_all():
    """Roda a extração pra tudo que tá configurado."""
    data = {}
    for name, path in ENDPOINTS.items():
        print(f"Iniciando extração de {name}...")
        data[name] = fetch_all_data(name, path)
        print(f"Total extraído de {name}: {len(data[name])}")
    return data
