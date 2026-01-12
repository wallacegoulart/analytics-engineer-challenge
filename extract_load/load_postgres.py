import pandas as pd
from sqlalchemy import create_engine, text
from extract_load.config import DB_CONNECTION_STRING
from extract_load.extract_api import extract_all
import json

def get_engine():
    return create_engine(DB_CONNECTION_STRING)

def create_schema(engine, schema_name="raw"):
    """Cria o schema lá no banco se não existir."""
    with engine.connect() as conn:
        conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {schema_name};"))
        conn.commit()

def load_data_to_postgres(data_dict, schema_name="raw"):
    """Joga os dados do Pandas pro Postgres."""
    engine = get_engine()
    create_schema(engine, schema_name)
    
    for table_name, records in data_dict.items():
        if not records:
            print(f"Sem dados pra tabela {table_name}, pulando.")
            continue
            
        print(f"Carregando {len(records)} linhas na tabela {schema_name}.{table_name}...")
        df = pd.DataFrame(records)
        
        # O Pandas as vezes se perde com dict/list dentro de celula
        # Então a gente força virar JSON string pra não dar ruim no insert
        for col in df.columns:
            if df[col].dtype == 'object':
                 df[col] = df[col].apply(lambda x: json.dumps(x) if isinstance(x, (dict, list)) else x)

        try:
            df.to_sql(
                name=table_name,
                con=engine,
                schema=schema_name,
                if_exists='replace', # Derruba e cria de novo (Full Refresh)
                index=False
            )
            print(f"Tabela {table_name} carregada com sucesso.")
        except Exception as e:
            print(f"Deu ruim ao carregar {table_name}: {e}")

if __name__ == "__main__":
    print("Começando a extração...")
    data = extract_all()
    print("Começando a carga...")
    load_data_to_postgres(data)
    print("Pipeline finalizado! 🚀")
