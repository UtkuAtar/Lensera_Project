import os
import requests
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

def download_image(idx, out_dir):
    url = f"https://picsum.photos/seed/{idx}/224/224"
    try:
        response = requests.get(url, timeout=10)
        if response.status_code == 200:
            file_path = out_dir / f"not_soil_{idx:04d}.jpg"
            with open(file_path, "wb") as f:
                f.write(response.content)
            return True
    except Exception as e:
        pass
    return False

def main():
    base_dir = Path(__file__).resolve().parent.parent
    not_soil_dir = base_dir / 'dataset_raw' / 'not_soil'
    not_soil_dir.mkdir(parents=True, exist_ok=True)

    # Temizle
    for f in not_soil_dir.glob("*.jpg"):
        f.unlink()

    target_count = 1300
    print(f"Hızlı 'not_soil' dataseti indiriliyor ({target_count} görsel)...")

    success_count = 0
    with ThreadPoolExecutor(max_workers=20) as executor:
        futures = [executor.submit(download_image, i, not_soil_dir) for i in range(1, target_count + 1)]
        
        for i, future in enumerate(futures, 1):
            if future.result():
                success_count += 1
            if i % 100 == 0:
                print(f"{i}/{target_count} deneme tamamlandı. Başarılı: {success_count}")

    print(f"\nİşlem bitti! Toplam {success_count} adet not_soil görseli indirildi.")

if __name__ == '__main__':
    main()
