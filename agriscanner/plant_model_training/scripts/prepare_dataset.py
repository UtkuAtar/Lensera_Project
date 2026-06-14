import os
import shutil
import random
from pathlib import Path

# Etiketlerin kesin sirasi (labels.txt ile ayni olmalidir)
def load_labels(labels_path):
    with open(labels_path, 'r', encoding='utf-8') as f:
        return [line.strip() for line in f if line.strip()]

def split_data(file_paths, train_ratio=0.8, val_ratio=0.1):
    random.shuffle(file_paths)
    n = len(file_paths)
    train_end = int(n * train_ratio)
    val_end = train_end + int(n * val_ratio)
    
    return file_paths[:train_end], file_paths[train_end:val_end], file_paths[val_end:]

def get_class_dir(base_path, label):
    dir_exact = base_path / label
    dir_space = base_path / label.replace('_', ' ')
    if dir_exact.exists():
        return dir_exact
    if dir_space.exists():
        return dir_space
    return None

def main():
    base_dir = Path(__file__).resolve().parent.parent
    raw_dir = base_dir / 'dataset_raw'
    prep_dir = base_dir / 'dataset_prepared'
    labels_file = base_dir / 'labels.txt'
    
    if not labels_file.exists():
        print(f"HATA: {labels_file} bulunamadi!")
        return
        
    labels = load_labels(labels_file)
    
    # Hedef klasorleri temizle ve yeniden olustur
    if prep_dir.exists():
        shutil.rmtree(prep_dir)
        
    for split in ['train', 'val', 'test']:
        for label in labels:
            (prep_dir / split / label).mkdir(parents=True, exist_ok=True)
            
    # Kaynak klasorler
    orig_dir = raw_dir / 'original'
    not_plant_dir = raw_dir / 'not_plant'
    
    if not orig_dir.exists():
        print(f"HATA: {orig_dir} klasoru bulunamadi! Lutfen dataseti yerlestirin.")
        return

    # Sınıf bazlı orijinal görselleri böl
    print("Orijinal bitki gorselleri hazirlaniyor...")
    for label in labels:
        if label.lower() == 'not_plant':
            continue
            
        class_dir = get_class_dir(orig_dir, label)
        if not class_dir:
            print(f"UYARI: {label} klasoru orijinal verilerde bulunamadi. Atliyor...")
            continue
            
        images = [p for p in class_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
        if not images:
            print(f"UYARI: {label} klasoru bos. Atliyor...")
            continue
            
        train_imgs, val_imgs, test_imgs = split_data(images)
        
        for img in train_imgs: shutil.copy(img, prep_dir / 'train' / label / img.name)
        for img in val_imgs: shutil.copy(img, prep_dir / 'val' / label / img.name)
        for img in test_imgs: shutil.copy(img, prep_dir / 'test' / label / img.name)
        
        print(f"{label}: Toplam {len(images)} (Train: {len(train_imgs)}, Val: {len(val_imgs)}, Test: {len(test_imgs)})")

    # Not Plant gorsellerini bol
    print("\nNot Plant gorselleri hazirlaniyor...")
    not_plant_class_dir = get_class_dir(raw_dir, "not_plant") or not_plant_dir
    if not_plant_class_dir.exists():
        not_plant_imgs = [p for p in not_plant_class_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
        if not_plant_imgs:
            train_imgs, val_imgs, test_imgs = split_data(not_plant_imgs)
            label = "Not_Plant"
            
            for img in train_imgs: shutil.copy(img, prep_dir / 'train' / label / img.name)
            for img in val_imgs: shutil.copy(img, prep_dir / 'val' / label / img.name)
            for img in test_imgs: shutil.copy(img, prep_dir / 'test' / label / img.name)
            print(f"Not Plant: Toplam {len(not_plant_imgs)} (Train: {len(train_imgs)}, Val: {len(val_imgs)}, Test: {len(test_imgs)})")
        else:
            print("UYARI: not_plant klasoru bos!")
    else:
        print("UYARI: not_plant klasoru bulunamadi!")

    print("\nVeriseti hazirlama islemi tamamlandi!")

if __name__ == '__main__':
    main()
