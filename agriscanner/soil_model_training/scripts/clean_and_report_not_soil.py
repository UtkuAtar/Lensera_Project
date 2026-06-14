import os
import shutil
import hashlib
from pathlib import Path
from PIL import Image
import random
import numpy as np
import ssl
ssl._create_default_https_context = ssl._create_unverified_context

# Suppress TF logs
os.environ['TF_CPP_MIN_LOG_LEVEL'] = '3'
import tensorflow as tf
from tensorflow.keras.applications.mobilenet_v2 import MobileNetV2, preprocess_input, decode_predictions

def get_md5(file_path):
    hash_md5 = hashlib.md5()
    with open(file_path, "rb") as f:
        for chunk in iter(lambda: f.read(4096), b""):
            hash_md5.update(chunk)
    return hash_md5.hexdigest()

def main():
    base_dir = Path(__file__).resolve().parent.parent
    not_soil_dir = base_dir / 'dataset_raw' / 'not_soil'
    original_not_soil = base_dir / 'dataset_raw' / 'original' / 'not_soil'

    print("--- 4. Checking original/not_soil ---")
    if original_not_soil.exists():
        print(f"Found wrong folder: {original_not_soil}. Deleting it.")
        shutil.rmtree(original_not_soil)
    else:
        print("original/not_soil does NOT exist. Good.")

    print("\n--- 5 & 6. Cleaning corrupted and 0-byte files ---")
    all_files = list(not_soil_dir.glob("*.jpg"))
    print(f"Total files before cleaning: {len(all_files)}")

    corrupt_count = 0
    for f in all_files:
        if f.stat().st_size == 0:
            f.unlink()
            corrupt_count += 1
            continue
        try:
            with Image.open(f) as img:
                img.verify()
        except Exception:
            f.unlink()
            corrupt_count += 1

    print(f"Removed {corrupt_count} corrupted or 0-byte images.")

    print("\n--- 7. Cleaning duplicates ---")
    all_files = list(not_soil_dir.glob("*.jpg"))
    md5_dict = {}
    duplicate_count = 0
    for f in all_files:
        h = get_md5(f)
        if h in md5_dict:
            f.unlink()
            duplicate_count += 1
        else:
            md5_dict[h] = f

    print(f"Removed {duplicate_count} duplicate images.")

    print("\n--- 8. Cleaning soil/sand/mountain-like images using MobileNetV2 ---")
    all_files = list(not_soil_dir.glob("*.jpg"))
    
    # Load model
    model = MobileNetV2(weights='imagenet')
    
    # ImageNet classes to filter out (rough approximations of soil, sand, mud, field, nature, mountain)
    # 979: valley, 980: volcano, 970: alp, 977: sandbar, 978: seashore, coast, 975: promontory, 976: earthstar, 974: geyser
    # We will search the class names instead
    forbidden_words = ['sand', 'soil', 'mud', 'earth', 'mountain', 'alp', 'valley', 'volcano', 'seashore', 'cliff', 'promontory', 'geyser', 'beach', 'field', 'desert']

    soil_like_count = 0
    valid_images = []
    image_descriptions = {}

    print(f"Running inference on {len(all_files)} images... This might take a minute.")
    for i, f in enumerate(all_files):
        try:
            img = tf.keras.preprocessing.image.load_img(f, target_size=(224, 224))
            x = tf.keras.preprocessing.image.img_to_array(img)
            x = np.expand_dims(x, axis=0)
            x = preprocess_input(x)
            
            preds = model.predict(x, verbose=0)
            decoded = decode_predictions(preds, top=3)[0]
            
            # Extract top 3 labels
            labels = [cls_name.lower() for _, cls_name, _ in decoded]
            
            is_forbidden = False
            for label in labels:
                for fw in forbidden_words:
                    if fw in label:
                        is_forbidden = True
                        break
                if is_forbidden:
                    break
            
            if is_forbidden:
                f.unlink()
                soil_like_count += 1
            else:
                valid_images.append(f)
                image_descriptions[f.name] = ", ".join(labels)
                
            if (i+1) % 200 == 0:
                print(f"Processed {i+1}/{len(all_files)}")
                
        except Exception as e:
            # If any read error occurs during tf processing, delete it
            f.unlink()
            corrupt_count += 1

    print(f"Removed {soil_like_count} images that look like soil/sand/mountain.")
    print(f"Final valid image count in not_soil: {len(valid_images)}")

    print("\n--- 9. 30 Random Samples ---")
    random.seed(42)
    sample_files = random.sample(valid_images, min(30, len(valid_images)))
    for f in sample_files:
        print(f"- {f.name}: {image_descriptions[f.name]}")

if __name__ == '__main__':
    main()
