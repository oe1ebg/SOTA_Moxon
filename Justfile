

set shell := ["bash", "-cu"]
freecad_tools_version := "v0.6.0"
config := ".freecad_tools/config.yml"
freecad := env("FREECAD_GUI_BINARY", "/Applications/FreeCAD.app/Contents/MacOS/FreeCAD")
freecadcmd := env("FREECAD_CMD", "/Applications/FreeCAD.app/Contents/Resources/bin/freecadcmd")

default:
    # list the available targets
    just --list

# setup the virtual environment and install dependencies
init:
    uv venv .venv --clear
    uv pip install "freecad-tools @ git+https://github.com/ebirn/freecad_tools@{{freecad_tools_version}}"

# export a named config entry
export name:
    source .venv/bin/activate && freecad-export --config {{config}} --name {{name}}

# export all items defined in the config
export-all:
    source .venv/bin/activate && freecad-export --config {{config}}

# list all available exports defined in the config
export-list:
    source .venv/bin/activate && freecad-export --config {{config}} --list-exports

# check that the copies of the shared parts in Moxon_OE1EBG.FCStd match ../Mast_accessories
check-shared:
    FCSTD=Moxon_OE1EBG.FCStd "{{freecadcmd}}" ../Mast_accessories/scripts/check_shared_parts.py

# take the shared parts from ../Mast_accessories into Moxon_OE1EBG.FCStd again (close the file in FreeCAD first)
refresh-shared:
    FCSTD=Moxon_OE1EBG.FCStd SHARED=update "{{freecad}}" ../Mast_accessories/scripts/check_shared_parts.py

# launch a notebook locally with JupyterLab
notebook path="notebooks/moxon_tuning_protocol.ipynb":
    uv run jupyter lab {{path}}

# build a static voici/JupyterLite dashboard from notebooks/ into _output/
voici:
    # kernel version pinned to match voici-core's bundled app-shell JS;
    # a newer kernel release here causes webpack "Unsatisfied version" errors
    uvx --from voici-core --with "jupyterlite-pyodide-kernel==0.7.0" voici notebooks/

# build and serve the static voici dashboard locally
voici-serve: voici
    cd _output && python3 -m http.server
