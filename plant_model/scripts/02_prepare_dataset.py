"""
Adım 2: Dataset Hazırlama
PlantVillage dataset'ini train/val/test olarak böler.
"""
import os
import shutil
import random
from pathlib import Path

# ─── Ayarlar ───
SOURCE = "../dataset_raw"  # İndirdiğin dataset klasörü (alt klasörler sınıf isimleri)
OUTPUT = "../dataset"
SPLIT_RATIOS = {"train": 0.80, "val": 0.10, "test": 0.10}
SEED = 42

random.seed(SEED)

def prepare_dataset():
    source_path = Path(SOURCE)
    
    if not source_path.exists():
        print(f"❌ Kaynak klasör bulunamadı: {SOURCE}")
        print(f"\nDataset'i şu adımlarla indir:")
        print(f"  1. https://www.kaggle.com/datasets/vipoooool/new-plant-diseases-dataset adresine git")
        print(f"  2. 'Download' butonuna bas")
        print(f"  3. ZIP'i aç ve içindeki klasörü '{SOURCE}' olarak kopyala")
        print(f"     Klasör yapısı şöyle olmalı:")
        print(f"     {SOURCE}/")
        print(f"       Apple___Apple_scab/")
        print(f"       Apple___Black_rot/")
        print(f"       ...")
        return

    # Mevcut output'u temizle
    for split in SPLIT_RATIOS:
        split_dir = Path(OUTPUT) / split
        if split_dir.exists():
            shutil.rmtree(split_dir)

    total_images = 0
    class_stats = []

    for class_dir in sorted(source_path.iterdir()):
        if not class_dir.is_dir():
            continue
        
        # Tüm görsel dosyalarını bul
        images = []
        for ext in ["*.jpg", "*.jpeg", "*.png", "*.JPG", "*.JPEG", "*.PNG"]:
            images.extend(class_dir.glob(ext))
        
        if len(images) == 0:
            print(f"⚠️ Boş sınıf: {class_dir.name}")
            continue

        random.shuffle(images)
        n = len(images)
        n_train = int(n * SPLIT_RATIOS["train"])
        n_val = int(n * SPLIT_RATIOS["val"])

        splits = {
            "train": images[:n_train],
            "val": images[n_train:n_train + n_val],
            "test": images[n_train + n_val:],
        }

        for split_name, split_images in splits.items():
            dest = Path(OUTPUT) / split_name / class_dir.name
            dest.mkdir(parents=True, exist_ok=True)
            for img in split_images:
                shutil.copy2(img, dest / img.name)

        total_images += n
        class_stats.append({
            "name": class_dir.name,
            "total": n,
            "train": len(splits["train"]),
            "val": len(splits["val"]),
            "test": len(splits["test"]),
        })

        print(f"  ✅ {class_dir.name}: {n} → train={len(splits['train'])}, val={len(splits['val'])}, test={len(splits['test'])}")

    print(f"\n{'='*50}")
    print(f"Toplam: {len(class_stats)} sınıf, {total_images} görsel")
    print(f"Dataset hazır: {OUTPUT}/")
    
    # Sınıf dengesizliği kontrolü
    counts = [s["total"] for s in class_stats]
    if counts:
        min_c, max_c = min(counts), max(counts)
        ratio = max_c / min_c if min_c > 0 else float('inf')
        if ratio > 3:
            print(f"\n⚠️ Sınıf dengesizliği var! Max/Min oranı: {ratio:.1f}x")
            print(f"   En az: {min(class_stats, key=lambda x: x['total'])['name']} ({min_c})")
            print(f"   En çok: {max(class_stats, key=lambda x: x['total'])['name']} ({max_c})")
            print(f"   Class weights kullanmayı düşün!")
        else:
            print(f"\n✅ Sınıf dengesi iyi (Max/Min: {ratio:.1f}x)")

if __name__ == "__main__":
    prepare_dataset()
