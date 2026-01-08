# Installation script for Windows
# Note: livekit-blingfire is not available for Windows, so we install packages individually

Write-Host "Installing LiveKit packages for Windows..." -ForegroundColor Green

# Install core packages first
Write-Host "Installing core LiveKit packages..." -ForegroundColor Cyan
pip install livekit-agents==1.2.18 --no-deps
pip install livekit-api livekit-protocol livekit
pip install livekit-plugins-openai livekit-plugins-simli --no-deps
pip install python-dotenv

# Install dependencies manually (excluding blingfire)
Write-Host "Installing dependencies..." -ForegroundColor Cyan
pip install aiohttp "av<16,>=14.0.0" certifi click colorama docstring-parser eval-type-backport
pip install pyjwt protobuf types-protobuf
pip install openai
pip install nest-asyncio numpy psutil sounddevice
pip install opentelemetry-api opentelemetry-exporter-otlp opentelemetry-sdk prometheus-client
pip install watchfiles --only-binary :all:

# Create stub for livekit-blingfire (not available on Windows)
Write-Host "Creating livekit-blingfire stub..." -ForegroundColor Cyan
$pythonPath = python -c "import sys; print(sys.executable)" 2>$null
$sitePackages = python -c "import site; print(site.getsitepackages()[0])" 2>$null
$blingfireStub = Join-Path $sitePackages "livekit\blingfire.py"

if (-not (Test-Path (Split-Path $blingfireStub))) {
    New-Item -ItemType Directory -Path (Split-Path $blingfireStub) -Force | Out-Null
}

$stubContent = @"
"""
Stub module for livekit-blingfire on Windows.
livekit-blingfire is not available on Windows, so this stub provides
minimal functionality to allow the agent to run.
"""

from typing import Tuple, List


def text_to_sentences_with_offsets(text: str) -> Tuple[str, List[Tuple[int, int]]]:
    """
    Stub implementation of text_to_sentences_with_offsets.
    
    On Windows, this provides a basic fallback that splits text by periods
    and newlines. For production use on Windows, consider using an alternative
    tokenization method.
    """
    import re
    
    # Basic sentence splitting by periods, exclamation, and question marks
    sentences = re.split(r'([.!?]+)', text)
    offsets = []
    current_pos = 0
    
    result_sentences = []
    i = 0
    while i < len(sentences):
        if sentences[i].strip():
            start = current_pos
            # Combine sentence with its punctuation if present
            sentence = sentences[i]
            if i + 1 < len(sentences) and sentences[i + 1] in '.!?':
                sentence += sentences[i + 1]
                i += 1
            end = start + len(sentence)
            result_sentences.append(sentence.strip())
            offsets.append((start, end))
            current_pos = end
        else:
            current_pos += len(sentences[i])
        i += 1
    
    # If no sentences found, return the whole text
    if not result_sentences:
        result_sentences = [text] if text.strip() else []
        offsets = [(0, len(text))] if text.strip() else []
    
    return '\n'.join(result_sentences), offsets
"@

Set-Content -Path $blingfireStub -Value $stubContent -Force
Write-Host "Created blingfire stub at: $blingfireStub" -ForegroundColor Green

# Note: livekit-blingfire is not available for Windows
# The agent should still work for most use cases without it
Write-Host "`nInstallation complete!" -ForegroundColor Green
Write-Host "Note: livekit-blingfire is not available for Windows." -ForegroundColor Yellow
Write-Host "A stub module has been created to allow the agent to run." -ForegroundColor Yellow
Write-Host "Some text processing features may be limited." -ForegroundColor Yellow

