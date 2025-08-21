import re
import os

def parse_tcl(tcl_script: str):
    modules = []
    current_module = {}

    create_ip_pattern = re.compile(
        r"create_ip\s+-name\s+(\S+)\s+-vendor\s+(\S+)\s+-library\s+(\S+)\s+-version\s+(\S+)\s+-module_name\s+(\S+)"
    )
    config_pattern = re.compile(r"(CONFIG\.\S+)\s+\{([^}]*)\}")

    lines = tcl_script.splitlines()

    for line in lines:
        create_match = create_ip_pattern.search(line)
        if create_match:
            if current_module:
                modules.append(current_module)
                current_module = {}
            
            name, vendor, library, version, module_name = create_match.groups()
            current_module = {
                "name": name,
                "vendor": vendor,
                "library": library,
                "version": version,
                "module_name": module_name,
                "params": {}
            }

        if "set_property" in line and "CONFIG." in line:
            config_matches = config_pattern.findall(line)
            for key, val in config_matches:
                current_module["params"][key] = val.strip()

    if current_module:
        modules.append(current_module)

    return modules


def format_module(module: dict) -> str:
    indent = "    "
    out = ["{"]

    out.append(f"{indent}name {module['name']}")
    out.append(f"{indent}vendor {module['vendor']}")
    out.append(f"{indent}library {module['library']}")
    out.append(f"{indent}version {module['version']}")
    out.append(f"{indent}module_name {module['module_name']}")
    out.append(f"{indent}params {{")
    
    for key in sorted(module["params"].keys()):
        out.append(f"{indent*2}{key} {module['params'][key]}")
    
    out.append(f"{indent}}}")
    out.append("}")
    return "\n".join(out)


if __name__ == "__main__":
    # Znajdź katalog, w którym znajduje się skrypt
    script_dir = os.path.dirname(os.path.abspath(__file__))

    # Utwórz pełne ścieżki do plików w tym samym katalogu
    input_path = os.path.join(script_dir, "commands.txt")
    output_path = os.path.join(script_dir, "parsed_output.txt")

    # Wczytaj dane z pliku commands.txt
    with open(input_path, "r", encoding="utf-8") as file:
        tcl_script = file.read()

    # Parsuj dane
    modules = parse_tcl(tcl_script)

    # Zapisz do pliku i pokaż na ekranie
    with open(output_path, "w", encoding="utf-8") as output_file:
        for mod in modules:
            formatted = format_module(mod)
            print(formatted)                      # wypisz na konsolę
            output_file.write(formatted + "\n\n")  # zapisz do pliku