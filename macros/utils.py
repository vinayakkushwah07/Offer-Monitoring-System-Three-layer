import yaml
from sqlmesh.core.macros import macro

@macro()
def get_yaml_data(evaluator, file_path: str):
   
    full_path = file_path
    with open(full_path, 'r') as f:
        data = yaml.safe_load(f)
    return data
