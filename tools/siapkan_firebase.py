"""Ambil konfigurasi Flutter dari google-services.json milik aplikasi Android."""

import argparse
import json
from pathlib import Path

PAKET_ANDROID = "id.ac.unsia.uts_banjir"
ROOT = Path(__file__).resolve().parents[1]


def konfigurasi_android(dokumen, model):
    if not isinstance(dokumen, dict):
        raise ValueError("Isi google-services.json harus berupa objek JSON.")

    for client in dokumen["client"]:
        info = client.get("client_info", {})
        android = info.get("android_client_info", {})
        if android.get("package_name") == PAKET_ANDROID:
            proyek = dokumen["project_info"]
            api_key = next(
                (entry["current_key"] for entry in client.get("api_key", [])
                 if entry.get("current_key")),
                "",
            )
            konfigurasi = {
                "FIREBASE_API_KEY": api_key,
                "FIREBASE_APP_ID": info["mobilesdk_app_id"],
                "FIREBASE_PROJECT_ID": proyek["project_id"],
                "FIREBASE_MESSAGING_SENDER_ID": proyek["project_number"],
                "GEMINI_MODEL": model,
            }
            if any(
                not isinstance(nilai, str) or not nilai.strip()
                for nilai in konfigurasi.values()
            ):
                raise ValueError("Konfigurasi aplikasi Android belum lengkap.")
            return konfigurasi
    raise ValueError(f"File tidak memuat aplikasi Android {PAKET_ANDROID}.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("google_services", type=Path)
    parser.add_argument("--model", default="gemini-3.5-flash-lite")
    args = parser.parse_args()

    tujuan = ROOT / "firebase.local.json"
    try:
        sumber = json.loads(args.google_services.read_text(encoding="utf-8"))
        konfigurasi = konfigurasi_android(sumber, args.model)
        with tujuan.open("x", encoding="utf-8") as hasil:
            json.dump(konfigurasi, hasil, indent=2, ensure_ascii=False)
            hasil.write("\n")
    except FileExistsError:
        parser.exit(1, "firebase.local.json sudah ada. Periksa file itu sebelum menggantinya.\n")
    except (KeyError, TypeError, AttributeError):
        parser.exit(1, "Struktur google-services.json tidak valid. Unduh ulang dari Firebase Console.\n")
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")

    print("firebase.local.json siap untuk flutter run --dart-define-from-file.")


if __name__ == "__main__":
    main()
