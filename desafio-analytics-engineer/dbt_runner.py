from dbt.cli.main import dbtRunner
import sys

def main():
    dbt = dbtRunner()
    cli_args = sys.argv[1:]
    print(f"Running dbt with args: {cli_args}")
    
    res = dbt.invoke(cli_args)
    
    if not res.success:
        print("dbt command failed.")
        sys.exit(1)
    else:
        print("dbt command succeeded.")

if __name__ == "__main__":
    main()
