# Setup Guide

This project uses Python with a virtual environment.  
The following steps describe the installation and execution for **Linux/macOS** and **Windows**.

---

## Prerequisites
- Python 3.9 or newer  
- pip installed  
- Git (optional, if you are cloning the repository)  

---

## Installation & Execution

### Linux / macOS
```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Start development mode
python agent_worker.py dev

--------

### Windows (PowerShell)

**Note:** On Windows, `livekit-blingfire` is not available, so use the provided installation script.

```powershell
# Create virtual environment
python -m venv venv

# Activate virtual environment
.\venv\Scripts\Activate.ps1

# Install dependencies using the Windows installation script
powershell -ExecutionPolicy Bypass -File install.ps1

# Alternative: If the script doesn't work, install manually
# pip install -r requirements.txt
# (Note: This may fail due to livekit-blingfire dependency)

# Start development mode
python agent_worker.py dev
```


---------

---

## Configuration

Before running the agent, set the following environment variables in a `.env` file:

```
SIMLI_API_KEY=your_simli_api_key
SIMLI_FACE_ID=your_simli_face_id
```

You can get your Simli API key and face ID from the [Simli dashboard](https://simli.ai).

---

## Notes

- **Windows Users:** The `install.ps1` script handles the Windows-specific installation issue where `livekit-blingfire` is not available. It automatically creates a stub module to allow the agent to run. The agent will still function, but some text processing features may be limited.

- **Avatar Plugin:** This project uses **Simli** for virtual avatars. The face ID can be chosen from Simli's default library or you can upload your own custom face.