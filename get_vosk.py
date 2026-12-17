# Скачивает маленькую русскую модель Vosk (~45 МБ) для офлайн-распознавания слова «Джарвис».
# Пробует 3 способа загрузки. Свой адрес/зеркало:  set VOSK_URL=https://...zip
import os, sys, subprocess, urllib.request, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MODELS = ROOT / "models"
MODELS.mkdir(exist_ok=True)
URL = os.environ.get("VOSK_URL") or "https://alphacephei.com/vosk/models/vosk-model-small-ru-0.22.zip"
ZIP = MODELS / "vosk-model-ru.zip"
MIN = 20_000_000


def ok(p):
    return p.exists() and p.stat().st_size > MIN


def fetch(url, dst):
    methods = [
        ("Python urllib", lambda: urllib.request.urlretrieve(url, dst)),
        ("PowerShell", lambda: subprocess.run(
            ["powershell", "-NoProfile", "-Command",
             "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;"
             f"$ProgressPreference='SilentlyContinue';Invoke-WebRequest -UseBasicParsing -Uri '{url}' -OutFile '{dst}'"],
            check=True)),
        ("curl", lambda: subprocess.run(["curl.exe", "-L", "--fail", "-o", str(dst), url], check=True)),
    ]
    for name, fn in methods:
        try:
            print(f"  способ: {name}...")
            fn()
            if ok(dst):
                return True
            print("  файл слишком мал")
        except Exception as e:
            print(f"  не вышло: {str(e)[:120]}")
        try:
            dst.unlink()
        except Exception:
            pass
    return False


def find_model():
    for d in sorted(MODELS.glob("vosk-model*")):
        if d.is_dir() and (d / "am").exists():
            return d
    return None


def main():
    if not find_model():
        if not ok(ZIP):
            print("Скачиваю", URL)
            if not fetch(URL, ZIP):
                print("\n[FAIL] Не удалось скачать модель.")
                print("Варианты: 1) включите VPN на время загрузки и запустите install_vosk.bat снова;")
                print("          2) скачайте архив в браузере:", URL)
                print("             и распакуйте в папку", MODELS, "(должна получиться папка vosk-model-small-ru-0.22).")
                sys.exit(1)
        print("Распаковываю...")
        with zipfile.ZipFile(ZIP) as z:
            z.extractall(MODELS)
        try:
            ZIP.unlink()
        except Exception:
            pass
    d = find_model()
    if not d:
        print("[FAIL] После распаковки модель не найдена в", MODELS)
        sys.exit(1)
    import vosk
    vosk.SetLogLevel(-1)
    m = vosk.Model(str(d))
    r = vosk.KaldiRecognizer(m, 16000)
    r.AcceptWaveform(b"\x00\x00" * 16000)
    print("[ OK ] Vosk готов:", d.name)


main()
