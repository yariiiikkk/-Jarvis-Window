# Скачивает модель Silero (русский) в папку models и проверяет синтез.
# Пробует 3 способа загрузки (Python, PowerShell, curl) - у них разные TLS-стеки.
# Свой адрес/зеркало:  set SILERO_URL=https://...   (файл .pt)
import os, sys, time, subprocess, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MODELS = ROOT / "models"
MODELS.mkdir(exist_ok=True)
CANDIDATES = []
if os.environ.get("SILERO_URL"):
    CANDIDATES.append(("custom_ru.pt", os.environ["SILERO_URL"]))
CANDIDATES += [("v5_ru.pt", "https://models.silero.ai/models/tts/ru/v5_ru.pt"),
               ("v4_ru.pt", "https://models.silero.ai/models/tts/ru/v4_ru.pt")]
MIN = 10_000_000


def ok(path):
    return path.exists() and path.stat().st_size > MIN


def fetch(url, tmp):
    methods = [
        ("Python urllib", lambda: urllib.request.urlretrieve(url, tmp)),
        ("PowerShell", lambda: subprocess.run(
            ["powershell", "-NoProfile", "-Command",
             "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;"
             f"$ProgressPreference='SilentlyContinue';Invoke-WebRequest -UseBasicParsing -Uri '{url}' -OutFile '{tmp}'"],
            check=True)),
        ("curl", lambda: subprocess.run(["curl.exe", "-L", "--fail", "-o", str(tmp), url], check=True)),
    ]
    for name, fn in methods:
        try:
            print(f"  способ: {name}...")
            fn()
            if ok(tmp):
                return True
            print("  файл слишком мал")
        except Exception as e:
            print(f"  не вышло: {str(e)[:120]}")
        try:
            tmp.unlink()
        except Exception:
            pass
    return False


def main():
    have = [f for f in ("v5_ru.pt", "v4_ru.pt", "custom_ru.pt") if ok(MODELS / f)]
    if have:
        print("Модель уже есть:", have[0])
    else:
        for fname, url in CANDIDATES:
            print("Скачиваю", url)
            tmp = MODELS / (fname + ".part")
            if fetch(url, tmp):
                tmp.replace(MODELS / fname)
                print("Скачано:", fname)
                break
        else:
            print("\n[FAIL] Не удалось скачать модель - похоже, доступ к models.silero.ai закрыт.")
            print("Варианты:")
            print("  1) Включите VPN на время загрузки и запустите install_silero.bat снова.")
            print("  2) Скачайте файл в браузере (с VPN или на другом компьютере):")
            for _, u in CANDIDATES[-2:]:
                print("       ", u)
            print("     и положите его в папку:", MODELS, "(имя файла: v5_ru.pt или v4_ru.pt)")
            sys.exit(1)
    import importlib.machinery, importlib.util
    l = importlib.machinery.SourceFileLoader("jv", str(ROOT / "jarvis.pyw"))
    sp = importlib.util.spec_from_loader("jv", l)
    m = importlib.util.module_from_spec(sp)
    l.exec_module(m)
    print("Проверяю синтез (первый запуск может занять до минуты)...")
    t = time.time()
    data = m.silero_synth("Проверка голоса. Сегодня двадцать градусов.", "eugene")
    print(f"[ OK ] Silero синтез: {len(data)//1024} КБ за {time.time()-t:.1f} с")


main()
