# Optimal Python Environment & Package Management with `uv`

## Overview
This workflow uses `uv` to create an isolated, self-contained Python environment (`.venv`) inside each project directory. It solves the most common pain points in Python development—dependency conflicts across projects, accidental pollution of the system Python, slow `pip` installations, and bloated disk usage—while keeping cleanup as simple as deleting a single folder.

## Principles
- **One isolated virtual environment (`.venv`) per project**, stored inside the project directory to avoid dependency conflicts and keep cleanup simple.
- Use **`uv`** to manage Python versions, `.venv`, and packages (no manual `activate` needed, fast installation, and disk-space efficient via shared caching).

---

## Workflow for a New Project (`<project_name>`)

### 1. Initialize the project
- Using the default system Python:
  ```bash
  uv init <project_name>
  cd <project_name>
  ```
- Or specify a Python version (if not installed, `uv` automatically downloads and stores it in `~/.local/share/uv/python`):
  ```bash
  uv init <project_name> --python 3.12
  cd <project_name>
  ```
*(If `<project_name>` already exists, simply run `cd <project_name> && uv venv` or `uv venv --python 3.12`.)*

### 2. Install packages
```bash
uv add requests pandas
```
*(Replace `requests pandas` with the packages you need.)*  
This automatically creates `.venv` inside `<project_name>`, installs the packages, and records them in `pyproject.toml`.

### 3. Run your code
No need to run `source .venv/bin/activate`—just run:
```bashn.py`.)*
- **Remove the entire project**:
uv run main.py
```
`uv` automatically detects and uses the project's `.venv`.

### 4. Cleanup when no longer needed
- **Remove only the environment & packages** (keep your code and `pyproject.toml`):
  ```bash
  rm -rf <project_name>/.venv
  ```
  *(To restore it later, just run `uv sync` or `uv run main.py`.)*
- **Remove the entire project**:
  ```bash
  rm -rf <project_name>
  ```
- **Free up additional disk space** (remove `uv` cache or downloaded Python versions):
  ```bash
  uv cache clean
  uv python list --only-installed  # check installed Python versions
  uv python uninstall <version>    # e.g., uv python uninstall 3.12
  ```
