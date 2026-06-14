import os
import shutil
import random
from pathlib import Path

# Etiketlerin kesin sirasi
LABELS = [
    "Alluvial Soil",
    "Black Soil",
    "Laterite Soil",
    "Red Soil",
    "Yellow Soil",
    "Arid Soil",
    "Mountain Soil",
    "Not Soil"
]

def split_data(file_paths, train_ratio=0.7, val_ratio=0.15):
    random.shuffle(file_paths)
    n = len(file_paths)
    train_end = int(n * train_ratio)
    val_end = train_end + int(n * val_ratio)
    
    return file_paths[:train_end], file_paths[train_end:val_end], file_paths[val_end:]

def get_class_dir(base_path, label):
    # Desteklenen klasor isimleri (bosluklu veya alt cizgili)
    dir_space = base_path / label
    dir_under = base_path / label.replace(' ', '_')
    if dir_space.exists():
        return dir_space
    if dir_under.exists():
        return dir_under
    return None

def main():
    base_dir = Path(__file__).resolve().parent.parent
    raw_dir = base_dir / 'dataset_raw'
    prep_dir = base_dir / 'dataset_prepared'
    
    # Hedef klasorleri temizle ve yeniden olustur
    if prep_dir.exists():
        shutil.rmtree(prep_dir)
        
    for split in ['train', 'val', 'test']:
        for label in LABELS:
            (prep_dir / split / label).mkdir(parents=True, exist_ok=True)
            
    # Kaynak klasorler
    orig_dir = raw_dir / 'original'
    cyaug_dir = raw_dir / 'cyaug'
    not_soil_dir = raw_dir / 'not_soil'
    
    if not orig_dir.exists():
        print(f"HATA: {orig_dir} klasoru bulunamadi! Lutfen dataseti yerlestirin.")
        return

    # Sınıf bazlı orijinal görselleri böl
    print("Orijinal toprak gorselleri hazirlaniyor...")
    for label in LABELS[:-1]: # Not Soil haric
        class_dir = get_class_dir(orig_dir, label)
        if not class_dir:
            print(f"UYARI: {label} klasoru orijinal verilerde bulunamadi. Atliyor...")
            continue
            
        images = [p for p in class_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
        train_imgs, val_imgs, test_imgs = split_data(images)
        
        for img in train_imgs: shutil.copy(img, prep_dir / 'train' / label / img.name)
        for img in val_imgs: shutil.copy(img, prep_dir / 'val' / label / img.name)
        for img in test_imgs: shutil.copy(img, prep_dir / 'test' / label / img.name)
        
        print(f"{label}: Toplam {len(images)} (Train: {len(train_imgs)}, Val: {len(val_imgs)}, Test: {len(test_imgs)})")

    # Not Soil gorsellerini bol
    print("\nNot Soil gorselleri hazirlaniyor...")
    not_soil_class_dir = get_class_dir(raw_dir, "not_soil") or not_soil_dir
    if not_soil_class_dir.exists():
        not_soil_imgs = [p for p in not_soil_class_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
        if not_soil_imgs:
            train_imgs, val_imgs, test_imgs = split_data(not_soil_imgs)
            label = "Not Soil"
            
            for img in train_imgs: shutil.copy(img, prep_dir / 'train' / label / img.name)
            for img in val_imgs: shutil.copy(img, prep_dir / 'val' / label / img.name)
            for img in test_imgs: shutil.copy(img, prep_dir / 'test' / label / img.name)
            print(f"Not Soil: Toplam {len(not_soil_imgs)} (Train: {len(train_imgs)}, Val: {len(val_imgs)}, Test: {len(test_imgs)})")
        else:
            print("UYARI: not_soil klasoru bos!")
    else:
        print("UYARI: not_soil klasoru bulunamadi!")

    # CyAUG (sentetik) gorselleri SADECE train'e ekle
    print("\nSentetik (cyaug) gorseller sadec train setine ekleniyor...")
    if cyaug_dir.exists():
        for label in LABELS[:-1]: # Not Soil haric
            class_dir = get_class_dir(cyaug_dir, label)
            if not class_dir:
                continue
                
            images = [p for p in class_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
            for img in images:
                shutil.copy(img, prep_dir / 'train' / label / f"cyaug_{img.name}")
            if images:
                print(f"{label} (Sentetik): {len(images)} gorsel Train setine eklendi.")
    else:
        print("cyaug klasoru bulunamadi, atliyor...")

    print("\nVeriseti hazirlama islemi tamamlandi!")

if __name__ == '__main__':
    main()
