import os
import shutil
import random
from pathlib import Path

def main():
    base_dir = Path(__file__).resolve().parent.parent
    temp_dir = base_dir / 'dataset_raw' / 'kaggle_temp'
    not_soil_dir = base_dir / 'dataset_raw' / 'not_soil'
    original_dir = base_dir / 'dataset_raw' / 'original'

    # Yanlislikla original altinda not_soil varsa onu kaldiralim
    wrong_not_soil = original_dir / 'not_soil'
    if wrong_not_soil.exists():
        print(f"Uyarı: {wrong_not_soil} icinde hatali not_soil bulundu, temizleniyor...")
        shutil.rmtree(wrong_not_soil)

    not_soil_dir.mkdir(parents=True, exist_ok=True)

    # MIT Datasetindeki guvenli "toprak olmayan" siniflar (Indoor agirlikli)
    mit_safe_classes = [
        "bathroom", "bedroom", "classroom", "corridor", "dining_room", 
        "kitchen", "living_room", "office", "computer_room", "stairscase", 
        "restaurant", "auditorium", "library", "gymnasium", "hospitalroom"
    ]
    
    # House Rooms & Streets datasetindeki guvenli siniflar
    hrs_safe_classes = ["Houses", "Rooms", "Streets"]

    image_paths = []

    # 1. MIT Dataset'ini tara (Eger icice klasorlerdeyse)
    # Genelde indoorCVPR_09/Images/ klasoru altinda olur
    mit_images_dir = temp_dir / 'indoorCVPR_09' / 'Images'
    if mit_images_dir.exists():
        for cls in mit_safe_classes:
            cls_dir = mit_images_dir / cls
            if cls_dir.exists():
                images = [p for p in cls_dir.iterdir() if p.is_file() and p.suffix.lower() in ['.jpg', '.jpeg', '.png']]
                image_paths.extend(images)
    
    # Eger klasor yapisi farkliysa direkt temp altini arayalim
    elif (temp_dir / 'indoorCVPR_09').exists():
        for root, dirs, files in os.walk(temp_dir):
            root_path = Path(root)
            if any(safe_cls in root_path.name for safe_cls in mit_safe_classes):
                images = [root_path / f for f in files if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
                image_paths.extend(images)

    # 2. House Rooms & Streets Dataset'ini tara
    for root, dirs, files in os.walk(temp_dir):
        root_path = Path(root)
        if any(safe_cls in root_path.name for safe_cls in hrs_safe_classes):
            images = [root_path / f for f in files if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
            image_paths.extend(images)

    # Kesisimleri engelle ve listeyi benzersiz yap
    image_paths = list(set(image_paths))
    
    if not image_paths:
        print("HATA: Kaggle temp klasöründe beklenen fotoğraflar bulunamadı!")
        return

    print(f"Toplamda uygun olabilecek {len(image_paths)} adet fotoğraf bulundu.")

    # 1000 ile 1500 arasinda sececegiz
    random.seed(42) # Her calistirmada ayni fotolari secmesi icin
    random.shuffle(image_paths)
    selected_images = image_paths[:1300] # Ortada bir deger: 1300

    print(f"{len(selected_images)} adet fotoğraf dataset_raw/not_soil içine kopyalanıyor...")

    # Klasörü temizle
    for file in not_soil_dir.iterdir():
        if file.is_file():
            file.unlink()

    # Kopyala ve adlandir
    for idx, img_path in enumerate(selected_images, 1):
        ext = img_path.suffix.lower()
        new_name = f"not_soil_{idx:04d}{ext}"
        shutil.copy(img_path, not_soil_dir / new_name)

    # Kaggle temp sil
    print("Geçici Kaggle klasörü temizleniyor...")
    shutil.rmtree(temp_dir)

    # Sayac
    final_count = len(list(not_soil_dir.iterdir()))
    print(f"\nBAŞARILI: dataset_raw/not_soil klasörüne toplam {final_count} adet Not Soil görseli aktarıldı.")

if __name__ == '__main__':
    main()
