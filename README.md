# r2mm-bisect

A simple binary search helper tool to find problematic mods in [r2modman](https://github.com/ebkr/r2modmanPlus) profiles.

Troubleshooting large mod lists can be tedious. While there is a stale [feature request](https://github.com/ebkr/r2modmanPlus/issues/1782) for a built-in binary search tool in r2modman, this PowerShell script serves as a lightweight assistant to help you track your binary search manually with ease.

---

## Requirements

Before running the script, ensure you have:

* **PowerShell** (Windows PowerShell or PowerShell Core)
* **yq** (specifically, `yq.exe` must be available in your system `PATH` to convert YAML to JSON)

---

## Getting Started

1. **Create the data folder:**
   Create a folder named `.ext` in the same directory as the script.

2. **Copy your profile configuration:**
   Find the active profile's `mods.yml` in your r2modman config folder and copy it into the `.ext` folder as `mods.yml`.

3. **Run the script:**
   Open PowerShell in this directory and execute:

   ```powershell
   .\main.ps1
   ```

---

## How It Works

1. **Dependency Filtering:** The script parses `mods.yml`, extracts any mods that are listed as dependencies, and instructs you to keep them enabled.
2. **Binary Search:** The remaining independent mods are split into two halves. In each step, the script will tell you which subset of mods to **enable** and which to **disable** in r2modman.
3. **Interactive Prompts:** Test the game with the given configuration and tell the script whether the problem still occurs (`Y`/`N`). The script narrows down the suspect list until it isolates the problematic mod.

---

## Extra notes

* The script is not affiliated with r2modman nor its developers.
* I might check if it's possible to programmatically toggle mods in some way.
* This is an experiment with agentic coding, so don't expect peak coding quality (which, let's be real, this is a bloody PowerShell script, so the bar is already low to begin with).
